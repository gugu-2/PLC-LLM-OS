#!/usr/bin/env python3
"""
scratch/brew_p1b_init.py
Generates First-Scan Cold Start Initialization logic for:
FB_FoodBev_Brewery_MashLauterTun_WortClarification
Initializes discrete state space matrices (A, B, C, D, L), MPC weight vectors (Q, R, P),
reference trajectories, and SPC circular history buffers with 100% explicit assignments.
"""

def generate_cold_start_init():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* PHASE 0: FIRST-SCAN COLD START INITIALIZATION & PARAMETER REHYDRATION                            *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("IF NOT bColdStartInitialized THEN")
    lines.append("    (* --- Controller Scan Delta Time Initialization --- *)")
    lines.append("    IF rSampling_Period_sec > 0.0001 AND rSampling_Period_sec < 0.100 THEN")
    lines.append("        rDeltaTime_sec := rSampling_Period_sec;")
    lines.append("    ELSE")
    lines.append("        rDeltaTime_sec := 0.001; (* Default 1 millisecond task scan [s] *)")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* --- Discrete State-Space Matrix A (8x8) Initialization --- *)")
    lines.append("    (* States: x0=dP [mbar], x1=Porosity eps [-], x2=Qwort [hl/h], x3=Turbidity [EBC], *)")
    lines.append("    (*         x4=Plato [degP], x5=Tbed [degC], x6=Rrake [Nm], x7=EnzymeAct [%]       *)")

    # A matrix (8x8)
    # Physically meaningful discrete state transitions for lauter tun:
    A_vals = [
        [0.9850, -12.450,  0.0152,  0.0000,  0.0085,  0.0021,  0.0015,  0.0000],  # dP
        [-0.0018, 0.9620, -0.0008,  0.0000, -0.0005,  0.0001,  0.0024,  0.0000],  # Porosity
        [ 0.1420, 24.800,  0.9450, -0.0120, -0.0250,  0.0350, -0.0080,  0.0000],  # Qwort
        [ 0.0850, -8.200,  0.0450,  0.9250,  0.0180,  0.0000,  0.0550,  0.0000],  # Turbidity
        [-0.0020,  0.0000, -0.0185,  0.0000,  0.9920, -0.0010,  0.0000,  0.0005],  # Plato
        [ 0.0000,  0.0000,  0.0012,  0.0000,  0.0000,  0.9880,  0.0000,  0.0000],  # Tbed
        [ 0.1250, -4.500,  0.0000,  0.0000,  0.0120, -0.0150,  0.9500,  0.0000],  # Rake resistance
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.0285,  0.0000,  0.9985]   # Enzyme activity
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    matA[{i}, {j}] := {A_vals[i][j]:.4f};")
    lines.append("")

    # B matrix (8x3)
    # Inputs: u0=Zrake [mm], u1=Wrake [rpm], u2=Vrunoff [%]
    lines.append("    (* --- Discrete Input Coupling Matrix B (8x3) Initialization --- *)")
    B_vals = [
        [-0.0450, -1.8500,  0.1850],  # dP
        [ 0.0012,  0.0480, -0.0035],  # Porosity
        [ 0.0850,  3.2500,  1.4500],  # Qwort
        [ 0.0150,  1.1200,  0.3500],  # Turbidity
        [ 0.0000,  0.0000, -0.0850],  # Plato
        [ 0.0000,  0.0000,  0.0000],  # Tbed
        [ 0.3500,  8.5000,  0.0000],  # Rake resistance
        [ 0.0000,  0.0000,  0.0000]   # Enzyme activity
    ]
    for i in range(8):
        for j in range(3):
            lines.append(f"    matB[{i}, {j}] := {B_vals[i][j]:.4f};")
    lines.append("")

    # C matrix (4x8)
    # Outputs: y0=dP, y1=Qwort, y2=Turbidity, y3=Plato
    lines.append("    (* --- Discrete Output Measurement Matrix C (4x8) Initialization --- *)")
    C_vals = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000]
    ]
    for i in range(4):
        for j in range(8):
            lines.append(f"    matC[{i}, {j}] := {C_vals[i][j]:.4f};")
    lines.append("")

    # D matrix (4x3)
    lines.append("    (* --- Discrete Feedthrough Matrix D (4x3) Initialization --- *)")
    for i in range(4):
        for j in range(3):
            lines.append(f"    matD[{i}, {j}] := 0.0000;")
    lines.append("")

    # L matrix (8x4)
    # Observer Kalman Gain
    lines.append("    (* --- Observer Kalman Estimator Gain Matrix L (8x4) Initialization --- *)")
    L_vals = [
        [0.2450, 0.0120, 0.0050, 0.0010],
        [-0.0180, 0.0350, -0.0020, 0.0000],
        [0.0250, 0.3850, 0.0150, -0.0080],
        [0.0120, 0.0250, 0.3120, 0.0000],
        [-0.0010, -0.0150, 0.0000, 0.2850],
        [0.0000, 0.0050, 0.0000, 0.0020],
        [0.0450, 0.0180, 0.0120, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0050]
    ]
    for i in range(8):
        for j in range(4):
            lines.append(f"    matL[{i}, {j}] := {L_vals[i][j]:.4f};")
    lines.append("")

    # Initial state vector vecX
    lines.append("    (* --- Initial Cyber-Physical State Vector vecX --- *)")
    init_x = [5.0, 0.440, 0.0, 25.0, 18.5, 76.5, 50.0, 100.0]
    for i in range(8):
        lines.append(f"    vecX[{i}] := {init_x[i]:.4f};")
        lines.append(f"    vecX_Next[{i}] := {init_x[i]:.4f};")
    lines.append("")

    # MPC Weights Q (8), R (3), P (8)
    lines.append("    (* --- Model Predictive Control Quadratic Cost Weights Q, R, P --- *)")
    Q_diag = [3.50, 15.00, 2.80, 4.20, 1.50, 0.10, 0.80, 0.05]
    for i in range(8):
        lines.append(f"    rMPC_Weight_Q[{i}] := {Q_diag[i]:.2f};")
    lines.append("")

    R_diag = [0.45, 1.80, 0.15]
    for j in range(3):
        lines.append(f"    rMPC_Weight_R[{j}] := {R_diag[j]:.2f};")
    lines.append("")

    P_diag = [7.00, 30.00, 5.60, 8.40, 3.00, 0.20, 1.60, 0.10]
    for i in range(8):
        lines.append(f"    rMPC_Weight_P[{i}] := {P_diag[i]:.2f};")
    lines.append("")

    # MPC State & Input Reference Setpoints
    lines.append("    (* --- MPC State and Input Reference Setpoints --- *)")
    ref_x = [22.0, 0.380, 150.0, 8.0, 16.5, 78.0, 120.0, 92.0]
    for i in range(8):
        lines.append(f"    rMPC_StateRef[{i}] := {ref_x[i]:.2f};")
    lines.append("")

    ref_u = [50.0, 1.20, 65.0]
    for j in range(3):
        lines.append(f"    rMPC_InputRef[{j}] := {ref_u[j]:.2f};")
    lines.append("")

    # MPC Trajectories Initialization
    lines.append("    (* --- MPC Predicted State and Control Trajectory Initialization --- *)")
    for k in range(9):
        for i in range(8):
            lines.append(f"    rMPC_StatePred[{k}, {i}] := {ref_x[i]:.2f};")
            lines.append(f"    rMPC_CostateLambda[{k}, {i}] := 0.0;")
    lines.append("")

    for k in range(8):
        for j in range(3):
            lines.append(f"    rMPC_ControlPred[{k}, {j}] := {ref_u[j]:.2f};")
            lines.append(f"    rMPC_GradU[{k}, {j}] := 0.0;")
    lines.append("")

    # SPC Ring Buffer Initialization
    lines.append("    (* --- Statistical Process Control (SPC) Ring Buffer Initialization --- *)")
    for idx in range(32):
        lines.append(f"    arrTurbidityHistory[{idx}] := 8.00;")
        lines.append(f"    arrExtractYieldHistory[{idx}] := 97.50;")
    lines.append("    iSPCSampleIndex := 0;")
    lines.append("    udiSPCSampleInterval_ms := 0;")
    lines.append("    rSPCSum_Turb := 256.00;    (* 32 * 8.00 *)")
    lines.append("    rSPCSumSq_Turb := 2048.00; (* 32 * 64.00 *)")
    lines.append("    rSPCMean_Turb := 8.00;")
    lines.append("    rSPCVar_Turb := 0.04;")
    lines.append("    rSPCStdDev_Turb := 0.20;")
    lines.append("    rSPC_Cpk_Turbidity := 1.67;")
    lines.append("    rSPCSum_Yield := 3120.00;  (* 32 * 97.50 *)")
    lines.append("    rSPCSumSq_Yield := 304200.0; (* 32 * 9506.25 *)")
    lines.append("    rSPCMean_Yield := 97.50;")
    lines.append("    rSPCVar_Yield := 0.09;")
    lines.append("    rSPCStdDev_Yield := 0.30;")
    lines.append("    rSPC_Cpk_ExtractYield := 1.55;")
    lines.append("")

    # Set Cold Start Complete
    lines.append("    (* --- Latch Cold-Start Completed Flag --- *)")
    lines.append("    bColdStartInitialized := TRUE;")
    lines.append("    iCurrentPackML_State := 1; (* Transition to STATE_01_STOPPED_READY *)")
    lines.append("    sPackML_StateName := 'STOPPED_READY';")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_cold_start_init()
    print(f"Generated {len(content)} characters in brew_p1b_init.py")
