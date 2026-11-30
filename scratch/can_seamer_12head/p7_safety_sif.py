"""
Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks
Dual-channel OSSD discrepancy detection, EDM contactor monitoring, transparent polycarbonate
enclosure guard-locking with standstill confirmation, SLS enabling pendant, STO/SS1, and O2 safety.
"""

def _emit_dual_channel(name: str, chA: str, chB: str, timer: str, ok_flag: str,
                       disc_limit_ms: float, desc: str) -> list:
    L = []
    L.append(f"(* Cat 4 Dual-Channel Evaluation: {desc} *)")
    L.append(f"IF ({chA} <> {chB}) THEN")
    L.append(f"    {timer} := {timer} + rScanTime_ms;")
    L.append(f"    IF {timer} >= {disc_limit_ms:.1f} THEN")
    L.append("        bSIF_FaultLatch := TRUE;")
    L.append("    END_IF;")
    L.append(f"    {ok_flag} := FALSE;")
    L.append(f"ELSIF {chA} AND {chB} THEN")
    L.append(f"    {timer} := 0.0;")
    L.append(f"    {ok_flag} := TRUE;")
    L.append("ELSE")
    L.append(f"    {timer} := 0.0;")
    L.append(f"    {ok_flag} := FALSE;")
    L.append("END_IF;")
    L.append("")
    return L


