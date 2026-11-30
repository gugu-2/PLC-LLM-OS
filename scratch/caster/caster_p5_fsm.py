# scratch/caster/caster_p5_fsm.py
# -*- coding: utf-8 -*-
"""
Module 5: Phase 4 Deterministic PackML Finite State Machine (FSM)
17-State Deterministic Production Architecture with 12 Unrolled Continuous Casting Phases:
10: STOPPED
20: STARTING
30: IDLE
40: SUSPENDING
50: SUSPENDED
60: UNSUSPENDING
70: HOLDING
80: HELD
90: UNHOLDING
100: EXECUTE_PHASE_1_MOLD_ZERO_TARE
110: EXECUTE_PHASE_2_TUNDISH_PREHEAT_ALIGN
120: EXECUTE_PHASE_3_DUMMY_BAR_INSERTION_PACKING
130: EXECUTE_PHASE_4_LIQUID_STEEL_TUNDISH_OPEN_FILL
140: EXECUTE_PHASE_5_MENISCUS_RADIOACTIVITY_STABILIZATION
150: EXECUTE_PHASE_6_OSCILLATOR_NONSIN_RUNUP
160: EXECUTE_PHASE_7_CASTING_SPEED_RAMP
170: EXECUTE_PHASE_8_SECONDARY_COOLING_CLOSED_LOOP
180: EXECUTE_PHASE_9_FLYING_TUNDISH_CHANGE_SYNC
190: EXECUTE_PHASE_10_END_HEAT_TAILOUT_SOLIDIFICATION
200: EXECUTE_PHASE_11_DUMMY_BAR_DISCONNECT
210: EXECUTE_PHASE_12_EMERGENCY_BREAKOUT_FREEZE_DIVERT
220: COMPLETING
230: COMPLETE
240: ABORTING
250: ABORTED
260: CLEARING
270: STOPPING
"""

