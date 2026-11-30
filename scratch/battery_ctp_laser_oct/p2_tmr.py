"""
Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation
"""
from p0_config import banner


def build_tmr() -> str:
    parts = []
    parts.append(banner(
        "PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION",
        "6 PHYSICAL SENSOR TRIADS: LASER PWR [kW], OCT DEPTH [um], MELT PYRO [deg C], GAS FLOW [L/min], CLAMP FORCE Z1/Z2 [kN]"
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
            "key": "LaserPwr",
            "desc": "6 kW Single-Mode Yb-Fiber Laser Optical Output Photodiode Triad",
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
            "slew_limit": 0.6,
        },
        {
            "key": "OctDepth",
            "desc": "Coaxial OCT Low-Coherence Keyhole Capillary Depth Triad",
            "unit": "[um]",
            "in_a": "lrOctDepth_ChA_um",
            "in_b": "lrOctDepth_ChB_um",
            "in_c": "lrOctDepth_ChC_um",
            "ok_a": "bOctDepthOk_ChA",
            "ok_b": "bOctDepthOk_ChB",
            "ok_c": "bOctDepthOk_ChC",
            "out_var": "lrVotedOctDepth_um",
            "min_val": -5.0,
            "max_val": 3500.0,
            "safe_default": 0.0,
            "slew_limit": 150.0,
        },
        {
            "key": "MeltPyro",
            "desc": "Coaxial Two-Color Fast Melt Pool Pyrometer Triad",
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
            "key": "GasFlow",
            "desc": "Coaxial Argon Shielding Gas Mass Flowmeter Triad",
            "unit": "[L/min]",
            "in_a": "lrShieldGasFlow_ChA_Lpm",
            "in_b": "lrShieldGasFlow_ChB_Lpm",
            "in_c": "lrShieldGasFlow_ChC_Lpm",
            "ok_a": "bShieldGasFlowOk_ChA",
            "ok_b": "bShieldGasFlowOk_ChB",
            "ok_c": "bShieldGasFlowOk_ChC",
            "out_var": "lrVotedGasFlow_Lpm",
            "min_val": -0.2,
            "max_val": 60.0,
            "safe_default": 0.0,
            "slew_limit": 3.0,
        },
        {
            "key": "ClampForceZ1",
            "desc": "Pneumatic Clamping Matrix Zone 1 Strain-Gauge Load Cell Triad",
            "unit": "[kN]",
            "in_a": "lrClampForceZ1_ChA_kN",
            "in_b": "lrClampForceZ1_ChB_kN",
            "in_c": "lrClampForceZ1_ChC_kN",
            "ok_a": "bClampForceZ1Ok_ChA",
            "ok_b": "bClampForceZ1Ok_ChB",
            "ok_c": "bClampForceZ1Ok_ChC",
            "out_var": "lrVotedClampForceZ1_kN",
            "min_val": -0.2,
            "max_val": 25.0,
            "safe_default": 0.0,
            "slew_limit": 1.2,
        },
        {
            "key": "ClampForceZ2",
            "desc": "Pneumatic Clamping Matrix Zone 2 Strain-Gauge Load Cell Triad",
            "unit": "[kN]",
            "in_a": "lrClampForceZ2_ChA_kN",
            "in_b": "lrClampForceZ2_ChB_kN",
            "in_c": "lrClampForceZ2_ChC_kN",
            "ok_a": "bClampForceZ2Ok_ChA",
            "ok_b": "bClampForceZ2Ok_ChB",
            "ok_c": "bClampForceZ2Ok_ChC",
            "out_var": "lrVotedClampForceZ2_kN",
            "min_val": -0.2,
            "max_val": 25.0,
            "safe_default": 0.0,
            "slew_limit": 1.2,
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

        # 4. Voting mode selection: 2oo3 median, 1oo2 degraded, 1oo1 fallback, 0 triad fail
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

    # Multi-zone total clamp force summation
    parts.append(
        "(* --- MULTI-ZONE CLAMPING MATRIX TOTAL FORCE ACCUMULATION --- *)\n"
        "lrTotalClampForce_kN := lrVotedClampForceZ1_kN + lrVotedClampForceZ2_kN + lrClampForceZ3_kN + lrClampForceZ4_kN;\n\n"
    )

    return "".join(parts)


if __name__ == "__main__":
    text = build_tmr()
    print(f"p2_tmr chars: {len(text):,}")