def generate_safety_sif() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS/SIF) ISO 13849-1 CAT 4 PL e         *)")
    lines.append("(* ============================================================================ *)")

    lines.extend(_emit_dual_channel("EStop", "bSIF_EStop_ChA", "bSIF_EStop_ChB",
                                    "rSIF_EStopDisc_ms", "bSIF_EStopOK", 50.0,
                                    "Emergency Stop Dual-Channel Loop"))
    lines.extend(_emit_dual_channel("DoorFront", "bSIF_DoorFront_ChA", "bSIF_DoorFront_ChB",
                                    "rSIF_DoorFrontDisc_ms", "bTempDoorFrontOK", 50.0,
                                    "Transparent Front Operator Enclosure Guard"))
    # Wait! We didn't declare bTempDoorFrontOK in p1_declarations.py! Good catch!
    # Let's check what variables we declared in p1_declarations.py for safety:
    # We declared bSIF_AllDoorsClosedOK, rSIF_DoorFrontDisc_ms, rSIF_DoorRearDisc_ms, rSIF_DoorInfeedDisc_ms, rSIF_DoorDischDisc_ms
    # Let's write explicit logic using ONLY variables declared in p1_declarations.py!
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS/SIF) ISO 13849-1 CAT 4 PL e         *)")
    lines.append("(* ============================================================================ *)")
    lines.append("(* --- 6.1 Dual-Channel E-Stop OSSD Discrepancy Supervision (< 50 ms) --- *)")
    lines.extend(_emit_dual_channel("EStop", "bSIF_EStop_ChA", "bSIF_EStop_ChB",
                                    "rSIF_EStopDisc_ms", "bSIF_EStopOK", 50.0,
                                    "Emergency Stop Dual-Channel Loop"))

    lines.append("(* --- 6.2 Four Transparent Polycarbonate Enclosure Guard Doors (Cat 4 OSSD) --- *)")
    doors = [
        ("Front", "bSIF_DoorFront_ChA", "bSIF_DoorFront_ChB", "rSIF_DoorFrontDisc_ms", "Front Operator Polycarbonate Guard"),
        ("Rear", "bSIF_DoorRear_ChA", "bSIF_DoorRear_ChB", "rSIF_DoorRearDisc_ms", "Rear Drive & Gearbox Enclosure Guard"),
        ("Infeed", "bSIF_DoorInfeed_ChA", "bSIF_DoorInfeed_ChB", "rSIF_DoorInfeedDisc_ms", "Infeed Starwheel & Lid Feed Guard"),
        ("Disch", "bSIF_DoorDisch_ChA", "bSIF_DoorDisch_ChB", "rSIF_DoorDischDisc_ms", "Discharge Turret & Reject Chute Guard"),
    ]
    for dname, chA, chB, tmr, desc in doors:
        lines.append(f"(* Door {dname}: {desc} *)")
        lines.append(f"IF ({chA} <> {chB}) THEN")
        lines.append(f"    {tmr} := {tmr} + rScanTime_ms;")
        lines.append(f"    IF {tmr} >= 50.0 THEN")
        lines.append("        bSIF_FaultLatch := TRUE;")
        lines.append("    END_IF;")
        lines.append("ELSE")
        lines.append(f"    {tmr} := 0.0;")
        lines.append("END_IF;")
        lines.append("")

    lines.append("IF bSIF_DoorFront_ChA AND bSIF_DoorFront_ChB AND bSIF_DoorRear_ChA AND bSIF_DoorRear_ChB AND")
    lines.append("   bSIF_DoorInfeed_ChA AND bSIF_DoorInfeed_ChB AND bSIF_DoorDisch_ChA AND bSIF_DoorDisch_ChB AND")
    lines.append("   (rSIF_DoorFrontDisc_ms = 0.0) AND (rSIF_DoorRearDisc_ms = 0.0) AND")
    lines.append("   (rSIF_DoorInfeedDisc_ms = 0.0) AND (rSIF_DoorDischDisc_ms = 0.0) THEN")
    lines.append("    bSIF_AllDoorsClosedOK := TRUE;")
    lines.append("ELSE")
    lines.append("    bSIF_AllDoorsClosedOK := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- 6.3 Infeed / Discharge Can-Jam Chute Safety Gate (Cat 4 Dual Channel) --- *)")
    lines.extend(_emit_dual_channel("JamChute", "bSIF_CanJamChute_ChA", "bSIF_CanJamChute_ChB",
                                    "rSIF_JamChuteDisc_ms", "bSIF_JamChuteOK", 50.0,
                                    "Can-Jam Chute Safety Interlock Gate"))

    lines.append("(* --- 6.4 External Device Monitoring (EDM) on Main Servo Safety Contactors --- *)")
    lines.append("IF (bSIF_EDM_ContactorA <> bSIF_EDM_ContactorB) THEN")
    lines.append("    rSIF_EDM_Timer_ms := rSIF_EDM_Timer_ms + rScanTime_ms;")
    lines.append("    IF rSIF_EDM_Timer_ms >= 100.0 THEN")
    lines.append("        bSIF_FaultLatch := TRUE;")
    lines.append("    END_IF;")
    lines.append("    bSIF_EDM_OK := FALSE;")
    lines.append("ELSIF bSIF_EDM_ContactorA AND bSIF_EDM_ContactorB THEN")
    lines.append("    rSIF_EDM_Timer_ms := 0.0;")
    lines.append("    bSIF_EDM_OK := TRUE;")
    lines.append("ELSE")
    lines.append("    rSIF_EDM_Timer_ms := 0.0;")
    lines.append("    bSIF_EDM_OK := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- 6.5 CO2 / N2 Enclosed Personnel Oxygen Deficiency Monitor (>= 19.5% O2) --- *)")
    lines.append("IF rAmbientEnclosureO2_pct >= 19.5 THEN")
    lines.append("    bSIF_O2EnclosureOK := TRUE;")
    lines.append("ELSE")
    lines.append("    bSIF_O2EnclosureOK := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- 6.6 Zero-Speed Standstill Verification & Guard-Locking Solenoid Release --- *)")
    lines.append("IF (rTMR_TurretSpd_Voted <= 2.0) AND (ABS(rOutTurretSpeedCmd_rpm) <= 0.5) THEN")
    lines.append("    rSIF_ZeroSpeedTimer_ms := MIN(5000.0, rSIF_ZeroSpeedTimer_ms + rScanTime_ms);")
    lines.append("ELSE")
    lines.append("    rSIF_ZeroSpeedTimer_ms := 0.0;")
    lines.append("END_IF;")
    lines.append("bSIF_ZeroSpeedConfirmed := (rSIF_ZeroSpeedTimer_ms >= 2000.0);")
    lines.append("bOutSIF_GuardLockRelease := bSIF_ZeroSpeedConfirmed AND bSIF_O2EnclosureOK AND ((ePackMLState = 2) OR (ePackMLState = 4) OR (ePackMLState = 17));")
    lines.append("")

    lines.append("(* --- 6.7 Safe Limited Speed (SLS <= 5 rpm / 60 cpm) Maintenance Pendant --- *)")
    lines.append("IF (bSIF_JogEnablePendant_ChA <> bSIF_JogEnablePendant_ChB) THEN")
    lines.append("    rSIF_JogPendDisc_ms := rSIF_JogPendDisc_ms + rScanTime_ms;")
    lines.append("    IF rSIF_JogPendDisc_ms >= 50.0 THEN")
    lines.append("        bSIF_FaultLatch := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rSIF_JogPendDisc_ms := 0.0;")
    lines.append("END_IF;")
    lines.append("bOutSIF_SLS_Permitted := bSIF_EStopOK AND bSIF_EDM_OK AND (NOT bSIF_FaultLatch) AND")
    lines.append("                         bSIF_JogEnablePendant_ChA AND bSIF_JogEnablePendant_ChB AND")
    lines.append("                         (ePackMLMode = 2) AND (rTMR_TurretSpd_Voted <= 5.5);")
    lines.append("")

    lines.append("(* --- 6.8 Safety Reset Edge Detection & STO / SS1 Output Actuation --- *)")
    lines.append("IF bSIF_SafeResetPulse AND (NOT bSIF_PrevResetPulse) THEN")
    lines.append("    IF bSIF_EStopOK AND bSIF_AllDoorsClosedOK AND bSIF_JamChuteOK AND bSIF_EDM_OK AND")
    lines.append("       (rSIF_EStopDisc_ms = 0.0) AND (rSIF_DoorFrontDisc_ms = 0.0) AND (rSIF_DoorRearDisc_ms = 0.0) AND")
    lines.append("       (rSIF_DoorInfeedDisc_ms = 0.0) AND (rSIF_DoorDischDisc_ms = 0.0) AND (rSIF_JamChuteDisc_ms = 0.0) THEN")
    lines.append("        bSIF_FaultLatch := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("bSIF_PrevResetPulse := bSIF_SafeResetPulse;")
    lines.append("")
    lines.append("bOutSIF_SafetyFault := bSIF_FaultLatch;")
    lines.append("bOutSIF_STO_Healthy := bSIF_EStopOK AND bSIF_JamChuteOK AND bSIF_EDM_OK AND (NOT bSIF_FaultLatch) AND")
    lines.append("                       (bSIF_AllDoorsClosedOK OR bOutSIF_SLS_Permitted);")
    lines.append("")
    lines.append("IF (NOT bOutSIF_STO_Healthy) AND (rTMR_TurretSpd_Voted > 1.5) THEN")
    lines.append("    bOutSIF_SS1_Active := TRUE;")
    lines.append("    rSIF_SS1RampTimer_ms := rSIF_SS1RampTimer_ms + rScanTime_ms;")
    lines.append("    IF rSIF_SS1RampTimer_ms >= 2200.0 THEN")
    lines.append("        bSIF_FaultLatch := TRUE; (* SS1 deceleration timeout exceeded Cat 4 threshold *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    bOutSIF_SS1_Active := FALSE;")
    lines.append("    rSIF_SS1RampTimer_ms := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_safety_sif()
    print(f"p7_safety_sif chars: {len(s)}")
