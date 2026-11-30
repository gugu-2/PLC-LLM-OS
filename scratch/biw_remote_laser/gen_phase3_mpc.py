# -*- coding: utf-8 -*-
"""
gen_phase3_mpc.py - Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization.
Unrolled N=8 Prediction Horizon with Quadratic Cost Minimization, Adjoint Costates,
Projected Gradient Descent (PGD), and Actuator Box & Slew Constraints.
"""

def generate_phase3_mpc():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Model Predictive Control (MPC) Architecture:")
    lines.append("   Prediction Horizon: N = 8 discrete steps (horizon span T_horiz = 8.0 ms)")
    lines.append("   Cost Functional: J = sum_{k=0..7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k + Delta_u_k^T * S * Delta_u_k ]")
    lines.append("                        + (x_8 - x_ref)^T * P * (x_8 - x_ref)")
    lines.append("   Optimization Method: Unrolled Projected Gradient Descent (PGD) using exact discrete adjoint costate propagation:")
    lines.append("     Lambda_8 = P * (x_8 - x_ref)")
    lines.append("     Lambda_k = Q * (x_k - x_ref) + A^T * Lambda_{k+1}")
    lines.append("     Grad_u_k = B^T * Lambda_{k+1} + R * u_k + S * (u_k - u_{k-1})")
    lines.append("   Box Constraints: 0.0 <= P_laser <= 8.0 kW, -2.5 <= Tau_galvo <= +2.5 N*m, -500.0 <= V_z <= +500.0 mm/s")
    lines.append("*)")
    lines.append("")

    # MPC Weighting diagonal initialization
    lines.append("(* Step 1: Initialize MPC quadratic penalty weights and target reference state vector *)")
    q_weights = [0.065, 0.0035, 1.450, 1.450, 0.850, 18.500, 0.120, 3.200]
    r_weights = [0.085, 0.00065, 0.00065, 0.025]
    s_weights = [0.280, 0.0025, 0.0025, 0.085]
    
    for i, q in enumerate(q_weights):
        lines.append(f"Q_diag[{i+1}] := {q:0.5f}; (* State x[{i+1}] quadratic error penalty *)")
        lines.append(f"P_terminal[{i+1}] := {q * 2.8:0.5f}; (* State x[{i+1}] terminal cost penalty *)")
    lines.append("")
    for i, r in enumerate(r_weights):
        lines.append(f"R_diag[{i+1}] := {r:0.5f}; (* Control input u[{i+1}] effort penalty *)")
        lines.append(f"S_diag[{i+1}] := {s_weights[i]:0.5f}; (* Control rate Delta_u[{i+1}] slew penalty *)")
    lines.append("")

    # Reference state setup
    lines.append("(* Step 2: Assemble dynamic target setpoint reference vector x_target[1..8] *)")
    lines.append("x_target[1] := 1450.0; (* Target keyhole penetration depth for BIW galvanized lap joint [um] *)")
    lines.append("x_target[2] := 1720.0; (* Target molten weld pool surface temperature [deg C] *)")
    lines.append("x_target[3] := rSeamLateralOffsetX;  (* Seam tracking lateral setpoint [um] *)")
    lines.append("x_target[4] := rSeamVerticalOffsetY; (* Seam tracking normal height setpoint [um] *)")
    lines.append("x_target[5] := 0.0;                  (* Dynamic beam waist focal location at sheet surface [um] *)")
    lines.append("x_target[6] := 1.013;                (* Target zinc plume pressure at ambient atmospheric [bar] *)")
    lines.append("x_target[7] := 1150.0;                (* Target solidified weld bead crown width [um] *)")
    lines.append("x_target[8] := 0.0;                   (* Target zero optical thermal distortion [um] *)")
    lines.append("")

    # Seed horizon step 0 with current estimated state
    lines.append("(* Step 3: Seed horizon initial state X[0] from current estimated cyber-physical state *)")
    for i in range(8):
        lines.append(f"mpc_X_step0[{i+1}] := x_state[{i+1}];")
    lines.append("")

    # Initialize warm-start control sequence
    lines.append("(* Step 4: Seed initial control guess across horizon (warm start from previous commands) *)")
    for step in range(8):
        lines.append(f"(* Control input initial guess at prediction step {step} *)")
        lines.append(f"mpc_U_step{step}[1] := rLaserNominalPowerTarget;")
        lines.append(f"mpc_U_step{step}[2] := rMPC_GalvoTorqueOptimalX;")
        lines.append(f"mpc_U_step{step}[3] := rMPC_GalvoTorqueOptimalY;")
        lines.append(f"mpc_U_step{step}[4] := 0.0;")
    lines.append("")

    # Single comprehensive unrolled PGD pass
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* UNROLLED FORWARD PROPAGATION, COSTATE EVALUATION & PROJECTED GRADIENT DESCENT *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Forward propagation across steps 0..7 -> steps 1..8
    lines.append("(* --- Unrolled Forward State Propagation across Horizon k=0..7 --- *)")
    for k in range(8):
        next_k = k + 1
        lines.append(f"(* Propagate state from step k={k} to k={next_k}: X_{next_k} = A * X_{k} + B * U_{k} *)")
        for i in range(8):
            lines.append(f"rTempSum := 0.0;")
            for j in range(8):
                lines.append(f"rTempSum := rTempSum + (A_mat[{i+1}, {j+1}] * mpc_X_step{k}[{j+1}]);")
            for m in range(4):
                lines.append(f"rTempSum := rTempSum + (B_mat[{i+1}, {m+1}] * mpc_U_step{k}[{m+1}]);")
            lines.append(f"mpc_X_step{next_k}[{i+1}] := rTempSum;")
        lines.append("")

    # Cost functional accumulation
    lines.append("(* --- Quadratic Cost Function Evaluation --- *)")
    lines.append("rMPC_TotalPredictedCost := 0.0;")
    for k in range(8):
        lines.append(f"(* Stage cost at horizon step k={k} *)")
        for i in range(8):
            lines.append(f"rTempDiff := mpc_X_step{k}[{i+1}] - x_target[{i+1}];")
            lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[{i+1}] * rTempDiff * rTempDiff);")
        for m in range(4):
            lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[{m+1}] * mpc_U_step{k}[{m+1}] * mpc_U_step{k}[{m+1}]);")
            if k > 0:
                lines.append(f"rTempDiff := mpc_U_step{k}[{m+1}] - mpc_U_step{k-1}[{m+1}];")
                lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[{m+1}] * rTempDiff * rTempDiff);")
        lines.append("")

    lines.append("(* Terminal state penalty at step k=8 *)")
    for i in range(8):
        lines.append(f"rTempDiff := mpc_X_step8[{i+1}] - x_target[{i+1}];")
        lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[{i+1}] * rTempDiff * rTempDiff);")
    lines.append("")

    # Backward adjoint costate propagation from step 8 down to 0
    lines.append("(* --- Unrolled Backward Adjoint Costate Propagation --- *)")
    lines.append("(* Terminal costate Lambda_8 = P * (X_8 - x_target) *)")
    for i in range(8):
        lines.append(f"mpc_Lambda_step8[{i+1}] := P_terminal[{i+1}] * (mpc_X_step8[{i+1}] - x_target[{i+1}]);")
    lines.append("")

    for k in range(7, -1, -1):
        next_k = k + 1
        lines.append(f"(* Costate at step k={k}: Lambda_{k} = Q * (X_{k} - x_target) + A^T * Lambda_{next_k} *)")
        for i in range(8):
            lines.append(f"rTempSum := Q_diag[{i+1}] * (mpc_X_step{k}[{i+1}] - x_target[{i+1}]);")
            for j in range(8):
                lines.append(f"rTempSum := rTempSum + (A_mat[{j+1}, {i+1}] * mpc_Lambda_step{next_k}[{j+1}]);")
            lines.append(f"mpc_Lambda_step{k}[{i+1}] := rTempSum;")
        lines.append("")

    # Gradient calculation and control update
    lines.append("(* --- Unrolled Control Gradient & PGD Box Constrained Update --- *)")
    for k in range(8):
        next_k = k + 1
        lines.append(f"(* Gradients at horizon step k={k}: Grad_U_{k} = B^T * Lambda_{next_k} + R * U_{k} + S * Delta_U *)")
        for m in range(4):
            lines.append(f"rTempSum := 0.0;")
            for i in range(8):
                lines.append(f"rTempSum := rTempSum + (B_mat[{i+1}, {m+1}] * mpc_Lambda_step{next_k}[{i+1}]);")
            lines.append(f"rTempSum := rTempSum + (R_diag[{m+1}] * mpc_U_step{k}[{m+1}]);")
            if k > 0:
                lines.append(f"rTempSum := rTempSum + (S_diag[{m+1}] * (mpc_U_step{k}[{m+1}] - mpc_U_step{k-1}[{m+1}]));")
            if k < 7:
                lines.append(f"rTempSum := rTempSum - (S_diag[{m+1}] * (mpc_U_step{k+1}[{m+1}] - mpc_U_step{k}[{m+1}]));")
            lines.append(f"mpc_GradU_step{k}[{m+1}] := rTempSum;")
            lines.append(f"(* Update control via gradient step *)")
            lines.append(f"mpc_U_step{k}[{m+1}] := mpc_U_step{k}[{m+1}] - (rMPC_StepSizeAlpha * mpc_GradU_step{k}[{m+1}]);")
        lines.append("")

        # Box constraints enforcement at step k
        lines.append(f"(* Enforce physical actuator limits at step k={k} *)")
        lines.append(f"(* Laser power u[1] limited to 0.0 to 8.0 kW *)")
        lines.append(f"IF mpc_U_step{k}[1] < 0.0 THEN")
        lines.append(f"    mpc_U_step{k}[1] := 0.0;")
        lines.append(f"ELSIF mpc_U_step{k}[1] > 8.0 THEN")
        lines.append(f"    mpc_U_step{k}[1] := 8.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)")
        lines.append(f"IF mpc_U_step{k}[2] < -2.50 THEN")
        lines.append(f"    mpc_U_step{k}[2] := -2.50;")
        lines.append(f"ELSIF mpc_U_step{k}[2] > 2.50 THEN")
        lines.append(f"    mpc_U_step{k}[2] := 2.50;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)")
        lines.append(f"IF mpc_U_step{k}[3] < -2.50 THEN")
        lines.append(f"    mpc_U_step{k}[3] := -2.50;")
        lines.append(f"ELSIF mpc_U_step{k}[3] > 2.50 THEN")
        lines.append(f"    mpc_U_step{k}[3] := 2.50;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)")
        lines.append(f"IF mpc_U_step{k}[4] < -500.0 THEN")
        lines.append(f"    mpc_U_step{k}[4] := -500.0;")
        lines.append(f"ELSIF mpc_U_step{k}[4] > 500.0 THEN")
        lines.append(f"    mpc_U_step{k}[4] := 500.0;")
        lines.append(f"END_IF;")
        lines.append("")

    # Receding Horizon: Extract step 0 control outputs to station actuators
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* Step 5: Receding Horizon Control Extraction & Slew Rate Filtering to Station Actuators *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* Dynamic laser power rate limiter *)")
    lines.append("rRampStep := rLaserPowerRampRate * dtScanPeriodSeconds; (* Maximum permissible power change per scan [kW] *)")
    lines.append("IF rRampStep < 0.05 THEN")
    lines.append("    rRampStep := 0.05; (* Minimum floor to ensure responsiveness *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rTempDiff := mpc_U_step0[1] - rMPC_LaserPowerOptimalKW;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_LaserPowerOptimalKW := rMPC_LaserPowerOptimalKW + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_LaserPowerOptimalKW := rMPC_LaserPowerOptimalKW - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_LaserPowerOptimalKW := mpc_U_step0[1];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Assign optimal galvo torque and focus velocity commands *)")
    lines.append("rMPC_GalvoTorqueOptimalX := mpc_U_step0[2];")
    lines.append("rMPC_GalvoTorqueOptimalY := mpc_U_step0[3];")
    lines.append("rGalvoZVelocityCommand := mpc_U_step0[4];")
    lines.append("rMPC_CostFunctionMinimum := rMPC_TotalPredictedCost;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p3 = generate_phase3_mpc()
    print(f"Phase 3 MPC generated: {len(p3):,} characters.")
