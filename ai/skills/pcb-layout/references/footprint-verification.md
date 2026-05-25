# Footprint Verification Reference

**This procedure is mandatory for every component on every board, regardless of footprint source.**

Source authority: `project_library_and_footprint_instruction.md` (project policy), manufacturer datasheets (ground truth for dimensions), IPC-7351 land pattern standards (industry baseline), KiCad 10 footprint editor documentation.

---

## Table of Contents

1. Why footprint verification cannot be skipped
2. Verification workflow (step by step)
3. What to check: dimensional checklist
4. Exposed thermal pad specifics
5. KiCad footprint editor workflow
6. Building a hand-verified footprint
7. Common failure modes

---

## 1. Why footprint verification cannot be skipped

The `digikey-kicad-library` is explicitly unmaintained — its contributors can no longer maintain it, and the installation instructions still reference KiCad 5. An atomic entry (one symbol → one footprint → one Digi-Key PN) does not announce when the footprint goes stale. It silently carries the wrong land pattern onto the board.

KiCad built-in footprints are better maintained but still represent a snapshot of IPC-7351 recommendations at time of authorship. Manufacturers sometimes deviate from IPC standards in their datasheet-recommended land patterns for process or reliability reasons.

**The cost of getting it wrong:** A wrong footprint is discovered at best during DRC (if the courtyard is obviously wrong), more likely during assembly quote (when the contract manufacturer spots it), most expensively after the boards come back from fab — at which point the entire board spin cost is sunk.

**The cost of getting it right:** 5–15 minutes per part, done once per part per project.

---

## 2. Verification workflow (step by step)

**Step 1 — Obtain the current datasheet.**
- Go to the manufacturer's website (not Digi-Key's datasheet redirect, which may cache an old revision).
- Confirm you have the most recent revision. Check the footer/header revision letter and date.
- For Digi-Key atomic parts: the embedded datasheet link is a starting point only — verify it is current.

