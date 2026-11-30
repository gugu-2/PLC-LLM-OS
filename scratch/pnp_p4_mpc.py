# scratch/pnp_p4_mpc.py
"""
Phase 4: Receding-Horizon MPC Optimization with Unrolled PGD & Actuator Slew Limits
System: High-Speed Multi-Head Surface Mount Technology (SMT) Component Pick-and-Place Machine
Features:
- Unrolled Prediction Horizon N = 8
- Forward State Trajectory Propagation x[k+1] = A*x[k] + B*u[k]
- Backward Adjoint Costate Vector Recursion lambda[k] = Q*(x[k] - x_ref) + A^T * lambda[k+1]
- Terminal Cost Evaluation lambda[N] = P*(x[N] - x_ref)
- Projected Gradient Descent (PGD) Control Input Update: u[k] = u[k] - alpha * (R*u[k] + B^T * lambda[k+1])
- Linear Motor Thrust Current Clamping [-25.0 A, +25.0 A]
- 3rd-Order Kinematic Jerk Slew Limiting (d3x/dt3 <= 500 m/s3)
"""

def generate_mpc():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* --- 1. INITIALIZE MPC HORIZON STATE TRAJECTORY AT k=0 WITH CURRENT OBSERVER ESTIMATES --- *)")
    for s in range(8):
        a(f"fMPC_X_Trajectory_k0_s{s} := fState_x_hat_{s};")
    a("")

    a("(* --- 2. UNROLLED FORWARD STATE TRAJECTORY PREDICTION (k = 0 to 7) --- *)")
    for k in range(8):
        k_next = k + 1
        a(f"(* --- Prediction Step k = {k} -> {k_next} --- *)")
        for r in range(8):
            terms_A = [f"(fA_Mat_{r}_{c} * fMPC_X_Trajectory_k{k}_s{c})" for c in range(8)]
            terms_B = [f"(fB_Mat_{r}_{c} * fMPC_U_Trajectory_k{k}_u{c})" for c in range(4)]
            expr = " + ".join(terms_A + terms_B)
            a(f"fMPC_X_Trajectory_k{k_next}_s{r} := {expr};")
        a("")

    a("(* --- 3. TERMINAL COSTATE EVALUATION AT k = 8 (lambda[8] = P * (x[8] - x_ref)) --- *)")
    for s in range(8):
        # Target reference is zero error or target setpoint for positions (s=0,2,4,6) and zero velocity (s=1,3,5,7)
        if s == 0:
            ref = "fCompensatedGantry_X_H01_um"
        elif s == 2:
            ref = "fCompensatedGantry_X_H01_um"
        elif s == 4:
            ref = "fCompensatedGantry_Y_H01_um"
        elif s == 6:
            ref = "fCompensatedGantry_Y_H01_um"
        else:
            ref = "0.0"
        a(f"fMPC_Costate_Lambda_k8_s{s} := fMPC_P_Terminal_s{s} * (fMPC_X_Trajectory_k8_s{s} - {ref});")
    a("")

    a("(* --- 4. BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)")
    a("(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)")
    for k in range(7, -1, -1):
        k_next = k + 1
        a(f"(* --- Backward Adjoint Step k = {k} (from k+1 = {k_next}) --- *)")
        for r in range(8):
            if r == 0:
                ref = "fCompensatedGantry_X_H01_um"
            elif r == 2:
                ref = "fCompensatedGantry_X_H01_um"
            elif r == 4:
                ref = "fCompensatedGantry_Y_H01_um"
            elif r == 6:
                ref = "fCompensatedGantry_Y_H01_um"
            else:
                ref = "0.0"
            # A^T multiplication: row r of A^T is column r of A
            terms_AT = [f"(fA_Mat_{c}_{r} * fMPC_Costate_Lambda_k{k_next}_s{c})" for c in range(8)]
            expr_AT = " + ".join(terms_AT)
            a(f"fMPC_Costate_Lambda_k{k}_s{r} := (fMPC_Q_Diagonal_s{r} * (fMPC_X_Trajectory_k{k}_s{r} - {ref})) + ({expr_AT});")
        a("")

    a("(* --- 5. PROJECTED GRADIENT DESCENT (PGD) & ACTUATOR COMMAND UPDATES --- *)")
    a("(* Gradient: grad_J = R * u[k] + B^T * lambda[k+1] *)")
    a("(* Update: u_cand = u[k] - alpha * grad_J *)")
    for k in range(8):
        k_next = k + 1
        a(f"(* --- Control Trajectory Optimization Step k = {k} --- *)")
        for u in range(4):
            # B^T multiplication: row u of B^T is column u of B
            terms_BT = [f"(fB_Mat_{c}_{u} * fMPC_Costate_Lambda_k{k_next}_s{c})" for c in range(8)]
            expr_BT = " + ".join(terms_BT)
            a(f"fMPC_Gradient_k{k}_u{u} := (fMPC_R_Diagonal_u{u} * fMPC_U_Trajectory_k{k}_u{u}) + ({expr_BT});")
            a(f"fMPC_U_Trajectory_k{k}_u{u} := fMPC_U_Trajectory_k{k}_u{u} - (fMPC_StepSize_Alpha * fMPC_Gradient_k{k}_u{u});")
            a(f"IF fMPC_U_Trajectory_k{k}_u{u} > fMPC_ThrustLimit_Max_A THEN")
            a(f"    fMPC_U_Trajectory_k{k}_u{u} := fMPC_ThrustLimit_Max_A;")
            a(f"ELSIF fMPC_U_Trajectory_k{k}_u{u} < fMPC_ThrustLimit_Min_A THEN")
            a(f"    fMPC_U_Trajectory_k{k}_u{u} := fMPC_ThrustLimit_Min_A;")
            a(f"END_IF;")
        a("")

    a("(* --- 6. RECEDING HORIZON ACTUATION INJECTION & JERK SLEW LIMITATION --- *)")
    a("(* Apply unrolled k=0 optimized control directly to linear motors if system is running *)")
    axes = [
        ("X1", 0, "fGantryThrustCurrent_X1_A"),
        ("X2", 1, "fGantryThrustCurrent_X2_A"),
        ("Y1", 2, "fGantryThrustCurrent_Y1_A"),
        ("Y2", 3, "fGantryThrustCurrent_Y2_A"),
    ]
    a("IF bSystemRunning AND NOT bSystemFaulted AND bSafetySystemOk THEN")
    for axis, u_idx, var_out in axes:
        a(f"    (* Axis {axis} Jerk Limiting: Slew rate limit = 500 [m/s3] * mass / Force_factor *)")
        a(f"    IF (fMPC_U_Trajectory_k0_u{u_idx} - {var_out}) > (fMPC_MaxJerkLimit_mps3 * 0.001 * 0.1) THEN")
        a(f"        {var_out} := {var_out} + (fMPC_MaxJerkLimit_mps3 * 0.001 * 0.1);")
        a(f"    ELSIF ({var_out} - fMPC_U_Trajectory_k0_u{u_idx}) > (fMPC_MaxJerkLimit_mps3 * 0.001 * 0.1) THEN")
        a(f"        {var_out} := {var_out} - (fMPC_MaxJerkLimit_mps3 * 0.001 * 0.1);")
        a("    ELSE")
        a(f"        {var_out} := fMPC_U_Trajectory_k0_u{u_idx};")
        a("    END_IF;")
    a("ELSE")
    a("    (* Safe Demanded Thrust Inactive *)")
    a("    fGantryThrustCurrent_X1_A := 0.0;")
    a("    fGantryThrustCurrent_X2_A := 0.0;")
    a("    fGantryThrustCurrent_Y1_A := 0.0;")
    a("    fGantryThrustCurrent_Y2_A := 0.0;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_mpc()
    print(f"Phase 4 Generated: {len(content)} characters, {len(content.splitlines())} lines.")
