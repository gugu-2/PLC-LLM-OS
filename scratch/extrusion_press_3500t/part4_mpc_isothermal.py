# part4_mpc_isothermal.py
"""
Generates Part 4 of FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam:
- Phase 3: Receding-Horizon Model Predictive Control (N=8, nx=8, nu=6)
  for Dynamic Isothermal Extrusion Ram Speed & Thermal Balance.
- Warm-start horizon shift, reference trajectory generation, 3 explicitly
  unrolled Projected Gradient Descent (PGD) passes (Forward rollout,
  Quadratic cost evaluation, Reverse-time adjoint backpropagation,
  Box & Slew-rate projection).
"""

def build_part4(num_pgd_iters: int = 3) -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC (N=8, nx=8, nu=6) ISOTHERMAL RAM OPTIMIZER   *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 3.1 Dynamic State Reference Vector x_ref[1..8] --- *)")
    a("x_ref[1] := rParam_ButtTarget_mm;")
    a("x_ref[2] := rSP_RamSpeedBase_mm_s;")
    a("x_ref[3] := rSP_MaxRamPressure_bar * 0.82;")
    a("x_ref[4] := rSP_ExitTemp_degC - 18.0;")
    a("x_ref[5] := rSP_ExitTemp_degC;")
    a("x_ref[6] := 0.5 * (rSP_ContainerZone1_degC + rSP_ContainerZone2_degC);")
    a("x_ref[7] := 0.5 * (rSP_ContainerZone3_degC + rSP_ContainerZone4_degC);")
    a("x_ref[8] := rVal_AdiabaticHeat_kW;")
    a("")

    a("(* --- 3.2 Warm-Start Control Horizon Shift (k <- k+1) --- *)")
    a("IF bMode_IsothermalMPC AND (iPackML_State = 6) AND (iExec_SubState = 60) THEN")
    for k in range(0, 7):
        for j in range(1, 7):
            a(f"    u_mpc_k{k}_u{j} := u_mpc_k{k+1}_u{j};")
    for j in range(1, 7):
        a(f"    u_mpc_k7_u{j} := u_mpc_k6_u{j};")
    a("ELSE")
    a("    (* Seed Horizon with Current Applied Steady-State Control Vector *)")
    for k in range(0, 8):
        for j in range(1, 7):
            a(f"    u_mpc_k{k}_u{j} := u_curr[{j}];")
    a("END_IF;")
    a("")

    a("IF bMode_IsothermalMPC AND (iPackML_State = 6) AND (iExec_SubState = 60) THEN")
    for it in range(1, num_pgd_iters + 1):
        a(f"    (* ------------------------------------------------------------------------ *)")
        a(f"    (* MPC PGD ITERATION {it} OF {num_pgd_iters}: FORWARD ROLLOUT, COST, ADJOINT & PROJECTION    *)")
        a(f"    (* ------------------------------------------------------------------------ *)")
        a(f"    (* Step {it}.1: Unrolled Forward Prediction Rollout k = 1 .. 8 *)")
        for k in range(1, 9):
            for i in range(1, 9):
                if k == 1:
                    ax_terms = " + ".join([f"(A_mat[{i}, {m}] * x_hat[{m}])" for m in range(1, 9)])
                else:
                    ax_terms = " + ".join([f"(A_mat[{i}, {m}] * x_mpc_k{k-1}_x{m})" for m in range(1, 9)])
                bu_terms = " + ".join([f"(B_mat[{i}, {n}] * u_mpc_k{k-1}_u{n})" for n in range(1, 7)])
                a(f"    x_mpc_k{k}_x{i} := {ax_terms} + {bu_terms};")
        a("")

        a(f"    (* Step {it}.2: Reverse-Time Adjoint (Costate) Backpropagation k = 8 down to 1 *)")
        for i in range(1, 9):
            a(f"    lam_k8_x{i} := 2.0 * P_mpc[{i}] * (x_mpc_k8_x{i} - x_ref[{i}]);")
        for k in range(7, 0, -1):
            for i in range(1, 9):
                at_lam = " + ".join([f"(A_mat[{m}, {i}] * lam_k{k+1}_x{m})" for m in range(1, 9)])
                a(f"    lam_k{k}_x{i} := 2.0 * Q_mpc[{i}] * (x_mpc_k{k}_x{i} - x_ref[{i}]) + {at_lam};")
        a("")

        a(f"    (* Step {it}.3: Control Gradient Assembly, PGD Update, Box & Slew Projection *)")
        a(f"    rMPC_GradNorm := 0.0;")
        for k in range(0, 8):
            for j in range(1, 7):
                bt_lam = " + ".join([f"(B_mat[{m}, {j}] * lam_k{k+1}_x{m})" for m in range(1, 9)])
                if k == 0:
                    slew_prev = f"2.0 * S_mpc[{j}] * (u_mpc_k0_u{j} - u_curr[{j}])"
                else:
                    slew_prev = f"2.0 * S_mpc[{j}] * (u_mpc_k{k}_u{j} - u_mpc_k{k-1}_u{j})"
                if k < 7:
                    slew_next = f" - 2.0 * S_mpc[{j}] * (u_mpc_k{k+1}_u{j} - u_mpc_k{k}_u{j})"
                else:
                    slew_next = ""
                a(f"    g_mpc_k{k}_u{j} := (2.0 * R_mpc[{j}] * u_mpc_k{k}_u{j}) + ({slew_prev}){slew_next} + {bt_lam};")
                a(f"    rMPC_GradNorm := rMPC_GradNorm + (g_mpc_k{k}_u{j} * g_mpc_k{k}_u{j});")
                a(f"    u_mpc_k{k}_u{j} := u_mpc_k{k}_u{j} - (rMPC_PGD_Alpha * g_mpc_k{k}_u{j});")
                # Box bounds
                a(f"    IF u_mpc_k{k}_u{j} < u_min[{j}] THEN u_mpc_k{k}_u{j} := u_min[{j}]; ELSIF u_mpc_k{k}_u{j} > u_max[{j}] THEN u_mpc_k{k}_u{j} := u_max[{j}]; END_IF;")
                # Slew bounds relative to previous step
                ref_u = f"u_curr[{j}]" if k == 0 else f"u_mpc_k{k-1}_u{j}"
                a(f"    IF (u_mpc_k{k}_u{j} - {ref_u}) > du_max[{j}] THEN u_mpc_k{k}_u{j} := {ref_u} + du_max[{j}]; ELSIF (u_mpc_k{k}_u{j} - {ref_u}) < (-du_max[{j}]) THEN u_mpc_k{k}_u{j} := {ref_u} - du_max[{j}]; END_IF;")
        a("")

    a("    (* --- 3.3 Final Unrolled Quadratic Cost Evaluation J --- *)")
    a("    rMPC_CostTotal := 0.0;")
    for k in range(1, 8):
        for i in range(1, 9):
            a(f"    rMPC_CostTotal := rMPC_CostTotal + Q_mpc[{i}] * (x_mpc_k{k}_x{i} - x_ref[{i}]) * (x_mpc_k{k}_x{i} - x_ref[{i}]);")
    for i in range(1, 9):
        a(f"    rMPC_CostTotal := rMPC_CostTotal + P_mpc[{i}] * (x_mpc_k8_x{i} - x_ref[{i}]) * (x_mpc_k8_x{i} - x_ref[{i}]);")
    for k in range(0, 8):
        for j in range(1, 7):
            ref_u = f"u_curr[{j}]" if k == 0 else f"u_mpc_k{k-1}_u{j}"
            a(f"    rMPC_CostTotal := rMPC_CostTotal + R_mpc[{j}] * u_mpc_k{k}_u{j} * u_mpc_k{k}_u{j} + S_mpc[{j}] * (u_mpc_k{k}_u{j} - {ref_u}) * (u_mpc_k{k}_u{j} - {ref_u});")
    a("    rVal_MPC_CostJ := rMPC_CostTotal;")
    a("    bMPC_Feasible := (rMPC_CostTotal < 1.0E8) AND (rVal_MainPressVoted_bar <= rSP_MaxRamPressure_bar);")
    a("ELSE")
    a("    rVal_MPC_CostJ := 0.0;")
    a("    rMPC_GradNorm := 0.0;")
    a("    bMPC_Feasible := TRUE;")
    a("END_IF;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    txt = build_part4(num_pgd_iters=3)
    print(f"Part 4 generated: {len(txt):,} chars, {len(txt.splitlines())} lines")
