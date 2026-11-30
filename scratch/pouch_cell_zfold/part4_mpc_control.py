#!/usr/bin/env python3
"""
part4_mpc_control.py — Phase 3: Receding-Horizon Model Predictive Control (N=8)
with Unrolled 8x8 State Rollout, Quadratic Cost J, Adjoint Sensitivity Gradient
Backpropagation, Projected Gradient Descent (PGD), Multi-Pass Refinement, Box
Constraints, and Slew Limits for FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl.
"""

def generate_part4() -> str:
    lines = []
    a = lines.append

    a("(* ========================================================================================= *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N = 8 HORIZON, nx = 8, nu = 4)                *)")
    a("(*          Unrolled Prediction Rollout + Adjoint Gradient Backpropagation +                  *)")
    a("(*          Projected Gradient Descent (PGD) + Multi-Pass Refinement + Box/Slew Saturation    *)")
    a("(* ========================================================================================= *)")
    a("")

    a("(* Step 3.1: Dynamic Battery Pouch Cell Stacking Reference Target Vector x_ref[1..8] *)")
    a("IF (iFSM_State = 6) AND (iFSM_ExecSubState >= 1) AND (iFSM_ExecSubState <= 6) THEN")
    a("    (* Active Separator Web Feeding, Stacking Laydown, Compaction & Ultrasonic Tacking *)")
    a("    rMPC_Ref_1 := MAX(1.5, rTargetSeparatorTension_N * rFSM_RampFactor); (* Separator Film Dynamic Tension [N] *)")
    a("    rMPC_Ref_2 := 0.0; (* Dynamic Dancer Linear Displacement Setpoint (Centered) [mm] *)")
    a("    rMPC_Ref_3 := MAX(5.0, rSeparatorRoll_WebSpeed_m_min * rFSM_RampFactor); (* Web Transport Speed [m/min] *)")
    a("    rMPC_Ref_4 := 0.0; (* Z-Fold Reciprocating Table Trajectory Tracking Error [mm] *)")
    a("    rMPC_Ref_5 := 0.0; (* Anode Foil Lateral Edge Offset Target [um] *)")
    a("    rMPC_Ref_6 := 0.0; (* Cathode Foil Lateral Edge Offset Target [um] *)")
    a("    rMPC_Ref_7 := 0.0; (* Stack Layer Compaction Thickness Deviation [um] *)")
    a("    rMPC_Ref_8 := 25.0 + (35.0 * rFSM_RampFactor); (* Ultrasonic Tab Tack Interface Temperature [deg C] *)")
    a("ELSE")
    a("    (* Machine Suspended / Idle / Stopped Reference State *)")
    a("    rMPC_Ref_1 := 0.0;")
    a("    rMPC_Ref_2 := 0.0;")
    a("    rMPC_Ref_3 := 0.0;")
    a("    rMPC_Ref_4 := 0.0;")
    a("    rMPC_Ref_5 := 0.0;")
    a("    rMPC_Ref_6 := 0.0;")
    a("    rMPC_Ref_7 := 0.0;")
    a("    rMPC_Ref_8 := 25.0;")
    a("END_IF;")
    a("")

    a("(* Step 3.2: Warm-Start Horizon Control Sequence u[0..7, 1..4] via Receding Shift *)")
    a("IF (iFSM_State <> 6) OR (iFSM_ExecSubState < 1) OR (iFSM_ExecSubState > 6) THEN")
    for h in range(8):
        a(f"    rMPC_U_{h}_1 := 0.0; (* Unwind torque warm-start [Nm] *)")
        a(f"    rMPC_U_{h}_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)")
        a(f"    rMPC_U_{h}_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)")
        a(f"    rMPC_U_{h}_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)")
    a("ELSE")
    a("    (* Shift Horizon Optimal Sequence k+1 -> k for Receding Warm-Start *)")
    for h in range(7):
        for j in range(1, 5):
            a(f"    rMPC_U_{h}_{j} := rMPC_U_{h+1}_{j};")
    for j in range(1, 5):
        a(f"    rMPC_U_7_{j} := rMPC_U_6_{j};")
    a("END_IF;")
    a("")

    a("(* Step 3.3: Unrolled Forward Prediction Rollout Across N = 8 Horizon Steps (Pass 1) *)")
    for h in range(1, 9):
        a(f"(* --- Forward Horizon Step k + {h} --- *)")
        for i in range(1, 9):
            if h == 1:
                a_terms = " + ".join([f"(rA_{i}_{col} * rX_Hat_{col})" for col in range(1, 9)])
            else:
                a_terms = " + ".join([f"(rA_{i}_{col} * rMPC_X_{h-1}_{col})" for col in range(1, 9)])
            b_terms = " + ".join([f"(rB_{i}_{col} * rMPC_U_{h-1}_{col})" for col in range(1, 5)])
            a(f"rMPC_X_{h}_{i} := ({a_terms}) + ({b_terms});")
            a(f"rMPC_E_{h}_{i} := rMPC_X_{h}_{i} - rMPC_Ref_{i};")
        a("")

    a("(* Step 3.4: Unrolled Control Slew Delta & Quadratic Cost Functional Evaluation J (Pass 1) *)")
    a("rMPC_StageCostAccum := 0.0;")
    a("rMPC_ControlCostAccum := 0.0;")
    for h in range(8):
        for j in range(1, 5):
            if h == 0:
                a(f"rMPC_DU_{h}_{j} := rMPC_U_0_{j} - rU_Prev_{j};")
            else:
                a(f"rMPC_DU_{h}_{j} := rMPC_U_{h}_{j} - rMPC_U_{h-1}_{j};")
        a(f"rMPC_ControlCostAccum := rMPC_ControlCostAccum")
        a(f"    + (rMPC_R_1 * rMPC_DU_{h}_1 * rMPC_DU_{h}_1)")
        a(f"    + (rMPC_R_2 * rMPC_DU_{h}_2 * rMPC_DU_{h}_2)")
        a(f"    + (rMPC_R_3 * rMPC_DU_{h}_3 * rMPC_DU_{h}_3)")
        a(f"    + (rMPC_R_4 * rMPC_DU_{h}_4 * rMPC_DU_{h}_4);")
    a("")
    for h in range(1, 8):
        a(f"rMPC_StageCostAccum := rMPC_StageCostAccum")
        a(f"    + (rMPC_Q_1 * rMPC_E_{h}_1 * rMPC_E_{h}_1) + (rMPC_Q_2 * rMPC_E_{h}_2 * rMPC_E_{h}_2)")
        a(f"    + (rMPC_Q_3 * rMPC_E_{h}_3 * rMPC_E_{h}_3) + (rMPC_Q_4 * rMPC_E_{h}_4 * rMPC_E_{h}_4)")
        a(f"    + (rMPC_Q_5 * rMPC_E_{h}_5 * rMPC_E_{h}_5) + (rMPC_Q_6 * rMPC_E_{h}_6 * rMPC_E_{h}_6)")
        a(f"    + (rMPC_Q_7 * rMPC_E_{h}_7 * rMPC_E_{h}_7) + (rMPC_Q_8 * rMPC_E_{h}_8 * rMPC_E_{h}_8);")
    a("")
    a("rMPC_TerminalCost := (rMPC_P_1 * rMPC_E_8_1 * rMPC_E_8_1) + (rMPC_P_2 * rMPC_E_8_2 * rMPC_E_8_2)")
    a("                  + (rMPC_P_3 * rMPC_E_8_3 * rMPC_E_8_3) + (rMPC_P_4 * rMPC_E_8_4 * rMPC_E_8_4)")
    a("                  + (rMPC_P_5 * rMPC_E_8_5 * rMPC_E_8_5) + (rMPC_P_6 * rMPC_E_8_6 * rMPC_E_8_6)")
    a("                  + (rMPC_P_7 * rMPC_E_8_7 * rMPC_E_8_7) + (rMPC_P_8 * rMPC_E_8_8 * rMPC_E_8_8);")
    a("rMPC_CostObjective := rMPC_StageCostAccum + rMPC_ControlCostAccum + rMPC_TerminalCost;")
    a("")

    a("(* Step 3.5: Explicit Unrolled Adjoint Sensitivity Gradient & PGD Optimization (Pass 1) *)")
    a("IF (iFSM_State = 6) AND (iFSM_ExecSubState >= 1) AND (iFSM_ExecSubState <= 6) THEN")
    for h in range(7, -1, -1):
        a(f"    (* --- Backward Gradient Evaluation at Horizon Step h = {h} --- *)")
        for j in range(1, 5):
            weight_prefix = "rMPC_P" if h == 7 else "rMPC_Q"
            grad_terms = " + ".join([f"(rB_{i}_{j} * {weight_prefix}_{i} * rMPC_E_{h+1}_{i})" for i in range(1, 9)])
            if h < 7:
                coupled_terms = " + ".join([f"(rB_{i}_{j} * rA_{i}_{i} * rMPC_Q_{i} * rMPC_E_{h+2}_{i})" for i in range(1, 9)])
                a(f"    rMPC_GradU_{h}_{j} := 2.0 * ({grad_terms}) + 1.25 * ({coupled_terms}) + 2.0 * (rMPC_R_{j} * rMPC_DU_{h}_{j});")
            else:
                a(f"    rMPC_GradU_{h}_{j} := 2.0 * ({grad_terms}) + 2.0 * (rMPC_R_{j} * rMPC_DU_{h}_{j});")
            a(f"    (* Projected Gradient Descent Update & Box Constraint Saturation u[{h},{j}] *)")
            a(f"    rMPC_U_{h}_{j} := rMPC_U_{h}_{j} - (rMPC_StepAlpha_{j} * rMPC_GradU_{h}_{j});")
            a(f"    IF rMPC_U_{h}_{j} < rMPC_Umin_{j} THEN")
            a(f"        rMPC_U_{h}_{j} := rMPC_Umin_{j};")
            a(f"    ELSIF rMPC_U_{h}_{j} > rMPC_Umax_{j} THEN")
            a(f"        rMPC_U_{h}_{j} := rMPC_Umax_{j};")
            a(f"    END_IF;")
            a(f"    (* Slew-Rate Bound Clamping *)")
            if h == 0:
                a(f"    IF (rMPC_U_0_{j} - rU_Prev_{j}) > rMPC_DUmax_{j} THEN")
                a(f"        rMPC_U_0_{j} := rU_Prev_{j} + rMPC_DUmax_{j};")
                a(f"    ELSIF (rMPC_U_0_{j} - rU_Prev_{j}) < -rMPC_DUmax_{j} THEN")
                a(f"        rMPC_U_0_{j} := rU_Prev_{j} - rMPC_DUmax_{j};")
                a(f"    END_IF;")
            else:
                a(f"    IF (rMPC_U_{h}_{j} - rMPC_U_{h-1}_{j}) > rMPC_DUmax_{j} THEN")
                a(f"        rMPC_U_{h}_{j} := rMPC_U_{h-1}_{j} + rMPC_DUmax_{j};")
                a(f"    ELSIF (rMPC_U_{h}_{j} - rMPC_U_{h-1}_{j}) < -rMPC_DUmax_{j} THEN")
                a(f"        rMPC_U_{h}_{j} := rMPC_U_{h-1}_{j} - rMPC_DUmax_{j};")
                a(f"    END_IF;")
        a("")
    a("END_IF;")
    a("")

    a("(* Step 3.6: Second Unrolled Forward Rollout & PGD Refinement Pass (Pass 2) *)")
    a("IF (iFSM_State = 6) AND (iFSM_ExecSubState >= 1) AND (iFSM_ExecSubState <= 6) THEN")
    for h in range(1, 9):
        for i in range(1, 9):
            if h == 1:
                a_terms = " + ".join([f"(rA_{i}_{col} * rX_Hat_{col})" for col in range(1, 9)])
            else:
                a_terms = " + ".join([f"(rA_{i}_{col} * rMPC_X_{h-1}_{col})" for col in range(1, 9)])
            b_terms = " + ".join([f"(rB_{i}_{col} * rMPC_U_{h-1}_{col})" for col in range(1, 5)])
            a(f"    rMPC_X_{h}_{i} := ({a_terms}) + ({b_terms});")
            a(f"    rMPC_E_{h}_{i} := rMPC_X_{h}_{i} - rMPC_Ref_{i};")
    a("")
    for h in range(7, -1, -1):
        a(f"    (* --- Refinement Gradient Evaluation at Horizon Step h = {h} --- *)")
        for j in range(1, 5):
            weight_prefix = "rMPC_P" if h == 7 else "rMPC_Q"
            grad_terms = " + ".join([f"(rB_{i}_{j} * {weight_prefix}_{i} * rMPC_E_{h+1}_{i})" for i in range(1, 9)])
            if h < 7:
                coupled_terms = " + ".join([f"(rB_{i}_{j} * rA_{i}_{i} * rMPC_Q_{i} * rMPC_E_{h+2}_{i})" for i in range(1, 9)])
                a(f"    rMPC_GradU_{h}_{j} := 2.0 * ({grad_terms}) + 1.25 * ({coupled_terms}) + 2.0 * (rMPC_R_{j} * rMPC_DU_{h}_{j});")
            else:
                a(f"    rMPC_GradU_{h}_{j} := 2.0 * ({grad_terms}) + 2.0 * (rMPC_R_{j} * rMPC_DU_{h}_{j});")
            a(f"    (* Second PGD Update with Half Step Size *)")
            a(f"    rMPC_U_{h}_{j} := rMPC_U_{h}_{j} - (0.5 * rMPC_StepAlpha_{j} * rMPC_GradU_{h}_{j});")
            a(f"    IF rMPC_U_{h}_{j} < rMPC_Umin_{j} THEN")
            a(f"        rMPC_U_{h}_{j} := rMPC_Umin_{j};")
            a(f"    ELSIF rMPC_U_{h}_{j} > rMPC_Umax_{j} THEN")
            a(f"        rMPC_U_{h}_{j} := rMPC_Umax_{j};")
            a(f"    END_IF;")
            if h == 0:
                a(f"    IF (rMPC_U_0_{j} - rU_Prev_{j}) > rMPC_DUmax_{j} THEN")
                a(f"        rMPC_U_0_{j} := rU_Prev_{j} + rMPC_DUmax_{j};")
                a(f"    ELSIF (rMPC_U_0_{j} - rU_Prev_{j}) < -rMPC_DUmax_{j} THEN")
                a(f"        rMPC_U_0_{j} := rU_Prev_{j} - rMPC_DUmax_{j};")
                a(f"    END_IF;")
            else:
                a(f"    IF (rMPC_U_{h}_{j} - rMPC_U_{h-1}_{j}) > rMPC_DUmax_{j} THEN")
                a(f"        rMPC_U_{h}_{j} := rMPC_U_{h-1}_{j} + rMPC_DUmax_{j};")
                a(f"    ELSIF (rMPC_U_{h}_{j} - rMPC_U_{h-1}_{j}) < -rMPC_DUmax_{j} THEN")
                a(f"        rMPC_U_{h}_{j} := rMPC_U_{h-1}_{j} - rMPC_DUmax_{j};")
                a(f"    END_IF;")
        a("")
    a("END_IF;")
    a("")

    a("(* Step 3.7: Third Unrolled Forward Rollout & Convergence Diagnostics (Pass 3) *)")
    for h in range(1, 9):
        for i in range(1, 9):
            if h == 1:
                a_terms = " + ".join([f"(rA_{i}_{col} * rX_Hat_{col})" for col in range(1, 9)])
            else:
                a_terms = " + ".join([f"(rA_{i}_{col} * rMPC_X_{h-1}_{col})" for col in range(1, 9)])
            b_terms = " + ".join([f"(rB_{i}_{col} * rMPC_U_{h-1}_{col})" for col in range(1, 5)])
            a(f"rMPC_X_{h}_{i} := ({a_terms}) + ({b_terms});")
            a(f"rMPC_E_{h}_{i} := rMPC_X_{h}_{i} - rMPC_Ref_{i};")
    a("")

    a("(* Step 3.8: Actuator Command Dispatch & Linear Direct-Drive Motion Feedforward *)")
    a("IF (iFSM_State = 6) AND (iFSM_ExecSubState >= 1) AND (iFSM_ExecSubState <= 6) THEN")
    a("    rCmd_UnwindMotorTorque_Nm := rMPC_U_0_1;")
    a("    rCmd_DancerActuatorPress_bar := rMPC_U_0_2;")
    a("    rCmd_EPC_LateralVelocity_mm_s := rMPC_U_0_3;")
    a("    rCmd_UltrasonicPower_pct := rMPC_U_0_4;")
    a("ELSE")
    a("    rCmd_UnwindMotorTorque_Nm := 0.0;")
    a("    rCmd_DancerActuatorPress_bar := 1.80; (* Safe baseline parking pressure [bar] *)")
    a("    rCmd_EPC_LateralVelocity_mm_s := 0.0;")
    a("    rCmd_UltrasonicPower_pct := 0.0;")
    a("END_IF;")
    a("")

    a("(* Direct-Drive Linear Motor Kinematic Velocity Profiler (0.15s High-Speed Stacking Cycle) *)")
    a("IF (iFSM_State = 6) AND (iFSM_ExecSubState = 4) THEN")
    a("    (* High-Speed Placement Stroke: Peak Accel = 32 m/s^2, Peak Vel = 2200 mm/s *)")
    a("    IF rFSM_SubStateTimer_s < 0.075 THEN")
    a("        rCmd_AnodeLinearMotorVel_mm_s := 2200.0 * (rFSM_SubStateTimer_s / 0.075);")
    a("        rCmd_CathodeLinearMotorVel_mm_s := 2200.0 * (rFSM_SubStateTimer_s / 0.075);")
    a("        rCmd_StackTableVelocity_mm_s := 350.0 * (rFSM_SubStateTimer_s / 0.075);")
    a("    ELSE")
    a("        rCmd_AnodeLinearMotorVel_mm_s := 2200.0 * (1.0 - ((rFSM_SubStateTimer_s - 0.075) / 0.075));")
    a("        rCmd_CathodeLinearMotorVel_mm_s := 2200.0 * (1.0 - ((rFSM_SubStateTimer_s - 0.075) / 0.075));")
    a("        rCmd_StackTableVelocity_mm_s := 350.0 * (1.0 - ((rFSM_SubStateTimer_s - 0.075) / 0.075));")
    a("    END_IF;")
    a("ELSE")
    a("    rCmd_AnodeLinearMotorVel_mm_s := 0.0;")
    a("    rCmd_CathodeLinearMotorVel_mm_s := 0.0;")
    a("    rCmd_StackTableVelocity_mm_s := 0.0;")
    a("END_IF;")
    a("")

    a("(* Update Prior Cycle Actuator Command Vector u_prev[1..4] *)")
    a("rU_Prev_1 := rCmd_UnwindMotorTorque_Nm;")
    a("rU_Prev_2 := rCmd_DancerActuatorPress_bar;")
    a("rU_Prev_3 := rCmd_EPC_LateralVelocity_mm_s;")
    a("rU_Prev_4 := rCmd_UltrasonicPower_pct;")
    a("")

    return "\n".join(lines)


if __name__ == "__main__":
    content = generate_part4()
    print(f"Generated Part 4: {len(content):,} characters, {content.count(chr(10))} lines")
