# scratch/electrolyte_p3_observer.py
"""
Lumina IEC 61131-3 Synthetic Data Generator - Phase 3: First-Principles Cyber-Physical Observer
Target: FB_Automotive_EV_BatteryCell_VacuumElectrolyteInjection
"""

def get_part3_lines():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k])        *)")
    lines.append("(* 8-State, 6-Control Discrete State-Space Model with Extended Kalman Observer Gain L (8x6)          *)")
    lines.append("(* Lucas-Washburn Porous Capillary Wetting Diffusion Kinetics + Ultrasonic Cavitation Degassing       *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    # First Scan Matrix Initialization
    lines.append("IF NOT bFirstScanInitDone THEN")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* Discrete State Transition Matrix A (8x8) [Sampling interval Ts = 10 ms]                   *)")
    lines.append("    (* States: P_ch, P_inj, M_inj, L_wet, S_wet, alpha_gas, R_ct, R_0                           *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    
    # 8x8 Matrix A entries
    A_values = [
        [0.9845,  0.0012, 0.0000, 0.0000, 0.0000, 0.0025, 0.0000, 0.0000], # x0: P_ch
        [0.0035,  0.9650, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000], # x1: P_inj
        [0.0000,  0.0825, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000], # x2: M_inj
        [0.0018,  0.0045, 0.0150, 0.9780, 0.0000, -0.0012, 0.0000, 0.0000], # x3: L_wet
        [0.0000,  0.0000, 0.0210, 0.0485, 0.9620, -0.0045, 0.0000, 0.0000], # x4: S_wet
        [0.0052,  0.0000, 0.0000, -0.0025,-0.0080, 0.9410, 0.0000, 0.0000], # x5: alpha_gas
        [0.0000,  0.0000, -0.0125,-0.0350,-0.0850, 0.0420, 0.9550, 0.0000], # x6: R_ct
        [0.0000,  0.0000, -0.0085,-0.0180,-0.0450, 0.0150, 0.0020, 0.9820]  # x7: R_0
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    rStateA[{i}, {j}] := {A_values[i][j]:.4f};")
    lines.append("")

    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* Discrete Control Input Matrix B (8x6)                                                     *)")
    lines.append("    (* Controls: u_rough, u_turbo, u_piezo, u_soak, u_acoustic, u_blower                        *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    B_values = [
        [-0.0450, -0.1250,  0.0000,  0.0850,  0.0000, -0.0015], # x0: P_ch
        [ 0.0000,  0.0000, -0.0380,  0.0120,  0.0000,  0.0000], # x1: P_inj
        [ 0.0000,  0.0000,  0.1450,  0.0000,  0.0000,  0.0000], # x2: M_inj
        [ 0.0012,  0.0025,  0.0180,  0.0320,  0.0145,  0.0000], # x3: L_wet
        [ 0.0000,  0.0018,  0.0240,  0.0450,  0.0210,  0.0000], # x4: S_wet
        [-0.0085, -0.0150,  0.0020, -0.0180, -0.0650, -0.0220], # x5: alpha_gas
        [ 0.0000, -0.0015, -0.0280, -0.0420, -0.0310,  0.0000], # x6: R_ct
        [ 0.0000, -0.0008, -0.0120, -0.0190, -0.0140,  0.0000]  # x7: R_0
    ]
    for i in range(8):
        for j in range(6):
            lines.append(f"    rStateB[{i}, {j}] := {B_values[i][j]:.4f};")
    lines.append("")

    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* Discrete Output Measurement Matrix C (6x8)                                               *)")
    lines.append("    (* Measurements: P_ch, Flow_inj, M_tot, R_ct, R_0, alpha_bubble                              *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    C_values = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000], # y0: P_ch
        [0.0000, 0.8250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000], # y1: Flow_inj
        [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000], # y2: M_tot
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000], # y3: R_ct
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000], # y4: R_0
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000]  # y5: alpha_bubble
    ]
    for i in range(6):
        for j in range(8):
            lines.append(f"    rStateC[{i}, {j}] := {C_values[i][j]:.4f};")
    lines.append("")

    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* Discrete Feedthrough Matrix D (6x6)                                                      *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    for i in range(6):
        for j in range(6):
            if i == 1 and j == 2:
                val = 0.0450
            else:
                val = 0.0000
            lines.append(f"    rStateD[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* Discrete Kalman / Luenberger Observer Innovation Gain Matrix L (8x6)                      *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    L_values = [
        [0.2850,  0.0015,  0.0000,  0.0000,  0.0000,  0.0012], # x0
        [0.0020,  0.3420,  0.0018,  0.0000,  0.0000,  0.0000], # x1
        [0.0000,  0.0850,  0.4250,  0.0000,  0.0000,  0.0000], # x2
        [0.0015,  0.0042,  0.0125, -0.0185, -0.0095, -0.0040], # x3
        [0.0000,  0.0018,  0.0180, -0.0420, -0.0210, -0.0085], # x4
        [0.0045,  0.0000,  0.0000,  0.0180,  0.0090,  0.3650], # x5
        [0.0000, -0.0025, -0.0140,  0.3850,  0.0450,  0.0180], # x6
        [0.0000, -0.0012, -0.0085,  0.0420,  0.3120,  0.0080]  # x7
    ]
    for i in range(8):
        for j in range(6):
            lines.append(f"    rObserverL[{i}, {j}] := {L_values[i][j]:.4f};")
    lines.append("")

    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* Transpose Matrices A^T (8x8) and B^T (6x8) for MPC Adjoint Costate Recursions            *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    for i in range(8):
        for j in range(8):
            lines.append(f"    rStateATrans[{i}, {j}] := rStateA[{j}, {i}];")
    for i in range(6):
        for j in range(8):
            lines.append(f"    rStateBTrans[{i}, {j}] := rStateB[{j}, {i}];")
    lines.append("")

    # MPC Weighting diagonal initialization
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* MPC Penalty Diagonal Weights: Q (States), R (Controls), P (Terminal)                      *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    Q_diag = [12.5, 4.0, 50.0, 8.5, 15.0, 10.0, 25.0, 18.0]
    R_diag = [1.2, 2.5, 0.8, 1.5, 0.5, 0.4]
    P_diag = [25.0, 8.0, 100.0, 18.0, 32.0, 22.0, 55.0, 38.0]
    for i in range(8):
        lines.append(f"    rQ_Weights[{i}] := {Q_diag[i]:.2f};")
        lines.append(f"    rP_Weights[{i}] := {P_diag[i]:.2f};")
    for i in range(6):
        lines.append(f"    rR_Weights[{i}] := {R_diag[i]:.2f};")
    lines.append("")

    lines.append("    (* MPC Actuator Saturation & Slew Constraints *)")
    u_mins = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
    u_maxs = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0]
    u_rates = [15.0, 20.0, 35.0, 10.0, 25.0, 15.0]
    for i in range(6):
        lines.append(f"    rU_min_limits[{i}] := {u_mins[i]:.1f};")
        lines.append(f"    rU_max_limits[{i}] := {u_maxs[i]:.1f};")
        lines.append(f"    rU_rate_limits[{i}] := {u_rates[i]:.1f};")
    lines.append("    rMpcAlpha_StepSize := 0.0185; (* PGD learning rate *)")
    lines.append("")

    # Initialize State vector estimates
    lines.append("    (* Initial State Vector Estimates *)")
    init_x = [1013.25, 2.20, 0.0, 0.0, 0.0, 120.0, 25.0, 4.5]
    for i in range(8):
        lines.append(f"    rX_hat[{i}] := {init_x[i]:.2f};")
        lines.append(f"    rX_pred[{i}] := {init_x[i]:.2f};")
    lines.append("END_IF;")
    lines.append("")

    # Physical input vector assignment
    lines.append("(* Physical Observation Vector Vectorization: y_meas[0..5] *)")
    lines.append("rY_meas[0] := rVotedChamberPressure_mbar; (* [mbar] *)")
    lines.append("rY_meas[1] := rVotedCoriolisMassFlow_gps; (* [g/s] *)")
    lines.append("rY_meas[2] := rAccumulatedDoseMass_g; (* [g] *)")
    lines.append("rY_meas[3] := rVotedCellImpedanceRct_mOhm; (* [mOhm] *)")
    lines.append("rY_meas[4] := rVotedCellImpedanceR0_mOhm; (* [mOhm] *)")
    lines.append("rY_meas[5] := rEstimatedBubbleVolume_ppm; (* [ppm] *)")
    lines.append("")

    lines.append("(* Active Applied Actuator Vector: u[0..5] *)")
    lines.append("rU_applied[0] := rVacThrottleValveCmd_Pct; (* [0..100 %] *)")
    lines.append("IF bVacDeepGateValveCmd THEN")
    lines.append("    rU_applied[1] := 100.0;")
    lines.append("ELSE")
    lines.append("    rU_applied[1] := 0.0;")
    lines.append("END_IF;")
    lines.append("rU_applied[2] := rPiezoDoseValveStroke_Pct; (* [0..100 %] *)")
    lines.append("rU_applied[3] := rArgonSoakPressurizeValve_Pct; (* [0..100 %] *)")
    lines.append("IF bUltrasonicGeneratorEnable THEN")
    lines.append("    rU_applied[4] := (rUltrasonicPowerSet_Watts / 500.0) * 100.0;")
    lines.append("ELSE")
    lines.append("    rU_applied[4] := 0.0;")
    lines.append("END_IF;")
    lines.append("rU_applied[5] := 50.0; (* Recirculation purge blower constant [50 %] *)")
    lines.append("")

    # State Propagation: x_pred = A * x_hat + B * u
    lines.append("(* ===================================================================================== *)")
    lines.append("(* STATE PREDICTION PROPAGATION: x_pred[k+1] = A * x_hat[k] + B * u[k]                    *)")
    lines.append("(* Unrolled Explicit Matrix Multiplication (Zero Truncation)                            *)")
    lines.append("(* ===================================================================================== *)")
    for i in range(8):
        a_terms = " + ".join([f"(rStateA[{i}, {j}] * rX_hat[{j}])" for j in range(8)])
        b_terms = " + ".join([f"(rStateB[{i}, {k}] * rU_applied[{k}])" for k in range(6)])
        lines.append(f"rX_pred[{i}] := {a_terms} + {b_terms};")
    lines.append("")

    # Measurement Estimation: y_est = C * x_pred + D * u
    lines.append("(* ===================================================================================== *)")
    lines.append("(* MEASUREMENT PREDICTION ESTIMATION: y_est[k+1] = C * x_pred[k+1] + D * u[k]           *)")
    lines.append("(* Unrolled Explicit Matrix Multiplication (Zero Truncation)                            *)")
    lines.append("(* ===================================================================================== *)")
    for m in range(6):
        c_terms = " + ".join([f"(rStateC[{m}, {j}] * rX_pred[{j}])" for j in range(8)])
        d_terms = " + ".join([f"(rStateD[{m}, {k}] * rU_applied[{k}])" for k in range(6)])
        lines.append(f"rY_est[{m}] := {c_terms} + {d_terms};")
    lines.append("")

    # Innovation Residual: e_innov = y_meas - y_est
    lines.append("(* Innovation Residual Computation *)")
    for m in range(6):
        lines.append(f"rE_innov[{m}] := rY_meas[{m}] - rY_est[{m}];")
    lines.append("")

    # State Update: x_hat = x_pred + L * e_innov
    lines.append("(* ===================================================================================== *)")
    lines.append("(* EXTENDED KALMAN STATE ESTIMATE CORRECTION: x_hat[k+1] = x_pred[k+1] + L * e_innov    *)")
    lines.append("(* Unrolled Explicit Matrix Multiplication (Zero Truncation)                            *)")
    lines.append("(* ===================================================================================== *)")
    for i in range(8):
        l_terms = " + ".join([f"(rObserverL[{i}, {m}] * rE_innov[{m}])" for m in range(6)])
        lines.append(f"rX_hat[{i}] := rX_pred[{i}] + {l_terms};")
    lines.append("")

    # Physical clamping and bounds on estimated states
    lines.append("(* Physical State Realistic Boundary Constraints *)")
    lines.append("IF rX_hat[0] < 0.0001 THEN rX_hat[0] := 0.0001; END_IF; (* P_ch >= 0.0001 mbar *)")
    lines.append("IF rX_hat[1] < 0.0 THEN rX_hat[1] := 0.0; END_IF; (* P_inj >= 0 bar *)")
    lines.append("IF rX_hat[2] < 0.0 THEN rX_hat[2] := 0.0; END_IF; (* M_inj >= 0 g *)")
    lines.append("IF rX_hat[3] < 0.0 THEN rX_hat[3] := 0.0; END_IF; (* L_wet >= 0 mm *)")
    lines.append("IF rX_hat[4] < 0.0 THEN rX_hat[4] := 0.0; ELSIF rX_hat[4] > 100.0 THEN rX_hat[4] := 100.0; END_IF; (* S_wet 0..100 % *)")
    lines.append("IF rX_hat[5] < 0.0 THEN rX_hat[5] := 0.0; END_IF; (* alpha_gas >= 0 ppm *)")
    lines.append("IF rX_hat[6] < 0.1 THEN rX_hat[6] := 0.1; END_IF; (* R_ct >= 0.1 mOhm *)")
    lines.append("IF rX_hat[7] < 0.05 THEN rX_hat[7] := 0.05; END_IF; (* R_0 >= 0.05 mOhm *)")
    lines.append("")

    # FIRST-PRINCIPLES CYBER-PHYSICAL KINETIC EQUATIONS
    lines.append("(* ===================================================================================== *)")
    lines.append("(* FIRST-PRINCIPLES CYBER-PHYSICAL KINETIC MODEL COUPLING                                *)")
    lines.append("(* Lucas-Washburn Capillary Kinetics + Arrhenius Viscosity + Acoustic Cavitation Degas   *)")
    lines.append("(* ===================================================================================== *)")
    
    # 1. Arrhenius Temperature-Dependent Electrolyte Viscosity
    lines.append("(* 1. Arrhenius Temperature-Dependent Dynamic Electrolyte Viscosity *)")
    lines.append("rTempFloat1 := rCoriolisFluidTemp_A + 273.15; (* Absolute fluid temperature [K] *)")
    lines.append("IF rTempFloat1 < 250.0 THEN")
    lines.append("    rTempFloat1 := 298.15; (* Default to 25 deg C if sensor uninitialized *)")
    lines.append("END_IF;")
    lines.append("(* Viscosity Arrhenius Law: mu(T) = mu_base * exp((Ea/R) * (1/T - 1/298.15)) *)")
    lines.append("rTempFloat2 := (rElectrolyteArrhenius_Ea / rGasConstant_R) * ((1.0 / rTempFloat1) - (1.0 / 298.15));")
    lines.append("IF rTempFloat2 > 5.0 THEN rTempFloat2 := 5.0; ELSIF rTempFloat2 < -5.0 THEN rTempFloat2 := -5.0; END_IF;")
    lines.append("rElectrolyteViscosity_Pa_s := rElectrolyteViscosity_Base * EXP(rTempFloat2);")
    lines.append("")

    # 2. Lucas-Washburn Capillary Penetration
    lines.append("(* 2. Dynamic Lucas-Washburn Porous Capillary Infiltration *)")
    lines.append("rLucasWashburn_CosTheta := COS(rLucasWashburn_ContactAngleDeg * 3.14159265 / 180.0);")
    lines.append("rLucasWashburn_PoreRadius_m := rLucasWashburn_PoreRadius_nm * 0.000000001;")
    lines.append("(* Capillary Meniscus Pressure: P_cap = (2 * gamma_LV * cos(theta)) / r_pore [Pa] *)")
    lines.append("rTempFloat3 := (2.0 * rLucasWashburn_GammaLV * rLucasWashburn_CosTheta) / rLucasWashburn_PoreRadius_m;")
    lines.append("(* Net Capillary Driving Pressure: DeltaP = P_cap + (P_soak - P_ch) [Pa] *)")
    lines.append("rTempFloat4 := rTempFloat3 + ((rX_hat[1] * 100000.0) - (rX_hat[0] * 100.0));")
    lines.append("IF rTempFloat4 < 0.0 THEN rTempFloat4 := 0.0; END_IF;")
    lines.append("(* Penetration Velocity: dL/dt = (r_pore^2 * DeltaP) / (8 * mu * L_wet * tortuosity) *)")
    lines.append("rTempFloat1 := (rX_hat[3] * 0.001) + 0.00005; (* Effective penetration depth [m] with singularity prevention *)")
    lines.append("rTempFloat2 := (rLucasWashburn_PoreRadius_m * rLucasWashburn_PoreRadius_m * rTempFloat4) / (8.0 * rElectrolyteViscosity_Pa_s * rTempFloat1 * rLucasWashburn_Tortuosity);")
    lines.append("(* Integrate wetting depth over scan delta [mm] *)")
    lines.append("rX_hat[3] := rX_hat[3] + (rTempFloat2 * 1000.0 * rScanDeltaSec);")
    lines.append("IF rX_hat[3] > 65.0 THEN rX_hat[3] := 65.0; END_IF; (* Cell electrode stack depth limit 65.0 mm *)")
    lines.append("(* Electrode pore saturation fraction S_wet [%] *)")
    lines.append("rX_hat[4] := (rX_hat[3] / 65.0) * 100.0;")
    lines.append("rEstimatedWettingDepth_mm := rX_hat[3];")
    lines.append("rEstimatedWettingFraction_Pct := rX_hat[4];")
    lines.append("rEstimatedWettingFraction := rX_hat[4];")
    lines.append("")

    # 3. Dynamic Cell Wetting Impedance Evolution
    lines.append("(* 3. Dynamic Wetting Interfacial Impedance Spectroscopy Correlation *)")
    lines.append("(* As wetting fraction increases, R_ct decays asymptotically from initial dry state (25 mOhm) to fully wetted (< 3.5 mOhm) *)")
    lines.append("rTempFloat1 := rX_hat[4] / 100.0; (* Wetting fraction [0..1] *)")
    lines.append("rX_hat[6] := 25.0 * EXP(-2.2 * rTempFloat1) + 2.85 * (1.0 - rTempFloat1) + 0.65;")
    lines.append("rX_hat[7] := 4.5 * EXP(-1.8 * rTempFloat1) + 0.85;")
    lines.append("rVotedCellImpedanceRct_mOhm := rX_hat[6];")
    lines.append("rVotedCellImpedanceR0_mOhm := rX_hat[7];")
    lines.append("")

    # 4. Ultrasonic Cavitation Degassing Bubble Dynamics
    lines.append("(* 4. Ultrasonic Acoustic Cavitation Bubble Degassing & Dissolution *)")
    lines.append("IF bUltrasonicGeneratorEnable THEN")
    lines.append("    (* Acoustic pressure generated by ultrasonic horn at 28 kHz: P_acoustic = sqrt(2 * rho * c * I_acoustic) *)")
    lines.append("    rUltrasonicAcousticPressure_bar := (rUltrasonicPowerSet_Watts / 500.0) * 3.85; (* Peak acoustic pressure [bar] *)")
    lines.append("    IF rUltrasonicAcousticPressure_bar >= rUltrasonicBlakeThreshold_bar THEN")
    lines.append("        (* Acoustic cavitation threshold exceeded: transient micro-bubble collapse & acoustic streaming *)")
    lines.append("        (* Bubble cavitation degassing dissolution rate d(alpha)/dt = - k_cav * alpha_gas *)")
    lines.append("        rBubbleDissolutionRate := 0.285 * rX_hat[5] * (rUltrasonicAcousticPressure_bar / rUltrasonicBlakeThreshold_bar);")
    lines.append("        rX_hat[5] := rX_hat[5] - (rBubbleDissolutionRate * rScanDeltaSec);")
    lines.append("    ELSE")
    lines.append("        (* Sub-cavitation stable diffusion degassing *)")
    lines.append("        rBubbleDissolutionRate := 0.045 * rX_hat[5];")
    lines.append("        rX_hat[5] := rX_hat[5] - (rBubbleDissolutionRate * rScanDeltaSec);")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rUltrasonicAcousticPressure_bar := 0.0;")
    lines.append("    (* Natural Henry's Law degassing under deep vacuum *)")
    lines.append("    IF rX_hat[0] < 1.0 THEN")
    lines.append("        rBubbleDissolutionRate := 0.025 * rX_hat[5];")
    lines.append("        rX_hat[5] := rX_hat[5] - (rBubbleDissolutionRate * rScanDeltaSec);")
    lines.append("    ELSE")
    lines.append("        rBubbleDissolutionRate := 0.0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("IF rX_hat[5] < 0.5 THEN rX_hat[5] := 0.5; END_IF; (* Minimum residual gas floor 0.5 ppm *)")
    lines.append("rEstimatedBubbleVolume_ppm := rX_hat[5];")
    lines.append("")

    # 5. Dosing Mass Integration
    lines.append("(* 5. Dosing Mass Precision Integration *)")
    lines.append("IF (rVotedCoriolisMassFlow_gps > 0.001) AND (nPackML_State = 80) THEN")
    lines.append("    rAccumulatedDoseMass_g := rAccumulatedDoseMass_g + (rVotedCoriolisMassFlow_gps * rScanDeltaSec);")
    lines.append("END_IF;")
    lines.append("rX_hat[2] := rAccumulatedDoseMass_g;")
    lines.append("rAccumulatedDoseMass := rAccumulatedDoseMass_g;")
    lines.append("rCalculatedMassDeviation_g := rAccumulatedDoseMass_g - rRecipeTargetDoseMass_g;")
    lines.append("rDoseMassDeviation := rCalculatedMassDeviation_g;")
    lines.append("")

    return lines

if __name__ == "__main__":
    code = "\n".join(get_part3_lines())
    print(f"Phase 3 Line Count: {len(get_part3_lines()):,}")
    print(f"Phase 3 Character Count: {len(code):,}")
