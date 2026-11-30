#!/usr/bin/env python3
"""
part4_mpc_control.py — Phase 3: Receding-Horizon Model Predictive Control (N=8)
with Unrolled 8x8 State Rollout, Quadratic Cost J, Adjoint Sensitivity Gradient
Backpropagation, Projected Gradient Descent (PGD), Box Constraints, and Slew Limits.
"""

def generate_part4() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N = 8 HORIZON, nx = 8, nu = 4)  *)")
    a("(*          Unrolled Prediction Rollout + Adjoint Gradient Backpropagation +    *)")
    a("(*          Projected Gradient Descent (PGD) + Box & Slew-Rate Saturation       *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* Step 3.1: Dynamic CTP Busbar Weld Trajectory Target Reference Vector x_ref[1..8] *)")
    a("IF (iFSM_State = 6) AND ((iFSM_ExecSubState = 4) OR (iFSM_ExecSubState = 5) OR (iFSM_ExecSubState = 6)) THEN")
    a("    (* Active Laser Keyhole Ignition / Steady Seam / Crater-Fill Ramp *)")
    a("    rMPC_Ref_1 := MAX(200.0, rTargetKeyholeDepth_um * rFSM_RampFactor); (* Target keyhole depth [um] *)")
    a("    rMPC_Ref_2 := 25.0 + (MAX(600.0, rTargetMeltTemp_degC) - 25.0) * rFSM_RampFactor; (* Target melt temp [deg C] *)")
    a("    rMPC_Ref_3 := 38.0 * rFSM_RampFactor; (* Target absorbed core energy density [J/mm^2] *)")
    a("    rMPC_Ref_4 := 25.0 + 410.0 * rFSM_RampFactor; (* Target ring preheat field [deg C] *)")
    a("    rMPC_Ref_5 := 6.5 * rFSM_RampFactor; (* Nominal acceptable plasma plume attenuation [%] *)")
    a("    rMPC_Ref_6 := 12.0; (* Desired post-clamp busbar-terminal air gap [um] *)")
    a("    rMPC_Ref_7 := MAX(0.8, rTargetClampForce_kN); (* Target terminal clamp force [kN] *)")
    a("    rMPC_Ref_8 := 0.0; (* Target thermal lensing Z-focus drift [um] *)")
    a("ELSE")
    a("    (* Non-Welding / Positioning / Idle Reference *)")
    a("    rMPC_Ref_1 := 0.0;")
    a("    rMPC_Ref_2 := 25.0;")
    a("    rMPC_Ref_3 := 0.0;")
    a("    rMPC_Ref_4 := 25.0;")
    a("    rMPC_Ref_5 := 0.0;")
    a("    rMPC_Ref_6 := 15.0;")
    a("    IF bCmdClamp_EngageSolenoid THEN")
    a("        rMPC_Ref_7 := MAX(0.8, rTargetClampForce_kN);")
    a("    ELSE")
    a("        rMPC_Ref_7 := 0.0;")
    a("    END_IF;")
    a("    rMPC_Ref_8 := 0.0;")
    a("END_IF;")
    a("")
    a("(* Step 3.2: Warm-Start Horizon Control Sequence u[0..7, 1..4] via Receding Shift *)")
    a("IF (iFSM_State <> 6) OR (iFSM_ExecSubState < 4) OR (iFSM_ExecSubState > 6) THEN")
    for h in range(8):
        a(f"    rMPC_U_{h}_1 := 0.0; (* Core power warm-start [kW] *)")
        a(f"    rMPC_U_{h}_2 := 0.0; (* Ring power warm-start [kW] *)")
        a(f"    rMPC_U_{h}_3 := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s)); (* Scan vel [mm/s] *)")
        a(f"    IF bCmdClamp_EngageSolenoid THEN")
        a(f"        rMPC_U_{h}_4 := 5.50; (* Nominal clamping pressure [bar] *)")
        a(f"    ELSE")
        a(f"        rMPC_U_{h}_4 := 0.0;")
        a(f"    END_IF;")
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
                a_terms = " + ".join([f"(rA_{i}_{col} * rX_State_{col})" for col in range(1, 9)])
            else:
                a_terms = " + ".join([f"(rA_{i}_{col} * rMPC_X_{h-1}_{col})" for col in range(1, 9)])
            b_terms = " + ".join([f"(rB_{i}_{col} * rMPC_U_{h-1}_{col})" for col in range(1, 5)])
            a(f"rMPC_X_{h}_{i} := ({a_terms}) + ({b_terms});")
            a(f"rMPC_E_{h}_{i} := rMPC_X_{h}_{i} - rMPC_Ref_{i};")
        a("")

    a("(* Step 3.4: Unrolled Control Slew Delta & Quadratic Cost Functional Evaluation J *)")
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

    a("(* Step 3.5: Explicit Unrolled Adjoint Sensitivity Gradient & PGD Optimization *)")
    a("IF (iFSM_State = 6) AND ((iFSM_ExecSubState = 4) OR (iFSM_ExecSubState = 5) OR (iFSM_ExecSubState = 6)) THEN")
    for h in range(7, -1, -1):
        a(f"    (* --- Backward Gradient Evaluation at Horizon Step h = {h} --- *)")
        for j in range(1, 5):
            # Explicit gradient: 2 * sum_i (B[i,j] * Q_or_P[i] * E[h+1, i]) + 2 * R[j] * DU[h,j]
            weight_prefix = "rMPC_P" if h == 7 else "rMPC_Q"
            grad_terms = " + ".join([f"(rB_{i}_{j} * {weight_prefix}_{i} * rMPC_E_{h+1}_{i})" for i in range(1, 9)])
            # Include 1-step downstream A-coupled adjoint propagation for h < 7
            if h < 7:
                coupled_terms = " + ".join([f"(rB_{i}_{j} * rA_{i}_{i} * rMPC_Q_{i} * rMPC_E_{h+2}_{i})" for i in range(1, 9)])
                a(f"    rMPC_GradU_{h}_{j} := 2.0 * ({grad_terms}) + 1.2 * ({coupled_terms}) + 2.0 * (rMPC_R_{j} * rMPC_DU_{h}_{j});")
            else:
                a(f"    rMPC_GradU_{h}_{j} := 2.0 * ({grad_terms}) + 2.0 * (rMPC_R_{j} * rMPC_DU_{h}_{j});")
            a(f"    (* Projected Gradient Descent Update & Box Constraint Projection u[{h},{j}] *)")
            a(f"    rMPC_U_{h}_{j} := rMPC_U_{h}_{j} - (rMPC_StepAlpha_{j} * rMPC_GradU_{h}_{j});")
            a(f"    IF rMPC_U_{h}_{j} < rMPC_Umin_{j} THEN")
            a(f"        rMPC_U_{h}_{j} := rMPC_Umin_{j};")
            a(f"    ELSIF rMPC_U_{h}_{j} > rMPC_Umax_{j} THEN")
            a(f"        rMPC_U_{h}_{j} := rMPC_Umax_{j};")
            a(f"    END_IF;")
        a("")
    a("    (* --- Second Unrolled Forward Rollout & PGD Refinement Pass (Pass 2) --- *)")
    for h in range(1, 9):
        for i in range(1, 9):
            if h == 1:
                a_terms = " + ".join([f"(rA_{i}_{col} * rX_State_{col})" for col in range(1, 9)])
            else:
                a_terms = " + ".join([f"(rA_{i}_{col} * rMPC_X_{h-1}_{col})" for col in range(1, 9)])
            b_terms = " + ".join([f"(rB_{i}_{col} * rMPC_U_{h-1}_{col})" for col in range(1, 5)])
            a(f"    rMPC_X_{h}_{i} := ({a_terms}) + ({b_terms});")
            a(f"    rMPC_E_{h}_{i} := rMPC_X_{h}_{i} - rMPC_Ref_{i};")
    a("")
    for h in range(7, -1, -1):
        for j in range(1, 5):
            if h == 0:
                a(f"    rMPC_DU_0_{j} := rMPC_U_0_{j} - rU_Prev_{j};")
            else:
                a(f"    rMPC_DU_{h}_{j} := rMPC_U_{h}_{j} - rMPC_U_{h-1}_{j};")
            weight_prefix = "rMPC_P" if h == 7 else "rMPC_Q"
            grad_terms = " + ".join([f"(rB_{i}_{j} * {weight_prefix}_{i} * rMPC_E_{h+1}_{i})" for i in range(1, 9)])
            a(f"    rMPC_GradU_{h}_{j} := 2.0 * ({grad_terms}) + 2.0 * (rMPC_R_{j} * rMPC_DU_{h}_{j});")
            a(f"    rMPC_U_{h}_{j} := rMPC_U_{h}_{j} - (0.65 * rMPC_StepAlpha_{j} * rMPC_GradU_{h}_{j});")
            a(f"    IF rMPC_U_{h}_{j} < rMPC_Umin_{j} THEN")
            a(f"        rMPC_U_{h}_{j} := rMPC_Umin_{j};")
            a(f"    ELSIF rMPC_U_{h}_{j} > rMPC_Umax_{j} THEN")
            a(f"        rMPC_U_{h}_{j} := rMPC_Umax_{j};")
            a(f"    END_IF;")
    a("END_IF;")
    a("")

    a("(* Step 3.6: Actuator Slew-Rate Limiting & Gap-Adaptive Feedforward Compensation *)")
    a("IF (iFSM_State = 6) AND ((iFSM_ExecSubState = 4) OR (iFSM_ExecSubState = 5) OR (iFSM_ExecSubState = 6)) THEN")
    a("    (* Apply Ramping Factor & Air-Gap Feedforward Boost on Core Power *)")
    a("    rTempAccumA := (rMPC_U_0_1 * rFSM_RampFactor) + MIN(0.45, MAX(0.0, (rX_State_6 - 15.0) * 0.0045));")
    a("    IF (rTempAccumA - rMPC_ActiveCmdCore_kW) > rMPC_SlewMax_1 THEN")
    a("        rMPC_ActiveCmdCore_kW := rMPC_ActiveCmdCore_kW + rMPC_SlewMax_1;")
    a("    ELSIF (rTempAccumA - rMPC_ActiveCmdCore_kW) < -rMPC_SlewMax_1 THEN")
    a("        rMPC_ActiveCmdCore_kW := rMPC_ActiveCmdCore_kW - rMPC_SlewMax_1;")
    a("    ELSE")
    a("        rMPC_ActiveCmdCore_kW := rTempAccumA;")
    a("    END_IF;")
    a("    rMPC_ActiveCmdCore_kW := MAX(0.0, MIN(rMPC_Umax_1, rMPC_ActiveCmdCore_kW));")
    a("")
    a("    (* Slew-Limit Ring Beam Pre-Heat Power *)")
    a("    rTempAccumB := rMPC_U_0_2 * rFSM_RampFactor;")
    a("    IF (rTempAccumB - rMPC_ActiveCmdRing_kW) > rMPC_SlewMax_2 THEN")
    a("        rMPC_ActiveCmdRing_kW := rMPC_ActiveCmdRing_kW + rMPC_SlewMax_2;")
    a("    ELSIF (rTempAccumB - rMPC_ActiveCmdRing_kW) < -rMPC_SlewMax_2 THEN")
    a("        rMPC_ActiveCmdRing_kW := rMPC_ActiveCmdRing_kW - rMPC_SlewMax_2;")
    a("    ELSE")
    a("        rMPC_ActiveCmdRing_kW := rTempAccumB;")
    a("    END_IF;")
    a("    rMPC_ActiveCmdRing_kW := MAX(0.0, MIN(rMPC_Umax_2, rMPC_ActiveCmdRing_kW));")
    a("")
    a("    (* Slew-Limit Galvanometer Travel Velocity *)")
    a("    IF (rMPC_U_0_3 - rMPC_ActiveCmdVel_mm_s) > rMPC_SlewMax_3 THEN")
    a("        rMPC_ActiveCmdVel_mm_s := rMPC_ActiveCmdVel_mm_s + rMPC_SlewMax_3;")
    a("    ELSIF (rMPC_U_0_3 - rMPC_ActiveCmdVel_mm_s) < -rMPC_SlewMax_3 THEN")
    a("        rMPC_ActiveCmdVel_mm_s := rMPC_ActiveCmdVel_mm_s - rMPC_SlewMax_3;")
    a("    ELSE")
    a("        rMPC_ActiveCmdVel_mm_s := rMPC_U_0_3;")
    a("    END_IF;")
    a("    rMPC_ActiveCmdVel_mm_s := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rMPC_ActiveCmdVel_mm_s));")
    a("")
    a("    (* Slew-Limit Pneumatic Clamping Pressure *)")
    a("    IF (rMPC_U_0_4 - rMPC_ActiveCmdPress_bar) > rMPC_SlewMax_4 THEN")
    a("        rMPC_ActiveCmdPress_bar := rMPC_ActiveCmdPress_bar + rMPC_SlewMax_4;")
    a("    ELSIF (rMPC_U_0_4 - rMPC_ActiveCmdPress_bar) < -rMPC_SlewMax_4 THEN")
    a("        rMPC_ActiveCmdPress_bar := rMPC_ActiveCmdPress_bar - rMPC_SlewMax_4;")
    a("    ELSE")
    a("        rMPC_ActiveCmdPress_bar := rMPC_U_0_4;")
    a("    END_IF;")
    a("    rMPC_ActiveCmdPress_bar := MAX(rMPC_Umin_4, MIN(rMPC_Umax_4, rMPC_ActiveCmdPress_bar));")
    a("ELSE")
    a("    (* Bumpless Zero-Power Tracking Outside Active Laser Welding Stages *)")
    a("    rMPC_ActiveCmdCore_kW := MAX(0.0, rMPC_ActiveCmdCore_kW - (2.0 * rMPC_SlewMax_1));")
    a("    rMPC_ActiveCmdRing_kW := MAX(0.0, rMPC_ActiveCmdRing_kW - (2.0 * rMPC_SlewMax_2));")
    a("    rMPC_ActiveCmdVel_mm_s := MAX(rMPC_Umin_3, MIN(rMPC_Umax_3, rNominalScanVel_mm_s));")
    a("    IF bCmdClamp_EngageSolenoid THEN")
    a("        rMPC_ActiveCmdPress_bar := 5.50;")
    a("    ELSE")
    a("        rMPC_ActiveCmdPress_bar := 0.0;")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("rU_Prev_1 := rMPC_ActiveCmdCore_kW;")
    a("rU_Prev_2 := rMPC_ActiveCmdRing_kW;")
    a("rU_Prev_3 := rMPC_ActiveCmdVel_mm_s;")
    a("rU_Prev_4 := rMPC_ActiveCmdPress_bar;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part4()
    print(f"Part 4 length: {len(s):,} chars")
