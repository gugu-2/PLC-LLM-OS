# scratch/align_p8_telemetry.py
"""
Phase 8: 32-Bit Bit-Packed Industrial Telemetry & Real-Time SPC Cpk Capability Engine
System: Automated Automotive 4-Wheel Dynamic Laser Alignment & ADAS Active Calibration Rig
Includes:
- Bitwise packing of 4 x 32-bit Status Words (dwStatusWord1..4)
- Bitwise packing of 8 x 32-bit Alarm Words (dwAlarmWord1..8)
- Real-time rolling Statistical Process Control (SPC) Cpk engine across 6 parameters:
  * Front Total Toe
  * Front Camber
  * Rear Total Toe
  * Vehicle Thrust Angle
  * Radar Boresight Yaw Offset
  * Camera Extrinsic Pitch Offset
- Unrolled Babylonian square root extraction algorithm (10 iterations)
"""

def generate_telemetry():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                                      *)")
    a("(* ==================================================================================================================== *)")
    a("(* Real-time generation of 32-bit packed industrial words conforming to PackML and OMAC telemetric formats,             *)")
    a("(* followed by an unrolled first-principles Statistical Process Control (SPC) Cpk capability engine.                    *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Status Word 1
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* STATUS WORD 1: CELL EXECUTIVE & ACTUATOR STATES                                                                   *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("dwStatusWord1 := 16#0000_0000;")
    a("IF bSystemReady THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0001; END_IF;")
    a("IF bSystemBusy THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0002; END_IF;")
    a("IF bAlignmentInTolerance THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0004; END_IF;")
    a("IF bADASCalibrationPass THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0008; END_IF;")
    a("IF bOverallTestPassed THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0010; END_IF;")
    a("IF bFaultTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0020; END_IF;")
    a("IF bEmergencyStopTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0040; END_IF;")
    a("IF bDegradedSensorModeActive THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0080; END_IF;")
    a("IF bOperatorTieRodAdjustmentReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0100; END_IF;")
    a("IF bOperatorCamberAdjustmentReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0200; END_IF;")
    a("IF bFL_TurntableFloat_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0400; END_IF;")
    a("IF bFR_TurntableFloat_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_0800; END_IF;")
    a("IF bRL_TurntableFloat_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_1000; END_IF;")
    a("IF bRR_TurntableFloat_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_2000; END_IF;")
    a("IF bFL_TurntableLock_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_4000; END_IF;")
    a("IF bFR_TurntableLock_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0000_8000; END_IF;")
    a("IF bRL_TurntableLock_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0001_0000; END_IF;")
    a("IF bRR_TurntableLock_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0002_0000; END_IF;")
    a("IF bSteeringRobotExtend_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0004_0000; END_IF;")
    a("IF bSteeringRobotClamp_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#0008_0000; END_IF;")
    a("IF bGantry_InTargetPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#0010_0000; END_IF;")
    a("IF bRadarTargetSimulator_Enable THEN dwStatusWord1 := dwStatusWord1 OR 16#0020_0000; END_IF;")
    a("IF bCAN_FD_SAS_ZeroCalibReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0040_0000; END_IF;")
    a("IF bCAN_FD_RadarBoresightBurnReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0080_0000; END_IF;")
    a("IF bDoIP_CameraExtrinsicsBurnReq THEN dwStatusWord1 := dwStatusWord1 OR 16#0100_0000; END_IF;")
    a("dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(iCurrentPackMLState AND 16#0F), 28);")
    a("")

    # Status Word 2
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* STATUS WORD 2: SENSOR TRIAD HEALTH & DEGRADED REDUNDANCY FLAGS                                                    *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("dwStatusWord2 := 16#0000_0000;")
    a("IF bTMR_FL_Force_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0001; END_IF;")
    a("IF bTMR_FR_Force_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0002; END_IF;")
    a("IF bTMR_RL_Force_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0004; END_IF;")
    a("IF bTMR_RR_Force_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0008; END_IF;")
    a("IF bTMR_FL_Toe_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0010; END_IF;")
    a("IF bTMR_FR_Toe_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0020; END_IF;")
    a("IF bTMR_RL_Toe_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0040; END_IF;")
    a("IF bTMR_RR_Toe_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0080; END_IF;")
    a("IF bTMR_FL_Camber_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0100; END_IF;")
    a("IF bTMR_FR_Camber_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0200; END_IF;")
    a("IF bTMR_RL_Camber_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0400; END_IF;")
    a("IF bTMR_RR_Camber_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_0800; END_IF;")
    a("IF bTMR_FL_Height_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_1000; END_IF;")
    a("IF bTMR_FR_Height_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_2000; END_IF;")
    a("IF bTMR_RL_Height_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_4000; END_IF;")
    a("IF bTMR_RR_Height_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0000_8000; END_IF;")
    a("IF bTMR_Gantry_X_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0001_0000; END_IF;")
    a("IF bTMR_Gantry_Y_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0002_0000; END_IF;")
    a("IF bTMR_Gantry_Z_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0004_0000; END_IF;")
    a("IF bTMR_Gantry_Yaw_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0008_0000; END_IF;")
    a("IF bTMR_Steer_Degraded_1oo2 THEN dwStatusWord2 := dwStatusWord2 OR 16#0010_0000; END_IF;")
    a("IF bEPS_CAN_CommHealthy THEN dwStatusWord2 := dwStatusWord2 OR 16#0020_0000; END_IF;")
    a("IF bDoIP_SessionActive THEN dwStatusWord2 := dwStatusWord2 OR 16#0040_0000; END_IF;")
    a("IF bRadarECU_FlashUnlocked THEN dwStatusWord2 := dwStatusWord2 OR 16#0080_0000; END_IF;")
    a("IF bCameraECU_FlashUnlocked THEN dwStatusWord2 := dwStatusWord2 OR 16#0100_0000; END_IF;")
    a("")

    # Status Word 3 & 4
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* STATUS WORD 3: CHASSIS GEOMETRY TOLERANCE COMPLIANCE BITS                                                         *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("dwStatusWord3 := 16#0000_0000;")
    a("IF ABS(rFrontTotalToe_PV - rTarget_FrontTotalToe_deg) <= rTolerance_FrontIndividualToe_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0001; END_IF;")
    a("IF ABS(rRearTotalToe_PV - rTarget_RearTotalToe_deg) <= rTolerance_RearIndividualToe_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0002; END_IF;")
    a("IF ABS(rFrontLeftCamber_PV - rTarget_FrontLeftCamber_deg) <= rTolerance_FrontCamber_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0004; END_IF;")
    a("IF ABS(rFrontRightCamber_PV - rTarget_FrontRightCamber_deg) <= rTolerance_FrontCamber_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0008; END_IF;")
    a("IF ABS(rRearLeftCamber_PV - rTarget_RearLeftCamber_deg) <= rTolerance_RearCamber_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0010; END_IF;")
    a("IF ABS(rRearRightCamber_PV - rTarget_RearRightCamber_deg) <= rTolerance_RearCamber_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0020; END_IF;")
    a("IF ABS(rVehicleThrustAngle_PV) <= rMaxPermissibleThrustAngle_deg THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0040; END_IF;")
    a("IF ABS(rFrontAxleRideHeightAvg_mm - rTarget_RideHeightNominal_mm) <= rTolerance_RideHeight_mm THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0080; END_IF;")
    a("IF ABS(rSuspensionCrossLevelDelta_mm) <= 15.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#0000_0100; END_IF;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* STATUS WORD 4: ADAS RADAR & CAMERA ACTIVE CALIBRATION AUDIT FLAGS                                                 *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("dwStatusWord4 := 16#0000_0000;")
    a("IF ABS(rRadarBoresightYawOffset_Cmd) <= rTolerance_RadarBoresight_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0001; END_IF;")
    a("IF ABS(rRadarBoresightPitchOffset_Cmd) <= rTolerance_RadarBoresight_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0002; END_IF;")
    a("IF ABS(rCameraExtrinsicPitch_Cmd) <= rTolerance_CameraExtrinsics_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0004; END_IF;")
    a("IF ABS(rCameraExtrinsicYaw_Cmd) <= rTolerance_CameraExtrinsics_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0008; END_IF;")
    a("IF ABS(rCameraExtrinsicRoll_Cmd) <= rTolerance_CameraExtrinsics_deg THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0010; END_IF;")
    a("IF rCamera_PatternReprojectionError_px <= 0.45 THEN dwStatusWord4 := dwStatusWord4 OR 16#0000_0020; END_IF;")
    a("")

    # Alarm Words 1 to 4: ISA-18.2 Trips
    alarm_tags = [
        "FL_Toe", "FR_Toe", "RL_Toe", "RR_Toe",
        "FL_Camber", "FR_Camber", "RL_Camber", "RR_Camber",
        "ThrustAngle", "ChassisTwist", "RadarBoresight", "CameraPitch",
        "PneumaticSupply", "SteeringTorque"
    ]

    for aw, trip, desc in [(1, "HH", "CRITICAL HIGH-HIGH"), (2, "H", "WARNING HIGH"), (3, "L", "WARNING LOW"), (4, "LL", "CRITICAL LOW-LOW")]:
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* ALARM WORD {aw}: ISA-18.2 {desc} PROCESS PARAMETER TRIPS                                                         *)")
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"dwAlarmWord{aw} := 16#0000_0000;")
        for idx, tag in enumerate(alarm_tags):
            hex_mask = f"16#{1 << idx:08X}"
            # Format hex_mask with underscore
            hex_val = f"16#{hex_mask[3:7]}_{hex_mask[7:11]}"
            a(f"IF bAlarm_{tag}_{trip}_Active THEN dwAlarmWord{aw} := dwAlarmWord{aw} OR {hex_val}; END_IF;")
        a("")

    # Alarm Word 5: Sensor Triad Faults
    a("(* ALARM WORD 5: SENSOR TRIAD CROSS-CHANNEL DISCREPANCY & CRITICAL FAULTS *)")
    a("dwAlarmWord5 := 16#0000_0000;")
    a("IF bTMR_FL_Force_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0001; END_IF;")
    a("IF bTMR_FR_Force_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0002; END_IF;")
    a("IF bTMR_RL_Force_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0004; END_IF;")
    a("IF bTMR_RR_Force_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0008; END_IF;")
    a("IF bTMR_FL_Toe_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0010; END_IF;")
    a("IF bTMR_FR_Toe_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0020; END_IF;")
    a("IF bTMR_RL_Toe_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0040; END_IF;")
    a("IF bTMR_RR_Toe_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0080; END_IF;")
    a("IF bTMR_Gantry_X_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0100; END_IF;")
    a("IF bTMR_Steer_Critical_Fail THEN dwAlarmWord5 := dwAlarmWord5 OR 16#0000_0200; END_IF;")
    a("")

    # Alarm Word 6: Safety SIF Trips
    a("(* ALARM WORD 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INTERLOCK TRIPS *)")
    a("dwAlarmWord6 := 16#0000_0000;")
    a("IF bEmergencyStopTripped THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0001; END_IF;")
    a("IF bEStopChannelDiscrepancyFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0002; END_IF;")
    a("IF bSafetyMatDiscrepancyFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0004; END_IF;")
    a("IF bGantryCollisionDiscrepancyFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0008; END_IF;")
    a("IF bPitLightCurtainDiscrepancyFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0010; END_IF;")
    a("IF bEDM_ContactorWeldedFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#0000_0020; END_IF;")
    a("")

    # Alarm Word 7 & 8: Comms & Actuator Faults
    a("(* ALARM WORD 7: VEHICLE BUS COMMS & ECU FLASHING FAULTS *)")
    a("dwAlarmWord7 := 16#0000_0000;")
    a("IF NOT bEPS_CAN_CommHealthy THEN dwAlarmWord7 := dwAlarmWord7 OR 16#0000_0001; END_IF;")
    a("IF NOT bDoIP_SessionActive THEN dwAlarmWord7 := dwAlarmWord7 OR 16#0000_0002; END_IF;")
    a("")
    a("(* ALARM WORD 8: MACHINE ACTUATOR SERVO POSITIONING & PNEUMATIC SUPPLY TRIPS *)")
    a("dwAlarmWord8 := 16#0000_0000;")
    a("IF rTurntablePneumaticAirSupply_bar < 5.0 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#0000_0001; END_IF;")
    a("")

    # Real-Time SPC Cpk Engine
    a("(* ==================================================================================================================== *)")
    a("(* REAL-TIME STATISTICAL PROCESS CONTROL (SPC) CAPABILITY ENGINE (Cpk / Ppk)                                            *)")
    a("(* ==================================================================================================================== *)")
    a("(* At completion of each certified vehicle cycle (PackML State 15), accumulate statistics for rolling window           *)")
    a("(* process capability estimation: Cpk = min( (USL - mu)/(3*sigma), (mu - LSL)/(3*sigma) )                             *)")
    a("(* ==================================================================================================================== *)")
    a("")

    spc_configs = [
        ("FrontToe", "rFrontTotalToe_PV", "0.160", "0.040"),
        ("FrontCamber", "rFrontLeftCamber_PV", "-0.350", "-0.650"),
        ("RearToe", "rRearTotalToe_PV", "0.220", "0.100"),
        ("ThrustAngle", "rVehicleThrustAngle_PV", "0.050", "-0.050"),
        ("RadarYawOffset", "rRadarBoresightYawOffset_Cmd", "0.100", "-0.100"),
        ("CameraPitchOffset", "rCameraExtrinsicPitch_Cmd", "0.200", "-0.200")
    ]

    for v, pv, usl, lsl in spc_configs:
        a(f"rSPC_USL_{v} := {usl};")
        a(f"rSPC_LSL_{v} := {lsl};")
    a("")

    a("IF (iCurrentPackMLState = 15) AND tonVehicleEgressRollOff.IN AND (NOT tonVehicleEgressRollOff.Q) THEN")
    a("    iSPC_SampleCount := iSPC_SampleCount + 1;")
    a("    IF iSPC_SampleCount > 1000 THEN iSPC_SampleCount := 1000; END_IF;")
    a("")
    for v, pv, usl, lsl in spc_configs:
        a(f"    (* Sample update for parameter {v} *)")
        a(f"    rSPC_Sum_{v} := rSPC_Sum_{v} + {pv};")
        a(f"    rSPC_SumSq_{v} := rSPC_SumSq_{v} + ({pv} * {pv});")
        a(f"    IF iSPC_SampleCount > 1 THEN")
        a(f"        rSPC_Mean_{v} := rSPC_Sum_{v} / DINT_TO_REAL(iSPC_SampleCount);")
        a(f"        rSPC_Variance_{v} := (rSPC_SumSq_{v} - ((rSPC_Sum_{v} * rSPC_Sum_{v}) / DINT_TO_REAL(iSPC_SampleCount))) / DINT_TO_REAL(iSPC_SampleCount - 1);")
        a(f"        IF rSPC_Variance_{v} <= 0.000001 THEN rSPC_Variance_{v} := 0.000001; END_IF;")
        a(f"        (* Babylonian Square Root Extraction (10 Iterations) for Standard Deviation *)")
        a(f"        rSqrtApproximationTerm := rSPC_Variance_{v} * 0.5;")
        for it in range(1, 11):
            a(f"        rSqrtApproximationTerm := 0.5 * (rSqrtApproximationTerm + (rSPC_Variance_{v} / rSqrtApproximationTerm));")
        a(f"        rSPC_StdDev_{v} := rSqrtApproximationTerm;")
        a(f"        rSPC_Cpu_{v} := (rSPC_USL_{v} - rSPC_Mean_{v}) / (3.0 * rSPC_StdDev_{v});")
        a(f"        rSPC_Cpl_{v} := (rSPC_Mean_{v} - rSPC_LSL_{v}) / (3.0 * rSPC_StdDev_{v});")
        a(f"        IF rSPC_Cpu_{v} < rSPC_Cpl_{v} THEN")
        a(f"            rCpk_{v} := rSPC_Cpu_{v};")
        a(f"        ELSE")
        a(f"            rCpk_{v} := rSPC_Cpl_{v};")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a("")
    a("END_IF;")
    a("")
    a("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_telemetry()
    print(f"Generated Telemetry logic: {len(content):,} characters")
