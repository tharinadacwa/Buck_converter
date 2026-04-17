# 5. Input Filter Design

## 5.1 Why an Input Filter?

The buck converter draws pulsating current from the input — current flows only during the MOSFET on-time. Without an input filter, the source sees large current pulses. The specification requires input current ripple ≤ 50 mA peak-to-peak, necessitating an LC input filter.

## 5.2 Input Current Ripple Analysis

The unfiltered input current is a rectangular pulse with amplitude I_out during D·T and zero during (1-D)·T. The fundamental RMS is approximately:

```
I_in_ripple_unfiltered ≈ I_out × √(D × (1-D))
```

At worst case (D = 0.58, I_out = 8.929 A):

```
I_ripple = 8.929 × √(0.58 × 0.42)
         = 8.929 × 0.494
         = 4.41 A RMS
```

We need to attenuate this to ≤ 50 mA peak-to-peak = 17.7 mA RMS. Required attenuation at 100 kHz:

```
Attenuation = 4.41 / 0.0177 = 249 (≈ 48 dB)
```

## 5.3 Input Filter Components

A single-stage LC filter provides –40 dB/decade above resonance. Required resonant frequency for 48 dB attenuation at 100 kHz:

```
f₀ = f_sw / 10^(Attn_dB/40) = 100,000 / 10^(48/40) = 100,000 / 15.85 = 6.31 kHz
```

For the LC product:

```
L_in × C_in = 1 / (2π × f₀)² = 1 / (2π × 6310)² = 6.36 × 10⁻¹⁰
```

Selecting C_in = 100 µF (practical value — two 47 µF in parallel):

```
L_in = 6.36 × 10⁻¹⁰ / (100 × 10⁻⁶) = 6.36 µH
```

We select **L_in = 10 µH** (standard value, providing extra margin) and **C_in = 2 × 47 µF / 50 V electrolytic in parallel**.

**Input filter damping:** An undamped LC filter at the input can cause negative impedance instability. Add a damping capacitor C_d = 47 µF across C_in with a damping resistor R_d = 1 Ω in series with a damping capacitor C_d = 47 µF. This provides adequate damping (Q < 2) without significant power loss.

## 5.4 Input Capacitor Voltage Rating

Input capacitors must survive the 44 V transient. Select **50 V or 63 V rated electrolytic capacitors**. Polymer capacitors with 50 V rating are preferred for low ESR.

---

## Design Summary

| Parameter | Value | Unit |
|-----------|-------|------|
| Input Frequency | 100 | kHz |
| Unfiltered I_ripple (worst case) | 4.41 | A RMS |
| Required I_ripple | 17.7 | mA RMS |
| Attenuation @ 100 kHz | 48 | dB |
| Resonant Frequency | 6.31 | kHz |
| Input Inductor | 10 | µH |
| Input Capacitor | 100 µF (2×47 µF) | Parallel |
| Capacitor Rating | 50–63 | V |
| Damping Resistor | 1 | Ω |
| Damping Capacitor | 47 | µF |# Buck_converter