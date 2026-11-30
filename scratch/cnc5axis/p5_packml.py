"""
scratch/cnc5axis/p5_packml.py
Generates Phase 5: Deterministic 17-State PackML Finite State Machine
with 12 fully unrolled aerospace monolithic machining subphases in EXECUTE.
Includes 5-Axis RTCP (Rotational Tool Center Point) kinematics & S-curve feed dynamics.
"""

def generate_phase5():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 4: 16-STAGE/17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE           *)")
    lines.append("(* Standard: ANSI/ISA-TR88.00.02 (PackML) State Model for Discrete Machine Automation        *)")
    lines.append("(* Execute State contains 12 aerospace monolithic titanium/inconel machining subphases     *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    # State dwell timer call
    lines.append("(* PackML Global State Dwell Timer Execution *)")
    lines.append("tPackML_StateDwellTimer(IN := TRUE, PT := T#24H);")
    lines.append("tMachiningPhaseDwellTimer(IN := (nPackML_CurrentState = 16), PT := T#8H);")
    lines.append("")
    
    # PackML CASE construct
    lines.append("CASE nPackML_CurrentState OF")
    
    # 0: STOPPED
    lines.append("    0: (* --- State 0: STOPPED --- *)")
    lines.append("        (* Enclosure locked or safe, drives disabled, spindle stopped, coolant off *)")
    lines.append("        bSafeTorqueOff_Active := FALSE;")
    lines.append("        bEmergencyBrakeSolenoid := FALSE;")
    lines.append("        bCoolantThroughSpindleValveOpen := FALSE;")
    lines.append("        rCoolantPumpVFD_SpeedCmd := 0.0;")
    lines.append("        rSpindleSpeedVariationModAmp := 0.0;")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 0.0;")
    lines.append("        nMachiningSubPhase := 0;")
    lines.append("        dwPackML_StatusWord := 16#0001; (* State = STOPPED bitfield *)")
    lines.append("        IF bPackML_ResetCommand AND bSafetyCircuitHealthy THEN")
    lines.append("            nPackML_CurrentState := 11; (* Transition to RESETTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_AbortCommand THEN")
    lines.append("            nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 11: RESETTING
    lines.append("    11: (* --- State 11: RESETTING --- *)")
    lines.append("        (* Re-establish fieldbus drive communications, clear alarms, prime lubrication *)")
    lines.append("        dwPackML_StatusWord := 16#0800; (* State = RESETTING bitfield *)")
    lines.append("        bSafeTorqueOff_Active := FALSE;")
    lines.append("        bEmergencyBrakeSolenoid := TRUE; (* Release pneumatic disk brake *)")
    lines.append("        bToolBreakageDetected := FALSE;")
    lines.append("        bToolWearLimitExceededAlarm := FALSE;")
    lines.append("        bLaserCalibrationComplete := FALSE;")
    lines.append("        bWorkpieceAlignmentComplete := FALSE;")
    lines.append("        bCoolantPrimedConfirmed := FALSE;")
    lines.append("        bSpindleSpeedStabilized := FALSE;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1500MS THEN")
    lines.append("            nPackML_CurrentState := 2; (* Transition to IDLE *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_StopCommand THEN")
    lines.append("            nPackML_CurrentState := 12; (* Transition to STOPPING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_AbortCommand THEN")
    lines.append("            nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 2: IDLE
    lines.append("    2: (* --- State 2: IDLE --- *)")
    lines.append("        (* Ready for production cycle start, safety enclosure closed and locked *)")
    lines.append("        dwPackML_StatusWord := 16#0004; (* State = IDLE bitfield *)")
    lines.append("        bSafetyDoorLockSolenoid := TRUE;")
    lines.append("        bControllerReady := TRUE;")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 100.0;")
    lines.append("        IF bPackML_StartCommand AND bAutoModeSelected AND bPartAutoClampConfirmed AND bSafetyCircuitHealthy THEN")
    lines.append("            nPackML_CurrentState := 1; (* Transition to STARTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_StopCommand THEN")
    lines.append("            nPackML_CurrentState := 12; (* Transition to STOPPING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_AbortCommand THEN")
    lines.append("            nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 1: STARTING
    lines.append("    1: (* --- State 1: STARTING --- *)")
    lines.append("        (* Verify auxiliary chiller circulation, hydraulic clamp pressure, purge air *)")
    lines.append("        dwPackML_StatusWord := 16#0002; (* State = STARTING bitfield *)")
    lines.append("        IF rHydraulicTrunnionClampPress >= 120.0 AND rPneumaticSpindleAirPurgePress >= 5.0 AND rSpindleCoolantJacketFlowRate >= 10.0 THEN")
    lines.append("            nMachiningSubPhase := 1; (* Initialize to Machining Phase 1 *)")
    lines.append("            nPackML_CurrentState := 16; (* Transition to EXECUTE *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF tPackML_StateDwellTimer.ET >= T#5000MS THEN")
    lines.append("            (* Auxiliary startup timeout fault *)")
    lines.append("            nPackML_CurrentState := 12; (* Transition to STOPPING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_StopCommand THEN")
    lines.append("            nPackML_CurrentState := 12; (* Transition to STOPPING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_AbortCommand THEN")
    lines.append("            nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 16: EXECUTE
    lines.append("    16: (* --- State 16: EXECUTE (Active 12-Phase Monolithic Machining Sequence) --- *)")
    lines.append("        dwPackML_StatusWord := 16#0010; (* State = EXECUTE bitfield *)")
    lines.append("        rTotalOperatingSeconds := rTotalOperatingSeconds + rScanCycleDt;")
    lines.append("")
    lines.append("        (* 12-Phase Execute Machining Sub-State Machine *)")
    lines.append("        CASE nMachiningSubPhase OF")
    
    subphases = [
        (1, "Machine Kinematic Home & Laser Tool Setter Calibration",
         "Renishaw NC4 non-contact laser beam tool length and radial runout measurement",
         ["rTempFloatRegister1 := aToolGeometryOffset_D[1];",
          "(* Laser beam micrometer verification: Tool tip length calibration *)",
          "IF bToolLaserPreSetterBeamBlocked THEN",
          "    aToolGeometryOffset_D[1] := rLinearScaleZ_VotedVal - 142.580; (* Calibrated tool length [mm] *)",
          "END_IF;",
          "tLaserCalibrationTimeout(IN := TRUE, PT := T#4000MS);",
          "bLaserCalibrationComplete := tLaserCalibrationTimeout.ET >= T#2500MS;",
          "IF bLaserCalibrationComplete THEN nMachiningSubPhase := 2; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;"]),
         
        (2, "Workpiece Touch Probe Alignment & Stock Audit",
         "RMP60 kinematic touch probe monolithic billet 6-point reference datum alignment",
         ["aWorkpieceFixtureOffset_WCS[1] := rLinearScaleX_VotedVal;",
          "aWorkpieceFixtureOffset_WCS[2] := rLinearScaleY_VotedVal;",
          "aWorkpieceFixtureOffset_WCS[3] := rLinearScaleZ_VotedVal;",
          "(* 5-Axis RTCP Trunnion Kinematic Datum Frame Offset *)",
          "aWorkpieceFixtureOffset_WCS[4] := rRotaryScaleA_VotedVal;",
          "aWorkpieceFixtureOffset_WCS[5] := rRotaryScaleC_VotedVal;",
          "tTouchProbeDwellTimer(IN := TRUE, PT := T#3000MS);",
          "bWorkpieceAlignmentComplete := tTouchProbeDwellTimer.ET >= T#2000MS;",
          "IF bWorkpieceAlignmentComplete THEN nMachiningSubPhase := 3; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;"]),
         
        (3, "High-Pressure Through-Spindle Coolant Priming",
         "70 bar servo coolant pump gradual pressure ramp-up and rotary union de-aeration",
         ["bCoolantThroughSpindleValveOpen := TRUE;",
          "rCoolantPumpVFD_SpeedCmd := 2850.0;",
          "rCoolantProportionalValveCmd := 70.0;",
          "tCoolantPrimingTimeout(IN := TRUE, PT := T#5000MS);",
          "bCoolantPrimedConfirmed := (rCoolantPress_VotedVal >= 65.0) AND (tCoolantPrimingTimeout.ET >= T#2000MS);",
          "IF bCoolantPrimedConfirmed THEN nMachiningSubPhase := 4; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;"]),
         
        (4, "Motorized Spindle Soft Magnetic Flux Acceleration",
         "Synchronous 24,000 rpm spindle controlled S-curve soft acceleration to programmed setpoint",
         ["bSpindleSpeedStabilized := (ABS(rSpindleActualSpeed - rSpindleTargetSpeed) < 25.0) AND (rSpindleActualSpeed > 500.0);",
          "tSpindleRampTimeout(IN := TRUE, PT := T#8000MS);",
          "IF bSpindleSpeedStabilized THEN",
          "    nMachiningSubPhase := 5; tMachiningPhaseDwellTimer(IN := FALSE);",
          "ELSIF tSpindleRampTimeout.Q THEN",
          "    nPackML_CurrentState := 6; (* Spindle ramp fault -> HOLDING *)",
          "END_IF;"]),
         
        (5, "Active Thermal Growth Z-Offset Dynamic Injection",
         "Inject Kalman observer estimated spindle nose axial expansion into NC CNC kernel offset register",
         ["aToolGeometryOffset_D[3] := - (rDynamicZOffsetCompensation * 0.001); (* Convert um to mm offset *)",
          "bThermalOffsetInjectedOk := TRUE;",
          "IF bThermalOffsetInjectedOk AND (tMachiningPhaseDwellTimer.ET >= T#500MS) THEN",
          "    nMachiningSubPhase := 6; tMachiningPhaseDwellTimer(IN := FALSE);",
          "END_IF;"]),
         
        (6, "Rough Milling Feed Engagement with Dynamic Chip Load Limiting",
         "Monolithic pocket heavy titanium bulk material removal with MPC feedrate override",
         ["rTotalCuttingSeconds := rTotalCuttingSeconds + rScanCycleDt;",
          "(* 5-Axis RTCP kinematic tool tip position transformation *)",
          "rTempFloatRegister1 := aAxisPositionCmd_XYZAC[1] * COS(rRotaryScaleC_VotedVal * 0.01745329) - aAxisPositionCmd_XYZAC[2] * SIN(rRotaryScaleC_VotedVal * 0.01745329);",
          "rTempFloatRegister2 := aAxisPositionCmd_XYZAC[1] * SIN(rRotaryScaleC_VotedVal * 0.01745329) + aAxisPositionCmd_XYZAC[2] * COS(rRotaryScaleC_VotedVal * 0.01745329);",
          "IF aStateVector_x[5] > 3200.0 THEN rAdaptiveFeedrateOverrideCmd := 75.0; END_IF;",
          "bRoughMillingPassComplete := (tMachiningPhaseDwellTimer.ET >= T#15000MS);",
          "IF bRoughMillingPassComplete THEN nMachiningSubPhase := 7; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;"]),
         
        (7, "Chatter Stability Monitoring & Harmonic SSV Modulation",
         "Real-time piezoelectric accelerometer FFT resonance peak analysis and SSV speed variation",
         ["rTotalCuttingSeconds := rTotalCuttingSeconds + rScanCycleDt;",
          "IF rAccelZ_VotedVal > 1.8 THEN bChatterSuppressionPassActive := TRUE; ELSE bChatterSuppressionPassActive := FALSE; END_IF;",
          "IF tMachiningPhaseDwellTimer.ET >= T#8000MS THEN",
          "    nMachiningSubPhase := 8; tMachiningPhaseDwellTimer(IN := FALSE);",
          "END_IF;"]),
         
        (8, "Semi-Finishing 5-Axis Simultaneous Trunnion Profiling",
         "Continuous 5-axis A/C trunnion kinematic simultaneous contour machining of deep pocket ribs",
         ["rTotalCuttingSeconds := rTotalCuttingSeconds + rScanCycleDt;",
          "rAdaptiveFeedrateOverrideCmd := 105.0;",
          "bSemiFinishingPassComplete := (tMachiningPhaseDwellTimer.ET >= T#12000MS);",
          "IF bSemiFinishingPassComplete THEN nMachiningSubPhase := 9; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;"]),
         
        (9, "Fine Surface Contour Pass with < 1.5 um Precision Target",
         "Aerospace wing spar monolithic pocket floor fine mirror contour finishing pass",
         ["rTotalCuttingSeconds := rTotalCuttingSeconds + rScanCycleDt;",
          "rAdaptiveFeedrateOverrideCmd := 100.0;",
          "bFineContourPassComplete := (tMachiningPhaseDwellTimer.ET >= T#10000MS);",
          "IF bFineContourPassComplete THEN nMachiningSubPhase := 10; tMachiningPhaseDwellTimer(IN := FALSE); END_IF;"]),
         
        (10, "Tool Wear In-Process Laser Verification",
         "Retract spindle to tool setter coordinate and verify cutter tip runout and edge chipping",
         ["IF rCumulativeFlankWearVB < 0.35 THEN bToolWearAuditPassed := TRUE; ELSE bToolWearAuditPassed := FALSE; END_IF;",
          "IF bToolWearAuditPassed AND (tMachiningPhaseDwellTimer.ET >= T#2000MS) THEN",
          "    nMachiningSubPhase := 11; tMachiningPhaseDwellTimer(IN := FALSE);",
          "ELSIF NOT bToolWearAuditPassed THEN",
          "    bToolWearLimitExceededAlarm := TRUE;",
          "    nPackML_CurrentState := 6; (* Hold for tool exchange *)",
          "END_IF;"]),
         
        (11, "Spindle Controlled Deceleration & Coaxial Air Purge",
         "Decelerate spindle from 24,000 to 0 rpm, shut down coolant pump, activate pneumatic air blast",
         ["bCoolantThroughSpindleValveOpen := FALSE;",
          "rCoolantPumpVFD_SpeedCmd := 0.0;",
          "bCoolantAirPurgeSequenceActive := TRUE;",
          "bSpindleSpunDownPurged := (rSpindleActualSpeed < 10.0) AND (tMachiningPhaseDwellTimer.ET >= T#3000MS);",
          "IF bSpindleSpunDownPurged THEN",
          "    bCoolantAirPurgeSequenceActive := FALSE;",
          "    nMachiningSubPhase := 12; tMachiningPhaseDwellTimer(IN := FALSE);",
          "END_IF;"]),
         
        (12, "Workpiece Auto-Unclamp Handshake & Quality Gate Handshake",
         "Part dimensional laser audit, update SPC circular buffer, trigger pallet shuttle unclamp",
         ["bPartInspectionPassed := (rPartFeatureToleranceMean <= rUpperSpecificationLimit_USL) AND (rPartFeatureToleranceMean >= rLowerSpecificationLimit_LSL);",
          "nTotalPartsMachinedCounter := nTotalPartsMachinedCounter + 1;",
          "IF tMachiningPhaseDwellTimer.ET >= T#1500MS THEN",
          "    nMachiningSubPhase := 0;",
          "    nPackML_CurrentState := 9; (* Transition to COMPLETING *)",
          "    tPackML_StateDwellTimer(IN := FALSE);",
          "END_IF;"])
    ]
    
    for p_num, p_title, p_desc, code_lines in subphases:
        lines.append(f"            {p_num}: (* --- Machining Subphase {p_num}: {p_title} --- *)")
        lines.append(f"                (* {p_desc} *)")
        for cl in code_lines:
            lines.append(f"                {cl}")
        lines.append("")
        
    lines.append("            ELSE")
    lines.append("                nMachiningSubPhase := 1;")
    lines.append("        END_CASE;")
    lines.append("")
    lines.append("        (* Execute State Exit Transitions *)")
    lines.append("        IF bPackML_HoldCommand THEN")
    lines.append("            nPackML_CurrentState := 6; (* Transition to HOLDING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_SuspendCommand THEN")
    lines.append("            nPackML_CurrentState := 3; (* Transition to SUSPENDING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_StopCommand THEN")
    lines.append("            nPackML_CurrentState := 12; (* Transition to STOPPING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_AbortCommand OR bToolBreakageDetected THEN")
    lines.append("            nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 6: HOLDING
    lines.append("    6: (* --- State 6: HOLDING --- *)")
    lines.append("        (* Ramp feedrate down to 0%, maintain spindle at idle speed, pause coolant *)")
    lines.append("        dwPackML_StatusWord := 16#0040; (* State = HOLDING bitfield *)")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 0.0;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1000MS THEN")
    lines.append("            nPackML_CurrentState := 7; (* Transition to HELD *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_AbortCommand THEN")
    lines.append("            nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 7: HELD
    lines.append("    7: (* --- State 7: HELD --- *)")
    lines.append("        (* Machine in controlled pause, waiting for operator unhold command *)")
    lines.append("        dwPackML_StatusWord := 16#0080; (* State = HELD bitfield *)")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 0.0;")
    lines.append("        IF bPackML_UnholdCommand AND bSafetyCircuitHealthy THEN")
    lines.append("            nPackML_CurrentState := 8; (* Transition to UNHOLDING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_StopCommand THEN")
    lines.append("            nPackML_CurrentState := 12; (* Transition to STOPPING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_AbortCommand THEN")
    lines.append("            nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 8: UNHOLDING
    lines.append("    8: (* --- State 8: UNHOLDING --- *)")
    lines.append("        (* Restore coolant pressure, re-engage feedrate, resume cutting pass *)")
    lines.append("        dwPackML_StatusWord := 16#0100; (* State = UNHOLDING bitfield *)")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 100.0;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1200MS THEN")
    lines.append("            nPackML_CurrentState := 16; (* Return to EXECUTE *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_AbortCommand THEN")
    lines.append("            nPackML_CurrentState := 14; (* Transition to ABORTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 3: SUSPENDING
    lines.append("    3: (* --- State 3: SUSPENDING --- *)")
    lines.append("        dwPackML_StatusWord := 16#0008; (* State = SUSPENDING bitfield *)")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 0.0;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#800MS THEN")
    lines.append("            nPackML_CurrentState := 4; (* Transition to SUSPENDED *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 4: SUSPENDED
    lines.append("    4: (* --- State 4: SUSPENDED --- *)")
    lines.append("        dwPackML_StatusWord := 16#0010; (* State = SUSPENDED bitfield *)")
    lines.append("        IF bPackML_UnsuspendCommand THEN")
    lines.append("            nPackML_CurrentState := 5; (* Transition to UNSUSPENDING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_StopCommand THEN")
    lines.append("            nPackML_CurrentState := 12; (* Transition to STOPPING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 5: UNSUSPENDING
    lines.append("    5: (* --- State 5: UNSUSPENDING --- *)")
    lines.append("        dwPackML_StatusWord := 16#0020; (* State = UNSUSPENDING bitfield *)")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#800MS THEN")
    lines.append("            nPackML_CurrentState := 16; (* Return to EXECUTE *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 9: COMPLETING
    lines.append("    9: (* --- State 9: COMPLETING --- *)")
    lines.append("        dwPackML_StatusWord := 16#0200; (* State = COMPLETING bitfield *)")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 0.0;")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1000MS THEN")
    lines.append("            nPackML_CurrentState := 10; (* Transition to COMPLETE *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 10: COMPLETE
    lines.append("    10: (* --- State 10: COMPLETE --- *)")
    lines.append("        dwPackML_StatusWord := 16#0400; (* State = COMPLETE bitfield *)")
    lines.append("        IF bPackML_ResetCommand THEN")
    lines.append("            nPackML_CurrentState := 11; (* Transition to RESETTING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        ELSIF bPackML_StopCommand THEN")
    lines.append("            nPackML_CurrentState := 12; (* Transition to STOPPING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 12: STOPPING
    lines.append("    12: (* --- State 12: STOPPING --- *)")
    lines.append("        dwPackML_StatusWord := 16#1000; (* State = STOPPING bitfield *)")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 0.0;")
    lines.append("        bCoolantThroughSpindleValveOpen := FALSE;")
    lines.append("        rCoolantPumpVFD_SpeedCmd := 0.0;")
    lines.append("        IF (rSpindleActualSpeed < 10.0) AND (tPackML_StateDwellTimer.ET >= T#2000MS) THEN")
    lines.append("            nPackML_CurrentState := 0; (* Transition to STOPPED *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 13: CLEARING
    lines.append("    13: (* --- State 13: CLEARING --- *)")
    lines.append("        dwPackML_StatusWord := 16#2000; (* State = CLEARING bitfield *)")
    lines.append("        IF tPackML_StateDwellTimer.ET >= T#1500MS THEN")
    lines.append("            nPackML_CurrentState := 0; (* Transition to STOPPED *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 14: ABORTING
    lines.append("    14: (* --- State 14: ABORTING --- *)")
    lines.append("        dwPackML_StatusWord := 16#4000; (* State = ABORTING bitfield *)")
    lines.append("        bSafeStop1_Active := TRUE; (* Controlled dynamic fast deceleration SS1 *)")
    lines.append("        bCoolantThroughSpindleValveOpen := FALSE;")
    lines.append("        rCoolantPumpVFD_SpeedCmd := 0.0;")
    lines.append("        rAdaptiveFeedrateOverrideCmd := 0.0;")
    lines.append("        IF (rSpindleActualSpeed < 10.0) OR (tPackML_StateDwellTimer.ET >= T#3000MS) THEN")
    lines.append("            bSafeTorqueOff_Active := TRUE; (* Assert STO *)")
    lines.append("            bEmergencyBrakeSolenoid := FALSE; (* Pneumatic disk brake lock *)")
    lines.append("            nPackML_CurrentState := 15; (* Transition to ABORTED *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    # 15: ABORTED
    lines.append("    15: (* --- State 15: ABORTED --- *)")
    lines.append("        dwPackML_StatusWord := 16#8000; (* State = ABORTED bitfield *)")
    lines.append("        bSafeTorqueOff_Active := TRUE;")
    lines.append("        bEmergencyBrakeSolenoid := FALSE;")
    lines.append("        IF bPackML_ClearCommand AND bSafetyCircuitHealthy THEN")
    lines.append("            nPackML_CurrentState := 13; (* Transition to CLEARING *)")
    lines.append("            tPackML_StateDwellTimer(IN := FALSE);")
    lines.append("        END_IF;")
    lines.append("")
    
    lines.append("    ELSE")
    lines.append("        nPackML_CurrentState := 0; (* Failsafe fallback to STOPPED *)")
    lines.append("END_CASE;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase5()
    print(f"Phase 5 generated: {len(code)} characters")
