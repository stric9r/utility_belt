# Audio Electronics Reference

Source of truth: **ch2-theory.pdf** (primary), Muzique (https://www.muzique.com/schem/projects.htm), Barbara's Electronics Articles (https://barbarach.com/articles/) (secondary). *Practical Electronics for Inventors* 4th ed. for op-amp circuits.

---

## Table of Contents

1. [Audio Signal Levels and Impedance](#1-audio-signal-levels-and-impedance)
2. [Op-Amp Gain Stages for Audio](#2-op-amp-gain-stages-for-audio)
3. [Clipping and Distortion](#3-clipping-and-distortion)
4. [Tone Stacks](#4-tone-stacks)
5. [Guitar Pedal Power Supply](#5-guitar-pedal-power-supply)
6. [Noise and Ground Loops](#6-noise-and-ground-loops)
7. [Common Guitar Pedal Topologies](#7-common-guitar-pedal-topologies)

---

## 1. Audio Signal Levels and Impedance

### Signal levels

| Level | Typical source | Nominal level |
|-------|---------------|---------------|
| Instrument (guitar pickup) | Passive pickup | ~100 mVpp, 10 kΩ–1 MΩ source impedance |
| Pedal to pedal | Effects loop | 100 mV–1 V, low output impedance |
| Line level | Studio gear | +4 dBu (1.23 Vrms) professional; −10 dBV (316 mVrms) consumer |
| Speaker | Power amp output | Volts to tens of volts |

**Guitar pickup impedance:** Passive humbuckers: ~8 kΩ. Single coils: ~5 kΩ. This affects tone — high input impedance of the pedal/amp matters for preserving brightness.

**Input impedance rule:** Load impedance should be ≥ 10× source impedance to avoid loading the source. A pedal with 1 MΩ input impedance won't load a 10 kΩ pickup at all.

### Buffering

A **buffer** (unity-gain voltage follower) converts high-impedance source to low-impedance, preventing loading by downstream stages. Essential at the front of a pedalboard to preserve tone, especially with long cables.

`Z_out of buffer ≈ R_out_opamp / (1 + loop gain)` — typically < 1 Ω.

---

## 2. Op-Amp Gain Stages for Audio

### Inverting gain stage

`V_out = −(R_f / R_in) × V_in`

Input is AC-coupled through a cap (blocks DC bias). A bypass cap on the feedback resistor can add gain-shaping (treble boost at high frequency by reducing R_f at HF).

**DC biasing:** Op-amps running from a single supply (9 V pedal) need the non-inverting input biased to mid-rail (4.5 V) via a voltage divider. This sets the "virtual ground" for the audio signal, allowing output to swing symmetrically.

**Single-supply virtual ground:**
```
V+ ---[100k]---+--- V_bias (4.5 V)
               |
             [100k]
               |
              GND

V_bias --- (+) input of op-amp
Large bypass cap (10–47 µF) from V_bias to GND
```

### Gain selection components

For a clean boost with variable gain, replace R_f with a potentiometer:  
`Gain = 1 + R_f_pot / R_in` (non-inverting) — ranges from 1 (unity) to 1 + R_f_max/R_in.

**Op-amp choice for audio:**
- TL072/TL082: JFET input, low noise, cheap, the "classic" audio op-amp. Not rail-to-rail.
- NE5532: Low noise, bipolar input, high drive current, great for audio buffers. Needs ±supply or careful biasing.
- OPA2134: Premium FET-input audio op-amp. Low THD.
- LM358: Cheap but output can't swing close to V+ — poor for single-supply audio. Avoid in signal path.

---

## 3. Clipping and Distortion

Distortion pedals work by deliberately clipping the audio signal, adding harmonics.

### Hard clipping

The signal is clipped to a defined voltage level. Common implementation: diodes to a reference rail or virtual ground, in the feedback path or after the output.

**Asymmetric clipping** (different clipping levels on positive vs. negative half) adds even harmonics — sounds "warmer."  
**Symmetric clipping** adds primarily odd harmonics — sounds "harsher," "buzzier."

**Clipping diode placement:**
- In the feedback loop (op-amp output → through diodes → inverting input): soft-ish clipping, smoother transition.
- After the op-amp output to rails: harder clipping, sharper transition.

**Diode types affect character:**
- 1N4148 (silicon): ~0.6 V threshold, hard knee
- Germanium (1N34A, AA112): ~0.2 V threshold, softer knee, "warmer"
- LED: ~1.7–2.0 V threshold, higher headroom before clipping, brighter, more "compressed" feel
- MOSFET drain-gate connected: very soft clipping characteristic

### Soft clipping (op-amp saturation)

Let the op-amp itself saturate (clip) against the supply rails. A TL072 running on ±4.5 V (from 9 V split) saturates at about ±3.5 V. Softer and warmer than diode clipping.

**The BIG MUFF principle:** Multiple gain and clipping stages in series, with tone filtering between them, creates layered harmonic richness from hard clipping across many stages.

---

## 4. Tone Stacks

Tone controls shape the frequency response of the signal path.

### Simple Bass/Treble (Baxandall-style)

An active op-amp tone control:
- Bass pot adjusts low-frequency shelf (boost/cut below ~200 Hz)
- Treble pot adjusts high-frequency shelf (boost/cut above ~3 kHz)

Implemented with caps in feedback/input to create frequency-dependent gain.

### Big Muff Tone Stack (passive)

A passive band-pass/band-reject network between two gain stages:

```
In ---[R1]---+---[C1]---+--- Out (to next gain stage)
             |          |
            [C2]       [R2/pot]
             |          |
            GND        GND
```

The tone pot sweeps the center frequency of the filter. At one extreme: treble (high-pass predominates). At other: bass (low-pass predominates). Creates the characteristic "scooped mids" sound.

**Center frequency approximation:**  
`f_0 ≈ 1 / (2π × √(R × C_series))` — varies with pot position.

### James Tone Stack (guitar amp style)

Three controls: bass, mid, treble, with significant interaction between them. Used in Fender, Marshall-style amps. Passive network with high insertion loss (−20 dB typical) — requires a makeup gain stage.

For pedal use, simulate with op-amp active Baxandall or state-variable topology for independent controls.

---

## 5. Guitar Pedal Power Supply

### 9 V single supply

Most guitar pedals run on 9 V DC (center-negative barrel jack, Boss standard). Signal swings around a virtual ground at 4.5 V.

**Filtering the supply:**
- 100 µF electrolytic + 100 nF ceramic at the power entry (bulk decoupling)
- 10–47 µF at each op-amp power pin
- Optional: series 10–47 Ω resistor from 9 V to create a filtered "clean rail" for sensitive stages

**Reverse polarity protection:** Place a series diode (Schottky for low V drop) or a P-channel MOSFET in the 9 V rail. Many pedals omit this and rely on the user — but for a production pedal or a real design, protect it.

### Split supply (virtual ground)

Some pedals use a TLE2426 or NE5534-based virtual ground to create ±4.5 V from a single 9 V supply. This eliminates the need for input/output coupling caps (less coloration, lower cutoff frequency). Trade-off: more complexity.

**TLE2426:** A precision rail splitter IC. Output = V_supply / 2, stable under load. Drop-in solution.

### True bypass vs. buffered bypass

**True bypass:** Signal passes directly through the switch when off. No coloration. Long cable runs before true-bypass pedals lose high frequencies.  
**Buffered bypass:** Op-amp buffer stays in circuit even when pedal is off. Preserves HF over long cables. Better for pedalboard tails of reverb/delay.

---

## 6. Noise and Ground Loops

### Sources of noise in audio circuits

- **Thermal noise (Johnson-Nyquist):** `V_n = √(4kTRB)` — unavoidable, proportional to √R and √B. Keep source impedance low in sensitive stages.
- **1/f noise (flicker):** Dominant at low frequencies (<1 kHz). Bipolar input op-amps (e.g., NE5532) have lower 1/f noise than FET-input types.
- **Power supply noise:** Switching regulators inject noise; linear regulators (78L09, LDO) are far quieter. For audio, use linear regulation.
- **Digital interference:** If a microcontroller is on the same board, its clock harmonics couple into audio. Separate ground planes, isolate supplies.

### Ground loops

A ground loop occurs when two pieces of equipment are connected by both a signal cable (with shield to ground) and a third path (through AC mains ground, USB, etc.). The two ground paths have slightly different potentials — the difference drives a current through the shield, adding 60 Hz hum.

**Fix options:**
- **Galvanic isolation:** Transformer-coupled or optocoupled signal isolation. Breaks the loop.
- **Lift one ground:** Some interfaces have a "ground lift" switch (breaks one safety ground — only do this in a controlled, grounded-chassis setting).
- **Star grounding:** All grounds meet at one physical point. Prevents circulating currents.

### Layout rules for low-noise audio

- Keep input (high-impedance) traces short and away from noisy nodes.
- Run input and output on opposite sides of the board or shielded.
- Use a continuous ground plane; no splits under signal traces.
- Decouple each op-amp power pin with a 100 nF close to the pin.
- Twist or shield input leads when connecting to off-board jacks.

---

## 7. Common Guitar Pedal Topologies

| Pedal type | Core mechanism | Key components |
|------------|---------------|---------------|
| Clean boost | Unity-to-high gain buffer | Op-amp non-inverting stage, gain pot |
| Overdrive (Tube Screamer style) | Soft clipping in feedback | Op-amp + diodes in feedback, tone stack |
| Fuzz (Big Muff style) | Multiple hard-clipping gain stages | Transistors or op-amps + clipping diodes + passive tone |
| Wah | Resonant bandpass filter swept by foot | Inductor + cap + transistor, swept by pot |
| Chorus/flanger | Modulated delay line | BBD (Bucket Brigade Device) or DSP |
| Tremolo | Amplitude modulation by LFO | VCA or FET amplitude modulator + LFO oscillator |
| Compressor | Dynamic range reduction | OTA (CA3080, LM13700) or VCA-based |

**Wah detail:** The classic Vox wah uses a ~500 mH inductor (the pot core "wah inductor") with a capacitor in a resonant circuit, swept by the rocker pot. Q ≈ 5–10. The resonant peak is what gives the "wah" vowel character.

**Substituting the wah inductor:** The original Fasel inductor is scarce. Alternatives: clone inductors (available from boutique suppliers), or emulate with a gyrator (op-amp + RC circuit that synthesizes an inductor's impedance characteristic). Gyrator-based wahs are PCB-friendly and tunable.
