# part2_init_and_tmr.py
"""
Generates Cold-Start Matrix/Alarm/SPC Initialization and Phase 1:
6-Triad 2oo3 Triple Modular Redundancy (TMR) Voting + 4-Corner Servo/Pressure Plausibility.
"""

def build_part2() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* PHASE 0: DETERMINISTIC FIRST-SCAN MATRIX, MPC, ISA-18.2 ALARM & SPC BUFFER INITIALIZATION          *)")
    a("(* ================================================================================================== *)")
    a("udiScanCounter := udiScanCounter + 1;")
    a("rTotalRunTime_s := rTotalRunTime_s + rTs_s;")
    a("")
    a("IF bFirstScan THEN")
    a("    (* --- 0.1 Initialize 8x8 Discrete State Transition Matrix A (Ts = 0.002 s) --- *)")
    a("    (* x1: z_mean [mm], x2: v_z [mm/s], x3: theta_x [mrad], x4: omega_x [mrad/s], *)")
    a("    (* x5: theta_y [mrad], x6: omega_y [mrad/s], x7: P_main [bar], x8: T_billet [deg C] *)")

    mat_A = [
        [1.000000, 0.002000, 0.000000, 0.000000, 0.000000, 0.000000, -0.000018, 0.000000],
        [0.000000, 0.964500, 0.000000, 0.000000, 0.000000, 0.000000, -0.013500, 0.000420],
        [0.000000, 0.000000, 1.000000, 0.002000, 0.000012, 0.000000,  0.000004, 0.000000],
        [0.000000, 0.000250, -0.48500, 0.942000, 0.003200, 0.000150,  0.001850, 0.000000],
        [0.000000, 0.000000, 0.000010, 0.000000, 1.000000, 0.002000, -0.000003, 0.000000],
        [0.000000, 0.000180, 0.002800, 0.000120, -0.51200, 0.938000, -0.001420, 0.000000],
        [0.000000, 0.085000, 0.000000, 0.000800, 0.000000, -0.00060,  0.988500, 0.000150],
        [0.000000, -0.00012, 0.000000, 0.000000, 0.000000, 0.000000,  0.000045, 0.999450],
    ]
    for r in range(8):
        row_str = " ".join([f"A_{r+1}_{c+1} := {mat_A[r][c]:.6f};" for c in range(8)])
        a(f"    {row_str}")
    a("")
    a("    (* --- 0.2 Initialize 8x8 Discrete Input Coupling Matrix B --- *)")
    mat_B = [
        [ 0.000120,  0.000015,  0.000015,  0.000015,  0.000015,  0.000080,  0.000000,  0.000000],
        [-0.385000, -0.042000, -0.042000, -0.042000, -0.042000, -0.215000,  0.095000,  0.000000],
        [ 0.000000, -0.000045,  0.000045, -0.000045,  0.000045,  0.000000,  0.000000,  0.000000],
        [ 0.000000, -0.082500,  0.082500, -0.082500,  0.082500,  0.000000,  0.000000,  0.000000],
        [ 0.000000, -0.000052, -0.000052,  0.000052,  0.000052,  0.000000,  0.000000,  0.000000],
        [ 0.000000, -0.096000, -0.096000,  0.096000,  0.096000,  0.000000,  0.000000,  0.000000],
        [ 0.465000,  0.032000,  0.032000,  0.032000,  0.032000,  0.620000, -0.785000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.014500],
    ]
    for r in range(8):
        row_str = " ".join([f"B_{r+1}_{c+1} := {mat_B[r][c]:.6f};" for c in range(8)])
        a(f"    {row_str}")
    a("")
    a("    (* --- 0.3 Initialize 8x8 Output Observation Matrix C & Direct Feedthrough D --- *)")
    for r in range(8):
        row_c = " ".join([f"C_{r+1}_{c+1} := {1.0 if r == c else 0.0:.6f};" for c in range(8)])
        a(f"    {row_c}")
    # Coupled tilt/pressure cross-observation terms in C
    a("    C_3_1 := 0.000100; C_5_1 := -0.000100; C_7_2 := 0.015000; C_8_7 := 0.002500;")
    for r in range(8):
        row_d = " ".join([f"D_{r+1}_{c+1} := {0.0012 if (r == 6 and c == 0) else 0.0:.6f};" for c in range(8)])
        a(f"    {row_d}")
    a("")
    a("    (* --- 0.4 Initialize 8x8 Luenberger/Kalman Observer Innovation Gain Matrix L --- *)")
    mat_L = [
        [0.4200, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, -0.0002, 0.0000],
        [0.8500, 0.3800, 0.0000, 0.0000, 0.0000, 0.0000, -0.0045, 0.0000],
        [0.0000, 0.0000, 0.4600, 0.0180, 0.0005, 0.0000,  0.0000, 0.0000],
        [0.0000, 0.0000, 0.9200, 0.3600, 0.0020, 0.0005,  0.0000, 0.0000],
        [0.0000, 0.0000, 0.0005, 0.0000, 0.4600, 0.0180,  0.0000, 0.0000],
        [0.0000, 0.0000, 0.0020, 0.0005, 0.9200, 0.3600,  0.0000, 0.0000],
        [0.0000, 0.0120, 0.0000, 0.0000, 0.0000, 0.0000,  0.4850, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,  0.0005, 0.3100],
    ]
    for r in range(8):
        row_l = " ".join([f"L_{r+1}_{c+1} := {mat_L[r][c]:.6f};" for c in range(8)])
        a(f"    {row_l}")
    a("")
    a("    (* --- 0.5 Initialize MPC Quadratic Cost Weights Q, R, P, S & Actuator Limits --- *)")
    q_vals = [180.0, 25.0, 2500.0, 120.0, 2500.0, 120.0, 14.0, 2.5]
    r_vals = [0.45, 0.25, 0.25, 0.25, 0.25, 0.40, 0.35, 0.80]
    p_vals = [360.0, 50.0, 5000.0, 240.0, 5000.0, 240.0, 28.0, 5.0]
    s_vals = [1.20, 0.80, 0.80, 0.80, 0.80, 1.10, 0.90, 0.50]
    umin_vals = [-100.0, -100.0, -100.0, -100.0, -100.0, 0.0, 0.0, -100.0]
    umax_vals = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0]
    dumax_vals = [12.0, 25.0, 25.0, 25.0, 25.0, 14.0, 16.0, 4.0]
    for i in range(8):
        a(f"    Q_w_{i+1} := {q_vals[i]:.4f}; R_w_{i+1} := {r_vals[i]:.4f}; P_w_{i+1} := {p_vals[i]:.4f}; S_w_{i+1} := {s_vals[i]:.4f};")
        a(f"    u_min_{i+1} := {umin_vals[i]:.2f}; u_max_{i+1} := {umax_vals[i]:.2f}; du_max_{i+1} := {dumax_vals[i]:.2f};")
    a("")
    a("    (* --- 0.6 Initialize State Observer Vectors to Physical Safe Idle --- *)")
    a("    x_hat_1 := rPos_CornerFL_mm; x_hat_2 := 0.0; x_hat_3 := 0.0; x_hat_4 := 0.0;")
    a("    x_hat_5 := 0.0; x_hat_6 := 0.0; x_hat_7 := rTMR_MainPress_ChA_bar; x_hat_8 := rTMR_BilletPyro_ChA_degC;")
    a("")
    a("    (* --- 0.7 Initialize 24-Tag ANSI/ISA-18.2 Multi-Tier Alarm Limits --- *)")
    # (HH, H, L, LL, DB, Deb)
    alarm_cfg = [
        (415.0, 398.0, 2.0, -5.0, 4.0, 0.030),     # 1: Main Ram Pressure [bar]
        (410.0, 395.0, 280.0, 240.0, 5.0, 0.100),   # 2: Accumulator Pressure [bar]
        (0.220, 0.175, -0.01, -0.05, 0.010, 0.016), # 3: Max Corner Slide Tilt [mm]
        (18500.0, 15000.0, -15000.0, -18500.0, 400.0, 0.020), # 4: X Eccentric Moment [kN*m]
        (16000.0, 13000.0, -13000.0, -16000.0, 400.0, 0.020), # 5: Y Eccentric Moment [kN*m]
        (52500.0, 49500.0, -500.0, -1500.0, 350.0, 0.020),    # 6: Total Forging Force [kN]
        (1240.0, 1210.0, 1060.0, 990.0, 8.0, 0.150),          # 7: Billet Contact Pyrometer [deg C]
        (320.0, 285.0, 195.0, 160.0, 5.0, 0.500),             # 8: Upper Die Mean Temp [deg C]
        (320.0, 285.0, 195.0, 160.0, 5.0, 0.500),             # 9: Lower Die Mean Temp [deg C]
        (65.0, 55.0, 28.0, 18.0, 1.5, 1.000),                 # 10: Hydraulic Oil Tank Temp [deg C]
        (95.0, 88.0, 55.0, 40.0, 2.0, 0.500),                 # 11: Pre-Fill Surge Tank Level [%]
        (295.0, 280.0, 250.0, 230.0, 3.0, 1.000),             # 12: Accumulator N2 Precharge [bar]
        (19.0, 17.0, 10.0, 8.0, 0.5, 2.000),                  # 13: ISO 4406 Oil Cleanliness Code [-]
        (12.0, 7.5, -7.5, -12.0, 0.8, 0.040),                 # 14: FL Cartridge Servo Tracking Err [%]
        (12.0, 7.5, -7.5, -12.0, 0.8, 0.040),                 # 15: FR Cartridge Servo Tracking Err [%]
        (12.0, 7.5, -7.5, -12.0, 0.8, 0.040),                 # 16: RL Cartridge Servo Tracking Err [%]
        (12.0, 7.5, -7.5, -12.0, 0.8, 0.040),                 # 17: RR Cartridge Servo Tracking Err [%]
        (415.0, 395.0, 5.0, -5.0, 4.0, 0.030),                # 18: FL Leveling Bore Press [bar]
        (415.0, 395.0, 5.0, -5.0, 4.0, 0.030),                # 19: FR Leveling Bore Press [bar]
        (415.0, 395.0, 5.0, -5.0, 4.0, 0.030),                # 20: RL Leveling Bore Press [bar]
        (415.0, 395.0, 5.0, -5.0, 4.0, 0.030),                # 21: RR Leveling Bore Press [bar]
        (440.0, 395.0, -10.0, -25.0, 8.0, 0.200),             # 22: Pump Bank 1 Stator Current [A]
        (12.5, 10.5, 6.0, 4.0, 0.4, 0.250),                   # 23: Die Lube Emulsion Press [bar]
        (9.5, 8.0, 4.5, 3.0, 0.3, 0.250),                     # 24: Air Purge Blow-Off Press [bar]
    ]
    for idx, (hh, h, l, ll, db, deb) in enumerate(alarm_cfg, start=1):
        a(f"    rAlm_HH_{idx} := {hh:.3f}; rAlm_H_{idx} := {h:.3f}; rAlm_L_{idx} := {l:.3f}; rAlm_LL_{idx} := {ll:.3f}; rAlm_DB_{idx} := {db:.3f}; rAlm_Deb_{idx} := {deb:.3f};")
    a("")
    a("    (* --- 0.8 Initialize Rolling 50-Part SPC Buffers --- *)")
    a("    FOR iLoop := 0 TO 49 DO")
    a("        aSPC_BDC_mm[iLoop] := rRecipe_BDC_Height_mm;")
    a("        aSPC_Force_kN[iLoop] := rRecipe_TargetForce_kN;")
    a("        aSPC_Tilt_mm[iLoop] := 0.050;")
    a("        aSPC_BilletTemp_degC[iLoop] := 1140.0;")
    a("        aSPC_Energy_kJ[iLoop] := 4250.0;")
    a("    END_FOR;")
    a("    bFirstScan := FALSE;")
    a("END_IF;\n")

    # =========================================================================
    # PHASE 1: 6-TRIAD 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING
    # =========================================================================
    a("(* ================================================================================================== *)")
    a("(* PHASE 1: 6-TRIAD 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING WITH BUMPLESS DEGRADATION            *)")
    a("(* ================================================================================================== *)")

    tmr_specs = [
        ("MainPos", "mm", "rTMR_MainPos_ChA_mm", "rTMR_MainPos_ChB_mm", "rTMR_MainPos_ChC_mm", -10.0, 2500.0, "x_hat_1", 10.0),
        ("MainPress", "bar", "rTMR_MainPress_ChA_bar", "rTMR_MainPress_ChB_bar", "rTMR_MainPress_ChC_bar", -5.0, 450.0, "x_hat_7", 15.0),
        ("AccumPress", "bar", "rTMR_AccumPress_ChA_bar", "rTMR_AccumPress_ChB_bar", "rTMR_AccumPress_ChC_bar", 0.0, 450.0, "rTMR_AccumPress_Prev_bar", 10.0),
        ("RollTilt", "mrad", "rTMR_RollTilt_ChA_mrad", "rTMR_RollTilt_ChB_mrad", "rTMR_RollTilt_ChC_mrad", -25.0, 25.0, "x_hat_3", 0.15),
        ("PitchTilt", "mrad", "rTMR_PitchTilt_ChA_mrad", "rTMR_PitchTilt_ChB_mrad", "rTMR_PitchTilt_ChC_mrad", -25.0, 25.0, "x_hat_5", 0.15),
        ("BilletPyro", "degC", "rTMR_BilletPyro_ChA_degC", "rTMR_BilletPyro_ChB_degC", "rTMR_BilletPyro_ChC_degC", 200.0, 1450.0, "x_hat_8", 12.0),
    ]

    for idx, (name, unit, chA, chB, chC, rmin, rmax, obs_fb, slew_bump) in enumerate(tmr_specs, start=1):
        a(f"(* --- 1.{idx} TMR Triad {idx}: {name} [{unit}] --- *)")
        a(f"rTMR_{name}_Prev_{unit} := rTMR_{name}_Voted_{unit};")
        a(f"(* Out-of-range hardware wire-break / short-circuit checks *)")
        a(f"IF ({chA} < {rmin:.2f}) OR ({chA} > {rmax:.2f}) THEN bTMR_{name}_FaultA := TRUE; END_IF;")
        a(f"IF ({chB} < {rmin:.2f}) OR ({chB} > {rmax:.2f}) THEN bTMR_{name}_FaultB := TRUE; END_IF;")
        a(f"IF ({chC} < {rmin:.2f}) OR ({chC} > {rmax:.2f}) THEN bTMR_{name}_FaultC := TRUE; END_IF;")
        a("")
        a(f"(* Pairwise discrepancy calculations & 50 ms persistence timers *)")
        a(f"IF ABS({chA} - {chB}) > rTMR_{name}_DiscLim THEN")
        a(f"    rTMR_{name}_TmrAB_s := rTMR_{name}_TmrAB_s + rTs_s;")
        a(f"ELSE")
        a(f"    rTMR_{name}_TmrAB_s := MAX(0.0, rTMR_{name}_TmrAB_s - rTs_s * 0.5);")
        a(f"END_IF;")
        a(f"IF ABS({chB} - {chC}) > rTMR_{name}_DiscLim THEN")
        a(f"    rTMR_{name}_TmrBC_s := rTMR_{name}_TmrBC_s + rTs_s;")
        a(f"ELSE")
        a(f"    rTMR_{name}_TmrBC_s := MAX(0.0, rTMR_{name}_TmrBC_s - rTs_s * 0.5);")
        a(f"END_IF;")
        a(f"IF ABS({chC} - {chA}) > rTMR_{name}_DiscLim THEN")
        a(f"    rTMR_{name}_TmrCA_s := rTMR_{name}_TmrCA_s + rTs_s;")
        a(f"ELSE")
        a(f"    rTMR_{name}_TmrCA_s := MAX(0.0, rTMR_{name}_TmrCA_s - rTs_s * 0.5);")
        a(f"END_IF;")
        a("")
        a(f"(* Isolate single divergent channel after 50 ms discrepancy persistence *)")
        a(f"IF (rTMR_{name}_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_{name}_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_{name}_TmrBC_s < rTMR_Debounce_s) THEN")
        a(f"    bTMR_{name}_FaultA := TRUE;")
        a(f"END_IF;")
        a(f"IF (rTMR_{name}_TmrAB_s >= rTMR_Debounce_s) AND (rTMR_{name}_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_{name}_TmrCA_s < rTMR_Debounce_s) THEN")
        a(f"    bTMR_{name}_FaultB := TRUE;")
        a(f"END_IF;")
        a(f"IF (rTMR_{name}_TmrBC_s >= rTMR_Debounce_s) AND (rTMR_{name}_TmrCA_s >= rTMR_Debounce_s) AND (rTMR_{name}_TmrAB_s < rTMR_Debounce_s) THEN")
        a(f"    bTMR_{name}_FaultC := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"(* Reset healthy TMR flags on explicit operator acknowledgment if sensors within tolerance *)")
        a(f"IF bCmd_AlarmAckAll THEN")
        a(f"    IF ({chA} >= {rmin:.2f}) AND ({chA} <= {rmax:.2f}) AND (ABS({chA} - {chB}) <= rTMR_{name}_DiscLim) THEN bTMR_{name}_FaultA := FALSE; END_IF;")
        a(f"    IF ({chB} >= {rmin:.2f}) AND ({chB} <= {rmax:.2f}) AND (ABS({chB} - {chC}) <= rTMR_{name}_DiscLim) THEN bTMR_{name}_FaultB := FALSE; END_IF;")
        a(f"    IF ({chC} >= {rmin:.2f}) AND ({chC} <= {rmax:.2f}) AND (ABS({chC} - {chA}) <= rTMR_{name}_DiscLim) THEN bTMR_{name}_FaultC := FALSE; END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Count healthy channels and execute bumpless voting degradation: 2oo3 -> 1oo2 -> 1oo1 -> Observer *)")
        a(f"nTMR_{name}_Healthy := 0;")
        a(f"IF NOT bTMR_{name}_FaultA THEN nTMR_{name}_Healthy := nTMR_{name}_Healthy + 1; END_IF;")
        a(f"IF NOT bTMR_{name}_FaultB THEN nTMR_{name}_Healthy := nTMR_{name}_Healthy + 1; END_IF;")
        a(f"IF NOT bTMR_{name}_FaultC THEN nTMR_{name}_Healthy := nTMR_{name}_Healthy + 1; END_IF;")
        a("")
        a(f"IF nTMR_{name}_Healthy = 3 THEN")
        a(f"    nTMR_{name}_Mode := 3; (* 2oo3 Median Selector *)")
        a(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} <= {chB}) AND ({chA} >= {chC})) THEN")
        a(f"        rTMR_{name}_Voted_{unit} := {chA};")
        a(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} <= {chA}) AND ({chB} >= {chC})) THEN")
        a(f"        rTMR_{name}_Voted_{unit} := {chB};")
        a(f"    ELSE")
        a(f"        rTMR_{name}_Voted_{unit} := {chC};")
        a(f"    END_IF;")
        a(f"ELSIF nTMR_{name}_Healthy = 2 THEN")
        a(f"    nTMR_{name}_Mode := 2; (* 1oo2 Arithmetic Mean of Remaining Pair *)")
        a(f"    IF bTMR_{name}_FaultA THEN")
        a(f"        rTMR_{name}_Voted_{unit} := 0.5 * ({chB} + {chC});")
        a(f"    ELSIF bTMR_{name}_FaultB THEN")
        a(f"        rTMR_{name}_Voted_{unit} := 0.5 * ({chA} + {chC});")
        a(f"    ELSE")
        a(f"        rTMR_{name}_Voted_{unit} := 0.5 * ({chA} + {chB});")
        a(f"    END_IF;")
        a(f"ELSIF nTMR_{name}_Healthy = 1 THEN")
        a(f"    nTMR_{name}_Mode := 1; (* 1oo1 Simplex Channel with Bumpless Transition Clamp *)")
        a(f"    IF NOT bTMR_{name}_FaultA THEN")
        a(f"        rTMR_{name}_Voted_{unit} := {chA};")
        a(f"    ELSIF NOT bTMR_{name}_FaultB THEN")
        a(f"        rTMR_{name}_Voted_{unit} := {chB};")
        a(f"    ELSE")
        a(f"        rTMR_{name}_Voted_{unit} := {chC};")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    nTMR_{name}_Mode := 0; (* 0oo3 Complete Sensor Loss -> State-Space Observer Fallback *)")
        a(f"    rTMR_{name}_Voted_{unit} := {obs_fb};")
        a(f"END_IF;")
        a("")
        a(f"(* Bumpless rate-of-change clamp on mode transitions *)")
        a(f"IF (rTMR_{name}_Voted_{unit} - rTMR_{name}_Prev_{unit}) > {slew_bump:.2f} THEN")
        a(f"    IF nTMR_{name}_Mode < 3 THEN rTMR_{name}_Voted_{unit} := rTMR_{name}_Prev_{unit} + {slew_bump:.2f}; END_IF;")
        a(f"ELSIF (rTMR_{name}_Voted_{unit} - rTMR_{name}_Prev_{unit}) < -{slew_bump:.2f} THEN")
        a(f"    IF nTMR_{name}_Mode < 3 THEN rTMR_{name}_Voted_{unit} := rTMR_{name}_Prev_{unit} - {slew_bump:.2f}; END_IF;")
        a(f"END_IF;\n")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = build_part2()
    print("Part 2 chars:", len(txt))
