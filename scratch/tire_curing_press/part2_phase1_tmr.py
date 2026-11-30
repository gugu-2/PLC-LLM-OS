"""
Part 2: Phase 1 - Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers
and Bumpless Degradation across 6 Sensor Triads (18 physical channels).
"""


def _build_triad_block(
    title: str,
    unit: str,
    ch_a: str,
    ch_b: str,
    ch_c: str,
    hw_a: str,
    hw_b: str,
    hw_c: str,
    lo_lim: float,
    hi_lim: float,
    tol_var: str,
    t12_var: str,
    t23_var: str,
    t13_var: str,
    mode_var: str,
    fault_var: str,
    prev_var: str,
    out_var: str,
    tau_s: float,
    prefix: str,
) -> list:
    lines = []
    a = lines.append
    a(f"(* --- {title} [{unit}] --- *)")
    a(f"b{prefix}_ValidA := {hw_a} AND ({ch_a} >= {lo_lim:.2f}) AND ({ch_a} <= {hi_lim:.2f});")
    a(f"b{prefix}_ValidB := {hw_b} AND ({ch_b} >= {lo_lim:.2f}) AND ({ch_b} <= {hi_lim:.2f});")
    a(f"b{prefix}_ValidC := {hw_c} AND ({ch_c} >= {lo_lim:.2f}) AND ({ch_c} <= {hi_lim:.2f});")
    a("")
    a(f"(* Pairwise absolute deviation checks against [{unit}] discrepancy tolerance *)")
    a(f"r{prefix}_D12 := ABS({ch_a} - {ch_b});")
    a(f"r{prefix}_D23 := ABS({ch_b} - {ch_c});")
    a(f"r{prefix}_D13 := ABS({ch_a} - {ch_c});")
    a("")
    a(f"IF b{prefix}_ValidA AND b{prefix}_ValidB AND (r{prefix}_D12 > {tol_var}) THEN")
    a(f"    {t12_var} := MIN({t12_var} + rScanTime_ms, 5000.0);")
    a(f"ELSE")
    a(f"    {t12_var} := MAX({t12_var} - rScanTime_ms * 2.0, 0.0);")
    a(f"END_IF;")
    a(f"IF b{prefix}_ValidB AND b{prefix}_ValidC AND (r{prefix}_D23 > {tol_var}) THEN")
    a(f"    {t23_var} := MIN({t23_var} + rScanTime_ms, 5000.0);")
    a(f"ELSE")
    a(f"    {t23_var} := MAX({t23_var} - rScanTime_ms * 2.0, 0.0);")
    a(f"END_IF;")
    a(f"IF b{prefix}_ValidA AND b{prefix}_ValidC AND (r{prefix}_D13 > {tol_var}) THEN")
    a(f"    {t13_var} := MIN({t13_var} + rScanTime_ms, 5000.0);")
    a(f"ELSE")
    a(f"    {t13_var} := MAX({t13_var} - rScanTime_ms * 2.0, 0.0);")
    a(f"END_IF;")
    a("")
    a(f"b{prefix}_Disc12 := ({t12_var} >= rTMR_DiscrepTime_ms);")
    a(f"b{prefix}_Disc23 := ({t23_var} >= rTMR_DiscrepTime_ms);")
    a(f"b{prefix}_Disc13 := ({t13_var} >= rTMR_DiscrepTime_ms);")
    a("")
    a(f"(* Isolate single drifting channel when two pairwise discrepancy timers trip *)")
    a(f"b{prefix}_ChA_OK := b{prefix}_ValidA AND NOT (b{prefix}_Disc12 AND b{prefix}_Disc13 AND NOT b{prefix}_Disc23);")
    a(f"b{prefix}_ChB_OK := b{prefix}_ValidB AND NOT (b{prefix}_Disc12 AND b{prefix}_Disc23 AND NOT b{prefix}_Disc13);")
    a(f"b{prefix}_ChC_OK := b{prefix}_ValidC AND NOT (b{prefix}_Disc13 AND b{prefix}_Disc23 AND NOT b{prefix}_Disc12);")
    a("")
    a(f"i{prefix}_OKCount := BOOL_TO_INT(b{prefix}_ChA_OK) + BOOL_TO_INT(b{prefix}_ChB_OK) + BOOL_TO_INT(b{prefix}_ChC_OK);")
    a("")
    a(f"IF i{prefix}_OKCount = 3 THEN")
    a(f"    (* True 2oo3 Median Selection for maximum common-mode & spike rejection *)")
    a(f"    IF (({ch_a} >= {ch_b}) AND ({ch_a} <= {ch_c})) OR (({ch_a} <= {ch_b}) AND ({ch_a} >= {ch_c})) THEN")
    a(f"        r{prefix}_RawVoted := {ch_a};")
    a(f"    ELSIF (({ch_b} >= {ch_a}) AND ({ch_b} <= {ch_c})) OR (({ch_b} <= {ch_a}) AND ({ch_b} >= {ch_c})) THEN")
    a(f"        r{prefix}_RawVoted := {ch_b};")
    a(f"    ELSE")
    a(f"        r{prefix}_RawVoted := {ch_c};")
    a(f"    END_IF;")
    a(f"    {mode_var} := 3;")
    a(f"    {fault_var} := FALSE;")
    a(f"ELSIF i{prefix}_OKCount = 2 THEN")
    a(f"    (* Degraded 1oo2 Mean Selection with cross-pair fault isolation *)")
    a(f"    IF b{prefix}_ChA_OK AND b{prefix}_ChB_OK THEN")
    a(f"        r{prefix}_RawVoted := 0.5 * ({ch_a} + {ch_b});")
    a(f"    ELSIF b{prefix}_ChB_OK AND b{prefix}_ChC_OK THEN")
    a(f"        r{prefix}_RawVoted := 0.5 * ({ch_b} + {ch_c});")
    a(f"    ELSE")
    a(f"        r{prefix}_RawVoted := 0.5 * ({ch_a} + {ch_c});")
    a(f"    END_IF;")
    a(f"    {mode_var} := 2;")
    a(f"    {fault_var} := FALSE;")
    a(f"ELSIF i{prefix}_OKCount = 1 THEN")
    a(f"    (* Critical 1oo1 Last-Good Channel Hold *)")
    a(f"    IF b{prefix}_ChA_OK THEN")
    a(f"        r{prefix}_RawVoted := {ch_a};")
    a(f"    ELSIF b{prefix}_ChB_OK THEN")
    a(f"        r{prefix}_RawVoted := {ch_b};")
    a(f"    ELSE")
    a(f"        r{prefix}_RawVoted := {ch_c};")
    a(f"    END_IF;")
    a(f"    {mode_var} := 1;")
    a(f"    {fault_var} := FALSE;")
    a(f"ELSE")
    a(f"    (* Total Triad Loss: Hold last safe value and assert TMR Fault *)")
    a(f"    r{prefix}_RawVoted := {prev_var};")
    a(f"    {mode_var} := 0;")
    a(f"    {fault_var} := TRUE;")
    a(f"END_IF;")
    a("")
    a(f"(* Bumpless first-order transition filter (tau = {tau_s:.3f} [s]) *)")
    a(f"r{prefix}_AlphaFilt := rDt_s / ({tau_s:.4f} + rDt_s);")
    a(f"{out_var} := {prev_var} + r{prefix}_AlphaFilt * (r{prefix}_RawVoted - {prev_var});")
    a(f"{prev_var} := {out_var};")
    a("")
    return lines


