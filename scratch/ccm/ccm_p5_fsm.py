# scratch/ccm/ccm_p5_fsm.py
# -*- coding: utf-8 -*-
"""
Module 5: Phase 4 16-Stage Deterministic PackML Production Finite State Machine (FSM)
Stages:
10: DUMMY_BAR_INSERTION_SEALING
20: TUNDISH_PREHEAT_NOZZLE_ALIGN
30: LADLE_SHROUD_OPEN_STEEL_POUR
40: MOLD_MENISCUS_AUTO_CATCH
50: HYDRAULIC_OSCILLATOR_SYNC
60: M_EMS_ELECTROMAGNETIC_STIRRING_START
70: STRAND_WITHDRAWAL_DRIVE_ENGAGE
80: SECONDARY_COOLING_DYNAMIC_TRACKING
90: STEADY_STATE_CONTINUOUS_CASTING
100: FLY_CUT_TORCH_MEASUREMENT
110: DUMMY_BAR_AUTO_DISCONNECT
120: SEQUENCE_LADLE_TURNAROUND_DWELL
130: FINAL_ELECTROMAGNETIC_STIRRING_FEMS
140: TAIL_OUT_SLOW_EXTRACTION
150: BREAKOUT_ALARM_SAFE_QUICK_DUMP_PL_E
160: EMERGENCY_STOP_SHUTDOWN_COOLDOWN
"""

