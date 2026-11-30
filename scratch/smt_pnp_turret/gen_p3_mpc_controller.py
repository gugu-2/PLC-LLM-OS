# scratch/smt_pnp_turret/gen_p3_mpc_controller.py
"""
Generates Phase 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS.
Features:
- Unrolled N=8 Prediction Horizon
- Quadratic cost: J = J_state + J_input + J_slew + J_terminal
- Explicit Projected Gradient Descent (PGD) with Box Saturation
- Slew rate clamping and feedforward dynamics compensation
"""

def generate_phase3() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)")
    lines.append("(* Horizon Length: N = 8 Steps (8.0 ms predictive lookahead window)                                    *)")
    lines.append("(* Control Inputs: u1 = Gantry X Force [N], u2 = Gantry Y Force [N]                                    *)")
    lines.append("(*                 u3 = Turret Torque [N.m], u4 = Active Voice Coil Force [N]                          *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* STEP 1: INITIALIZE HORIZON STEP 0 WITH CURRENT OBSERVER ESTIMATES                                  *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    for s in range(1, 9):
        lines.append(f"rMPC_x_h0_{s} := rState_Est_x_{s};")
    lines.append("")

    # Slew limits and bounds
    u_bounds = ["850.0", "1200.0", "35.0", "65.0"]
    u_slew = ["150.0", "200.0", "6.0", "15.0"]

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* STEP 2: UNROLLED PGD OPTIMIZATION (2 COMPLETE ITERATIONS OVER N=8 HORIZON)                         *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")

    for iter_idx in range(1, 3):
        lines.append(f"(* ==================== PGD ITERATION {iter_idx} OF 2 ==================== *)")
        
        # Forward state propagation across horizon 0..7
        lines.append(f"(* Forward State Trajectory Propagation for Iteration {iter_idx} *)")
        for k in range(8):
            lines.append(f"(* Propagation from Step {k} to Step {k+1} *)")
            for s in range(1, 9):
                a_terms = [f"(rMatrix_A_{s}_{c} * rMPC_x_h{k}_{c})" for c in range(1, 9)]
                b_terms = [f"(rMatrix_B_{s}_{c} * rMPC_u_h{k}_{c})" for c in range(1, 5)]
                a_expr = " + ".join(a_terms)
                b_expr = " + ".join(b_terms)
                lines.append(f"rMPC_x_h{k+1}_{s} := {a_expr} + {b_expr};")
        lines.append("")

        # Gradient calculation and projected update for each horizon step k=0..7
        lines.append(f"(* Cost Gradient Evaluation and Actuator Projection for Iteration {iter_idx} *)")
        for k in range(8):
            lines.append(f"(* Horizon Stage k = {k} Controls *)")
            for u in range(1, 5):
                # Gradient component from control effort: 2 * R * u
                grad_r = f"(2.0 * rMPC_Weight_R_{u}_{u} * rMPC_u_h{k}_{u})"
                
                # Gradient component from slew rate: 2 * Rdelta * (u_k - u_k-1)
                if k == 0:
                    grad_slew = f"(2.0 * rMPC_Weight_Rdelta_{u}_{u} * (rMPC_u_h0_{u} - rControl_u_prev_{u}))"
                else:
                    grad_slew = f"(2.0 * rMPC_Weight_Rdelta_{u}_{u} * (rMPC_u_h{k}_{u} - rMPC_u_h{k-1}_{u}))"
                
                # Gradient component from state deviation: sum_s (2 * Q_s * (x_k+1,s - x_ref,s) * B_s,u)
                grad_q_terms = [f"(2.0 * rMPC_Weight_Q_{s}_{s} * (rMPC_x_h{k+1}_{s} - rState_Ref_x_{s}) * rMatrix_B_{s}_{u})" for s in range(1, 9)]
                grad_q_expr = " + ".join(grad_q_terms)

                lines.append(f"rMPC_grad_h{k}_{u} := {grad_r} + {grad_slew} + ({grad_q_expr});")
                lines.append(f"rMPC_u_h{k}_{u} := rMPC_u_h{k}_{u} - (rMPC_StepSize_Gamma * rMPC_grad_h{k}_{u});")
                
                # Box projection
                lines.append(f"IF rMPC_u_h{k}_{u} > {u_bounds[u-1]} THEN")
                lines.append(f"    rMPC_u_h{k}_{u} := {u_bounds[u-1]};")
                lines.append(f"ELSIF rMPC_u_h{k}_{u} < -{u_bounds[u-1]} THEN")
                lines.append(f"    rMPC_u_h{k}_{u} := -{u_bounds[u-1]};")
                lines.append(f"END_IF;")
            lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* STEP 3: QUADRATIC COST FUNCTION ACCUMULATION                                                       *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("rMPC_Cost_State := 0.0;")
    for k in range(1, 9):
        q_sum = " + ".join([f"(rMPC_Weight_Q_{s}_{s} * (rMPC_x_h{k}_{s} - rState_Ref_x_{s}) * (rMPC_x_h{k}_{s} - rState_Ref_x_{s}))" for s in range(1, 9)])
        lines.append(f"rMPC_Cost_State := rMPC_Cost_State + ({q_sum});")

    lines.append("")
    lines.append("rMPC_Cost_Input := 0.0;")
    for k in range(8):
        r_sum = " + ".join([f"(rMPC_Weight_R_{u}_{u} * rMPC_u_h{k}_{u} * rMPC_u_h{k}_{u})" for u in range(1, 5)])
        lines.append(f"rMPC_Cost_Input := rMPC_Cost_Input + ({r_sum});")

    lines.append("")
    lines.append("rMPC_Cost_Slew := 0.0;")
    for k in range(8):
        if k == 0:
            rd_sum = " + ".join([f"(rMPC_Weight_Rdelta_{u}_{u} * (rMPC_u_h0_{u} - rControl_u_prev_{u}) * (rMPC_u_h0_{u} - rControl_u_prev_{u}))" for u in range(1, 5)])
        else:
            rd_sum = " + ".join([f"(rMPC_Weight_Rdelta_{u}_{u} * (rMPC_u_h{k}_{u} - rMPC_u_h{k-1}_{u}) * (rMPC_u_h{k}_{u} - rMPC_u_h{k-1}_{u}))" for u in range(1, 5)])
        lines.append(f"rMPC_Cost_Slew := rMPC_Cost_Slew + ({rd_sum});")

    lines.append("")
    p_sum = " + ".join([f"(rMPC_Weight_P_{s}_{s} * (rMPC_x_h8_{s} - rState_Ref_x_{s}) * (rMPC_x_h8_{s} - rState_Ref_x_{s}))" for s in range(1, 9)])
    lines.append(f"rMPC_Cost_Terminal := {p_sum};")
    lines.append("rMPC_TotalCost := rMPC_Cost_State + rMPC_Cost_Input + rMPC_Cost_Slew + rMPC_Cost_Terminal;")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* STEP 4: RECEDING HORIZON FIRST CONTROL ACTION EXTRACTION & SLEW ENFORCEMENT                        *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    for u in range(1, 5):
        lines.append(f"rControl_u_{u} := rMPC_u_h0_{u};")
        lines.append(f"rControl_delta_u_{u} := rControl_u_{u} - rControl_u_prev_{u};")
        lines.append(f"IF ABS(rControl_delta_u_{u}) > ({u_slew[u-1]} * rCycleTimeDeltaT * 1000.0) THEN")
        lines.append(f"    IF rControl_delta_u_{u} > 0.0 THEN")
        lines.append(f"        rControl_u_{u} := rControl_u_prev_{u} + ({u_slew[u-1]} * rCycleTimeDeltaT * 1000.0);")
        lines.append(f"    ELSE")
        lines.append(f"        rControl_u_{u} := rControl_u_prev_{u} - ({u_slew[u-1]} * rCycleTimeDeltaT * 1000.0);")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"rControl_u_prev_{u} := rControl_u_{u};")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* STEP 5: FEEDFORWARD DYNAMICS & HARDWARE COMMAND ASSIGNMENT                                         *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Feedforward Gantry Mass Acceleration: F_ff = M * a_ref [N] with M_X=28.5 kg, M_Y=62.0 kg *)")
    lines.append("rGantry_CmdForce_X := rControl_u_1 + (28.5 * (rState_Ref_x_2 - rState_Est_x_2) * 1.5);")
    lines.append("rGantry_CmdForce_Y := rControl_u_2 + (62.0 * (rState_Ref_x_4 - rState_Est_x_4) * 1.5);")
    lines.append("rTurret_CmdTorque := rControl_u_3 + (0.045 * (rState_Ref_x_6 - rState_Est_x_6) * 0.01745);")
    lines.append("rNozzle_ActiveCmdForce_Z := rControl_u_4;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase3()
    print(f"Phase 3 generated: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
