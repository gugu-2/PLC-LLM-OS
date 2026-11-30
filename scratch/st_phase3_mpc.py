# scratch/st_phase3_mpc.py
"""
Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization with Unrolled PGD
"""

def generate_phase3(num_iterations=2):
    lines = []
    def add(t=""): lines.append(t)

    add("(* ==================================================================================================== *)")
    add("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS          === *)")
    add("(* ==================================================================================================== *)")
    add("(* Multivariable Constrained Model Predictive Control: 8 States, 6 Control Inputs, Horizon N = 8      *)")
    add("(* Fully unrolled Projected Gradient Descent (PGD) with Adjoint Costate Backpropagation & Slew Limiting *)")
    add("")
    add("(* Initialize horizon warm-start from previous control state *)")
    for j in range(1, 9):
        for m in range(1, 7):
            add(f"r_u{m}_h{j} := r_u{m}_prev;")

    for it in range(1, num_iterations + 1):
        add("")
        add("(* ---------------------------------------------------------------------------------------------------- *)")
        add(f"(* PROJECTED GRADIENT DESCENT ITERATION {it} OF {num_iterations}                                                     *)")
        add("(* ---------------------------------------------------------------------------------------------------- *)")

        # 1. Forward State Rollout
        for j in range(1, 9):
            add(f"(* Iteration {it} - Forward State Rollout Step j = {j} *)")
            for i in range(1, 9):
                if j == 1:
                    a_terms = " + ".join([f"(r_A{i}{k} * r_x{k}_hat)" for k in range(1, 9)])
                else:
                    a_terms = " + ".join([f"(r_A{i}{k} * r_x{k}_h{j-1})" for k in range(1, 9)])
                b_terms = " + ".join([f"(r_B{i}{m} * r_u{m}_h{j})" for m in range(1, 7)])
                add(f"r_x{i}_h{j} := {a_terms} + {b_terms};")

        # 2. Backward Adjoint Terminal Condition j = 8
        add("")
        add(f"(* Iteration {it} - Backward Adjoint Terminal Condition Step j = 8 (Terminal Cost P) *)")
        for i in range(1, 9):
            add(f"r_adj{i}_h8 := r_P_Weight_{i} * (r_x{i}_h8 - r_x{i}_ref);")

        # 3. Backward Adjoint Recursion j = 7 down to 1
        for j in range(7, 0, -1):
            add("")
            add(f"(* Iteration {it} - Backward Adjoint Recursion Step j = {j}: lambda = A^T * lambda_next + Q * (x - x_ref) *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"(r_A{k}{i} * r_adj{k}_h{j+1})" for k in range(1, 9)])
                add(f"r_adj{i}_h{j} := ({a_terms}) + r_Q_Weight_{i} * (r_x{i}_h{j} - r_x{i}_ref);")

        # 4. Gradient Computation, Update, Box Projections and Slew Rate Limits
        for j in range(1, 9):
            add("")
            add(f"(* Iteration {it} - Control Gradient, Projection & Slew Limiting Step j = {j} *)")
            for m in range(1, 7):
                if j == 1:
                    slew_expr = f"(2.0 * r_u{m}_h1 - r_u{m}_prev - r_u{m}_h2)"
                    u_base = f"r_u{m}_prev"
                elif j == 8:
                    slew_expr = f"(2.0 * r_u{m}_h8 - r_u{m}_h7 - r_u{m}_h8)"
                    u_base = f"r_u{m}_h7"
                else:
                    slew_expr = f"(2.0 * r_u{m}_h{j} - r_u{m}_h{j-1} - r_u{m}_h{j+1})"
                    u_base = f"r_u{m}_h{j-1}"

                b_terms = " + ".join([f"(r_B{k}{m} * r_adj{k}_h{j})" for k in range(1, 9)])
                add(f"r_grad{m}_h{j} := (r_R_Weight_{m} * r_u{m}_h{j}) + ({b_terms}) + (r_S_Weight_{m} * {slew_expr});")
                add(f"r_u{m}_h{j} := r_u{m}_h{j} - (r_MPC_AlphaStep * r_grad{m}_h{j});")
                add(f"IF r_u{m}_h{j} < r_u{m}_Min THEN r_u{m}_h{j} := r_u{m}_Min; ELSIF r_u{m}_h{j} > r_u{m}_Max THEN r_u{m}_h{j} := r_u{m}_Max; END_IF;")
                add(f"IF (r_u{m}_h{j} - {u_base}) > r_u{m}_SlewMax THEN")
                add(f"    r_u{m}_h{j} := {u_base} + r_u{m}_SlewMax;")
                add(f"ELSIF (r_u{m}_h{j} - {u_base}) < -r_u{m}_SlewMax THEN")
                add(f"    r_u{m}_h{j} := {u_base} - r_u{m}_SlewMax;")
                add(f"END_IF;")

    add("")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("(* ASSIGN HORIZON STEP 1 OPTIMAL CONTROLS TO PHYSICAL ACTUATOR COMMAND REGISTERS                       *)")
    add("(* ---------------------------------------------------------------------------------------------------- *)")
    add("r_u1_prev := r_u1_h1;")
    add("r_u2_prev := r_u2_h1;")
    add("r_u3_prev := r_u3_h1;")
    add("r_u4_prev := r_u4_h1;")
    add("r_u5_prev := r_u5_h1;")
    add("r_u6_prev := r_u6_h1;")
    add("")
    add("(* Map optimal controls to output command signals *)")
    add("rServoRam_TorqueCommand_Nm := r_u1_h1; (* Main ram servo torque feedforward [N*m] *)")
    add("rServoRam_SpeedSetpoint_rpm := r_u2_h1; (* Main ram angular speed reference [rpm] *)")
    add("rCushion_FL_ValveCommand_pct := r_u3_h1 + r_u4_h1; (* Front-Left cushion valve command [%] *)")
    add("rCushion_FR_ValveCommand_pct := r_u3_h1 - r_u4_h1; (* Front-Right cushion valve command [%] *)")
    add("rCushion_RL_ValveCommand_pct := r_u3_h1 + r_u4_h1; (* Rear-Left cushion valve command [%] *)")
    add("rCushion_RR_ValveCommand_pct := r_u3_h1 - r_u4_h1; (* Rear-Right cushion valve command [%] *)")
    add("rTransfer_AdvanceVelocity_mm_s := rTransfer_AdvanceVelocity_mm_s + (r_u5_h1 * rCycleDeltaT_s); (* Transfer rail velocity [mm/s] *)")
    add("rDrawingDepthCorrection_mm := r_u6_h1; (* Adaptive BDC micro-trim correction [mm] *)")
    add("")

    return "\n".join(lines)

if __name__ == "__main__":
    p3 = generate_phase3(num_iterations=2)
    print("Phase 3 length (2 iters):", len(p3))
