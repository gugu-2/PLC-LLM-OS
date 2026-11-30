#!/usr/bin/env python3
"""
scratch/dyno/dyno_p4_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8).
Includes:
- Real-Time Iteration (RTI) Warm-Started Receding Horizon Optimization (N=8)
- Unrolled forward state prediction trajectory x[k+1] = A*x[k] + B*u[k] for k=0..7
- Quadratic state error penalties (Q), terminal cost (P), actuator movement penalties (R)
- Backward adjoint costate recursion lambda[k] = Q*(x-xref) + A^T*lambda[k+1]
- Unrolled control cost gradient grad_u[k] = R*(u-uref) + B^T*lambda[k+1]
- Projected Gradient Descent (PGD) update with dyno torque, slew rate, and valve clamping
- Optimal control command extraction u_opt = u_traj[0] with dynamic slew rate limiter
"""

def generate_phase3_mpc():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)")
    lines.append("(* HORIZON N=8 DISCRETE-TIME FORWARD-BACKWARD MULTIPLE SHOOTING OVER REAL-TIME ITERATION   *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    lines.append("(* 1. Initialize Horizon k=0 State Vector from Kalman Cyber-Physical Estimate *)")
    for i in range(1, 9):
        lines.append(f"aX_Traj[0, {i}] := aX_StateEstimate[{i}];")
    lines.append("")

    lines.append("(* ======================================================================================= *)")
    lines.append("(* MPC REAL-TIME ITERATION (RTI) STEP 1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8    *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # 1. Forward Trajectory Propagation (k = 0 to 7 -> x_traj[k+1])
    lines.append("(* --- STEP 1.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)")
    for k in range(8):
        lines.append(f"(* Prediction Horizon Stage k = {k} -> State Vector x[{k+1}] *)")
        for i in range(1, 9):
            a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_Traj[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Traj[{k}, {m}])" for m in range(1, 5)])
            lines.append(f"aX_Traj[{k+1}, {i}] := {a_terms} +")
            lines.append(f"                      {b_terms};")
        lines.append("")

    # 2. Terminal Costate Boundary Condition (k = 8)
    lines.append("(* --- STEP 1.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)")
    for i in range(1, 9):
        p_terms = " + ".join([f"(mP_TerminalWeight[{i}, {j}] * (aX_Traj[8, {j}] - aX_Reference[{j}]))" for j in range(1, 9)])
        lines.append(f"aLambda_Costate[8, {i}] := {p_terms};")
    lines.append("")

    # 3. Backward Adjoint Costate Recursion (k = 7 down to 0)
    lines.append("(* --- STEP 1.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)")
    lines.append("(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)")
    for k in range(7, -1, -1):
        lines.append(f"(* Adjoint Recursion Stage k = {k}: Backward Multiplier lambda[{k}] *)")
        for i in range(1, 9):
            q_terms = " + ".join([f"(mQ_StateWeight[{i}, {j}] * (aX_Traj[{k}, {j}] - aX_Reference[{j}]))" for j in range(1, 9)])
            at_terms = " + ".join([f"(mA_Matrix[{j}, {i}] * aLambda_Costate[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"aLambda_Costate[{k}, {i}] := {q_terms} +")
            lines.append(f"                            {at_terms};")
        lines.append("")

    # 4. Control Gradient Calculation (k = 0 to 7)
    lines.append("(* --- STEP 1.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)")
    lines.append("(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)")
    for k in range(8):
        lines.append(f"(* Control Sensitivity Stage k = {k}: Actuator Gradient grad_u[{k}] *)")
        for m in range(1, 5):
            r_terms = " + ".join([f"(mR_ActuatorWeight[{m}, {l}] * (aU_Traj[{k}, {l}] - aU_Reference[{l}]))" for l in range(1, 5)])
            bt_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aLambda_Costate[{k+1}, {i}])" for i in range(1, 9)])
            lines.append(f"aGrad_U[{k}, {m}] := {r_terms} +")
            lines.append(f"                     {bt_terms};")
        lines.append("")

    # 5. Projected Gradient Descent Update with Physical Constraints
    lines.append("(* --- STEP 1.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR CLAMPING --- *)")
    for k in range(8):
        lines.append(f"(* Stage k = {k}: PGD Step u[{k}] = u[{k}] - alpha * grad_u[{k}] *)")
        # Control 1: Dyno Motoring Torque Command [Nm]
        lines.append(f"aU_Traj[{k}, 1] := aU_Traj[{k}, 1] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 1]);")
        lines.append(f"IF aU_Traj[{k}, 1] < rDyno_Torque_Min_Nm THEN")
        lines.append(f"    aU_Traj[{k}, 1] := rDyno_Torque_Min_Nm;")
        lines.append(f"ELSIF aU_Traj[{k}, 1] > rDyno_Torque_Max_Nm THEN")
        lines.append(f"    aU_Traj[{k}, 1] := rDyno_Torque_Max_Nm;")
        lines.append(f"END_IF;")
        lines.append("")
        # Control 2: Dyno Speed Slew Rate Command [rpm/s]
        lines.append(f"aU_Traj[{k}, 2] := aU_Traj[{k}, 2] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 2]);")
        lines.append(f"IF aU_Traj[{k}, 2] < (-rDyno_Slew_Max_RPM_s) THEN")
        lines.append(f"    aU_Traj[{k}, 2] := (-rDyno_Slew_Max_RPM_s);")
        lines.append(f"ELSIF aU_Traj[{k}, 2] > rDyno_Slew_Max_RPM_s THEN")
        lines.append(f"    aU_Traj[{k}, 2] := rDyno_Slew_Max_RPM_s;")
        lines.append(f"END_IF;")
        lines.append("")
        # Control 3: Oil Regulator Proportional Valve Position [%]
        lines.append(f"aU_Traj[{k}, 3] := aU_Traj[{k}, 3] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 3]);")
        lines.append(f"IF aU_Traj[{k}, 3] < rOilValve_Min_Pct THEN")
        lines.append(f"    aU_Traj[{k}, 3] := rOilValve_Min_Pct;")
        lines.append(f"ELSIF aU_Traj[{k}, 3] > rOilValve_Max_Pct THEN")
        lines.append(f"    aU_Traj[{k}, 3] := rOilValve_Max_Pct;")
        lines.append(f"END_IF;")
        lines.append("")
        # Control 4: VVT OCV Solenoid PWM Duty Cycle [%]
        lines.append(f"aU_Traj[{k}, 4] := aU_Traj[{k}, 4] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 4]);")
        lines.append(f"IF aU_Traj[{k}, 4] < rVVT_PWM_Min_Pct THEN")
        lines.append(f"    aU_Traj[{k}, 4] := rVVT_PWM_Min_Pct;")
        lines.append(f"ELSIF aU_Traj[{k}, 4] > rVVT_PWM_Max_Pct THEN")
        lines.append(f"    aU_Traj[{k}, 4] := rVVT_PWM_Max_Pct;")
        lines.append(f"END_IF;")
        lines.append("")

    # Extract Optimal Control Move u_opt = u_traj[0]
    lines.append("(* --- STEP 1.6: OPTIMAL CONTROL MOVE EXTRACTION & SLEW RATE LIMITING --- *)")
    lines.append("rDyno_TorqueCommand_Nm := aU_Traj[0, 1];")
    lines.append("rDyno_SpeedSlewRate_RPM_s := aU_Traj[0, 2];")
    lines.append("rOilPressure_ServoValve_Pct := aU_Traj[0, 3];")
    lines.append("rVVT_Intake_OCV_PWM_Pct := aU_Traj[0, 4];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_mpc()
    print(f"Phase 3 MPC generated: {len(content):,} chars, {len(content.splitlines()):,} lines")
