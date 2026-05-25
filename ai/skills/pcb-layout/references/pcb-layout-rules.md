# PCB Layout Rules Reference

Source authority: *The Circuit Designer's Companion* (3rd ed.) — primary reference for grounding, decoupling, EMC, and layout practice. *Practical Electronics for Inventors* (4th ed.) — component behavior context. KiCad 10 documentation. IPC-2221 and IPC-2141 for trace width/impedance baselines. Cross-verify any claim with at least two of these before presenting as settled.

---

## Table of Contents

1. Layer stackup selection
2. Component placement strategy
3. Trace width and spacing
4. Power and ground planes
5. Bypass capacitor placement (layout)
6. High-frequency and clock signal routing
7. Differential pair routing
8. Impedance control
9. Thermal relief and heat management
10. Mixed-signal layout (analog + digital)
11. Design rule setup in KiCad
12. DRC — before sending to fab

---

## 1. Layer stackup selection

**2-layer board:** Minimum viable. Suitable for low-speed digital designs (<10 MHz functional signals), simple power circuitry, or designs where cost dominates. Lacks a continuous ground plane — EMC and signal integrity suffer. If using 2-layer, pour a ground plane on the bottom layer and route signals on top. Keep all return paths short.

**4-layer board:** The practical minimum for any design with an MCU running at >48 MHz, USB, or any analog sensitivity requirement. Standard stackup: Signal | Ground | Power | Signal (top to bottom). This provides:
- A continuous ground reference plane adjacent to every signal layer.
- Controlled impedance (predictable, calculable).
- Reduced EMI from better return current containment.
- A dedicated power plane for low-inductance supply distribution.

Source: *The Circuit Designer's Companion*, PCB layout chapter — ground planes are identified as the single most effective EMC measure available to the board designer.

**When to go 6+ layers:** High-speed interfaces (Ethernet, USB 3.x, PCIe), dense BGA routing, multiple isolated power domains.

**Communicate the choice:** When recommending a stackup change, explain the cost delta and what problem it solves. A 4-layer board typically costs 1.5–2× a 2-layer board at prototype volumes. Name the trade.

---

## 2. Component placement strategy

**Placement before routing.** Routing choices are 80% determined by placement. A poor placement cannot be rescued by clever routing.

**Placement order:**
1. Connectors first — they are fixed by mechanical constraints (connector position on enclosure, cable direction).
2. Power components (regulators, inductors, bulk capacitors) — these define the power distribution geometry.
3. Crystals and oscillators — place close to the MCU's XTAL pins; this is a high-sensitivity location.
4. High-speed ICs (MCU, transceivers) — place for short signal paths to their key interfaces.
5. Supporting passives (bypass caps, filter caps, pull-ups) — place immediately adjacent to their associated IC.
6. Remaining components.

**Keep related groups together:**
- Bypass capacitors within 0.5 mm of the IC power pin they serve (see bypass cap section).
- Crystal and its load capacitors isolated from high-frequency signals.
- Analog signal path components isolated from digital switching.
- Power stage (switching regulator) components in a compact loop to minimize radiated current loops.

**Consider assembly:**
- All SMD components on one side if possible (reduces assembly cost and process complexity).
- Maintain component keepout zones around connectors, mounting holes, and board edge (typically 0.5–1 mm minimum).
- Orient ICs consistently (pin 1 marks in same general direction) to simplify assembly inspection.

---

## 3. Trace width and spacing

**IPC-2221 is the baseline standard** for trace width vs. current capacity. Use it as a starting point; always verify with your fab's capabilities.

**Minimum trace width by fab:** Check your fabrication house's capabilities. Standard PCB fabs: 0.1 mm (4 mil) minimum. Premium fabs: 0.075 mm (3 mil). Never design to the minimum unless forced to.

**Signal traces:** 0.2 mm (8 mil) for general signal routing. Wider if routing in 2-layer with higher current. Narrower only for high-density BGA escape.

