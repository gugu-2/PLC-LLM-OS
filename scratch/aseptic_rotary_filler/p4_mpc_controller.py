"""
Phase 3: Receding-Horizon Model Predictive Control (N = 8)
Unrolled Projected Gradient Descent (PGD) with quadratic cost Q [8x8], R [6x6], P_term [8x8],
adjoint co-state backpropagation, box constraints, slew limits, and actuator mapping.
"""

def generate_mpc_controller() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & ACTUATOR SLEW LIMITS *)")
    lines.append("(* ============================================================================ *)")
    lines.append("(* --- 3.1 Initialize MPC Weighting Matrices Q [8x8], R [6x6], P_term [8x8] --- *)")
    lines.append("IF bSysFirstScan THEN")
    Q_diag = [25.0, 15.0, 40.0, 30.0, 35.0, 28.0, 18.0, 10.0]
    R_diag = [0.12, 0.20, 0.15, 0.25, 0.18, 0.10]
    P_diag = [42.0, 24.0, 68.0, 52.0, 60.0, 48.0, 30.0, 16.0]

    for i in range(8):
        for j in range(8):
            val = Q_diag[i] if i == j else 0.0
            lines.append(f"    Q_mpc[{i+1}, {j+1}] := {val:.4f};")
    lines.append("")
    for i in range(6):
        for j in range(6):
            val = R_diag[i] if i == j else 0.0
            lines.append(f"    R_mpc[{i+1}, {j+1}] := {val:.4f};")
    lines.append("")
    for i in range(8):
        for j in range(8):
            val = P_diag[i] if i == j else 0.0
            lines.append(f"    P_term[{i+1}, {j+1}] := {val:.4f};")
    lines.append("")

    lines.append("    (* Cross-coupling penalties for aseptic pressure, dosing & rigidification *)")
    lines.append("    Q_mpc[1, 3] := 2.5000; Q_mpc[3, 1] := 2.5000;")
    lines.append("    Q_mpc[4, 5] := 3.2000; Q_mpc[5, 4] := 3.2000;")
    lines.append("    Q_mpc[5, 6] := 4.8000; Q_mpc[6, 5] := 4.8000;")
    lines.append("    P_term[1, 3] := 4.0000; P_term[3, 1] := 4.0000;")
    lines.append("    P_term[4, 5] := 5.2000; P_term[5, 4] := 5.2000;")
    lines.append("    P_term[5, 6] := 7.5000; P_term[6, 5] := 7.5000;")
    lines.append("")

    lines.append("    (* Actuator physical saturation bounds & slew rate limits per 1 ms scan *)")
    lines.append("    u_min_lim[1] := 0.0;    u_max_lim[1] := 100.0; du_slew_lim[1] := 3.0;  (* Product valve [%] *)")
    lines.append("    u_min_lim[2] := 0.0;    u_max_lim[2] := 100.0; du_slew_lim[2] := 2.5;  (* Chiller trim [%] *)")
    lines.append("    u_min_lim[3] := -15.0;  u_max_lim[3] := 15.0;  du_slew_lim[3] := 0.8;  (* Global fill offset [ms] *)")
    lines.append("    u_min_lim[4] := 5.0;    u_max_lim[4] := 45.0;  du_slew_lim[4] := 1.2;  (* LN2 pulse duration [ms] *)")
    lines.append("    u_min_lim[5] := 0.0;    u_max_lim[5] := 100.0; du_slew_lim[5] := 2.0;  (* LN2 pressure reg [%] *)")
    lines.append("    u_min_lim[6] := 20.0;   u_max_lim[6] := 100.0; du_slew_lim[6] := 1.5;  (* Isolator blower [%] *)")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- 3.2 Build Target Reference Trajectory x_ref_ss[1..8] & Horizon Arrays --- *)")
    lines.append("x_ref_ss[1] := rSpTankPressure_bar;        (* Target aseptic tank pressure [bar] *)")
    lines.append("x_ref_ss[2] := rSpTankTemp_degC;            (* Target product temperature [deg C] *)")
    lines.append("x_ref_ss[3] := 0.0;                         (* Zero liquid fill volume error [mL] *)")
    lines.append("x_ref_ss[4] := rSpLN2HeaderPress_bar;       (* Target LN2 header pressure [bar] *)")
    lines.append("x_ref_ss[5] := rSpLN2DoseMass_mg;           (* Target cryogenic dose mass [mg] *)")
    lines.append("x_ref_ss[6] := rSpHeadspacePress_bar;       (* Target bottle rigidification [bar] *)")
    lines.append("x_ref_ss[7] := rSpIsolatorDiffPress_Pa;     (* Target isolator overpressure [Pa] *)")
    lines.append("x_ref_ss[8] := 0.0;                         (* Sterility rate base offset *)")
    lines.append("")

    for k in range(9):
        for i in range(1, 9):
            lines.append(f"x_ref_hor[{k}, {i}] := x_ref_ss[{i}];")
    lines.append("")

    for k in range(8):
        lines.append(f"u_ref_hor[{k}, 1] := LIMIT(10.0, rSpTankPressure_bar * 24.5, 85.0);")
        lines.append(f"u_ref_hor[{k}, 2] := LIMIT(5.0, (25.0 - rSpTankTemp_degC) * 3.2, 75.0);")
        lines.append(f"u_ref_hor[{k}, 3] := 0.0;")
        lines.append(f"u_ref_hor[{k}, 4] := rSpLN2PulseDuration_ms;")
        lines.append(f"u_ref_hor[{k}, 5] := LIMIT(15.0, rSpLN2HeaderPress_bar * 52.0, 85.0);")
        lines.append(f"u_ref_hor[{k}, 6] := LIMIT(40.0, rSpIsolatorDiffPress_Pa * 1.45, 90.0);")
    lines.append("")

    lines.append("(* --- 3.3 Execute Unrolled N=8 Receding-Horizon MPC Optimization --- *)")
    lines.append("IF bCmdMPCEnable AND (NOT bSIF_SafetyFault) AND bOutSIF_STO_Healthy AND ((ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 7) OR (ePackMLState = 10)) THEN")
    lines.append("    (* Warm-start shift control sequence u_seq[0..7] from previous scan *)")
    for k in range(7):
        for m in range(1, 7):
            lines.append(f"    u_seq[{k}, {m}] := u_seq[{k+1}, {m}];")
    for m in range(1, 7):
        lines.append(f"    u_seq[7, {m}] := u_seq[6, {m}];")
    lines.append("")

    lines.append("    (* Load current observer state into horizon node k=0 *)")
    for i in range(1, 9):
        lines.append(f"    x_horizon[0, {i}] := x_state[{i}];")
    lines.append("")

    lines.append("    (* === Pass 1: Forward Prediction Rollout (k=0..7) === *)")
    for k in range(8):
        for i in range(1, 9):
            a_terms = " + ".join([f"(A_mat[{i}, {j}] * x_horizon[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(B_mat[{i}, {m}] * u_seq[{k}, {m}])" for m in range(1, 7)])
            lines.append(f"    x_horizon[{k+1}, {i}] := {a_terms} + {b_terms};")
    lines.append("")

    lines.append("    (* === Terminal Adjoint Co-State lambda_adj[8, 1..8] = P_term * (x[8] - xref[8]) === *)")
    for i in range(1, 9):
        p_terms = " + ".join([f"(P_term[{i}, {j}] * (x_horizon[8, {j}] - x_ref_hor[8, {j}]))" for j in range(1, 9)])
        lines.append(f"    lambda_adj[8, {i}] := {p_terms};")
    lines.append("")

    lines.append("    (* === Backward Co-State Propagation (k=7..0), Gradient & Projected Gradient Update === *)")
    for k in range(7, -1, -1):
        for i in range(1, 9):
            q_terms = " + ".join([f"(Q_mpc[{i}, {j}] * (x_horizon[{k}, {j}] - x_ref_hor[{k}, {j}]))" for j in range(1, 9)])
            at_terms = " + ".join([f"(A_mat[{j}, {i}] * lambda_adj[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"    lambda_adj[{k}, {i}] := {q_terms} + {at_terms};")
        for m in range(1, 7):
            bt_terms = " + ".join([f"(B_mat[{j}, {m}] * lambda_adj[{k+1}, {j}])" for j in range(1, 9)])
            r_terms = " + ".join([f"(R_mpc[{m}, {n}] * (u_seq[{k}, {n}] - u_ref_hor[{k}, {n}]))" for n in range(1, 7)])
            lines.append(f"    grad_u[{k}, {m}] := {bt_terms} + {r_terms};")
            lines.append(f"    u_seq[{k}, {m}] := LIMIT(u_min_lim[{m}], u_seq[{k}, {m}] - (rMPC_StepSize * grad_u[{k}, {m}]), u_max_lim[{m}]);")
    lines.append("")

    lines.append("    (* === Pass 2: Forward Re-Evaluation After Gradient Step & Horizon Slew Projection === *)")
    for k in range(8):
        if k > 0:
            for m in range(1, 7):
                lines.append(f"    rTempA := LIMIT(-du_slew_lim[{m}], u_seq[{k}, {m}] - u_seq[{k-1}, {m}], du_slew_lim[{m}]);")
                lines.append(f"    u_seq[{k}, {m}] := LIMIT(u_min_lim[{m}], u_seq[{k-1}, {m}] + rTempA, u_max_lim[{m}]);")
        for i in range(1, 9):
            a_terms = " + ".join([f"(A_mat[{i}, {j}] * x_horizon[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(B_mat[{i}, {m}] * u_seq[{k}, {m}])" for m in range(1, 7)])
            lines.append(f"    x_horizon[{k+1}, {i}] := {a_terms} + {b_terms};")
    lines.append("")

    lines.append("    (* === Evaluate Final N=8 Quadratic Cost J & Gradient Norm === *)")
    lines.append("    rMPC_CostTotal := 0.0;")
    lines.append("    rMPC_GradNorm := 0.0;")
    for k in range(8):
        q_cost = " + ".join([f"(Q_mpc[{i}, {i}] * (x_horizon[{k}, {i}] - x_ref_hor[{k}, {i}]) * (x_horizon[{k}, {i}] - x_ref_hor[{k}, {i}]))" for i in range(1, 9)])
        r_cost = " + ".join([f"(R_mpc[{m}, {m}] * (u_seq[{k}, {m}] - u_ref_hor[{k}, {m}]) * (u_seq[{k}, {m}] - u_ref_hor[{k}, {m}]))" for m in range(1, 7)])
        g_norm = " + ".join([f"(grad_u[{k}, {m}] * grad_u[{k}, {m}])" for m in range(1, 7)])
        lines.append(f"    rMPC_CostTotal := rMPC_CostTotal + {q_cost} + {r_cost};")
        lines.append(f"    rMPC_GradNorm := rMPC_GradNorm + {g_norm};")
    p_cost = " + ".join([f"(P_term[{i}, {i}] * (x_horizon[8, {i}] - x_ref_hor[8, {i}]) * (x_horizon[8, {i}] - x_ref_hor[8, {i}]))" for i in range(1, 9)])
    lines.append(f"    rMPC_CostTotal := rMPC_CostTotal + {p_cost};")
    lines.append("    rMPC_GradNorm := SQRT(MAX(0.0, rMPC_GradNorm));")
    lines.append("")

    lines.append("    (* === Apply Slew-Rate Clamping to First Optimal Move u_seq[0, 1..6] === *)")
    for m in range(1, 7):
        lines.append(f"    u_prev[{m}] := u_curr[{m}];")
        lines.append(f"    rTempA := LIMIT(-du_slew_lim[{m}], u_seq[0, {m}] - u_prev[{m}], du_slew_lim[{m}]);")
        lines.append(f"    u_curr[{m}] := LIMIT(u_min_lim[{m}], u_prev[{m}] + rTempA, u_max_lim[{m}]);")
    lines.append("ELSE")
    lines.append("    (* Bumpless Fallback Classical PID & Safe Holding *)")
    for m in range(1, 7):
        lines.append(f"    u_prev[{m}] := u_curr[{m}];")
    lines.append("    IF (ePackMLState = 6) OR (ePackMLState = 5) THEN")
    lines.append("        u_curr[1] := LIMIT(u_min_lim[1], 42.0 * (rSpTankPressure_bar - rTMR_TankPress_Voted) + 50.0, u_max_lim[1]);")
    lines.append("        u_curr[2] := LIMIT(u_min_lim[2], 12.0 * (rTMR_TankTemp_Voted - rSpTankTemp_degC) + 35.0, u_max_lim[2]);")
    lines.append("        u_curr[3] := LIMIT(u_min_lim[3], -0.85 * x_state[3], u_max_lim[3]);")
    lines.append("        u_curr[4] := LIMIT(u_min_lim[4], rSpLN2PulseDuration_ms + 2.5 * (rSpHeadspacePress_bar - rTMR_PostCapHeadspace_Voted), u_max_lim[4]);")
    lines.append("        u_curr[5] := LIMIT(u_min_lim[5], 38.0 * (rSpLN2HeaderPress_bar - rTMR_LN2HeaderPress_Voted) + 45.0, u_max_lim[5]);")
    lines.append("        u_curr[6] := LIMIT(u_min_lim[6], 1.25 * (rSpIsolatorDiffPress_Pa - rTMR_IsolatorPress_Voted) + 65.0, u_max_lim[6]);")
    lines.append("    ELSE")
    for m in range(1, 7):
        lines.append(f"        u_curr[{m}] := 0.0;")
    lines.append("    END_IF;")
    for k in range(8):
        for m in range(1, 7):
            lines.append(f"    u_seq[{k}, {m}] := u_curr[{m}];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- 3.4 Map Optimal Control Vector u_curr[1..6] to Physical Actuator Demands --- *)")
    lines.append("rOutProductModulatingValve_pct := u_curr[1];")
    lines.append("rOutProductChillerTrim_pct     := u_curr[2];")
    lines.append("rOutLN2PulseWidth_ms           := u_curr[4];")
    lines.append("rOutLN2CryoPressureReg_pct     := u_curr[5];")
    lines.append("rOutIsolatorBlowerSpeed_pct    := u_curr[6];")
    lines.append("")
    lines.append("(* Dynamic phase offset adjustment based on turret line speed *)")
    lines.append("rOutLN2DosingPhase_deg := 12.5 + (0.00015 * rRampSpeedTarget_bph);")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    t = generate_mpc_controller()
    print(f"p4_mpc_controller chars: {len(t):,}")
