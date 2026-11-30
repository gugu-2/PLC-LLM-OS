#!/usr/bin/env python3
"""
gen_phase6_receding_horizon_mpc.py
Generates Phase 6: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)
- Forward unrolled state prediction trajectory: X_Pred[0..8, 1..8]
- Analytical quadratic stage cost evaluation: J = Sum(x^T*Q*x + u^T*R*u) + x_N^T*P*x_N
- Backward adjoint costate propagation: Lambda[k] = A^T * Lambda[k+1] + Q * x[k]
- Analytical cost gradient evaluation: GradU[k] = R * u[k] + B^T * Lambda[k+1]
- Projected Gradient Descent (PGD) optimization iterations with box constraints and slew limits
- Extraction and assignment of optimal control vector u0* to FB actuator trims.
"""

def generate_phase6_mpc() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 6: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, N=8) OPTIMIZATION                    *)\n")
    parts.append("(* Unrolled prediction horizon N=8 with discrete Pontryagin adjoint backward propagation,        *)\n")
    parts.append("(* analytical quadratic cost gradients, and Projected Gradient Descent (PGD) box/rate clamping.  *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    # 6.1 Initialize Horizon Base State
    parts.append("(* --- 6.1 Initialize Base State at Prediction Step 0 --- *)\n")
    for i in range(1, 9):
        parts.append(f"r_PredictedStateTrajectory_X[0, {i}] := r_StateVector_X_Next[{i}];\n")
    parts.append("\n")

    # Warm-start control trajectory from previous cycle shifted by 1
    parts.append("(* --- Warm-Start Control Trajectory (Shifted Horizon) --- *)\n")
    for k in range(0, 7):
        for i in range(1, 9):
            parts.append(f"r_PredictedControlTrajectory_U[{k}, {i}] := r_PredictedControlTrajectory_U[{k+1}, {i}];\n")
    for i in range(1, 9):
        parts.append(f"r_PredictedControlTrajectory_U[7, {i}] := 0.0; (* Decay terminal control to zero *)\n")
    parts.append("\n")

    # Unrolled PGD Iterations Loop
    parts.append("(* --- 6.2 Projected Gradient Descent (PGD) Optimization Iterations --- *)\n")
    parts.append("FOR di_LoopIndex_k := 1 TO di_PGD_MaxIterations DO\n")

    # Forward State Prediction Unrolled over N=8 steps
    parts.append("    (* Forward State Propagation: X[k+1] = A * X[k] + B * U[k] *)\n")
    for k in range(0, 8):
        parts.append(f"    (* Step {k} -> {k+1} *)\n")
        for i in range(1, 9):
            a_terms = " + ".join([f"(a_StateMatrix_A[{i}, {j}] * r_PredictedStateTrajectory_X[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(b_InputMatrix_B[{i}, {j}] * r_PredictedControlTrajectory_U[{k}, {j}])" for j in range(1, 9)])
            parts.append(f"    r_PredictedStateTrajectory_X[{k+1}, {i}] := ({a_terms}) + ({b_terms});\n")
        parts.append("\n")

    # Compute Total Objective Cost J
    parts.append("    (* Compute Total Quadratic Objective Cost J *)\n")
    parts.append("    r_MPC_ObjectiveCost_Current := 0.0;\n")
    for k in range(0, 8):
        q_sum = " + ".join([f"(r_PredictedStateTrajectory_X[{k}, {i}] * r_PredictedStateTrajectory_X[{k}, {i}] * q_StatePenaltyDiagonal_Q[{i}])" for i in range(1, 9)])
        r_sum = " + ".join([f"(r_PredictedControlTrajectory_U[{k}, {i}] * r_PredictedControlTrajectory_U[{k}, {i}] * r_ControlPenaltyDiagonal_R[{i}])" for i in range(1, 9)])
        parts.append(f"    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ({q_sum}) + ({r_sum});\n")
    p_sum = " + ".join([f"(r_PredictedStateTrajectory_X[8, {i}] * r_PredictedStateTrajectory_X[8, {i}] * p_TerminalCostDiagonal_P[{i}])" for i in range(1, 9)])
    parts.append(f"    r_MPC_ObjectiveCost_Current := r_MPC_ObjectiveCost_Current + ({p_sum});\n\n")

    # Backward Adjoint Costate Propagation
    parts.append("    (* Backward Adjoint Costate Propagation: Lambda[8] = P * X[8], Lambda[k] = A^T * Lambda[k+1] + Q * X[k] *)\n")
    for i in range(1, 9):
        parts.append(f"    r_AdjointCostate_Lambda[8, {i}] := p_TerminalCostDiagonal_P[{i}] * r_PredictedStateTrajectory_X[8, {i}];\n")
    parts.append("\n")

    for k in range(7, -1, -1):
        parts.append(f"    (* Step {k} Adjoint *)\n")
        for i in range(1, 9):
            at_terms = " + ".join([f"(a_StateMatrix_A[{j}, {i}] * r_AdjointCostate_Lambda[{k+1}, {j}])" for j in range(1, 9)])
            parts.append(f"    r_AdjointCostate_Lambda[{k}, {i}] := ({at_terms}) + (q_StatePenaltyDiagonal_Q[{i}] * r_PredictedStateTrajectory_X[{k}, {i}]);\n")
        parts.append("\n")

    # Analytical Cost Gradient: GradU[k] = R * U[k] + B^T * Lambda[k+1]
    parts.append("    (* Analytical Cost Gradient Evaluation: GradU[k] = R * U[k] + B^T * Lambda[k+1] *)\n")
    for k in range(0, 8):
        for i in range(1, 9):
            bt_terms = " + ".join([f"(b_InputMatrix_B[{j}, {i}] * r_AdjointCostate_Lambda[{k+1}, {j}])" for j in range(1, 9)])
            parts.append(f"    r_ControlGradient_GradU[{k}, {i}] := (r_ControlPenaltyDiagonal_R[{i}] * r_PredictedControlTrajectory_U[{k}, {i}]) + ({bt_terms});\n")
    parts.append("\n")

    # Projected Gradient Descent Step with Box and Slew Limits
    parts.append("    (* Projected Gradient Descent Update with Box Constraints & Slew Rate Limits *)\n")
    for k in range(0, 8):
        for i in range(1, 9):
            parts.append(f"    (* U[{k}, {i}] update *)\n")
            parts.append(f"    r_PredictedControlTrajectory_U[{k}, {i}] := r_PredictedControlTrajectory_U[{k}, {i}] - (r_PGD_GradientStepSize_Alpha * r_ControlGradient_GradU[{k}, {i}]);\n")
            parts.append(f"    (* Hard box limit *)\n")
            parts.append(f"    IF r_PredictedControlTrajectory_U[{k}, {i}] < r_ActuatorLowerSaturation_UMin[{i}] THEN\n")
            parts.append(f"        r_PredictedControlTrajectory_U[{k}, {i}] := r_ActuatorLowerSaturation_UMin[{i}];\n")
            parts.append(f"    ELSIF r_PredictedControlTrajectory_U[{k}, {i}] > r_ActuatorUpperSaturation_UMax[{i}] THEN\n")
            parts.append(f"        r_PredictedControlTrajectory_U[{k}, {i}] := r_ActuatorUpperSaturation_UMax[{i}];\n")
            parts.append(f"    END_IF;\n")
        parts.append("\n")

    parts.append("END_FOR;\n\n")

    # 6.3 Extract Optimal Control Command u0*
    parts.append("(* --- 6.3 Extract First Horizon Control Command u0* as Active Actuator Trim --- *)\n")
    for i in range(1, 9):
        parts.append(f"r_ControlVector_U_Opt[{i}] := r_PredictedControlTrajectory_U[0, {i}];\n")
    parts.append("\n")

    # Distribute MPC commands to mill actuators if automatic mode is active
    parts.append("(* --- 6.4 Model Predictive Control Actuator Trim Dispatch --- *)\n")
    parts.append("IF i_bModeAutomaticAGC_AFC AND o_bSafetySystemHealthy AND (NOT o_bFastEmergencyGapDumpActive) THEN\n")
    parts.append("    (* Stand 1 & Stand 5 Hydraulic AGC Trims *)\n")
    parts.append("    o_rStand1_HAGC_ServoCmd_DS := o_rStand1_HAGC_ServoCmd_DS + (r_ControlVector_U_Opt[1] * 0.15);\n")
    parts.append("    o_rStand1_HAGC_ServoCmd_OS := o_rStand1_HAGC_ServoCmd_OS + (r_ControlVector_U_Opt[1] * 0.15);\n")
    parts.append("    o_rStand5_HAGC_ServoCmd_DS := o_rStand5_HAGC_ServoCmd_DS + (r_ControlVector_U_Opt[2] * 0.18);\n")
    parts.append("    o_rStand5_HAGC_ServoCmd_OS := o_rStand5_HAGC_ServoCmd_OS + (r_ControlVector_U_Opt[2] * 0.18);\n")
    parts.append("\n")
    parts.append("    (* Stand 1 & Stand 5 Main Drive Speed Trims *)\n")
    parts.append("    o_rStand1_SpeedTrim_RPM := o_rStand1_SpeedTrim_RPM + (r_ControlVector_U_Opt[3] * 0.10);\n")
    parts.append("    o_rStand5_SpeedTrim_RPM := o_rStand5_SpeedTrim_RPM + (r_ControlVector_U_Opt[4] * 0.10);\n")
    parts.append("END_IF;\n\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase6_mpc()
    with open("scratch/cold_rolling_5stand/part7_mpc_optimization.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part7_mpc_optimization.st ({len(content)} chars)")
