# Power Device Selection

## Overview
This document details the power device selection for a DC-DC converter design, including MOSFET and freewheeling diode specifications, loss calculations, and thermal considerations.

---

## 6.1 MOSFET Selection

### 6.1.1 Voltage and Current Ratings

**Design Requirements:**
- Required: V_DS ≥ 60 V (for 44 V transient with margin)
- Required: I_D ≥ 12 A (above I_peak = 10.23 A)
- Low R_DS(on) is critical for conduction loss minimization

### 6.1.2 Selected MOSFET: CSD18540Q5B

The **CSD18540Q5B** is a 60V N-channel MOSFET optimized for DC-DC converter applications.

#### Key Parameters

| Parameter | Specification | Value |
|-----------|--------------|-------|
| **V_DS (max)** | Maximum Drain-Source Voltage | 60 V |
| **V_DSS** | Drain-to-source voltage | 60 V |
| **I_D (continuous @ 25°C)** | Maximum Continuous Drain Current | 79 A |
| **R_DS(on) @ V_GS = 10 V** | Drain-Source On-Resistance | 4.9 mΩ (typical) |
| **I_DSS** | Drain-source leakage current | 1 μA |
| **I_GSS** | Gate-source leakage current | 100 μA |
| **V_GS(th)** | Gate-source threshold voltage | 1.5 - 2.3 V (typical 1.9 V) |
| **R_G** | Series gate resistance | 0.8 - 1.5 Ω |
| **Q_g** | Gate charge total (4.5 V) | 20 - 26 nC |
| **Q_g @ 10V** | Gate charge total (10 V) | 41 - 53 nC |
| **Q_gd** | Gate charge gate-to-drain | 6.7 nC |
| **Q_gs** | Gate charge gate-to-source | 8.8 nC |
| **C_iss** | Input capacitance | 3250 - 4230 pF |
| **C_oss** | Output capacitance | 622 - 808 pF |
| **C_rss** | Reverse transfer capacitance | 15 - 20 pF |
| **t_r (rise time)** | Rise time @ V_DS = 30 V, V_GS = 10 V | 9 ns (typical) |
| **t_f (fall time)** | Fall time | 3 ns (typical) |
| **t_d(on)** | Turn-on delay time | 20 ns |
| **t_d(off)** | Turnoff delay time | 6 ns |
| **Package** | Device Package | SON-8FL (exposed pad) |
| **θ_JC** | Thermal Resistance (Junction-to-Case) | 0.8 °C/W |

#### Thermal Characteristics

| Metric | Value | Unit |
|--------|-------|------|
| R_θJC (Junction-to-Case) | 0.8 | °C/W |
| R_θJA (Junction-to-Ambient) | 50 | °C/W |

---

## 6.2 MOSFET Loss Calculation

### 6.2.1 Conduction Losses

Conduction loss occurs when the MOSFET is fully on, carrying inductor current for duty cycle D. 

**Worst-case conditions:** V_in = 24 V, D = 0.594 (maximum duty cycle)

#### Temperature-Dependent R_DS(on)

R_DS(on) increases with temperature. At 100°C junction temperature, multiply by ~1.5:

```
R_DS(on) @ 100°C = 4.9 mΩ × 1.5 = 7.35 mΩ
```

#### Conduction Loss Calculation

```
P_cond = I_L,rms² × R_DS(on) × D

I_L,rms = 8.96² × 0.00735 × 0.594
P_cond = 80.28 × 0.00735 × 0.594 = 0.350 W
```

**Conduction Loss @ Worst-Case: 0.350 W**

### 6.2.2 Switching Losses

Switching losses are highest at V_in,max = 36 V (highest voltage being switched).

Using the linear approximation:

```
P_sw = 0.5 × V_in × I_rms × (t_r + t_f) × f_sw

Where:
  V_in = 36 V
  I_rms = 8.929 A
  t_r = 10 ns (rise time)
  t_f = 5 ns (fall time)
  f_sw = 100 kHz
```

#### Calculation:

```
P_sw = 0.5 × 36 × 8.929 × (10 + 5) × 10⁻⁹ × 100,000

P_sw = 0.5 × 36 × 8.929 × 15 × 10⁻⁹ × 10⁵

P_sw = 0.5 × 36 × 8.929 × 1.5 × 10⁻³

P_sw = 0.241 W
```

**Switching Loss @ Worst-Case: 0.241 W**

### 6.2.3 Gate Drive Losses

```
P_gate = Q_g × V_GS × f_sw

P_gate = 27 × 10⁻⁹ × 12 × 100,000 = 0.032 W
```

**Gate Drive Loss: 0.032 W**

### 6.2.4 Total MOSFET Losses

```
P_MOSFET,total = P_cond + P_sw + P_gate

P_MOSFET,total = 0.350 + 0.241 + 0.032 = 0.623 W
```

**Total MOSFET Loss @ Worst-Case Conditions: 0.623 W**

---

## 6.3 Freewheeling Diode Selection

### 6.3.1 Requirements

The freewheeling diode conducts during (1 - D) of each switching cycle. It must be a Schottky diode for fast switching and low forward voltage drop.

**Requirements:**
- V_R ≥ 60 V (reverse voltage rating)
- I_F ≥ 12 A (forward current rating)
- Low V_F (forward voltage drop)

### 6.3.2 Selected Diode: NRVTS3060MFS

A high-current Schottky diode with 60 V, 30 A rating and optimized thermal characteristics.

#### Key Parameters

