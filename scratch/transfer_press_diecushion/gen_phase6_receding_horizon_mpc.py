#!/usr/bin/env python3
"""
gen_phase6_receding_horizon_mpc.py
Generates Phase 5: Receding-Horizon Model Predictive Control (MPC, N=8) Optimization.
Unrolled analytical prediction trajectory, adjoint Pontryagin costate propagation,
analytical quadratic gradients, and Projected Gradient Descent (PGD) with physical box & slew rate constraints.
"""

def generate_mpc_optimization() -> str:
    lines = []
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 5: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) OPTIMIZATION                    *)\n")
    lines.append("(* Mathematical Formulation:                                                                     *)\n")
    lines.append("(*   Min J(U) = Sum_{k=0..7} [ X[k]'*Q*X[k] + U[k]'*R*U[k] ] + X[8]'*P*X[8]                      *)\n")
    lines.append("(*   s.t.  X[k+1] = A * X[k] + B * U[k]                                                          *)\n")
    lines.append("(*         Lambda[8] = P * X[8]                                                                  *)\n")
    lines.append("(*         Lambda[k] = A'*Lambda[k+1] + Q*X[k]                                                   *)\n")
    lines.append("(*         GradU[k]  = R*U[k] + B'*Lambda[k+1]                                                   *)\n")
    lines.append("(*         U[k] := Proj( U[k] - Alpha * GradU[k] )                                               *)\n")
    lines.append("(* ============================================================================================== *)\n\n")

    # 5.1 Initialize Horizon Base State
    lines.append("(* --- 5.1 Initialize Base State at Prediction Step 0 --- *)\n")
    for i in range(1, 9):
        lines.append(f"r_PredictedStateTrajectory_X[0, {i}] := r_StateVector_X_Next[{i}];\n")
    lines.append("\n")

    # Warm-start control trajectory (shifted horizon)
    lines.append("(* --- Warm-Start Control Trajectory (Shifted Horizon) --- *)\n")
    for k in range(0, 7):
        for i in range(1, 9):
            lines.append(f"r_PredictedControlTrajectory_U[{k}, {i}] := r_PredictedControlTrajectory_U[{k+1}, {i}];\n")
    for i in range(1, 9):
        lines.append(f"r_PredictedControlTrajectory_U[7, {i}] := 0.0; (* Zero-decay terminal input *)\n")
    lines.append("\n")

    # Unrolled PGD Iterations Loop
    lines.append("(* --- 5.2 Projected Gradient Descent (PGD) Real-Time Optimization Iterations --- *)\n")
    lines.append("FOR di_PGD_IterationCounter := 1 TO di_PGD_MaxIterations DO\n\n")

    # Forward State Prediction Unrolled over N=8 steps
    lines.append("    (* ========================================================================================= *)\n")
    lines.append("    (* 5.2.1 FORWARD STATE PREDICTION TRAJECTORY: X[k+1] = A * X[k] + B * U[k]                   *)\n")
    lines.append("    (* ========================================================================================= *)\n")
    for k in range(0, 8):
        lines.append(f"    (* --- Prediction Horizon Step {k} -> {k+1} --- *)\n")
        for i in range(1, 9):
            a_terms = " + ".join([f"(a_StateMatrix_A[{i}, {j}] * r_PredictedStateTrajectory_X[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(b_InputMatrix_B[{i}, {j}] * r_PredictedControlTrajectory_U[{k}, {j}])" for j in range(1, 9)])
            lines.append(f"    r_PredictedStateTrajectory_X[{k+1}, {i}] := ({a_terms}) +\n")
            lines.append(f"                                               ({b_terms});\n")
        lines.append("\n")

    # Compute Total Quadratic Cost J
    lines.append("    (* ========================================================================================= *)\n")
    lines.append("    (* 5.2.2 TOTAL QUADRATIC OBJECTIVE COST EVALUATION J                                         *)\n")
    lines.append("    (* ========================================================================================= *)\n")
    lines.append("    r_MPC_ObjectiveCost_Current := 0.0;\n")
    for k in range(0, 8):
        q_sum = " + ".join([f"(r_PredictedStateTrajectory_X[{k}, {i}] * r_PredictedStateTrajectory_X[{k}, {i}] * q_StatePenaltyDiagonal_Q[{i}])" for i in range(1, 9)])
        r_sum = " + ".join([f"(r_PredictedControlTrajectory_U[{k}, {i}] * r_PredictedControlTrajectory_U[{k}, {i}] * r_ControlPenaltyDiagonal_R[{i}])" for i in range(1, 9)])
        lines.append(f"    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ({q_sum}) +\n")
        lines.append(f"                                                              ({r_sum});\n")
    p_sum = " + ".join([f"(r_PredictedStateTrajectory_X[8, {i}] * r_PredictedStateTrajectory_X[8, {i}] * p_TerminalCostDiagonal_P[{i}])" for i in range(1, 9)])
    lines.append(f"    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ({p_sum});\n\n")

    # Backward Pontryagin Adjoint Costate Propagation
    lines.append("    (* ========================================================================================= *)\n")
    lines.append("    (* 5.2.3 BACKWARD PONTRYAGIN ADJOINT COSTATE PROPAGATION                                     *)\n")
    lines.append("    (* Terminal Condition: Lambda[8] = P * X[8]                                                  *)\n")
    lines.append("    (* Backward Step:      Lambda[k] = A'*Lambda[k+1] + Q*X[k]                                   *)\n")
    lines.append("    (* ========================================================================================= *)\n")
    for i in range(1, 9):
        lines.append(f"    r_AdjointCostate_Lambda[8, {i}] := p_TerminalCostDiagonal_P[{i}] * r_PredictedStateTrajectory_X[8, {i}];\n")
    lines.append("\n")

    for k in range(7, -1, -1):
        lines.append(f"    (* Backward Costate Step {k} --- *)\n")
        for i in range(1, 9):
            at_terms = " + ".join([f"(a_StateMatrix_A[{j}, {i}] * r_AdjointCostate_Lambda[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"    r_AdjointCostate_Lambda[{k}, {i}] := ({at_terms}) +\n")
            lines.append(f"                                       (q_StatePenaltyDiagonal_Q[{i}] * r_PredictedStateTrajectory_X[{k}, {i}]);\n")
        lines.append("\n")

    # Analytical Cost Gradient Evaluation
    lines.append("    (* ========================================================================================= *)\n")
    lines.append("    (* 5.2.4 ANALYTICAL COST GRADIENT EVALUATION: GradU[k] = R*U[k] + B'*Lambda[k+1]             *)\n")
    lines.append("    (* ========================================================================================= *)\n")
    for k in range(0, 8):
        lines.append(f"    (* Gradient Evaluation Step {k} --- *)\n")
        for i in range(1, 9):
            bt_terms = " + ".join([f"(b_InputMatrix_B[{j}, {i}] * r_AdjointCostate_Lambda[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"    r_ControlGradient_GradU[{k}, {i}] := (r_ControlPenaltyDiagonal_R[{i}] * r_PredictedControlTrajectory_U[{k}, {i}]) +\n")
            lines.append(f"                                        ({bt_terms});\n")
        lines.append("\n")

    # Projected Gradient Descent Step with Box and Slew Limits
    lines.append("    (* ========================================================================================= *)\n")
    lines.append("    (* 5.2.5 PROJECTED GRADIENT DESCENT UPDATE WITH BOX SATURATION & SLEW RATE LIMITS            *)\n")
    lines.append("    (* ========================================================================================= *)\n")
    for k in range(0, 8):
        lines.append(f"    (* Control Input Update Step {k} --- *)\n")
        for i in range(1, 9):
            lines.append(f"    r_PredictedControlTrajectory_U[{k}, {i}] := r_PredictedControlTrajectory_U[{k}, {i}] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[{k}, {i}]);\n")
            lines.append(f"    (* Physical Box Saturation Clamping *)\n")
            lines.append(f"    IF r_PredictedControlTrajectory_U[{k}, {i}] < r_ActuatorLowerSaturation_UMin[{i}] THEN\n")
            lines.append(f"        r_PredictedControlTrajectory_U[{k}, {i}] := r_ActuatorLowerSaturation_UMin[{i}];\n")
            lines.append(f"    ELSIF r_PredictedControlTrajectory_U[{k}, {i}] > r_ActuatorUpperSaturation_UMax[{i}] THEN\n")
            lines.append(f"        r_PredictedControlTrajectory_U[{k}, {i}] := r_ActuatorUpperSaturation_UMax[{i}];\n")
            lines.append(f"    END_IF;\n")
            if k > 0:
                lines.append(f"    (* Inter-Step Dynamic Slew Rate Limit *)\n")
                lines.append(f"    IF (r_PredictedControlTrajectory_U[{k}, {i}] - r_PredictedControlTrajectory_U[{k-1}, {i}]) > r_ActuatorMaxSlewRate_DeltaU[{i}] THEN\n")
                lines.append(f"        r_PredictedControlTrajectory_U[{k}, {i}] := r_PredictedControlTrajectory_U[{k-1}, {i}] + r_ActuatorMaxSlewRate_DeltaU[{i}];\n")
                lines.append(f"    ELSIF (r_PredictedControlTrajectory_U[{k}, {i}] - r_PredictedControlTrajectory_U[{k-1}, {i}]) < -r_ActuatorMaxSlewRate_DeltaU[{i}] THEN\n")
                lines.append(f"        r_PredictedControlTrajectory_U[{k}, {i}] := r_PredictedControlTrajectory_U[{k-1}, {i}] - r_ActuatorMaxSlewRate_DeltaU[{i}];\n")
                lines.append(f"    END_IF;\n")
        lines.append("\n")

    lines.append("END_FOR;\n\n")

    # 5.3 Extract Optimal Control Command u0*
    lines.append("(* --- 5.3 Extract Horizon Step 0 Optimal Control Vector u0* to Actuator Command Offsets --- *)\n")
    for i in range(1, 9):
        lines.append(f"r_ControlVector_U_Opt[{i}] := r_PredictedControlTrajectory_U[0, {i}];\n")
    lines.append("r_MPC_CurrentObjectiveCost_J := r_MPC_ObjectiveCost_Current;\n")
    lines.append("di_MPC_PGD_IterationsCompleted := di_PGD_MaxIterations;\n\n")

    return "".join(lines)

if __name__ == "__main__":
    out = generate_mpc_optimization()
    with open("scratch/transfer_press_diecushion/part6_mpc_optimization.st", "w", encoding="utf-8") as f:
        f.write(out)
    print(f"part6_mpc_optimization.st generated: {len(out):,} chars, {len(out.splitlines()):,} lines")
