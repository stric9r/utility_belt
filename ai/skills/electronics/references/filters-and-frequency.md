# Filters and Frequency Response Reference

Source of truth: **ch2-theory.pdf** (primary), *Practical Electronics for Inventors* 4th ed. (secondary), AllAboutCircuits technical articles (validated secondary).

---

## Table of Contents

1. [Why Filters](#1-why-filters)
2. [RC Low-Pass Filter](#2-rc-low-pass-filter)
3. [RC High-Pass Filter](#3-rc-high-pass-filter)
4. [Bode Plots](#4-bode-plots)
5. [RLC Resonance](#5-rlc-resonance)
6. [Second-Order Filters](#6-second-order-filters)
7. [Active Filters](#7-active-filters)
8. [Filter Topology Comparison](#8-filter-topology-comparison)

---

## 1. Why Filters

Filters pass some frequencies, attenuate others. The four types:

- **Low-pass:** Passes low frequencies, attenuates high. (Anti-aliasing, noise reduction, audio bass.)
- **High-pass:** Passes high frequencies, attenuates low. (AC coupling, bass cut, removing DC drift.)
- **Band-pass:** Passes a band of frequencies. (RF tuning, audio tone controls, IF filters.)
- **Band-stop (notch):** Rejects a narrow band. (60 Hz hum rejection, carrier rejection.)

The cutoff frequency f_c (or ω_c = 2πf_c) is the -3 dB point — where output power is half (-3 dB) of passband power, and output voltage is 0.707× passband voltage.

---

## 2. RC Low-Pass Filter

```
V_in ---[R]---+--- V_out
              |
             [C]
              |
             GND
```

**Transfer function:**  
`H(f) = 1 / (1 + j × f/f_c)`

**Cutoff frequency:**  
`f_c = 1 / (2π × R × C)`

**Time constant:**  
`τ = R × C = 1 / (2π × f_c)`

**Magnitude response:**  
`|H(f)| = 1 / √(1 + (f/f_c)²)`

At f = f_c: |H| = 0.707 (-3 dB).  
Above f_c: attenuates at **-20 dB/decade** (6 dB/octave). First-order rolloff.

**Phase response:**  
`∠H(f) = -arctan(f/f_c)`

At f = f_c: phase = -45°. At high frequency: phase → -90°.

**Design example:** Anti-aliasing filter before an ADC sampling at 1 kHz. Want -3 dB at 500 Hz, using a 10 nF cap.  
`R = 1 / (2π × f_c × C) = 1 / (2π × 500 × 10e-9) ≈ **31.8 kΩ → use 33 kΩ**`

---

## 3. RC High-Pass Filter

```
V_in ---[C]---+--- V_out
              |
             [R]
              |
             GND
```

**Cutoff frequency:** Same formula: `f_c = 1 / (2π × R × C)`

Below f_c: attenuates at -20 dB/decade.  
Phase: +90° at low frequency, 0° at high frequency, +45° at f_c.

**Design example:** AC coupling block to remove DC from an audio signal, -3 dB at 20 Hz with R_load = 10 kΩ.  
`C = 1 / (2π × f_c × R) = 1 / (2π × 20 × 10000) ≈ 800 nF → use **1 µF film cap**`

---

## 4. Bode Plots

A Bode plot shows magnitude (dB) and phase (degrees) vs. log frequency.

**Why log frequency axis:** Frequencies of interest span decades (1 Hz to 1 MHz). Log scale compresses this usefully.

**Reading magnitude:**
- Flat passband: 0 dB (unity gain)
- -3 dB point: cutoff frequency
- Rolloff slope: -20 dB/decade per pole (order)

**dB conversions (voltage):**
| Ratio V_out/V_in | dB |
|-----------------|-----|
| 1.0 | 0 dB |
| 0.707 | -3 dB |
| 0.5 | -6 dB |
| 0.1 | -20 dB |
| 0.01 | -40 dB |
| 2.0 | +6 dB |
| 10.0 | +20 dB |

**Asymptotic approximation:** The straight-line Bode approximation says the response is flat up to f_c, then drops at -20 dB/decade. The actual curve is 3 dB below the approximation at f_c.

---

## 5. RLC Resonance

When a capacitor and inductor are in a circuit together, energy oscillates between them at the **resonant frequency:**

`f_0 = 1 / (2π × √(L × C))`

### Series RLC

```
V_in ---[R]---[L]---[C]--- GND
```

At resonance:
- Z_L = Z_C (cancel each other)
- Total impedance = R (minimum — series resonance is low-impedance)
- Voltage across L and C individually can be *much larger* than V_in (voltage magnification by Q factor)

**Q factor (quality factor):**  
`Q = (1/R) × √(L/C)` (for series RLC)

Higher Q = narrower bandwidth, more voltage peaking.

**Bandwidth:** `BW = f_0 / Q`

### Parallel RLC (tank circuit)

At resonance: impedance is maximum (high-Z), current in LC loop circulates internally.  
Used in RF oscillators and tuned amplifiers.

### Why Q matters

- Q = 0.5: overdamped, no oscillation
- Q = 0.707 (1/√2): maximally flat (Butterworth)
- Q = 1: slight peaking at resonance
- Q >> 1: ringing, sharp resonance peak

Parasitic R in inductors (DCR) and capacitors (ESR) is what limits Q in practice. This is why high-Q RF coils use air-core wound with large wire and minimal dielectric.

---

## 6. Second-Order Filters

Second-order filters have two reactive elements (two poles). They roll off at **-40 dB/decade** (-12 dB/octave).

General second-order low-pass transfer function:  
`H(s) = ω_0² / (s² + (ω_0/Q)s + ω_0²)`

**The Q factor determines the shape:**
- Butterworth (Q = 0.707): maximally flat passband — the most common general-purpose choice.
- Chebyshev: ripple in passband, sharper rolloff.
- Bessel (Q ≈ 0.577): maximally flat group delay (best phase linearity) — preferred when preserving waveform shape matters (e.g., square waves, data signals).

---

## 7. Active Filters

Passive LC filters work well at high frequencies (RF) but are bulky, lossy, and sensitive at audio frequencies. Active filters use op-amps + RC to achieve the same frequency response without inductors.

### Sallen-Key (VCVS)

A common second-order active topology. Two RC sections with op-amp unity gain (or with gain).

**Low-pass Sallen-Key (unity gain):**
```
V_in --[R1]--+--[R2]--+-- (−)---+-- V_out
             |        |  (+)    |
            [C1]     [C2]    (feedback = unity)
             |        |
            GND      GND
```
`f_c = 1 / (2π × √(R1 × R2 × C1 × C2))`  
Q set by component ratios.

**Advantage:** Only needs op-amp for gain, sensitive to component tolerances.

### Multiple Feedback (MFB)

Good for higher Q. Inverting (output is 180° phase-shifted). Better component sensitivity than Sallen-Key at high Q.

### State Variable Filter

Provides low-pass, high-pass, and band-pass outputs simultaneously. Best for precise Q and frequency control. Uses three op-amps. Preferred in audio equipment (tone stacks with variable Q).

### Practical active filter design

1. Determine type (Butterworth, Bessel, Chebyshev), order, and cutoff.
2. Look up the normalized prototype coefficients from a filter table.
3. Scale for frequency (divide all RC values by ω_c = 2πf_c) and impedance (scale R to desired range, adjust C accordingly).
4. Choose op-amp with GBP >> f_c × closed-loop gain. A 100 kHz filter with gain 10 needs GBP >> 1 MHz.

---

## 8. Filter Topology Comparison

| Topology | Order | Inductors? | Notes |
|----------|-------|-----------|-------|
| Simple RC | 1st | No | -20 dB/dec, easy, lossy |
| LC passive | 2nd+ | Yes | Great at RF, bulky at audio |
| Sallen-Key | 2nd | No | Simple, 1 op-amp, limited Q |
| MFB | 2nd | No | Better high-Q, inverting |
| State variable | 2nd | No | Multi-output, 3 op-amps, most flexible |
| Cascaded biquads | Nth | No | High-order active filters |

**Rule of thumb for order selection:**
- Need -40 dB/dec? → 2nd order
- Need -60 dB/dec? → 3rd order
- Need -80 dB/dec? → 4th order (or cascade two 2nd-order stages)

Each additional order adds -20 dB/decade and one reactive element. Cascading two identical stages doubles the order but also doubles the part count — and the tolerance sensitivity.