**Step 2 — Find the package drawing and recommended land pattern.**
- Look for a section titled "Package," "Mechanical," "Package Dimensions," or "Recommended Land Pattern / PCB Footprint."
- IPC-7351 land patterns and manufacturer-recommended land patterns often differ; use the **manufacturer-recommended** one for this project (it reflects the manufacturer's assembly and reliability testing).
- If the datasheet provides multiple land patterns (IPC-A, IPC-B, IPC-C, or density levels), select the one appropriate for the assembly process and density.

**Step 3 — Record the key dimensions.**
Document these before opening KiCad. Working from memory leads to mistakes.

| Dimension | Datasheet value | KiCad footprint value | Match? |
|---|---|---|---|
| Pad count | | | |
| Pad pitch (center-to-center) | | | |
| Pad width | | | |
| Pad length (toe-to-heel) | | | |
| Body width | | | |
| Body length | | | |
| Courtyard clearance | | | |
| Pin 1 location | | | |
| Exposed pad size (if any) | | | |
| Thermal pad relief pattern | | | |

**Step 4 — Open the footprint in KiCad and measure.**
- Open Footprint Editor.
- Select the footprint in question.
- Use the measurement tool or examine pad properties to extract the dimensions.
- Compare to your recorded datasheet values.

**Step 5 — Document the result.**
If the footprint matches: note "verified against [Manufacturer] datasheet Rev [X], [date]" in the component properties or a project design note.
If it does not match: correct the footprint (see section 5) and document the correction.

---

## 3. What to check: dimensional checklist

### Pad count and numbering
- Count pads in the KiCad footprint. Count pins in the datasheet pinout. They must match.
- Verify pad *numbers* match datasheet pin numbers — not just count. A misnumbered pad will mis-connect the netlist.
- For ICs in QFP/QFN packages: confirm the numbering direction (CCW from pin 1 is standard, but confirm).

### Pad pitch
- Pitch is center-to-center distance between adjacent pads.
- Measure in KiCad between two adjacent pads.
- Common pitches: 2.54 mm (0.1"), 1.27 mm (0.05"), 0.8 mm, 0.65 mm, 0.5 mm, 0.4 mm.
- A 0.65 mm footprint used for a 0.5 mm part = 100% assembly failure.

### Pad dimensions
- Pad width (parallel to the row of pads).
- Pad length (perpendicular to the row — the "extension" past the body, the toe).
- IPC-7351 specifies minimum toe, heel, and side extensions based on land pattern density level. Manufacturer-recommended patterns may differ and are preferred.

### Courtyard
- The courtyard (Cu.Courtyard layer in KiCad) defines the component's exclusive territory on the board — no other component's courtyard may overlap.
- It should enclose the component body plus any paste/solder extensions, with a minimum clearance (typically 0.25 mm, configurable per project DRC rules).
- An incorrectly sized courtyard will pass DRC but allow physically impossible component placements.

### Pin 1 location and orientation
- Locate pin 1 on the datasheet package drawing (typically marked with a dot, chamfer, or bar).
- Confirm it corresponds to pad 1 in the KiCad footprint.
- The footprint's silkscreen layer (F.SilkS / B.SilkS) should include a pin 1 indicator that is visible after assembly.
- A reversed or rotated footprint is the most common cause of a board that is otherwise correct but electrically backwards.

---

## 4. Exposed thermal pad specifics

Parts with an exposed pad (QFN, DFN, LGA, some power transistors and regulators — e.g., LMR51430, ULN2803A wide-body) require special attention.

**What to check:**
- The exposed pad size in the KiCad footprint must match the datasheet's recommended land size — not just the pad size listed in the package mechanical drawing (which is the metal dimension, not the land recommendation).
- The paste layer opening for the exposed pad — the datasheet often specifies a segmented or reduced paste aperture (e.g., 50–80% coverage) to prevent pad floating during reflow. Verify the paste layer in the KiCad footprint matches.
- Via stitching to the thermal plane: the datasheet recommended land pattern often specifies a via array through the thermal pad to a power or thermal plane below. Confirm whether the footprint includes these vias or whether they are added during layout.

**Why it matters (source: *The Circuit Designer's Companion*, thermal management sections):** An IC's junction temperature is determined by the thermal resistance from junction to board (θ_JB) in series with board-to-ambient. The exposed pad is the primary thermal path. A footprint that omits it or sizes it incorrectly eliminates the primary heat escape route, pushing the device toward thermal shutdown or premature failure.

---

## 5. KiCad footprint editor workflow

**Opening a footprint for inspection:**
1. In the PCB editor: Right-click a placed component → Open in Footprint Editor.
2. Or: Tools → Footprint Editor → File → Open Footprint (browse library).

**Measuring pad positions:**
1. Click a pad → Properties (E key).
2. Note X, Y center position and pad size (W × H).
3. Compute pitch: X-center of pad N+1 minus X-center of pad N.
4. Compare to datasheet.

**Editing a footprint (when correction is needed):**
1. If the footprint is from a system library: **do not edit the system library copy.** Duplicate the footprint to a project-local library first (File → Save Copy As → project library).
2. Edit the project-local copy.
3. Update the component in the PCB to use the corrected project-local footprint.
4. Document the correction in the project library's README or in the footprint's Description field.

---

## 6. Building a hand-verified footprint

When no library footprint exists or the library footprint is structurally wrong (wrong pad count, wrong pitch), build from scratch.

**Workflow:**
1. Open Footprint Editor → New Footprint.
2. Name it: `<Manufacturer>_<PartNumber>_<Package>` (e.g., `TI_LMR51430ADDA_WSON-8`).
3. Enter all pad positions by datasheet dimension — do not eyeball. Use the pad properties dialog; enter exact X, Y, W, H values.
4. Draw the component body outline on the F.Fab layer using datasheet body dimensions.
5. Draw the courtyard on F.Courtyard: body outline + 0.25 mm minimum clearance (or per DRC rules).
6. Draw the silkscreen on F.SilkS: a reduced body outline that does not overlap pads (silkscreen over a pad causes solderability issues).
7. Add a pin 1 indicator on F.SilkS (small arrow, dot, or chamfer mark).
8. Place a reference designator (`REF**`) on F.Fab and a value field on F.Fab.
9. Save to the project-local library.
10. Fill in the Description field: "Built to [Manufacturer] [PN] datasheet Rev [X], [date], verified by [name]."

**Sanity check before use:**
- Place the new footprint on a blank PCB and use the 3D viewer to confirm the body and pad positions look right.
- Print 1:1 on paper and lay the actual component on the printout to verify pad pitch physically, if the component is available.

---

## 7. Common failure modes

| Failure | How it manifests | Prevention |
|---|---|---|
| Wrong pad pitch | Component pads overhang or miss lands; cannot solder | Always measure pitch from datasheet and KiCad footprint |
| Reversed pin 1 | Board assembled backwards; device draws excess current or fails silently | Confirm pin 1 mark in footprint matches datasheet; add silkscreen indicator |
| Missing exposed pad | IC overheats; thermal shutdown or reduced lifetime | Check datasheet for exposed pad requirement; verify footprint has thermal pad |
| Wrong exposed pad size | Pad floats during reflow; thermal performance degraded | Use datasheet's recommended land size, not mechanical pad size |
| Stale Digi-Key footprint | Wrong land pattern silently fabricated | Verify every Digi-Key footprint against current datasheet before routing |
| Courtyard too small | DRC passes but components physically collide | Courtyard must enclose body + paste extension + clearance |
| Numbering rotated | Netlist connects to wrong pins | Verify CCW pin numbering from pin 1 for every IC package |
