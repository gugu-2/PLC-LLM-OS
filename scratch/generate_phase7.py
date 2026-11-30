# scratch/generate_phase7.py
# 32-Bit Bit-Packed Industrial Telemetry & Status Registers
import sys
import os

def get_phase7_telemetry():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)")
    lines.append("(* Registers: dwStatusWord1..4, dwAlarmWord1..8, Clamp and Pin Bitfield Diagnostic Arrays             *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    lines.append("(* --- Register 1: dwStatusWord1 (Operational State & Production Handshakes) --- *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    lines.append("IF bAutoMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF; (* Bit 0 *)")
    lines.append("IF bManualMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF; (* Bit 1 *)")
    lines.append("IF bStationBusy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF; (* Bit 2 *)")
    lines.append("IF bHemmingCycleComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* Bit 3 *)")
    lines.append("IF bSkidInPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4 *)")
    lines.append("IF bVehicleBodyPresent THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF; (* Bit 5 *)")
    lines.append("IF bAllPinsConfirmedRaised THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF; (* Bit 6 *)")
    lines.append("IF bAllClampsConfirmedClosed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF; (* Bit 7 *)")
    lines.append("IF bPreHemPassDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8 *)")
    lines.append("IF bFinalHemPassDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9 *)")
    lines.append("IF bCoiningPassDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10 *)")
    lines.append("IF bLaserTraceDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF; (* Bit 11 *)")
    lines.append("IF bLaserBrazingEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF; (* Bit 12 *)")
    lines.append("IF bRollerCoolingSolenoid THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF; (* Bit 13 *)")
    lines.append("IF bFlangeHeaterInductionEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF; (* Bit 14 *)")
    lines.append("IF bToolInspectionRequired THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF; (* Bit 15 *)")
    lines.append("dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(iPackML_State_Current AND 16#FF), 16); (* Bits 16..23: PackML State *)")
    lines.append("IF bStationFault THEN dwStatusWord1 := dwStatusWord1 OR 16#01000000; END_IF; (* Bit 24 *)")
    lines.append("")
    lines.append("(* --- Register 2: dwStatusWord2 (TMR Sensor Subsystem Health & Drift Flags) --- *)")
    lines.append("dwStatusWord2 := 16#00000000;")
    lines.append("IF bTMR_Force_Degraded_AB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF; (* Bit 0 *)")
    lines.append("IF bTMR_Force_Degraded_BC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF; (* Bit 1 *)")
    lines.append("IF bTMR_Force_Degraded_CA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF; (* Bit 2 *)")
    lines.append("IF bTMR_Force_Tripped THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF; (* Bit 3 *)")
    lines.append("IF bTMR_TCP_Degraded_AB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF; (* Bit 4 *)")
    lines.append("IF bTMR_TCP_Degraded_BC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF; (* Bit 5 *)")
    lines.append("IF bTMR_TCP_Degraded_CA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF; (* Bit 6 *)")
    lines.append("IF bTMR_TCP_Tripped THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF; (* Bit 7 *)")
    lines.append("IF bTMR_Clamp_Degraded_AB THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF; (* Bit 8 *)")
    lines.append("IF bTMR_Clamp_Degraded_BC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF; (* Bit 9 *)")
    lines.append("IF bTMR_Clamp_Degraded_CA THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF; (* Bit 10 *)")
    lines.append("IF bTMR_Clamp_Tripped THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF; (* Bit 11 *)")
    lines.append("IF bTMR_Laser_Degraded_AB THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF; (* Bit 12 *)")
    lines.append("IF bTMR_Laser_Degraded_BC THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF; (* Bit 13 *)")
    lines.append("IF bTMR_Laser_Degraded_CA THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF; (* Bit 14 *)")
    lines.append("IF bTMR_Laser_Tripped THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF; (* Bit 15 *)")
    lines.append("IF bDriftFault_Force_A THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF; (* Bit 16 *)")
    lines.append("IF bDriftFault_Force_B THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF; (* Bit 17 *)")
    lines.append("IF bDriftFault_Force_C THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF; (* Bit 18 *)")
    lines.append("IF bDriftFault_TCP_A THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF; (* Bit 19 *)")
    lines.append("IF bDriftFault_TCP_B THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF; (* Bit 20 *)")
    lines.append("IF bDriftFault_TCP_C THEN dwStatusWord2 := dwStatusWord2 OR 16#00200000; END_IF; (* Bit 21 *)")
    lines.append("IF bDriftFault_Clamp_A THEN dwStatusWord2 := dwStatusWord2 OR 16#00400000; END_IF; (* Bit 22 *)")
    lines.append("IF bDriftFault_Clamp_B THEN dwStatusWord2 := dwStatusWord2 OR 16#00800000; END_IF; (* Bit 23 *)")
    lines.append("IF bDriftFault_Clamp_C THEN dwStatusWord2 := dwStatusWord2 OR 16#01000000; END_IF; (* Bit 24 *)")
    lines.append("IF bDriftFault_Laser_A THEN dwStatusWord2 := dwStatusWord2 OR 16#02000000; END_IF; (* Bit 25 *)")
    lines.append("IF bDriftFault_Laser_B THEN dwStatusWord2 := dwStatusWord2 OR 16#04000000; END_IF; (* Bit 26 *)")
    lines.append("IF bDriftFault_Laser_C THEN dwStatusWord2 := dwStatusWord2 OR 16#08000000; END_IF; (* Bit 27 *)")
    lines.append("")
    lines.append("(* --- Register 3: dwStatusWord3 (ISO 13849-1 Cat 4 / PL e Functional Safety) --- *)")
    lines.append("dwStatusWord3 := 16#00000000;")
    lines.append("IF bSafetyHealthy_Master THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF; (* Bit 0 *)")
    lines.append("IF bEStopHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF; (* Bit 1 *)")
    lines.append("IF bSafetyGatesHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF; (* Bit 2 *)")
    lines.append("IF bLightCurtainHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF; (* Bit 3 *)")
    lines.append("IF bDumpValveSpoolHealthy THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF; (* Bit 4 *)")
    lines.append("IF bSafetyDumpValve_Energize THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF; (* Bit 5 *)")
    lines.append("IF bRobotA_SafeStop_STO THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF; (* Bit 6 *)")
    lines.append("IF bRobotB_SafeStop_STO THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF; (* Bit 7 *)")
    lines.append("IF bRobotA_SafeOperatingStop_SOS THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF; (* Bit 8 *)")
    lines.append("IF bRobotB_SafeOperatingStop_SOS THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF; (* Bit 9 *)")
    lines.append("IF bSafetyCrossFault_EStop THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF; (* Bit 10 *)")
    lines.append("IF bSafetyCrossFault_Gate THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF; (* Bit 11 *)")
    lines.append("IF bSafetyCrossFault_Curtain THEN dwStatusWord3 := dwStatusWord3 OR 16#00001000; END_IF; (* Bit 12 *)")
    lines.append("IF bDumpValveSpoolStuckFault THEN dwStatusWord3 := dwStatusWord3 OR 16#00002000; END_IF; (* Bit 13 *)")
    lines.append("IF bMutingSensor1 THEN dwStatusWord3 := dwStatusWord3 OR 16#00004000; END_IF; (* Bit 14 *)")
    lines.append("IF bMutingSensor2 THEN dwStatusWord3 := dwStatusWord3 OR 16#00008000; END_IF; (* Bit 15 *)")
    lines.append("")
    lines.append("(* --- Register 4: dwStatusWord4 (Finished BIW Geometrical Quality Gate) --- *)")
    lines.append("dwStatusWord4 := 16#00000000;")
    lines.append("IF bPartQualityPass THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF; (* Bit 0 *)")
    lines.append("IF (rQuality_FlushnessDeviation_mm <= 0.350) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF; (* Bit 1 *)")
    lines.append("IF (rQuality_WrinklingWavinessIndex <= 0.085) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF; (* Bit 2 *)")
    lines.append("IF (rQuality_SeamLaserGap_mm <= 0.350) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF; (* Bit 3 *)")
    lines.append("IF (rQuality_CoiningDepth_mm >= 0.350) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Bit 4 *)")
    lines.append("")

    alarm_tags = [
        "RollerForce", "FlangeRollIn", "RobotTrackingLag", "ClampPressure",
        "SpindleVibration", "SheetThickness", "LaserBrazingGap", "PiezoTemperature",
        "RobotA_Current", "RobotB_Current"
    ]

    # dwAlarmWord1: HH Trips
    lines.append("(* --- Register 5: dwAlarmWord1 (ISA-18.2 Critical Emergency & High-High Trips) --- *)")
    lines.append("dwAlarmWord1 := 16#00000000;")
    for idx, tag in enumerate(alarm_tags):
        lines.append(f"IF bTrip_HH_{tag} THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, {idx}); END_IF; (* Bit {idx}: HH {tag} *)")
    lines.append("")

    # dwAlarmWord2: H Warnings
    lines.append("(* --- Register 6: dwAlarmWord2 (ISA-18.2 High Process Boundary Warnings) --- *)")
    lines.append("dwAlarmWord2 := 16#00000000;")
    for idx, tag in enumerate(alarm_tags):
        lines.append(f"IF bTrip_H_{tag} THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, {idx}); END_IF; (* Bit {idx}: H {tag} *)")
    lines.append("")

    # dwAlarmWord3: L Warnings
    lines.append("(* --- Register 7: dwAlarmWord3 (ISA-18.2 Low Process Boundary Warnings) --- *)")
    lines.append("dwAlarmWord3 := 16#00000000;")
    for idx, tag in enumerate(alarm_tags):
        lines.append(f"IF bTrip_L_{tag} THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, {idx}); END_IF; (* Bit {idx}: L {tag} *)")
    lines.append("")

    # dwAlarmWord4: LL Trips
    lines.append("(* --- Register 8: dwAlarmWord4 (ISA-18.2 Low-Low Critical Process Trips) --- *)")
    lines.append("dwAlarmWord4 := 16#00000000;")
    for idx, tag in enumerate(alarm_tags):
        lines.append(f"IF bTrip_LL_{tag} THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, {idx}); END_IF; (* Bit {idx}: LL {tag} *)")
    lines.append("")

    # dwAlarmWord5: Priority Escalations
    lines.append("(* --- Register 9: dwAlarmWord5 (ISA-18.2 Priority Escalation Flags) --- *)")
    lines.append("dwAlarmWord5 := 16#00000000;")
    for idx, tag in enumerate(alarm_tags):
        lines.append(f"IF bEscalated_{tag} THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, {idx}); END_IF; (* Bit {idx}: Escalated {tag} *)")
    lines.append("")

    # dwAlarmWord6: ISO 13849-1 Safety Fault Register
    lines.append("(* --- Register 10: dwAlarmWord6 (ISO 13849-1 Hardware Safety Faults) --- *)")
    lines.append("dwAlarmWord6 := 16#00000000;")
    lines.append("IF bSafetyCrossFault_EStop THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;")
    lines.append("IF bSafetyCrossFault_Gate THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;")
    lines.append("IF bSafetyCrossFault_Curtain THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;")
    lines.append("IF bDumpValveSpoolStuckFault THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;")
    lines.append("")

    # dwAlarmWord7: 32 Clamp Travel Faults
    lines.append("(* --- Register 11: dwAlarmWord7 (32 Pneumatic Geo-Clamp Actuation Faults) --- *)")
    lines.append("dwAlarmWord7 := 16#00000000;")
    for i in range(1, 33):
        lines.append(f"IF bClampExtendFault_{i:02d} OR bClampRetractFault_{i:02d} THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(DWORD#1, {i-1}); END_IF;")
    lines.append("")

    # dwAlarmWord8: 8 Pin Travel Faults & Tool Calibration
    lines.append("(* --- Register 12: dwAlarmWord8 (8 Pin Faults & Tool Calibration) --- *)")
    lines.append("dwAlarmWord8 := 16#00000000;")
    for i in range(1, 9):
        lines.append(f"IF bPinLiftFault_{i:02d} OR bPinRetractFault_{i:02d} THEN dwAlarmWord8 := dwAlarmWord8 OR SHL(DWORD#1, {i-1}); END_IF;")
    lines.append("IF bToolInspectionRequired THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; END_IF;")
    lines.append("")

    # Bit-packed clamp sensor arrays
    lines.append("(* --- 32-Bit Word Packing for 32 Clamps Position Feedback Arrays --- *)")
    lines.append("dwClampClosedWord_1_32 := 16#00000000;")
    lines.append("dwClampOpenedWord_1_32 := 16#00000000;")
    lines.append("dwClampFaultWord_1_32 := 16#00000000;")
    for i in range(1, 33):
        lines.append(f"IF bClampClosedSensor_{i:02d} THEN dwClampClosedWord_1_32 := dwClampClosedWord_1_32 OR SHL(DWORD#1, {i-1}); END_IF;")
        lines.append(f"IF bClampOpenedSensor_{i:02d} THEN dwClampOpenedWord_1_32 := dwClampOpenedWord_1_32 OR SHL(DWORD#1, {i-1}); END_IF;")
        lines.append(f"IF bClampExtendFault_{i:02d} THEN dwClampFaultWord_1_32 := dwClampFaultWord_1_32 OR SHL(DWORD#1, {i-1}); END_IF;")
    lines.append("")

    # Bit-packed pin sensor arrays
    lines.append("(* --- 8-Bit Word Packing for 8 Locating Pins Position Feedback Arrays --- *)")
    lines.append("dwPinRaisedWord_1_8 := 16#00000000;")
    lines.append("dwPinLoweredWord_1_8 := 16#00000000;")
    lines.append("dwPinFaultWord_1_8 := 16#00000000;")
    for i in range(1, 9):
        lines.append(f"IF bPinRaisedSensor_{i:02d} THEN dwPinRaisedWord_1_8 := dwPinRaisedWord_1_8 OR SHL(DWORD#1, {i-1}); END_IF;")
        lines.append(f"IF bPinLoweredSensor_{i:02d} THEN dwPinLoweredWord_1_8 := dwPinLoweredWord_1_8 OR SHL(DWORD#1, {i-1}); END_IF;")
        lines.append(f"IF bPinLiftFault_{i:02d} THEN dwPinFaultWord_1_8 := dwPinFaultWord_1_8 OR SHL(DWORD#1, {i-1}); END_IF;")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)

print("Phase 7 generator ready.")
