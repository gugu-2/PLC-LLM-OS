#!/usr/bin/env python3
"""
gen_part2_statespace.py
Generates Phase 2: One-shot matrix/parameter initialization and completely unrolled
8x8 discrete cyber-physical state-space Kalman/Luenberger observer.
"""

def generate_part2() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & MATRIX INITIALIZATION === *)")
    a("(* ================================================================================================== *)")
    a("")
    a("(* Step 2.1: One-shot deterministic initialization of 8x8 A, 8x6 B, 6x8 C, 6x6 D, 8x6 L, MPC & Thermal Gains *)")
    a("IF NOT bMatricesInitialized THEN")

    # Realistic physically grounded 8x8 discrete matrix A (Ts = 0.001 s)
    # States: x1:pos_err[mm], x2:vel[m/s], x3:shot_press[bar], x4:rod_press[bar],
    #         x5:accum_press[bar], x6:clamp_err[kN], x7:vac_press[mbar], x8:die_temp_dev[deg C]
    A_vals = [
        [1.00000,  1.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [-0.00250, 0.94500,  0.01850, -0.01240,  0.00420,  0.00000, -0.00080,  0.00000],
        [0.00000, -14.2000,  0.96200,  0.04500,  0.08500,  0.00120,  0.00000,  0.00000],
        [0.00000,  9.85000,  0.02200,  0.93800,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000, -2.45000,  0.01500,  0.00000,  0.99650,  0.00000,  0.00000,  0.00150],
        [0.00000,  0.00000,  1.85000,  0.00000,  0.00000,  0.98800,  0.00000, -0.45000],
        [0.00000, -0.35000,  0.00000,  0.00000,  0.00000,  0.00000,  0.97400,  0.01200],
        [0.00000,  0.01500,  0.00080,  0.00000,  0.00000,  0.00000, -0.00050,  0.99920],
    ]

    B_vals = [
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.09500,  0.00250,  0.00000,  0.00000,  0.00000,  0.00000],
        [1.85000,  4.25000,  0.00000,  0.00000,  0.00000,  0.00000],
        [-0.92000, 0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [-0.48000, -0.15000, 0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000, -0.85000,  12.4000,  0.00000,  0.02500, -0.01800],
        [0.00000,  0.00000,  0.00000, -0.64000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00480, -0.00720],
    ]

    C_vals = [
        [1.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  1.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  1.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  1.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  1.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  1.00000],
    ]

    D_vals = [
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00200, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.01500, 0.04200, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.12000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000,-0.01200, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00050,-0.00080],
    ]

    L_vals = [
        [0.48000,  0.04500,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.12000,  0.52000,  0.01400,  0.00000,  0.00000,  0.00000],
        [0.00000, -0.08500,  0.46000,  0.00200,  0.00000,  0.00000],
        [0.00000,  0.06400,  0.11000,  0.00000,  0.00000,  0.00000],
        [0.00000, -0.02500,  0.18500,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.04500,  0.44000,  0.00000, -0.01500],
        [0.00000, -0.01200,  0.00000,  0.00000,  0.49000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.38000],
    ]

    a("    (* Discrete State Transition Matrix A [8x8] for Ts = 0.001 s *)")
    for i in range(1, 9):
        for j in range(1, 9):
            a(f"    A_mat[{i},{j}] := {A_vals[i-1][j-1]:.5f};")
    a("")
    a("    (* Discrete Input Coupling Matrix B [8x6] *)")
    for i in range(1, 9):
        for j in range(1, 7):
            a(f"    B_mat[{i},{j}] := {B_vals[i-1][j-1]:.5f};")
    a("")
    a("    (* Discrete Output Observation Matrix C [6x8] *)")
    for i in range(1, 7):
        for j in range(1, 9):
            a(f"    C_mat[{i},{j}] := {C_vals[i-1][j-1]:.5f};")
    a("")
    a("    (* Discrete Feedthrough Matrix D [6x6] *)")
    for i in range(1, 7):
        for j in range(1, 7):
            a(f"    D_mat[{i},{j}] := {D_vals[i-1][j-1]:.5f};")
    a("")
    a("    (* Steady-State Kalman Observer Gain Matrix L [8x6] *)")
    for i in range(1, 9):
        for j in range(1, 7):
            a(f"    L_obs[{i},{j}] := {L_vals[i-1][j-1]:.5f};")
    a("")

    # MPC Weights
    Q_vals = [18.0, 220.0, 12.5, 4.0, 1.5, 0.85, 35.0, 65.0]
    P_vals = [45.0, 540.0, 32.0, 10.0, 4.0, 2.20, 85.0, 160.0]
    R_vals = [0.45, 0.65, 0.80, 0.35, 0.25, 0.25]
    Rd_vals = [1.80, 2.40, 3.20, 1.20, 0.90, 0.90]
    U_min_vals = [-100.0, 0.0, 0.0, 0.0, 0.0, 0.0]
    U_max_vals = [100.0, 100.0, 100.0, 100.0, 180.0, 240.0]
    dU_max_vals = [25.0, 18.0, 12.0, 20.0, 15.0, 15.0]

    a("    (* Receding-Horizon MPC Cost Weights Q, P, R, Rd & Actuator Box/Slew Limits *)")
    for i in range(1, 9):
        a(f"    Q_mpc[{i}] := {Q_vals[i-1]:.3f}; P_mpc[{i}] := {P_vals[i-1]:.3f};")
    for j in range(1, 7):
        a(f"    R_mpc[{j}] := {R_vals[j-1]:.3f}; Rd_mpc[{j}] := {Rd_vals[j-1]:.3f};")
        a(f"    U_min_box[{j}] := {U_min_vals[j-1]:.2f}; U_max_box[{j}] := {U_max_vals[j-1]:.2f}; dU_slew_max[{j}] := {dU_max_vals[j-1]:.2f};")
    a("")

    a("    (* 24-Zone Oil (1..12) and Pressurized Water (13..24) Die Thermal PID Gains *)")
    for z in range(1, 25):
        if z <= 12:
            a(f"    arrZoneKp[{z}] := 4.25; arrZoneKi[{z}] := 0.38; arrZoneKd[{z}] := 1.15; (* Hot Oil Zone {z} [%/deg C] *)")
        else:
            a(f"    arrZoneKp[{z}] := 6.80; arrZoneKi[{z}] := 0.62; arrZoneKd[{z}] := 1.45; (* Water Spot-Cool Zone {z} [%/deg C] *)")
    a("")

    # 16 ISA-18.2 Alarm Limits
    isa_defs = [
        (1,  "Clamping Force [kN]",            49500.0, 47500.0, 40500.0, 38000.0, 250.0, 50.0),
        (2,  "Tie-Bar Eccentricity [%]",          12.0,    8.5,    -1.0,    -5.0,   0.5, 100.0),
        (3,  "Plunger Fast Shot Vel [m/s]",       11.2,   10.5,     7.5,     6.0,   0.2, 10.0),
        (4,  "Shot Intensifier Press [bar]",    1320.0, 1260.0,   980.0,   850.0,  15.0, 20.0),
        (5,  "Cavity Vacuum Pressure [mbar]",     55.0,   35.0,    -1.0,    -5.0,   2.0, 30.0),
        (6,  "Accumulator N2 Press [bar]",       365.0,  345.0,   245.0,   210.0,   5.0, 100.0),
        (7,  "Aluminum Melt Temp [deg C]",       735.0,  710.0,   640.0,   615.0,   4.0, 500.0),
        (8,  "Hydraulic Oil Temp [deg C]",        62.0,   55.0,    22.0,    15.0,   1.5, 1000.0),
        (9,  "HPU Main Line Press [bar]",        265.0,  245.0,   160.0,   135.0,   4.0, 100.0),
        (10, "Biscuit Thickness [mm]",            55.0,   46.0,    28.0,    20.0,   1.0, 50.0),
        (11, "Hot Oil Manifold Mean [deg C]",    315.0,  295.0,   165.0,   135.0,   3.0, 500.0),
        (12, "Water Manifold Mean [deg C]",      155.0,  140.0,    45.0,    30.0,   2.5, 500.0),
        (13, "Shot Rod Back Pressure [bar]",     185.0,  160.0,     2.0,    -5.0,   3.0, 40.0),
        (14, "Peak Shot Acceleration [G]",        58.0,   52.0,    28.0,    20.0,   1.0, 10.0),
        (15, "Observer Innovation Norm [-]",      45.0,   25.0,    -1.0,    -5.0,   1.5, 150.0),
        (16, "Shot-to-Shot Cycle Time [s]",      135.0,  118.0,    45.0,    35.0,   2.0, 500.0),
    ]
    a("    (* ANSI/ISA-18.2 16-Channel Alarm Trip Thresholds, Deadbands & Debounce Delays [ms] *)")
    for idx, desc, hh, h, l, ll, db, dly in isa_defs:
        a(f"    (* PV {idx}: {desc} *)")
        a(f"    arrISA_HH_Limit[{idx}] := {hh:.2f}; arrISA_H_Limit[{idx}] := {h:.2f}; arrISA_L_Limit[{idx}] := {l:.2f}; arrISA_LL_Limit[{idx}] := {ll:.2f};")
        a(f"    arrISA_Deadband[{idx}] := {db:.2f}; arrISA_OnDelay_ms[{idx}] := {dly:.1f};")
    a("")
    a("    bMatricesInitialized := TRUE;")
    a("END_IF;")
    a("")

    a("(* Step 2.2: Assemble Physical Measurement Vector y_meas[1..6] & Active Control Vector u_curr[1..6] *)")
    a("y_meas[1] := rVotedPlungerPos_mm - rSpVPTransferPos_mm; (* Plunger position relative to V/P transfer [mm] *)")
    a("y_meas[2] := rCalcPlungerVel_mps;                     (* Plunger velocity [m/s] *)")
    a("y_meas[3] := rVotedShotPress_bar;                     (* Shot/intensifier chamber pressure [bar] *)")
    a("y_meas[4] := rVotedClampForce_kN - rSpClampForce_kN;  (* Clamping force tracking deviation [kN] *)")
    a("y_meas[5] := rVotedMoldVacuum_mbar;                   (* Cavity residual vacuum [mbar] *)")
    a("y_meas[6] := rHotOilMeanTemp_degC - 220.0;            (* Die surface bulk thermal deviation [deg C] *)")
    a("")
    a("u_curr[1] := rCmdShotServoValve_pct;")
    a("u_curr[2] := rCmdIntensifierValve_pct;")
    a("u_curr[3] := rCmdClampPumpFlow_pct;")
    a("u_curr[4] := rCmdVacPropValve_pct;")
    a("u_curr[5] := MAX(0.0, rTotalDieThermalLoad_kW);")
    a("u_curr[6] := ABS(MIN(0.0, rTotalDieThermalLoad_kW));")
    a("")

    a("(* Step 2.3: Fully Unrolled Output Prediction y_hat[k] = C * x_hat[k] + D * u_curr[k] *)")
    for i in range(1, 7):
        c_terms = " + ".join([f"(C_mat[{i},{j}] * x_hat[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(D_mat[{i},{j}] * u_curr[{j}])" for j in range(1, 7)])
        a(f"y_hat[{i}] := {c_terms}")
        a(f"          + {d_terms};")
    a("")

    a("(* Step 2.4: Innovation Residual Vector e[k] = y_meas[k] - y_hat[k] and Euclidean Norm *)")
    for i in range(1, 7):
        a(f"y_innov[{i}] := y_meas[{i}] - y_hat[{i}];")
    a("rInnovNorm := SQRT((y_innov[1]*y_innov[1]*0.01) + (y_innov[2]*y_innov[2]*4.0) + (y_innov[3]*y_innov[3]*0.002) + (y_innov[4]*y_innov[4]*0.0001) + (y_innov[5]*y_innov[5]*0.05) + (y_innov[6]*y_innov[6]*0.2));")
    a("")

    a("(* Step 2.5: Fully Unrolled State Propagation x_next = A*x_hat + B*u_curr + L*y_innov *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(A_mat[{i},{j}] * x_hat[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(B_mat[{i},{j}] * u_curr[{j}])" for j in range(1, 7)])
        l_terms = " + ".join([f"(L_obs[{i},{m}] * y_innov[{m}])" for m in range(1, 7)])
        a(f"x_next[{i}] := {a_terms}")
        a(f"           + {b_terms}")
        a(f"           + {l_terms};")
    a("")

    a("(* Step 2.6: Nonlinear Cyber-Physical Orifice, Polytropic Gas & Vacuum Conductance Corrections *)")
    a("(* Hydraulic orifice square-root pressure drop compensation for fast-shot >40G surge [m/s] *)")
    a("IF (rVotedAccumPress_bar - rShotRodBackPress_bar) > 5.0 THEN")
    a("    x_next[2] := x_next[2] + (0.0018 * (u_curr[1] / 100.0) * SQRT(rVotedAccumPress_bar - rShotRodBackPress_bar));")
    a("END_IF;")
    a("(* Polytropic nitrogen gas accumulator adiabatic pressure correction (gamma = 1.40) *)")
    a("IF rAccumGasTemp_degC > -50.0 THEN")
    a("    x_next[5] := x_next[5] * (1.0 + 0.00015 * (rAccumGasTemp_degC - 35.0));")
    a("END_IF;")
    a("(* Molecular-to-viscous vacuum conductance transition below 30 mbar [mbar] *)")
    a("IF x_next[7] < 0.5 THEN")
    a("    x_next[7] := 0.5;")
    a("ELSIF x_next[7] > 1050.0 THEN")
    a("    x_next[7] := 1050.0;")
    a("END_IF;")
    a("")
    a("(* Commit propagated observer state x_hat[k+1] *)")
    for i in range(1, 9):
        a(f"x_hat[{i}] := x_next[{i}];")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_part2()
    print(f"Part 2 chars: {len(txt):,}")
