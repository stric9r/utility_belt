# Architecture and Patterns

This file covers how firmware is *structured* — the layers, the design patterns, and the bare-metal-vs-RTOS decision — drawing on Douglass's *Design Patterns for Embedded Systems in C* and Beningo's *Reusable Firmware Development*. Attribute guidance to whichever book it comes from; the user wants to know the source.

## Contents
- Firmware layering: HAL, drivers, application
- Hardware-access patterns: Proxy, Adapter, Mediator
- State machines
- Safety patterns
- Bare-metal vs. RTOS
- Task decomposition and priorities
- Choosing the right RTOS primitive
- Priority inversion
- Low-power idle
- Watchdog strategy

## Firmware layering: HAL, drivers, application

Beningo's central argument: firmware that is reusable across projects and chips is firmware that is *layered*, with each layer depending only on the interface of the one below.

- **HAL (Hardware Abstraction Layer)** — the lowest layer, the only code that touches registers. It exposes a chip-independent interface for a *class* of peripheral (a GPIO HAL, an SPI HAL). Beningo's "characteristics every HAL should exhibit": it is abstract (no chip detail leaks through the interface), portable, and complete enough to use but not bloated. His Tip — *avoid an all-encompassing HAL* — matters: a HAL that tries to expose every feature of every chip becomes as complex as the hardware it was meant to hide. Cover what the application needs.
- **Device drivers** — built on the HAL (or directly on registers for chip-specific parts), they manage a specific device: a sensor, an EEPROM, a radio. See peripheral-drivers.md.
- **APIs** — the application-facing interface. Beningo distinguishes API from HAL: the HAL abstracts *hardware*, the API abstracts *services* the application consumes. An application calls `sensor_read_temperature()`, not a register.
- **Application** — the business logic, which should be writable without knowing the target chip at all.

