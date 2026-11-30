#!/usr/bin/env python3
"""
build_part6.py
Builds Phase 5 Receding-Horizon Model Predictive Control (MPC N=8) Optimization
with exact mathematical equations, fully written out forward/backward propagation,
quadratic stage costs, analytical gradients, and PGD box saturation.
"""

def generate_mpc_optimization() -> str:
    lines = []
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 5: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) OPTIMIZATION                    *)\n")
    lines.append("(* Explicit Pontryagin Adjoint Propagation, Unrolled Analytical Cost Gradients, and PGD.         *)\n")
    lines.append("(* Prediction Horizon N=8, State Dimension n=8, Control Dimension m=8.                           *)\n")
    lines.append("(* ============================================================================================== *)\n\n")

    # 5.1 Initialize Base State
    lines.append("(* --- 5.1 Initialize Prediction Step 0 Base State --- *)\n")
    for i in range(1, 9):
        lines.append(f"r_PredictedStateTrajectory_X[0, {i}] := r_StateVector_X_Next[{i}];\n")
    lines.append("\n")

    # Warm-start shifted control trajectory
    lines.append("(* --- Warm-Start Shifted Control Trajectory --- *)\n")
    for k in range(0, 7):
        for i in range(1, 9):
            lines.append(f"r_PredictedControlTrajectory_U[{k}, {i}] := r_PredictedControlTrajectory_U[{k+1}, {i}];\n")
    for i in range(1, 9):
        lines.append(f"r_PredictedControlTrajectory_U[7, {i}] := 0.0;\n")
    lines.append("\n")

    lines.append("(* --- 5.2 Projected Gradient Descent (PGD) Iteration Loop --- *)\n")
    lines.append("FOR di_PGD_IterationCounter := 1 TO di_PGD_MaxIterations DO\n\n")

    # Forward State Prediction
    lines.append("    (* --- 5.2.1 Unrolled Forward State Prediction: X[k+1] = A*X[k] + B*U[k] --- *)\n")
    for k in range(0, 8):
        lines.append(f"    (* Step {k} -> {k+1} *)\n")
        for i in range(1, 9):
            a_terms = " + ".join([f"(a_StateMatrix_A[{i}, {j}] * r_PredictedStateTrajectory_X[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(b_InputMatrix_B[{i}, {j}] * r_PredictedControlTrajectory_U[{k}, {j}])" for j in range(1, 9)])
            lines.append(f"    r_PredictedStateTrajectory_X[{k+1}, {i}] := ({a_terms}) + ({b_terms});\n")
        lines.append("\n")

    # Objective Cost Evaluation J
    lines.append("    (* --- 5.2.2 Total Quadratic Cost J Evaluation --- *)\n")
    lines.append("    r_MPC_ObjectiveCost_Current := 0.0;\n")
    for k in range(0, 8):
        q_sum = " + ".join([f"(r_PredictedStateTrajectory_X[{k}, {i}] * r_PredictedStateTrajectory_X[{k}, {i}] * q_StatePenaltyDiagonal_Q[{i}])" for i in range(1, 9)])
        r_sum = " + ".join([f"(r_PredictedControlTrajectory_U[{k}, {i}] * r_PredictedControlTrajectory_U[{k}, {i}] * r_ControlPenaltyDiagonal_R[{i}])" for i in range(1, 9)])
        lines.append(f"    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ({q_sum}) + ({r_sum});\n")
    p_sum = " + ".join([f"(r_PredictedStateTrajectory_X[8, {i}] * r_PredictedStateTrajectory_X[8, {i}] * p_TerminalCostDiagonal_P[{i}])" for i in range(1, 9)])
    lines.append(f"    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ({p_sum});\n\n")

    # Backward Adjoint Costate Propagation
    lines.append("    (* --- 5.2.3 Backward Adjoint Costate: Lambda[8] = P*X[8], Lambda[k] = A'*Lambda[k+1] + Q*X[k] --- *)\n")
    for i in range(1, 9):
        lines.append(f"    r_AdjointCostate_Lambda[8, {i}] := p_TerminalCostDiagonal_P[{i}] * r_PredictedStateTrajectory_X[8, {i}];\n")
    lines.append("\n")

    for k in range(7, -1, -1):
        lines.append(f"    (* Step {k} Adjoint *)\n")
        for i in range(1, 9):
            at_terms = " + ".join([f"(a_StateMatrix_A[{j}, {i}] * r_AdjointCostate_Lambda[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"    r_AdjointCostate_Lambda[{k}, {i}] := ({at_terms}) + (q_StatePenaltyDiagonal_Q[{i}] * r_PredictedStateTrajectory_X[{k}, {i}]);\n")
        lines.append("\n")

    # Cost Gradient Evaluation
    lines.append("    (* --- 5.2.4 Analytical Cost Gradient: GradU[k] = R*U[k] + B'*Lambda[k+1] --- *)\n")
    for k in range(0, 8):
        lines.append(f"    (* Step {k} Gradient *)\n")
        for i in range(1, 9):
            bt_terms = " + ".join([f"(b_InputMatrix_B[{j}, {i}] * r_AdjointCostate_Lambda[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"    r_ControlGradient_GradU[{k}, {i}] := (r_ControlPenaltyDiagonal_R[{i}] * r_PredictedControlTrajectory_U[{k}, {i}]) + ({bt_terms});\n")
        lines.append("\n")

    # PGD Update & Saturation Box Limits
    lines.append("    (* --- 5.2.5 Projected Gradient Descent Step & Physical Box Constraints --- *)\n")
    for k in range(0, 8):
        for i in range(1, 9):
            lines.append(f"    r_PredictedControlTrajectory_U[{k}, {i}] := r_PredictedControlTrajectory_U[{k}, {i}] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[{k}, {i}]);\n")
            lines.append(f"    IF r_PredictedControlTrajectory_U[{k}, {i}] < r_ActuatorLowerSaturation_UMin[{i}] THEN r_PredictedControlTrajectory_U[{k}, {i}] := r_ActuatorLowerSaturation_UMin[{i}]; END_IF;\n")
            lines.append(f"    IF r_PredictedControlTrajectory_U[{k}, {i}] > r_ActuatorUpperSaturation_UMax[{i}] THEN r_PredictedControlTrajectory_U[{k}, {i}] := r_ActuatorUpperSaturation_UMax[{i}]; END_IF;\n")
        lines.append("\n")

    lines.append("END_FOR;\n\n")

    # 5.3 Optimal Control Action Extraction
    lines.append("(* --- 5.3 Extract Step 0 Optimal Control Vector u0* to Actuator Trims --- *)\n")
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
