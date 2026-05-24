# Portfolio Quality

Firmware destined for a public repository, a course, or a tutorial has a second audience beyond the compiler: a person deciding whether the author knows what they are doing. That person — a potential client, a hiring manager, a student — often spends less than a minute before forming a judgment. This file is about making that minute count, without ever letting presentation override correctness.

## Contents
- README that proves competence
- Doxygen and in-code documentation
- Comments vs. commit messages
- Documenting hardware assumptions
- Build and reproduce instructions
- Licensing for open-core projects

## README that proves competence

A reviewer reads the README before the code. It should answer, fast and in this rough order:

1. **What the firmware does** — one or two plain sentences. Not "embedded project," but "Modbus RTU slave on Cortex-M33 with DMA-driven UART and an idle-line frame detector."
2. **What it runs on** — the target family/core, the dev board if any, and a clear note that the *architecture* is portable even though the HAL is not. Naming the part shows the work is real; noting the portability shows the engineering is deliberate.
3. **The interesting engineering decision** — the one thing worth bragging about, stated as a decision with a reason: "UART RX uses DMA plus idle-line detection, so frame handling costs one interrupt per frame instead of one per byte." This single sentence is what separates a portfolio repo from a homework dump — it shows the author makes reasoned trade-offs.
4. **How to build and run it** — see below; a repo nobody can build reads as a repo that does not work.
5. **Status and scope** — what is done, what is stubbed, what is deliberately out of scope. Honest scoping reads as senior; pretending an unfinished thing is finished reads as the opposite.

A small block diagram (even ASCII) of the firmware layers earns its space — it shows the author thinks in architecture, not just files.

## Doxygen and in-code documentation

Beningo dedicates a chapter to documenting firmware with Doxygen, and the reason is leverage: structured comments become both browsable HTML docs *and* the explanation a reader gets inline. For a portfolio repo this doubles as proof of professional habits.

- Give every public header a file-level block (`@file`, a one-line `@brief`, a short description of the module's responsibility).
- Document every public function with `@brief`, each `@param` (note direction — `[in]`, `[out]`), `@return`, and any pre/post-conditions or constraints (alignment, "call init first," "not ISR-safe").
- Document non-obvious types and macros.
- Keep the comments *true*. A Doxygen comment that has drifted from the code is worse than none — it actively misleads. Update the comment in the same change as the code.

Use Doxygen, per Beningo's HAL tip, even at the design stage: writing the HAL's documented interface *first* forces the interface to be thought through before any register is touched.

## Comments vs. commit messages

These answer different questions; a portfolio repo wants both done well.

- **Comments explain the present** — *why* this code is the way it is. Why this buffer is `volatile`, why this critical section guards exactly these lines, why this timer is one-pulse. Not *what* the line does (the code says that) — *why*. The hard-won, non-obvious reasoning is exactly what a reviewer is looking for evidence of.
- **Commit messages explain the change** — what moved from the previous state to this one, and why. A clean history of small, well-described commits lets a reviewer watch the author think. A history of "wip", "fix", "stuff" tells them nothing — or tells them something bad.

Neither should narrate the obvious. Both should capture the reasoning that is *not* recoverable from reading the code cold.

## Documenting hardware assumptions

Firmware silently assumes things about its world — clock frequencies, pin assignments, peripheral instances, voltage levels, the presence of an external pull-up. When those assumptions are invisible, the firmware is unusable by anyone who does not already share them, and a reviewer cannot tell correct code from lucky code.

Collect them where they are visible — a documented config header, a section of the README, a pin table:

- System and peripheral clock frequencies the code depends on.
- Pin-to-function mapping — which pin is which peripheral.
- Which peripheral instances are used (UART2, TIM3, DMA channel/stream X).
- External hardware the firmware needs (a pull-up, a specific sensor at a specific address, a crystal).
- Voltage/logic-level assumptions where they matter.

A reviewer who can see the assumptions can judge the design. One who cannot will assume the worst.

## Build and reproduce instructions

A repo that cannot be built is, to a reviewer, a repo that does not work — regardless of the code's quality. State plainly:

- The toolchain and version (compiler, build system / IDE).
- The exact build steps — the commands, or the IDE import procedure.
- How to flash it, and onto what.
- Any dependency that is not in the repo, and where it comes from.
- If practical, a known-good output or a quick "it works" check the reader can perform.

The bar: a competent embedded engineer with the named hardware can go from clone to running firmware without asking the author a single question.

## Licensing for open-core projects

A public repo intended also as a commercial foundation — free core, paid commercial license or paid add-ons — needs its licensing unambiguous from day one, because license intent is very hard to change after contributors and users arrive.

- State the license explicitly, in a `LICENSE` file and in the README. Silence does not mean "free to use" — it means "all rights reserved," which is the opposite of a portfolio's goal.
- Permissive licenses (MIT, BSD, Apache-2.0) let anyone — including commercial users — use the code freely, maximizing reach and portfolio visibility. Apache-2.0 additionally addresses patent grants.
- Copyleft (GPL family) requires derivative works to be shared alike; some commercial users will avoid GPL firmware entirely, which directly shapes who can adopt it.
- For an open-core model, a common structure is a permissive license on the public core plus a separately negotiated commercial license for closed-source use or paid components — keep the boundary between the two crisp and documented.
- Respect the licenses of anything pulled in (an RTOS, a Modbus library, vendor HAL code) — their terms propagate into the project and into anything built on it.

Licensing is a legal matter, not just a technical one. For anything with real commercial stakes, the right move is to confirm the choice with someone qualified to give legal advice rather than rely on a rule of thumb.
