# Peripheral Drivers

A peripheral driver is the boundary between hardware and the rest of the firmware. A good one hides the register-level detail behind an interface that the application can use without knowing — or caring — which chip it runs on. A bad one leaks chip specifics everywhere and has to be rewritten for every port.

## Contents
- Driver interface design
- Three I/O models: polling, interrupt, DMA
- Ring buffers
- The DMA + idle-line RX pattern
- Timers: one-pulse and periodic
- Double-buffering
- Error and timeout handling

## Driver interface design

Beningo's *Reusable Firmware Development* frames the goal as separating **what** a peripheral does from **how** a specific chip does it. Design the interface first, against the *role* the peripheral plays, not its register map. A timer driver exposes "start, stop, set period, register callback" — not "write the prescaler register." Then implement that interface for the target chip.

Practical structure for each driver:

- A public header declaring an opaque handle type, an init function, and the operations — `init`, `deinit`, `read`/`write` or `start`/`stop`, `register_callback`, and a status query. The header is the *only* thing other modules include.
- The handle itself is **private to the driver's `.c` file** and reached only through a getter — callers never see the struct internals (this is the house rule, and it is also just good encapsulation).
- The driver's ISR lives in the **same `.c` file** as the handle it services, so the interrupt logic sits next to the state it mutates.
- A configuration struct passed to `init`, so the same driver code serves multiple instances (UART1, UART2) without duplication.

Beningo's reusable-driver technique of indexing peripheral instances through a **pointer array** — the driver holds an array of register-block pointers and the caller passes a channel index — is a clean way to support N identical peripherals with one code path. Douglass's **Hardware Proxy Pattern** is the same idea seen from the pattern catalog: a single object owns all access to a piece of hardware, so register pokes happen in exactly one place. See architecture-and-patterns.md for how proxy/adapter/HAL relate.

## Three I/O models: polling, interrupt, DMA

Every data-moving peripheral can be driven three ways. Choosing well is most of driver design.

- **Polling (blocking).** The CPU sits in a loop reading a status flag until the transfer completes. Simplest to write and to reason about. Acceptable for bring-up, for very short transfers, or where the CPU genuinely has nothing else to do. Unacceptable on a hot path — it burns 100% CPU doing nothing and stalls everything else. Always pair a polling loop with a timeout (see below) so a stuck peripheral cannot hang the system forever.

- **Interrupt-driven.** The peripheral raises an interrupt per byte/event; the ISR moves one unit of data and returns. The CPU is free between interrupts. Good for moderate rates and event-driven I/O. Cost: one interrupt per unit of data — at high data rates that interrupt overhead itself becomes the bottleneck.

- **DMA-driven.** A DMA engine moves the data block with no CPU involvement; one interrupt fires at the end (or half-way). Best for high-rate streams and large blocks — the CPU is completely free during the transfer. Cost: more setup, alignment and (on cached cores) cache-maintenance care, and harder debugging. Beningo's polling-vs-interrupt driver-model discussion generalizes here: pick the lightest model that meets the data rate and latency budget, and no heavier.

State the trade you made. "Polling here because the transfer is 4 bytes at init only" or "DMA here because the ADC streams at 100 ksps and an interrupt per sample would saturate the core" — that sentence is part of the deliverable.

## Ring buffers

A ring (circular) buffer is the workhorse structure for streaming I/O. A fixed array with a head index (producer) and a tail index (consumer); when an index reaches the end it wraps to zero.

- For the classic **single-producer / single-consumer** case — an ISR fills, a task drains — the buffer needs no lock *if* head and tail are each single aligned words and each is written by only one context. The producer advances head; the consumer advances tail; neither writes the other's index.
- Size it to a power of two so the wrap is a cheap mask (`index & (size - 1)`) instead of a modulo.
- Decide and document the full-buffer policy: drop the newest byte, overwrite the oldest, or signal an overrun error. Silent overwrite is a data-corruption bug waiting to be blamed on something else.
- If either index is touched by more than one producer or more than one consumer, the single-word-atomicity argument no longer holds — protect the update with a critical section.

