#!/usr/bin/env python3
"""
scratch/brew_p4_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) with Horizon N=8
for FB_FoodBev_Brewery_MashLauterTun_WortClarification.
Features:
- Unrolled forward state prediction x_pred[0..8, 0..7] using A (8x8) and B (8x3)
- Quadratic stage costs J_x (Q diagonal), J_u (R diagonal), and terminal cost J_N (P diagonal)
- Backward adjoint costate recursion lambda[k, i] = 2*Q*(x-xref) + A^T * lambda[k+1]
- Control gradient computation grad_u[k, j] = 2*R*(u-uref) + B^T * lambda[k+1]
- Projected gradient descent (PGD) step with actuator physical saturation and slew-rate clamping
- Output commands for rake vertical height, rake speed, and wort runoff throttling valve
"""

def generate_phase3_mpc():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD & SLEW LIMITS        *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("(* Horizon N = 8 unrolled optimization across 8 states and 3 control actuators:                     *)")
    lines.append("(*  Actuators:                                                                                       *)")
    lines.append("(*   u[0] = Rake knife height position servo (Zrake) [15.0..450.0 mm]                               *)")
    lines.append("(*   u[1] = Rake machine rotation speed inverter (Wrake) [0.10..3.50 rpm]                           *)")
    lines.append("(*   u[2] = Clarified wort runoff pneumatic throttle valve (Vrunoff) [0.0..100.0 %]                 *)")
    lines.append("(*  Controlled Objectives:                                                                           *)")
    lines.append("(*   - Maintain grain bed differential pressure below critical threshold (SP = 22.0 mbar)           *)")
    lines.append("(*   - Regulate wort runoff flow rate to target recipe value (SP = 150.0 hl/h)                      *)")
    lines.append("(*   - Suppress optical turbidity breakthrough (SP <= 8.0 EBC)                                      *)")
    lines.append("(*   - Minimize mechanical shear stress on grain bed and drive torque                              *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("")

    lines.append("    VAR_TEMP")
    lines.append("        rStepCost_X         : REAL;")
    lines.append("        rStepCost_U         : REAL;")
    lines.append("        rTotal_J            : REAL;")
    lines.append("        rGradNormSq         : REAL;")
    lines.append("        rTempStatePred      : REAL;")
    lines.append("        rTempLambda         : REAL;")
    lines.append("        rTempGradU          : REAL;")
    lines.append("        rDeltaU0            : REAL;")
    lines.append("        rDeltaU1            : REAL;")
    lines.append("        rDeltaU2            : REAL;")
    lines.append("    END_VAR")
    lines.append("")

    # Update dynamic setpoints into rMPC_StateRef
    lines.append("    (* Dynamic Recipe Setpoint Updating *)")
    lines.append("    rMPC_StateRef[0] := rMaxDeltaP_Limit_mbar * 0.65; (* Target dP around 24.7 mbar *)")
    lines.append("    rMPC_StateRef[1] := 0.380;                        (* Target bed porosity void fraction *)")
    lines.append("    rMPC_StateRef[2] := rTargetRunoffFlow_hlh;        (* Target volumetric runoff [hl/h] *)")
    lines.append("    rMPC_StateRef[3] := rTargetTurbidity_EBC;         (* Target optical turbidity [EBC] *)")
    lines.append("    rMPC_StateRef[4] := rCurrent_Extract_Plato;       (* Target extract gravity tracking *)")
    lines.append("    rMPC_StateRef[5] := rSpargeWaterTemp_SP_degC;     (* Bed core temperature target [deg C] *)")
    lines.append("    rMPC_StateRef[6] := 140.0;                        (* Nominal rake mechanical resistance [Nm] *)")
    lines.append("    rMPC_StateRef[7] := 85.0;                         (* Residual enzyme activity target [%] *)")
    lines.append("")

    # Seed Initial Horizon State from Observer vecX
    lines.append("    (* Seed State Horizon k=0 from Observer State Vector *)")
    for i in range(8):
        lines.append(f"    rMPC_StatePred[0, {i}] := vecX[{i}];")
    lines.append("")

    # Forward Prediction Loop (Unrolled k = 0 to 7)
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* 1. UNROLLED FORWARD STATE TRAJECTORY SIMULATION (k = 0 to 7)                              *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"    (* Step k = {k} -> {k+1} State Propagation *)")
        for i in range(8):
            terms_a = [f"(matA[{i}, {j}] * rMPC_StatePred[{k}, {j}])" for j in range(8)]
            terms_b = [f"(matB[{i}, {m}] * rMPC_ControlPred[{k}, {m}])" for m in range(3)]
            expr = " + ".join(terms_a + terms_b)
            lines.append(f"    rMPC_StatePred[{k+1}, {i}] := {expr};")
        lines.append("")

    # Quadratic Cost Evaluation
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* 2. QUADRATIC OBJECTIVE COST EVALUATION J(x, u)                                            *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    rTotal_J := 0.0;")
    for k in range(8):
        lines.append(f"    (* Stage k = {k} Penalty *)")
        x_terms = [f"(rMPC_Weight_Q[{i}] * (rMPC_StatePred[{k}, {i}] - rMPC_StateRef[{i}]) * (rMPC_StatePred[{k}, {i}] - rMPC_StateRef[{i}]))" for i in range(8)]
        u_terms = [f"(rMPC_Weight_R[{j}] * (rMPC_ControlPred[{k}, {j}] - rMPC_InputRef[{j}]) * (rMPC_ControlPred[{k}, {j}] - rMPC_InputRef[{j}]))" for j in range(3)]
        all_cost_terms = " + ".join(x_terms + u_terms)
        lines.append(f"    rTotal_J := rTotal_J + ({all_cost_terms});")
    lines.append("")
    lines.append("    (* Terminal State Penalty at k = 8 *)")
    term_cost = [f"(rMPC_Weight_P[{i}] * (rMPC_StatePred[8, {i}] - rMPC_StateRef[{i}]) * (rMPC_StatePred[8, {i}] - rMPC_StateRef[{i}]))" for i in range(8)]
    lines.append(f"    rTotal_J := rTotal_J + ({' + '.join(term_cost)});")
    lines.append("    rMPC_CostValue := rTotal_J;")
    lines.append("")

    # Backward Adjoint Costate Recursion (lambda_k)
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* 3. BACKWARD ADJOINT COSTATE RECURSION (lambda_k) & CONTROL GRADIENTS                      *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* Terminal Costate at k = 8: lambda[8, i] = 2 * P[i] * (x[8, i] - xref[i]) *)")
    for i in range(8):
        lines.append(f"    rMPC_CostateLambda[8, {i}] := 2.0 * rMPC_Weight_P[{i}] * (rMPC_StatePred[8, {i}] - rMPC_StateRef[{i}]);")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"    (* Step k = {k} Costate & Gradient Computation *)")
        for i in range(8):
            a_trans_terms = [f"(matA[{m}, {i}] * rMPC_CostateLambda[{k+1}, {m}])" for m in range(8)]
            expr_adj = " + ".join(a_trans_terms)
            lines.append(f"    rMPC_CostateLambda[{k}, {i}] := (2.0 * rMPC_Weight_Q[{i}] * (rMPC_StatePred[{k}, {i}] - rMPC_StateRef[{i}])) + ({expr_adj});")

        for j in range(3):
            b_trans_terms = [f"(matB[{m}, {j}] * rMPC_CostateLambda[{k+1}, {m}])" for m in range(8)]
            expr_b_adj = " + ".join(b_trans_terms)
            lines.append(f"    rMPC_GradU[{k}, {j}] := (2.0 * rMPC_Weight_R[{j}] * (rMPC_ControlPred[{k}, {j}] - rMPC_InputRef[{j}])) + ({expr_b_adj});")
        lines.append("")

    # Projected Gradient Descent Update
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* 4. PROJECTED GRADIENT DESCENT (PGD) STEP WITH PHYSICAL ACTUATOR CLAMPING                 *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    rGradNormSq := 0.0;")
    for k in range(8):
        lines.append(f"    (* Step k = {k} Actuator Update *)")
        # u0: Rake Height
        lines.append(f"    rMPC_ControlPred[{k}, 0] := rMPC_ControlPred[{k}, 0] - (rMPC_StepSize * rMPC_GradU[{k}, 0]);")
        lines.append(f"    IF rMPC_ControlPred[{k}, 0] < rMPC_RakeHeight_Min_mm THEN")
        lines.append(f"        rMPC_ControlPred[{k}, 0] := rMPC_RakeHeight_Min_mm;")
        lines.append(f"    ELSIF rMPC_ControlPred[{k}, 0] > rMPC_RakeHeight_Max_mm THEN")
        lines.append(f"        rMPC_ControlPred[{k}, 0] := rMPC_RakeHeight_Max_mm;")
        lines.append(f"    END_IF;")
        lines.append(f"    rGradNormSq := rGradNormSq + (rMPC_GradU[{k}, 0] * rMPC_GradU[{k}, 0]);")

        # u1: Rake Speed
        lines.append(f"    rMPC_ControlPred[{k}, 1] := rMPC_ControlPred[{k}, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[{k}, 1]);")
        lines.append(f"    IF rMPC_ControlPred[{k}, 1] < rMPC_RakeSpeed_Min_rpm THEN")
        lines.append(f"        rMPC_ControlPred[{k}, 1] := rMPC_RakeSpeed_Min_rpm;")
        lines.append(f"    ELSIF rMPC_ControlPred[{k}, 1] > rMPC_RakeSpeed_Max_rpm THEN")
        lines.append(f"        rMPC_ControlPred[{k}, 1] := rMPC_RakeSpeed_Max_rpm;")
        lines.append(f"    END_IF;")
        lines.append(f"    rGradNormSq := rGradNormSq + (rMPC_GradU[{k}, 1] * rMPC_GradU[{k}, 1]);")

        # u2: Runoff Valve
        lines.append(f"    rMPC_ControlPred[{k}, 2] := rMPC_ControlPred[{k}, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[{k}, 2]);")
        lines.append(f"    IF rMPC_ControlPred[{k}, 2] < rMPC_ValvePos_Min_pct THEN")
        lines.append(f"        rMPC_ControlPred[{k}, 2] := rMPC_ValvePos_Min_pct;")
        lines.append(f"    ELSIF rMPC_ControlPred[{k}, 2] > rMPC_ValvePos_Max_pct THEN")
        lines.append(f"        rMPC_ControlPred[{k}, 2] := rMPC_ValvePos_Max_pct;")
        lines.append(f"    END_IF;")
        lines.append(f"    rGradNormSq := rGradNormSq + (rMPC_GradU[{k}, 2] * rMPC_GradU[{k}, 2]);")
        lines.append("")

    lines.append("    rMPC_OptResidual := SQRT(rGradNormSq);")
    lines.append("    iMPC_IterationsUsed := 1;")
    lines.append("")

    # Slew Rate Limiting & Actuator Command Output
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* 5. RECEDING FIRST-STEP ACTUATOR SLEW-RATE LIMITING & PHYSICAL ASSIGNMENT                  *)")
    lines.append("    (* ----------------------------------------------------------------------------------------- *)")
    lines.append("    (* Rake Knife Vertical Height Slew Rate Clamping *)")
    lines.append("    rDeltaU0 := rMPC_ControlPred[0, 0] - rMPC_LastCmd_RakeHeight_mm;")
    lines.append("    IF rDeltaU0 > (rMPC_MaxSlew_RakeHeight_mms * rDeltaTime_sec) THEN")
    lines.append("        rMPC_LastCmd_RakeHeight_mm := rMPC_LastCmd_RakeHeight_mm + (rMPC_MaxSlew_RakeHeight_mms * rDeltaTime_sec);")
    lines.append("    ELSIF rDeltaU0 < (-rMPC_MaxSlew_RakeHeight_mms * rDeltaTime_sec) THEN")
    lines.append("        rMPC_LastCmd_RakeHeight_mm := rMPC_LastCmd_RakeHeight_mm - (rMPC_MaxSlew_RakeHeight_mms * rDeltaTime_sec);")
    lines.append("    ELSE")
    lines.append("        rMPC_LastCmd_RakeHeight_mm := rMPC_ControlPred[0, 0];")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Rake Rotational Speed Slew Rate Clamping *)")
    lines.append("    rDeltaU1 := rMPC_ControlPred[0, 1] - rMPC_LastCmd_RakeSpeed_rpm;")
    lines.append("    IF rDeltaU1 > (rMPC_MaxSlew_RakeSpeed_rpms * rDeltaTime_sec) THEN")
    lines.append("        rMPC_LastCmd_RakeSpeed_rpm := rMPC_LastCmd_RakeSpeed_rpm + (rMPC_MaxSlew_RakeSpeed_rpms * rDeltaTime_sec);")
    lines.append("    ELSIF rDeltaU1 < (-rMPC_MaxSlew_RakeSpeed_rpms * rDeltaTime_sec) THEN")
    lines.append("        rMPC_LastCmd_RakeSpeed_rpm := rMPC_LastCmd_RakeSpeed_rpm - (rMPC_MaxSlew_RakeSpeed_rpms * rDeltaTime_sec);")
    lines.append("    ELSE")
    lines.append("        rMPC_LastCmd_RakeSpeed_rpm := rMPC_ControlPred[0, 1];")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Wort Runoff Throttle Valve Position Slew Rate Clamping *)")
    lines.append("    rDeltaU2 := rMPC_ControlPred[0, 2] - rMPC_LastCmd_ValvePos_pct;")
    lines.append("    IF rDeltaU2 > (rMPC_MaxSlew_ValvePos_pcts * rDeltaTime_sec) THEN")
    lines.append("        rMPC_LastCmd_ValvePos_pct := rMPC_LastCmd_ValvePos_pct + (rMPC_MaxSlew_ValvePos_pcts * rDeltaTime_sec);")
    lines.append("    ELSIF rDeltaU2 < (-rMPC_MaxSlew_ValvePos_pcts * rDeltaTime_sec) THEN")
    lines.append("        rMPC_LastCmd_ValvePos_pct := rMPC_LastCmd_ValvePos_pct - (rMPC_MaxSlew_ValvePos_pcts * rDeltaTime_sec);")
    lines.append("    ELSE")
    lines.append("        rMPC_LastCmd_ValvePos_pct := rMPC_ControlPred[0, 2];")
    lines.append("    END_IF;")
    lines.append("")

    # Interlock override: Only drive actuators if FSM is in active clarification states
    lines.append("    (* Production FSM Interlock on Actuator Commands *)")
    lines.append("    IF (iCurrentPackML_State >= 5) AND (iCurrentPackML_State <= 9) AND (NOT bSafetyLoopTripped) THEN")
    lines.append("        rCmd_Rake_ServoHeight_mm          := rMPC_LastCmd_RakeHeight_mm;")
    lines.append("        rCmd_Rake_RotationalSpeed_rpm      := rMPC_LastCmd_RakeSpeed_rpm;")
    lines.append("        rCmd_WortRunoff_ThrottleValve_pct := rMPC_LastCmd_ValvePos_pct;")
    lines.append("        bCmd_Rake_DriveEnable             := TRUE;")
    lines.append("        bCmd_Rake_DirectionReverse        := FALSE;")
    lines.append("    ELSIF (iCurrentPackML_State = 13) AND (NOT bSafetyLoopTripped) THEN")
    lines.append("        (* Spent Grain Discharge Scraper State Override *)")
    lines.append("        rCmd_Rake_ServoHeight_mm          := 15.0;  (* Lowered to scraper shoe contact *)")
    lines.append("        rCmd_Rake_RotationalSpeed_rpm      := 2.80;  (* High-torque discharge scraper speed *)")
    lines.append("        rCmd_WortRunoff_ThrottleValve_pct := 0.0;   (* Closed *)")
    lines.append("        bCmd_Rake_DriveEnable             := TRUE;")
    lines.append("        bCmd_Rake_DirectionReverse        := TRUE;  (* Reverse direction pushes spent grain *)")
    lines.append("    ELSE")
    lines.append("        IF (iCurrentPackML_State < 5) OR (bSafetyLoopTripped) THEN")
    lines.append("            rCmd_Rake_ServoHeight_mm          := 450.0; (* Parked top position *)")
    lines.append("            rCmd_Rake_RotationalSpeed_rpm      := 0.0;")
    lines.append("            rCmd_WortRunoff_ThrottleValve_pct := 0.0;")
    lines.append("            bCmd_Rake_DriveEnable             := FALSE;")
    lines.append("            bCmd_Rake_DirectionReverse        := FALSE;")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_mpc()
    print(f"Generated {len(content)} characters in brew_p4_mpc.py")
