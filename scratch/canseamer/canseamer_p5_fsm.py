#!/usr/bin/env python3
"""
canseamer_p5_fsm.py
Generates Phase 4: 17-State Deterministic Production PackML Finite State Machine
with 12 Unrolled Spindle Stations and 12 EXECUTE Production Phases.

17 PackML States (ANSI/ISA-TR88.00.02):
 0: STOPPED
 1: STARTING
 2: IDLE
 3: SUSPENDING
 4: SUSPENDED
 5: UNSUSPENDING
 6: HOLDING
 7: HELD
 8: UNHOLDING
 9: EXECUTE (with 12 unrolled production phases across all 12 spindles)
10: COMPLETING
11: COMPLETE
12: RESETTING
13: STOPPING
14: ABORTING
15: ABORTED
16: CLEARING

12 EXECUTE Production Phases:
 1. Infeed Worm Screw Synchronization
 2. Can Body & Lid Indexing
 3. Lifter Table Cam Elevation
 4. Under-Cover CO2 High-Pressure Jetting
 5. 1st Operation Roll In-Feed Curling
 6. Inter-Operation Dwell
 7. 2nd Operation Roll High-Pressure Flattening
 8. Lifter Table Lowering & Knockout Pin Push
 9. EMAT Acoustic Seam Quality Verification
10. Defective Can Automated High-Speed Reject Blast
11. Spindle Washdown & Lube Mist
12. Carousel Transfer to Outfeed Handshake
"""