## The DMA + idle-line RX pattern

Receiving variable-length frames over a UART — a Modbus RTU frame, a line of text — is a recurring problem because you do not know the length in advance. The robust solution combines DMA with the UART's **idle-line detection**:

1. Start a DMA transfer from the UART receive register into a buffer, sized to the largest frame you will accept.
2. Enable the **idle-line interrupt** — it fires when the line has been quiet for one character time after data, which is exactly the end-of-frame condition for character-gap-delimited protocols like Modbus RTU.
3. On the idle interrupt: the number of bytes received is the buffer size minus the DMA controller's remaining-count register. Hand that length and buffer to the parser, then restart DMA for the next frame.

This costs **one interrupt per frame** instead of one per byte, and it needs no prior knowledge of frame length. A circular DMA buffer plus the half-transfer and transfer-complete interrupts is the analogous pattern for a continuous sample stream (e.g. ADC).

**A hard-won caution on frame timing:** do not re-initialize a peripheral inside the per-byte or per-frame hot path. Re-running a full HAL init routine on every byte to re-arm a timer drags the HAL's internal state machine through transitions it was not designed to take mid-stream, and produces intermittent, maddening failures. If a hardware timer must be re-armed per frame (e.g. for the inter-character / inter-frame gaps Modbus RTU specifies), use the timer in a **one-pulse / one-shot mode** and simply re-trigger it — do not re-initialize it. Initialize once, at startup; re-trigger on the hot path. (This is a generic lesson; the exact init call and timer mode are chip-specific — confirm against the reference manual.)

## Timers: one-pulse and periodic

- **Periodic mode** — the timer auto-reloads and fires at a fixed rate. Use for a system tick, a sampling clock, a periodic task trigger.
- **One-pulse / one-shot mode** — the timer counts once to its target, fires, and stops. Use for timeouts and protocol gap timing (the Modbus RTU inter-frame gap is the canonical example). Re-trigger it when you need it again; do not re-initialize it.
- Compute reload values from the *actual* timer clock, which is derived through the clock tree and may not equal the CPU clock or the input frequency. The clock tree is chip-specific — get the timer's true input frequency from the reference manual, do not assume.

## Double-buffering

When a consumer must read a buffer while a producer keeps filling, one buffer forces them to take turns. Two (ping-pong) buffers let them run concurrently: the producer fills buffer A while the consumer drains buffer B, then they swap. DMA hardware often supports this directly via the half-transfer interrupt on a circular buffer — the first half is "done and drainable" while the second half is still filling. Use it for any continuous high-rate stream where you cannot afford to pause the producer.

## Error and timeout handling

A driver that only handles the happy path is not finished.

- **Every blocking wait has a timeout.** A polling loop on a status flag, a wait for a peripheral to go ready — all bounded. A peripheral can hang (a missing pull-up, a wedged slave, a clock that did not start); without a timeout the whole system hangs with it. On timeout, return a clear error status; do not spin forever.
- **Read and surface hardware error flags** — UART overrun/framing/parity/noise, I2C NACK/arbitration-loss, SPI overrun. Detect them, clear them, report them through the driver's status return. An overrun flag that is silently cleared is data loss the application never learns about.
- **Return a meaningful status** from every driver call so the caller can decide what to do. Per the house style, that is a single-return function gated by a `b_status`/`b_continue` flag — not scattered early returns.
- **Assert pointer parameters in public driver functions.** A driver's `init`, `read`, `write`, and `register_callback` functions are public and take handle and buffer pointers from callers the driver does not control. Assert them non-NULL (`assert(NULL != p_handle)`) so a caller's mistake fails loudly in a debug build, then *also* validate into the `b_status` flag so the release build still has a safe path. See `coding-standard.md` for the full rule, including when NULL is a documented valid input.
- **Define the peripheral's safe state** and drive it there on error: outputs to a known-safe level, transceiver disabled, DMA stopped. "Fail loud in development, fail safe in the field" applies right here at the driver boundary.
