"""gen_p1_tmr.py: Phase 0 (Initialization) & Phase 1 (6-Triad 2oo3 TMR Voting)
for FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer.
"""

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
    lines.append("    (* States: 1:Tmelt [deg C], 2:FillRatio [%], 3:SuctionP [bar], 4:DiePress [bar], *)\n")
    lines.append("    (*         5:SME [kWh/kg], 6:Volatiles [ppm], 7:Visc [Pa*s], 8:WaterTemp [deg C] *)\n")
    mat_a = [
        [0.9885,  0.0140,  0.0000,  0.0022,  0.4200, -0.0005,  0.0018,  0.0000],
        [-0.0012, 0.9640,  0.0045, -0.0085,  0.0150,  0.0000, -0.0006,  0.0000],
        [0.0018,  0.1450,  0.9250, -0.0120,  0.0380, -0.0004,  0.0185,  0.0000],
        [0.0045,  0.0850,  0.1150,  0.9420,  0.0820, -0.0008,  0.0245,  0.0012],
        [0.0002,  0.0038,  0.0000,  0.0004,  0.9550,  0.0000,  0.0003,  0.0000],
        [-0.0250, -0.0420,  0.0000,  0.0065, -0.1800,  0.9720,  0.0000,  0.0000],
        [-0.2450,  0.0180,  0.0000,  0.0125, -0.4500, -0.0020,  0.9380,  0.0000],
        [0.0035,  0.0000,  0.0000,  0.0000,  0.0040,  0.0000,  0.0000,  0.9910],
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    matA[{i+1}, {j+1}] := {mat_a[i][j]:.6f};  (* State coupling A[{i+1},{j+1}] [-] *)\n")

    lines.append("\n    (* Explicit 8x8 Discrete Input Matrix B *)\n")
    lines.append("    (* Inputs: u1:ScrewRPM, u2:FeedFlow, u3:HeatTrim, u4:VacCond, u5:KnifeRPM, u6:WaterFlow, u7:HXValve, u8:GearPumpRPM *)\n")
    mat_b = [
        [ 0.0062, -0.0018,  0.0145, -0.0004,  0.0000,  0.0000,  0.0000,  0.0008],
        [-0.0320,  0.0085,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.0045],
        [ 0.0185,  0.0210, -0.0045, -0.0005,  0.0000,  0.0000,  0.0000, -0.0350],
        [ 0.0085,  0.0195, -0.0110, -0.0012, -0.0015,  0.0000,  0.0000,  0.0420],
        [ 0.0008, -0.0001, -0.0002,  0.0000,  0.0000,  0.0000,  0.0000,  0.0001],
        [-0.0140,  0.0095, -0.0080, -0.0450,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0850,  0.0110, -0.0920,  0.0015,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0012,  0.0004,  0.0000,  0.0008, -0.0185, -0.0240,  0.0000],
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    matB[{i+1}, {j+1}] := {mat_b[i][j]:.6f};  (* Actuator input gain B[{i+1},{j+1}] [eng] *)\n")

    lines.append("\n    (* Explicit 8x8 Output Observation Matrix C & Direct Feedthrough Matrix D *)\n")
    for i in range(8):
        for j in range(8):
            c_val = 1.0 if i == j else (0.015 if (i == 3 and j == 6) or (i == 6 and j == 0) else 0.0)
            lines.append(f"    matC[{i+1}, {j+1}] := {c_val:.6f};\n")
    for i in range(8):
        for j in range(8):
            d_val = 0.0025 if (i == 2 and j == 0) or (i == 3 and j == 7) else 0.0
            lines.append(f"    matD[{i+1}, {j+1}] := {d_val:.6f};\n")

    lines.append("\n    (* Explicit 8x8 Luenberger Observer Innovation Gain Matrix L *)\n")
    mat_l = [
        [0.1850, 0.0000, 0.0000, 0.0025, 0.0450, 0.0000, 0.0012, 0.0000],
        [0.0000, 0.1650, 0.0040, 0.0015, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0080, 0.2200, 0.0120, 0.0040, 0.0000, 0.0000, 0.0000],
        [0.0012, 0.0000, 0.0150, 0.2450, 0.0080, 0.0000, 0.0045, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0005, 0.1450, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.1950, 0.0000, 0.0000],
        [0.0150, 0.0000, 0.0000, 0.0020, 0.0000, 0.0000, 0.2100, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.1750],
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    matL_Obs[{i+1}, {j+1}] := {mat_l[i][j]:.6f};  (* Observer gain L[{i+1},{j+1}] [-] *)\n")

    lines.append("\n    (* MPC Diagonal Quadratic Cost Weights: Q (States), R (Actuators), S (Slew), P (Terminal) *)\n")
    q_weights = [1.25, 0.45, 0.85, 2.50, 3.80, 0.15, 0.95, 0.65]
    r_weights = [0.08, 0.05, 0.02, 0.01, 0.04, 0.03, 0.02, 0.06]
    s_weights = [0.45, 0.35, 0.15, 0.05, 0.25, 0.18, 0.12, 0.40]
    p_weights = [3.50, 1.20, 2.20, 6.80, 9.50, 0.45, 2.80, 1.85]
    for i in range(8):
        lines.append(f"    vecQ_Weight[{i+1}] := {q_weights[i]:.4f};\n")
        lines.append(f"    vecR_Weight[{i+1}] := {r_weights[i]:.4f};\n")
        lines.append(f"    vecS_SlewWeight[{i+1}] := {s_weights[i]:.4f};\n")
        lines.append(f"    vecP_TermWeight[{i+1}] := {p_weights[i]:.4f};\n")

    lines.append("\n    (* MPC Actuator Saturation Constraints & Maximum Allowable Slew Limits *)\n")
    u_mins = [120.0, 500.0, -80.0, 10.0, 800.0, 30.0, 0.0, 5.0]
    u_maxs = [1200.0, 6500.0, 80.0, 100.0, 4200.0, 140.0, 100.0, 85.0]
    du_maxs = [15.0, 65.0, 4.0, 5.0, 85.0, 4.0, 6.0, 3.5]
    for i in range(8):
        lines.append(f"    vecU_Min[{i+1}] := {u_mins[i]:.2f};  (* Actuator {i+1} minimum saturation limit *)\n")
        lines.append(f"    vecU_Max[{i+1}] := {u_maxs[i]:.2f};  (* Actuator {i+1} maximum saturation limit *)\n")
        lines.append(f"    vecDU_Max[{i+1}] := {du_maxs[i]:.2f};  (* Actuator {i+1} max rate of change per scan *)\n")
        lines.append(f"    vecU_Prev[{i+1}] := {u_mins[i]:.2f};\n")

    lines.append("\n    (* Initialize State Vector Estimates x_hat to nominal recipe conditions *)\n")
    x_inits = [240.0, 65.0, 35.0, 215.0, 0.235, 120.0, 450.0, 58.0]
    for i in range(8):
        lines.append(f"    vecX_Hat[{i+1}] := {x_inits[i]:.4f};\n")
        lines.append(f"    vecX_Ref[{i+1}] := {x_inits[i]:.4f};\n")

    lines.append("\n    (* Initialize 50-Batch Rolling Quality SPC Circular Buffers *)\n")
    lines.append("    FOR iLoopA := 1 TO 50 DO\n")
    lines.append("        bufSPC_DiePress[iLoopA]   := 220.0;\n")
    lines.append("        bufSPC_SME[iLoopA]        := 0.245;\n")
    lines.append("        bufSPC_Throughput[iLoopA] := 4500.0;\n")
    lines.append("        bufSPC_Viscosity[iLoopA]  := 480.0;\n")
    lines.append("    END_FOR;\n")
    lines.append("    iSPC_Index := 1;\n")
    lines.append("    iSPC_SampleCount := 0;\n")
    lines.append("    bInitComplete := TRUE;\n")
    lines.append("END_IF;\n\n")

    # =========================================================================
    # PHASE 1: 6-TRIAD 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS
    # =========================================================================
    lines.append(banner(
        "PHASE 1: 6-TRIAD 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION",
        "Triad 1: Melt Pump Suction Pressure [bar], Triad 2: Die Plate Melt Pressure [bar],\n"
        "   Triad 3: Main Drive Specific Torque [Nm/cm3], Triad 4: Zone 11 Melt Temperature [deg C],\n"
        "   Triad 5: Pelletizer Water Flow [m3/h], Triad 6: Stage-2 High-Vacuum Dome Pressure [mbar]\n"
        "   Implements NAMUR NE43 Range Checks, Pairwise Discrepancy Debouncing & Bumpless Degradation"
    ))

    triad_specs = [
        (1, "Melt Pump Suction Pressure [bar]",
         "rAI_SuctionPress_ChA_bar", "rAI_SuctionPress_ChB_bar", "rAI_SuctionPress_ChC_bar",
         0.5, 120.0, 6.0, 0.40, 35.0),
        (2, "Die Plate Melt Pressure [bar]",
         "rAI_DiePress_ChA_bar", "rAI_DiePress_ChB_bar", "rAI_DiePress_ChC_bar",
         0.0, 450.0, 15.0, 0.30, 220.0),
        (3, "Main Drive Specific Torque [Nm/cm3]",
         "rAI_SpecTorque_ChA_Nmcm3", "rAI_SpecTorque_ChB_Nmcm3", "rAI_SpecTorque_ChC_Nmcm3",
         0.0, 22.0, 1.2, 0.25, 11.5),
        (4, "Barrel Zone 11 Melt Temperature [deg C]",
         "rAI_MeltTemp_ChA_degC", "rAI_MeltTemp_ChB_degC", "rAI_MeltTemp_ChC_degC",
         40.0, 380.0, 8.0, 0.80, 240.0),
        (5, "Pelletizer Tempered Water Flow [m3/h]",
         "rAI_PelletFlow_ChA_m3h", "rAI_PelletFlow_ChB_m3h", "rAI_PelletFlow_ChC_m3h",
         5.0, 180.0, 6.0, 0.50, 95.0),
        (6, "Stage-2 High-Vacuum Dome Pressure [mbar]",
         "rAI_VacStage2_ChA_mbar", "rAI_VacStage2_ChB_mbar", "rAI_VacStage2_ChC_mbar",
         0.05, 1050.0, 8.0, 1.20, 20.0),
    ]

    for t_idx, t_desc, ch_a, ch_b, ch_c, r_min, r_max, disc_lim, disc_sec, default_val in triad_specs:
        lines.append(section_comment(f"1.{t_idx} 2oo3 TMR Triad {t_idx}: {t_desc}"))
        lines.append(f"(* NAMUR NE43 Sensor Range Checks ({r_min:.2f} .. {r_max:.2f}) *)\n")
        lines.append(f"bTMR{t_idx}_ChA_Healthy := ({ch_a} >= {r_min:.2f}) AND ({ch_a} <= {r_max:.2f});\n")
        lines.append(f"bTMR{t_idx}_ChB_Healthy := ({ch_b} >= {r_min:.2f}) AND ({ch_b} <= {r_max:.2f});\n")
        lines.append(f"bTMR{t_idx}_ChC_Healthy := ({ch_c} >= {r_min:.2f}) AND ({ch_c} <= {r_max:.2f});\n\n")

        lines.append(f"(* Pairwise Channel Discrepancy Debounce Timers (Limit: {disc_lim:.2f}, Time: {disc_sec:.2f} s) *)\n")
        lines.append(f"IF bTMR{t_idx}_ChA_Healthy AND bTMR{t_idx}_ChB_Healthy THEN\n")
        lines.append(f"    IF ABS({ch_a} - {ch_b}) > {disc_lim:.2f} THEN\n")
        lines.append(f"        rTMR{t_idx}_DiscTimer_AB_s := rTMR{t_idx}_DiscTimer_AB_s + rDt;\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTMR{t_idx}_DiscTimer_AB_s := 0.0;\n")
        lines.append("    END_IF;\n")
        lines.append("ELSE\n")
        lines.append(f"    rTMR{t_idx}_DiscTimer_AB_s := 0.0;\n")
        lines.append("END_IF;\n\n")

        lines.append(f"IF bTMR{t_idx}_ChB_Healthy AND bTMR{t_idx}_ChC_Healthy THEN\n")
        lines.append(f"    IF ABS({ch_b} - {ch_c}) > {disc_lim:.2f} THEN\n")
        lines.append(f"        rTMR{t_idx}_DiscTimer_BC_s := rTMR{t_idx}_DiscTimer_BC_s + rDt;\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTMR{t_idx}_DiscTimer_BC_s := 0.0;\n")
        lines.append("    END_IF;\n")
        lines.append("ELSE\n")
        lines.append(f"    rTMR{t_idx}_DiscTimer_BC_s := 0.0;\n")
        lines.append("END_IF;\n\n")

        lines.append(f"IF bTMR{t_idx}_ChC_Healthy AND bTMR{t_idx}_ChA_Healthy THEN\n")
        lines.append(f"    IF ABS({ch_c} - {ch_a}) > {disc_lim:.2f} THEN\n")
        lines.append(f"        rTMR{t_idx}_DiscTimer_CA_s := rTMR{t_idx}_DiscTimer_CA_s + rDt;\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTMR{t_idx}_DiscTimer_CA_s := 0.0;\n")
        lines.append("    END_IF;\n")
        lines.append("ELSE\n")
        lines.append(f"    rTMR{t_idx}_DiscTimer_CA_s := 0.0;\n")
        lines.append("END_IF;\n\n")

        lines.append(f"(* Channel Latching on Persistent Discrepancy Fault *)\n")
        lines.append(f"IF (rTMR{t_idx}_DiscTimer_AB_s >= {disc_sec:.2f}) AND (rTMR{t_idx}_DiscTimer_CA_s >= {disc_sec:.2f}) THEN\n")
        lines.append(f"    bTMR{t_idx}_ChA_Healthy := FALSE; (* ChA disagreed with both ChB and ChC *)\n")
        lines.append(f"ELSIF (rTMR{t_idx}_DiscTimer_AB_s >= {disc_sec:.2f}) AND (rTMR{t_idx}_DiscTimer_BC_s >= {disc_sec:.2f}) THEN\n")
        lines.append(f"    bTMR{t_idx}_ChB_Healthy := FALSE; (* ChB disagreed with both ChA and ChC *)\n")
        lines.append(f"ELSIF (rTMR{t_idx}_DiscTimer_BC_s >= {disc_sec:.2f}) AND (rTMR{t_idx}_DiscTimer_CA_s >= {disc_sec:.2f}) THEN\n")
        lines.append(f"    bTMR{t_idx}_ChC_Healthy := FALSE; (* ChC disagreed with both ChA and ChB *)\n")
        lines.append("END_IF;\n\n")

        lines.append(f"(* Bumpless Degradation Mode Decision (2oo3 -> 1oo2 -> 1oo1 -> Fallback) *)\n")
        lines.append(f"IF bTMR{t_idx}_ChA_Healthy AND bTMR{t_idx}_ChB_Healthy AND bTMR{t_idx}_ChC_Healthy THEN\n")
        lines.append(f"    iTMR{t_idx}_Mode := 3;\n")
        lines.append(f"    (* Median Voting: sum - min - max *)\n")
        lines.append(f"    rTMR{t_idx}_Voted := ({ch_a} + {ch_b} + {ch_c}) - MIN({ch_a}, MIN({ch_b}, {ch_c})) - MAX({ch_a}, MAX({ch_b}, {ch_c}));\n")
        lines.append(f"ELSIF bTMR{t_idx}_ChA_Healthy AND bTMR{t_idx}_ChB_Healthy THEN\n")
        lines.append(f"    iTMR{t_idx}_Mode := 2;\n")
        lines.append(f"    rTMR{t_idx}_Voted := ({ch_a} + {ch_b}) * 0.5;\n")
        lines.append(f"ELSIF bTMR{t_idx}_ChB_Healthy AND bTMR{t_idx}_ChC_Healthy THEN\n")
        lines.append(f"    iTMR{t_idx}_Mode := 2;\n")
        lines.append(f"    rTMR{t_idx}_Voted := ({ch_b} + {ch_c}) * 0.5;\n")
        lines.append(f"ELSIF bTMR{t_idx}_ChA_Healthy AND bTMR{t_idx}_ChC_Healthy THEN\n")
        lines.append(f"    iTMR{t_idx}_Mode := 2;\n")
        lines.append(f"    rTMR{t_idx}_Voted := ({ch_a} + {ch_c}) * 0.5;\n")
        lines.append(f"ELSIF bTMR{t_idx}_ChA_Healthy THEN\n")
        lines.append(f"    iTMR{t_idx}_Mode := 1;\n")
        lines.append(f"    rTMR{t_idx}_Voted := {ch_a};\n")
        lines.append(f"ELSIF bTMR{t_idx}_ChB_Healthy THEN\n")
        lines.append(f"    iTMR{t_idx}_Mode := 1;\n")
        lines.append(f"    rTMR{t_idx}_Voted := {ch_b};\n")
        lines.append(f"ELSIF bTMR{t_idx}_ChC_Healthy THEN\n")
        lines.append(f"    iTMR{t_idx}_Mode := 1;\n")
        lines.append(f"    rTMR{t_idx}_Voted := {ch_c};\n")
        lines.append("ELSE\n")
        lines.append(f"    iTMR{t_idx}_Mode := 0;\n")
        lines.append(f"    rTMR{t_idx}_Voted := {default_val:.2f};  (* Safe fallback default *)\n")
        lines.append("END_IF;\n\n")

    return "".join(lines)
