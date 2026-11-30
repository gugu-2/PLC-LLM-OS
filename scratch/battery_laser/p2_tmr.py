"""
Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation
"""
from p0_config import banner


def build_tmr() -> str:
    parts = []
    parts.append(banner(
        "PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION",
        "6 PHYSICAL SENSOR TRIADS: LVDT [mm], CLAMP FORCE [kN], LASER PWR [kW], MELT PYRO [deg C], PRESS A/B [bar]"
    ))

    # First-scan & cycle clock normalization
    parts.append(
        "(* --- DETERMINISTIC SCAN TIME NORMALIZATION & FIRST-SCAN GUARD --- *)\n"
        "udiScanCounter := udiScanCounter + 1;\n"
        "IF lrScanTime_ms < 0.5 THEN\n"
        "    lrDt_s := 0.0005;\n"
        "ELSIF lrScanTime_ms > 50.0 THEN\n"
        "    lrDt_s := 0.050;\n"
        "ELSE\n"
        "    lrDt_s := lrScanTime_ms * 0.001;\n"
        "END_IF;\n\n"
    )

    triad_specs = [
        {
            "key": "Lvdt",
            "desc": "Pneumatic Module Clamp LVDT Position Triad",
            "unit": "[mm]",
            "in_a": "lrClampLvdtPos_ChA_mm",
            "in_b": "lrClampLvdtPos_ChB_mm",
            "in_c": "lrClampLvdtPos_ChC_mm",
            "ok_a": "bClampLvdtOk_ChA",
            "ok_b": "bClampLvdtOk_ChB",
            "ok_c": "bClampLvdtOk_ChC",
            "out_var": "lrVotedClampPos_mm",
            "min_val": -2.0,
            "max_val": 160.0,
            "safe_default": 0.0,
            "slew_limit": 2.5,
        },
        {
            "key": "Force",
            "desc": "Module Clamping Load-Cell Force Triad",
            "unit": "[kN]",
            "in_a": "lrClampForce_ChA_kN",
            "in_b": "lrClampForce_ChB_kN",
            "in_c": "lrClampForce_ChC_kN",
            "ok_a": "bClampForceOk_ChA",
            "ok_b": "bClampForceOk_ChB",
            "ok_c": "bClampForceOk_ChC",
            "out_var": "lrVotedClampForce_kN",
            "min_val": -0.5,
            "max_val": 40.0,
            "safe_default": 0.0,
            "slew_limit": 1.2,
        },
        {
            "key": "LaserPwr",
            "desc": "6 kW Yb-Fiber Laser Output Photodiode Triad",
            "unit": "[kW]",
            "in_a": "lrLaserPwr_ChA_kW",
            "in_b": "lrLaserPwr_ChB_kW",
            "in_c": "lrLaserPwr_ChC_kW",
            "ok_a": "bLaserPwrOk_ChA",
            "ok_b": "bLaserPwrOk_ChB",
            "ok_c": "bLaserPwrOk_ChC",
            "out_var": "lrVotedLaserPwr_kW",
            "min_val": -0.05,
            "max_val": 7.5,
            "safe_default": 0.0,
            "slew_limit": 0.8,
        },
        {
            "key": "MeltPyro",
            "desc": "Coaxial Two-Color Melt Pool Pyrometer Triad",
            "unit": "[deg C]",
            "in_a": "lrMeltPyro_ChA_degC",
            "in_b": "lrMeltPyro_ChB_degC",
            "in_c": "lrMeltPyro_ChC_degC",
            "ok_a": "bMeltPyroOk_ChA",
            "ok_b": "bMeltPyroOk_ChB",
            "ok_c": "bMeltPyroOk_ChC",
            "out_var": "lrVotedMeltTemp_degC",
            "min_val": 0.0,
            "max_val": 3200.0,
            "safe_default": 25.0,
            "slew_limit": 120.0,
        },
        {
            "key": "PressA",
            "desc": "2K Gap Filler Part-A Resin Manifold Pressure Triad",
            "unit": "[bar]",
            "in_a": "lrResinPressA_ChA_bar",
            "in_b": "lrResinPressA_ChB_bar",
            "in_c": "lrResinPressA_ChC_bar",
            "ok_a": "bResinPressAOk_ChA",
            "ok_b": "bResinPressAOk_ChB",
            "ok_c": "bResinPressAOk_ChC",
            "out_var": "lrVotedPressA_bar",
            "min_val": -0.5,
            "max_val": 160.0,
            "safe_default": 0.0,
            "slew_limit": 4.0,
        },
        {
            "key": "PressB",
            "desc": "2K Gap Filler Part-B Hardener Manifold Pressure Triad",
            "unit": "[bar]",
            "in_a": "lrHardenerPressB_ChA_bar",
            "in_b": "lrHardenerPressB_ChB_bar",
            "in_c": "lrHardenerPressB_ChC_bar",
            "ok_a": "bHardenerPressBOk_ChA",
            "ok_b": "bHardenerPressBOk_ChB",
            "ok_c": "bHardenerPressBOk_ChC",
            "out_var": "lrVotedPressB_bar",
            "min_val": -0.5,
            "max_val": 160.0,
            "safe_default": 0.0,
            "slew_limit": 4.0,
        },
    ]

    for idx, t in enumerate(triad_specs, start=1):
        k = t["key"]
        u = t["unit"]
        parts.append(f"(* --- TRIAD {idx}: {t['desc']} {u} --- *)\n")
        # 1. Hardware & physical range plausibility check
        parts.append(
            f"IF (NOT {t['ok_a']}) OR ({t['in_a']} < {t['min_val']}) OR ({t['in_a']} > {t['max_val']}) THEN\n"
            f"    bTmr{k}_FaultChA := TRUE;\n"
            f"ELSIF bCmdReset AND {t['ok_a']} AND ({t['in_a']} >= {t['min_val']}) AND ({t['in_a']} <= {t['max_val']}) THEN\n"
            f"    bTmr{k}_FaultChA := FALSE;\n"
            f"END_IF;\n"
            f"IF (NOT {t['ok_b']}) OR ({t['in_b']} < {t['min_val']}) OR ({t['in_b']} > {t['max_val']}) THEN\n"
            f"    bTmr{k}_FaultChB := TRUE;\n"
            f"ELSIF bCmdReset AND {t['ok_b']} AND ({t['in_b']} >= {t['min_val']}) AND ({t['in_b']} <= {t['max_val']}) THEN\n"
            f"    bTmr{k}_FaultChB := FALSE;\n"
            f"END_IF;\n"
            f"IF (NOT {t['ok_c']}) OR ({t['in_c']} < {t['min_val']}) OR ({t['in_c']} > {t['max_val']}) THEN\n"
            f"    bTmr{k}_FaultChC := TRUE;\n"
            f"ELSIF bCmdReset AND {t['ok_c']} AND ({t['in_c']} >= {t['min_val']}) AND ({t['in_c']} <= {t['max_val']}) THEN\n"
            f"    bTmr{k}_FaultChC := FALSE;\n"
            f"END_IF;\n\n"
        )

        # 2. Pairwise channel spread & discrepancy timers
        parts.append(
            f"lrTmr{k}_DiffAB := ABS({t['in_a']} - {t['in_b']});\n"
            f"lrTmr{k}_DiffBC := ABS({t['in_b']} - {t['in_c']});\n"
            f"lrTmr{k}_DiffAC := ABS({t['in_a']} - {t['in_c']});\n\n"
            f"IF (NOT bTmr{k}_FaultChA) AND (NOT bTmr{k}_FaultChB) AND (lrTmr{k}_DiffAB > lrTmr{k}_Tol) THEN\n"
            f"    lrTmr{k}_DiscTimerAB_ms := lrTmr{k}_DiscTimerAB_ms + lrScanTime_ms;\n"
            f"ELSE\n"
            f"    IF lrTmr{k}_DiscTimerAB_ms > 0.0 THEN\n"
            f"        lrTmr{k}_DiscTimerAB_ms := lrTmr{k}_DiscTimerAB_ms - lrScanTime_ms;\n"
            f"        IF lrTmr{k}_DiscTimerAB_ms < 0.0 THEN\n"
            f"            lrTmr{k}_DiscTimerAB_ms := 0.0;\n"
            f"        END_IF;\n"
            f"    END_IF;\n"
            f"END_IF;\n\n"
            f"IF (NOT bTmr{k}_FaultChB) AND (NOT bTmr{k}_FaultChC) AND (lrTmr{k}_DiffBC > lrTmr{k}_Tol) THEN\n"
            f"    lrTmr{k}_DiscTimerBC_ms := lrTmr{k}_DiscTimerBC_ms + lrScanTime_ms;\n"
            f"ELSE\n"
            f"    IF lrTmr{k}_DiscTimerBC_ms > 0.0 THEN\n"
            f"        lrTmr{k}_DiscTimerBC_ms := lrTmr{k}_DiscTimerBC_ms - lrScanTime_ms;\n"
            f"        IF lrTmr{k}_DiscTimerBC_ms < 0.0 THEN\n"
            f"            lrTmr{k}_DiscTimerBC_ms := 0.0;\n"
            f"        END_IF;\n"
            f"    END_IF;\n"
            f"END_IF;\n\n"
            f"IF (NOT bTmr{k}_FaultChA) AND (NOT bTmr{k}_FaultChC) AND (lrTmr{k}_DiffAC > lrTmr{k}_Tol) THEN\n"
            f"    lrTmr{k}_DiscTimerAC_ms := lrTmr{k}_DiscTimerAC_ms + lrScanTime_ms;\n"
            f"ELSE\n"
            f"    IF lrTmr{k}_DiscTimerAC_ms > 0.0 THEN\n"
            f"        lrTmr{k}_DiscTimerAC_ms := lrTmr{k}_DiscTimerAC_ms - lrScanTime_ms;\n"
            f"        IF lrTmr{k}_DiscTimerAC_ms < 0.0 THEN\n"
            f"            lrTmr{k}_DiscTimerAC_ms := 0.0;\n"
            f"        END_IF;\n"
            f"    END_IF;\n"
            f"END_IF;\n\n"
        )

        # 3. Discrepancy isolation (2oo3 outlier quarantine)
        parts.append(
            f"IF (lrTmr{k}_DiscTimerAB_ms >= lrTmr{k}_Timeout_ms) AND (lrTmr{k}_DiscTimerAC_ms >= lrTmr{k}_Timeout_ms) AND (lrTmr{k}_DiffBC <= lrTmr{k}_Tol) THEN\n"
            f"    bTmr{k}_FaultChA := TRUE;\n"
            f"END_IF;\n"
            f"IF (lrTmr{k}_DiscTimerAB_ms >= lrTmr{k}_Timeout_ms) AND (lrTmr{k}_DiscTimerBC_ms >= lrTmr{k}_Timeout_ms) AND (lrTmr{k}_DiffAC <= lrTmr{k}_Tol) THEN\n"
            f"    bTmr{k}_FaultChB := TRUE;\n"
            f"END_IF;\n"
            f"IF (lrTmr{k}_DiscTimerAC_ms >= lrTmr{k}_Timeout_ms) AND (lrTmr{k}_DiscTimerBC_ms >= lrTmr{k}_Timeout_ms) AND (lrTmr{k}_DiffAB <= lrTmr{k}_Tol) THEN\n"
            f"    bTmr{k}_FaultChC := TRUE;\n"
            f"END_IF;\n\n"
        )

        # 4. Voting mode selection: 2oo3 median, 1oo2 degraded, 1oo1 emergency, 0 triad fail
        parts.append(
            f"IF (NOT bTmr{k}_FaultChA) AND (NOT bTmr{k}_FaultChB) AND (NOT bTmr{k}_FaultChC) THEN\n"
            f"    iTmr{k}_VoteMode := 3;\n"
            f"    bTmr{k}_TriadHealthy := TRUE;\n"
            f"    (* Exact 3-channel median selection {u} *)\n"
            f"    IF (({t['in_a']} >= {t['in_b']}) AND ({t['in_a']} <= {t['in_c']})) OR (({t['in_a']} <= {t['in_b']}) AND ({t['in_a']} >= {t['in_c']})) THEN\n"
            f"        lrTmr{k}_Out := {t['in_a']};\n"
            f"    ELSIF (({t['in_b']} >= {t['in_a']}) AND ({t['in_b']} <= {t['in_c']})) OR (({t['in_b']} <= {t['in_a']}) AND ({t['in_b']} >= {t['in_c']})) THEN\n"
            f"        lrTmr{k}_Out := {t['in_b']};\n"
            f"    ELSE\n"
            f"        lrTmr{k}_Out := {t['in_c']};\n"
            f"    END_IF;\n"
            f"    lrTmr{k}_BumplessBias := lrTmr{k}_BumplessBias * 0.90;\n"
            f"ELSIF (NOT bTmr{k}_FaultChA) AND (NOT bTmr{k}_FaultChB) AND bTmr{k}_FaultChC THEN\n"
            f"    IF iTmr{k}_VoteMode = 3 THEN\n"
            f"        lrTmr{k}_BumplessBias := lrTmr{k}_PrevVoted - (0.5 * ({t['in_a']} + {t['in_b']}));\n"
            f"    END_IF;\n"
            f"    iTmr{k}_VoteMode := 2;\n"
            f"    bTmr{k}_TriadHealthy := (lrTmr{k}_DiffAB <= (lrTmr{k}_Tol * 1.5));\n"
            f"    lrTmr{k}_BumplessBias := lrTmr{k}_BumplessBias * 0.96;\n"
            f"    lrTmr{k}_Out := (0.5 * ({t['in_a']} + {t['in_b']})) + lrTmr{k}_BumplessBias;\n"
            f"ELSIF (NOT bTmr{k}_FaultChA) AND bTmr{k}_FaultChB AND (NOT bTmr{k}_FaultChC) THEN\n"
            f"    IF iTmr{k}_VoteMode = 3 THEN\n"
            f"        lrTmr{k}_BumplessBias := lrTmr{k}_PrevVoted - (0.5 * ({t['in_a']} + {t['in_c']}));\n"
            f"    END_IF;\n"
            f"    iTmr{k}_VoteMode := 2;\n"
            f"    bTmr{k}_TriadHealthy := (lrTmr{k}_DiffAC <= (lrTmr{k}_Tol * 1.5));\n"
            f"    lrTmr{k}_BumplessBias := lrTmr{k}_BumplessBias * 0.96;\n"
            f"    lrTmr{k}_Out := (0.5 * ({t['in_a']} + {t['in_c']})) + lrTmr{k}_BumplessBias;\n"
            f"ELSIF bTmr{k}_FaultChA AND (NOT bTmr{k}_FaultChB) AND (NOT bTmr{k}_FaultChC) THEN\n"
            f"    IF iTmr{k}_VoteMode = 3 THEN\n"
            f"        lrTmr{k}_BumplessBias := lrTmr{k}_PrevVoted - (0.5 * ({t['in_b']} + {t['in_c']}));\n"
            f"    END_IF;\n"
            f"    iTmr{k}_VoteMode := 2;\n"
            f"    bTmr{k}_TriadHealthy := (lrTmr{k}_DiffBC <= (lrTmr{k}_Tol * 1.5));\n"
            f"    lrTmr{k}_BumplessBias := lrTmr{k}_BumplessBias * 0.96;\n"
            f"    lrTmr{k}_Out := (0.5 * ({t['in_b']} + {t['in_c']})) + lrTmr{k}_BumplessBias;\n"
            f"ELSIF (NOT bTmr{k}_FaultChA) AND bTmr{k}_FaultChB AND bTmr{k}_FaultChC THEN\n"
            f"    IF iTmr{k}_VoteMode >= 2 THEN\n"
            f"        lrTmr{k}_BumplessBias := lrTmr{k}_PrevVoted - {t['in_a']};\n"
            f"    END_IF;\n"
            f"    iTmr{k}_VoteMode := 1;\n"
            f"    bTmr{k}_TriadHealthy := FALSE;\n"
            f"    lrTmr{k}_BumplessBias := lrTmr{k}_BumplessBias * 0.98;\n"
            f"    lrTmr{k}_Out := {t['in_a']} + lrTmr{k}_BumplessBias;\n"
            f"ELSIF bTmr{k}_FaultChA AND (NOT bTmr{k}_FaultChB) AND bTmr{k}_FaultChC THEN\n"
            f"    IF iTmr{k}_VoteMode >= 2 THEN\n"
            f"        lrTmr{k}_BumplessBias := lrTmr{k}_PrevVoted - {t['in_b']};\n"
            f"    END_IF;\n"
            f"    iTmr{k}_VoteMode := 1;\n"
            f"    bTmr{k}_TriadHealthy := FALSE;\n"
            f"    lrTmr{k}_BumplessBias := lrTmr{k}_BumplessBias * 0.98;\n"
            f"    lrTmr{k}_Out := {t['in_b']} + lrTmr{k}_BumplessBias;\n"
            f"ELSIF bTmr{k}_FaultChA AND bTmr{k}_FaultChB AND (NOT bTmr{k}_FaultChC) THEN\n"
            f"    IF iTmr{k}_VoteMode >= 2 THEN\n"
            f"        lrTmr{k}_BumplessBias := lrTmr{k}_PrevVoted - {t['in_c']};\n"
            f"    END_IF;\n"
            f"    iTmr{k}_VoteMode := 1;\n"
            f"    bTmr{k}_TriadHealthy := FALSE;\n"
            f"    lrTmr{k}_BumplessBias := lrTmr{k}_BumplessBias * 0.98;\n"
            f"    lrTmr{k}_Out := {t['in_c']} + lrTmr{k}_BumplessBias;\n"
            f"ELSE\n"
            f"    iTmr{k}_VoteMode := 0;\n"
            f"    bTmr{k}_TriadHealthy := FALSE;\n"
            f"    lrTmr{k}_Out := {t['safe_default']};\n"
            f"END_IF;\n\n"
        )

        # 5. Slew-rate & physical saturation conditioning
        parts.append(
            f"IF bFirstScanDone THEN\n"
            f"    IF (lrTmr{k}_Out - lrTmr{k}_PrevVoted) > {t['slew_limit']} THEN\n"
            f"        lrTmr{k}_Out := lrTmr{k}_PrevVoted + {t['slew_limit']};\n"
            f"    ELSIF (lrTmr{k}_Out - lrTmr{k}_PrevVoted) < -{t['slew_limit']} THEN\n"
            f"        lrTmr{k}_Out := lrTmr{k}_PrevVoted - {t['slew_limit']};\n"
            f"    END_IF;\n"
            f"END_IF;\n"
            f"IF lrTmr{k}_Out < {t['min_val']} THEN\n"
            f"    lrTmr{k}_Out := {t['min_val']};\n"
            f"ELSIF lrTmr{k}_Out > {t['max_val']} THEN\n"
            f"    lrTmr{k}_Out := {t['max_val']};\n"
            f"END_IF;\n"
            f"lrTmr{k}_PrevVoted := lrTmr{k}_Out;\n"
            f"{t['out_var']} := lrTmr{k}_Out;\n\n"
        )

    return "".join(parts)
