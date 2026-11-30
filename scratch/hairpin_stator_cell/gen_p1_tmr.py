"""
gen_p1_tmr.py — Phase 1: 6-Triad 2oo3 Triple Modular Redundancy (TMR) Voting Logic
with hardware fault gating, out-of-range detection, pairwise discrepancy timers,
median voting, 2oo2/1oo1 bumpless degradation, and safe total-loss fallback.
"""

def generate_p1_tmr() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)")
    lines.append("(*          & BUMPLESS DEGRADATION ACROSS 6 CRITICAL SENSOR TRIADS              *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")

    triads = [
        {
            "id": 1, "name": "80 kN Insertion Press Axial Load Cell Triad", "unit": "kN",
            "inA": "rPressForce_ChA_kN", "inB": "rPressForce_ChB_kN", "inC": "rPressForce_ChC_kN",
            "fltA": "xPressForce_ChA_Fault", "fltB": "xPressForce_ChB_Fault", "fltC": "xPressForce_ChC_Fault",
            "out": "rVotedPressForce_kN",
            "min_val": -5.0, "max_val": 95.0, "disc_tol": 2.50, "disc_time": 0.040, "slew_max": 12.0, "safe_val": 85.0
        },
        {
            "id": 2, "name": "Dual-Head CO2/Fiber Laser Optical Power Monitor Triad", "unit": "W",
            "inA": "rLaserPower_ChA_W", "inB": "rLaserPower_ChB_W", "inC": "rLaserPower_ChC_W",
            "fltA": "xLaserPower_ChA_Fault", "fltB": "xLaserPower_ChB_Fault", "fltC": "xLaserPower_ChC_Fault",
            "out": "rVotedLaserPower_W",
            "min_val": -2.0, "max_val": 460.0, "disc_tol": 12.0, "disc_time": 0.025, "slew_max": 45.0, "safe_val": 0.0
        },
        {
            "id": 3, "name": "Blue-Laser 405nm Triangulation Pin-Tip Z-Height Triad", "unit": "um",
            "inA": "rPinTipZ_ChA_um", "inB": "rPinTipZ_ChB_um", "inC": "rPinTipZ_ChC_um",
            "fltA": "xPinTipZ_ChA_Fault", "fltB": "xPinTipZ_ChB_Fault", "fltC": "xPinTipZ_ChC_Fault",
            "out": "rVotedPinTipZ_um",
            "min_val": -250.0, "max_val": 250.0, "disc_tol": 8.0, "disc_time": 0.030, "slew_max": 25.0, "safe_val": 0.0
        },
        {
            "id": 4, "name": "Cross-Jet N2/CDA Assist Gas Supply Pressure Triad", "unit": "bar",
            "inA": "rAssistPress_ChA_bar", "inB": "rAssistPress_ChB_bar", "inC": "rAssistPress_ChC_bar",
            "fltA": "xAssistPress_ChA_Fault", "fltB": "xAssistPress_ChB_Fault", "fltC": "xAssistPress_ChC_Fault",
            "out": "rVotedAssistPress_bar",
            "min_val": -0.2, "max_val": 12.0, "disc_tol": 0.35, "disc_time": 0.120, "slew_max": 0.8, "safe_val": 0.0
        },
        {
            "id": 5, "name": "3D Crowning Bending Mandrel Rotary Position Triad", "unit": "deg",
            "inA": "rMandrelPos_ChA_deg", "inB": "rMandrelPos_ChB_deg", "inC": "rMandrelPos_ChC_deg",
            "fltA": "xMandrelPos_ChA_Fault", "fltB": "xMandrelPos_ChB_Fault", "fltC": "xMandrelPos_ChC_Fault",
            "out": "rVotedMandrelPos_deg",
            "min_val": -10.0, "max_val": 180.0, "disc_tol": 0.45, "disc_time": 0.040, "slew_max": 5.0, "safe_val": 0.0
        },
        {
            "id": 6, "name": "Laser Head & Galvo Cooling Loop Temperature Triad", "unit": "degC",
            "inA": "rLaserTemp_ChA_degC", "inB": "rLaserTemp_ChB_degC", "inC": "rLaserTemp_ChC_degC",
            "fltA": "xLaserTemp_ChA_Fault", "fltB": "xLaserTemp_ChB_Fault", "fltC": "xLaserTemp_ChC_Fault",
            "out": "rVotedLaserTemp_degC",
            "min_val": 0.0, "max_val": 85.0, "disc_tol": 1.80, "disc_time": 0.250, "slew_max": 1.5, "safe_val": 45.0
        },
    ]

    for t in triads:
        tid = t["id"]
        u = t["unit"]
        p = f"T{tid}"
        lines.append(f"(* --- TMR TRIAD {tid}: {t['name']} [{u}] --- *)")
        lines.append(f"(* Step {tid}.1: Compute absolute pairwise channel discrepancies [{u}] *)")
        lines.append(f"r{p}_DiffAB_{u} := ABS({t['inA']} - {t['inB']});")
        lines.append(f"r{p}_DiffBC_{u} := ABS({t['inB']} - {t['inC']});")
        lines.append(f"r{p}_DiffCA_{u} := ABS({t['inC']} - {t['inA']});")
        lines.append("")
        lines.append(f"(* Step {tid}.2: Channel A out-of-range & hardware fault + discrepancy isolation *)")
        lines.append(f"IF {t['fltA']} OR ({t['inA']} < {t['min_val']:.2f}) OR ({t['inA']} > {t['max_val']:.2f}) THEN")
        lines.append(f"    r{p}_DiscTimerA_s := {t['disc_time']:.3f};")
        lines.append(f"    x{p}_ChA_Valid := FALSE;")
        lines.append(f"ELSIF (r{p}_DiffAB_{u} > {t['disc_tol']:.3f}) AND (r{p}_DiffCA_{u} > {t['disc_tol']:.3f}) AND (r{p}_DiffBC_{u} <= {t['disc_tol']:.3f}) THEN")
        lines.append(f"    r{p}_DiscTimerA_s := r{p}_DiscTimerA_s + rTs;")
        lines.append(f"    IF r{p}_DiscTimerA_s >= {t['disc_time']:.3f} THEN")
        lines.append(f"        r{p}_DiscTimerA_s := {t['disc_time']:.3f};")
        lines.append(f"        x{p}_ChA_Valid := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    IF r{p}_DiscTimerA_s > 0.0 THEN")
        lines.append(f"        r{p}_DiscTimerA_s := r{p}_DiscTimerA_s - (2.0 * rTs);")
        lines.append(f"        IF r{p}_DiscTimerA_s < 0.0 THEN r{p}_DiscTimerA_s := 0.0; END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF r{p}_DiscTimerA_s <= 0.001 THEN")
        lines.append(f"        x{p}_ChA_Valid := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step {tid}.3: Channel B out-of-range & hardware fault + discrepancy isolation *)")
        lines.append(f"IF {t['fltB']} OR ({t['inB']} < {t['min_val']:.2f}) OR ({t['inB']} > {t['max_val']:.2f}) THEN")
        lines.append(f"    r{p}_DiscTimerB_s := {t['disc_time']:.3f};")
        lines.append(f"    x{p}_ChB_Valid := FALSE;")
        lines.append(f"ELSIF (r{p}_DiffAB_{u} > {t['disc_tol']:.3f}) AND (r{p}_DiffBC_{u} > {t['disc_tol']:.3f}) AND (r{p}_DiffCA_{u} <= {t['disc_tol']:.3f}) THEN")
        lines.append(f"    r{p}_DiscTimerB_s := r{p}_DiscTimerB_s + rTs;")
        lines.append(f"    IF r{p}_DiscTimerB_s >= {t['disc_time']:.3f} THEN")
        lines.append(f"        r{p}_DiscTimerB_s := {t['disc_time']:.3f};")
        lines.append(f"        x{p}_ChB_Valid := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    IF r{p}_DiscTimerB_s > 0.0 THEN")
        lines.append(f"        r{p}_DiscTimerB_s := r{p}_DiscTimerB_s - (2.0 * rTs);")
        lines.append(f"        IF r{p}_DiscTimerB_s < 0.0 THEN r{p}_DiscTimerB_s := 0.0; END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF r{p}_DiscTimerB_s <= 0.001 THEN")
        lines.append(f"        x{p}_ChB_Valid := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step {tid}.4: Channel C out-of-range & hardware fault + discrepancy isolation *)")
        lines.append(f"IF {t['fltC']} OR ({t['inC']} < {t['min_val']:.2f}) OR ({t['inC']} > {t['max_val']:.2f}) THEN")
        lines.append(f"    r{p}_DiscTimerC_s := {t['disc_time']:.3f};")
        lines.append(f"    x{p}_ChC_Valid := FALSE;")
        lines.append(f"ELSIF (r{p}_DiffBC_{u} > {t['disc_tol']:.3f}) AND (r{p}_DiffCA_{u} > {t['disc_tol']:.3f}) AND (r{p}_DiffAB_{u} <= {t['disc_tol']:.3f}) THEN")
        lines.append(f"    r{p}_DiscTimerC_s := r{p}_DiscTimerC_s + rTs;")
        lines.append(f"    IF r{p}_DiscTimerC_s >= {t['disc_time']:.3f} THEN")
        lines.append(f"        r{p}_DiscTimerC_s := {t['disc_time']:.3f};")
        lines.append(f"        x{p}_ChC_Valid := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    IF r{p}_DiscTimerC_s > 0.0 THEN")
        lines.append(f"        r{p}_DiscTimerC_s := r{p}_DiscTimerC_s - (2.0 * rTs);")
        lines.append(f"        IF r{p}_DiscTimerC_s < 0.0 THEN r{p}_DiscTimerC_s := 0.0; END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF r{p}_DiscTimerC_s <= 0.001 THEN")
        lines.append(f"        x{p}_ChC_Valid := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step {tid}.5: 2oo3 Median Selection & Graceful 2oo2 / 1oo1 / Safe-Fallback Degradation *)")
        lines.append(f"IF x{p}_ChA_Valid AND x{p}_ChB_Valid AND x{p}_ChC_Valid THEN")
        lines.append(f"    i{p}_VoteMode := 3;")
        lines.append(f"    (* Exact 3-channel median without sorting array allocation *)")
        lines.append(f"    IF (({t['inA']} >= {t['inB']}) AND ({t['inA']} <= {t['inC']})) OR (({t['inA']} <= {t['inB']}) AND ({t['inA']} >= {t['inC']})) THEN")
        lines.append(f"        r{p}_RawTarget_{u} := {t['inA']};")
        lines.append(f"    ELSIF (({t['inB']} >= {t['inA']}) AND ({t['inB']} <= {t['inC']})) OR (({t['inB']} <= {t['inA']}) AND ({t['inB']} >= {t['inC']})) THEN")
        lines.append(f"        r{p}_RawTarget_{u} := {t['inB']};")
        lines.append(f"    ELSE")
        lines.append(f"        r{p}_RawTarget_{u} := {t['inC']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF x{p}_ChA_Valid AND x{p}_ChB_Valid THEN")
        lines.append(f"    i{p}_VoteMode := 2;")
        lines.append(f"    r{p}_RawTarget_{u} := 0.5 * ({t['inA']} + {t['inB']});")
        lines.append(f"ELSIF x{p}_ChB_Valid AND x{p}_ChC_Valid THEN")
        lines.append(f"    i{p}_VoteMode := 2;")
        lines.append(f"    r{p}_RawTarget_{u} := 0.5 * ({t['inB']} + {t['inC']});")
        lines.append(f"ELSIF x{p}_ChC_Valid AND x{p}_ChA_Valid THEN")
        lines.append(f"    i{p}_VoteMode := 2;")
        lines.append(f"    r{p}_RawTarget_{u} := 0.5 * ({t['inC']} + {t['inA']});")
        lines.append(f"ELSIF x{p}_ChA_Valid THEN")
        lines.append(f"    i{p}_VoteMode := 1;")
        lines.append(f"    r{p}_RawTarget_{u} := {t['inA']};")
        lines.append(f"ELSIF x{p}_ChB_Valid THEN")
        lines.append(f"    i{p}_VoteMode := 1;")
        lines.append(f"    r{p}_RawTarget_{u} := {t['inB']};")
        lines.append(f"ELSIF x{p}_ChC_Valid THEN")
        lines.append(f"    i{p}_VoteMode := 1;")
        lines.append(f"    r{p}_RawTarget_{u} := {t['inC']};")
        lines.append(f"ELSE")
        lines.append(f"    i{p}_VoteMode := 0;")
        lines.append(f"    r{p}_RawTarget_{u} := {t['safe_val']:.2f};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step {tid}.6: Bumpless rate-limited transition on mode degradation/recovery *)")
        lines.append(f"rTmpDiff := r{p}_RawTarget_{u} - r{p}_PrevVoted_{u};")
        lines.append(f"IF rTmpDiff > {t['slew_max']:.3f} THEN")
        lines.append(f"    {t['out']} := r{p}_PrevVoted_{u} + {t['slew_max']:.3f};")
        lines.append(f"ELSIF rTmpDiff < -{t['slew_max']:.3f} THEN")
        lines.append(f"    {t['out']} := r{p}_PrevVoted_{u} - {t['slew_max']:.3f};")
        lines.append(f"ELSE")
        lines.append(f"    {t['out']} := r{p}_RawTarget_{u};")
        lines.append(f"END_IF;")
        lines.append(f"r{p}_PrevVoted_{u} := {t['out']};")
        lines.append("")
    return "\n".join(lines)
