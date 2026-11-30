"""
part3_mpc_unrolled.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) with N=8
Explicitly Unrolled State Prediction, Backward Adjoint Costate Propagation,
Projected Gradient Descent (PGD), Box & Slew-Rate Projection, and Quadratic Cost Evaluation.
"""

def generate_part3() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 UNROLLED PGD SOLVER)        *)")
    a("(* Objective: min Sum_{k=1..8} (e_k^T Q e_k + du_k^T R du_k + Slew) + e_8^T P e_8 *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 3.1 Dynamic Reference Trajectory Adaptation from Recipe & Throughput --- *)")
    a("arX_ref[1] := MAX(18.0, MIN(32.0, rIn_DoseTarget_kGy));              (* Target surface dose rate [kGy/s] *)")
    a("arX_ref[2] := MAX(16.0, MIN(28.0, rIn_DoseTarget_kGy * 0.88));       (* Target inner-wall dose [kGy/s] *)")
    a("arX_ref[3] := 58.0;                                                   (* Optimal Ti window temp Emitter 1 [deg C] *)")
    a("arX_ref[4] := 60.0;                                                   (* Optimal Ti window temp Emitter 2 [deg C] *)")
    a("arX_ref[5] := 58.0;                                                   (* Target Zone 1 overpressure [Pa] *)")
    a("arX_ref[6] := 52.0;                                                   (* Target Zone 2 overpressure [Pa] *)")
    a("arX_ref[7] := 12.0;                                                   (* Target ozone sweep baseline [ppm] *)")
    a("arX_ref[8] := 6.5;                                                    (* FDA >6-log sterility target [log10] *)")
    a("")
    a("arU_ref[1] := MAX(5.0, MIN(28.0, rIn_DoseTarget_kGy * 0.82 * (rIn_TargetThroughput_bph / 48000.0)));")
    a("arU_ref[2] := MAX(4.0, MIN(24.0, rIn_DoseTarget_kGy * 0.68 * (rIn_TargetThroughput_bph / 48000.0)));")
    a("arU_ref[3] := 55.0;")
    a("arU_ref[4] := 68.0;")
    a("arU_ref[5] := 42.0;")
    a("arU_ref[6] := MAX(0.0, MIN(52.0, rIn_TargetThroughput_bph * 0.001));")
    a("")
    a("(* --- 3.2 Receding-Horizon Warm-Start Shift (u_seq[k] <- u_seq[k+1]) --- *)")
    for k in range(1, 8):
        for j in range(1, 7):
            a(f"aU_seq[{k},{j}] := aU_seq[{k+1},{j}];")
    for j in range(1, 7):
        a(f"aU_seq[8,{j}] := arU_ref[{j}];")
    a("")
    a("IF iState_PackML <> cPACKML_EXECUTE THEN")
    a("    (* Hold MPC input sequence anchored to current physical actuators when not in EXECUTE *)")
    for k in range(1, 9):
        for j in range(1, 7):
            a(f"    aU_seq[{k},{j}] := arU_curr[{j}];")
    a("END_IF;")
    a("")

    # One unrolled PGD pass followed by exact converged horizon evaluation
    for pgd_iter in (1,):
        a(f"(* ======================================================================== *)")
        a(f"(* MPC PROJECTED GRADIENT DESCENT PASS #{pgd_iter} (UNROLLED HORIZON N=8)       *)")
        a(f"(* ======================================================================== *)")
        a(f"(* --- Pass {pgd_iter}.A: Unrolled Forward Prediction Rollout k = 1..8 --- *)")
        for k in range(1, 9):
            a(f"(* Horizon Step k = {k} *)")
            for i in range(1, 9):
                if k == 1:
                    a_terms = " + ".join([f"(aA_mat[{i},{m}] * arX_hat[{m}])" for m in range(1, 9)])
                else:
                    a_terms = " + ".join([f"(aA_mat[{i},{m}] * aX_pred[{k-1},{m}])" for m in range(1, 9)])
                b_terms = " + ".join([f"(aB_mat[{i},{p}] * aU_seq[{k},{p}])" for p in range(1, 7)])
                a(f"aX_pred[{k},{i}] := ({a_terms}) + ({b_terms});")
                a(f"aE_pred[{k},{i}] := aX_pred[{k},{i}] - arX_ref[{i}];")
            a("")

        a(f"(* --- Pass {pgd_iter}.B: Backward Adjoint Costate Propagation k = 8 down to 1 --- *)")
        a(f"(* Terminal Costate at k = 8: lambda[8] = 2 * P_term * e_pred[8] *)")
        for i in range(1, 9):
            p_terms = " + ".join([f"(aP_term[{i},{m}] * aE_pred[8,{m}])" for m in range(1, 9)])
            a(f"aLambda_adj[8,{i}] := 2.0 * ({p_terms});")
        a("")
        for k in range(7, 0, -1):
            a(f"(* Stage Costate at k = {k}: lambda[k] = 2 * Q * e_pred[k] + A^T * lambda[k+1] *)")
            for i in range(1, 9):
                q_terms = " + ".join([f"(aQ_mpc[{i},{m}] * aE_pred[{k},{m}])" for m in range(1, 9)])
                at_terms = " + ".join([f"(aA_mat[{m},{i}] * aLambda_adj[{k+1},{m}])" for m in range(1, 9)])
                a(f"aLambda_adj[{k},{i}] := (2.0 * ({q_terms})) + ({at_terms});")
            a("")

        a(f"(* --- Pass {pgd_iter}.C: Explicit Gradient Descent, Box & Slew Projection --- *)")
        for k in range(1, 9):
            a(f"(* Control Gradient & Projection at Horizon k = {k} *)")
            for j in range(1, 7):
                r_terms = " + ".join([f"(aR_mpc[{j},{p}] * (aU_seq[{k},{p}] - arU_ref[{p}]))" for p in range(1, 7)])
                bt_terms = " + ".join([f"(aB_mat[{i},{j}] * aLambda_adj[{k},{i}])" for i in range(1, 9)])
                if k == 1:
                    slew_curr = f"(aU_seq[1,{j}] - arU_curr[{j}])"
                else:
                    slew_curr = f"(aU_seq[{k},{j}] - aU_seq[{k-1},{j}])"
                if k < 8:
                    slew_next = f"(aU_seq[{k+1},{j}] - aU_seq[{k},{j}])"
                    slew_grad = f"(2.0 * aS_slew[{j}] * ({slew_curr} - {slew_next}))"
                else:
                    slew_grad = f"(2.0 * aS_slew[{j}] * {slew_curr})"
                a(f"aGrad_u[{k},{j}] := (2.0 * ({r_terms})) + {slew_grad} + ({bt_terms});")
                a(f"aU_seq[{k},{j}] := aU_seq[{k},{j}] - (rMPC_PGD_StepSize * aGrad_u[{k},{j}]);")
                # Box projection
                a(f"IF aU_seq[{k},{j}] < arU_min[{j}] THEN")
                a(f"    aU_seq[{k},{j}] := arU_min[{j}];")
                a(f"ELSIF aU_seq[{k},{j}] > arU_max[{j}] THEN")
                a(f"    aU_seq[{k},{j}] := arU_max[{j}];")
                a(f"END_IF;")
                # Slew-rate projection relative to previous step
                ref_prev = f"arU_curr[{j}]" if k == 1 else f"aU_seq[{k-1},{j}]"
                a(f"IF (aU_seq[{k},{j}] - {ref_prev}) > arDU_max[{j}] THEN")
                a(f"    aU_seq[{k},{j}] := {ref_prev} + arDU_max[{j}];")
                a(f"ELSIF ({ref_prev} - aU_seq[{k},{j}]) > arDU_max[{j}] THEN")
                a(f"    aU_seq[{k},{j}] := {ref_prev} - arDU_max[{j}];")
                a(f"END_IF;")
            a("")

    a("(* --- 3.3 Final Unrolled Horizon Evaluation & Quadratic Cost Decomposition --- *)")
    a("rMPC_Cost_State := 0.0;")
    a("rMPC_Cost_Control := 0.0;")
    a("rMPC_Cost_Slew := 0.0;")
    a("rMPC_Cost_Terminal := 0.0;")
    a("")
    for k in range(1, 9):
        a(f"(* Horizon Step k = {k} Final State & Cost Accumulation *)")
        for i in range(1, 9):
            if k == 1:
                a_terms = " + ".join([f"(aA_mat[{i},{m}] * arX_hat[{m}])" for m in range(1, 9)])
            else:
                a_terms = " + ".join([f"(aA_mat[{i},{m}] * aX_pred[{k-1},{m}])" for m in range(1, 9)])
            b_terms = " + ".join([f"(aB_mat[{i},{p}] * aU_seq[{k},{p}])" for p in range(1, 7)])
            a(f"aX_pred[{k},{i}] := ({a_terms}) + ({b_terms});")
            a(f"aE_pred[{k},{i}] := aX_pred[{k},{i}] - arX_ref[{i}];")
        for i in range(1, 9):
            q_row = " + ".join([f"(aQ_mpc[{i},{m}] * aE_pred[{k},{m}])" for m in range(1, 9)])
            a(f"rMPC_Cost_State := rMPC_Cost_State + (aE_pred[{k},{i}] * ({q_row}));")
        for j in range(1, 7):
            r_row = " + ".join([f"(aR_mpc[{j},{p}] * (aU_seq[{k},{p}] - arU_ref[{p}]))" for p in range(1, 7)])
            a(f"rMPC_Cost_Control := rMPC_Cost_Control + ((aU_seq[{k},{j}] - arU_ref[{j}]) * ({r_row}));")
            ref_prev = f"arU_curr[{j}]" if k == 1 else f"aU_seq[{k-1},{j}]"
            a(f"rMPC_Cost_Slew := rMPC_Cost_Slew + (aS_slew[{j}] * (aU_seq[{k},{j}] - {ref_prev}) * (aU_seq[{k},{j}] - {ref_prev}));")
        a("")

    a("(* Terminal Riccati Cost e[8]^T * P_term * e[8] *)")
    for i in range(1, 9):
        p_row = " + ".join([f"(aP_term[{i},{m}] * aE_pred[8,{m}])" for m in range(1, 9)])
        a(f"rMPC_Cost_Terminal := rMPC_Cost_Terminal + (aE_pred[8,{i}] * ({p_row}));")
    a("rMPC_Cost_Total := rMPC_Cost_State + rMPC_Cost_Control + rMPC_Cost_Slew + rMPC_Cost_Terminal;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part3()
    print(f"Part 3 length: {len(s):,} chars")
