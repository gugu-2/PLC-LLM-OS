"""
mod_02_tmr.py
Generates First-Scan Matrix/Kinematics Initialization and
PHASE 1: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting
across 6 physical sensor triads (18 redundant channels) with rate-of-change
diagnostics, dynamic discrepancy timers, and bumpless degradation.
"""

def generate_phase1_tmr() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 0: DETERMINISTIC FIRST-SCAN MATRIX, KINEMATIC & SPC INITIALIZATION     *)")
    a("(* ============================================================================ *)")
    a("IF rScanTime_s < 0.0005 THEN")
    a("    rDt := 0.0005; (* Lower scan clamp 0.5 [ms] *)")
    a("ELSIF rScanTime_s > 0.020 THEN")
    a("    rDt := 0.020;  (* Upper scan clamp 20.0 [ms] *)")
    a("ELSE")
    a("    rDt := rScanTime_s;")
    a("END_IF;")
    a("")
    a("IF NOT bInitialized THEN")
    a("    (* --- 0.1 Initialize 8x8 Discrete State-Space System Matrix A (Ts = 2 [ms]) --- *)")
    a("    (* State Mapping: x1=T_core[degC], x2=T_mid[degC], x3=T_edge[degC], x4=WaferBow[um], *)")
    a("    (*                x5=HexErrX[um], x6=HexErrY[um], x7=PiezoDeflZ[um], x8=Force[N]     *)")
    A_mat = [
        [0.9982, 0.0014, 0.0001, 0.0000, 0.0000, 0.0000, 0.0000, -0.0002],
        [0.0012, 0.9974, 0.0011, 0.0000, 0.0000, 0.0000, 0.0000, -0.0001],
        [0.0002, 0.0013, 0.9979, 0.0000, 0.0000, 0.0000, 0.0000,  0.0000],
        [0.0145, -0.0040, -0.0105, 0.9920, 0.0000, 0.0000, 0.0012, -0.0035],
        [0.0004, 0.0002, -0.0006, 0.0025, 0.9150, 0.0045, 0.0000,  0.0018],
        [0.0004, 0.0002, -0.0006, 0.0025, -0.0045, 0.9150, 0.0000,  0.0018],
        [0.0008, 0.0003, 0.0001, 0.0080, 0.0000, 0.0000, 0.8850, -0.0240],
        [0.0000, 0.0000, 0.0000, 0.0120, 0.0000, 0.0000, 0.1850,  0.8620],
    ]
    for r in range(8):
        for c in range(8):
            a(f"    arrA[{r+1}, {c+1}] := {A_mat[r][c]:.6f};")
    a("")

    a("    (* --- 0.2 Initialize 8x6 Discrete Control Input Matrix B --- *)")
    a("    (* u1=PeltierZ1[A], u2=PeltierZ2[A], u3=PeltierZ3[A], u4=HexVelX[mm/s], u5=HexVelY[mm/s], u6=PiezoZ[V] *)")
    B_mat = [
        [0.0185, 0.0022, 0.0003, 0.0000, 0.0000, 0.0000],
        [0.0021, 0.0178, 0.0024, 0.0000, 0.0000, 0.0000],
        [0.0004, 0.0025, 0.0192, 0.0000, 0.0000, 0.0000],
        [0.0011, -0.0003, -0.0009, 0.0000, 0.0000, 0.0008],
        [0.0000, 0.0000, 0.0000, -1.8500, 0.0120, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0120, -1.8500, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000,  0.0950],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000,  0.0720],
    ]
    for r in range(8):
        for c in range(6):
            a(f"    arrB[{r+1}, {c+1}] := {B_mat[r][c]:.6f};")
    a("")

    a("    (* --- 0.3 Initialize 8x4 Disturbance Matrix Ew --- *)")
    a("    (* w1=CoolantTemp[degC], w2=AmbientTemp[degC], w3=ProbeCardTemp[degC], w4=VacPressNorm[bar] *)")
    Ew_mat = [
        [0.0012, 0.0002, 0.0004, -0.0015],
        [0.0014, 0.0003, 0.0002, -0.0012],
        [0.0016, 0.0008, 0.0001, -0.0009],
        [0.0002, 0.0001, 0.0005,  0.0040],
        [0.0000, 0.0003, 0.0001,  0.0000],
        [0.0000, 0.0003, 0.0001,  0.0000],
        [0.0000, 0.0001, 0.0002,  0.0015],
        [0.0000, 0.0000, 0.0004,  0.0022],
    ]
    for r in range(8):
        for c in range(4):
            a(f"    arrEw[{r+1}, {c+1}] := {Ew_mat[r][c]:.6f};")
    a("")

    a("    (* --- 0.4 Initialize 8x8 Output Matrix C, Feedthrough D, and Observer Gain L --- *)")
    for r in range(8):
        for c in range(8):
            val_c = 1.0 if r == c else (0.015 if (r == 3 and c == 0) else 0.0)
            val_l = 0.42 if r == c else (0.025 if abs(r - c) == 1 else 0.0)
            a(f"    arrC[{r+1}, {c+1}] := {val_c:.6f};")
            a(f"    arrL_Obs[{r+1}, {c+1}] := {val_l:.6f};")
    for r in range(8):
        for c in range(6):
            val_d = 0.002 if (r == c and r < 3) else 0.0
            a(f"    arrD[{r+1}, {c+1}] := {val_d:.6f};")
    a("")

    a("    (* --- 0.5 Initialize MPC Penalty Matrices Q, R, R_Delta, P_Term & Bounds --- *)")
    Q_diag = [45.0, 35.0, 45.0, 12.0, 280.0, 280.0, 65.0, 110.0]
    P_diag = [120.0, 95.0, 120.0, 35.0, 620.0, 620.0, 145.0, 240.0]
    R_diag = [0.25, 0.25, 0.25, 1.50, 1.50, 0.18]
    RD_diag = [1.20, 1.20, 1.20, 4.50, 4.50, 0.85]
    u_min = [-18.0, -18.0, -18.0, -25.0, -25.0, 0.0]
    u_max = [18.0, 18.0, 18.0, 25.0, 25.0, 150.0]
    du_max = [1.5, 1.5, 1.5, 3.0, 3.0, 8.0]
    for r in range(8):
        for c in range(8):
            qv = Q_diag[r] if r == c else ( -8.0 if (r < 3 and c < 3 and abs(r-c)==1) else 0.0 )
            pv = P_diag[r] if r == c else ( -15.0 if (r < 3 and c < 3 and abs(r-c)==1) else 0.0 )
            a(f"    arrQ[{r+1}, {c+1}] := {qv:.6f};")
            a(f"    arrP_Term[{r+1}, {c+1}] := {pv:.6f};")
    for r in range(6):
        for c in range(6):
            rv = R_diag[r] if r == c else 0.0
            rdv = RD_diag[r] if r == c else 0.0
            a(f"    arrR[{r+1}, {c+1}] := {rv:.6f};")
            a(f"    arrR_Delta[{r+1}, {c+1}] := {rdv:.6f};")
        a(f"    arrU_Min[{r+1}] := {u_min[r]:.4f};")
        a(f"    arrU_Max[{r+1}] := {u_max[r]:.4f};")
        a(f"    arrDU_Max[{r+1}] := {du_max[r]:.4f};")
        a(f"    arrU_Act[{r+1}] := 0.0;")
        a(f"    arrU_Prev[{r+1}] := 0.0;")
    a("")

    a("    (* --- 0.6 Initialize 6-DOF Hexapod Stewart Platform Joint Geometry (60-deg Symmetric Pairs) --- *)")
    import math
    base_angles = [15.0, 45.0, 135.0, 165.0, 255.0, 285.0]
    plat_angles = [25.0, 35.0, 145.0, 155.0, 265.0, 275.0]
    for i in range(6):
        ba = math.radians(base_angles[i])
        pa = math.radians(plat_angles[i])
        bx = 265000.0 * math.cos(ba)
        by = 265000.0 * math.sin(ba)
        px = 220000.0 * math.cos(pa)
        py = 220000.0 * math.sin(pa)
        a(f"    arrHexBasePosX[{i+1}] := {bx:.4f};  arrHexBasePosY[{i+1}] := {by:.4f};  arrHexBasePosZ[{i+1}] := 0.0;")
        a(f"    arrHexPlatPosX[{i+1}] := {px:.4f};  arrHexPlatPosY[{i+1}] := {py:.4f};  arrHexPlatPosZ[{i+1}] := 0.0;")
    a("")
    a("    (* --- 0.7 Seed State Vector and Rolling 50-Wafer SPC Buffers --- *)")
    a("    arrX_Est[1] := rChuckTempCore_ChA_degC;")
    a("    arrX_Est[2] := rChuckTempMid_degC;")
    a("    arrX_Est[3] := rChuckTempEdge_ChA_degC;")
    a("    arrX_Est[4] := 0.0; arrX_Est[5] := 0.0; arrX_Est[6] := 0.0; arrX_Est[7] := 0.0; arrX_Est[8] := 0.0;")
    a("    FOR iIdx1 := 1 TO 50 DO")
    a("        arrSPC_Force_N[iIdx1] := rRecipeContactForce_N;")
    a("        arrSPC_Scrub_um[iIdx1] := rRecipeScrubTarget_um;")
    a("        arrSPC_ThermalDT_degC[iIdx1] := 0.12;")
    a("        arrSPC_RepeatXY_um[iIdx1] := 0.08;")
    a("    END_FOR;")
    a("    rTempRampTarget_degC := rChuckTempCore_ChA_degC;")
    a("    bInitialized := TRUE;")
    a("END_IF;")
    a("")

    a("(* ============================================================================ *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)")
    a("(*          AND BUMPLESS DEGRADATION ACROSS 6 CRITICAL SENSOR TRIADS            *)")
    a("(* ============================================================================ *)")

    triad_specs = [
        ("T1_CoreT",   "rChuckTempCore_ChA_degC", "rChuckTempCore_ChB_degC", "rChuckTempCore_ChC_degC", "rVotedChuckCore_degC", "25.0",  "15.0",  "Thermo-Chuck Zone-1 Core RTD [deg C]"),
        ("T2_EdgeT",   "rChuckTempEdge_ChA_degC", "rChuckTempEdge_ChB_degC", "rChuckTempEdge_ChC_degC", "rVotedChuckEdge_degC", "25.0",  "15.0",  "Thermo-Chuck Zone-3 Edge Guard RTD [deg C]"),
        ("T3_Force",   "rPiezoForce_ChA_N",       "rPiezoForce_ChB_N",       "rPiezoForce_ChC_N",       "rVotedContactForce_N", "0.0",   "450.0", "Piezo Multi-Axis Z-Overdrive Load Cell [N]"),
        ("T4_HexZ",    "rHexEncZ_ChA_um",         "rHexEncZ_ChB_um",         "rHexEncZ_ChC_um",         "rVotedHexZ_um",        "0.0",   "5000.0","Hexapod Z-Axis Sub-Micron Optical Encoder [um]"),
        ("T5_VacZ1",   "rVacZone1_ChA_mbar",      "rVacZone1_ChB_mbar",      "rVacZone1_ChC_mbar",      "rVotedVacZ1_mbar",     "0.0",   "2000.0","Vacuum Chuck Zone-1 100mm Diff Pressure [mbar]"),
        ("T6_CleanDP", "rCleanroomDP_ChA_Pa",     "rCleanroomDP_ChB_Pa",     "rCleanroomDP_ChC_Pa",     "rVotedCleanroomDP_Pa", "15.0",  "50.0",  "ISO 14644-1 Class 1 Enclosure Diff Press [Pa]"),
    ]

    for tid, chA, chB, chC, outVar, safeVal, rocLim, desc in triad_specs:
        a(f"(* --- TMR TRIAD {tid}: {desc} --- *)")
        a(f"(* Step 1.1: Out-of-Range, Open-Circuit, and Excessive Slew Rate Diagnostics *)")
        a(f"b{tid}_RangeErrA := ({chA} < r{tid}_MinLim) OR ({chA} > r{tid}_MaxLim) OR (ABS({chA} - r{tid}_PrevA) > ({rocLim} * rDt + r{tid}_DiscTol));")
        a(f"b{tid}_RangeErrB := ({chB} < r{tid}_MinLim) OR ({chB} > r{tid}_MaxLim) OR (ABS({chB} - r{tid}_PrevB) > ({rocLim} * rDt + r{tid}_DiscTol));")
        a(f"b{tid}_RangeErrC := ({chC} < r{tid}_MinLim) OR ({chC} > r{tid}_MaxLim) OR (ABS({chC} - r{tid}_PrevC) > ({rocLim} * rDt + r{tid}_DiscTol));")
        a("")
        a(f"(* Step 1.2: Pairwise Discrepancy Magnitude Evaluation *)")
        a(f"r{tid}_DiffAB := ABS({chA} - {chB});")
        a(f"r{tid}_DiffBC := ABS({chB} - {chC});")
        a(f"r{tid}_DiffAC := ABS({chA} - {chC});")
        a("")
        a(f"(* Step 1.3: Dynamic Discrepancy Dwell Timers [ms] *)")
        a(f"IF (r{tid}_DiffAB > r{tid}_DiscTol) AND (NOT b{tid}_RangeErrA) AND (NOT b{tid}_RangeErrB) THEN")
        a(f"    r{tid}_TimerAB_ms := r{tid}_TimerAB_ms + (rDt * 1000.0);")
        a(f"    IF r{tid}_TimerAB_ms >= r{tid}_DiscDwellLim_ms THEN")
        a(f"        b{tid}_DiscLatchAB := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    r{tid}_TimerAB_ms := 0.0;")
        a(f"    IF r{tid}_DiffAB <= (r{tid}_DiscTol * 0.5) THEN")
        a(f"        b{tid}_DiscLatchAB := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"IF (r{tid}_DiffBC > r{tid}_DiscTol) AND (NOT b{tid}_RangeErrB) AND (NOT b{tid}_RangeErrC) THEN")
        a(f"    r{tid}_TimerBC_ms := r{tid}_TimerBC_ms + (rDt * 1000.0);")
        a(f"    IF r{tid}_TimerBC_ms >= r{tid}_DiscDwellLim_ms THEN")
        a(f"        b{tid}_DiscLatchBC := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    r{tid}_TimerBC_ms := 0.0;")
        a(f"    IF r{tid}_DiffBC <= (r{tid}_DiscTol * 0.5) THEN")
        a(f"        b{tid}_DiscLatchBC := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"IF (r{tid}_DiffAC > r{tid}_DiscTol) AND (NOT b{tid}_RangeErrA) AND (NOT b{tid}_RangeErrC) THEN")
        a(f"    r{tid}_TimerAC_ms := r{tid}_TimerAC_ms + (rDt * 1000.0);")
        a(f"    IF r{tid}_TimerAC_ms >= r{tid}_DiscDwellLim_ms THEN")
        a(f"        b{tid}_DiscLatchAC := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    r{tid}_TimerAC_ms := 0.0;")
        a(f"    IF r{tid}_DiffAC <= (r{tid}_DiscTol * 0.5) THEN")
        a(f"        b{tid}_DiscLatchAC := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 1.4: Isolate Faulty Channel via Discrepancy Matrix & Range Flags *)")
        a(f"b{tid}_FaultA := b{tid}_RangeErrA OR (b{tid}_DiscLatchAB AND b{tid}_DiscLatchAC AND (NOT b{tid}_DiscLatchBC));")
        a(f"b{tid}_FaultB := b{tid}_RangeErrB OR (b{tid}_DiscLatchAB AND b{tid}_DiscLatchBC AND (NOT b{tid}_DiscLatchAC));")
        a(f"b{tid}_FaultC := b{tid}_RangeErrC OR (b{tid}_DiscLatchBC AND b{tid}_DiscLatchAC AND (NOT b{tid}_DiscLatchAB));")
        a("")
        a(f"(* Step 1.5: 2oo3 Median Selection & Bumpless Degradation Arbitration *)")
        a(f"IF (NOT b{tid}_FaultA) AND (NOT b{tid}_FaultB) AND (NOT b{tid}_FaultC) THEN")
        a(f"    (* All 3 Channels Healthy -> Exact 2oo3 Median Selector *)")
        a(f"    i{tid}_Mode := 3;")
        a(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} <= {chB}) AND ({chA} >= {chC})) THEN")
        a(f"        rTmp1 := {chA};")
        a(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} <= {chA}) AND ({chB} >= {chC})) THEN")
        a(f"        rTmp1 := {chB};")
        a(f"    ELSE")
        a(f"        rTmp1 := {chC};")
        a(f"    END_IF;")
        a(f"    r{tid}_BumplessBias := r{tid}_BumplessBias * 0.92; (* Decay residual transfer bias *)")
        a(f"    {outVar} := rTmp1 + r{tid}_BumplessBias;")
        a(f"ELSIF (NOT b{tid}_FaultA) AND (NOT b{tid}_FaultB) AND b{tid}_FaultC THEN")
        a(f"    (* Degraded 1oo2 Mode: Channel C Isolated -> Average A & B with Bumpless Hold *)")
        a(f"    IF i{tid}_Mode = 3 THEN")
        a(f"        r{tid}_BumplessBias := r{tid}_PrevVoted - (0.5 * ({chA} + {chB}));")
        a(f"    END_IF;")
        a(f"    i{tid}_Mode := 2;")
        a(f"    r{tid}_BumplessBias := r{tid}_BumplessBias * 0.96;")
        a(f"    {outVar} := (0.5 * ({chA} + {chB})) + r{tid}_BumplessBias;")
        a(f"ELSIF (NOT b{tid}_FaultA) AND b{tid}_FaultB AND (NOT b{tid}_FaultC) THEN")
        a(f"    (* Degraded 1oo2 Mode: Channel B Isolated -> Average A & C *)")
        a(f"    IF i{tid}_Mode = 3 THEN")
        a(f"        r{tid}_BumplessBias := r{tid}_PrevVoted - (0.5 * ({chA} + {chC}));")
        a(f"    END_IF;")
        a(f"    i{tid}_Mode := 2;")
        a(f"    r{tid}_BumplessBias := r{tid}_BumplessBias * 0.96;")
        a(f"    {outVar} := (0.5 * ({chA} + {chC})) + r{tid}_BumplessBias;")
        a(f"ELSIF b{tid}_FaultA AND (NOT b{tid}_FaultB) AND (NOT b{tid}_FaultC) THEN")
        a(f"    (* Degraded 1oo2 Mode: Channel A Isolated -> Average B & C *)")
        a(f"    IF i{tid}_Mode = 3 THEN")
        a(f"        r{tid}_BumplessBias := r{tid}_PrevVoted - (0.5 * ({chB} + {chC}));")
        a(f"    END_IF;")
        a(f"    i{tid}_Mode := 2;")
        a(f"    r{tid}_BumplessBias := r{tid}_BumplessBias * 0.96;")
        a(f"    {outVar} := (0.5 * ({chB} + {chC})) + r{tid}_BumplessBias;")
        a(f"ELSIF (NOT b{tid}_FaultA) AND b{tid}_FaultB AND b{tid}_FaultC THEN")
        a(f"    (* Critical 1oo1 Mode: Only Channel A Valid *)")
        a(f"    IF i{tid}_Mode >= 2 THEN")
        a(f"        r{tid}_BumplessBias := r{tid}_PrevVoted - {chA};")
        a(f"    END_IF;")
        a(f"    i{tid}_Mode := 1;")
        a(f"    r{tid}_BumplessBias := r{tid}_BumplessBias * 0.98;")
        a(f"    {outVar} := {chA} + r{tid}_BumplessBias;")
        a(f"ELSIF b{tid}_FaultA AND (NOT b{tid}_FaultB) AND b{tid}_FaultC THEN")
        a(f"    (* Critical 1oo1 Mode: Only Channel B Valid *)")
        a(f"    IF i{tid}_Mode >= 2 THEN")
        a(f"        r{tid}_BumplessBias := r{tid}_PrevVoted - {chB};")
        a(f"    END_IF;")
        a(f"    i{tid}_Mode := 1;")
        a(f"    r{tid}_BumplessBias := r{tid}_BumplessBias * 0.98;")
        a(f"    {outVar} := {chB} + r{tid}_BumplessBias;")
        a(f"ELSIF b{tid}_FaultA AND b{tid}_FaultB AND (NOT b{tid}_FaultC) THEN")
        a(f"    (* Critical 1oo1 Mode: Only Channel C Valid *)")
        a(f"    IF i{tid}_Mode >= 2 THEN")
        a(f"        r{tid}_BumplessBias := r{tid}_PrevVoted - {chC};")
        a(f"    END_IF;")
        a(f"    i{tid}_Mode := 1;")
        a(f"    r{tid}_BumplessBias := r{tid}_BumplessBias * 0.98;")
        a(f"    {outVar} := {chC} + r{tid}_BumplessBias;")
        a(f"ELSE")
        a(f"    (* 0oo3 Total Triad Failure -> Hold Last Safe Value with Fallback Clamp *)")
        a(f"    i{tid}_Mode := 0;")
        a(f"    IF (r{tid}_PrevVoted >= r{tid}_MinLim) AND (r{tid}_PrevVoted <= r{tid}_MaxLim) THEN")
        a(f"        {outVar} := r{tid}_PrevVoted;")
        a(f"    ELSE")
        a(f"        {outVar} := {safeVal};")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 1.6: Update Previous Scan Memory for Next Cycle Rate-of-Change Diagnostics *)")
        a(f"r{tid}_PrevA := {chA};")
        a(f"r{tid}_PrevB := {chB};")
        a(f"r{tid}_PrevC := {chC};")
        a(f"r{tid}_PrevVoted := {outVar};")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase1_tmr()
    print(f"mod_02_tmr.py length: {len(s):,} chars")
