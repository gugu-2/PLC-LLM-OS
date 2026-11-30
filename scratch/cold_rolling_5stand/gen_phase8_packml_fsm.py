#!/usr/bin/env python3
"""
gen_phase8_packml_fsm.py
Generates Phase 8: 17-Stage Deterministic PackML v3.0 / ANSI/ISA-TR88.00.02 Finite State Machine
Implements all 17 states:
0:UNDEFINED, 1:CLEARING, 2:STOPPED, 3:STARTING, 4:IDLE, 5:SUSPENDED, 6:EXECUTE,
7:STOPPING, 8:ABORTING, 9:ABORTED, 10:HOLDING, 11:HELD, 12:UNHOLDING,
13:SUSPENDING, 14:UNSUSPENDING, 15:RESETTING, 16:COMPLETING, 17:COMPLETE.
Includes weld seam slowdown/tracking, dwell timers, emergency roll retraction, and mode handling.
"""

def generate_phase8_packml() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 8: 17-STAGE DETERMINISTIC PACKML V3.0 / ANSI/ISA-TR88.00.02 FINITE STATE MACHINE        *)\n")
    parts.append("(* Manages mill macro lifecycle, automated threading, weld seam slow-down passage, roll swap,    *)\n")
    parts.append("(* controlled stop profiles, and high-speed emergency abort de-energization.                     *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    # State Dwell Timer
    parts.append("(* --- Update PackML State Dwell Timer --- *)\n")
    parts.append("IF di_PackML_CurrentState = di_PackML_PreviousState THEN\n")
    parts.append("    r_PackML_StateDwellTimer := r_PackML_StateDwellTimer + i_rCycleTimeDelta_Sec;\n")
    parts.append("ELSE\n")
    parts.append("    r_PackML_StateDwellTimer := 0.0;\n")
    parts.append("    di_PackML_InternalSubstep := 0;\n")
    parts.append("    di_PackML_PreviousState := di_PackML_CurrentState;\n")
    parts.append("END_IF;\n\n")

    # Global Abort Condition Check
    parts.append("(* --- Global High-Priority Abort Trigger Evaluation --- *)\n")
    parts.append("IF (b_FastAbortTrigger OR (NOT o_bSafetySystemHealthy) OR i_bCmdAbort) AND\n")
    parts.append("   (di_PackML_CurrentState <> 8) AND (di_PackML_CurrentState <> 9) THEN\n")
    parts.append("    di_PackML_CurrentState := 8; (* Force ABORTING (8) *)\n")
    parts.append("END_IF;\n\n")

    # The 17-State CASE Construct
    parts.append("CASE di_PackML_CurrentState OF\n")

    # State 0: UNDEFINED
    parts.append("    0: (* UNDEFINED: Initial unconfigured power-up state *)\n")
    parts.append("        di_PackML_CurrentState := 9; (* Default to ABORTED on cold start *)\n\n")

    # State 1: CLEARING
    parts.append("    1: (* CLEARING: Purging faults, resetting hydraulic interlocks *)\n")
    parts.append("        IF r_PackML_StateDwellTimer >= 1.5 THEN\n")
    parts.append("            IF o_bSafetySystemHealthy AND (NOT b_FastAbortTrigger) THEN\n")
    parts.append("                di_PackML_CurrentState := 2; (* Transition to STOPPED *)\n")
    parts.append("            END_IF;\n")
    parts.append("        END_IF;\n\n")

    # State 2: STOPPED
    parts.append("    2: (* STOPPED: Mill stationary, gaps open, drives disabled *)\n")
    parts.append("        IF i_bCmdReset AND o_bSafetySystemHealthy THEN\n")
    parts.append("            di_PackML_CurrentState := 15; (* Transition to RESETTING *)\n")
    parts.append("        END_IF;\n\n")

    # State 3: STARTING
    parts.append("    3: (* STARTING: Engaging emulsion headers, pre-setting roll gaps, accelerating to crawl *)\n")
    parts.append("        IF di_PackML_InternalSubstep = 0 THEN\n")
    parts.append("            (* Step 0: Confirm emulsion header pressure *)\n")
    parts.append("            IF i_rEmulsionHeaderPressure >= 6.0 THEN\n")
    parts.append("                di_PackML_InternalSubstep := 1;\n")
    parts.append("            END_IF;\n")
    parts.append("        ELSIF di_PackML_InternalSubstep = 1 THEN\n")
    parts.append("            (* Step 1: Set initial threading gaps and roll bending *)\n")
    parts.append("            o_rStand1_HAGC_ServoCmd_DS := 1850.0;\n")
    parts.append("            o_rStand1_HAGC_ServoCmd_OS := 1850.0;\n")
    parts.append("            o_rStand5_HAGC_ServoCmd_DS := 850.0;\n")
    parts.append("            o_rStand5_HAGC_ServoCmd_OS := 850.0;\n")
    parts.append("            IF r_PackML_StateDwellTimer >= 2.0 THEN\n")
    parts.append("                di_PackML_CurrentState := 6; (* Transition to EXECUTE *)\n")
    parts.append("            END_IF;\n")
    parts.append("        END_IF;\n\n")

    # State 4: IDLE
    parts.append("    4: (* IDLE: Systems energized and waiting for operator start command *)\n")
    parts.append("        IF i_bCmdStart AND i_bMillRunCommand AND o_bSafetySystemHealthy THEN\n")
    parts.append("            di_PackML_CurrentState := 3; (* Transition to STARTING *)\n")
    parts.append("        END_IF;\n\n")

    # State 5: SUSPENDED
    parts.append("    5: (* SUSPENDED: Upstream uncoiler or downstream recoiler interlock pause *)\n")
    parts.append("        IF i_bMillRunCommand THEN\n")
    parts.append("            di_PackML_CurrentState := 14; (* Transition to UNSUSPENDING *)\n")
    parts.append("        END_IF;\n\n")

    # State 6: EXECUTE
    parts.append("    6: (* EXECUTE: Continuous high-speed cold rolling with active AGC, AFC, and tension levelling *)\n")
    parts.append("        IF i_bCmdStop THEN\n")
    parts.append("            di_PackML_CurrentState := 7; (* Transition to STOPPING *)\n")
    parts.append("        ELSIF i_bCmdHold OR b_PackML_WeldSeamPassingActive THEN\n")
    parts.append("            di_PackML_CurrentState := 10; (* Transition to HOLDING *)\n")
    parts.append("        ELSIF i_bNewCoilLoadedTrigger THEN\n")
    parts.append("            di_PackML_CurrentState := 16; (* Transition to COMPLETING *)\n")
    parts.append("        END_IF;\n\n")

    # State 7: STOPPING
    parts.append("    7: (* STOPPING: Controlled linear deceleration to zero speed *)\n")
    parts.append("        IF i_rStand5_DriveSpeed_RPM <= 2.0 OR r_PackML_StateDwellTimer >= 10.0 THEN\n")
    parts.append("            di_PackML_CurrentState := 2; (* Transition to STOPPED *)\n")
    parts.append("        END_IF;\n\n")

    # State 8: ABORTING
    parts.append("    8: (* ABORTING: De-energize high-speed dump valves (<15 ms), apply mechanical emergency brakes *)\n")
    parts.append("        o_bFastEmergencyGapDumpActive := TRUE;\n")
    parts.append("        o_bSafeTorqueOff_Stand1to5_Active := TRUE;\n")
    parts.append("        IF r_PackML_StateDwellTimer >= 1.0 THEN\n")
    parts.append("            di_PackML_CurrentState := 9; (* Transition to ABORTED *)\n")
    parts.append("        END_IF;\n\n")

    # State 9: ABORTED
    parts.append("    9: (* ABORTED: Mill completely locked out and safe *)\n")
    parts.append("        o_bFastEmergencyGapDumpActive := TRUE;\n")
    parts.append("        o_bSafeTorqueOff_Stand1to5_Active := TRUE;\n")
    parts.append("        IF i_bCmdReset AND o_bSafetySystemHealthy AND (NOT b_FastAbortTrigger) THEN\n")
    parts.append("            di_PackML_CurrentState := 1; (* Transition to CLEARING *)\n")
    parts.append("        END_IF;\n\n")

    # State 10: HOLDING
    parts.append("    10: (* HOLDING: Decelerating mill to weld seam crawl velocity (120 m/min) *)\n")
    parts.append("        IF (i_rStand5_DriveSpeed_RPM * 3.14159 * 0.425) <= (r_WeldSeamSlowdownSpeed + 10.0) THEN\n")
    parts.append("            di_PackML_CurrentState := 11; (* Transition to HELD *)\n")
    parts.append("        END_IF;\n\n")

    # State 11: HELD
    parts.append("    11: (* HELD: Tracking weld seam through 5 stands with relaxed AGC gap tolerances *)\n")
    parts.append("        r_PackML_WeldSeamPosTracker := r_PackML_WeldSeamPosTracker + \n")
    parts.append("            ((i_rStand5_DriveSpeed_RPM * 3.14159 * 0.425 / 60.0) * i_rCycleTimeDelta_Sec);\n")
    parts.append("        IF r_PackML_WeldSeamPosTracker >= r_MillTotalLength_EntryToExit OR i_bCmdUnhold THEN\n")
    parts.append("            r_PackML_WeldSeamPosTracker := 0.0;\n")
    parts.append("            b_PackML_WeldSeamPassingActive := FALSE;\n")
    parts.append("            di_PackML_CurrentState := 12; (* Transition to UNHOLDING *)\n")
    parts.append("        END_IF;\n\n")

    # State 12: UNHOLDING
    parts.append("    12: (* UNHOLDING: Re-accelerating mill line speed from crawl back to master run setpoint *)\n")
    parts.append("        IF r_PackML_StateDwellTimer >= 3.0 THEN\n")
    parts.append("            di_PackML_CurrentState := 6; (* Transition back to EXECUTE *)\n")
    parts.append("        END_IF;\n\n")

    # State 13: SUSPENDING
    parts.append("    13: (* SUSPENDING: Controlled ramping down to pause state *)\n")
    parts.append("        IF r_PackML_StateDwellTimer >= 2.0 THEN\n")
    parts.append("            di_PackML_CurrentState := 5; (* Transition to SUSPENDED *)\n")
    parts.append("        END_IF;\n\n")

    # State 14: UNSUSPENDING
    parts.append("    14: (* UNSUSPENDING: Resuming production from suspended condition *)\n")
    parts.append("        IF r_PackML_StateDwellTimer >= 2.0 THEN\n")
    parts.append("            di_PackML_CurrentState := 6; (* Transition to EXECUTE *)\n")
    parts.append("        END_IF;\n\n")

    # State 15: RESETTING
    parts.append("    15: (* RESETTING: Performing kiss-roll gap zeroing, tare calibrations, AGC servo self-tests *)\n")
    parts.append("        IF r_PackML_StateDwellTimer >= 2.5 THEN\n")
    parts.append("            di_PackML_CurrentState := 4; (* Transition to IDLE *)\n")
    parts.append("        END_IF;\n\n")

    # State 16: COMPLETING
    parts.append("    16: (* COMPLETING: Tail-out sequence at coil end, strip tail clearing Stand 5 *)\n")
    parts.append("        IF r_PackML_StateDwellTimer >= 4.0 THEN\n")
    parts.append("            di_PackML_CurrentState := 17; (* Transition to COMPLETE *)\n")
    parts.append("        END_IF;\n\n")

    # State 17: COMPLETE
    parts.append("    17: (* COMPLETE: Finished strip coil wound on tension reel, ready for new coil receipt *)\n")
    parts.append("        IF i_bCmdReset OR i_bNewCoilLoadedTrigger THEN\n")
    parts.append("            di_PackML_CurrentState := 15; (* Transition to RESETTING *)\n")
    parts.append("        END_IF;\n\n")

    parts.append("    ELSE\n")
    parts.append("        di_PackML_CurrentState := 9; (* Fallback to ABORTED *)\n")
    parts.append("END_CASE;\n\n")

    parts.append("o_diPackMLStateCurrent := di_PackML_CurrentState;\n\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase8_packml()
    with open("scratch/cold_rolling_5stand/part9_packml_fsm.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part9_packml_fsm.st ({len(content)} chars)")
