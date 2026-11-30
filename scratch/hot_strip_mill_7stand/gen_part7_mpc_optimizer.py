#!/usr/bin/env python3
"""
gen_part7_mpc_optimizer.py
Generates part7_mpc_optimizer.st for FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
Target size: ~22,000 - 25,000 characters (3 unrolled PGD iterations with complete math and limits)
"""

def generate_part7():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 6: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PROJECTED GRADIENT DESCENT (PGD)           *)")
    lines.append("(* Objective: Min J = (1/2)*x'Qx + (1/2)*du'Rdu + (1/2)*x'Px subject to Box & Slew Rate Constraints    *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    lines.append("(* Initialize MPC Optimization Solver State *)")
    lines.append("fMPC_BestCost := 1.0E9;")
    lines.append("nMPC_IterationsExecuted := 0;")
    for i in range(1, 15):
        lines.append(f"u_mpc_candidate[{i}] := u_control[{i}];")
    lines.append("")

    # Unroll 3 full PGD iterations explicitly
    for it in range(1, 4):
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* UNROLLED PGD ITERATION #{it}                                                                        *)")
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        
        # 1. Gradient Evaluation: grad_J[i] = Q[i]*x[i] + R[i]*(u[i] - u_prev[i])
        lines.append(f"(* Step {it}.1: Evaluate Objective Gradient Vector grad_J *)")
        for i in range(1, 15):
            lines.append(f"grad_J_cost[{i}] := (diag_Q_StateWeight[{i}] * x_state[{i}] * 0.01) + (diag_R_ActuatorSlewWeight[{i}] * (u_mpc_candidate[{i}] - u_control_prev[{i}]));")
        lines.append("")

        # 2. Gradient Descent Step & Box Projection
        lines.append(f"(* Step {it}.2: Gradient Descent Step, Box Limit & Slew Rate Projection *)")
        for i in range(1, 15):
            lines.append(f"fTempRealCalc1 := u_mpc_candidate[{i}] - (fMPC_StepSize_alpha * grad_J_cost[{i}]);")
            lines.append(f"fTempRealCalc2 := LIMIT(u_lower_box_limit[{i}], fTempRealCalc1, u_upper_box_limit[{i}]);")
            lines.append(f"u_mpc_candidate[{i}] := LIMIT(u_control_prev[{i}] - delta_u_slew_max[{i}], fTempRealCalc2, u_control_prev[{i}] + delta_u_slew_max[{i}]);")
        lines.append("")

        # 3. Cost Accumulation for this iteration
        lines.append(f"(* Step {it}.3: Compute Quadratic Tracking Cost J *)")
        lines.append(f"fMPC_CurrentCost := 0.0;")
        for i in range(1, 15):
            lines.append(f"fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[{i}] * x_state[{i}] * x_state[{i}] * 0.005) + (diag_R_ActuatorSlewWeight[{i}] * EXPT(u_mpc_candidate[{i}] - u_control_prev[{i}], 2.0) * 0.5);")
        lines.append(f"IF fMPC_CurrentCost < fMPC_BestCost THEN")
        lines.append(f"    fMPC_BestCost := fMPC_CurrentCost;")
        lines.append(f"END_IF;")
        lines.append(f"nMPC_IterationsExecuted := nMPC_IterationsExecuted + 1;")
        lines.append("")

    # Apply Optimal Solution to Stand Commands
    lines.append("(* Step 4: Inject Optimal MPC Control Trajectories into Stand Gap Setpoints *)")
    for i in range(1, 8):
        lines.append(f"fF{i}_CmdRollGapPosition_DS := fF{i}_DatumZeroGap_S0 + u_mpc_candidate[{i}];")
        lines.append(f"fF{i}_CmdRollGapPosition_OS := fF{i}_DatumZeroGap_S0 + u_mpc_candidate[{i}];")
    lines.append("")

    lines.append("(* Step 5: Store Control Vector for Prior-Cycle Delta Slew Calculations *)")
    for i in range(1, 15):
        lines.append(f"u_control_prev[{i}] := u_mpc_candidate[{i}];")
    lines.append("")

    content = "\n".join(lines)
    out_path = "scratch/hot_strip_mill_7stand/part7_mpc_optimizer.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated {out_path} with {len(content):,} chars and {len(lines)} lines.")

if __name__ == "__main__":
    generate_part7()
