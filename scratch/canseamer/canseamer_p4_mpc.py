#!/usr/bin/env python3
"""
canseamer_p4_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8).

Features:
- Real-Time Iteration (RTI) unrolled forward-backward shooting across horizon N=8.
- Unrolled forward state prediction trajectory x[k+1] = A * x[k] + B * u[k] for k=0..7.
- Quadratic terminal costate boundary condition lambda[8] = P * (x[8] - x_ref).
- Unrolled backward adjoint costate recursion lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1].
- Unrolled control Hamiltonian gradient grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1].
- Projected Gradient Descent (PGD) with physical actuator stroke, speed, and pressure saturation.
- Dynamic slew rate limiter applied to optimal control move u_opt[0].
"""

def generate_mpc_iteration(iter_num):
    lines = []
    lines.append(f"(* ==================================================================================================================== *)")
    lines.append(f"(* MPC REAL-TIME ITERATION (RTI) PASS #{iter_num}: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8                        *)")
    lines.append(f"(* ==================================================================================================================== *)")
    lines.append("")

    # Step 1: Forward Trajectory Propagation (k = 0 to 7 -> x_traj[k+1])
    lines.append(f"(* --- PASS {iter_num}.1: UNROLLED FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)")
    for k in range(8):
        lines.append(f"(* Prediction Stage k = {k} -> State Vector x[{k+1}] *)")
        for i in range(1, 9):
            a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_Traj[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Traj[{k}, {m}])" for m in range(1, 5)])
            lines.append(f"aX_Traj[{k+1}, {i}] := {a_terms} +")
            lines.append(f"                      {b_terms};")
        lines.append("")

    # Step 2: Terminal Costate Boundary Condition (k = 8: lambda = P * (x_8 - x_ref))
    lines.append(f"(* --- PASS {iter_num}.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda[8] = P * (x_8 - x_ref)) --- *)")
    for i in range(1, 9):
        p_terms = " + ".join([f"(mP_TerminalWeight[{i}, {j}] * (aX_Traj[8, {j}] - aX_Reference[{j}]))" for j in range(1, 9)])
        lines.append(f"aLambda_Costate[8, {i}] := {p_terms};")
    lines.append("")

    # Step 3: Backward Adjoint Costate Recursion (k = 7 down to 0)
    lines.append(f"(* --- PASS {iter_num}.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)")
    lines.append(f"(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)")
    for k in range(7, -1, -1):
        lines.append(f"(* Adjoint Recursion Stage k = {k}: Backward Multiplier lambda[{k}] *)")
        for i in range(1, 9):
            q_terms = " + ".join([f"(mQ_StateWeight[{i}, {j}] * (aX_Traj[{k}, {j}] - aX_Reference[{j}]))" for j in range(1, 9)])
            at_terms = " + ".join([f"(mA_Matrix[{j}, {i}] * aLambda_Costate[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"aLambda_Costate[{k}, {i}] := {q_terms} +")
            lines.append(f"                            {at_terms};")
        lines.append("")

    # Step 4: Control Cost Gradient Calculation (k = 0 to 7)
    lines.append(f"(* --- PASS {iter_num}.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)")
    lines.append(f"(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)")
    for k in range(8):
        lines.append(f"(* Control Sensitivity Stage k = {k}: Actuator Gradient grad_u[{k}] *)")
        for m in range(1, 5):
            r_terms = " + ".join([f"(mR_ActuatorWeight[{m}, {l}] * (aU_Traj[{k}, {l}] - aU_Reference[{l}]))" for l in range(1, 5)])
            bt_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aLambda_Costate[{k+1}, {i}])" for i in range(1, 9)])
            lines.append(f"aGrad_U[{k}, {m}] := {r_terms} +")
            lines.append(f"                    {bt_terms};")
        lines.append("")

    # Step 5: Projected Gradient Descent (PGD) Update with Hard Box Constraints
    lines.append(f"(* --- PASS {iter_num}.5: PROJECTED GRADIENT DESCENT (PGD) UPDATE WITH HARD CONSTRAINTS --- *)")
    lines.append(f"(* u_new[k] = SAT(u[k] - alpha * grad_u[k], u_min, u_max) *)")
    for k in range(8):
        lines.append(f"(* Horizon Stage k = {k} Actuator Saturation Clamping *)")
        # u1: Lifter Proportional Pressure (2.0 .. 6.0 bar)
        lines.append(f"aU_Traj[{k}, 1] := aU_Traj[{k}, 1] - (rMPC_StepSize_Alpha * aGrad_U[{k}, 1]);")
        lines.append(f"IF aU_Traj[{k}, 1] < 2.00 THEN")
        lines.append(f"    aU_Traj[{k}, 1] := 2.00; (* Minimum lifter pressure to prevent can slippage *)")
        lines.append(f"ELSIF aU_Traj[{k}, 1] > 6.00 THEN")
        lines.append(f"    aU_Traj[{k}, 1] := 6.00; (* Maximum lifter pneumatic chamber rating *)")
        lines.append(f"END_IF;")

        # u2: Seaming Roll Lever Cam Advance (10.0 .. 28.0 deg)
        lines.append(f"aU_Traj[{k}, 2] := aU_Traj[{k}, 2] - (rMPC_StepSize_Alpha * aGrad_U[{k}, 2]);")
        lines.append(f"IF aU_Traj[{k}, 2] < 10.0 THEN")
        lines.append(f"    aU_Traj[{k}, 2] := 10.0; (* Minimum mechanical cam clearance boundary *)")
        lines.append(f"ELSIF aU_Traj[{k}, 2] > 28.0 THEN")
        lines.append(f"    aU_Traj[{k}, 2] := 28.0; (* Maximum cam advance stroke limit *)")
        lines.append(f"END_IF;")

        # u3: Under-Cover CO2 Dosing Valve (30.0 .. 95.0 %)
        lines.append(f"aU_Traj[{k}, 3] := aU_Traj[{k}, 3] - (rMPC_StepSize_Alpha * aGrad_U[{k}, 3]);")
        lines.append(f"IF aU_Traj[{k}, 3] < 30.0 THEN")
        lines.append(f"    aU_Traj[{k}, 3] := 30.0; (* Baseline continuous inert blanket shroud *)")
        lines.append(f"ELSIF aU_Traj[{k}, 3] > 95.0 THEN")
        lines.append(f"    aU_Traj[{k}, 3] := 95.0; (* Maximum proportional valve flow stroke *)")
        lines.append(f"END_IF;")

        # u4: Carousel Servo Drive Speed (40.0 .. 140.0 rpm -> 30k to 100k CPH)
        lines.append(f"aU_Traj[{k}, 4] := aU_Traj[{k}, 4] - (rMPC_StepSize_Alpha * aGrad_U[{k}, 4]);")
        lines.append(f"IF aU_Traj[{k}, 4] < 40.0 THEN")
        lines.append(f"    aU_Traj[{k}, 4] := 40.0; (* Jog / infeed creep lower velocity *)")
        lines.append(f"ELSIF aU_Traj[{k}, 4] > 140.0 THEN")
        lines.append(f"    aU_Traj[{k}, 4] := 140.0; (* Top speed velocity ceiling (100,800 CPH) *)")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

def generate_phase3_mpc():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                                  *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")
    lines.append("(* Warm-Start Initial Trajectory State: Initialize stage 0 with current estimated state *)")
    for i in range(1, 9):
        lines.append(f"aX_Traj[0, {i}] := aX_Estimated[{i}];")
    lines.append("")

    # Execute Pass 1
    lines.append(generate_mpc_iteration(1))

    # Control Move Extraction & Actuator Slew Rate Limiting
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* EXTRACTION OF FIRST CONTROL MOVE u_opt[0] & DYNAMIC ACTUATOR SLEW RATE LIMITING                                    *)")
    lines.append("(* ==================================================================================================================== *)")
    for m in range(1, 5):
        lines.append(f"(* Actuator Channel u{m} Slew Limiter *)")
        lines.append(f"rTemp1 := aU_Traj[0, {m}] - aU_Current[{m}]; (* Commanded step delta *)")
        lines.append(f"rTemp2 := aU_SlewRateLimit[{m}] * rDeltaTime_s; (* Max permissible step per 1ms cycle *)")
        lines.append(f"IF rTemp1 > rTemp2 THEN")
        lines.append(f"    aU_Optimal[{m}] := aU_Current[{m}] + rTemp2;")
        lines.append(f"ELSIF rTemp1 < -rTemp2 THEN")
        lines.append(f"    aU_Optimal[{m}] := aU_Current[{m}] - rTemp2;")
        lines.append("ELSE")
        lines.append(f"    aU_Optimal[{m}] := aU_Traj[0, {m}];")
        lines.append("END_IF;")
        lines.append(f"aU_Current[{m}] := aU_Optimal[{m}]; (* Commit optimal move to internal state *)")
        lines.append("")

    lines.append("(* Map Optimal Control Vector to Physical Machine Actuator Outputs *)")
    lines.append("rLifterProportionalPressureCmd_bar := aU_Current[1] + rDynamicLifterForceOffset_kN * 1.50;")
    lines.append("rOp1RollCamAdvanceCmd_deg          := aU_Current[2];")
    lines.append("rOp2RollCamAdvanceCmd_deg          := aU_Current[2] * 0.92; (* 2nd op mechanical cam differential *)")
    lines.append("rUnderCoverCO2ValveCmd_Pct         := aU_Current[3] + rDynamicCO2_DosingPressureOffset_bar * 5.0;")
    lines.append("rTurretMainMotorSpeedCmd_RPM       := aU_Current[4];")
    lines.append("rInfeedWormMotorSpeedCmd_RPM       := aU_Current[4] * 1.00; (* 1:1 gear ratio electronic camming *)")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_phase3_mpc()
    print(f"Phase 3 MPC character count: {len(text):,} chars | {len(text.splitlines()):,} lines")
