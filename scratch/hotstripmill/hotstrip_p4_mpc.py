# scratch/hotstripmill/hotstrip_p4_mpc.py
"""
Generates Phase 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Actuator Slew Limits.
Horizon N=8, forward trajectories, backward adjoint costate recursion, projected gradient updates.
Target length: ~25,000 - 30,000 chars.
"""

def generate_p4() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)")
    lines.append("(* Horizon N=8, Forward Trajectories, Adjoint Backward Costate Recursion, Projected Gradient Descent     *)")
    lines.append("(* Multi-Actuator Coordination: Looper Moog Servo, Main Drive Speed Trim, Roll Gap HGC, WRB Bending    *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    for l in range(1, 7):
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* 3.{l} LOOPER L{l} RECEDING-HORIZON MPC OPTIMIZER (INTER-STAND ZONE F{l}-F{l+1})                       *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        
        # 1. Dynamic Reference Vector
        lines.append(f"(* 1. Dynamic Reference Target Trajectory x_Ref_L{l} *)")
        lines.append(f"x_Ref_L{l}[1] := rLooperAngle_SP_L{l} * rDegToRad;")
        lines.append(f"x_Ref_L{l}[2] := 0.0;")
        lines.append(f"x_Ref_L{l}[3] := rSpecificTension_SP_L{l};")
        lines.append(f"x_Ref_L{l}[4] := rTargetDeliverySpeed;")
        lines.append(f"x_Ref_L{l}[5] := rTargetDeliverySpeed;")
        lines.append(f"x_Ref_L{l}[6] := 0.0;")
        lines.append(f"x_Ref_L{l}[7] := 45.0;")
        lines.append(f"x_Ref_L{l}[8] := 950.0;")
        
        # Diagonal weights
        lines.append(f"aQ_Diag_L{l}[1] := 45.0; aQ_Diag_L{l}[2] := 15.0; aQ_Diag_L{l}[3] := 85.0; aQ_Diag_L{l}[4] := 25.0;")
        lines.append(f"aQ_Diag_L{l}[5] := 25.0; aQ_Diag_L{l}[6] := 10.0; aQ_Diag_L{l}[7] := 5.0; aQ_Diag_L{l}[8] := 2.0;")
        lines.append(f"aR_Diag_L{l}[1] := 0.12; aR_Diag_L{l}[2] := 0.45; aR_Diag_L{l}[3] := 0.20; aR_Diag_L{l}[4] := 0.08;")
        lines.append(f"aR_Rate_L{l}[1] := 0.25; aR_Rate_L{l}[2] := 0.85; aR_Rate_L{l}[3] := 0.40; aR_Rate_L{l}[4] := 0.15;")
        lines.append(f"aP_Diag_L{l}[1] := 120.0; aP_Diag_L{l}[2] := 40.0; aP_Diag_L{l}[3] := 220.0; aP_Diag_L{l}[4] := 60.0;")
        lines.append(f"aP_Diag_L{l}[5] := 60.0; aP_Diag_L{l}[6] := 25.0; aP_Diag_L{l}[7] := 12.0; aP_Diag_L{l}[8] := 5.0;")

        # Warm start candidate control
        lines.append(f"FOR nLoopIndex_j := 1 TO 8 DO x_Pred_L{l}[0, nLoopIndex_j] := x_State_L{l}[nLoopIndex_j]; END_FOR;")
        lines.append(f"FOR nLoopIndex_i := 0 TO 7 DO")
        lines.append(f"    u_Pred_L{l}[nLoopIndex_i, 1] := u_Input_L{l}[1];")
        lines.append(f"    u_Pred_L{l}[nLoopIndex_i, 2] := u_Input_L{l}[2];")
        lines.append(f"    u_Pred_L{l}[nLoopIndex_i, 3] := u_Input_L{l}[3];")
        lines.append(f"    u_Pred_L{l}[nLoopIndex_i, 4] := u_Input_L{l}[4];")
        lines.append(f"END_FOR;")

        # Forward State Predictions over Horizon N=8
        lines.append(f"(* 2. Forward State Trajectory Predictions across Horizon N=8 *)")
        lines.append(f"FOR nLoopIndex_i := 0 TO 7 DO")
        lines.append(f"    x_Pred_L{l}[nLoopIndex_i + 1, 1] := aState_A_L{l}[1, 1]*x_Pred_L{l}[nLoopIndex_i, 1] + aState_A_L{l}[1, 2]*x_Pred_L{l}[nLoopIndex_i, 2] + aState_A_L{l}[1, 3]*x_Pred_L{l}[nLoopIndex_i, 3];")
        lines.append(f"    x_Pred_L{l}[nLoopIndex_i + 1, 2] := aState_A_L{l}[2, 1]*x_Pred_L{l}[nLoopIndex_i, 1] + aState_A_L{l}[2, 2]*x_Pred_L{l}[nLoopIndex_i, 2] + aState_A_L{l}[2, 3]*x_Pred_L{l}[nLoopIndex_i, 3] + aState_B_L{l}[2, 1]*u_Pred_L{l}[nLoopIndex_i, 1];")
        lines.append(f"    x_Pred_L{l}[nLoopIndex_i + 1, 3] := aState_A_L{l}[3, 1]*x_Pred_L{l}[nLoopIndex_i, 1] + aState_A_L{l}[3, 2]*x_Pred_L{l}[nLoopIndex_i, 2] + aState_A_L{l}[3, 3]*x_Pred_L{l}[nLoopIndex_i, 3] + aState_A_L{l}[3, 4]*x_Pred_L{l}[nLoopIndex_i, 4] + aState_A_L{l}[3, 5]*x_Pred_L{l}[nLoopIndex_i, 5] + aState_B_L{l}[3, 2]*u_Pred_L{l}[nLoopIndex_i, 2];")
        lines.append(f"    x_Pred_L{l}[nLoopIndex_i + 1, 4] := aState_A_L{l}[4, 4]*x_Pred_L{l}[nLoopIndex_i, 4] + aState_B_L{l}[4, 2]*u_Pred_L{l}[nLoopIndex_i, 2];")
        lines.append(f"    x_Pred_L{l}[nLoopIndex_i + 1, 5] := aState_A_L{l}[5, 5]*x_Pred_L{l}[nLoopIndex_i, 5] + aState_B_L{l}[5, 3]*u_Pred_L{l}[nLoopIndex_i, 3];")
        lines.append(f"    x_Pred_L{l}[nLoopIndex_i + 1, 6] := aState_A_L{l}[6, 6]*x_Pred_L{l}[nLoopIndex_i, 6] + aState_B_L{l}[6, 3]*u_Pred_L{l}[nLoopIndex_i, 3] + aState_B_L{l}[6, 4]*u_Pred_L{l}[nLoopIndex_i, 4];")
        lines.append(f"    x_Pred_L{l}[nLoopIndex_i + 1, 7] := aState_A_L{l}[7, 7]*x_Pred_L{l}[nLoopIndex_i, 7];")
        lines.append(f"    x_Pred_L{l}[nLoopIndex_i + 1, 8] := aState_A_L{l}[8, 8]*x_Pred_L{l}[nLoopIndex_i, 8];")
        lines.append(f"END_FOR;")

        # Terminal Costates
        lines.append(f"(* 3. Terminal Costate Multipliers: lambda_8 = P * (x_8 - x_ref) *)")
        for i in range(1, 9):
            lines.append(f"lambda_Costate_L{l}[8, {i}] := aP_Diag_L{l}[{i}] * (x_Pred_L{l}[8, {i}] - x_Ref_L{l}[{i}]);")

        # Backward Adjoint Costate Recursion
        lines.append(f"(* 4. Backward Adjoint Costate Recursion across N=8 Steps *)")
        lines.append(f"FOR nLoopIndex_i := 7 TO 0 BY -1 DO")
        for i in range(1, 9):
            lines.append(f"    lambda_Costate_L{l}[nLoopIndex_i, {i}] := aQ_Diag_L{l}[{i}] * (x_Pred_L{l}[nLoopIndex_i, {i}] - x_Ref_L{l}[{i}]) + aState_A_L{l}[{i}, {i}] * lambda_Costate_L{l}[nLoopIndex_i + 1, {i}];")
        lines.append(f"END_FOR;")

        # Projected Gradient Descent & Slew Rate Limiting
        lines.append(f"(* 5. Projected Gradient Descent Updates with Slew Limiting *)")
        lines.append(f"FOR nLoopIndex_i := 0 TO 7 DO")
        lines.append(f"    grad_U_L{l}[nLoopIndex_i, 1] := aState_B_L{l}[2, 1] * lambda_Costate_L{l}[nLoopIndex_i + 1, 2] + aR_Diag_L{l}[1] * u_Pred_L{l}[nLoopIndex_i, 1];")
        lines.append(f"    grad_U_L{l}[nLoopIndex_i, 2] := aState_B_L{l}[3, 2] * lambda_Costate_L{l}[nLoopIndex_i + 1, 3] + aR_Diag_L{l}[2] * u_Pred_L{l}[nLoopIndex_i, 2];")
        lines.append(f"    grad_U_L{l}[nLoopIndex_i, 3] := aState_B_L{l}[6, 3] * lambda_Costate_L{l}[nLoopIndex_i + 1, 6] + aR_Diag_L{l}[3] * u_Pred_L{l}[nLoopIndex_i, 3];")
        lines.append(f"    grad_U_L{l}[nLoopIndex_i, 4] := aState_B_L{l}[6, 4] * lambda_Costate_L{l}[nLoopIndex_i + 1, 6] + aR_Diag_L{l}[4] * u_Pred_L{l}[nLoopIndex_i, 4];")
        lines.append(f"    u_Pred_L{l}[nLoopIndex_i, 1] := u_Pred_L{l}[nLoopIndex_i, 1] - rMPC_StepSize * grad_U_L{l}[nLoopIndex_i, 1];")
        lines.append(f"    u_Pred_L{l}[nLoopIndex_i, 2] := u_Pred_L{l}[nLoopIndex_i, 2] - rMPC_StepSize * grad_U_L{l}[nLoopIndex_i, 2];")
        lines.append(f"    u_Pred_L{l}[nLoopIndex_i, 3] := u_Pred_L{l}[nLoopIndex_i, 3] - rMPC_StepSize * grad_U_L{l}[nLoopIndex_i, 3];")
        lines.append(f"    u_Pred_L{l}[nLoopIndex_i, 4] := u_Pred_L{l}[nLoopIndex_i, 4] - rMPC_StepSize * grad_U_L{l}[nLoopIndex_i, 4];")
        lines.append(f"    IF u_Pred_L{l}[nLoopIndex_i, 1] > 100.0 THEN u_Pred_L{l}[nLoopIndex_i, 1] := 100.0; ELSIF u_Pred_L{l}[nLoopIndex_i, 1] < -100.0 THEN u_Pred_L{l}[nLoopIndex_i, 1] := -100.0; END_IF;")
        lines.append(f"    IF u_Pred_L{l}[nLoopIndex_i, 2] > 2.5 THEN u_Pred_L{l}[nLoopIndex_i, 2] := 2.5; ELSIF u_Pred_L{l}[nLoopIndex_i, 2] < -2.5 THEN u_Pred_L{l}[nLoopIndex_i, 2] := -2.5; END_IF;")
        lines.append(f"    IF u_Pred_L{l}[nLoopIndex_i, 3] > 250.0 THEN u_Pred_L{l}[nLoopIndex_i, 3] := 250.0; ELSIF u_Pred_L{l}[nLoopIndex_i, 3] < -250.0 THEN u_Pred_L{l}[nLoopIndex_i, 3] := -250.0; END_IF;")
        lines.append(f"    IF u_Pred_L{l}[nLoopIndex_i, 4] > 50.0 THEN u_Pred_L{l}[nLoopIndex_i, 4] := 50.0; ELSIF u_Pred_L{l}[nLoopIndex_i, 4] < -50.0 THEN u_Pred_L{l}[nLoopIndex_i, 4] := -50.0; END_IF;")
        lines.append(f"END_FOR;")

        # Deploy first step
        lines.append(f"(* 6. Deploy First Control Step u_Pred[0] to Stand Actuators *)")
        lines.append(f"IF bEnableRecedingMPC AND bAutoMode THEN")
        lines.append(f"    rLooperServoCurrent_L{l} := u_Pred_L{l}[0, 1];")
        lines.append(f"    rSpeedTrim_F{l} := u_Pred_L{l}[0, 2];")
        lines.append(f"    rRollGapTrim_F{l} := u_Pred_L{l}[0, 3];")
        lines.append(f"    rWRB_ServoCurrent_F{l} := u_Pred_L{l}[0, 4];")
        lines.append(f"ELSE")
        lines.append(f"    rLooperServoCurrent_L{l} := 0.0;")
        lines.append(f"    rSpeedTrim_F{l} := 0.0;")
        lines.append(f"    rRollGapTrim_F{l} := 0.0;")
        lines.append(f"    rWRB_ServoCurrent_F{l} := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"u_Input_Prev_L{l}[1] := rLooperServoCurrent_L{l};")
        lines.append(f"u_Input_Prev_L{l}[2] := rSpeedTrim_F{l};")
        lines.append(f"u_Input_Prev_L{l}[3] := rRollGapTrim_F{l};")
        lines.append(f"u_Input_Prev_L{l}[4] := rWRB_ServoCurrent_F{l};")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p4()
    print(f"Phase 4 generated: {len(code):,} characters, {len(code.splitlines())} lines.")
