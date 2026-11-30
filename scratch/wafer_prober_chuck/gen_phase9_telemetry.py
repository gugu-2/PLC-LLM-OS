# -*- coding: utf-8 -*-
"""
gen_phase9_telemetry.py - Phase 9: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & SECS/GEM Fieldbus Registers
and Closing Function Block Declaration for FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard.
"""

def generate_phase9_telemetry():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 9: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & SECS/GEM REGISTERS === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   High-Performance Industrial Fieldbus Data Aggregation & Gateway Telemetry:")
    lines.append("   - Mapped to 5 dedicated 32-bit registers (EtherCAT / PROFINET / SECS-GEM Station Interface)")
    lines.append("   - dwTelemetryStatusWord1: System readiness, active PackML state, wafer clamp, overdrive, and stepping sequence")
    lines.append("   - dwTelemetryStatusWord2: Actuator commands, TMR sensor health degradation, vacuum, and safety retract")
    lines.append("   - dwTelemetryAlarmWord1:  Active trip status and unacknowledged flags for Alarms 01 through 16")
    lines.append("   - dwTelemetryAlarmWord2:  Active trip status and unacknowledged flags for Alarms 17 through 24, plus active die X/Y")
    lines.append("   - dwTelemetryDiagnosticWord: Safety circuit cross-monitoring states and real-time Cpk process capability metrics")
    lines.append("*)")
    lines.append("")

    lines.append("(* -------------------- REGISTER 1: TELEMETRY STATUS WORD 1 -------------------- *)")
    lines.append("dwTelemetryStatusWord1 := 16#00000000;")
    lines.append("IF bEnableSystem THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000001; END_IF;")
    lines.append("IF bAutoModeSelected THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000002; END_IF;")
    lines.append("IF bSystemReady THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000004; END_IF;")
    lines.append("IF bSystemActive THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000008; END_IF;")
    lines.append("IF bSystemFaultActive THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000010; END_IF;")
    lines.append("IF bSystemWarningActive THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000020; END_IF;")
    lines.append("IF bWaferLoadedSensor THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000040; END_IF;")
    lines.append("IF bWaferPrealignedSensor THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000080; END_IF;")
    lines.append("dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR SHL(DINT_TO_DWORD(nPackMLStateCurrent) AND 16#000000FF, 8);")
    lines.append("IF bChuckThermalSoakBalanced THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00010000; END_IF;")
    lines.append("IF bChuckVacuumClampedStable THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00020000; END_IF;")
    lines.append("IF bTouchdownContactDetected THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00040000; END_IF;")
    lines.append("IF bOverdriveForceStabilized THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00080000; END_IF;")
    lines.append("IF bCleaningPadSequenceComplete THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00100000; END_IF;")
    lines.append("IF bDewPointInterlockTrip THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00200000; END_IF;")
    lines.append("IF bDieProbingCompletedInternal THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00400000; END_IF;")
    lines.append("IF bWaferTestCompletedInternal THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00800000; END_IF;")
    lines.append("dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR SHL(DINT_TO_DWORD(nActiveStepInState) AND 16#000000FF, 24);")
    lines.append("")

    lines.append("(* -------------------- REGISTER 2: TELEMETRY STATUS WORD 2 -------------------- *)")
    lines.append("dwTelemetryStatusWord2 := 16#00000000;")
    lines.append("IF bTMR_Triad1_DegradedMode THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000001; END_IF;")
    lines.append("IF bTMR_Triad2_DegradedMode THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000002; END_IF;")
    lines.append("IF bTMR_Triad3_DegradedMode THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000004; END_IF;")
    lines.append("IF bTMR_Triad4_DegradedMode THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000008; END_IF;")
    lines.append("IF bTMR1_ChannelAFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000010; END_IF;")
    lines.append("IF bTMR1_ChannelBFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000020; END_IF;")
    lines.append("IF bTMR1_ChannelCFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000040; END_IF;")
    lines.append("IF bTMR2_ChannelAFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000080; END_IF;")
    lines.append("IF bTMR2_ChannelBFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000100; END_IF;")
    lines.append("IF bTMR2_ChannelCFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000200; END_IF;")
    lines.append("IF bTMR3_ChannelAFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000400; END_IF;")
    lines.append("IF bTMR3_ChannelBFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000800; END_IF;")
    lines.append("IF bTMR3_ChannelCFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00001000; END_IF;")
    lines.append("IF bTMR4_ChannelAFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00002000; END_IF;")
    lines.append("IF bTMR4_ChannelBFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00004000; END_IF;")
    lines.append("IF bTMR4_ChannelCFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00008000; END_IF;")
    lines.append("IF bChuckVacuumSolenoidCmd THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00010000; END_IF;")
    lines.append("IF bChuckVacuumPurgeBlowoffCmd THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00020000; END_IF;")
    lines.append("IF bChamberN2PurgeValveCmd THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00040000; END_IF;")
    lines.append("IF bProbeCardCleanPadActuateCmd THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00080000; END_IF;")
    lines.append("IF bTMR_DiscrepancyTripActive THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00100000; END_IF;")
    lines.append("IF bObserverInnovationDivergence THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00200000; END_IF;")
    lines.append("IF bSPC_BufferFilled THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00400000; END_IF;")
    lines.append("IF bSafeTorqueOffActive THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00800000; END_IF;")
    lines.append("IF bSafetyInterlockTripped THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#01000000; END_IF;")
    lines.append("IF bThermalCutoffSSR_InterlockTripped THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#02000000; END_IF;")
    lines.append("IF bEmergencyRetractStageActive THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#04000000; END_IF;")
    lines.append("")

    lines.append("(* -------------------- REGISTER 3: TELEMETRY ALARM WORD 1 -------------------- *)")
    lines.append("dwTelemetryAlarmWord1 := 16#00000000;")
    for aid in range(1, 17):
        bit_pos = aid - 1
        mask_hex = f"{1 << bit_pos:08X}"
        lines.append(f"IF bAlarm_{aid:02d}_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#{mask_hex}; END_IF;")
    for aid in range(1, 17):
        bit_pos = aid - 1 + 16
        mask_hex = f"{1 << bit_pos:08X}"
        lines.append(f"IF bAlarm_{aid:02d}_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#{mask_hex}; END_IF;")
    lines.append("")

    lines.append("(* -------------------- REGISTER 4: TELEMETRY ALARM WORD 2 -------------------- *)")
    lines.append("dwTelemetryAlarmWord2 := 16#00000000;")
    for aid in range(17, 25):
        bit_pos = aid - 17
        mask_hex = f"{1 << bit_pos:08X}"
        lines.append(f"IF bAlarm_{aid:02d}_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#{mask_hex}; END_IF;")
    for aid in range(17, 25):
        bit_pos = aid - 17 + 8
        mask_hex = f"{1 << bit_pos:08X}"
        lines.append(f"IF bAlarm_{aid:02d}_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#{mask_hex}; END_IF;")
    lines.append("dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR SHL(DINT_TO_DWORD(nDieIndexX) AND 16#000000FF, 16);")
    lines.append("dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR SHL(DINT_TO_DWORD(nDieIndexY) AND 16#000000FF, 24);")
    lines.append("")

    lines.append("(* -------------------- REGISTER 5: TELEMETRY DIAGNOSTIC WORD -------------------- *)")
    lines.append("dwTelemetryDiagnosticWord := 16#00000000;")
    lines.append("IF bSafetyChannelA_RawState THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000001; END_IF;")
    lines.append("IF bSafetyChannelB_RawState THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000002; END_IF;")
    lines.append("IF bSafetyCircuitHealthy THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000004; END_IF;")
    lines.append("IF bChamberDoorClosedSwA THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000008; END_IF;")
    lines.append("IF bChamberDoorClosedSwB THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000010; END_IF;")
    lines.append("IF bSafetyCurtainChA THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000020; END_IF;")
    lines.append("IF bSafetyCurtainChB THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000040; END_IF;")
    lines.append("IF bEmergencyStopCmd THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000080; END_IF;")
    lines.append("dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR SHL(REAL_TO_DWORD(rSPC_OverdriveForceCpk * 50.0) AND 16#000000FF, 8);")
    lines.append("dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR SHL(REAL_TO_DWORD(rSPC_ContactResCpk * 50.0) AND 16#000000FF, 16);")
    lines.append("dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR SHL(REAL_TO_DWORD(rSPC_ScrubLengthCpk * 50.0) AND 16#000000FF, 24);")
    lines.append("")

    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    p9 = generate_phase9_telemetry()
    print(f"Phase 9 Telemetry generated: {len(p9):,} characters, {len(p9.splitlines()):,} lines.")
