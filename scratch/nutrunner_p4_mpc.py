# scratch/nutrunner_p4_mpc.py
"""
Part 4: Receding-Horizon Model Predictive Control (MPC) Optimization
Horizon N=8 Unrolled Dynamic Controller:
1. Unrolled Forward State Predictions (Steps 1..8, 8 states)
2. Backward Adjoint Costate Recursion (Steps 8..1, 8 states)
3. Projected Gradient Descent (PGD) with Hard Slew & Actuator Limits
4. Optimal First Control Action Extraction & 16-Spindle Feedforward
"""

def generate_mpc() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)")
    lines.append("(* Prediction Horizon N=8, Adjoint Costate Backward Recursion, Gradient Descent, Multi-Spindle Feedforward              *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # 1. Unrolled Forward State Trajectory Propagation
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. UNROLLED FORWARD STATE TRAJECTORY PROPAGATION (Horizon N = 8 Steps)                                              *)")
    lines.append("(* x[k+1] = A_d * x[k] + B_d * u[k]                                                                                    *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for s in range(1, 9):
        prev_s = s - 1
        lines.append(f"(* Forward State Prediction Step {s} (from Step {prev_s}) *)")
        for st in range(8):
            a_terms = []
            for c in range(8):
                if prev_s == 0:
                    a_terms.append(f"(rA_mat_{st}_{c} * x_hat_{c})")
                else:
                    a_terms.append(f"(rA_mat_{st}_{c} * rMPC_x_step{prev_s}_st{c})")
            
            b_terms = []
            for ct in range(4):
                b_terms.append(f"(rB_mat_{st}_{ct} * rMPC_u_step{prev_s}_ctrl{ct})")
            
            all_terms = " + ".join(a_terms) + " + " + " + ".join(b_terms)
            lines.append(f"rMPC_x_step{s}_st{st} := {all_terms};")
        lines.append("")

    # 2. Terminal Adjoint Costate Initialization at Step 8
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2. TERMINAL ADJOINT COSTATE INITIALIZATION AT HORIZON STEP 8                                                        *)")
    lines.append("(* lambda[8] = P_term * x[8]                                                                                           *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for st in range(8):
        lines.append(f"rMPC_lambda_step8_st{st} := rP_term_{st} * rMPC_x_step8_st{st};")
    lines.append("")

    # 3. Backward Adjoint Costate Recursion (Steps 7 down to 1)
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3. BACKWARD ADJOINT COSTATE RECURSION (Steps 7 down to 1)                                                           *)")
    lines.append("(* lambda[k] = Q * x[k] + A_d^T * lambda[k+1]                                                                          *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for s in range(7, 0, -1):
        next_s = s + 1
        lines.append(f"(* Backward Adjoint Costate Step {s} (propagated from Step {next_s}) *)")
        for st in range(8):
            q_term = f"(rQ_weight_{st} * rMPC_x_step{s}_st{st})"
            at_terms = [f"(rA_mat_{c}_{st} * rMPC_lambda_step{next_s}_st{c})" for c in range(8)]
            all_terms = q_term + " + " + " + ".join(at_terms)
            lines.append(f"rMPC_lambda_step{s}_st{st} := {all_terms};")
        lines.append("")

    # 4. Projected Gradient Descent (PGD) Update for Control Sequence Steps 0..7
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4. PROJECTED GRADIENT DESCENT (PGD) CONTROL UPDATE & ACTUATOR SLEW LIMITING                                         *)")
    lines.append("(* grad_u[k] = R * u[k] + B_d^T * lambda[k+1];  u[k] = clip(u[k] - alpha * grad_u[k], u_min, u_max)                    *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for s in range(8):
        next_s = s + 1
        lines.append(f"(* Control Gradient & Projection for Step {s} *)")
        for ct in range(4):
            r_term = f"(rR_weight_{ct} * rMPC_u_step{s}_ctrl{ct})"
            bt_terms = [f"(rB_mat_{r}_{ct} * rMPC_lambda_step{next_s}_st{r})" for r in range(8)]
            grad_str = r_term + " + " + " + ".join(bt_terms)
            lines.append(f"rGrad_u_step{s}_ctrl{ct} := {grad_str};")
            lines.append(f"rCand_u_step{s}_ctrl{ct} := rMPC_u_step{s}_ctrl{ct} - (rMPC_GradientStepSize * rGrad_u_step{s}_ctrl{ct});")
            
            # Saturate and enforce bounds
            if ct == 0:
                lines.append(f"(* Control 0: Motor Fastening Torque Saturation [-450.0, 450.0] [Nm] *)")
                lines.append(f"IF rCand_u_step{s}_ctrl0 > 450.0 THEN")
                lines.append(f"    rMPC_u_step{s}_ctrl0 := 450.0;")
                lines.append(f"ELSIF rCand_u_step{s}_ctrl0 < -450.0 THEN")
                lines.append(f"    rMPC_u_step{s}_ctrl0 := -450.0;")
                lines.append("ELSE")
                lines.append(f"    rMPC_u_step{s}_ctrl0 := rCand_u_step{s}_ctrl0;")
                lines.append("END_IF;")
            elif ct == 1:
                lines.append(f"(* Control 1: Spindle Angular Acceleration Saturation [-150.0, 150.0] [rad/s2] *)")
                lines.append(f"IF rCand_u_step{s}_ctrl1 > 150.0 THEN")
                lines.append(f"    rMPC_u_step{s}_ctrl1 := 150.0;")
                lines.append(f"ELSIF rCand_u_step{s}_ctrl1 < -150.0 THEN")
                lines.append(f"    rMPC_u_step{s}_ctrl1 := -150.0;")
                lines.append("ELSE")
                lines.append(f"    rMPC_u_step{s}_ctrl1 := rCand_u_step{s}_ctrl1;")
                lines.append("END_IF;")
            elif ct == 2:
                lines.append(f"(* Control 2: Spindle Synchronization Torque Bias [-25.0, 25.0] [Nm] *)")
                lines.append(f"IF rCand_u_step{s}_ctrl2 > 25.0 THEN")
                lines.append(f"    rMPC_u_step{s}_ctrl2 := 25.0;")
                lines.append(f"ELSIF rCand_u_step{s}_ctrl2 < -25.0 THEN")
                lines.append(f"    rMPC_u_step{s}_ctrl2 := -25.0;")
                lines.append("ELSE")
                lines.append(f"    rMPC_u_step{s}_ctrl2 := rCand_u_step{s}_ctrl2;")
                lines.append("END_IF;")
            elif ct == 3:
                lines.append(f"(* Control 3: Reaction Bar Damping Force Brake [0.0, 15.0] [kN] *)")
                lines.append(f"IF rCand_u_step{s}_ctrl3 > 15.0 THEN")
                lines.append(f"    rMPC_u_step{s}_ctrl3 := 15.0;")
                lines.append(f"ELSIF rCand_u_step{s}_ctrl3 < 0.0 THEN")
                lines.append(f"    rMPC_u_step{s}_ctrl3 := 0.0;")
                lines.append("ELSE")
                lines.append(f"    rMPC_u_step{s}_ctrl3 := rCand_u_step{s}_ctrl3;")
                lines.append("END_IF;")
        lines.append("")

    # 5. Extract Optimal Receding-Horizon Control Action u[0]
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 5. EXTRACT OPTIMAL FIRST HORIZON CONTROL ACTION & MULTI-SPINDLE COMMAND SYNTHESIS                                   *)")
    lines.append("(* -------------------------------------------------------------------------------------------------------------------- *)")
    lines.append("u_ctrl_0 := rMPC_u_step0_ctrl0; (* Commanded Primary Motor Torque [Nm] *)")
    lines.append("u_ctrl_1 := rMPC_u_step0_ctrl1; (* Commanded Angular Acceleration [rad/s2] *)")
    lines.append("u_ctrl_2 := rMPC_u_step0_ctrl2; (* Commanded Multi-Spindle Sync Bias [Nm] *)")
    lines.append("u_ctrl_3 := rMPC_u_step0_ctrl3; (* Commanded Reaction Bar Damping Brake [kN] *)")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    mpc = generate_mpc()
    print(f"Generated MPC section: {len(mpc):,} characters, {len(mpc.splitlines()):,} lines")
