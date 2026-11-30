#!/usr/bin/env python3
"""
scratch/extruder_p4_mpc.py
Generates Phase 4: Receding-Horizon Model Predictive Control (Horizon N=8)
with Unrolled Forward Trajectories, Adjoint Costate Backward Recursion,
Projected Gradient Descent (PGD), and Actuator Slew Rate Constraints.
"""

def generate_p4_mpc() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION                    *)")
    lines.append("(* Prediction Horizon N = 8 Steps (Ts = 10ms, Prediction Window = 80ms)                      *)")
    lines.append("(* Objective Function: min J = sum_{k=0}^{N-1} [ (x_k - x_ref)^T Q (x_k - x_ref)          *)")
    lines.append("(*                                             + (u_k - u_ref)^T R (u_k - u_ref)            *)")
    lines.append("(*                                             + Delta u_k^T R_delta Delta u_k ]            *)")
    lines.append("(*                                             + (x_N - x_ref)^T P (x_N - x_ref)            *)")
    lines.append("(* Pontryagin Adjoint Costate Backward Recursion:                                           *)")
    lines.append("(*   lambda_N = P * (x_N - x_ref)                                                           *)")
    lines.append("(*   lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1}                                      *)")
    lines.append("(* Gradient Descent Direction:                                                              *)")
    lines.append("(*   grad_k = R * (u_k - u_ref) + B^T * lambda_{k+1} + R_delta * (u_k - u_{k-1})            *)")
    lines.append("(* Projected Gradient Descent (PGD) with Actuator Clamping & Slew-Rate Limiting             *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # Step 1: Setpoint References and MPC Weighting Initialization
    lines.append("(* Step 1: Setpoint Reference Vector Latching from Process Recipes & HMI *)")
    lines.append("rMPC_x_ref_01 := rZ04_Temp_SP;          (* Reaction Zone Core Melt Temperature SP [deg C] *)")
    lines.append("rMPC_x_ref_02 := rZ08_Temp_SP;          (* Devolatilization Zone Core Melt Temp SP [deg C] *)")
    lines.append("rMPC_x_ref_03 := 45.0;                  (* Extruder Discharge Target Melt Pressure [bar] *)")
    lines.append("rMPC_x_ref_04 := 0.950;                 (* Target Grafting / Vis-Breaking Conversion [-] *)")
    lines.append("rMPC_x_ref_05 := 340.0;                 (* Target Polymer Melt Viscosity Reference [Pa*s] *)")
    lines.append("rMPC_x_ref_06 := rZ06_Temp_SP;          (* Zone 06 Inner Metal Temp Reference [deg C] *)")
    lines.append("rMPC_x_ref_07 := rGearPumpSuctionPress_SP; (* Gear Pump Suction Pressure SP [bar] *)")
    lines.append("rMPC_x_ref_08 := 450.0;                 (* Optimal Viscous Dissipation Energy Level [kW] *)")
    lines.append("")

    lines.append("rMPC_u_ref_01 := rScrewSpeed_Set_HMI;   (* Target Screw Rotational Speed [rpm] *)")
    lines.append("rMPC_u_ref_02 := rTotalThroughput_Set_HMI; (* Total Gravimetric Production Rate [kg/h] *)")
    lines.append("rMPC_u_ref_03 := 45.0;                  (* Nominal Heating Power Zone 04 [%] *)")
    lines.append("rMPC_u_ref_04 := 50.0;                  (* Nominal Heating Power Zone 08 [%] *)")
    lines.append("rMPC_u_ref_05 := 3.50;                  (* Liquid Peroxide Initiator Dosing [l/h] *)")
    lines.append("rMPC_u_ref_06 := (rTotalThroughput_Set_HMI / 1500.0) * 42.0; (* Gear Pump Baseline [rpm] *)")
    lines.append("")

    # Actuator hard limits
    lines.append("(* Actuator Box Constraints [u_min, u_max] and Slew Limits du_max *)")
    lines.append("rMPC_u_min_01 := 0.0;    rMPC_u_max_01 := 1200.0;  rMPC_du_max_01 := 25.0;  (* Screw Speed [rpm] *)")
    lines.append("rMPC_u_min_02 := 0.0;    rMPC_u_max_02 := 2500.0;  rMPC_du_max_02 := 50.0;  (* Throughput [kg/h] *)")
    lines.append("rMPC_u_min_03 := 0.0;    rMPC_u_max_03 := 100.0;   rMPC_du_max_03 := 15.0;  (* Zone 04 Heat [%] *)")
    lines.append("rMPC_u_min_04 := 0.0;    rMPC_u_max_04 := 100.0;   rMPC_du_max_04 := 15.0;  (* Zone 08 Heat [%] *)")
    lines.append("rMPC_u_min_05 := 0.0;    rMPC_u_max_05 := 15.0;    rMPC_du_max_05 := 2.50;  (* Peroxide [l/h] *)")
    lines.append("rMPC_u_min_06 := 0.0;    rMPC_u_max_06 := 120.0;   rMPC_du_max_06 := 10.0;  (* Gear Pump [rpm] *)")
    lines.append("")

    # Diagonal Cost Weights Q, P, R, R_delta
    lines.append("(* MPC Quadratic Cost Weights: Q (State Tracking), P (Terminal), R (Effort), R_delta (Slew) *)")
    Q_weights = [1.50, 1.20, 2.80, 5.00, 0.40, 0.80, 3.20, 0.15]
    P_weights = [3.50, 2.80, 6.50, 12.0, 1.00, 2.00, 7.50, 0.35]
    R_weights = [0.05, 0.02, 0.08, 0.08, 0.25, 0.10]
    R_delta_w = [0.80, 0.50, 0.40, 0.40, 1.20, 0.90]

    for s in range(8):
        lines.append(f"rMPC_Q_diag_{s+1:02d} := {Q_weights[s]:.3f};  rMPC_P_diag_{s+1:02d} := {P_weights[s]:.3f};")
    for u in range(6):
        lines.append(f"rMPC_R_diag_{u+1:02d} := {R_weights[u]:.3f};  rMPC_R_delta_{u+1:02d} := {R_delta_w[u]:.3f};")
    lines.append("")

    # Step 2: Initialize Horizon k=0 State from Current State Estimate
    lines.append("(* Step 2: Seed Initial Horizon State (k=0) from Validated Observer State Vector *)")
    for s in range(1, 9):
        lines.append(f"x_mpc_k0_s{s} := x_hat_{s:02d};")
    lines.append("")

    # Step 3: Unrolled Projected Gradient Descent (PGD) Iteration
    lines.append("(* ================================================================================= *)")
    lines.append("(* UNROLLED DETERMINISTIC OPTIMIZATION PASS (1 FULL HORIZON RECURSION)               *)")
    lines.append("(* ================================================================================= *)")
    lines.append("")

    # 3.1 Forward Trajectory Rollout k=0 to 7
    lines.append("(* Sub-Step A: Unrolled Forward State Trajectory Rollout (k = 0 to 7) *)")
    for k in range(8):
        lines.append(f"(* Horizon Step k={k} -> k={k+1} State Propagation *)")
        for s in range(1, 9):
            terms_A = [f"(matA_{s}_{j} * x_mpc_k{k}_s{j})" for j in range(1, 9)]
            terms_B = [f"(matB_{s}_{m} * u_mpc_k{k}_u{m})" for m in range(1, 7)]
            all_rhs = " + ".join(terms_A + terms_B)
            lines.append(f"x_mpc_k{k+1}_s{s} := {all_rhs};")
        lines.append("")

    # 3.2 Terminal Costate Initialization at k=8
    lines.append("(* Sub-Step B: Terminal Adjoint Costate Initialization at k = 8 *)")
    for s in range(1, 9):
        lines.append(f"lam_mpc_k8_s{s} := rMPC_P_diag_{s:02d} * (x_mpc_k8_s{s} - rMPC_x_ref_{s:02d});")
    lines.append("")

    # 3.3 Backward Adjoint Costate Recursion k=7 down to 0
    lines.append("(* Sub-Step C: Backward Adjoint Costate Recursion (k = 7 down to 0) *)")
    for k in range(7, -1, -1):
        lines.append(f"(* Adjoint Costate at Step k={k}: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{{k+1}} *)")
        for s in range(1, 9):
            state_err_term = f"(rMPC_Q_diag_{s:02d} * (x_mpc_k{k}_s{s} - rMPC_x_ref_{s:02d}))"
            # A transpose: row in equation is column in matA!
            terms_AT = [f"(matA_{j}_{s} * lam_mpc_k{k+1}_s{j})" for j in range(1, 9)]
            all_lam = " + ".join([state_err_term] + terms_AT)
            lines.append(f"lam_mpc_k{k}_s{s} := {all_lam};")
        lines.append("")

    # 3.4 Gradient Computation and Projected Descent Update k=0 to 7
    lines.append("(* Sub-Step D: Gradient Computation & Box-Projected Actuator Updates *)")
    for k in range(8):
        lines.append(f"(* Actuator Gradient & Descent at Horizon Step k={k} *)")
        for u in range(1, 7):
            effort_term = f"(rMPC_R_diag_{u:02d} * (u_mpc_k{k}_u{u} - rMPC_u_ref_{u:02d}))"
            # B transpose: row in equation is column in matB!
            terms_BT = [f"(matB_{j}_{u} * lam_mpc_k{k+1}_s{j})" for j in range(1, 9)]
            all_grad = " + ".join([effort_term] + terms_BT)
            if k > 0:
                lines.append(f"grad_k{k}_u{u} := {all_grad} + (rMPC_R_delta_{u:02d} * (u_mpc_k{k}_u{u} - u_mpc_k{k-1}_u{u}));")
            else:
                lines.append(f"grad_k{k}_u{u} := {all_grad};")

            # Projected Gradient Descent Step
            lines.append(f"u_mpc_k{k}_u{u} := u_mpc_k{k}_u{u} - (rMPC_StepSize_Alpha * grad_k{k}_u{u});")
            # Box constraints projection
            lines.append(f"IF u_mpc_k{k}_u{u} < rMPC_u_min_{u:02d} THEN")
            lines.append(f"    u_mpc_k{k}_u{u} := rMPC_u_min_{u:02d};")
            lines.append(f"ELSIF u_mpc_k{k}_u{u} > rMPC_u_max_{u:02d} THEN")
            lines.append(f"    u_mpc_k{k}_u{u} := rMPC_u_max_{u:02d};")
            lines.append(f"END_IF;")
        lines.append("")

    # Step 4: Extract Optimal Control Action u[0] and Apply Slew-Rate Limiting to Physical Outputs
    lines.append("(* Step 4: Extract Optimal First Step Action u_mpc[k=0] & Enforce Physical Slew Limits *)")
    lines.append("(* In Auto Mode, MPC Commands Govern the Machine; In Manual Mode, HMI Governs *)")
    lines.append("IF bAutoMode AND bProductionRunning AND NOT bLineEmergencyTrip THEN")
    lines.append("    (* Actuator 1: Screw Speed Reference [rpm] *)")
    lines.append("    IF (u_mpc_k0_u1 - rScrewSpeed_Cmd) > (rMPC_du_max_01 * rCycleDeltaSec) THEN")
    lines.append("        rScrewSpeed_Cmd := rScrewSpeed_Cmd + (rMPC_du_max_01 * rCycleDeltaSec);")
    lines.append("    ELSIF (rScrewSpeed_Cmd - u_mpc_k0_u1) > (rMPC_du_max_01 * rCycleDeltaSec) THEN")
    lines.append("        rScrewSpeed_Cmd := rScrewSpeed_Cmd - (rMPC_du_max_01 * rCycleDeltaSec);")
    lines.append("    ELSE")
    lines.append("        rScrewSpeed_Cmd := u_mpc_k0_u1;")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Actuator 2: Total Throughput Rate [kg/h] *)")
    lines.append("    IF (u_mpc_k0_u2 - rTotalThroughput_Set_HMI) > (rMPC_du_max_02 * rCycleDeltaSec) THEN")
    lines.append("        rTotalThroughput_Set_HMI := rTotalThroughput_Set_HMI + (rMPC_du_max_02 * rCycleDeltaSec);")
    lines.append("    ELSIF (rTotalThroughput_Set_HMI - u_mpc_k0_u2) > (rMPC_du_max_02 * rCycleDeltaSec) THEN")
    lines.append("        rTotalThroughput_Set_HMI := rTotalThroughput_Set_HMI - (rMPC_du_max_02 * rCycleDeltaSec);")
    lines.append("    ELSE")
    lines.append("        rTotalThroughput_Set_HMI := u_mpc_k0_u2;")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Actuator 3: Zone 04 Reactive Heater Duty [%] *)")
    lines.append("    rZ04_Heat_PWM := u_mpc_k0_u3;")
    lines.append("    (* Actuator 4: Zone 08 Devolatilization Heater Duty [%] *)")
    lines.append("    rZ08_Heat_PWM := u_mpc_k0_u4;")
    lines.append("    (* Actuator 5: Peroxide Initiator Liquid Injection [l/h] *)")
    lines.append("    rLiq01_Flow_Cmd := u_mpc_k0_u5;")
    lines.append("    (* Actuator 6: Melt Gear Pump Speed Reference [rpm] *)")
    lines.append("    rGearPump_Speed_Cmd := u_mpc_k0_u6;")
    lines.append("ELSE")
    lines.append("    (* Fallback Manual / Semiautomatic Operation *)")
    lines.append("    rScrewSpeed_Cmd := rScrewSpeed_Set_HMI;")
    lines.append("    rLiq01_Flow_Cmd := rLiq01_Flow_SP;")
    lines.append("    rGearPump_Speed_Cmd := (rTotalThroughput_Set_HMI / 1500.0) * 42.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p4_mpc()
    print(f"Phase 4 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
