# Passive Components Reference

Source of truth: **ch2-theory.pdf** (primary). Digi-Key Resistor/Capacitor/Inductor eBooks (secondary).

---

## Table of Contents

1. [Resistors](#1-resistors)
2. [Capacitors](#2-capacitors)
3. [Inductors](#3-inductors)

---

## 1. Resistors

### What they do

Limit current, divide voltage, set time constants, convert current to voltage, set gain in amplifier stages. The most basic passive element.

### Key parameters

| Parameter | What it means | Practical note |
|-----------|-------------|----------------|
| Resistance (Ω) | Opposition to current | Pick from standard E-series (E24, E96) |
| Tolerance (%) | Max deviation from nominal | ±1% (metal film) for precision; ±5% (carbon film) for general use |
| Power rating (W) | Max continuous dissipation | Derate to 50%. Common: 1/8 W, 1/4 W, 1/2 W, 1 W |
| TCR (ppm/°C) | Resistance drift per degree | Metal film: ±50–100 ppm/°C. Wirewound: <10 ppm/°C |
| Voltage rating | Max V across the resistor | Often the hidden failure mode for high-Z circuits |

### Types

- **Carbon film** — cheap, ±5%, adequate for non-critical applications.
- **Metal film** — ±1%, low TCR, low noise, preferred for analog and precision work. The default choice.
- **Wirewound** — very low TCR, high power, but has significant inductance — avoid in RF and switching circuits.
- **SMD (thick film)** — standard for PCB work. 0402 and 0603 cover most analog needs.

### Parasitics (when they bite)

Every resistor has lead/pad inductance and stray capacitance. For resistor values above 1 MΩ, stray capacitance (a few pF from PCB traces) begins to matter at audio frequencies. For wirewound types, inductance matters above a few kHz.

### Voltage divider design

`V_out = V_in × R2 / (R1 + R2)`

**Load interaction:** If a load R_L is placed at V_out, the effective lower resistance becomes `R2 || R_L`. For the divider to be accurate, `R_L >> R2` — rule of thumb: R_L ≥ 10 × R2.

**Choosing divider values:** Lower resistance = stiffer divider (less load sensitivity, more quiescent current). Higher resistance = more efficient but sensitive to load and stray capacitance. Typical: 1 kΩ–100 kΩ range for most analog dividers.

### Pull-up / Pull-down

- **Pull-up:** Connects signal to V+ through R. When output is high-Z, line sits high.
- **Pull-down:** Connects signal to GND through R. When output is high-Z, line sits low.

**Sizing:** Too low → wastes current and loads the driver. Too high → slow rise time due to line capacitance (RC time constant). Common: 4.7 kΩ–10 kΩ for I²C; 1 kΩ–10 kΩ for GPIO.

---

## 2. Capacitors

### What they do

Store charge, block DC while passing AC, filter noise, set time constants, decouple power supplies, provide charge reservoirs for transient current demands.

### The key equation

`Q = C × V`  (charge stored)  
`I = C × dV/dt`  (current through a capacitor = C times rate of voltage change)

**Implication of I = C·dV/dt:**
- You cannot instantaneously change the voltage across a capacitor (it would require infinite current).
- A capacitor holds voltage steady under transient current demand — this is why they decouple power supplies.

### Key parameters

| Parameter | What it means | Practical note |
|-----------|-------------|----------------|
| Capacitance (F) | Charge storage per volt | Common: pF (RF), nF (coupling/filter), µF (decoupling/bulk) |
| Voltage rating | Max working voltage | Derate ceramic to 50% due to DC bias derating |
| Dielectric type | Affects stability, ESR, Ceff | See types below |
| ESR (Ω) | Equivalent series resistance | Key for decoupling and power supplies |
| ESL (H) | Equivalent series inductance | Kills high-frequency decoupling performance |
| Temperature coefficient | Capacitance drift vs. temp | C0G = stable; X7R = ±15%; Y5V = ±80% (avoid for precision) |

### Dielectric types (critical selection info)

| Type | Capacitance range | Stability | Best use |
|------|------------------|-----------|----------|
| C0G (NP0) | pF–few nF | Excellent, ~0 ppm/°C | RF, precision timing, filters |
| X7R | nF–tens of µF | ±15% over temp + DC bias | General decoupling, coupling |
| X5R | nF–hundreds of µF | ±15%, narrower temp range | Bulk decoupling |
| Y5V / Z5U | µF range | ±80%, strong DC bias derating | Avoid in signal paths |
| Electrolytic (Al) | µF–mF | Poor frequency, polarized | Bulk energy storage, power supply |
| Tantalum | µF range | Better ESR than Al electrolytic | Bulk, care: flammable on reverse polarity |
| Film (polyester, polypropylene) | nF–µF | Excellent, non-polarized | Audio coupling, precision filters |

**DC bias derating (ceramic):** X7R/X5R ceramics lose capacitance under DC bias — sometimes 50–70% at rated voltage. A "10 µF" X7R at its rated voltage may only deliver 3–5 µF. Always check the datasheet's capacitance vs. voltage curve.

### Bypass / Decoupling

Bypass capacitors keep the local power supply voltage stable when an IC draws transient current. The cap provides instantaneous charge before the supply rails can respond.

**Why multiple values?** Each capacitor type has a self-resonant frequency (SRF). Below SRF: capacitive (works). Above SRF: inductive (doesn't work). Placing a 100 nF + 10 µF in parallel covers a wider frequency range.

**Placement rule:** Place bypass caps as close as possible to the IC power pin. Every mm of trace adds inductance that reduces effectiveness.

**Typical stack:**
- 100 nF X7R ceramic — high-frequency bypass, per power pin
- 10 µF X5R ceramic or electrolytic — mid-frequency bulk
- 47–470 µF electrolytic — low-frequency bulk at the supply entry

### AC Coupling (DC Blocking)

A series capacitor blocks DC, passes AC. Cutoff frequency:  
`f_c = 1 / (2π × R_load × C)`

For audio coupling between 20 Hz–20 kHz, with 10 kΩ load: C ≥ 1/(2π × 10k × 20) ≈ **800 nF → use 1 µF film**.

Use film or C0G/X7R caps for signal-path coupling (not electrolytic — they add distortion and have polarity constraints).

### RC Time Constant

`τ = R × C`  (seconds)

Time to charge to ~63.2% of final voltage. Time to reach 99% ≈ 5τ.

**Applications:** Debouncing, delays, reset circuits, envelope followers, simple low-pass filters.

---

## 3. Inductors

### What they do

Store energy in a magnetic field, oppose changes in current, block AC while passing DC (dual of capacitor). Key in filters, switching power supplies, RF circuits, and EMI suppression.

### The key equation

`V = L × dI/dt`  (voltage across inductor = L times rate of current change)

**Implication:** You cannot instantaneously change the current through an inductor. It will generate whatever voltage is necessary to maintain current continuity — this is flyback voltage, and it kills transistors if you don't manage it.

### Key parameters

| Parameter | What it means | Practical note |
|-----------|-------------|----------------|
| Inductance (H) | Energy storage per current² | Common: nH (RF), µH (switching supplies), mH (audio filters) |
| DCR (Ω) | DC winding resistance | Power loss and voltage drop at DC |
| Saturation current (A) | Current where inductance drops significantly | Size for max current + margin |
| Self-resonant frequency (SRF) | Frequency where inductor becomes capacitive | Use well below SRF |
| Q factor | Ratio of energy stored to energy lost | Higher Q = better filter performance |

### Parasitics

**Winding capacitance** causes self-resonance. Above the SRF, the part behaves capacitively — it no longer blocks AC. RF chokes and small SMD inductors have SRF in the MHz–GHz range; check the datasheet.

**DCR** causes a voltage drop and resistive heating: `V_drop = I × DCR`, `P_loss = I² × DCR`.

### Common applications

- **Power supply filtering (series inductor):** Passes DC, blocks switching noise. Forms LC filters with output capacitors.
- **Flyback protection:** A diode across an inductive load (motor, relay coil) clamps flyback voltage. Without it, `V = L × dI/dt` can spike to hundreds of volts on switch-off.
- **EMI suppression (ferrite bead):** A lossy inductor that absorbs HF noise by converting it to heat. Impedance specified at a frequency (e.g., 100 Ω @ 100 MHz). Not a lossless inductor — don't use in resonant circuits.
- **RF tuning (tank circuit):** LC resonance, `f_0 = 1 / (2π√(LC))`.

### Saturation warning

When inductor current exceeds the saturation rating, inductance drops sharply (sometimes 30–50% at I_sat). In a switching supply, this means the inductor can no longer limit current — catastrophic if not designed for. Always choose I_sat > maximum peak current.
