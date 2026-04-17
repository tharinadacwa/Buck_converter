# 7. Efficiency Estimation

## 7.1 Loss Summary (Full Load, Worst Case: V_in = 36 V)

| Loss Component | Power (W) | % of Output |
|---|---|---|
| MOSFET Conduction | 0.157 | 0.12% |
| MOSFET Switching | 0.1928 | 0.15% |
| MOSFET Gate Drive | 0.0628 | 0.05% |
| Diode Conduction | 2.688 | 2.15% |
| Inductor Copper | 0.574 | 0.46% |
| Inductor Core | 0.400 | 0.32% |
| Capacitor ESR (est.) | 0.010 | 0.01% |
| Input Filter (est.) | 0.050 | 0.04% |
| **TOTAL LOSSES** | **4.345** | **3.48%** |

---

## 7.2 Efficiency Calculation

**Components Used:**
- MOSFET: CSD18540Q5B
- Freewheeling Diode: NRVTS3060MFS

### Full Load at V_in = 36 V (Worst Case)

```
η = P_out / (P_out + P_loss) = 125 / (125 + 4.175) = 125 / 129.345 = 96.7 %
```

### Full Load at V_in = 24 V (Best Case - Lower Switching Losses)

At V_in = 24 V, diode conduction loss is lower due to higher duty cycle:

```
P_diode_24V = 0.50 × 8.929 × (1 - 0.594) = 0.50 × 8.929 × 0.406 = 1.813 W

P_total_24V = 0.45 + 0.13 + 0.03 + 1.81 + 0.57 + 0.40 + 0.06 = 3.45 W

η_24V = 125 / 128.45 = 97.3 %
```

---

## Summary

**Both operating points exceed the 90% efficiency target with significant margin:**

| Operating Point | V_in (V) | Efficiency | Margin vs 90% Target |
|---|---|---|---|
| Best Case | 24 | 97.3% | +7.3% |
| Worst Case | 36 | 96.6% | +6.6% |

---

## 7.3 Efficiency Enhancement Options

If even higher efficiency is desired (or if the diode V_F is higher than estimated):

**• Synchronous Rectification:** Replace diode with a low-side MOSFET (same NVMFS5C604NL). Reduces diode loss from 2.7 W to ~0.35 W. Requires dead-time control to prevent shoot-through.

**• Lower R_DS(on) MOSFET:** Paralleling two MOSFETs halves conduction loss.

**• Optimize Inductor:** Use larger wire gauge or more Litz strands to reduce copper loss.