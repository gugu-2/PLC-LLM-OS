# -*- coding: utf-8 -*-
"""
phase3_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization
Unrolled N=8 prediction horizon, backward adjoint costate recursion, unrolled
iterations of Projected Gradient Descent (PGD) with physical power clamping and slew limits.
"""

def generate_phase3(num_iterations=2):
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION                                *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* Optimization Formulation:                                                                            *)")
    lines.append("(*   min J = SUM_{k=1..8} [ (x_k - x_ref)^T * Q * (x_k - x_ref) ]                                       *)")
    lines.append("(*         + SUM_{k=0..7} [ Delta_u_k^T * R * Delta_u_k ]                                               *)")
    lines.append("(*         + (x_8 - x_ref)^T * P * (x_8 - x_ref)                                                         *)")
    lines.append("(* Subject to Actuator Constraints:                                                                     *)")
    lines.append("(*   0.0 W <= P_laser <= 12,000.0 W                                                                     *)")
    lines.append("(*   |d P_laser / dt| <= 400.0 W/ms (Laser Diode Slew Rate Limit)                                       *)")
    lines.append("(*   20.0% <= Core_Ring_Ratio <= 90.0%                                                                  *)")
    lines.append("(*   100.0 Hz <= f_wobble <= 800.0 Hz                                                                   *)")
    lines.append("(*   15.0 l/min <= Flow_argon <= 50.0 l/min                                                             *)")
    lines.append("(* Solution Technique: Unrolled Multi-Iteration Projected Gradient Descent (PGD) with Adjoint Costates   *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # Initialize reference trajectories across horizon
    lines.append("(* Sub-Step 3.1: Build Prediction Horizon N=8 Reference Trajectories *)")
    for k in range(0, 9):
        lines.append(f"x_ref_traj[{k},1] := rTargetPenetrationDepth_um; (* Target Keyhole Depth [um] *)")
        lines.append(f"x_ref_traj[{k},2] := 0.0;                       (* Target Steady Penetration Velocity [um/ms] *)")
        lines.append(f"x_ref_traj[{k},3] := 1680.0;                    (* Target Melt Pool Steady Temperature [deg C] *)")
        lines.append(f"x_ref_traj[{k},4] := 115.0;                     (* Target Capillary Aperture Radius [um] *)")
        lines.append(f"x_ref_traj[{k},5] := 1420.0;                    (* Target Plume Radiative Emission [mV] *)")
        lines.append(f"x_ref_traj[{k},6] := 520.0;                     (* Target Dissimilar Interface Temp [deg C] *)")
        lines.append(f"x_ref_traj[{k},7] := 35.0;                      (* Target Back-Reflection Optical Power [W] *)")
        lines.append(f"x_ref_traj[{k},8] := 25.0;                      (* Maximum Tolerated IMC Layer Thickness [nm] *)")
    lines.append("")

    # Initialize baseline control inputs if weld cycle inactive
    lines.append("(* Sub-Step 3.2: Initialize Warm-Start Control Trajectory *)")
    lines.append("IF NOT bLaserEmissionEnable THEN")
    for k in range(0, 8):
        lines.append(f"    u_traj[{k},1] := 0.0;")
        lines.append(f"    u_traj[{k},2] := rLaserCoreRingRatio_Pct;")
        lines.append(f"    u_traj[{k},3] := rWobbleFrequency_Hz;")
        lines.append(f"    u_traj[{k},4] := rArgonNominalFlowRate_lpm;")
    lines.append("ELSE")
    lines.append("    (* Shift previous optimal solution forward for warm-start *)")
    for k in range(0, 7):
        lines.append(f"    u_traj[{k},1] := u_traj[{k+1},1];")
        lines.append(f"    u_traj[{k},2] := u_traj[{k+1},2];")
        lines.append(f"    u_traj[{k},3] := u_traj[{k+1},3];")
        lines.append(f"    u_traj[{k},4] := u_traj[{k+1},4];")
    lines.append("    u_traj[7,1] := u_traj[6,1];")
    lines.append("    u_traj[7,2] := u_traj[6,2];")
    lines.append("    u_traj[7,3] := u_traj[6,3];")
    lines.append("    u_traj[7,4] := u_traj[6,4];")
    lines.append("END_IF;")
    lines.append("")

    # Seed current state at k=0
    lines.append("(* Seed Horizon Starting State from Filtered Observer *)")
    for i in range(1, 9):
        lines.append(f"x_traj[0,{i}] := x_state[{i}];")
    lines.append("")

    # Unrolled PGD Iterations
    for iter_idx in range(1, num_iterations + 1):
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* PROJECTED GRADIENT DESCENT (PGD) UNROLLED ITERATION {iter_idx} OF {num_iterations}                                       *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        
        # 1. Forward State Propagation across N=8
        lines.append(f"(* Iteration {iter_idx}: Forward State Trajectory Simulation Across N=8 Horizon *)")
        for k in range(0, 8):
            lines.append(f"(* Propagation Step k={k} -> k+1={k+1} *)")
            for i in range(1, 9):
                a_str = " + ".join([f"(A_mat[{i},{j}] * x_traj[{k},{j}])" for j in range(1, 9)])
                b_str = " + ".join([f"(B_mat[{i},{m}] * u_traj[{k},{m}])" for m in range(1, 5)])
                lines.append(f"x_traj[{k+1},{i}] := {a_str} + {b_str};")
            lines.append("")

        # 2. Terminal Costate Evaluation at k=8
        lines.append(f"(* Iteration {iter_idx}: Backward Adjoint Terminal Costates lambda[8, 1..8] *)")
        for i in range(1, 9):
            lines.append(f"lambda_costate[8,{i}] := P_terminal[{i}] * (x_traj[8,{i}] - x_ref_traj[8,{i}]);")
        lines.append("")

        # 3. Backward Costate Recursion from k=7 down to 1
        lines.append(f"(* Iteration {iter_idx}: Backward Costate Adjoint Recursion (lambda_k = Q*e_k + A^T * lambda_{{k+1}}) *)")
        for k in range(7, 0, -1):
            lines.append(f"(* Backward Costate Step k={k} *)")
            for i in range(1, 9):
                at_str = " + ".join([f"(A_mat[{j},{i}] * lambda_costate[{k+1},{j}])" for j in range(1, 9)])
                lines.append(f"lambda_costate[{k},{i}] := (Q_weight[{i}] * (x_traj[{k},{i}] - x_ref_traj[{k},{i}])) + ({at_str});")
            lines.append("")

        # 4. Projected Gradient Step & Constraint Projection across k=0..7
        lines.append(f"(* Iteration {iter_idx}: Control Gradient Evaluation, PGD Step & Actuator Slew Clamping *)")
        for k in range(0, 8):
            lines.append(f"(* Control Horizon Step k={k} *)")
            # Control Input 1: Laser Total Output Power [W]
            lines.append(f"(* --- Input 1: Laser Power P_laser [W] --- *)")
            bt_str1 = " + ".join([f"(B_mat[{i},1] * lambda_costate[{k+1},{i}])" for i in range(1, 9)])
            if k == 0:
                lines.append(f"grad_u[{k},1] := (R_weight[1] * (u_traj[{k},1] - u_prev[1])) + ({bt_str1});")
            else:
                lines.append(f"grad_u[{k},1] := (R_weight[1] * (u_traj[{k},1] - u_traj[{k-1},1])) + ({bt_str1});")
            lines.append(f"u_traj[{k},1] := u_traj[{k},1] - (rMpcStepSizeAlpha * grad_u[{k},1]);")
            # Hard Bounds & Slew Clamping
            lines.append(f"IF u_traj[{k},1] < 0.0 THEN u_traj[{k},1] := 0.0; END_IF;")
            lines.append(f"IF u_traj[{k},1] > 12000.0 THEN u_traj[{k},1] := 12000.0; END_IF;")
            if k == 0:
                lines.append(f"IF (u_traj[{k},1] - u_prev[1]) > 400.0 THEN u_traj[{k},1] := u_prev[1] + 400.0; END_IF;")
                lines.append(f"IF (u_prev[1] - u_traj[{k},1]) > 400.0 THEN u_traj[{k},1] := u_prev[1] - 400.0; END_IF;")
            else:
                lines.append(f"IF (u_traj[{k},1] - u_traj[{k-1},1]) > 400.0 THEN u_traj[{k},1] := u_traj[{k-1},1] + 400.0; END_IF;")
                lines.append(f"IF (u_traj[{k-1},1] - u_traj[{k},1]) > 400.0 THEN u_traj[{k},1] := u_traj[{k-1},1] - 400.0; END_IF;")
            lines.append("")

            # Control Input 2: Core/Ring Ratio [%]
            lines.append(f"(* --- Input 2: Core/Ring Power Ratio [%] --- *)")
            bt_str2 = " + ".join([f"(B_mat[{i},2] * lambda_costate[{k+1},{i}])" for i in range(1, 9)])
            if k == 0:
                lines.append(f"grad_u[{k},2] := (R_weight[2] * (u_traj[{k},2] - u_prev[2])) + ({bt_str2});")
            else:
                lines.append(f"grad_u[{k},2] := (R_weight[2] * (u_traj[{k},2] - u_traj[{k-1},2])) + ({bt_str2});")
            lines.append(f"u_traj[{k},2] := u_traj[{k},2] - (rMpcStepSizeAlpha * grad_u[{k},2]);")
            lines.append(f"IF u_traj[{k},2] < 20.0 THEN u_traj[{k},2] := 20.0; END_IF;")
            lines.append(f"IF u_traj[{k},2] > 90.0 THEN u_traj[{k},2] := 90.0; END_IF;")
            lines.append("")

            # Control Input 3: Wobble Frequency [Hz]
            lines.append(f"(* --- Input 3: Wobble Oscillation Frequency [Hz] --- *)")
            bt_str3 = " + ".join([f"(B_mat[{i},3] * lambda_costate[{k+1},{i}])" for i in range(1, 9)])
            if k == 0:
                lines.append(f"grad_u[{k},3] := (R_weight[3] * (u_traj[{k},3] - u_prev[3])) + ({bt_str3});")
            else:
                lines.append(f"grad_u[{k},3] := (R_weight[3] * (u_traj[{k},3] - u_traj[{k-1},3])) + ({bt_str3});")
            lines.append(f"u_traj[{k},3] := u_traj[{k},3] - (rMpcStepSizeAlpha * grad_u[{k},3]);")
            lines.append(f"IF u_traj[{k},3] < 100.0 THEN u_traj[{k},3] := 100.0; END_IF;")
            lines.append(f"IF u_traj[{k},3] > 800.0 THEN u_traj[{k},3] := 800.0; END_IF;")
            lines.append("")

            # Control Input 4: Argon Shielding Gas Flow [l/min]
            lines.append(f"(* --- Input 4: Inert Argon Gas Mass Flow Rate [l/min] --- *)")
            bt_str4 = " + ".join([f"(B_mat[{i},4] * lambda_costate[{k+1},{i}])" for i in range(1, 9)])
            if k == 0:
                lines.append(f"grad_u[{k},4] := (R_weight[4] * (u_traj[{k},4] - u_prev[4])) + ({bt_str4});")
            else:
                lines.append(f"grad_u[{k},4] := (R_weight[4] * (u_traj[{k},4] - u_traj[{k-1},4])) + ({bt_str4});")
            lines.append(f"u_traj[{k},4] := u_traj[{k},4] - (rMpcStepSizeAlpha * grad_u[{k},4]);")
            lines.append(f"IF u_traj[{k},4] < 15.0 THEN u_traj[{k},4] := 15.0; END_IF;")
            lines.append(f"IF u_traj[{k},4] > 50.0 THEN u_traj[{k},4] := 50.0; END_IF;")
            lines.append("")

    # Extract Optimal Real-Time Actuator Commands (Receding Horizon Step k=0)
    lines.append("(* Sub-Step 3.3: Extract Optimal First-Step Control Action (Receding Horizon Execution) *)")
    lines.append("IF bLaserEmissionEnable AND bEnableOCTClosedLoop THEN")
    lines.append("    rCmdLaserPowerTotal_W := u_traj[0,1];")
    lines.append("    rLaserCoreRingRatio_Pct := u_traj[0,2];")
    lines.append("    rWobbleFrequency_Hz := u_traj[0,3];")
    lines.append("    rCmdArgonGasValve_Pct := (u_traj[0,4] / 60.0) * 100.0;")
    lines.append("ELSE")
    lines.append("    IF NOT bLaserEmissionEnable THEN")
    lines.append("        rCmdLaserPowerTotal_W := 0.0;")
    lines.append("    ELSE")
    lines.append("        (* Manual Feedforward Mode *)")
    lines.append("        rCmdLaserPowerTotal_W := rLaserPowerNominal_W;")
    lines.append("    END_IF;")
    lines.append("    rCmdArgonGasValve_Pct := (rArgonNominalFlowRate_lpm / 60.0) * 100.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Apportion Power between Core and Annular Ring Fibers *)")
    lines.append("rCmdLaserCorePower_W := rCmdLaserPowerTotal_W * (rLaserCoreRingRatio_Pct / 100.0);")
    lines.append("rCmdLaserRingPower_W := rCmdLaserPowerTotal_W * (1.0 - (rLaserCoreRingRatio_Pct / 100.0));")
    lines.append("")
    lines.append("(* Record Past Control Execution for Rate-of-Change Calculations *)")
    lines.append("u_prev[1] := rCmdLaserPowerTotal_W;")
    lines.append("u_prev[2] := rLaserCoreRingRatio_Pct;")
    lines.append("u_prev[3] := rWobbleFrequency_Hz;")
    lines.append("u_prev[4] := rVotedArgonFlow_lpm;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase3(num_iterations=2)
    print("Phase 3 (2 iters) chars:", len(txt))
    txt3 = generate_phase3(num_iterations=3)
    print("Phase 3 (3 iters) chars:", len(txt3))
