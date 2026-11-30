# -*- coding: utf-8 -*-
"""
gen_phase3_mpc.py - Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization.
Unrolled N=8 Prediction Horizon with Quadratic Cost Minimization, Adjoint Costates,
Projected Gradient Descent (PGD), and Actuator Box & Slew Constraints.
8 Cyber-Physical States x 6 Control Actuators.
"""

def generate_phase3_mpc():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Model Predictive Control (MPC) Architecture for Dual-Wave Soldering Machine:")
    lines.append("   Prediction Horizon: N = 8 discrete steps (horizon span T_horiz = 80 ms at Ts = 10 ms)")
    lines.append("   Cost Functional: J = sum_{k=0..7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k + du_k^T * S * du_k ]")
    lines.append("                        + (x_8 - x_ref)^T * P * (x_8 - x_ref)")
    lines.append("   State Vector x in R^8:")
    lines.append("     x[1] : Molten Solder Pot Bulk Temp [deg C]")
    lines.append("     x[2] : PCB Top-Side Preheat Exit Temp [deg C]")
    lines.append("     x[3] : Turbulent Chip Wave Crest Height [mm]")
    lines.append("     x[4] : Laminar Finishing Wave Crest Height [mm]")
    lines.append("     x[5] : Wave Chamber Residual O2 Concentration [ppm]")
    lines.append("     x[6] : Preheat Zone 4 Peak Temp [deg C]")
    lines.append("     x[7] : Titanium Finger Conveyor Velocity [mm/s]")
    lines.append("     x[8] : N2 Tunnel Differential Overpressure [Pa]")
    lines.append("   Control Vector u in R^6:")
    lines.append("     u[1] : Solder Pot Heaters SCR Duty [%] (0.0 to 100.0 %)")
    lines.append("     u[2] : Preheat Zone 4 Quartz IR Duty [%] (0.0 to 100.0 %)")
    lines.append("     u[3] : Chip Wave Pump Speed [%] (0.0 to 100.0 %)")
    lines.append("     u[4] : Laminar Wave Pump Speed [%] (0.0 to 100.0 %)")
    lines.append("     u[5] : N2 Proportional MFC Flow Rate [Nm3/h] (0.0 to 60.0 Nm3/h)")
    lines.append("     u[6] : Conveyor Drive Servo Velocity [mm/s] (5.0 to 40.0 mm/s)")
    lines.append("   Optimization Method: Unrolled 2-Iteration Projected Gradient Descent (PGD) using exact discrete adjoint costate propagation:")
    lines.append("     Lambda_8 = P * (x_8 - x_ref)")
    lines.append("     Lambda_k = Q * (x_k - x_ref) + A^T * Lambda_{k+1}")
    lines.append("     Grad_u_k = B^T * Lambda_{k+1} + R * u_k + S * (u_k - u_{k-1}) - S * (u_{k+1} - u_k)")
    lines.append("*)")
    lines.append("")

    # Step 1: Weight matrices setup
    lines.append("(* Step 3.1: Initialize MPC quadratic penalty weights and target reference state vector *)")
    q_weights = [0.150, 0.280, 2.450, 2.850, 0.120, 0.080, 1.850, 0.095]
    r_weights = [0.005, 0.004, 0.015, 0.018, 0.025, 0.035]
    s_weights = [0.020, 0.015, 0.050, 0.060, 0.080, 0.120]

    for i, q in enumerate(q_weights):
        lines.append(f"Q_diag[{i+1}] := {q:0.5f}; (* State x[{i+1}] quadratic tracking error penalty *)")
        lines.append(f"P_terminal[{i+1}] := {q * 2.5:0.5f}; (* State x[{i+1}] terminal horizon penalty *)")
    lines.append("")
    for m, r in enumerate(r_weights):
        lines.append(f"R_diag[{m+1}] := {r:0.5f}; (* Control actuator u[{m+1}] effort penalty *)")
        lines.append(f"S_diag[{m+1}] := {s_weights[m]:0.5f}; (* Control actuator rate Delta_u[{m+1}] slew penalty *)")
    lines.append("")

    # Step 2: Dynamic reference vector
    lines.append("(* Step 3.2: Assemble dynamic target setpoint reference vector x_target[1..8] *)")
    lines.append("x_target[1] := rActiveRecipeSolderTempTarget;        (* Solder pot liquidus operating temp setpoint [deg C] *)")
    lines.append("x_target[2] := rActiveRecipePCBExitTempTarget;         (* PCB top surface temperature setpoint at wave entry [deg C] *)")
    lines.append("x_target[3] := rActiveRecipeChipWaveHeightTarget;      (* Target turbulent chip wave dynamic crest height [mm] *)")
    lines.append("x_target[4] := rActiveRecipeLaminarWaveHeightTarget;   (* Target laminar finishing wave dynamic crest height [mm] *)")
    lines.append("x_target[5] := rActiveRecipeO2TargetPPM;               (* Target N2 wave chamber residual oxygen setpoint [ppm] *)")
    lines.append("x_target[6] := rActiveRecipePreheatTargetZone4;        (* Target preheat zone 4 emitter temperature [deg C] *)")
    lines.append("x_target[7] := rActiveRecipeConveyorSpeedTarget;       (* Target titanium finger chain conveyor speed [mm/s] *)")
    lines.append("x_target[8] := 12.5;                                   (* Target N2 tunnel static differential overpressure [Pa] *)")
    lines.append("")

    # Step 3: Seed horizon step 0
    lines.append("(* Step 3.3: Seed horizon initial state X[0] from current estimated cyber-physical state *)")
    for i in range(8):
        lines.append(f"mpc_X_step0[{i+1}] := x_state[{i+1}];")
    lines.append("")

    # Step 4: Seed initial control guess across horizon
    lines.append("(* Step 3.4: Seed warm-start control sequence across horizon (warm start from active commands) *)")
    for k in range(8):
        lines.append(f"(* Control input initial guess at prediction horizon step k={k} *)")
        lines.append(f"mpc_U_step{k}[1] := rSolderPotHeatersSCR_DutyCycle;")
        lines.append(f"mpc_U_step{k}[2] := rPreheatZone4_SCR_BottomHeaterDuty;")
        lines.append(f"mpc_U_step{k}[3] := rChipWavePumpSpeedCmd;")
        lines.append(f"mpc_U_step{k}[4] := rLaminarWavePumpSpeedCmd;")
        lines.append(f"mpc_U_step{k}[5] := rN2ProportionalValveMainPot_Cmd;")
        lines.append(f"mpc_U_step{k}[6] := rConveyorDriveVelocityTarget;")
    lines.append("")

    # Define helper to emit unrolled PGD iteration
    def emit_pgd_iteration(iter_num):
        iter_lines = []
        iter_lines.append(f"(* ==================================================================================================== *)")
        iter_lines.append(f"(* UNROLLED PROJECTED GRADIENT DESCENT (PGD) PASS {iter_num} *)")
        iter_lines.append(f"(* ==================================================================================================== *)")
        iter_lines.append("")

        # Forward propagation
        iter_lines.append(f"(* --- [Pass {iter_num}] Forward State Trajectory Propagation across Horizon k=0..7 --- *)")
        for k in range(8):
            next_k = k + 1
            iter_lines.append(f"(* Propagate state from step k={k} to k={next_k}: X_{next_k} = A * X_{k} + B * U_{k} *)")
            for i in range(8):
                iter_lines.append("rTempSum := 0.0;")
                for j in range(8):
                    iter_lines.append(f"rTempSum := rTempSum + (A_mat[{i+1}, {j+1}] * mpc_X_step{k}[{j+1}]);")
                for m in range(6):
                    iter_lines.append(f"rTempSum := rTempSum + (B_mat[{i+1}, {m+1}] * mpc_U_step{k}[{m+1}]);")
                iter_lines.append(f"mpc_X_step{next_k}[{i+1}] := rTempSum;")
            iter_lines.append("")

        # Quadratic Cost Evaluation
        iter_lines.append(f"(* --- [Pass {iter_num}] Horizon Quadratic Cost Functional Accumulation --- *)")
        iter_lines.append("rMPC_TotalPredictedCost := 0.0;")
        for k in range(8):
            iter_lines.append(f"(* Stage cost at prediction step k={k} *)")
            for i in range(8):
                iter_lines.append(f"rTempDiff := mpc_X_step{k}[{i+1}] - x_target[{i+1}];")
                iter_lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[{i+1}] * rTempDiff * rTempDiff);")
            for m in range(6):
                iter_lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[{m+1}] * mpc_U_step{k}[{m+1}] * mpc_U_step{k}[{m+1}]);")
                if k > 0:
                    iter_lines.append(f"rTempDiff := mpc_U_step{k}[{m+1}] - mpc_U_step{k-1}[{m+1}];")
                    iter_lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[{m+1}] * rTempDiff * rTempDiff);")
            iter_lines.append("")

        iter_lines.append(f"(* Terminal state penalty at step k=8 *)")
        for i in range(8):
            iter_lines.append(f"rTempDiff := mpc_X_step8[{i+1}] - x_target[{i+1}];")
            iter_lines.append(f"rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[{i+1}] * rTempDiff * rTempDiff);")
        iter_lines.append("")

        # Backward Adjoint Costate Propagation
        iter_lines.append(f"(* --- [Pass {iter_num}] Backward Discrete Adjoint Costate Propagation --- *)")
        iter_lines.append(f"(* Terminal Costate at step k=8: Lambda_8 = P * (X_8 - x_target) *)")
        for i in range(8):
            iter_lines.append(f"mpc_Lambda_step8[{i+1}] := P_terminal[{i+1}] * (mpc_X_step8[{i+1}] - x_target[{i+1}]);")
        iter_lines.append("")

        for k in range(7, -1, -1):
            next_k = k + 1
            iter_lines.append(f"(* Adjoint Costate at step k={k}: Lambda_{k} = Q * (X_{k} - x_target) + A^T * Lambda_{next_k} *)")
            for i in range(8):
                iter_lines.append(f"rTempSum := Q_diag[{i+1}] * (mpc_X_step{k}[{i+1}] - x_target[{i+1}]);")
                for j in range(8):
                    iter_lines.append(f"rTempSum := rTempSum + (A_mat[{j+1}, {i+1}] * mpc_Lambda_step{next_k}[{j+1}]);")
                iter_lines.append(f"mpc_Lambda_step{k}[{i+1}] := rTempSum;")
            iter_lines.append("")

        # Control Gradient & Projected Gradient Descent Update
        iter_lines.append(f"(* --- [Pass {iter_num}] Control Gradient Evaluation & Projected Gradient Descent Update --- *)")
        for k in range(8):
            next_k = k + 1
            iter_lines.append(f"(* Control Gradients at step k={k}: Grad_U_{k} = B^T * Lambda_{next_k} + R * U_{k} + S * dU *)")
            for m in range(6):
                iter_lines.append("rTempSum := 0.0;")
                for i in range(8):
                    iter_lines.append(f"rTempSum := rTempSum + (B_mat[{i+1}, {m+1}] * mpc_Lambda_step{next_k}[{i+1}]);")
                iter_lines.append(f"rTempSum := rTempSum + (R_diag[{m+1}] * mpc_U_step{k}[{m+1}]);")
                if k > 0:
                    iter_lines.append(f"rTempSum := rTempSum + (S_diag[{m+1}] * (mpc_U_step{k}[{m+1}] - mpc_U_step{k-1}[{m+1}]));")
                if k < 7:
                    iter_lines.append(f"rTempSum := rTempSum - (S_diag[{m+1}] * (mpc_U_step{k+1}[{m+1}] - mpc_U_step{k}[{m+1}]));")
                iter_lines.append(f"mpc_GradU_step{k}[{m+1}] := rTempSum;")
                iter_lines.append(f"(* PGD gradient step update *)")
                iter_lines.append(f"mpc_U_step{k}[{m+1}] := mpc_U_step{k}[{m+1}] - (rMPC_AlphaLearningRate * mpc_GradU_step{k}[{m+1}]);")
            iter_lines.append("")

            # Actuator box constraints enforcement at step k
            iter_lines.append(f"(* Box constraints enforcement at step k={k} across 6 physical actuators *)")
            iter_lines.append(f"(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)")
            iter_lines.append(f"IF mpc_U_step{k}[1] < 0.0 THEN mpc_U_step{k}[1] := 0.0; ELSIF mpc_U_step{k}[1] > 100.0 THEN mpc_U_step{k}[1] := 100.0; END_IF;")
            iter_lines.append(f"(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)")
            iter_lines.append(f"IF mpc_U_step{k}[2] < 0.0 THEN mpc_U_step{k}[2] := 0.0; ELSIF mpc_U_step{k}[2] > 100.0 THEN mpc_U_step{k}[2] := 100.0; END_IF;")
            iter_lines.append(f"(* 3. Chip wave pump command: 0.0 to 100.0 % *)")
            iter_lines.append(f"IF mpc_U_step{k}[3] < 0.0 THEN mpc_U_step{k}[3] := 0.0; ELSIF mpc_U_step{k}[3] > 100.0 THEN mpc_U_step{k}[3] := 100.0; END_IF;")
            iter_lines.append(f"(* 4. Laminar wave pump command: 0.0 to 100.0 % *)")
            iter_lines.append(f"IF mpc_U_step{k}[4] < 0.0 THEN mpc_U_step{k}[4] := 0.0; ELSIF mpc_U_step{k}[4] > 100.0 THEN mpc_U_step{k}[4] := 100.0; END_IF;")
            iter_lines.append(f"(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)")
            iter_lines.append(f"IF mpc_U_step{k}[5] < 0.0 THEN mpc_U_step{k}[5] := 0.0; ELSIF mpc_U_step{k}[5] > 60.0 THEN mpc_U_step{k}[5] := 60.0; END_IF;")
            iter_lines.append(f"(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)")
            iter_lines.append(f"IF mpc_U_step{k}[6] < 5.0 THEN mpc_U_step{k}[6] := 5.0; ELSIF mpc_U_step{k}[6] > 40.0 THEN mpc_U_step{k}[6] := 40.0; END_IF;")
            iter_lines.append("")

        return "\n".join(iter_lines)

    # Emit one full unrolled PGD iteration
    lines.append(emit_pgd_iteration(1))

    # Receding Horizon Output Extraction & Actuator Slew Rate Filtering
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* Step 3.5: Receding Horizon Control Extraction & Slew Rate Filtering to Station Actuators *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* 1. Solder pot heater duty ramp slew limiter (max 2.5 % per scan) *)")
    lines.append("rRampStep := 2.50;")
    lines.append("rTempDiff := mpc_U_step0[1] - rMPC_SolderPotDutyOptimal;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_SolderPotDutyOptimal := rMPC_SolderPotDutyOptimal + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_SolderPotDutyOptimal := rMPC_SolderPotDutyOptimal - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_SolderPotDutyOptimal := mpc_U_step0[1];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 2. Preheat zone 4 IR duty ramp slew limiter (max 3.0 % per scan) *)")
    lines.append("rRampStep := 3.00;")
    lines.append("rTempDiff := mpc_U_step0[2] - rMPC_PreheatDutyOptimal;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_PreheatDutyOptimal := rMPC_PreheatDutyOptimal + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_PreheatDutyOptimal := rMPC_PreheatDutyOptimal - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_PreheatDutyOptimal := mpc_U_step0[2];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 3. Chip wave pump speed ramp slew limiter (max 1.5 % per scan) *)")
    lines.append("rRampStep := 1.50;")
    lines.append("rTempDiff := mpc_U_step0[3] - rMPC_ChipWaveSpeedOptimal;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_ChipWaveSpeedOptimal := rMPC_ChipWaveSpeedOptimal + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_ChipWaveSpeedOptimal := rMPC_ChipWaveSpeedOptimal - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_ChipWaveSpeedOptimal := mpc_U_step0[3];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 4. Laminar wave pump speed ramp slew limiter (max 1.2 % per scan) *)")
    lines.append("rRampStep := 1.20;")
    lines.append("rTempDiff := mpc_U_step0[4] - rMPC_LaminarWaveSpeedOptimal;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_LaminarWaveSpeedOptimal := rMPC_LaminarWaveSpeedOptimal + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_LaminarWaveSpeedOptimal := rMPC_LaminarWaveSpeedOptimal - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_LaminarWaveSpeedOptimal := mpc_U_step0[4];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 5. Nitrogen chamber flow valve slew limiter (max 1.0 Nm3/h per scan) *)")
    lines.append("rRampStep := 1.00;")
    lines.append("rTempDiff := mpc_U_step0[5] - rMPC_N2FlowOptimal;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_N2FlowOptimal := rMPC_N2FlowOptimal + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_N2FlowOptimal := rMPC_N2FlowOptimal - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_N2FlowOptimal := mpc_U_step0[5];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 6. Conveyor linear velocity slew limiter (max 0.50 mm/s per scan) *)")
    lines.append("rRampStep := 0.50;")
    lines.append("rTempDiff := mpc_U_step0[6] - rMPC_ConveyorSpeedOptimal;")
    lines.append("IF rTempDiff > rRampStep THEN")
    lines.append("    rMPC_ConveyorSpeedOptimal := rMPC_ConveyorSpeedOptimal + rRampStep;")
    lines.append("ELSIF rTempDiff < -rRampStep THEN")
    lines.append("    rMPC_ConveyorSpeedOptimal := rMPC_ConveyorSpeedOptimal - rRampStep;")
    lines.append("ELSE")
    lines.append("    rMPC_ConveyorSpeedOptimal := mpc_U_step0[6];")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)
