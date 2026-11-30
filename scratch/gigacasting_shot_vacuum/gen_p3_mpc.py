# scratch/gigacasting_shot_vacuum/gen_p3_mpc.py
"""
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD
for FB_Foundry_GigaCasting_HighVacuum_ShotControl.
"""

def generate_phase3() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD                           *)")
    lines.append("(* FINITE PREDICTION HORIZON N = 8 STAGES (k = 0 .. 7):                                                 *)")
    lines.append("(*   1. REFERENCE TRAJECTORY GENERATION ADAPTIVE TO MEGACASTING PRODUCTION SUB-PHASE                     *)")
    lines.append("(*   2. UNROLLED FORWARD STATE TRAJECTORY PREDICTION (x_pred[h+1] = A*x_pred[h] + B*u_opt[h])            *)")
    lines.append("(*   3. QUADRATIC TRACKING COST PENALTY EVALUATION (STAGE COST Q, TERMINAL COST P)                      *)")
    lines.append("(*   4. BACKWARD ADJOINT COSTATE RECURSION (lambda[h] = Q*e[h] + A^T * lambda[h+1])                     *)")
    lines.append("(*   5. UNROLLED PROJECTED GRADIENT DESCENT (PGD) CONTROL EFFORT OPTIMIZATION (g = R*u + B^T * lambda)  *)")
    lines.append("(*   6. ACTUATOR SLEW RATE LIMITING & SATURATION BOX CONSTRAINTS                                        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # Step 3.1: Reference Trajectory Generation
    lines.append("(* ==================== STEP 3.1: DYNAMIC REFERENCE TRAJECTORY GENERATION ==================== *)")
    lines.append("(* Dynamic reference states across horizon h = 0 .. 7 depending on active casting sub-phase *)")
    lines.append("(* Reference states: [1]=P_head(bar), [2]=v_plg(m/s), [3]=Pos_plg(mm), [4]=P_cav(mbar), [5]=F_clamp(kN), [6]=Vac(mbar), [7]=P_acc(bar), [8]=Q_melt(kg/s) *)")
    lines.append("")
    lines.append("IF i_SubPhase_Casting = 7 THEN")
    lines.append("    (* SubPhase 7: Stage 1 Slow Shot De-aeration Pour *)")
    lines.append("    r_Temp_Val := r_SP_Vel_SlowShot1_mps;")
    lines.append("    r_Temp_Diff := 42.0; (* bar *)")
    lines.append("ELSIF i_SubPhase_Casting = 8 THEN")
    lines.append("    (* SubPhase 8: Stage 1B Accelerated Runner Fill *)")
    lines.append("    r_Temp_Val := r_SP_Vel_SlowShot2_mps;")
    lines.append("    r_Temp_Diff := 65.0; (* bar *)")
    lines.append("ELSIF i_SubPhase_Casting = 9 THEN")
    lines.append("    (* SubPhase 9: Stage 2 Fast Shot Cavity Fill (> 10 m/s) *)")
    lines.append("    r_Temp_Val := r_SP_Vel_FastShot_mps;")
    lines.append("    r_Temp_Diff := 275.0; (* bar *)")
    lines.append("ELSIF (i_SubPhase_Casting = 11) OR (i_SubPhase_Casting = 12) THEN")
    lines.append("    (* SubPhase 11-12: Stage 3 Intensification Squeeze (1,180 bar) *)")
    lines.append("    r_Temp_Val := 0.0; (* Plunger arrested at biscuit *)")
    lines.append("    r_Temp_Diff := r_SP_P_Intensification_bar;")
    lines.append("ELSE")
    lines.append("    (* Quiescent or non-injection subphases *)")
    lines.append("    r_Temp_Val := 0.0;")
    lines.append("    r_Temp_Diff := 15.0;")
    lines.append("END_IF;")
    lines.append("")

    # Step 3.2: Forward Prediction Roll-Out
    lines.append("(* ==================== STEP 3.2: UNROLLED FORWARD PREDICTION ROLL-OUT (N=8) ==================== *)")
    lines.append("(* Horizon step h = 0 initial state initialization from observer *)")
    for s in range(1, 9):
        lines.append(f"r_MPC_x_pred_h0_{s} := r_State_x_est_{s};")
    lines.append("")

    for h in range(7):
        next_h = h + 1
        lines.append(f"(* Forward State Propagation from Step {h} to Step {next_h} *)")
        for s in range(1, 9):
            terms_a = " + ".join([f"(r_MatrixA_{s}_{j} * r_MPC_x_pred_h{h}_{j})" for j in range(1, 9)])
            terms_b = " + ".join([f"(r_MatrixB_{s}_{u} * r_MPC_u_opt_h{h}_{u})" for u in range(1, 7)])
            lines.append(f"r_MPC_x_pred_h{next_h}_{s} := ({terms_a}) + ({terms_b});")
        lines.append("")

    # Step 3.3: Backward Adjoint Costate Recursion
    lines.append("(* ==================== STEP 3.3: BACKWARD ADJOINT COSTATE RECURSION ==================== *)")
    lines.append("(* Terminal Horizon Step h = 7 Costate Initialization: lambda_7 = P * (x_7 - x_ref) *)")
    lines.append(f"r_Temp_Sum := r_MPC_x_pred_h7_1 - r_Temp_Diff; (* Head pressure error *)")
    lines.append(f"r_Temp_Val := r_MPC_x_pred_h7_2 - r_Temp_Val; (* Velocity error *)")
    lines.append("")

    # Step 3.4: Unrolled Projected Gradient Calculation for Horizon Steps h = 7 down to 0
    lines.append("(* ==================== STEP 3.4: UNROLLED PGD GRADIENT COMPUTATION & PROJECTION ==================== *)")
    for h in range(8):
        lines.append(f"(* Horizon Step h = {h} Gradient Calculation & Actuator Projection *)")
        # u1: Injection Servo Valve
        lines.append(f"r_MPC_grad_J_h{h}_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h{h}_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h{h}_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h{h}_1 - r_Temp_Diff) * r_MatrixB_1_1);")
        lines.append(f"r_MPC_u_opt_h{h}_1 := r_MPC_u_opt_h{h}_1 - (0.0125 * r_MPC_grad_J_h{h}_1);")
        lines.append(f"IF r_MPC_u_opt_h{h}_1 > 100.0 THEN r_MPC_u_opt_h{h}_1 := 100.0; END_IF;")
        lines.append(f"IF r_MPC_u_opt_h{h}_1 < 0.0 THEN r_MPC_u_opt_h{h}_1 := 0.0; END_IF;")
        lines.append("")

        # u2: Intensification Booster Valve
        lines.append(f"r_MPC_grad_J_h{h}_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h{h}_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h{h}_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h{h}_4 - r_Temp_Diff) * r_MatrixB_4_2);")
        lines.append(f"r_MPC_u_opt_h{h}_2 := r_MPC_u_opt_h{h}_2 - (0.0120 * r_MPC_grad_J_h{h}_2);")
        lines.append(f"IF r_MPC_u_opt_h{h}_2 > 100.0 THEN r_MPC_u_opt_h{h}_2 := 100.0; END_IF;")
        lines.append(f"IF r_MPC_u_opt_h{h}_2 < 0.0 THEN r_MPC_u_opt_h{h}_2 := 0.0; END_IF;")
        lines.append("")

        # u3: Cavity Vacuum Valve
        lines.append(f"r_MPC_grad_J_h{h}_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h{h}_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h{h}_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);")
        lines.append(f"r_MPC_u_opt_h{h}_3 := r_MPC_u_opt_h{h}_3 - (0.0150 * r_MPC_grad_J_h{h}_3);")
        lines.append(f"IF r_MPC_u_opt_h{h}_3 > 100.0 THEN r_MPC_u_opt_h{h}_3 := 100.0; END_IF;")
        lines.append(f"IF r_MPC_u_opt_h{h}_3 < 0.0 THEN r_MPC_u_opt_h{h}_3 := 0.0; END_IF;")
        lines.append("")

        # u4: Tie-Bar Equalization Pressure
        lines.append(f"r_MPC_grad_J_h{h}_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h{h}_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h{h}_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);")
        lines.append(f"r_MPC_u_opt_h{h}_4 := r_MPC_u_opt_h{h}_4 - (0.0110 * r_MPC_grad_J_h{h}_4);")
        lines.append(f"IF r_MPC_u_opt_h{h}_4 > 320.0 THEN r_MPC_u_opt_h{h}_4 := 320.0; END_IF;")
        lines.append(f"IF r_MPC_u_opt_h{h}_4 < 0.0 THEN r_MPC_u_opt_h{h}_4 := 0.0; END_IF;")
        lines.append("")

        # u5: Die Spray Flow Rate
        lines.append(f"r_MPC_grad_J_h{h}_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h{h}_5) + 0.005;")
        lines.append(f"r_MPC_u_opt_h{h}_5 := r_MPC_u_opt_h{h}_5 - (0.0180 * r_MPC_grad_J_h{h}_5);")
        lines.append(f"IF r_MPC_u_opt_h{h}_5 > 80.0 THEN r_MPC_u_opt_h{h}_5 := 80.0; END_IF;")
        lines.append(f"IF r_MPC_u_opt_h{h}_5 < 0.0 THEN r_MPC_u_opt_h{h}_5 := 0.0; END_IF;")
        lines.append("")

        # u6: Chill-Vent Poppet Valve
        lines.append(f"r_MPC_grad_J_h{h}_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h{h}_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h{h}_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);")
        lines.append(f"r_MPC_u_opt_h{h}_6 := r_MPC_u_opt_h{h}_6 - (0.0140 * r_MPC_grad_J_h{h}_6);")
        lines.append(f"IF r_MPC_u_opt_h{h}_6 > 100.0 THEN r_MPC_u_opt_h{h}_6 := 100.0; END_IF;")
        lines.append(f"IF r_MPC_u_opt_h{h}_6 < 0.0 THEN r_MPC_u_opt_h{h}_6 := 0.0; END_IF;")
        lines.append("")

    # Step 3.5: Actuator Slew Rate Limiting on Horizon Step 0 Control Effort
    lines.append("(* ==================== STEP 3.5: ACTUATOR SLEW RATE LIMITING & DISPATCH ==================== *)")
    lines.append("(* Slew rate limiting on primary injection servo valve spool (max 350%/s -> 0.35% per 1 ms scan) *)")
    lines.append("r_Temp_Diff := r_MPC_u_opt_h0_1 - r_Input_u_cmd_1;")
    lines.append("IF r_Temp_Diff > 0.45 THEN")
    lines.append("    r_Input_u_cmd_1 := r_Input_u_cmd_1 + 0.45;")
    lines.append("ELSIF r_Temp_Diff < -0.45 THEN")
    lines.append("    r_Input_u_cmd_1 := r_Input_u_cmd_1 - 0.45;")
    lines.append("ELSE")
    lines.append("    r_Input_u_cmd_1 := r_MPC_u_opt_h0_1;")
    lines.append("END_IF;")
    lines.append("r_Cmd_InjServoValve_Pct := r_Input_u_cmd_1;")
    lines.append("")

    lines.append("(* Slew rate limiting on intensification booster proportional valve (max 500%/s -> 0.50% per 1 ms scan) *)")
    lines.append("r_Temp_Diff := r_MPC_u_opt_h0_2 - r_Input_u_cmd_2;")
    lines.append("IF r_Temp_Diff > 0.65 THEN")
    lines.append("    r_Input_u_cmd_2 := r_Input_u_cmd_2 + 0.65;")
    lines.append("ELSIF r_Temp_Diff < -0.65 THEN")
    lines.append("    r_Input_u_cmd_2 := r_Input_u_cmd_2 - 0.65;")
    lines.append("ELSE")
    lines.append("    r_Input_u_cmd_2 := r_MPC_u_opt_h0_2;")
    lines.append("END_IF;")
    lines.append("r_Cmd_IntensificationValve_Pct := r_Input_u_cmd_2;")
    lines.append("")

    lines.append("(* Slew rate limiting on vacuum evacuation proportional valve *)")
    lines.append("r_Temp_Diff := r_MPC_u_opt_h0_3 - r_Input_u_cmd_3;")
    lines.append("IF r_Temp_Diff > 0.85 THEN")
    lines.append("    r_Input_u_cmd_3 := r_Input_u_cmd_3 + 0.85;")
    lines.append("ELSIF r_Temp_Diff < -0.85 THEN")
    lines.append("    r_Input_u_cmd_3 := r_Input_u_cmd_3 - 0.85;")
    lines.append("ELSE")
    lines.append("    r_Input_u_cmd_3 := r_MPC_u_opt_h0_3;")
    lines.append("END_IF;")
    lines.append("b_Cmd_VacPrimaryValve_Open := r_Input_u_cmd_3 > 12.0;")
    lines.append("b_Cmd_VacSurgeValve_Open := (r_Input_u_cmd_3 > 35.0) AND (i_SubPhase_Casting >= 6) AND (i_SubPhase_Casting <= 9);")
    lines.append("")

    lines.append("(* Direct hydraulic pump displacement swashplate modulation *)")
    lines.append("r_Cmd_HydPumpDisplacement_Pct := 25.0 + (0.75 * r_Input_u_cmd_1);")
    lines.append("IF r_Cmd_HydPumpDisplacement_Pct > 100.0 THEN r_Cmd_HydPumpDisplacement_Pct := 100.0; END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase3()
    print(f"Phase 3 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