The payoff is portability and testability: swap the HAL implementation to move chips; substitute a mock HAL to unit-test the layers above on a host PC (Beningo's testing chapter). It also directly serves the house rule against heavy coupling — clean layers *are* low coupling.

## Hardware-access patterns: Proxy, Adapter, Mediator

Douglass's hardware-access patterns are the pattern-catalog view of the same layering idea:

- **Hardware Proxy Pattern** — one object owns *all* access to a piece of hardware. Every register read/write for that device goes through the proxy. Benefit: when the hardware changes, or a register has an access quirk, there is exactly one place to fix. This is the disciplined form of "don't poke registers from everywhere."
- **Hardware Adapter Pattern** — wraps a hardware-specific interface so it satisfies an interface the application already expects. Use it to make a new chip's peripheral present the *same* face as the old one, so application code is untouched by the port. This is the Gang-of-Four Adapter applied to silicon.
- **Mediator Pattern** — coordinates several hardware elements that must act together (e.g. enable a transceiver, then start a timer, then trigger a DMA) without each one knowing about the others. The mediator owns the choreography; the parts stay decoupled.

These are not in tension with Beningo's HAL — they are the same separation expressed in pattern vocabulary. A HAL module *is* often a proxy; an Adapter is how you keep the HAL interface stable across chips.

## State machines

Most embedded behavior is naturally a state machine — a protocol handler, a UI, a power-mode manager. Douglass devotes a chapter to doing them well:

- **Single Event Receptor Pattern** — all events enter the state machine through one function that switches on current state and event. Simple and centralized.
- **State Table Pattern** — the state machine is a 2-D table indexed by `[state][event]`, each cell naming a transition and action. Compact, data-driven, and easy to verify by inspecting the table. Strong choice when states and events are both bounded and known.
- **State Pattern** — each state is its own object/handler. Scales well when per-state behavior is rich, at the cost of more structure.

Whichever you pick: make the state set explicit (an `enum`), make transitions explicit, and handle the unexpected-event-in-this-state case rather than letting it fall through silently. A state machine that ignores impossible events hides bugs; one that flags them surfaces them.

## Safety patterns

When data integrity matters, Douglass's safety patterns apply:

- **CRC Pattern** — attach a cyclic redundancy check to data (a stored config block, a transmitted frame) to detect corruption. The standard, strong choice for communication and storage integrity.
- **One's Complement Pattern** — store a value alongside its bitwise complement; on read, verify they are still complements. A lightweight in-RAM corruption check for critical variables.
- **Protected Single Channel Pattern** — push data through one channel but add redundancy (CRC, complement, range check) so corruption is caught even without a second physical channel.

## Bare-metal vs. RTOS

Douglass's Chapter 1 question — "OS, RTOS, or bareback?" — has no universal answer; it is a deliberate trade.

**Bare-metal superloop** — `while (1)` running tasks in sequence, interrupts handling time-critical work. Choose it when: the work is simple or naturally periodic, RAM is very tight (no per-task stacks, no kernel), or worst-case timing must be trivially auditable. Cost: one slow step delays everything after it; "concurrency" is whatever you hand-interleave.

**RTOS** (FreeRTOS, Zephyr, etc.) — a scheduler runs prioritized tasks, each with its own stack, and can preempt. Choose it when: there are several activities with different rates and priorities, some work blocks (waiting on I/O) while other work must continue, or the structure is clearer expressed as independent tasks. Cost: kernel RAM/flash, a stack per task, and a new bug class — races, deadlock, priority inversion (see interrupts-and-concurrency.md).

Don't reach for an RTOS reflexively. A superloop with a clean interrupt architecture handles a great many products. Add the RTOS when concurrency is genuinely the problem.

## Task decomposition and priorities

If you do use an RTOS:

- **Decompose by rate and by blocking behavior**, not by code tidiness. A task should own work that shares a deadline and a triggering event. A thing that must respond fast and a thing that can be lazy belong in different tasks at different priorities.
- **Assign priority by deadline urgency** — the tightest, hardest deadline gets the highest priority (this is the principle behind Douglass's **Static Priority Pattern**: fixed, deadline-driven priorities assigned at design time). Resist priority inflation; if everything is high priority, nothing is.
- **Keep the task count honest.** Each task costs a stack sized for its worst case. Five well-chosen tasks beat fifteen that mostly wait.
- **Document the priority map** in the repo. An undocumented scheme is a latent bug for the next person — including future you.

## Choosing the right RTOS primitive

Matching the primitive to the job prevents whole categories of bug:

- **Queue** — pass data items between tasks, or from an ISR to a task (`_FROM_ISR` variant). Decouples producer and consumer timing — Douglass's **Queuing Pattern**.
- **Mutex** — protect a shared resource accessed by multiple *tasks*. Use the RTOS mutex (not a binary semaphore) for mutual exclusion, because it provides priority inheritance. **Never from an ISR** — an ISR cannot block.
- **Binary semaphore** — signal that an event occurred ("ISR says: go"). Signalling, not mutual exclusion.
- **Counting semaphore** — manage a pool of N identical resources, or count N events.
- **Task notification** — the lightest-weight signal from ISR or task to one specific task. Prefer it when a full semaphore or queue is more than needed.
- **Stream / message buffer** — single-writer-to-single-reader byte streams or discrete messages; natural for ISR-to-task variable-length data.
- **Event group** — a task must wait on a combination of several conditions.

## Priority inversion

A classic RTOS failure: a high-priority task is blocked on a mutex held by a low-priority task, and a *medium*-priority task — needing no mutex — preempts the low task and runs, so the low task never releases and the high task is stuck behind a task it outranks. The defense is **priority inheritance**: while a low-priority task holds a mutex a high-priority task wants, the holder is temporarily boosted to the waiter's priority so it can finish and release. This is the reason to use a proper RTOS mutex for resource protection rather than a bare semaphore.

## Low-power idle

Most embedded products care about power. The idle task is where unused CPU time should become sleep.

- An RTOS **tickless idle** mode stops the periodic tick during long idle stretches so the CPU stays in a low-power state instead of waking every millisecond for nothing.
- Bare-metal: put a wait-for-interrupt (`WFI`) in the superloop's idle path so the core sleeps until the next interrupt instead of spinning.
- Deeper sleep modes trade wake latency, retained RAM, and which peripherals/clocks survive — all chip-specific. Frame the *strategy* (sleep when idle, wake on event) generically and send the user to the reference manual for the specific modes and their wake sources.

## Watchdog strategy

A watchdog timer resets the system if firmware stops "kicking" it — the last line of defense against a hang or a wild loop.

- Kick it from a place that proves the system is *actually healthy*, not from a dumb periodic timer that keeps kicking even while the main logic is wedged. A common robust approach: each critical task reports in, and a supervising check kicks the watchdog only when all have reported within their expected window.
- Size the timeout to the longest legitimate path between kicks, with margin — too short and you reset healthy firmware, too long and you tolerate a real hang.
- On a watchdog reset, record that it happened (a reset-cause register, a flag in retained RAM) so the failure is diagnosable and not silent. A watchdog that hides the bug it caught is only half a safety feature.
