"""
Module 4: Phase 3 - Unrolled N=8 Receding-Horizon Model Predictive Control (MPC)
with 3 Explicit Projected Gradient Descent (PGD) Iterations & Adjoint Costates.
"""

def generate_p4() -> str:
    L = []
    L.append("(* ============================================================================ *)")
    L.append("(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & SLEW-RATE CLAMPING   *)")
    L.append("(*   Minimize J = sum_{k=0..7}[ (x_k-x_ref)' Q (x_k-x_ref) + u_k' R u_k ]     *)")
    L.append("(*                + (x_8-x_ref)' P (x_8-x_ref)                                *)")
    L.append("(*   Subject to: x_{k+1} = A*x_k + B*u_k, u_min <= u_k <= u_max, |du|<=du_max *)")
    L.append("(* ============================================================================ *)")
    L.append("")
    L.append("(* --- Update Dynamic Reference Trajectory x_ref[1..8] from Recipe & Cam --- *)")
    L.append("arMPC_xRef[1] := rSP_SheetFormTemp_degC;")
    L.append("arMPC_xRef[2] := rSP_SheetFormTemp_degC + 4.5;")
    L.append("arMPC_xRef[3] := rSP_SheetThickness_mm * 8.0;")
    L.append("arMPC_xRef[4] := rOut_PlugPosCmd_mm;")
    L.append("arMPC_xRef[5] := rOut_PlugVelCmd_mms;")
    L.append("arMPC_xRef[6] := rSP_BlowPressure_bar;")
    L.append("arMPC_xRef[7] := rOut_ToggleClampCmd_kN;")
    L.append("arMPC_xRef[8] := rSP_TrimForceLimit_kN * 0.92;")
    L.append("")
    L.append("IF bCmd_MPC_Enable AND ((iPackML_CurrState = 6) OR (iPackML_CurrState = 3)) THEN")
    L.append("    (* Warm-Start Receding Horizon Shift: u_k <- u_{k+1} *)")
    for k in range(7):
        for j in range(1, 7):
            L.append(f"    arMPC_u_h{k}[{j}] := arMPC_u_h{k+1}[{j}];")
    for j in range(1, 7):
        L.append(f"    arMPC_u_h7[{j}] := arMPC_u_h6[{j}];")
    L.append("")
    L.append("    (* Seed Initial Horizon State x_h0 := x_hat[k] *)")
    for i in range(1, 9):
        L.append(f"    arMPC_x_h0[{i}] := arSS_x[{i}];")
    L.append("")

    # Real-Time Iteration (RTI) PGD Pass: 1 Full Forward-Adjoint-Projection Pass per 2 ms scan
    for pgd_iter in range(1, 2):
        L.append(f"    (* ===================================================================== *)")
        L.append(f"    (* REAL-TIME ITERATION (RTI) N=8 PGD: FORWARD -> ADJOINT -> PROJECT      *)")
        L.append(f"    (* ===================================================================== *)")
        # Forward rollout h0 -> h8
        for k in range(8):
            L.append(f"    (* Forward State Rollout Stage k={k} -> k={k+1} *)")
            for i in range(1, 9):
                ax_terms = "+".join([f"arSS_A[{i},{j}]*arMPC_x_h{k}[{j}]" for j in range(1, 9)])
                bu_terms = "+".join([f"arSS_B[{i},{j}]*arMPC_u_h{k}[{j}]" for j in range(1, 7)])
                L.append(f"    arMPC_x_h{k+1}[{i}]:={ax_terms}+{bu_terms};")

        L.append(f"    (* Terminal Adjoint Costate lambda_8 = P * (x_8 - x_ref) *)")
        for i in range(1, 9):
            p_terms = "+".join([f"arMPC_P[{i},{j}]*(arMPC_x_h8[{j}]-arMPC_xRef[{j}])" for j in range(1, 9)])
            L.append(f"    arMPC_lam_h8[{i}]:={p_terms};")

        # Backward adjoint pass k = 7 down to 1, plus gradient at k = 7 down to 0
        for k in range(7, -1, -1):
            L.append(f"    (* Gradient Stage k={k}: grad_k = R*u_k + B'*lam_{{k+1}} *)")
            for j in range(1, 7):
                r_terms = "+".join([f"arMPC_R[{j},{m}]*arMPC_u_h{k}[{m}]" for m in range(1, 7)])
                bt_terms = "+".join([f"arSS_B[{i},{j}]*arMPC_lam_h{k+1}[{i}]" for i in range(1, 9)])
                L.append(f"    arMPC_grad_h{k}[{j}]:={r_terms}+{bt_terms};")

            if k >= 1:
                L.append(f"    (* Backward Costate Stage k={k}: lam_k = Q*(x_k - x_ref) + A'*lam_{{k+1}} *)")
                for i in range(1, 9):
                    q_terms = "+".join([f"arMPC_Q[{i},{j}]*(arMPC_x_h{k}[{j}]-arMPC_xRef[{j}])" for j in range(1, 9)])
                    at_terms = "+".join([f"arSS_A[{j},{i}]*arMPC_lam_h{k+1}[{j}]" for j in range(1, 9)])
                    L.append(f"    arMPC_lam_h{k}[{i}]:={q_terms}+{at_terms};")

        L.append("")
        L.append(f"    (* Projected Gradient Descent Step & Box Constraint Clamping (Iter {pgd_iter}) *)")
        for k in range(8):
            for j in range(1, 7):
                L.append(f"    arMPC_u_h{k}[{j}]:=arMPC_u_h{k}[{j}]-(rMPC_StepSizeAlpha*arMPC_grad_h{k}[{j}]);")
                L.append(f"    IF arMPC_u_h{k}[{j}]<arMPC_uMin[{j}] THEN arMPC_u_h{k}[{j}]:=arMPC_uMin[{j}]; ELSIF arMPC_u_h{k}[{j}]>arMPC_uMax[{j}] THEN arMPC_u_h{k}[{j}]:=arMPC_uMax[{j}]; END_IF;")

        # Slew-rate constraint enforcement on stage 0 wrt uPrev, and stage k wrt k-1
        L.append(f"    (* Actuator Slew-Rate Clamping Across Horizon (Iter {pgd_iter}) *)")
        for j in range(1, 7):
            L.append(f"    IF (arMPC_u_h0[{j}]-arMPC_uPrev[{j}])>arMPC_duMax[{j}] THEN arMPC_u_h0[{j}]:=arMPC_uPrev[{j}]+arMPC_duMax[{j}]; ELSIF (arMPC_u_h0[{j}]-arMPC_uPrev[{j}])<-arMPC_duMax[{j}] THEN arMPC_u_h0[{j}]:=arMPC_uPrev[{j}]-arMPC_duMax[{j}]; END_IF;")
        for k in range(1, 8):
            for j in range(1, 7):
                L.append(f"    IF (arMPC_u_h{k}[{j}]-arMPC_u_h{k-1}[{j}])>arMPC_duMax[{j}] THEN arMPC_u_h{k}[{j}]:=arMPC_u_h{k-1}[{j}]+arMPC_duMax[{j}]; ELSIF (arMPC_u_h{k}[{j}]-arMPC_u_h{k-1}[{j}])<-arMPC_duMax[{j}] THEN arMPC_u_h{k}[{j}]:=arMPC_u_h{k-1}[{j}]-arMPC_duMax[{j}]; END_IF;")
        L.append("")

    # Final Quadratic Objective J Evaluation after RTI PGD Pass
    L.append("    (* --- Final Forward Rollout & Quadratic Cost Objective J Evaluation --- *)")
    for k in range(8):
        for i in range(1, 9):
            ax_terms = "+".join([f"arSS_A[{i},{j}]*arMPC_x_h{k}[{j}]" for j in range(1, 9)])
            bu_terms = "+".join([f"arSS_B[{i},{j}]*arMPC_u_h{k}[{j}]" for j in range(1, 7)])
            L.append(f"    arMPC_x_h{k+1}[{i}]:={ax_terms}+{bu_terms};")
        q_stage = "+".join([
            f"(arMPC_x_h{k}[{i}]-arMPC_xRef[{i}])*arMPC_Q[{i},{i}]*(arMPC_x_h{k}[{i}]-arMPC_xRef[{i}])"
            for i in range(1, 9)
        ])
        r_stage = "+".join([
            f"arMPC_u_h{k}[{j}]*arMPC_R[{j},{j}]*arMPC_u_h{k}[{j}]"
            for j in range(1, 7)
        ])
        L.append(f"    rMPC_J_Stage[{k}]:={q_stage}+{r_stage};")

    p_term = "+".join([
        f"(arMPC_x_h8[{i}]-arMPC_xRef[{i}])*arMPC_P[{i},{i}]*(arMPC_x_h8[{i}]-arMPC_xRef[{i}])"
        for i in range(1, 9)
    ])
    L.append(f"    rMPC_J_Term:={p_term};")
    L.append("    rOut_MPC_CostTotal := rMPC_J_Stage[0] + rMPC_J_Stage[1] + rMPC_J_Stage[2] + rMPC_J_Stage[3] + rMPC_J_Stage[4] + rMPC_J_Stage[5] + rMPC_J_Stage[6] + rMPC_J_Stage[7] + rMPC_J_Term;")
    L.append("")
    L.append("    (* Commit First Horizon Control Move u_h0[1..6] -> uPrev *)")
    for j in range(1, 7):
        L.append(f"    arMPC_uPrev[{j}] := arMPC_u_h0[{j}];")
    L.append("ELSE")
    L.append("    (* Bumpless Tracking Mode When MPC Disabled or Not in Execute/Starting *)")
    L.append("    arMPC_uPrev[1] := 50.0;")
    L.append("    arMPC_uPrev[2] := rOut_PlugVelCmd_mms;")
    L.append("    arMPC_uPrev[3] := rOut_BlowValveCmd_pct;")
    L.append("    arMPC_uPrev[4] := rOut_VacuumValveCmd_pct;")
    L.append("    arMPC_uPrev[5] := rOut_ToggleClampCmd_kN;")
    L.append("    arMPC_uPrev[6] := rSP_TrimForceLimit_kN;")
    for k in range(8):
        for j in range(1, 7):
            L.append(f"    arMPC_u_h{k}[{j}] := arMPC_uPrev[{j}];")
    L.append("    rOut_MPC_CostTotal := 0.0;")
    L.append("END_IF;")
    L.append("")
    return "\n".join(L)
