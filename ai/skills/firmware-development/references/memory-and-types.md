# Memory and Types

Memory bugs are the most common and most punishing class of firmware defect. There is no MMU to catch a stray write, no garbage collector, often no exception. A corrupted byte just *is* corrupted, and the symptom surfaces far from the cause. The defenses below are cheap; the bugs they prevent are not.

## Contents
- Stack discipline
- `volatile` — what it actually does
- Fixed-width and explicit types
- Alignment and structure packing
- Dynamic allocation
- `const`-correctness
- Linker sections and memory layout

## Stack discipline

The stack is the single most common source of mysterious corruption. It grows toward other memory; when it overflows it silently overwrites whatever is adjacent — global variables, another task's stack, the heap.

- **Size stacks from worst case, not observed case.** The deepest call path plus the largest ISR frame that can nest on top of it. Recursion is essentially banned in firmware precisely because it makes worst-case depth unknowable.
- **Avoid large stack-allocated buffers.** A `uint8_t buf[1024]` inside a function silently demands 1 KB of stack on every call. Prefer a statically allocated buffer, or a buffer owned by the driver, when the size is non-trivial.
- **Detect overflow, don't just hope.** Use a stack canary / fill pattern: paint the stack with a known value (e.g. `0xA5A5A5A5`) at init, and check the high-water mark. RTOSes provide this — FreeRTOS's `uxTaskGetStackHighWaterMark()` and the `configCHECK_FOR_STACK_OVERFLOW` hook. Use them; they cost almost nothing and turn a silent corruption into a clear signal.
- **Account for ISR stacks.** On many Cortex-M setups ISRs run on the main stack (MSP) while tasks run on their own (PSP). Know which model the target uses, because it changes how much headroom each stack actually needs.

## `volatile` — what it actually does

`volatile` is the most misunderstood keyword in embedded C. It tells the compiler: *this memory can change outside the visible flow of this code, so do not cache it in a register and do not optimize the access away.* It is required for:

- **Memory-mapped peripheral registers** — the hardware changes them; the compiler must re-read every time.
- **Variables shared between an ISR and the main flow** — otherwise the main loop may spin forever on a stale cached copy of a flag the ISR already set.
- **Variables modified by DMA** — same reasoning; the DMA engine writes memory the CPU didn't.

What `volatile` does **not** do, and the mistake to never make: **`volatile` does not provide atomicity and does not provide ordering across multiple variables.** A `volatile uint32_t` on a 32-bit core is read/written atomically because the access is a single instruction — but `volatile` is not *why*; the width and alignment are. A `volatile uint64_t` on a 32-bit core is *two* instructions and is not atomic. And `volatile` gives you no guarantee about the order of writes to *different* volatile variables as seen by another core or a DMA engine — that needs a memory barrier. Treat `volatile` as "don't optimize this access away," nothing more. Atomicity and ordering are separate problems (see interrupts-and-concurrency.md).

## Fixed-width and explicit types

`int` is not 32 bits everywhere, and `char` signedness is implementation-defined. On firmware this isn't pedantry — a protocol frame parsed with the wrong-width type is a wire bug.

- Use `<stdint.h>` types — `uint8_t`, `int16_t`, `uint32_t` — for anything that touches hardware, a protocol, or a fixed memory layout.
- Use `bool` from `<stdbool.h>` for flags; it documents intent.
- Use `size_t` for sizes and indices, not `int`.
- Be explicit about signedness. Mixed signed/unsigned comparison is a classic source of off-by-one and infinite-loop bugs, and many are silent.
- For register fields and bit manipulation, prefer unsigned types — right-shifting a signed value is implementation-defined.

## Alignment and structure packing

The CPU has alignment requirements; violating them causes a fault on some cores and a silent slow path on others. DMA engines often have *stricter* alignment requirements than the CPU.

- A `struct` mapped onto a hardware register block or a protocol frame should have its layout verified, not assumed. The compiler inserts padding to satisfy alignment; that padding will not match the wire format. Use a `static_assert` on `sizeof(struct)` to catch layout drift at compile time.
- `__attribute__((packed))` removes padding so a struct matches a wire format — but then member access may be unaligned and slow or faulting. Packed structs are for *describing* a layout; copy fields out into aligned variables before doing arithmetic on them.
- DMA buffers frequently need specific alignment (e.g. cache-line alignment on cores with a data cache). When a core has a cache, DMA buffers also need cache maintenance — clean before a DMA write, invalidate after a DMA read — or the CPU and DMA will disagree about memory contents. This is a chip-specific detail; flag it and point the user at their reference manual.

## Dynamic allocation

Default position: **no `malloc`/`free` in firmware.** Not from dogma — from determinism. Heap allocation can fail, fragments over time, has non-deterministic timing, and turns a clean static memory map into a runtime mystery.

- Prefer static allocation: fixed-size buffers, statically created RTOS objects (`xTaskCreateStatic`, etc.), object pools.
- If allocation genuinely must be dynamic, allocate everything once at startup and never free it — fragmentation can't happen if nothing is returned.
- If a real heap is unavoidable, use a deterministic allocator (FreeRTOS `heap_4`/`heap_5`, or a fixed-block pool) and monitor free space.
- A static memory map is also a *feature* for a portfolio repo: it lets a reviewer see exactly what the firmware costs.

## `const`-correctness

`const` is free and load-bearing in firmware.

- `const` data (lookup tables, default configs, strings) is placed in flash, not copied to RAM — a direct RAM saving.
- `const`-qualified pointer parameters document that a function won't modify the caller's buffer, which matters for reasoning about who can touch shared state.
- A `const` on a peripheral pointer is usually wrong — the register *does* change — combine with `volatile` carefully and deliberately.

## Linker sections and memory layout

The linker script decides where everything lives, and firmware engineers are expected to read it.

- Know which sections are in RAM vs. flash: `.text` and `.rodata` in flash, `.data` and `.bss` in RAM, with `.data` initializers copied from flash at startup.
- Some buffers must live in specific regions — DMA-accessible RAM, non-cached RAM, a region retained through low-power modes, a battery-backed region. Placing them is done with section attributes and the linker script; this is target-specific, so name it as such.
- The map file is the source of truth for actual flash and RAM usage. When reporting that firmware "fits," cite the map file, not a guess.
