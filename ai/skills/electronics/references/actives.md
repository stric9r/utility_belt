# Active Components Reference

Source of truth: **ch2-theory.pdf** (primary), *Practical Electronics for Inventors* 4th ed. Ch. 4 (secondary).

---

## Table of Contents

1. [Diodes](#1-diodes)
2. [BJTs (Bipolar Junction Transistors)](#2-bjts)
3. [MOSFETs](#3-mosfets)
4. [Op-Amps](#4-op-amps)

---

## 1. Diodes

### What they do

Allow current in one direction (anode → cathode), block it in the other. The voltage drop across a forward-biased diode is nearly constant — about 0.6–0.7 V for silicon, ~0.2–0.3 V for Schottky, ~1.8–3.5 V for LEDs depending on color.

### The diode equation

`I_D = I_S × (e^(V_D / V_T) - 1)`

- **I_S** — reverse saturation current (very small, ~10⁻¹² A for silicon)
- **V_T = kT/q ≈ 26 mV** at room temperature (thermal voltage)

**Practical takeaway:** The exponential means a small change in V_D causes a large change in I_D. Above ~0.6 V the diode is "on" hard. Below 0 V (reverse bias) only tiny leakage flows — until breakdown voltage.

### Types

| Type | V_forward | Key characteristic | Use |
|------|-----------|--------------------|-----|
| Silicon rectifier (1N4007) | ~0.7 V | Slow recovery (1 µs) | AC-to-DC rectification (50–60 Hz) |
| Schottky (1N5819, BAT54) | ~0.2–0.4 V | Fast recovery (<10 ns), low V_f | High-frequency rectification, flyback clamp, OR-ing supplies |
| Zener | Reverse breakdown | Regulated reverse voltage | Voltage reference, clamp/protection |
| Signal diode (1N4148) | ~0.6 V | Fast, small | Logic clamping, signal detection |
| LED | 1.8–3.5 V | Emits light, V_f color-dependent | Indication, optocouplers |

### Zener diodes

A Zener maintains a nearly constant voltage in reverse breakdown: `V_Z` (e.g., 3.3 V, 5.1 V, 12 V).

**Current limiting is mandatory.** Always place a series resistor to limit current:  
`R = (V_supply - V_Z) / I_Z`

Zeners have a dynamic impedance (r_Z) — not a perfect voltage source. Lower power Zeners (e.g., BZX84 SOT-23) have higher r_Z and more noise. For precision references, use a dedicated voltage reference IC instead.

### LED current limiting

`R = (V_supply - V_LED) / I_LED`

Typical I_LED: 5–20 mA for indicator LEDs. V_LED depends on color: red ≈ 2 V, green ≈ 2.1 V, blue/white ≈ 3.2–3.4 V.

**Never drive LEDs directly from GPIO without a resistor** — the forward voltage drop is too unpredictable and the LED will pull more than the GPIO can source safely.

### Flyback / freewheeling diode

Place a diode across any inductive load (relay, motor, solenoid) with cathode toward V+ and anode toward the switched terminal. When the switch opens, inductor flyback current flows through the diode instead of spiking the transistor into breakdown.

---

## 2. BJTs

### What they are

A current-controlled current amplifier. The base current (I_B) controls the collector current (I_C): `I_C = β × I_B` where β (h_FE) is the current gain, typically 50–300.

**NPN:** current flows in through collector and base, out through emitter. Turns on when V_BE ≈ +0.7 V (base positive relative to emitter).  
**PNP:** mirror image. Turns on when V_EB ≈ +0.7 V (emitter positive relative to base).

### Three regions of operation

| Region | Condition | Behavior | Use |
|--------|-----------|----------|-----|
| Cutoff | V_BE < 0.6 V | No current flows; transistor "off" | Switch off |
| Active | V_BE ≈ 0.7 V, V_CE > ~0.2 V | I_C = β × I_B, linear | Amplifier |
| Saturation | I_B >> I_C/β | V_CE drops to ~0.1–0.2 V; transistor "fully on" | Switch on |

### BJT as a switch

To turn on an NPN transistor driving a load:
1. Ensure I_B is large enough to saturate: `I_B > I_C / β`. Add factor of 5–10 for guaranteed saturation across component variation.
2. Base resistor: `R_B = (V_drive - 0.7) / I_B`
3. Verify load current ≤ transistor's I_C(max) rating.

**Example:** Drive a 100 mA relay coil from a 3.3 V GPIO with a 2N2222 (β_min = 100):
- Need I_B ≥ 100 mA / 100 = 1 mA. Use 2× margin: I_B = 2 mA.
- R_B = (3.3 - 0.7) / 0.002 = **1.3 kΩ → use 1.2 kΩ**

### Small-signal model (for amplifier analysis)

In the active region, the BJT is modeled as:
- Transconductance: `g_m = I_C / V_T = I_C / 0.026` (A/V)
- Input resistance: `r_π = β / g_m`
- Controlled current source: `I_C = g_m × V_be`

**Common configurations:**

| Config | Input | Output | Voltage gain | Current gain | Phase |
|--------|-------|--------|-------------|-------------|-------|
| Common emitter | Base | Collector | High (−g_m × R_C) | High | Inverted |
| Common collector (emitter follower) | Base | Emitter | ~1 | High | Non-inverted |
| Common base | Emitter | Collector | High | ~1 | Non-inverted |

---

## 3. MOSFETs

### What they are

A voltage-controlled switch/amplifier. Gate voltage (V_GS) controls drain current (I_D). No gate current flows in steady state (gate is insulated from channel by oxide layer). This makes MOSFETs more efficient than BJTs for switching.

**N-channel (NMOS):** turns on when V_GS > V_th (threshold voltage, typically 1–4 V). Current flows drain → source.  
**P-channel (PMOS):** turns on when V_GS < −V_th (gate must go low relative to source). Less common in low-side switching.

### Key parameters

| Parameter | What it means | Practical note |
|-----------|-------------|----------------|
| V_th (V_GS(th)) | Gate threshold voltage | Must exceed to turn on; varies with temperature |
| R_DS(on) | On-state drain-source resistance | Determines conduction loss: P = I² × R_DS(on) |
| V_DS(max) | Max drain-source voltage | Size with margin above V_supply + flyback |
| I_D(max) | Max drain current (at T_case = 25°C) | Derate for actual operating temperature |
| C_iss | Input capacitance | Gate drive must charge/discharge this for fast switching |
| Body diode | Inherent antiparallel diode | Used in H-bridges; has slow recovery — often paralleled with Schottky |

### MOSFET as a low-side switch (N-channel)

```
V_supply ---[Load]--- Drain
                      Source --- GND
Gate driven by control signal
```

1. Verify V_GS(drive) > V_th + margin. For logic-level MOSFETs, 3.3 V is usually sufficient. For "standard" gate MOSFETs, 10 V is needed.
2. Check R_DS(on) at the expected V_GS. It's lower at higher V_GS.
3. Calculate conduction loss: `P = I_D² × R_DS(on)`.
4. Add gate resistor (10–100 Ω) to dampen oscillation and control switching speed.

### Gate drive

Gate capacitance (C_iss, typically nF) must be charged/discharged every switching cycle. Gate charge `Q_g = C_iss × V_GS`.  
Gate drive current needed: `I_gate = Q_g × f_sw`

At high frequencies (>100 kHz), underpowered gate drive is a common source of MOSFET heating and switching losses.

---

## 4. Op-Amps

### The ideal op-amp

- Infinite input impedance (no current into inputs)
- Zero output impedance
- Infinite open-loop gain (A_OL → ∞)
- Infinite bandwidth

**The golden rules (for negative feedback circuits):**
1. Output does whatever it must to make V+ = V− (virtual short).
2. No current flows into the inputs.

These rules let you analyze almost any op-amp circuit without algebra.

### Inverting amplifier

```
V_in ---[R_in]--- (−)---+--- V_out
                  (+)   |
                 GND   [R_f]
                         |
                        GND
```
`V_out = −(R_f / R_in) × V_in`

Gain = −R_f/R_in. The minus sign means 180° phase inversion.  
Input impedance = R_in.

### Non-inverting amplifier

```
V_in --- (+)
         (−)---[R_1]--- GND
          |
         [R_f]
          |
         V_out
```
`V_out = (1 + R_f / R_1) × V_in`

Gain = 1 + R_f/R_1. No phase inversion.  
Input impedance = very high (limited by the op-amp's actual input resistance, typically > 1 MΩ).

### Voltage follower (buffer)

Connect output directly to (−) input. Gain = 1 (unity).  
Input impedance = very high; output impedance = very low.  
**Use:** Buffering — prevents a high-impedance source from being loaded by a low-impedance circuit.

### Summing amplifier (inverting)

`V_out = −R_f × (V1/R1 + V2/R2 + V3/R3)`

If all resistors equal: `V_out = −(V1 + V2 + V3)`  
**Use:** Mixing audio signals, D/A conversion with weighted resistors.

### Real op-amp limitations (the things the ideal model hides)

| Limitation | What it means | Design impact |
|------------|-------------|---------------|
| Gain-bandwidth product (GBP) | Gain × bandwidth = constant | A 1 MHz GBP op-amp at gain 10 has 100 kHz bandwidth |
| Slew rate (V/µs) | Max rate of output voltage change | Limits large-signal high-frequency response |
| Input offset voltage (V_os) | Small differential input voltage that causes output offset | Multiplied by closed-loop gain; use low-offset op-amp for precision DC |
| Input bias current | Small current flowing into/out of inputs | Causes voltage drop across source impedances |
| Output swing | Actual output range ≤ supply rails | Non-rail-to-rail op-amps can't swing all the way to the rails |
| Supply current | Quiescent power draw | Critical in battery-powered designs |

### Comparator vs. op-amp

**Never use an op-amp as a comparator in high-speed applications.** Op-amps have slow recovery from saturation. Use a dedicated comparator (e.g., LM393) — designed with fast recovery and open-collector output.

In slow, DC applications (e.g., detecting if a temperature sensor exceeds a threshold), an op-amp in open-loop configuration works but adds slew-rate delay. Add hysteresis (positive feedback via R to V+) to prevent output chatter at threshold crossings.
