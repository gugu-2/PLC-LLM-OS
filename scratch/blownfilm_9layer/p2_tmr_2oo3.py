#!/usr/bin/env python3
"""
Module 2: First-Scan Initialization + Phase 1 (2oo3 TMR Sensor Voting)
Explicitly initializes the 8x8 State-Space matrices (A, B, C, D, L), MPC weights (Q, R, S, P),
and implements complete 2oo3 -> 2oo2 -> 1oo1 bumpless TMR voting across 4 sensor triads.
"""

def generate_p2_tmr_2oo3() -> str:
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 0: DETERMINISTIC SCAN-PERIOD CLAMPING & FIRST-SCAN CYBER-PHYSICAL MATRIX INITIALIZATION        *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("IF ScanTime_s < 0.001 THEN")
    lines.append("    dt_s := 0.001;")
    lines.append("ELSIF ScanTime_s > 0.250 THEN")
    lines.append("    dt_s := 0.250;")
    lines.append("ELSE")
    lines.append("    dt_s := ScanTime_s;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF NOT InitDone THEN")
    lines.append("    (* Initialize 8x8 State Transition Matrix A (Ts = 20 ms discrete blown-film bubble & die dynamics) *)")
    lines.append("    (* States: 1=MassFlow[kg/h], 2=DiePress[bar], 3=IBCPress[Pa], 4=BubbleDia[mm], 5=FrostLine[mm], 6=Gauge[um], 7=EVOHTemp[deg C], 8=WebTension[N] *)")
    A_mat = [
        [0.9420, -0.0185,  0.0000,  0.0000,  0.0000,  0.0000,  0.0120,  0.0000],
        [0.0840,  0.9150,  0.0000,  0.0000,  0.0000,  0.0000, -0.0450,  0.0000],
        [0.0012,  0.0000,  0.8860, -0.0320, -0.0045,  0.0000,  0.0000,  0.0000],
        [0.0065,  0.0000,  0.0410,  0.9580, -0.0110,  0.0000, -0.0080, -0.0095],
        [0.0180,  0.0000, -0.0055,  0.0140,  0.9640,  0.0000,  0.0320,  0.0000],
        [0.0145,  0.0030, -0.0022, -0.0195,  0.0028,  0.9380,  0.0015, -0.0042],
        [0.0095,  0.0042,  0.0000,  0.0000,  0.0000,  0.0000,  0.9810,  0.0000],
        [0.0040,  0.0000,  0.0125,  0.0180, -0.0060,  0.0085, -0.0030,  0.8920],
    ]
    for r in range(8):
        for c in range(8):
            lines.append(f"    SS_A[{r+1},{c+1}] := {A_mat[r][c]:.6f};")
    lines.append("")
    lines.append("    (* Initialize 8x6 Input Coupling Matrix B *)")
    lines.append("    (* Inputs: u1=ScrewSpeedTrim[rpm], u2=IBCFlowDiff[m3/h], u3=AirRingBlower[%], u4=HaulOffSpeedTrim[m/min], u5=DieTempTrim[deg C], u6=NipForceTrim[N] *)")
    B_mat = [
        [ 0.6200,  0.0000,  0.0000,  0.0000,  0.0150,  0.0000],
        [ 0.1850,  0.0000,  0.0000,  0.0000, -0.0620,  0.0000],
        [ 0.0000,  0.4850, -0.0420,  0.0000,  0.0000,  0.0000],
        [ 0.0040,  0.1450, -0.0680, -0.0820, -0.0110, -0.0015],
        [ 0.0480, -0.0150, -0.3400,  0.1950,  0.0850,  0.0000],
        [ 0.0820, -0.0120,  0.0085, -0.1650, -0.0040, -0.0008],
        [ 0.0280,  0.0000, -0.0035,  0.0000,  0.1250,  0.0000],
        [ 0.0110,  0.0240,  0.0180,  0.4200, -0.0080,  0.0320],
    ]
    for r in range(8):
        for c in range(6):
            lines.append(f"    SS_B[{r+1},{c+1}] := {B_mat[r][c]:.6f};")
    lines.append("")
    lines.append("    (* Initialize 8x8 Output Matrix C and 8x6 Direct Feedthrough Matrix D *)")
    for r in range(8):
        for c in range(8):
            val = 1.0 if r == c else (0.015 if (r == 5 and c == 3) else 0.0)
            lines.append(f"    SS_C[{r+1},{c+1}] := {val:.6f};")
    for r in range(8):
        for c in range(6):
            val = 0.005 if (r == 1 and c == 0) else (0.002 if (r == 7 and c == 3) else 0.0)
            lines.append(f"    SS_D[{r+1},{c+1}] := {val:.6f};")
    lines.append("")
    lines.append("    (* Initialize 8x8 Luenberger Observer Gain Matrix L (Pole-Placed Fast Convergence) *)")
    L_mat = [
        [0.2800, 0.0420, 0.0000, 0.0000, 0.0000, 0.0180, 0.0040, 0.0000],
        [0.0350, 0.3400, 0.0000, 0.0000, 0.0000, 0.0000,-0.0120, 0.0000],
        [0.0000, 0.0000, 0.3800,-0.0250, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0020, 0.0000, 0.0280, 0.3100,-0.0080,-0.0150, 0.0000,-0.0040],
        [0.0080, 0.0000, 0.0000, 0.0120, 0.2900, 0.0000, 0.0150, 0.0000],
        [0.0150, 0.0040, 0.0000,-0.0180, 0.0050, 0.3600, 0.0000, 0.0000],
        [0.0050, 0.0080, 0.0000, 0.0000, 0.0000, 0.0000, 0.2400, 0.0000],
        [0.0000, 0.0000, 0.0060, 0.0090, 0.0000, 0.0040, 0.0000, 0.3300],
    ]
    for r in range(8):
        for c in range(8):
            lines.append(f"    SS_L[{r+1},{c+1}] := {L_mat[r][c]:.6f};")
    lines.append("")
    lines.append("    (* Initialize MPC Quadratic Cost Weights Q, R, S, Terminal P & Constraints *)")
    Q_vals = [1.80, 0.65, 2.40, 6.50, 1.20, 18.50, 8.20, 1.40]
    P_vals = [3.60, 1.30, 4.80, 14.00, 2.50, 38.00, 16.50, 2.80]
    R_vals = [0.85, 0.55, 0.40, 1.15, 1.60, 0.35]
    S_vals = [3.20, 2.10, 1.80, 4.50, 5.20, 1.10]
    u_min = [-8.0, -45.0, -20.0, -5.0, -6.0, -400.0]
    u_max = [ 8.0,  45.0,  20.0,  5.0,  6.0,  400.0]
    du_max = [0.35, 2.50, 1.20, 0.25, 0.20, 25.0]
    for idx in range(8):
        lines.append(f"    MPC_Q[{idx+1}] := {Q_vals[idx]:.4f};")
        lines.append(f"    MPC_P[{idx+1}] := {P_vals[idx]:.4f};")
        lines.append(f"    MPC_x_ref[{idx+1}] := 0.0;")
        lines.append(f"    SS_x[{idx+1}] := 0.0;")
    for idx in range(6):
        lines.append(f"    MPC_R[{idx+1}] := {R_vals[idx]:.4f};")
        lines.append(f"    MPC_S[{idx+1}] := {S_vals[idx]:.4f};")
        lines.append(f"    MPC_u_min[{idx+1}] := {u_min[idx]:.4f};")
        lines.append(f"    MPC_u_max[{idx+1}] := {u_max[idx]:.4f};")
        lines.append(f"    MPC_du_max[{idx+1}] := {du_max[idx]:.4f};")
        lines.append(f"    MPC_u_prev[{idx+1}] := 0.0;")
        lines.append(f"    SS_u[{idx+1}] := 0.0;")
    lines.append("")
    lines.append("    FOR i := 1 TO 9 DO")
    lines.append("        Ext_ScrewGain_kg_rev[i] := 1.45;")
    lines.append("        Spiral_LayerTempEst_C[i] := 215.0;")
    lines.append("        Ext_RatioInteg_rpm[i] := 0.0;")
    lines.append("        Ext_RampSpeed_rpm[i] := 0.0;")
    lines.append("    END_FOR;")
    lines.append("")
    lines.append("    FOR i := 1 TO 128 DO")
    lines.append("        Prof_Integ_pct[i] := 50.0;")
    lines.append("        AirRing_SegHeater_Cmd[i] := 50.0;")
    lines.append("        Prof_AlignedThick_um[i] := Target_TotalGauge_um;")
    lines.append("        Prof_SmoothedThick_um[i] := Target_TotalGauge_um;")
    lines.append("    END_FOR;")
    lines.append("")
    lines.append("    FOR i := 1 TO 48 DO")
    lines.append("        Alm_Active[i] := FALSE;")
    lines.append("        Alm_Latched[i] := FALSE;")
    lines.append("        Alm_Acked[i] := TRUE;")
    lines.append("        Alm_Shelved[i] := FALSE;")
    lines.append("        Alm_OnTmr_s[i] := 0.0;")
    lines.append("        Alm_OffTmr_s[i] := 0.0;")
    lines.append("        Alm_ShelveTmr_s[i] := 0.0;")
    lines.append("        Alm_UnackTmr_s[i] := 0.0;")
    lines.append("        Alm_Escalated[i] := FALSE;")
    lines.append("        IF i <= 16 THEN")
    lines.append("            Alm_Priority[i] := 4; (* Critical ISA-18.2 Priority *)")
    lines.append("        ELSIF i <= 32 THEN")
    lines.append("            Alm_Priority[i] := 3; (* High ISA-18.2 Priority *)")
    lines.append("        ELSIF i <= 42 THEN")
    lines.append("            Alm_Priority[i] := 2; (* Medium ISA-18.2 Priority *)")
    lines.append("        ELSE")
    lines.append("            Alm_Priority[i] := 1; (* Low / Diagnostic ISA-18.2 Priority *)")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("")
    lines.append("    FOR i := 1 TO 50 DO")
    lines.append("        SPC_RollMeanBuf_um[i] := Target_TotalGauge_um;")
    lines.append("        SPC_RollStdBuf_um[i] := 1.2;")
    lines.append("    END_FOR;")
    lines.append("    InitDone := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # ==================== PHASE 1: 2oo3 TMR VOTING ====================
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* =================================================================================================== *)")

    triads = [
        {
            "name": "DiePress",
            "desc": "Triad 1: 9-Layer Main Die Manifold Melt Pressure [bar]",
            "chA": "TMR_DiePress_ChA_bar", "chB": "TMR_DiePress_ChB_bar", "chC": "TMR_DiePress_ChC_bar",
            "fA": "TMR_DiePress_ChA_Fault", "fB": "TMR_DiePress_ChB_Fault", "fC": "TMR_DiePress_ChC_Fault",
            "out": "Voted_DiePress_bar",
            "min_rng": "-5.0", "max_rng": "700.0", "tol": "12.0", "disc_time": "0.50", "unit": "[bar]"
        },
        {
            "name": "IBCPress",
            "desc": "Triad 2: Internal Bubble Cooling (IBC) Overpressure [Pa]",
            "chA": "TMR_IBCPress_ChA_Pa", "chB": "TMR_IBCPress_ChB_Pa", "chC": "TMR_IBCPress_ChC_Pa",
            "fA": "TMR_IBCPress_ChA_Fault", "fB": "TMR_IBCPress_ChB_Fault", "fC": "TMR_IBCPress_ChC_Fault",
            "out": "Voted_IBCPress_Pa",
            "min_rng": "-200.0", "max_rng": "2500.0", "tol": "25.0", "disc_time": "0.60", "unit": "[Pa]"
        },
        {
            "name": "LineSpeed",
            "desc": "Triad 3: Primary Haul-Off Nip Roll Line Velocity [m/min]",
            "chA": "TMR_LineSpeed_ChA_mpm", "chB": "TMR_LineSpeed_ChB_mpm", "chC": "TMR_LineSpeed_ChC_mpm",
            "fA": "TMR_LineSpeed_ChA_Fault", "fB": "TMR_LineSpeed_ChB_Fault", "fC": "TMR_LineSpeed_ChC_Fault",
            "out": "Voted_LineSpeed_mpm",
            "min_rng": "-1.0", "max_rng": "220.0", "tol": "0.80", "disc_time": "0.35", "unit": "[m/min]"
        },
        {
            "name": "BubbleDia",
            "desc": "Triad 4: Ultrasonic Frost-Line Bubble Diameter [mm]",
            "chA": "TMR_BubbleDia_ChA_mm", "chB": "TMR_BubbleDia_ChB_mm", "chC": "TMR_BubbleDia_ChC_mm",
            "fA": "TMR_BubbleDia_ChA_Fault", "fB": "TMR_BubbleDia_ChB_Fault", "fC": "TMR_BubbleDia_ChC_Fault",
            "out": "Voted_BubbleDia_mm",
            "min_rng": "150.0", "max_rng": "3200.0", "tol": "15.0", "disc_time": "0.75", "unit": "[mm]"
        },
    ]

    for idx, t in enumerate(triads, start=1):
        nm = t["name"]
        lines.append(f"(* --- 1.{idx} {t['desc']} --- *)")
        lines.append(f"(* Step 1: Hardware Fault & Physical Out-of-Range Validation {t['unit']} *)")
        lines.append(f"TMR_{nm}_ChValid[1] := (NOT {t['fA']}) AND ({t['chA']} >= {t['min_rng']}) AND ({t['chA']} <= {t['max_rng']});")
        lines.append(f"TMR_{nm}_ChValid[2] := (NOT {t['fB']}) AND ({t['chB']} >= {t['min_rng']}) AND ({t['chB']} <= {t['max_rng']});")
        lines.append(f"TMR_{nm}_ChValid[3] := (NOT {t['fC']}) AND ({t['chC']} >= {t['min_rng']}) AND ({t['chC']} <= {t['max_rng']});")
        lines.append("")
        lines.append(f"(* Step 2: Pair-Wise Discrepancy Detection with Deterministic Debounce Timers *)")
        lines.append(f"IF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[2] THEN")
        lines.append(f"    IF ABS({t['chA']} - {t['chB']}) > {t['tol']} THEN")
        lines.append(f"        TMR_{nm}_DiscTmr_AB := TMR_{nm}_DiscTmr_AB + dt_s;")
        lines.append(f"    ELSE")
        lines.append(f"        TMR_{nm}_DiscTmr_AB := MAX(0.0, TMR_{nm}_DiscTmr_AB - (2.0 * dt_s));")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    TMR_{nm}_DiscTmr_AB := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF TMR_{nm}_ChValid[2] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    IF ABS({t['chB']} - {t['chC']}) > {t['tol']} THEN")
        lines.append(f"        TMR_{nm}_DiscTmr_BC := TMR_{nm}_DiscTmr_BC + dt_s;")
        lines.append(f"    ELSE")
        lines.append(f"        TMR_{nm}_DiscTmr_BC := MAX(0.0, TMR_{nm}_DiscTmr_BC - (2.0 * dt_s));")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    TMR_{nm}_DiscTmr_BC := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    IF ABS({t['chA']} - {t['chC']}) > {t['tol']} THEN")
        lines.append(f"        TMR_{nm}_DiscTmr_AC := TMR_{nm}_DiscTmr_AC + dt_s;")
        lines.append(f"    ELSE")
        lines.append(f"        TMR_{nm}_DiscTmr_AC := MAX(0.0, TMR_{nm}_DiscTmr_AC - (2.0 * dt_s));")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    TMR_{nm}_DiscTmr_AC := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 3: Isolate Single-Outlier Channel via Pair-Wise Discrepancy Intersection *)")
        lines.append(f"IF (TMR_{nm}_DiscTmr_AB >= {t['disc_time']}) AND (TMR_{nm}_DiscTmr_AC >= {t['disc_time']}) AND (TMR_{nm}_DiscTmr_BC < {t['disc_time']}) THEN")
        lines.append(f"    TMR_{nm}_ChDiscrep[1] := TRUE;")
        lines.append(f"    TMR_{nm}_ChValid[1] := FALSE;")
        lines.append(f"ELSIF (TMR_{nm}_DiscTmr_AB >= {t['disc_time']}) AND (TMR_{nm}_DiscTmr_BC >= {t['disc_time']}) AND (TMR_{nm}_DiscTmr_AC < {t['disc_time']}) THEN")
        lines.append(f"    TMR_{nm}_ChDiscrep[2] := TRUE;")
        lines.append(f"    TMR_{nm}_ChValid[2] := FALSE;")
        lines.append(f"ELSIF (TMR_{nm}_DiscTmr_AC >= {t['disc_time']}) AND (TMR_{nm}_DiscTmr_BC >= {t['disc_time']}) AND (TMR_{nm}_DiscTmr_AB < {t['disc_time']}) THEN")
        lines.append(f"    TMR_{nm}_ChDiscrep[3] := TRUE;")
        lines.append(f"    TMR_{nm}_ChValid[3] := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    IF (TMR_{nm}_DiscTmr_AB < 0.05) AND (TMR_{nm}_DiscTmr_BC < 0.05) AND (TMR_{nm}_DiscTmr_AC < 0.05) THEN")
        lines.append(f"        TMR_{nm}_ChDiscrep[1] := FALSE;")
        lines.append(f"        TMR_{nm}_ChDiscrep[2] := FALSE;")
        lines.append(f"        TMR_{nm}_ChDiscrep[3] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 4: Bumpless 2oo3 -> 2oo2 -> 1oo1 Voting & Median Selection *)")
        lines.append(f"IF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[2] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    (* Full 2oo3 Healthy: Select Exact Median Value *)")
        lines.append(f"    TMR_{nm}_Mode := 3;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := FALSE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    IF ({t['chA']} >= {t['chB']} AND {t['chA']} <= {t['chC']}) OR ({t['chA']} >= {t['chC']} AND {t['chA']} <= {t['chB']}) THEN")
        lines.append(f"        {t['out']} := {t['chA']};")
        lines.append(f"    ELSIF ({t['chB']} >= {t['chA']} AND {t['chB']} <= {t['chC']}) OR ({t['chB']} >= {t['chC']} AND {t['chB']} <= {t['chA']}) THEN")
        lines.append(f"        {t['out']} := {t['chB']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['out']} := {t['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"    TMR_{nm}_BumplessBias := 0.0;")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[2] THEN")
        lines.append(f"    (* Degraded 2oo2: Channels A & B Active with Bumpless Bias Decay *)")
        lines.append(f"    IF TMR_{nm}_Mode = 3 THEN")
        lines.append(f"        TMR_{nm}_BumplessBias := TMR_{nm}_LastGood - (0.5 * ({t['chA']} + {t['chB']}));")
        lines.append(f"    END_IF;")
        lines.append(f"    TMR_{nm}_Mode := 2;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    TMR_{nm}_BumplessBias := TMR_{nm}_BumplessBias * EXP(-dt_s / 5.0);")
        lines.append(f"    {t['out']} := (0.5 * ({t['chA']} + {t['chB']})) + TMR_{nm}_BumplessBias;")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[2] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    (* Degraded 2oo2: Channels B & C Active with Bumpless Bias Decay *)")
        lines.append(f"    IF TMR_{nm}_Mode = 3 THEN")
        lines.append(f"        TMR_{nm}_BumplessBias := TMR_{nm}_LastGood - (0.5 * ({t['chB']} + {t['chC']}));")
        lines.append(f"    END_IF;")
        lines.append(f"    TMR_{nm}_Mode := 2;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    TMR_{nm}_BumplessBias := TMR_{nm}_BumplessBias * EXP(-dt_s / 5.0);")
        lines.append(f"    {t['out']} := (0.5 * ({t['chB']} + {t['chC']})) + TMR_{nm}_BumplessBias;")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    (* Degraded 2oo2: Channels A & C Active with Bumpless Bias Decay *)")
        lines.append(f"    IF TMR_{nm}_Mode = 3 THEN")
        lines.append(f"        TMR_{nm}_BumplessBias := TMR_{nm}_LastGood - (0.5 * ({t['chA']} + {t['chC']}));")
        lines.append(f"    END_IF;")
        lines.append(f"    TMR_{nm}_Mode := 2;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    TMR_{nm}_BumplessBias := TMR_{nm}_BumplessBias * EXP(-dt_s / 5.0);")
        lines.append(f"    {t['out']} := (0.5 * ({t['chA']} + {t['chC']})) + TMR_{nm}_BumplessBias;")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[1] THEN")
        lines.append(f"    (* Critical 1oo1 Fallback: Channel A Only *)")
        lines.append(f"    IF TMR_{nm}_Mode >= 2 THEN")
        lines.append(f"        TMR_{nm}_BumplessBias := TMR_{nm}_LastGood - {t['chA']};")
        lines.append(f"    END_IF;")
        lines.append(f"    TMR_{nm}_Mode := 1;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    TMR_{nm}_BumplessBias := TMR_{nm}_BumplessBias * EXP(-dt_s / 8.0);")
        lines.append(f"    {t['out']} := {t['chA']} + TMR_{nm}_BumplessBias;")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[2] THEN")
        lines.append(f"    (* Critical 1oo1 Fallback: Channel B Only *)")
        lines.append(f"    IF TMR_{nm}_Mode >= 2 THEN")
        lines.append(f"        TMR_{nm}_BumplessBias := TMR_{nm}_LastGood - {t['chB']};")
        lines.append(f"    END_IF;")
        lines.append(f"    TMR_{nm}_Mode := 1;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    TMR_{nm}_BumplessBias := TMR_{nm}_BumplessBias * EXP(-dt_s / 8.0);")
        lines.append(f"    {t['out']} := {t['chB']} + TMR_{nm}_BumplessBias;")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    (* Critical 1oo1 Fallback: Channel C Only *)")
        lines.append(f"    IF TMR_{nm}_Mode >= 2 THEN")
        lines.append(f"        TMR_{nm}_BumplessBias := TMR_{nm}_LastGood - {t['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"    TMR_{nm}_Mode := 1;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    TMR_{nm}_BumplessBias := TMR_{nm}_BumplessBias * EXP(-dt_s / 8.0);")
        lines.append(f"    {t['out']} := {t['chC']} + TMR_{nm}_BumplessBias;")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSE")
        lines.append(f"    (* Total Triad Loss: Hold Last Known Good Value & Raise Critical Fault *)")
        lines.append(f"    TMR_{nm}_Mode := 0;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := TRUE;")
        lines.append(f"    {t['out']} := TMR_{nm}_LastGood;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_p2_tmr_2oo3()
    print(f"p2_tmr_2oo3 length: {len(text):,} chars")
