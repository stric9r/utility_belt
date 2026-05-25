# Signals and DSP Basics Reference

Source of truth: **ch2-theory.pdf** (primary), *DSP Guide* (www.dspguide.com) (secondary for DSP sections).

---

## Table of Contents

1. [Time vs. Frequency Domain](#1-time-vs-frequency-domain)
2. [Fourier Series and Transform](#2-fourier-series-and-transform)
3. [Sampling and the Nyquist Theorem](#3-sampling-and-the-nyquist-theorem)
4. [The FFT in Practice](#4-the-fft-in-practice)
5. [Convolution and Filtering](#5-convolution-and-filtering)
6. [FIR vs. IIR Filters](#6-fir-vs-iir-filters)
7. [Windowing](#7-windowing)

---

## 1. Time vs. Frequency Domain

The same signal can be viewed two ways:

- **Time domain:** Amplitude vs. time — what you see on an oscilloscope.
- **Frequency domain:** Amplitude (and phase) vs. frequency — what you see on a spectrum analyzer.

**Why the frequency domain matters:** A square wave looks clean in time domain. In frequency domain, it's the fundamental + infinite odd harmonics. When a square wave goes through a bandwidth-limited system, the harmonics are cut, the edges round — this shows up in frequency domain analysis, not time domain.

**The fundamental duality:**
- A narrow pulse in time → broad spectrum in frequency.
- A pure sine wave (narrow in frequency) → extends infinitely in time.
- A wider pulse in time → narrower spectrum in frequency.

This is why fast signal edges (short rise times) generate wide-bandwidth EMI.

---

## 2. Fourier Series and Transform

### Fourier Series (periodic signals)

Any periodic signal with period T can be decomposed into a sum of harmonically related sinusoids:

`x(t) = A_0 + Σ [A_n × cos(2πnf_0 t) + B_n × sin(2πnf_0 t)]`

where f_0 = 1/T is the fundamental frequency.

**Key results:**
- **Square wave:** Contains only odd harmonics (f_0, 3f_0, 5f_0...). Amplitude decreases as 1/n.
- **Triangle wave:** Odd harmonics, amplitude decreases as 1/n².
- **Sawtooth wave:** Contains all harmonics. Amplitude decreases as 1/n.

**Why it matters for embedded:** A 1 MHz clock signal has significant harmonic content up to 10 MHz and beyond. A poorly decoupled board radiates all of these. This is why square-wave clock edges are an EMI source.

### Fourier Transform (aperiodic signals)

For non-periodic signals, the Fourier transform gives the continuous frequency spectrum:

`X(f) = ∫ x(t) × e^(−j2πft) dt`

Result: a complex function of frequency — magnitude gives spectral amplitude, phase gives phase at each frequency.

**The inverse transform:**
`x(t) = ∫ X(f) × e^(j2πft) df`

These transforms are duals: knowing one completely determines the other.

---

## 3. Sampling and the Nyquist Theorem

### The Nyquist-Shannon Sampling Theorem

To reconstruct a bandlimited signal perfectly, the sampling rate must be **at least twice the highest frequency component:**

`f_sample ≥ 2 × f_max`

The minimum sampling rate (2 × f_max) is called the **Nyquist rate.**

**Example:** Audio bandwidth is 20 Hz–20 kHz. CD sampling rate is 44.1 kHz ≈ 2× × 20 kHz + margin.

### Aliasing

If the signal contains frequencies above f_sample/2 (the **Nyquist frequency**), those frequencies "fold back" and appear as false lower-frequency components in the sampled data. This is **aliasing** — it cannot be removed after sampling.

**How aliasing looks:**
- A 1100 Hz sine sampled at 1000 Hz aliases to 100 Hz (1100 − 1000 = 100 Hz).
- Rotating machinery: a 49 Hz vibration sampled at 50 Hz samples/rev aliases to 1 Hz.

**Prevention:** Place an **anti-aliasing low-pass filter** (hardware, analog) before the ADC, with cutoff ≤ f_sample/2. This filter must be analog — you can't do it in software after sampling.

### Practical ADC sampling considerations

- **Aperture jitter:** Timing uncertainty in when the sample is taken. Converts to amplitude noise proportional to signal frequency. Important for high-speed, high-resolution ADCs.
- **Quantization noise:** Finite bit depth introduces quantization error ≈ 1 LSB. SNR ≈ 6.02 × N + 1.76 dB (N = bits). A 12-bit ADC: SNR ≈ 74 dB.
- **Input bandwidth:** Many ADCs have input bandwidth spec — the ADC front-end itself acts as a filter. Check the datasheet.

---

## 4. The FFT in Practice

The **Fast Fourier Transform (FFT)** is an efficient algorithm for computing the Discrete Fourier Transform (DFT) on N samples. Complexity: O(N log N) vs. O(N²) for the naive DFT.

### FFT output explained

Given N samples at sample rate f_s:
- **Frequency resolution:** `Δf = f_s / N`  (bin width)
- **Useful frequency range:** 0 to f_s/2 (Nyquist). The second half of the FFT output is the mirror image.
- **Bin k corresponds to frequency:** `f_k = k × f_s / N`

**Example:** 1024 samples at 10 kHz sample rate.
- Δf = 10000 / 1024 ≈ **9.77 Hz per bin**
- Useful range: 0 to 5 kHz
- Bin 50 → 50 × 9.77 ≈ **488 Hz**

### Getting good FFT results in embedded (your pyqtgraph oscilloscope use case)

1. **Apply a window function** (Hanning is the default choice) before FFT to reduce spectral leakage. See windowing section.
2. **Average multiple FFTs** (power spectrum averaging) to reduce noise variance. N averages reduce noise by √N.
3. **Use a power of 2 for N** — FFT algorithms are optimized for this. 512, 1024, 2048.
4. **Normalize the output** to get volts or engineering units, not raw ADC counts.

**Magnitude from complex FFT output:**
`|X[k]| = sqrt(real[k]² + imag[k]²) / N`  
(divide by N to normalize for number of samples)

**Phase:**
`∠X[k] = arctan2(imag[k], real[k])`

---

## 5. Convolution and Filtering

**Filtering in the time domain = convolution** with the filter's impulse response.  
**Filtering in the frequency domain = multiplication** of frequency spectra.

`y(t) = x(t) * h(t)` ↔ `Y(f) = X(f) × H(f)`

This duality is why it's often faster to filter by: FFT the signal → multiply by filter spectrum → inverse FFT.

**The convolution theorem** says these two operations are equivalent. The FFT makes this computationally practical for large datasets.

**Practical filter implementation in embedded:** For short filters (FIR taps ≤ ~64), direct convolution in the time domain is typically faster than FFT-based filtering. For long filters, FFT-based (overlap-add or overlap-save) is faster.

---

## 6. FIR vs. IIR Filters

### FIR (Finite Impulse Response)

**How:** Output is a weighted sum of current and past N input samples (no feedback).  
`y[n] = h[0]x[n] + h[1]x[n-1] + ... + h[N-1]x[n-N+1]`

**Pros:**
- **Always stable** (no feedback = no poles = can't oscillate)
- **Linear phase** — every frequency delayed by the same amount. Preserves waveform shape. Critical for data communications and audio.
- Easy to design with windowed sinc method or tools like SciPy firwin.

**Cons:**
- High order needed for steep rolloff (often 50–200+ taps)
- More computation and memory than IIR for same rolloff

**Use FIR when:** Phase linearity matters, stability is critical, you can afford the taps.

### IIR (Infinite Impulse Response)

**How:** Output depends on current/past inputs AND past outputs (feedback).  
`y[n] = b[0]x[n] + b[1]x[n-1] + ... − a[1]y[n-1] − a[2]y[n-2] − ...`

**Pros:**
- **Low order** for steep rolloff (Butterworth, Chebyshev, elliptic — 4–8 coefficients for what a 100-tap FIR gives)
- Less computation and memory

**Cons:**
- **Non-linear phase** — different frequencies delayed by different amounts (group delay varies)
- Can be **unstable** if coefficient quantization pushes poles outside the unit circle
- Harder to design; use second-order sections (biquads) in series to maintain numerical stability

**Use IIR when:** Computation is tight, steep rolloff needed, phase non-linearity is acceptable (e.g., simple anti-aliasing, tone detection).

---

## 7. Windowing

### The problem: spectral leakage

FFT assumes the signal is periodic within the N-sample window. If it's not (which it usually isn't), the signal "jumps" at the window edges, and the sharp discontinuity spreads energy across all frequency bins — this is **spectral leakage.**

Leakage makes nearby peaks invisible and gives false amplitude readings.

### The fix: window functions

Multiply the time-domain signal by a window that tapers smoothly to zero at both ends before computing the FFT.

| Window | Main lobe width | Sidelobe level | Use |
|--------|----------------|---------------|-----|
| Rectangular (none) | Narrowest | Highest (-13 dB) | Periodic signals only |
| Hanning (Hann) | Moderate | -32 dB | General purpose, default choice |
| Hamming | Slightly wider | -43 dB | Better sidelobe rejection |
| Blackman | Wider | -58 dB | Requires high dynamic range |
| Flat Top | Widest | -93 dB | Amplitude accuracy (calibration) |

**Default: use Hanning.** It's a good balance of frequency resolution and sidelobe rejection for most spectrum analysis and audio work.

**Code (Python/NumPy):**
```python
import numpy as np

N = 1024
samples = get_adc_samples(N)  # your data
window = np.hanning(N)
windowed = samples * window
spectrum = np.fft.rfft(windowed)
magnitude = np.abs(spectrum) / (N / 2)  # normalized
```

**Correction factor:** Windowing reduces amplitude by the window's coherent power gain. Hanning has a correction factor of ~2.0. Multiply magnitude by this to restore calibrated amplitude values.
