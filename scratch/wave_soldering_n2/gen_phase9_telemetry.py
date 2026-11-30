# -*- coding: utf-8 -*-
"""
gen_phase9_telemetry.py - Phase 9: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics,
Fieldbus Gateway Registers, and Function Block Closing Declaration.
"""

def generate_phase9_telemetry():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Industrial Ethernet Fieldbus Gateway Register Mapping (PROFINET / EtherCAT / Modbus TCP):")
    lines.append("   - dwStatusWord01: Master Machine Status, PackML State, and Operational Phase Flags")
    lines.append("   - dwStatusWord02: Subsystem Enablers, Interlock Feedbacks, and Hardware Photocell Status")
    lines.append("   - dwDiagnosticWord: 2oo3 TMR Triad Degradation Flags, Individual Sensor Channel Faults")
    lines.append("*)")
    lines.append("")

    lines.append("(* Step 9.1: Pack 32-bit Machine Status Word 1 (dwStatusWord01) *)")
    lines.append("dwStatusWord01 := 16#00000000;")
    status1_bits = [
        (0, "bSystemReady"),
        (1, "bSystemActive"),
        (2, "bSystemFaulted"),
        (3, "bSystemWarning"),
        (4, "bSafetySystemCircuitHealthy"),
        (5, "bSolderPotThermalReady"),
        (6, "bPreheatZonesThermalReady"),
        (7, "bN2OxygenBoundaryReady"),
        (8, "bDualWavePumpsRunningReady"),
        (9, "bPCB_InProcessActive"),
        (10, "bFluxSprayDischargeActive"),
        (11, "bSolderBarFeederAdvanceActive"),
        (12, "bDrossSkimmerSweepActive"),
        (13, "bFingerCleanerPumpActive"),
        (14, "bFingerCleanerBrushesActive"),
        (15, "bStartingPurgeComplete"),
        (21, "bPCB_PresentInfeedGate"),
        (22, "bPCB_PresentFluxerEntry"),
        (23, "bPCB_PresentWaveEntry"),
        (24, "bPCB_PresentWaveExit"),
        (25, "bPCB_PresentOutfeedGate"),
        (26, "bSolderBarInFeedMagazinePresent"),
        (27, "bFluxerNozzleAtomizationAirOK"),
        (28, "bN2EmergencyExhaustVentOpenCmd"),
        (29, "(nPackML_StateCurrent = 6)"),
        (30, "(nPackML_StateCurrent = 4)"),
        (31, "(dintTotalPCBsProcessedCounter MOD 2 = 0)") # Heartbeat toggle
    ]

    for bit_idx, cond in status1_bits:
        lines.append(f"IF {cond} THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwStatusWord01 := dwStatusWord01 OR DWORD#{hex_mask};")
        lines.append("END_IF;")

    lines.append("(* Pack 5-bit PackML State Index into bits 16..20 *)")
    lines.append("dwStatusWord01 := dwStatusWord01 OR SHL(DINT_TO_DWORD(nPackML_StateCurrent AND 16#1F), 16);")
    lines.append("")

    lines.append("(* Step 9.2: Pack 32-bit Subsystem & Hardware Status Word 2 (dwStatusWord02) *)")
    lines.append("dwStatusWord02 := 16#00000000;")
    status2_bits = [
        (0, "bEnableSystem"),
        (1, "bStartCycleCmd"),
        (2, "bStopCycleCmd"),
        (3, "bResetFaultCmd"),
        (4, "bHoldCmd"),
        (5, "bUnholdCmd"),
        (6, "bSuspendCmd"),
        (7, "bUnsuspendCmd"),
        (8, "bAbortCmd"),
        (9, "bClearCmd"),
        (10, "bSafetyMasterContactorA_Cmd"),
        (11, "bSafetyMasterContactorB_Cmd"),
        (12, "bSafetySolderHeatersDropContactor"),
        (13, "bSafetyN2EmergencyShutoffValve"),
        (14, "NOT bSafetyWavePumpsSafeTorqueOff"),
        (15, "NOT bSafetyConveyorSafeTorqueOff"),
        (16, "bSafetyEmergencyStopChannelA"),
        (17, "bSafetyEmergencyStopChannelB"),
        (18, "bSafetyHoodAccessSwitchChannelA"),
        (19, "bSafetyHoodAccessSwitchChannelB"),
        (20, "bSafetySolderPotThermalCutoutChA"),
        (21, "bSafetySolderPotThermalCutoutChB"),
        (22, "bSafetyExhaustAirflowSwitchChA"),
        (23, "bSafetyExhaustAirflowSwitchChB"),
        (24, "bSafetyO2DepletionAreaMonitorChA"),
        (25, "bSafetyO2DepletionAreaMonitorChB"),
        (26, "(rSPC_Cpk_PeakPCBTemp >= 1.33)"),
        (27, "(rSPC_Cpk_SolderDwellTime >= 1.33)"),
        (28, "(rSPC_Cpk_ResidualO2 >= 1.33)"),
        (29, "(rSPC_Cpk_FluxDeposition >= 1.33)"),
        (30, "(nSPC_BufferSampleCount >= 50)"),
        (31, "(tPackML_StateDwellTimer >= T#1S)")
    ]

    for bit_idx, cond in status2_bits:
        lines.append(f"IF {cond} THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwStatusWord02 := dwStatusWord02 OR DWORD#{hex_mask};")
        lines.append("END_IF;")
    lines.append("")

    lines.append("(* Step 9.3: Pack 32-bit TMR Health & Diagnostics Register (dwDiagnosticWord) *)")
    lines.append("dwDiagnosticWord := 16#00000000;")
    diag_bits = [
        (0, "bTMR1_DegradedMode"),
        (1, "bTMR1_ChannelAFault"),
        (2, "bTMR1_ChannelBFault"),
        (3, "bTMR1_ChannelCFault"),
        (4, "bTMR2_DegradedMode"),
        (5, "bTMR2_ChannelAFault"),
        (6, "bTMR2_ChannelBFault"),
        (7, "bTMR2_ChannelCFault"),
        (8, "bTMR3_DegradedMode"),
        (9, "bTMR3_ChannelAFault"),
        (10, "bTMR3_ChannelBFault"),
        (11, "bTMR3_ChannelCFault"),
        (12, "bTMR4_DegradedMode"),
        (13, "bTMR4_ChannelAFault"),
        (14, "bTMR4_ChannelBFault"),
        (15, "bTMR4_ChannelCFault"),
        (16, "bSafetyChannelFaultLatched_1"),
        (17, "bSafetyChannelFaultLatched_2"),
        (18, "bSafetyChannelFaultLatched_3"),
        (19, "bSafetyChannelFaultLatched_4"),
        (20, "bSafetyChannelFaultLatched_5"),
        (21, "bSolderPotTempChA_HealthOK"),
        (22, "bSolderPotTempChB_HealthOK"),
        (23, "bSolderPotTempChC_HealthOK"),
        (24, "bChamberO2_ChA_HealthOK"),
        (25, "bChamberO2_ChB_HealthOK"),
        (26, "bChamberO2_ChC_HealthOK"),
        (27, "bExitPyrometerChA_HealthOK"),
        (28, "bExitPyrometerChB_HealthOK"),
        (29, "bExitPyrometerChC_HealthOK"),
        (30, "bN2SupplyPressChA_HealthOK"),
        (31, "(nTMR1_ActiveHealthyChannels >= 2 AND nTMR2_ActiveHealthyChannels >= 2)")
    ]

    for bit_idx, cond in diag_bits:
        lines.append(f"IF {cond} THEN")
        hex_mask = f"16#{1 << bit_idx:08X}"
        lines.append(f"    dwDiagnosticWord := dwDiagnosticWord OR DWORD#{hex_mask};")
        lines.append("END_IF;")
    lines.append("")

    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)
