# 9. Analog Feedback Controller Design (PI Compensator)

This section derives the small-signal plant model, designs PI compensators for stability, and shows why a **Type III compensator** was ultimately required. Type I and Type II compensators were both evaluated and rejected because at the 0 dB magnitude crossover frequency, the open-loop phase was **less than −180°** — making the system unstable.

---

## 9.1 Buck Converter Small-Signal Model

The control-to-output transfer function of a buck converter in CCM (voltage-mode control) is:

```
G_vd(s) = V_in × (1 + s·Rc·C) / (1 + s·(L/R + Rc·C) + s²·L·C)
```

### Design Values (Nominal Operating Point: V_in = 30 V, R = V_out/I_out at 100 W = 1.96 Ω)

| Parameter | Symbol | Value |
|-----------|--------|-------|
| Input voltage | V_in | 30 V |
| Inductance | L | 33 µH |
| Output capacitance | C | 240 µF |
| ESR (effective) | R_c | 5 mΩ |
| Load resistance (at 100 W) | R | 1.96 Ω |

### 9.1.1 Characteristic Frequencies

**LC Double Pole:**
```
f_LC = 1 / (2π × √(33×10⁻⁶ × 240×10⁻⁶)) = 1,788.37 Hz ≈ 1.79 kHz
```

**ESR Zero:**
```
f_ESR = 1 / (2π × 0.005 × 240×10⁻⁶) = 132,629 Hz ≈ 132.6 kHz
```

**Load Pole:**
```
f_load = 1 / (2π × 1.96 × 240×10⁻⁶) = 338.34 Hz
```

> The plant has a resonant double-pole at 1.79 kHz with a −40 dB/decade slope above it, and an ESR zero at 132.6 kHz. The Q factor of the resonance is Q = R × √(C/L) = 1.96 × √(240/33) = 1.96 × 2.697 = 5.29, indicating a sharp resonance peak.

---

## 9.2 PWM Modulator Gain

```
G_pwm = 1 / V_ramp = 1 / 3.0 = 0.333
```

We choose **V_ramp = 3.0 V** — a practical value for op-amp-based ramp generation from a 5 V or 12 V rail.

---

## 9.3 Feedback Voltage Divider

Using a 2.5 V reference (common for TL431 or LM4041):

```
H = V_ref / V_out = 2.5 / 14 = 0.1786
```

**Divider resistors:** R₁ = 46.4 kΩ (top), R₂ = 10 kΩ (bottom) — 1% tolerance metal film.

```
V_fb = 14 × 10k / (46.4k + 10k) = 14 × 10k / 56.4k ≈ 2.5 V ✓
```

---

## 9.4 Effective Plant Seen by Compensator

The compensator sees:

```
G_p(s) = G_pwm × H × G_vd(s) = 0.333 × 0.1786 × G_vd(s)
```

**At target crossover (f_c = 4,000 Hz):**
```
|G_p(j·2π·4000)| = 0.4435   →   −7.06 dB
∠G_p(j·2π·4000) = −171.81°
```

This tells us the plant phase is already **−171.81°** at 4 kHz — very close to the −180° instability boundary — before any compensator is added. The compensator must add **positive phase** at this frequency to keep the total loop phase above −180°.

---

## 9.5 Initial Open-Loop Plant Analysis

The plots below show the raw plant G_vd(s) behaviour before any compensation.

![Initial Open-Loop Plant Bode and Root Locus](initial_open_loop.png)

**Key observations from the plant Bode plot:**
- DC gain ≈ 29.5 dB (= 30 V input gain)
- Large resonance peak at f_LC = 1.79 kHz
- Phase drops sharply through −180° near the LC resonance
- ESR zero at 132.6 kHz partially recovers phase at high frequencies
- Without compensation the plant is conditionally stable and poorly damped

---

## 9.6 Design Targets

| Target | Value | Rationale |
|--------|-------|-----------|
| Crossover frequency f_c | 4,000 Hz | Below f_LC/2 is too slow; above causes phase issues |
| Phase margin | ≥ 45° | We target ≥ 50° for good transient response |
| Gain margin | ≥ 10 dB | Protection against resonance peaking |
| **Phase at 0 dB crossing** | **> −180°** | **Mandatory for stability** |

---

## 9.7 Compensator Evaluation

### ❌ 9.7.1 Type I Compensator — REJECTED

#### Transfer Function

```
G_c(s) = K_c / s
```

A pure integrator (one pole at the origin). This gives −20 dB/decade gain rolloff and a fixed **−90°** phase contribution.

#### Design Parameters

