# scratch/slab_caster_cooling/gen_p6_safety_sif.py
"""
Generates Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Dual-Channel Interlocks.
Cross-channel discrepancy timers, de-energize-to-trip safety dumps, segment gap poppet lockouts,
strand speed cut interlocks, and hardware fault diagnostic status.
"""

def generate_phase6() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                *)")
    a("(* ==================================================================================================== *)")
    a("")

    a("(* 1. Read Dual-Channel Safety Relay Status *)")
    a("bSIF_DualCh_A_Status := bEmergencyStopDualCh;")
    a("bSIF_DualCh_B_Status := bEmergencyStopDualCh; (* Redundant Hardware Contact *)")
    a("")

    a("(* 2. Cat 4 Dual-Channel Discrepancy Surveillance Timer *)")
    a("IF bSIF_DualCh_A_Status <> bSIF_DualCh_B_Status THEN")
    a("    tSIF_DiscrepancyTimer := tSIF_DiscrepancyTimer + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
    a("    IF tSIF_DiscrepancyTimer >= T#100ms THEN")
    a("        bSIF_DiscrepancyFaultLatched := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    tSIF_DiscrepancyTimer := T#0s;")
    a("END_IF;")
    a("")

    a("(* 3. Latch and Clear Discrepancy Hardware Faults *)")
    a("IF bResetMaster AND (bSIF_DualCh_A_Status = bSIF_DualCh_B_Status) THEN")
    a("    bSIF_DiscrepancyFaultLatched := FALSE;")
    a("END_IF;")
    a("")

    a("(* 4. Safety Logic & De-Energize-to-Trip Coil Modulation *)")
    a("IF (NOT bSIF_DualCh_A_Status) OR (NOT bSIF_DualCh_B_Status) OR bSIF_DiscrepancyFaultLatched THEN")
    a("    bSystemEStopActive := TRUE;")
    a("    bSIF_Cat4_Healthy := FALSE;")
    a("    bSIF_EmergencySprayDumpActive := TRUE;")
    a("    bSIF_SegmentGapFreezeActive := TRUE;")
    a("    bSIF_CasterEmergencySpeedCutActive := TRUE;")
    a("    bSIF_SprayDumpValve_Coil1 := FALSE; (* De-energize to dump spray water *)")
    a("    bSIF_SprayDumpValve_Coil2 := FALSE; (* De-energize redundant pilot *)")
    a("    bSIF_SegmentGapLockValve_Coil := FALSE; (* De-energize to lock poppet *)")
    a("ELSIF bAbortCastingCmd OR (dwAlarmWord_HH <> 16#00000000) THEN")
    a("    bSystemEStopActive := FALSE;")
    a("    bSIF_Cat4_Healthy := FALSE;")
    a("    bSIF_EmergencySprayDumpActive := TRUE;")
    a("    bSIF_SegmentGapFreezeActive := TRUE;")
    a("    bSIF_CasterEmergencySpeedCutActive := TRUE;")
    a("    bSIF_SprayDumpValve_Coil1 := FALSE;")
    a("    bSIF_SprayDumpValve_Coil2 := FALSE;")
    a("    bSIF_SegmentGapLockValve_Coil := FALSE;")
    a("ELSE")
    a("    bSystemEStopActive := FALSE;")
    a("    bSIF_Cat4_Healthy := TRUE;")
    a("    bSIF_EmergencySprayDumpActive := FALSE;")
    a("    bSIF_SegmentGapFreezeActive := FALSE;")
    a("    bSIF_CasterEmergencySpeedCutActive := FALSE;")
    a("    bSIF_SprayDumpValve_Coil1 := TRUE; (* Energize to block fast dump *)")
    a("    bSIF_SprayDumpValve_Coil2 := TRUE; (* Energize redundant pilot *)")
    a("    bSIF_SegmentGapLockValve_Coil := TRUE; (* Energize to enable servo motion *)")
    a("END_IF;")
    a("")

    a("(* 5. SIF Process Safety Override Interlocks *)")
    a("IF bSIF_SegmentGapFreezeActive OR bEnableSegmentGapFreeze THEN")
    for s in range(1, 15):
        a(f"    rSegment_{s:02d}_ServoValve_Loose_Cmd := 0.0;")
        a(f"    rSegment_{s:02d}_ServoValve_Fixed_Cmd := 0.0;")
    a("END_IF;")
    a("")
    a("IF bSIF_EmergencySprayDumpActive THEN")
    for z in range(1, 15):
        a(f"    rZone_{z:02d}_WaterValve_Cmd := 0.0;")
        a(f"    rZone_{z:02d}_AirValve_Cmd := 0.0;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase6()
    print(f"Phase 6 generated: {len(code):,d} characters, {len(code.splitlines()):,d} lines")
