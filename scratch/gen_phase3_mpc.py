#!/usr/bin/env python3
"""
scratch/gen_phase3_mpc.py
Phase 3: Receding-Horizon Model Predictive Control (MPC) with Projected Gradient Descent (PGD)
Horizon N = 8 unrolled forward state trajectories, backward adjoint costate recursions,
and projected gradient descent iterations with physical clamping and actuator slew rate limits.
"""

def generate_phase3_mpc(num_iterations=2):
    lines = []
    def add(t=""): lines.append(t)

    add("(* ==================================================================================================================== *)")
    add("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)")
    add("(* PREDICTION HORIZON N = 8 STEPS, QUADRATIC COSTS (Q, R, P), BACKWARD ADJOINT RECURSION & PROJECTED GRADIENT DESCENT   *)")
    add("(* ==================================================================================================================== *)")
    add("")

    add("(* Reference Target State Trajectory Assignment *)")
    add("rState_x_ref[0] := rEBeam_HV_Set_kV;           (* x_ref[0]: Target eBeam Anode Potential [kV] (110.0) *)")
    add("rState_x_ref[1] := rEBeam_Current_Set_mA;       (* x_ref[1]: Target Emission Beam Current [mA] (18.0) *)")
    add("rState_x_ref[2] := rEBeam_TargetAbsorbedDose_kGy; (* x_ref[2]: Target Absorbed Surface Dose [kGy] (28.5) *)")
    add("rState_x_ref[3] := rIsolatorOverpressureSet_Pa;  (* x_ref[3]: Target Sterile Chamber Overpressure [Pa] (+50.0) *)")
    add("rState_x_ref[4] := 0.450000;                     (* x_ref[4]: Target HEPA Downflow Velocity [m/s] *)")
    add("rState_x_ref[5] := rProductSupplyPressureSet_bar;(* x_ref[5]: Target Product Surge Tank Pressure [bar] (3.00) *)")
    add("rState_x_ref[6] := 250.0000;                     (* x_ref[6]: Target Coriolis Dosing Mass Flow Rate [g/s] *)")
    add("rState_x_ref[7] := 15.00000;                     (* x_ref[7]: Target Ultrasonic Sealing Flange Strain [um] *)")
    add("")

    add("(* Warm-start Initial Trajectory Initialization: Seed step k=0 from estimated cyber-physical states *)")
    for i in range(8):
        add(f"rMPC_x_Traj[0,{i}] := rState_x_est[{i}];")
    add("")

    # If warm-start control trajectory not initialized, seed from previous control input
    add("(* Initialize Planned Control Trajectory from previous actuators if starting *)")
    for k in range(8):
        for m in range(6):
            add(f"rMPC_u_Traj[{k},{m}] := rControl_u_act[{m}];")
    add("")

    for iter_idx in range(1, num_iterations + 1):
        add("(* -------------------------------------------------------------------------------------------------------------------- *)")
        add(f"(* PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION ITERATION {iter_idx} OF {num_iterations} (UNROLLED TRAJECTORY)                    *)")
        add("(* -------------------------------------------------------------------------------------------------------------------- *)")
        add("")
        add(f"(* Iteration {iter_idx}: Sub-step A - Forward State Trajectory Propagation across Horizon N = 8 *)")
        add("rTempCost := 0.000000;")
        add("")

        for k in range(8):
            add(f"(* --- Horizon Step k = {k} -> {k+1} --- *)")
            for i in range(8):
                a_terms = " + ".join([f"(rA_Matrix[{i},{j}] * rMPC_x_Traj[{k},{j}])" for j in range(8)])
                b_terms = " + ".join([f"(rB_Matrix[{i},{m}] * rMPC_u_Traj[{k},{m}])" for m in range(6)])
                add(f"rMPC_x_Traj[{k+1},{i}] := {a_terms} + {b_terms};")

            add(f"(* Step {k} Tracking Errors & Stage Cost Evaluation *)")
            cost_terms = []
            for i in range(8):
                cost_terms.append(f"(0.500000 * rMPC_Q_Weights[{i}] * (rMPC_x_Traj[{k},{i}] - rState_x_ref[{i}]) * (rMPC_x_Traj[{k},{i}] - rState_x_ref[{i}]))")
            for m in range(6):
                cost_terms.append(f"(0.500000 * rMPC_R_Weights[{m}] * rMPC_u_Traj[{k},{m}] * rMPC_u_Traj[{k},{m}])")

            cost_str = " + \n                 ".join(cost_terms)
            add(f"rTempCost := rTempCost + \n                 {cost_str};")
            add("")

        # Terminal cost at k = 8
        add("(* Terminal State Cost Evaluation at Horizon Step N = 8 *)")
        term_cost_terms = []
        for i in range(8):
            term_cost_terms.append(f"(0.500000 * rMPC_P_Weights[{i}] * (rMPC_x_Traj[8,{i}] - rState_x_ref[{i}]) * (rMPC_x_Traj[8,{i}] - rState_x_ref[{i}]))")
        term_cost_str = " + \n                 ".join(term_cost_terms)
        add(f"rTempCost := rTempCost + \n                 {term_cost_str};")
        add(f"rMPC_Cost_History[{iter_idx-1}] := rTempCost;")
        add("")

        # Backward Adjoint Costate Recursion
        add(f"(* Iteration {iter_idx}: Sub-step B - Backward Adjoint Costate Recursion (lambda_k = Q*e_k + A^T*lambda_{{k+1}}) *)")
        add("(* Terminal Adjoint Condition at Step N = 8: lambda_8[i] = P[i] * (x_8[i] - x_ref[i]) *)")
        for i in range(8):
            add(f"rMPC_lambda_Traj[8,{i}] := rMPC_P_Weights[{i}] * (rMPC_x_Traj[8,{i}] - rState_x_ref[{i}]);")
        add("")

        for k in range(7, -1, -1):
            add(f"(* Backward Step k = {k}: Costate lambda_{k} and Gradient grad_u_{k} *)")
            for i in range(8):
                at_terms = " + ".join([f"(rA_Matrix[{r},{i}] * rMPC_lambda_Traj[{k+1},{r}])" for r in range(8)])
                add(f"rMPC_lambda_Traj[{k},{i}] := (rMPC_Q_Weights[{i}] * (rMPC_x_Traj[{k},{i}] - rState_x_ref[{i}])) + {at_terms};")

            for m in range(6):
                bt_terms = " + ".join([f"(rB_Matrix[{r},{m}] * rMPC_lambda_Traj[{k+1},{r}])" for r in range(8)])
                add(f"rMPC_grad_Traj[{k},{m}] := (rMPC_R_Weights[{m}] * rMPC_u_Traj[{k},{m}]) + {bt_terms};")
            add("")

        # Projected Gradient Descent Step with Clamping and Slew Rate Limiting
        add(f"(* Iteration {iter_idx}: Sub-step C - Projected Gradient Update, Physical Bounds & Slew Limiting *)")
        for k in range(8):
            add(f"(* Step {k} Actuator Gradient Descent & Dynamic Clamping *)")
            for m in range(6):
                # Gradient step
                add(f"rTempGradient := rMPC_u_Traj[{k},{m}] - (rMPC_GradientStepSize * rMPC_grad_Traj[{k},{m}]);")
                # Saturation clamp
                add(f"IF rTempGradient > rMPC_u_Max[{m}] THEN")
                add(f"    rTempGradient := rMPC_u_Max[{m}];")
                add(f"ELSIF rTempGradient < rMPC_u_Min[{m}] THEN")
                add(f"    rTempGradient := rMPC_u_Min[{m}];")
                add("END_IF;")
                # Slew rate limit
                if k == 0:
                    prev_var = f"rControl_u_prev[{m}]"
                else:
                    prev_var = f"rMPC_u_Traj[{k-1},{m}]"
                add(f"rTempDeltaU := rTempGradient - {prev_var};")
                add(f"IF rTempDeltaU > rMPC_delta_u_Max[{m}] THEN")
                add(f"    rMPC_u_Traj[{k},{m}] := {prev_var} + rMPC_delta_u_Max[{m}];")
                add(f"ELSIF rTempDeltaU < -rMPC_delta_u_Max[{m}] THEN")
                add(f"    rMPC_u_Traj[{k},{m}] := {prev_var} - rMPC_delta_u_Max[{m}];")
                add("ELSE")
                add(f"    rMPC_u_Traj[{k},{m}] := rTempGradient;")
                add("END_IF;")
            add("")

    # Output synthesis from optimal control step k = 0
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* SYNTHESIS OF OPTIMAL CONTROL COMMANDS (Applying Horizon Step k = 0 Solution)                                       *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("rEBeam_HV_Modulator_Cmd_kV := rMPC_u_Traj[0,0];")
    add("rEBeam_FilamentHeating_Cmd_mA := rMPC_u_Traj[0,1];")
    add("rIsolatorSupplyBlowerSpeed_RPM := rMPC_u_Traj[0,2];")
    add("rIsolatorExhaustDamperPos_pct := rMPC_u_Traj[0,3];")
    add("rCoriolisValveLift_Cmd_pct := rMPC_u_Traj[0,4];")
    add("rUltrasonicGeneratorPower_Cmd_W := rMPC_u_Traj[0,5];")
    add("")
    add("(* Store previous control inputs for slew rate limiting in subsequent scan *)")
    for m in range(6):
        add(f"rControl_u_prev[{m}] := rMPC_u_Traj[0,{m}];")
    add("")
    add("rMPC_OptimizationCost_J := rTempCost;")
    add("bMPC_ConvergenceSuccess := (rTempCost < 1500.000);")
    add("")

    return "\n".join(lines)

if __name__ == "__main__":
    t = generate_phase3_mpc(num_iterations=2)
    print(f"Phase 3 MPC (2 iters) lines: {len(t.splitlines())}, chars: {len(t)}")
