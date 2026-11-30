# -*- coding: utf-8 -*-
"""
p7_safety.py — Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks
Dual-channel cross-monitoring (50 [ms] discrepancy tolerance), External Device Monitoring (EDM),
Safe Stop 1 (SS1) controlled deceleration, and Safe Torque Off (STO) drive output gating.
"""

def generate_p7_safety() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================================================ *)")
    a("(* === PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS === *)")
    a("(* ============================================================================================================ *)")

    sifs = [
        (1, "bSif01_EStop_ChA", "bSif01_EStop_ChB", "FALSE", "SIF-01 Dual-Channel Emergency Stop & Guard Door Loop"),
        (2, "bSif02_OverPress_ChA", "bSif02_OverPress_ChB", "(rVotedFbMeltPress_bar > 380.0)", "SIF-02 Feedblock/Extruder Overpressure Rupture Pre-Trip > 380 [bar]"),
        (3, "bSif03_RadShutter_ChA", "bSif03_RadShutter_ChB", "FALSE", "SIF-03 X-Ray / Kr-85 Beta Radiometric Gauge Shutter Interlock"),
        (4, "bSif04_HvPinSafe_ChA", "bSif04_HvPinSafe_ChB", "(rElectroPinCurrLeft_uA > 2400.0) OR (rElectroPinCurrRight_uA > 2400.0)", "SIF-04 30 [kV] Electrostatic Pinning Enclosure & Arc Fault"),
        (5, "bSif05_NipGuard_ChA", "bSif05_NipGuard_ChB", "FALSE", "SIF-05 Primary Chill Roll Nip Crush Light Curtain"),
        (6, "bSif06_EvohOverTemp_ChA", "bSif06_EvohOverTemp_ChB", "(rVotedEvohMeltTemp_C > 265.0)", "SIF-06 EVOH Core Thermal Decomposition Purge Trip > 265 [deg C]"),
    ]

    for sid, chA, chB, proc_trip, desc in sifs:
        a(f"(* {desc} *)")
        a(f"IF ({chA} <> {chB}) THEN")
        a(f"    rSif0{sid}_DiscTimer_ms := rSif0{sid}_DiscTimer_ms + rScanTime_ms;")
        a(f"    IF rSif0{sid}_DiscTimer_ms >= 50.0 THEN")
        a(f"        bSif0{sid}_DiscFault := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rSif0{sid}_DiscTimer_ms := 0.0;")
        a(f"END_IF;")
        a(f"IF (NOT {chA}) OR (NOT {chB}) OR bSif0{sid}_DiscFault OR ({proc_trip}) THEN")
        a(f"    bSif0{sid}_TripLatched := TRUE;")
        a(f"END_IF;")
        a("")

    a("(* External Device Monitoring (EDM) Contactor Feedback Supervision *)")
    a("IF (bStoEnableOut AND bSif_EdmContactorFb) OR ((NOT bStoEnableOut) AND (NOT bSif_EdmContactorFb)) THEN")
    a("    rSif_EdmTimer_ms := rSif_EdmTimer_ms + rScanTime_ms;")
    a("    IF rSif_EdmTimer_ms >= 120.0 THEN")
    a("        bSif_EdmFault := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    rSif_EdmTimer_ms := 0.0;")
    a("END_IF;")
    a("")
    a("(* Dual-Edge Validated Safety Reset Sequence (Requires All Channels Healthy & Zero Speed) *)")
    a("IF bCmd_SafetyReset AND (NOT bPrevSafetyReset) AND (rVotedChillSpeed_mpm < 0.5) THEN")
    for sid, chA, chB, proc_trip, _ in sifs:
        a(f"    IF {chA} AND {chB} AND (NOT ({proc_trip})) THEN")
        a(f"        bSif0{sid}_DiscFault := FALSE;")
        a(f"        bSif0{sid}_TripLatched := FALSE;")
        a(f"    END_IF;")
    a("    IF bSif_EdmContactorFb THEN")
    a("        bSif_EdmFault := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("bPrevSafetyReset := bCmd_SafetyReset;")
    a("")
    a("(* Aggregate Cat 4 PL e Trip & Drive SS1 / STO Output Gating *)")
    a("bSafetyTripActive := bSif01_TripLatched OR bSif02_TripLatched OR bSif03_TripLatched OR bSif04_TripLatched OR bSif05_TripLatched OR bSif06_TripLatched OR bSif_EdmFault;")
    a("IF bSafetyTripActive THEN")
    a("    bSs1StopOut := TRUE;")
    a("    rSif_Ss1RampTimer_ms := rSif_Ss1RampTimer_ms + rScanTime_ms;")
    a("    IF (rSif_Ss1RampTimer_ms >= 800.0) OR bSif01_TripLatched OR bSif05_TripLatched THEN")
    a("        bStoEnableOut := FALSE;")
    a("    ELSE")
    a("        bStoEnableOut := TRUE;")
    a("    END_IF;")
    a("    bHvPinEnableOut := FALSE;")
    a("    bRadShutterPermit := FALSE;")
    a("ELSE")
    a("    bSs1StopOut := FALSE;")
    a("    rSif_Ss1RampTimer_ms := 0.0;")
    a("    bStoEnableOut := bEnableLine AND (ePackML_State <> 9);")
    a("END_IF;")
    a("")

    return "\n".join(lines) + "\n"

if __name__ == "__main__":
    txt = generate_p7_safety()
    print(f"p7_safety length: {len(txt):,} chars")
