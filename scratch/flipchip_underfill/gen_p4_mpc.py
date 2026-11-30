"""
gen_p4_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (N=8 Horizon)
with explicitly unrolled Projected Gradient Descent (PGD), forward 8x8 state
rollout, quadratic cost Q/R/R_Slew/P, backward adjoint costate propagation,
box constraints, slew-rate clamping, and bumpless manual/auto tracking.
"""

def generate_p4_mpc(num_pgd_iters: int = 2) -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 HORIZON)                   *)")
    a("(*          EXPLICIT UNROLLED PROJECTED GRADIENT DESCENT (PGD)                *)")
    a("(*          WITH ANALYTICAL ADJOINT BACKPROPAGATION & SLEW LIMITS             *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* Step 3.1: Build N=8 receding reference trajectory x_Ref[1..8, 1..8] *)")
    a("FOR iKdx := 1 TO 8 DO")
    a("    x_Ref[iKdx, 1] := rRecipeFlyHeight_um + rCmdZFlyHeightOffset_um; (* Target fly-height [um] *)")
    a("    x_Ref[iKdx, 2] := 0.0;                                          (* Target steady Z velocity [mm/s] *)")
    a("    IF (iDispenseSubState >= 10) AND (iDispenseSubState <= 12) THEN")
    a("        x_Ref[iKdx, 3] := rRecipeTargetDotMass_mg;                  (* Active jetting droplet mass [mg] *)")
    a("    ELSE")
    a("        x_Ref[iKdx, 3] := 0.0;")
    a("    END_IF;")
    a("    x_Ref[iKdx, 4] := rTrimmedSyringePress_bar;                     (* Viscosity-trimmed fluid pressure [bar] *)")
    a("    x_Ref[iKdx, 5] := rRecipeNozzleTemp_degC;                       (* Jetting nozzle temperature [deg C] *)")
    a("    x_Ref[iKdx, 6] := rRecipeChuckTemp_degC;                        (* Substrate chuck zone 1 [deg C] *)")
    a("    x_Ref[iKdx, 7] := rRecipeChuckTemp_degC;                        (* Substrate chuck zone 2 [deg C] *)")
    a("    x_Ref[iKdx, 8] := rResinRefViscosity_mPas;                      (* Baseline resin viscosity [mPa.s] *)")
    a("END_FOR;")
    a("")
    a("(* Step 3.2: Check Manual Mode Bumpless Tracking vs Active MPC Optimization *)")
    a("IF bManualModeReq OR (iPackMlState <> 6) THEN")
    a("    bMpcBumplessTrack := TRUE;")
    a("    FOR iKdx := 1 TO 8 DO")
    a("        u_Seq[iKdx, 1] := LIMIT(u_Min[1], rManualZCurrentA, u_Max[1]);")
    a("        u_Seq[iKdx, 2] := LIMIT(u_Min[2], rManualPiezoFreqHz, u_Max[2]);")
    a("        u_Seq[iKdx, 3] := LIMIT(u_Min[3], rManualSyringePressBar, u_Max[3]);")
    a("        u_Seq[iKdx, 4] := LIMIT(u_Min[4], rManualNozzlePwmPct, u_Max[4]);")
    a("        u_Seq[iKdx, 5] := LIMIT(u_Min[5], rManualChuckZone1PwmPct, u_Max[5]);")
    a("        u_Seq[iKdx, 6] := LIMIT(u_Min[6], rManualChuckZone2PwmPct, u_Max[6]);")
    a("    END_FOR;")
    a("    rMpcTotalCost_J := 0.0;")
    a("    bMpcConverged := TRUE;")
    a("ELSE")
    a("    bMpcBumplessTrack := FALSE;")
    a("    rMpcCostPrev := rMpcCostCurr;")
    a("")

    for it in range(1, num_pgd_iters + 1):
        a(f"    (* -------------------------------------------------------------------- *)")
        a(f"    (* MPC PROJECTED GRADIENT DESCENT ITERATION {it} OF {num_pgd_iters} (UNROLLED N=8)     *)")
        a(f"    (* -------------------------------------------------------------------- *)")
        a(f"    rMpcCostCurr := 0.0;")
        a(f"    rMpcGradNorm := 0.0;")
        a("")
        # Forward rollout for k = 1..8
        for k in range(1, 9):
            a(f"    (* Forward State Rollout Step k={k} *)")
            for i in range(1, 9):
                if k == 1:
                    a_terms = " + ".join([f"(A_Mat[{i},{j}] * x_State[{j}])" for j in range(1, 9)])
                else:
                    a_terms = " + ".join([f"(A_Mat[{i},{j}] * x_Pred[{k-1},{j}])" for j in range(1, 9)])
                b_terms = " + ".join([f"(B_Mat[{i},{j}] * u_Seq[{k},{j}])" for j in range(1, 7)])
                a(f"    x_Pred[{k},{i}] := {a_terms} + {b_terms};")

            # Stage cost Q & R & R_Slew at step k
            q_terms = " + ".join([f"(Q_Weight[{i}] * (x_Pred[{k},{i}] - x_Ref[{k},{i}]) * (x_Pred[{k},{i}] - x_Ref[{k},{i}]))" for i in range(1, 9)])
            r_terms = " + ".join([f"(R_Weight[{j}] * u_Seq[{k},{j}] * u_Seq[{k},{j}])" for j in range(1, 7)])
            if k == 1:
                s_terms = " + ".join([f"(R_SlewWeight[{j}] * (u_Seq[1,{j}] - u_Prev[{j}]) * (u_Seq[1,{j}] - u_Prev[{j}]))" for j in range(1, 7)])
            else:
                s_terms = " + ".join([f"(R_SlewWeight[{j}] * (u_Seq[{k},{j}] - u_Seq[{k-1},{j}]) * (u_Seq[{k},{j}] - u_Seq[{k-1},{j}]))" for j in range(1, 7)])
            a(f"    rMpcCostCurr := rMpcCostCurr + {q_terms}")
            a(f"                 + {r_terms}")
            a(f"                 + {s_terms};")
        a("")

        # Terminal cost at k=8
        p_terms = " + ".join([f"(P_Term[{i}] * (x_Pred[8,{i}] - x_Ref[8,{i}]) * (x_Pred[8,{i}] - x_Ref[8,{i}]))" for i in range(1, 9)])
        a(f"    (* Terminal Riccati Penalty P at Horizon k=8 *)")
        a(f"    rMpcCostCurr := rMpcCostCurr + {p_terms};")
        a("")

        # Backward Adjoint Costate Propagation k=8 down to 1
        a(f"    (* Backward Adjoint Costate Propagation lambda_Adj[8..1, 1..8] *)")
        for i in range(1, 9):
            a(f"    lambda_Adj[8,{i}] := 2.0 * (P_Term[{i}] + Q_Weight[{i}]) * (x_Pred[8,{i}] - x_Ref[8,{i}]);")
        for k in range(7, 0, -1):
            for i in range(1, 9):
                adj_terms = " + ".join([f"(A_Mat[{r},{i}] * lambda_Adj[{k+1},{r}])" for r in range(1, 9)])
                a(f"    lambda_Adj[{k},{i}] := (2.0 * Q_Weight[{i}] * (x_Pred[{k},{i}] - x_Ref[{k},{i}])) + {adj_terms};")
        a("")

        # Gradient Computation, Step Update, Box & Slew Projection
        a(f"    (* Analytical Input Gradient, Projected Step & Slew Clamping *)")
        for k in range(1, 9):
            for j in range(1, 7):
                bt_terms = " + ".join([f"(B_Mat[{i},{j}] * lambda_Adj[{k},{i}])" for i in range(1, 9)])
                if k == 1:
                    slew_grad = f"(2.0 * R_SlewWeight[{j}] * (u_Seq[1,{j}] - u_Prev[{j}])) - (2.0 * R_SlewWeight[{j}] * (u_Seq[2,{j}] - u_Seq[1,{j}]))"
                    ref_u = f"u_Prev[{j}]"
                elif k == 8:
                    slew_grad = f"(2.0 * R_SlewWeight[{j}] * (u_Seq[8,{j}] - u_Seq[7,{j}]))"
                    ref_u = f"u_Seq[7,{j}]"
                else:
                    slew_grad = f"(2.0 * R_SlewWeight[{j}] * (u_Seq[{k},{j}] - u_Seq[{k-1},{j}])) - (2.0 * R_SlewWeight[{j}] * (u_Seq[{k+1},{j}] - u_Seq[{k},{j}]))"
                    ref_u = f"u_Seq[{k-1},{j}]"

                a(f"    grad_U[{k},{j}] := (2.0 * R_Weight[{j}] * u_Seq[{k},{j}]) + {slew_grad} + {bt_terms};")
                a(f"    rMpcGradNorm := rMpcGradNorm + (grad_U[{k},{j}] * grad_U[{k},{j}]);")
                a(f"    rTmpVal := u_Seq[{k},{j}] - (rMpcStepAlpha * grad_U[{k},{j}]);")
                a(f"    IF rTmpVal > ({ref_u} + dU_Max[{j}]) THEN rTmpVal := {ref_u} + dU_Max[{j}]; END_IF;")
                a(f"    IF rTmpVal < ({ref_u} - dU_Max[{j}]) THEN rTmpVal := {ref_u} - dU_Max[{j}]; END_IF;")
                a(f"    u_Seq[{k},{j}] := LIMIT(u_Min[{j}], rTmpVal, u_Max[{j}]);")
        a("")

    a("    rMpcTotalCost_J := rMpcCostCurr;")
    a("    IF (rMpcGradNorm < 50.0) OR (ABS(rMpcCostCurr - rMpcCostPrev) < 0.10) THEN")
    a("        bMpcConverged := TRUE;")
    a("    ELSE")
    a("        bMpcConverged := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("(* Step 3.3: Apply Receding Horizon First Control Move u_Act[1..6] <- u_Seq[1, 1..6] *)")
    a("FOR iJdx := 1 TO 6 DO")
    a("    u_Prev[iJdx] := u_Act[iJdx];")
    a("    u_Act[iJdx] := u_Seq[1, iJdx];")
    a("END_FOR;")
    a("")
    a("(* Warm-start shift horizon u_Seq[k] <- u_Seq[k+1] for next PLC scan *)")
    a("FOR iKdx := 1 TO 7 DO")
    a("    FOR iJdx := 1 TO 6 DO")
    a("        u_Seq[iKdx, iJdx] := u_Seq[iKdx + 1, iJdx];")
    a("    END_FOR;")
    a("END_FOR;")
    a("")
    a("(* Map MPC Optimal Actuators u_Act[1..6] to Physical Output Demands *)")
    a("rCmdZVcmCurrent_A        := u_Act[1];")
    a("rCmdPiezoPulseFreq_Hz    := u_Act[2];")
    a("rCmdSyringePress_bar     := u_Act[3];")
    a("rCmdNozzleHeaterDuty_pct := u_Act[4];")
    a("rCmdChuckZone1Duty_pct   := u_Act[5];")
    a("rCmdChuckZone2Duty_pct   := u_Act[6];")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    s2 = generate_p4_mpc(2)
    print(f"P4 MPC (2 iters) length: {len(s2):,} chars | lines: {len(s2.splitlines()):,}")
