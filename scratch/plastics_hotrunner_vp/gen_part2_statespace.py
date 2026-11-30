#!/usr/bin/env python3
"""
gen_part2_statespace.py
Generates Phase 2: First-Principles Cyber-Physical 8x8 State-Space Estimation,
Matrix Initialization (A, B, C, D, L, Q, R, P), and Real-Time Kalman/Luenberger State Observer.
"""

def generate_part2() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & OBSERVER INITIALIZATION === *)")
    a("(* ================================================================================================== *)")
    a("")
    a("(* Step 2.1: One-Shot Deterministic Initialization of Discrete State-Space Matrices & Gains *)")
    a("IF NOT bMatricesInitialized THEN")

    # 8x8 Discrete A Matrix (Ts = 0.001 s)
    # States:
    # x1: Screw pos error [mm]
    # x2: Screw velocity [mm/s]
    # x3: Injection/melt driving pressure [bar]
    # x4: Master cavity pressure [bar]
    # x5: Plasticizing backpressure [bar]
    # x6: Clamping tonnage deviation [kN]
    # x7: Platen tilt imbalance [kN]
    # x8: Hot runner temperature deviation [deg C]
    A_mat = [
        [1.00000,  0.00100,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [-0.01250, 0.96500,  0.04850, -0.03820,  0.00000,  0.00000,  0.00000,  0.00045],
        [0.00000, -8.45000,  0.95200,  0.01500,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  6.82000,  0.03200,  0.97800,  0.00000, -0.00015,  0.00000,  0.00120],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.98400,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.42000,  0.00000,  0.98900, -0.01200,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.18500,  0.00000, -0.00850,  0.97600,  0.00000],
        [0.00000,  0.00450,  0.00085,  0.00000,  0.00210,  0.00000,  0.00000,  0.99940],
    ]

    # 8x6 Discrete B Matrix
    # Inputs:
    # u1: Injection servo velocity/pressure [%]
    # u2: Holding pressure servo [%]
    # u3: Electric screw recovery speed [rpm]
    # u4: Backpressure relief valve [%]
    # u5: Active tie-bar leveling cylinder [%]
    # u6: Hot runner manifold heater duty [%]
    B_mat = [
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.18500,  0.04200,  0.00000,  0.00000,  0.00000,  0.00000],
        [3.85000,  1.92000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.45000,  0.88000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.08500, -0.42000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  4.50000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000, -2.85000,  0.00000],
        [0.00000,  0.00000,  0.00120,  0.00000,  0.00000,  0.06500],
    ]

    # 6x8 Discrete C Matrix
    # Outputs: y1:Screw pos, y2:Screw vel, y3:Inj press, y4:Cav press, y5:Clamp force, y6:Melt temp
    C_mat = [
        [1.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  1.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  1.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  1.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  1.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  1.00000],
    ]

    # 6x6 Discrete D Matrix
    D_mat = [
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00500,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.04500,  0.01500,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.08500,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00250],
    ]

    # 8x6 Kalman/Luenberger Gain Matrix L
    L_mat = [
        [0.18500,  0.00420,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.01200,  0.24500,  0.00850, -0.00450,  0.00000,  0.00000],
        [0.00000, -0.04500,  0.31200,  0.01800,  0.00000,  0.00000],
        [0.00000,  0.01500,  0.01200,  0.28500,  0.00050,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00850,  0.19500,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00420, -0.02500,  0.00000],
        [0.00000,  0.00085,  0.00025,  0.00000,  0.00000,  0.14500],
    ]

    for i in range(8):
        for j in range(8):
            a(f"    A_mat[{i+1},{j+1}] := {A_mat[i][j]:.5f};")
    a("")

    for i in range(8):
        for j in range(6):
            a(f"    B_mat[{i+1},{j+1}] := {B_mat[i][j]:.5f};")
    a("")

    for i in range(6):
        for j in range(8):
            a(f"    C_mat[{i+1},{j+1}] := {C_mat[i][j]:.5f};")
    a("")

    for i in range(6):
        for j in range(6):
            a(f"    D_mat[{i+1},{j+1}] := {D_mat[i][j]:.5f};")
    a("")

    for i in range(8):
        for j in range(6):
            a(f"    L_mat[{i+1},{j+1}] := {L_mat[i][j]:.5f};")
    a("")

    # MPC Weights
    a("    (* Model Predictive Control (MPC) Quadratic Weight Matrices Q, R, P *)")
    q_weights = [12.0, 8.5, 4.0, 15.0, 3.5, 6.0, 9.0, 5.0]
    r_weights = [0.45, 0.55, 0.25, 0.35, 1.20, 0.85]
    p_weights = [25.0, 18.0, 8.0, 30.0, 7.0, 12.0, 18.0, 10.0]

    for i in range(8):
        a(f"    Q_diag[{i+1}] := {q_weights[i]:.2f};")
    for i in range(6):
        a(f"    R_diag[{i+1}] := {r_weights[i]:.2f};")
    for i in range(8):
        a(f"    P_diag[{i+1}] := {p_weights[i]:.2f};")
    a("")

    # Actuator Limits
    a("    (* Actuator Box Limits & Max Slew Rates *)")
    u_mins = [0.0, 0.0, 0.0, 10.0, -100.0, 0.0]
    u_maxs = [100.0, 100.0, 350.0, 220.0, 100.0, 100.0]
    du_maxs = [15.0, 12.0, 25.0, 18.0, 8.0, 5.0]

    for i in range(6):
        a(f"    u_min[{i+1}] := {u_mins[i]:.2f};")
        a(f"    u_max[{i+1}] := {u_maxs[i]:.2f};")
        a(f"    du_max[{i+1}] := {du_maxs[i]:.2f};")
    a("")

    # Zero initial state vectors
    for i in range(1, 9):
        a(f"    x_est[{i}] := 0.0;")
        a(f"    x_pred[{i}] := 0.0;")
        a(f"    x_ref[{i}] := 0.0;")
    for i in range(1, 7):
        a(f"    u_cmd[{i}] := 0.0;")
        a(f"    y_meas[{i}] := 0.0;")
        a(f"    y_est[{i}] := 0.0;")
        a(f"    e_innov[{i}] := 0.0;")
    a("")

    for k in range(8):
        for j in range(1, 7):
            a(f"    U_seq[{k},{j}] := 0.0;")
    a("")

    a("    bMatricesInitialized := TRUE;")
    a("END_IF;")
    a("")

    a("(* Step 2.2: Hard Real-Time State Observer Execution (1 kHz Scan Loop) *)")
    a("(* Assemble Measurement Vector y_meas from 2oo3 Voted Sensors *)")
    a("y_meas[1] := rVoted_Triad2;            (* Voted screw position [mm] *)")
    a("y_meas[2] := rScrewVel_Direct_mms;     (* Direct screw velocity [mm/s] *)")
    a("y_meas[3] := rVoted_Triad1;            (* Voted injection hydraulic pressure [bar] *)")
    a("y_meas[4] := rVoted_Triad3;            (* Voted master cavity pressure [bar] *)")
    a("y_meas[5] := rVoted_Triad4;            (* Voted clamp tonnage [kN] *)")
    a("y_meas[6] := rNozzleMeltTemp_degC;     (* Nozzle melt temperature [deg C] *)")
    a("")

    a("(* Step 2.3: Explicit Unrolled State Prediction: x_pred = A * x_est + B * u_cmd *)")
    for i in range(1, 9):
        terms_A = " + ".join([f"(A_mat[{i},{j}] * x_est[{j}])" for j in range(1, 9)])
        terms_B = " + ".join([f"(B_mat[{i},{k}] * u_cmd[{k}])" for k in range(1, 7)])
        a(f"x_pred[{i}] := {terms_A} + {terms_B};")
    a("")

    a("(* Step 2.4: Explicit Unrolled Output Estimation: y_est = C * x_pred + D * u_cmd *)")
    for m in range(1, 7):
        terms_C = " + ".join([f"(C_mat[{m},{j}] * x_pred[{j}])" for j in range(1, 9)])
        terms_D = " + ".join([f"(D_mat[{m},{k}] * u_cmd[{k}])" for k in range(1, 7)])
        a(f"y_est[{m}] := {terms_C} + {terms_D};")
    a("")

    a("(* Step 2.5: Innovation Error Residual: e_innov = y_meas - y_est *)")
    for m in range(1, 7):
        a(f"e_innov[{m}] := y_meas[{m}] - y_est[{m}];")
    a("")

    a("(* Step 2.6: State Correction via Kalman Observer Gain: x_est = x_pred + L * e_innov *)")
    for i in range(1, 9):
        terms_L = " + ".join([f"(L_mat[{i},{m}] * e_innov[{m}])" for m in range(1, 7)])
        a(f"x_est[{i}] := x_pred[{i}] + {terms_L};")
    a("")

    a("(* Step 2.7: Cyber-Physical State Saturation & Plausibility Clamping *)")
    a("x_est[1] := MAX(-5.0, MIN(350.0, x_est[1]));     (* Screw position bounds [mm] *)")
    a("x_est[2] := MAX(-100.0, MIN(450.0, x_est[2]));   (* Screw velocity bounds [mm/s] *)")
    a("x_est[3] := MAX(0.0, MIN(2500.0, x_est[3]));     (* Injection pressure bounds [bar] *)")
    a("x_est[4] := MAX(0.0, MIN(1600.0, x_est[4]));     (* Cavity pressure bounds [bar] *)")
    a("x_est[5] := MAX(0.0, MIN(350.0, x_est[5]));      (* Backpressure bounds [bar] *)")
    a("x_est[6] := MAX(-500.0, MIN(6000.0, x_est[6]));  (* Clamping force bounds [kN] *)")
    a("x_est[7] := MAX(-800.0, MIN(800.0, x_est[7]));   (* Platen tilt bounds [kN] *)")
    a("x_est[8] := MAX(-60.0, MIN(60.0, x_est[8]));     (* Hot runner temp dev bounds [deg C] *)")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part2()
    print(f"Part 2 generated: {len(content):,} characters, {len(content.splitlines()):,} lines")
