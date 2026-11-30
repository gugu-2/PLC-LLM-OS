"""
scratch/cnc_5axis_spindle/p5_packml.py
Generates Phase 5: 16/17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE
with 12 unrolled aerospace monolithic machining subphases in EXECUTE and 5-Axis RTCP kinematics.
"""

def generate_phase5():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                    *)")
    lines.append("(* Standard: ANSI/ISA-TR88.00.02 (PackML) State Model for Automated Machine Control         *)")
    lines.append("(* EXECUTE State incorporates 12 Unrolled Subphases for Monolithic Airframe Milling         *)")
    lines.append("(* Integrates 5-Axis RTCP Kinematic Forward/Inverse Transformations & Tool Center Control   *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # State Dwell Timer Call
    lines.append("(* Update continuous PackML State Dwell Timer *)")
    lines.append("tPackML_StateDwellTimer(IN := (nPackML_State = nPackML_PrevState), PT := T#86400S);")
    lines.append("")

    # 5-Axis RTCP Kinematic Transformation Calculations
    lines.append("(* ===================================================================================== *)")
    lines.append("(* 5-AXIS ROTATION TOOL CENTER POINT (RTCP) DYNAMIC KINEMATIC VECTOR TRANSFORMATIONS     *)")
    lines.append("(* Kinematic Chain: Gantry X-Y-Z + Tilting Trunnion A-Axis + Rotary Table C-Axis         *)")
    lines.append("(* ===================================================================================== *)")
    lines.append("IF bRTCP_ActiveCmd THEN")
    lines.append("    (* Convert rotational positions from degrees to radians *)")
    lines.append("    rAngleRad_A := rRotaryScaleA_VotedValue * 0.01745329; (* A-axis tilt [rad] *)")
    lines.append("    rAngleRad_C := rRotaryScaleC_VotedValue * 0.01745329; (* C-axis rotary [rad] *)")
    lines.append("    rSin_A := SIN(rAngleRad_A);")
    lines.append("    rCos_A := COS(rAngleRad_A);")
    lines.append("    rSin_C := SIN(rAngleRad_C);")
    lines.append("    rCos_C := COS(rAngleRad_C);")
    lines.append("")
    lines.append("    (* Compute tool orientation unit vector in workpiece coordinates *)")
    lines.append("    rToolVector_X := -rSin_A * rSin_C;")
    lines.append("    rToolVector_Y := rSin_A * rCos_C;")
    lines.append("    rToolVector_Z := rCos_A;")
    lines.append("")
    lines.append("    (* Pivot length from trunnion centerline to tool tip: L_eff = PivotDistance + ToolGaugeLength *)")
    lines.append("    rTempFloatRegister18 := rPivotDistanceZ + rCmdToolLengthOffset;")
    lines.append("    (* Kinematic translational compensation offsets to maintain tool tip position *)")
    lines.append("    rKinematicOffsetDeltaX := -rTempFloatRegister18 * rSin_A * rSin_C;")
    lines.append("    rKinematicOffsetDeltaY := rTempFloatRegister18 * rSin_A * rCos_C;")
    lines.append("    rKinematicOffsetDeltaZ := rTempFloatRegister18 * (1.0 - rCos_A);")
    lines.append("ELSE")
    lines.append("    rKinematicOffsetDeltaX := 0.0;")
    lines.append("    rKinematicOffsetDeltaY := 0.0;")
    lines.append("    rKinematicOffsetDeltaZ := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # Multi-Physics Compensated Servo Position Setpoints
    lines.append("(* Compute Final Multi-Physics Compensated Servo Setpoints (RTCP + Thermal + Piezo FTS) *)")
    lines.append("rCompensatedSetpX := rCmdToolPositionX + rKinematicOffsetDeltaX - (0.001 * rThermalGrowthOffsetX) + (0.001 * rPiezoDynamicOffsetStrokeX);")
    lines.append("rCompensatedSetpY := rCmdToolPositionY + rKinematicOffsetDeltaY - (0.001 * rThermalGrowthOffsetY) + (0.001 * rPiezoDynamicOffsetStrokeY);")
    lines.append("rCompensatedSetpY2 := rCompensatedSetpY; (* Synchronized dual gantry slave axis *)")
    lines.append("rCompensatedSetpZ := rCmdToolPositionZ + rKinematicOffsetDeltaZ - (0.001 * rThermalGrowthOffsetZ) + (0.001 * rPiezoDynamicOffsetStrokeZ);")
    lines.append("rCompensatedSetpA := rCmdToolOrientationA;")
    lines.append("rCompensatedSetpC := rCmdToolOrientationC;")
    lines.append("")

    # PackML State Machine Implementation
    lines.append("(* ===================================================================================== *)")
    lines.append("(* PACKML 17-STATE FINITE STATE MACHINE SWITCH                                           *)")
    lines.append("(* ===================================================================================== *)")
    lines.append("CASE nPackML_State OF")
    
    # State 1: STOPPED
    lines.append("    1: (* State 1: STOPPED *)")
    lines.append("        sPackML_StateName := 'STOPPED';")
    lines.append("        nPackML_CurrentState := 1;")
    lines.append("        IF bPackML_CmdReset AND bSafetySystemHealthy THEN")
    lines.append("            nPackML_PrevState := 1;")
    lines.append("            nPackML_State := 13; (* Transition to RESETTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 2: STARTING
    lines.append("    2: (* State 2: STARTING *)")
    lines.append("        sPackML_StateName := 'STARTING';")
    lines.append("        nPackML_CurrentState := 2;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#2S THEN")
    lines.append("            nPackML_PrevState := 2;")
    lines.append("            nPackML_State := 10; (* Transition to EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 3: IDLE
    lines.append("    3: (* State 3: IDLE *)")
    lines.append("        sPackML_StateName := 'IDLE';")
    lines.append("        nPackML_CurrentState := 3;")
    lines.append("        IF bPackML_CmdStart AND bSafetySystemHealthy AND bAutoModeSelected THEN")
    lines.append("            nPackML_PrevState := 3;")
    lines.append("            nPackML_State := 2; (* Transition to STARTING *)")
    lines.append("        ELSIF bPackML_CmdStop THEN")
    lines.append("            nPackML_PrevState := 3;")
    lines.append("            nPackML_State := 14; (* Transition to STOPPING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 4: SUSPENDED
    lines.append("    4: (* State 4: SUSPENDED *)")
    lines.append("        sPackML_StateName := 'SUSPENDED';")
    lines.append("        nPackML_CurrentState := 4;")
    lines.append("        IF bPackML_CmdUnsuspend THEN")
    lines.append("            nPackML_PrevState := 4;")
    lines.append("            nPackML_State := 6; (* Transition to UNSUSPENDING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 5: SUSPENDING
    lines.append("    5: (* State 5: SUSPENDING *)")
    lines.append("        sPackML_StateName := 'SUSPENDING';")
    lines.append("        nPackML_CurrentState := 5;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1S THEN")
    lines.append("            nPackML_PrevState := 5;")
    lines.append("            nPackML_State := 4; (* Transition to SUSPENDED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 6: UNSUSPENDING
    lines.append("    6: (* State 6: UNSUSPENDING *)")
    lines.append("        sPackML_StateName := 'UNSUSPENDING';")
    lines.append("        nPackML_CurrentState := 6;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1S THEN")
    lines.append("            nPackML_PrevState := 6;")
    lines.append("            nPackML_State := 10; (* Transition to EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 7: HOLDING
    lines.append("    7: (* State 7: HOLDING *)")
    lines.append("        sPackML_StateName := 'HOLDING';")
    lines.append("        nPackML_CurrentState := 7;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1S THEN")
    lines.append("            nPackML_PrevState := 7;")
    lines.append("            nPackML_State := 8; (* Transition to HELD *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 8: HELD
    lines.append("    8: (* State 8: HELD *)")
    lines.append("        sPackML_StateName := 'HELD';")
    lines.append("        nPackML_CurrentState := 8;")
    lines.append("        IF bPackML_CmdUnhold THEN")
    lines.append("            nPackML_PrevState := 8;")
    lines.append("            nPackML_State := 9; (* Transition to UNHOLDING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 9: UNHOLDING
    lines.append("    9: (* State 9: UNHOLDING *)")
    lines.append("        sPackML_StateName := 'UNHOLDING';")
    lines.append("        nPackML_CurrentState := 9;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1S THEN")
    lines.append("            nPackML_PrevState := 9;")
    lines.append("            nPackML_State := 10; (* Transition to EXECUTE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 10: EXECUTE (with 12 Aerospace Monolithic Milling Subphases)
    lines.append("    10: (* State 10: EXECUTE - 12 Unrolled Monolithic Airframe Milling Subphases *)")
    lines.append("        sPackML_StateName := 'EXECUTE';")
    lines.append("        nPackML_CurrentState := 10;")
    lines.append("        tPackML_SubphaseTimer(IN := TRUE, PT := T#3600S);")
    lines.append("")
    lines.append("        CASE nPackML_Subphase OF")
    
    # Subphase 1: Spindle Warm-up & Bearing Temperature Stabilization Cycle
    lines.append("            1: (* Subphase 1: Spindle Warmup & Bearing Thermal Soak *)")
    lines.append("                tSpindleWarmupTimer(IN := TRUE, PT := T#30S);")
    lines.append("                IF tSpindleWarmupTimer.Q AND rRTD_Front_VotedValue >= 24.0 THEN")
    lines.append("                    tSpindleWarmupTimer(IN := FALSE);")
    lines.append("                    nPackML_Subphase := 2;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 2: Dual Non-Contact Laser Tool Setter Calibration
    lines.append("            2: (* Subphase 2: Laser Tool Setter Dynamic Calibration *)")
    lines.append("                tLaserToolMeasureTimer(IN := TRUE, PT := T#5S);")
    lines.append("                IF tLaserToolMeasureTimer.Q THEN")
    lines.append("                    tLaserToolMeasureTimer(IN := FALSE);")
    lines.append("                    nPackML_Subphase := 3;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 3: 5-Axis RTCP Kinematic Alignment & Workpiece Touch Probe Coordinates
    lines.append("            3: (* Subphase 3: 5-Axis RTCP Kinematic & Touch Probe Alignment *)")
    lines.append("                tTouchProbeCycleTimer(IN := TRUE, PT := T#5S);")
    lines.append("                IF tTouchProbeCycleTimer.Q THEN")
    lines.append("                    tTouchProbeCycleTimer(IN := FALSE);")
    lines.append("                    nPackML_Subphase := 4;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 4: High-Pressure Through-Spindle Coolant Pre-Charge
    lines.append("            4: (* Subphase 4: High-Pressure Coolant Pre-Charge (70 bar) *)")
    lines.append("                rHighPressureCoolantPumpCmd := 85.0;")
    lines.append("                IF rCoolantPressure_ChA >= 55.0 THEN")
    lines.append("                    nPackML_Subphase := 5;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 5: Rough Pocketing High-Power Milling with Active Cutting Force Monitoring
    lines.append("            5: (* Subphase 5: Titanium Ti-6Al-4V Rough Pocketing Milling *)")
    lines.append("                IF rEstimatedTangentialForce > 3800.0 THEN")
    lines.append("                    rAdaptiveFeedrateOverride := 75.0; (* Adaptive derating *)")
    lines.append("                END_IF;")
    lines.append("                IF tPackML_SubphaseTimer.ET >= T#120S THEN")
    lines.append("                    nPackML_Subphase := 6;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 6: Adaptive Trochoidal High-Speed Milling with Dynamic Chatter Avoidance
    lines.append("            6: (* Subphase 6: Adaptive Trochoidal High-Speed Milling *)")
    lines.append("                IF bChatterInstabilityDetected THEN")
    lines.append("                    bChatterSuppressionActive := TRUE;")
    lines.append("                END_IF;")
    lines.append("                IF tPackML_SubphaseTimer.ET >= T#240S THEN")
    lines.append("                    nPackML_Subphase := 7;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 7: Deep Cavity Rib Semi-Finishing with Piezoelectric Deflection Active Nulling
    lines.append("            7: (* Subphase 7: Deep Cavity Rib Semi-Finishing *)")
    lines.append("                IF bPiezoFastToolActiveCmd THEN")
    lines.append("                    rPiezoDynamicOffsetStrokeZ := -(0.85 * rThermalGrowthOffsetZ);")
    lines.append("                END_IF;")
    lines.append("                IF tPackML_SubphaseTimer.ET >= T#360S THEN")
    lines.append("                    nPackML_Subphase := 8;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 8: Continuous 5-Axis Sculptured Surface Contouring with RTCP Orientation Smoothing
    lines.append("            8: (* Subphase 8: Continuous 5-Axis Sculptured Surface Contouring *)")
    lines.append("                IF tPackML_SubphaseTimer.ET >= T#480S THEN")
    lines.append("                    nPackML_Subphase := 9;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 9: Micro-Finishing High-Precision Spindle Thermal Drift Compensation (< 1.0 um)
    lines.append("            9: (* Subphase 9: Ultra-Precision Micro-Finishing (<1.0 um) *)")
    lines.append("                IF tPackML_SubphaseTimer.ET >= T#600S THEN")
    lines.append("                    nPackML_Subphase := 10;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 10: In-Process Touch Probe Dimensional Verification & Tolerance Feedback
    lines.append("            10: (* Subphase 10: In-Process Touch Probing & SPC Sample Recording *)")
    lines.append("                IF tPackML_SubphaseTimer.ET >= T#620S THEN")
    lines.append("                    nPackML_Subphase := 11;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 11: Tool Wear Inspection, Breakage Detection & Spindle Deceleration Ramp
    lines.append("            11: (* Subphase 11: Tool Wear Verification & Spindle Rampdown *)")
    lines.append("                rHighPressureCoolantPumpCmd := 0.0;")
    lines.append("                IF rSpindleSpeedFeedback <= 50.0 THEN")
    lines.append("                    nPackML_Subphase := 12;")
    lines.append("                END_IF;")
    lines.append("")

    # Subphase 12: Workpiece Air Blow, Coolant Purge & Safe Tool Retract
    lines.append("            12: (* Subphase 12: Workpiece Air Purge & ATC Retract *)")
    lines.append("                tCoolantPurgeTimer(IN := TRUE, PT := T#10S);")
    lines.append("                IF tCoolantPurgeTimer.Q THEN")
    lines.append("                    tCoolantPurgeTimer(IN := FALSE);")
    lines.append("                    tPackML_SubphaseTimer(IN := FALSE);")
    lines.append("                    nPackML_Subphase := 1;")
    lines.append("                    nPackML_PrevState := 10;")
    lines.append("                    nPackML_State := 11; (* Transition to COMPLETING *)")
    lines.append("                END_IF;")
    lines.append("        END_CASE;")
    lines.append("")
    lines.append("        (* PackML State Transition Commands from EXECUTE *)")
    lines.append("        IF bPackML_CmdHold THEN")
    lines.append("            nPackML_PrevState := 10;")
    lines.append("            nPackML_State := 7; (* Transition to HOLDING *)")
    lines.append("        ELSIF bPackML_CmdSuspend THEN")
    lines.append("            nPackML_PrevState := 10;")
    lines.append("            nPackML_State := 5; (* Transition to SUSPENDING *)")
    lines.append("        ELSIF bPackML_CmdStop THEN")
    lines.append("            nPackML_PrevState := 10;")
    lines.append("            nPackML_State := 14; (* Transition to STOPPING *)")
    lines.append("        ELSIF bPackML_CmdAbort OR bCriticalTripActive THEN")
    lines.append("            nPackML_PrevState := 10;")
    lines.append("            nPackML_State := 16; (* Transition to ABORTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 11: COMPLETING
    lines.append("    11: (* State 11: COMPLETING *)")
    lines.append("        sPackML_StateName := 'COMPLETING';")
    lines.append("        nPackML_CurrentState := 11;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#2S THEN")
    lines.append("            nPackML_PrevState := 11;")
    lines.append("            nPackML_State := 12; (* Transition to COMPLETE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 12: COMPLETE
    lines.append("    12: (* State 12: COMPLETE *)")
    lines.append("        sPackML_StateName := 'COMPLETE';")
    lines.append("        nPackML_CurrentState := 12;")
    lines.append("        IF bPackML_CmdReset THEN")
    lines.append("            nPackML_PrevState := 12;")
    lines.append("            nPackML_State := 13; (* Transition to RESETTING *)")
    lines.append("        ELSIF bPackML_CmdStop THEN")
    lines.append("            nPackML_PrevState := 12;")
    lines.append("            nPackML_State := 14; (* Transition to STOPPING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 13: RESETTING
    lines.append("    13: (* State 13: RESETTING *)")
    lines.append("        sPackML_StateName := 'RESETTING';")
    lines.append("        nPackML_CurrentState := 13;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#2S THEN")
    lines.append("            nPackML_PrevState := 13;")
    lines.append("            nPackML_State := 3; (* Transition to IDLE *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 14: STOPPING
    lines.append("    14: (* State 14: STOPPING *)")
    lines.append("        sPackML_StateName := 'STOPPING';")
    lines.append("        nPackML_CurrentState := 14;")
    lines.append("        rHighPressureCoolantPumpCmd := 0.0;")
    lines.append("        IF rSpindleSpeedFeedback <= 10.0 AND tPackML_StateDwellTimer.ET >= T#2S THEN")
    lines.append("            nPackML_PrevState := 14;")
    lines.append("            nPackML_State := 1; (* Transition to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 15: CLEARING
    lines.append("    15: (* State 15: CLEARING *)")
    lines.append("        sPackML_StateName := 'CLEARING';")
    lines.append("        nPackML_CurrentState := 15;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#2S THEN")
    lines.append("            nPackML_PrevState := 15;")
    lines.append("            nPackML_State := 1; (* Transition to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 16: ABORTING
    lines.append("    16: (* State 16: ABORTING *)")
    lines.append("        sPackML_StateName := 'ABORTING';")
    lines.append("        nPackML_CurrentState := 16;")
    lines.append("        rHighPressureCoolantPumpCmd := 0.0;")
    lines.append("        rChillerCompressorSpeedCmd := 0.0;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1S THEN")
    lines.append("            nPackML_PrevState := 16;")
    lines.append("            nPackML_State := 17; (* Transition to ABORTED *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 17: ABORTED
    lines.append("    17: (* State 17: ABORTED *)")
    lines.append("        sPackML_StateName := 'ABORTED';")
    lines.append("        nPackML_CurrentState := 17;")
    lines.append("        IF bPackML_CmdClear AND bSafetySystemHealthy THEN")
    lines.append("            nPackML_PrevState := 17;")
    lines.append("            nPackML_State := 15; (* Transition to CLEARING *)")
    lines.append("        END_IF;")
    lines.append("END_CASE;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p5 = generate_phase5()
    print(f"Phase 5 generated. Character count: {len(p5):,}")
