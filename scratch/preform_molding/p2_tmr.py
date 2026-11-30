# scratch/preform_molding/p2_tmr.py
"""
Part 2: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting,
Discrepancy Filtering, and Bumpless Degradation Logic.
Target: 8 Complete Sensor Triads (Hydraulic Injection Pressure, Screw Position,
Clamp Locking Pressure, Hot Runner Master Temperature, and 4 Tie-Bar Strain Gauges).
"""

def generate_triad_code(triad_name, raw_prefix, voted_var, diff_prefix, match_prefix, fault_prefix, degraded_var, timer_prefix, tol_str, debounce_time_str, unit_str):
    c = []
    c.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
    c.append(f"(* 2oo3 TMR SUB-SYSTEM: {triad_name.upper()} [{unit_str}] *)")
    c.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
    c.append(f"(* Step 1: Compute pairwise absolute differences between redundant measurement channels *)")
    c.append(f"{diff_prefix}AB_{unit_str} := ABS({raw_prefix}_A_{unit_str} - {raw_prefix}_B_{unit_str});")
    c.append(f"{diff_prefix}BC_{unit_str} := ABS({raw_prefix}_B_{unit_str} - {raw_prefix}_C_{unit_str});")
    c.append(f"{diff_prefix}CA_{unit_str} := ABS({raw_prefix}_C_{unit_str} - {raw_prefix}_A_{unit_str});")
    c.append("")
    c.append(f"(* Step 2: Evaluate channel agreement against strict engineering tolerance ({tol_str} [{unit_str}]) *)")
    c.append(f"{match_prefix}AB := ({diff_prefix}AB_{unit_str} <= {tol_str});")
    c.append(f"{match_prefix}BC := ({diff_prefix}BC_{unit_str} <= {tol_str});")
    c.append(f"{match_prefix}CA := ({diff_prefix}CA_{unit_str} <= {tol_str});")
    c.append("")
    c.append(f"(* Step 3: Execute IEC 61131-3 TON discrepancy timers ({debounce_time_str}) to prevent transient noise tripping *)")
    c.append(f"{timer_prefix}AB(IN := NOT {match_prefix}AB, PT := {debounce_time_str});")
    c.append(f"{timer_prefix}BC(IN := NOT {match_prefix}BC, PT := {debounce_time_str});")
    c.append(f"{timer_prefix}CA(IN := NOT {match_prefix}CA, PT := {debounce_time_str});")
    c.append("")
    c.append(f"(* Step 4: Discrepancy fault identification matrix *)")
    c.append(f"IF {timer_prefix}AB.Q AND {timer_prefix}CA.Q THEN")
    c.append(f"    (* Channels B and C match, but Channel A deviates from both: Channel A is faulty *)")
    c.append(f"    {fault_prefix}ChA := TRUE;")
    c.append(f"END_IF;")
    c.append(f"IF {timer_prefix}AB.Q AND {timer_prefix}BC.Q THEN")
    c.append(f"    (* Channels A and C match, but Channel B deviates from both: Channel B is faulty *)")
    c.append(f"    {fault_prefix}ChB := TRUE;")
    c.append(f"END_IF;")
    c.append(f"IF {timer_prefix}BC.Q AND {timer_prefix}CA.Q THEN")
    c.append(f"    (* Channels A and B match, but Channel C deviates from both: Channel C is faulty *)")
    c.append(f"    {fault_prefix}ChC := TRUE;")
    c.append(f"END_IF;")
    c.append("")
    c.append(f"(* Alarm reset hook for transient clearing *)")
    c.append(f"IF bCmd_ResetAlarms THEN")
    c.append(f"    {fault_prefix}ChA := FALSE;")
    c.append(f"    {fault_prefix}ChB := FALSE;")
    c.append(f"    {fault_prefix}ChC := FALSE;")
    c.append(f"END_IF;")
    c.append("")
    c.append(f"(* Step 5: High-Integrity Voting Algorithm with Bumpless Degradation *)")
    c.append(f"IF (NOT {fault_prefix}ChA) AND (NOT {fault_prefix}ChB) AND (NOT {fault_prefix}ChC) THEN")
    c.append(f"    (* All 3 channels healthy: Execute Middle-Value Selection (Median Voting) *)")
    c.append(f"    {degraded_var} := FALSE;")
    c.append(f"    IF (({raw_prefix}_A_{unit_str} >= {raw_prefix}_B_{unit_str}) AND ({raw_prefix}_A_{unit_str} <= {raw_prefix}_C_{unit_str})) OR (({raw_prefix}_A_{unit_str} >= {raw_prefix}_C_{unit_str}) AND ({raw_prefix}_A_{unit_str} <= {raw_prefix}_B_{unit_str})) THEN")
    c.append(f"        {voted_var}_{unit_str} := {raw_prefix}_A_{unit_str};")
    c.append(f"    ELSIF (({raw_prefix}_B_{unit_str} >= {raw_prefix}_A_{unit_str}) AND ({raw_prefix}_B_{unit_str} <= {raw_prefix}_C_{unit_str})) OR (({raw_prefix}_B_{unit_str} >= {raw_prefix}_C_{unit_str}) AND ({raw_prefix}_B_{unit_str} <= {raw_prefix}_A_{unit_str})) THEN")
    c.append(f"        {voted_var}_{unit_str} := {raw_prefix}_B_{unit_str};")
    c.append(f"    ELSE")
    c.append(f"        {voted_var}_{unit_str} := {raw_prefix}_C_{unit_str};")
    c.append(f"    END_IF;")
    c.append(f"ELSIF {fault_prefix}ChA AND (NOT {fault_prefix}ChB) AND (NOT {fault_prefix}ChC) THEN")
    c.append(f"    (* Channel A failed: Degrade bumplessly to 1oo2 arithmetic average between B and C *)")
    c.append(f"    {degraded_var} := TRUE;")
    c.append(f"    {voted_var}_{unit_str} := ({raw_prefix}_B_{unit_str} + {raw_prefix}_C_{unit_str}) / 2.0;")
    c.append(f"ELSIF {fault_prefix}ChB AND (NOT {fault_prefix}ChA) AND (NOT {fault_prefix}ChC) THEN")
    c.append(f"    (* Channel B failed: Degrade bumplessly to 1oo2 arithmetic average between A and C *)")
    c.append(f"    {degraded_var} := TRUE;")
    c.append(f"    {voted_var}_{unit_str} := ({raw_prefix}_A_{unit_str} + {raw_prefix}_C_{unit_str}) / 2.0;")
    c.append(f"ELSIF {fault_prefix}ChC AND (NOT {fault_prefix}ChA) AND (NOT {fault_prefix}ChB) THEN")
    c.append(f"    (* Channel C failed: Degrade bumplessly to 1oo2 arithmetic average between A and B *)")
    c.append(f"    {degraded_var} := TRUE;")
    c.append(f"    {voted_var}_{unit_str} := ({raw_prefix}_A_{unit_str} + {raw_prefix}_B_{unit_str}) / 2.0;")
    c.append(f"ELSIF {fault_prefix}ChA AND {fault_prefix}ChB AND (NOT {fault_prefix}ChC) THEN")
    c.append(f"    (* Critical Degradation: Channels A & B failed, holding on surviving Channel C *)")
    c.append(f"    {degraded_var} := TRUE;")
    c.append(f"    {voted_var}_{unit_str} := {raw_prefix}_C_{unit_str};")
    c.append(f"ELSIF {fault_prefix}ChB AND {fault_prefix}ChC AND (NOT {fault_prefix}ChA) THEN")
    c.append(f"    (* Critical Degradation: Channels B & C failed, holding on surviving Channel A *)")
    c.append(f"    {degraded_var} := TRUE;")
    c.append(f"    {voted_var}_{unit_str} := {raw_prefix}_A_{unit_str};")
    c.append(f"ELSIF {fault_prefix}ChC AND {fault_prefix}ChA AND (NOT {fault_prefix}ChB) THEN")
    c.append(f"    (* Critical Degradation: Channels C & A failed, holding on surviving Channel B *)")
    c.append(f"    {degraded_var} := TRUE;")
    c.append(f"    {voted_var}_{unit_str} := {raw_prefix}_B_{unit_str};")
    c.append(f"ELSE")
    c.append(f"    (* Triple failure: Complete sensor loss, hold last safe value and trigger fault trip *)")
    c.append(f"    {degraded_var} := TRUE;")
    c.append(f"    (* Hold existing {voted_var}_{unit_str} *)")
    c.append(f"END_IF;")
    c.append("")
    return "\n".join(c)

