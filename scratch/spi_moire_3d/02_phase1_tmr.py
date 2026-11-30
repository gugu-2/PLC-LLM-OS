"""Generates Phase 0 (Timing & One-Shot Matrix Init) and Phase 1 (2oo3 TMR Voting across 4 Sensor Triads)."""

from spec import TMR_TRIADS

def _format_mat_assign(mat_name: str, values: list, comment_rows: list) -> list:
    out = []
    for r in range(8):
        out.append(f"    (* {mat_name} Row {r}: {comment_rows[r]} *)")
        row_elems = []
        for c in range(8):
            row_elems.append(f"{mat_name}[{r},{c}] := {values[r][c]:.6f};")
        out.append("    " + " ".join(row_elems))
    return out

def generate() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 0: DETERMINISTIC SCAN TIMING & ONE-SHOT 8x8 STATE-SPACE / MPC MATRIX INITIALIZATION                              *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("iScanCounter := iScanCounter + 1;")
    lines.append("IF rScanCycleTime_ms >= 0.5 AND rScanCycleTime_ms <= 50.0 THEN")
    lines.append("    rDt_s := rScanCycleTime_ms * 0.001;")
    lines.append("ELSE")
    lines.append("    rDt_s := 0.002; (* Default 2.0 [ms] deterministic optical servo cycle *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF NOT bInitMatrices THEN")
    lines.append("    (* --- 8x8 Discrete State Transition Matrix A_Mat (Ts = 2 [ms], coupled XY gantry, piezo Z, thermal, DLP flux) --- *)")
    A = [
        [0.985000, 0.001980, 0.000120, 0.000010, 0.000000, 0.000000, 0.000450, 0.000000],
        [-0.420000, 0.962000, 0.000800, 0.000250, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000150, 0.000012, 0.984500, 0.001985, 0.000000, 0.000000, 0.000380, 0.000000],
        [0.000750, 0.000220, -0.435000, 0.960500, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000100, 0.000000, 0.000100, 0.972000, 0.001950, 0.002500, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, -0.680000, 0.915000, 0.004000, 0.000000],
        [0.000000, 0.000020, 0.000000, 0.000020, 0.000000, 0.000000, 0.999400, 0.000180],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, -0.012000, 0.945000],
    ]
    A_desc = [
        "Gantry X pos err [um]", "Gantry X vel [mm/s]", "Gantry Y pos err [um]", "Gantry Y vel [mm/s]",
        "Piezo Z pos [um]", "Piezo Z vel [mm/s]", "Optical thermal Z drift [um]", "DLP LED optical flux [mW/cm2]"
    ]
    lines.extend(_format_mat_assign("A_Mat", A, A_desc))
    lines.append("")

    B = [
        [0.004200, 0.001850, 0.000050, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.145000, 0.032000, 0.000400, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000040, 0.000000, 0.004100, 0.001820, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000350, 0.000000, 0.142000, 0.031000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.085000, 0.012000, -0.000800, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.210000, 0.285000, 0.000000, 0.000000],
        [0.000020, 0.000000, 0.000020, 0.000000, 0.000000, 0.000050, -0.004500, 0.000850],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.002200, 4.850000],
    ]
    lines.extend(_format_mat_assign("B_Mat", B, A_desc))
    lines.append("")

    C = [
        [1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.150000, 0.000000],
        [0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.120000, 0.000000],
        [0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 1.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000],
    ]
    lines.extend(_format_mat_assign("C_Mat", C, A_desc))
    lines.append("")

    D = [[0.0]*8 for _ in range(8)]
    D[1][1] = 0.005000
    D[3][3] = 0.005000
    D[4][4] = 0.002000
    D[7][7] = 0.050000
    lines.extend(_format_mat_assign("D_Mat", D, A_desc))
    lines.append("")

    L_obs = [[0.0]*8 for _ in range(8)]
    diag_L = [0.28, 0.24, 0.28, 0.24, 0.35, 0.22, 0.14, 0.30]
    for i in range(8):
        L_obs[i][i] = diag_L[i]
    L_obs[0][6] = -0.025
    L_obs[2][6] = -0.020
    L_obs[4][6] = -0.180
    lines.extend(_format_mat_assign("L_Obs", L_obs, A_desc))
    lines.append("")

    Q = [[0.0]*8 for _ in range(8)]
    diag_Q = [18.0, 2.5, 18.0, 2.5, 45.0, 4.0, 12.0, 0.35]
    for i in range(8):
        Q[i][i] = diag_Q[i]
    Q[0][1] = 0.50; Q[1][0] = 0.50
    Q[2][3] = 0.50; Q[3][2] = 0.50
    Q[4][5] = 0.80; Q[5][4] = 0.80
    lines.extend(_format_mat_assign("Q_Mat", Q, A_desc))
    lines.append("")

    R = [[0.0]*8 for _ in range(8)]
    diag_R = [0.08, 0.15, 0.08, 0.15, 0.05, 0.12, 0.25, 0.10]
    for i in range(8):
        R[i][i] = diag_R[i]
    lines.extend(_format_mat_assign("R_Mat", R, A_desc))
    lines.append("")

    P = [[0.0]*8 for _ in range(8)]
    diag_P = [42.0, 6.0, 42.0, 6.0, 95.0, 9.0, 28.0, 0.85]
    for i in range(8):
        P[i][i] = diag_P[i]
    lines.extend(_format_mat_assign("P_Mat", P, A_desc))
    lines.append("")

    # Box and slew limits for the 8 actuators
    bounds = [
        (-180.0, 180.0, 35.0, "Gantry X Force [N]"),
        (-1200.0, 1200.0, 150.0, "Gantry X FF Vel [mm/s]"),
        (-180.0, 180.0, 35.0, "Gantry Y Force [N]"),
        (-1200.0, 1200.0, 150.0, "Gantry Y FF Vel [mm/s]"),
        (-250.0, 250.0, 40.0, "Piezo Z Trim [um]"),
        (-45.0, 45.0, 12.0, "VCM Z Force [N]"),
        (-60.0, 60.0, 8.0, "Optical Cooling Power [W]"),
        (0.0, 18.0, 2.5, "DLP LED Drive Current [A]"),
    ]
    for i, (umin, umax, dumax, bdesc) in enumerate(bounds):
        lines.append(f"    u_min_{i} := {umin:.2f}; u_max_{i} := {umax:.2f}; du_max_{i} := {dumax:.2f}; (* {bdesc} *)")

    lines.append("    (* Pre-seed 50-panel SPC buffers with nominal calibration baseline *)")
    lines.append("    FOR iLoopIdx := 0 TO 49 DO")
    lines.append("        arSPC_VolBuf_50[iLoopIdx] := 100.0;")
    lines.append("        arSPC_HgtBuf_50[iLoopIdx] := 120.0;")
    lines.append("        arSPC_OffXBuf_50[iLoopIdx] := 0.0;")
    lines.append("        arSPC_OffYBuf_50[iLoopIdx] := 0.0;")
    lines.append("    END_FOR;")
    lines.append("    iSPC_SampleCount := 50;")
    lines.append("    bInitMatrices := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # ---------------- PHASE 1: 2oo3 TMR VOTING ----------------
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS TRANSFER *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("IF bEnable THEN")
    for name, unit, desc, disc, vmin, vmax, nom, dt_ms in TMR_TRIADS:
        slew_step = max(abs(vmax - vmin) * 0.05, 0.5)
        lines.append(f"    (* --- 2oo3 TMR TRIAD: {desc} [{unit}] (Range: {vmin}..{vmax}, Discrepancy: {disc} [{unit}], Dwell: {dt_ms} [ms]) --- *)")
        lines.append(f"    bTMR_{name}_OkA := bTMR_{name}_ChA_Valid AND (rTMR_{name}_ChA >= {vmin:.3f}) AND (rTMR_{name}_ChA <= {vmax:.3f}) AND NOT bTMR_{name}_FaultA;")
        lines.append(f"    bTMR_{name}_OkB := bTMR_{name}_ChB_Valid AND (rTMR_{name}_ChB >= {vmin:.3f}) AND (rTMR_{name}_ChB <= {vmax:.3f}) AND NOT bTMR_{name}_FaultB;")
        lines.append(f"    bTMR_{name}_OkC := bTMR_{name}_ChC_Valid AND (rTMR_{name}_ChC >= {vmin:.3f}) AND (rTMR_{name}_ChC <= {vmax:.3f}) AND NOT bTMR_{name}_FaultC;")
        lines.append("")
        lines.append(f"    rTMR_{name}_DiffAB := ABS(rTMR_{name}_ChA - rTMR_{name}_ChB);")
        lines.append(f"    rTMR_{name}_DiffBC := ABS(rTMR_{name}_ChB - rTMR_{name}_ChC);")
        lines.append(f"    rTMR_{name}_DiffAC := ABS(rTMR_{name}_ChA - rTMR_{name}_ChC);")
        lines.append("")
        lines.append(f"    tonTMR_{name}_DiscA(IN := (bTMR_{name}_OkB AND bTMR_{name}_OkC AND (rTMR_{name}_DiffBC <= rTMR_{name}_DiscLim) AND ((rTMR_{name}_DiffAB > rTMR_{name}_DiscLim) OR (rTMR_{name}_DiffAC > rTMR_{name}_DiscLim))), PT := T#{int(dt_ms)}MS);")
        lines.append(f"    tonTMR_{name}_DiscB(IN := (bTMR_{name}_OkA AND bTMR_{name}_OkC AND (rTMR_{name}_DiffAC <= rTMR_{name}_DiscLim) AND ((rTMR_{name}_DiffAB > rTMR_{name}_DiscLim) OR (rTMR_{name}_DiffBC > rTMR_{name}_DiscLim))), PT := T#{int(dt_ms)}MS);")
        lines.append(f"    tonTMR_{name}_DiscC(IN := (bTMR_{name}_OkA AND bTMR_{name}_OkB AND (rTMR_{name}_DiffAB <= rTMR_{name}_DiscLim) AND ((rTMR_{name}_DiffAC > rTMR_{name}_DiscLim) OR (rTMR_{name}_DiffBC > rTMR_{name}_DiscLim))), PT := T#{int(dt_ms)}MS);")
        lines.append("")
        lines.append(f"    IF tonTMR_{name}_DiscA.Q THEN bTMR_{name}_FaultA := TRUE; END_IF;")
        lines.append(f"    IF tonTMR_{name}_DiscB.Q THEN bTMR_{name}_FaultB := TRUE; END_IF;")
        lines.append(f"    IF tonTMR_{name}_DiscC.Q THEN bTMR_{name}_FaultC := TRUE; END_IF;")
        lines.append("")
        lines.append(f"    (* Re-integration stability window when operator requests fault clear *)")
        lines.append(f"    tonTMR_{name}_Reint(IN := (bClearCmd OR bResetCmd) AND (rTMR_{name}_DiffAB <= (rTMR_{name}_DiscLim * 0.5)) AND (rTMR_{name}_DiffBC <= (rTMR_{name}_DiscLim * 0.5)), PT := T#500MS);")
        lines.append(f"    IF tonTMR_{name}_Reint.Q THEN")
        lines.append(f"        bTMR_{name}_FaultA := FALSE;")
        lines.append(f"        bTMR_{name}_FaultB := FALSE;")
        lines.append(f"        bTMR_{name}_FaultC := FALSE;")
        lines.append(f"    END_IF;")
        lines.append("")
        lines.append(f"    (* 2oo3 Median / 1oo2 Mean / 1oo1 Hold / Safe-Fallback Voting Tree *)")
        lines.append(f"    IF bTMR_{name}_OkA AND bTMR_{name}_OkB AND bTMR_{name}_OkC THEN")
        lines.append(f"        iTMR_{name}_Mode := 3;")
        lines.append(f"        bTMR_{name}_Degraded1oo2 := FALSE;")
        lines.append(f"        bTMR_{name}_Degraded1oo1 := FALSE;")
        lines.append(f"        bTMR_{name}_AllFailed := FALSE;")
        lines.append(f"        (* Exact 3-channel median voter *)")
        lines.append(f"        IF ((rTMR_{name}_ChA >= rTMR_{name}_ChB) AND (rTMR_{name}_ChA <= rTMR_{name}_ChC)) OR ((rTMR_{name}_ChA <= rTMR_{name}_ChB) AND (rTMR_{name}_ChA >= rTMR_{name}_ChC)) THEN")
        lines.append(f"            rTMR_{name}_RawTarget := rTMR_{name}_ChA;")
        lines.append(f"        ELSIF ((rTMR_{name}_ChB >= rTMR_{name}_ChA) AND (rTMR_{name}_ChB <= rTMR_{name}_ChC)) OR ((rTMR_{name}_ChB <= rTMR_{name}_ChA) AND (rTMR_{name}_ChB >= rTMR_{name}_ChC)) THEN")
        lines.append(f"            rTMR_{name}_RawTarget := rTMR_{name}_ChB;")
        lines.append(f"        ELSE")
        lines.append(f"            rTMR_{name}_RawTarget := rTMR_{name}_ChC;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSIF bTMR_{name}_OkA AND bTMR_{name}_OkB THEN")
        lines.append(f"        iTMR_{name}_Mode := 2; bTMR_{name}_Degraded1oo2 := TRUE; bTMR_{name}_Degraded1oo1 := FALSE; bTMR_{name}_AllFailed := FALSE;")
        lines.append(f"        rTMR_{name}_RawTarget := 0.5 * (rTMR_{name}_ChA + rTMR_{name}_ChB);")
        lines.append(f"    ELSIF bTMR_{name}_OkB AND bTMR_{name}_OkC THEN")
        lines.append(f"        iTMR_{name}_Mode := 2; bTMR_{name}_Degraded1oo2 := TRUE; bTMR_{name}_Degraded1oo1 := FALSE; bTMR_{name}_AllFailed := FALSE;")
        lines.append(f"        rTMR_{name}_RawTarget := 0.5 * (rTMR_{name}_ChB + rTMR_{name}_ChC);")
        lines.append(f"    ELSIF bTMR_{name}_OkA AND bTMR_{name}_OkC THEN")
        lines.append(f"        iTMR_{name}_Mode := 2; bTMR_{name}_Degraded1oo2 := TRUE; bTMR_{name}_Degraded1oo1 := FALSE; bTMR_{name}_AllFailed := FALSE;")
        lines.append(f"        rTMR_{name}_RawTarget := 0.5 * (rTMR_{name}_ChA + rTMR_{name}_ChC);")
        lines.append(f"    ELSIF bTMR_{name}_OkA THEN")
        lines.append(f"        iTMR_{name}_Mode := 1; bTMR_{name}_Degraded1oo2 := FALSE; bTMR_{name}_Degraded1oo1 := TRUE; bTMR_{name}_AllFailed := FALSE;")
        lines.append(f"        rTMR_{name}_RawTarget := rTMR_{name}_ChA;")
        lines.append(f"    ELSIF bTMR_{name}_OkB THEN")
        lines.append(f"        iTMR_{name}_Mode := 1; bTMR_{name}_Degraded1oo2 := FALSE; bTMR_{name}_Degraded1oo1 := TRUE; bTMR_{name}_AllFailed := FALSE;")
        lines.append(f"        rTMR_{name}_RawTarget := rTMR_{name}_ChB;")
        lines.append(f"    ELSIF bTMR_{name}_OkC THEN")
        lines.append(f"        iTMR_{name}_Mode := 1; bTMR_{name}_Degraded1oo2 := FALSE; bTMR_{name}_Degraded1oo1 := TRUE; bTMR_{name}_AllFailed := FALSE;")
        lines.append(f"        rTMR_{name}_RawTarget := rTMR_{name}_ChC;")
        lines.append(f"    ELSE")
        lines.append(f"        iTMR_{name}_Mode := 0; bTMR_{name}_Degraded1oo2 := FALSE; bTMR_{name}_Degraded1oo1 := FALSE; bTMR_{name}_AllFailed := TRUE;")
        lines.append(f"        rTMR_{name}_RawTarget := {nom:.3f}; (* Safe deterministic fallback [{unit}] *)")
        lines.append(f"    END_IF;")
        lines.append("")
        lines.append(f"    (* Bumpless Slew-Rate Limited Output Transition [{unit}/scan] *)")
        lines.append(f"    IF (rTMR_{name}_RawTarget - rTMR_{name}_PrevOut) > {slew_step:.3f} THEN")
        lines.append(f"        rTMR_{name}_Voted := rTMR_{name}_PrevOut + {slew_step:.3f};")
        lines.append(f"    ELSIF (rTMR_{name}_RawTarget - rTMR_{name}_PrevOut) < -{slew_step:.3f} THEN")
        lines.append(f"        rTMR_{name}_Voted := rTMR_{name}_PrevOut - {slew_step:.3f};")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{name}_Voted := rTMR_{name}_RawTarget;")
        lines.append(f"    END_IF;")
        lines.append(f"    rTMR_{name}_PrevOut := rTMR_{name}_Voted;")
        lines.append("")
    lines.append("    rEst_ZRef_TMR_um          := rTMR_ZRef_Voted;")
    lines.append("    rEst_Vac_TMR_bar          := rTMR_Vac_Voted;")
    lines.append("    rEst_DlpFlux_TMR_mW_cm2   := rTMR_DlpFlux_Voted;")
    lines.append("    rEst_ChamberTemp_TMR_degC := rTMR_ChamberTemp_Voted;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    out = generate()
    print(f"02_phase1_tmr length: {len(out):,} chars")
