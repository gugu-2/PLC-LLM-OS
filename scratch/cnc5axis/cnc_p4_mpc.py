# scratch/cnc5axis/cnc_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8):
- Quadratic State Penalty Matrix Q, Actuator Cost R, Terminal Cost P
- Fully unrolled Forward State Trajectories (x_pred[k+1] = A*x_pred[k] + B*u_pred[k])
- Fully unrolled Backward Adjoint Costate Recursion (lambda[k] = Q*x_pred[k] + A^T*lambda[k+1])
- Unrolled Control Gradient Evaluation (grad_u = R*u + B^T*lambda[k+1])
- Projected Gradient Descent (PGD) with Physical Actuator Box Constraints and Slew-Rate Limiting
- Execution of first control move u[0] to physical machine actuators
"""

def generate_part4():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS      === *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("")
    lines.append("(* Initialize horizon base state x_pred[0] from current estimated state vector arrX *)")
    for i in range(1, 9):
        lines.append(f"arrX_Pred[0, {i}] := arrX[{i}];")
    lines.append("")

    lines.append("(* Initialize predicted control sequence arrU_Pred[k, m] from previous executed setpoints *)")
    for k in range(8):
        lines.append(f"arrU_Pred[{k}, 1] := arrU_Prev[1]; (* Chiller valve [%] *)")
        lines.append(f"arrU_Pred[{k}, 2] := arrU_Prev[2]; (* Feed override [%] *)")
        lines.append(f"arrU_Pred[{k}, 3] := arrU_Prev[3]; (* SSV delta speed [rpm] *)")
        lines.append(f"arrU_Pred[{k}, 4] := arrU_Prev[4]; (* Coolant servo pressure [bar] *)")
    lines.append("")

    # We unroll 2 complete iterations of Projected Gradient Descent (PGD Pass 1 and Pass 2)
    for iteration in [1, 2]:
        lines.append(f"(* --------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* --- MPC PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION PASS {iteration} OF 2 --- *)")
        lines.append(f"(* --------------------------------------------------------------------------------------------- *)")
        lines.append("")

        # 1. Forward State Prediction x_pred[k+1] = A * x_pred[k] + B * u_pred[k]
        lines.append(f"(* Forward State Simulation Horizon Stages k=0 to 7 (Pass {iteration}) *)")
        for k in range(8):
            lines.append(f"(* --- Horizon Stage k = {k} -> {k+1} --- *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"(arrA[{i}, {j}] * arrX_Pred[{k}, {j}])" for j in range(1, 9)])
                b_terms = " + ".join([f"(arrB[{i}, {m}] * arrU_Pred[{k}, {m}])" for m in range(1, 5)])
                lines.append(f"arrX_Pred[{k+1}, {i}] := {a_terms} + {b_terms};")
            lines.append("")

        # 2. Terminal Costate Evaluation at k=8: lambda[8, i] = P[i] * x_pred[8, i]
        lines.append(f"(* Terminal Horizon Costate Boundary Evaluation lambda[8] (Pass {iteration}) *)")
        for i in range(1, 9):
            lines.append(f"arrLambda[8, {i}] := arrMPC_P[{i}] * arrX_Pred[8, {i}];")
        lines.append("")

        # 3. Backward Adjoint Costate Recursion: lambda[k, i] = Q[i]*x_pred[k, i] + A^T * lambda[k+1]
        lines.append(f"(* Backward Adjoint Costate Recursion Stages k=7 down to 0 (Pass {iteration}) *)")
        for k in range(7, -1, -1):
            lines.append(f"(* --- Costate Adjoint Stage k = {k} --- *)")
            for i in range(1, 9):
                # Notice A^T[i, j] = arrA[j, i]
                at_terms = " + ".join([f"(arrA[{j}, {i}] * arrLambda[{k+1}, {j}])" for j in range(1, 9)])
                lines.append(f"arrLambda[{k}, {i}] := (arrMPC_Q[{i}] * arrX_Pred[{k}, {i}]) + {at_terms};")
            lines.append("")

        # 4. Projected Gradient Descent Update: grad_u = R*u + B^T * lambda[k+1]
        lines.append(f"(* Projected Gradient Evaluation & Actuator Box Projection Stages k=0 to 7 (Pass {iteration}) *)")
        for k in range(8):
            lines.append(f"(* --- Horizon Input Stage k = {k} --- *)")
            for m in range(1, 5):
                # Notice B^T[m, j] = arrB[j, m]
                bt_terms = " + ".join([f"(arrB[{j}, {m}] * arrLambda[{k+1}, {j}])" for j in range(1, 9)])
                lines.append(f"arrGradU[{k}, {m}] := (arrMPC_R[{m}] * arrU_Pred[{k}, {m}]) + {bt_terms};")
                lines.append(f"arrU_Pred[{k}, {m}] := arrU_Pred[{k}, {m}] - (rMPC_StepSize * arrGradU[{k}, {m}]);")
                lines.append(f"(* Physical Box Constraint Clamping for Actuator {m} *)")
                lines.append(f"IF arrU_Pred[{k}, {m}] < arrU_Min[{m}] THEN")
                lines.append(f"    arrU_Pred[{k}, {m}] := arrU_Min[{m}];")
                lines.append(f"ELSIF arrU_Pred[{k}, {m}] > arrU_Max[{m}] THEN")
                lines.append(f"    arrU_Pred[{k}, {m}] := arrU_Max[{m}];")
                lines.append(f"END_IF;")
                lines.append("")

    # Actuator Slew Rate Limiting & Execution of First Control Move arrU_Pred[0, m]
    lines.append("(* --- Dynamic Actuator Slew Rate Limiting & First Control Step Execution --- *)")
    actuator_names = [
        "Spindle Chiller Proportional Mixing Valve [%]",
        "Adaptive Feedrate Override [%]",
        "SSV Harmonic Spindle Speed Variation [rpm]",
        "Through-Spindle High Pressure Coolant Servo Pump [bar]"
    ]
    for m in range(1, 5):
        lines.append(f"(* Slew limiter for {actuator_names[m-1]} *)")
        lines.append(f"rTempDiff := arrU_Pred[0, {m}] - arrU_Prev[{m}];")
        lines.append(f"IF rTempDiff > arrU_SlewMax[{m}] THEN")
        lines.append(f"    arrU_Pred[0, {m}] := arrU_Prev[{m}] + arrU_SlewMax[{m}];")
        lines.append(f"ELSIF rTempDiff < -arrU_SlewMax[{m}] THEN")
        lines.append(f"    arrU_Pred[0, {m}] := arrU_Prev[{m}] - arrU_SlewMax[{m}];")
        lines.append(f"END_IF;")
        lines.append(f"arrU_Prev[{m}] := arrU_Pred[0, {m}];")
        lines.append("")

    lines.append("(* Dispatch MPC Optimized Commands to CNC Physical Subsystems *)")
    lines.append("rChillerValveModulationPct := arrU_Pred[0, 1];")
    lines.append("rAdaptiveFeedOverride := arrU_Pred[0, 2];")
    lines.append("rModulatedSpindleSpeed := rSpindleSpeedCmd + arrU_Pred[0, 3];")
    lines.append("rCoolantPumpCmdPress := arrU_Pred[0, 4];")
    lines.append("(* Coolant pump frequency converter reference calculation: 50Hz = 70 bar nominal *)")
    lines.append("rCoolantPumpVFD_Freq := (rCoolantPumpCmdPress / 70.0) * 50.0;")
    lines.append("IF rCoolantPumpVFD_Freq > 60.0 THEN")
    lines.append("    rCoolantPumpVFD_Freq := 60.0;")
    lines.append("ELSIF rCoolantPumpVFD_Freq < 0.0 THEN")
    lines.append("    rCoolantPumpVFD_Freq := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part4()
    print(f"P4 character count: {len(content):,}")
    print(f"P4 line count: {len(content.splitlines()):,}")
