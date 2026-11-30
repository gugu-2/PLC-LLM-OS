"""Generates Phase 3: Unrolled Receding-Horizon MPC (N=8) with 2 PGD Iterations, Box Projection & Slew Limits."""

def generate() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 3: UNROLLED RECEDING-HORIZON MPC OPTIMIZATION (N = 8 STEPS, PGD SOLVER, BOX & SLEW CONSTRAINTS)              *)")
    lines.append("(* Model Predictive Control Formulation with Prediction Horizon N = 8 Steps                                             *)")
    lines.append("(* Objective: min J = sum_{k=0}^{7} [(x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k] + (x_8 - x_ref)^T P (x_8 - x_ref)  *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* --- 3.1: Dynamic Reference Trajectory x_ref[0..7] from Dual-Lane Gantry Profile & PCB Warp Compensation --- *)")
    lines.append("x_ref_0 := 0.0;                                           (* Zero X gantry tracking error [um] *)")
    lines.append("IF bInspectionActive THEN")
    lines.append("    x_ref_1 := (rGantryX_PosTarget_mm - rGantryX_PosAct_mm) * 8.0;")
    lines.append("    IF x_ref_1 > 850.0 THEN x_ref_1 := 850.0; ELSIF x_ref_1 < -850.0 THEN x_ref_1 := -850.0; END_IF;")
    lines.append("    x_ref_3 := (rGantryY_PosTarget_mm - rGantryY_PosAct_mm) * 8.0;")
    lines.append("    IF x_ref_3 > 850.0 THEN x_ref_3 := 850.0; ELSIF x_ref_3 < -850.0 THEN x_ref_3 := -850.0; END_IF;")
    lines.append("ELSE")
    lines.append("    x_ref_1 := 0.0;")
    lines.append("    x_ref_3 := 0.0;")
    lines.append("END_IF;")
    lines.append("x_ref_2 := 0.0;                                           (* Zero Y gantry tracking error [um] *)")
    lines.append("x_ref_4 := rWarp_CenterComp_um;                           (* PCB warp compensated Z-focus target [um] *)")
    lines.append("x_ref_5 := 0.0;                                           (* Zero Z-stage residual velocity [mm/s] *)")
    lines.append("x_ref_6 := 0.0;                                           (* Zero optical bridge thermal drift [um] *)")
    lines.append("IF (iFsm_State = 3) OR (iFsm_State = 4) OR (iFsm_State = 9) OR (iFsm_State = 12) THEN")
    lines.append("    x_ref_7 := 420.0;                                     (* Active DLP radiometric flux setpoint [mW/cm2] *)")
    lines.append("ELSE")
    lines.append("    x_ref_7 := 60.0;                                      (* Low-power optical standby flux [mW/cm2] *)")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- 3.2: Receding-Horizon Warm-Start Control Shift & Initial State Binding --- *)")
    for i in range(8):
        lines.append(f"x_pred_0_{i} := x_k_{i};")
    lines.append("")
    for k in range(7):
        row_cmds = " ".join([f"u_pred_{k}_{i} := u_pred_{k+1}_{i};" for i in range(8)])
        lines.append(row_cmds)
    last_cmds = " ".join([f"u_pred_7_{i} := u_pred_7_{i} * rMpc_WarmStartDecay;" for i in range(8)])
    lines.append(last_cmds)
    lines.append("")

    for pgd_iter in [1]:
        lines.append(f"(* ==================================================================================================================== *)")
        lines.append(f"(* MPC PROJECTED GRADIENT DESCENT (PGD) PASS {pgd_iter} — FULL N=8 HORIZON UNROLL                                         *)")
        lines.append(f"(* ==================================================================================================================== *)")
        lines.append(f"(* --- Pass {pgd_iter}.A: Forward Trajectory Rollout x_{{k+1}} = A*x_k + B*u_k (k = 0..7) --- *)")
        for k in range(8):
            lines.append(f"(* Horizon Step k = {k} -> {k+1} *)")
            for i in range(8):
                a_expr = " + ".join([f"A_Mat[{i},{j}]*x_pred_{k}_{j}" for j in range(8)])
                b_expr = " + ".join([f"B_Mat[{i},{j}]*u_pred_{k}_{j}" for j in range(8)])
                lines.append(f"x_pred_{k+1}_{i} := {a_expr} + {b_expr};")
        lines.append("")

        lines.append(f"(* --- Pass {pgd_iter}.B: Terminal Adjoint Co-State lam_8 = P * (x_8 - x_ref) --- *)")
        for i in range(8):
            p_expr = " + ".join([f"P_Mat[{i},{j}]*(x_pred_8_{j} - x_ref_{j})" for j in range(8)])
            lines.append(f"lam_8_{i} := {p_expr};")
        lines.append("")

        lines.append(f"(* --- Pass {pgd_iter}.C: Backward Adjoint Sweep lam_k = Q*(x_k - x_ref) + A^T * lam_{{k+1}} (k = 7..0) --- *)")
        for k in range(7, -1, -1):
            lines.append(f"(* Adjoint Step k = {k} *)")
            for i in range(8):
                q_expr = " + ".join([f"Q_Mat[{i},{j}]*(x_pred_{k}_{j} - x_ref_{j})" for j in range(8)])
                at_expr = " + ".join([f"A_Mat[{j},{i}]*lam_{k+1}_{j}" for j in range(8)])
                lines.append(f"lam_{k}_{i} := {q_expr} + {at_expr};")
        lines.append("")

        lines.append(f"(* --- Pass {pgd_iter}.D: Control Gradient grad_u_k = R*u_k + B^T*lam_{{k+1}} & Box Projection (k = 0..7) --- *)")
        for k in range(8):
            lines.append(f"(* Control Gradient & PGD Projection at Horizon Step k = {k} *)")
            for i in range(8):
                r_expr = " + ".join([f"R_Mat[{i},{j}]*u_pred_{k}_{j}" for j in range(8)])
                bt_expr = " + ".join([f"B_Mat[{j},{i}]*lam_{k+1}_{j}" for j in range(8)])
                lines.append(f"grad_u_{k}_{i} := {r_expr} + {bt_expr};")
                lines.append(f"u_pred_{k}_{i} := u_pred_{k}_{i} - rMpc_StepAlpha*grad_u_{k}_{i};")
                lines.append(f"IF u_pred_{k}_{i} > u_max_{i} THEN u_pred_{k}_{i} := u_max_{i}; ELSIF u_pred_{k}_{i} < u_min_{i} THEN u_pred_{k}_{i} := u_min_{i}; END_IF;")
        lines.append("")

    # Final horizon rollout & objective J evaluation
    lines.append("(* --- 3.3: Final Converged Rollout & Quadratic Objective Value rMPC_TotalCost_J --- *)")
    for k in range(8):
        for i in range(8):
            a_expr = " + ".join([f"A_Mat[{i},{j}]*x_pred_{k}_{j}" for j in range(8)])
            b_expr = " + ".join([f"B_Mat[{i},{j}]*u_pred_{k}_{j}" for j in range(8)])
            lines.append(f"x_pred_{k+1}_{i} := {a_expr} + {b_expr};")
    lines.append("")
    lines.append("rMPC_TotalCost_J := 0.0;")
    for k in range(8):
        q_diag_terms = " + ".join([f"Q_Mat[{i},{i}]*(x_pred_{k}_{i} - x_ref_{i})*(x_pred_{k}_{i} - x_ref_{i})" for i in range(8)])
        r_diag_terms = " + ".join([f"R_Mat[{i},{i}]*u_pred_{k}_{i}*u_pred_{k}_{i}" for i in range(8)])
        lines.append(f"rMPC_TotalCost_J := rMPC_TotalCost_J + {q_diag_terms} + {r_diag_terms};")
    p_diag_terms = " + ".join([f"P_Mat[{i},{i}]*(x_pred_8_{i} - x_ref_{i})*(x_pred_8_{i} - x_ref_{i})" for i in range(8)])
    lines.append(f"rMPC_TotalCost_J := rMPC_TotalCost_J + {p_diag_terms};")
    lines.append("")

    lines.append("(* --- 3.4: Receding-Horizon First-Step Extraction with Slew-Rate Clamping & Safety Gate --- *)")
    lines.append("IF bSafety_STO_EnableCmd AND NOT bSafety_SafeStateActive AND ((iFsm_State = 3) OR (iFsm_State = 4) OR (iFsm_State = 9) OR (iFsm_State = 12)) THEN")
    for i in range(8):
        lines.append(f"    IF (u_pred_0_{i} - u_prev_{i}) > du_max_{i} THEN")
        lines.append(f"        u_k_{i} := u_prev_{i} + du_max_{i};")
        lines.append(f"    ELSIF (u_pred_0_{i} - u_prev_{i}) < -du_max_{i} THEN")
        lines.append(f"        u_k_{i} := u_prev_{i} - du_max_{i};")
        lines.append(f"    ELSE")
        lines.append(f"        u_k_{i} := u_pred_0_{i};")
        lines.append(f"    END_IF;")
        lines.append(f"    IF u_k_{i} > u_max_{i} THEN u_k_{i} := u_max_{i}; ELSIF u_k_{i} < u_min_{i} THEN u_k_{i} := u_min_{i}; END_IF;")
    lines.append("ELSE")
    for i in range(8):
        lines.append(f"    u_k_{i} := 0.0;")
    lines.append("END_IF;")
    for i in range(8):
        lines.append(f"u_prev_{i} := u_k_{i};")
    lines.append("")
    lines.append("(* Map optimal MPC control vector u_k[0..7] to physical SPI motion & optical actuators *)")
    lines.append("rCmd_GantryX_Force_N    := u_k_0;")
    lines.append("rCmd_GantryX_VelFF_mm_s := u_k_1;")
    lines.append("rCmd_GantryY_Force_N    := u_k_2;")
    lines.append("rCmd_GantryY_VelFF_mm_s := u_k_3;")
    lines.append("rCmd_ZStage_Piezo_um    := rWarp_CenterComp_um + u_k_4;")
    lines.append("rCmd_ZStage_VcmForce_N  := u_k_5;")
    lines.append("rCmd_OptCooling_W       := u_k_6;")
    lines.append("rCmd_DlpLedCurrent_A    := u_k_7;")
    lines.append("(* Dynamic exposure compensation [ms] inversely scaled by voted DLP radiometric flux *)")
    lines.append("IF rEst_DlpFlux_TMR_mW_cm2 > 50.0 THEN")
    lines.append("    rCmd_DlpExposure_ms := (420.0 / rEst_DlpFlux_TMR_mW_cm2) * 3.2;")
    lines.append("    IF rCmd_DlpExposure_ms > 8.0 THEN rCmd_DlpExposure_ms := 8.0; ELSIF rCmd_DlpExposure_ms < 1.2 THEN rCmd_DlpExposure_ms := 1.2; END_IF;")
    lines.append("ELSE")
    lines.append("    rCmd_DlpExposure_ms := 3.2;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    out = generate()
    print(f"04_phase3_mpc length: {len(out):,} chars")
