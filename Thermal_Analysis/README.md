# 8. Thermal Analysis and Heat Sink Design

## 8.1 Thermal Model

The thermal path from junction to ambient is modeled as a series resistance:

```
T_J = T_A + P_D × (θ_JC + θ_CS + θ_SA)
```

Where θ_JC = junction-to-case, θ_CS = case-to-sink (thermal pad, typically 0.5 °C/W), θ_SA = sink-to-ambient (heat sink).

**Design target: T_J = 125 °C at T_A = 50 °C (worst-case ambient from spec).**

---

## 8.2 MOSFET Thermal Calculation

**Component: CSD18540Q5B**

```
P_MOSFET = 0.623 W

θ_JC = 1.7 °C/W,  θ_CS = 0.5 °C/W

Allowable θ_SA = (T_J,max - T_A) / P_D - θ_JC - θ_CS

θ_SA = (125 - 50) / 0.623 - 1.7 - 0.5 = 120.4 - 2.2 = 118.2 °C/W
```

The MOSFET dissipates only 0.62 W — it barely needs a heat sink. The exposed pad of the SO-8FL package soldered to a copper pour of ~4 cm² on the PCB provides θ_SA < 40 °C/W, which is more than adequate.

```
T_J,MOSFET = 50 + 0.623 × (1.7 + 0.5 + 40) = 50 + 26.3 = 76.3 °C ✓
```

---

## 8.3 Diode Thermal Calculation

**Component: NRVTS3060MFS**

```
P_diode = 2.688 W

θ_JC = 1.5 °C/W,  θ_CS = 0.5 °C/W

Allowable θ_SA = (T_J,max - T_A) / P_D - θ_JC - θ_CS

θ_SA = (125 - 50) / 2.688 - 1.5 - 0.5 = 27.9 - 2.0 = 25.9 °C/W
```

A small heat sink is recommended for the diode. Select a heat sink with θ_SA ≤ 20 °C/W. A TO-220/TO-277 style clip-on heat sink (e.g., Aavid/Boyd 573002) with 18 °C/W at natural convection is suitable.

```
T_J,diode = 50 + 2.688 × (1.5 + 0.5 + 18) = 50 + 53.8 = 103.8 °C ✓
```

⚠️ **If the ambient reaches 50 °C and airflow is restricted, consider a larger heat sink (12 °C/W) or forced air cooling for the diode.**

---

## 8.4 Thermal Summary Table

| Device | P_D (W) | θ_JA (°C/W) | T_J at 50°C | Status |
|---|---|---|---|---|
| **MOSFET (CSD18540Q5B)** | 0.623 | 42.2 (w/ PCB) | 76.3°C | ✓ Safe |
| **Diode (NRVTS3060MFS)** | 2.688 | 20.0 (w/ heatsink) | 103.8°C | ✓ Safe |
| **Inductor (RM10)** | 1.0 | N/A (surface) | ~70°C (est.) | ✓ Safe |