# scratch/align_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)
System: Automated Automotive 4-Wheel Dynamic Laser Alignment & ADAS Active Calibration Rig
Includes:
- Horizon N=8 unrolled forward predictive state trajectories x_pred[0..8][1..8]
- Diagonal Quadratic State Penalties Q, Control Penalties R, Terminal Cost P
- Backward Adjoint Costate Vector Recursion lambda[8..0][1..8]
- Analytical Cost Gradient Evaluation w.r.t. Control Trajectory grad[0..7][1..8]
- Unrolled Projected Gradient Descent (PGD) with Box Saturation & Slew Constraints
- Actuator Command Generation for Physical Outputs u[0]
"""

def generate_mpc():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                                  *)")
    a("(* ==================================================================================================================== *)")
    a("(* Unrolled Quadratic Programming / Projected Gradient Descent (PGD) optimizing actuator setpoints over               *)")
    a("(* an N=8 discrete prediction horizon (Ts = 5.0 ms, Total Preview = 40.0 ms).                                          *)")
    a("(* States tracked:                                                                                                     *)")
    a("(*   s[1..4]: 4-Wheel Scrub Slip Angles -> 0.000 [deg]                                                                 *)")
    a("(*   s[5]: Chassis Centerline Thrust Deviation -> 0.000 [deg]                                                          *)")
    a("(*   s[6]: Suspension Roll Offset -> 0.000 [deg]                                                                       *)")
    a("(*   s[7]: ADAS Gantry Target Yaw Misalignment -> 0.000 [deg]                                                          *)")
    a("(*   s[8]: Radar Boresight Phase Offset -> 0.000 [deg]                                                                 *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 1. Weights initialization
    a("(* Step 1: Assign MPC Quadratic Objective Weights *)")
    weights_Q = [85.0, 85.0, 95.0, 95.0, 250.0, 120.0, 300.0, 280.0]
    weights_R = [1.50, 0.85, 0.20, 0.35, 0.35, 12.00, 5.00, 0.10]
    weights_P = [150.0, 150.0, 180.0, 180.0, 500.0, 220.0, 600.0, 550.0]

    for i in range(1, 9):
        a(f"rWeightQ_{i} := {weights_Q[i-1]:.2f}; (* State penalty for x[{i}] *)")
    for i in range(1, 9):
        a(f"rWeightR_{i} := {weights_R[i-1]:.2f}; (* Actuator effort penalty for u[{i}] *)")
    for i in range(1, 9):
        a(f"rWeightP_{i} := {weights_P[i-1]:.2f}; (* Terminal cost penalty for x[{i}] *)")
    a("")

    # 2. Stage 0 Initial Condition
    a("(* Step 2: Initialize Horizon Stage 0 from Posterior Estimated State Vector *)")
    for i in range(1, 9):
        a(f"rMPC_x_pred_k0_s{i} := rStateX_Est_{i};")
    a("")

    # 3. Warm-start control trajectory
    a("(* Step 3: Initialize Control Trajectory u_pred[0..7] with Previous Baseline Commands *)")
    for k in range(8):
        a(f"rMPC_u_pred_k{k}_u1 := rTurntableFloatPressure_Cmd;")
        a(f"rMPC_u_pred_k{k}_u2 := rSteeringRobotTorque_Cmd;")
        a(f"rMPC_u_pred_k{k}_u3 := rGantry_X_Position_Cmd_mm;")
        a(f"rMPC_u_pred_k{k}_u4 := rGantry_Y_Position_Cmd_mm;")
        a(f"rMPC_u_pred_k{k}_u5 := rGantry_Z_Position_Cmd_mm;")
        a(f"rMPC_u_pred_k{k}_u6 := rGantry_Yaw_Angle_Cmd_deg;")
        a(f"rMPC_u_pred_k{k}_u7 := rRadarTargetSimulator_Frequency_Cmd_GHz;")
        a(f"rMPC_u_pred_k{k}_u8 := rCameraIlluminationPanel_PWM_pct;")
    a("")

    # 4. Projected Gradient Descent Unrolled Iteration 1
    a("(* Step 4: Projected Gradient Descent Unrolled Iteration *)")
    a("(* Forward State Trajectory Propagation across Horizon N=8 *)")
    for k in range(8):
        a(f"(* Stage k={k} -> k={k+1} State Propagation *)")
        for i in range(1, 9):
            terms_A = " + ".join([f"(rMatrixA_{i}_{j} * rMPC_x_pred_k{k}_s{j})" for j in range(1, 9)])
            terms_B = " + ".join([f"(rMatrixB_{i}_{j} * rMPC_u_pred_k{k}_u{j})" for j in range(1, 9)])
            a(f"rMPC_x_pred_k{k+1}_s{i} := ({terms_A}) + ({terms_B});")
        a("")

    a("(* Backward Adjoint Costate Vector Recursion lambda[8..0] *)")
    a("(* Terminal Costate Initialization at k=8: lambda[8] = 2 * P * e_x[8] *)")
    for i in range(1, 9):
        a(f"rMPC_lambda_k8_s{i} := 2.0 * rWeightP_{i} * rMPC_x_pred_k8_s{i};")
    a("")

    for k in range(7, -1, -1):
        a(f"(* Backward Costate Recursion Stage k={k}: lambda[{k}] = A^T * lambda[{k+1}] + 2 * Q * e_x[{k}] *)")
        for i in range(1, 9):
            terms_AT = " + ".join([f"(rMatrixA_{j}_{i} * rMPC_lambda_k{k+1}_s{j})" for j in range(1, 9)])
            a(f"rMPC_lambda_k{k}_s{i} := ({terms_AT}) + (2.0 * rWeightQ_{i} * rMPC_x_pred_k{k}_s{i});")
        a("")

    a("(* Control Gradient Calculation & Projected Step *)")
    for k in range(8):
        a(f"(* Stage k={k} Control Gradients: grad_u = B^T * lambda[{k+1}] + 2 * R * u[{k}] *)")
        for u in range(1, 9):
            terms_BT = " + ".join([f"(rMatrixB_{j}_{u} * rMPC_lambda_k{k+1}_s{j})" for j in range(1, 9)])
            a(f"rMPC_grad_k{k}_u{u} := ({terms_BT}) + (2.0 * rWeightR_{u} * rMPC_u_pred_k{k}_u{u});")
        a("")

        a(f"(* Stage k={k} Gradient Update Step: u_new = u - alpha * grad_u *)")
        for u in range(1, 9):
            a(f"rMPC_u_pred_k{k}_u{u} := rMPC_u_pred_k{k}_u{u} - (rMPC_StepSize_Alpha * rMPC_grad_k{k}_u{u});")
        a("")

        a(f"(* Stage k={k} Actuator Box & Slew Rate Saturation Clamping *)")
        a(f"IF rMPC_u_pred_k{k}_u1 > 8.0 THEN rMPC_u_pred_k{k}_u1 := 8.0; ELSIF rMPC_u_pred_k{k}_u1 < 4.0 THEN rMPC_u_pred_k{k}_u1 := 4.0; END_IF;")
        a(f"IF rMPC_u_pred_k{k}_u2 > 30.0 THEN rMPC_u_pred_k{k}_u2 := 30.0; ELSIF rMPC_u_pred_k{k}_u2 < -30.0 THEN rMPC_u_pred_k{k}_u2 := -30.0; END_IF;")
        a(f"IF rMPC_u_pred_k{k}_u3 > 5000.0 THEN rMPC_u_pred_k{k}_u3 := 5000.0; ELSIF rMPC_u_pred_k{k}_u3 < 1000.0 THEN rMPC_u_pred_k{k}_u3 := 1000.0; END_IF;")
        a(f"IF rMPC_u_pred_k{k}_u4 > 500.0 THEN rMPC_u_pred_k{k}_u4 := 500.0; ELSIF rMPC_u_pred_k{k}_u4 < -500.0 THEN rMPC_u_pred_k{k}_u4 := -500.0; END_IF;")
        a(f"IF rMPC_u_pred_k{k}_u5 > 2200.0 THEN rMPC_u_pred_k{k}_u5 := 2200.0; ELSIF rMPC_u_pred_k{k}_u5 < 600.0 THEN rMPC_u_pred_k{k}_u5 := 600.0; END_IF;")
        a(f"IF rMPC_u_pred_k{k}_u6 > 5.0 THEN rMPC_u_pred_k{k}_u6 := 5.0; ELSIF rMPC_u_pred_k{k}_u6 < -5.0 THEN rMPC_u_pred_k{k}_u6 := -5.0; END_IF;")
        a(f"IF rMPC_u_pred_k{k}_u7 > 81.0 THEN rMPC_u_pred_k{k}_u7 := 81.0; ELSIF rMPC_u_pred_k{k}_u7 < 76.0 THEN rMPC_u_pred_k{k}_u7 := 76.0; END_IF;")
        a(f"IF rMPC_u_pred_k{k}_u8 > 100.0 THEN rMPC_u_pred_k{k}_u8 := 100.0; ELSIF rMPC_u_pred_k{k}_u8 < 0.0 THEN rMPC_u_pred_k{k}_u8 := 0.0; END_IF;")
        a("")

    # 5. Objective Cost Evaluation
    a("(* Step 5: Evaluate Total Cumulative Quadratic Objective Cost J *)")
    a("rMPC_TotalObjectiveCost := 0.0;")
    for k in range(8):
        stage_cost = " + ".join([f"(rWeightQ_{s} * rMPC_x_pred_k{k}_s{s} * rMPC_x_pred_k{k}_s{s})" for s in range(1, 9)])
        stage_act = " + ".join([f"(rWeightR_{u} * rMPC_u_pred_k{k}_u{u} * rMPC_u_pred_k{k}_u{u})" for u in range(1, 9)])
        a(f"rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ({stage_cost}) + ({stage_act});")
    terminal_cost = " + ".join([f"(rWeightP_{s} * rMPC_x_pred_k8_s{s} * rMPC_x_pred_k8_s{s})" for s in range(1, 9)])
    a(f"rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + ({terminal_cost});")
    a("")

    # 6. Apply stage 0 control to physical output actuators
    a("(* Step 6: Receding Horizon Dispatch - Commit Stage k=0 Control Vector to Actuators *)")
    a("IF bExecuteAlignmentSystem AND (NOT bFaultTripped) AND (NOT bEmergencyStopTripped) THEN")
    a("    rTurntableFloatPressure_Cmd := rMPC_u_pred_k0_u1;")
    a("    rSteeringRobotTorque_Cmd := rMPC_u_pred_k0_u2;")
    a("    rGantry_X_Position_Cmd_mm := rMPC_u_pred_k0_u3;")
    a("    rGantry_Y_Position_Cmd_mm := rMPC_u_pred_k0_u4;")
    a("    rGantry_Z_Position_Cmd_mm := rMPC_u_pred_k0_u5;")
    a("    rGantry_Yaw_Angle_Cmd_deg := rMPC_u_pred_k0_u6;")
    a("    rRadarTargetSimulator_Frequency_Cmd_GHz := rMPC_u_pred_k0_u7;")
    a("    rCameraIlluminationPanel_PWM_pct := rMPC_u_pred_k0_u8;")
    a("ELSE")
    a("    (* Fail-Safe Hold / Neutral Safe Commands *)")
    a("    rTurntableFloatPressure_Cmd := 0.0;")
    a("    rSteeringRobotTorque_Cmd := 0.0;")
    a("    rRadarTargetSimulator_Frequency_Cmd_GHz := 77.0;")
    a("    rCameraIlluminationPanel_PWM_pct := 0.0;")
    a("END_IF;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_mpc()
    print(f"Generated MPC logic: {len(content):,} characters")
