# scratch/cnc_p5_mpc.py
# Phase 3: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Jerk Slew Limiting

def get_mpc_block():
    lines = []
    def add(t=""): lines.append(t)

    add("(* ==================================================================================================== *)")
    add("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD                           *)")
    add("(* Horizon N = 8, Control Inputs m = 6, Discrete States n = 8                                            *)")
    add("(* Cost Function: J = 0.5 * sum_{k=0}^{7} [ e(k)^T Q e(k) + u(k)^T R u(k) ] + 0.5 * e(8)^T P e(8)      *)")
    add("(* Backward Adjoint Costate Recursion: lambda(k) = A^T lambda(k+1) + Q e(k), lambda(8) = P e(8)          *)")
    add("(* Projected Gradient Descent (PGD) Update: u(k) := clamp(u(k) - alpha * [R u(k) + B^T lambda(k+1)])      *)")
    add("(* Slew Rate Clamping: Axis Jerk d3x/dt3 <= 50 [m/s3], Spindle Field-Oriented Current Vector Clamping      *)")
    add("(* ==================================================================================================== *)")
    add("")

    # Initial Condition k=0
    add("(* --- 3.1 Horizon Step k=0: Initialize States from Cyber-Physical Observer --- *)")
    for i in range(1, 9):
        add(f"rMPC_x{i}_k0 := r_x{i}_hat;")
        add(f"rMPC_e{i}_k0 := rMPC_x{i}_k0 - r_x{i}_ref;")
    add("")

    # Reset total cost accumulator
    add("rMPC_TotalCost_J := 0.0;")
    add("")

    # Forward Trajectory Simulation Steps k=0..7
    for k in range(0, 8):
        add(f"(* --- 3.2.{k+1} Forward State Propagation Step k={k} -> k={k+1} --- *)")
        # Compute x(k+1) = A*x(k) + B*u(k)
        for i in range(1, 9):
            a_terms = [f"(r_A{i}{j} * rMPC_x{j}_k{k})" for j in range(1, 9)]
            b_terms = [f"(r_B{i}{m} * rMPC_u{m}_k{k})" for m in range(1, 7)]
            add(f"rMPC_x{i}_k{k+1} := " + " + ".join(a_terms) + " + " + " + ".join(b_terms) + ";")
            add(f"rMPC_e{i}_k{k+1} := rMPC_x{i}_k{k+1} - r_x{i}_ref;")
        add("")
        # Stage Cost J_stage(k)
        q_stage = [f"(0.5 * rMPC_Q{i}{i} * rMPC_e{i}_k{k} * rMPC_e{i}_k{k})" for i in range(1, 9)]
        r_stage = [f"(0.5 * rMPC_R{m}{m} * rMPC_u{m}_k{k} * rMPC_u{m}_k{k})" for m in range(1, 7)]
        add(f"rMPC_TotalCost_J := rMPC_TotalCost_J + (" + " + ".join(q_stage) + ") + (" + " + ".join(r_stage) + ");")
        add("")

    # Terminal Cost at k=8
    add("(* --- 3.3 Terminal Cost Evaluation at Horizon Step k=8 --- *)")
    p_term = [f"(0.5 * rMPC_P{i}{i} * rMPC_e{i}_k8 * rMPC_e{i}_k8)" for i in range(1, 9)]
    add("rMPC_TotalCost_J := rMPC_TotalCost_J + (" + " + ".join(p_term) + ");")
    add("")

    # Backward Adjoint Costate Recursion: lambda(8) = P * e(8)
    add("(* --- 3.4 Backward Adjoint Costate Recursion --- *)")
    add("(* Terminal Costate Boundary Condition: lambda(8) = P * e(8) *)")
    for i in range(1, 9):
        add(f"rMPC_lam{i}_k8 := rMPC_P{i}{i} * rMPC_e{i}_k8;")
    add("")

    # Costate backward recursion for k = 7 down to 0
    for k in range(7, -1, -1):
        add(f"(* Costate Backward Step k={k}: lambda(k) = A^T * lambda(k+1) + Q * e(k) *)")
        for i in range(1, 9):
            # A^T: row i of A^T is column i of A! So sum_j A_ji * lambda_j(k+1)
            at_terms = [f"(r_A{j}{i} * rMPC_lam{j}_k{k+1})" for j in range(1, 9)]
            add(f"rMPC_lam{i}_k{k} := " + " + ".join(at_terms) + f" + (rMPC_Q{i}{i} * rMPC_e{i}_k{k});")
        add("")

    # Projected Gradient Descent Update for k=0..7
    add("(* --- 3.5 Projected Gradient Descent (PGD) Control Input Update --- *)")
    u_bounds = [
        ("X feed velocity", -30.0, 30.0),
        ("X2 dual-drive skew trim", -1.5, 1.5),
        ("Y feed velocity", -30.0, 30.0),
        ("Z ram feed velocity", -25.0, 25.0),
        ("Spindle speed variation", -3600.0, 3600.0),
        ("Hydrostatic rail valve", 35.0, 75.0)
    ]

    for k in range(0, 8):
        add(f"(* Gradient & Control Update Step k={k} *)")
        for m in range(1, 7):
            # grad = R_mm * u_m(k) + B^T * lambda(k+1) -> B^T row m is column m of B: sum_i B_im * lambda_i(k+1)
            bt_terms = [f"(r_B{i}{m} * rMPC_lam{i}_k{k+1})" for i in range(1, 9)]
            add(f"rMPC_grad_u{m}_k{k} := (rMPC_R{m}{m} * rMPC_u{m}_k{k}) + " + " + ".join(bt_terms) + ";")
            add(f"rMPC_u{m}_k{k} := rMPC_u{m}_k{k} - (rMPC_Alpha_PGD * rMPC_grad_u{m}_k{k});")
            # Clamping
            name, u_min, u_max = u_bounds[m-1]
            add(f"IF (rMPC_u{m}_k{k} > {u_max:.1f}) THEN")
            add(f"    rMPC_u{m}_k{k} := {u_max:.1f}; (* Upper bound {name} *)")
            add(f"ELSIF (rMPC_u{m}_k{k} < {u_min:.1f}) THEN")
            add(f"    rMPC_u{m}_k{k} := {u_min:.1f}; (* Lower bound {name} *)")
            add("END_IF;")
        add("")

    # Second unrolled PGD iteration pass for tighter optimal convergence!
    add("(* --- 3.6 Unrolled PGD Iteration Pass 2 (Refined Quadratic Convergence) --- *)")
    for k in range(0, 8):
        # Re-propagate forward
        for i in range(1, 9):
            a_terms = [f"(r_A{i}{j} * rMPC_x{j}_k{k})" for j in range(1, 9)]
            b_terms = [f"(r_B{i}{m} * rMPC_u{m}_k{k})" for m in range(1, 7)]
            add(f"rMPC_x{i}_k{k+1} := " + " + ".join(a_terms) + " + " + " + ".join(b_terms) + ";")
            add(f"rMPC_e{i}_k{k+1} := rMPC_x{i}_k{k+1} - r_x{i}_ref;")
    add("")

    # Backward pass 2
    for i in range(1, 9):
        add(f"rMPC_lam{i}_k8 := rMPC_P{i}{i} * rMPC_e{i}_k8;")
    for k in range(7, -1, -1):
        for i in range(1, 9):
            at_terms = [f"(r_A{j}{i} * rMPC_lam{j}_k{k+1})" for j in range(1, 9)]
            add(f"rMPC_lam{i}_k{k} := " + " + ".join(at_terms) + f" + (rMPC_Q{i}{i} * rMPC_e{i}_k{k});")
    add("")

    # Gradient update pass 2
    for k in range(0, 8):
        for m in range(1, 7):
            bt_terms = [f"(r_B{i}{m} * rMPC_lam{i}_k{k+1})" for i in range(1, 9)]
            add(f"rMPC_grad_u{m}_k{k} := (rMPC_R{m}{m} * rMPC_u{m}_k{k}) + " + " + ".join(bt_terms) + ";")
            add(f"rMPC_u{m}_k{k} := rMPC_u{m}_k{k} - (0.5 * rMPC_Alpha_PGD * rMPC_grad_u{m}_k{k});")
            name, u_min, u_max = u_bounds[m-1]
            add(f"IF (rMPC_u{m}_k{k} > {u_max:.1f}) THEN")
            add(f"    rMPC_u{m}_k{k} := {u_max:.1f};")
            add(f"ELSIF (rMPC_u{m}_k{k} < {u_min:.1f}) THEN")
            add(f"    rMPC_u{m}_k{k} := {u_min:.1f};")
            add("END_IF;")
    add("")

    # Apply Optimal Control u(0) to Active Control Variables with Jerk Limiting
    add("(* --- 3.7 Receding Horizon Control Application & Dynamic Jerk Limiting --- *)")
    add("(* Feed Axis X Jerk Limiter (d3x/dt3 <= 50 m/s3) *)")
    add("rMathTemp1 := (rMPC_u1_k0 - (2.0 * r_u1_prev) + r_u1_prev2) / (rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("IF (rMathTemp1 > rMax_Jerk_Limit) THEN")
    add("    r_u1_cmd := (2.0 * r_u1_prev) - r_u1_prev2 + (rMax_Jerk_Limit * rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("ELSIF (rMathTemp1 < -rMax_Jerk_Limit) THEN")
    add("    r_u1_cmd := (2.0 * r_u1_prev) - r_u1_prev2 - (rMax_Jerk_Limit * rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("ELSE")
    add("    r_u1_cmd := rMPC_u1_k0;")
    add("END_IF;")
    add("r_u1_prev2 := r_u1_prev;")
    add("r_u1_prev  := r_u1_cmd;")
    add("")

    add("(* Feed Axis X2 Dual-Drive Skew Trim *)")
    add("r_u2_cmd := rMPC_u2_k0;")
    add("r_u2_prev2 := r_u2_prev;")
    add("r_u2_prev  := r_u2_cmd;")
    add("")

    add("(* Feed Axis Y Jerk Limiter *)")
    add("rMathTemp2 := (rMPC_u3_k0 - (2.0 * r_u3_prev) + r_u3_prev2) / (rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("IF (rMathTemp2 > rMax_Jerk_Limit) THEN")
    add("    r_u3_cmd := (2.0 * r_u3_prev) - r_u3_prev2 + (rMax_Jerk_Limit * rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("ELSIF (rMathTemp2 < -rMax_Jerk_Limit) THEN")
    add("    r_u3_cmd := (2.0 * r_u3_prev) - r_u3_prev2 - (rMax_Jerk_Limit * rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("ELSE")
    add("    r_u3_cmd := rMPC_u3_k0;")
    add("END_IF;")
    add("r_u3_prev2 := r_u3_prev;")
    add("r_u3_prev  := r_u3_cmd;")
    add("")

    add("(* Feed Axis Z Ram Jerk Limiter *)")
    add("rMathTemp3 := (rMPC_u4_k0 - (2.0 * r_u4_prev) + r_u4_prev2) / (rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("IF (rMathTemp3 > rMax_Jerk_Limit) THEN")
    add("    r_u4_cmd := (2.0 * r_u4_prev) - r_u4_prev2 + (rMax_Jerk_Limit * rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("ELSIF (rMathTemp3 < -rMax_Jerk_Limit) THEN")
    add("    r_u4_cmd := (2.0 * r_u4_prev) - r_u4_prev2 - (rMax_Jerk_Limit * rCycleDeltaTime_s * rCycleDeltaTime_s);")
    add("ELSE")
    add("    r_u4_cmd := rMPC_u4_k0;")
    add("END_IF;")
    add("r_u4_prev2 := r_u4_prev;")
    add("r_u4_prev  := r_u4_cmd;")
    add("")

    add("(* Spindle Speed Modulation u5 & Hydrostatic Valve u6 *)")
    add("r_u5_cmd := rMPC_u5_k0;")
    add("r_u6_cmd := rMPC_u6_k0;")
    add("")

    add("(* Spindle Motor Field-Oriented Stator Current Vector Clamping (I_max = 42.0 A) *)")
    add("rMathTemp4 := SQRT((rSpindleCurrent_Id_Act * rSpindleCurrent_Id_Act) + (rSpindleCurrent_Iq_Act * rSpindleCurrent_Iq_Act));")
    add("IF (rMathTemp4 > 42.0) THEN")
    add("    rSet_SpindleTorque_Limit := (42.0 / rMathTemp4) * 120.0; (* Scale torque limit to protect windings *)")
    add("ELSE")
    add("    rSet_SpindleTorque_Limit := 120.0; (* Nominal 120 Nm peak continuous torque *)")
    add("END_IF;")
    add("")

    return "\n".join(lines)
