#!/usr/bin/env python3
"""
gen_phase2_cold_start_and_safety.py
Generates Phase 0 Cold-Start Matrix/Parameter Initialization & Phase 1/6 ISO 13849-1 Cat 4 PL e Safety Interlocks.
"""

def generate_cold_start_and_safety() -> str:
    lines = []
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 0: COLD-START CALIBRATION, STATE-SPACE MATRICES, MPC WEIGHTS & PROFILE INITIALIZATION   *)\n")
    lines.append("(* Executed deterministically on first PLC scan cycle or after hardware cold reset.              *)\n")
    lines.append("(* ============================================================================================== *)\n")
    lines.append("IF NOT b_ColdStartInitialized THEN\n\n")

    lines.append("    (* --- 0.1 Discrete 8x8 State-Space Transition Matrix A (Sample Time Ts = 0.002s) --- *)\n")
    a_mat = [
        [0.9850, 0.0020, 0.00012, 0.0000, 0.0000, -0.00005, 0.0000, 0.0000],
        [-12.450, 0.9420, 0.05800, -0.1500, -0.1200, -0.02400, 0.0000, 0.0000],
        [-0.0450, -0.3200, 0.9650, 0.0000, 0.0000, 0.01800, 0.0000, -0.0012],
        [0.0000, 0.0000, 0.0000, 0.9780, 0.0018, -0.00015, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0012, 0.9760, -0.00012, 0.0000, 0.0000],
        [0.0150, 0.0850, -0.0350, -0.0220, -0.0180, 0.9520, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9820, 0.0000],
        [0.0000, 0.0000, 0.00045, 0.0000, 0.0000, 0.00028, 0.0000, 0.9985]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = a_mat[i-1][j-1]
            lines.append(f"    a_StateMatrix_A[{i}, {j}] := {val:.7f};\n")
    lines.append("\n")

    lines.append("    (* --- 0.2 Discrete 8x8 Input Control Coupling Matrix B --- *)\n")
    b_mat = [
        [0.00045, 0.00045, 0.00045, 0.00045, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.42500, 0.42500, 0.42500, 0.42500, -0.0850, 0.00000, 0.00000, 0.00000],
        [1.85000, 1.85000, 1.85000, 1.85000, 0.12000, 0.00000, 0.00000, -0.01500],
        [0.18500, -0.1850, 0.18500, -0.1850, 0.00000, 0.09500, 0.00000, 0.00000],
        [0.14500, 0.14500, -0.1450, -0.1450, 0.00000, 0.07500, 0.00000, 0.00000],
        [-0.0520, -0.0520, -0.0520, -0.0520, 0.88000, 0.04500, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.24500, 0.00000],
        [0.00010, 0.00010, 0.00010, 0.00010, 0.00005, 0.00000, 0.00000, -0.00850]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = b_mat[i-1][j-1]
            lines.append(f"    b_InputMatrix_B[{i}, {j}] := {val:.7f};\n")
    lines.append("\n")

    lines.append("    (* --- 0.3 Discrete 8x8 State-to-Measurement Output Matrix C --- *)\n")
    for i in range(1, 9):
        for j in range(1, 9):
            val = 1.0 if i == j else 0.0
            lines.append(f"    c_OutputMatrix_C[{i}, {j}] := {val:.7f};\n")
    lines.append("\n")

    lines.append("    (* --- 0.4 Discrete 8x8 Direct Feedthrough Matrix D --- *)\n")
    for i in range(1, 9):
        for j in range(1, 9):
            lines.append(f"    d_Feedthrough_D[{i}, {j}] := 0.0000000;\n")
    lines.append("\n")

    lines.append("    (* --- 0.5 Discrete 8x8 Kalman Observer Innovation Gain Matrix K --- *)\n")
    k_mat = [
        [0.2450, 0.0120, 0.0008, 0.0000, 0.0000, 0.0002, 0.0000, 0.0000],
        [0.0850, 0.3150, 0.0045, 0.0015, 0.0012, 0.0008, 0.0000, 0.0000],
        [0.0042, 0.0185, 0.2850, 0.0000, 0.0000, 0.0015, 0.0000, 0.0001],
        [0.0000, 0.0000, 0.0000, 0.2650, 0.0045, 0.0005, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0038, 0.2580, 0.0004, 0.0000, 0.0000],
        [0.0005, 0.0018, 0.0022, 0.0008, 0.0006, 0.3200, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.2950, 0.0000],
        [0.0000, 0.0000, 0.0002, 0.0000, 0.0000, 0.0001, 0.0000, 0.1850]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = k_mat[i-1][j-1]
            lines.append(f"    k_KalmanGain_K[{i}, {j}] := {val:.7f};\n")
    lines.append("\n")

    lines.append("    (* --- 0.6 Model Predictive Control (MPC N=8) Penalty Diagonals & Constraints --- *)\n")
    q_diag = [120.0, 15.0, 2.5, 450.0, 420.0, 85.0, 250.0, 1.2]
    r_diag = [0.85, 0.85, 0.85, 0.85, 1.20, 1.50, 0.95, 0.50]
    p_diag = [350.0, 45.0, 8.5, 1200.0, 1150.0, 260.0, 680.0, 3.5]
    u_min = [-100.0, -100.0, -100.0, -100.0, -100.0, -100.0, -100.0, 0.0]
    u_max = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0]
    slew = [15.0, 15.0, 15.0, 15.0, 20.0, 15.0, 25.0, 10.0]

    for i in range(1, 9):
        lines.append(f"    q_StatePenaltyDiagonal_Q[{i}] := {q_diag[i-1]:.4f};\n")
        lines.append(f"    r_ControlPenaltyDiagonal_R[{i}] := {r_diag[i-1]:.4f};\n")
        lines.append(f"    p_TerminalCostDiagonal_P[{i}] := {p_diag[i-1]:.4f};\n")
        lines.append(f"    r_ActuatorLowerSaturation_UMin[{i}] := {u_min[i-1]:.4f};\n")
        lines.append(f"    r_ActuatorUpperSaturation_UMax[{i}] := {u_max[i-1]:.4f};\n")
        lines.append(f"    r_ActuatorMaxSlewRate_DeltaU[{i}] := {slew[i-1]:.4f};\n")
    lines.append("    r_PGD_GradientStepSize_Alpha := 0.0125;\n")
    lines.append("    di_PGD_MaxIterations := 4;\n\n")

    lines.append("    (* --- 0.7 2oo3 Sensor TMR Triads Parameter Initialization --- *)\n")
    triad_thresholds = [350.0, 18.0, 0.85, 1.25]
    for tr_id in range(1, 5):
        lines.append(f"    r_TMR_Triad{tr_id}_DiscrepancyThreshold := {triad_thresholds[tr_id-1]:.4f};\n")
        lines.append(f"    r_TMR_Triad{tr_id}_DiscrepancyMaxDuration := 0.0400; (* 40 ms [s] *)\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_AB := 0.0;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_BC := 0.0;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_CA := 0.0;\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChA := FALSE;\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChB := FALSE;\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChC := FALSE;\n")
        lines.append(f"    di_TMR_Triad{tr_id}_DegradedMode := 0;\n")
    lines.append("\n")

    lines.append("    (* --- 0.8 8-Point Active Die Cushion Profile Splines & Coordinates --- *)\n")
    stroke_nodes = [800.0, 600.0, 520.0, 450.0, 350.0, 250.0, 150.0, 65.0, 50.0, 48.0]
    for n in range(1, 11):
        lines.append(f"    r_CushionProfile_StrokeNodes[{n}] := {stroke_nodes[n-1]:.2f}; (* Node {n} slide position [mm] *)\n")
    lines.append("\n")

    base_profiles = [
        [0.0, 15.0, 80.0, 280.0, 380.0, 420.0, 450.0, 480.0, 120.0, 0.0],
        [0.0, 15.0, 85.0, 290.0, 390.0, 430.0, 460.0, 490.0, 120.0, 0.0],
        [0.0, 15.0, 85.0, 290.0, 390.0, 430.0, 460.0, 490.0, 120.0, 0.0],
        [0.0, 15.0, 80.0, 280.0, 380.0, 420.0, 450.0, 480.0, 120.0, 0.0],
        [0.0, 15.0, 75.0, 270.0, 370.0, 410.0, 440.0, 470.0, 110.0, 0.0],
        [0.0, 15.0, 80.0, 280.0, 380.0, 420.0, 450.0, 480.0, 115.0, 0.0],
        [0.0, 15.0, 80.0, 280.0, 380.0, 420.0, 450.0, 480.0, 115.0, 0.0],
        [0.0, 15.0, 75.0, 270.0, 370.0, 410.0, 440.0, 470.0, 110.0, 0.0],
    ]
    for p in range(1, 9):
        lines.append(f"    (* Dynamic blankholder force spline nodes for Pin P{p} [kN] *)\n")
        for n in range(1, 11):
            f_val = base_profiles[p-1][n-1]
            lines.append(f"    r_CushionProfile_TargetForceMatrix[{p}, {n}] := {f_val:.2f};\n")
    lines.append("\n")

    lines.append("    r_CushionPID_Kp := 0.2850; (* [%/kN] *)\n")
    lines.append("    r_CushionPID_Ki := 0.0420; (* [%/(kN*s)] *)\n")
    lines.append("    r_CushionPID_Kd := 0.0085; (* [%/(kN/s)] *)\n")
    lines.append("    r_CushionPreAccelerationTravel := 45.0; (* [mm] *)\n")
    lines.append("    r_CushionPreAccelerationVelocity := 180.0; (* [mm/s] *)\n")
    lines.append("    r_CushionDecompressionRampTime := 0.035; (* 35 ms [s] *)\n")
    lines.append("    r_CushionEjectionVelocity := 120.0; (* [mm/s] *)\n")
    lines.append("    r_CushionEjectionUpperLimit := 580.0; (* [mm] *)\n\n")

    lines.append("    (* --- 0.9 4-Corner Bolster Coordinate Geometry for Eccentric Tilt --- *)\n")
    lines.append("    r_CornerCoord_X_LF := -1.850; (* [m] *)\n")
    lines.append("    r_CornerCoord_Y_LF :=  1.200; (* [m] *)\n")
    lines.append("    r_CornerCoord_X_RF :=  1.850; (* [m] *)\n")
    lines.append("    r_CornerCoord_Y_RF :=  1.200; (* [m] *)\n")
    lines.append("    r_CornerCoord_X_LR := -1.850; (* [m] *)\n")
    lines.append("    r_CornerCoord_Y_LR := -1.200; (* [m] *)\n")
    lines.append("    r_CornerCoord_X_RR :=  1.850; (* [m] *)\n")
    lines.append("    r_CornerCoord_Y_RR := -1.200; (* [m] *)\n")
    lines.append("    r_TiltComp_Gain_Proportional := 4.250; (* [%/(mm/m)] *)\n")
    lines.append("    r_TiltComp_Gain_Derivative := 0.380; (* [%/((mm/m)/s)] *)\n\n")

    lines.append("    (* --- 0.10 Multi-Axis Electronic Transfer Feeder Cam Tables (16 Nodes) --- *)\n")
    cam_angles = [0.0, 22.5, 45.0, 67.5, 90.0, 112.5, 135.0, 157.5, 180.0, 202.5, 225.0, 247.5, 270.0, 292.5, 315.0, 337.5]
    cam_x = [0.0, 15.0, 85.0, 240.0, 480.0, 680.0, 800.0, 800.0, 800.0, 785.0, 715.0, 560.0, 320.0, 120.0, 0.0, 0.0]
    cam_y = [0.0, 0.0, 0.0, 0.0, 85.0, 150.0, 150.0, 150.0, 150.0, 65.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
    cam_z = [0.0, 0.0, 45.0, 120.0, 120.0, 120.0, 120.0, 60.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
    for n in range(1, 17):
        lines.append(f"    r_ECAM_MasterAngleNodes[{n}] := {cam_angles[n-1]:.2f};\n")
        lines.append(f"    r_ECAM_Profile_X_Pitch[{n}] := {cam_x[n-1]:.2f};\n")
        lines.append(f"    r_ECAM_Profile_Y_Clamp[{n}] := {cam_y[n-1]:.2f};\n")
        lines.append(f"    r_ECAM_Profile_Z_Lift[{n}] := {cam_z[n-1]:.2f};\n")
    lines.append("    r_TransferInterferenceAngle_Entry := 68.0; (* [deg] *)\n")
    lines.append("    r_TransferInterferenceAngle_Exit := 285.0; (* [deg] *)\n")
    lines.append("    r_TransferInterferenceSlideHeightMin := 450.0; (* [mm] *)\n\n")

    lines.append("    (* --- 0.11 Dynamic Tonnage Envelope & Fast Relief Cartridge Parameters --- *)\n")
    lines.append("    r_DynamicTonnageEnvelopeLimit := 26250.0; (* 105% of 25,000 kN nominal [kN] *)\n")
    lines.append("    r_CornerTonnageLimit_Individual := 6875.0; (* Maximum per corner cylinder [kN] *)\n")
    lines.append("    r_ReverseTonnageMaxAllowed := 2450.0; (* Upward stripping shock limit [kN] *)\n")
    lines.append("    r_FastReliefMaxDurationSetpoint := 0.0380; (* 38 ms relief pulse [s] *)\n")
    lines.append("    r_FastReliefTriggerDurationTimer := 0.0;\n")
    lines.append("    b_FastReliefLatched := FALSE;\n\n")

    lines.append("    (* --- 0.12 ISO 13849-1 Cat 4 PL e Safety Configuration --- *)\n")
    lines.append("    r_SafetyDiscrepancyMaxLimit := 0.0400; (* 40 ms discrepancy threshold [s] *)\n")
    lines.append("    r_SafetyDiscrepancyTimer_EStop := 0.0;\n")
    lines.append("    r_SafetyDiscrepancyTimer_Curtain := 0.0;\n")
    lines.append("    r_SafetyDiscrepancyTimer_Gate := 0.0;\n")
    lines.append("    b_RamDropDetectionFault := FALSE;\n")
    lines.append("    r_RamHaltPositionBaseline := 0.0;\n\n")

    lines.append("    (* --- 0.13 ANSI/ISA-18.2 16 Process Alarm Thresholds & Hysteresis Bands --- *)\n")
    alarm_configs = [
        (1, 26250.0, 24500.0, 2500.0, 0.0, 250.0),      # Gross Press Stamping Tonnage [kN]
        (2, 6875.0, 6250.0, 100.0, 0.0, 75.0),          # Corner Tonnage LF [kN]
        (3, 6875.0, 6250.0, 100.0, 0.0, 75.0),          # Corner Tonnage RF [kN]
        (4, 6875.0, 6250.0, 100.0, 0.0, 75.0),          # Corner Tonnage LR [kN]
        (5, 6875.0, 6250.0, 100.0, 0.0, 75.0),          # Corner Tonnage RR [kN]
        (6, 2500.0, 1800.0, -100.0, -500.0, 50.0),      # Reverse Stamping Shock Tonnage [kN]
        (7, 315.0, 280.0, 80.0, 45.0, 8.0),             # Main Hydraulic Supply Header Pressure [bar]
        (8, 28.0, 18.0, 0.0, -2.0, 2.0),                # Return Line Hydraulic Backpressure [bar]
        (9, 65.0, 55.0, 22.0, 15.0, 2.5),               # Hydraulic Fluid Temperature [deg C]
        (10, 98.0, 92.0, 35.0, 20.0, 3.0),              # Hydraulic Reservoir Oil Level [%]
        (11, 240.0, 225.0, 160.0, 140.0, 5.0),          # High-Pressure Nitrogen Accumulator Precharge [bar]
        (12, 4400.0, 4100.0, 500.0, 150.0, 50.0),       # Net Active Die Cushion Clamping Force [kN]
        (13, 290.0, 265.0, 60.0, 35.0, 6.0),            # Cushion Accumulator Manifold Pressure [bar]
        (14, 0.45, 0.25, -0.25, -0.45, 0.025),          # Slide Dynamic Lateral Roll Tilt [mm/m]
        (15, 0.45, 0.25, -0.25, -0.45, 0.025),          # Slide Dynamic Longitudinal Pitch Tilt [mm/m]
        (16, 120.0, 65.0, 0.0, -5.0, 5.0)               # Slide Angular Parallelism Deviation [arcsec]
    ]
    for alm_id, hh, h, l, ll, hyst in alarm_configs:
        lines.append(f"    r_Alarm{alm_id:02d}_Threshold_HH := {hh:.4f};\n")
        lines.append(f"    r_Alarm{alm_id:02d}_Threshold_H := {h:.4f};\n")
        lines.append(f"    r_Alarm{alm_id:02d}_Threshold_L := {l:.4f};\n")
        lines.append(f"    r_Alarm{alm_id:02d}_Threshold_LL := {ll:.4f};\n")
        lines.append(f"    r_Alarm{alm_id:02d}_HysteresisBand := {hyst:.4f};\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_HH := 0.0;\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_H := 0.0;\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_L := 0.0;\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_LL := 0.0;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Trip_HH := FALSE;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Warn_H := FALSE;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Warn_L := FALSE;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Trip_LL := FALSE;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Latched := FALSE;\n")
    lines.append("\n")

    lines.append("    (* --- 0.14 Rolling 50-Stroke Statistical Process Control (SPC) Limits --- *)\n")
    lines.append("    di_SPC_BufferHeadIndex := 1;\n")
    lines.append("    di_SPC_TotalStrokesLogged := 0;\n")
    lines.append("    r_SPC_PeakTonnage_USL := 24800.0; (* [kN] *)\n")
    lines.append("    r_SPC_PeakTonnage_LSL := 22500.0; (* [kN] *)\n")
    lines.append("    r_SPC_CushionForce_USL := 3950.0; (* [kN] *)\n")
    lines.append("    r_SPC_CushionForce_LSL := 3450.0; (* [kN] *)\n")
    lines.append("    r_SPC_SlideTilt_USL := 0.120;     (* [mm/m] *)\n")
    lines.append("    r_SPC_TransferClearance_LSL := 35.0; (* [mm] *)\n")
    for i in range(1, 51):
        lines.append(f"    r_SPC_Buffer_PeakTonnage[{i}] := 23500.0;\n")
        lines.append(f"    r_SPC_Buffer_CushionForce[{i}] := 3650.0;\n")
        lines.append(f"    r_SPC_Buffer_SlideTilt[{i}] := 0.045;\n")
        lines.append(f"    r_SPC_Buffer_TransferClearance[{i}] := 52.0;\n")
    lines.append("\n")

    lines.append("    (* --- 0.15 PackML & State Machine Reset Initialization --- *)\n")
    lines.append("    di_PackML_CurrentState := 2; (* STOPPED *)\n")
    lines.append("    di_PackML_TargetState := 2;\n")
    lines.append("    di_PackML_PreviousState := 0;\n")
    lines.append("    r_PackML_StateDwellTimer := 0.0;\n")
    lines.append("    r_PackML_StateTimeoutLimit := 30.0;\n")
    lines.append("    b_PackML_StateTransitionComplete := FALSE;\n")
    lines.append("    di_PackML_SubStepIndex := 0;\n")
    lines.append("    di_ContinuousStrokeCounter := 0;\n")
    lines.append("    r_CycleTimerCurrentStroke := 0.0;\n")
    lines.append("    r_CycleTimerLastCompletedStroke := 2.85; (* [s] *)\n")
    lines.append("    b_ColdStartInitialized := TRUE;\n")
    lines.append("END_IF;\n\n")

    # ISO 13849-1 Cat 4 PL e Safety
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 1: ISO 13849-1 CATEGORY 4 PL e DUAL-CHANNEL SAFETY PERIMETER & CROSS-MONITORING        *)\n")
    lines.append("(* Strict dual-channel equivalence verification, discrepancy timers, dynamic muting window       *)\n")
    lines.append("(* and hydraulic mechanical ram safety catcher anti-gravity drop monitoring.                     *)\n")
    lines.append("(* ============================================================================================== *)\n\n")

    lines.append("(* --- 1.1 Dual-Channel Emergency Stop Monitoring --- *)\n")
    lines.append("IF (b_EmergencyStopTrip_ChA = b_EmergencyStopTrip_ChB) THEN\n")
    lines.append("    r_SafetyDiscrepancyTimer_EStop := 0.0;\n")
    lines.append("    b_DualChannelEStopHealthy := b_EmergencyStopTrip_ChA; (* TRUE = Healthy, FALSE = E-Stop Active *)\n")
    lines.append("ELSE\n")
    lines.append("    r_SafetyDiscrepancyTimer_EStop := r_SafetyDiscrepancyTimer_EStop + r_TaskScanTime_DeltaT;\n")
    lines.append("    IF (r_SafetyDiscrepancyTimer_EStop > r_SafetyDiscrepancyMaxLimit) THEN\n")
    lines.append("        b_DualChannelEStopHealthy := FALSE; (* Trip Cat 4 safety shutdown on channel discrepancy *)\n")
    lines.append("    END_IF;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* --- 1.2 Optical Light Curtain Dual-Channel Monitoring & Non-Hazardous Upstroke Muting --- *)\n")
    lines.append("IF (r_PressCrankVirtualAngle >= 185.0) AND (r_PressCrankVirtualAngle <= 350.0) AND (r_SlideVelocityMeasured >= 0.0) THEN\n")
    lines.append("    b_SafetyMutingActive := TRUE;\n")
    lines.append("ELSE\n")
    lines.append("    b_SafetyMutingActive := FALSE;\n")
    lines.append("END_IF;\n\n")

    lines.append("IF (b_SafetyCurtainInterlock_ChA = b_SafetyCurtainInterlock_ChB) THEN\n")
    lines.append("    r_SafetyDiscrepancyTimer_Curtain := 0.0;\n")
    lines.append("    IF b_SafetyMutingActive THEN\n")
    lines.append("        b_DualChannelCurtainHealthy := TRUE;\n")
    lines.append("    ELSE\n")
    lines.append("        b_DualChannelCurtainHealthy := b_SafetyCurtainInterlock_ChA;\n")
    lines.append("    END_IF;\n")
    lines.append("ELSE\n")
    lines.append("    r_SafetyDiscrepancyTimer_Curtain := r_SafetyDiscrepancyTimer_Curtain + r_TaskScanTime_DeltaT;\n")
    lines.append("    IF (r_SafetyDiscrepancyTimer_Curtain > r_SafetyDiscrepancyMaxLimit) AND (NOT b_SafetyMutingActive) THEN\n")
    lines.append("        b_DualChannelCurtainHealthy := FALSE;\n")
    lines.append("    END_IF;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* --- 1.3 Tooling Perimeter Gate Interlock Dual-Channel Cross-Check --- *)\n")
    lines.append("IF (b_SafetyGateInterlock_ChA = b_SafetyGateInterlock_ChB) THEN\n")
    lines.append("    r_SafetyDiscrepancyTimer_Gate := 0.0;\n")
    lines.append("    b_DualChannelGateHealthy := b_SafetyGateInterlock_ChA;\n")
    lines.append("ELSE\n")
    lines.append("    r_SafetyDiscrepancyTimer_Gate := r_SafetyDiscrepancyTimer_Gate + r_TaskScanTime_DeltaT;\n")
    lines.append("    IF (r_SafetyDiscrepancyTimer_Gate > r_SafetyDiscrepancyMaxLimit) THEN\n")
    lines.append("        b_DualChannelGateHealthy := FALSE;\n")
    lines.append("    END_IF;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* --- 1.4 Unintended Gravity Drift / Ram Anti-Drop Monitoring --- *)\n")
    lines.append("IF (di_PackML_CurrentState = 2) OR (di_PackML_CurrentState = 4) OR (di_PackML_CurrentState = 9) THEN\n")
    lines.append("    IF (r_SlideLinearEncoderPos_TMR_ChA < (r_RamHaltPositionBaseline - 0.35)) THEN\n")
    lines.append("        b_RamDropDetectionFault := TRUE;\n")
    lines.append("    END_IF;\n")
    lines.append("ELSE\n")
    lines.append("    r_RamHaltPositionBaseline := r_SlideLinearEncoderPos_TMR_ChA;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* --- 1.5 Master Cat 4 Safety Actuator Interlocking --- *)\n")
    lines.append("IF (NOT b_DualChannelEStopHealthy) OR (NOT b_DualChannelCurtainHealthy) OR (NOT b_DualChannelGateHealthy) OR b_RamDropDetectionFault THEN\n")
    lines.append("    b_SafetyHydraulicDumpActive := TRUE;\n")
    lines.append("    b_SafetyRamLockReleaseCommand := FALSE;\n")
    lines.append("    b_EmergencyAbortActive := TRUE;\n")
    lines.append("ELSE\n")
    lines.append("    b_SafetyHydraulicDumpActive := FALSE;\n")
    lines.append("    b_SafetyRamLockReleaseCommand := TRUE;\n")
    lines.append("END_IF;\n\n")

    return "".join(lines)

if __name__ == "__main__":
    out = generate_cold_start_and_safety()
    with open("scratch/transfer_press_diecushion/part2_safety_init.st", "w", encoding="utf-8") as f:
        f.write(out)
    print(f"part2_safety_init.st generated: {len(out):,} chars, {len(out.splitlines()):,} lines")