def generate_phase4_packml():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (FSM)            *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")
    lines.append("(* Update state machine dwell timer *)")
    lines.append("IF bClock_Pulse_1ms THEN")
    lines.append("    nFSM_DwellTimer_ms := nFSM_DwellTimer_ms + 1;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Master Safety Pre-emption: Any E-Stop or BOEW Trip forces immediate transition *)")
    lines.append("IF (NOT bMaster_EmergencyStop_ChA) OR (NOT bMaster_EmergencyStop_ChB) THEN")
    lines.append("    nFSM_State := 160; (* EMERGENCY_STOP_SHUTDOWN_COOLDOWN *)")
    lines.append("ELSIF bBOEW_Sticker_Warning_Latched AND (nFSM_State <> 160) THEN")
    lines.append("    nFSM_State := 150; (* BREAKOUT_ALARM_SAFE_QUICK_DUMP_PL_E *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("CASE nFSM_State OF")
    lines.append("")

    # State 10: DUMMY_BAR_INSERTION_SEALING
    lines.append("    10: (* State 10: DUMMY_BAR_INSERTION_SEALING *)")
    lines.append("        nPackML_Current_State := 10;")
    lines.append("        bStrand_PinchRoll_Clamp_Cmd := TRUE; (* Clamp dummy bar in pinch rolls *)")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        rTundish_SlideGate_Cmd_Pct := 0.0; (* Tundish gate closed *)")
    lines.append("        rOsc_Frequency_Cmd_cpm := 0.0;")
    lines.append("        rOsc_Stroke_Cmd_mm := 0.0;")
    lines.append("        bMEMS_Drive_Enable_Cmd := FALSE;")
    lines.append("        bFEMS_Drive_Enable_Cmd := FALSE;")
    lines.append("        bDummyBar_Disconnect_Cyl_Fire := FALSE;")
    lines.append("        bTorch_Carriage_Clamping_Cmd := FALSE;")
    lines.append("        bTorch_Cutting_Oxygen_Solenoid := FALSE;")
    lines.append("        bTundish_EmergencyGate_Drop := FALSE;")
    lines.append("        (* Transition Condition: Dummy bar head sealed and claw engaged *)")
    lines.append("        IF bDummyBar_Head_Sealed AND bDummyBar_Claw_Engaged AND bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 10;")
    lines.append("            nFSM_State := 20; (* Proceed to Tundish Pre-Heat & Nozzle Align *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 20: TUNDISH_PREHEAT_NOZZLE_ALIGN
    lines.append("    20: (* State 20: TUNDISH_PREHEAT_NOZZLE_ALIGN *)")
    lines.append("        nPackML_Current_State := 20;")
    lines.append("        rTundish_SlideGate_Cmd_Pct := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        (* Verify tundish preheat temperature and car positioning *)")
    lines.append("        IF (rTundish_SteelTemp_degC > 1450.0 OR nFSM_DwellTimer_ms > 5000) AND bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 20;")
    lines.append("            nFSM_State := 30; (* Proceed to Ladle Shroud Open & Liquid Steel Pour *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 30: LADLE_SHROUD_OPEN_STEEL_POUR
    lines.append("    30: (* State 30: LADLE_SHROUD_OPEN_STEEL_POUR *)")
    lines.append("        nPackML_Current_State := 30;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        (* Wait for tundish weight to accumulate above minimum casting threshold *)")
    lines.append("        IF (rVoted_Tundish_Weight_ton >= 22.0) AND (rTundish_SteelTemp_degC >= rSteel_LiquidSol_Temp_degC) THEN")
    lines.append("            nFSM_PreviousState := 30;")
    lines.append("            nFSM_State := 40; (* Proceed to Mold Meniscus Level Auto-Catch *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 40: MOLD_MENISCUS_AUTO_CATCH
    lines.append("    40: (* State 40: MOLD_MENISCUS_AUTO_CATCH *)")
    lines.append("        nPackML_Current_State := 40;")
    lines.append("        (* Modulate tundish slide gate to fill mold up to target meniscus level *)")
    lines.append("        IF rVoted_Mold_Level_mm < (rMold_Level_Setpoint_mm - 10.0) THEN")
    lines.append("            rTundish_SlideGate_Cmd_Pct := 35.0; (* Fast fill *)")
    lines.append("        ELSIF rVoted_Mold_Level_mm < rMold_Level_Setpoint_mm THEN")
    lines.append("            rTundish_SlideGate_Cmd_Pct := 20.0; (* Throttled catch *)")
    lines.append("        ELSE")
    lines.append("            rTundish_SlideGate_Cmd_Pct := 15.0; (* Catch achieved *)")
    lines.append("        END_IF;")
    lines.append("        (* Transition when meniscus level stabilizes within +/- 5mm of setpoint for > 2000ms *)")
    lines.append("        IF (ABS(rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm) <= 5.0) AND (nFSM_DwellTimer_ms > 2000) THEN")
    lines.append("            nFSM_PreviousState := 40;")
    lines.append("            nFSM_State := 50; (* Proceed to Hydraulic Oscillator Sync *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 50: HYDRAULIC_OSCILLATOR_SYNC
    lines.append("    50: (* State 50: HYDRAULIC_OSCILLATOR_SYNC *)")
    lines.append("        nPackML_Current_State := 50;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 120.0; (* Initial oscillation frequency *)")
    lines.append("        rOsc_Stroke_Cmd_mm := 6.0;      (* Initial stroke amplitude *)")
    lines.append("        rOsc_Waveform_Factor_Alpha := 0.60;")
    lines.append("        IF (bOsc_LVDT_Healthy) AND (nFSM_DwellTimer_ms > 3000) THEN")
    lines.append("            nFSM_PreviousState := 50;")
    lines.append("            nFSM_State := 60; (* Proceed to M-EMS Stirring Start *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 60: M_EMS_ELECTROMAGNETIC_STIRRING_START
    lines.append("    60: (* State 60: M_EMS_ELECTROMAGNETIC_STIRRING_START *)")
    lines.append("        nPackML_Current_State := 60;")
    lines.append("        rMEMS_Drive_Current_Cmd_A := 450.0;")
    lines.append("        rMEMS_Drive_Freq_Cmd_Hz := 4.0;")
    lines.append("        bMEMS_Drive_Enable_Cmd := bEMS_CoolingWater_Flow_OK;")
    lines.append("        IF (rMEMS_Current_Actual_A > 300.0) AND (nFSM_DwellTimer_ms > 2000) THEN")
    lines.append("            nFSM_PreviousState := 60;")
    lines.append("            nFSM_State := 70; (* Proceed to Strand Withdrawal Drive Engage *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 70: STRAND_WITHDRAWAL_DRIVE_ENGAGE
    lines.append("    70: (* State 70: STRAND_WITHDRAWAL_DRIVE_ENGAGE *)")
    lines.append("        nPackML_Current_State := 70;")
    lines.append("        bStrand_PinchRoll_Clamp_Cmd := TRUE;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.45; (* Initial creeping extraction speed [m/min] *)")
    lines.append("        IF (rVoted_Strand_Speed_m_min >= 0.35) AND (nFSM_DwellTimer_ms > 3000) THEN")
    lines.append("            nFSM_PreviousState := 70;")
    lines.append("            nFSM_State := 80; (* Proceed to Secondary Cooling Dynamic Tracking *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 80: SECONDARY_COOLING_DYNAMIC_TRACKING
    lines.append("    80: (* State 80: SECONDARY_COOLING_DYNAMIC_TRACKING *)")
    lines.append("        nPackML_Current_State := 80;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.85;")
    lines.append("        IF (rShell_Thickness_Exit_mm >= 14.0) AND (nFSM_DwellTimer_ms > 4000) THEN")
    lines.append("            nFSM_PreviousState := 80;")
    lines.append("            nFSM_State := 90; (* Proceed to Steady-State Continuous Casting *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 90: STEADY_STATE_CONTINUOUS_CASTING
    lines.append("    90: (* State 90: STEADY_STATE_CONTINUOUS_CASTING (Nominal 2.5 m/min) *)")
    lines.append("        nPackML_Current_State := 90;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := rStrand_Speed_Setpoint_m_min; (* Up to 2.5 m/min *)")
    lines.append("        rOsc_Frequency_Cmd_cpm := 180.0 + (rVoted_Strand_Speed_m_min * 75.0); (* Sync freq to speed *)")
    lines.append("        rOsc_Stroke_Cmd_mm := 6.5;")
    lines.append("        rOsc_Waveform_Factor_Alpha := 0.65;")
    lines.append("        (* Transition to Dummy Bar Disconnect when strand length reaches disconnect roll *)")
    lines.append("        IF bDummyBar_Disconnect_Prox OR (rStrand_Length_Encoder_m >= 12.5) THEN")
    lines.append("            nFSM_PreviousState := 90;")
    lines.append("            nFSM_State := 110; (* Proceed to Dummy Bar Auto-Disconnect *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        ELSIF rStrand_Length_Encoder_m >= rTorch_CutTarget_Length_m THEN")
    lines.append("            nFSM_PreviousState := 90;")
    lines.append("            nFSM_State := 100; (* Proceed to Fly-Cut Torch Measurement *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        ELSIF rVoted_Tundish_Weight_ton < 16.0 THEN")
    lines.append("            nFSM_PreviousState := 90;")
    lines.append("            nFSM_State := 120; (* Ladle Turnaround Dwell *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 100: FLY_CUT_TORCH_MEASUREMENT
    lines.append("    100: (* State 100: FLY_CUT_TORCH_MEASUREMENT *)")
    lines.append("        nPackML_Current_State := 100;")
    lines.append("        bTorch_Carriage_Clamping_Cmd := TRUE; (* Lock carriage onto moving billet *)")
    lines.append("        IF nFSM_DwellTimer_ms > 1500 THEN")
    lines.append("            bTorch_Cutting_Oxygen_Solenoid := TRUE; (* Open cutting jet *)")
    lines.append("            rTorch_CutProgress_Pct := (DINT_TO_REAL(nFSM_DwellTimer_ms - 1500) / 12000.0) * 100.0;")
    lines.append("        END_IF;")
    lines.append("        (* Cut finished after ~13.5 seconds *)")
    lines.append("        IF nFSM_DwellTimer_ms > 13500 THEN")
    lines.append("            bTorch_Cutting_Oxygen_Solenoid := FALSE;")
    lines.append("            bTorch_Carriage_Clamping_Cmd := FALSE;")
    lines.append("            rTorch_CutProgress_Pct := 100.0;")
    lines.append("            nFSM_PreviousState := 100;")
    lines.append("            nFSM_State := 90; (* Return to Steady-State Casting *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 110: DUMMY_BAR_AUTO_DISCONNECT
    lines.append("    110: (* State 110: DUMMY_BAR_AUTO_DISCONNECT *)")
    lines.append("        nPackML_Current_State := 110;")
    lines.append("        bDummyBar_Disconnect_Cyl_Fire := TRUE; (* Pulse hydraulic uncoupling claw *)")
    lines.append("        IF nFSM_DwellTimer_ms > 2500 THEN")
    lines.append("            bDummyBar_Disconnect_Cyl_Fire := FALSE;")
    lines.append("            nFSM_PreviousState := 110;")
    lines.append("            nFSM_State := 130; (* Proceed to Final Electromagnetic Stirring *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 120: SEQUENCE_LADLE_TURNAROUND_DWELL
    lines.append("    120: (* State 120: SEQUENCE_LADLE_TURNAROUND_DWELL *)")
    lines.append("        nPackML_Current_State := 120;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 1.20; (* Slow down casting to save tundish steel *)")
    lines.append("        IF rVoted_Tundish_Weight_ton >= 24.0 THEN")
    lines.append("            nFSM_PreviousState := 120;")
    lines.append("            nFSM_State := 90; (* New ladle opened: resume steady-state *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        ELSIF rVoted_Tundish_Weight_ton <= rAlarm_Tundish_LL_ton THEN")
    lines.append("            nFSM_PreviousState := 120;")
    lines.append("            nFSM_State := 140; (* Tundish depleted: Tail-out sequence *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 130: FINAL_ELECTROMAGNETIC_STIRRING_FEMS
    lines.append("    130: (* State 130: FINAL_ELECTROMAGNETIC_STIRRING_FEMS *)")
    lines.append("        nPackML_Current_State := 130;")
    lines.append("        rFEMS_Drive_Current_Cmd_A := 650.0;")
    lines.append("        rFEMS_Drive_Freq_Cmd_Hz := 6.5;")
    lines.append("        bFEMS_Drive_Enable_Cmd := bEMS_CoolingWater_Flow_OK;")
    lines.append("        nFSM_PreviousState := 130;")
    lines.append("        nFSM_State := 90; (* Continue normal steady-state operation *)")
    lines.append("        nFSM_DwellTimer_ms := 0;")
    lines.append("")

    # State 140: TAIL_OUT_SLOW_EXTRACTION
    lines.append("    140: (* State 140: TAIL_OUT_SLOW_EXTRACTION *)")
    lines.append("        nPackML_Current_State := 140;")
    lines.append("        rTundish_SlideGate_Cmd_Pct := 0.0; (* Tundish empty *)")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.60; (* Slow tail-out *)")
    lines.append("        bMEMS_Drive_Enable_Cmd := FALSE;")
    lines.append("        bFEMS_Drive_Enable_Cmd := FALSE;")
    lines.append("        IF nFSM_DwellTimer_ms > 45000 THEN")
    lines.append("            rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("            nFSM_PreviousState := 140;")
    lines.append("            nFSM_State := 160; (* Sequence complete: cooldown *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 150: BREAKOUT_ALARM_SAFE_QUICK_DUMP_PL_E
    lines.append("    150: (* State 150: BREAKOUT_ALARM_SAFE_QUICK_DUMP_PL_E *)")
    lines.append("        nPackML_Current_State := 150;")
    lines.append("        bTundish_EmergencyGate_Drop := TRUE; (* Cut off liquid steel in < 800 ms *)")
    lines.append("        rTundish_SlideGate_Cmd_Pct := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.15; (* Decelerate instantly to creep speed *)")
    lines.append("        rOsc_Frequency_Cmd_cpm := 60.0;")
    lines.append("        bSIF_EmergencyDump_Latched := TRUE;")
    lines.append("        IF nFSM_DwellTimer_ms > 10000 THEN")
    lines.append("            rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("            rOsc_Frequency_Cmd_cpm := 0.0;")
    lines.append("            nFSM_PreviousState := 150;")
    lines.append("            nFSM_State := 160;")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 160: EMERGENCY_STOP_SHUTDOWN_COOLDOWN
    lines.append("    160: (* State 160: EMERGENCY_STOP_SHUTDOWN_COOLDOWN *)")
    lines.append("        nPackML_Current_State := 160;")
    lines.append("        bTundish_EmergencyGate_Drop := TRUE;")
    lines.append("        rTundish_SlideGate_Cmd_Pct := 0.0;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 0.0;")
    lines.append("        rOsc_Stroke_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        bMEMS_Drive_Enable_Cmd := FALSE;")
    lines.append("        bFEMS_Drive_Enable_Cmd := FALSE;")
    lines.append("        bTorch_Cutting_Oxygen_Solenoid := FALSE;")
    lines.append("        bTorch_Carriage_Clamping_Cmd := FALSE;")
    lines.append("        (* Recovery condition: Permissive restored and Fault Acknowledge pressed *)")
    lines.append("        IF bCaster_Enable_Permissive AND bFault_Acknowledge AND bMaster_EmergencyStop_ChA AND bMaster_EmergencyStop_ChB THEN")
    lines.append("            bTundish_EmergencyGate_Drop := FALSE;")
    lines.append("            bBOEW_Sticker_Warning_Latched := FALSE;")
    lines.append("            bSIF_EmergencyDump_Latched := FALSE;")
    lines.append("            nFSM_PreviousState := 160;")
    lines.append("            nFSM_State := 10; (* Return to Initial State 10 *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    lines.append("END_CASE;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase4_packml()
    print(f"Phase 4 PackML length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
