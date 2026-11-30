"""Part 1: Deterministic First-Scan Matrix Initialization & Phase 1 (5-Triad 2oo3 TMR Voting)."""

from common_helpers import banner, section_comment


def build_init_and_phase1() -> str:
    lines = []

    lines.append(banner(
        "PHASE 0: DETERMINISTIC SCAN GUARD & CYBER-PHYSICAL MATRIX INITIALIZATION",
        "Initializes 8x8 Discrete State-Space Matrices (A, B, C, D), Luenberger Gain (L), "
        "MPC Weights (Q, R, S, P), Actuator Bounds, and 50-Batch SPC Buffers"
    ))

    lines.append("(* Clamp cycle time to physically deterministic PLC task boundaries [s] *)\n")
    lines.append("IF rCycleTime_s < 0.005 THEN\n")
    lines.append("    rDt := 0.005;\n")
    lines.append("ELSIF rCycleTime_s > 0.100 THEN\n")
    lines.append("    rDt := 0.100;\n")
    lines.append("ELSE\n")
    lines.append("    rDt := rCycleTime_s;\n")
    lines.append("END_IF;\n\n")

    lines.append("IF NOT bInitComplete THEN\n")
    lines.append("    (* Explicit 8x8 Discrete State Transition Matrix A (Ts = 20 ms normalized coupling) *)\n")
    lines.append("    (* States: 1:Tmelt [deg C], 2:FillRatio [%], 3:DiePress [bar], 4:SME [kWh/kg], *)\n")
    lines.append("    (*         5:Volatiles [ppm], 6:Visc [Pa*s], 7:WaterTemp [deg C], 8:SlurryLoad [%] *)\n")
    mat_a = [
        [0.9885, 0.0140, 0.0022, 0.4200, -0.0005, 0.0018, 0.0000, 0.0000],
        [-0.0012, 0.9640, -0.0085, 0.0150, 0.0000, -0.0006, 0.0000, 0.0000],
        [0.0045, 0.1850, 0.9420, 0.0820, -0.0008, 0.0245, 0.0000, 0.0012],
        [0.0002, 0.0038, 0.0004, 0.9550, 0.0000, 0.0003, 0.0000, 0.0000],
        [-0.0250, -0.0420, 0.0065, -0.1800, 0.9720, 0.0000, 0.0000, 0.0000],
        [-0.2450, 0.0180, 0.0125, -0.4500, -0.0020, 0.9380, 0.0000, 0.0000],
        [0.0035, 0.0000, 0.0000, 0.0040, 0.0000, 0.0000, 0.9910, 0.0220],
        [0.0000, 0.0120, 0.0048, 0.0000, 0.0000, 0.0011, -0.0045, 0.9510],
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    matA[{i+1}, {j+1}] := {mat_a[i][j]:.6f};  (* State coupling A[{i+1},{j+1}] [-] *)\n")

    lines.append("\n    (* Explicit 8x8 Discrete Input Matrix B (u1:RPM, u2:Feed, u3:Heat, u4:VacCond, u5:KnifeRPM, u6:WaterFlow, u7:HXValve, u8:HydPress) *)\n")
    mat_b = [
        [0.0062, -0.0018, 0.0145, -0.0004, 0.0000, 0.0000, 0.0000, 0.0000],
        [-0.0320, 0.0085, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0210, 0.0195, -0.0110, -0.0012, -0.0015, 0.0000, 0.0000, 0.0042],
        [0.0008, -0.0001, -0.0002, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [-0.0140, 0.0095, -0.0080, -0.0450, 0.0000, 0.0000, 0.0000, 0.0000],
        [-0.0850, 0.0110, -0.0920, 0.0015, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0012, 0.0004, 0.0000, 0.0008, -0.0185, -0.0240, 0.0000],
        [0.0000, 0.0065, 0.0000, 0.0000, -0.0042, -0.0310, 0.0000, 0.0120],
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    matB[{i+1}, {j+1}] := {mat_b[i][j]:.6f};  (* Actuator input gain B[{i+1},{j+1}] [eng] *)\n")

    lines.append("\n    (* Explicit 8x8 Output Observation Matrix C & Direct Feedthrough Matrix D *)\n")
    for i in range(8):
        for j in range(8):
            c_val = 1.0 if i == j else (0.015 if (i == 2 and j == 5) or (i == 5 and j == 0) else 0.0)
            d_val = 0.0005 if (i == 2 and j == 1) else 0.0
            lines.append(f"    matC[{i+1}, {j+1}] := {c_val:.6f};  matD[{i+1}, {j+1}] := {d_val:.6f};  (* Output sensor C/D[{i+1},{j+1}] [-] *)\n")

    lines.append("\n    (* Explicit 8x8 Luenberger Observer Gain Matrix L (Pole-Placed Fast Disturbance Rejection) *)\n")
    for i in range(8):
        for j in range(8):
            l_val = 0.2400 if i == j else (0.0180 if abs(i - j) == 1 else 0.0)
            lines.append(f"    matL[{i+1}, {j+1}] := {l_val:.6f};  (* Observer innovation gain L[{i+1},{j+1}] [-] *)\n")

    lines.append("\n    (* Initialize State Vector xHat, MPC Quadratic Weights Q, R, S, P & Actuator Limits *)\n")
    x_init = [235.0, 58.0, 145.0, 0.22, 180.0, 420.0, 56.0, 4.5]
    q_w = [18.0, 6.0, 25.0, 40.0, 2.5, 4.0, 14.0, 8.0]
    r_w = [0.08, 0.04, 0.12, 0.05, 0.03, 0.15, 0.10, 0.25]
    s_w = [1.50, 0.80, 1.20, 0.50, 0.40, 1.80, 0.90, 1.10]
    p_w = [36.0, 12.0, 50.0, 80.0, 5.0, 8.0, 28.0, 16.0]
    u_min = [60.0, 200.0, -180.0, 20.0, 800.0, 35.0, 0.0, 5.0]
    u_max = [1200.0, 6500.0, 240.0, 850.0, 4200.0, 120.0, 100.0, 35.0]
    du_max = [8.0, 35.0, 4.0, 12.0, 25.0, 2.5, 3.0, 0.5]
    for i in range(8):
        lines.append(f"    vecX_Hat[{i+1}] := {x_init[i]:.4f}; vecX_Next[{i+1}] := {x_init[i]:.4f}; vecX_Ref[{i+1}] := {x_init[i]:.4f};\n")
        lines.append(f"    vecQ_Weight[{i+1}] := {q_w[i]:.4f}; vecR_Weight[{i+1}] := {r_w[i]:.4f}; vecS_SlewWeight[{i+1}] := {s_w[i]:.4f}; vecP_TermWeight[{i+1}] := {p_w[i]:.4f};\n")
        lines.append(f"    vecU_Min[{i+1}] := {u_min[i]:.4f}; vecU_Max[{i+1}] := {u_max[i]:.4f}; vecDU_Max[{i+1}] := {du_max[i]:.4f}; vecU_Prev[{i+1}] := {u_min[i]:.4f};\n")

    lines.append("\n    (* Initialize 8x8 MPC Horizon Control & Adjoint Matrices *)\n")
    lines.append("    FOR iLoopA := 1 TO 8 DO\n")
    lines.append("        FOR iLoopB := 1 TO 8 DO\n")
    lines.append("            matU_Horizon[iLoopA, iLoopB] := vecU_Min[iLoopB];\n")
    lines.append("            matX_Horizon[iLoopA, iLoopB] := vecX_Hat[iLoopB];\n")
    lines.append("            matLam_Horizon[iLoopA, iLoopB] := 0.0;\n")
    lines.append("            matGradU[iLoopA, iLoopB] := 0.0;\n")
    lines.append("        END_FOR;\n")
    lines.append("    END_FOR;\n")

    lines.append("\n    (* Clear 50-Batch Rolling SPC Buffers *)\n")
    lines.append("    FOR iLoopA := 1 TO 50 DO\n")
    lines.append("        arrSPC_DiePress_bar[iLoopA] := 0.0;\n")
    lines.append("        arrSPC_SME_kWhkg[iLoopA] := 0.0;\n")
    lines.append("        arrSPC_Throughput_kgh[iLoopA] := 0.0;\n")
    lines.append("        arrSPC_Viscosity_Pas[iLoopA] := 0.0;\n")
    lines.append("    END_FOR;\n")
    lines.append("    bInitComplete := TRUE;\n")
    lines.append("END_IF;\n\n")

    # =========================================================================
    # PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING
    # =========================================================================
    lines.append(banner(
        "PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION",
        "Evaluates 5 Critical Process Sensor Triads (Die Pressure, Specific Torque, Melt Temp, "
        "Pelletizer Water Flow, Stage-2 Vacuum) with NAMUR NE43 Bounds & Graceful 2oo3->1oo2->1oo1"
    ))

    triads = [
        {
            "idx": 1,
            "name": "Die Plate Melt Pressure Triad [bar]",
            "chA": "rAI_DiePress_ChA_bar", "chB": "rAI_DiePress_ChB_bar", "chC": "rAI_DiePress_ChC_bar",
            "low_oor": -5.0, "high_oor": 520.0, "disc_tol": 12.0, "disc_time": 0.40,
            "fallback": 250.0, "max_slew": 15.0, "out_var": "rEst_DiePressure_bar"
        },
        {
            "idx": 2,
            "name": "Twin-Screw Specific Torque Density Triad [Nm/cm3]",
            "chA": "rAI_SpecTorque_ChA_Nmcm3", "chB": "rAI_SpecTorque_ChB_Nmcm3", "chC": "rAI_SpecTorque_ChC_Nmcm3",
            "low_oor": -0.5, "high_oor": 18.5, "disc_tol": 0.65, "disc_time": 0.30,
            "fallback": 12.0, "max_slew": 0.8, "out_var": "rEst_SpecTorque_Nmcm3"
        },
        {
            "idx": 3,
            "name": "Die Adapter Melt Temperature Triad [deg C]",
            "chA": "rAI_MeltTemp_ChA_degC", "chB": "rAI_MeltTemp_ChB_degC", "chC": "rAI_MeltTemp_ChC_degC",
            "low_oor": 10.0, "high_oor": 420.0, "disc_tol": 4.5, "disc_time": 0.80,
            "fallback": 245.0, "max_slew": 2.5, "out_var": "rEst_MeltTemp_degC"
        },
        {
            "idx": 4,
            "name": "Underwater Pelletizer Tempered Water Flow Triad [m3/h]",
            "chA": "rAI_PelletFlow_ChA_m3h", "chB": "rAI_PelletFlow_ChB_m3h", "chC": "rAI_PelletFlow_ChC_m3h",
            "low_oor": -1.0, "high_oor": 140.0, "disc_tol": 4.0, "disc_time": 0.50,
            "fallback": 85.0, "max_slew": 5.0, "out_var": ""
        },
        {
            "idx": 5,
            "name": "Stage-2 High-Vacuum Devolatilization Dome Pressure Triad [mbar]",
            "chA": "rAI_VacStage2_ChA_mbar", "chB": "rAI_VacStage2_ChB_mbar", "chC": "rAI_VacStage2_ChC_mbar",
            "low_oor": 0.0, "high_oor": 1050.0, "disc_tol": 18.0, "disc_time": 0.75,
            "fallback": 1013.0, "max_slew": 25.0, "out_var": ""
        },
    ]

    for tr in triads:
        idx = tr["idx"]
        lines.append(section_comment(f"TMR Triad {idx}: {tr['name']}"))
        lines.append(f"rTMR{idx}_PrevVoted := rTMR{idx}_Voted;\n")
        lines.append(f"(* Step {idx}.1: NAMUR NE43 Physical Range Diagnostics *)\n")
        lines.append(f"bTMR{idx}_ChA_Healthy := ({tr['chA']} >= {tr['low_oor']:.2f}) AND ({tr['chA']} <= {tr['high_oor']:.2f});\n")
        lines.append(f"bTMR{idx}_ChB_Healthy := ({tr['chB']} >= {tr['low_oor']:.2f}) AND ({tr['chB']} <= {tr['high_oor']:.2f});\n")
        lines.append(f"bTMR{idx}_ChC_Healthy := ({tr['chC']} >= {tr['low_oor']:.2f}) AND ({tr['chC']} <= {tr['high_oor']:.2f});\n\n")

        lines.append(f"(* Step {idx}.2: Pairwise Channel Discrepancy Timers (Tolerance = {tr['disc_tol']:.2f}, Persist = {tr['disc_time']:.2f} s) *)\n")
        lines.append(f"IF bTMR{idx}_ChA_Healthy AND bTMR{idx}_ChB_Healthy AND (ABS({tr['chA']} - {tr['chB']}) > {tr['disc_tol']:.2f}) THEN\n")
        lines.append(f"    rTMR{idx}_DiscAB_Timer_s := rTMR{idx}_DiscAB_Timer_s + rDt;\n")
        lines.append("ELSE\n")
        lines.append(f"    rTMR{idx}_DiscAB_Timer_s := 0.0;\n")
        lines.append("END_IF;\n")

        lines.append(f"IF bTMR{idx}_ChB_Healthy AND bTMR{idx}_ChC_Healthy AND (ABS({tr['chB']} - {tr['chC']}) > {tr['disc_tol']:.2f}) THEN\n")
        lines.append(f"    rTMR{idx}_DiscBC_Timer_s := rTMR{idx}_DiscBC_Timer_s + rDt;\n")
        lines.append("ELSE\n")
        lines.append(f"    rTMR{idx}_DiscBC_Timer_s := 0.0;\n")
        lines.append("END_IF;\n")

        lines.append(f"IF bTMR{idx}_ChA_Healthy AND bTMR{idx}_ChC_Healthy AND (ABS({tr['chA']} - {tr['chC']}) > {tr['disc_tol']:.2f}) THEN\n")
        lines.append(f"    rTMR{idx}_DiscAC_Timer_s := rTMR{idx}_DiscAC_Timer_s + rDt;\n")
        lines.append("ELSE\n")
        lines.append(f"    rTMR{idx}_DiscAC_Timer_s := 0.0;\n")
        lines.append("END_IF;\n\n")

        lines.append(f"(* Step {idx}.3: Isolate Persistent Deviating Outlier Channel via Cross-Comparison *)\n")
        lines.append(f"IF (rTMR{idx}_DiscAB_Timer_s >= {tr['disc_time']:.2f}) AND (rTMR{idx}_DiscAC_Timer_s >= {tr['disc_time']:.2f}) AND (rTMR{idx}_DiscBC_Timer_s < {tr['disc_time']:.2f}) THEN\n")
        lines.append(f"    bTMR{idx}_ChA_Healthy := FALSE;\n")
        lines.append("END_IF;\n")
        lines.append(f"IF (rTMR{idx}_DiscAB_Timer_s >= {tr['disc_time']:.2f}) AND (rTMR{idx}_DiscBC_Timer_s >= {tr['disc_time']:.2f}) AND (rTMR{idx}_DiscAC_Timer_s < {tr['disc_time']:.2f}) THEN\n")
        lines.append(f"    bTMR{idx}_ChB_Healthy := FALSE;\n")
        lines.append("END_IF;\n")
        lines.append(f"IF (rTMR{idx}_DiscBC_Timer_s >= {tr['disc_time']:.2f}) AND (rTMR{idx}_DiscAC_Timer_s >= {tr['disc_time']:.2f}) AND (rTMR{idx}_DiscAB_Timer_s < {tr['disc_time']:.2f}) THEN\n")
        lines.append(f"    bTMR{idx}_ChC_Healthy := FALSE;\n")
        lines.append("END_IF;\n\n")

        lines.append(f"(* Step {idx}.4: 2oo3 Median Selector -> 1oo2 Mean -> 1oo1 Survivor -> Safe Fallback *)\n")
        lines.append(f"IF bTMR{idx}_ChA_Healthy AND bTMR{idx}_ChB_Healthy AND bTMR{idx}_ChC_Healthy THEN\n")
        lines.append(f"    iTMR{idx}_Mode := 3;\n")
        lines.append(f"    IF (({tr['chA']} <= {tr['chB']}) AND ({tr['chB']} <= {tr['chC']})) OR (({tr['chC']} <= {tr['chB']}) AND ({tr['chB']} <= {tr['chA']})) THEN\n")
        lines.append(f"        rTempCalc1 := {tr['chB']};\n")
        lines.append(f"    ELSIF (({tr['chB']} <= {tr['chA']}) AND ({tr['chA']} <= {tr['chC']})) OR (({tr['chC']} <= {tr['chA']}) AND ({tr['chA']} <= {tr['chB']})) THEN\n")
        lines.append(f"        rTempCalc1 := {tr['chA']};\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTempCalc1 := {tr['chC']};\n")
        lines.append("    END_IF;\n")
        lines.append(f"ELSIF bTMR{idx}_ChA_Healthy AND bTMR{idx}_ChB_Healthy THEN\n")
        lines.append(f"    iTMR{idx}_Mode := 2;\n")
        lines.append(f"    rTempCalc1 := 0.5 * ({tr['chA']} + {tr['chB']});\n")
        lines.append(f"ELSIF bTMR{idx}_ChB_Healthy AND bTMR{idx}_ChC_Healthy THEN\n")
        lines.append(f"    iTMR{idx}_Mode := 2;\n")
        lines.append(f"    rTempCalc1 := 0.5 * ({tr['chB']} + {tr['chC']});\n")
        lines.append(f"ELSIF bTMR{idx}_ChA_Healthy AND bTMR{idx}_ChC_Healthy THEN\n")
        lines.append(f"    iTMR{idx}_Mode := 2;\n")
        lines.append(f"    rTempCalc1 := 0.5 * ({tr['chA']} + {tr['chC']});\n")
        lines.append(f"ELSIF bTMR{idx}_ChA_Healthy THEN\n")
        lines.append(f"    iTMR{idx}_Mode := 1;\n")
        lines.append(f"    rTempCalc1 := {tr['chA']};\n")
        lines.append(f"ELSIF bTMR{idx}_ChB_Healthy THEN\n")
        lines.append(f"    iTMR{idx}_Mode := 1;\n")
        lines.append(f"    rTempCalc1 := {tr['chB']};\n")
        lines.append(f"ELSIF bTMR{idx}_ChC_Healthy THEN\n")
        lines.append(f"    iTMR{idx}_Mode := 1;\n")
        lines.append(f"    rTempCalc1 := {tr['chC']};\n")
        lines.append("ELSE\n")
        lines.append(f"    iTMR{idx}_Mode := 0;\n")
        lines.append(f"    rTempCalc1 := {tr['fallback']:.2f};\n")
        lines.append("END_IF;\n\n")

        lines.append(f"(* Step {idx}.5: Bumpless Slew-Rate Transition Clamp during Sensor Degradation *)\n")
        lines.append(f"IF (iTMR{idx}_Mode < 3) AND (ABS(rTempCalc1 - rTMR{idx}_PrevVoted) > {tr['max_slew']:.2f}) THEN\n")
        lines.append(f"    IF rTempCalc1 > rTMR{idx}_PrevVoted THEN\n")
        lines.append(f"        rTMR{idx}_Voted := rTMR{idx}_PrevVoted + {tr['max_slew']:.2f};\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTMR{idx}_Voted := rTMR{idx}_PrevVoted - {tr['max_slew']:.2f};\n")
        lines.append("    END_IF;\n")
        lines.append("ELSE\n")
        lines.append(f"    rTMR{idx}_Voted := rTempCalc1;\n")
        lines.append("END_IF;\n")
        if tr["out_var"]:
            lines.append(f"{tr['out_var']} := rTMR{idx}_Voted;\n")
        lines.append("\n")

    return "".join(lines)