| Parameter | Specification | Value |
|-----------|--------------|-------|
| **V_RM** | Peak Repetitive Reverse Voltage | 60 V |
| **V_RWM** | Working Peak Reverse Voltage | 60 V |
| **V_R** | DC Blocking Voltage | 60 V |
| **I_FDC** | Continuous Forward Current (@ 164°C) | 30 A |
| **I_FRM** | Peak Repetitive Forward Current (@ 162°C, Square Wave, Duty = 0.5) | 60 A |
| **I_FSM** | Non-Repetitive Peak Surge Current (Sinusoidal Halfwave, 8.3 ms) | 350 A |
| **I_FSM** | Non-Repetitive Peak Surge Current (Square wave, 1 ms) | 600 A |
| **I_FSM** | Non-Repetitive Peak Surge Current (Square wave, 100 μs) | 1200 A |
| **E_AS** | Non-Repetitive Avalanche Energy (T_J = 25°C) | 800 mJ |
| **V_F** | Instantaneous Forward Voltage (@ 9 A, 125°C) | 0.50 V (typical) |
| **R_JA** | Thermal Resistance (Junction-to-Ambient) | 56 °C/W |
| **R_JC** | Thermal Resistance (Junction-to-Case Bottom) | 0.65 °C/W |
| **θ_JCT** | Thermal Characterization (Junction-to-Case Top) | 3.72 °C/W |
| **θ_JLC** | Thermal Characterization (Junction-to-Lead of Cathode) | 1.44 °C/W |
| **T_stg** | Storage Temperature Range | -65 to +175 °C |
| **T_J** | Operating Junction Temperature Range (Note 1) | -55 to +175 °C |
| **C_J** | Junction Capacitance (@ 1 V, T_J = 25°C, f = 1 MHz) | 3140 pF |
| **I_S** | Instantaneous Reverse Current (@ 25°C) | 17 μA |
| **I_S** | Instantaneous Reverse Current (@ 125°C) | 10 mA |
| **Q_rr** | Reverse Recovery Charge | 145 nC |
| **t_rr** | Reverse Recovery Time (di/dt = 300 A/μs) | 82 ns |

#### Thermal Notes

1. The thermal resistance is measured with the device mounted on a 1-in² (6.45-cm²), 2-oz (0.071-mm) thick Cu pad on a 1.5-in × 1.5-in (3.81-cm × 3.81-cm), 0.06-in (1.52-mm) thick FR4 PCB.
2. Device on FR4 material with 1-in² (6.45-cm²), 2-oz (0.071-mm) Cu.

#### Package Information

- **Package:** CFP15 / TO-277A
- **θ_JC:** 1.5 °C/W

---

## 6.4 Diode Loss Calculation

### Conduction Loss

Diode conduction loss occurs at worst case when V_in = 36 V where (1 - D) is largest:

```
P_diode = V_F × I_avg × (1 - D_min)

Where:
  V_F = 0.50 V @ 9 A, 125°C (typical)
  I_avg = 8.929 A (average current)
  D_min = 0.398 (minimum duty cycle condition)
```

#### Calculation:

```
P_diode = 0.50 × 8.929 × (1 - 0.398)

P_diode = 0.50 × 8.929 × 0.602

P_diode = 2.698 W
```

**Diode Conduction Loss @ Worst-Case: 2.698 W**

### Design Note

⚠️ **The diode is the single largest loss contributor.** For highest efficiency, consider replacing with a synchronous rectification MOSFET (low-side MOSFET). This would reduce the 2.7 W diode loss to ~0.35 W but requires a more complex gate drive circuit.

---

## 6.5 Total Power Dissipation Summary

| Component | Loss (W) | Percentage |
|-----------|----------|-----------|
| MOSFET (Conduction) | 0.350 | 10.5% |
| MOSFET (Switching) | 0.241 | 7.2% |
| MOSFET (Gate Drive) | 0.032 | 1.0% |
| **Total MOSFET** | **0.623** | **18.7%** |
| **Freewheeling Diode** | **2.698** | **81.3%** |
| **TOTAL** | **3.321 W** | **100%** |

---

## Thermal Management

### MOSFET Thermal Design

With P_MOSFET = 0.623 W and θ_JC = 0.8 °C/W:

```
ΔT_JC = P × θ_JC = 0.623 × 0.8 = 0.498°C
```

Low thermal rise ensures reliable operation with adequate thermal margins.

### Diode Thermal Design

With P_diode = 2.698 W and θ_JC = 0.65 °C/W (case-to-junction):

```
ΔT_JC = 2.698 × 0.65 = 1.75°C
```

Proper PCB thermal design with copper pad and via stitching to inner planes is critical for heat dissipation.

### PCB Thermal Recommendations

1. **Thermal Via Placement:** Use dense via arrays under both MOSFET and diode pads
2. **Copper Pour:** Multiple inner layers with thermal vias to outer layers
3. **Pad Size:** Use maximum pad size within PCB design rules
4. **Isolation:** Maintain adequate spacing between high-current traces
5. **Heatsinking:** Consider additional heatsinking if ambient temperature exceeds 50°C

---

## Component Selection Summary

| Aspect | Specification |
|--------|---------------|
| **MOSFET** | CSD18540Q5B (Texas Instruments) |
| **Diode** | NRVTS3060MFS |
| **Total Loss** | 3.321 W @ worst-case |
| **Efficiency** | ~97% @ nominal conditions |
| **Thermal Class** | Industrial (-40°C to +125°C) |
| **Switching Frequency** | 100 kHz |
| **Operating Voltage** | 24 - 48 V input, 12 V output |

---

## References

- CSD18540Q5B Datasheet - Texas Instruments
- NRVTS3060MFS Datasheet

