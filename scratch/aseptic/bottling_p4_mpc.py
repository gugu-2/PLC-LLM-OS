#!/usr/bin/env python3
"""
scratch/aseptic/bottling_p4_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8).
Includes:
- Real-Time Iteration (RTI) Warm-Started Receding Horizon Optimization (N=8) with unrolled forward-backward shooting pass
- Unrolled forward state prediction trajectory x[k+1] = A*x[k] + B*u[k] for k=0..7
- Quadratic state error penalties (Q), terminal cost (P), actuator movement penalties (R)
- Backward adjoint costate recursion lambda[k] = Q*(x-xref) + A^T*lambda[k+1]
- Unrolled control cost gradient grad_u[k] = R*(u-uref) + B^T*lambda[k+1]
- Projected Gradient Descent (PGD) update with physical actuator stroke, blower speed, VHP pump, and servo current clamping
- Optimal control move extraction u_opt = u_traj[0] with dynamic slew rate limiter
"""

def generate_mpc_iteration(iter_num):
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append(f"(* MPC REAL-TIME ITERATION (RTI) STEP {iter_num}: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8 *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # 1. Forward Trajectory Propagation (k = 0 to 7 -> x_traj[k+1])
    lines.append(f"(* --- STEP {iter_num}.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)")
    for k in range(8):
        lines.append(f"(* Prediction Horizon Stage k = {k} -> State Vector x[{k+1}] *)")
        for i in range(1, 9):
            a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_Traj[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Traj[{k}, {m}])" for m in range(1, 5)])
            lines.append(f"aX_Traj[{k+1}, {i}] := {a_terms} +")
            lines.append(f"                      {b_terms};")
        lines.append("")

    # 2. Terminal Costate Boundary Condition (k = 8)
    lines.append(f"(* --- STEP {iter_num}.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)")
    for i in range(1, 9):
        p_terms = " + ".join([f"(mP_TerminalWeight[{i}, {j}] * (aX_Traj[8, {j}] - aX_Reference[{j}]))" for j in range(1, 9)])
        lines.append(f"aLambda_Costate[8, {i}] := {p_terms};")
    lines.append("")

    # 3. Backward Adjoint Costate Recursion (k = 7 down to 0)
    lines.append(f"(* --- STEP {iter_num}.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)")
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
    lines.append(f"(* --- STEP {iter_num}.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)")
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
    lines.append(f"(* --- STEP {iter_num}.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR CLAMPING --- *)")
    for k in range(8):
        lines.append(f"(* Stage k = {k}: PGD Step u[{k}] = u[{k}] - alpha * grad_u[{k}] *)")
        # Control 1: Proportional Filling Valve Piezo Stroke [%]
        lines.append(f"aU_Traj[{k}, 1] := aU_Traj[{k}, 1] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 1]);")
        lines.append(f"IF aU_Traj[{k}, 1] < rValveStroke_Min_pct THEN")
        lines.append(f"    aU_Traj[{k}, 1] := rValveStroke_Min_pct;")
        lines.append(f"ELSIF aU_Traj[{k}, 1] > rValveStroke_Max_pct THEN")
        lines.append(f"    aU_Traj[{k}, 1] := rValveStroke_Max_pct;")
        lines.append(f"END_IF;")
        lines.append("")
        # Control 2: Sterile Air HEPA Blower VFD Speed [%]
        lines.append(f"aU_Traj[{k}, 2] := aU_Traj[{k}, 2] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 2]);")
        lines.append(f"IF aU_Traj[{k}, 2] < rBlowerVFD_Min_pct THEN")
        lines.append(f"    aU_Traj[{k}, 2] := rBlowerVFD_Min_pct;")
        lines.append(f"ELSIF aU_Traj[{k}, 2] > rBlowerVFD_Max_pct THEN")
        lines.append(f"    aU_Traj[{k}, 2] := rBlowerVFD_Max_pct;")
        lines.append(f"END_IF;")
        lines.append("")
        # Control 3: VHP Dosing Micro-Pump Rate [g/min]
        lines.append(f"aU_Traj[{k}, 3] := aU_Traj[{k}, 3] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 3]);")
        lines.append(f"IF aU_Traj[{k}, 3] < rVHP_Pump_Min_g_min THEN")
        lines.append(f"    aU_Traj[{k}, 3] := rVHP_Pump_Min_g_min;")
        lines.append(f"ELSIF aU_Traj[{k}, 3] > rVHP_Pump_Max_g_min THEN")
        lines.append(f"    aU_Traj[{k}, 3] := rVHP_Pump_Max_g_min;")
        lines.append(f"END_IF;")
        lines.append("")
        # Control 4: Capping Head Brushless Servo Current [A]
        lines.append(f"aU_Traj[{k}, 4] := aU_Traj[{k}, 4] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 4]);")
        lines.append(f"IF aU_Traj[{k}, 4] < rCappingCurrent_Min_A THEN")
        lines.append(f"    aU_Traj[{k}, 4] := rCappingCurrent_Min_A;")
        lines.append(f"ELSIF aU_Traj[{k}, 4] > rCappingCurrent_Max_A THEN")
        lines.append(f"    aU_Traj[{k}, 4] := rCappingCurrent_Max_A;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

def generate_phase3_mpc():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")
    lines.append("(* Initialize Initial State Trajectory at k=0 with Current Filtered States *)")
    for i in range(1, 9):
        lines.append(f"aX_Traj[0, {i}] := aX_State[{i}];")
    lines.append("")

    # Execute Real-Time Iteration Scheme (1 full unrolled shooting iteration per 1ms cycle)
    lines.append(generate_mpc_iteration(1))
    lines.append("")

    # Section 3.6: Dynamic Slew Rate Limiter on Actuator Move u_opt
    lines.append("(* --- SECTION 3.6: OPTIMAL CONTROL MOVE EXTRACTION & DYNAMIC SLEW RATE LIMITER --- *)")
    lines.append("(* Extract first move u_traj[0] as primary candidate for next 1ms control step *)")
    lines.append("(* Valve Piezo Stroke Slew Limiter *)")
    lines.append("IF (aU_Traj[0, 1] - aU_Control[1]) > rValveStroke_MaxSlew_pct_ms THEN")
    lines.append("    rFillingValvePiezoStroke_Cmd := aU_Control[1] + rValveStroke_MaxSlew_pct_ms;")
    lines.append("ELSIF (aU_Traj[0, 1] - aU_Control[1]) < -rValveStroke_MaxSlew_pct_ms THEN")
    lines.append("    rFillingValvePiezoStroke_Cmd := aU_Control[1] - rValveStroke_MaxSlew_pct_ms;")
    lines.append("ELSE")
    lines.append("    rFillingValvePiezoStroke_Cmd := aU_Traj[0, 1];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Blower VFD Speed Slew Limiter *)")
    lines.append("IF (aU_Traj[0, 2] - aU_Control[2]) > 0.5 THEN")
    lines.append("    rBlowerVFD_Speed_Cmd := aU_Control[2] + 0.5;")
    lines.append("ELSIF (aU_Traj[0, 2] - aU_Control[2]) < -0.5 THEN")
    lines.append("    rBlowerVFD_Speed_Cmd := aU_Control[2] - 0.5;")
    lines.append("ELSE")
    lines.append("    rBlowerVFD_Speed_Cmd := aU_Traj[0, 2];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* VHP Dosing Pump & Capping Current Updates *)")
    lines.append("rVHP_DosingPumpRate_Cmd := aU_Traj[0, 3];")
    lines.append("rCappingServoCurrent_Cmd := aU_Traj[0, 4];")
    lines.append("")
    lines.append("(* Commit applied control vector *)")
    lines.append("aU_Control[1] := rFillingValvePiezoStroke_Cmd;")
    lines.append("aU_Control[2] := rBlowerVFD_Speed_Cmd;")
    lines.append("aU_Control[3] := rVHP_DosingPumpRate_Cmd;")
    lines.append("aU_Control[4] := rCappingServoCurrent_Cmd;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    res = generate_phase3_mpc()
    print(f"Phase 3 MPC character count: {len(res):,} chars | {len(res.splitlines())} lines")
