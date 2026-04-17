# Inductor Design (RM Ferrite Core)

## 3. Inductor Design (RM Ferrite Core)

### 3.1 Inductance Value Calculation

The inductance value is set by the desired inductor current ripple. We chose a ripple ratio of 30 % of maximum load current — this is a standard trade-off giving reasonable inductor size while keeping RMS current close to DC:

```
ΔI_L = 0.30 × I_out_max = 0.30 × 8.929 = 2.679 A (peak-to-peak)
```

**Buck converter inductance in CCM:**

```
L = (V_in - V_out) × D / (f_sw × ΔI_L)
```

We must check both input voltage extremes. The worst case for ripple is at maximum V_in (highest voltage across L during on-time):

```
L = (V_in_max - V_out) × D_min / (f_sw × ΔI_L)
L = (36 - 14) × 0.389 / (100,000 × 2.679)
L = 22 × 0.389 / 267,900 = 8.556 / 267,900
L = 31.9 μH
```

**Verification at minimum V_in:**

```
L = (24 - 14) × 0.583 / (100,000 × 2.679) = 5.833 / 267,900 = 21.8 μH
```

The V_in_max case governs. We select:

```
L_design = 33 μH (next standard value above 31.9 μH)
```

---

### 3.2 Peak and RMS Inductor Current

**With L = 33 μH, the actual ripple at V_in = 36 V:**

```
ΔI_L = (36 - 14) × 33 × 10^-6 / (100,000 × 33 × 10^-6) = 8.556 / 3.3 = 2.593 A
```

**Peak and minimum currents:**

```
I_L_peak = I_out_avg + ΔI_L/2 = 8.929 + 1.296 = 10.225 A
I_L_min = I_out_min - ΔI_L/2 = 3.571 - 1.296
I_L_rms = √(I_out_avg² + (ΔI_L)²/12) = √(8.929² + 2.593²/12) = √(79.73 + 0.56) = 8.960 A
```

---

### 3.3 CCM Verification

The converter stays in CCM when I_out > ΔI/2. At minimum load:

```
I_out_min = 3.571 A > ΔI_L/2 = 1.296 A → CCM confirmed at all loads
```

---

### 3.4 Core Selection — RM10 Ferrite

From the RM ferrite core family, we select the **RM10** core. Key considerations:

| Core | A_L (nH/turn²) | A_e (mm²) | L_e (mm) | Window (mm²) | Suitability |
|------|---|---|---|---|---|
| **RM6** | 250 | 37 | 28.2 | 10 | Too small – saturates |
| **RM10** | 400 | 97 | 44.6 | 42 | **Selected** |
| **RM12** | 530 | 146 | 52.0 | 60 | Would work – oversized |
| **RM14** | 1000 | 200 | 59.8 | 83 | Significantly oversized |

**RM10 core data** (3C60 or 3C65 ferrite material): A_L = 400 nH/turn², A_e = 97 mm², L_e = 44.6 mm, B_sat = 0.38 T at 100 °C.

---

#### 3.4.1 Number of Turns

```
N = √(L / A_L) = √(33 × 10^-6 / 400 × 10^-9) = √(82.5) = 9.08 turns → use N = 9 turns
```

**Actual inductance with 9 turns:**

```
L_actual = A_L × N² = 400 nH × 81 × 400 pH = 32.4 μH (acceptable, within 2 % of target)
```

---

#### 3.4.2 Flux Density Check

Peak flux density must remain below 0.3 T (our design limit, well below the 0.38 T saturation point):

```
B_peak = L × I_L_peak / (N × A_e)
B_peak = 32.4 × 10^-6 × 10.225 / (9 × 97 × 10^-6)
B_peak = 331.3 × 10^-6 / 873 × 10^-6 = 0.379 T → **EXCEEDS 0.3 T LIMIT!**
```

> **The ungapped RM10 produces excessive flux density. We need an air gap to reduce effective A_e and bring B_peak below 0.3 T.**

---

#### 3.4.3 Air Gap Design

To achieve B_peak = 0.25 T (giving 17 % margin to our 0.3 T limit), we need:

```
L_required = B_peak × N × A_e / I_L_peak
L_required = 0.25 × 9 × 97 × 10^-6 / 10.225 = 21.3 μH
```

Wait — this gives a lower inductance than needed. Instead, we increase turns to maintain L while reducing flux density. **With N = 12 turns:**