| Parameter | Value |
|-----------|-------|
| Target crossover f_c | 4,000 Hz |
| Calculated K_c | 56,669.77 |
| Zero | None |

#### Phase Analysis at f_c = 4,000 Hz

```
∠G_c(j·2π·4000) = −90.00°          [pure integrator, no zero]
∠G_p(j·2π·4000) = −171.81°         [from plant at 4 kHz]

∠T(j·2π·4000) = −90.00° + (−171.81°) = −261.81°

Phase Margin = 180° + (−261.81°) = −81.81°
```

#### MATLAB Results

```
===== TYPE I COMPENSATOR =====
Kc                = 56669.77
Phase of Gc at fc = −90.00°
Phase of Gp at fc = −171.81°
Phase of T  at fc = −261.81°   ← at the 0 dB crossing
Phase Margin      = −81.81°    ← NEGATIVE → UNSTABLE
Gain Margin       = −32.93 dB  ← NEGATIVE → UNSTABLE
Gain crossover    = 4,000.00 Hz
```

#### Bode Plot

![Type I Compensator Open-Loop Response](Added_PI_Type_I.png)

**Reading from the plot:**
- Magnitude crosses 0 dB at ≈ 4 kHz (as designed)
- At that same frequency, the **phase is approximately −260° to −270°**
- This is **far below −180°** — the system is **unstable**
- The phase never recovers above −180° near the crossover region

#### Why Type I Fails

> The integrator contributes a fixed −90° of phase with no zeros to compensate. At 4 kHz the plant has already consumed −171.81° of phase. Adding −90° from the integrator gives a total of −261.81° — which is 81.81° **below** the −180° stability limit. No amount of gain adjustment can fix this; the architecture itself is incapable of producing a stable loop for this plant.

---

### ❌ 9.7.2 Type II Compensator — REJECTED

#### Transfer Function

```
G_c(s) = K_c × (1 + s/ω_z) / (s × (1 + s/ω_p))
```

One zero added to provide phase boost. One additional high-frequency pole to roll off gain.

#### Design Parameters

| Parameter | Value |
|-----------|-------|
| Target crossover f_c | 4,000 Hz |
| Zero f_z (placed at f_LC) | 1,788.37 Hz |
| HF Pole f_p | 50,000 Hz |
| Calculated K_c | 23,204.02 |

#### Phase Analysis at f_c = 4,000 Hz

```
∠G_c(j·2π·4000) = −90° + arctan(4000/1788.37) − arctan(4000/50000)
                 = −90° + 65.94° − 4.57°
                 = −28.63°

∠G_p(j·2π·4000) = −171.81°         [plant phase at 4 kHz]

∠T(j·2π·4000) = −28.63° + (−171.81°) = −200.44°

Phase Margin = 180° + (−200.44°) = −20.44°
```

#### MATLAB Results

```
===== TYPE II COMPENSATOR =====
Kc                = 23204.02
fz                = 1788.37 Hz
fp                = 50000.00 Hz
Phase of Gc at fc = −28.66°
Phase of Gp at fc = −171.81°
Phase of T  at fc = −200.47°   ← at the 0 dB crossing
Phase Margin      = −20.47°    ← NEGATIVE → UNSTABLE
Gain Margin       = −23.57 dB  ← NEGATIVE → UNSTABLE
Gain crossover    = 4,000.00 Hz
```

#### Bode Plot

![Type II Compensator Open-Loop Response](Added_PI_Type_II.png)

**Reading from the plot:**
- Magnitude crosses 0 dB at ≈ 4 kHz (as designed)
- At that same frequency, the **phase is approximately −200°**
- This is **still below −180°** — the system is still **unstable**
- The single zero at 1,788 Hz provides only +28° net phase boost — not enough

#### Why Type II Fails

> Adding one zero near the LC pole (1,788 Hz) recovers some phase, but the single zero can only contribute a finite phase boost. At 4 kHz, the one zero provides +65.94° but the integrator takes back −90° and the HF pole takes −4.57°, for a net compensator phase of **−28.63°**. Combined with the plant's −171.81°, the total is −200.44° — still 20.44° below the −180° stability boundary.
>
> **The fundamental problem:** A single zero cannot provide enough phase boost to overcome this plant's phase lag near the crossover frequency. Two zeros are needed.

---

### ✅ 9.7.3 Type III Compensator — SELECTED

#### Transfer Function

```
G_c(s) = K_c × (1 + s/ω_z1) × (1 + s/ω_z2) / (s × (1 + s/ω_p1) × (1 + s/ω_p2))
```

Two zeros for double phase boost, two high-frequency poles for noise rejection.

#### Design Parameters

