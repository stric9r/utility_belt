# Schematic Design Reference

Source: *The Circuit Designer's Companion* (3rd ed.), *Practical Electronics for Inventors* (4th ed.), KiCad 10 documentation, and manufacturer application notes. Cross-reference at least two sources before presenting any claim as settled.

---

## Table of Contents

1. Schematic conventions and readability
2. Power architecture and net naming
3. Symbol selection (KiCad library priority)
4. Decoupling and bypass capacitor philosophy
5. ERC — common errors and resolutions
6. Component selection and BOM discipline
7. KiCad schematic workflow notes

---

## 1. Schematic conventions and readability

A schematic is a communication document first, a netlist second. It should be legible to someone unfamiliar with the design who needs to debug it at 2 a.m.

**Signal flow convention:** Inputs enter from the left, outputs exit to the right. Power enters from the top, ground returns at the bottom. This is not enforced by KiCad but is a strong readability convention documented in most hardware design style guides and reinforced by *The Circuit Designer's Companion*.

**Net labels vs. wires:** Use net labels (not long stretching wires) for signals that cross sheet boundaries or jump more than a few components. Dangling wires are ERC errors; every net end must terminate at a component pin, a net label, a power symbol, or a no-connect flag.

**Hierarchical sheets:** For complex designs, use hierarchical sheets with explicit hierarchical pins. Name sheets by function (e.g., `Power_Supply`, `MCU_Core`, `IO_Interface`). Keep the root sheet a block diagram, not a sea of components.

**Reference designator discipline:**
- Resistors: R1, R2…
- Capacitors: C1, C2… (use C for all; distinguish MLCC, electrolytic, film in the value/footprint field)
- Inductors: L1, L2…
- ICs: U1, U2…
- Connectors: J1, J2…
- Transistors: Q1, Q2…
- Diodes: D1, D2… (use D for all; distinguish zener, schottky, TVS in the value field)
- Ferrite beads: FB1, FB2…
- Fuses: F1, F2…
- Crystals/oscillators: Y1, Y2…
- Test points: TP1, TP2…

Annotate after the schematic is structurally stable, not continuously during editing — mid-design re-annotation causes ref-des collisions.

**Value field discipline:** The value field must be unambiguous and match what is on the BOM. "10k" is acceptable; "10kohm 1% 0402" is better. Passive values include tolerance and package when space allows.

---

## 2. Power architecture and net naming

**Name power nets explicitly.** Do not leave power rails as anonymous wires. Use KiCad power symbols (PWR_FLAG, VCC, GND, +3V3, +5V, VBUS, etc.) or define your own. Net names are the contract between schematic and layout.

**PWR_FLAG placement:** KiCad ERC requires a PWR_FLAG at every power source that is not driven by a power pin. Place one on each power rail where it enters the schematic from an external supply or regulator output. Without it, ERC will flag "power pin not driven."

**Separation of power domains:** Label analog and digital ground planes differently if they will be physically separated on the board (AGND, DGND). Connect them at a single star point near the power entry. This is a fundamental EMC practice reinforced by *The Circuit Designer's Companion* (Chapter on grounding and decoupling).

**Rail naming convention:**
- `+3V3` — 3.3 V digital
- `+3V3_ANA` or `AVDD` — 3.3 V analog
- `+5V` — 5 V rail
- `VBUS` — USB 5 V before any protection
- `GND` — digital ground return
- `AGND` — analog ground return
- `SHIELD` — chassis or cable shield

Keep these consistent across all sheets. A name mismatch silently creates a disconnected net.

---

## 3. Symbol selection (KiCad library priority)

Per `project_library_and_footprint_instruction.md`:

**Step 1 — KiCad 10 built-in libraries.** Search here first. For generic passives (R, C, L), use the generic symbols (Resistor, Capacitor_*) and assign footprint separately. For logic and well-known ICs (74HC595, common op-amps, standard regulators), the KiCad symbol library is well-maintained and peer-reviewed.

**Step 2 — Digi-Key libraries.** Use when a part is genuinely absent from KiCad built-ins. The Digi-Key atomic symbol hard-binds a symbol to a footprint and a specific Digi-Key PN. The symbol and embedded metadata are useful; the footprint is *unverified until checked against the datasheet* (see `footprint-verification.md`).

Installation: Clone `Digi-Key/digikey-kicad-library` and `Digi-Key/digikey-partner-kicad-library`. Add their symbol and footprint folders via Preferences → Manage Symbol Libraries / Manage Footprint Libraries. Expect KiCad to migrate the KiCad 5 format on first load — this is one-way; keep the original clone untouched as a reference.

**Step 3 — Hand-built symbol.** Last resort. Build to the datasheet pin map. Do not invent pin numbers; verify against the datasheet pinout diagram and functional description.

---

## 4. Decoupling and bypass capacitor philosophy

This section draws primarily from *The Circuit Designer's Companion*, the decoupling and power-supply distribution chapters, cross-referenced with general EMC best-practice literature.

