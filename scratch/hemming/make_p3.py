# scratch/hemming/make_p3.py
"""
Generates scratch/hemming/hemming_p3_observer.py for 8x8 Cyber-Physical Observer & State-Space Estimation.
"""

def build_p3():
    code = '''# scratch/hemming/hemming_p3_observer.py
"""
P3: Cyber-Physical Discrete State-Space Estimation (8x8) & First-Principles Metallurgy / Rheology
Provides:
- Sheet metal plastic bending with Hill'48 anisotropy and Ludwik-Hollomon strain hardening.
- Elastic springback angular recovery and feedforward overbending angle calculation.
- Hydrodynamic squeeze-out of structural mastic adhesive via 1D Reynolds lubrication equation.
- Roller contact patch Hertzian mechanics and Coulomb micro-slip shear force.
- Anvil bed multi-point elastic compliance and dynamic deflection estimation.
- Fully unrolled 8x8 discrete state propagation: x[k+1] = A*x[k] + B*u[k] + L*(y - C*x[k]).
"""

def generate_p3():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & PROCESS OBSERVER                                  *)")
    lines.append("(* EQUATIONS: x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k]), y[k] = C*x[k] + D*u[k]                                    *)")
    lines.append("(* METALLURGY: HILL\\'48 PLANAR ANISOTROPY, LUDWIK-HOLLOMON HARDENING, ELASTIC-PLASTIC SPRINGBACK RECOVERY               *)")
    lines.append("(* RHEOLOGY: HYDRODYNAMIC REYNOLDS SQUEEZE LUBRICATION FOR STRUCTURAL MASTIC ADHESIVE BEAD                             *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Section 1: Metallurgical Plasticity & Springback
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. ELASTIC-PLASTIC SHEET METAL CONSTITUTIVE BEHAVIOR & SPRINGBACK PREDICTION                         *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Step 1.1: Logarithmic true plastic strain at the outer curved boundary of the hemming crease *)")
    lines.append("IF rTargetHemCreaseRadius > 0.050 THEN")
    lines.append("    rTrueStrainOuter := LN(1.0 + (rSheetThicknessOuter / (2.0 * rTargetHemCreaseRadius)));")
    lines.append("ELSE")
    lines.append("    rTrueStrainOuter := 0.250;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Step 1.2: Hill\\'48 planar normal anisotropy mean Lankford coefficient r_bar *)")
    lines.append("rHillYieldFactor := SQRT((1.5 * (1.0 + ((rMaterialAnisotropy_r0 + 2.0 * rMaterialAnisotropy_r45 + rMaterialAnisotropy_r90) * 0.25))) / (2.0 + ((rMaterialAnisotropy_r0 + 2.0 * rMaterialAnisotropy_r45 + rMaterialAnisotropy_r90) * 0.25)));")
    lines.append("")
    lines.append("(* Step 1.3: Ludwik-Hollomon constitutive flow stress sigma_flow = sigma_y + K * eps^n *)")
    lines.append("IF rTrueStrainOuter > 0.0001 THEN")
    lines.append("    rFlowStressLudwik := rMaterialYieldStress + (rMaterialHardening_K * EXPT(rTrueStrainOuter, rMaterialHardening_n));")
    lines.append("ELSE")
    lines.append("    rFlowStressLudwik := rMaterialYieldStress;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Step 1.4: Anisotropic effective flow stress under plane-strain flange bending *)")
    lines.append("rEffectiveFlowStress := rFlowStressLudwik * rHillYieldFactor;")
    lines.append("")
    lines.append("(* Step 1.5: Fully plastic bending moment capacity per unit width (100 mm reference strip) *)")
    lines.append("rBendingMomentPlastic := 0.25 * 100.0 * (rSheetThicknessOuter * rSheetThicknessOuter) * rEffectiveFlowStress * 0.001; (* [Nm] *)")
    lines.append("")
    lines.append("(* Step 1.6: Elastic springback recovery ratio Ks via Johnson-Mellor analytical solution *)")
    lines.append("IF (rMaterialYoungsModulus > 1000.0) AND (rSheetThicknessOuter > 0.10) THEN")
    lines.append("    rSpringbackRatioKs := 4.0 * EXPT((rTargetHemCreaseRadius * rFlowStressLudwik) / (rMaterialYoungsModulus * rSheetThicknessOuter), 3.0) - 3.0 * ((rTargetHemCreaseRadius * rFlowStressLudwik) / (rMaterialYoungsModulus * rSheetThicknessOuter)) + 1.0;")
    lines.append("ELSE")
    lines.append("    rSpringbackRatioKs := 0.950;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Clamp Ks ratio within physically admissible bounds [0.850 .. 0.999] *)")
    lines.append("IF rSpringbackRatioKs > 0.999 THEN")
    lines.append("    rSpringbackRatioKs := 0.999;")
    lines.append("ELSIF rSpringbackRatioKs < 0.850 THEN")
    lines.append("    rSpringbackRatioKs := 0.850;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Step 1.7: Residual springback angular error dTheta [deg] *)")
    lines.append("rCalculatedSpringbackDeg := rOuterFlangeAngleNominal * (1.0 - rSpringbackRatioKs);")
    lines.append("")
    lines.append("(* Step 1.8: Dynamic feedforward overbending compensation angle command [deg] *)")
    lines.append("rOverbendAngleCalculated := rCalculatedSpringbackDeg * 1.150; (* 15% empirical kinematic over-bend boost *)")
    lines.append("rSpringbackOverbendAngleCmd := rOverbendAngleCalculated;")
    lines.append("")

    # Section 2: Hydrodynamic Mastic Squeeze Rheology
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2. STRUCTURAL ADHESIVE MASTIC HYDRODYNAMIC SQUEEZE FLOW (REYNOLDS LUBRICATION)                       *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Step 2.1: Arrhenius temperature-dependent dynamic shear viscosity mu_mastic [Pa*s] *)")
    lines.append("IF rMasticTemperature > 5.0 THEN")
    lines.append("    rMasticViscosityDynamic := 125.0 * EXP(1200.0 / (rMasticTemperature + 273.15) - 3.850);")
    lines.append("ELSE")
    lines.append("    rMasticViscosityDynamic := 180.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Step 2.2: Hydrodynamic squeeze resistance pressure peak opposing roller normal indentation [bar] *)")
    lines.append("IF rState_x5 > 0.050 THEN")
    lines.append("    rViscousPressurePeak := (3.0 * rMasticViscosityDynamic * (rRobot1_TCP_PathVelocity * 0.001) * (rMasticBeadWidthVision * rMasticBeadWidthVision)) / EXPT(rState_x5, 3.0) * 0.0001;")
    lines.append("ELSE")
    lines.append("    rViscousPressurePeak := 45.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Step 2.3: Squeeze-out layer thickness reduction rate dh/dt [mm/s] *)")
    lines.append("IF (rMasticViscosityDynamic > 10.0) AND (rMasticBeadWidthVision > 0.50) THEN")
    lines.append("    rMasticSqueezeRate := - (2.0 * (rVotedForce_Robot1 * 1000.0) * EXPT(rState_x5, 3.0)) / (3.0 * rMasticViscosityDynamic * EXPT(rMasticBeadWidthVision, 3.0) * 100.0);")
    lines.append("ELSE")
    lines.append("    rMasticSqueezeRate := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # Section 3: Roller Contact Mechanics & Bed Compliance
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3. ROLLER TOOL HERTZIAN CONTACT PATCH & TOOLING ANVIL ELASTIC DEFLECTION COMPLIANCE                   *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Step 3.1: Hertzian contact patch half-width a_H [mm] for 70 mm diameter steel roller wheel *)")
    lines.append("IF rVotedForce_Robot1 > 0.10 THEN")
    lines.append("    rHertzContactWidth := 2.0 * SQRT((4.0 * (rVotedForce_Robot1 * 1000.0) * 35.0) / (3.14159 * 210000.0 * 25.0));")
    lines.append("ELSE")
    lines.append("    rHertzContactWidth := 0.10;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Step 3.2: Contact patch tangential micro-slip velocity [mm/s] *)")
    lines.append("rRollerTangentialSlip := rVotedSpeed_Robot1 - rRobot1_TCP_PathVelocity;")
    lines.append("")
    lines.append("(* Step 3.3: Coulomb-Stribeck contact friction tangential shear force [N] *)")
    lines.append("rShearForceRoller := 0.120 * (rVotedForce_Robot1 * 1000.0) * (rRollerTangentialSlip / (ABS(rRollerTangentialSlip) + 2.0));")
    lines.append("")
    lines.append("(* Step 3.4: Dynamic bed anvil structural deflection compliance model [um] *)")
    lines.append("rAnvilBedElasticCompliance := ((rVotedForce_Robot1 * 1000.0) / 125.0) - (rBedDeflectionBalValve1_Cmd * 0.850);")
    lines.append("IF rAnvilBedElasticCompliance < 0.0 THEN")
    lines.append("    rAnvilBedElasticCompliance := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # Section 4: Sensor Measurement Assignment for Observer
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4. SENSOR MEASUREMENT VECTOR ASSIGNMENT y_meas[1..8]                                                 *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("rMeas_y1 := rVotedForce_Robot1;                 (* y1: Normal roller force [kN] *)")
    lines.append("rMeas_y2 := rBendingMomentPlastic;              (* y2: Measured sheet bending moment [Nm] *)")
    lines.append("rMeas_y3 := rCalculatedSpringbackDeg;           (* y3: Estimated springback residual [deg] *)")
    lines.append("rMeas_y4 := rRollerTangentialSlip;              (* y4: Roller tangential slip velocity [mm/s] *)")
    lines.append("rMeas_y5 := rState_x5 + (rMasticSqueezeRate * rDeltaTimeSec); (* y5: Mastic layer thickness [mm] *)")
    lines.append("rMeas_y6 := rVotedBedDeflection;                (* y6: Anvil bed deflection LVDT [um] *)")
    lines.append("rMeas_y7 := rRobot1_TCP_TrackingError;          (* y7: Robot TCP dynamic tracking error [mm] *)")
    lines.append("rMeas_y8 := rVotedLaserFlush * 1000.0;          (* y8: Hem crease surface waviness / flushness [um] *)")
    lines.append("")

    # Section 5: Observer Predicted Output y_pred = C * x
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 5. OBSERVER PREDICTED OUTPUT VECTOR y_pred = C * x & INNOVATION RESIDUAL CALCULATION                 *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        terms = [f"(rMatC_{i}_{j} * rState_x{j})" for j in range(1, 9)]
        sum_str = " + ".join(terms)
        lines.append(f"rPred_y{i} := {sum_str};")
        lines.append(f"rResid_y{i} := rMeas_y{i} - rPred_y{i};")
        lines.append("")

    # Section 6: Full 8x8 State Propagation
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6. DISCRETE STATE SPACE PROPAGATION: x[k+1] = A*x[k] + B*u[k] + L*residual                           *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    state_desc = [
        "Normal roller force Fn [kN]",
        "Sheet bending moment Mb [Nm]",
        "Residual springback angular error dTheta [deg]",
        "Contact patch micro-slip velocity v_slip [mm/s]",
        "Structural adhesive squeeze thickness h_glue [mm]",
        "Anvil bed elastic structural deflection dz_bed [um]",
        "Robot TCP trajectory tracking error de_tcp [mm]",
        "Outer crease waviness / orange-peel amplitude Wa [um]"
    ]

    for i in range(1, 9):
        lines.append(f"(* State x{i} Next: {state_desc[i-1]} *)")
        a_terms = [f"(rMatA_{i}_{j} * rState_x{j})" for j in range(1, 9)]
        b_terms = [f"(rMatB_{i}_{m} * rInput_u{m})" for m in range(1, 5)]
        l_terms = [f"(rMatL_{i}_{j} * rResid_y{j})" for j in range(1, 9)]
        lines.append(f"rStateNext_x{i} :=")
        lines.append(f"    (" + " + ".join(a_terms[:4]) + " +")
        lines.append(f"     " + " + ".join(a_terms[4:]) + ") +")
        lines.append(f"    (" + " + ".join(b_terms) + ") +")
        lines.append(f"    (" + " + ".join(l_terms[:4]) + " +")
        lines.append(f"     " + " + ".join(l_terms[4:]) + ");")
        lines.append("")

    # Section 7: State Update & Clamping
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 7. OBSERVER STATE VECTOR REGISTER UPDATE & PHYSICAL CONSTRAINTS CLAMPING                              *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    clamps = [
        ("rState_x1", "rStateNext_x1", "0.0", "15.0", "kN"),
        ("rState_x2", "rStateNext_x2", "0.0", "250.0", "Nm"),
        ("rState_x3", "rStateNext_x3", "-5.0", "15.0", "deg"),
        ("rState_x4", "rStateNext_x4", "-200.0", "200.0", "mm/s"),
        ("rState_x5", "rStateNext_x5", "0.020", "1.500", "mm"),
        ("rState_x6", "rStateNext_x6", "0.0", "300.0", "um"),
        ("rState_x7", "rStateNext_x7", "-5.0", "5.0", "mm"),
        ("rState_x8", "rStateNext_x8", "0.0", "50.0", "um"),
    ]
    for var, nxt, lo, hi, unit in clamps:
        lines.append(f"{var} := {nxt};")
        lines.append(f"IF {var} < {lo} THEN")
        lines.append(f"    {var} := {lo};")
        lines.append(f"ELSIF {var} > {hi} THEN")
        lines.append(f"    {var} := {hi};")
        lines.append(f"END_IF;")
    lines.append("")

    # Section 8: Export Observer States to FB Outputs
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 8. EXPORT OBSERVER ESTIMATED STATES TO FUNCTION BLOCK OUTPUTS                                        *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("rEstSheetBendingMoment        := rState_x2;")
    lines.append("rEstSpringbackAngularError    := rState_x3;")
    lines.append("rEstRollerContactSlipVelocity := rState_x4;")
    lines.append("rEstMasticSqueezeThickness    := rState_x5;")
    lines.append("rEstAnvilBedDeflection        := rState_x6;")
    lines.append("rEstRobotTCPTrackingError     := rState_x7;")
    lines.append("rEstHemWavinessAmplitude      := rState_x8;")
    lines.append("")

    return "\\n".join(lines)

if __name__ == "__main__":
    content = generate_p3()
    print(f"Generated Phase 3 length: {len(content)} characters")
'''
    with open("scratch/hemming/hemming_p3_observer.py", "w", encoding="utf-8") as f:
        f.write(code)
    print("Created scratch/hemming/hemming_p3_observer.py successfully.")

if __name__ == "__main__":
    build_p3()
