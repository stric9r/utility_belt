# Coding Standard

This is the house C style. Apply it to all C code written or reviewed under this skill unless the user explicitly says otherwise. Its base is the **Google C++ Style Guide** (https://google.github.io/styleguide/) — C work conforms to the C++ guide, and the Google guide is the source of truth *except* where this file overrides it. Several rules below deliberately depart from common conventions; they are not mistakes, and code should not "correct" them back to the usual idioms.

## Contents
- Naming
- Single return per function
  - Asserting pointer parameters
- Yoda conditions
- Formatting
- Headers, handles, and ISRs
- `const`-correctness
- Comments
- File header / attribution blocks
- Todos
- Workflow: explain before editing
- Git commits

## Naming

- **Snake_case is preferred** — `usb_tx_len`, `read_register`. But **conform to the existing module**: if a file already uses a different case consistently, match it rather than mixing styles within one file.
- **Booleans start with `b`** — `b_status`, `b_continue`, `b_frame_ready`. This makes boolean intent visible at every use site.
- **Pointers start with `p`** — `p_buffer`, `p_handle`.
- **Globals do NOT take a `g` prefix.** Omit it. (This departs from Google and from common embedded convention — do not add `g_`.)
- **Statics do NOT take an `s` prefix.** Omit it. (Likewise a deliberate departure — do not add `s_`.)

## Single return per function

**A function has exactly one `return` statement.** No early returns, no guard-clause returns, no return-in-the-middle.

Instead, drive flow with a boolean status/continue flag and conditional logic, so there is a single exit at the bottom. Where a check is a simple condition, **assign the flag directly from the comparison** rather than writing an `if` that only sets `false` — `b_status = (NULL != p_data)` says the same thing as a four-line `if` block, with less to read and one obvious value:

```c
bool send_frame(uint8_t const *p_data, size_t len)
{
    /* Public function: a NULL p_data is a caller bug, not valid
     * input — assert so it is caught loudly in a debug build. */
    assert(NULL != p_data);

    bool b_status = (NULL != p_data);

    if (b_status)
    {
        b_status = (0u != len);
    }

    if (b_status)
    {
        /* ... do the real work ... */
    }

    return b_status;
}
```

The `if (b_status)` guard before each later check is what makes the chain correct: it stops a subsequent comparison from *overwriting* a `false` that an earlier check already set. Without the guard, `b_status = (0u != len)` could flip a failed status back to `true`. So: first flag assigned directly from its condition, each subsequent one assigned inside an `if (b_status)` guard.

This runs against the "early return / guard clause" idiom that most modern style guides encourage, so do not refactor toward early returns. The rationale: a single exit point makes it trivial to see every path's cleanup, makes a debugger breakpoint on the return catch all exits, and keeps resource release in one place. Use `b_continue`, `b_status`, or a similarly named flag to gate the later blocks.

Note that booleans are tested directly — `if (b_status)` and `if (!b_status)`, never `if (true == b_status)`. The `b` prefix already marks the variable as a boolean, so an explicit `== true` / `== false` comparison adds nothing and reads as clutter. Yoda comparison (below) applies to literals and constants, *not* to a boolean flag that is already a truth value.

### Asserting pointer parameters

In a **non-static (public) function**, assert that pointer parameters are non-NULL — `assert(NULL != p_data)` — at the top of the function. A public function receives input from callers its author does not control, and a NULL pointer passed by mistake is a *programming* bug; an assert turns it into a loud, immediate failure during development, pointing straight at the offending caller, instead of a silent corruption far downstream.

Two boundaries on the rule:

- **Unless NULL is documented as valid input.** Some parameters legitimately accept NULL — an optional callback, an optional output pointer the caller may not want. Do not assert those; instead handle the NULL case explicitly and document that NULL is permitted.
- **The assert does not replace the `b_status` validation.** An `assert` is a debug-build check — in a release build it typically compiles to nothing. The single-return flow still validates the pointer (`b_status = (NULL != p_data)`) so the release build has a defined, safe path when the unexpected happens. The assert catches the bug in development; the validation keeps the field unit safe. This is "fail loud in development, fail safe in the field" applied to one parameter.

Static (internal) functions can reasonably trust their callers — all of which live in the same file and are written by the same author — so a NULL assert there is optional; use judgment.

## Yoda conditions

For `==` and `!=`, **put the constant or literal on the left.** An accidental single `=` then becomes a compile error instead of a silent assignment bug.

- Correct: `if (0u == usb_tx_len)`, `if (USBD_BUSY == result)`, `if (NULL != p_handle)`
- Wrong:   `if (usb_tx_len == 0u)`, `if (result == USBD_BUSY)`

This applies only to equality and inequality. Relational operators (`<`, `>`, `<=`, `>=`) read naturally with the variable on the left and are left alone.

## Formatting

- **Line length never exceeds 80 characters**, including spaces. Wrap longer lines.
- **Spaces only, never tabs.** Where an indent level is needed, it is **4 spaces**.
- Unsigned literals carry the `u` suffix where they are compared against or assigned to unsigned values — `0u`, `1u`, `0xFFu` — to avoid signed/unsigned comparison surprises.

## Headers, handles, and ISRs

- **Every header has an include guard and an `extern "C"` block**, so the header is safe to include from C++ translation units.
- **No raw `extern` declarations inside `.c` files.** If a symbol must be shared, declare it in a header and `#include` that header. A bare `extern` in a `.c` file hides a dependency; a header include makes it explicit.
- **Resource handles are private to their owning `.c` file.** Do not expose a handle as a global. Expose it only through a getter function — `uart_handle_t *uart_get_handle(void)` — so the owning module controls all access.
- **An ISR handler lives in the same `.c` file that defines the handle it operates on.** Co-locating the ISR with its handle keeps the interrupt logic next to the state it touches, which is exactly the state most likely to need `volatile` and critical-section care.
- **Keep module coupling explicit and light.** Dependencies flow through header includes; avoid cross-coupling where two modules reach into each other. Strive against heavy coupling — it is the thing that makes firmware un-reusable and un-testable.

## `const`-correctness

- **`const` goes after the type** — `uint8_t const *p_data`, not `const uint8_t *p_data`. Read right-to-left this is unambiguous: "`p_data` is a pointer to const `uint8_t`."
- **Inspect every function parameter for `const`-ability.** If a function does not modify what a pointer parameter points at, that parameter is `pointer-to-const`. This documents intent, lets the compiler help, and (for data pointers) signals the function is safe to call on shared or flash-resident data.

## Comments

- **Comment the *why*, not the *what*.** The code already says what it does; a reader can see that. What they cannot recover from the code is the reasoning — why this approach, why this value, why this ordering. Spend comments on the context the next reader (often the author, months later) will be missing.
- **When a function intentionally does nothing, say why.** An empty function body, a deliberately empty `default:` case, a stub that is meant to stay a stub — all read as bugs or oversights unless a comment states the intent. A one-line comment ("/* No deinit needed: peripheral is reset by the bootloader. */") turns "is this finished?" into "this is finished, on purpose."

## File header / attribution blocks

Every `.c` and `.h` file carries an attribution block. Which template applies depends on the file's origin. The templates below use `[Author's name]` as a placeholder and `2026` as the year — substitute the project's actual author name when it is known (from the user, the repo's existing headers, or the `LICENSE` file), and the current year. Keep `[Author's name]` literal only if the author is genuinely unknown.

**Template A — files that originated from a vendor.** The vendor's own Doxygen header block stays untouched. Append this block immediately *after* the closing `*/` of that vendor block:

```
/*
 * Modified by [Author's name], 2026.
 * MIT License — see LICENSE in the project root.
 */
```

**Template B — files authored by the project's author (no vendor block).** Prepend at the very top of the file, before all other content:

```
/**
  ******************************************************************************
  * @file           : filename.c
  * @brief          : One-line description (<= 58 chars so full line <= 80)
  ******************************************************************************
  * [Author's name], 2026. MIT License — see LICENSE in the project root.
  ******************************************************************************
  */
```

If the `@brief` text would push the line past 80 characters (i.e. the brief itself exceeds 58 characters), wrap it onto a continuation line aligned at column 22 — the column where the brief text starts:

```
  * @brief          : First part of the description that wraps
  *                   continuation aligned here
```

**Standalone ownership banner — files with a hand-written header that names neither the vendor nor the project's author.** Prepend this banner so ownership is unambiguous, leaving the existing hand-written header in place below it:

```
/**
  ******************************************************************************
  * [Author's name], 2026. MIT License — see LICENSE in the project root.
  ******************************************************************************
  */
```

The rule of thumb: never overwrite a vendor's or another author's existing block — *append* (Template A) or *prepend* (banner) instead, so provenance is preserved. Only an original file authored from scratch gets the full Template B header.

## Todos

In-code todos use a dated, greppable format so they can be found and aged:

```
// @todo [YYYY-MM-DD] Description
```

If the todo corresponds to an issue in a tracker, include the issue number after the date:

```
// @todo [YYYY-MM-DD] #123 Description
```

When adding a todo on the user's behalf, ask: **"Is there an issue number to associate with this?"** A todo tied to a tracked issue is actionable; an untracked one tends to rot in the source. The date makes a stale todo visible — a `@todo` from two years ago is a different signal than one from last week.

## Workflow: explain before editing

**Always explain a proposed code change before making it, and wait for explicit approval before writing to any file.** The point of this work is for the engineer to learn while building, and a silent edit teaches nothing — it also denies the engineer the chance to catch a wrong assumption before it lands. Describe what will change and why, let the user respond, then edit. This applies to every file modification, not just C style.

## Git commits

- **Do not add a `Co-Authored-By: Claude` trailer** to commit messages. Commit messages stay clean of AI attribution.
- When Claude has contributed to a project, credit belongs in the project's `README.md`, not in the commit history.
