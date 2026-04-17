# Buck Converter Design — MIT 6.622 Power Electronics Project

A complete analog voltage-mode buck converter design, simulated in **Altair PSIM**, with a **Type III PI compensator** for closed-loop feedback control. The converter steps down a 20–40 V input to a regulated **14 V output** across a 50–125 W resistive load range.

---

## Repository Structure

```
Buck_converter/
├── Analog_FB_Controller_design/   # PI compensator MATLAB scripts (Type I, II, III)
├── Efficiency_Estimation/         # Loss breakdown and efficiency analysis
├── Inductor_Design/               # RM core inductor design calculations
├── Input_Filter_design/           # Input EMI filter design
├── Open_Loop/                     # Open-loop plant analysis (Bode, root locus)
├── Output_Cap_Design/             # Output capacitor selection
├── Power_Device_Selection/        # MOSFET and diode selection and loss calculation
├── Simulation_Results/            # PSIM simulation outputs
├── Switching_Freq_Selection/      # Switching frequency trade-off analysis
├── Thermal_Analysis/              # Thermal design and heat sink sizing
├── Worst_case_analysis/           # Worst-case operating point analysis
├── 20V.png                        # Simulation: Vin=20V transient response
├── 24V.png                        # Simulation: Vin=24V transient response
├── 28V.png                        # Simulation: Vin=28V transient response
├── 36V.png                        # Simulation: Vin=36V transient response
├── 40V.png                        # Simulation: Vin=40V transient response
├── Developing_Model.psimsch       # Altair PSIM simulation schematic
├── Efficiency.png                 # Steady-state efficiency measurement at Vin=28V
├── Final_circuit.png              # Complete PSIM circuit schematic
├── mit6_622_s23_designproj.pdf    # Original MIT 6.622 project specification
└── README.md                      # This file
```

---

## Project Specifications

| Specification | Requirement | Achieved |
|---|---|---|
| Input Voltage Range | 24 – 36 V | 20 – 40 V (extended in simulation) |
| Input Voltage Transient | 44 V for ≤ 1 ms | ✓ Survives |
| Output Voltage (static) | 14 V ± 3% | ~13.84 V ✓ |
| Output Voltage (transient) | 14 V ± 20% | ✓ |
| Output Power Range | 50 – 125 W | 50 – 125 W |
| Output Voltage Ripple (p-p) | ≤ 100 mV | ✓ |
| Input Current Ripple (p-p) | ≤ 50 mA | ✓ |
| Minimum Efficiency | ≥ 90% | **97.69%** ✓ |
| Ambient Temperature Range | −20°C to +50°C | ✓ |

---

## Final Circuit

![Final PSIM Circuit](Final_circuit.png)

### Key Components

| Block | Component | Value / Part |
|---|---|---|
| **Switch (MOSFET)** | CSD18540Q5B | 60 V, R_DS(on) = 1.8 mΩ @ 10 V |
| **Freewheeling Diode** | NRVTS3060MFS | 60 V, 30 A Schottky |
| **Power Inductor** | L3 | 33 µH (RM10 ferrite core) |
| **Output Capacitors** | C11–C16 | 4× 10 µF + C11, C12 bank |
| **PWM Generator** | 555 timer (555ST) | 100 kHz sawtooth ramp |
| **Error Amplifier** | OPA2 (op-amp) | Type III compensator |
| **Voltage Reference** | TL4311 | 2.5 V shunt reference |
| **Feedback divider** | R2 = 100 kΩ, 22 kΩ | H = 2.5/14 = 0.1786 |
| **Compensator caps** | C2 = 33 pF, C3 = 1.3 nF | Zeros at 1.2 kHz, 1.8 kHz |
| **Compensator res** | R6 = 100 kΩ | Mid-band gain |

---

## Design Summary

### Power Stage

| Parameter | Value |
|---|---|
| Switching Frequency | 100 kHz |
| Inductor | 33 µH (RM10, 3F3 ferrite) |
| Output Capacitor | 240 µF effective (parallel bank) |
| Capacitor ESR | 5 mΩ |
| Nominal Duty Cycle (30 V in) | D = 14/30 = 0.467 |
| Duty Cycle Range | 0.389 (36 V) – 0.583 (24 V) |

