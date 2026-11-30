# -*- coding: utf-8 -*-
"""
phase3_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization
Unrolled N=8 prediction horizon, backward adjoint costate recursion, unrolled
iterations of Projected Gradient Descent (PGD) with physical power clamping and galvo slew limits.
"""

def generate_phase3(num_iterations=2):
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION                                *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* Mathematical Formulation:                                                                            *)")
    lines.append("(*   min J = 0.5 * (x[8] - x_ref[8])^T * P * (x[8] - x_ref[8])                                          *)")
    lines.append("(*         + 0.5 * SUM_{k=0..7} [ (x[k] - x_ref[k])^T * Q * (x[k] - x_ref[k]) + u[k]^T * R * u[k] ]     *)")
    lines.append("(*                                                                                                      *)")
    lines.append("(* Subject to Actuator Physical Limits & Slew Constraints:                                              *)")
    lines.append("(*   0.0 W <= u[k, 1] <= 6000.0 W  (Fiber Laser Modulated Output Power)                                 *)")
    lines.append("(*   |u[k, 1] - u[k-1, 1]| <= 150.0 W/ms (Fiber Resonator Pumping Diode Thermal Slew Limit)             *)")
    lines.append("(*   -250.0 mrad/ms <= u[k, 2] <= 250.0 mrad/ms (Galvo Mirror X Dynamic Angular Acceleration)          *)")
    lines.append("(*   -250.0 mrad/ms <= u[k, 3] <= 250.0 mrad/ms (Galvo Mirror Y Dynamic Angular Acceleration)          *)")
    lines.append("(*   -15.0 mm/ms <= u[k, 4] <= 15.0 mm/ms (Linear Voice Coil Z-Collimator Translation Velocity)        *)")
    lines.append("(*                                                                                                      *)")
    lines.append("(* Algorithm: Multi-Iteration Unrolled Projected Gradient Descent (PGD) with Exact Backward Adjoints   *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # Initialize weights
    lines.append("(* Sub-Step 3.1: Initialize Quadratic Performance Index Weighting Matrices *)")
    q_vals = [2.50, 0.45, 1.80, 0.85, 0.15, 4.50, 4.50, 1.20]
    p_vals = [5.00, 1.00, 3.50, 1.50, 0.30, 9.00, 9.00, 2.50]
    r_vals = [0.00012, 0.0025, 0.0025, 0.0150]

    for i in range(1, 9):
        lines.append(f"Q_weight[{i}] := {q_vals[i-1]:.6f};")
        lines.append(f"P_terminal[{i}] := {p_vals[i-1]:.6f};")
    for m in range(1, 5):
        lines.append(f"R_weight[{m}] := {r_vals[m-1]:.6f};")
    lines.append("")

    # Reference Trajectory Setup across N=8
    lines.append("(* Sub-Step 3.2: Construct Prediction Horizon N=8 Reference Trajectories *)")
    for k in range(0, 9):
        lines.append(f"(* Target Reference at Prediction Step k={k} *)")
        lines.append(f"x_ref_traj[{k},1] := rNominalKeyholeDepth_um;      (* Keyhole Vapor Target Depth [um] *)")
        lines.append(f"x_ref_traj[{k},2] := 0.0;                          (* Steady Axial Drilling Rate [um/ms] *)")
        lines.append(f"x_ref_traj[{k},3] := rTargetMeltPoolTemp_degC;     (* Molten Pool Target Temp [deg C] *)")
        lines.append(f"x_ref_traj[{k},4] := 2.0 * rLocalWaist_um;         (* Target Capillary Aperture Width [um] *)")
        lines.append(f"x_ref_traj[{k},5] := 1.85;                         (* Target Recoil Pressure [bar] *)")
        lines.append(f"x_ref_traj[{k},6] := rSeamTrackingOffsetY_um;      (* Coaxial Vision Seam Center X [um] *)")
        lines.append(f"x_ref_traj[{k},7] := rSeamTrackingOffsetZ_um;      (* Coaxial Vision Seam Center Y [um] *)")
        lines.append(f"x_ref_traj[{k},8] := 0.0;                          (* Ideal Fixture Clamping Strain [um] *)")
    lines.append("")

    # Warm-start control initialization
    lines.append("(* Sub-Step 3.3: Initialize Warm-Start Control Trajectory *)")
    lines.append("IF NOT bWeldCycleActive THEN")
    for k in range(0, 8):
        lines.append(f"    u_traj[{k},1] := 0.0;")
        lines.append(f"    u_traj[{k},2] := 0.0;")
        lines.append(f"    u_traj[{k},3] := 0.0;")
        lines.append(f"    u_traj[{k},4] := 0.0;")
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
    lines.append("(* Sub-Step 3.4: Seed Horizon Starting State from Filtered Observer *)")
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
        lines.append(f"(* Iteration {iter_idx}: Gradient Descent Step & Actuator Physical Constraint Projection *)")
        for k in range(0, 8):
            lines.append(f"(* Step k={k}: Compute Gradient dJ/du and Apply Projection *)")
            for m in range(1, 5):
                bt_str = " + ".join([f"(B_mat[{j},{m}] * lambda_costate[{k+1},{j}])" for j in range(1, 9)])
                lines.append(f"grad_u[{k},{m}] := (R_weight[{m}] * u_traj[{k},{m}]) + ({bt_str});")
                lines.append(f"u_traj[{k},{m}] := u_traj[{k},{m}] - (rAlpha_PGD * grad_u[{k},{m}]);")

            # Physical Bounds & Slew Rate Clamping for each actuator at step k
            lines.append(f"(* Clamping Actuator 1: Laser Modulated Power (0.0 .. 6000.0 W) *)")
            lines.append(f"u_traj[{k},1] := MAX(0.0, MIN(6000.0, u_traj[{k},1]));")
            if k == 0:
                lines.append(f"rDeltaPowerDemand_W := u_traj[0,1] - rLaserPowerModulationCmd_W;")
                lines.append(f"IF (rDeltaPowerDemand_W > rMaxLaserPowerSlewRate_W_per_ms) THEN")
                lines.append(f"    u_traj[0,1] := rLaserPowerModulationCmd_W + rMaxLaserPowerSlewRate_W_per_ms;")
                lines.append(f"ELSIF (rDeltaPowerDemand_W < -rMaxLaserPowerSlewRate_W_per_ms) THEN")
                lines.append(f"    u_traj[0,1] := rLaserPowerModulationCmd_W - rMaxLaserPowerSlewRate_W_per_ms;")
                lines.append(f"END_IF;")
            else:
                lines.append(f"rDeltaPowerDemand_W := u_traj[{k},1] - u_traj[{k-1},1];")
                lines.append(f"IF (rDeltaPowerDemand_W > rMaxLaserPowerSlewRate_W_per_ms) THEN")
                lines.append(f"    u_traj[{k},1] := u_traj[{k-1},1] + rMaxLaserPowerSlewRate_W_per_ms;")
                lines.append(f"ELSIF (rDeltaPowerDemand_W < -rMaxLaserPowerSlewRate_W_per_ms) THEN")
                lines.append(f"    u_traj[{k},1] := u_traj[{k-1},1] - rMaxLaserPowerSlewRate_W_per_ms;")
                lines.append(f"END_IF;")

            lines.append(f"(* Clamping Actuator 2: Galvo X Mirror Torque (-250.0 .. 250.0 mrad/ms) *)")
            lines.append(f"u_traj[{k},2] := MAX(-250.0, MIN(250.0, u_traj[{k},2]));")

            lines.append(f"(* Clamping Actuator 3: Galvo Y Mirror Torque (-250.0 .. 250.0 mrad/ms) *)")
            lines.append(f"u_traj[{k},3] := MAX(-250.0, MIN(250.0, u_traj[{k},3]));")

            lines.append(f"(* Clamping Actuator 4: Dynamic Z-Collimator Linear Velocity (-15.0 .. 15.0 mm/ms) *)")
            lines.append(f"u_traj[{k},4] := MAX(-15.0, MIN(15.0, u_traj[{k},4]));")
            lines.append("")

    # Map optimal first step control u[0, 1..4] to hardware actuator outputs
    lines.append("(* Sub-Step 3.5: Map First Horizon Control Action u[0, 1..4] to Actuator Outputs *)")
    lines.append("IF bWeldCycleActive AND bLaserEmissionEnableCmd THEN")
    lines.append("    rLaserPowerModulationCmd_W := u_traj[0,1];")
    lines.append("    rLaserPowerAnalogVoltage_V := (rLaserPowerModulationCmd_W / 6000.0) * 10.0;")
    lines.append("    rGalvoTorqueX_demand := u_traj[0,2];")
    lines.append("    rGalvoTorqueY_demand := u_traj[0,3];")
    lines.append("    rGalvoZFocusMotorCmd_mm := rGalvoZFocusMotorCmd_mm + (u_traj[0,4] * (dtScanCycleTime_ms * 0.001));")
    lines.append("ELSE")
    lines.append("    rLaserPowerModulationCmd_W := 0.0;")
    lines.append("    rLaserPowerAnalogVoltage_V := 0.0;")
    lines.append("    rGalvoTorqueX_demand := 0.0;")
    lines.append("    rGalvoTorqueY_demand := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase3(num_iterations=2)
    print(f"Phase 3 length: {len(s):,} characters")
