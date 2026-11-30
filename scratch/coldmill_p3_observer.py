# scratch/coldmill_p3_observer.py
"""
Phase 3: Cyber-Physical Observer & Process Physics Models
System: 4-High Single-Stand Cold Reversing Rolling Mill
Subsystems:
  1. 8x8 Discrete State-Space Observer (x[k+1] = A*x[k] + B*u[k] + L*e[k])
  2. Bland & Ford Cold Rolling Friction Hill & Hitchcock Roll Flattening
  3. Dynamic Mass-Flow Continuity (v_in * h_in = v_out * h_out) with Transport Delay Ring Buffer
  4. Work Roll Dynamic Thermal Crown Expansion
  5. 64-Zone Flatness Stress Profile & 5-Term Legendre Polynomial Decomposition
"""

def generate_observer():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & PROCESS OBSERVER  === *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # 1. State-Space Matrix Initialization / Parameterization
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. 8x8 DISCRETE STATE-SPACE DYNAMICS: CONTINUOUS-TO-DISCRETE PARAMETRIZATION              *)")
    lines.append("(* Sampling Time Ts = 5.0 ms. Mill Stand Compliance M = 5.85 MN/mm                          *)")
    lines.append("(* States: x1:dh_out, x2:dv_out, x3:dT_in, x4:dT_out, x5:dS_gap, x6:dR_th, x7:dw_bend, x8:dL2*)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("IF bFirstScan THEN")
    # Initialize A matrix
    a_diag = [0.942, 0.915, 0.965, 0.960, 0.880, 0.998, 0.920, 0.935]
    for i in range(1, 9):
        for j in range(1, 9):
            if i == j:
                val = a_diag[i-1]
            elif (i == 1 and j == 5): # gap directly drives exit thickness
                val = 0.620
            elif (i == 1 and j == 6): # thermal crown expands into gap
                val = -0.580
            elif (i == 1 and j == 3): # entry tension thins strip
                val = -0.012
            elif (i == 1 and j == 4): # exit tension thins strip
                val = -0.018
            elif (i == 2 and j == 4): # exit tension accelerates strip
                val = 0.045
            elif (i == 3 and j == 2): # speed variation alters tension
                val = -0.035
            elif (i == 4 and j == 2):
                val = 0.052
            elif (i == 7 and j == 5):
                val = 0.025
            elif (i == 8 and j == 7): # roll bending changes parabolic flatness
                val = -0.145
            elif (i == 8 and j == 6): # thermal crown changes parabolic flatness
                val = 0.085
            else:
                val = 0.000
            lines.append(f"    rMatrix_A{i}{j} := {val:.4f};")
    lines.append("")

    # Initialize B matrix (8x4)
    # u1: servo flow, u2: speed trim, u3: entry coiler torque, u4: exit coiler torque
    for i in range(1, 9):
        for j in range(1, 5):
            val = 0.0
            if i == 5 and j == 1: # servo flow to gap
                val = 0.285
            elif i == 1 and j == 1:
                val = 0.176
            elif i == 2 and j == 2: # speed trim to exit speed
                val = 0.420
            elif i == 3 and j == 3: # entry torque to entry tension
                val = 0.310
            elif i == 4 and j == 4: # exit torque to exit tension
                val = 0.345
            elif i == 8 and j == 1: # gap change affects flatness slightly
                val = 0.015
            lines.append(f"    rMatrix_B{i}{j} := {val:.4f};")
    lines.append("")

    # Initialize C matrix (8x8)
    for i in range(1, 9):
        for j in range(1, 9):
            val = 1.000 if i == j else 0.000
            lines.append(f"    rMatrix_C{i}{j} := {val:.4f};")
    lines.append("")

    # Initialize L matrix (8x8) Kalman / Luenberger observer gains
    l_diag = [0.380, 0.420, 0.290, 0.310, 0.550, 0.080, 0.450, 0.360]
    for i in range(1, 9):
        for j in range(1, 9):
            val = l_diag[i-1] if i == j else 0.000
            lines.append(f"    rMatrix_L{i}{j} := {val:.4f};")
    lines.append("END_IF;")
    lines.append("")

    # Innovation measurement error vector e = y_meas - C * x_hat
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 2. OBSERVER INNOVATION RESIDUAL CALCULATION (e[k] = y_meas[k] - C * x_hat[k])            *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("rObs_Error_e1 := (rVoted_Thickness_Exit_um - rSetThicknessExit_um) - rState_x1_hat;")
    lines.append("rObs_Error_e2 := (rVoted_StripVelocity_Exit_mpm - rSetStripVelocity_mpm) - rState_x2_hat;")
    lines.append("rObs_Error_e3 := (rVoted_TensionEntry_kN - rSetTensionEntry_kN) - rState_x3_hat;")
    lines.append("rObs_Error_e4 := (rVoted_TensionExit_kN - rSetTensionExit_kN) - rState_x4_hat;")
    lines.append("rObs_Error_e5 := ((rVoted_CylinderPos_WS_mm + rVoted_CylinderPos_DS_mm) * 500.0 - rSetThicknessExit_um) - rState_x5_hat;")
    lines.append("rObs_Error_e6 := (rWorkRollTemp_WS_degC - 50.0) * 1.5 - rState_x6_hat;")
    lines.append("rObs_Error_e7 := (rRollBendingForce_Actual_kN - rSetRollBendingForce_kN) * 0.1 - rState_x7_hat;")
    lines.append("rObs_Error_e8 := rLegendre_C2_Parabolic - rState_x8_hat;")
    lines.append("")

    # Observer state propagation: x_hat[k+1] = A * x_hat[k] + B * u[k] + L * e[k]
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 3. UNROLLED 8x8 OBSERVER PROPAGATION: x_hat = A*x_hat + B*u + L*e                          *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        terms = []
        for j in range(1, 9):
            terms.append(f"rMatrix_A{i}{j} * rState_x{j}_hat")
        a_sum = " + ".join(terms)
        b_terms = []
        for j in range(1, 5):
            b_terms.append(f"rMatrix_B{i}{j} * rControl_u{j}")
        b_sum = " + ".join(b_terms)
        l_terms = []
        for j in range(1, 9):
            l_terms.append(f"rMatrix_L{i}{j} * rObs_Error_e{j}")
        l_sum = " + ".join(l_terms)
        lines.append(f"rState_x{i} := {a_sum} + {b_sum} + {l_sum};")
        lines.append(f"rState_x{i}_hat := rState_x{i};")
    lines.append("")

    # 4. Bland & Ford Cold Rolling Friction Hill & Hitchcock Roll Flattening
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 4. BLAND & FORD COLD ROLLING FRICTION HILL & HITCHCOCK FLATTENING MODEL                   *)")
    lines.append("(* Solves roll bite equilibrium with von Mises plane strain flow stress                      *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("rBF_EntryThickness_mm := MAX(0.20, rVoted_Thickness_Entry_um * 0.001);")
    lines.append("rBF_ExitThickness_mm := MAX(0.15, rVoted_Thickness_Exit_um * 0.001);")
    lines.append("rBF_Draft_mm := MAX(0.01, rBF_EntryThickness_mm - rBF_ExitThickness_mm);")
    lines.append("rBF_RelativeReduction_pct := (rBF_Draft_mm / rBF_EntryThickness_mm) * 100.0;")
    lines.append("")
    lines.append("(* Specific front and back tension stresses [MPa] *)")
    lines.append("rBF_EntryTensionStress_MPa := (rVoted_TensionEntry_kN * 1000.0) / (MAX(100.0, rStripWidth_mm) * rBF_EntryThickness_mm);")
    lines.append("rBF_ExitTensionStress_MPa := (rVoted_TensionExit_kN * 1000.0) / (MAX(100.0, rStripWidth_mm) * rBF_ExitThickness_mm);")
    lines.append("")
    lines.append("(* Plane strain constrained yield strength 2k [MPa] *)")
    lines.append("rBF_MeanFlowStress_MPa := (2.0 / 1.73205) * rSteelYieldStrength_MPa - 0.5 * (rBF_EntryTensionStress_MPa + rBF_ExitTensionStress_MPa);")
    lines.append("rBF_MeanFlowStress_MPa := MAX(300.0, rBF_MeanFlowStress_MPa);")
    lines.append("")
    lines.append("(* Hitchcock Flattened Work Roll Radius R' [mm] *)")
    lines.append("(* R' = R0 * (1 + 16*(1-nu^2)*P / (pi * E * Delta_h * W)) *)")
    lines.append("rMathTemp1 := 16.0 * (1.0 - rSteelPoissonRatio * rSteelPoissonRatio) * (rVoted_RollingForce_Total_MN * 1000000.0);")
    lines.append("rMathTemp2 := 3.14159265 * (rSteelYoungModulus_GPa * 1000.0) * rBF_Draft_mm * rStripWidth_mm;")
    lines.append("IF rMathTemp2 > 1000.0 THEN")
    lines.append("    rBF_Hitchcock_Rprime_mm := rWorkRollRadius_mm * (1.0 + rMathTemp1 / rMathTemp2);")
    lines.append("ELSE")
    lines.append("    rBF_Hitchcock_Rprime_mm := rWorkRollRadius_mm;")
    lines.append("END_IF;")
    lines.append("rBF_Hitchcock_Rprime_mm := LIMIT(rWorkRollRadius_mm, rBF_Hitchcock_Rprime_mm, rWorkRollRadius_mm * 2.8);")
    lines.append("")
    lines.append("(* Roll Bite Projected Contact Length and Angle *)")
    lines.append("rBF_ContactAngle_rad := SQRT(rBF_Draft_mm / rBF_Hitchcock_Rprime_mm);")
    lines.append("rBF_BiteLength_mm := rBF_Hitchcock_Rprime_mm * rBF_ContactAngle_rad;")
    lines.append("")
    lines.append("(* Neutral Point Angle phi_n [rad] *)")
    lines.append("rMathTemp1 := (1.0 - rBF_ExitTensionStress_MPa / (MAX(100.0, (2.0 / 1.73205) * rSteelYieldStrength_MPa)));")
    lines.append("rMathTemp2 := (1.0 - rBF_EntryTensionStress_MPa / (MAX(100.0, (2.0 / 1.73205) * rSteelYieldStrength_MPa)));")
    lines.append("rMathTemp3 := (rBF_EntryThickness_mm / rBF_ExitThickness_mm) * (rMathTemp1 / MAX(0.01, rMathTemp2));")
    lines.append("IF rMathTemp3 > 0.05 THEN")
    lines.append("    rMathTemp4 := LN(rMathTemp3);")
    lines.append("ELSE")
    lines.append("    rMathTemp4 := 0.0;")
    lines.append("END_IF;")
    lines.append("rBF_NeutralAngle_rad := (rBF_ContactAngle_rad * 0.5) - (rBF_ExitThickness_mm / (2.0 * MAX(0.01, rRollFrictionCoeff) * rBF_Hitchcock_Rprime_mm)) * rMathTemp4;")
    lines.append("rBF_NeutralAngle_rad := LIMIT(0.0, rBF_NeutralAngle_rad, rBF_ContactAngle_rad);")
    lines.append("")
    lines.append("(* Forward Slip fs [%] *)")
    lines.append("rBF_ForwardSlip_pct := (rBF_Hitchcock_Rprime_mm * rBF_NeutralAngle_rad * rBF_NeutralAngle_rad / rBF_ExitThickness_mm) * 100.0;")
    lines.append("rBF_ForwardSlip_pct := LIMIT(0.1, rBF_ForwardSlip_pct, 12.0);")
    lines.append("")
    lines.append("(* Bland & Ford Roll Separating Force P_calc [MN] *)")
    lines.append("(* Friction hill pressure multiplier Qp *)")
    lines.append("rMathTemp1 := 1.08 + 1.79 * rRollFrictionCoeff * SQRT(rBF_Hitchcock_Rprime_mm / rBF_EntryThickness_mm) * (rBF_Draft_mm / rBF_EntryThickness_mm) - 1.02 * (rBF_Draft_mm / rBF_EntryThickness_mm);")
    lines.append("rBF_RollForceCalculated_MN := (rBF_MeanFlowStress_MPa * rStripWidth_mm * rBF_BiteLength_mm * rMathTemp1) * 1.0E-6;")
    lines.append("rBF_RollForceCalculated_MN := LIMIT(1.0, rBF_RollForceCalculated_MN, 28.0);")
    lines.append("")
    lines.append("(* Theoretical Mill Drive Torque M_calc [kNm] *)")
    lines.append("rBF_RollTorqueCalculated_kNm := 2.0 * (rBF_RollForceCalculated_MN * 1000.0) * (rWorkRollRadius_mm * 0.001) * rRollFrictionCoeff * ((rBF_ContactAngle_rad * 0.5) - rBF_NeutralAngle_rad) * 10.0;")
    lines.append("")
    lines.append("(* Observer Output Publish *)")
    lines.append("rObs_BlandFordRollingForce_MN := rBF_RollForceCalculated_MN;")
    lines.append("rObs_NeutralPointAngle_mrad := rBF_NeutralAngle_rad * 1000.0;")
    lines.append("rObs_ForwardSlip_pct := rBF_ForwardSlip_pct;")
    lines.append("rObs_HitchcockDeformedRadius_mm := rBF_Hitchcock_Rprime_mm;")
    lines.append("rObs_MeanYieldStress_MPa := rBF_MeanFlowStress_MPa;")
    lines.append("")

    # 5. Mass Flow Continuity (v_in * h_in = v_out * h_out) with Circular Transport Buffer
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 5. MASS-FLOW CONTINUITY OBSERVER (v_in * h_in = v_out * h_out) & TRANSPORT DELAY BUFFER   *)")
    lines.append("(* Exit thickness predicted instantaneously from mass conservation: h1 = v0 * h0 / v1      *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("IF rVoted_StripVelocity_Exit_mpm > 20.0 THEN")
    lines.append("    rMassFlow_h1_um := (rVoted_StripVelocity_Entry_mpm * rVoted_Thickness_Entry_um) / rVoted_StripVelocity_Exit_mpm;")
    lines.append("    rMassFlow_v0_mpm := (rVoted_StripVelocity_Exit_mpm * rVoted_Thickness_Exit_um) / MAX(100.0, rVoted_Thickness_Entry_um);")
    lines.append("ELSE")
    lines.append("    rMassFlow_h1_um := rVoted_Thickness_Exit_um;")
    lines.append("    rMassFlow_v0_mpm := rVoted_StripVelocity_Entry_mpm;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Circular Transport Delay Buffer (Distance roll bite to X-ray = 1.80 m) *)")
    lines.append("IF rVoted_StripVelocity_Exit_mpm > 5.0 THEN")
    lines.append("    rTransportDelayTime_s := 1.80 / (rVoted_StripVelocity_Exit_mpm / 60.0);")
    lines.append("ELSE")
    lines.append("    rTransportDelayTime_s := 2.0;")
    lines.append("END_IF;")
    lines.append("nDelayBufferIndex := nDelayBufferIndex + 1;")
    lines.append("IF nDelayBufferIndex > 40 THEN")
    lines.append("    nDelayBufferIndex := 1;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Store Fast Mass Flow in Circular Ring Buffer *)")
    lines.append("CASE nDelayBufferIndex OF")
    for i in range(1, 41):
        lines.append(f"    {i}: rDelayBuffer_ExitThick_{i:02d} := rMassFlow_h1_um;")
    lines.append("END_CASE;")
    lines.append("")
    lines.append("(* Fast/Slow Observer Blending: Instantaneous Mass Flow + Delayed X-Ray Correction *)")
    lines.append("rObs_ExitThickness_um := 0.85 * rMassFlow_h1_um + 0.15 * rVoted_Thickness_Exit_um;")
    lines.append("rObs_ThicknessError_um := rObs_ExitThickness_um - rSetThicknessExit_um;")
    lines.append("")

    # 6. Work Roll Dynamic Thermal Crown Expansion
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 6. WORK ROLL DYNAMIC THERMAL CROWN RADIAL EXPANSION MODEL                                 *)")
    lines.append("(* Thermal expansion coefficient alpha_th = 12e-6 / K. Thermal time constant tau = 180 s    *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("rMathTemp1 := (rWorkRollTemp_WS_degC + rWorkRollTemp_DS_degC) * 0.5 - rCoolantHeaderTemp_degC;")
    lines.append("rMathTemp2 := rMathTemp1 * 0.012 * rWorkRollRadius_mm * (1.0 - (rCoolantFlowTotal_lpm / 5000.0) * 0.3);")
    lines.append("rObs_WorkRollThermalCrown_um := rObs_WorkRollThermalCrown_um + (rCycleTimeSec / 180.0) * (rMathTemp2 - rObs_WorkRollThermalCrown_um);")
    lines.append("rObs_WorkRollThermalCrown_um := LIMIT(0.0, rObs_WorkRollThermalCrown_um, 85.0);")
    lines.append("")

    # 7. 64-Zone Flatness Stress Profile & 5-Term Legendre Polynomial Decomposition
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 7. 64-ZONE STRIP FLATNESS PROFILE & 5-TERM LEGENDRE POLYNOMIAL DECOMPOSITION             *)")
    lines.append("(* Coordinates xi_i in [-1, 1]. Legendre terms: C1=Tilt, C2=Parabolic, C4=Quartic          *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("rLegendre_C0 := 0.0;")
    lines.append("rLegendre_C1_Tilt := 0.0;")
    lines.append("rLegendre_C2_Parabolic := 0.0;")
    lines.append("rLegendre_C3_Asymmetric := 0.0;")
    lines.append("rLegendre_C4_Quartic := 0.0;")
    lines.append("")

    # Unrolled Legendre Polynomial Projections across 64 zones
    for i in range(1, 65):
        xi = (2.0 * (i - 0.5) / 64.0) - 1.0
        p0 = 1.0
        p1 = xi
        p2 = 0.5 * (3.0 * xi * xi - 1.0)
        p3 = 0.5 * (5.0 * xi * xi * xi - 3.0 * xi)
        p4 = 0.125 * (35.0 * (xi**4) - 30.0 * (xi**2) + 3.0)
        lines.append(f"rFlatness_Profile_Z{i:02d} := rFlatnessStress_Zone{i:02d}_Iunit;")
        lines.append(f"rLegendre_C0 := rLegendre_C0 + rFlatness_Profile_Z{i:02d} * {p0:.4f};")
        lines.append(f"rLegendre_C1_Tilt := rLegendre_C1_Tilt + rFlatness_Profile_Z{i:02d} * {p1:.4f};")
        lines.append(f"rLegendre_C2_Parabolic := rLegendre_C2_Parabolic + rFlatness_Profile_Z{i:02d} * {p2:.4f};")
        lines.append(f"rLegendre_C3_Asymmetric := rLegendre_C3_Asymmetric + rFlatness_Profile_Z{i:02d} * {p3:.4f};")
        lines.append(f"rLegendre_C4_Quartic := rLegendre_C4_Quartic + rFlatness_Profile_Z{i:02d} * {p4:.4f};")

    lines.append("")
    lines.append("(* Scale Legendre Polynomial Coefficients by Orthogonality Norms *)")
    lines.append("rLegendre_C0 := rLegendre_C0 / 64.0;")
    lines.append("rLegendre_C1_Tilt := (rLegendre_C1_Tilt / 64.0) * 3.0;")
    lines.append("rLegendre_C2_Parabolic := (rLegendre_C2_Parabolic / 64.0) * 5.0;")
    lines.append("rLegendre_C3_Asymmetric := (rLegendre_C3_Asymmetric / 64.0) * 7.0;")
    lines.append("rLegendre_C4_Quartic := (rLegendre_C4_Quartic / 64.0) * 9.0;")
    lines.append("")
    lines.append("rObs_FlatnessLegendre_Y2_Iunit := rLegendre_C2_Parabolic;")
    lines.append("rObs_FlatnessLegendre_Y4_Iunit := rLegendre_C4_Quartic;")
    lines.append("")
    lines.append("(* Compute RMS Residual Flatness Error *)")
    lines.append("rMathTemp1 := 0.0;")
    for i in range(1, 65):
        xi = (2.0 * (i - 0.5) / 64.0) - 1.0
        p0 = 1.0
        p1 = xi
        p2 = 0.5 * (3.0 * xi * xi - 1.0)
        p3 = 0.5 * (5.0 * xi * xi * xi - 3.0 * xi)
        p4 = 0.125 * (35.0 * (xi**4) - 30.0 * (xi**2) + 3.0)
        lines.append(f"rMathTemp2 := rFlatness_Profile_Z{i:02d} - (rLegendre_C0*{p0:.4f} + rLegendre_C1_Tilt*{p1:.4f} + rLegendre_C2_Parabolic*{p2:.4f} + rLegendre_C3_Asymmetric*{p3:.4f} + rLegendre_C4_Quartic*{p4:.4f});")
        lines.append("rMathTemp1 := rMathTemp1 + (rMathTemp2 * rMathTemp2);")
    lines.append("rObs_FlatnessResidual_Iunit := SQRT(rMathTemp1 / 64.0);")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_observer()
    print(f"Phase 3 Generated Characters: {len(code):,}")