**Why decoupling fails:** A bypass capacitor that is not placed close to the IC's power pin, or that has a long loop back to the ground pin, has a series inductance that defeats its purpose at the frequencies where the IC needs it most. The capacitor's impedance at frequency is dominated by ESL (equivalent series inductance) of the pads, vias, and traces, not by its capacitance.

**Placement rule:** Place the decoupling capacitor as close as possible to the IC's VCC and GND pins, on the same side of the board. The via to the power plane should be adjacent to the cap pad, not adjacent to the IC pad. Short, wide traces between cap and IC power pin.

**Value selection:**
- 100 nF (0.1 µF) MLCC X5R/X7R for high-frequency bypassing — covers the 1 MHz–100 MHz range where digital ICs switch.
- 10 µF MLCC or tantalum for bulk charge reservoir — handles lower-frequency load transients.
- One 100 nF per IC power pin; one 10 µF per power domain at the regulator output and at the load cluster.
- For high-speed ICs with multiple VCC pins (e.g., FPGAs, MCUs with separate AVDD), every VCC pin gets its own 100 nF cap.

**Ferrite bead usage:** A ferrite bead in series with the supply (VBUS → FB → VCC) isolates an analog or noise-sensitive supply from the digital rail. Place the decoupling cap on the *output* side of the ferrite bead (the clean side), not between the bead and the dirty supply. Placing it on the input side defeats the isolation.

**Crystal oscillator:** The load capacitors for a crystal must be referenced to the ground plane directly beneath the crystal, with short traces. Do not route high-frequency signals under or near the crystal. The layout around a crystal oscillator is as important as the component selection. Source: *The Circuit Designer's Companion*, oscillator section.

---

## 5. ERC — common errors and resolutions

| ERC error | Likely cause | Resolution |
|---|---|---|
| Power pin not driven | Missing PWR_FLAG | Add PWR_FLAG to rail |
| Pin unconnected | Floating pin with no no-connect | Add no-connect flag (X) or connect to appropriate rail |
| Conflicting pin types | Output driving output | Check for short; use net label to differentiate nets |
| Net has only one pin | Dangling wire or missing connection | Complete the connection or add no-connect |
| Duplicate reference designator | Re-annotation collision | Re-annotate (Tools → Annotate Schematic) |

**Discipline:** Resolve all ERC errors before proceeding to layout. An ERC-clean schematic is the contract; the netlist is generated from it. An error allowed to persist is a hidden assumption.

---

## 6. Component selection and BOM discipline

**Digi-Key is the single sourcing channel.** Every BOM line resolves to a current, in-stock Digi-Key part number before the board goes to fab.

**Part selection checklist:**
1. Confirm the Digi-Key PN against live Digi-Key stock — library metadata can be stale or point to an NRND (Not Recommended for New Designs) part.
2. Check part status: Active, NRND, Obsolete. Never use Obsolete. Use NRND only if no active replacement exists, document the risk.
3. Pull the current datasheet (not a library-cached copy). Verify that the schematic symbol pin assignment matches the current datasheet.
4. Confirm package and footprint against the current datasheet (see `footprint-verification.md`).
5. Confirm operating conditions (voltage range, temperature range, max current) against system requirements.

**For passives:** Specify resistance, capacitance, inductance value; tolerance; voltage/current rating; package (0402, 0603, 0805, etc.); dielectric or core material where relevant (X7R, NP0 for caps; ferrite grade for inductors).

**For semiconductors:** Specify part number completely (not just generic type). "NPN transistor" is not a BOM line — "2N2222A, TO-92, Digi-Key PN XXX" is.

**For connectors:** Specify mating connector PN. A connector without a known mating part is an incomplete design.

---

## 7. KiCad schematic workflow notes

**Starting a new design:**
1. File → New Project. Name it, give it a directory.
2. Open the schematic (`.kicad_sch`) from Project Manager.
3. Set Page Settings (title, revision, company name).
4. Place power symbols first (define the rails). This forces you to think about power architecture before component placement.

**Net inspector:** Use Inspect → Net Inspector to verify that net names resolve as expected. It is easy to create a slightly misspelled net label that creates a disconnected net silently.

**Footprint assignment:** Assign footprints via the Symbol Properties dialog or bulk via Tools → Edit Symbol Fields. For Digi-Key atomic symbols, the footprint is pre-assigned — verify it before accepting it (see `footprint-verification.md`).

**Generating the netlist:** File → Export → Netlist. This is the contract passed to the layout editor. Re-generate it whenever the schematic changes.

**Back-annotation:** After layout is complete and ref-des have been shifted for readability, use the PCB editor's back-annotation to sync ref-des positions back to the schematic. Do not move ref-des in the schematic by hand after layout has started without re-importing to PCB.

**KiCad S-expression format:** When reading or writing `.kicad_sch` files programmatically, the canonical spec is at https://dev-docs.kicad.org/en/file-formats/sexpr-schematic/index.html. Fetch and read the relevant section rather than guessing token semantics.