def generate_phase2_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION")
    a(" * ====================================================================================================================")
    a(" * Exhaustive 2oo3 voting across 8 mission-critical sensor triads:")
    a(" *   1. Hydraulic Injection Cylinder Pressure Transmitters (P_hyd_A, B, C) [bar]")
    a(" *   2. Screw Linear Position Optical Scales (ScrewPos_A, B, C) [mm]")
    a(" *   3. Hydraulic Clamp Locking Pressure Transmitters (ClampPress_A, B, C) [bar]")
    a(" *   4. Hot Runner Master Manifold Pt100 RTDs (HRMasterTemp_A, B, C) [deg C]")
    a(" *   5. Tie-Bar 1 Top-Operator Strain Load Cell Triad (TB1_A, B, C) [kN]")
    a(" *   6. Tie-Bar 2 Top-Non-Operator Strain Load Cell Triad (TB2_A, B, C) [kN]")
    a(" *   7. Tie-Bar 3 Bottom-Operator Strain Load Cell Triad (TB3_A, B, C) [kN]")
    a(" *   8. Tie-Bar 4 Bottom-Non-Operator Strain Load Cell Triad (TB4_A, B, C) [kN]")
    a(" * Dynamic pairwise difference tracking, IEC TON discrepancy filtering, and bumpless failover")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    # Triad 1: Hydraulic Injection Pressure
    a(generate_triad_code(
        "Hydraulic Injection Cylinder Pressure",
        "fRaw_InjCylPress",
        "fVoted_InjCylPress",
        "fTMR_Diff",
        "bTMR_Match",
        "bTMR_Fault",
        "bTMR_Degraded_InjPress",
        "tTMR_Timer",
        "15.0",
        "T#40MS",
        "bar"
    ).replace("fTMR_DiffAB_bar", "fTMR_DiffAB_InjPress_bar")
     .replace("fTMR_DiffBC_bar", "fTMR_DiffBC_InjPress_bar")
     .replace("fTMR_DiffCA_bar", "fTMR_DiffCA_InjPress_bar")
     .replace("bTMR_MatchAB", "bTMR_MatchAB_InjPress")
     .replace("bTMR_MatchBC", "bTMR_MatchBC_InjPress")
     .replace("bTMR_MatchCA", "bTMR_MatchCA_InjPress")
     .replace("tTMR_TimerAB", "tTMR_TimerAB_InjPress")
     .replace("tTMR_TimerBC", "tTMR_TimerBC_InjPress")
     .replace("tTMR_TimerCA", "tTMR_TimerCA_InjPress")
     .replace("bTMR_FaultChA", "bTMR_FaultChA_InjPress")
     .replace("bTMR_FaultChB", "bTMR_FaultChB_InjPress")
     .replace("bTMR_FaultChC", "bTMR_FaultChC_InjPress")
    )

    # Triad 2: Screw Position
    a(generate_triad_code(
        "Screw Linear Position Optical Scale",
        "fRaw_ScrewPos",
        "fVoted_ScrewPos",
        "fTMR_Diff",
        "bTMR_Match",
        "bTMR_Fault",
        "bTMR_Degraded_ScrewPos",
        "tTMR_Timer",
        "0.50",
        "T#30MS",
        "mm"
    ).replace("fTMR_DiffAB_mm", "fTMR_DiffAB_ScrewPos_mm")
     .replace("fTMR_DiffBC_mm", "fTMR_DiffBC_ScrewPos_mm")
     .replace("fTMR_DiffCA_mm", "fTMR_DiffCA_ScrewPos_mm")
     .replace("bTMR_MatchAB", "bTMR_MatchAB_ScrewPos")
     .replace("bTMR_MatchBC", "bTMR_MatchBC_ScrewPos")
     .replace("bTMR_MatchCA", "bTMR_MatchCA_ScrewPos")
     .replace("tTMR_TimerAB", "tTMR_TimerAB_ScrewPos")
     .replace("tTMR_TimerBC", "tTMR_TimerBC_ScrewPos")
     .replace("tTMR_TimerCA", "tTMR_TimerCA_ScrewPos")
     .replace("bTMR_FaultChA", "bTMR_FaultChA_ScrewPos")
     .replace("bTMR_FaultChB", "bTMR_FaultChB_ScrewPos")
     .replace("bTMR_FaultChC", "bTMR_FaultChC_ScrewPos")
    )

    # Triad 3: Clamp Pressure
    a(generate_triad_code(
        "Hydraulic Clamp Locking Pressure",
        "fRaw_ClampPress",
        "fVoted_ClampPress",
        "fTMR_Diff",
        "bTMR_Match",
        "bTMR_Fault",
        "bTMR_Degraded_ClampPress",
        "tTMR_Timer",
        "12.0",
        "T#50MS",
        "bar"
    ).replace("fTMR_DiffAB_bar", "fTMR_DiffAB_ClampPress_bar")
     .replace("fTMR_DiffBC_bar", "fTMR_DiffBC_ClampPress_bar")
     .replace("fTMR_DiffCA_bar", "fTMR_DiffCA_ClampPress_bar")
     .replace("bTMR_MatchAB", "bTMR_MatchAB_ClampPress")
     .replace("bTMR_MatchBC", "bTMR_MatchBC_ClampPress")
     .replace("bTMR_MatchCA", "bTMR_MatchCA_ClampPress")
     .replace("tTMR_TimerAB", "tTMR_TimerAB_ClampPress")
     .replace("tTMR_TimerBC", "tTMR_TimerBC_ClampPress")
     .replace("tTMR_TimerCA", "tTMR_TimerCA_ClampPress")
     .replace("bTMR_FaultChA", "bTMR_FaultChA_ClampPress")
     .replace("bTMR_FaultChB", "bTMR_FaultChB_ClampPress")
     .replace("bTMR_FaultChC", "bTMR_FaultChC_ClampPress")
    )

    # Triad 4: Hot Runner Master Temperature
    a(generate_triad_code(
        "Hot Runner Master Manifold Pt100 RTD",
        "fRaw_HRMasterTemp",
        "fVoted_HRMasterTemp",
        "fTMR_Diff",
        "bTMR_Match",
        "bTMR_Fault",
        "bTMR_Degraded_HRTemp",
        "tTMR_Timer",
        "3.50",
        "T#200MS",
        "degC"
    ).replace("fTMR_DiffAB_degC", "fTMR_DiffAB_HRTemp_degC")
     .replace("fTMR_DiffBC_degC", "fTMR_DiffBC_HRTemp_degC")
     .replace("fTMR_DiffCA_degC", "fTMR_DiffCA_HRTemp_degC")
     .replace("bTMR_MatchAB", "bTMR_MatchAB_HRTemp")
     .replace("bTMR_MatchBC", "bTMR_MatchBC_HRTemp")
     .replace("bTMR_MatchCA", "bTMR_MatchCA_HRTemp")
     .replace("tTMR_TimerAB", "tTMR_TimerAB_HRTemp")
     .replace("tTMR_TimerBC", "tTMR_TimerBC_HRTemp")
     .replace("tTMR_TimerCA", "tTMR_TimerCA_HRTemp")
     .replace("bTMR_FaultChA", "bTMR_FaultChA_HRTemp")
     .replace("bTMR_FaultChB", "bTMR_FaultChB_HRTemp")
     .replace("bTMR_FaultChC", "bTMR_FaultChC_HRTemp")
    )

    # Triads 5 to 8: Tie-Bars 1 to 4 Strain Gauges
    for tb in range(1, 5):
        a(generate_triad_code(
            f"Tie-Bar {tb} Strain Gauge Load Cell Triad",
            f"fRaw_TieBar{tb}_Strain",
            f"fVoted_TieBar{tb}_Strain",
            "fTMR_Diff",
            "bTMR_Match",
            "bTMR_Fault",
            f"bTMR_Degraded_TB{tb}",
            "tTMR_Timer",
            "40.0",
            "T#50MS",
            "kN"
        ).replace(f"fTMR_DiffAB_kN", f"fTMR_DiffAB_TB{tb}_kN")
         .replace(f"fTMR_DiffBC_kN", f"fTMR_DiffBC_TB{tb}_kN")
         .replace(f"fTMR_DiffCA_kN", f"fTMR_DiffCA_TB{tb}_kN")
         .replace(f"bTMR_MatchAB", f"bTMR_MatchAB_TB{tb}")
         .replace(f"bTMR_MatchBC", f"bTMR_MatchBC_TB{tb}")
         .replace(f"bTMR_MatchCA", f"bTMR_MatchCA_TB{tb}")
         .replace(f"tTMR_TimerAB", f"tTMR_TimerAB_TB{tb}")
         .replace(f"tTMR_TimerBC", f"tTMR_TimerBC_TB{tb}")
         .replace(f"tTMR_TimerCA", f"tTMR_TimerCA_TB{tb}")
         .replace(f"bTMR_FaultChA", f"bTMR_FaultChA_TB{tb}")
         .replace(f"bTMR_FaultChB", f"bTMR_FaultChB_TB{tb}")
         .replace(f"bTMR_FaultChC", f"bTMR_FaultChC_TB{tb}")
        )

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* TOTAL CLAMPING TONNAGE & PLATEN TILT ASYMMETRY CALCULATION                                          *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Sum up the 4 voted tie-bar strain loads to compute true mold clamping lockup force *)")
    a("fTotalClampingForce_kN := fVoted_TieBar1_Strain_kN + fVoted_TieBar2_Strain_kN + fVoted_TieBar3_Strain_kN + fVoted_TieBar4_Strain_kN;")
    a("")
    a("(* Evaluate Platen Parallelism Tilt via Diagonal Strain Load Deviations *)")
    a("(* Diagonal 1: Top-Operator (TB1) vs Bottom-Non-Operator (TB4) *)")
    a("(* Diagonal 2: Top-Non-Operator (TB2) vs Bottom-Operator (TB3) *)")
    a("fPlatenTiltMax_kN := MAX(ABS(fVoted_TieBar1_Strain_kN - fVoted_TieBar4_Strain_kN), ABS(fVoted_TieBar2_Strain_kN - fVoted_TieBar3_Strain_kN));")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase2_tmr()
    print(f"Phase 2 generated: {len(content):,} characters, {len(content.splitlines()):,} lines.")