```
A_e_effective = L × I_L_peak / (N × B_peak) = 33 × 10^-6 × 10.225 / (12 × 97 × 10^-6)
B_peak = 337.4 × 10^-6 / 1164 × 10^-6 = 0.290 T ✓ (below 0.3 T)
```

**The required gap length:**

```
l_gap = 4π × 10^-7 × 97 × 10^-6 × (1/229×10^-6 - 1/400×10^-6)
l_gap = 1.219 × 10^-10 × (4.367 × 10^6 - 2.5 × 10^6)
l_gap = 1.219 × 10^-10 × 1.867 × 10^6 = 0.228 mm
```

**In practice, the gap is split across the center leg — so use 0.115 mm spacers on each side. RM10 gapped cores are commercially available with various A_L values; select one with A_L ≈ 230 nH/turn².**

---

### 3.5 Wire Selection

For 100 kHz operation, skin depth in copper:

```
δ = 66.2 / √(f) = 66.2 / √(100,000) = 0.209 mm
```

Wire diameter should not exceed 2δ = 0.418 mm (diameter) or equivalently use Litz wire with multiple strands of AWG 30 (0.255 mm) to minimize skin and proximity effects.

**Required copper area for J ≤ 500 A/cm² at I_rms = 8.96 A:**

```
A_cu = I_rms / J_max = 8.96 / 500 = 0.01792 cm² = 1.792 mm²
```

**AWG 26 cross-section is 0.129 mm². Required parallel strands:**

```
n_strands = 1.792 / 0.129 = 13.9 → use 14 strands of AWG 26 Litz wire
```

**Window fill check:** 12 turns × 14 strands × 0.129 mm² × 1.3 (insulation factor) = 28.2 mm². RM10 window area = 42 mm², which is acceptable for hand-wound Litz.

---

### 3.6 Inductor Losses

#### DC Resistance of the Winding

**Mean turn length for RM10 ≈ 48 mm. Total wire length = 12 × 0.048 m = 0.576 m per strand.**

```
R_DC = ρ × l_wire / A_cu
R_DC = (1.72 × 10^-8 Ω·m × 0.576) / (14 × 0.129 × 10^-6)
R_DC = 9.91 × 10^-9 / 1.806 × 10^-6 = 5.5 mΩ
```

**Copper loss (AC factor = 1.3 for Litz):**

```
P_cu = I_L_rms² × R_DC × H_cu = 1.3 × (8.96)² × 0.0055 × 1.3 = 0.574 W
```

#### Core Loss (Steinmetz Estimate for 3C60 at 100 kHz, ΔB = 0.10 T)

```
B_core = k × f^n × ΔB^m × V_core = 0.3 - 0.5 W (from manufacturer curves)
```

**Total inductor loss ≈ 0.9 - 1.1 W**

---

## Summary Table

| Parameter | Value | Unit |
|-----------|-------|------|
| **Inductance (design)** | 33 | μH |
| **Inductance (actual, 12T)** | 32.4 | μH |
| **Peak current** | 10.225 | A |
| **RMS current** | 8.960 | A |
| **Core type** | RM10 (gapped) | — |
| **Number of turns** | 12 | turns |
| **Wire type** | 14× AWG 26 Litz | — |
| **Air gap (per side)** | 0.115 | mm |
| **Peak flux density** | 0.290 | T |
| **DC winding resistance** | 5.5 | mΩ |
| **Copper loss (@ max I)** | 0.574 | W |
| **Core loss (estimate)** | 0.9–1.1 | W |
| **Total inductor loss** | ~1.5–1.7 | W |

---

## Design Notes

1. **RM10 with air gap** is the optimal choice for this application—it provides adequate inductance while maintaining B_peak within design limits.

2. **Litz wire (14× AWG 26)** minimizes AC losses at 100 kHz and is commercially available.

3. **The 0.115 mm center gap** can be implemented using standard insulating spacers or by stacking gapped RM10 cores designed for this air gap.

4. **Total inductor loss (~1.5–1.7 W)** is acceptable for a 125 W design (roughly 1.3–1.4 % loss).

5. **Flux density margin** of 0.09 T below saturation (0.29 T vs. 0.38 T) provides adequate margin for temperature and manufacturing tolerance.

---

*For PCB layout and thermal management of the inductor, refer to Section 6 of the design document.*