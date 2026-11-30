"""Part 1: First-Scan Initialization + Phase 1 Unrolled 12-Triad 2oo3 TMR Voting with Discrepancy Timers."""

def generate_part1() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 0: DETERMINISTIC SCAN TIMEBASE, EDGE TRIGGERS & FIRST-SCAN MATRIX / 32-STEP OLTC INITIALIZATION               *)")
    a("(* ==================================================================================================================== *)")
    a("IF rScanTime_ms < 1.0 THEN")
    a("    rDt_s := 0.001;")
    a("ELSIF rScanTime_ms > 50.0 THEN")
    a("    rDt_s := 0.050;")
    a("ELSE")
    a("    rDt_s := rScanTime_ms * 0.001;")
    a("END_IF;")
    a("")
    a("bResetFaultsEdge := bResetFaults AND NOT bPrevResetFaults;")
    a("bPrevResetFaults := bResetFaults;")
    a("bHeatCompletedEdge := bHeatCompletedPulse AND NOT bPrevHeatCompleted;")
    a("bPrevHeatCompleted := bHeatCompletedPulse;")
    a("")
    a("IF bFirstScanInit THEN")
    a("    bFirstScanInit := FALSE;")
    a("    (* --- 12 x TMR Triad Physical Range & Discrepancy Tolerances --- *)")
    a("    (* Triads 1..3: Arc Voltage Phase A, B, C [V] *)")
    a("    arTMR_MinLim[1] := 0.0;      arTMR_MaxLim[1] := 1100.0;   arTMR_DiscrepTol[1] := 25.0;")
    a("    arTMR_MinLim[2] := 0.0;      arTMR_MaxLim[2] := 1100.0;   arTMR_DiscrepTol[2] := 25.0;")
    a("    arTMR_MinLim[3] := 0.0;      arTMR_MaxLim[3] := 1100.0;   arTMR_DiscrepTol[3] := 25.0;")
    a("    (* Triads 4..6: Secondary Electrode Current Phase A, B, C [kA] *)")
    a("    arTMR_MinLim[4] := 0.0;      arTMR_MaxLim[4] := 135.0;    arTMR_DiscrepTol[4] := 3.5;")
    a("    arTMR_MinLim[5] := 0.0;      arTMR_MaxLim[5] := 135.0;    arTMR_DiscrepTol[5] := 3.5;")
    a("    arTMR_MinLim[6] := 0.0;      arTMR_MaxLim[6] := 135.0;    arTMR_DiscrepTol[6] := 3.5;")
    a("    (* Triads 7..9: Hydraulic Mast Stroke LVDT Phase A, B, C [mm] *)")
    a("    arTMR_MinLim[7] := -20.0;    arTMR_MaxLim[7] := 5400.0;   arTMR_DiscrepTol[7] := 12.0;")
    a("    arTMR_MinLim[8] := -20.0;    arTMR_MaxLim[8] := 5400.0;   arTMR_DiscrepTol[8] := 12.0;")
    a("    arTMR_MinLim[9] := -20.0;    arTMR_MaxLim[9] := 5400.0;   arTMR_DiscrepTol[9] := 12.0;")
    a("    (* Triads 10..12: Hydraulic Cylinder Load Pressure Phase A, B, C [bar] *)")
    a("    arTMR_MinLim[10] := 5.0;     arTMR_MaxLim[10] := 250.0;   arTMR_DiscrepTol[10] := 6.0;")
    a("    arTMR_MinLim[11] := 5.0;     arTMR_MaxLim[11] := 250.0;   arTMR_DiscrepTol[11] := 6.0;")
    a("    arTMR_MinLim[12] := 5.0;     arTMR_MaxLim[12] := 250.0;   arTMR_DiscrepTol[12] := 6.0;")
    a("")
    a("    FOR iIdx := 1 TO 12 DO")
    a("        arTMR_PrevVoted[iIdx] := 0.0;")
    a("        arTMR_DiscrepTimer12_ms[iIdx] := 0.0;")
    a("        arTMR_DiscrepTimer23_ms[iIdx] := 0.0;")
    a("        arTMR_DiscrepTimer13_ms[iIdx] := 0.0;")
    a("        abTMR_DiscrepFault12[iIdx] := FALSE;")
    a("        abTMR_DiscrepFault23[iIdx] := FALSE;")
    a("        abTMR_DiscrepFault13[iIdx] := FALSE;")
    a("        aiTMR_HealthMode[iIdx] := 3;")
    a("    END_FOR;")
    a("    arTMR_PrevVoted[7] := 3200.0; arTMR_PrevVoted[8] := 3200.0; arTMR_PrevVoted[9] := 3200.0;")
    a("    arTMR_PrevVoted[10] := 145.0; arTMR_PrevVoted[11] := 145.0; arTMR_PrevVoted[12] := 145.0;")
    a("")
    a("    (* --- 140 MVA 32-Step On-Load Tap Changer (OLTC) Lookup Tables --- *)")
    a("    (* Tap 1 = 480.0 [V] L-L -> Tap 32 = 1280.0 [V] L-L (25.806 [V/step]) *)")
    for tap in range(1, 33):
        v_ll = 480.0 + (tap - 1) * (800.0 / 31.0)
        # Constant MVA ~140 MVA above tap 18, current-limited at 72.0 kA below tap 18
        i_max = min(72.0, 140000.0 / (1.7320508 * v_ll))
        x_mohm = 2.65 + (tap - 1) * 0.042
        z_sp = (v_ll / 1.7320508) / (i_max * 0.88)
        a(f"    arOLTC_VoltLL_V[{tap:2d}] := {v_ll:8.3f};  arOLTC_MaxCurr_kA[{tap:2d}] := {i_max:7.3f};  "
          f"arOLTC_Reactance_mOhm[{tap:2d}] := {x_mohm:6.3f};  arOLTC_ImpedanceSP_mOhm[{tap:2d}] := {z_sp:6.3f};")
    a("")
    a("    (* --- 8x8 Discrete State-Space Matrix A (Ts = 5 ms) --- *)")
    a("    (* States: 1:ZerrA [mOhm], 2:ZerrB [mOhm], 3:ZerrC [mOhm], 4:PosA [mm], 5:PosB [mm], 6:PosC [mm], 7:SlagH [mm], 8:PanelQ [MW] *)")
    A_init = [
        [0.9450, 0.0180, 0.0180, -0.0024, 0.0004, 0.0004, 0.0012, -0.0008],
        [0.0180, 0.9450, 0.0180, 0.0004, -0.0024, 0.0004, 0.0012, -0.0008],
        [0.0180, 0.0180, 0.9450, 0.0004, 0.0004, -0.0024, 0.0012, -0.0008],
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000],
        [-0.0150, -0.0150, -0.0150, 0.0000, 0.0000, 0.0000, 0.9920, -0.0120],
        [0.0320, 0.0320, 0.0320, 0.0002, 0.0002, 0.0002, -0.0045, 0.9780],
    ]
    for r in range(8):
        row_strs = [f"arSS_A[{r+1},{c+1}] := {A_init[r][c]:8.4f};" for c in range(8)]
        a("    " + " ".join(row_strs))
    a("")
    a("    (* --- 8x4 Discrete Input Matrix B (u = [ValveA_%, ValveB_%, ValveC_%, OLTC_Norm]) --- *)")
    B_init = [
        [0.0420, -0.0065, -0.0065, 0.1150],
        [-0.0065, 0.0420, -0.0065, 0.1150],
        [-0.0065, -0.0065, 0.0420, 0.1150],
        [1.1250, 0.0000, 0.0000, 0.0000],
        [0.0000, 1.1250, 0.0000, 0.0000],
        [0.0000, 0.0000, 1.1250, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.2400],
        [0.0040, 0.0040, 0.0040, 0.3100],
    ]
    for r in range(8):
        row_strs = [f"arSS_B[{r+1},{c+1}] := {B_init[r][c]:8.4f};" for c in range(4)]
        a("    " + " ".join(row_strs))
    a("")
    a("    (* --- 8x8 Output Matrix C & 8x4 Feedthrough Matrix D --- *)")
    for r in range(8):
        c_strs = []
        for c in range(8):
            val = 1.0000 if r == c else (0.0150 if r < 3 and c < 3 else 0.0000)
            c_strs.append(f"arSS_C[{r+1},{c+1}] := {val:7.4f};")
        a("    " + " ".join(c_strs))
    for r in range(8):
        d_strs = []
        for c in range(4):
            val = 0.0020 if (r == c and r < 3) else 0.0000
            d_strs.append(f"arSS_D[{r+1},{c+1}] := {val:7.4f};")
        a("    " + " ".join(d_strs))
    a("")
    a("    (* --- 8x8 Steady-State Kalman/Luenberger Observer Gain Matrix L_obs --- *)")
    for r in range(8):
        l_strs = []
        for c in range(8):
            if r == c:
                val = 0.3800 if r < 3 else (0.4500 if r < 6 else 0.2200)
            elif r < 3 and c < 3:
                val = -0.0250
            else:
                val = 0.0000
            l_strs.append(f"arSS_L_Obs[{r+1},{c+1}] := {val:7.4f};")
        a("    " + " ".join(l_strs))
    a("")
    a("    (* --- Initial State Estimate & MPC Weights --- *)")
    a("    arSS_X_Hat[1] := 0.0;     arSS_X_Hat[2] := 0.0;     arSS_X_Hat[3] := 0.0;")
    a("    arSS_X_Hat[4] := 3200.0;  arSS_X_Hat[5] := 3200.0;  arSS_X_Hat[6] := 3200.0;")
    a("    arSS_X_Hat[7] := 220.0;   arSS_X_Hat[8] := 18.5;")
    a("    arMPC_Q[1] := 120.0;  arMPC_Q[2] := 120.0;  arMPC_Q[3] := 120.0;")
    a("    arMPC_Q[4] := 0.005;  arMPC_Q[5] := 0.005;  arMPC_Q[6] := 0.005;")
    a("    arMPC_Q[7] := 0.150;  arMPC_Q[8] := 2.500;")
    a("    arMPC_R[1] := 0.035;  arMPC_R[2] := 0.035;  arMPC_R[3] := 0.035;  arMPC_R[4] := 4.500;")
    a("    arMPC_P[1] := 260.0;  arMPC_P[2] := 260.0;  arMPC_P[3] := 260.0;")
    a("    arMPC_P[4] := 0.012;  arMPC_P[5] := 0.012;  arMPC_P[6] := 0.012;")
    a("    arMPC_P[7] := 0.350;  arMPC_P[8] := 5.000;")
    a("    FOR iIdx := 0 TO 7 DO")
    a("        arMPC_U_Hor[iIdx, 1] := 0.0; arMPC_U_Hor[iIdx, 2] := 0.0;")
    a("        arMPC_U_Hor[iIdx, 3] := 0.0; arMPC_U_Hor[iIdx, 4] := 0.0;")
    a("    END_FOR;")
    a("")
    a("    (* --- Seed Rolling 50-Heat SPC Buffer & ISA-18.2 Alarm Priorities --- *)")
    a("    FOR iIdx := 1 TO 50 DO")
    a("        arSPC_Energy_kWh_t[iIdx] := 365.0;")
    a("        arSPC_ImpRMSE_mOhm[iIdx] := 0.24;")
    a("        arSPC_PowerOnPct[iIdx] := 78.5;")
    a("        arSPC_THD_Pct[iIdx] := 7.2;")
    a("    END_FOR;")
    a("    FOR iIdx := 1 TO 40 DO")
    a("        abAlm_Active[iIdx] := FALSE;    abAlm_Latched[iIdx] := FALSE;")
    a("        abAlm_Acked[iIdx] := TRUE;      abAlm_Shelved[iIdx] := FALSE;")
    a("        abAlm_Escalated[iIdx] := FALSE; arAlm_OnTimer_ms[iIdx] := 0.0;")
    a("        arAlm_OffTimer_ms[iIdx] := 0.0; arAlm_EscTimer_s[iIdx] := 0.0;")
    a("        IF iIdx <= 10 THEN")
    a("            aiAlm_Priority[iIdx] := 1;")
    a("        ELSIF iIdx <= 22 THEN")
    a("            aiAlm_Priority[iIdx] := 2;")
    a("        ELSIF iIdx <= 32 THEN")
    a("            aiAlm_Priority[iIdx] := 3;")
    a("        ELSE")
    a("            aiAlm_Priority[iIdx] := 4;")
    a("        END_IF;")
    a("    END_FOR;")
    a("END_IF;")
    a("")
    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                         *)")
    a("(* ==================================================================================================================== *)")
    a("(* Map all 36 physical redundant channels into 12 structured TMR triads *)")
    a("arTMR_Val1[1]  := rVoltA_Ch1_V;       arTMR_Val2[1]  := rVoltA_Ch2_V;       arTMR_Val3[1]  := rVoltA_Ch3_V;")
    a("arTMR_Val1[2]  := rVoltB_Ch1_V;       arTMR_Val2[2]  := rVoltB_Ch2_V;       arTMR_Val3[2]  := rVoltB_Ch3_V;")
    a("arTMR_Val1[3]  := rVoltC_Ch1_V;       arTMR_Val2[3]  := rVoltC_Ch2_V;       arTMR_Val3[3]  := rVoltC_Ch3_V;")
    a("arTMR_Val1[4]  := rCurrA_Ch1_kA;      arTMR_Val2[4]  := rCurrA_Ch2_kA;      arTMR_Val3[4]  := rCurrA_Ch3_kA;")
    a("arTMR_Val1[5]  := rCurrB_Ch1_kA;      arTMR_Val2[5]  := rCurrB_Ch2_kA;      arTMR_Val3[5]  := rCurrB_Ch3_kA;")
    a("arTMR_Val1[6]  := rCurrC_Ch1_kA;      arTMR_Val2[6]  := rCurrC_Ch2_kA;      arTMR_Val3[6]  := rCurrC_Ch3_kA;")
    a("arTMR_Val1[7]  := rMastPosA_Ch1_mm;   arTMR_Val2[7]  := rMastPosA_Ch2_mm;   arTMR_Val3[7]  := rMastPosA_Ch3_mm;")
    a("arTMR_Val1[8]  := rMastPosB_Ch1_mm;   arTMR_Val2[8]  := rMastPosB_Ch2_mm;   arTMR_Val3[8]  := rMastPosB_Ch3_mm;")
    a("arTMR_Val1[9]  := rMastPosC_Ch1_mm;   arTMR_Val2[9]  := rMastPosC_Ch2_mm;   arTMR_Val3[9]  := rMastPosC_Ch3_mm;")
    a("arTMR_Val1[10] := rHydPressA_Ch1_bar; arTMR_Val2[10] := rHydPressA_Ch2_bar; arTMR_Val3[10] := rHydPressA_Ch3_bar;")
    a("arTMR_Val1[11] := rHydPressB_Ch1_bar; arTMR_Val2[11] := rHydPressB_Ch2_bar; arTMR_Val3[11] := rHydPressB_Ch3_bar;")
    a("arTMR_Val1[12] := rHydPressC_Ch1_bar; arTMR_Val2[12] := rHydPressC_Ch2_bar; arTMR_Val3[12] := rHydPressC_Ch3_bar;")
    a("")

    triad_meta = [
        (1,  "Phase A Secondary Arc Voltage", "[V]",   0.25),
        (2,  "Phase B Secondary Arc Voltage", "[V]",   0.25),
        (3,  "Phase C Secondary Arc Voltage", "[V]",   0.25),
        (4,  "Phase A Secondary Electrode Current", "[kA]",  0.30),
        (5,  "Phase B Secondary Electrode Current", "[kA]",  0.30),
        (6,  "Phase C Secondary Electrode Current", "[kA]",  0.30),
        (7,  "Phase A Hydraulic Mast Position LVDT", "[mm]",  0.35),
        (8,  "Phase B Hydraulic Mast Position LVDT", "[mm]",  0.35),
        (9,  "Phase C Hydraulic Mast Position LVDT", "[mm]",  0.35),
        (10, "Phase A Hydraulic Load Pressure", "[bar]", 0.25),
        (11, "Phase B Hydraulic Load Pressure", "[bar]", 0.25),
        (12, "Phase C Hydraulic Load Pressure", "[bar]", 0.25),
    ]

    for idx, desc, unit, alpha_slew in triad_meta:
        a(f"(* --- TMR TRIAD {idx:02d}: {desc} {unit} 2oo3 Voting & Discrepancy Logic --- *)")
        a(f"abTMR_Ch1Valid[{idx}] := (arTMR_Val1[{idx}] >= arTMR_MinLim[{idx}]) AND (arTMR_Val1[{idx}] <= arTMR_MaxLim[{idx}]);")
        a(f"abTMR_Ch2Valid[{idx}] := (arTMR_Val2[{idx}] >= arTMR_MinLim[{idx}]) AND (arTMR_Val2[{idx}] <= arTMR_MaxLim[{idx}]);")
        a(f"abTMR_Ch3Valid[{idx}] := (arTMR_Val3[{idx}] >= arTMR_MinLim[{idx}]) AND (arTMR_Val3[{idx}] <= arTMR_MaxLim[{idx}]);")
        a("")
        a(f"(* Pairwise 1-2 Discrepancy Monitoring {unit} *)")
        a(f"IF abTMR_Ch1Valid[{idx}] AND abTMR_Ch2Valid[{idx}] THEN")
        a(f"    IF ABS(arTMR_Val1[{idx}] - arTMR_Val2[{idx}]) > arTMR_DiscrepTol[{idx}] THEN")
        a(f"        arTMR_DiscrepTimer12_ms[{idx}] := arTMR_DiscrepTimer12_ms[{idx}] + rScanTime_ms;")
        a(f"        IF arTMR_DiscrepTimer12_ms[{idx}] >= rTMR_DiscrepDelay_ms THEN")
        a(f"            arTMR_DiscrepTimer12_ms[{idx}] := rTMR_DiscrepDelay_ms;")
        a(f"            abTMR_DiscrepFault12[{idx}] := TRUE;")
        a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        arTMR_DiscrepTimer12_ms[{idx}] := MAX(0.0, arTMR_DiscrepTimer12_ms[{idx}] - rScanTime_ms);")
        a(f"        IF bResetFaultsEdge THEN")
        a(f"            abTMR_DiscrepFault12[{idx}] := FALSE;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    arTMR_DiscrepTimer12_ms[{idx}] := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"(* Pairwise 2-3 Discrepancy Monitoring {unit} *)")
        a(f"IF abTMR_Ch2Valid[{idx}] AND abTMR_Ch3Valid[{idx}] THEN")
        a(f"    IF ABS(arTMR_Val2[{idx}] - arTMR_Val3[{idx}]) > arTMR_DiscrepTol[{idx}] THEN")
        a(f"        arTMR_DiscrepTimer23_ms[{idx}] := arTMR_DiscrepTimer23_ms[{idx}] + rScanTime_ms;")
        a(f"        IF arTMR_DiscrepTimer23_ms[{idx}] >= rTMR_DiscrepDelay_ms THEN")
        a(f"            arTMR_DiscrepTimer23_ms[{idx}] := rTMR_DiscrepDelay_ms;")
        a(f"            abTMR_DiscrepFault23[{idx}] := TRUE;")
        a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        arTMR_DiscrepTimer23_ms[{idx}] := MAX(0.0, arTMR_DiscrepTimer23_ms[{idx}] - rScanTime_ms);")
        a(f"        IF bResetFaultsEdge THEN")
        a(f"            abTMR_DiscrepFault23[{idx}] := FALSE;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    arTMR_DiscrepTimer23_ms[{idx}] := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"(* Pairwise 1-3 Discrepancy Monitoring {unit} *)")
        a(f"IF abTMR_Ch1Valid[{idx}] AND abTMR_Ch3Valid[{idx}] THEN")
        a(f"    IF ABS(arTMR_Val1[{idx}] - arTMR_Val3[{idx}]) > arTMR_DiscrepTol[{idx}] THEN")
        a(f"        arTMR_DiscrepTimer13_ms[{idx}] := arTMR_DiscrepTimer13_ms[{idx}] + rScanTime_ms;")
        a(f"        IF arTMR_DiscrepTimer13_ms[{idx}] >= rTMR_DiscrepDelay_ms THEN")
        a(f"            arTMR_DiscrepTimer13_ms[{idx}] := rTMR_DiscrepDelay_ms;")
        a(f"            abTMR_DiscrepFault13[{idx}] := TRUE;")
        a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        arTMR_DiscrepTimer13_ms[{idx}] := MAX(0.0, arTMR_DiscrepTimer13_ms[{idx}] - rScanTime_ms);")
        a(f"        IF bResetFaultsEdge THEN")
        a(f"            abTMR_DiscrepFault13[{idx}] := FALSE;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    arTMR_DiscrepTimer13_ms[{idx}] := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad {idx:02d} *)")
        a(f"IF abTMR_Ch1Valid[{idx}] AND abTMR_Ch2Valid[{idx}] AND abTMR_Ch3Valid[{idx}] THEN")
        a(f"    IF abTMR_DiscrepFault12[{idx}] AND abTMR_DiscrepFault13[{idx}] AND NOT abTMR_DiscrepFault23[{idx}] THEN")
        a(f"        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)")
        a(f"        arTMR_Voted[{idx}] := 0.5 * (arTMR_Val2[{idx}] + arTMR_Val3[{idx}]);")
        a(f"        aiTMR_HealthMode[{idx}] := 2;")
        a(f"    ELSIF abTMR_DiscrepFault12[{idx}] AND abTMR_DiscrepFault23[{idx}] AND NOT abTMR_DiscrepFault13[{idx}] THEN")
        a(f"        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)")
        a(f"        arTMR_Voted[{idx}] := 0.5 * (arTMR_Val1[{idx}] + arTMR_Val3[{idx}]);")
        a(f"        aiTMR_HealthMode[{idx}] := 2;")
        a(f"    ELSIF abTMR_DiscrepFault13[{idx}] AND abTMR_DiscrepFault23[{idx}] AND NOT abTMR_DiscrepFault12[{idx}] THEN")
        a(f"        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)")
        a(f"        arTMR_Voted[{idx}] := 0.5 * (arTMR_Val1[{idx}] + arTMR_Val2[{idx}]);")
        a(f"        aiTMR_HealthMode[{idx}] := 2;")
        a(f"    ELSE")
        a(f"        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)")
        a(f"        IF (arTMR_Val1[{idx}] >= arTMR_Val2[{idx}]) AND (arTMR_Val1[{idx}] <= arTMR_Val3[{idx}]) OR")
        a(f"           (arTMR_Val1[{idx}] <= arTMR_Val2[{idx}]) AND (arTMR_Val1[{idx}] >= arTMR_Val3[{idx}]) THEN")
        a(f"            arTMR_Voted[{idx}] := arTMR_Val1[{idx}];")
        a(f"        ELSIF (arTMR_Val2[{idx}] >= arTMR_Val1[{idx}]) AND (arTMR_Val2[{idx}] <= arTMR_Val3[{idx}]) OR")
        a(f"              (arTMR_Val2[{idx}] <= arTMR_Val1[{idx}]) AND (arTMR_Val2[{idx}] >= arTMR_Val3[{idx}]) THEN")
        a(f"            arTMR_Voted[{idx}] := arTMR_Val2[{idx}];")
        a(f"        ELSE")
        a(f"            arTMR_Voted[{idx}] := arTMR_Val3[{idx}];")
        a(f"        END_IF;")
        a(f"        aiTMR_HealthMode[{idx}] := 3;")
        a(f"    END_IF;")
        a(f"ELSIF abTMR_Ch1Valid[{idx}] AND abTMR_Ch2Valid[{idx}] THEN")
        a(f"    arTMR_Voted[{idx}] := 0.5 * (arTMR_Val1[{idx}] + arTMR_Val2[{idx}]);")
        a(f"    aiTMR_HealthMode[{idx}] := 2;")
        a(f"ELSIF abTMR_Ch2Valid[{idx}] AND abTMR_Ch3Valid[{idx}] THEN")
        a(f"    arTMR_Voted[{idx}] := 0.5 * (arTMR_Val2[{idx}] + arTMR_Val3[{idx}]);")
        a(f"    aiTMR_HealthMode[{idx}] := 2;")
        a(f"ELSIF abTMR_Ch1Valid[{idx}] AND abTMR_Ch3Valid[{idx}] THEN")
        a(f"    arTMR_Voted[{idx}] := 0.5 * (arTMR_Val1[{idx}] + arTMR_Val3[{idx}]);")
        a(f"    aiTMR_HealthMode[{idx}] := 2;")
        a(f"ELSIF abTMR_Ch1Valid[{idx}] THEN")
        a(f"    arTMR_Voted[{idx}] := arTMR_Val1[{idx}];")
        a(f"    aiTMR_HealthMode[{idx}] := 1;")
        a(f"ELSIF abTMR_Ch2Valid[{idx}] THEN")
        a(f"    arTMR_Voted[{idx}] := arTMR_Val2[{idx}];")
        a(f"    aiTMR_HealthMode[{idx}] := 1;")
        a(f"ELSIF abTMR_Ch3Valid[{idx}] THEN")
        a(f"    arTMR_Voted[{idx}] := arTMR_Val3[{idx}];")
        a(f"    aiTMR_HealthMode[{idx}] := 1;")
        a(f"ELSE")
        a(f"    (* 0oo3 total triad loss: bumpless last-good hold *)")
        a(f"    arTMR_Voted[{idx}] := arTMR_PrevVoted[{idx}];")
        a(f"    aiTMR_HealthMode[{idx}] := 0;")
        a(f"END_IF;")
        a(f"(* Bumpless transition smoothing filter for Triad {idx:02d} *)")
        a(f"IF aiTMR_HealthMode[{idx}] < 3 THEN")
        a(f"    arTMR_Voted[{idx}] := arTMR_PrevVoted[{idx}] + {alpha_slew:.2f} * (arTMR_Voted[{idx}] - arTMR_PrevVoted[{idx}]);")
        a(f"END_IF;")
        a(f"arTMR_PrevVoted[{idx}] := arTMR_Voted[{idx}];")
        a("")

    a("(* Export Voted Process Signals *)")
    a("rVotedVoltA_V     := arTMR_Voted[1];")
    a("rVotedVoltB_V     := arTMR_Voted[2];")
    a("rVotedVoltC_V     := arTMR_Voted[3];")
    a("rVotedCurrA_kA    := arTMR_Voted[4];")
    a("rVotedCurrB_kA    := arTMR_Voted[5];")
    a("rVotedCurrC_kA    := arTMR_Voted[6];")
    a("rVotedMastPosA_mm := arTMR_Voted[7];")
    a("rVotedMastPosB_mm := arTMR_Voted[8];")
    a("rVotedMastPosC_mm := arTMR_Voted[9];")
    a("rVotedPressA_bar  := arTMR_Voted[10];")
    a("rVotedPressB_bar  := arTMR_Voted[11];")
    a("rVotedPressC_bar  := arTMR_Voted[12];")
    a("")
    return "\n".join(lines)
