"""
p4_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (N=8 Horizon, 8 States, 8 Inputs)
with Unrolled Forward Rollout, Adjoint Co-State Backpropagation, 3 Unrolled PGD Iterations,
Box Constraints, Slew-Rate Limits, and Quadratic Cost Evaluation.
"""
from p0_config import A_MAT, B_MAT

def generate_mpc() -> str:
    lines = []
    lines.append("(* ============================================================================================================ *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                    *)")
    lines.append("(* ============================================================================================================ *)")
    lines.append("(* --- 3.1 INITIALIZE HORIZON STATE X_k0 & FEEDFORWARD DISTURBANCE / REFERENCE TRAJECTORY --- *)")
    for i in range(1, 9):
        lines.append(f"rMPC_X_k0_{i} := rObs_x{i};")

    lines.append("rMPC_Disturb1 := rThermalDriftComp_mm * 0.05;")
    lines.append("rMPC_Disturb2 := -0.004 * rTotalTonnage_kN;")
    lines.append("rMPC_Disturb5 := rCamCushionPreAccel_bar;")
    lines.append("")
    lines.append("(* Feedforward control references across 8 MIMO channels *)")
    lines.append("rMPC_URef1 := LIMIT(-110.0, (rCamRefSlideVel_mm_s * 0.085) + (rTotalTonnage_kN * 0.0022), 110.0);")
    lines.append("rMPC_URef2 := LIMIT(-95.0, (rCamRefCushPress_bar - rVotedCushionPress_bar) * 0.85, 95.0);")
    lines.append("rMPC_URef3 := LIMIT(-95.0, (rCamRefTransX_mm - rVotedTransXPos_mm) * 1.40, 95.0);")
    lines.append("rMPC_URef4 := LIMIT(-95.0, (rCamRefTransY_mm - rTransYPos_mm) * 1.15, 95.0);")
    lines.append("rMPC_URef5 := LIMIT(-95.0, (rCamRefTransZ_mm - rVotedTransZPos_mm) * 1.45, 95.0);")
    lines.append("IF (rVotedCrankAngle_deg >= 290.0) OR (rVotedCrankAngle_deg <= 40.0) THEN")
    lines.append("    rMPC_URef6 := 65.0; (* Active electrostatic blank spray pulse during feed *)")
    lines.append("ELSE")
    lines.append("    rMPC_URef6 := 5.0;")
    lines.append("END_IF;")
    lines.append("rMPC_URef7 := LIMIT(0.0, (rCrownTemp_degC - 26.0) * 6.5, 100.0);")
    lines.append("rMPC_URef8 := 6.20;")
    lines.append("")

    # Reference trajectory across k=0..8
    for k in range(0, 9):
        lines.append(f"(* Horizon Reference Step k={k} *)")
        lines.append(f"rMPC_Xref_k{k}_1 := 0.0; (* Zero slide tracking error [mm] *)")
        lines.append(f"rMPC_Xref_k{k}_2 := 0.0; (* Zero velocity deviation [mm/s] *)")
        lines.append(f"rMPC_Xref_k{k}_3 := rMPC_URef1 * 0.85; (* Smooth torque trajectory [%] *)")
        lines.append(f"rMPC_Xref_k{k}_4 := rCamRefCushPos_mm; (* Target cushion platen height [mm] *)")
        lines.append(f"rMPC_Xref_k{k}_5 := rCamRefCushPress_bar; (* Target cushion BHF pressure [bar] *)")
        lines.append(f"rMPC_Xref_k{k}_6 := 0.0; (* Zero transfer X rail sync lag [mm] *)")
        lines.append(f"rMPC_Xref_k{k}_7 := 0.0; (* Zero transfer Z rail sync lag [mm] *)")
        lines.append(f"rMPC_Xref_k{k}_8 := 0.0; (* Zero crown thermal drift [mm] *)")
    lines.append("")

    # Warm-start shift U_k0..U_k7 from previous horizon
    lines.append("(* Warm-Start Horizon Control Shift U[k] <- U[k+1] *)")
    for k in range(0, 7):
        for m in range(1, 9):
            lines.append(f"rMPC_U_k{k}_{m} := rMPC_U_k{k+1}_{m};")
    for m in range(1, 9):
        lines.append(f"rMPC_U_k7_{m} := rMPC_URef{m};")
    lines.append("")

    # 2 Unrolled PGD Iterations (structurally sparse to skip exact 0.0 matrix entries for 2 ms scan determinism)
    for it in range(1, 3):
        lines.append(f"(* --- 3.{it+1} UNROLLED PGD ITERATION {it} OF 2: FORWARD ROLLOUT -> ADJOINT -> GRADIENT -> PROJECTION --- *)")
        for k in range(0, 8):
            lines.append(f"(* Forward Rollout Step k={k} -> k={k+1} *)")
            for i in range(8):
                a_list = [f"({A_MAT[i][j]:.6f} * rMPC_X_k{k}_{j+1})" for j in range(8) if abs(A_MAT[i][j]) > 1e-9]
                b_list = [f"({B_MAT[i][m]:.6f} * rMPC_U_k{k}_{m+1})" for m in range(8) if abs(B_MAT[i][m]) > 1e-9]
                expr_parts = []
                if a_list:
                    expr_parts.append("(" + " + ".join(a_list) + ")")
                if b_list:
                    expr_parts.append("(" + " + ".join(b_list) + ")")
                if i == 0:
                    expr_parts.append("rMPC_Disturb1")
                elif i == 1:
                    expr_parts.append("rMPC_Disturb2")
                elif i == 4:
                    expr_parts.append("rMPC_Disturb5")
                lines.append(f"rMPC_X_k{k+1}_{i+1} := " + " + ".join(expr_parts) + ";")

        lines.append("(* Terminal Adjoint Co-State Lambda_k8 = P * (X_k8 - Xref_k8) *)")
        for i in range(8):
            lines.append(f"rMPC_Lam_k8_{i+1} := cMPC_P{i+1} * (rMPC_X_k8_{i+1} - rMPC_Xref_k8_{i+1});")

        for k in range(7, 0, -1):
            lines.append(f"(* Backward Adjoint Sweep Step k={k} *)")
            for i in range(8):
                at_list = [f"({A_MAT[j][i]:.6f} * rMPC_Lam_k{k+1}_{j+1})" for j in range(8) if abs(A_MAT[j][i]) > 1e-9]
                q_term = f"(cMPC_Q{i+1} * (rMPC_X_k{k}_{i+1} - rMPC_Xref_k{k}_{i+1}))"
                if at_list:
                    lines.append(f"rMPC_Lam_k{k}_{i+1} := {q_term} + (" + " + ".join(at_list) + ");")
                else:
                    lines.append(f"rMPC_Lam_k{k}_{i+1} := {q_term};")

        lines.append("(* Objective Gradient dJ/dU & Projected Box/Slew Update *)")
        for k in range(0, 8):
            for m in range(8):
                bt_list = [f"({B_MAT[i][m]:.6f} * rMPC_Lam_k{k+1}_{i+1})" for i in range(8) if abs(B_MAT[i][m]) > 1e-9]
                if k == 0:
                    slew_term = f"cMPC_S{m+1} * ((2.0 * rMPC_U_k0_{m+1}) - rObs_uPrev{m+1} - rMPC_U_k1_{m+1})"
                elif k == 7:
                    slew_term = f"cMPC_S{m+1} * (rMPC_U_k7_{m+1} - rMPC_U_k6_{m+1})"
                else:
                    slew_term = f"cMPC_S{m+1} * ((2.0 * rMPC_U_k{k}_{m+1}) - rMPC_U_k{k-1}_{m+1} - rMPC_U_k{k+1}_{m+1})"
                if bt_list:
                    bt_expr = " + (" + " + ".join(bt_list) + ")"
                else:
                    bt_expr = ""
                lines.append(f"rMPC_G_k{k}_{m+1} := (cMPC_R{m+1} * (rMPC_U_k{k}_{m+1} - rMPC_URef{m+1})) + ({slew_term}){bt_expr};")
                lines.append(f"rMPC_U_k{k}_{m+1} := LIMIT(cMPC_Umin{m+1}, rMPC_U_k{k}_{m+1} - (rMPC_AlphaStep * rMPC_G_k{k}_{m+1}), cMPC_Umax{m+1});")
                if k == 0:
                    lines.append(f"rMPC_U_k0_{m+1} := LIMIT(rObs_uPrev{m+1} - cMPC_DUmax{m+1}, rMPC_U_k0_{m+1}, rObs_uPrev{m+1} + cMPC_DUmax{m+1});")
                else:
                    lines.append(f"rMPC_U_k{k}_{m+1} := LIMIT(rMPC_U_k{k-1}_{m+1} - cMPC_DUmax{m+1}, rMPC_U_k{k}_{m+1}, rMPC_U_k{k-1}_{m+1} + cMPC_DUmax{m+1});")
        lines.append("")

    # Final Quadratic Objective Cost & KKT Gradient Norm
    lines.append("(* --- 3.5 FINAL QUADRATIC MPC COST FUNCTION J & KKT RESIDUAL NORM --- *)")
    lines.append("rMPC_CostStage := 0.0;")
    lines.append("rMPC_CostSlew := 0.0;")
    for k in range(0, 8):
        for i in range(1, 9):
            lines.append(f"rMPC_CostStage := rMPC_CostStage + (cMPC_Q{i} * (rMPC_X_k{k}_{i} - rMPC_Xref_k{k}_{i}) * (rMPC_X_k{k}_{i} - rMPC_Xref_k{k}_{i})) + (cMPC_R{i} * (rMPC_U_k{k}_{i} - rMPC_URef{i}) * (rMPC_U_k{k}_{i} - rMPC_URef{i}));")
            if k == 0:
                lines.append(f"rMPC_CostSlew := rMPC_CostSlew + (cMPC_S{i} * (rMPC_U_k0_{i} - rObs_uPrev{i}) * (rMPC_U_k0_{i} - rObs_uPrev{i}));")
            else:
                lines.append(f"rMPC_CostSlew := rMPC_CostSlew + (cMPC_S{i} * (rMPC_U_k{k}_{i} - rMPC_U_k{k-1}_{i}) * (rMPC_U_k{k}_{i} - rMPC_U_k{k-1}_{i}));")

    lines.append("rMPC_CostTerm := 0.0;")
    for i in range(1, 9):
        lines.append(f"rMPC_CostTerm := rMPC_CostTerm + (cMPC_P{i} * (rMPC_X_k8_{i} - rMPC_Xref_k8_{i}) * (rMPC_X_k8_{i} - rMPC_Xref_k8_{i}));")

    lines.append("rMPCOptimalCost := rMPC_CostStage + rMPC_CostSlew + rMPC_CostTerm;")
    lines.append("rMPC_GradNorm := SQRT((rMPC_G_k0_1 * rMPC_G_k0_1) + (rMPC_G_k0_2 * rMPC_G_k0_2) + (rMPC_G_k0_3 * rMPC_G_k0_3) + (rMPC_G_k0_4 * rMPC_G_k0_4) + (rMPC_G_k0_5 * rMPC_G_k0_5) + (rMPC_G_k0_6 * rMPC_G_k0_6) + (rMPC_G_k0_7 * rMPC_G_k0_7) + (rMPC_G_k0_8 * rMPC_G_k0_8));")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_mpc()
    print(f"p4_mpc length: {len(s):,} chars")
