# part2_init_and_tmr.py
"""
Generates Part 2 of FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam:
- One-shot deterministic initialization of 8x8 A, B, C, D, L matrices,
  MPC Q, P, R, S weights, box & slew constraints, and 50-billet SPC arrays.
- Phase 1: Full 6-triad 2oo3 Triple Modular Redundancy (TMR) voting logic with
  OOR checks, pairwise discrepancy timers, median selection, and bumpless 1oo2 degradation.
"""

def build_part2() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 0: DETERMINISTIC ONE-SHOT MATRIX, OBSERVER & SPC INITIALIZATION        *)")
    a("(* ============================================================================ *)")
    a("diScanCounter := diScanCounter + 1;")
    a("IF rParam_SampleTime_ms >= 5.0 AND rParam_SampleTime_ms <= 200.0 THEN")
    a("    rTs_sec := rParam_SampleTime_ms * 0.001;")
    a("ELSE")
    a("    rTs_sec := 0.020;")
    a("END_IF;")
    a("")
    a("IF NOT bInitialized THEN")
    a("    (* --- 8x8 Discrete State Transition Matrix A_mat (Ts = 20 ms) --- *)")
    a("    (* State order: 1:RamPos[mm], 2:RamVel[mm/s], 3:MainPress[bar], 4:DeformTemp[deg C], *)")
    a("    (*              5:ExitTemp[deg C], 6:ContZ12[deg C], 7:ContZ34[deg C], 8:AdiabHeat[kW] *)")
    A_vals = [
        [1.0000, -0.0200, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000,  0.8850, 0.0145, 0.0022, 0.0000, 0.0000, 0.0000,-0.0004],
        [0.0000, -0.4200, 0.9420,-0.0180, 0.0000, 0.0015, 0.0020, 0.0035],
        [0.0000,  0.0320, 0.0048, 0.9860, 0.0012, 0.0042, 0.0068, 0.0115],
        [0.0000,  0.0185, 0.0021, 0.0450, 0.9480, 0.0008, 0.0045, 0.0062],
        [0.0000, -0.0005, 0.0000, 0.0018, 0.0000, 0.9965, 0.0018, 0.0006],
        [0.0000,  0.0004, 0.0000, 0.0032, 0.0010, 0.0018, 0.9958, 0.0012],
        [0.0000,  0.1450, 0.0280,-0.0120, 0.0000, 0.0000, 0.0000, 0.9250],
    ]
    for i in range(8):
        for j in range(8):
            a(f"    A_mat[{i+1}, {j+1}] := {A_vals[i][j]:.4f};")

    a("")
    a("    (* --- 8x6 Discrete Control Input Matrix B_mat --- *)")
    a("    (* Inputs: 1:RamValve[%], 2:ReliefTrim[bar], 3:HeatZ12[%], 4:HeatZ34[%], 5:N2Valve[%], 6:PullerTrim[kN] *)")
    B_vals = [
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.1250, 0.0085, 0.0000, 0.0000, 0.0000, 0.0120],
        [0.4800, 0.0520, 0.0000, 0.0000, 0.0000,-0.0450],
        [0.0045, 0.0004, 0.0008, 0.0014,-0.0195, 0.0000],
        [0.0022, 0.0002, 0.0002, 0.0009,-0.0285, 0.0005],
        [0.0000, 0.0000, 0.0140, 0.0012, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0012, 0.0155,-0.0032, 0.0000],
        [0.0620, 0.0040, 0.0000, 0.0000,-0.0110, 0.0015],
    ]
    for i in range(8):
        for j in range(6):
            a(f"    B_mat[{i+1}, {j+1}] := {B_vals[i][j]:.4f};")

    a("")
    a("    (* --- 8x8 Output Observation Matrix C_mat (Diagonal + Thermal Coupling) --- *)")
    for i in range(8):
        for j in range(8):
            val = 1.0 if i == j else (0.015 if (i == 4 and j == 3) else 0.0)
            a(f"    C_mat[{i+1}, {j+1}] := {val:.4f};")

    a("")
    a("    (* --- 8x6 Direct Feedthrough Matrix D_mat --- *)")
    for i in range(8):
        for j in range(6):
            val = 0.012 if (i == 2 and j == 1) else 0.0
            a(f"    D_mat[{i+1}, {j+1}] := {val:.4f};")

    a("")
    a("    (* --- 8x8 Luenberger Observer Gain Matrix L_obs --- *)")
    L_diag = [0.65, 0.48, 0.52, 0.35, 0.58, 0.40, 0.42, 0.30]
    for i in range(8):
        for j in range(8):
            if i == j:
                val = L_diag[i]
            elif i == 3 and j == 4:
                val = 0.14
            elif i == 7 and j == 2:
                val = 0.09
            else:
                val = 0.0
            a(f"    L_obs[{i+1}, {j+1}] := {val:.4f};")

    a("")
    a("    (* --- Receding-Horizon MPC Quadratic Weights (Q, P, R, S) & Constraints --- *)")
    Q_vals = [0.05, 8.50, 0.35, 14.00, 32.00, 2.50, 3.00, 0.10]
    P_vals = [0.10, 16.00, 0.70, 28.00, 64.00, 5.00, 6.00, 0.20]
    R_vals = [0.25, 0.18, 0.08, 0.08, 0.35, 0.15]
    S_vals = [1.80, 0.90, 0.40, 0.40, 2.20, 0.65]
    umin_vals = [0.0, -40.0, 0.0, 0.0, 0.0, -10.0]
    umax_vals = [100.0, 40.0, 100.0, 100.0, 100.0, 15.0]
    dumax_vals = [6.5, 4.0, 5.0, 5.0, 8.0, 1.5]
    for i in range(8):
        a(f"    Q_mpc[{i+1}] := {Q_vals[i]:.4f};")
        a(f"    P_mpc[{i+1}] := {P_vals[i]:.4f};")
    for j in range(6):
        a(f"    R_mpc[{j+1}] := {R_vals[j]:.4f};")
        a(f"    S_mpc[{j+1}] := {S_vals[j]:.4f};")
        a(f"    u_min[{j+1}] := {umin_vals[j]:.4f};")
        a(f"    u_max[{j+1}] := {umax_vals[j]:.4f};")
        a(f"    du_max[{j+1}] := {dumax_vals[j]:.4f};")

    a("")
    a("    (* --- Initialize State Estimates & Target Vector --- *)")
    a("    x_hat[1] := rParam_BilletLength_mm;")
    a("    x_hat[2] := 0.0;")
    a("    x_hat[3] := 0.0;")
    a("    x_hat[4] := rParam_BilletFrontTemp_degC;")
    a("    x_hat[5] := rSP_ExitTemp_degC;")
    a("    x_hat[6] := rSP_ContainerZone1_degC;")
    a("    x_hat[7] := rSP_ContainerZone4_degC;")
    a("    x_hat[8] := 0.0;")
    a("")
    a("    (* --- Initialize Rolling 50-Billet SPC Ring Buffers --- *)")
    a("    FOR iIdx := 1 TO 50 DO")
    a("        arrSPC_ExitTemp_degC[iIdx] := rSP_ExitTemp_degC;")
    a("        arrSPC_BreakPress_bar[iIdx] := 260.0;")
    a("        arrSPC_RamSpeed_mm_s[iIdx] := rSP_RamSpeedBase_mm_s;")
    a("        arrSPC_ButtLen_mm[iIdx] := rParam_ButtTarget_mm;")
    a("    END_FOR;")
    a("    bInitialized := TRUE;")
    a("END_IF;")
    a("")

    # -------------------------------------------------------------------------
    # PHASE 1: 6-TRIAD 2oo3 TMR VOTING
    # -------------------------------------------------------------------------
    a("(* ============================================================================ *)")
    a("(* PHASE 1: 6-TRIAD 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING          *)")
    a("(* Discrepancy timers (200 ms), OOR checks, median vote, bumpless 1oo2 fallback *)")
    a("(* ============================================================================ *)")

    triad_specs = [
        ("T1_RamPos", "rRamPos_ChA_mm", "rRamPos_ChB_mm", "rRamPos_ChC_mm", "-5.0", "1650.0", "mm"),
        ("T2_MainPress", "rMainPress_ChA_bar", "rMainPress_ChB_bar", "rMainPress_ChC_bar", "-2.0", "380.0", "bar"),
        ("T3_ExitPyro", "rExitPyro_ChA_degC", "rExitPyro_ChB_degC", "rExitPyro_ChC_degC", "150.0", "680.0", "deg C"),
        ("T4_ContZ4", "rContZ4Temp_ChA_degC", "rContZ4Temp_ChB_degC", "rContZ4Temp_ChC_degC", "10.0", "620.0", "deg C"),
        ("T5_N2Flow", "rN2Flow_ChA_kg_min", "rN2Flow_ChB_kg_min", "rN2Flow_ChC_kg_min", "-0.2", "30.0", "kg/min"),
        ("T6_OilTemp", "rOilTemp_ChA_degC", "rOilTemp_ChB_degC", "rOilTemp_ChC_degC", "-5.0", "110.0", "deg C"),
    ]

    for tname, chA, chB, chC, lo, hi, unit in triad_specs:
        a(f"(* --- 2oo3 TMR Triad: {tname} [{unit}] (Range: {lo} .. {hi} {unit}) --- *)")
        a(f"r{tname}_PrevVoted := r{tname}_Voted;")
        a(f"r{tname}_ChA_Val := {chA};")
        a(f"r{tname}_ChB_Val := {chB};")
        a(f"r{tname}_ChC_Val := {chC};")
        a("")
        a(f"b{tname}_ChA_OOR := (r{tname}_ChA_Val < {lo}) OR (r{tname}_ChA_Val > {hi});")
        a(f"b{tname}_ChB_OOR := (r{tname}_ChB_Val < {lo}) OR (r{tname}_ChB_Val > {hi});")
        a(f"b{tname}_ChC_OOR := (r{tname}_ChC_Val < {lo}) OR (r{tname}_ChC_Val > {hi});")
        a("")
        a(f"(* Pairwise Discrepancy Evaluation & 200 ms Debounce Timers *)")
        a(f"IF ABS(r{tname}_ChA_Val - r{tname}_ChB_Val) > r{tname}_Tol THEN")
        a(f"    i{tname}_DiscAB_Tmr_ms := i{tname}_DiscAB_Tmr_ms + rParam_SampleTime_ms;")
        a(f"ELSE")
        a(f"    i{tname}_DiscAB_Tmr_ms := 0.0;")
        a(f"END_IF;")
        a(f"b{tname}_Disc_AB := (i{tname}_DiscAB_Tmr_ms >= 200.0);")
        a("")
        a(f"IF ABS(r{tname}_ChB_Val - r{tname}_ChC_Val) > r{tname}_Tol THEN")
        a(f"    i{tname}_DiscBC_Tmr_ms := i{tname}_DiscBC_Tmr_ms + rParam_SampleTime_ms;")
        a(f"ELSE")
        a(f"    i{tname}_DiscBC_Tmr_ms := 0.0;")
        a(f"END_IF;")
        a(f"b{tname}_Disc_BC := (i{tname}_DiscBC_Tmr_ms >= 200.0);")
        a("")
        a(f"IF ABS(r{tname}_ChA_Val - r{tname}_ChC_Val) > r{tname}_Tol THEN")
        a(f"    i{tname}_DiscAC_Tmr_ms := i{tname}_DiscAC_Tmr_ms + rParam_SampleTime_ms;")
        a(f"ELSE")
        a(f"    i{tname}_DiscAC_Tmr_ms := 0.0;")
        a(f"END_IF;")
        a(f"b{tname}_Disc_AC := (i{tname}_DiscAC_Tmr_ms >= 200.0);")
        a("")
        a(f"(* Isolate Faulted Channel via OOR or Dual-Pair Discrepancy *)")
        a(f"b{tname}_ChA_Fault := b{tname}_ChA_OOR OR (b{tname}_Disc_AB AND b{tname}_Disc_AC AND (NOT b{tname}_Disc_BC));")
        a(f"b{tname}_ChB_Fault := b{tname}_ChB_OOR OR (b{tname}_Disc_AB AND b{tname}_Disc_BC AND (NOT b{tname}_Disc_AC));")
        a(f"b{tname}_ChC_Fault := b{tname}_ChC_OOR OR (b{tname}_Disc_BC AND b{tname}_Disc_AC AND (NOT b{tname}_Disc_AB));")
        a("")
        a(f"(* Voting Arbiter: 3oo3 Median -> 1oo2 Average -> 1oo1 / 0oo3 Bumpless Hold *)")
        a(f"IF (NOT b{tname}_ChA_Fault) AND (NOT b{tname}_ChB_Fault) AND (NOT b{tname}_ChC_Fault) THEN")
        a(f"    (* Exact 3-Channel Median Selection *)")
        a(f"    IF ((r{tname}_ChA_Val >= r{tname}_ChB_Val) AND (r{tname}_ChA_Val <= r{tname}_ChC_Val)) OR ((r{tname}_ChA_Val <= r{tname}_ChB_Val) AND (r{tname}_ChA_Val >= r{tname}_ChC_Val)) THEN")
        a(f"        rTempCalc := r{tname}_ChA_Val;")
        a(f"    ELSIF ((r{tname}_ChB_Val >= r{tname}_ChA_Val) AND (r{tname}_ChB_Val <= r{tname}_ChC_Val)) OR ((r{tname}_ChB_Val <= r{tname}_ChA_Val) AND (r{tname}_ChB_Val >= r{tname}_ChC_Val)) THEN")
        a(f"        rTempCalc := r{tname}_ChB_Val;")
        a(f"    ELSE")
        a(f"        rTempCalc := r{tname}_ChC_Val;")
        a(f"    END_IF;")
        a(f"    b{tname}_Degraded_1oo2 := FALSE;")
        a(f"    b{tname}_TotalLoss_0oo3 := FALSE;")
        a(f"    i{tname}_QualityCode := 3;")
        a(f"ELSIF b{tname}_ChA_Fault AND (NOT b{tname}_ChB_Fault) AND (NOT b{tname}_ChC_Fault) THEN")
        a(f"    rTempCalc := 0.5 * (r{tname}_ChB_Val + r{tname}_ChC_Val);")
        a(f"    IF NOT b{tname}_Degraded_1oo2 THEN")
        a(f"        r{tname}_BumpOffset := r{tname}_PrevVoted - rTempCalc;")
        a(f"    END_IF;")
        a(f"    b{tname}_Degraded_1oo2 := TRUE;")
        a(f"    b{tname}_TotalLoss_0oo3 := FALSE;")
        a(f"    i{tname}_QualityCode := 2;")
        a(f"ELSIF b{tname}_ChB_Fault AND (NOT b{tname}_ChA_Fault) AND (NOT b{tname}_ChC_Fault) THEN")
        a(f"    rTempCalc := 0.5 * (r{tname}_ChA_Val + r{tname}_ChC_Val);")
        a(f"    IF NOT b{tname}_Degraded_1oo2 THEN")
        a(f"        r{tname}_BumpOffset := r{tname}_PrevVoted - rTempCalc;")
        a(f"    END_IF;")
        a(f"    b{tname}_Degraded_1oo2 := TRUE;")
        a(f"    b{tname}_TotalLoss_0oo3 := FALSE;")
        a(f"    i{tname}_QualityCode := 2;")
        a(f"ELSIF b{tname}_ChC_Fault AND (NOT b{tname}_ChA_Fault) AND (NOT b{tname}_ChB_Fault) THEN")
        a(f"    rTempCalc := 0.5 * (r{tname}_ChA_Val + r{tname}_ChB_Val);")
        a(f"    IF NOT b{tname}_Degraded_1oo2 THEN")
        a(f"        r{tname}_BumpOffset := r{tname}_PrevVoted - rTempCalc;")
        a(f"    END_IF;")
        a(f"    b{tname}_Degraded_1oo2 := TRUE;")
        a(f"    b{tname}_TotalLoss_0oo3 := FALSE;")
        a(f"    i{tname}_QualityCode := 2;")
        a(f"ELSIF (NOT b{tname}_ChA_Fault) AND b{tname}_ChB_Fault AND b{tname}_ChC_Fault THEN")
        a(f"    rTempCalc := r{tname}_ChA_Val;")
        a(f"    b{tname}_Degraded_1oo2 := TRUE;")
        a(f"    b{tname}_TotalLoss_0oo3 := FALSE;")
        a(f"    i{tname}_QualityCode := 1;")
        a(f"ELSIF (NOT b{tname}_ChB_Fault) AND b{tname}_ChA_Fault AND b{tname}_ChC_Fault THEN")
        a(f"    rTempCalc := r{tname}_ChB_Val;")
        a(f"    b{tname}_Degraded_1oo2 := TRUE;")
        a(f"    b{tname}_TotalLoss_0oo3 := FALSE;")
        a(f"    i{tname}_QualityCode := 1;")
        a(f"ELSIF (NOT b{tname}_ChC_Fault) AND b{tname}_ChA_Fault AND b{tname}_ChB_Fault THEN")
        a(f"    rTempCalc := r{tname}_ChC_Val;")
        a(f"    b{tname}_Degraded_1oo2 := TRUE;")
        a(f"    b{tname}_TotalLoss_0oo3 := FALSE;")
        a(f"    i{tname}_QualityCode := 1;")
        a(f"ELSE")
        a(f"    rTempCalc := r{tname}_PrevVoted;")
        a(f"    b{tname}_Degraded_1oo2 := TRUE;")
        a(f"    b{tname}_TotalLoss_0oo3 := TRUE;")
        a(f"    i{tname}_QualityCode := 0;")
        a(f"END_IF;")
        a("")
        a(f"(* Bumpless Exponential Offset Decay Over 20 Scans *)")
        a(f"r{tname}_BumpOffset := r{tname}_BumpOffset * 0.85;")
        a(f"IF ABS(r{tname}_BumpOffset) < 0.01 THEN")
        a(f"    r{tname}_BumpOffset := 0.0;")
        a(f"END_IF;")
        a(f"r{tname}_Voted := rTempCalc + r{tname}_BumpOffset;")
        a("")

    a("(* Map Voted Triad Signals to Physical Telemetry Outputs *)")
    a("rVal_RamPosVoted_mm := rT1_RamPos_Voted;")
    a("rVal_MainPressVoted_bar := rT2_MainPress_Voted;")
    a("rVal_ExitTempVoted_degC := rT3_ExitPyro_Voted;")
    a("rVal_MainThrust_kN := rVal_MainPressVoted_bar * 100.0 * rRamArea_m2;")
    a("IF diScanCounter > 1 THEN")
    a("    rRamSpeedRaw_mm_s := (rVal_RamPosVoted_mm - rRamPosPrev_mm) / rTs_sec;")
    a("ELSE")
    a("    rRamSpeedRaw_mm_s := 0.0;")
    a("END_IF;")
    a("rRamPosPrev_mm := rVal_RamPosVoted_mm;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    txt = build_part2()
    print(f"Part 2 generated: {len(txt):,} chars, {len(txt.splitlines())} lines")
