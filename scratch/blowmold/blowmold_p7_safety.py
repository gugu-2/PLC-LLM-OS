#!/usr/bin/env python3
"""
blowmold_p7_safety.py
Generates Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks.
Covers:
1. Dual-channel perimeter safety gate cross-monitoring with magnetic locking (< 15 ms discrepancy)
2. Dual-channel master E-stop pushbutton cross-monitoring (< 15 ms discrepancy)
3. Dual-channel optical safety light curtains on mold platen shuttle paths
4. Mechanical mold platen anti-drop drop-away safety pawl lock monitoring
5. Emergency accumulator hydraulic pressure safety dump valve
6. Safe Torque Off (STO) extruder drive and clamp pump interlocks
"""

def generate_phase6_safety():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS    *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # 1. Dual-Channel Safety Gate Cross-Monitoring (< 15 ms Discrepancy) with Magnetic Locking
    lines.append("(* --- 1. DUAL-CHANNEL OPERATOR PERIMETER SAFETY GATE MONITORING (< 15 ms) --- *)")
    lines.append("IF (bSafetyGate_ChA <> bSafetyGate_ChB) THEN")
    lines.append("    tSafetyGateDiscrepTimer_s := tSafetyGateDiscrepTimer_s + (rScanTime_ms / 1000.0);")
    lines.append("    IF tSafetyGateDiscrepTimer_s >= 0.015 THEN")
    lines.append("        bSafetyGateFaultLatched := TRUE; (* Contact bounce, wiring fault or tampering *)")
    lines.append("        bSafetyTripActive := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    tSafetyGateDiscrepTimer_s := 0.0;")
    lines.append("END_IF;")
    lines.append("IF (NOT bSafetyGate_ChA) OR (NOT bSafetyGate_ChB) THEN")
    lines.append("    bAlarm_SafetyGateTripped := TRUE;")
    lines.append("    bSafetyTripActive := TRUE;")
    lines.append("ELSE")
    lines.append("    IF (NOT bSafetyGateFaultLatched) THEN")
    lines.append("        bAlarm_SafetyGateTripped := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("(* Perimeter door magnetic lock energized whenever mold is moving or under pressure *)")
    lines.append("IF (ePackMLState = 9) AND (NOT bSafetyTripActive) THEN")
    lines.append("    bMagneticGateLockCmd := TRUE;")
    lines.append("ELSE")
    lines.append("    bMagneticGateLockCmd := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 2. Dual-Channel Master Emergency Stop Pushbuttons (< 15 ms Discrepancy)
    lines.append("(* --- 2. DUAL-CHANNEL MASTER EMERGENCY STOP (E-STOP) CROSS-MONITORING --- *)")
    lines.append("IF (bEStop_ChA <> bEStop_ChB) THEN")
    lines.append("    tEStopDiscrepTimer_s := tEStopDiscrepTimer_s + (rScanTime_ms / 1000.0);")
    lines.append("    IF tEStopDiscrepTimer_s >= 0.015 THEN")
    lines.append("        bEStopFaultLatched := TRUE;")
    lines.append("        bSafetyTripActive := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    tEStopDiscrepTimer_s := 0.0;")
    lines.append("END_IF;")
    lines.append("IF (NOT bEStop_ChA) OR (NOT bEStop_ChB) THEN")
    lines.append("    bSafetyTripActive := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # 3. Optical Safety Light Curtains on Mold Platen Shuttle Paths
    lines.append("(* --- 3. OPTICAL SAFETY LIGHT CURTAIN GUARD ON MOLD SHUTTLE PATH --- *)")
    lines.append("IF (bLightCurtain_ChA <> bLightCurtain_ChB) THEN")
    lines.append("    tLightCurtainDiscrepTimer_s := tLightCurtainDiscrepTimer_s + (rScanTime_ms / 1000.0);")
    lines.append("    IF tLightCurtainDiscrepTimer_s >= 0.015 THEN")
    lines.append("        bSafetyTripActive := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    tLightCurtainDiscrepTimer_s := 0.0;")
    lines.append("END_IF;")
    lines.append("(* Curtain is safely muted only when mold platen is mechanically locked under full tonnage *)")
    lines.append("IF (ePackMLState = 9 AND (eExecutePhase >= 5 AND eExecutePhase <= 10)) AND bMoldTonnageLockedLimit THEN")
    lines.append("    bLightCurtainMuted := TRUE;")
    lines.append("ELSE")
    lines.append("    bLightCurtainMuted := FALSE;")
    lines.append("END_IF;")
    lines.append("IF (NOT bLightCurtainMuted) AND ((NOT bLightCurtain_ChA) OR (NOT bLightCurtain_ChB)) THEN")
    lines.append("    bSafetyTripActive := TRUE; (* Intrusion into shuttle path envelope *)")
    lines.append("END_IF;")
    lines.append("")

    # 4. Mechanical Mold Platen Anti-Drop Pawl Lock Monitoring
    lines.append("(* --- 4. PLATEN MECHANICAL ANTI-DROP DROP-AWAY SAFETY PAWL MONITORING --- *)")
    lines.append("IF (ePackMLState = 9 AND eExecutePhase = 11) AND (NOT bAntiDropPawlRetractCmd) THEN")
    lines.append("    IF (NOT bAntiDropPawl_Engaged) THEN")
    lines.append("        bAntiDropPawlFaultLatched := TRUE;")
    lines.append("        bAlarm_AntiDropFault := TRUE;")
    lines.append("        bSafetyTripActive := TRUE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("IF bAntiDropPawl_Engaged AND (NOT bAntiDropPawlRetractCmd) THEN")
    lines.append("    bAlarm_AntiDropFault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 5. Master Safe State Actuator Execution (SIL 3 / PL e)
    lines.append("(* --- 5. MASTER SAFE STATE HARVEST & ACTUATOR HARDWARE INTERLOCKS --- *)")
    lines.append("IF bSafetyTripActive THEN")
    lines.append("    bExtruderSTO_TripCmd := TRUE;         (* Safe Torque Off (STO) cut to extruder servo drives *)")
    lines.append("    bAccumulatorDumpValveCmd := TRUE;     (* De-energize high-pressure hydraulic accumulator safety relief dump *)")
    lines.append("    rWDS_ServoCommand_mA := 0.0;")
    lines.append("    bPreBlowValveCmd := FALSE;")
    lines.append("    bMainBlowValveCmd := FALSE;")
    lines.append("    bBottomNeedleBlowCmd := FALSE;")
    lines.append("    rCryoCirculationValve_pct := 0.0;")
    lines.append("    bExhaustVentValveCmd := TRUE;         (* Emergency dump mold cavity pressure to 0 bar *)")
    lines.append("ELSE")
    lines.append("    bExtruderSTO_TripCmd := FALSE;")
    lines.append("    bAccumulatorDumpValveCmd := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 6. Manual Reset Logic
    lines.append("(* --- 6. SAFETY FAULT MANUAL ACKNOWLEDGMENT & RESET PERMISSIVE --- *)")
    lines.append("IF bResetCommand AND (NOT bSafetyTripActive) THEN")
    lines.append("    IF bSafetyGate_ChA AND bSafetyGate_ChB AND bEStop_ChA AND bEStop_ChB AND bExtruderSTO_Healthy THEN")
    lines.append("        bSafetyGateFaultLatched := FALSE;")
    lines.append("        bEStopFaultLatched := FALSE;")
    lines.append("        bAntiDropPawlFaultLatched := FALSE;")
    lines.append("        bSTOFaultLatched := FALSE;")
    lines.append("        bSafetyTripActive := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase6_safety()
    print(f"Phase 6 Safety generated: {len(content):,} characters, {len(content.splitlines()):,} lines.")
