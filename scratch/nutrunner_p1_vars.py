# scratch/nutrunner_p1_vars.py
"""
Part 1: Function Block Header, Mathematical Architecture, and VAR Declarations
System: Automated Automotive Chassis 16-Spindle DC Electric Nutrunner & Tightening Station
Target FB: FB_Automotive_Chassis_16SpindleNutrunner_TorqueAngleTightening
Standard: VDI/VDE 2862 Cat A, ISO 5393, EN ISO 16047, ISO 13849-1 Cat 4 PL e
"""

def generate_vars() -> str:
    lines = []
    lines.append("FUNCTION_BLOCK FB_Automotive_Chassis_16SpindleNutrunner_TorqueAngleTightening")
    lines.append("(*")
    lines.append(" ====================================================================================================================")
    lines.append("  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & INDUSTRIAL PRODUCTION BENCHMARK")
    lines.append(" ====================================================================================================================")
    lines.append("  Sector: Automotive & Commercial Vehicles (Chassis, Axle & Subframe Assembly)")
    lines.append("  Station: Automated Front/Rear Chassis Subframe 16-Spindle Synchronous DC Electric Nutrunner Cell")
    lines.append("  Peak Torque: 450.0 [Nm] per spindle | Fasteners: M16x1.5 Grade 10.9 & 12.9 Structural Flanged Bolts")
    lines.append("  Safety Standard: VDI/VDE 2862 Blatt 1 & Blatt 2 Category A (Life-Critical Safety Fastening Joint)")
    lines.append("  Target Function Block: FB_Automotive_Chassis_16SpindleNutrunner_TorqueAngleTightening")
    lines.append("  Author: Lumina Synthetic Data Architect (V7 Max-Persona: 75+ Years Principal Automation Fellow & Cyber-Physical Chair)")
    lines.append("  Key Capabilities:")
    lines.append("    - Dynamic Yield-Point Gradient Observer (dT/dtheta, d2T/dtheta2) with 1.0 [ms] deterministic real-time cutoff")
    lines.append("    - Real-Time Piezo Dynamic Bolt Clamping Preload Tension Transducers (direct ultrasonic/piezo clamp force)")
    lines.append("    - Fast Friction Coefficient Windows (mu_thread, mu_underhead) per Kellermann & Klein / Motosh formulation")
    lines.append("    - Reaction Bar Pneumatic Clamping & Deflection Strain Gauges with cross-axis torque neutralization")
    lines.append("    - 16x16 Elastic Relaxation Multi-Spindle Cross-Talk Interaction Matrix Compensation")
    lines.append("    - Receding-Horizon Model Predictive Control (MPC) with unrolled N=8 horizon and Projected Gradient Descent (PGD)")
    lines.append("    - 5 Sensor Triads 2oo3 Triple Modular Redundancy (TMR) with bumpless degradation")
    lines.append("    - 16-Stage OMAC PackML Finite State Machine with synchronous snug barrier and top-off dwell")
    lines.append("    - ANSI/ISA-18.2 Multi-Tiered Process Alarms (HH, H, L, LL) with deadband hysteresis")
    lines.append("    - ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 Dual-Channel Safety Interlocks")
    lines.append("    - 32-Bit Bit-Packed Industrial Telemetry & Real-Time SPC Rolling Cpk Quality Metrics")
    lines.append(" ====================================================================================================================")
    lines.append("  MATHEMATICAL FORMULATIONS & FIRST-PRINCIPLES CYBER-PHYSICAL MODELING:")
    lines.append(" ")
    lines.append("  1. KELLERMANN & KLEIN (MOTOSH / VDI 2230 / ISO 16047) FASTENER MECHANICS:")
    lines.append("     Total applied tightening torque T_total decomposes into pitch torque, thread friction, and underhead friction:")
    lines.append("       T_total = F_M * [ 0.159 * P + 0.578 * d2 * mu_th + (Db / 2.0) * mu_b ]")
    lines.append("       where:")
    lines.append("         F_M   : Bolt axial clamping preload tension [kN]")
    lines.append("         P     : Thread pitch = 1.50 [mm]")
    lines.append("         d2    : Thread pitch diameter = 14.701 [mm] (for M16x1.5)")
    lines.append("         Db    : Effective bearing head diameter = 21.80 [mm]")
    lines.append("         mu_th : Thread friction coefficient in [0.08, 0.16]")
    lines.append("         mu_b  : Underhead bearing friction coefficient in [0.08, 0.15]")
    lines.append("     Rearranging for developed clamp preload force F_M:")
    lines.append("       F_M = T_total / [ 0.159 * P + 0.578 * d2 * mu_th + 0.5 * Db * mu_b ]")
    lines.append(" ")
    lines.append("  2. DYNAMIC YIELD-POINT GRADIENT DYNAMICS (dT/dtheta, d2T/dtheta2):")
    lines.append("     In the elastic Hookean regime:")
    lines.append("       dT/dtheta = (P / 360.0) * [ (c_bolt * c_joint) / (c_bolt + c_joint) ] * r_eff")
    lines.append("       Peak elastic gradient calibrated at (dT/dtheta)_elastic in [1.40, 2.60] [Nm/deg].")
    lines.append("     Plastic yielding transition detected when:")
    lines.append("       (dT/dtheta)_meas <= gamma_yield * (dT/dtheta)_peak_elastic")
    lines.append("       with gamma_yield = 0.45 (45.0% of peak Hookean slope), confirmed by d2T/dtheta2 zero-crossing.")
    lines.append(" ")
    lines.append("  3. 16x16 MULTI-SPINDLE ELASTIC RELAXATION CROSS-TALK INTERACTION:")
    lines.append("     When spindle j tightens fastener j, adjacent joint compression relaxes bolt i by:")
    lines.append("       Delta_F_M,i = Sum_{j != i} ( C_relax[i,j] * Delta_F_M,j )")
    lines.append("     Active compensation offsets angle targets theta_cmd[i] to guarantee final clamp tension parity.")
    lines.append(" ")
    lines.append("  4. 8x8 DISCRETE STATE-SPACE OBSERVER & N=8 UNROLLED RECEDING-HORIZON MPC:")
    lines.append("     Discrete dynamic state equations: x[k+1] = A * x[k] + B * u[k], y[k] = C * x[k] + D * u[k]")
    lines.append("     Adjoint costate recursion: lambda[8] = P * x[8], lambda[k] = Q * x[k] + A^T * lambda[k+1]")
    lines.append("     Projected Gradient Descent (PGD) enforces hard motor current [A] and slew limits [Nm/s].")
    lines.append(" ====================================================================================================================")
    lines.append("*)")
    lines.append("")

    # VAR_INPUT
    lines.append("VAR_INPUT")
    lines.append("    (* System Controls & Process Parameters *)")
    lines.append("    bEnable : BOOL; (* Station Master Enable [-] *)")
    lines.append("    bResetAlarms : BOOL; (* Fault Reset Pushbutton [-] *)")
    lines.append("    bAutoMode : BOOL; (* Automatic Production Mode [-] *)")
    lines.append("    bManualStart : BOOL; (* Manual Single-Cycle Start [-] *)")
    lines.append("    bCycleAbort : BOOL; (* Abort Tightening Cycle [-] *)")
    lines.append("    udiRecipeID : UDINT; (* Fastener Recipe Identifier [-] *)")
    lines.append("    sVehicleVIN_Barcode : STRING[32]; (* Vehicle VIN Barcode String [-] *)")
    lines.append("    rCycleSampleTime_s : REAL; (* Deterministic Sample Time [s] *)")
    lines.append("")
    lines.append("    (* Tooling & Gantry Positioning Sensors *)")
    lines.append("    rGantryZ_Position_Act_mm : REAL; (* Gantry Z Absolute Position [mm] *)")
    lines.append("    rGantryZ_Velocity_Act_mms : REAL; (* Gantry Z Velocity [mm/s] *)")
    lines.append("    bSubframePresent_Station : BOOL; (* Subframe Presence Sensor [-] *)")
    lines.append("    bSubframeClamped_Sensor : BOOL; (* Fixture Toggle Clamp Latched [-] *)")
    lines.append("    bShotPinsEngaged_Sensor : BOOL; (* Locating Shot-Pins Engaged [-] *)")
    lines.append("    bPneumaticSupplyPressure_bar : REAL; (* Reaction Clamp Line Pressure [bar] *)")
    lines.append("    rHydraulicLiftPressure_bar : REAL; (* Subframe Hydraulic Lift Pressure [bar] *)")
    lines.append("")
    lines.append("    (* 16-Spindle Dynamic Sensor Feedback Arrays *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"    rSpindle{sp}_Torque_Act_Nm : REAL; (* Spindle {sp} Reaction Torque [Nm] *)")
        lines.append(f"    rSpindle{sp}_Angle_Act_deg : REAL; (* Spindle {sp} Fastening Angle [deg] *)")
        lines.append(f"    rSpindle{sp}_Velocity_Act_rpm : REAL; (* Spindle {sp} Rotational Velocity [rpm] *)")
        lines.append(f"    rSpindle{sp}_Preload_Act_kN : REAL; (* Spindle {sp} Joint Clamp Tension [kN] *)")
        lines.append(f"    rSpindle{sp}_DriverTemp_degC : REAL; (* Spindle {sp} Inverter Temp [deg C] *)")
        lines.append(f"    rSpindle{sp}_MotorCurrent_A : REAL; (* Spindle {sp} RMS Motor Current [A] *)")
        lines.append(f"    bSpindle{sp}_SocketHome_Sensor : BOOL; (* Spindle {sp} Socket Home Switch [-] *)")
        lines.append(f"    bSpindle{sp}_DriverFault_In : BOOL; (* Spindle {sp} Inverter Tripped Contact [-] *)")
    lines.append("")
    lines.append("    (* 2oo3 TMR Triple Sensor Redundancy Channels *)")
    lines.append("    rTMR_Torque_ChA_Nm, rTMR_Torque_ChB_Nm, rTMR_Torque_ChC_Nm : REAL; (* Spindle Master Torque Strain Triad [Nm] *)")
    lines.append("    rTMR_Angle_ChA_deg, rTMR_Angle_ChB_deg, rTMR_Angle_ChC_deg : REAL; (* Spindle Master Angle Resolver Triad [deg] *)")
    lines.append("    rTMR_Preload_ChA_kN, rTMR_Preload_ChB_kN, rTMR_Preload_ChC_kN : REAL; (* Direct Piezo Joint Tension Triad [kN] *)")
    lines.append("    rTMR_ReactionStrain_ChA_ue, rTMR_ReactionStrain_ChB_ue, rTMR_ReactionStrain_ChC_ue : REAL; (* Reaction Bar Strain Triad [um/m] *)")
    lines.append("    rTMR_GantryDist_ChA_mm, rTMR_GantryDist_ChB_mm, rTMR_GantryDist_ChC_mm : REAL; (* Gantry Laser Distance Triad [mm] *)")
    lines.append("")
    lines.append("    (* ISO 13849-1 Category 4 / PL e Dual-Channel Safety Inputs *)")
    lines.append("    bSafety_EStop_Ch1, bSafety_EStop_Ch2 : BOOL; (* Dual Emergency Stop Contacts [-] *)")
    lines.append("    bSafety_LightCurtain_Ch1, bSafety_LightCurtain_Ch2 : BOOL; (* Dual Light Curtain OSSD [-] *)")
    lines.append("    bSafety_ReactionBarClamp_Ch1, bSafety_ReactionBarClamp_Ch2 : BOOL; (* Dual Reaction Clamp Pressure Switches [-] *)")
    lines.append("    bSafety_FixturePins_Ch1, bSafety_FixturePins_Ch2 : BOOL; (* Dual Fixture Shot-Pin Switches [-] *)")
    lines.append("    bSafety_GantryEdge_Ch1, bSafety_GantryEdge_Ch2 : BOOL; (* Dual Gantry Anti-Pinch Pressure Edges [-] *)")
    lines.append("")
    lines.append("    (* Process Recipe Parameters *)")
    lines.append("    rRecipe_FastRundownSpeed_rpm : REAL; (* Rundown Speed [rpm] *)")
    lines.append("    rRecipe_SnugTorque_Nm : REAL; (* Snug Torque Threshold [Nm] *)")
    lines.append("    rRecipe_FinalTorque_Nom_Nm, rRecipe_FinalTorque_TolPos_Nm, rRecipe_FinalTorque_TolNeg_Nm : REAL; (* Final Torque Specs [Nm] *)")
    lines.append("    rRecipe_FinalAngle_Target_deg, rRecipe_FinalAngle_TolPos_deg, rRecipe_FinalAngle_TolNeg_deg : REAL; (* Final Angle Specs [deg] *)")
    lines.append("    rRecipe_Preload_Target_kN, rRecipe_Preload_TolPos_kN, rRecipe_Preload_TolNeg_kN : REAL; (* Preload Tension Specs [kN] *)")
    lines.append("    rRecipe_YieldGradientCutoff_Pct : REAL; (* Yield Gradient Cutoff [%] *)")
    lines.append("    rRecipe_FrictionMuTh_Min, rRecipe_FrictionMuTh_Max : REAL; (* Thread Friction Window [-] *)")
    lines.append("    rRecipe_FrictionMuB_Min, rRecipe_FrictionMuB_Max : REAL; (* Bearing Friction Window [-] *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR_OUTPUT
    lines.append("VAR_OUTPUT")
    lines.append("    (* Station Lifecycle Status *)")
    lines.append("    bStationReady, bStationBusy, bStationDone, bStationFaulted : BOOL; (* Station Lifecycle Flags [-] *)")
    lines.append("    bCyclePass_VDI2862CatA, bCycleReject_Lockout : BOOL; (* VDI/VDE 2862 Cat A Verdict Flags [-] *)")
    lines.append("    bMultiSpindleInSync, bAllSocketsHomed : BOOL; (* Synchronization & Tooling Status [-] *)")
    lines.append("    bSafetyInterlockTripped_PLe : BOOL; (* PL e Safety Interlock Tripped [-] *)")
    lines.append("")
    lines.append("    (* Tooling Actuator Commands *)")
    lines.append("    bCmd_GantryZ_FastApproach, bCmd_GantryZ_CreepEngage, bCmd_GantryZ_RetractHome : BOOL; (* Gantry Z Commands [-] *)")
    lines.append("    rCmd_GantryZ_VelocityRef_mms : REAL; (* Gantry Z Velocity Reference [mm/s] *)")
    lines.append("    bCmd_PneumaticReactionClamp, bCmd_HydraulicFixtureLift, bCmd_ShotPinsEngage : BOOL; (* Fixture Clamping Solenoids [-] *)")
    lines.append("")
    lines.append("    (* 16-Spindle Control References & Individual Joint Verdicts *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"    bCmd_Spindle{sp}_Run, bCmd_Spindle{sp}_ReverseAlign : BOOL; (* Spindle {sp} Run Enables [-] *)")
        lines.append(f"    rCmd_Spindle{sp}_TorqueRef_Nm, rCmd_Spindle{sp}_SpeedRef_rpm : REAL; (* Spindle {sp} References [Nm, rpm] *)")
        lines.append(f"    bSpindle{sp}_TighteningPass, bSpindle{sp}_TighteningReject : BOOL; (* Spindle {sp} Verdict Flags [-] *)")
        lines.append(f"    rSpindle{sp}_FinalTorque_Nm, rSpindle{sp}_FinalAngle_deg, rSpindle{sp}_FinalPreload_kN : REAL; (* Spindle {sp} Final Data [Nm, deg, kN] *)")
        lines.append(f"    rSpindle{sp}_CalcMuThread, rSpindle{sp}_CalcMuBearing : REAL; (* Spindle {sp} Friction Coefficients [-] *)")
    lines.append("")
    lines.append("    (* Industrial Telemetry & Real-Time SPC Capability Indices *)")
    lines.append("    dwStatusWord1, dwStatusWord2, dwStatusWord3, dwStatusWord4 : DWORD; (* Telemetry Status Registers [-] *)")
    lines.append("    dwAlarmWord1, dwAlarmWord2, dwAlarmWord3, dwAlarmWord4 : DWORD; (* Process Alarm Registers [-] *)")
    lines.append("    dwAlarmWord5, dwAlarmWord6, dwAlarmWord7, dwAlarmWord8 : DWORD; (* System & Safety Alarm Registers [-] *)")
    lines.append("    rCpk_Torque, rCpk_Angle, rCpk_Preload : REAL; (* Rolling Process Capability Indices Cpk [-] *)")
    lines.append("    udiTighteningCycleCounter : UDINT; (* Cumulative Completed Cycles [-] *)")
    lines.append("END_VAR")
    lines.append("")

    # Internal VAR
    lines.append("VAR")
    lines.append("    (* PackML Finite State Machine State & Timers *)")
    lines.append("    nPackML_State : INT := 0; (* PackML Active State Numeric ID [-] *)")
    lines.append("    nPackML_PrevState : INT := 0; (* Previous PackML State Tracking [-] *)")
    lines.append("    tStateDwellTimer, tStateTimeoutWatchdog : TIME := T#0s; (* Dwell & Watchdog Timers [ms] *)")
    lines.append("    bStateInitialized, bAllSpindlesSnugReached, bAllSpindlesYieldReached, bElasticRelaxationDwellDone : BOOL := FALSE; (* PackML Sync Flags [-] *)")
    lines.append("")
    lines.append("    (* Fastener Mechanics Constants & Geometry *)")
    lines.append("    rBoltNominalPitch_P_mm : REAL := 1.50; (* Thread Pitch P [mm] *)")
    lines.append("    rBoltPitchDiameter_d2_mm : REAL := 14.701; (* Pitch Diameter d2 [mm] *)")
    lines.append("    rBoltUnderheadDiameter_Db_mm : REAL := 21.80; (* Bearing Diameter Db [mm] *)")
    lines.append("    rThreadFlankHalfAngle_rad : REAL := 0.523599; (* Flank Angle alpha [rad] *)")
    lines.append("    rSecFlankAngle : REAL := 1.154700; (* 1/cos(30 deg) [-] *)")
    lines.append("    rKellermannPitchFactor : REAL := 0.159155; (* 1/(2*PI) [-] *)")
    lines.append("    rNominalElasticSlope_NmDeg : REAL := 2.10; (* Hookean Elastic Slope [Nm/deg] *)")
    lines.append("")
    lines.append("    (* 16-Spindle Dynamic Internal Processing Registers *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"    rSpindle{sp}_PrevTorque_Nm, rSpindle{sp}_PrevAngle_deg : REAL := 0.0; (* Spindle {sp} Previous Scan [Nm, deg] *)")
        lines.append(f"    rSpindle{sp}_DeltaTorque_Nm, rSpindle{sp}_DeltaAngle_deg : REAL := 0.0; (* Spindle {sp} Increments [Nm, deg] *)")
        lines.append(f"    rSpindle{sp}_Gradient_dTdTheta, rSpindle{sp}_PrevGradient_dTdTheta : REAL := 0.0; (* Spindle {sp} Running Gradient [Nm/deg] *)")
        lines.append(f"    rSpindle{sp}_SecondDeriv_d2T, rSpindle{sp}_PeakElasticGradient : REAL := 0.0; (* Spindle {sp} 2nd Deriv & Peak [Nm/deg2, Nm/deg] *)")
        lines.append(f"    rSpindle{sp}_AngleAtSnug_deg, rSpindle{sp}_RotatedAngleFromSnug : REAL := 0.0; (* Spindle {sp} Snug Angles [deg] *)")
        lines.append(f"    bSpindle{sp}_SnugLatched, bSpindle{sp}_YieldLatched, bSpindle{sp}_PlasticFlowConfirmed : BOOL := FALSE; (* Spindle {sp} Flags [-] *)")
        lines.append(f"    rSpindle{sp}_FrictionCoeff_Thread : REAL := 0.12; (* Spindle {sp} Thread Friction [-] *)")
        lines.append(f"    rSpindle{sp}_FrictionCoeff_Bearing : REAL := 0.11; (* Spindle {sp} Bearing Friction [-] *)")
        lines.append(f"    rSpindle{sp}_DynamicClampForce_kN, rSpindle{sp}_CrossTalkTorqueDrop_Nm : REAL := 0.0; (* Spindle {sp} Preload & Cross-talk [kN, Nm] *)")
    lines.append("")
    lines.append("    (* Discrete 8x8 State-Space Model States & Observer Registers *)")
    lines.append("    x_hat_0 : REAL := 0.0; (* Spindle Angular Velocity State [rad/s] *)")
    lines.append("    x_hat_1 : REAL := 0.0; (* Bolt Axial Elastic Elongation State [um] *)")
    lines.append("    x_hat_2 : REAL := 0.0; (* Fastening Reaction Torque State [Nm] *)")
    lines.append("    x_hat_3 : REAL := 0.0; (* Reaction Arm Structural Deflection State [mm] *)")
    lines.append("    x_hat_4 : REAL := 0.0; (* Axial Clamping Tension State [kN] *)")
    lines.append("    x_hat_5 : REAL := 0.12; (* Dynamic Thread Friction State [-] *)")
    lines.append("    x_hat_6 : REAL := 0.11; (* Dynamic Bearing Friction State [-] *)")
    lines.append("    x_hat_7 : REAL := 2.10; (* Running Torque-Rate Gradient State [Nm/deg] *)")
    lines.append("    u_ctrl_0, u_ctrl_1, u_ctrl_2, u_ctrl_3 : REAL := 0.0; (* Commanded Controls [Nm, rad/s2, Nm, kN] *)")
    lines.append("    rPred_y_0, rPred_y_1, rPred_y_2, rPred_y_3 : REAL := 0.0; (* Predicted Outputs [Nm, rad/s, kN, um/m] *)")
    lines.append("    rInnov_0, rInnov_1, rInnov_2, rInnov_3 : REAL := 0.0; (* Innovation Residuals [Nm, rad/s, kN, um/m] *)")
    lines.append("    x_hat_next_0, x_hat_next_1, x_hat_next_2, x_hat_next_3 : REAL := 0.0; (* Next State Candidates 0..3 [-] *)")
    lines.append("    x_hat_next_4, x_hat_next_5, x_hat_next_6, x_hat_next_7 : REAL := 0.0; (* Next State Candidates 4..7 [-] *)")
    lines.append("    rTotalChassisReactionTorque_Nm : REAL := 0.0; (* Aggregate Fastening Moment [Nm] *)")
    lines.append("")
    lines.append("    (* Discrete State-Space Matrices A_d (8x8), B_d (8x4), C_d (4x8), L_obs (8x4) *)")
    for r in range(8):
        row = []
        for c in range(8):
            val = "1.0" if r == c else "0.0"
            if r == 0 and c == 2: val = "-0.0042"
            elif r == 1 and c == 0: val = "0.0015"
            elif r == 2 and c == 1: val = "0.8500"
            elif r == 3 and c == 2: val = "0.0003"
            elif r == 4 and c == 1: val = "0.4500"
            elif r == 7 and c == 2: val = "0.0120"
            row.append(f"rA_mat_{r}_{c} : REAL := {val};")
        lines.append("    " + " ".join(row) + f" (* A[{r},:] [-] *)")
    lines.append("")
    for r in range(8):
        row = []
        for c in range(4):
            val = "0.0"
            if r == 0 and c == 0: val = "0.0150"
            elif r == 1 and c == 1: val = "0.0020"
            elif r == 2 and c == 0: val = "0.1200"
            elif r == 3 and c == 3: val = "-0.0050"
            elif r == 4 and c == 2: val = "0.0500"
            row.append(f"rB_mat_{r}_{c} : REAL := {val};")
        lines.append("    " + " ".join(row) + f" (* B[{r},:] [-] *)")
    lines.append("")
    for r in range(4):
        row = [f"rC_mat_{r}_{c} : REAL := {'1.0' if r == c else '0.0'};" for c in range(8)]
        lines.append("    " + " ".join(row) + f" (* C[{r},:] [-] *)")
    lines.append("")
    for r in range(8):
        row = [f"rL_obs_{r}_{c} : REAL := {'0.150' if r == c else '0.025'};" for c in range(4)]
        lines.append("    " + " ".join(row) + f" (* L[{r},:] [-] *)")
    lines.append("")
    lines.append("    (* Fastener Mechanics Dynamic Intermediate Calculation Registers *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"    rDenomKK_{sp}, rPitchTorque_{sp}, rFrictionTorque_{sp} : REAL := 0.0; (* Spindle {sp} Terms [mm, Nm, Nm] *)")
    lines.append("")
    lines.append("    (* 16x16 Multi-Spindle Cross-Talk Elastic Relaxation Matrix *)")
    for r in range(1, 17):
        row_vars = []
        for c in range(1, 17):
            sp_r = f"{r:02d}"
            sp_c = f"{c:02d}"
            dist = abs(r - c)
            if dist > 8: dist = 16 - dist
            val = "1.000" if r == c else f"{0.120 / (dist + 0.5):.4f}"
            row_vars.append(f"rC_relax_{sp_r}_{sp_c} : REAL := {val};")
        for chunk in [row_vars[k:k+4] for k in range(0, 16, 4)]:
            lines.append("    " + " ".join(chunk) + f" (* C_relax [{r:02d},:] [-] *)")
    lines.append("")
    lines.append("    (* Receding-Horizon MPC Weights & Unrolled Sequences (Horizon N=8) *)")
    lines.append("    rQ_weight_0 : REAL := 10.0; rQ_weight_1 : REAL := 50.0; rQ_weight_2 : REAL := 120.0; rQ_weight_3 : REAL := 25.0; (* Q[0..3] [-] *)")
    lines.append("    rQ_weight_4 : REAL := 180.0; rQ_weight_5 : REAL := 5.0; rQ_weight_6 : REAL := 5.0; rQ_weight_7 : REAL := 60.0; (* Q[4..7] [-] *)")
    lines.append("    rR_weight_0 : REAL := 0.080; rR_weight_1 : REAL := 0.020; rR_weight_2 : REAL := 0.050; rR_weight_3 : REAL := 0.010; (* R[0..3] [-] *)")
    lines.append("    rP_term_0 : REAL := 25.0; rP_term_1 : REAL := 100.0; rP_term_2 : REAL := 300.0; rP_term_3 : REAL := 60.0; (* P[0..3] [-] *)")
    lines.append("    rP_term_4 : REAL := 450.0; rP_term_5 : REAL := 10.0; rP_term_6 : REAL := 10.0; rP_term_7 : REAL := 150.0; (* P[4..7] [-] *)")
    lines.append("    rMPC_GradientStepSize : REAL := 0.0125; (* PGD Step Size [-] *)")
    lines.append("")
    for s in range(1, 9):
        x_vars = [f"rMPC_x_step{s}_st{st} : REAL := 0.0;" for st in range(8)]
        lines.append("    " + " ".join(x_vars) + f" (* MPC Pred Step {s} [-] *)")
    lines.append("")
    for s in range(1, 9):
        lam_vars = [f"rMPC_lambda_step{s}_st{st} : REAL := 0.0;" for st in range(8)]
        lines.append("    " + " ".join(lam_vars) + f" (* MPC Costate Step {s} [-] *)")
    lines.append("")
    for s in range(8):
        u_vars = [f"rMPC_u_step{s}_ctrl{ct} : REAL := 0.0;" for ct in range(4)]
        grad_vars = [f"rGrad_u_step{s}_ctrl{ct} : REAL := 0.0;" for ct in range(4)]
        cand_vars = [f"rCand_u_step{s}_ctrl{ct} : REAL := 0.0;" for ct in range(4)]
        lines.append("    " + " ".join(u_vars) + f" (* MPC u Step {s} [-] *)")
        lines.append("    " + " ".join(grad_vars) + f" (* MPC Grad Step {s} [-] *)")
        lines.append("    " + " ".join(cand_vars) + f" (* MPC Cand Step {s} [-] *)")
    lines.append("")
    lines.append("    (* 2oo3 TMR Triad Status & Dwell Timers *)")
    lines.append("    rTMR_Torque_Voted_Nm : REAL := 0.0; (* Voted Torque [Nm] *)")
    lines.append("    bTMR_Torque_Healthy_A, bTMR_Torque_Healthy_B, bTMR_Torque_Healthy_C : BOOL := TRUE; (* Torque Health [-] *)")
    lines.append("    tTMR_Torque_DiscrepTimer_AB, tTMR_Torque_DiscrepTimer_BC, tTMR_Torque_DiscrepTimer_CA : TIME := T#0s; (* Torque Timers [ms] *)")
    lines.append("    bTMR_Torque_DegradedDuplex, bTMR_Torque_DegradedSimplex, bTMR_Torque_CatastrophicTrip : BOOL := FALSE; (* Torque Degradation [-] *)")
    lines.append("")
    lines.append("    rTMR_Angle_Voted_deg : REAL := 0.0; (* Voted Angle [deg] *)")
    lines.append("    bTMR_Angle_Healthy_A, bTMR_Angle_Healthy_B, bTMR_Angle_Healthy_C : BOOL := TRUE; (* Angle Health [-] *)")
    lines.append("    tTMR_Angle_DiscrepTimer_AB, tTMR_Angle_DiscrepTimer_BC, tTMR_Angle_DiscrepTimer_CA : TIME := T#0s; (* Angle Timers [ms] *)")
    lines.append("    bTMR_Angle_DegradedDuplex, bTMR_Angle_DegradedSimplex, bTMR_Angle_CatastrophicTrip : BOOL := FALSE; (* Angle Degradation [-] *)")
    lines.append("")
    lines.append("    rTMR_Preload_Voted_kN : REAL := 0.0; (* Voted Preload [kN] *)")
    lines.append("    bTMR_Preload_Healthy_A, bTMR_Preload_Healthy_B, bTMR_Preload_Healthy_C : BOOL := TRUE; (* Preload Health [-] *)")
    lines.append("    tTMR_Preload_DiscrepTimer_AB, tTMR_Preload_DiscrepTimer_BC, tTMR_Preload_DiscrepTimer_CA : TIME := T#0s; (* Preload Timers [ms] *)")
    lines.append("    bTMR_Preload_DegradedDuplex, bTMR_Preload_DegradedSimplex, bTMR_Preload_CatastrophicTrip : BOOL := FALSE; (* Preload Degradation [-] *)")
    lines.append("")
    lines.append("    rTMR_ReactionStrain_Voted_ue : REAL := 0.0; (* Voted Strain [um/m] *)")
    lines.append("    bTMR_Strain_Healthy_A, bTMR_Strain_Healthy_B, bTMR_Strain_Healthy_C : BOOL := TRUE; (* Strain Health [-] *)")
    lines.append("    tTMR_Strain_DiscrepTimer_AB, tTMR_Strain_DiscrepTimer_BC, tTMR_Strain_DiscrepTimer_CA : TIME := T#0s; (* Strain Timers [ms] *)")
    lines.append("    bTMR_Strain_DegradedDuplex, bTMR_Strain_DegradedSimplex, bTMR_Strain_CatastrophicTrip : BOOL := FALSE; (* Strain Degradation [-] *)")
    lines.append("")
    lines.append("    rTMR_GantryDist_Voted_mm : REAL := 0.0; (* Voted Distance [mm] *)")
    lines.append("    bTMR_Gantry_Healthy_A, bTMR_Gantry_Healthy_B, bTMR_Gantry_Healthy_C : BOOL := TRUE; (* Gantry Laser Health [-] *)")
    lines.append("    tTMR_Gantry_DiscrepTimer_AB, tTMR_Gantry_DiscrepTimer_BC, tTMR_Gantry_DiscrepTimer_CA : TIME := T#0s; (* Gantry Timers [ms] *)")
    lines.append("    bTMR_Gantry_DegradedDuplex, bTMR_Gantry_DegradedSimplex, bTMR_Gantry_CatastrophicTrip : BOOL := FALSE; (* Gantry Degradation [-] *)")
    lines.append("")
    lines.append("    (* Dual-Channel Safety Fault Flags *)")
    lines.append("    bSafety_EStop_DiscrepancyFault, bSafety_LightCurtain_DiscrepFault, bSafety_ReactionClamp_DiscrepFault : BOOL := FALSE; (* Safety Faults [-] *)")
    lines.append("    bSafety_FixturePins_DiscrepFault, bSafety_GantryEdge_DiscrepFault : BOOL := FALSE; (* Safety Faults [-] *)")
    lines.append("")
    lines.append("    (* ANSI/ISA-18.2 Multi-Tiered Process & System Alarms *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"    bAlarm_Spindle{sp}_HH_Torque, bAlarm_Spindle{sp}_H_Torque, bAlarm_Spindle{sp}_L_Torque, bAlarm_Spindle{sp}_LL_Torque : BOOL := FALSE; (* Spindle {sp} Torque Alarms [-] *)")
        lines.append(f"    bAlarm_Spindle{sp}_HH_Angle, bAlarm_Spindle{sp}_LL_Angle, bAlarm_Spindle{sp}_HH_Preload, bAlarm_Spindle{sp}_LL_Preload : BOOL := FALSE; (* Spindle {sp} Angle/Preload [-] *)")
        lines.append(f"    bAlarm_Spindle{sp}_CrossThread, bAlarm_Spindle{sp}_StrippedThread, bAlarm_Spindle{sp}_YieldFailure : BOOL := FALSE; (* Spindle {sp} Fastener Defects [-] *)")
        lines.append(f"    bAlarm_Spindle{sp}_FrictionOutOfSpec, bAlarm_Spindle{sp}_DriverOvertemp : BOOL := FALSE; (* Spindle {sp} Friction & Drive Temp [-] *)")
    lines.append("    bAlarm_ReactionBarExcessDeflect, bAlarm_GantryPositionMisaligned, bAlarm_CycleTimeoutExceeded : BOOL := FALSE; (* System Faults [-] *)")
    lines.append("    bAlarm_HydraulicPressureLow, bAlarm_PneumaticPressureLow : BOOL := FALSE; (* Fluid Pressure Faults [-] *)")
    lines.append("")
    lines.append("    (* Rolling SPC Accumulators & Quality Capability Indices *)")
    lines.append("    rSPC_Torque_Sum, rSPC_Torque_SumSq, rSPC_Torque_Mean, rSPC_Torque_Variance, rSPC_Torque_StdDev : REAL := 0.0; (* Torque SPC [Nm, Nm2] *)")
    lines.append("    rCpk_Torque_Upper, rCpk_Torque_Lower : REAL := 0.0; (* Torque Cpk Components [-] *)")
    lines.append("    rSPC_Angle_Sum, rSPC_Angle_SumSq, rSPC_Angle_Mean, rSPC_Angle_Variance, rSPC_Angle_StdDev : REAL := 0.0; (* Angle SPC [deg, deg2] *)")
    lines.append("    rCpk_Angle_Upper, rCpk_Angle_Lower : REAL := 0.0; (* Angle Cpk Components [-] *)")
    lines.append("    rSPC_Preload_Sum, rSPC_Preload_SumSq, rSPC_Preload_Mean, rSPC_Preload_Variance, rSPC_Preload_StdDev : REAL := 0.0; (* Preload SPC [kN, kN2] *)")
    lines.append("    rCpk_Preload_Upper, rCpk_Preload_Lower : REAL := 0.0; (* Preload Cpk Components [-] *)")
    lines.append("    udiSPCSampleCount : UDINT := 0; (* Cumulative Subframe Sample Count [-] *)")
    lines.append("END_VAR")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    v = generate_vars()
    print(f"Generated VAR section: {len(v):,} characters, {len(v.splitlines()):,} lines")
