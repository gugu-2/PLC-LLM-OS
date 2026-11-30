# scratch/coldmill_p5_fsm.py
"""
Phase 5: 16-Stage Deterministic Production PackML Finite State Machine
System: 4-High Single-Stand Cold Reversing Rolling Mill
States:
   1: STOPPED
   2: STARTING
   3: ZERO_TARE_CALIBRATION
   4: STANDBY_THREADING
   5: ENTRY_THREADING_CREEP
   6: ROLL_BITE_NIP
   7: EXIT_MANDREL_WRAP
   8: TENSION_PRELOAD
   9: ACCELERATION_RAMP
  10: FORWARD_ROLLING_STEADY
  11: DECELERATION_NEAR_TAIL
  12: TAIL_OUT_STOP
  13: REVERSAL_SETUP
  14: REVERSE_ROLLING_PASS
  15: FINAL_UNCOIL_OUTFEED
  16: EMERGENCY_ROLL_DUMP
Includes 64-Zone Coolant Header Thermal Crown & Flatness Spray PWM Loop
"""

def generate_fsm():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* === PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE               === *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    lines.append("(* Update Active State Dwell Timer *)")
    lines.append("rPackML_StateDwellTime_s := rPackML_StateDwellTime_s + rCycleTimeSec;")
    lines.append("")

    lines.append("(* PackML 16-State Deterministic Execution Engine *)")
    lines.append("CASE nPackML_State OF")

    # State 1: STOPPED
    lines.append("    1: (* STOPPED *)")
    lines.append("        sPackML_StateName := 'STOPPED';")
    lines.append("        bMillReady := FALSE;")
    lines.append("        bMillRollingActive := FALSE;")
    lines.append("        bMillAccelerating := FALSE;")
    lines.append("        bMillAtOperatingSpeed := FALSE;")
    lines.append("        bMillDecelerating := FALSE;")
    lines.append("        bMillReversingSequence := FALSE;")
    lines.append("        rMainDriveSpeedRef_mpm := 0.0;")
    lines.append("        rEntryReelSpeedRef_rpm := 0.0;")
    lines.append("        rExitReelSpeedRef_rpm := 0.0;")
    lines.append("        IF bExecute AND (NOT bMillFaultTrip) AND bSafetyGateClosed_ChA AND bEStopHealthy_ChA THEN")
    lines.append("            nPackML_State := 2; (* STARTING *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 2: STARTING
    lines.append("    2: (* STARTING *)")
    lines.append("        sPackML_StateName := 'STARTING';")
    lines.append("        (* Verify Auxiliaries: Hydraulic pressure >= 240 bar, Morgoil bearings pressurized *)")
    lines.append("        IF bHydraulicPressureSwitchOK AND bCoolantFlowSwitchOK AND bLubricationBearingPressureOK THEN")
    lines.append("            bMillReady := TRUE;")
    lines.append("            IF bCmdZeroMillStand THEN")
    lines.append("                nPackML_State := 3; (* ZERO_TARE_CALIBRATION *)")
    lines.append("                rPackML_StateDwellTime_s := 0.0;")
    lines.append("            ELSIF bCmdThreadStrip THEN")
    lines.append("                nPackML_State := 4; (* STANDBY_THREADING *)")
    lines.append("                rPackML_StateDwellTime_s := 0.0;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")

    # State 3: ZERO_TARE_CALIBRATION
    lines.append("    3: (* ZERO_TARE_CALIBRATION *)")
    lines.append("        sPackML_StateName := 'ZERO_TARE_CALIBRATION';")
    lines.append("        rMainDriveSpeedRef_mpm := 5.0; (* Kiss roll kiss rotation at 5 m/min *)")
    lines.append("        (* Ramp cylinders until kiss load reaches 2.50 MN *)")
    lines.append("        IF rVoted_RollingForce_Total_MN < 2.50 THEN")
    lines.append("            rServoValveFlow_WS_lpm := 8.0;")
    lines.append("            rServoValveFlow_DS_lpm := 8.0;")
    lines.append("        ELSE")
    lines.append("            rServoValveFlow_WS_lpm := 0.0;")
    lines.append("            rServoValveFlow_DS_lpm := 0.0;")
    lines.append("            rPackML_TareCalibrationTimer_s := rPackML_TareCalibrationTimer_s + rCycleTimeSec;")
    lines.append("            IF rPackML_TareCalibrationTimer_s >= 2.0 THEN")
    lines.append("                (* Zero Tare Complete: Open Gap to 4.00 mm Threading Height *)")
    lines.append("                rPackML_TareCalibrationTimer_s := 0.0;")
    lines.append("                nPackML_State := 4; (* STANDBY_THREADING *)")
    lines.append("                rPackML_StateDwellTime_s := 0.0;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")

    # State 4: STANDBY_THREADING
    lines.append("    4: (* STANDBY_THREADING *)")
    lines.append("        sPackML_StateName := 'STANDBY_THREADING';")
    lines.append("        rMainDriveSpeedRef_mpm := 0.0;")
    lines.append("        IF bCmdThreadStrip THEN")
    lines.append("            nPackML_State := 5; (* ENTRY_THREADING_CREEP *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 5: ENTRY_THREADING_CREEP
    lines.append("    5: (* ENTRY_THREADING_CREEP *)")
    lines.append("        sPackML_StateName := 'ENTRY_THREADING_CREEP';")
    lines.append("        rMainDriveSpeedRef_mpm := 15.0; (* 15 m/min creep speed *)")
    lines.append("        rEntryReelSpeedRef_rpm := 20.0;")
    lines.append("        rExitReelSpeedRef_rpm := 0.0;")
    lines.append("        (* Detect Strip Nose in Roll Bite via Load Cell Jump > 0.5 MN *)")
    lines.append("        IF rVoted_RollingForce_Total_MN >= 0.50 THEN")
    lines.append("            nPackML_State := 6; (* ROLL_BITE_NIP *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 6: ROLL_BITE_NIP
    lines.append("    6: (* ROLL_BITE_NIP *)")
    lines.append("        sPackML_StateName := 'ROLL_BITE_NIP';")
    lines.append("        rMainDriveSpeedRef_mpm := 15.0;")
    lines.append("        (* Wait for Strip Nose to reach Exit Tension Reel Mandrel (Dwell 3.5 s) *)")
    lines.append("        IF rPackML_StateDwellTime_s >= 3.5 THEN")
    lines.append("            nPackML_State := 7; (* EXIT_MANDREL_WRAP *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 7: EXIT_MANDREL_WRAP
    lines.append("    7: (* EXIT_MANDREL_WRAP *)")
    lines.append("        sPackML_StateName := 'EXIT_MANDREL_WRAP';")
    lines.append("        rMainDriveSpeedRef_mpm := 10.0;")
    lines.append("        rExitReelSpeedRef_rpm := 12.0;")
    lines.append("        (* Dwell for 3 Mandrel Wraps and Gripper Locking (4.0 s) *)")
    lines.append("        IF rPackML_StateDwellTime_s >= 4.0 THEN")
    lines.append("            nPackML_State := 8; (* TENSION_PRELOAD *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 8: TENSION_PRELOAD
    lines.append("    8: (* TENSION_PRELOAD *)")
    lines.append("        sPackML_StateName := 'TENSION_PRELOAD';")
    lines.append("        rMainDriveSpeedRef_mpm := 0.0;")
    lines.append("        (* Pre-load Tension Reels to 100 kN *)")
    lines.append("        IF (rVoted_TensionEntry_kN >= 90.0) AND (rVoted_TensionExit_kN >= 90.0) THEN")
    lines.append("            bPackML_TensionEstablished := TRUE;")
    lines.append("            IF bCmdStartRolling THEN")
    lines.append("                nPackML_State := 9; (* ACCELERATION_RAMP *)")
    lines.append("                rPackML_StateDwellTime_s := 0.0;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")

    # State 9: ACCELERATION_RAMP
    lines.append("    9: (* ACCELERATION_RAMP *)")
    lines.append("        sPackML_StateName := 'ACCELERATION_RAMP';")
    lines.append("        bMillRollingActive := TRUE;")
    lines.append("        bMillAccelerating := TRUE;")
    lines.append("        (* Ramp Speed up at 25 m/min/s towards target *)")
    lines.append("        rMainDriveSpeedRef_mpm := MIN(rSetStripVelocity_mpm, rMainDriveSpeedRef_mpm + 25.0 * rCycleTimeSec);")
    lines.append("        IF rMainDriveSpeedRef_mpm >= (rSetStripVelocity_mpm - 5.0) THEN")
    lines.append("            bMillAccelerating := FALSE;")
    lines.append("            bMillAtOperatingSpeed := TRUE;")
    lines.append("            nPackML_State := 10; (* FORWARD_ROLLING_STEADY *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 10: FORWARD_ROLLING_STEADY
    lines.append("    10: (* FORWARD_ROLLING_STEADY *)")
    lines.append("        sPackML_StateName := 'FORWARD_ROLLING_STEADY';")
    lines.append("        bMillRollingActive := TRUE;")
    lines.append("        bMillAtOperatingSpeed := TRUE;")
    lines.append("        rMainDriveSpeedRef_mpm := rSetStripVelocity_mpm;")
    lines.append("        IF bCmdStopRolling OR bCmdFastStop THEN")
    lines.append("            nPackML_State := 11; (* DECELERATION_NEAR_TAIL *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 11: DECELERATION_NEAR_TAIL
    lines.append("    11: (* DECELERATION_NEAR_TAIL *)")
    lines.append("        sPackML_StateName := 'DECELERATION_NEAR_TAIL';")
    lines.append("        bMillAtOperatingSpeed := FALSE;")
    lines.append("        bMillDecelerating := TRUE;")
    lines.append("        (* Decelerate Stand at 35 m/min/s down to 30 m/min creep *)")
    lines.append("        rMainDriveSpeedRef_mpm := MAX(30.0, rMainDriveSpeedRef_mpm - 35.0 * rCycleTimeSec);")
    lines.append("        IF rMainDriveSpeedRef_mpm <= 35.0 THEN")
    lines.append("            bMillDecelerating := FALSE;")
    lines.append("            nPackML_State := 12; (* TAIL_OUT_STOP *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 12: TAIL_OUT_STOP
    lines.append("    12: (* TAIL_OUT_STOP *)")
    lines.append("        sPackML_StateName := 'TAIL_OUT_STOP';")
    lines.append("        rMainDriveSpeedRef_mpm := 0.0;")
    lines.append("        bMillRollingActive := FALSE;")
    lines.append("        IF rPackML_StateDwellTime_s >= 2.0 THEN")
    lines.append("            IF bCmdReversePass AND (nRollingPassNumber < 5) THEN")
    lines.append("                nPackML_State := 13; (* REVERSAL_SETUP *)")
    lines.append("                rPackML_StateDwellTime_s := 0.0;")
    lines.append("            ELSE")
    lines.append("                nPackML_State := 15; (* FINAL_UNCOIL_OUTFEED *)")
    lines.append("                rPackML_StateDwellTime_s := 0.0;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")

    # State 13: REVERSAL_SETUP
    lines.append("    13: (* REVERSAL_SETUP *)")
    lines.append("        sPackML_StateName := 'REVERSAL_SETUP';")
    lines.append("        bMillReversingSequence := TRUE;")
    lines.append("        bPassDirectionForward := NOT bPassDirectionForward;")
    lines.append("        nRollingPassNumber := nRollingPassNumber + 1;")
    lines.append("        (* Swap Entry and Exit Targets for Reversal *)")
    lines.append("        rMathTemp1 := rSetTensionEntry_kN;")
    lines.append("        rSetTensionEntry_kN := rSetTensionExit_kN;")
    lines.append("        rSetTensionExit_kN := rMathTemp1;")
    lines.append("        IF rPackML_StateDwellTime_s >= 3.0 THEN")
    lines.append("            bMillReversingSequence := FALSE;")
    lines.append("            nPackML_State := 14; (* REVERSE_ROLLING_PASS *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 14: REVERSE_ROLLING_PASS
    lines.append("    14: (* REVERSE_ROLLING_PASS *)")
    lines.append("        sPackML_StateName := 'REVERSE_ROLLING_PASS';")
    lines.append("        bMillRollingActive := TRUE;")
    lines.append("        rMainDriveSpeedRef_mpm := -1.0 * rSetStripVelocity_mpm; (* Reverse Stand Rotation *)")
    lines.append("        IF bCmdStopRolling THEN")
    lines.append("            nPackML_State := 11; (* DECELERATION_NEAR_TAIL *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 15: FINAL_UNCOIL_OUTFEED
    lines.append("    15: (* FINAL_UNCOIL_OUTFEED *)")
    lines.append("        sPackML_StateName := 'FINAL_UNCOIL_OUTFEED';")
    lines.append("        rMainDriveSpeedRef_mpm := 0.0;")
    lines.append("        bMillRollingActive := FALSE;")
    lines.append("        IF rPackML_StateDwellTime_s >= 5.0 THEN")
    lines.append("            nPackML_State := 1; (* STOPPED *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")

    # State 16: EMERGENCY_ROLL_DUMP
    lines.append("    16: (* EMERGENCY_ROLL_DUMP *)")
    lines.append("        sPackML_StateName := 'EMERGENCY_ROLL_DUMP';")
    lines.append("        bMillRollingActive := FALSE;")
    lines.append("        bSafetyDumpActive := TRUE;")
    lines.append("        rMainDriveSpeedRef_mpm := 0.0;")
    lines.append("        rEntryReelTorqueRef_kNm := 0.0;")
    lines.append("        rExitReelTorqueRef_kNm := 0.0;")
    lines.append("        rServoValveFlow_WS_lpm := -120.0; (* Fast Open Gap *)")
    lines.append("        rServoValveFlow_DS_lpm := -120.0;")
    lines.append("        IF bReset THEN")
    lines.append("            bSafetyDumpActive := FALSE;")
    lines.append("            bMillFaultTrip := FALSE;")
    lines.append("            nPackML_State := 1; (* STOPPED *)")
    lines.append("            rPackML_StateDwellTime_s := 0.0;")
    lines.append("        END_IF;")
    lines.append("END_CASE;")
    lines.append("")

    # 64-Zone Coolant Spray Header Dynamic Shape Control
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 64-ZONE COOLANT SPRAY HEADER DYNAMIC THERMAL CROWN & SHAPE REGULATION                    *)")
    lines.append("(* Localized emulsion spray PWM duty cycle modulation (0 to 100%) across strip width        *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("IF bCmdEnableShapeControl AND bMillRollingActive THEN")
    for i in range(1, 65):
        lines.append(f"    (* Zone {i:02d} Thermal & Flatness Error Compensation *)")
        lines.append(f"    rMathTemp1 := rFlatness_Profile_Z{i:02d} * 1.8 + rObs_WorkRollThermalCrown_um * 0.45;")
        lines.append(f"    rCoolantPID_Integrator_Z{i:02d} := LIMIT(-25.0, rCoolantPID_Integrator_Z{i:02d} + rMathTemp1 * rCycleTimeSec * 0.05, 25.0);")
        lines.append(f"    rMathTemp2 := 45.0 + rMathTemp1 * 0.85 + rCoolantPID_Integrator_Z{i:02d};")
        lines.append(f"    rCoolantSprayPWM_Zone{i:02d}_pct := LIMIT(10.0, rMathTemp2, 100.0);")
    lines.append("ELSE")
    for i in range(1, 65):
        lines.append(f"    rCoolantSprayPWM_Zone{i:02d}_pct := 20.0; (* 20% baseline cooling *)")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_fsm()
    print(f"Phase 5 Generated Characters: {len(code):,}")
