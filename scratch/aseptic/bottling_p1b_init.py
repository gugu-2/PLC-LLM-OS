#!/usr/bin/env python3
"""
scratch/aseptic/bottling_p1b_init.py
Generates the First-Scan Cold-Start Initialization block:
Initializes 72 filling valves, 24 capping heads, 8x8 state space matrices A, B, C, D,
Observer gain L, MPC weight matrices Q, R, P, references, and SPC buffers.
"""

def generate_cold_start_init():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* COLD-START FIRST-SCAN INITIALIZATION: 72 FILLING VALVES, 24 CAPPERS & MATRICES          *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("IF NOT bInitialized THEN")
    lines.append("    (* 1. Initialize 72 Rotary Carousel Filling Valve Stations *)")
    for v in range(1, 73):
        ang = (v - 1) * 5.0
        lines.append(f"    aValve_AngleOffset_deg[{v}] := {ang:.2f};")
        lines.append(f"    aValve_DosedVolume_ml[{v}] := 500.000;")
        lines.append(f"    aValve_FlowRate_ml_s[{v}] := 0.000;")
        lines.append(f"    aValve_PiezoOffset_pct[{v}] := 0.000;")
        lines.append(f"    aValve_CycleCount[{v}] := 0;")
        lines.append(f"    aValve_HealthStatus[{v}] := TRUE;")
    lines.append("")

    lines.append("    (* 2. Initialize 24 Rotary Capping Head Spindles *)")
    for c in range(1, 25):
        ang = (c - 1) * 15.0
        lines.append(f"    aCapper_AngleOffset_deg[{c}] := {ang:.2f};")
        lines.append(f"    aCapper_AppliedTorque_Nm[{c}] := 2.500;")
        lines.append(f"    aCapper_TorqueOffset_Nm[{c}] := 0.000;")
        lines.append(f"    aCapper_SlipAngle_deg[{c}] := 0.000;")
        lines.append(f"    aCapper_CycleCount[{c}] := 0;")
        lines.append(f"    aCapper_HealthStatus[{c}] := TRUE;")
    lines.append("")

    lines.append("    (* 3. Initialize 8x8 Discrete State-Space System Matrix A (Ts = 1 ms) *)")
    lines.append("    (* States: [1] V_fill, [2] v_jet, [3] h_liq, [4] P_head, [5] P_iso, [6] L_spore, [7] tau_cap, [8] w_slip *)")
    a_matrix = [
        [0.999800, 0.001000, 0.000000, -0.000050, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.942000, -0.000850, -0.001200, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.002850, 0.001400, 0.988000, -0.000450, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000250, 0.001200, 0.965000, 0.000350, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.985000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.992000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.915000, 0.045000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, -0.025000, 0.885000]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    mA_Matrix[{i+1}, {j+1}] := {a_matrix[i][j]:.6f};")
    lines.append("")

    lines.append("    (* 4. Initialize 8x4 Discrete State-Space Input Coupling Matrix B *)")
    lines.append("    (* Controls: [1] S_valve [%], [2] w_blower [%], [3] m_vhp [g/min], [4] I_cap [A] *)")
    b_matrix = [
        [0.007500, 0.000000, 0.000000, 0.000000],
        [0.058000, 0.000000, 0.000000, 0.000000],
        [0.001200, 0.000000, 0.000000, 0.000000],
        [0.000350, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.045000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.012500, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.185000],
        [0.000000, 0.000000, 0.000000, 0.320000]
    ]
    for i in range(8):
        for m in range(4):
            lines.append(f"    mB_Matrix[{i+1}, {m+1}] := {b_matrix[i][m]:.6f};")
    lines.append("")

    lines.append("    (* 5. Initialize 8x8 Discrete State-Space Output Measurement Matrix C *)")
    for i in range(8):
        for j in range(8):
            val = 1.000000 if i == j else 0.000000
            lines.append(f"    mC_Matrix[{i+1}, {j+1}] := {val:.6f};")
    lines.append("")

    lines.append("    (* 6. Initialize 8x4 Discrete State-Space Direct Feedthrough Matrix D *)")
    for i in range(8):
        for m in range(4):
            lines.append(f"    mD_Matrix[{i+1}, {m+1}] := 0.000000;")
    lines.append("")

    lines.append("    (* 7. Initialize 8x8 Luenberger / Kalman Observer Gain Matrix L *)")
    l_matrix = [
        [0.155000, 0.001200, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.185000, 0.002500, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.005000, 0.002000, 0.145000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000500, 0.001000, 0.125000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.220000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.085000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.195000, 0.012000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.008000, 0.165000]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    mL_ObserverGain[{i+1}, {j+1}] := {l_matrix[i][j]:.6f};")
    lines.append("")

    lines.append("    (* 8. Initialize 8x8 MPC Quadratic State Tracking Weight Matrix Q *)")
    q_diag = [120.0, 15.0, 10.0, 5.0, 45.0, 30.0, 85.0, 12.0]
    for i in range(8):
        for j in range(8):
            if i == j:
                lines.append(f"    mQ_StateWeight[{i+1}, {j+1}] := {q_diag[i]:.4f};")
            elif (i, j) in [(0, 2), (2, 0), (1, 3), (3, 1), (6, 7), (7, 6)]:
                lines.append(f"    mQ_StateWeight[{i+1}, {j+1}] := 1.5000;")
            else:
                lines.append(f"    mQ_StateWeight[{i+1}, {j+1}] := 0.0000;")
    lines.append("")

    lines.append("    (* 9. Initialize 4x4 MPC Actuator Control Effort Weight Matrix R *)")
    r_diag = [2.50, 1.80, 1.20, 3.00]
    for m in range(4):
        for l in range(4):
            val = r_diag[m] if m == l else 0.0
            lines.append(f"    mR_ActuatorWeight[{m+1}, {l+1}] := {val:.4f};")
    lines.append("")

    lines.append("    (* 10. Initialize 8x8 MPC Terminal State Weight Matrix P *)")
    for i in range(8):
        for j in range(8):
            if i == j:
                lines.append(f"    mP_TerminalWeight[{i+1}, {j+1}] := {q_diag[i] * 5.0:.4f};")
            else:
                lines.append(f"    mP_TerminalWeight[{i+1}, {j+1}] := 0.0000;")
    lines.append("")

    lines.append("    (* 11. Initialize Cyber-Physical Reference Trajectories *)")
    lines.append("    aX_Reference[1] := 500.00; (* Target volume 500.0 ml *)")
    lines.append("    aX_Reference[2] := 0.00;   (* Target velocity at shutoff 0.0 m/s *)")
    lines.append("    aX_Reference[3] := 165.00; (* Target fill height 165.0 mm *)")
    lines.append("    aX_Reference[4] := 0.00;   (* Atmospheric gauge headspace 0.0 mbar *)")
    lines.append("    aX_Reference[5] := 45.00;  (* Sterile isolator positive overpressure 45.0 Pa *)")
    lines.append("    aX_Reference[6] := 6.00;   (* Weibull microbial log-6 spore kill target *)")
    lines.append("    aX_Reference[7] := 2.50;   (* Applied capping torque target 2.50 Nm *)")
    lines.append("    aX_Reference[8] := 0.00;   (* Final capping slip velocity 0.0 rad/s *)")
    lines.append("")
    lines.append("    aU_Reference[1] := 0.00;   (* Valve closed at finish *)")
    lines.append("    aU_Reference[2] := 65.00;  (* Nominal HEPA blower speed 65% *)")
    lines.append("    aU_Reference[3] := 0.00;   (* VHP pump idle during filling *)")
    lines.append("    aU_Reference[4] := 4.50;   (* Nominal servo tightening current 4.5 A *)")
    lines.append("")

    lines.append("    (* 12. Initialize Rolling SPC Circular Buffers *)")
    for k in range(1, 101):
        lines.append(f"    aDosingHistory[{k}] := 500.000;")
        lines.append(f"    aTorqueHistory[{k}] := 2.500;")
    lines.append("    rDosing_Sum := 50000.0;")
    lines.append("    rDosing_SumSquares := 0.0;")
    lines.append("    rTorque_Sum := 250.0;")
    lines.append("    rTorque_SumSquares := 0.0;")
    lines.append("    nSPC_TotalSamplesAccumulated := 100;")
    lines.append("")
    lines.append("    bInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    res = generate_cold_start_init()
    print(f"Cold Start Init character count: {len(res):,} chars | {len(res.splitlines())} lines")