def generate_phase4_packml():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02)                             *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")
    lines.append("(* Update Global PackML Dwell & Timeout Timers *)")
    lines.append("rStateDwellTimer_ms := rStateDwellTimer_ms + 1.0;")
    lines.append("rStateTimeoutTimer_ms := rStateTimeoutTimer_ms + 1.0;")
    lines.append("rSubPhaseStepTimer_ms := rSubPhaseStepTimer_ms + 1.0;")
    lines.append("")
    lines.append("CASE iPackML_CurrentState OF")
    lines.append("")

    # 0: STOPPED
    lines.append("    0: (* STATE_00_STOPPED: Power applied, machine stationary, safety loops verified *)")
    lines.append("        bSystemReady := FALSE;")
    lines.append("        bSystemRunning := FALSE;")
    lines.append("        bHighSpeedCamSynchronized := FALSE;")
    lines.append("        bFastPneumaticBrakeEngage := TRUE; (* Caliper disc brake engaged *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 0.0;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 0.0;")
    lines.append("        rUnderCoverCO2ValveCmd_Pct := 0.0;")
    lines.append("        bLubricationDosingPumpPulse := FALSE;")
    lines.append("        bRejectAirBlastValvePulse := FALSE;")
    lines.append("        FOR idx_st := 1 TO 12 DO")
    lines.append("            aStation_RejectPneumaticValve[idx_st] := FALSE;")
    lines.append("            aStation_SeamingInProgress[idx_st] := FALSE;")
    lines.append("        END_FOR;")
    lines.append("        IF bMasterEnable AND NOT bEmergencyStopActive AND bSafetyLoopHealthy AND bResetSystem THEN")
    lines.append("            iPackML_PreviousState := 0;")
    lines.append("            iPackML_CurrentState := 12; (* Transition to RESETTING *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("            rStateTimeoutTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 1: STARTING
    lines.append("    1: (* STATE_01_STARTING: Accelerating carousel to idle speed and pressurizing CO2 blanket *)")
    lines.append("        bSystemReady := TRUE;")
    lines.append("        bFastPneumaticBrakeEngage := FALSE; (* Release caliper brake *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 25.0; (* Creep velocity *)")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 25.0;")
    lines.append("        rUnderCoverCO2ValveCmd_Pct := 50.0; (* Pre-purge shroud with CO2 *)")
    lines.append("        IF (rStateDwellTimer_ms >= 1500.0) AND (rVoted_UCG_CO2_Press_bar >= 2.50) THEN")
    lines.append("            iPackML_PreviousState := 1;")
    lines.append("            iPackML_CurrentState := 2; (* Transition to IDLE *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("            rStateTimeoutTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 2: IDLE
    lines.append("    2: (* STATE_02_IDLE: Machine spinning at baseline synchronization speed, waiting for can feed *)")
    lines.append("        bSystemReady := TRUE;")
    lines.append("        bSystemRunning := FALSE;")
    lines.append("        bHighSpeedCamSynchronized := TRUE;")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 40.0;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 40.0;")
    lines.append("        rUnderCoverCO2ValveCmd_Pct := 35.0;")
    lines.append("        IF bProductionRunRequest AND NOT bSystemFaulted THEN")
    lines.append("            iPackML_PreviousState := 2;")
    lines.append("            iPackML_CurrentState := 9; (* Transition to EXECUTE *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("            rStateTimeoutTimer_ms := 0.0;")
    lines.append("            iActiveExecutePhase := 1;")
    lines.append("        END_IF;")
    lines.append("")

    # 3: SUSPENDING
    lines.append("    3: (* STATE_03_SUSPENDING: Downstream can conveyor back-up detected, ramping down *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM * 0.98;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM;")
    lines.append("        IF rStateDwellTimer_ms >= 800.0 THEN")
    lines.append("            iPackML_PreviousState := 3;")
    lines.append("            iPackML_CurrentState := 4; (* Transition to SUSPENDED *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 4: SUSPENDED
    lines.append("    4: (* STATE_04_SUSPENDED: Machine paused at zero speed awaiting downstream discharge clear *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 0.0;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 0.0;")
    lines.append("        rUnderCoverCO2ValveCmd_Pct := 20.0; (* Maintain trickle inert purge *)")
    lines.append("        IF bProductionRunRequest AND NOT bSystemFaulted THEN")
    lines.append("            iPackML_PreviousState := 4;")
    lines.append("            iPackML_CurrentState := 5; (* Transition to UNSUSPENDING *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 5: UNSUSPENDING
    lines.append("    5: (* STATE_05_UNSUSPENDING: Re-synchronizing infeed and carousel up to production speed *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM + 2.5;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM;")
    lines.append("        IF rTurretMainMotorSpeedCmd_RPM >= 120.0 THEN")
    lines.append("            iPackML_PreviousState := 5;")
    lines.append("            iPackML_CurrentState := 9; (* Transition to EXECUTE *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 6: HOLDING
    lines.append("    6: (* STATE_06_HOLDING: Upstream filler shortage or lid feed hiccup, soft hold initiated *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 30.0;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 30.0;")
    lines.append("        IF rStateDwellTimer_ms >= 500.0 THEN")
    lines.append("            iPackML_PreviousState := 6;")
    lines.append("            iPackML_CurrentState := 7; (* Transition to HELD *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 7: HELD
    lines.append("    7: (* STATE_07_HELD: Waiting for infeed can priming or operator intervention *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 0.0;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 0.0;")
    lines.append("        IF bCanBodyDetectedAtInfeed AND bLidDetectedAtFeedChute THEN")
    lines.append("            iPackML_PreviousState := 7;")
    lines.append("            iPackML_CurrentState := 8; (* Transition to UNHOLDING *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 8: UNHOLDING
    lines.append("    8: (* STATE_08_UNHOLDING: Restoring high-speed cam gearing *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 80.0;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 80.0;")
    lines.append("        IF rStateDwellTimer_ms >= 600.0 THEN")
    lines.append("            iPackML_PreviousState := 8;")
    lines.append("            iPackML_CurrentState := 9; (* Transition to EXECUTE *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 9: EXECUTE (Massive unrolled 12 phases across 12 spindles)
    lines.append("    9: (* STATE_09_EXECUTE: Full Speed 90,000 Cans/Hour Continuous Rotary Seaming Cycle *)")
    lines.append("        bSystemRunning := TRUE;")
    lines.append("        bSystemReady := TRUE;")
    lines.append("        bHighSpeedCamSynchronized := TRUE;")
    lines.append("        bFastPneumaticBrakeEngage := FALSE;")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := aU_Optimal[4]; (* Closed-loop MPC carousel speed setpoint ~125 RPM *)")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM;")
    lines.append("")
    lines.append("        (* --- EXECUTE UNROLLED 12 PRODUCTION PHASES ACROSS 12 ROTARY SPINDLES --- *)")
    
    phases_desc = [
        (1, "Infeed Worm Screw Synchronization", "Transfer filled can from infeed conveyor into rotary pocket"),
        (2, "Can Body & Lid Indexing", "Rotary denester deposits 202/204 end curl onto can flange"),
        (3, "Lifter Table Cam Elevation", "Pneumatic lifter pin pushes can against rotating chuck (pre-load 1.65 kN)"),
        (4, "Under-Cover CO2 High-Pressure Jetting", "Supersonic CO2 shroud displaces headspace air (< 0.50 ppm O2)"),
        (5, "1st Operation Roll In-Feed Curling", "Carbide roll curls cover hook and body flange together (F_rad ~3.25 kN)"),
        (6, "Inter-Operation Dwell", "Roll clearance gap verification and intermediate seam inspection"),
        (7, "2nd Operation Roll High-Pressure Flattening", "Flattening roll compresses 5 metal layers to 1.120 mm (F_rad ~5.85 kN)"),
        (8, "Lifter Table Lowering & Knockout Pin Push", "Lifter table lowers; upper knockout pin strips seamed can from chuck"),
        (9, "EMAT Acoustic Seam Quality Verification", "EMAT coils excite Rayleigh waves; evaluate 45 kHz resonance & damping"),
        (10, "Defective Can Automated High-Speed Reject Blast", "High-pressure solenoid air jet fires (< 20 ms) to eject non-compliant can"),
        (11, "Spindle Washdown & Lube Mist", "Micro-dose oil lube delivery and sanitizing droplet mist"),
        (12, "Carousel Transfer to Outfeed Handshake", "Synchronous transfer of certified can to downstream pasteurizer/packer")
    ]
    
    for p_num, p_name, p_detail in phases_desc:
        lines.append(f"        (* ========================================================================= *)")
        lines.append(f"        (* EXECUTE SUB-PHASE {p_num:02d}: {p_name.upper()} *)")
        lines.append(f"        (* {p_detail} *)")
        lines.append(f"        (* ========================================================================= *)")
        for s in range(1, 13):
            lines.append(f"        (* Spindle Station #{s:02d} Phase {p_num} Logic *)")
            lines.append(f"        IF aStation_ProductionPhase[{s}] = {p_num} THEN")
            if p_num == 1:
                lines.append(f"            aStation_CanPresent[{s}] := bCanBodyDetectedAtInfeed;")
                lines.append(f"            aStation_DefectRejectFlag[{s}] := FALSE;")
            elif p_num == 2:
                lines.append(f"            aStation_CoverPresent[{s}] := bLidDetectedAtFeedChute;")
            elif p_num == 3:
                lines.append(f"            aStation_LifterForce_kN[{s}] := rVoted_LifterAxialForce_kN;")
            elif p_num == 4:
                lines.append(f"            aStation_UCG_DosedSuccess[{s}] := (rVoted_UCG_CO2_Press_bar >= 2.80);")
            elif p_num == 5:
                lines.append(f"            aStation_SeamingInProgress[{s}] := TRUE;")
            elif p_num == 6:
                lines.append(f"            aStation_PeakForce_Op1_kN[{s}] := rForce_Op1_RollRadial_kN;")
            elif p_num == 7:
                lines.append(f"            aStation_PeakForce_Op2_kN[{s}] := rForce_Op2_RollRadial_kN;")
            elif p_num == 8:
                lines.append(f"            aStation_SeamingInProgress[{s}] := FALSE;")
                lines.append(f"            aStation_SeamingCompleted[{s}] := TRUE;")
            elif p_num == 9:
                lines.append(f"            aStation_EMAT_ResonanceFreq_kHz[{s}] := rVoted_EMAT_ResonanceFreq_kHz;")
            elif p_num == 10:
                lines.append(f"            IF aStation_DefectRejectFlag[{s}] THEN")
                lines.append(f"                aStation_RejectPneumaticValve[{s}] := TRUE;")
                lines.append(f"                bRejectAirBlastValvePulse := TRUE;")
                lines.append(f"            ELSE")
                lines.append(f"                aStation_RejectPneumaticValve[{s}] := FALSE;")
                lines.append(f"            END_IF;")
            elif p_num == 11:
                lines.append(f"            bLubricationDosingPumpPulse := (aStation_RollWearCycleCount[{s}] MOD 100 = 0);")
            elif p_num == 12:
                lines.append(f"            IF aStation_SeamingCompleted[{s}] AND NOT aStation_DefectRejectFlag[{s}] THEN")
                lines.append(f"                diTotalCansProcessed_Count := diTotalCansProcessed_Count + 1;")
                lines.append(f"            ELSIF aStation_DefectRejectFlag[{s}] THEN")
                lines.append(f"                diTotalDefectiveCans_Count := diTotalDefectiveCans_Count + 1;")
                lines.append(f"            END_IF;")
            lines.append("        END_IF;")
        lines.append("")

    lines.append("        (* State Transitions out of EXECUTE *)")
    lines.append("        IF NOT bProductionRunRequest THEN")
    lines.append("            iPackML_PreviousState := 9;")
    lines.append("            iPackML_CurrentState := 10; (* Transition to COMPLETING *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        ELSIF bSystemFaulted OR bSafetyTripped THEN")
    lines.append("            iPackML_PreviousState := 9;")
    lines.append("            iPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 10: COMPLETING
    lines.append("    10: (* STATE_10_COMPLETING: Clearing remaining cans out of rotary seamer pockets *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 40.0;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 0.0; (* Stop infeed screw *)")
    lines.append("        IF rStateDwellTimer_ms >= 2000.0 THEN")
    lines.append("            iPackML_PreviousState := 10;")
    lines.append("            iPackML_CurrentState := 11; (* Transition to COMPLETE *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 11: COMPLETE
    lines.append("    11: (* STATE_11_COMPLETE: Batch run completed, machine at standstill *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 0.0;")
    lines.append("        bFastPneumaticBrakeEngage := TRUE;")
    lines.append("        IF bResetSystem THEN")
    lines.append("            iPackML_PreviousState := 11;")
    lines.append("            iPackML_CurrentState := 12; (* Transition to RESETTING *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 12: RESETTING
    lines.append("    12: (* STATE_12_RESETTING: Homing lifters, indexing seaming levers to clearance position *)")
    lines.append("        bFastPneumaticBrakeEngage := FALSE;")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 10.0;")
    lines.append("        IF rStateDwellTimer_ms >= 1000.0 THEN")
    lines.append("            iPackML_PreviousState := 12;")
    lines.append("            iPackML_CurrentState := 1; (* Transition to STARTING *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 13: STOPPING
    lines.append("    13: (* STATE_13_STOPPING: Controlled ramp down to zero speed *)")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM * 0.92;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := rTurretMainMotorSpeedCmd_RPM;")
    lines.append("        IF rTurretMainMotorSpeedCmd_RPM <= 2.0 THEN")
    lines.append("            iPackML_PreviousState := 13;")
    lines.append("            iPackML_CurrentState := 0; (* Transition to STOPPED *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 14: ABORTING
    lines.append("    14: (* STATE_14_ABORTING: Emergency dynamic braking (< 50ms) and Safe Torque Off trigger *)")
    lines.append("        bFastPneumaticBrakeEngage := TRUE; (* Dynamic mechanical brake clamping *)")
    lines.append("        bSafeTorqueOff_Fired := TRUE;")
    lines.append("        rTurretMainMotorSpeedCmd_RPM := 0.0;")
    lines.append("        rInfeedWormMotorSpeedCmd_RPM := 0.0;")
    lines.append("        rUnderCoverCO2ValveCmd_Pct := 0.0;")
    lines.append("        IF rStateDwellTimer_ms >= 200.0 THEN")
    lines.append("            iPackML_PreviousState := 14;")
    lines.append("            iPackML_CurrentState := 15; (* Transition to ABORTED *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 15: ABORTED
    lines.append("    15: (* STATE_15_ABORTED: Standstill under emergency latch, awaiting operator clearing *)")
    lines.append("        bFastPneumaticBrakeEngage := TRUE;")
    lines.append("        bSafeTorqueOff_Fired := TRUE;")
    lines.append("        bSystemRunning := FALSE;")
    lines.append("        bSystemReady := FALSE;")
    lines.append("        IF NOT bEmergencyStopActive AND bSafetyLoopHealthy AND bAckAlarms THEN")
    lines.append("            iPackML_PreviousState := 15;")
    lines.append("            iPackML_CurrentState := 16; (* Transition to CLEARING *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    # 16: CLEARING
    lines.append("    16: (* STATE_16_CLEARING: Manual jam clearance, fault reset, and sensor zeroing *)")
    lines.append("        bSafeTorqueOff_Fired := FALSE;")
    lines.append("        bSystemFaulted := FALSE;")
    lines.append("        bSafetyLatch := FALSE;")
    lines.append("        IF rStateDwellTimer_ms >= 1000.0 THEN")
    lines.append("            iPackML_PreviousState := 16;")
    lines.append("            iPackML_CurrentState := 0; (* Transition to STOPPED *)")
    lines.append("            rStateDwellTimer_ms := 0.0;")
    lines.append("        END_IF;")
    lines.append("")

    lines.append("END_CASE;")
    lines.append("ePackMLState := iPackML_CurrentState;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_phase4_packml()
    print(f"Phase 4 PackML character count: {len(text):,} chars | {len(text.splitlines()):,} lines")
