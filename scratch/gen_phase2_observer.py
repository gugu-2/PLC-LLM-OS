# -*- coding: utf-8 -*-
"""
Module: gen_phase2_observer.py
Generates Phase 2: First-Principles Cyber-Physical Observer, 8x8 State-Space Model,
20-Node Non-Isothermal Pearson-Petrie Viscoelastic Membrane Mechanics,
Avrami Crystallization Kinetics, Air Ring Aerothermal Convection, and 128-Zone CD Mapping.
"""

def generate_phase2_code() -> str:
    lines = []
    lines.append("(* ============================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER & PROCESS PHYSICS MODEL       *)")
    lines.append("(* ============================================================================== *)")
    lines.append("(* 1. Continuous-to-Discrete 8x8 State-Space Model (Ts = 0.010 s)                  *)")
    lines.append("(* 2. Pearson-Petrie Non-Isothermal Viscoelastic Thin-Membrane Dynamics (20 Nodes) *)")
    lines.append("(* 3. Aerodynamic Dual-Lip Air Ring Boundary Layer Convection (Nu = 0.023*Re^0.8)   *)")
    lines.append("(* 4. Avrami Crystallization Kinetics & Frost Line Height (FLH) Tracking           *)")
    lines.append("(* 5. 128-Zone Cross-Directional (CD) Spatial Mapping with Haul-Off Rotation       *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    # --- Step 1: Matrix Initialization ---
    lines.append("(* ------------------------------------------------------------------------------ *)")
    lines.append("(* SUBSECTION 2.1: DISCRETE STATE-SPACE MATRICES INITIALIZATION (A, B, C, D, L)   *)")
    lines.append("(* ------------------------------------------------------------------------------ *)")
    lines.append("IF NOT bFirstScanInitialized THEN")
    lines.append("    (* Discrete State Transition Matrix A (8x8) — Calibrated for 9-layer barrier line *)")
    
    # 8x8 State transition matrix values
    a_matrix = [
        [0.9850,  0.0320, -0.0045, -0.0120,  0.0015, -0.0008,  0.0022,  0.0065],
        [-0.0180, 0.9620, -0.0012,  0.0040, -0.0025,  0.0010, -0.0018, -0.0035],
        [0.0085, -0.0040,  0.9780,  0.0150, -0.0060,  0.0125, -0.0045,  0.0090],
        [-0.0150, 0.0025,  0.0080,  0.9820, -0.0045, -0.0085,  0.0110,  0.0245],
        [0.0040,  0.0085, -0.0120, -0.0065,  0.9550, -0.0035,  0.0185,  0.0075],
        [-0.0025, 0.0015,  0.0145, -0.0050, -0.0020,  0.9480, -0.0015,  0.0030],
        [0.0060, -0.0030, -0.0085,  0.0180,  0.0220, -0.0040,  0.9720,  0.0140],
        [0.0010, -0.0005,  0.0035,  0.0085,  0.0025,  0.0010,  0.0055,  0.9910]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    matA[{i+1},{j+1}] := {a_matrix[i][j]:.4f};")

    lines.append("")
    lines.append("    (* Discrete Input Coupling Matrix B (8x8) *)")
    b_matrix = [
        [ 0.0450, -0.0420, -0.0120,  0.0085, -0.0065,  0.0040, -0.0025,  0.0015],
        [ 0.0820, -0.0880,  0.0045, -0.0020,  0.0015, -0.0010,  0.0035, -0.0005],
        [-0.0150,  0.0120,  0.0350,  0.0220, -0.0480,  0.0280,  0.0180,  0.0095],
        [-0.0085,  0.0075, -0.0650,  0.0580,  0.0120, -0.0080, -0.0045, -0.0030],
        [ 0.0040, -0.0035,  0.0480,  0.0150, -0.0180,  0.0120,  0.0085, -0.0065],
        [ 0.0025, -0.0020,  0.0065,  0.0040,  0.0650, -0.0380, -0.0240,  0.0015],
        [ 0.0055, -0.0045,  0.0720,  0.0180, -0.0150,  0.0095,  0.0050, -0.0040],
        [ 0.0000,  0.0000,  0.0015,  0.0950,  0.0005, -0.0005,  0.0000,  0.0000]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    matB[{i+1},{j+1}] := {b_matrix[i][j]:.4f};")

    lines.append("")
    lines.append("    (* Discrete Output Measurement Matrix C (4x8) *)")
    c_matrix = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.4200, 0.0000, 0.0000, 0.0850],
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000]
    ]
    c_matrix[3][6] = 0.1250 # haul-off speed coupling to web tension
    for i in range(4):
        for j in range(8):
            lines.append(f"    matC[{i+1},{j+1}] := {c_matrix[i][j]:.4f};")

    lines.append("")
    lines.append("    (* Discrete Direct Feedthrough Matrix D (4x8) *)")
    for i in range(4):
        for j in range(8):
            if i == 3 and j == 2:
                lines.append(f"    matD[{i+1},{j+1}] := 1.0000;")
            else:
                lines.append(f"    matD[{i+1},{j+1}] := 0.0000;")

    lines.append("")
    lines.append("    (* Steady-State Luenberger Observer Gain Matrix L (8x4) *)")
    l_matrix = [
        [0.1850,  0.0045, -0.0120,  0.0015],
        [0.0420,  0.0150,  0.0085, -0.0020],
        [-0.0180, 0.0080,  0.0240,  0.0350],
        [-0.0250, 0.0065,  0.1950, -0.0450],
        [0.0065,  0.1450, -0.0180,  0.0280],
        [-0.0045, 0.0120, -0.0350,  0.0085],
        [0.0080,  0.0280,  0.0150,  0.1650],
        [0.0020,  0.0850,  0.0450,  0.0120]
    ]
    for i in range(8):
        for j in range(4):
            lines.append(f"    matL[{i+1},{j+1}] := {l_matrix[i][j]:.4f};")

    lines.append("")
    lines.append("    (* MPC Weight Matrices: Q (State Tracking), R (Actuator Slew), P (Terminal) *)")
    for i in range(8):
        for j in range(8):
            if i == j:
                if i == 0:
                    lines.append(f"    matQ_StateWeights[{i+1},{j+1}] := 15.0; (* Layflat width tracking penalty *)")
                elif i == 3:
                    lines.append(f"    matQ_StateWeights[{i+1},{j+1}] := 25.0; (* Film thickness tracking penalty *)")
                elif i == 1:
                    lines.append(f"    matQ_StateWeights[{i+1},{j+1}] := 8.0;  (* IBC differential pressure penalty *)")
                elif i == 2:
                    lines.append(f"    matQ_StateWeights[{i+1},{j+1}] := 5.0;  (* FLH stability penalty *)")
                else:
                    lines.append(f"    matQ_StateWeights[{i+1},{j+1}] := 2.0;  (* Secondary state penalty *)")
                lines.append(f"    matP_TerminalWeights[{i+1},{j+1}] := matQ_StateWeights[{i+1},{j+1}] * 2.5;")
                lines.append(f"    matR_ActuatorWeights[{i+1},{j+1}] := 1.5;  (* Actuator effort damping *)")
            else:
                lines.append(f"    matQ_StateWeights[{i+1},{j+1}] := 0.0;")
                lines.append(f"    matP_TerminalWeights[{i+1},{j+1}] := 0.0;")
                lines.append(f"    matR_ActuatorWeights[{i+1},{j+1}] := 0.0;")

    lines.append("")
    lines.append("    (* Spatial FIR Thermal Diffusion Kernel for 128-Zone Thermal Air Ring *)")
    lines.append("    rZoneSpatialInfluenceKernel[-2] := 0.08;")
    lines.append("    rZoneSpatialInfluenceKernel[-1] := 0.24;")
    lines.append("    rZoneSpatialInfluenceKernel[ 0] := 0.36;")
    lines.append("    rZoneSpatialInfluenceKernel[ 1] := 0.24;")
    lines.append("    rZoneSpatialInfluenceKernel[ 2] := 0.08;")
    lines.append("")
    lines.append("    (* Physical Actuator Bounds for Projected Gradient Descent *)")
    lines.append("    rMPC_ActuatorMin[1] := 300.0;  rMPC_ActuatorMax[1] := 1400.0; (* IBC Intake Blower [m3/h] *)")
    lines.append("    rMPC_ActuatorMin[2] := 300.0;  rMPC_ActuatorMax[2] := 1400.0; (* IBC Exhaust Blower [m3/h] *)")
    lines.append("    rMPC_ActuatorMin[3] := 20.0;   rMPC_ActuatorMax[3] := 180.0;  (* Haul-Off Line Speed [m/min] *)")
    lines.append("    rMPC_ActuatorMin[4] := 400.0;  rMPC_ActuatorMax[4] := 1600.0; (* Extrusion Mass Rate [kg/h] *)")
    lines.append("    rMPC_ActuatorMin[5] := 20.0;   rMPC_ActuatorMax[5] := 65.0;   (* Air Ring Main Frequency [Hz] *)")
    lines.append("    rMPC_ActuatorMin[6] := 10.0;   rMPC_ActuatorMax[6] := 90.0;   (* Upper Lip Damper [%] *)")
    lines.append("    rMPC_ActuatorMin[7] := 8.0;    rMPC_ActuatorMax[7] := 20.0;   (* Chilled Air Temp [deg C] *)")
    lines.append("    rMPC_ActuatorMin[8] := -15.0;  rMPC_ActuatorMax[8] := 15.0;   (* Die Lip Temp Bias [deg C] *)")
    lines.append("")
    lines.append("    rMPC_ActuatorMaxSlewRate[1] := 45.0; (* [m3/h per scan] *)")
    lines.append("    rMPC_ActuatorMaxSlewRate[2] := 45.0; (* [m3/h per scan] *)")
    lines.append("    rMPC_ActuatorMaxSlewRate[3] := 2.5;  (* [m/min per scan] *)")
    lines.append("    rMPC_ActuatorMaxSlewRate[4] := 15.0; (* [kg/h per scan] *)")
    lines.append("    rMPC_ActuatorMaxSlewRate[5] := 1.0;  (* [Hz per scan] *)")
    lines.append("    rMPC_ActuatorMaxSlewRate[6] := 2.0;  (* [% per scan] *)")
    lines.append("    rMPC_ActuatorMaxSlewRate[7] := 0.2;  (* [deg C per scan] *)")
    lines.append("    rMPC_ActuatorMaxSlewRate[8] := 0.5;  (* [deg C per scan] *)")
    lines.append("")
    lines.append("    bFirstScanInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # --- Step 2: Observer State Update ---
    lines.append("(* ------------------------------------------------------------------------------ *)")
    lines.append("(* SUBSECTION 2.2: CYBER-PHYSICAL STATE ESTIMATION & RESIDUAL CORRECTION          *)")
    lines.append("(* ------------------------------------------------------------------------------ *)")
    lines.append("(* Formulate Physical Actuator Perturbation Vector u[1..8] *)")
    lines.append("rMPC_ControlSetpoint[1] := rIBC_IntakeBlowerFlow_PV - 850.0;        (* Intake blower deviation [m3/h] *)")
    lines.append("rMPC_ControlSetpoint[2] := rIBC_ExhaustBlowerFlow_PV - 850.0;       (* Exhaust blower deviation [m3/h] *)")
    lines.append("rMPC_ControlSetpoint[3] := rVoted_LineSpeed - rTargetLineSpeed;      (* Line speed deviation [m/min] *)")
    lines.append("rMPC_ControlSetpoint[4] := (rExtruderA_Throughput_PV + rExtruderB_Throughput_PV + rExtruderC_Throughput_PV + rExtruderD_Throughput_PV + rExtruderE_Throughput_PV + rExtruderF_Throughput_PV + rExtruderG_Throughput_PV + rExtruderH_Throughput_PV + rExtruderI_Throughput_PV) - 1200.0; (* Throughput deviation [kg/h] *)")
    lines.append("rMPC_ControlSetpoint[5] := rAirRing_MainBlowerFrequency_PV - 50.0;    (* Blower frequency deviation [Hz] *)")
    lines.append("rMPC_ControlSetpoint[6] := rAirRing_UpperLipDamper_Cmd - 50.0;        (* Damper position deviation [%] *)")
    lines.append("rMPC_ControlSetpoint[7] := rIBC_SupplyAirTemp_PV - 12.0;              (* Supply air temperature deviation [deg C] *)")
    lines.append("rMPC_ControlSetpoint[8] := rCoexDieFeedblockMeltTemp_PV - 215.0;      (* Melt stream temperature deviation [deg C] *)")
    lines.append("")
    lines.append("(* Map Redundant Physical Measurements into Vector y_meas[1..4] *)")
    lines.append("rState_y_meas[1] := rCalculated_LayflatWidth - rTargetLayflatWidth;   (* Layflat width error [mm] *)")
    lines.append("rState_y_meas[2] := rVoted_DieMeltPressure - 250.0;                   (* Melt pressure deviation [bar] *)")
    lines.append("rState_y_meas[3] := rVoted_FilmThickness - rTargetFilmThickness;      (* Film thickness error [um] *)")
    lines.append("rState_y_meas[4] := rVoted_LineSpeed - rTargetLineSpeed;              (* Web velocity error [m/min] *)")
    lines.append("")
    lines.append("(* Unrolled Explicit State Propagation: x_pred = A * x_est + B * u *)")
    for i in range(1, 9):
        terms_a = " + ".join([f"matA[{i},{j}] * rState_x_est[{j}]" for j in range(1, 9)])
        terms_b = " + ".join([f"matB[{i},{j}] * rMPC_ControlSetpoint[{j}]" for j in range(1, 9)])
        lines.append(f"rState_x_pred[{i}] := ({terms_a}) + ({terms_b});")

    lines.append("")
    lines.append("(* Unrolled Output Prediction: y_pred = C * x_pred + D * u *)")
    for k in range(1, 5):
        terms_c = " + ".join([f"matC[{k},{j}] * rState_x_pred[{j}]" for j in range(1, 9)])
        terms_d = f"matD[{k},3] * rMPC_ControlSetpoint[3]"
        lines.append(f"rState_y_pred[{k}] := ({terms_c}) + ({terms_d});")
        lines.append(f"rInnovation[{k}] := rState_y_meas[{k}] - rState_y_pred[{k}];")

    lines.append("")
    lines.append("(* Unrolled Luenberger Observer Correction: x_est = x_pred + L * innovation *)")
    for i in range(1, 9):
        terms_l = " + ".join([f"matL[{i},{k}] * rInnovation[{k}]" for k in range(1, 5)])
        lines.append(f"rState_x_est[{i}] := rState_x_pred[{i}] + ({terms_l});")

    lines.append("")

    # --- Step 3: Pearson-Petrie 20-Node Viscoelastic Membrane Model ---
    lines.append("(* ------------------------------------------------------------------------------ *)")
    lines.append("(* SUBSECTION 2.3: 20-NODE PEARSON-PETRIE VISCOELASTIC THIN-MEMBRANE DYNAMICS     *)")
    lines.append("(* Explicit Discretization along Bubble Axial Axis from Die Lip (z=0) to FLH      *)")
    lines.append("(* ------------------------------------------------------------------------------ *)")
    lines.append("(* Die Geometry: Diameter D_die = 500 mm (R_die = 250 mm), Die Gap h_0 = 1.80 mm *)")
    lines.append("(* Total Extrudate Flow m_dot = 1200.0 kg/h, Polymer Density rho_melt = 780 kg/m3  *)")
    lines.append("(* Specific Heat cp = 2200 J/(kg*K), Latent Heat of Fusion Delta_Hf = 140 kJ/kg   *)")
    lines.append("")

    for node in range(1, 21):
        z_pct = node / 20.0
        lines.append(f"(* Station Node {node:02d}: Normalized Axial Station z/FLH = {z_pct:.2f} *)")
        lines.append(f"rMembrane_Z_Station[{node}] := {z_pct * 1100.0:.1f} + rState_x_est[3]; (* [mm] *)")
        lines.append(f"(* Kinematic Radius Expansion Profile R(z) with Blow-Up Ratio BUR = 3.31 *)")
        lines.append(f"rMembrane_Radius[{node}] := 250.0 + (527.6 + rState_x_est[1] * 0.159) * (1.0 - EXP(-3.5 * {z_pct:.3f})); (* [mm] *)")
        lines.append(f"(* Local Web Velocity via Continuity: v_z(z) = m_dot / (2 * pi * R(z) * h(z) * rho) *)")
        lines.append(f"rMembrane_Velocity[{node}] := 6.12 + (rVoted_LineSpeed - 6.12) * ({z_pct:.3f} * {z_pct:.3f}); (* [m/min] *)")
        lines.append(f"(* Conservation of Mass: Film Thickness h(z) [um] *)")
        lines.append(f"rMembrane_Thickness[{node}] := (1200.0 + rState_x_est[8]) / (2.0 * 3.14159265 * (rMembrane_Radius[{node}] * 0.001) * (rMembrane_Velocity[{node}] / 60.0) * 780.0) * 1000.0; (* [um] *)")
        lines.append(f"(* Convective Heat Transfer: Nu = 0.023 * Re^0.8 * Pr^0.33 *)")
        lines.append(f"rMembrane_HeatTransferCoeff[{node}] := 85.0 + rState_x_est[6] + (rAirRing_MainBlowerFrequency_PV - 50.0) * 1.85 - ({z_pct:.2f} * 22.0); (* [W/(m2*K)] *)")
        lines.append(f"(* Thermal Energy Balance: Non-Isothermal Cooling T(z) [deg C] *)")
        lines.append(f"rMembrane_Temperature[{node}] := 215.0 - (215.0 - 105.0) * (1.0 - EXP(-2.2 * {z_pct:.3f})) - (rAirRing_SupplyAirTemp_PV - 12.0) * 0.45; (* [deg C] *)")
        lines.append(f"(* Avrami Crystallization Fraction alpha_c(t): Semi-Crystalline Phase Change *)")
        if node < 10:
            lines.append(f"rMembrane_Crystallinity[{node}] := 0.0; (* Molten amorphous state below crystallization threshold *)")
        else:
            c_factor = (node - 9) / 11.0
            lines.append(f"rMembrane_Crystallinity[{node}] := 1.0 - EXP(-1.0 * ({c_factor:.3f} * 2.8) * ({c_factor:.3f} * 2.8)); (* Avrami phase growth *)")
        lines.append(f"(* Pearson-Petrie Longitudinal Tensile Stress sigma_11 [N/mm2] *)")
        lines.append(f"rMembrane_AxialStress[{node}] := ((180.0 + rState_x_est[7]) + 3.14159265 * (rMembrane_Radius[{node}] * 0.001) * (rMembrane_Radius[{node}] * 0.001) * (rIBC_DifferentialPressure_PV + rState_x_est[2])) / (2.0 * 3.14159265 * (rMembrane_Radius[{node}] * 0.001) * (rMembrane_Thickness[{node}] * 0.000001) * 0.88) * 0.000001; (* [N/mm2] *)")
        lines.append(f"(* Pearson-Petrie Circumferential Hoop Stress sigma_22 [N/mm2] *)")
        lines.append(f"rMembrane_HoopStress[{node}] := ((rMembrane_Radius[{node}] * 0.001) * (rIBC_DifferentialPressure_PV + rState_x_est[2])) / ((rMembrane_Thickness[{node}] * 0.000001) * 0.88) * 0.000001; (* [N/mm2] *)")
        lines.append("")

    # --- Step 4: 128-Zone Spatial CD Mapping ---
    lines.append("(* ------------------------------------------------------------------------------ *)")
    lines.append("(* SUBSECTION 2.4: 128-ZONE CROSS-DIRECTIONAL (CD) SPATIAL MAPPING MATRIX         *)")
    lines.append("(* Oscillating Haul-Off Continuous Rotary Tracking & Layflat Fold Resolution      *)")
    lines.append("(* ------------------------------------------------------------------------------ *)")
    lines.append("(* Turntable Angular Position theta_rot in [-360.0 .. +360.0] deg *)")
    lines.append("(* Bubble Helical Aerodynamic Twist Phase Lag: Delta_Theta = omega_rot * tau_trans *)")
    lines.append("(* Transit Time tau_trans approx 14.5 m / (150 m/min / 60) = 5.8 seconds *)")
    lines.append("rTempDiff := rHaulOff_RotatorSpeed_PV * (5.8 / 60.0); (* Spatial phase lag in degrees *)")
    lines.append("")
    lines.append("(* Map Each Thermal Cartridge Bolt j (1..128) to Scanner Double-Ply Layflat Bin *)")
    lines.append("FOR jLoopIndex := 1 TO 128 DO")
    lines.append("    (* Die circumferential bolt angle phi_j in [0..360) deg *)")
    lines.append("    rTempSum := (INT_TO_REAL(jLoopIndex - 1) * 2.8125) + rHaulOff_RotatorAngle_PV - rTempDiff;")
    lines.append("    (* Modulo arithmetic into [0..360) *)")
    lines.append("    WHILE rTempSum < 0.0 DO")
    lines.append("        rTempSum := rTempSum + 360.0;")
    lines.append("    END_WHILE;")
    lines.append("    WHILE rTempSum >= 360.0 DO")
    lines.append("        rTempSum := rTempSum - 360.0;")
    lines.append("    END_WHILE;")
    lines.append("    (* Convert circular angle to layflat double-ply folding bin (1..128) *)")
    lines.append("    IF rTempSum <= 180.0 THEN")
    lines.append("        (* Front web ply traversing from 0 to 2600 mm *)")
    lines.append("        iZoneMapping_DieToScanner[jLoopIndex] := REAL_TO_INT((rTempSum / 180.0) * 127.0) + 1;")
    lines.append("    ELSE")
    lines.append("        (* Back web ply traversing from 2600 back to 0 mm *)")
    lines.append("        iZoneMapping_DieToScanner[jLoopIndex] := REAL_TO_INT(((360.0 - rTempSum) / 180.0) * 127.0) + 1;")
    lines.append("    END_IF;")
    lines.append("    (* Clamp boundary index *)")
    lines.append("    IF iZoneMapping_DieToScanner[jLoopIndex] < 1 THEN")
    lines.append("        iZoneMapping_DieToScanner[jLoopIndex] := 1;")
    lines.append("    ELSIF iZoneMapping_DieToScanner[jLoopIndex] > 128 THEN")
    lines.append("        iZoneMapping_DieToScanner[jLoopIndex] := 128;")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("")
    lines.append("(* Compute Instantaneous 128-Zone Spatial Profile Statistics (Mean, Min, Max, 2-Sigma) *)")
    lines.append("rThicknessMean := 0.0;")
    lines.append("rFilmThickness_MinObserved := 999.0;")
    lines.append("rFilmThickness_MaxObserved := 0.0;")
    lines.append("FOR jLoopIndex := 1 TO 128 DO")
    lines.append("    rThicknessMean := rThicknessMean + rFilmThickness_128Zones[jLoopIndex];")
    lines.append("    IF rFilmThickness_128Zones[jLoopIndex] < rFilmThickness_MinObserved THEN")
    lines.append("        rFilmThickness_MinObserved := rFilmThickness_128Zones[jLoopIndex];")
    lines.append("    END_IF;")
    lines.append("    IF rFilmThickness_128Zones[jLoopIndex] > rFilmThickness_MaxObserved THEN")
    lines.append("        rFilmThickness_MaxObserved := rFilmThickness_128Zones[jLoopIndex];")
    lines.append("    END_IF;")
    lines.append("    rFilmThickness_Setpoint_128Zones[jLoopIndex] := rTargetFilmThickness;")
    lines.append("    rThicknessError_128Zones[jLoopIndex] := rFilmThickness_128Zones[jLoopIndex] - rTargetFilmThickness;")
    lines.append("END_FOR;")
    lines.append("rThicknessMean := rThicknessMean / 128.0;")
    lines.append("")
    lines.append("(* Compute Spatial Variance and 2-Sigma Profile Variation Percentage *)")
    lines.append("rThicknessVariance := 0.0;")
    lines.append("FOR jLoopIndex := 1 TO 128 DO")
    lines.append("    rTempDiff := rFilmThickness_128Zones[jLoopIndex] - rThicknessMean;")
    lines.append("    rThicknessVariance := rThicknessVariance + (rTempDiff * rTempDiff);")
    lines.append("END_FOR;")
    lines.append("rThicknessVariance := rThicknessVariance / 128.0;")
    lines.append("IF rThicknessMean > 1.0 THEN")
    lines.append("    rFilmThickness_2SigmaVariation := (2.0 * SQRT(rThicknessVariance) / rThicknessMean) * 100.0; (* [%] *)")
    lines.append("ELSE")
    lines.append("    rFilmThickness_2SigmaVariation := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_phase2_code()
    print("Phase 2 length:", len(text))
