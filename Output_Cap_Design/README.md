# Output Capacitor Design

## 4. Output Capacitor Design

### 4.1 Ripple Voltage Budget

The total output ripple ≤ 100 mV (peak-to-peak) has two components: the capacitive ripple from charge/discharge of C_out, and the resistive ripple from ESR of C_out carrying the AC ripple current:

```
ΔV_out = ΔV_cap + ΔV_C ≤ 100 mV
```

We budget 70 mV to ESR and 30 mV to pure capacitance (ESR typically dominates in electrolytic/polymer capacitors):

```
ΔV_ESR = ΔI_L × ESR ≤ 70 mV
ΔV_C = ΔI_L / (8 × f_sw × C_out) ≤ 30 mV
```

---

### 4.2 ESR Requirement

```
ESR_max = ΔV_ESR / ΔI_L = 0.070 / 2.593 = 27.0 mΩ
```

This is a critical constraint. Most standard aluminum electrolytic capacitors have ESR > 50 mΩ at 100 kHz; we must use low-ESR polymer or ceramic technologies.

---

### 4.3 Capacitance Requirement

```
C_out_min = ΔI_L / (8 × f_sw × ΔV_C) = 2.593 / (8 × 100,000 × 0.030)
C_out_min = 2.593 / 24,000 = 108 μF
```

---

### 4.4 Capacitor Selection Strategy

A combination of capacitor technologies gives the best result:

| Component | Value | ESR | Voltage | Qty | Purpose |
|-----------|-------|-----|---------|-----|---------|
| **Polymer Aluminum** (e.g., Nichicon) | 100 μF | 12 mΩ | 25 V | 2 in parallel | Bulk capacitance, low ESR |
| **MLCC Ceramic** (e.g., 1210 X7R) | 10 μF | 2 mΩ | 25 V | 4 in parallel | High-frequency decoupling |

**Total capacitance: 2 × 100 + 4 × 10 = 240 μF (well above 108 μF minimum).**

**Parallel ESR (1/2∥) in parallel with (2∥) = 0.6 ÷ 0.6 = 0.46 mΩ effective.** At high frequency the MLCCs dominate and the effective ESR is extremely low.

**Capacitive ripple (worst-case):**

```
ΔV_cap_max = ΔI_L × ESR_eff + ΔI_L / (8 × f_sw × C)
= 2.593 × 0.005 + 2.593 / 192,000
= 13 + 13.5 = 27 mV ✓ well below 100 mV
```

---

### 4.5 Ripple Current Rating

The capacitor RMS ripple current:

```
I_C_rms = ΔI_L / √12 = 2.593 / 3.464 = 0.749 A
```

Each 100 μF polymer capacitor is typically rated for 3–4 A ripple current, so 2 in parallel handle 6–8 A — adequate with huge margin.

---

### 4.6 Voltage Derating

Output is 14 V; we use 25 V rated capacitors. Derating factor = 14/25 = 56 %, well within the standard 50 % derating guideline.

> **For the 44 V transient:** the output capacitor sees only 14 V (regulated output), so the transient does not stress the output caps. Input capacitors must handle the transient — see Section 5.

---

## Summary Table

| Parameter | Value | Unit |
|-----------|-------|------|
| **Total ripple budget** | 100 | mV |
| **ESR ripple budget** | 70 | mV |
| **Capacitive ripple budget** | 30 | mV |
| **Maximum ESR** | 27.0 | mΩ |
| **Minimum capacitance** | 108 | μF |
| **Selected total capacitance** | 240 | μF |
| **Polymer caps (100 μF)** | 2 | pieces |
| **Ceramic caps (10 μF)** | 4 | pieces |
| **Effective ESR (parallel)** | 0.46 | mΩ |
| **RMS ripple current** | 0.749 | A |
| **Rated voltage** | 25 | V |
| **Voltage derating** | 56 | % |

---

## Capacitor Bill of Materials

### Primary (Bulk): Polymer Aluminum
- **Component:** Nichicon UPW Series (or equivalent low-ESR polymer)
- **Value:** 100 μF, 25 V
- **ESR @ 100 kHz:** ~12 mΩ per piece
- **Quantity:** 2 pieces in parallel
- **Purpose:** Bulk energy storage, low ESR contribution

### Secondary (Decoupling): Ceramic MLCC
- **Component:** Murata GRM32ER71H106KA12L (or equivalent)
- **Value:** 10 μF, 25 V, X7R dielectric
- **ESR @ 100 kHz:** ~2 mΩ per piece
- **Quantity:** 4 pieces in parallel
- **Purpose:** High-frequency ripple attenuation

---

## Design Notes

1. **Two-tier capacitor strategy** minimizes total ESR while keeping the BOM reasonable:
   - Large polymer caps (100 μF) provide bulk storage and low mid-frequency ESR
   - Small ceramic caps (10 μF) handle high-frequency ripple where their superior ESR and low inductance dominate

2. **ESR of 27 mΩ maximum** is tight but achievable with modern polymer aluminum and ceramic technologies. Standard electrolytics (50+ mΩ) are insufficient.

3. **Capacitive ripple of 27 mV** is well below the 100 mV budget, leaving margin for component tolerance and aging.

4. **Ripple current margin** is extremely comfortable at 0.749 A on capacitors rated for 6–8 A per piece.

5. **Voltage derating at 56 %** is conservative and provides long capacitor life (polymer caps typically rated to 85 °C for >10,000 h at full voltage).

6. **PCB layout** is critical: keep capacitors physically close to the switching node to minimize parasitic inductance in the output loop. Use multiple vias per capacitor lead.

---

## Layout Recommendations

- Place the 2× 100 μF polymer caps as close as possible to the output node (Q pin of the buck converter)
- Surround with the 4× 10 μF ceramic caps in a circle around the polymer caps
- Use a solid ground plane and connect all capacitor grounds directly to the plane
- Keep trace lengths < 10 mm between capacitors and switching node
- Use at least 2–3 vias per pad to minimize inductance

---

*For input capacitor design and PCB layout, refer to Section 5 of the design document.*