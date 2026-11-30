"""
part2_init_tmr_io.py
Generates:
- Cold-Start Initialization (Explicit 8x8 Matrices A, B, C, D, L, Q, R, P & ISA-18.2 Limits)
- Phase 1A: Signal Conditioning, PT1 Filtering & Sensor/SCR Fault Diagnostics (32 Heating Channels)
- Phase 1B: 4x 2oo3 Triple Modular Redundancy (TMR) Voting with Discrepancy Timers & Bumpless Degradation
"""

def generate_part2() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 0: SCAN NORMALIZATION & COLD-START MATRIX / PARAMETER INITIALIZATION   *)")
    a("(* ============================================================================ *)")
    a("IF NOT bEnableController THEN")
    a("    (* Controller disabled: force safe zero outputs while preserving diagnostics *)")
    for z in range(1, 17):
        zstr = f"{z:02d}"
        a(f"    rZone{zstr}_TopHeaterCmd_pct := 0.0;")
        a(f"    rZone{zstr}_BotHeaterCmd_pct := 0.0;")
        a(f"    rZone{zstr}_BlowerCmd_pct    := 0.0;")
    a("    rCool1_WaterValveCmd_pct  := 0.0;")
    a("    rCool2_WaterValveCmd_pct  := 0.0;")
    a("    rCool1_BlowerCmd_pct      := 0.0;")
    a("    rCool2_BlowerCmd_pct      := 0.0;")
    a("    rN2_EntryCurtainCmd_pct   := 0.0;")
    a("    rN2_PreheatValveCmd_pct   := 0.0;")
    a("    rN2_SoakValveCmd_pct      := 0.0;")
    a("    rN2_PeakValveCmd_pct      := 0.0;")
    a("    rN2_CoolingValveCmd_pct   := 0.0;")
    a("    rMeshBelt_SpeedCmd_mm_s   := 0.0;")
    a("    rLane1Chain_SpeedCmd_mm_s := 0.0;")
    a("    rLane2Chain_SpeedCmd_mm_s := 0.0;")
    a("    rFluxBlower_Cmd_pct       := 0.0;")
    a("    bSafetyHeaterEnableOut    := FALSE;")
    a("    bSafetyConveyorSTO_OK     := FALSE;")
    a("    bSafetyN2MainValveOpen    := FALSE;")
    a("    ePackMLState              := 2;")
    a("    iPackML_State             := ePackMLState;")
    a("    RETURN;")
    a("END_IF;")
    a("")
    a("(* Clamp scan time [ms] to physical deterministic bounds [10.0 .. 250.0 ms] *)")
    a("IF rCycleTime_ms < 10.0 THEN")
    a("    rTs_s := 0.010;")
    a("ELSIF rCycleTime_ms > 250.0 THEN")
    a("    rTs_s := 0.250;")
    a("ELSE")
    a("    rTs_s := rCycleTime_ms / 1000.0;")
    a("END_IF;")
    a("rSysUptime_s := rSysUptime_s + rTs_s;")
    a("")
    a("IF NOT bFirstScanDone THEN")
    a("    (* --- Initialize 8x8 Discrete State Transition Matrix A_Mat (Ts = 0.05 s) --- *)")
    a("    (* States: 0=Preheat, 1=Soak, 2=PeakAir, 3=PCB_Surf, 4=PCB_Core, 5=O2_ppm, 6=Cool1, 7=Cool2 *)")
    A_init = [
        [0.9885, 0.0042, 0.0005, 0.0012, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0058, 0.9892, 0.0048, 0.0015, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0006, 0.0065, 0.9860, 0.0024, 0.0008, 0.0000, 0.0018, 0.0000],
        [0.0110, 0.0145, 0.0220, 0.9420, 0.0085, 0.0000, 0.0010, 0.0000],
        [0.0012, 0.0035, 0.0060, 0.0280, 0.9610, 0.0000, 0.0002, 0.0000],
        [0.0000, 0.0000, 0.0008, 0.0000, 0.0000, 0.9650, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0045, 0.0018, 0.0005, 0.0000, 0.9790, 0.0055],
        [0.0000, 0.0000, 0.0000, 0.0008, 0.0002, 0.0000, 0.0072, 0.9840],
    ]
    for i in range(8):
        row_vals = " ".join([f"A_Mat[{i},{j}] := {A_init[i][j]:.6f};" for j in range(8)])
        a(f"    {row_vals} (* Row {i} state transition [-] *)")

    a("")
    a("    (* --- Initialize 8x8 Discrete Input Coupling Matrix B_Mat [EU/%] --- *)")
    B_init = [
        [0.0245, 0.0022, 0.0000, 0.0000, 0.0000, 0.0000, -0.0035, -0.0040],
        [0.0025, 0.0230, 0.0028, 0.0000, 0.0000, 0.0000, -0.0030, -0.0032],
        [0.0000, 0.0032, 0.0195, 0.0285, -0.0015, 0.0000, -0.0045, -0.0050],
        [0.0042, 0.0055, 0.0085, 0.0125, -0.0038, -0.0012, -0.0020, -0.0185],
        [0.0008, 0.0015, 0.0025, 0.0040, -0.0010, -0.0004, -0.0008, -0.0120],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.1450, 0.0320],
        [0.0000, 0.0000, 0.0000, 0.0012, -0.0265, -0.0032, -0.0025, 0.0065],
        [0.0000, 0.0000, 0.0000, 0.0000, -0.0045, -0.0240, -0.0020, 0.0048],
    ]
    for i in range(8):
        row_vals = " ".join([f"B_Mat[{i},{j}] := {B_init[i][j]:.6f};" for j in range(8)])
        a(f"    {row_vals} (* Row {i} input gain [EU/%] *)")

    a("")
    a("    (* --- Initialize 8x8 Output Observation Matrix C_Mat & Feedthrough D_Mat [-] --- *)")
    C_init = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0200, 0.9800, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0500, 0.9500, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000],
    ]
    for i in range(8):
        c_row = " ".join([f"C_Mat[{i},{j}] := {C_init[i][j]:.4f};" for j in range(8)])
        d_row = " ".join([f"D_Mat[{i},{j}] := {(0.0005 if i==j else 0.0):.4f};" for j in range(8)])
        a(f"    {c_row}")
        a(f"    {d_row}")

    a("")
    a("    (* --- Initialize 8x8 Luenberger Observer Gain Matrix L_Obs_Gain [-] --- *)")
    for i in range(8):
        l_vals = []
        for j in range(8):
            if i == j:
                l_val = 0.35 if i not in (3, 4) else 0.18
            elif (i == 3 and j == 2) or (i == 4 and j == 2):
                l_val = 0.08
            else:
                l_val = 0.0
            l_vals.append(f"L_Obs_Gain[{i},{j}] := {l_val:.4f};")
        a("    " + " ".join(l_vals))

    a("")
    a("    (* --- Initialize 8x8 MPC Quadratic Cost Matrices Q_Mat, R_Mat, P_Mat [-] --- *)")
    q_diag = [4.0, 6.0, 12.0, 16.0, 28.0, 22.0, 5.0, 5.0]
    r_diag = [0.25, 0.25, 0.30, 0.20, 0.35, 0.35, 0.18, 1.50]
    p_diag = [12.0, 18.0, 36.0, 48.0, 84.0, 66.0, 15.0, 15.0]
    for i in range(8):
        q_row, r_row, p_row = [], [], []
        for j in range(8):
            qv = q_diag[i] if i == j else (1.2 if (i, j) in ((3, 4), (4, 3)) else 0.0)
            rv = r_diag[i] if i == j else 0.0
            pv = p_diag[i] if i == j else (3.5 if (i, j) in ((3, 4), (4, 3)) else 0.0)
            q_row.append(f"Q_Mat[{i},{j}] := {qv:.2f};")
            r_row.append(f"R_Mat[{i},{j}] := {rv:.2f};")
            p_row.append(f"P_Mat[{i},{j}] := {pv:.2f};")
        a("    " + " ".join(q_row))
        a("    " + " ".join(r_row))
        a("    " + " ".join(p_row))

    a("")
    a("    (* --- Initialize MPC Actuator Box Bounds & Slew Limits --- *)")
    umin = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 5.0, -3.0]
    umax = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 65.0, 3.0]
    duslew = [2.5, 2.5, 3.0, 3.5, 3.0, 3.0, 1.8, 0.15]
    for i in range(8):
        a(f"    u_min_lim[{i}]   := {umin[i]:.2f};")
        a(f"    u_max_lim[{i}]   := {umax[i]:.2f};")
        a(f"    du_slew_lim[{i}] := {duslew[i]:.2f};")
        a(f"    u_prev_step[{i}] := 0.0;")
        a(f"    u_k[{i}]         := 0.0;")
        a(f"    x_k[{i}]         := 25.0;")
    a("    x_k[5] := 209000.0; (* Initial ambient air O2 ~20.9% = 209000 [ppm] *)")
    a("")
    a("    (* --- Initialize Zone 1..16 Convective Coefficients [W/m2K] & PID Gains --- *)")
    conv_nom = [
        48.0, 52.0, 56.0, 58.0,
        54.0, 54.0, 54.0, 56.0,
        64.0, 70.0, 74.0, 76.0,
        75.0, 68.0, 58.0, 50.0
    ]
    for z in range(1, 17):
        zstr = f"{z:02d}"
        a(f"    rConvCoeff_Z[{z}] := {conv_nom[z-1]:.1f}; (* Zone {zstr} nominal forced convection coeff [W/m2K] *)")
        # Tune slightly higher Kp/Kd in Reflow Peak zones 9-14
        kp = 3.8 if 9 <= z <= 14 else 3.1
        ki = 0.18 if 9 <= z <= 14 else 0.13
        kd = 2.1 if 9 <= z <= 14 else 1.6
        a(f"    rPID_Z{zstr}_Top_Kp := {kp:.2f}; rPID_Z{zstr}_Top_Ki := {ki:.3f}; rPID_Z{zstr}_Top_Kd := {kd:.2f};")
        a(f"    rPID_Z{zstr}_Bot_Kp := {kp:.2f}; rPID_Z{zstr}_Bot_Ki := {ki:.3f}; rPID_Z{zstr}_Bot_Kd := {kd:.2f};")

    a("")
    a("    (* --- Initialize 48 ANSI/ISA-18.2 Alarm Trip Limits, Deadbands & Priorities --- *)")
    for z in range(1, 17):
        idx_top = z
        idx_bot = 16 + z
        a(f"    rAlm_HH_Limit[{idx_top}] := 315.0; rAlm_H_Limit[{idx_top}] := 295.0; rAlm_L_Limit[{idx_top}] := 80.0; rAlm_LL_Limit[{idx_top}] := 15.0;")
        a(f"    rAlm_Deadband[{idx_top}] := 2.5; rAlm_OnDelay_ms[{idx_top}] := 1500.0; iAlm_Priority[{idx_top}] := 2;")
        a(f"    rAlm_HH_Limit[{idx_bot}] := 315.0; rAlm_H_Limit[{idx_bot}] := 295.0; rAlm_L_Limit[{idx_bot}] := 80.0; rAlm_LL_Limit[{idx_bot}] := 15.0;")
        a(f"    rAlm_Deadband[{idx_bot}] := 2.5; rAlm_OnDelay_ms[{idx_bot}] := 1500.0; iAlm_Priority[{idx_bot}] := 2;")
    other_alarms = [
        (33, 75.0, 62.0, 20.0, 12.0, 1.5, 2000.0, 2, "Cool1 Air Temp [deg C]"),
        (34, 55.0, 44.0, 16.0, 10.0, 1.5, 2000.0, 2, "Cool2 Air Temp [deg C]"),
        (35, 100.0, 50.0, 0.0, -1.0, 3.0, 2000.0, 1, "Reflow Peak Zone O2 [ppm]"),
        (36, 150.0, 80.0, 0.0, -1.0, 5.0, 2000.0, 2, "Pre-Reflow Zone O2 [ppm]"),
        (37, 800000.0, 720000.0, 420000.0, 350000.0, 10000.0, 1000.0, 1, "N2 Supply Pressure [Pa]"),
        (38, 1.0, 0.25, -0.25, -1.0, 0.03, 500.0, 2, "Mesh Belt Sync Error [mm/s]"),
        (39, 0.5, 0.10, -0.10, -0.5, 0.02, 500.0, 2, "Lane 1 Pin-Chain Sync Error [mm/s]"),
        (40, 0.5, 0.10, -0.10, -0.5, 0.02, 500.0, 2, "Lane 2 Pin-Chain Sync Error [mm/s]"),
        (41, 80.0, 65.0, 25.0, 15.0, 1.5, 1500.0, 1, "Chiller Water Flow [L/min]"),
        (42, 30.0, 25.0, 2.0, 0.5, 0.5, 2000.0, 2, "Chiller-Dewpoint Margin [deg C]"),
        (43, 950.0, 700.0, 40.0, 10.0, 25.0, 3000.0, 3, "Flux Condenser Delta-P [Pa]"),
        (44, 68.0, 55.0, 18.0, 10.0, 2.0, 2500.0, 3, "Flux Cold-Trap Temp [deg C]"),
        (45, 5.0, -20.0, -350.0, -450.0, 10.0, 1500.0, 1, "Exhaust Draft Pressure [Pa]"),
        (46, 260.0, 250.0, 232.0, 225.0, 1.5, 200.0, 2, "Observed Board Peak Temp [deg C]"),
        (47, 90.0, 75.0, 45.0, 35.0, 2.0, 200.0, 2, "Observed Board TAL [s]"),
        (48, 1.5, 0.5, -0.5, -1.5, 0.1, 100.0, 1, "Cat 4 PL e Safety Fault Flag [-]"),
    ]
    for idx, hh, h, l, ll, db, ond, prio, desc in other_alarms:
        a(f"    (* Tag {idx:02d}: {desc} *)")
        a(f"    rAlm_HH_Limit[{idx}] := {hh:.2f}; rAlm_H_Limit[{idx}] := {h:.2f}; rAlm_L_Limit[{idx}] := {l:.2f}; rAlm_LL_Limit[{idx}] := {ll:.2f};")
        a(f"    rAlm_Deadband[{idx}] := {db:.2f}; rAlm_OnDelay_ms[{idx}] := {ond:.1f}; iAlm_Priority[{idx}] := {prio};")

    a("    bFirstScanDone := TRUE;")
    a("END_IF;")
    a("")

    # -------------------------------------------------------------------------
    # PHASE 1A: SIGNAL CONDITIONING & SENSOR DIAGNOSTICS
    # -------------------------------------------------------------------------
    a("(* ============================================================================ *)")
    a("(* PHASE 1A: SIGNAL CONDITIONING, PT1 FILTERING & SENSOR/SCR FAULT DIAGNOSTICS  *)")
    a("(* ============================================================================ *)")
    for z in range(1, 17):
        zstr = f"{z:02d}"
        a(f"(* Zone {zstr} Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)")
        for side in ("Top", "Bot"):
            raw = f"rZone{zstr}_{side}Temp_degC"
            filt = f"rZone{zstr}_{side}_Filt_degC"
            sflt = f"bZone{zstr}_{side}_SensorFlt"
            cmd = f"rZone{zstr}_{side}HeaterCmd_pct"
            curr = f"rZone{zstr}_{side}Current_A"
            scr_flt = f"bZone{zstr}_{side}_SCR_Flt"
            a(f"IF ({raw} < -10.0) OR ({raw} > 420.0) THEN")
            a(f"    {sflt} := TRUE;")
            a(f"ELSE")
            a(f"    {sflt} := FALSE;")
            a(f"    {filt} := {filt} + (rTs_s / (0.35 + rTs_s)) * ({raw} - {filt});")
            a(f"END_IF;")
            a(f"IF (({cmd} > 25.0) AND ({curr} < 0.4)) OR ({curr} > 48.0) THEN")
            a(f"    {scr_flt} := TRUE;")
            a(f"ELSE")
            a(f"    {scr_flt} := FALSE;")
            a(f"END_IF;")

    a("")
    a("(* Filter Mesh Belt & Dual-Lane Pin-Chain Encoder Velocities [mm/s] *)")
    a("rBeltSpeedFilt_mm_s  := rBeltSpeedFilt_mm_s + (rTs_s / (0.12 + rTs_s)) * (rMeshBelt_SpeedFdbk_mm_s - rBeltSpeedFilt_mm_s);")
    a("rLane1SpeedFilt_mm_s := rLane1SpeedFilt_mm_s + (rTs_s / (0.12 + rTs_s)) * (rLane1Chain_SpeedFdbk_mm_s - rLane1SpeedFilt_mm_s);")
    a("rLane2SpeedFilt_mm_s := rLane2SpeedFilt_mm_s + (rTs_s / (0.12 + rTs_s)) * (rLane2Chain_SpeedFdbk_mm_s - rLane2SpeedFilt_mm_s);")
    a("")

    # -------------------------------------------------------------------------
    # PHASE 1B: 4x 2oo3 TMR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
    # -------------------------------------------------------------------------
    a("(* ============================================================================ *)")
    a("(* PHASE 1B: 4x 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING & DISCREPANCY LOGIC *)")
    a("(* ============================================================================ *)")

    triad_specs = [
        ("O2_Pre", "rO2_Pre_ChA_ppm", "rO2_Pre_ChB_ppm", "rO2_Pre_ChC_ppm", "rVoted_O2_Pre_ppm", 0.0, 250000.0, "Pre-Reflow O2 [ppm]"),
        ("O2_Peak", "rO2_Peak_ChA_ppm", "rO2_Peak_ChB_ppm", "rO2_Peak_ChC_ppm", "rVoted_O2_Peak_ppm", 0.0, 250000.0, "Peak Zone O2 [ppm]"),
        ("PeakTemp", "rPeakThermal_ChA_degC", "rPeakThermal_ChB_degC", "rPeakThermal_ChC_degC", "rVoted_PeakTemp_degC", -10.0, 420.0, "Peak Thermal Core [deg C]"),
        ("N2_Press", "rN2_Press_ChA_Pa", "rN2_Press_ChB_Pa", "rN2_Press_ChC_Pa", "rVoted_N2_Press_Pa", 0.0, 1200000.0, "N2 Header Pressure [Pa]"),
    ]
    for name, chA, chB, chC, outv, lo, hi, label in triad_specs:
        a(f"(* --- TMR Triad: {label} --- *)")
        a(f"(* Step 1: Out-of-range hardware validity per channel *)")
        a(f"IF ({chA} < {lo:.1f}) OR ({chA} > {hi:.1f}) THEN bTMR_{name}_ChA_Fault := TRUE; END_IF;")
        a(f"IF ({chB} < {lo:.1f}) OR ({chB} > {hi:.1f}) THEN bTMR_{name}_ChB_Fault := TRUE; END_IF;")
        a(f"IF ({chC} < {lo:.1f}) OR ({chC} > {hi:.1f}) THEN bTMR_{name}_ChC_Fault := TRUE; END_IF;")
        a(f"")
        a(f"(* Step 2: Pairwise deviation evaluation & Discrepancy Timer integration [ms] *)")
        a(f"IF ABS({chA} - {chB}) > rTMR_{name}_Tol THEN")
        a(f"    rTMR_{name}_DiscAB_ms := rTMR_{name}_DiscAB_ms + rCycleTime_ms;")
        a(f"ELSE")
        a(f"    rTMR_{name}_DiscAB_ms := 0.0;")
        a(f"END_IF;")
        a(f"IF ABS({chB} - {chC}) > rTMR_{name}_Tol THEN")
        a(f"    rTMR_{name}_DiscBC_ms := rTMR_{name}_DiscBC_ms + rCycleTime_ms;")
        a(f"ELSE")
        a(f"    rTMR_{name}_DiscBC_ms := 0.0;")
        a(f"END_IF;")
        a(f"IF ABS({chA} - {chC}) > rTMR_{name}_Tol THEN")
        a(f"    rTMR_{name}_DiscAC_ms := rTMR_{name}_DiscAC_ms + rCycleTime_ms;")
        a(f"ELSE")
        a(f"    rTMR_{name}_DiscAC_ms := 0.0;")
        a(f"END_IF;")
        a(f"")
        a(f"(* Step 3: Isolate single drifted channel when two pairs exceed discrepancy limit *)")
        a(f"IF (rTMR_{name}_DiscAB_ms >= rTMR_{name}_DiscLimit_ms) AND (rTMR_{name}_DiscAC_ms >= rTMR_{name}_DiscLimit_ms) AND (rTMR_{name}_DiscBC_ms < rTMR_{name}_DiscLimit_ms) THEN")
        a(f"    bTMR_{name}_ChA_Fault := TRUE;")
        a(f"ELSIF (rTMR_{name}_DiscAB_ms >= rTMR_{name}_DiscLimit_ms) AND (rTMR_{name}_DiscBC_ms >= rTMR_{name}_DiscLimit_ms) AND (rTMR_{name}_DiscAC_ms < rTMR_{name}_DiscLimit_ms) THEN")
        a(f"    bTMR_{name}_ChB_Fault := TRUE;")
        a(f"ELSIF (rTMR_{name}_DiscAC_ms >= rTMR_{name}_DiscLimit_ms) AND (rTMR_{name}_DiscBC_ms >= rTMR_{name}_DiscLimit_ms) AND (rTMR_{name}_DiscAB_ms < rTMR_{name}_DiscLimit_ms) THEN")
        a(f"    bTMR_{name}_ChC_Fault := TRUE;")
        a(f"END_IF;")
        a(f"")
        a(f"(* Bumpless Re-integration when channel returns inside physical & deviation bounds *)")
        a(f"IF bCmdClear THEN")
        a(f"    IF ({chA} >= {lo:.1f}) AND ({chA} <= {hi:.1f}) AND (rTMR_{name}_DiscAB_ms = 0.0) AND (rTMR_{name}_DiscAC_ms = 0.0) THEN bTMR_{name}_ChA_Fault := FALSE; END_IF;")
        a(f"    IF ({chB} >= {lo:.1f}) AND ({chB} <= {hi:.1f}) AND (rTMR_{name}_DiscAB_ms = 0.0) AND (rTMR_{name}_DiscBC_ms = 0.0) THEN bTMR_{name}_ChB_Fault := FALSE; END_IF;")
        a(f"    IF ({chC} >= {lo:.1f}) AND ({chC} <= {hi:.1f}) AND (rTMR_{name}_DiscAC_ms = 0.0) AND (rTMR_{name}_DiscBC_ms = 0.0) THEN bTMR_{name}_ChC_Fault := FALSE; END_IF;")
        a(f"END_IF;")
        a(f"")
        a(f"(* Step 4: 2oo3 Median Voting / 1oo2 Bumpless Degradation / 2+ Fault Safe Fallback *)")
        a(f"IF (NOT bTMR_{name}_ChA_Fault) AND (NOT bTMR_{name}_ChB_Fault) AND (NOT bTMR_{name}_ChC_Fault) THEN")
        a(f"    (* All 3 healthy: exact 2oo3 median selection *)")
        a(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} <= {chB}) AND ({chA} >= {chC})) THEN")
        a(f"        {outv} := {chA};")
        a(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} <= {chA}) AND ({chB} >= {chC})) THEN")
        a(f"        {outv} := {chB};")
        a(f"    ELSE")
        a(f"        {outv} := {chC};")
        a(f"    END_IF;")
        a(f"    bTMR_{name}_Degraded := FALSE;")
        a(f"    bTMR_{name}_Tripped  := FALSE;")
        a(f"    iTMR_{name}_Mode     := 3;")
        a(f"    rTMR_{name}_LastGood := {outv};")
        a(f"ELSIF bTMR_{name}_ChA_Fault AND (NOT bTMR_{name}_ChB_Fault) AND (NOT bTMR_{name}_ChC_Fault) THEN")
        a(f"    (* 1oo2 Degraded: ChB & ChC active, bumpless blend *)")
        a(f"    rTmpVal := 0.5 * ({chB} + {chC});")
        a(f"    {outv} := rTMR_{name}_LastGood + 0.25 * (rTmpVal - rTMR_{name}_LastGood);")
        a(f"    bTMR_{name}_Degraded := TRUE;")
        a(f"    bTMR_{name}_Tripped  := FALSE;")
        a(f"    iTMR_{name}_Mode     := 2;")
        a(f"    rTMR_{name}_LastGood := {outv};")
        a(f"ELSIF (NOT bTMR_{name}_ChA_Fault) AND bTMR_{name}_ChB_Fault AND (NOT bTMR_{name}_ChC_Fault) THEN")
        a(f"    (* 1oo2 Degraded: ChA & ChC active *)")
        a(f"    rTmpVal := 0.5 * ({chA} + {chC});")
        a(f"    {outv} := rTMR_{name}_LastGood + 0.25 * (rTmpVal - rTMR_{name}_LastGood);")
        a(f"    bTMR_{name}_Degraded := TRUE;")
        a(f"    bTMR_{name}_Tripped  := FALSE;")
        a(f"    iTMR_{name}_Mode     := 2;")
        a(f"    rTMR_{name}_LastGood := {outv};")
        a(f"ELSIF (NOT bTMR_{name}_ChA_Fault) AND (NOT bTMR_{name}_ChB_Fault) AND bTMR_{name}_ChC_Fault THEN")
        a(f"    (* 1oo2 Degraded: ChA & ChB active *)")
        a(f"    rTmpVal := 0.5 * ({chA} + {chB});")
        a(f"    {outv} := rTMR_{name}_LastGood + 0.25 * (rTmpVal - rTMR_{name}_LastGood);")
        a(f"    bTMR_{name}_Degraded := TRUE;")
        a(f"    bTMR_{name}_Tripped  := FALSE;")
        a(f"    iTMR_{name}_Mode     := 2;")
        a(f"    rTMR_{name}_LastGood := {outv};")
        a(f"ELSE")
        a(f"    (* 2 or 3 channels failed: Trip TMR triad & hold bumpless safe value *)")
        a(f"    {outv} := rTMR_{name}_LastGood;")
        a(f"    bTMR_{name}_Degraded := TRUE;")
        a(f"    bTMR_{name}_Tripped  := TRUE;")
        a(f"    iTMR_{name}_Mode     := 0;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_part2()
    print(f"Part 2 length: {len(txt):,} chars")