**Power traces:** Size to current. IPC-2221 formula for external layers: W = I / (k × ΔT^0.44) where k=0.048 for external copper, ΔT is allowable temperature rise above ambient. As a practical starting point:
- 0.5 A: 0.3 mm (12 mil)
- 1 A: 0.5 mm (20 mil)
- 2 A: 1.0 mm (40 mil)
- 5 A: 2.5 mm (100 mil)
These assume 1 oz copper, 10°C rise. Adjust for actual copper weight and thermal budget.

**Ground and power pours** are always preferred over traces for power distribution — they reduce impedance and provide better thermal dissipation.

**Spacing:** Minimum 0.15 mm (6 mil) for signal traces in a standard fab process. Increase for high-voltage differentials (IPC-2221 creepage/clearance tables). Never route traces under a crystal or oscillator.

**45-degree angles:** Preferred over 90-degree corners for high-frequency signals (90-degree corners have a slight impedance discontinuity). For low-speed signals, this is cosmetic rather than functional — do not spend significant routing time chasing 45-degree angles at the expense of cleaner placement.

---

## 4. Power and ground planes

**Why planes matter (source: *The Circuit Designer's Companion*):** A solid ground plane provides a low-inductance return path for every signal trace routed above it. The return current flows in the ground plane directly beneath the signal trace — the path of least inductance, not least resistance. A split plane, a slot, or a via forcing the return current to detour dramatically increases loop inductance, increasing EMI and cross-coupling.

**Rules for ground planes:**
- Keep the ground plane continuous under all signal layers. Do not split it for analog/digital isolation if it can be avoided — a single-point star connection of analog and digital grounds works better in most mixed-signal designs than a physically split plane.
- Do not route signals across plane splits or plane cuts. If you must cut a plane (to isolate a switching regulator, for example), route all signals associated with that island on the island side of the cut.
- Fill copper pours on all layers (even signal layers) with ground. On signal layers, maintain minimum clearance to all signal traces. This reduces EMI and provides additional thermal mass.

**Power planes:**
- A dedicated power plane (common in 4-layer stackups) provides low-inductance supply distribution to all ICs.
- Segment the power plane by power domain (3.3 V region, 5 V region, analog region) using plane splits. Route supply traces to the correct segment; do not route signals across the splits.
- Bulk decoupling caps at the power entry point; distributed 100 nF caps at each IC (see bypass cap section).

---

## 5. Bypass capacitor placement (layout)

This is the single highest-impact placement decision for a digital design. See `references/schematic-design.md` for value selection; this section covers physical placement.

**The goal:** Minimize the total loop inductance of the bypass capacitor circuit. The loop is: VCC plane → via → trace → capacitor pad → capacitor pad → trace → via → GND plane → (through plane back to IC GND pin). Every millimeter of trace, every via, adds inductance.

**Optimal placement:**
1. Place the 100 nF cap as close to the IC's VCC pin as the courtyard allows — ideally within 0.5 mm.
2. Orient the cap so the VCC pad is closer to the IC's VCC pin than the GND pad.
3. Place the GND via directly adjacent to the cap's GND pad.
4. Place the VCC via or connection to the power plane directly adjacent to the cap's VCC pad.
5. Avoid long traces between the cap and the IC power pin.

**Do not:** Run the VCC supply to the IC first, then branch off to the cap. The cap must be in the path between the supply plane and the IC, not downstream.

**10 µF bulk cap:** Place at the cluster level — one per group of ICs sharing a rail, near the power entry to the cluster. Does not need to be at each IC; it handles slower transients than the 100 nF caps.

**Ferrite bead placement:** The 100 nF decoupling cap for a ferrite-bead-isolated supply goes on the *output* (clean) side of the ferrite bead. The ferrite bead's purpose is to block high-frequency noise from crossing from the dirty to the clean rail; placing the cap on the dirty side couples the noise back through the bead's parasitic capacitance.

---

## 6. High-frequency and clock signal routing

**Crystal oscillator:**
- Route XTAL_IN and XTAL_OUT as short as possible — ideally <5 mm.
- Load capacitors placed at the crystal, not at the MCU.
- Surround the crystal circuit with a ground guard ring connected to the PCB ground plane.
- Keep all other signals (especially high-speed digital) away from the crystal circuit.
- Do not route signal traces under the crystal.
- Source: This guidance is consistent across KiCad application notes and *The Circuit Designer's Companion* oscillator layout sections.

**Clock traces:**
- Minimize via count on clock signals (each via adds inductance and a small reflection).
- Keep clock traces away from sensitive analog inputs and high-impedance nodes.
- Match length to its return path (keep return via close to signal via at layer changes).
- For clocks >100 MHz: treat as a controlled impedance trace (see section 8).

**USB data lines (D+, D-):**
- Differential pair; see section 7.
- Keep away from switching regulators, crystal circuits, and power inductors.
- Place series termination resistors (typically 22–33 Ω for USB FS) as close to the MCU USB pins as possible.
- Reference STMicroelectronics AN4879 (USB PCB guidelines for STM32) for STM32-specific USB layout rules — fetch and cite this document when working on STM32 USB designs.

---

## 7. Differential pair routing

Differential pairs (USB D+/D−, CAN H/L, RS-485 A/B, Ethernet TX+/TX−, etc.) must be routed as matched-length, matched-impedance pairs.

**Rules:**
- Length-match the two traces to within ±50 mil (1.27 mm) for USB FS; tighter for high-speed interfaces.
- Keep the two traces coupled — route them side-by-side with a gap equal to the trace width (or per the impedance calculation — see section 8).
- Avoid inserting vias into one trace but not the other; if a via is needed, via both.
- Avoid routing other signals between the pair — this breaks the differential coupling and increases mode conversion.
- Keep differential pairs away from reference plane discontinuities (slots, cuts).

**KiCad differential pair routing:** Use the Interactive Router's differential pair mode (press 'X' for normal routing; use the Route Differential Pair tool). KiCad will enforce coupling distance and allow length tuning. Set the net class for differential pairs to the correct impedance width and gap before routing.

---

## 8. Impedance control

**When impedance matters:** Any signal above ~100 MHz, or any signal with a rise time short enough that its propagation delay across the board is comparable to the rise time, benefits from controlled impedance routing. Practically: USB, Ethernet, PCIe, HDMI, LVDS, high-speed SPI/QSPI at >50 MHz.

**Microstrip (signal on outer layer, reference plane one layer below):**
- Z₀ ≈ 87 / √(εr + 1.41) × ln(5.98h / (0.8w + t))
- where h = dielectric height, w = trace width, t = trace thickness, εr = dielectric constant.
- For FR4 (εr ≈ 4.3) on a standard 4-layer stackup with 0.18 mm dielectric: 50 Ω target width ≈ 0.35 mm. Verify with your fab's stackup data.

**Stripline (signal on inner layer, reference planes above and below):**
- Lower EMI than microstrip (field contained between planes).
- 50 Ω width is narrower than microstrip for the same dielectric height.

**Use a calculator:** Do not guess impedance trace widths. Use KiCad's PCB Calculator (Calculators → Board Statistics → PCB Characteristic Impedance) or an online microstrip calculator. Cross-check with your fab's impedance guarantee document.

**Order impedance-controlled boards:** When impedance matters, specify "impedance controlled" to your fab, provide the stack-up and target impedance, and let them adjust trace width to achieve the target. This costs a small premium but removes guesswork.

---

## 9. Thermal relief and heat management

**Thermal relief on pads:** By default, KiCad connects pads to pours using thermal relief spokes (a cross pattern). This is correct for hand soldering — it prevents the copper pour from acting as a heat sink and preventing the pad from reaching solder reflow temperature. For reflow assembly, solid connections may be preferred for high-current pads (power, ground of power devices).

**Setting thermal relief:** In KiCad, the thermal relief behavior is set per-pad in pad properties, or globally in the net class / pad class settings. Review this setting for power components before sending to fab.

**Heat-generating components:**
- Power regulators, high-current switches, motor drivers: place these at the edge of the board or in areas with airflow.
- Exposed-pad parts (QFN, DFN regulators): the exposed pad must be soldered to a pad with sufficient copper area and vias to the inner plane for heat spreading. The via array specified in the datasheet's recommended land pattern is the minimum — more vias reduce thermal resistance.
- Do not place heat-sensitive components (precision voltage references, oscillators, analog signal chain) near heat-generating components.

**Derating for temperature:** Any component operating near its maximum rated current or power at high ambient temperature requires derating. Source: *Practical Electronics for Inventors*, Chapter 4 (semiconductor thermal limits). For transistors and diodes, thermal runaway begins when junction temperature approaches 85–150°C depending on device type. Design for ≥20°C margin below maximum rated junction temperature under worst-case ambient.

---

## 10. Mixed-signal layout (analog + digital)

Mixed-signal designs (ADC inputs, DAC outputs, precision references, sensor interfaces coexisting with a digital MCU) require discipline in partitioning, or the digital switching noise will contaminate the analog measurement.

**Partitioning principle (source: *The Circuit Designer's Companion*, mixed-signal section):**
- Separate the analog and digital circuit areas physically on the board.
- Use a single continuous ground plane rather than a split plane; the analog circuits' return currents will find their own low-inductance path back to the supply without a forced split, provided the components are grouped correctly.
- Route analog signals away from digital signals; never run an analog trace parallel to a digital trace for more than a few millimeters.
- Place the ADC/DAC reference circuit (voltage reference, filter caps) on the analog side, close to the VREF pin.

**Supply partitioning:**
- A ferrite bead between the digital VCC rail and the analog AVCC/VREF supply provides high-frequency isolation.
- The ferrite bead is placed in the supply path; the decoupling caps are on the analog (clean) side of the bead.
- Star ground connection: the AGND and DGND nets connect at a single point, typically at the power entry to the board (where the main supply decoupling caps are). This prevents digital return currents from flowing through the analog ground.

**Practical check:** After placement, trace the return path of every high-speed digital signal from its driver to its destination and back through the ground plane. If that return path passes under or through the analog signal area, rearrange until it does not.

---

## 11. Design rule setup in KiCad

Before routing, configure the Design Rules (File → Board Setup → Constraints and Net Classes):

**Minimum constraints (adjust to fab capabilities):**
- Minimum trace width: 0.15 mm (6 mil) — confirm with fab
- Minimum clearance: 0.15 mm (6 mil) — confirm with fab
- Minimum via drill: 0.2 mm — confirm with fab (blind/buried vias have different minimums)
- Minimum via annular ring: 0.15 mm
- Minimum hole-to-copper: 0.25 mm

**Net classes:** Define at minimum:
- `Default` — general signal traces, 0.2 mm width, 0.15 mm clearance
- `Power` — power traces, 0.5 mm or wider, 0.2 mm clearance
- `USB_DP` and `USB_DM` (or a `USB_HS` net class) — 0.35 mm (or impedance-calculated width), 0.15 mm clearance, matched length constraint
- `CAN_H`, `CAN_L`, `RS485_A`, `RS485_B` as needed for differential pairs

Assign nets to net classes via the Net Classes dialog or by net name prefix rules.

**DRC before fab:** Run DRC (Inspect → Design Rules Checker) and resolve all errors before generating Gerbers. Warnings may be acceptable (e.g., silkscreen outside board edge if intentional); errors are not.

---

## 12. DRC — before sending to fab

**Mandatory DRC checks before Gerber generation:**
- [ ] Zero unresolved DRC errors
- [ ] Courtyard violations: zero overlaps
- [ ] Silkscreen overlaps: review, clear off pads
- [ ] Net inspector: confirm all expected nets exist, no single-pin nets unless intentional (test points, antenna feed)
- [ ] 3D viewer: visual sanity check of board with all components — obvious orientation errors and missing parts are visible here
- [ ] Fab-specific DRC profile: load your fab's DRC rules file if they provide one

**Before sending:**
1. Generate Gerbers: File → Fabrication Outputs → Gerbers. Include all copper layers, silkscreen, paste, mask, board outline (Edge.Cuts), and drill file.
2. Verify Gerbers in a Gerber viewer (KiCad's built-in Gerber Viewer, or Gerber Viewer online tool) before submitting to fab.
3. Generate pick-and-place (CPL) and BOM files for assembly.
4. Re-verify Digi-Key PNs against live stock one final time.

**Fab communication:** State the stackup, copper weight, surface finish (HASL, ENIG, OSP), color, controlled impedance requirements (if any), and quantity. Do not assume defaults — defaults vary by fab.