| Parameter | Value | Purpose |
|-----------|-------|---------|
| Target crossover f_c | 4,000 Hz | Good bandwidth/stability balance |
| Zero 1, f_z1 | 1,200 Hz | Phase boost below LC resonance |
| Zero 2, f_z2 | 1,800 Hz | Phase boost near LC resonance |
| HF Pole 1, f_p1 | 50,000 Hz | High-frequency noise rejection |
| HF Pole 2, f_p2 | 132,600 Hz | Matches ESR zero region |
| Calculated K_c | 6,706.75 rad/s | Achieves unity gain at f_c |

#### Phase Analysis at f_c = 4,000 Hz

```
∠G_c(j·2π·4000) = −90°
                 + arctan(4000/1200)    = +73.30°   [zero 1]
                 + arctan(4000/1800)    = +65.78°   [zero 2]
                 − arctan(4000/50000)   = −4.57°    [pole 1]
                 − arctan(4000/132600)  = −1.73°    [pole 2]
                 = +42.77°

∠G_p(j·2π·4000) = −171.81°

∠T(j·2π·4000) = +42.77° + (−171.81°) = −129.04°

Phase Margin = 180° + (−129.04°) = +50.96° ✓
```

#### MATLAB Results

```
=============================================
SECTION 9.1 TO 9.3
=============================================
Gpwm   = 0.333333
H      = 0.178571
f_LC   = 1788.37 Hz
f_ESR  = 132629.12 Hz
f_load = 338.34 Hz

=============================================
CORRECTED TYPE III TUNING
=============================================
Target crossover fc = 4000.00 Hz
fz1 = 1200.00 Hz
fz2 = 1800.00 Hz
fp1 = 50000.00 Hz
fp2 = 132600.00 Hz

Plant at target crossover:
|Gp(jwc)| = 0.443495   (−7.06 dB)
Phase(Gp) = −171.81°

Compensator gain calculation:
Required |Gc(jwc)| = 2.254884   (+7.06 dB)
Calculated Kc      = 6706.752183 rad/s

=============================================
OPEN LOOP MARGINS
=============================================
Gain Margin       = Inf (no phase crossover — phase never reaches −180°)
Phase Margin      = 50.96°   ✓
Gain crossover    = 4,000.00 Hz
Phase crossover   = not found

=============================================
MANUAL CHECK AT TARGET CROSSOVER
=============================================
Phase(Gc) at fc = +42.77°
Phase(T)  at fc = −129.04°
Manual PM       = 180° + (−129.04°) = 50.96°  ✓
```

#### Bode Plot (Open-Loop with Type III)

![Type III Compensator Open-Loop and Closed-Loop Response](Added_PI_Type_III.png)

**Reading from the plot:**
- Magnitude crosses 0 dB at ≈ 4 kHz (as designed)
- At that same frequency, the **phase is approximately −129°**
- This is **well above −180°** — the system is **stable with 50.96° of margin**
- The gain margin is **infinite** — the phase never even reaches −180°, so it can never become unstable from gain increase alone

#### Phase Margin Sweep (f_c from 3 kHz to 5 kHz)

| Target f_c (Hz) | Phase Margin (°) | Gain Margin | Gain Crossover (Hz) |
|----------------|-----------------|-------------|---------------------|
| 3,000 | 44.42 | Inf | 3,000 |
| 3,500 | 47.83 | Inf | 3,500 |
| **4,000** | **50.96** | **Inf** | **4,000** |
| 4,500 | 53.59 | Inf | 4,500 |
| 5,000 | 55.75 | Inf | 5,000 |

> **Selected f_c = 4,000 Hz** as the primary design point with 50.96° phase margin, which comfortably exceeds the 45° target and provides robust stability.

#### Practical Op-Amp Component Values

Implementation using a single op-amp (LM358, TL072, or OPA2337) in inverting configuration with R_f = 100 kΩ:

| Component | Symbol | Calculated | Rounded | Function |
|-----------|--------|-----------|---------|----------|
| Input resistor | R_i | — | 10 kΩ | Sets input impedance |
| Feedback resistor | R_f | — | 100 kΩ | Sets mid-band gain |
| Feedback cap 1 | C_z1 | 1,326.29 pF | 1.3 nF | Zero at f_z1 = 1,200 Hz |
| Feedback cap 2 | C_z2 | 884.19 pF | 820 pF / 910 pF | Zero at f_z2 = 1,800 Hz |
| HF rolloff cap 1 | C_p1 | 31.83 pF | 33 pF | Pole at f_p1 = 50,000 Hz |
| HF rolloff cap 2 | C_p2 | 12.00 pF | 12 pF | Pole at f_p2 = 132,600 Hz |

