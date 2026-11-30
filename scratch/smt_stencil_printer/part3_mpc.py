"""Part 3: Unrolled Receding-Horizon MPC (N=8) with 2-Pass PGD, Slew Clamping & SMT Feedforward."""

def generate_part3() -> str:
    L = []
    L.append("(* ============================================================================ *)")
    L.append("(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & SLEW CONSTRAINTS   *)")
    L.append("(* ============================================================================ *)")
    L.append("")
    L.append("(* --- 3.1 Assemble Dynamic Reference State Trajectory x_Ref[0..7] --- *)")
    L.append("x_Ref[0] := rDynamicRefFrontForce_N;")
    L.append("x_Ref[1] := rDynamicRefRearForce_N;")
    L.append("x_Ref[2] := rDynamicRefSpeed_mms;")
    L.append("x_Ref[3] := rDynamicRefSepSpeed_ums;")
    L.append("x_Ref[4] := 0.0; (* Target PCB-to-stencil X alignment residual = 0.0 [um] *)")
    L.append("x_Ref[5] := 0.0; (* Target PCB-to-stencil Y alignment residual = 0.0 [um] *)")
    L.append("x_Ref[6] := 0.0; (* Target paste viscosity deviation from nominal = 0.0 [Pa.s] *)")
    L.append("x_Ref[7] := rDynamicRefVac_mbar;")
    L.append("")
    L.append("(* --- 3.2 Warm-Start Receding-Horizon Control Shift u_Horiz[k] <- u_Horiz[k+1] --- *)")
    for k in range(7):
        for c in range(6):
            L.append(f"u_Horiz[{k},{c}] := u_Horiz[{k+1},{c}];")
    for c in range(6):
        L.append(f"u_Horiz[7,{c}] := u_Horiz[6,{c}];")
    L.append("")
    L.append("(* Seed Initial Prediction State x_Pred[0, 0..7] from Current Estimated State x_State *)")
    for r in range(8):
        L.append(f"x_Pred[0,{r}] := x_State[{r}];")
    L.append("")
    L.append("(* Adaptive Gradient Descent Step Size based on SMT Print Cycle Active Phase *)")
    L.append("IF (eState = 11) AND ((iSubStep = 8) OR (iSubStep = 9) OR (iSubStep = 10)) THEN")
    L.append("    rMpcAlphaEff := 0.016; (* Tight closed-loop convergence during squeegee stroke & peel *)")
    L.append("ELSE")
    L.append("    rMpcAlphaEff := rMpcStepSize;")
    L.append("END_IF;")
    L.append("")

    # Unroll 2 full PGD optimization passes for N=8 horizon
    for p in range(1, 3):
        L.append(f"(* ======================================================================== *)")
        L.append(f"(* MPC PROJECTED GRADIENT DESCENT PASS {p} OF 2 (UNROLLED N=8 HORIZON)        *)")
        L.append(f"(* ======================================================================== *)")
        L.append("rMpcCostCurr := 0.0;")
        L.append("")

        # Forward rollout k = 0..7
        for k in range(8):
            L.append(f"(* --- Pass {p} Forward Prediction Step k={k} -> k={k+1} --- *)")
            for r in range(8):
                terms_a = [f"A_Sys[{r},{c}] * x_Pred[{k},{c}]" for c in range(8)]
                terms_b = [f"B_Sys[{r},{c}] * u_Horiz[{k},{c}]" for c in range(6)]
                L.append(f"x_Pred[{k+1},{r}] := " + " + ".join(terms_a + terms_b) + ";")
            for r in range(8):
                L.append(f"arrMpcErr[{k},{r}] := x_Pred[{k},{r}] - x_Ref[{r}];")
            # Stage state cost e_k^T Q_MPC e_k + u_k^T R_MPC u_k
            q_terms = [f"arrMpcErr[{k},{r}] * Q_MPC[{r},{r}] * arrMpcErr[{k},{r}]" for r in range(8)]
            q_terms.append(f"2.0 * arrMpcErr[{k},4] * Q_MPC[4,5] * arrMpcErr[{k},5]")
            r_terms = [f"u_Horiz[{k},{c}] * R_MPC[{c},{c}] * u_Horiz[{k},{c}]" for c in range(6)]
            L.append("rMpcStageCost := " + " + ".join(q_terms + r_terms) + ";")
            L.append("rMpcCostCurr := rMpcCostCurr + rMpcStageCost;")
            L.append("")

        # Terminal step k = 8
        L.append(f"(* --- Pass {p} Terminal Riccati Cost Step k=8 --- *)")
        for r in range(8):
            L.append(f"arrMpcErr[8,{r}] := x_Pred[8,{r}] - x_Ref[{r}];")
        p_terms = [f"arrMpcErr[8,{r}] * P_MPC[{r},{r}] * arrMpcErr[8,{r}]" for r in range(8)]
        p_terms.append("2.0 * arrMpcErr[8,4] * P_MPC[4,5] * arrMpcErr[8,5]")
        L.append("rMpcTermCost := " + " + ".join(p_terms) + ";")
        L.append("rMpcCostCurr := rMpcCostCurr + rMpcTermCost;")
        L.append("")

        # Terminal costate lambda[8] = P_MPC * e_8
        L.append(f"(* --- Pass {p} Backward Adjoint Costate & Gradient Evaluation --- *)")
        for r in range(8):
            lam_terms = [f"P_MPC[{r},{c}] * arrMpcErr[8,{c}]" for c in range(8)]
            L.append(f"lambda_Costate[8,{r}] := " + " + ".join(lam_terms) + ";")
        L.append("")

        # Backward costate k = 7 down to 0
        for k in range(7, -1, -1):
            L.append(f"(* Pass {p} Backward Costate & Control Gradient at k={k} *)")
            for r in range(8):
                q_e = [f"Q_MPC[{r},{c}] * arrMpcErr[{k},{c}]" for c in range(8)]
                at_lam = [f"A_Sys[{c},{r}] * lambda_Costate[{k+1},{c}]" for c in range(8)]
                L.append(f"lambda_Costate[{k},{r}] := " + " + ".join(q_e + at_lam) + ";")
            for m in range(6):
                r_u = f"R_MPC[{m},{m}] * u_Horiz[{k},{m}]"
                bt_lam = [f"B_Sys[{r},{m}] * lambda_Costate[{k+1},{r}]" for r in range(8)]
                L.append(f"arrMpcGrad[{k},{m}] := {r_u} + " + " + ".join(bt_lam) + ";")
            L.append("")

        # Projected Gradient Update with Box & Slew Rate Clamping for k = 0..7
        L.append(f"(* --- Pass {p} Projected Gradient Step with Box & Slew Rate Clamping --- *)")
        for k in range(8):
            for m in range(6):
                ref_prev = "u_Prev[" + str(m) + "]" if k == 0 else f"u_Horiz[{k-1},{m}]"
                L.append(f"rMpcStepCmd := u_Horiz[{k},{m}] - rMpcAlphaEff * arrMpcGrad[{k},{m}];")
                L.append(f"rMpcDeltaU := rMpcStepCmd - {ref_prev};")
                L.append(f"IF rMpcDeltaU > deltaU_Max[{m}] THEN")
                L.append(f"    rMpcStepCmd := {ref_prev} + deltaU_Max[{m}];")
                L.append(f"ELSIF rMpcDeltaU < (-deltaU_Max[{m}]) THEN")
                L.append(f"    rMpcStepCmd := {ref_prev} - deltaU_Max[{m}];")
                L.append("END_IF;")
                L.append(f"IF rMpcStepCmd > u_Max[{m}] THEN")
                L.append(f"    rMpcStepCmd := u_Max[{m}];")
                L.append(f"ELSIF rMpcStepCmd < u_Min[{m}] THEN")
                L.append(f"    rMpcStepCmd := u_Min[{m}];")
                L.append("END_IF;")
                L.append(f"u_Horiz[{k},{m}] := rMpcStepCmd;")
        L.append("rMpcCostPrev := rMpcCostCurr;")
        L.append("")

    # High-bandwidth Feedforward compensation
    L.append("(* ============================================================================ *)")
    L.append("(* 3.3 SQUEEGEE HYDRODYNAMIC DRAG FEEDFORWARD & BUMPLESS HANDOFF                *)")
    L.append("(* ============================================================================ *)")
    L.append("rSqueegeeDownforceFeedfwd_N := rEstPasteRollingDrag_N * SIN(rSpPrintAngle_deg * 3.14159265 / 180.0);")
    L.append("")
    L.append("IF bAutoMode AND bEnable AND (NOT bSifGlobalLatched) THEN")
    L.append("    u_Control[0] := u_Horiz[0,0] + (rSqueegeeDownforceFeedfwd_N * 0.50);")
    L.append("    u_Control[1] := u_Horiz[0,1] + (rSqueegeeDownforceFeedfwd_N * 0.50);")
    L.append("    u_Control[2] := u_Horiz[0,2];")
    L.append("    u_Control[3] := u_Horiz[0,3];")
    L.append("    u_Control[4] := u_Horiz[0,4];")
    L.append("    u_Control[5] := u_Horiz[0,5];")
    L.append("ELSE")
    L.append("    (* Manual mode trim: Direct feedthrough of recipe setpoints *)")
    L.append("    u_Control[0] := rSpSqueegeeDownforce_N * 0.50;")
    L.append("    u_Control[1] := rSpSqueegeeDownforce_N * 0.50;")
    L.append("    u_Control[2] := 0.0;")
    L.append("    u_Control[3] := 0.0;")
    L.append("    u_Control[4] := 0.0;")
    L.append("    u_Control[5] := 0.0;")
    L.append("    (* Bumpless warm-start tracking in manual mode *)")
    for k in range(8):
        for m in range(6):
            L.append(f"    u_Horiz[{k},{m}] := u_Control[{m}];")
    L.append("END_IF;")
    L.append("")
    L.append("(* Final Actuator Box Saturation & Storage for Next Cycle *)")
    for m in range(6):
        L.append(f"IF u_Control[{m}] > u_Max[{m}] THEN u_Control[{m}] := u_Max[{m}]; END_IF;")
        L.append(f"IF u_Control[{m}] < u_Min[{m}] THEN u_Control[{m}] := u_Min[{m}]; END_IF;")
        L.append(f"u_Prev[{m}] := u_Control[{m}];")
    L.append("")
    return "\n".join(L)

if __name__ == "__main__":
    txt = generate_part3()
    print(f"Part 3 generated: {len(txt):,d} characters")
