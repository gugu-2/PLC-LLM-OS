# -*- coding: utf-8 -*-
"""
gen_phase9_telemetry.py - Phase 9: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics,
Actuator Mapping, Cycle Counters, and Function Block Closing Declaration.
"""

def generate_phase9_telemetry():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 9: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ACTUATOR MAPPING === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   High-Density 32-Bit Industrial Telemetry & Fieldbus Gateway Mapping:")
    lines.append("   Registers:")
    lines.append("     - dwStatusRegister1: Master Cell Operational Status (PackML state, process flags, cycle state)")
    lines.append("     - dwStatusRegister2: Cyber-Physical Subsystem & TMR Sensor Triad Health Diagnostics")
    lines.append("     - dwAlarmRegister1: ANSI/ISA-18.2 Process Alarms 1 to 16 trip status")
    lines.append("     - dwAlarmRegister2: ANSI/ISA-18.2 Process Alarms 17 to 24 trip & unack status")
    lines.append("     - dwDiagnosticSafetyRegister: ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Status")
    lines.append("*)")
    lines.append("")

    # Status Register 1
    lines.append("(* --- Pack 32-Bit Operational Status Register 1 (dwStatusRegister1) --- *)")
    lines.append("dwStatusRegister1 := 16#00000000;")
    status1_bits = [
        (0, "bSystemReady"),
        (1, "bSystemActive"),
        (2, "bSystemFaultActive"),
        (3, "bSystemWarningActive"),
        (4, "bLaserEmissionEnableCmd"),
        (5, "bLaserSafetyShutterOpenCmd"),
        (6, "(bLaserShutterOpenedFeedbackChA AND bLaserShutterOpenedFeedbackChB)"),
        (7, "bLaserAimingBeamEnableCmd"),
        (8, "bWobbleGeneratorActive"),
        (9, "bSeamTrackingVisionReady"),
        (10, "bSeamTrackingLocked"),
        (11, "bFixtureClampSolenoidEnergized"),
        (12, "(bFixtureAllClampsClosedChA AND bFixtureAllClampsClosedChB)"),
        (13, "bCrossjetAirKnifeSolenoidCmd"),
        (14, "bShieldingGasSupplySolenoidCmd"),
        (15, "bCycleCompleteSignal"),
        (25, "bManualModeSelect"),
        (26, "bDryRunModeSelect"),
        (27, "bSPC_ProcessCapabilityAlert"),
        (28, "bSPC_WesternElectricViolation"),
        (29, "bSafetyCircuitArmed"),
        (30, "bSafetySystemHealthy"),
        (31, "(nCycleLoopCounter MOD 2 = 0)") # Heartbeat
    ]
    for bit_idx, cond in status1_bits:
        lines.append(f"IF {cond} THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwStatusRegister1 := dwStatusRegister1 OR DWORD#{hex_mask};")
        lines.append("END_IF;")

    # Pack PackML state into bits 16..20 (5 bits)
    lines.append("(* Pack 5-bit PackML State Index into bits 16..20 *)")
    lines.append("dwStatusRegister1 := dwStatusRegister1 OR SHL(DINT_TO_DWORD(nPackMLStateCurrent AND 16#1F), 16);")
    lines.append("(* Pack 4-bit Step Index into bits 21..24 *)")
    lines.append("dwStatusRegister1 := dwStatusRegister1 OR SHL(DINT_TO_DWORD(nActiveStepInState AND 16#0F), 21);")
    lines.append("")

    # Status Register 2: Subsystem & TMR Health
    lines.append("(* --- Pack 32-Bit Subsystem Health Register 2 (dwStatusRegister2) --- *)")
    lines.append("dwStatusRegister2 := 16#00000000;")
    status2_bits = [
        (0, "bTMR_Triad1_DegradedMode"),
        (1, "bTMR1_ChannelAFault"),
        (2, "bTMR1_ChannelBFault"),
        (3, "bTMR1_ChannelCFault"),
        (4, "bTMR_Triad2_DegradedMode"),
        (5, "bTMR2_ChannelAFault"),
        (6, "bTMR2_ChannelBFault"),
        (7, "bTMR2_ChannelCFault"),
        (8, "bTMR_Triad3_DegradedMode"),
        (9, "bTMR3_ChannelAFault"),
        (10, "bTMR3_ChannelBFault"),
        (11, "bTMR3_ChannelCFault"),
        (12, "bTMR_Triad4_DegradedMode"),
        (13, "bTMR4_ChannelAFault"),
        (14, "bTMR4_ChannelBFault"),
        (15, "bTMR4_ChannelCFault"),
        (16, "bTMR_DiscrepancyTripActive"),
        (17, "bLaserPowerSupplyReady"),
        (18, "bGalvoXServoReady"),
        (19, "bGalvoYServoReady"),
        (20, "bGalvoZServoReady"),
        (21, "bChillerCoolantLoopBoosterPumpCmd"),
        (22, "bFumeExtractionDuctDamperCmd"),
        (23, "bStateSpaceInitialized"),
        (24, "bSPC_BufferFilled")
    ]
    for bit_idx, cond in status2_bits:
        lines.append(f"IF {cond} THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwStatusRegister2 := dwStatusRegister2 OR DWORD#{hex_mask};")
        lines.append("END_IF;")
    # Pack Recipe ID in bits 25..31 (7 bits)
    lines.append("(* Pack Recipe ID into bits 25..31 *)")
    lines.append("dwStatusRegister2 := dwStatusRegister2 OR SHL(DINT_TO_DWORD(nRecipeID AND 16#7F), 25);")
    lines.append("")

    # Alarm Register 1 (Alarms 1 to 16)
    lines.append("(* --- Pack 32-Bit Alarm Register 1: Alarms 01 to 16 (dwAlarmRegister1) --- *)")
    lines.append("dwAlarmRegister1 := 16#00000000;")
    for aid in range(1, 17):
        bit_idx = aid - 1
        lines.append(f"IF bAlarm_{aid:02d}_TripLatched THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#{hex_mask};")
        lines.append("END_IF;")
    lines.append("")

    # Alarm Register 2 (Alarms 17 to 24 + Unack bits)
    lines.append("(* --- Pack 32-Bit Alarm Register 2: Alarms 17 to 24 & Unack Status (dwAlarmRegister2) --- *)")
    lines.append("dwAlarmRegister2 := 16#00000000;")
    for aid in range(17, 25):
        bit_idx = aid - 17
        lines.append(f"IF bAlarm_{aid:02d}_TripLatched THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#{hex_mask};")
        lines.append("END_IF;")
    for aid in range(1, 17):
        bit_idx = aid + 7 # bits 8..23 hold unack flags
        lines.append(f"IF bAlarm_{aid:02d}_Unack THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#{hex_mask};")
        lines.append("END_IF;")
    lines.append("")

    # Diagnostic Safety Register
    lines.append("(* --- Pack 32-Bit Safety Diagnostic Register (dwDiagnosticSafetyRegister) --- *)")
    lines.append("dwDiagnosticSafetyRegister := 16#00000000;")
    safety_diag_bits = [
        (0, "bSafetyGateClosedInterlockChA"),
        (1, "bSafetyGateClosedInterlockChB"),
        (2, "bSafetyLightCurtainClearChA"),
        (3, "bSafetyLightCurtainClearChB"),
        (4, "bLaserActiveGuardWallHealthyChA"),
        (5, "bLaserActiveGuardWallHealthyChB"),
        (6, "bSafetyPneumaticDumpValveFeedbackChA"),
        (7, "bSafetyPneumaticDumpValveFeedbackChB"),
        (8, "bSafetyContactorFeedbackChA"),
        (9, "bSafetyContactorFeedbackChB"),
        (10, "bLaserShutterOpenedFeedbackChA"),
        (11, "bLaserShutterOpenedFeedbackChB"),
        (12, "bLaserShutterClosedFeedbackChA"),
        (13, "bLaserShutterClosedFeedbackChB"),
        (14, "bSafetyDiscrepancyError"),
        (15, "bSafetyCircuitArmed"),
        (16, "bSafetySystemHealthy"),
        (17, "bSafetyTorqueOff_STO_Active"),
        (18, "bLaserSafetyInterlockTripped"),
        (19, "bEmergencyStopCmd")
    ]
    for bit_idx, cond in safety_diag_bits:
        lines.append(f"IF {cond} THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#{hex_mask};")
        lines.append("END_IF;")
    lines.append("")

    # Master loop housekeeping
    lines.append("(* Step 3: Increment scan loop counter and continuous system execution timer *)")
    lines.append("nCycleLoopCounter := nCycleLoopCounter + 1;")
    lines.append("tCurrentSystemTime := tCurrentSystemTime + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
    lines.append("")

    # Closing Function Block declaration
    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    p9 = generate_phase9_telemetry()
    print(f"Phase 9 Telemetry generated: {len(p9):,} characters.")