**Verification:**
```
f_z1 check: 1 / (2π × 100k × 1.3n)  = 1,223 Hz  ≈ 1,200 Hz ✓
f_z2 check: 1 / (2π × 100k × 820p)  = 1,941 Hz  ≈ 1,800 Hz ✓
f_p1 check: 1 / (2π × 100k × 33p)   = 48,229 Hz ≈ 50,000 Hz ✓
f_p2 check: 1 / (2π × 100k × 12p)   = 132,600 Hz           ✓
```

#### Closed-Loop Step Response

```
=============================================
CLOSED LOOP STEP RESPONSE INFO
=============================================
Rise Time     = 0.055 ms
Settling Time = 0.752 ms  (2% band)
Overshoot     = 11.47%
Peak          = 1.1147
```

---

## 9.8 Stability Summary — All Three Types

### Comparison at 0 dB Magnitude Crossing (f_c = 4,000 Hz)

| | Type I | Type II | Type III |
|--|--------|---------|----------|
| **Zeros** | 0 | 1 | **2** |
| **HF Poles** | 0 | 1 | **2** |
| **∠G_c at f_c** | −90.00° | −28.66° | **+42.77°** |
| **∠G_p at f_c** | −171.81° | −171.81° | −171.81° |
| **∠T at 0 dB crossing** | −261.81° | −200.47° | **−129.04°** |
| **Phase > −180° at 0 dB?** | ❌ No | ❌ No | ✅ Yes |
| **Phase Margin** | −81.81° ❌ | −20.47° ❌ | **+50.96°** ✅ |
| **Gain Margin** | −32.93 dB ❌ | −23.57 dB ❌ | **Inf** ✅ |
| **Verdict** | **UNSTABLE** | **UNSTABLE** | **STABLE** |

### Bode Plot of Open-Loop Bode Phase at the 0 dB Crossing

```
                              Phase at 0dB crossing
                              ─────────────────────
  Type I   →   −261.81°   ████████████████████████   FAR BELOW −180° ❌
  Type II  →   −200.47°   ████████████████           BELOW −180°     ❌
  −180° boundary           ───────────────────────── 
  Type III →   −129.04°                              ABOVE −180°     ✅
```

---

## 9.9 Stability Summary (Bode Plot Description — Type III)

The open-loop Bode plot of the Type III compensated system shows:

- **At low frequency:** Integrator action gives −20 dB/decade slope with very high gain for good DC regulation (zero steady-state error)
- **At ~1.2–1.8 kHz:** The dual zero pair flattens the gain curve and provides a strong +42.77° phase boost at 4 kHz
- **At 1.79 kHz:** The LC double pole adds −40 dB/decade, but the compensator zeros partially compensate
- **At 4 kHz crossover:** Gain = 0 dB with phase = −129.04° → Phase margin = **50.96°** ✓
- **At 50 kHz and 132.6 kHz:** Compensator poles add additional roll-off for noise rejection
- **Gain margin: Infinite** — the phase never reaches −180° (system cannot be made unstable by gain increase alone)

---

## 9.10 MATLAB Files Reference

| File | Description | Key Output |
|------|-------------|-----------|
| `Initial_open_loop_code.m` | Plant G_vd(s) Bode plots and root locus | Shows raw plant without compensation |
| `Added_PI_Type_I_code.m` | Type I compensator design | PM = −81.81° ❌ Unstable |
| `Added_PI_Type_II_code.m` | Type II compensator design | PM = −20.47° ❌ Unstable |
| `Added_PI_Type_III_code.m` | **Type III compensator — final design** | **PM = +50.96° ✅ Stable** |

---

## 9.11 Key Design Insight

> **Why the plant phase at 4 kHz makes Type I and Type II impossible:**
>
> The effective plant G_p(s) = G_pwm × H × G_vd(s) has a phase of **−171.81°** at 4 kHz. This means any compensator used must contribute **positive phase** (i.e., its own phase must be greater than −8.19°) just to be at the boundary of stability — and significantly more to achieve acceptable phase margin.
>
> - **Type I:** Compensator phase = −90.00° → total = −261.81° → PM = −81.81° ❌
> - **Type II:** Compensator phase = −28.66° → total = −200.47° → PM = −20.47° ❌
> - **Type III:** Compensator phase = **+42.77°** → total = −129.04° → PM = **+50.96°** ✅
>
> Only the dual-zero Type III compensator provides **positive compensator phase** at the crossover frequency, lifting the total loop phase above −180° and achieving stable, well-margined operation.