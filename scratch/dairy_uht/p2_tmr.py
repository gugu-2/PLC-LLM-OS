"""Phase 1: Multi-Channel 2oo3 TMR Sensor Voting & Diagnostics generator."""

def generate_p2_tmr() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION         *)")
    a("(* Evaluates 4 critical Triple Modular Redundant sensor triads + 1oo2D pre-heat *)")
    a("(*   Triad 1: Holding Tube Outlet Temp [deg C]   (Tol = 0.60 deg C, t = 150 ms) *)")
    a("(*   Triad 2: Holding Tube Pressure [bar]        (Tol = 0.15 bar,   t = 150 ms) *)")
    a("(*   Triad 3: Flash Deaerator Vacuum [kPa]       (Tol = 2.00 kPa,   t = 150 ms) *)")
    a("(*   Triad 4: Product Volumetric Flow [L/h]      (Tol = 350.0 L/h,  t = 150 ms) *)")
    a("(* ============================================================================ *)")
    a("")

    triads = [
        {
            "num": 1,
            "name": "Holding Tube Outlet Temperature",
            "unit": "deg C",
            "in_a": "rAI_HoldTemp_ChA_C", "in_b": "rAI_HoldTemp_ChB_C", "in_c": "rAI_HoldTemp_ChC_C",
            "flt_a": "bDI_HoldTemp_ChA_Fault", "flt_b": "bDI_HoldTemp_ChB_Fault", "flt_c": "bDI_HoldTemp_ChC_Fault",
            "prefix": "T1",
            "min_rng": "-5.0", "max_rng": "175.0",
            "alpha": "0.35", "tol": "0.60", "disc_time": "0.150",
            "safe_fallback": "0.0",
            "out_pv": "rPV_HoldTemp_Voted_C"
        },
        {
            "num": 2,
            "name": "Holding Tube Hydraulic Pressure",
            "unit": "bar",
            "in_a": "rAI_HoldPress_ChA_bar", "in_b": "rAI_HoldPress_ChB_bar", "in_c": "rAI_HoldPress_ChC_bar",
            "flt_a": "bDI_HoldPress_ChA_Fault", "flt_b": "bDI_HoldPress_ChB_Fault", "flt_c": "bDI_HoldPress_ChC_Fault",
            "prefix": "T2",
            "min_rng": "-0.5", "max_rng": "12.0",
            "alpha": "0.30", "tol": "0.15", "disc_time": "0.150",
            "safe_fallback": "0.0",
            "out_pv": "rPV_HoldPress_Voted_bar"
        },
        {
            "num": 3,
            "name": "Flash Vacuum Deaerator Vacuum",
            "unit": "kPa",
            "in_a": "rAI_FlashVac_ChA_kPa", "in_b": "rAI_FlashVac_ChB_kPa", "in_c": "rAI_FlashVac_ChC_kPa",
            "flt_a": "bDI_FlashVac_ChA_Fault", "flt_b": "bDI_FlashVac_ChB_Fault", "flt_c": "bDI_FlashVac_ChC_Fault",
            "prefix": "T3",
            "min_rng": "-5.0", "max_rng": "101.3",
            "alpha": "0.28", "tol": "2.00", "disc_time": "0.150",
            "safe_fallback": "0.0",
            "out_pv": "rPV_FlashVac_Voted_kPa"
        },
        {
            "num": 4,
            "name": "Product Electromagnetic Flow",
            "unit": "L/h",
            "in_a": "rAI_ProdFlow_ChA_Lh", "in_b": "rAI_ProdFlow_ChB_Lh", "in_c": "rAI_ProdFlow_ChC_Lh",
            "flt_a": "bDI_ProdFlow_ChA_Fault", "flt_b": "bDI_ProdFlow_ChB_Fault", "flt_c": "bDI_ProdFlow_ChC_Fault",
            "prefix": "T4",
            "min_rng": "0.0", "max_rng": "25000.0",
            "alpha": "0.25", "tol": "350.0", "disc_time": "0.150",
            "safe_fallback": "25000.0",
            "out_pv": "rPV_ProdFlow_Voted_Lh"
        }
    ]

    for t in triads:
        p = t["prefix"]
        a(f"(* --- TRIAD {t['num']}: {t['name']} [{t['unit']}] --- *)")
        # Channel validity checks (NAMUR NE43 + range)
        for ch, inp, flt in [("A", t["in_a"], t["flt_a"]), ("B", t["in_b"], t["flt_b"]), ("C", t["in_c"], t["flt_c"])]:
            a(f"IF {flt} OR ({inp} < {t['min_rng']}) OR ({inp} > {t['max_rng']}) THEN")
            a(f"    b{p}_Ch{ch}_Valid := FALSE;")
            a("ELSE")
            a(f"    b{p}_Ch{ch}_Valid := TRUE;")
            a(f"    r{p}_Ch{ch}_Filt := (({t['alpha']}) * {inp}) + ((1.0 - {t['alpha']}) * r{p}_Ch{ch}_Filt);")
            a("END_IF;")
        a("")

        # Pairwise discrepancy timers
        for pair, c1, c2 in [("AB", "A", "B"), ("BC", "B", "C"), ("CA", "C", "A")]:
            a(f"IF b{p}_Ch{c1}_Valid AND b{p}_Ch{c2}_Valid THEN")
            a(f"    IF ABS(r{p}_Ch{c1}_Filt - r{p}_Ch{c2}_Filt) > {t['tol']} THEN")
            a(f"        r{p}_DiscTimer_{pair}_s := r{p}_DiscTimer_{pair}_s + rDT;")
            a(f"        IF r{p}_DiscTimer_{pair}_s >= {t['disc_time']} THEN")
            a(f"            b{p}_DiscAlarm_{pair} := TRUE;")
            a("        END_IF;")
            a("    ELSE")
            a(f"        r{p}_DiscTimer_{pair}_s := 0.0;")
            a(f"        IF bCmdReset AND NOT bCmdAbort THEN")
            a(f"            b{p}_DiscAlarm_{pair} := FALSE;")
            a("        END_IF;")
            a("    END_IF;")
            a("ELSE")
            a(f"    r{p}_DiscTimer_{pair}_s := 0.0;")
            a("END_IF;")
        a("")

        # 2oo3 Median / Degraded Voting Tree
        a(f"IF b{p}_ChA_Valid AND b{p}_ChB_Valid AND b{p}_ChC_Valid THEN")
        a(f"    i{p}_VoteMode := 3; (* Full 2oo3 Triple Modular Redundancy Active *)")
        a(f"    IF (r{p}_ChA_Filt >= r{p}_ChB_Filt) AND (r{p}_ChA_Filt <= r{p}_ChC_Filt) THEN")
        a(f"        {t['out_pv']} := r{p}_ChA_Filt;")
        a(f"    ELSIF (r{p}_ChA_Filt <= r{p}_ChB_Filt) AND (r{p}_ChA_Filt >= r{p}_ChC_Filt) THEN")
        a(f"        {t['out_pv']} := r{p}_ChA_Filt;")
        a(f"    ELSIF (r{p}_ChB_Filt >= r{p}_ChA_Filt) AND (r{p}_ChB_Filt <= r{p}_ChC_Filt) THEN")
        a(f"        {t['out_pv']} := r{p}_ChB_Filt;")
        a(f"    ELSIF (r{p}_ChB_Filt <= r{p}_ChA_Filt) AND (r{p}_ChB_Filt >= r{p}_ChC_Filt) THEN")
        a(f"        {t['out_pv']} := r{p}_ChB_Filt;")
        a("    ELSE")
        a(f"        {t['out_pv']} := r{p}_ChC_Filt;")
        a("    END_IF;")
        a(f"    (* Outlier isolation if 2 channels agree and 1 channel drifts beyond tolerance *)")
        a(f"    IF b{p}_DiscAlarm_AB AND b{p}_DiscAlarm_CA AND NOT b{p}_DiscAlarm_BC THEN")
        a(f"        {t['out_pv']} := 0.5 * (r{p}_ChB_Filt + r{p}_ChC_Filt);")
        a(f"    ELSIF b{p}_DiscAlarm_AB AND b{p}_DiscAlarm_BC AND NOT b{p}_DiscAlarm_CA THEN")
        a(f"        {t['out_pv']} := 0.5 * (r{p}_ChA_Filt + r{p}_ChC_Filt);")
        a(f"    ELSIF b{p}_DiscAlarm_BC AND b{p}_DiscAlarm_CA AND NOT b{p}_DiscAlarm_AB THEN")
        a(f"        {t['out_pv']} := 0.5 * (r{p}_ChA_Filt + r{p}_ChB_Filt);")
        a("    END_IF;")
        a(f"    r{p}_LastGood := {t['out_pv']};")
        a(f"ELSIF b{p}_ChA_Valid AND b{p}_ChB_Valid AND NOT b{p}_ChC_Valid THEN")
        a(f"    i{p}_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch B *)")
        a(f"    IF b{p}_DiscAlarm_AB THEN")
        a(f"        (* Conservative worst-case selection during 1oo2 discrepancy *)")
        if t["num"] in (1, 2, 3):
            a(f"        IF r{p}_ChA_Filt < r{p}_ChB_Filt THEN {t['out_pv']} := r{p}_ChA_Filt; ELSE {t['out_pv']} := r{p}_ChB_Filt; END_IF;")
        else:
            a(f"        IF r{p}_ChA_Filt > r{p}_ChB_Filt THEN {t['out_pv']} := r{p}_ChA_Filt; ELSE {t['out_pv']} := r{p}_ChB_Filt; END_IF;")
        a("    ELSE")
        a(f"        {t['out_pv']} := 0.5 * (r{p}_ChA_Filt + r{p}_ChB_Filt);")
        a("    END_IF;")
        a(f"    r{p}_LastGood := {t['out_pv']};")
        a(f"ELSIF b{p}_ChB_Valid AND b{p}_ChC_Valid AND NOT b{p}_ChA_Valid THEN")
        a(f"    i{p}_VoteMode := 2; (* Degraded 1oo2 Voting: Ch B & Ch C *)")
        a(f"    IF b{p}_DiscAlarm_BC THEN")
        if t["num"] in (1, 2, 3):
            a(f"        IF r{p}_ChB_Filt < r{p}_ChC_Filt THEN {t['out_pv']} := r{p}_ChB_Filt; ELSE {t['out_pv']} := r{p}_ChC_Filt; END_IF;")
        else:
            a(f"        IF r{p}_ChB_Filt > r{p}_ChC_Filt THEN {t['out_pv']} := r{p}_ChB_Filt; ELSE {t['out_pv']} := r{p}_ChC_Filt; END_IF;")
        a("    ELSE")
        a(f"        {t['out_pv']} := 0.5 * (r{p}_ChB_Filt + r{p}_ChC_Filt);")
        a("    END_IF;")
        a(f"    r{p}_LastGood := {t['out_pv']};")
        a(f"ELSIF b{p}_ChA_Valid AND b{p}_ChC_Valid AND NOT b{p}_ChB_Valid THEN")
        a(f"    i{p}_VoteMode := 2; (* Degraded 1oo2 Voting: Ch A & Ch C *)")
        a(f"    IF b{p}_DiscAlarm_CA THEN")
        if t["num"] in (1, 2, 3):
            a(f"        IF r{p}_ChA_Filt < r{p}_ChC_Filt THEN {t['out_pv']} := r{p}_ChA_Filt; ELSE {t['out_pv']} := r{p}_ChC_Filt; END_IF;")
        else:
            a(f"        IF r{p}_ChA_Filt > r{p}_ChC_Filt THEN {t['out_pv']} := r{p}_ChA_Filt; ELSE {t['out_pv']} := r{p}_ChC_Filt; END_IF;")
        a("    ELSE")
        a(f"        {t['out_pv']} := 0.5 * (r{p}_ChA_Filt + r{p}_ChC_Filt);")
        a("    END_IF;")
        a(f"    r{p}_LastGood := {t['out_pv']};")
        a(f"ELSIF b{p}_ChA_Valid THEN")
        a(f"    i{p}_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch A *)")
        a(f"    {t['out_pv']} := r{p}_ChA_Filt;")
        a(f"    r{p}_LastGood := {t['out_pv']};")
        a(f"ELSIF b{p}_ChB_Valid THEN")
        a(f"    i{p}_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch B *)")
        a(f"    {t['out_pv']} := r{p}_ChB_Filt;")
        a(f"    r{p}_LastGood := {t['out_pv']};")
        a(f"ELSIF b{p}_ChC_Valid THEN")
        a(f"    i{p}_VoteMode := 1; (* Single-Channel 1oo1 Degraded Mode: Ch C *)")
        a(f"    {t['out_pv']} := r{p}_ChC_Filt;")
        a(f"    r{p}_LastGood := {t['out_pv']};")
        a("ELSE")
        a(f"    i{p}_VoteMode := 0; (* Total Triad Loss -> Fail-Safe Conservative Value *)")
        a(f"    {t['out_pv']} := {t['safe_fallback']};")
        a("END_IF;")
        a("")

    a("(* --- Secondary Dual-Redundant 1oo2D Pre-Heater Outlet Temperature [deg C] --- *)")
    a("IF (rAI_PreheatOutTemp_ChA_C >= -5.0) AND (rAI_PreheatOutTemp_ChA_C <= 165.0) AND")
    a("   (rAI_PreheatOutTemp_ChB_C >= -5.0) AND (rAI_PreheatOutTemp_ChB_C <= 165.0) THEN")
    a("    IF ABS(rAI_PreheatOutTemp_ChA_C - rAI_PreheatOutTemp_ChB_C) > 1.20 THEN")
    a("        bPreheatTempDisc := TRUE;")
    a("        IF rAI_PreheatOutTemp_ChA_C < rAI_PreheatOutTemp_ChB_C THEN")
    a("            rPV_PreheatTemp_Voted_C := rAI_PreheatOutTemp_ChA_C;")
    a("        ELSE")
    a("            rPV_PreheatTemp_Voted_C := rAI_PreheatOutTemp_ChB_C;")
    a("        END_IF;")
    a("    ELSE")
    a("        bPreheatTempDisc := FALSE;")
    a("        rPV_PreheatTemp_Voted_C := 0.5 * (rAI_PreheatOutTemp_ChA_C + rAI_PreheatOutTemp_ChB_C);")
    a("    END_IF;")
    a("ELSIF (rAI_PreheatOutTemp_ChA_C >= -5.0) AND (rAI_PreheatOutTemp_ChA_C <= 165.0) THEN")
    a("    bPreheatTempDisc := TRUE;")
    a("    rPV_PreheatTemp_Voted_C := rAI_PreheatOutTemp_ChA_C;")
    a("ELSIF (rAI_PreheatOutTemp_ChB_C >= -5.0) AND (rAI_PreheatOutTemp_ChB_C <= 165.0) THEN")
    a("    bPreheatTempDisc := TRUE;")
    a("    rPV_PreheatTemp_Voted_C := rAI_PreheatOutTemp_ChB_C;")
    a("ELSE")
    a("    bPreheatTempDisc := TRUE;")
    a("    rPV_PreheatTemp_Voted_C := 0.0;")
    a("END_IF;")
    a("")
    a("(* --- Derived Hygienic Barrier & Homogenizer Process Measurements --- *)")
    a("rPV_HomogTotalPress_bar := rAI_HomogStage1_bar + rAI_HomogStage2_bar;")
    a("rPV_CoolerDeltaP_bar := rAI_CoolerProdPress_bar - rAI_CoolerGlycolPress_bar;")
    a("")
    return "\n".join(lines)