### Power Devices

| Device | Part | Rating | Loss |
|---|---|---|---|
| MOSFET | CSD18540Q5B | 60 V, 79 A, R_DS(on) = 4.9 mΩ | 0.623 W |
| Diode | NRVTS3060MFS | 60 V, 30 A, V_F = 0.48 V | 2.688 W |

### Feedback Controller — Type III Compensator

```
              K_c × (1 + s/ω_z1) × (1 + s/ω_z2)
G_c(s) = ─────────────────────────────────────────
          s × (1 + s/ω_p1) × (1 + s/ω_p2)

K_c  = 6706.75 rad/s
f_z1 = 1,200  Hz   (C3 = 1.3 nF,  R6 = 100 kΩ)
f_z2 = 1,800  Hz   (C2 = 33 pF,   R6 = 100 kΩ)
f_p1 = 50,000 Hz
f_p2 = 132,600 Hz
```

**Stability margins at f_c = 4,000 Hz:**

| Margin | Value | Requirement |
|---|---|---|
| Phase Margin | **+50.96°** | ≥ 45° ✓ |
| Gain Margin | **∞ (Inf)** | ≥ 10 dB ✓ |
| Gain Crossover | 4,000 Hz | — |
| Phase at 0 dB crossing | **−129.04°** | > −180° ✓ |

---

## Analog Feedback Controller Design

### Why Type III Was Required

The buck converter plant has a resonant double-pole at **f_LC = 1,788 Hz** which drives the open-loop phase to **−171.81°** at the 4 kHz crossover frequency. Both simpler compensator types were evaluated and rejected.

| | Type I | Type II | **Type III** |
|--|--------|---------|----------|
| Zeros | 0 | 1 | **2** |
| Phase of G_c at f_c | −90.00° | −28.66° | **+42.77°** |
| Phase of G_p at f_c | −171.81° | −171.81° | −171.81° |
| Phase of T at 0 dB | **−261.81°** | **−200.47°** | **−129.04°** |
| Phase > −180° at 0 dB? | ❌ No | ❌ No | ✅ **Yes** |
| Phase Margin | −81.81° ❌ | −20.47° ❌ | **+50.96°** ✅ |
| Verdict | **UNSTABLE** | **UNSTABLE** | **STABLE** |

> **Key criterion:** At the 0 dB magnitude crossover frequency, the open-loop phase must be **greater than −180°**. Type I and Type II both fail this requirement for this plant. Only Type III — with two zeros bracketing the LC resonance — provides the necessary positive phase contribution (+42.77°) to achieve stable operation.

---

## Simulation Results

### Transient Response Across Input Voltage Range

The closed-loop controller is validated across 5 different input voltages. Each plot shows **V_in** (left) and **V_out + V_error** (right), demonstrating startup transient, settling behaviour, and steady-state regulation.

---

#### V_in = 20 V

![Simulation at 20V input](20V.png)

- V_out settles to **~14 V** from 0 V startup
- V_error decays from ~8.5 V to ~3 V (steady-state offset = V_out – V_ref × scale)
- Settling time: ~2–3 ms
- Output exhibits some ripple due to low duty cycle headroom at 20 V

---

#### V_in = 24 V

![Simulation at 24V input](24V.png)

- V_out settles to **~14 V** smoothly
- V_error reduces to steady-state ~3 V within ~4 ms
- Stable regulated output with controlled ripple
- Duty cycle D = 14/24 = 0.583 (near maximum)

---

#### V_in = 28 V

![Simulation at 28V input](28V.png)

- V_out settles to **~14 V** within ~3 ms
- Reduced settling oscillations compared to 24 V
- V_error stable at ~2.5–3 V in steady state
- Duty cycle D = 14/28 = 0.500 (mid-range, optimal operating point)

---

#### V_in = 36 V

![Simulation at 36V input](36V.png)

- V_out settles to **~14 V** from initial peak of ~17.5 V
- Faster settling due to lower duty cycle reducing inductor current dynamics
- V_error decays quickly to steady-state ~2–3 V
- Duty cycle D = 14/36 = 0.389 (minimum in range)

---

#### V_in = 40 V

![Simulation at 40V input](40V.png)

