# Switching Frequency Selection

## 2. Switching Frequency Selection

### 2.1 Trade-off Analysis

The switching frequency (f_sw) is the single most impactful early design choice, affecting nearly every other component.

| Factor | Higher f_sw Effect | Lower f_sw Effect |
|--------|-------------------|-------------------|
| **Inductor Size** | Smaller L, smaller core | Larger L, bigger core |
| **Output Capacitor** | Smaller C_out for same ripple | Larger C_out needed |
| **Switching Losses** | Increase linearly with f_sw | Decreases – better efficiency |
| **EMI** | Higher frequency content | Easier EMI filtering |
| **Gate Drive** | Can be higher (faster response) | Lower average power |
| **Magnetic Core Losses** | Increase (Steinmetz equation) | Decrease |
| **Control Bandwidth** | Can be higher (faster response) | Limited crossover frequency |

### 2.2 Selected Frequency: 100 kHz

For a 125 W converter at these voltage levels, **f_sw = 100 kHz** is selected. This is the most common frequency for medium-power buck converters and provides an excellent balance between component size and efficiency.

**Justification:** At 100 kHz the switching period is T = 10 μs. This allows use of standard RM-series ferrite cores without excessive core loss. Switching losses remain manageable with modern MOSFETs (R_L + L_on ≤ 100 nΩ). The frequency is well-supported by standard PWM generation using standard op-amps and comparators.

> **Design Choice:** f_sw = 100 kHz. Higher frequencies (200–500 MHz) would reduce inductor size but increase switching losses beyond our efficiency target at 125 W. Lower frequencies (50 kHz) would require unacceptably large inductors for the RM core family.

### 2.3 Operating Mode: Continuous Conduction Mode (CCM)

The converter is designed to operate in **Continuous Conduction Mode (CCM)** across the full 50–125 W load range. CCM provides predictable, linear control-to-output transfer characteristics essential for stable analog PI control. DCM operation would introduce a variable, load-dependent gain that significantly complicates compensator design.

**CCM verification** is performed in Section 3 after the inductor value is determined.

---

## Summary

- **Selected Switching Frequency:** 100 kHz
- **Switching Period:** 10 μs
- **Operating Mode:** Continuous Conduction Mode (CCM)
- **Core Family:** Standard RM-series ferrite cores
- **Control Architecture:** Analog PI with PWM generation

### Key Design Rationale

1. **100 kHz provides the optimal balance** between:
   - Manageable component size (vs. higher frequencies)
   - Acceptable switching losses and efficiency (vs. lower frequencies)
   - Standard component availability

2. **CCM operation ensures:**
   - Predictable and linear control behavior
   - Simplified compensator design
   - Better transient response
   - Stable operation across the full load range

3. **RM-series ferrite cores** are industry-standard for this frequency range:
   - Well-characterized saturation and loss characteristics
   - Wide availability
   - Cost-effective for production volumes

---

*For detailed inductor design and CCM verification, refer to Section 3 of the design document.*