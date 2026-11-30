#!/usr/bin/env python3
"""
scratch/transmission/trans_p4_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8).

Features:
- Real-Time Iteration (RTI) Warm-Started Receding Horizon Optimization (N=8)
- Unrolled forward state prediction trajectory x[k+1] = A*x[k] + B*u[k] for k=0..7
- Quadratic state error penalties (Q), terminal cost (P), actuator movement penalties (R)
- Backward adjoint costate recursion lambda[k] = Q*(x-xref) + A^T*lambda[k+1]
- Control cost gradient grad_u[k] = R*(u-uref) + B^T*lambda[k+1]
- Projected Gradient Descent (PGD) with unrolled optimization pass
- Dyno torque box clamping, dynamic slew rate limiting, and proportional valve commands
"""

def generate_phase3_mpc():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)")
    lines.append("(* HORIZON N=8 DISCRETE-TIME FORWARD-BACKWARD MULTIPLE SHOOTING OVER REAL-TIME ITERATION   *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # 1. Initialize Horizon k=0 State Vector from Kalman Cyber-Physical Estimate
    lines.append("(* --- STEP 3.1: INITIALIZE HORIZON STAGE k=0 STATE VECTOR FROM KALMAN OBSERVER --- *)")
    for i in range(1, 9):
        lines.append(f"aX_Traj[0, {i}] := aX_StateEstimate[{i}];")
    lines.append("")

    # 2. Reference Trajectory Assembly across Horizon k=0..8
    lines.append("(* --- STEP 3.2: DYNAMIC REFERENCE TRAJECTORY ASSEMBLY ACROSS HORIZON k=0..8 --- *)")
    for k in range(9):
        lines.append(f"(* Reference Vector Stage k = {k} *)")
        lines.append(f"aX_Ref_Traj[{k}, 1] := rCmd_InputDyno_Speed_RPM;")
        lines.append(f"aX_Ref_Traj[{k}, 2] := rCmd_InputDyno_Speed_RPM;")
        lines.append(f"aX_Ref_Traj[{k}, 3] := rCmd_InputDyno_Speed_RPM;")
        lines.append(f"aX_Ref_Traj[{k}, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);")
        lines.append(f"aX_Ref_Traj[{k}, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);")
        lines.append(f"aX_Ref_Traj[{k}, 6] := 0.0; (* Zero angular twist deflection [rad] *)")
        lines.append(f"aX_Ref_Traj[{k}, 7] := 0.0; (* Zero shift force baseline [kN] *)")
        lines.append(f"aX_Ref_Traj[{k}, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)")
        lines.append("")

    # 3. Real-Time Iteration (RTI Pass)
    lines.append("(* ======================================================================================= *)")
    lines.append("(* MPC REAL-TIME ITERATION (RTI): UNROLLED MULTIPLE SHOOTING OVER PREDICTION HORIZON N=8   *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # Step A: Forward State Trajectory Propagation (k = 0 to 7)
    lines.append("(* --- STEP 3.3.A: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)")
    for k in range(8):
        lines.append(f"(* Stage k = {k} -> State Vector x[{k+1}] *)")
        for i in range(1, 9):
            a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_Traj[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Traj[{k}, {m}])" for m in range(1, 5)])
            lines.append(f"aX_Traj[{k+1}, {i}] := {a_terms} +")
            lines.append(f"                      {b_terms};")
        lines.append("")

    # Step B: Terminal Costate Boundary Condition (k = 8)
    lines.append("(* --- STEP 3.3.B: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)")
    for i in range(1, 9):
        p_terms = " + ".join([f"(mP_TerminalWeight[{i}, {j}] * (aX_Traj[8, {j}] - aX_Ref_Traj[8, {j}]))" for j in range(1, 9)])
        lines.append(f"aLambda_Traj[8, {i}] := {p_terms};")
    lines.append("")

    # Step C: Backward Adjoint Costate Recursion (k = 7 down to 0)
    lines.append("(* --- STEP 3.3.C: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)")
    lines.append("(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)")
    for k in range(7, -1, -1):
        lines.append(f"(* Adjoint Recursion Stage k = {k}: Backward Multiplier lambda[{k}] *)")
        for i in range(1, 9):
            q_terms = " + ".join([f"(mQ_StateWeight[{i}, {j}] * (aX_Traj[{k}, {j}] - aX_Ref_Traj[{k}, {j}]))" for j in range(1, 9)])
            at_terms = " + ".join([f"(mA_Matrix[{j}, {i}] * aLambda_Traj[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"aLambda_Traj[{k}, {i}] := {q_terms} +")
            lines.append(f"                          {at_terms};")
        lines.append("")

    # Step D: Control Cost Gradient Computation & Projected Gradient Descent Update
    lines.append("(* --- STEP 3.3.D: CONTROL COST GRADIENT & PROJECTED GRADIENT DESCENT UPDATE --- *)")
    lines.append("(* grad_u[k] = R * u[k] + B^T * lambda[k+1] *)")
    for k in range(8):
        lines.append(f"(* Control Gradient & PGD Update for Stage k = {k} *)")
        for m in range(1, 5):
            bt_terms = " + ".join([f"(mB_Matrix[{j}, {m}] * aLambda_Traj[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"aU_Grad[{k}, {m}] := (mR_ActuatorWeight[{m}, {m}] * aU_Traj[{k}, {m}]) + ({bt_terms});")
            lines.append(f"aU_Traj[{k}, {m}] := aU_Traj[{k}, {m}] - (rMPC_StepSize * aU_Grad[{k}, {m}]);")
        
        # Box constraints on control actions
        lines.append(f"(* Stage k = {k} Physical Actuator Box Constraints Clamping *)")
        lines.append(f"aU_Traj[{k}, 1] := LIMIT(-550.0, aU_Traj[{k}, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)")
        lines.append(f"aU_Traj[{k}, 2] := LIMIT(-2400.0, aU_Traj[{k}, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)")
        lines.append(f"aU_Traj[{k}, 3] := LIMIT(-2400.0, aU_Traj[{k}, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)")
        lines.append(f"aU_Traj[{k}, 4] := LIMIT(0.0, aU_Traj[{k}, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)")
        lines.append("")

    # 4. Optimal Control Command Extraction with Slew Rate Limiting
    lines.append("(* --- STEP 3.4: OPTIMAL CONTROL EXTRACTION & DYNAMIC SLEW RATE LIMITING --- *)")
    lines.append("(* u_opt = aU_Traj[0] applied to physical plant with acceleration & pressure ramp limits *)")
    lines.append("rCmd_InputDyno_TorqueLimit_Nm := aU_Traj[0, 1];")
    lines.append("rCmd_LeftAxleDyno_Torque_Nm := aU_Traj[0, 2];")
    lines.append("rCmd_RightAxleDyno_Torque_Nm := aU_Traj[0, 3];")
    lines.append("")
    lines.append("(* Hydraulic Pressure Slew Rate Limiter (rMaxHydPressureRamp_barps = 80.0 bar/s -> 0.080 bar/ms) *)")
    lines.append("IF (aU_Traj[0, 4] > rCmd_MainLinePressure_bar + 0.080) THEN")
    lines.append("    rCmd_MainLinePressure_bar := rCmd_MainLinePressure_bar + 0.080;")
    lines.append("ELSIF (aU_Traj[0, 4] < rCmd_MainLinePressure_bar - 0.080) THEN")
    lines.append("    rCmd_MainLinePressure_bar := rCmd_MainLinePressure_bar - 0.080;")
    lines.append("ELSE")
    lines.append("    rCmd_MainLinePressure_bar := aU_Traj[0, 4];")
    lines.append("END_IF;")
    lines.append("rCmd_MainPressureValve_PWM_pct := (rCmd_MainLinePressure_bar / 35.0) * 100.0;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_mpc()
    print(f"trans_p4_mpc.py generated {len(content)} characters, {len(content.splitlines())} lines.")