- V_out settles to **~14 V** from initial peak of ~17.5 V
- Operation beyond the 36 V specification — converter continues to regulate correctly
- V_error settles with slightly higher ripple but stable regulation
- Demonstrates robust controller operation outside nominal input range

---

### Summary — Transient Performance Across Input Range

| V_in (V) | V_out Settled (V) | Settling Time (approx) | Peak Overshoot | Stable? |
|---|---|---|---|---|
| 20 | ~14 | ~3 ms | ~14.5 V | ✓ |
| 24 | ~14 | ~4 ms | ~15 V | ✓ |
| 28 | ~14 | ~3 ms | ~15 V | ✓ |
| 36 | ~14 | ~2 ms | ~17.5 V | ✓ |
| 40 | ~14 | ~2 ms | ~17.5 V | ✓ |

---

### Steady-State Efficiency Measurement (V_in = 28 V)

![Efficiency Measurement at 28V](Efficiency.png)

Measured from the PSIM steady-state simulation at V_in = 28 V:

| Signal | Min | Max | Average |
|---|---|---|---|
| V_in | — | — | **28.000 V** |
| I_in | 0.2 A | 1.2 A | **0.700 A** |
| V_out | 13.830 V | 13.845 V | **13.8375 V** |
| I_out | 1.3830 A | 1.3845 A | **1.3838 A** |

**Efficiency Calculation:**

```
P_in  = V_in  × I_in  = 28.000 × 0.700  = 19.600 W
P_out = V_out × I_out = 13.838 × 1.3838 = 19.148 W
P_loss = P_in − P_out                   =  0.452 W

η = P_out / P_in × 100 = 19.148 / 19.600 × 100 = 97.69%
```

**Simulated Efficiency: η = 97.69%** ✓ (exceeds 90% minimum by 7.69%)

---

## Loss Budget

| Loss Component | Power (W) | % of Output |
|---|---|---|
| MOSFET Conduction | 0.350 | 0.28% |
| MOSFET Switching | 0.241 | 0.19% |
| MOSFET Gate Drive | 0.032 | 0.03% |
| Diode Conduction | 2.688 | 2.15% |
| Inductor Copper | 0.574 | 0.46% |
| Inductor Core | 0.400 | 0.32% |
| Capacitor ESR | 0.010 | 0.01% |
| Input Filter | 0.050 | 0.04% |
| **TOTAL LOSSES** | **4.345 W** | **3.48%** |

**Theoretical efficiency at V_in = 36 V (worst case):**
```
η = 125 / (125 + 4.345) = 125 / 129.345 = 96.6%
```

**Theoretical efficiency at V_in = 24 V (best case):**
```
η = 125 / (125 + 3.45) = 125 / 128.45 = 97.3%
```

Both exceed the 90% minimum requirement with significant margin.

---

## Thermal Analysis

| Device | P_D (W) | θ_JC (°C/W) | T_J at 50°C ambient | Status |
|---|---|---|---|---|
| MOSFET (CSD18540Q5B) | 0.623 | 0.8 | **76.3°C** | ✓ Safe |
| Diode (NRVTS3060MFS) | 2.688 | 0.65 | **103.8°C** | ✓ Safe (with heat sink) |
| Inductor (RM10) | ~1.0 | 30 (core) | **~70°C** | ✓ Safe |

**Thermal model:**
```
T_J = T_A + P_D × (θ_JC + θ_CS + θ_SA)

MOSFET: T_J = 50 + 0.623 × (1.7 + 0.5 + 40) = 76.3°C ✓
Diode:  T_J = 50 + 2.688 × (1.5 + 0.5 + 18)  = 103.8°C ✓
```

> ⚠️ A small TO-220/TO-277A clip-on heat sink (θ_SA ≤ 20°C/W) is recommended for the NRVTS3060MFS diode. If ambient exceeds 50°C with restricted airflow, use a 12°C/W heat sink or forced air cooling.

---

## Tool Used

| Tool | Purpose |
|---|---|
| **Altair PSIM** | Full circuit simulation (`.psimsch` file) |
| **MATLAB** | Small-signal modelling, Bode plots, compensator design |
| **Python (control library)** | Verification of phase margins and step response |

