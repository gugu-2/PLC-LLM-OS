# -*- coding: utf-8 -*-
"""
gen_phase3_mpc.py - Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization.
Unrolled N=8 Prediction Horizon with Quadratic Cost Minimization, Adjoint Costates,
Projected Gradient Descent (PGD), and Actuator Box & Slew Constraints
for FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard.
"""

def generate_phase3_mpc():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Model Predictive Control (MPC) Architecture for 300mm Precision Wafer Prober:")
    lines.append("   Prediction Horizon: N = 8 discrete steps (horizon span T_horiz = 8.0 ms)")
    lines.append("   Cost Functional: J = sum_{k=0..7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k + Delta_u_k^T * S * Delta_u_k ]")
    lines.append("                        + (x_8 - x_ref)^T * P * (x_8 - x_ref)")
    lines.append("   Optimization Method: Exact Unrolled Projected Gradient Descent (PGD) with Adjoint Costates:")
    lines.append("     Lambda_8 = P * (x_8 - x_ref)")
    lines.append("     Lambda_k = Q * (x_k - x_ref) + A^T * Lambda_{k+1}")
    lines.append("     Grad_u_k = B^T * Lambda_{k+1} + R * u_k + S * (u_k - u_{k-1}) - S * (u_{k+1} - u_k)")
    lines.append("   Actuator Physical Box Constraints:")
    lines.append("     -2500.0 <= u[1] (Multi-Zone Peltier Power) <= +2500.0 W")
    lines.append("       0.0   <= u[2] (Chilled Dielectric Valve) <= 100.0 %")
    lines.append("       0.0   <= u[3] (Fine Piezo Z Voltage)     <= 150.0 V")
    lines.append("     -50.0   <= u[4] (Piezo Planarization Tilt) <= +50.0 V")
    lines.append("*)")
    lines.append("")

    # Step 1: Weights & References
    lines.append("(* Step 3.1: Initialize MPC quadratic penalty weights and target reference state vector *)")
    q_weights = [1.250, 4.500, 2.800, 0.450, 0.850, 0.035, 8.500, 8.500]
    r_weights = [0.00045, 0.0025, 0.0012, 0.0035]
    s_weights = [0.00150, 0.0085, 0.0045, 0.0120]

    for i, q in enumerate(q_weights):
        lines.append(f"Q_diag[{i+1}] := {q:0.5f}; (* State x[{i+1}] error penalty *)")
        lines.append(f"P_terminal[{i+1}] := {q * 3.2:0.5f}; (* State x[{i+1}] terminal penalty *)")
    lines.append("")
    for i, r in enumerate(r_weights):
        lines.append(f"R_diag[{i+1}] := {r:0.5f}; (* Actuator u[{i+1}] effort penalty *)")
        lines.append(f"S_diag[{i+1}] := {s_weights[i]:0.5f}; (* Actuator slew Delta_u[{i+1}] penalty *)")
    lines.append("")

    lines.append("(* Step 3.2: Assemble dynamic target setpoint reference vector x_target[1..8] *)")
    lines.append("x_target[1] := rChuckTempSetpointDegC;  (* Target thermal chuck temperature [-40.0 .. +175.0 deg C] *)")
    lines.append("x_target[2] := 0.0;                     (* Target zero radial temperature gradient [deg C] *)")
    lines.append("x_target[3] := rTargetOverdriveDepthUM; (* Target fine piezo Z overdrive displacement [um] *)")
    lines.append("x_target[4] := rTargetOverdriveForceN;  (* Target probe card contact overdrive force [N] *)")
    lines.append("x_target[5] := 18.50;                   (* Target probe needle scrub mark length [um] *)")
    lines.append("x_target[6] := 120.0;                   (* Target Kelvin electrical contact resistance [mOhm] *)")
    lines.append("x_target[7] := 0.0;                     (* Target chuck pitch tilt Theta_X = 0 [urad] *)")
    lines.append("x_target[8] := 0.0;                     (* Target chuck roll tilt Theta_Y = 0 [urad] *)")
    lines.append("")

    lines.append("(* Step 3.3: Seed horizon initial state X[0] from current estimated cyber-physical state *)")
    for i in range(8):
        lines.append(f"mpc_X_step0[{i+1}] := x_state[{i+1}];")
    lines.append("")

    lines.append("(* Step 3.4: Seed initial control guess across horizon (warm start from active commands) *)")
    for step in range(8):
        lines.append(f"(* Control input initial guess at prediction step {step} *)")
        lines.append(f"mpc_U_step{step}[1] := rMPC_PeltierPowerOptimalZone1;")
        lines.append(f"mpc_U_step{step}[2] := rMPC_ChilledValveOptimalPct;")
        lines.append(f"mpc_U_step{step}[3] := rMPC_PiezoZVoltageOptimalV;")
        lines.append(f"mpc_U_step{step}[4] := rMPC_PiezoTiltVoltageOptimalV;")
    lines.append("")

    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* UNROLLED PGD OPTIMIZATION PASS *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Forward propagation
    lines.append("(* Unrolled Forward State Propagation across Horizon k=0..7 *)")
    for k in range(8):
        next_k = k + 1
        lines.append(f"(* Forward step k={k} -> k={next_k}: X_{next_k} = A * X_{k} + B * U_{k} *)")
        for i in range(8):
            lines.append(f"rTempSum := 0.0;")
            for j in range(8):
                lines.append(f"rTempSum := rTempSum + (A_mat[{i+1}, {j+1}] * mpc_X_step{k}[{j+1}]);")
            for m in range(4):
                lines.append(f"rTempSum := rTempSum + (B_mat[{i+1}, {m+1}] * mpc_U_step{k}[{m+1}]);")
            lines.append(f"mpc_X_step{next_k}[{i+1}] := rTempSum;")
        lines.append("")

    # Cost evaluation
    lines.append("(* Quadratic Cost Functional Evaluation *)")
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

    lines.append("(* Terminal State Cost Penalty at step k=8 *)")
    for i in range(8):
        lines.append(f"rTempDiff := mpc_X_step8[{i+1}] - x_target[{i+1}];")
        lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[{i+1}] * rTempDiff * rTempDiff);")
    lines.append("")

    # Backward Adjoint Costates
    lines.append("(* Unrolled Backward Adjoint Costate Propagation *)")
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

    # Gradients & PGD Update with Box Constraints
    lines.append("(* Control Gradient Evaluation & Projected Gradient Descent Update *)")
    for k in range(8):
        next_k = k + 1
        lines.append(f"(* Gradients at prediction step k={k} *)")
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
            lines.append(f"mpc_U_step{k}[{m+1}] := mpc_U_step{k}[{m+1}] - (rMPC_StepSizeAlpha * mpc_GradU_step{k}[{m+1}]);")
        lines.append("")

        # Box constraints enforcement at step k
        lines.append(f"(* Actuator physical box constraints at step k={k} *)")
        lines.append(f"(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)")
        lines.append(f"IF mpc_U_step{k}[1] < -2500.0 THEN")
        lines.append(f"    mpc_U_step{k}[1] := -2500.0;")
        lines.append(f"ELSIF mpc_U_step{k}[1] > 2500.0 THEN")
        lines.append(f"    mpc_U_step{k}[1] := 2500.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)")
        lines.append(f"IF mpc_U_step{k}[2] < 0.0 THEN")
        lines.append(f"    mpc_U_step{k}[2] := 0.0;")
        lines.append(f"ELSIF mpc_U_step{k}[2] > 100.0 THEN")
        lines.append(f"    mpc_U_step{k}[2] := 100.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)")
        lines.append(f"IF mpc_U_step{k}[3] < 0.0 THEN")
        lines.append(f"    mpc_U_step{k}[3] := 0.0;")
        lines.append(f"ELSIF mpc_U_step{k}[3] > 150.0 THEN")
        lines.append(f"    mpc_U_step{k}[3] := 150.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)")
        lines.append(f"IF mpc_U_step{k}[4] < -50.0 THEN")
        lines.append(f"    mpc_U_step{k}[4] := -50.0;")
        lines.append(f"ELSIF mpc_U_step{k}[4] > 50.0 THEN")
        lines.append(f"    mpc_U_step{k}[4] := 50.0;")
        lines.append(f"END_IF;")
        lines.append("")

    # Step 5: Receding Horizon Control Extraction & Slew Rate Filtering
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* Step 3.5: Receding Horizon Control Extraction & Actuator Command Distribution *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* Peltier power dynamic rate limiter: max 250.0 W/s *)")
    lines.append("rRampStep := 250.0 * dtScanPeriodSeconds;")
    lines.append("IF rRampStep < 0.25 THEN")
    lines.append("    rRampStep := 0.25;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rTempDiff := mpc_U_step0[1] - rMPC_PeltierPowerOptimalZone1;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_PeltierPowerOptimalZone1 := rMPC_PeltierPowerOptimalZone1 + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_PeltierPowerOptimalZone1 := rMPC_PeltierPowerOptimalZone1 - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_PeltierPowerOptimalZone1 := mpc_U_step0[1];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Multi-Zone Peltier Power Balancing: Zone 2 and Zone 3 edge compensation *)")
    lines.append("rMPC_PeltierPowerOptimalZone2 := rMPC_PeltierPowerOptimalZone1 * 0.94; (* Middle zone trimmed for boundary *)")
    lines.append("rMPC_PeltierPowerOptimalZone3 := rMPC_PeltierPowerOptimalZone1 * 1.12; (* Outer perimeter extra convective power *)")
    lines.append("")
    lines.append("(* Chilled fluid valve rate limiter: max 35.0 %/s *)")
    lines.append("rRampStep := 35.0 * dtScanPeriodSeconds;")
    lines.append("IF rRampStep < 0.05 THEN")
    lines.append("    rRampStep := 0.05;")
    lines.append("END_IF;")
    lines.append("rTempDiff := mpc_U_step0[2] - rMPC_ChilledValveOptimalPct;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_ChilledValveOptimalPct := rMPC_ChilledValveOptimalPct + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_ChilledValveOptimalPct := rMPC_ChilledValveOptimalPct - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_ChilledValveOptimalPct := mpc_U_step0[2];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Piezo Z voltage command *)")
    lines.append("rMPC_PiezoZVoltageOptimalV := mpc_U_step0[3];")
    lines.append("rMPC_PiezoTiltVoltageOptimalV := mpc_U_step0[4];")
    lines.append("rMPC_CostFunctionMinimum := rMPC_TotalPredictedCost;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p3 = generate_phase3_mpc()
    print(f"Phase 3 MPC generated: {len(p3):,} characters, {len(p3.splitlines()):,} lines.")
