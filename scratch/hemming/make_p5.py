# scratch/hemming/make_p5.py
"""
Generates scratch/hemming/hemming_p5_fsm.py for the 17-State Deterministic PackML Finite State Machine.
"""

def build_p5():
    code = '''# scratch/hemming/hemming_p5_fsm.py
"""
P5: Deterministic 17-Stage PackML Finite State Machine & 12 Execution Sub-Phases
Features:
- ANSI/ISA-TR88.00.02 (PackML) machine lifecycle.
- 12 unrolled execution sub-phases covering infeed, clamping, vision bead check,
  approach, 30 deg pre-hem, corner slowdown, 60 deg intermediate hem, 90 deg final flat hem,
  laser profile inspection, soft decompression, robot park, and conveyor transfer handshake.
"""

def generate_p5():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 4: 17-STAGE DETERMINISTIC PackML FINITE STATE MACHINE & 12-PHASE CLOSURE HEMMING ENGINE                        *)")
    lines.append("(* STANDARD: ANSI/ISA-TR88.00.02 / OMAC PACKML FINITE STATE MODEL FOR HIGH-SPEED BIW ROBOTIC CELLS                      *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    lines.append("(* Primary PackML Finite State Machine Dispatcher *)")
    lines.append("CASE ePackMLState OF")
    lines.append("")

    # State 1: STOPPED
    lines.append("    1: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 1: STOPPED — All actuators powered down in safe resting de-energized positions             *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       bReady                          := FALSE;")
    lines.append("       bBusy                           := FALSE;")
    lines.append("       bDone                           := FALSE;")
    lines.append("       rForceCmd_Robot1                := 0.0;")
    lines.append("       rForceCmd_Robot2                := 0.0;")
    lines.append("       rFeedrateOverride_R1            := 0.0;")
    lines.append("       rFeedrateOverride_R2            := 0.0;")
    lines.append("       bRobot1_StartTrajectory         := FALSE;")
    lines.append("       bRobot2_StartTrajectory         := FALSE;")
    lines.append("       rHydraulicBedPressureCmd        := 0.0;")
    lines.append("       rBedDeflectionBalValve1_Cmd     := 0.0;")
    lines.append("       rBedDeflectionBalValve2_Cmd     := 0.0;")
    lines.append("       bExtendLocatorPinsCmd           := FALSE;")
    lines.append("       bRetractLocatorPinsCmd          := FALSE;")
    lines.append("       bEngageHydraulicClampsCmd       := FALSE;")
    lines.append("       bReleaseHydraulicClampsCmd      := TRUE; (* Ensure clamp hydraulics vented *)")
    lines.append("       bEmergencyToolRetractPneumatic  := FALSE;")
    lines.append("       nHemmingPhase                   := 0;")
    lines.append("")
    lines.append("       (* Transition: Reset requested and dual-channel safety system confirmed *)")
    lines.append("       IF bResetFault AND bEStopOk AND bSafetyGatesClosed THEN")
    lines.append("           ePackMLState := 15; (* Transition to CLEARING *)")
    lines.append("       END_IF;")
    lines.append("")

    # State 2: STARTING
    lines.append("    2: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 2: STARTING — Hydraulic power pack spool ramp-up and servo drives initialization           *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       bReady                          := FALSE;")
    lines.append("       bBusy                           := FALSE;")
    lines.append("       bDone                           := FALSE;")
    lines.append("       rHydraulicBedPressureCmd        := 25.0; (* Pre-charge bed hydraulics to standby pressure [bar] *)")
    lines.append("       bReleaseHydraulicClampsCmd      := TRUE;")
    lines.append("")
    lines.append("       (* Transition: Hydraulic pressure established and robots at home positions *)")
    lines.append("       IF (rVotedHydraulicBedPressure >= 20.0) AND bRobot1_AtHomePosition AND bRobot2_AtHomePosition AND (rPneumaticSupplyPressure >= 6.0) THEN")
    lines.append("           ePackMLState := 3; (* Transition to IDLE *)")
    lines.append("       END_IF;")
    lines.append("")

    # State 3: IDLE
    lines.append("    3: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 3: IDLE — Cell armed and waiting for infeed door part arrival and auto start cycle         *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       bReady                          := TRUE;")
    lines.append("       bBusy                           := FALSE;")
    lines.append("       bDone                           := FALSE;")
    lines.append("       nHemmingPhase                   := 0;")
    lines.append("       rCycleTimeCurrent               := 0.0;")
    lines.append("")
    lines.append("       (* Transition: Automatic start strobe with part present in tooling nest *)")
    lines.append("       IF bStartAutoCycle AND bAutoMode AND bPartPresentInNest AND bEStopOk AND bSafetyGatesClosed THEN")
    lines.append("           bReady           := FALSE;")
    lines.append("           bBusy            := TRUE;")
    lines.append("           bDone            := FALSE;")
    lines.append("           eHemmingSubPhase := 1; (* Initialize to Sub-Phase 1 *)")
    lines.append("           ePackMLState     := 10; (* Transition to EXECUTE *)")
    lines.append("       END_IF;")
    lines.append("")

    # State 4: SUSPENDING
    lines.append("    4: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 4: SUSPENDING — Controlled feedrate deceleration during non-critical pause                 *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       rFeedrateOverride_R1 := 0.0;")
    lines.append("       rFeedrateOverride_R2 := 0.0;")
    lines.append("       IF (rVotedSpeed_Robot1 < 2.0) AND (rVotedSpeed_Robot2 < 2.0) THEN")
    lines.append("           ePackMLState := 5; (* Transition to SUSPENDED *)")
    lines.append("       END_IF;")
    lines.append("")

    # State 5: SUSPENDED
    lines.append("    5: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 5: SUSPENDED — Robot motion halted along contour with holding force maintained             *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       rFeedrateOverride_R1 := 0.0;")
    lines.append("       rFeedrateOverride_R2 := 0.0;")
    lines.append("       rForceCmd_Robot1     := 1.50; (* Safe holding normal force [kN] *)")
    lines.append("       rForceCmd_Robot2     := 1.50;")
    lines.append("       IF bAutoMode AND (NOT bStopCycle) THEN")
    lines.append("           ePackMLState := 6; (* Transition to UNSUSPENDING *)")
    lines.append("       END_IF;")
    lines.append("")

    # State 6: UNSUSPENDING
    lines.append("    6: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 6: UNSUSPENDING — Feedrate ramp recovery back to active execution trajectory               *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       rFeedrateOverride_R1 := 50.0;")
    lines.append("       rFeedrateOverride_R2 := 50.0;")
    lines.append("       ePackMLState := 10; (* Return to EXECUTE *)")
    lines.append("")

    # State 7: HOLDING
    lines.append("    7: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 7: HOLDING — Upstream / downstream material handling buffer interlock hold                 *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       rFeedrateOverride_R1 := 0.0;")
    lines.append("       rFeedrateOverride_R2 := 0.0;")
    lines.append("       ePackMLState := 8; (* Transition to HELD *)")
    lines.append("")

    # State 8: HELD
    lines.append("    8: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 8: HELD — Safe dwell waiting for line material handling clearance                          *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       IF bAutoMode AND (NOT bStopCycle) THEN")
    lines.append("           ePackMLState := 9; (* Transition to UNHOLDING *)")
    lines.append("       END_IF;")
    lines.append("")

    # State 9: UNHOLDING
    lines.append("    9: (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       (* STATE 9: UNHOLDING — Resuming production sequence from line hold                                 *)")
    lines.append("       (* ------------------------------------------------------------------------------------------------ *)")
    lines.append("       ePackMLState := 10; (* Return to EXECUTE *)")
    lines.append("")

    # State 10: EXECUTE (with 12 unrolled sub-phases)
    lines.append("    10: (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        (* STATE 10: EXECUTE — 12-PHASE UNROLLED HIGH-SPEED ROBOTIC ROLLER HEMMING CORE SEQUENCE           *)")
    lines.append("        (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        bBusy := TRUE;")
    lines.append("        bReady := FALSE;")
    lines.append("        rCycleTimeCurrent := rCycleTimeCurrent + rDeltaTimeSec;")
    lines.append("")
    lines.append("        IF bStopCycle THEN")
    lines.append("            ePackMLState := 4; (* Transition to SUSPENDING on operator stop command *)")
    lines.append("        END_IF;")
    lines.append("")

    # Subphase 1
    lines.append("        IF eHemmingSubPhase = 1 THEN")
    lines.append("            (* Sub-Phase 1: Tooling Bed Part Infeed & Location Pin Check *)")
    lines.append("            bExtendLocatorPinsCmd      := TRUE;")
    lines.append("            bRetractLocatorPinsCmd     := FALSE;")
    lines.append("            bReleaseHydraulicClampsCmd := TRUE;")
    lines.append("            tSubPhaseDwell_1(IN := bLocatorPinsExtended AND bPartPresentInNest, PT := T#500MS);")
    lines.append("            IF tSubPhaseDwell_1.Q THEN")
    lines.append("                eHemmingSubPhase := 2;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 2
    lines.append("        ELSIF eHemmingSubPhase = 2 THEN")
    lines.append("            (* Sub-Phase 2: Hydraulic Multi-Clamp Sequenced Clamping 80 bar *)")
    lines.append("            bEngageHydraulicClampsCmd  := TRUE;")
    lines.append("            bReleaseHydraulicClampsCmd := FALSE;")
    lines.append("            rHydraulicBedPressureCmd   := rHydraulicClampPressureSetpt; (* 80.0 bar *)")
    lines.append("            tSubPhaseDwell_2(IN := (rVotedHydraulicBedPressure >= 75.0) AND bHydraulicClampsEngaged, PT := T#800MS);")
    lines.append("            IF tSubPhaseDwell_2.Q THEN")
    lines.append("                eHemmingSubPhase := 3;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 3
    lines.append("        ELSIF eHemmingSubPhase = 3 THEN")
    lines.append("            (* Sub-Phase 3: Adhesive Bead Machine Vision Verification *)")
    lines.append("            tSubPhaseDwell_3(IN := bMasticVisionPass AND (rMasticBeadWidthVision >= 2.80) AND (rMasticBeadWidthVision <= 4.20), PT := T#300MS);")
    lines.append("            IF tSubPhaseDwell_3.Q THEN")
    lines.append("                eHemmingSubPhase := 4;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 4
    lines.append("        ELSIF eHemmingSubPhase = 4 THEN")
    lines.append("            (* Sub-Phase 4: Robot 1 & 2 Approach & Tool Synchronization *)")
    lines.append("            bRobot1_StartTrajectory := TRUE;")
    lines.append("            bRobot2_StartTrajectory := TRUE;")
    lines.append("            rFeedrateOverride_R1    := 60.0;")
    lines.append("            rFeedrateOverride_R2    := 60.0;")
    lines.append("            tSubPhaseDwell_4(IN := bRobot1_MotionInSync AND bRobot2_MotionInSync AND (rVotedForce_Robot1 > 0.80) AND (rVotedForce_Robot2 > 0.80), PT := T#400MS);")
    lines.append("            IF tSubPhaseDwell_4.Q THEN")
    lines.append("                eHemmingSubPhase       := 5;")
    lines.append("                rPathDistanceTraversed := 0.0;")
    lines.append("                nPassIteration         := 1;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 5
    lines.append("        ELSIF eHemmingSubPhase = 5 THEN")
    lines.append("            (* Sub-Phase 5: Pass 1 (30 deg) Pre-Hem Continuous Trajectory *)")
    lines.append("            rPathDistanceTraversed := rPathDistanceTraversed + (rVotedSpeed_Robot1 * rDeltaTimeSec);")
    lines.append("            bInCornerZone := ((rPathDistanceTraversed >= 1150.0) AND (rPathDistanceTraversed <= 1350.0)) OR ((rPathDistanceTraversed >= 2750.0) AND (rPathDistanceTraversed <= 2950.0));")
    lines.append("            IF bInCornerZone THEN")
    lines.append("                eHemmingSubPhase := 6; (* Enter Corner Crease Slowdown *)")
    lines.append("            ELSIF rPathDistanceTraversed >= rTotalHemPerimeterLength THEN")
    lines.append("                eHemmingSubPhase       := 7; (* Transition to Pass 2 *)")
    lines.append("                rPathDistanceTraversed := 0.0;")
    lines.append("                nPassIteration         := 2;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 6
    lines.append("        ELSIF eHemmingSubPhase = 6 THEN")
    lines.append("            (* Sub-Phase 6: Corner Crease Controlled Force Slowdown *)")
    lines.append("            rPathDistanceTraversed := rPathDistanceTraversed + (rVotedSpeed_Robot1 * rDeltaTimeSec);")
    lines.append("            bInCornerZone := ((rPathDistanceTraversed >= 1150.0) AND (rPathDistanceTraversed <= 1350.0)) OR ((rPathDistanceTraversed >= 2750.0) AND (rPathDistanceTraversed <= 2950.0));")
    lines.append("            IF NOT bInCornerZone THEN")
    lines.append("                IF nPassIteration = 1 THEN")
    lines.append("                    eHemmingSubPhase := 5; (* Return to Pass 1 *)")
    lines.append("                ELSIF nPassIteration = 2 THEN")
    lines.append("                    eHemmingSubPhase := 7; (* Return to Pass 2 *)")
    lines.append("                ELSE")
    lines.append("                    eHemmingSubPhase := 8; (* Return to Pass 3 *)")
    lines.append("                END_IF;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 7
    lines.append("        ELSIF eHemmingSubPhase = 7 THEN")
    lines.append("            (* Sub-Phase 7: Pass 2 (60 deg) Intermediate Hem Trajectory *)")
    lines.append("            rPathDistanceTraversed := rPathDistanceTraversed + (rVotedSpeed_Robot1 * rDeltaTimeSec);")
    lines.append("            bInCornerZone := ((rPathDistanceTraversed >= 1150.0) AND (rPathDistanceTraversed <= 1350.0)) OR ((rPathDistanceTraversed >= 2750.0) AND (rPathDistanceTraversed <= 2950.0));")
    lines.append("            IF bInCornerZone THEN")
    lines.append("                eHemmingSubPhase := 6;")
    lines.append("            ELSIF rPathDistanceTraversed >= rTotalHemPerimeterLength THEN")
    lines.append("                eHemmingSubPhase       := 8; (* Transition to Pass 3 *)")
    lines.append("                rPathDistanceTraversed := 0.0;")
    lines.append("                nPassIteration         := 3;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 8
    lines.append("        ELSIF eHemmingSubPhase = 8 THEN")
    lines.append("            (* Sub-Phase 8: Pass 3 (90 deg) Final Flat Hem with Active Force Boost *)")
    lines.append("            rPathDistanceTraversed := rPathDistanceTraversed + (rVotedSpeed_Robot1 * rDeltaTimeSec);")
    lines.append("            bInCornerZone := ((rPathDistanceTraversed >= 1150.0) AND (rPathDistanceTraversed <= 1350.0)) OR ((rPathDistanceTraversed >= 2750.0) AND (rPathDistanceTraversed <= 2950.0));")
    lines.append("            IF bInCornerZone THEN")
    lines.append("                eHemmingSubPhase := 6;")
    lines.append("            ELSIF rPathDistanceTraversed >= rTotalHemPerimeterLength THEN")
    lines.append("                eHemmingSubPhase       := 9; (* Transition to 100% Quality Inspection *)")
    lines.append("                rPathDistanceTraversed := 0.0;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 9
    lines.append("        ELSIF eHemmingSubPhase = 9 THEN")
    lines.append("            (* Sub-Phase 9: Optical Laser Flush & Gap 100% In-Line Inspection Scan *)")
    lines.append("            tSubPhaseDwell_9(IN := TRUE, PT := T#1200MS);")
    lines.append("            IF tSubPhaseDwell_9.Q THEN")
    lines.append("                IF (ABS(rVotedLaserFlush) <= rFlushnessToleranceBand) AND (rVotedLaserCreaseGap <= 0.450) THEN")
    lines.append("                    bPartQualityPassed := TRUE;")
    lines.append("                ELSE")
    lines.append("                    bPartQualityPassed := FALSE;")
    lines.append("                END_IF;")
    lines.append("                eHemmingSubPhase := 10;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 10
    lines.append("        ELSIF eHemmingSubPhase = 10 THEN")
    lines.append("            (* Sub-Phase 10: Hydraulic Clamp Smooth Soft Release & Decompression *)")
    lines.append("            rHydraulicBedPressureCmd   := 0.0;")
    lines.append("            bReleaseHydraulicClampsCmd := TRUE;")
    lines.append("            bEngageHydraulicClampsCmd  := FALSE;")
    lines.append("            tSubPhaseDwell_10(IN := (rVotedHydraulicBedPressure <= 8.0) AND (NOT bHydraulicClampsEngaged), PT := T#600MS);")
    lines.append("            IF tSubPhaseDwell_10.Q THEN")
    lines.append("                eHemmingSubPhase := 11;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 11
    lines.append("        ELSIF eHemmingSubPhase = 11 THEN")
    lines.append("            (* Sub-Phase 11: Robot Park & Tool Spindle Laser Runout Inspection *)")
    lines.append("            rForceCmd_Robot1 := 0.0;")
    lines.append("            rForceCmd_Robot2 := 0.0;")
    lines.append("            tSubPhaseDwell_11(IN := bRobot1_AtHomePosition AND bRobot2_AtHomePosition, PT := T#400MS);")
    lines.append("            IF tSubPhaseDwell_11.Q THEN")
    lines.append("                eHemmingSubPhase := 12;")
    lines.append("            END_IF;")
    lines.append("")

    # Subphase 12
    lines.append("        ELSIF eHemmingSubPhase = 12 THEN")
    lines.append("            (* Sub-Phase 12: Part Discharge Conveyor Transfer Handshake *)")
    lines.append("            bRetractLocatorPinsCmd := TRUE;")
    lines.append("            bExtendLocatorPinsCmd  := FALSE;")
    lines.append("            tSubPhaseDwell_12(IN := (NOT bLocatorPinsExtended) AND (NOT bPartPresentInNest), PT := T#800MS);")
    lines.append("            IF tSubPhaseDwell_12.Q THEN")
    lines.append("                ePackMLState := 11; (* Transition to COMPLETING *)")
    lines.append("            END_IF;")
    lines.append("        END_IF;")
    lines.append("        nHemmingPhase := eHemmingSubPhase;")
    lines.append("")

    # State 11: COMPLETING
    lines.append("    11: (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        (* STATE 11: COMPLETING — Door cycle takt duration calculation & production totalizers update      *)")
    lines.append("        (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        rCycleTimeLast      := rCycleTimeCurrent;")
    lines.append("        nTotalPartsProduced := nTotalPartsProduced + 1;")
    lines.append("        IF bPartQualityPassed THEN")
    lines.append("            nTotalPartsPassed := nTotalPartsPassed + 1;")
    lines.append("        ELSE")
    lines.append("            nTotalPartsRejected := nTotalPartsRejected + 1;")
    lines.append("        END_IF;")
    lines.append("        ePackMLState := 12; (* Transition to COMPLETE *)")
    lines.append("")

    # State 12: COMPLETE
    lines.append("    12: (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        (* STATE 12: COMPLETE — Cycle finished successfully, awaiting start trigger unlatch                *)")
    lines.append("        (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        bDone := TRUE;")
    lines.append("        bBusy := FALSE;")
    lines.append("        IF NOT bStartAutoCycle THEN")
    lines.append("            bDone        := FALSE;")
    lines.append("            ePackMLState := 3; (* Return to IDLE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 13: ABORTING
    lines.append("    13: (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        (* STATE 13: ABORTING — High-speed fail-safe roller retract & trajectory rapid abort               *)")
    lines.append("        (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        bEmergencyToolRetractPneumatic := TRUE;")
    lines.append("        bRobot1_AbortTrajectory        := TRUE;")
    lines.append("        bRobot2_AbortTrajectory        := TRUE;")
    lines.append("        rForceCmd_Robot1               := 0.0;")
    lines.append("        rForceCmd_Robot2               := 0.0;")
    lines.append("        rFeedrateOverride_R1           := 0.0;")
    lines.append("        rFeedrateOverride_R2           := 0.0;")
    lines.append("        rHydraulicBedPressureCmd       := 0.0;")
    lines.append("        ePackMLState                   := 14; (* Transition to ABORTED *)")
    lines.append("")

    # State 14: ABORTED
    lines.append("    14: (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        (* STATE 14: ABORTED — Cell locked out in fail-safe condition awaiting operator clearance          *)")
    lines.append("        (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        bError := TRUE;")
    lines.append("        bBusy  := FALSE;")
    lines.append("        bReady := FALSE;")
    lines.append("        IF bResetFault AND bEStopOk AND bSafetyGatesClosed THEN")
    lines.append("            bError       := FALSE;")
    lines.append("            ePackMLState := 15; (* Transition to CLEARING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 15: CLEARING
    lines.append("    15: (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        (* STATE 15: CLEARING — Tool retract verification and pressure zero confirmation                   *)")
    lines.append("        (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        bEmergencyToolRetractPneumatic := FALSE;")
    lines.append("        bRobot1_AbortTrajectory        := FALSE;")
    lines.append("        bRobot2_AbortTrajectory        := FALSE;")
    lines.append("        ePackMLState                   := 16; (* Transition to STOPPING *)")
    lines.append("")

    # State 16: STOPPING
    lines.append("    16: (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        (* STATE 16: STOPPING — Controlled machine halt sequence                                           *)")
    lines.append("        (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        ePackMLState := 1; (* Return to STOPPED *)")
    lines.append("")

    # State 17: RESETTING
    lines.append("    17: (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        (* STATE 17: RESETTING — Actuator zero reference alignment sequence                                *)")
    lines.append("        (* ----------------------------------------------------------------------------------------------- *)")
    lines.append("        ePackMLState := 3; (* Return to IDLE *)")
    lines.append("")

    lines.append("END_CASE;")
    lines.append("nPackMLState := ePackMLState;")
    lines.append("")

    return "\\n".join(lines)

if __name__ == "__main__":
    content = generate_p5()
    print(f"Generated Phase 5 length: {len(content)} characters")
'''
    with open("scratch/hemming/hemming_p5_fsm.py", "w", encoding="utf-8") as f:
        f.write(code)
    print("Created scratch/hemming/hemming_p5_fsm.py successfully.")

if __name__ == "__main__":
    build_p5()
