# Interrupts and Concurrency

An interrupt is a second thread of execution that can seize the CPU between any two machine instructions of your main flow. Every variable both contexts touch is shared state, and every non-atomic operation on that state is a potential corruption. This is the hardest class of firmware bug because it is timing-dependent: it reproduces once a week, never under the debugger.

## Contents
- Keep ISRs short — the deferred-work pattern
- Atomicity and critical sections
- Interrupt priority and preemption
- `volatile` vs. memory barriers
- ISR-to-task communication
- Common ISR mistakes

## Keep ISRs short — the deferred-work pattern

An ISR should do the minimum that *only* an ISR can do, then hand off. The reasons: while an ISR runs it blocks all lower- or equal-priority interrupts, inflating their latency; a long ISR makes worst-case system timing hard to reason about; and complex work in interrupt context is hard to debug.

The pattern — Douglass calls the structured version the **Interrupt Pattern** — is:

1. **In the ISR:** read/clear the hardware that demanded attention (read the data register, clear the flag), drop the data into a buffer or queue, set a flag or signal a task. Nothing else.
2. **In a task or the main loop:** notice the flag/signal and do the actual processing — parsing, math, dispatching.

So a UART RX ISR reads one byte into a ring buffer and returns. It does *not* parse a protocol frame. The frame parser runs in a task that wakes when the buffer has data.

What an ISR must **not** do: call blocking APIs, take a mutex (mutexes are for tasks; an ISR can't block or sleep), do heavy floating-point on a core without an FPU saved in the interrupt frame, call `printf` or `malloc`, or busy-wait on anything.

## Atomicity and critical sections

An operation is **atomic** if no interrupt can land in the middle of it. `count++` is *not* atomic — it is load, increment, store. If an ISR also modifies `count`, an interrupt between the load and the store loses an update.

`volatile` does **not** make this atomic — it only stops the compiler caching the value. Atomicity is a separate guarantee, and you get it one of these ways:

- **Single aligned word access.** On a 32-bit core, a read or write of a single naturally-aligned 32-bit (or smaller) value is one instruction and therefore atomic. A 64-bit value, a struct, a multi-field update, or a misaligned access is *not*. A lone `volatile` flag that one context only writes and the other only reads is safe on this basis.
- **Critical section.** Briefly disable the interrupts that could interfere, do the multi-step update, re-enable. On Cortex-M this is the `PRIMASK`/`BASEPRI` mechanism; an RTOS wraps it (`taskENTER_CRITICAL`/`taskEXIT_CRITICAL`, or the `_FROM_ISR` variants). Keep the section as short as physically possible — every cycle inside it is added interrupt latency for everything it masks.
- **Atomic intrinsics / `<stdatomic.h>`** or an LDREX/STREX-based primitive, where the toolchain and core support it.

Rule of thumb: if two contexts touch the same multi-byte or multi-variable state, and the update is more than one aligned-word access, it needs a critical section. When you write one, comment *why* — which interrupt it is guarding against and which variables it protects.

## Interrupt priority and preemption

Interrupts are not peers. On Cortex-M, a higher-priority interrupt preempts a lower-priority ISR already running. Consequences a firmware engineer must hold in mind:

- A critical section that masks only *some* priorities (BASEPRI) still lets higher-priority interrupts through. If one of those touches the protected state, the critical section did not protect it. Know what your critical section actually masks.
- Shared state between two ISRs of *different* priority is just as dangerous as ISR-vs-task shared state — the high-priority ISR preempts the low one.
- RTOS `_FROM_ISR` calls are only safe from ISRs at or below the kernel's max syscall priority. An ISR above that threshold must not call the kernel at all. This threshold is configuration- and chip-specific — flag it and have the user confirm against their RTOS port and reference manual.
- Assign priorities deliberately: shortest, hardest-deadline work highest. Document the priority map somewhere in the repo; an undocumented priority scheme is a latent bug.

## `volatile` vs. memory barriers

Two different problems, often confused:

- **`volatile`** stops the compiler from optimizing away or reordering accesses *to that one object*. Required for hardware registers, ISR-shared variables, and DMA-touched memory.
- A **memory barrier** (e.g. `__DMB()`) constrains the *order* in which memory operations become visible — across different objects, to other bus masters (a second core, a DMA engine). `volatile` gives no cross-variable ordering guarantee.

When you write a config register and then a "go" register, or fill a DMA buffer and then start the DMA, the order matters and a barrier may be needed so the second write cannot be observed before the first. This interacts with the core's memory model and cache; treat the specifics as chip-specific and point the user at their architecture reference.

## ISR-to-task communication

Prefer a structured handoff over a bare shared flag:

- **Ring buffer** for byte/sample streams (UART RX, ADC samples). The ISR is the sole producer, the task the sole consumer; with that single-producer/single-consumer discipline and aligned head/tail indices, it often needs no lock at all. See peripheral-drivers.md.
- **RTOS queue** when you need to pass discrete messages and want the kernel to handle blocking/waking — use the `_FROM_ISR` API and honor the priority threshold above.
- **Task notification / semaphore** when the ISR just needs to say "something happened, go look" — the lightest wake mechanism.
- **Stream/message buffer** for variable-length data from one ISR to one task.

Douglass frames the buffered handoff as the **Queuing Pattern**: the queue decouples the producing context's timing from the consuming context's timing, which is exactly what you want between an ISR and a task.

## Common ISR mistakes

- **Forgetting to clear the interrupt flag** — the ISR re-fires forever and the system livelocks. Clear the source before returning.
- **A shared variable that isn't `volatile`** — the main loop spins on a stale cached copy and never sees the ISR's update.
- **A non-atomic update with no critical section** — works for weeks, then drops a count.
- **Doing too much in the ISR** — protocol parsing, logging, floating-point — inflating latency for everything else.
- **Calling a non-ISR-safe API** — a blocking call, a plain (non-`_FROM_ISR`) RTOS call, `malloc`, `printf`.
- **A buffer index updated in the ISR but read non-atomically in the task** — if the index is wider than one aligned word, the task can read a torn value.
