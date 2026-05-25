# Circuit Theory Reference

Source of truth: **ch2-theory.pdf** (primary), *Practical Electronics for Inventors* 4th ed. (secondary).

---

## Table of Contents

1. [Charge, Current, and Voltage](#1-charge-current-and-voltage)
2. [Resistance and Ohm's Law](#2-resistance-and-ohms-law)
3. [Power and Energy](#3-power-and-energy)
4. [Series and Parallel Circuits](#4-series-and-parallel-circuits)
5. [Kirchhoff's Laws](#5-kirchhoffs-laws)
6. [Thevenin and Norton Equivalents](#6-thevenin-and-norton-equivalents)
7. [AC Fundamentals](#7-ac-fundamentals)
8. [Impedance and Phasors](#8-impedance-and-phasors)
9. [Superposition](#9-superposition)

---

## 1. Charge, Current, and Voltage

**Charge (Q)** — the fundamental quantity. Measured in Coulombs (C). One electron carries 1.602 × 10⁻¹⁹ C.

**Current (I)** — the rate of charge flow.  
`I = dQ/dt`  
Units: Amperes (A). 1 A = 1 C/s.  
Convention: current flows from + to − (conventional current), opposite to electron flow.

**Voltage (V)** — the energy per unit charge required to move a charge between two points. Aka "potential difference."  
`V = dW/dQ`  
Units: Volts (V). 1 V = 1 J/C.  
Voltage is always *between two points* — "voltage at node X" means "voltage from node X to ground."

**Why this matters:** Voltage doesn't flow; current flows. Voltage is the pressure; current is the flow. A wire with no resistance has current flowing through it with zero voltage drop across it — both things are true simultaneously.

---

## 2. Resistance and Ohm's Law

**Resistance (R)** — opposition to current flow.  
Units: Ohms (Ω).

**Ohm's Law:**  
`V = I × R`  
Equivalently: `I = V/R` and `R = V/I`

**Three flavors of the same equation:**
| Find | Formula | Use when |
|------|---------|----------|
| Voltage | V = IR | Know current and resistance |
| Current | I = V/R | Know voltage and resistance |
| Resistance | R = V/I | Measuring voltage/current |

**Linearity:** Ohm's law holds for linear (resistive) elements. Diodes, transistors, and other nonlinear devices don't follow it directly — but you can still apply V = IR locally around an operating point.

**Resistivity (ρ):** `R = ρL/A` where L is conductor length and A is cross-section area. This is why longer, thinner traces have more resistance than short, fat ones. Copper: ρ ≈ 1.7 × 10⁻⁸ Ω·m.

---

## 3. Power and Energy

**Power:**  
`P = V × I`  
`P = I²R` (substitute V = IR)  
`P = V²/R` (substitute I = V/R)  
Units: Watts (W).

**Energy:**  
`W = P × t`  
Units: Joules (J). 1 Wh = 3600 J.

**Practical rule:** A resistor dissipates power as heat. If you're pushing 100 mA through a 10 Ω resistor:
- Voltage drop: V = 0.1 × 10 = 1 V
- Power: P = 0.1² × 10 = **100 mW**
- Use at minimum a 1/8 W resistor. Use 1/4 W for margin.

**Power rating headroom:** Derate to 50% of rated power in normal operation. A 1/4 W resistor should dissipate no more than ~125 mW continuously in a real circuit (thermal and reliability reasons).

---

## 4. Series and Parallel Circuits

### Series

Components in series share the same current. Voltages add.

**Resistors in series:**  
`R_total = R1 + R2 + R3 + ...`

**Voltage divider** (two resistors in series from V+ to GND):  
`V_out = V_in × R2 / (R1 + R2)`

**When to use:** Setting a bias voltage, scaling a sensor output, setting a threshold. The load connected to V_out must be much higher impedance than R2 or it disturbs the ratio.

### Parallel

Components in parallel share the same voltage. Currents add.

**Resistors in parallel:**  
`1/R_total = 1/R1 + 1/R2 + ...`

Two resistors: `R_total = (R1 × R2) / (R1 + R2)` — the "product over sum" shortcut.

**Key insight:** Parallel resistance is always less than the smallest individual resistor.

**Capacitors in parallel:** Capacitances add: `C_total = C1 + C2 + ...`  
Capacitors in series: reciprocal adds (like parallel resistors).

**Inductors in series:** Inductances add (like series resistors).  
Inductors in parallel: reciprocal adds.

---

## 5. Kirchhoff's Laws

### Kirchhoff's Voltage Law (KVL)

**The sum of all voltages around any closed loop = 0.**

Sign convention: going around the loop, a voltage rise is positive, a drop is negative. Or: sum of voltage rises = sum of voltage drops.

**Why:** Conservation of energy. You can't return to a node with different energy than you left with.

**Use for:** Writing mesh equations, verifying a circuit is consistent, finding unknown voltages.

### Kirchhoff's Current Law (KCL)

**The sum of currents entering a node = sum of currents leaving the node.**  
Equivalently: `ΣI_in - ΣI_out = 0` at any node.

**Why:** Conservation of charge. Charge doesn't accumulate at ideal nodes.

**Use for:** Writing nodal equations, finding branch currents.

### Node Voltage Method (practical application of KCL)

1. Pick a reference node (ground).
2. Label unknown node voltages.
3. Apply KCL at each unknown node: sum of currents leaving = 0, expressed as (V_node - V_neighbor) / R.
4. Solve the system of equations.

This is the most systematic way to analyze multi-node circuits.

---

## 6. Thevenin and Norton Equivalents

Any linear circuit (however complex) with two terminals can be replaced by an equivalent that is simpler to reason about.

### Thevenin Equivalent

A voltage source **V_th** in series with a resistance **R_th**.

- **V_th** = open-circuit voltage at the terminals (disconnect the load, measure V).
- **R_th** = resistance seen at the terminals with all independent sources killed (voltage sources → short, current sources → open).

**Why use it:** Thevenin makes load analysis trivial. Once you have V_th and R_th, voltage across any load R_L is just a voltage divider: `V_L = V_th × R_L / (R_th + R_L)`.

### Norton Equivalent

A current source **I_N** in parallel with resistance **R_N**.

- **I_N** = short-circuit current at the terminals.
- **R_N = R_th** (same resistance).

**Thevenin ↔ Norton conversion:**  
`V_th = I_N × R_th`

**When to use Norton:** Current sources drive parallel loads. Norton is more natural when analyzing op-amp current-mode circuits or current mirrors.

### Maximum Power Transfer

Maximum power is delivered to a load when `R_L = R_th`.  
At this point, efficiency = 50% (half the power is burned in R_th).  
Not always the goal — but critical in RF and audio matching.

---

## 7. AC Fundamentals

### Sinusoidal Signals

A sinusoid: `v(t) = V_p × sin(2πft + φ)`

- **V_p** — peak (amplitude)
- **f** — frequency (Hz)
- **ω = 2πf** — angular frequency (rad/s)
- **T = 1/f** — period (s)
- **φ** — phase angle (radians or degrees)

### RMS (Root Mean Square)

**Why RMS:** RMS voltage/current delivers the same average power to a resistor as the equivalent DC value.  
`V_rms = V_p / √2 ≈ 0.707 × V_p` (for a pure sine wave)  
`P = V_rms² / R`

US mains: 120 V_rms → 170 V peak. Europe: 230 V_rms → 325 V peak.

**Non-sine waves:** V_rms ≠ 0.707 × V_p. Calculate from definition or use a true-RMS meter.

### AC vs. DC Coupling

- **DC-coupled:** Signal includes any DC offset.
- **AC-coupled:** A series capacitor blocks DC; only the AC component passes. Cutoff frequency set by the cap and load resistance.

**When AC coupling matters:** Amplifier stages with DC bias that shouldn't appear at output. Audio signals. Any time you want to strip a DC offset.

---

## 8. Impedance and Phasors

### Why Impedance

DC: resistors oppose current with R.  
AC: capacitors and inductors also oppose current — but in a frequency-dependent, phase-shifting way. **Impedance (Z)** unifies all of this.

`Z = V/I` (complex, phasor form)  
Units: Ohms.

### Impedance of Each Element

| Element | Impedance | Behavior |
|---------|----------|----------|
| Resistor | Z_R = R | Frequency-independent, no phase shift |
| Capacitor | Z_C = 1/(jωC) | Decreases with frequency; current leads voltage by 90° |
| Inductor | Z_L = jωL | Increases with frequency; voltage leads current by 90° |

`j = √(-1)` — the imaginary unit.

**Capacitor intuition:**
- At DC (ω → 0): Z_C → ∞ (open circuit — blocks DC)
- At high frequency (ω → ∞): Z_C → 0 (short circuit)

**Inductor intuition:**
- At DC: Z_L → 0 (short circuit — passes DC)
- At high frequency: Z_L → ∞ (open circuit — blocks AC)

### Phasors

A phasor is a complex number representing a sinusoid's amplitude and phase.  
`V = V_p ∠ φ` or in rectangular form: `V = a + jb`

**Magnitude:** |Z| = √(a² + b²)  
**Phase:** ∠Z = arctan(b/a)

Series impedances add like complex numbers:  
`Z_total = Z1 + Z2`

Parallel impedances follow the reciprocal rule:  
`1/Z_total = 1/Z1 + 1/Z2`

---

## 9. Superposition

**Principle:** In a linear circuit with multiple sources, the response (voltage or current) at any element is the sum of the responses due to each source acting alone.

**Procedure:**
1. Kill all sources except one (voltage sources → short, current sources → open).
2. Find the response due to that source.
3. Repeat for each source.
4. Sum all individual responses.

**When to use:** Circuits with multiple voltage/current sources. Makes hand analysis tractable.

**Limitation:** Only valid for linear circuits. Does not apply to power (P is not linear in V or I).

---

## Quick Reference: Common Formulas

| Formula | Name | Use |
|---------|------|-----|
| V = IR | Ohm's Law | Voltage across resistor |
| P = VI = I²R = V²/R | Power | Heat dissipated or delivered |
| V_out = V_in × R2/(R1+R2) | Voltage Divider | Bias and scaling |
| ΣV = 0 (loop) | KVL | Loop analysis |
| ΣI = 0 (node) | KCL | Node analysis |
| Z_C = 1/jωC | Cap impedance | AC analysis |
| Z_L = jωL | Inductor impedance | AC analysis |
| f = 1/T | Frequency | Period ↔ frequency conversion |
| V_rms = V_p/√2 | RMS (sine) | Power calculations |
