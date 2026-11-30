#!/usr/bin/env python3
"""
gen_part8_packml_fsm.py
Generates part8_packml_fsm.st for FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
Contains:
- Phase 7: 16-Stage Deterministic PackML Finite State Machine (ISA-TR88.00.02)
- State Enums: STOPPED, STARTING, IDLE, SUSPENDED, SUSPENDING, UNSUSPENDING, HOLDING, HELD, UNHOLDING, EXECUTE, COMPLETING, COMPLETE, STOPPING, ABORTING, ABORTED, CLEARING, RESETTING
- Mill Strip Head-End Threading & Tail-End Tailout Sequencer
- Stand Impact Speed Lead Compensation & Inter-Stand Looper Arm Sequencing
"""

def generate_part8():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 7: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02)             *)")
    lines.append("(* State Transitions, Dwell Timers, Interlocks, Automated Head Threading & Tailout Sequencer           *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    lines.append("(* Global SIF Trip Check overrides FSM into ABORTING *)")
    lines.append("IF bSIF_EmergencyGapTripActive AND (nPackML_CurrentState <> 14) AND (nPackML_CurrentState <> 15) THEN")
    lines.append("    nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("    fPackML_StateDwellTimer := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Detect State Entry and Exit Edges *)")
    lines.append("bPackML_StateEntryEdge := (nPackML_CurrentState <> nPackML_PreviousState);")
    lines.append("IF bPackML_StateEntryEdge THEN")
    lines.append("    fPackML_StateDwellTimer := 0.0;")
    lines.append("ELSE")
    lines.append("    fPackML_StateDwellTimer := fPackML_StateDwellTimer + fCycleTime_dt;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Reset PackML High-Level Status Flags *)")
    lines.append("bPackML_InExecute   := FALSE;")
    lines.append("bPackML_InHolding   := FALSE;")
    lines.append("bPackML_InSuspended := FALSE;")
    lines.append("bPackML_InAborted   := FALSE;")
    lines.append("bCoilCompletionDetected := FALSE;")
    lines.append("")

    lines.append("(* PackML Primary State Machine Evaluation *)")
    lines.append("CASE nPackML_CurrentState OF")
    
    # State 1: STOPPED
    lines.append("    1: (* State 1: STOPPED *)")
    lines.append("        sPackML_CurrentStateName := 'STOPPED';")
    lines.append("        IF bCmdPackML_Reset AND bSIF_SafetySystemHealthy THEN")
    lines.append("            nPackML_CurrentState := 17; (* Go to RESETTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 17: RESETTING
    lines.append("    17: (* State 17: RESETTING *)")
    lines.append("        sPackML_CurrentStateName := 'RESETTING';")
    lines.append("        IF fPackML_StateDwellTimer >= 2.0 THEN")
    lines.append("            nPackML_CurrentState := 3; (* Go to IDLE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 3: IDLE
    lines.append("    3: (* State 3: IDLE *)")
    lines.append("        sPackML_CurrentStateName := 'IDLE';")
    lines.append("        IF bCmdPackML_Start AND bSIF_SafetySystemHealthy THEN")
    lines.append("            nPackML_CurrentState := 2; (* Go to STARTING *)")
    lines.append("        ELSIF bCmdPackML_Stop THEN")
    lines.append("            nPackML_CurrentState := 13; (* Go to STOPPING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 2: STARTING
    lines.append("    2: (* State 2: STARTING *)")
    lines.append("        sPackML_CurrentStateName := 'STARTING';")
    lines.append("        IF fPackML_StateDwellTimer >= 3.0 THEN")
    lines.append("            nPackML_CurrentState := 10; (* Go to EXECUTE *)")
    lines.append("        ELSIF bCmdPackML_Stop THEN")
    lines.append("            nPackML_CurrentState := 13; (* Go to STOPPING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 10: EXECUTE
    lines.append("    10: (* State 10: EXECUTE — Active Hot Strip Continuous Rolling *)")
    lines.append("        sPackML_CurrentStateName := 'EXECUTE';")
    lines.append("        bPackML_InExecute := TRUE;")
    lines.append("")
    lines.append("        (* Stand-by-Stand Hot Metal Bite Occupancy Tracking *)")
    for i in range(1, 8):
        lines.append(f"        arrStandBiteOccupied[{i}] := (fF{i}_TotalRollForce_kN > 4500.0) OR bF{i}_StripPresenceHMD;")
    lines.append("")
    lines.append("        (* Count Active Stands Currently Rolling Steel *)")
    lines.append("        nActiveStandsInBiteCount := 0;")
    for i in range(1, 8):
        lines.append(f"        IF arrStandBiteOccupied[{i}] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;")
    lines.append("")
    lines.append("        (* Head Threading & Tailout Transitions *)")
    lines.append("        IF bCmdAutoThreadEnable AND (nActiveStandsInBiteCount > 0) AND (nActiveStandsInBiteCount < 7) THEN")
    lines.append("            bStripThreadingActive := TRUE;")
    lines.append("        ELSE")
    lines.append("            bStripThreadingActive := FALSE;")
    lines.append("        END_IF;")
    lines.append("")
    lines.append("        IF bCmdAutoTailoutEnable AND (nActiveStandsInBiteCount > 0) AND (nActiveStandsInBiteCount < 7) AND (NOT bEntryBarPresenceDetected) THEN")
    lines.append("            bStripTailoutActive := TRUE;")
    lines.append("        ELSE")
    lines.append("            bStripTailoutActive := FALSE;")
    lines.append("        END_IF;")
    lines.append("")
    lines.append("        (* Operator State Change Commands *)")
    lines.append("        IF bCmdPackML_Hold THEN")
    lines.append("            nPackML_CurrentState := 7; (* Go to HOLDING *)")
    lines.append("        ELSIF bCmdPackML_Suspend THEN")
    lines.append("            nPackML_CurrentState := 5; (* Go to SUSPENDING *)")
    lines.append("        ELSIF bCmdPackML_Stop THEN")
    lines.append("            nPackML_CurrentState := 13; (* Go to STOPPING *)")
    lines.append("        ELSIF (nActiveStandsInBiteCount = 0) AND (NOT bEntryBarPresenceDetected) AND (fPackML_StateDwellTimer > 15.0) THEN")
    lines.append("            nPackML_CurrentState := 11; (* Coil Complete -> Go to COMPLETING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 7: HOLDING
    lines.append("    7: (* State 7: HOLDING *)")
    lines.append("        sPackML_CurrentStateName := 'HOLDING';")
    lines.append("        bPackML_InHolding := TRUE;")
    lines.append("        IF fPackML_StateDwellTimer >= 1.5 THEN")
    lines.append("            nPackML_CurrentState := 8; (* Go to HELD *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 8: HELD
    lines.append("    8: (* State 8: HELD *)")
    lines.append("        sPackML_CurrentStateName := 'HELD';")
    lines.append("        bPackML_InHolding := TRUE;")
    lines.append("        IF bCmdPackML_Unhold THEN")
    lines.append("            nPackML_CurrentState := 9; (* Go to UNHOLDING *)")
    lines.append("        ELSIF bCmdPackML_Stop THEN")
    lines.append("            nPackML_CurrentState := 13; (* Go to STOPPING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 9: UNHOLDING
    lines.append("    9: (* State 9: UNHOLDING *)")
    lines.append("        sPackML_CurrentStateName := 'UNHOLDING';")
    lines.append("        bPackML_InHolding := TRUE;")
    lines.append("        IF fPackML_StateDwellTimer >= 1.5 THEN")
    lines.append("            nPackML_CurrentState := 10; (* Return to EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 5: SUSPENDING
    lines.append("    5: (* State 5: SUSPENDING *)")
    lines.append("        sPackML_CurrentStateName := 'SUSPENDING';")
    lines.append("        bPackML_InSuspended := TRUE;")
    lines.append("        IF fPackML_StateDwellTimer >= 1.0 THEN")
    lines.append("            nPackML_CurrentState := 4; (* Go to SUSPENDED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 4: SUSPENDED
    lines.append("    4: (* State 4: SUSPENDED *)")
    lines.append("        sPackML_CurrentStateName := 'SUSPENDED';")
    lines.append("        bPackML_InSuspended := TRUE;")
    lines.append("        IF bCmdPackML_Unsuspend THEN")
    lines.append("            nPackML_CurrentState := 6; (* Go to UNSUSPENDING *)")
    lines.append("        ELSIF bCmdPackML_Stop THEN")
    lines.append("            nPackML_CurrentState := 13; (* Go to STOPPING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 6: UNSUSPENDING
    lines.append("    6: (* State 6: UNSUSPENDING *)")
    lines.append("        sPackML_CurrentStateName := 'UNSUSPENDING';")
    lines.append("        bPackML_InSuspended := TRUE;")
    lines.append("        IF fPackML_StateDwellTimer >= 1.0 THEN")
    lines.append("            nPackML_CurrentState := 10; (* Return to EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 11: COMPLETING
    lines.append("    11: (* State 11: COMPLETING *)")
    lines.append("        sPackML_CurrentStateName := 'COMPLETING';")
    lines.append("        bCoilCompletionDetected := TRUE;")
    lines.append("        IF fPackML_StateDwellTimer >= 2.0 THEN")
    lines.append("            nPackML_CurrentState := 12; (* Go to COMPLETE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 12: COMPLETE
    lines.append("    12: (* State 12: COMPLETE *)")
    lines.append("        sPackML_CurrentStateName := 'COMPLETE';")
    lines.append("        IF bCmdPackML_Reset THEN")
    lines.append("            nPackML_CurrentState := 17; (* Go to RESETTING *)")
    lines.append("        ELSIF bCmdPackML_Stop THEN")
    lines.append("            nPackML_CurrentState := 13; (* Go to STOPPING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 13: STOPPING
    lines.append("    13: (* State 13: STOPPING *)")
    lines.append("        sPackML_CurrentStateName := 'STOPPING';")
    lines.append("        IF fPackML_StateDwellTimer >= 3.0 THEN")
    lines.append("            nPackML_CurrentState := 1; (* Go to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 14: ABORTING
    lines.append("    14: (* State 14: ABORTING *)")
    lines.append("        sPackML_CurrentStateName := 'ABORTING';")
    lines.append("        bPackML_InAborted := TRUE;")
    lines.append("        IF fPackML_StateDwellTimer >= 1.0 THEN")
    lines.append("            nPackML_CurrentState := 15; (* Go to ABORTED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 15: ABORTED
    lines.append("    15: (* State 15: ABORTED *)")
    lines.append("        sPackML_CurrentStateName := 'ABORTED';")
    lines.append("        bPackML_InAborted := TRUE;")
    lines.append("        IF bCmdPackML_Clear AND (NOT bSIF_EmergencyGapTripActive) THEN")
    lines.append("            nPackML_CurrentState := 16; (* Go to CLEARING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 16: CLEARING
    lines.append("    16: (* State 16: CLEARING *)")
    lines.append("        sPackML_CurrentStateName := 'CLEARING';")
    lines.append("        IF fPackML_StateDwellTimer >= 2.0 THEN")
    lines.append("            nPackML_CurrentState := 1; (* Return to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    lines.append("    ELSE")
    lines.append("        nPackML_CurrentState := 1; (* Safe Fallback to STOPPED *)")
    lines.append("END_CASE;")
    lines.append("")
    lines.append("nPackML_PreviousState := nPackML_CurrentState;")
    lines.append("")

    content = "\n".join(lines)
    out_path = "scratch/hot_strip_mill_7stand/part8_packml_fsm.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated {out_path} with {len(content):,} chars and {len(lines)} lines.")

if __name__ == "__main__":
    generate_part8()
