# scratch/ccm/ccm_p1b_init.py
# -*- coding: utf-8 -*-
"""
Module 1b: Cold Start First-Scan Initialization
Initializes discrete state-space matrices A, B, C, D, MPC weights Q, R, P,
TMR parameters, 64-thermocouple baselines, secondary cooling zones, and alarm trip points.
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
    lines.append("    ")
    lines.append("    (* --- MPC LEARNING RATE & SLEW LIMITS --- *)")
    lines.append("    rMPC_AlphaLearningRate := 0.0085;")
    lines.append("    rMaxDeltaU_SlideGate_Pct := 1.25;")
    lines.append("    rMaxDeltaU_OscServo_lpm := 8.50;")
    lines.append("    rMaxDeltaU_WaterSpray_lpm := 15.00;")
    lines.append("    rMaxDeltaU_Withdrawal_m_min := 0.08;")
    lines.append("    ")
    lines.append("    (* --- PHYSICAL ACTUATOR BOUNDARY CLAMPS --- *)")
    lines.append("    rSlideGate_Min_Pct := 0.0;")
    lines.append("    rSlideGate_Max_Pct := 100.0;")
    lines.append("    rOsc_Servo_Min_lpm := -250.0;")
    lines.append("    rOsc_Servo_Max_lpm := 250.0;")
    lines.append("    rWaterSpray_Min_lpm := 5.0;")
    lines.append("    rWaterSpray_Max_lpm := 350.0;")
    lines.append("    rWithdrawal_Speed_Min_m_min := 0.10;")
    lines.append("    rWithdrawal_Speed_Max_m_min := 3.00;")
    lines.append("    ")
    lines.append("    (* --- 2oo3 TMR TOLERANCES & FAULT TRIP TIMERS --- *)")
    lines.append("    rTol_Tundish_Weight_ton := 1.50;")
    lines.append("    rTol_Mold_Level_mm := 2.50;")
    lines.append("    rTol_Osc_LVDT_mm := 0.35;")
    lines.append("    rTol_Mold_DeltaT_degC := 1.20;")
    lines.append("    rTol_Strand_Speed_m_min := 0.15;")
    lines.append("    nMax_Discrepancy_Time_ms := 500;")
    lines.append("    nTundish_Discrepancy_Timer := 0;")
    lines.append("    nMold_Level_Discrepancy_Timer := 0;")
    lines.append("    nOsc_LVDT_Discrepancy_Timer := 0;")
    lines.append("    nMold_RTD_Discrepancy_Timer := 0;")
    lines.append("    nStrand_Speed_Discrepancy_Timer := 0;")
    lines.append("    ")
    lines.append("    (* --- METALLURGICAL CONSTANTS & OSCILLATOR PARAMETERS --- *)")
    lines.append("    rK_Solidification_Const := 28.5; (* Shell growth rate mm/min^0.5 *)")
    lines.append("    rMold_Effective_Length_m := 0.80;")
    lines.append("    rMachine_Metallurgical_Len_m := 18.50;")
    lines.append("    rBOEW_Threshold_TempDip_degC := 8.5;")
    lines.append("    rBOEW_Threshold_TempSurge_degC := 22.0;")
    lines.append("    rBOEW_Max_Propagation_Speed := 0.055; (* ~3.3 m/min max downward tear speed *)")
    lines.append("    rBOEW_Min_Propagation_Speed := 0.015; (* ~0.9 m/min min tear speed *)")
    lines.append("    ")
    lines.append("    (* --- ANSI/ISA-18.2 ALARM TRIP POINTS & DEBOUNCE TIMERS --- *)")
    lines.append("    rAlarm_MoldLevel_HH_mm := 12.0;")
    lines.append("    rAlarm_MoldLevel_H_mm := 4.5;")
    lines.append("    rAlarm_MoldLevel_L_mm := -4.5;")
    lines.append("    rAlarm_MoldLevel_LL_mm := -12.0;")
    lines.append("    rAlarm_MoldLevel_Hyst_mm := 0.8;")
    lines.append("    nDebounce_MoldLevel_HH_ms := 0;")
    lines.append("    nDebounce_MoldLevel_LL_ms := 0;")
    lines.append("    rAlarm_OscError_HH_mm := 1.25;")
    lines.append("    rAlarm_OscError_H_mm := 0.65;")
    lines.append("    rAlarm_OscError_Hyst_mm := 0.10;")
    lines.append("    nDebounce_OscError_ms := 0;")
    lines.append("    rAlarm_Tundish_LL_ton := 12.0;")
    lines.append("    rAlarm_Tundish_L_ton := 18.5;")
    lines.append("    rAlarm_Tundish_Hyst_ton := 1.2;")
    lines.append("    nDebounce_Tundish_LL_ms := 0;")
    lines.append("    rAlarm_SpeedSlip_HH_m_min := 0.30;")
    lines.append("    nDebounce_SpeedSlip_ms := 0;")
    lines.append("    ")
    lines.append("    (* --- DISCRETE STATE-SPACE MATRIX mA (8x8 SYSTEM DYNAMICS) --- *)")
    
    # 8x8 State-Space A-Matrix values representing continuous casting dynamics
    # x1: Meniscus Level Error [mm]
    # x2: Mold Level Velocity Error [mm/s]
    # x3: Oscillator Position Error [mm]
    # x4: Oscillator Hydraulic Velocity [mm/s]
    # x5: Strand Solidification Shell Thickness [mm]
    # x6: Strand Exit Surface Temperature [deg C]
    # x7: Mold Copper Mean Heat Flux [kW/m2]
    # x8: Strand Withdrawal Casting Speed Error [m/min]
    a_vals = [
        [0.9820, 0.0095, 0.0000, 0.0000, 0.0000, 0.0000, 0.0012, -0.0150],
        [-0.0450, 0.9320, 0.0000, 0.0000, 0.0000, 0.0000, 0.0025, -0.0820],
        [0.0000, 0.0000, 0.8950, 0.0088, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, -0.1250, 0.8420, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.9940, -0.0008, 0.0035, -0.0240],
        [0.0000, 0.0000, 0.0000, 0.0000, -0.0120, 0.9850, -0.0450, 0.1250],
        [0.0015, 0.0000, 0.0008, 0.0000, 0.0022, 0.0018, 0.9780, 0.0380],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9650]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = a_vals[i-1][j-1]
            lines.append(f"    mA_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- DISCRETE STATE-SPACE MATRIX mB (8x4 ACTUATOR GAINS) --- *)")
    # Controls u:
    # u1: Tundish Slide Gate Cylinder Delta [%]
    # u2: Oscillator Hydraulic Servo Valve Flow [l/min]
    # u3: Secondary Cooling Water Spray Bias [l/min]
    # u4: Strand Pinch Roll Vector Speed Command [m/min]
    b_vals = [
        [0.0285, 0.0000, 0.0000, -0.0180],
        [0.1450, 0.0000, 0.0000, -0.0950],
        [0.0000, 0.0125, 0.0000, 0.0000],
        [0.0000, 0.0880, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0042, -0.0320],
        [0.0000, 0.0000, -0.0850, 0.1650],
        [0.0000, 0.0000, 0.0120, 0.0480],
        [0.0000, 0.0000, 0.0000, 0.0450]
    ]
    for i in range(1, 9):
        for j in range(1, 4+1):
            val = b_vals[i-1][j-1]
            lines.append(f"    mB_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- DISCRETE STATE-SPACE MATRIX mC (4x8 OBSERVATION MAP) --- *)")
    for i in range(1, 5):
        for j in range(1, 9):
            val = 1.0 if (i == 1 and j == 1) or (i == 2 and j == 3) or (i == 3 and j == 6) or (i == 4 and j == 8) else 0.0
            lines.append(f"    mC_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- DISCRETE STATE-SPACE MATRIX mD (4x4 DIRECT FEEDTHROUGH) --- *)")
    for i in range(1, 5):
        for j in range(1, 5):
            lines.append(f"    mD_Matrix[{i}, {j}] := 0.0000;")
    lines.append("")

    lines.append("    (* --- MPC COST MATRIX mQ (8x8 STATE ERROR PENALTIES) --- *)")
    q_diag = [120.0, 35.0, 85.0, 20.0, 65.0, 45.0, 25.0, 95.0]
    for i in range(1, 9):
        for j in range(1, 9):
            val = q_diag[i-1] if i == j else 0.0
            lines.append(f"    mQ_StateWeight[{i}, {j}] := {val:.2f};")
    lines.append("")

    lines.append("    (* --- MPC COST MATRIX mR (4x4 ACTUATOR DELTA PENALTIES) --- *)")
    r_diag = [15.0, 8.5, 5.0, 25.0]
    for i in range(1, 5):
        for j in range(1, 5):
            val = r_diag[i-1] if i == j else 0.0
            lines.append(f"    mR_ActuatorWeight[{i}, {j}] := {val:.2f};")
    lines.append("")

    lines.append("    (* --- MPC COST MATRIX mP (8x8 TERMINAL STATE PENALTIES) --- *)")
    p_diag = [250.0, 75.0, 180.0, 45.0, 140.0, 95.0, 50.0, 210.0]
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
        lines.append(f"    aU_Reference[{j}] := 0.0;")
    lines.append("")

    lines.append("    (* --- INITIALIZE 64 THERMOCOUPLE BASELINE TEMPERATURES [deg C] --- *)")
    # Face 1: North (TC 1..16): Row 1 (1..4) ~142 C, Row 2 (5..8) ~124 C, Row 3 (9..12) ~102 C, Row 4 (13..16) ~82 C
    # Face 2: South (TC 17..32): Row 1 ~144 C, Row 2 ~125 C, Row 3 ~103 C, Row 4 ~83 C
    # Face 3: East (TC 33..48): Row 1 ~140 C, Row 2 ~122 C, Row 3 ~101 C, Row 4 ~81 C
    # Face 4: West (TC 49..64): Row 1 ~141 C, Row 2 ~123 C, Row 3 ~102 C, Row 4 ~82 C
    base_temps = [
        142.0, 143.5, 142.8, 141.5,  124.0, 125.2, 124.8, 123.5,  102.0, 103.1, 102.5, 101.2,  82.0, 83.2, 82.5, 81.0,
        144.0, 145.2, 144.6, 143.8,  125.0, 126.1, 125.5, 124.2,  103.0, 104.2, 103.6, 102.5,  83.0, 84.1, 83.5, 82.0,
        140.0, 141.2, 140.8, 139.5,  122.0, 123.0, 122.5, 121.2,  101.0, 102.0, 101.5, 100.2,  81.0, 82.0, 81.5, 80.2,
        141.0, 142.5, 141.8, 140.5,  123.0, 124.2, 123.8, 122.5,  102.0, 103.0, 102.6, 101.5,  82.0, 83.0, 82.4, 81.5
    ]
    for tc in range(1, 65):
        val = base_temps[tc - 1]
        lines.append(f"    aTC_Baseline_Temp_degC[{tc}] := {val:.1f};")
        lines.append(f"    aTC_Derivative_degC_s[{tc}] := 0.0;")
        lines.append(f"    aTC_InvertedWave_Detected[{tc}] := FALSE;")
        lines.append(f"    aTC_WaveStartTime_ms[{tc}] := 0;")
        for h in range(1, 11):
            lines.append(f"    aTC_History_degC[{tc}, {h}] := {val:.1f};")
    lines.append("")

    lines.append("    (* --- INITIALIZE SECONDARY COOLING 10 ZONES METALLURGICAL PARAMETERS --- *)")
    # Zone lengths [m] and initial specific water ratio [l/kg]
    zone_lens = [0.65, 0.85, 1.20, 1.50, 1.80, 2.20, 2.50, 2.60, 2.60, 2.60]
    zone_ratios = [0.28, 0.24, 0.20, 0.16, 0.12, 0.10, 0.08, 0.06, 0.04, 0.02]
    for z in range(1, 11):
        lines.append(f"    aSecCool_ZoneLength_m[{z}] := {zone_lens[z-1]:.2f};")
        lines.append(f"    aSecCool_SpecificWaterRatio[{z}] := {zone_ratios[z-1]:.2f};")
        lines.append(f"    aSecCool_WaterSetpoint_lpm[{z}] := 25.0;")
        lines.append(f"    aSecCool_AirSetpoint_bar[{z}] := 3.50;")
        lines.append(f"    aSecCool_NozzleClogged_Flag[{z}] := FALSE;")
    lines.append("")

    lines.append("    (* --- RESET SPC STATISTICAL PROCESS CONTROL ACCUMULATORS --- *)")
    lines.append("    nSPC_SampleCount := 0;")
    lines.append("    rSPC_Sum_MoldLevel_mm := 0.0;")
    lines.append("    rSPC_SumSq_MoldLevel_mm2 := 0.0;")
    lines.append("    rSPC_Mean_MoldLevel_mm := 0.0;")
    lines.append("    rSPC_Sigma_MoldLevel_mm := 0.0;")
    lines.append("    rSPC_Sum_NegStrip_ms := 0.0;")
    lines.append("    rSPC_SumSq_NegStrip_ms2 := 0.0;")
    lines.append("    rSPC_Mean_NegStrip_ms := 0.0;")
    lines.append("    rSPC_Sigma_NegStrip_ms := 0.0;")
    lines.append("    rCpk_MoldLevel_Stability := 2.00;")
    lines.append("    rCpk_Oscillator_NegativeStrip := 2.00;")
    lines.append("    ")
    lines.append("    bCold_Start_Done := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_cold_start_init()
    print(f"Cold Start Init length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
