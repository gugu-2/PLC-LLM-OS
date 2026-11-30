# scratch/ccm/ccm_p4_mpc.py
# -*- coding: utf-8 -*-
"""
Module 4: Phase 3 Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)
Includes:
- Forward state prediction trajectory x[k+1] = A*x[k] + B*u[k] for k=0..7 (8 states x 4 controls)
- Terminal costate boundary condition lambda[8] = P*(x[8] - x_ref)
- Backward adjoint costate recursion lambda[k] = Q*(x[k] - x_ref) + A^T*lambda[k+1]
- Control cost gradient evaluation grad_u[k] = R*(u[k] - u_ref) + B^T*lambda[k+1]
- Projected Gradient Descent (PGD) update with physical actuator saturation limits
- Optimal first move extraction u_opt = u_traj[0] with dynamic slew rate limiter
"""

def generate_mpc_iteration(iter_num):
    lines = []
    lines.append(f"(* ======================================================================================= *)")
    lines.append(f"(* MPC REAL-TIME ITERATION (RTI) STEP {iter_num}: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8 *)")
    lines.append(f"(* ======================================================================================= *)")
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
    lines.append(f"(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)")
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
    lines.append(f"(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)")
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
        # Control 1: Tundish Slide Gate Position [%]
        lines.append(f"aU_Traj[{k}, 1] := aU_Traj[{k}, 1] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 1]);")
        lines.append(f"IF aU_Traj[{k}, 1] < rSlideGate_Min_Pct THEN")
        lines.append(f"    aU_Traj[{k}, 1] := rSlideGate_Min_Pct;")
        lines.append(f"ELSIF aU_Traj[{k}, 1] > rSlideGate_Max_Pct THEN")
        lines.append(f"    aU_Traj[{k}, 1] := rSlideGate_Max_Pct;")
        lines.append(f"END_IF;")
        lines.append(f"")
        # Control 2: Oscillator Servo Valve Flow [l/min]
        lines.append(f"aU_Traj[{k}, 2] := aU_Traj[{k}, 2] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 2]);")
        lines.append(f"IF aU_Traj[{k}, 2] < rOsc_Servo_Min_lpm THEN")
        lines.append(f"    aU_Traj[{k}, 2] := rOsc_Servo_Min_lpm;")
        lines.append(f"ELSIF aU_Traj[{k}, 2] > rOsc_Servo_Max_lpm THEN")
        lines.append(f"    aU_Traj[{k}, 2] := rOsc_Servo_Max_lpm;")
        lines.append(f"END_IF;")
        lines.append(f"")
        # Control 3: Secondary Spray Cooling Bias Flow [l/min]
        lines.append(f"aU_Traj[{k}, 3] := aU_Traj[{k}, 3] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 3]);")
        lines.append(f"IF aU_Traj[{k}, 3] < rWaterSpray_Min_lpm THEN")
        lines.append(f"    aU_Traj[{k}, 3] := rWaterSpray_Min_lpm;")
        lines.append(f"ELSIF aU_Traj[{k}, 3] > rWaterSpray_Max_lpm THEN")
        lines.append(f"    aU_Traj[{k}, 3] := rWaterSpray_Max_lpm;")
        lines.append(f"END_IF;")
        lines.append(f"")
        # Control 4: Strand Withdrawal Speed Command [m/min]
        lines.append(f"aU_Traj[{k}, 4] := aU_Traj[{k}, 4] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 4]);")
        lines.append(f"IF aU_Traj[{k}, 4] < rWithdrawal_Speed_Min_m_min THEN")
        lines.append(f"    aU_Traj[{k}, 4] := rWithdrawal_Speed_Min_m_min;")
        lines.append(f"ELSIF aU_Traj[{k}, 4] > rWithdrawal_Speed_Max_m_min THEN")
        lines.append(f"    aU_Traj[{k}, 4] := rWithdrawal_Speed_Max_m_min;")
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
        lines.append(f"aX_Traj[0, {i}] := aX_Current[{i}];")
    lines.append("")

    # Execute Real-Time Iteration Scheme (1 full unrolled iteration per control cycle)
    lines.append(generate_mpc_iteration(1))
    lines.append("")

    # Section 3.6: Dynamic Slew Rate Limiter on Actuator Move u_opt
    lines.append("(* --- SECTION 3.6: OPTIMAL CONTROL MOVE EXTRACTION & DYNAMIC SLEW RATE LIMITER --- *)")
    lines.append("(* Extract first move u_traj[0] as primary candidate for next control cycle *)")
    lines.append("rTemp1 := aU_Traj[0, 1] - aU_Current[1]; (* Slide gate delta move *)")
    lines.append("IF rTemp1 > rMaxDeltaU_SlideGate_Pct THEN")
    lines.append("    aU_Current[1] := aU_Current[1] + rMaxDeltaU_SlideGate_Pct;")
    lines.append("ELSIF rTemp1 < -rMaxDeltaU_SlideGate_Pct THEN")
    lines.append("    aU_Current[1] := aU_Current[1] - rMaxDeltaU_SlideGate_Pct;")
    lines.append("ELSE")
    lines.append("    aU_Current[1] := aU_Traj[0, 1];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rTemp2 := aU_Traj[0, 2] - aU_Current[2]; (* Oscillator valve delta move *)")
    lines.append("IF rTemp2 > rMaxDeltaU_OscServo_lpm THEN")
    lines.append("    aU_Current[2] := aU_Current[2] + rMaxDeltaU_OscServo_lpm;")
    lines.append("ELSIF rTemp2 < -rMaxDeltaU_OscServo_lpm THEN")
    lines.append("    aU_Current[2] := aU_Current[2] - rMaxDeltaU_OscServo_lpm;")
    lines.append("ELSE")
    lines.append("    aU_Current[2] := aU_Traj[0, 2];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rTemp3 := aU_Traj[0, 3] - aU_Current[3]; (* Secondary water delta move *)")
    lines.append("IF rTemp3 > rMaxDeltaU_WaterSpray_lpm THEN")
    lines.append("    aU_Current[3] := aU_Current[3] + rMaxDeltaU_WaterSpray_lpm;")
    lines.append("ELSIF rTemp3 < -rMaxDeltaU_WaterSpray_lpm THEN")
    lines.append("    aU_Current[3] := aU_Current[3] - rMaxDeltaU_WaterSpray_lpm;")
    lines.append("ELSE")
    lines.append("    aU_Current[3] := aU_Traj[0, 3];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rTemp4 := aU_Traj[0, 4] - aU_Current[4]; (* Withdrawal speed delta move *)")
    lines.append("IF rTemp4 > rMaxDeltaU_Withdrawal_m_min THEN")
    lines.append("    aU_Current[4] := aU_Current[4] + rMaxDeltaU_Withdrawal_m_min;")
    lines.append("ELSIF rTemp4 < -rMaxDeltaU_Withdrawal_m_min THEN")
    lines.append("    aU_Current[4] := aU_Current[4] - rMaxDeltaU_Withdrawal_m_min;")
    lines.append("ELSE")
    lines.append("    aU_Current[4] := aU_Traj[0, 4];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Feed calculated optimal moves to machine physical outputs *)")
    lines.append("rTundish_SlideGate_Cmd_Pct := aU_Current[1];")
    lines.append("rOsc_ServoValve_Flow_Cmd_lpm := aU_Current[2];")
    lines.append("rStrand_Withdrawal_Speed_Cmd := aU_Current[4];")
    lines.append("")
    lines.append("(* Dynamic M-EMS & F-EMS Current Tracking wrt Casting Speed *)")
    lines.append("(* In-Mold EMS: I_MEMS = 400 A + (Speed / 2.5) * 450 A *)")
    lines.append("IF rVoted_Strand_Speed_m_min > 0.2 THEN")
    lines.append("    rMEMS_Drive_Current_Cmd_A := 400.0 + ((rVoted_Strand_Speed_m_min / 2.5) * 450.0);")
    lines.append("    rMEMS_Drive_Freq_Cmd_Hz := 4.5;")
    lines.append("    bMEMS_Drive_Enable_Cmd := bEMS_CoolingWater_Flow_OK;")
    lines.append("    (* Final EMS: I_FEMS = 300 A + (Speed / 2.5) * 350 A *)")
    lines.append("    rFEMS_Drive_Current_Cmd_A := 300.0 + ((rVoted_Strand_Speed_m_min / 2.5) * 350.0);")
    lines.append("    rFEMS_Drive_Freq_Cmd_Hz := 6.0;")
    lines.append("    bFEMS_Drive_Enable_Cmd := bEMS_CoolingWater_Flow_OK;")
    lines.append("ELSE")
    lines.append("    rMEMS_Drive_Current_Cmd_A := 0.0;")
    lines.append("    rMEMS_Drive_Freq_Cmd_Hz := 0.0;")
    lines.append("    bMEMS_Drive_Enable_Cmd := FALSE;")
    lines.append("    rFEMS_Drive_Current_Cmd_A := 0.0;")
    lines.append("    rFEMS_Drive_Freq_Cmd_Hz := 0.0;")
    lines.append("    bFEMS_Drive_Enable_Cmd := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_mpc()
    print(f"Phase 3 MPC length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
