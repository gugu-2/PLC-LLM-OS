# scratch/caster/caster_p1b_init.py
# -*- coding: utf-8 -*-
"""
Module 1b: Cold Start First-Scan Initialization
Initializes discrete state-space matrices A, B, C, D, MPC weights Q, R, P,
TMR parameters, 32-thermocouple baselines, secondary cooling zones, and alarm trip points.
"""

def generate_cold_start_init():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* FIRST-SCAN COLD-START & PARAMETER RE-INITIALIZATION (IEC 61131-3 COMPLIANT)            *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("IF (NOT bCold_Start_Done) OR bCold_Start_Reset THEN")
    lines.append("    (* --- RESET INTERNAL FLAGS & DWELL TIMERS --- *)")
    lines.append("    nFSM_State := 10; (* State 10: DUMMY_BAR_INSERTION_SEALING *)")
    lines.append("    nFSM_PreviousState := 0;")
    lines.append("    nFSM_DwellTimer_ms := 0;")
    lines.append("    bFSM_TransitionPermitted := FALSE;")
    lines.append("    bBOEW_Sticker_Warning_Latched := FALSE;")
    lines.append("    nBOEW_Suspect_TC_Channel := 0;")
    lines.append("    rBOEW_PropagationVelocity_m_s := 0.0;")
    lines.append("    bSIF_EmergencyDump_Latched := FALSE;")
    lines.append("    bSIF_Stopper_FastClose_Latched := FALSE;")
    lines.append("    bSIF_Co60_Shutter_Closed := FALSE;")
    lines.append("    bSIF_Torch_Cut_Interlocked := TRUE;")
    lines.append("    bSIF_WaterBackup_Accum_Dumped := FALSE;")
    lines.append("    ")
    lines.append("    (* --- MPC LEARNING RATE & SLEW LIMITS --- *)")
    lines.append("    rMPC_AlphaLearningRate := 0.0085;")
    lines.append("    rMaxDeltaU_Stopper_mm := 1.50;")
    lines.append("    rMaxDeltaU_OscServo_mA := 8.50;")
    lines.append("    rMaxDeltaU_WaterSpray_lpm := 15.00;")
    lines.append("    rMaxDeltaU_Withdrawal_m_min := 0.08;")
    lines.append("    ")
    lines.append("    (* --- PHYSICAL ACTUATOR BOUNDARY CLAMPS --- *)")
    lines.append("    rStopper_Min_mm := 0.0;")
    lines.append("    rStopper_Max_mm := 85.0;")
    lines.append("    rOsc_Servo_Min_mA := -40.0;")
    lines.append("    rOsc_Servo_Max_mA := 40.0;")
    lines.append("    rWaterSpray_Min_lpm := 5.0;")
    lines.append("    rWaterSpray_Max_lpm := 350.0;")
    lines.append("    rWithdrawal_Speed_Min_m_min := 0.10;")
    lines.append("    rWithdrawal_Speed_Max_m_min := 3.00;")
    lines.append("    ")
    lines.append("    (* --- 2oo3 TMR TOLERANCES & FAULT TRIP TIMERS --- *)")
    lines.append("    rTol_Tundish_Weight_ton := 1.50;")
    lines.append("    rTol_Mold_Level_mm := 2.50;")
    lines.append("    rTol_Stopper_LVDT_mm := 0.80;")
    lines.append("    rTol_Osc_LVDT_mm := 0.25;")
    lines.append("    rTol_Mold_DeltaT_degC := 1.20;")
    lines.append("    rTol_Strand_Speed_m_min := 0.15;")
    lines.append("    nMax_Discrepancy_Time_ms := 500;")
    lines.append("    nTundish_Discrepancy_Timer := 0;")
    lines.append("    nMold_Level_Discrepancy_Timer := 0;")
    lines.append("    nStopper_Discrepancy_Timer := 0;")
    lines.append("    nOsc_LVDT_Left_Discrep_Timer := 0;")
    lines.append("    nOsc_LVDT_Right_Discrep_Timer := 0;")
    lines.append("    nMold_RTD_Discrepancy_Timer := 0;")
    lines.append("    nStrand_Speed_Discrepancy_Timer := 0;")
    lines.append("    ")
    lines.append("    (* --- METALLURGICAL CONSTANTS & OSCILLATOR DYNAMICS --- *)")
    lines.append("    rK_Solidification_Const := 28.5; (* Shell growth rate mm/min^0.5 *)")
    lines.append("    rMold_Effective_Length_m := 0.80;")
    lines.append("    rMachine_Metallurgical_Len_m := 18.50;")
    lines.append("    rBOEW_Threshold_TempDip_degC := 8.5;")
    lines.append("    rBOEW_Threshold_TempSurge_degC := 22.0;")
    lines.append("    rBOEW_Max_Propagation_Speed := 0.055; (* ~3.3 m/min max downward tear speed *)")
    lines.append("    rBOEW_Min_Propagation_Speed := 0.015; (* ~0.9 m/min min tear speed *)")
    lines.append("    rOsc_PhaseAngle_Rad := 0.0;")
    lines.append("    rOsc_AngularFreq_Rad_s := 15.7079; (* 150 cpm default omega *)")
    lines.append("    rOsc_LeftCylinder_Force_kN := 0.0;")
    lines.append("    rOsc_RightCylinder_Force_kN := 0.0;")
    lines.append("    rOsc_TotalHydraulicForce_kN := 0.0;")
    lines.append("    rOsc_MoldAcceleration_m_s2 := 0.0;")
    lines.append("    rOsc_InertialForce_kN := 0.0;")
    lines.append("    rOsc_LeftVelocity_mm_s := 0.0;")
    lines.append("    rOsc_RightVelocity_mm_s := 0.0;")
    lines.append("    rOsc_AvgVelocity_mm_s := 0.0;")
    lines.append("    rOsc_PreviousPosition_mm := 0.0;")
    lines.append("    rOsc_PreviousVelocity_mm_s := 0.0;")
    lines.append("    rOsc_NegativeStripDwellAccum := 0.0;")
    lines.append("    rOsc_CyclePeriod_ms := 400.0;")
    lines.append("    rOsc_Tilt_Proportional_Gain := 25.0;")
    lines.append("    rOsc_Tilt_Integral_Gain := 2.5;")
    lines.append("    rOsc_Tilt_Integral_Accum_mA := 0.0;")
    lines.append("    ")
    lines.append("    (* --- ANSI/ISA-18.2 ALARM TRIP POINTS & DEBOUNCE TIMERS --- *)")
    lines.append("    rAlarm_MoldLevel_HH_mm := 12.0;")
    lines.append("    rAlarm_MoldLevel_H_mm := 4.5;")
    lines.append("    rAlarm_MoldLevel_L_mm := -4.5;")
    lines.append("    rAlarm_MoldLevel_LL_mm := -12.0;")
    lines.append("    rAlarm_MoldLevel_Hyst_mm := 0.8;")
    lines.append("    nDebounce_MoldLevel_HH_ms := 0;")
    lines.append("    nDebounce_MoldLevel_LL_ms := 0;")
    lines.append("    rAlarm_OscTilt_HH_mm := 0.08; (* Severe tilt tripping safety interlock *)")
    lines.append("    rAlarm_OscTilt_H_mm := 0.04; (* Tilt warning limit (< 0.05 mm requirement) *)")
    lines.append("    rAlarm_OscTilt_Hyst_mm := 0.008;")
    lines.append("    nDebounce_OscTilt_ms := 0;")
    lines.append("    rAlarm_FrictionForce_HH_kN := 25.0; (* Severe friction binding limit *)")
    lines.append("    rAlarm_FrictionForce_H_kN := 18.0; (* Elevated friction warning *)")
    lines.append("    rAlarm_FrictionForce_Hyst_kN := 1.5;")
    lines.append("    nDebounce_FrictionForce_ms := 0;")
    lines.append("    rAlarm_MoldWaterFlow_LL_lpm := 1200.0; (* Emergency water low-low limit *)")
    lines.append("    rAlarm_MoldWaterFlow_L_lpm := 1500.0;")
    lines.append("    rAlarm_MoldWaterFlow_Hyst_lpm := 50.0;")
    lines.append("    nDebounce_MoldWaterFlow_LL_ms := 0;")
    lines.append("    ")
    lines.append("    (* --- DISCRETE STATE-SPACE MATRIX mA (8x8 SYSTEM DYNAMICS) --- *)")
    lines.append("    (* States x: [1] z_L, [2] z_R, [3] v_osc, [4] F_fric, [5] d_shell, [6] v_c, [7] q_mold, [8] h_meniscus *)")
    a_vals = [
        [0.9850, 0.0050, 0.0092, -0.0004, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0050, 0.9850, 0.0092, -0.0004, 0.0000, 0.0000, 0.0000, 0.0000],
        [-0.0820, -0.0820, 0.9250, -0.0085, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0120, 0.0120, 0.0450, 0.9650, -0.0150, 0.0080, 0.0025, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.9940, -0.0240, 0.0035, -0.0008],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9650, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0008, 0.0015, 0.0022, 0.0380, 0.9780, 0.0018],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0150, 0.0012, 0.9820]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = a_vals[i-1][j-1]
            lines.append(f"    mA_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- DISCRETE STATE-SPACE MATRIX mB (8x4 ACTUATOR GAINS) --- *)")
    lines.append("    (* Controls u: [1] u_servoL, [2] u_servoR, [3] u_stopper, [4] u_sprayZone *)")
    b_vals = [
        [0.0450, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0450, 0.0000, 0.0000],
        [0.2850, 0.2850, 0.0000, 0.0000],
        [-0.0150, -0.0150, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0042],
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0120],
        [0.0000, 0.0000, 0.0325, 0.0000]
    ]
    for i in range(1, 9):
        for j in range(1, 5):
            val = b_vals[i-1][j-1]
            lines.append(f"    mB_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- DISCRETE STATE-SPACE MATRIX mC (4x8 OBSERVATION MAP) --- *)")
    for i in range(1, 5):
        for j in range(1, 9):
            val = 1.0 if (i == 1 and j == 1) or (i == 2 and j == 2) or (i == 3 and j == 4) or (i == 4 and j == 8) else 0.0
            lines.append(f"    mC_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- DISCRETE STATE-SPACE MATRIX mD (4x4 DIRECT FEEDTHROUGH) --- *)")
    for i in range(1, 5):
        for j in range(1, 5):
            lines.append(f"    mD_Matrix[{i}, {j}] := 0.0000;")
    lines.append("")

    lines.append("    (* --- MPC COST MATRIX mQ (8x8 STATE ERROR PENALTIES) --- *)")
    q_diag = [150.0, 150.0, 45.0, 85.0, 65.0, 95.0, 25.0, 180.0]
    for i in range(1, 9):
        for j in range(1, 9):
            val = q_diag[i-1] if i == j else 0.0
            lines.append(f"    mQ_StateWeight[{i}, {j}] := {val:.2f};")
    lines.append("")

    lines.append("    (* --- MPC COST MATRIX mR (4x4 ACTUATOR DELTA PENALTIES) --- *)")
    r_diag = [12.0, 12.0, 20.0, 6.0]
    for i in range(1, 5):
        for j in range(1, 5):
            val = r_diag[i-1] if i == j else 0.0
            lines.append(f"    mR_ControlWeight[{i}, {j}] := {val:.2f};")
    lines.append("")

    lines.append("    (* --- MPC COST MATRIX mP (8x8 TERMINAL STATE PENALTIES) --- *)")
    p_diag = [350.0, 350.0, 95.0, 180.0, 140.0, 210.0, 50.0, 450.0]
    for i in range(1, 9):
        for j in range(1, 9):
            val = p_diag[i-1] if i == j else 0.0
            lines.append(f"    mP_TerminalWeight[{i}, {j}] := {val:.2f};")
    lines.append("")

    lines.append("    (* --- INITIALIZE CURRENT & REFERENCE TRAJECTORIES --- *)")
    for i in range(1, 9):
        lines.append(f"    aX_Current[{i}] := 0.0;")
        lines.append(f"    aX_Reference[{i}] := 0.0;")
    for j in range(1, 5):
        lines.append(f"    aU_Current[{j}] := 0.0;")
        lines.append(f"    aU_Previous[{j}] := 0.0;")
    lines.append("")

    lines.append("    (* --- INITIALIZE 32 COPPER THERMOCOUPLE BASELINE TEMPERATURES [deg C] --- *)")
    # Face 1: Loose Side (TC 1..8): Row 1 ~142 C, Row 2 ~124 C, Row 3 ~102 C, Row 4 ~82 C
    # Face 2: Fixed Side (TC 9..16): Row 1 ~144 C, Row 2 ~125 C, Row 3 ~103 C, Row 4 ~83 C
    # Face 3: Left Narrow (TC 17..24): Row 1 ~140 C, Row 2 ~122 C, Row 3 ~101 C, Row 4 ~81 C
    # Face 4: Right Narrow (TC 25..32): Row 1 ~141 C, Row 2 ~123 C, Row 3 ~102 C, Row 4 ~82 C
    base_temps = [
        142.0, 143.5, 124.0, 125.2, 102.0, 103.1, 82.0, 83.2,
        144.0, 145.2, 125.0, 126.1, 103.0, 104.2, 83.0, 84.1,
        140.0, 141.2, 122.0, 123.0, 101.0, 102.0, 81.0, 82.0,
        141.0, 142.5, 123.0, 124.2, 102.0, 103.0, 82.0, 83.0
    ]
    for tc in range(1, 33):
        val = base_temps[tc - 1]
        lines.append(f"    aMold_TC_Baseline_degC[{tc}] := {val:.1f};")
        lines.append(f"    aMold_TC_RateOfChange_degC_s[{tc}] := 0.0;")
        lines.append(f"    aMold_TC_DipDetected[{tc}] := FALSE;")
        lines.append(f"    aMold_TC_SurgeDetected[{tc}] := FALSE;")
        lines.append(f"    aMold_TC_DipTimestamp_ms[{tc}] := 0;")
    lines.append("")

    lines.append("    (* --- INITIALIZE SECONDARY COOLING 10 ZONES METALLURGICAL PARAMETERS --- *)")
    zone_lens = [0.65, 0.85, 1.20, 1.50, 1.80, 2.20, 2.50, 2.60, 2.60, 2.60]
    zone_ratios = [0.28, 0.24, 0.20, 0.16, 0.12, 0.10, 0.08, 0.06, 0.04, 0.02]
    for z in range(1, 11):
        lines.append(f"    aSecCool_Zone_Length_m[{z}] := {zone_lens[z-1]:.2f};")
        lines.append(f"    aSecCool_SpecificWater_l_kg[{z}] := {zone_ratios[z-1]:.2f};")
        lines.append(f"    aSecCool_TargetFlow_lpm[{z}] := 25.0;")
        lines.append(f"    aSecCool_FlowError_lpm[{z}] := 0.0;")
        lines.append(f"    aSecCool_PID_Integral[{z}] := 0.0;")
    lines.append("")

    lines.append("    (* --- RESET SPC STATISTICAL PROCESS CONTROL ACCUMULATORS --- *)")
    lines.append("    nSPC_SampleCount := 0;")
    lines.append("    rSPC_Mean_MoldLevel_mm := 0.0;")
    lines.append("    rSPC_M2_MoldLevel := 0.0;")
    lines.append("    rSPC_Variance_MoldLevel := 0.0;")
    lines.append("    rSPC_StdDev_MoldLevel := 0.0;")
    lines.append("    rSPC_Mean_NegStrip_ms := 0.0;")
    lines.append("    rSPC_M2_NegStrip := 0.0;")
    lines.append("    rSPC_Variance_NegStrip := 0.0;")
    lines.append("    rSPC_StdDev_NegStrip := 0.0;")
    lines.append("    rSPC_Mean_Tilt_mm := 0.0;")
    lines.append("    rSPC_M2_Tilt := 0.0;")
    lines.append("    rSPC_Variance_Tilt := 0.0;")
    lines.append("    rSPC_StdDev_Tilt := 0.0;")
    lines.append("    rCpk_MoldLevel_Stability := 2.00;")
    lines.append("    rCpk_Oscillator_NegativeStrip := 2.00;")
    lines.append("    rCpk_Oscillator_TiltSync := 2.00;")
    lines.append("    ")
    lines.append("    bCold_Start_Done := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_cold_start_init()
    print(f"Cold Start Init length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