def generate_phase4_packml():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 4: DETERMINISTIC PACKML PRODUCTION FINITE STATE MACHINE (FSM)                     *)")
    lines.append("(* 17 PACKML STATES WITH 12 UNROLLED CONTINUOUS CASTING METALLURGY PHASES                  *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")
    lines.append("(* Update state machine dwell timer *)")
    lines.append("IF bClock_Pulse_1ms THEN")
    lines.append("    nFSM_DwellTimer_ms := nFSM_DwellTimer_ms + 1;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Master Safety Pre-emption: Any E-Stop or BOEW Trip forces immediate transition *)")
    lines.append("IF (NOT bMaster_EmergencyStop_ChA) OR (NOT bMaster_EmergencyStop_ChB) THEN")
    lines.append("    nFSM_State := 240; (* ABORTING: Emergency Shutdown Trip *)")
    lines.append("ELSIF bBOEW_Sticker_Warning_Latched AND (nFSM_State <> 240) AND (nFSM_State <> 250) THEN")
    lines.append("    nFSM_State := 210; (* EXECUTE_PHASE_12: EMERGENCY_BREAKOUT_FREEZE_DIVERT *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("CASE nFSM_State OF")
    lines.append("")

    # State 10: STOPPED
    lines.append("    10: (* State 10: STOPPED *)")
    lines.append("        nPackML_Current_State := 10;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rTundish_SlideGate_Cmd_Pct := 0.0;")
    lines.append("        rOsc_ServoValve_Left_Cmd_mA := 0.0;")
    lines.append("        rOsc_ServoValve_Right_Cmd_mA := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        bStrand_PinchRoll_Clamp_Cmd := FALSE;")
    lines.append("        bDummyBar_Disconnect_Cyl_Fire := FALSE;")
    lines.append("        bTorch_Carriage_Clamping_Cmd := FALSE;")
    lines.append("        bTorch_Cutting_Oxygen_Solenoid := FALSE;")
    lines.append("        bTundish_EmergencyGate_Drop := FALSE;")
    lines.append("        IF bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 10;")
    lines.append("            nFSM_State := 260; (* CLEARING *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 20: STARTING
    lines.append("    20: (* State 20: STARTING *)")
    lines.append("        nPackML_Current_State := 20;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        IF (nFSM_DwellTimer_ms > 2000) AND bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 20;")
    lines.append("            nFSM_State := 30; (* IDLE *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 30: IDLE
    lines.append("    30: (* State 30: IDLE *)")
    lines.append("        nPackML_Current_State := 30;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        IF bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 30;")
    lines.append("            nFSM_State := 100; (* EXECUTE Phase 1: MOLD_ZERO_TARE *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 40: SUSPENDING
    lines.append("    40: (* State 40: SUSPENDING *)")
    lines.append("        nPackML_Current_State := 40;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := rStrand_Withdrawal_Speed_Cmd * 0.95;")
    lines.append("        IF nFSM_DwellTimer_ms > 3000 THEN")
    lines.append("            nFSM_PreviousState := 40;")
    lines.append("            nFSM_State := 50; (* SUSPENDED *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 50: SUSPENDED
    lines.append("    50: (* State 50: SUSPENDED *)")
    lines.append("        nPackML_Current_State := 50;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.10;")
    lines.append("        IF bCaster_Enable_Permissive AND (NOT bBOEW_Sticker_Warning_Latched) THEN")
    lines.append("            nFSM_PreviousState := 50;")
    lines.append("            nFSM_State := 60; (* UNSUSPENDING *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 60: UNSUSPENDING
    lines.append("    60: (* State 60: UNSUSPENDING *)")
    lines.append("        nPackML_Current_State := 60;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := rStrand_Withdrawal_Speed_Cmd + 0.05;")
    lines.append("        IF nFSM_DwellTimer_ms > 4000 THEN")
    lines.append("            nFSM_PreviousState := 60;")
    lines.append("            nFSM_State := 160; (* Return to EXECUTE Phase 7 Speed Ramp *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 70: HOLDING
    lines.append("    70: (* State 70: HOLDING *)")
    lines.append("        nPackML_Current_State := 70;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.20;")
    lines.append("        IF nFSM_DwellTimer_ms > 2500 THEN")
    lines.append("            nFSM_PreviousState := 70;")
    lines.append("            nFSM_State := 80; (* HELD *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 80: HELD
    lines.append("    80: (* State 80: HELD *)")
    lines.append("        nPackML_Current_State := 80;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.15;")
    lines.append("        IF bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 80;")
    lines.append("            nFSM_State := 90; (* UNHOLDING *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 90: UNHOLDING
    lines.append("    90: (* State 90: UNHOLDING *)")
    lines.append("        nPackML_Current_State := 90;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := rStrand_Withdrawal_Speed_Cmd + 0.05;")
    lines.append("        IF nFSM_DwellTimer_ms > 3000 THEN")
    lines.append("            nFSM_PreviousState := 90;")
    lines.append("            nFSM_State := 170; (* Return to EXECUTE Phase 8 Closed Loop *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 100: EXECUTE Phase 1: Mold Zero-Tare & Stroke Calibration
    lines.append("    100: (* State 100: EXECUTE Phase 1: MOLD_ZERO_TARE & STROKE CALIBRATION *)")
    lines.append("        nPackML_Current_State := 100;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 60.0;")
    lines.append("        rOsc_Stroke_Cmd_mm := 4.0;")
    lines.append("        rOsc_Waveform_Factor_Alpha := 0.50;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        IF (nFSM_DwellTimer_ms > 5000) AND (rOsc_SynchronousTilt_Error_mm < 0.04) THEN")
    lines.append("            nFSM_PreviousState := 100;")
    lines.append("            nFSM_State := 110; (* Phase 2: Tundish Pre-Heat Alignment *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 110: EXECUTE Phase 2: Tundish Pre-Heat Alignment
    lines.append("    110: (* State 110: EXECUTE Phase 2: TUNDISH_PREHEAT_ALIGNMENT *)")
    lines.append("        nPackML_Current_State := 110;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        IF (rTundish_SteelTemp_degC > 1450.0 OR nFSM_DwellTimer_ms > 6000) AND bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 110;")
    lines.append("            nFSM_State := 120; (* Phase 3: Dummy Bar Insertion & Mold Packing *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 120: EXECUTE Phase 3: Dummy Bar Insertion & Mold Packing
    lines.append("    120: (* State 120: EXECUTE Phase 3: DUMMY_BAR_INSERTION_PACKING *)")
    lines.append("        nPackML_Current_State := 120;")
    lines.append("        bStrand_PinchRoll_Clamp_Cmd := TRUE;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        IF bDummyBar_Head_Detected AND bDummyBar_Claw_Latched THEN")
    lines.append("            nFSM_PreviousState := 120;")
    lines.append("            nFSM_State := 130; (* Phase 4: Liquid Steel Tundish Open & Mold Fill *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 130: EXECUTE Phase 4: Liquid Steel Tundish Open & Mold Fill
    lines.append("    130: (* State 130: EXECUTE Phase 4: LIQUID_STEEL_TUNDISH_OPEN_FILL *)")
    lines.append("        nPackML_Current_State := 130;")
    lines.append("        rTundish_Stopper_Cmd_mm := 18.0; (* Throttle stopper rod for initial fill *)")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 0.0;")
    lines.append("        IF (rVoted_Mold_Level_mm > -40.0) OR (nFSM_DwellTimer_ms > 12000) THEN")
    lines.append("            nFSM_PreviousState := 130;")
    lines.append("            nFSM_State := 140; (* Phase 5: Meniscus Level Radioactivity Stabilization *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 140: EXECUTE Phase 5: Meniscus Level Radioactivity Stabilization
    lines.append("    140: (* State 140: EXECUTE Phase 5: MENISCUS_RADIOACTIVITY_STABILIZATION *)")
    lines.append("        nPackML_Current_State := 140;")
    lines.append("        rTundish_Stopper_Cmd_mm := aU_Current[3]; (* Engage MPC stopper regulation *)")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        IF (ABS(rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm) < 3.0) AND (nFSM_DwellTimer_ms > 3000) THEN")
    lines.append("            nFSM_PreviousState := 140;")
    lines.append("            nFSM_State := 150; (* Phase 6: Oscillator Non-Sinusoidal Run Up *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 150: EXECUTE Phase 6: Oscillator Non-Sinusoidal Run Up
    lines.append("    150: (* State 150: EXECUTE Phase 6: OSCILLATOR_NONSIN_RUNUP *)")
    lines.append("        nPackML_Current_State := 150;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 120.0;")
    lines.append("        rOsc_Stroke_Cmd_mm := 6.0;")
    lines.append("        rOsc_Waveform_Factor_Alpha := 0.60;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.30; (* Initial creep extraction *)")
    lines.append("        IF (nFSM_DwellTimer_ms > 4000) AND (rOsc_SynchronousTilt_Error_mm < 0.05) THEN")
    lines.append("            nFSM_PreviousState := 150;")
    lines.append("            nFSM_State := 160; (* Phase 7: Casting Speed Ramp *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 160: EXECUTE Phase 7: Casting Speed Ramp (0.5 to 2.2 m/min)
    lines.append("    160: (* State 160: EXECUTE Phase 7: CASTING_SPEED_RAMP *)")
    lines.append("        nPackML_Current_State := 160;")
    lines.append("        IF rStrand_Withdrawal_Speed_Cmd < rStrand_TargetSpeed_mpm THEN")
    lines.append("            rStrand_Withdrawal_Speed_Cmd := rStrand_Withdrawal_Speed_Cmd + 0.005;")
    lines.append("        END_IF;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 100.0 + (rStrand_Withdrawal_Speed_Cmd * 95.0);")
    lines.append("        rOsc_Stroke_Cmd_mm := 6.0;")
    lines.append("        rOsc_Waveform_Factor_Alpha := 0.65;")
    lines.append("        IF (rStrand_Withdrawal_Speed_Cmd >= (rStrand_TargetSpeed_mpm - 0.05)) THEN")
    lines.append("            nFSM_PreviousState := 160;")
    lines.append("            nFSM_State := 170; (* Phase 8: Secondary Spray Cooling Closed Loop *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 170: EXECUTE Phase 8: Secondary Spray Cooling Closed-Loop Regulation
    lines.append("    170: (* State 170: EXECUTE Phase 8: SECONDARY_COOLING_CLOSED_LOOP *)")
    lines.append("        nPackML_Current_State := 170;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := rStrand_TargetSpeed_mpm;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 100.0 + (rStrand_TargetSpeed_mpm * 95.0);")
    lines.append("        rOsc_Stroke_Cmd_mm := 6.5;")
    lines.append("        rOsc_Waveform_Factor_Alpha := 0.65;")
    lines.append("        IF rTundish_Weight_SensorA_ton < 8.0 THEN")
    lines.append("            nFSM_PreviousState := 170;")
    lines.append("            nFSM_State := 180; (* Phase 9: Flying Tundish Change Synchronization *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 180: EXECUTE Phase 9: Flying Tundish Change Synchronization
    lines.append("    180: (* State 180: EXECUTE Phase 9: FLYING_TUNDISH_CHANGE_SYNC *)")
    lines.append("        nPackML_Current_State := 180;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.60; (* Slow down casting speed during tundish swap *)")
    lines.append("        rOsc_Frequency_Cmd_cpm := 140.0;")
    lines.append("        rOsc_Stroke_Cmd_mm := 5.0;")
    lines.append("        IF (rTundish_Weight_SensorA_ton > 25.0) AND (nFSM_DwellTimer_ms > 10000) THEN")
    lines.append("            nFSM_PreviousState := 180;")
    lines.append("            nFSM_State := 160; (* Ramp back up to full casting speed *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        ELSIF (rTundish_Weight_SensorA_ton < 3.0) AND (nFSM_DwellTimer_ms > 20000) THEN")
    lines.append("            nFSM_PreviousState := 180;")
    lines.append("            nFSM_State := 190; (* End of sequence: Tailout Solidification *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 190: EXECUTE Phase 10: End-of-Heat Tailout Solidification
    lines.append("    190: (* State 190: EXECUTE Phase 10: END_HEAT_TAILOUT_SOLIDIFICATION *)")
    lines.append("        nPackML_Current_State := 190;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.35;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 80.0;")
    lines.append("        rOsc_Stroke_Cmd_mm := 4.0;")
    lines.append("        IF nFSM_DwellTimer_ms > 45000 THEN")
    lines.append("            nFSM_PreviousState := 190;")
    lines.append("            nFSM_State := 200; (* Phase 11: Dummy Bar Disconnect & Strand Tail Clearing *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 200: EXECUTE Phase 11: Dummy Bar Disconnect
    lines.append("    200: (* State 200: EXECUTE Phase 11: DUMMY_BAR_DISCONNECT *)")
    lines.append("        nPackML_Current_State := 200;")
    lines.append("        bDummyBar_Disconnect_Cyl_Fire := TRUE;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.50;")
    lines.append("        IF nFSM_DwellTimer_ms > 6000 THEN")
    lines.append("            bDummyBar_Disconnect_Cyl_Fire := FALSE;")
    lines.append("            nFSM_PreviousState := 200;")
    lines.append("            nFSM_State := 220; (* COMPLETING *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 210: EXECUTE Phase 12: Emergency Breakout Freeze Divert
    lines.append("    210: (* State 210: EXECUTE Phase 12: EMERGENCY_BREAKOUT_FREEZE_DIVERT *)")
    lines.append("        nPackML_Current_State := 210;")
    lines.append("        bTundish_EmergencyGate_Drop := TRUE; (* Shut off steel feed immediately *)")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0; (* Freeze strand in mold *)")
    lines.append("        rOsc_Frequency_Cmd_cpm := 0.0;      (* Stop oscillator to freeze tear *)")
    lines.append("        rOsc_Stroke_Cmd_mm := 0.0;")
    lines.append("        bSIF_EmergencyDump_Latched := TRUE;")
    lines.append("        IF nFSM_DwellTimer_ms > 15000 THEN")
    lines.append("            nFSM_PreviousState := 210;")
    lines.append("            nFSM_State := 240; (* ABORTING *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 220: COMPLETING
    lines.append("    220: (* State 220: COMPLETING *)")
    lines.append("        nPackML_Current_State := 220;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.20;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 0.0;")
    lines.append("        IF nFSM_DwellTimer_ms > 5000 THEN")
    lines.append("            nFSM_PreviousState := 220;")
    lines.append("            nFSM_State := 230; (* COMPLETE *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 230: COMPLETE
    lines.append("    230: (* State 230: COMPLETE *)")
    lines.append("        nPackML_Current_State := 230;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        rOsc_Frequency_Cmd_cpm := 0.0;")
    lines.append("        IF bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 230;")
    lines.append("            nFSM_State := 260; (* CLEARING *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 240: ABORTING
    lines.append("    240: (* State 240: ABORTING *)")
    lines.append("        nPackML_Current_State := 240;")
    lines.append("        bTundish_EmergencyGate_Drop := TRUE;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        rOsc_ServoValve_Left_Cmd_mA := 0.0;")
    lines.append("        rOsc_ServoValve_Right_Cmd_mA := 0.0;")
    lines.append("        IF nFSM_DwellTimer_ms > 4000 THEN")
    lines.append("            nFSM_PreviousState := 240;")
    lines.append("            nFSM_State := 250; (* ABORTED *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 250: ABORTED
    lines.append("    250: (* State 250: ABORTED *)")
    lines.append("        nPackML_Current_State := 250;")
    lines.append("        bTundish_EmergencyGate_Drop := TRUE;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        IF bFault_Acknowledge AND bCaster_Enable_Permissive THEN")
    lines.append("            nFSM_PreviousState := 250;")
    lines.append("            nFSM_State := 260; (* CLEARING *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 260: CLEARING
    lines.append("    260: (* State 260: CLEARING *)")
    lines.append("        nPackML_Current_State := 260;")
    lines.append("        bBOEW_Sticker_Warning_Latched := FALSE;")
    lines.append("        bSIF_EmergencyDump_Latched := FALSE;")
    lines.append("        bTundish_EmergencyGate_Drop := FALSE;")
    lines.append("        IF nFSM_DwellTimer_ms > 3000 THEN")
    lines.append("            nFSM_PreviousState := 260;")
    lines.append("            nFSM_State := 270; (* STOPPING *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # State 270: STOPPING
    lines.append("    270: (* State 270: STOPPING *)")
    lines.append("        nPackML_Current_State := 270;")
    lines.append("        rTundish_Stopper_Cmd_mm := 0.0;")
    lines.append("        rStrand_Withdrawal_Speed_Cmd := 0.0;")
    lines.append("        IF nFSM_DwellTimer_ms > 2000 THEN")
    lines.append("            nFSM_PreviousState := 270;")
    lines.append("            nFSM_State := 10; (* Back to STOPPED *)")
    lines.append("            nFSM_DwellTimer_ms := 0;")
    lines.append("        END_IF;")
    lines.append("")

    # Default / ELSE
    lines.append("    ELSE")
    lines.append("        nFSM_State := 10; (* Safe Fallback to STOPPED *)")
    lines.append("        nPackML_Current_State := 10;")
    lines.append("END_CASE;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase4_packml()
    print(f"Phase 4 PackML length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
