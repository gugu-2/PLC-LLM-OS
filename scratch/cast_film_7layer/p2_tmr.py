# -*- coding: utf-8 -*-
"""
p2_tmr.py — Phase 1: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting
with Discrepancy Timers, Median Selection, Bumpless Degradation & 7-Extruder Pressure Cross-Check.
"""

def generate_p2_tmr() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================================================ *)")
    a("(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)")
    a("(* ============================================================================================================ *)")
    a("(* Convert deterministic scan time from [ms] to [s] and increment monotonic uptime counter *)")
    a("IF rScanTime_ms < 1.0 THEN")
    a("    rDt_s := 0.001;")
    a("ELSE")
    a("    rDt_s := rScanTime_ms / 1000.0;")
    a("END_IF;")
    a("rScanCycleCounter := rScanCycleCounter + rDt_s;")
    a("")
    a("bTmrAnyDegraded := FALSE;")
    a("bTmrAnyFault := FALSE;")
    a("")

    triads = [
        ("Tmr1_FbPress", "rFbMeltPress_ChA_bar", "rFbMeltPress_ChB_bar", "rFbMeltPress_ChC_bar",
         "bFbMeltPress_ChA_Ok", "bFbMeltPress_ChB_Ok", "bFbMeltPress_ChC_Ok",
         "rVotedFbMeltPress_bar", 0.0, 420.0, "Feedblock Core Melt Pressure [bar]", "500.0"),
        ("Tmr2_EvohTemp", "rEvohMeltTemp_ChA_C", "rEvohMeltTemp_ChB_C", "rEvohMeltTemp_ChC_C",
         "bEvohMeltTemp_ChA_Ok", "bEvohMeltTemp_ChB_Ok", "bEvohMeltTemp_ChC_Ok",
         "rVotedEvohMeltTemp_C", 15.0, 320.0, "Extruder D EVOH Core Melt Temperature [deg C]", "1000.0"),
        ("Tmr3_VacCh1", "rVacBoxCh1_ChA_mbar", "rVacBoxCh1_ChB_mbar", "rVacBoxCh1_ChC_mbar",
         "bVacBoxCh1_ChA_Ok", "bVacBoxCh1_ChB_Ok", "bVacBoxCh1_ChC_Ok",
         "rVotedVacBoxCh1_mbar", -50.0, 5.0, "Primary Vacuum Box Chamber-1 Pressure [mbar]", "400.0"),
        ("Tmr4_ChillSpd", "rChillSpeed_ChA_mpm", "rChillSpeed_ChB_mpm", "rChillSpeed_ChC_mpm",
         "bChillSpeed_ChA_Ok", "bChillSpeed_ChB_Ok", "bChillSpeed_ChC_Ok",
         "rVotedChillSpeed_mpm", 0.0, 600.0, "Primary Chill Roll Line Web Speed [m/min]", "300.0"),
        ("Tmr5_GaugeThk", "rGaugeThick_ChA_um", "rGaugeThick_ChB_um", "rGaugeThick_ChC_um",
         "bGaugeThick_ChA_Ok", "bGaugeThick_ChB_Ok", "bGaugeThick_ChC_Ok",
         "rVotedGaugeThick_um", 5.0, 500.0, "Online X-Ray/Beta Gauge Total Thickness [um]", "600.0"),
        ("Tmr6_WaterTmp", "rChillWaterTemp_ChA_C", "rChillWaterTemp_ChB_C", "rChillWaterTemp_ChC_C",
         "bChillWaterTemp_ChA_Ok", "bChillWaterTemp_ChB_Ok", "bChillWaterTemp_ChC_Ok",
         "rVotedChillWaterTemp_C", 2.0, 95.0, "Primary Chill Roll Cooling Water Supply Temp [deg C]", "800.0"),
    ]

    for idx, (tn, chA, chB, chC, okA, okB, okC, outV, lo, hi, desc, disc_ms) in enumerate(triads, 1):
        a(f"(* --- TMR Triad {idx}: {desc} --- *)")
        a(f"(* Step 1.{idx}.1: Range sanity & hardware channel health validation *)")
        a(f"{tn}_FaultA := (NOT {okA}) OR ({chA} < {lo:.1f}) OR ({chA} > {hi:.1f});")
        a(f"{tn}_FaultB := (NOT {okB}) OR ({chB} < {lo:.1f}) OR ({chB} > {hi:.1f});")
        a(f"{tn}_FaultC := (NOT {okC}) OR ({chC} < {lo:.1f}) OR ({chC} > {hi:.1f});")
        a("")
        a(f"(* Step 1.{idx}.2: Pairwise discrepancy evaluation with deterministic dwell timers [{disc_ms} ms] *)")
        a(f"IF (NOT {tn}_FaultA) AND (NOT {tn}_FaultB) AND (ABS({chA} - {chB}) > {tn}_Tol) THEN")
        a(f"    {tn}_DiscTimerAB_ms := {tn}_DiscTimerAB_ms + rScanTime_ms;")
        a(f"ELSE")
        a(f"    {tn}_DiscTimerAB_ms := 0.0;")
        a(f"END_IF;")
        a(f"IF (NOT {tn}_FaultB) AND (NOT {tn}_FaultC) AND (ABS({chB} - {chC}) > {tn}_Tol) THEN")
        a(f"    {tn}_DiscTimerBC_ms := {tn}_DiscTimerBC_ms + rScanTime_ms;")
        a(f"ELSE")
        a(f"    {tn}_DiscTimerBC_ms := 0.0;")
        a(f"END_IF;")
        a(f"IF (NOT {tn}_FaultA) AND (NOT {tn}_FaultC) AND (ABS({chA} - {chC}) > {tn}_Tol) THEN")
        a(f"    {tn}_DiscTimerAC_ms := {tn}_DiscTimerAC_ms + rScanTime_ms;")
        a(f"ELSE")
        a(f"    {tn}_DiscTimerAC_ms := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 1.{idx}.3: Isolate single-channel outlier when two channels agree *)")
        a(f"IF ({tn}_DiscTimerAB_ms >= {disc_ms}) AND ({tn}_DiscTimerAC_ms >= {disc_ms}) AND ({tn}_DiscTimerBC_ms < {disc_ms}) THEN")
        a(f"    {tn}_FaultA := TRUE;")
        a(f"END_IF;")
        a(f"IF ({tn}_DiscTimerAB_ms >= {disc_ms}) AND ({tn}_DiscTimerBC_ms >= {disc_ms}) AND ({tn}_DiscTimerAC_ms < {disc_ms}) THEN")
        a(f"    {tn}_FaultB := TRUE;")
        a(f"END_IF;")
        a(f"IF ({tn}_DiscTimerAC_ms >= {disc_ms}) AND ({tn}_DiscTimerBC_ms >= {disc_ms}) AND ({tn}_DiscTimerAB_ms < {disc_ms}) THEN")
        a(f"    {tn}_FaultC := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 1.{idx}.4: Mode arbitration & bumpless median/average selection *)")
        a(f"{tn}_PrevVoted := {outV};")
        a(f"IF (NOT {tn}_FaultA) AND (NOT {tn}_FaultB) AND (NOT {tn}_FaultC) THEN")
        a(f"    {tn}_Mode := 0; (* Full 2oo3 Median Voting *)")
        a(f"    IF (({chA} <= {chB}) AND ({chB} <= {chC})) OR (({chC} <= {chB}) AND ({chB} <= {chA})) THEN")
        a(f"        {outV} := {chB};")
        a(f"    ELSIF (({chB} <= {chA}) AND ({chA} <= {chC})) OR (({chC} <= {chA}) AND ({chA} <= {chB})) THEN")
        a(f"        {outV} := {chA};")
        a(f"    ELSE")
        a(f"        {outV} := {chC};")
        a(f"    END_IF;")
        a(f"    {tn}_LastValid := {outV};")
        a(f"ELSIF (NOT {tn}_FaultA) AND (NOT {tn}_FaultB) AND {tn}_FaultC THEN")
        a(f"    {tn}_Mode := 1; (* Degraded 1oo2 A-B *)")
        a(f"    bTmrAnyDegraded := TRUE;")
        a(f"    {outV} := 0.85 * (0.5 * ({chA} + {chB})) + 0.15 * {tn}_PrevVoted;")
        a(f"    {tn}_LastValid := {outV};")
        a(f"ELSIF {tn}_FaultA AND (NOT {tn}_FaultB) AND (NOT {tn}_FaultC) THEN")
        a(f"    {tn}_Mode := 2; (* Degraded 1oo2 B-C *)")
        a(f"    bTmrAnyDegraded := TRUE;")
        a(f"    {outV} := 0.85 * (0.5 * ({chB} + {chC})) + 0.15 * {tn}_PrevVoted;")
        a(f"    {tn}_LastValid := {outV};")
        a(f"ELSIF (NOT {tn}_FaultA) AND {tn}_FaultB AND (NOT {tn}_FaultC) THEN")
        a(f"    {tn}_Mode := 3; (* Degraded 1oo2 A-C *)")
        a(f"    bTmrAnyDegraded := TRUE;")
        a(f"    {outV} := 0.85 * (0.5 * ({chA} + {chC})) + 0.15 * {tn}_PrevVoted;")
        a(f"    {tn}_LastValid := {outV};")
        a(f"ELSIF (NOT {tn}_FaultA) AND {tn}_FaultB AND {tn}_FaultC THEN")
        a(f"    {tn}_Mode := 4; (* Degraded 1oo1 Ch-A only *)")
        a(f"    bTmrAnyDegraded := TRUE;")
        a(f"    {outV} := 0.70 * {chA} + 0.30 * {tn}_PrevVoted;")
        a(f"    {tn}_LastValid := {outV};")
        a(f"ELSIF {tn}_FaultA AND (NOT {tn}_FaultB) AND {tn}_FaultC THEN")
        a(f"    {tn}_Mode := 4; (* Degraded 1oo1 Ch-B only *)")
        a(f"    bTmrAnyDegraded := TRUE;")
        a(f"    {outV} := 0.70 * {chB} + 0.30 * {tn}_PrevVoted;")
        a(f"    {tn}_LastValid := {outV};")
        a(f"ELSIF {tn}_FaultA AND {tn}_FaultB AND (NOT {tn}_FaultC) THEN")
        a(f"    {tn}_Mode := 4; (* Degraded 1oo1 Ch-C only *)")
        a(f"    bTmrAnyDegraded := TRUE;")
        a(f"    {outV} := 0.70 * {chC} + 0.30 * {tn}_PrevVoted;")
        a(f"    {tn}_LastValid := {outV};")
        a(f"ELSE")
        a(f"    {tn}_Mode := 5; (* Complete Triad Failure: Hold Last Valid *)")
        a(f"    bTmrAnyDegraded := TRUE;")
        a(f"    bTmrAnyFault := TRUE;")
        a(f"    {outV} := {tn}_LastValid;")
        a(f"END_IF;")
        a("")

    a("(* --- 7-Extruder Melt Mass Throughput & Layer Distribution Aggregation --- *)")
    a("rTotalMassFlow_kgh := rExtA_MassFlow_kgh + rExtB_MassFlow_kgh + rExtC_MassFlow_kgh + rExtD_MassFlow_kgh + rExtE_MassFlow_kgh + rExtF_MassFlow_kgh + rExtG_MassFlow_kgh;")
    a("IF rTotalMassFlow_kgh > 5.0 THEN")
    for code in ["A", "B", "C", "D", "E", "F", "G"]:
        a(f"    rExt{code}_ActualShare_pct := (rExt{code}_MassFlow_kgh / rTotalMassFlow_kgh) * 100.0;")
    a("ELSE")
    for code in ["A", "B", "C", "D", "E", "F", "G"]:
        a(f"    rExt{code}_ActualShare_pct := rExt{code}_TargetShare_pct;")
    a("END_IF;")
    a("")
    a("(* Compute live draw-down ratio and neck-in mapping factor *)")
    a("IF rTargetThickness_um > 1.0 THEN")
    a("    rEstDrawDownRatio := 1000.0 / rTargetThickness_um;")
    a("ELSE")
    a("    rEstDrawDownRatio := 8.33;")
    a("END_IF;")
    a("IF rTargetDieWidth_mm > 100.0 THEN")
    a("    rEstNeckInFactor := (rTargetDieWidth_mm - rMeasuredNeckIn_mm) / rTargetDieWidth_mm;")
    a("    IF rEstNeckInFactor < 0.70 THEN")
    a("        rEstNeckInFactor := 0.70;")
    a("    ELSIF rEstNeckInFactor > 0.99 THEN")
    a("        rEstNeckInFactor := 0.99;")
    a("    END_IF;")
    a("ELSE")
    a("    rEstNeckInFactor := 0.92;")
    a("END_IF;")
    a("")

    return "\n".join(lines) + "\n"

if __name__ == "__main__":
    txt = generate_p2_tmr()
    print(f"p2_tmr length: {len(txt):,} chars")