def generate_part2_vars() -> str:
    """Extra scratch variables needed in VAR block for Phase 1 TMR logic."""
    prefixes = ["TMR_CF", "TMR_HP", "TMR_PA", "TMR_TA", "TMR_PB", "TMR_TB"]
    lines = ["    (* --- Phase 1 TMR Local Scratch Variables --- *)"]
    for p in prefixes:
        lines.append(f"    b{p}_ValidA, b{p}_ValidB, b{p}_ValidC : BOOL := TRUE;")
        lines.append(f"    b{p}_Disc12, b{p}_Disc23, b{p}_Disc13 : BOOL := FALSE;")
        lines.append(f"    b{p}_ChA_OK, b{p}_ChB_OK, b{p}_ChC_OK : BOOL := TRUE;")
        lines.append(f"    r{p}_D12, r{p}_D23, r{p}_D13        : REAL := 0.0;")
        lines.append(f"    r{p}_RawVoted, r{p}_AlphaFilt     : REAL := 0.0;")
        lines.append(f"    i{p}_OKCount                      : INT := 3;")
    return "\n".join(lines)


def generate_part2_body() -> str:
    lines = []
    a = lines.append
    a("(* ============================================================================ *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)")
    a("(*          AND BUMPLESS DEGRADATION ACROSS 6 SENSOR TRIADS (18 CHANNELS)       *)")
    a("(* ============================================================================ *)")
    a("")
    triads = [
        ("TRIAD 1: MAIN HYDRAULIC DOME CLAMPING FORCE", "kN",
         "rClampForce_ChA_kN", "rClampForce_ChB_kN", "rClampForce_ChC_kN",
         "bClampForce_ChA_HWOK", "bClampForce_ChB_HWOK", "bClampForce_ChC_HWOK",
         -50.0, 15000.0, "rTMR_Tol_Clamp_kN",
         "rTMR_Clamp_Timer12_ms", "rTMR_Clamp_Timer23_ms", "rTMR_Clamp_Timer13_ms",
         "iTMR_Mode_Clamp", "bTMR_Fault_Clamp", "rTMR_ClampPrev_kN", "rVoted_ClampForce_kN", 0.025, "TMR_CF"),
        ("TRIAD 2: MAIN DOME HYDRAULIC SYSTEM PRESSURE", "bar",
         "rHydDomePress_ChA_bar", "rHydDomePress_ChB_bar", "rHydDomePress_ChC_bar",
         "bHydDomePress_ChA_HWOK", "bHydDomePress_ChB_HWOK", "bHydDomePress_ChC_HWOK",
         -1.0, 400.0, "rTMR_Tol_HydPress_bar",
         "rTMR_Hyd_Timer12_ms", "rTMR_Hyd_Timer23_ms", "rTMR_Hyd_Timer13_ms",
         "iTMR_Mode_HydPress", "bTMR_Fault_HydPress", "rTMR_HydPrev_bar", "rVoted_HydDomePress_bar", 0.020, "TMR_HP"),
        ("TRIAD 3: CAVITY A INTERNAL BLADDER PRESSURE", "bar",
         "rBladderPressA_ChA_bar", "rBladderPressA_ChB_bar", "rBladderPressA_ChC_bar",
         "bBladderPressA_ChA_HWOK", "bBladderPressA_ChB_HWOK", "bBladderPressA_ChC_HWOK",
         -1.0, 35.0, "rTMR_Tol_BladPress_bar",
         "rTMR_PA_Timer12_ms", "rTMR_PA_Timer23_ms", "rTMR_PA_Timer13_ms",
         "iTMR_Mode_BladPressA", "bTMR_Fault_BladPressA", "rTMR_PAPrev_bar", "rVoted_BladderPressA_bar", 0.030, "TMR_PA"),
        ("TRIAD 4: CAVITY A INTERNAL BLADDER TEMPERATURE", "deg C",
         "rBladderTempA_ChA_degC", "rBladderTempA_ChB_degC", "rBladderTempA_ChC_degC",
         "bBladderTempA_ChA_HWOK", "bBladderTempA_ChB_HWOK", "bBladderTempA_ChC_HWOK",
         0.0, 260.0, "rTMR_Tol_BladTemp_degC",
         "rTMR_TA_Timer12_ms", "rTMR_TA_Timer23_ms", "rTMR_TA_Timer13_ms",
         "iTMR_Mode_BladTempA", "bTMR_Fault_BladTempA", "rTMR_TAPrev_degC", "rVoted_BladderTempA_degC", 0.050, "TMR_TA"),
        ("TRIAD 5: CAVITY B INTERNAL BLADDER PRESSURE", "bar",
         "rBladderPressB_ChA_bar", "rBladderPressB_ChB_bar", "rBladderPressB_ChC_bar",
         "bBladderPressB_ChA_HWOK", "bBladderPressB_ChB_HWOK", "bBladderPressB_ChC_HWOK",
         -1.0, 35.0, "rTMR_Tol_BladPress_bar",
         "rTMR_PB_Timer12_ms", "rTMR_PB_Timer23_ms", "rTMR_PB_Timer13_ms",
         "iTMR_Mode_BladPressB", "bTMR_Fault_BladPressB", "rTMR_PBPrev_bar", "rVoted_BladderPressB_bar", 0.030, "TMR_PB"),
        ("TRIAD 6: CAVITY B INTERNAL BLADDER TEMPERATURE", "deg C",
         "rBladderTempB_ChA_degC", "rBladderTempB_ChB_degC", "rBladderTempB_ChC_degC",
         "bBladderTempB_ChA_HWOK", "bBladderTempB_ChB_HWOK", "bBladderTempB_ChC_HWOK",
         0.0, 260.0, "rTMR_Tol_BladTemp_degC",
         "rTMR_TB_Timer12_ms", "rTMR_TB_Timer23_ms", "rTMR_TB_Timer13_ms",
         "iTMR_Mode_BladTempB", "bTMR_Fault_BladTempB", "rTMR_TBPrev_degC", "rVoted_BladderTempB_degC", 0.050, "TMR_TB"),
    ]
    for t in triads:
        lines.extend(_build_triad_block(*t))

    a("(* Compute aggregate 18-channel TMR diagnostic health index [%] *)")
    a("rTMR_HealthScore_pct := (INT_TO_REAL(iTMR_CF_OKCount + iTMR_HP_OKCount + iTMR_PA_OKCount")
    a("    + iTMR_TA_OKCount + iTMR_PB_OKCount + iTMR_TB_OKCount) / 18.0) * 100.0;")
    a("")
    return "\n".join(lines)
