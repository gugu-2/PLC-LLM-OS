#!/usr/bin/env python3
"""
scratch/aseptic_bottling/aseptic_p5_fsm.py
Generates Phase 4 ST: 17-Stage Deterministic Production PackML Finite State Machine
Implements ISA-TR88.00.02 PackML State Model:
STOPPED (1), STARTING (2), IDLE (3), SUSPENDING (4), SUSPENDED (5),
UNSUSPENDING (6), HOLDING (7), HELD (8), UNHOLDING (9), COMPLETING (10),
COMPLETE (11), RESETTING (12), CLEARING (13), STOPPING (14), ABORTING (15),
ABORTED (16), and EXECUTE (17).
Inside EXECUTE: 12 Unrolled Aseptic Rotary Bottling Production Sub-Phases.
"""

def generate_phase5_fsm() -> str:
    lines = []

    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02)              *)")
    lines.append("(* DETERMINISTIC STATE TRANSITIONS, DWELL TIMERS, AND 12 UNROLLED ASEPTIC BOTTLING PRODUCTION PHASES  *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    lines.append("(* PackML Machine State Machine Evaluation *)")
    lines.append("nActivePackMLState := ePackMLState;")
    lines.append("nActiveBottlingSubPhase := ePackMLSubPhase;")
    lines.append("")
    lines.append("CASE ePackMLState OF")
    lines.append("")

    # State 1: STOPPED
    lines.append("    1: (* --- PACKML STATE 1: STOPPED --- *)")
    lines.append("        bMonoblockRunning := FALSE;")
    lines.append("        rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("        rActuator_ManifoldRegValve_Pct := 0.0;")
    lines.append("        bActuator_VacuumSniftMasterValve := FALSE;")
    lines.append("        FOR nIdx_Station := 0 TO 71 DO")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;")
    lines.append("            aNozzleServoTarget_mm[nIdx_Station] := 0.0;")
    lines.append("        END_FOR;")
    lines.append("        IF bResetSystem AND NOT bSystemFaultActive AND bEmergencyStopCircuit_OK THEN")
    lines.append("            ePackMLState := 12; (* Transition to RESETTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 2: STARTING
    lines.append("    2: (* --- PACKML STATE 2: STARTING --- *)")
    lines.append("        bMonoblockRunning := FALSE;")
    lines.append("        ton_PackML_StateDwell(IN := TRUE, PT := T#3000MS);")
    lines.append("        (* Validate Isolator Overpressure & Sterile Air Velocity before permitting IDLE *)")
    lines.append("        IF (rTMR_IsolatorPress_Pa >= 30.0) AND (rTMR_HEPA_Velocity_m_s >= 0.36) AND ton_PackML_StateDwell.Q THEN")
    lines.append("            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);")
    lines.append("            ePackMLState := 3; (* Transition to IDLE *)")
    lines.append("        ELSIF bSystemFaultActive OR NOT bEmergencyStopCircuit_OK THEN")
    lines.append("            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);")
    lines.append("            ePackMLState := 15; (* Transition to ABORTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 3: IDLE
    lines.append("    3: (* --- PACKML STATE 3: IDLE --- *)")
    lines.append("        bMonoblockRunning := FALSE;")
    lines.append("        rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("        IF bProductionRunRequest AND bMasterEnable AND bAsepticConditionMaintained THEN")
    lines.append("            ePackMLSubPhase := 1; (* Start at Bottling Sub-Phase 1 *)")
    lines.append("            ePackMLState := 17;   (* Transition to EXECUTE *)")
    lines.append("        ELSIF NOT bMasterEnable THEN")
    lines.append("            ePackMLState := 14;   (* Transition to STOPPING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 4: SUSPENDING
    lines.append("    4: (* --- PACKML STATE 4: SUSPENDING --- *)")
    lines.append("        (* Downstream outfeed blockage ramp down *)")
    lines.append("        IF rActuator_CarouselMotorCmd_rpm > 5.0 THEN")
    lines.append("            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm - (15.0 * fCycleTime_s);")
    lines.append("        ELSE")
    lines.append("            rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("            ePackMLState := 5; (* Transition to SUSPENDED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 5: SUSPENDED
    lines.append("    5: (* --- PACKML STATE 5: SUSPENDED --- *)")
    lines.append("        rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("        IF bOutfeedConveyorClear THEN")
    lines.append("            ePackMLState := 6; (* Transition to UNSUSPENDING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 6: UNSUSPENDING
    lines.append("    6: (* --- PACKML STATE 6: UNSUSPENDING --- *)")
    lines.append("        IF rActuator_CarouselMotorCmd_rpm < (rTargetProductionSpeed_BPH / 60.0 / 72.0 * 60.0) THEN")
    lines.append("            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm + (10.0 * fCycleTime_s);")
    lines.append("        ELSE")
    lines.append("            ePackMLState := 17; (* Transition back to EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 7: HOLDING
    lines.append("    7: (* --- PACKML STATE 7: HOLDING --- *)")
    lines.append("        (* Upstream starvation or minor process anomaly *)")
    lines.append("        IF rActuator_CarouselMotorCmd_rpm > 2.0 THEN")
    lines.append("            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm - (20.0 * fCycleTime_s);")
    lines.append("        ELSE")
    lines.append("            rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("            ePackMLState := 8; (* Transition to HELD *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 8: HELD
    lines.append("    8: (* --- PACKML STATE 8: HELD --- *)")
    lines.append("        rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("        IF bInfeedBottlePresent AND bInfeedDeionizerAirPressure_OK THEN")
    lines.append("            ePackMLState := 9; (* Transition to UNHOLDING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 9: UNHOLDING
    lines.append("    9: (* --- PACKML STATE 9: UNHOLDING --- *)")
    lines.append("        IF rActuator_CarouselMotorCmd_rpm < (rTargetProductionSpeed_BPH / 60.0 / 72.0 * 60.0) THEN")
    lines.append("            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm + (12.0 * fCycleTime_s);")
    lines.append("        ELSE")
    lines.append("            ePackMLState := 17; (* Resume EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 10: COMPLETING
    lines.append("    10: (* --- PACKML STATE 10: COMPLETING --- *)")
    lines.append("        ton_PackML_StateDwell(IN := TRUE, PT := T#2000MS);")
    lines.append("        IF ton_PackML_StateDwell.Q THEN")
    lines.append("            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);")
    lines.append("            ePackMLState := 11; (* Transition to COMPLETE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 11: COMPLETE
    lines.append("    11: (* --- PACKML STATE 11: COMPLETE --- *)")
    lines.append("        bMonoblockRunning := FALSE;")
    lines.append("        rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("        IF bResetSystem THEN")
    lines.append("            ePackMLState := 12; (* Transition to RESETTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 12: RESETTING
    lines.append("    12: (* --- PACKML STATE 12: RESETTING --- *)")
    lines.append("        ton_PackML_StateDwell(IN := TRUE, PT := T#2500MS);")
    lines.append("        (* Initialize 72-station tare tables and state registers *)")
    lines.append("        FOR nIdx_Station := 0 TO 71 DO")
    lines.append("            aHeadStateStep[nIdx_Station] := 0;")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;")
    lines.append("            aNozzleServoTarget_mm[nIdx_Station] := 0.0;")
    lines.append("            aHeadFaultWord[nIdx_Station] := 16#0000;")
    lines.append("        END_FOR;")
    lines.append("        IF ton_PackML_StateDwell.Q THEN")
    lines.append("            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);")
    lines.append("            ePackMLState := 3; (* Transition to IDLE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 13: CLEARING
    lines.append("    13: (* --- PACKML STATE 13: CLEARING --- *)")
    lines.append("        ton_PackML_StateDwell(IN := TRUE, PT := T#1500MS);")
    lines.append("        IF ton_PackML_StateDwell.Q AND NOT bSystemFaultActive THEN")
    lines.append("            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);")
    lines.append("            ePackMLState := 1; (* Transition to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 14: STOPPING
    lines.append("    14: (* --- PACKML STATE 14: STOPPING --- *)")
    lines.append("        IF rActuator_CarouselMotorCmd_rpm > 1.0 THEN")
    lines.append("            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm - (25.0 * fCycleTime_s);")
    lines.append("        ELSE")
    lines.append("            rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("            ePackMLState := 1; (* Transition to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 15: ABORTING
    lines.append("    15: (* --- PACKML STATE 15: ABORTING --- *)")
    lines.append("        (* Fast emergency ramp down and valve close *)")
    lines.append("        rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("        rActuator_ManifoldRegValve_Pct := 0.0;")
    lines.append("        bActuator_VacuumSniftMasterValve := FALSE;")
    lines.append("        FOR nIdx_Station := 0 TO 71 DO")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;")
    lines.append("        END_FOR;")
    lines.append("        ePackMLState := 16; (* Transition to ABORTED *)")
    lines.append("")

    # State 16: ABORTED
    lines.append("    16: (* --- PACKML STATE 16: ABORTED --- *)")
    lines.append("        bMonoblockRunning := FALSE;")
    lines.append("        rActuator_CarouselMotorCmd_rpm := 0.0;")
    lines.append("        IF bResetSystem AND NOT bSystemFaultActive AND bEmergencyStopCircuit_OK THEN")
    lines.append("            ePackMLState := 13; (* Transition to CLEARING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 17: EXECUTE
    lines.append("    17: (* --- PACKML STATE 17: EXECUTE (PRODUCTION RUNNING) --- *)")
    lines.append("        bMonoblockRunning := TRUE;")
    lines.append("        (* Carousel synchronous line rate setpoint calculation: 60k BPH -> ~13.88 rpm *)")
    lines.append("        rActualProductionSpeed_BPH := (rActuator_CarouselMotorCmd_rpm / 60.0) * 72.0 * 3600.0;")
    lines.append("        rActuator_CarouselMotorCmd_rpm := (rTargetProductionSpeed_BPH / 3600.0 / 72.0) * 60.0;")
    lines.append("")
    lines.append("        (* Sub-Phase State Evaluation within EXECUTE *)")
    lines.append("        CASE ePackMLSubPhase OF")
    lines.append("")

    # Sub-phase 1: Isolator Chamber VHP Sterilization
    lines.append("            1: (* Sub-Phase 1: Isolator Chamber VHP Sterilization Cycle *)")
    lines.append("                IF bVHP_SterilizationRequest THEN")
    lines.append("                    ton_VHP_Dehumidification(IN := TRUE, PT := T#120000MS);")
    lines.append("                    IF ton_VHP_Dehumidification.Q THEN")
    lines.append("                        ton_VHP_Gassing(IN := TRUE, PT := T#300000MS);")
    lines.append("                        rActuator_VHP_InjectionValve_Pct := 65.0;")
    lines.append("                        IF ton_VHP_Gassing.Q AND (rTMR_VHP_Conc_ppm >= 1100.0) THEN")
    lines.append("                            ton_VHP_BiokillDwell(IN := TRUE, PT := T#600000MS);")
    lines.append("                            IF ton_VHP_BiokillDwell.Q THEN")
    lines.append("                                rActuator_VHP_InjectionValve_Pct := 0.0;")
    lines.append("                                rActuator_VHP_ScrubberDamper_Pct := 100.0;")
    lines.append("                                ton_VHP_AerationPurge(IN := TRUE, PT := T#450000MS);")
    lines.append("                                IF ton_VHP_AerationPurge.Q AND (rTMR_VHP_Conc_ppm < 1.0) THEN")
    lines.append("                                    bVHPCycleComplete := TRUE;")
    lines.append("                                    bAsepticConditionMaintained := TRUE;")
    lines.append("                                    ePackMLSubPhase := 2; (* Advance to Phase 2: Sterile Air Purge *)")
    lines.append("                                END_IF;")
    lines.append("                            END_IF;")
    lines.append("                        END_IF;")
    lines.append("                    END_IF;")
    lines.append("                ELSE")
    lines.append("                    (* VHP pre-validated: bypass directly to sub-phase 2 *)")
    lines.append("                    bAsepticConditionMaintained := TRUE;")
    lines.append("                    ePackMLSubPhase := 2;")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-phase 2: Sterile Air Purge Aeration
    lines.append("            2: (* Sub-Phase 2: Sterile Air Purge & HEPA Laminar Pressurization *)")
    lines.append("                rActuator_HEPA_FanSpeed_rpm := 1850.0;")
    lines.append("                rActuator_IsolatorExhaustDamper_Pct := 42.0;")
    lines.append("                IF (rTMR_IsolatorPress_Pa >= 35.0) AND (rTMR_HEPA_Velocity_m_s >= 0.40) THEN")
    lines.append("                    ePackMLSubPhase := 3; (* Advance to Infeed De-Dusting *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-phase 3: Infeed Bottle De-Dusting & Ionized Air Cleaning
    lines.append("            3: (* Sub-Phase 3: Infeed Bottle De-Dusting & Ionized Air Cleaning *)")
    lines.append("                IF bInfeedBottlePresent AND bInfeedDeionizerAirPressure_OK THEN")
    lines.append("                    bActuator_InfeedStarwheelClutch := TRUE;")
    lines.append("                    ePackMLSubPhase := 4; (* Advance to Infeed Tare Weight *)")
    lines.append("                ELSIF NOT bInfeedBottlePresent THEN")
    lines.append("                    ePackMLState := 7; (* Starvation -> HOLDING *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-phase 4: Infeed Starwheel Tare Weight Acquisition
    lines.append("            4: (* Sub-Phase 4: Infeed Starwheel High-Speed Tare Weight Sampling *)")
    lines.append("                FOR nIdx_Station := 0 TO 71 DO")
    lines.append("                    IF aHeadStateStep[nIdx_Station] = 0 THEN")
    lines.append("                        aHeadStateStep[nIdx_Station] := 1; (* Acquire tare *)")
    lines.append("                    END_IF;")
    lines.append("                END_FOR;")
    lines.append("                ePackMLSubPhase := 5; (* Advance to Diving Search *)")
    lines.append("")

    # Sub-phase 5: Nozzle Synchronous Diving Search
    lines.append("            5: (* Sub-Phase 5: Nozzle Synchronous Diving Search & Meniscus Positioning *)")
    lines.append("                FOR nIdx_Station := 0 TO 71 DO")
    lines.append("                    IF aHeadStateStep[nIdx_Station] = 1 THEN")
    lines.append("                        aHeadStateStep[nIdx_Station] := 2; (* Diving search *)")
    lines.append("                    END_IF;")
    lines.append("                END_FOR;")
    lines.append("                ePackMLSubPhase := 6; (* Advance to Fast Gross Filling *)")
    lines.append("")

    # Sub-phase 6: Fast Gross Weight Filling
    lines.append("            6: (* Sub-Phase 6: Fast Gross Weight Filling (0 to 80% Volume) *)")
    lines.append("                FOR nIdx_Station := 0 TO 71 DO")
    lines.append("                    IF aHeadStateStep[nIdx_Station] = 2 THEN")
    lines.append("                        aHeadStateStep[nIdx_Station] := 3; (* Fast Gross Filling *)")
    lines.append("                    END_IF;")
    lines.append("                END_FOR;")
    lines.append("                ePackMLSubPhase := 7; (* Advance to Slow Fine Trim *)")
    lines.append("")

    # Sub-phase 7: Slow Fine Trim Weight Dosing
    lines.append("            7: (* Sub-Phase 7: Slow Fine Trim Weight Dosing (80% to 100% Target) *)")
    lines.append("                (* Individual station state transitions handled in Phase 3 dosing loop *)")
    lines.append("                ePackMLSubPhase := 8; (* Advance to Anti-Drip Snift *)")
    lines.append("")

    # Sub-phase 8: Anti-Drip Vacuum Snift & Nozzle Retract
    lines.append("            8: (* Sub-Phase 8: Anti-Drip Vacuum Snift Pulse & Fast Nozzle Retract *)")
    lines.append("                bActuator_VacuumSniftMasterValve := TRUE;")
    lines.append("                FOR nIdx_Station := 0 TO 71 DO")
    lines.append("                    IF aHeadStateStep[nIdx_Station] = 4 THEN")
    lines.append("                        aHeadStateStep[nIdx_Station] := 5; (* Snift retract *)")
    lines.append("                    END_IF;")
    lines.append("                END_FOR;")
    lines.append("                ePackMLSubPhase := 9; (* Advance to Liquid Nitrogen Dosing *)")
    lines.append("")

    # Sub-phase 9: Liquid Nitrogen Droplet Injection
    lines.append("            9: (* Sub-Phase 9: Liquid Nitrogen (LN2) Droplet Cryogenic Headspace Injection *)")
    lines.append("                IF bLiquidNitrogenDoserEnable AND bLiquidNitrogenDoserReady THEN")
    lines.append("                    ton_NitrogenDosingSolenoid(IN := TRUE, PT := T#18MS);")
    lines.append("                    IF ton_NitrogenDosingSolenoid.Q THEN")
    lines.append("                        ton_NitrogenDosingSolenoid(IN := FALSE, PT := T#0MS);")
    lines.append("                        ePackMLSubPhase := 10; (* Advance to Capper Transfer *)")
    lines.append("                    END_IF;")
    lines.append("                ELSE")
    lines.append("                    ePackMLSubPhase := 10; (* Bypass LN2 if disabled *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-phase 10: High-Speed Capper Turret Transfer
    lines.append("            10: (* Sub-Phase 10: High-Speed Capper Turret Transfer & Magnetic Servo Torque Application *)")
    lines.append("                rActuator_CapperTorqueCmd_Nm := rTargetCappingTorque_Nm;")
    lines.append("                ton_CapperTorqueVerify(IN := TRUE, PT := T#35MS);")
    lines.append("                IF ton_CapperTorqueVerify.Q THEN")
    lines.append("                    ton_CapperTorqueVerify(IN := FALSE, PT := T#0MS);")
    lines.append("                    ePackMLSubPhase := 11; (* Advance to Check-Weighing *)")
    lines.append("                END_IF;")
    lines.append("")

    # Sub-phase 11: Outfeed Gross Weight Check-Weighing
    lines.append("            11: (* Sub-Phase 11: Outfeed Gross Weight Check-Weighing & Tolerance Verification *)")
    lines.append("                FOR nIdx_Station := 0 TO 71 DO")
    lines.append("                    IF aHeadStateStep[nIdx_Station] = 5 THEN")
    lines.append("                        aHeadStateStep[nIdx_Station] := 6; (* Check-weighing *)")
    lines.append("                        (* Verify tolerance *)")
    lines.append("                        IF ABS(aContainerNetWeight_g[nIdx_Station] - rTargetNetWeight_g) > rGrossWeightTolerance_g THEN")
    lines.append("                            bRejectActiveForCurrentBottle := TRUE;")
    lines.append("                        ELSE")
    lines.append("                            bRejectActiveForCurrentBottle := FALSE;")
    lines.append("                        END_IF;")
    lines.append("                    END_IF;")
    lines.append("                END_FOR;")
    lines.append("                ePackMLSubPhase := 12; (* Advance to Reject Handshake *)")
    lines.append("")

    # Sub-phase 12: Defective Bottle High-Speed Reject Handshake
    lines.append("            12: (* Sub-Phase 12: Defective Bottle High-Speed Reject Handshake *)")
    lines.append("                IF bRejectActiveForCurrentBottle THEN")
    lines.append("                    bActuator_RejectPusherSolenoid := TRUE;")
    lines.append("                    ton_RejectPusherSolenoid(IN := TRUE, PT := T#45MS);")
    lines.append("                    IF ton_RejectPusherSolenoid.Q THEN")
    lines.append("                        ton_RejectPusherSolenoid(IN := FALSE, PT := T#0MS);")
    lines.append("                        bActuator_RejectPusherSolenoid := FALSE;")
    lines.append("                        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;")
    lines.append("                        bRejectActiveForCurrentBottle := FALSE;")
    lines.append("                    END_IF;")
    lines.append("                ELSE")
    lines.append("                    udiTotalBottlesAccepted := udiTotalBottlesAccepted + 1;")
    lines.append("                END_IF;")
    lines.append("                udiTotalBottlesProduced := udiTotalBottlesProduced + 1;")
    lines.append("                (* Reset current station back to 0 for next carousel revolution *)")
    lines.append("                aHeadStateStep[0] := 0;")
    lines.append("                ePackMLSubPhase := 3; (* Loop back to continuous infeed processing *)")
    lines.append("        END_CASE;")
    lines.append("")
    lines.append("        (* Interlock check while in EXECUTE *)")
    lines.append("        IF NOT bOutfeedConveyorClear THEN")
    lines.append("            ePackMLState := 4; (* Downstream backup -> SUSPENDING *)")
    lines.append("        ELSIF NOT bInfeedBottlePresent THEN")
    lines.append("            ePackMLState := 7; (* Upstream starvation -> HOLDING *)")
    lines.append("        ELSIF bSystemFaultActive OR NOT bEmergencyStopCircuit_OK THEN")
    lines.append("            ePackMLState := 15; (* Critical trip -> ABORTING *)")
    lines.append("        END_IF;")
    lines.append("END_CASE;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase5_fsm()
    print(f"Phase 5 generated: {len(s)} characters, {len(s.splitlines())} lines.")
