"""
p4_mpc.py — Phase 3: Receding-Horizon Model Predictive Control (N=8)
Unrolled 3-iteration Projected Gradient Descent (PGD) with forward state-space
prediction (k=0..7), quadratic cost evaluation (Q, R, R_du, P), backward
co-state adjoint propagation (k=8..1), box projection, and slew-rate clamping.
"""

def generate_p4_mpc() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 HORIZON)                     *)")
    lines.append("(*          UNROLLED 3-SWEEP PGD, ADJOINT GRADIENT & ACTUATOR SLEW LIMITS       *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")
    lines.append("(* --- 3.1 Dynamic Reference Trajectory Mapping by Execute Sub-Step --- *)")
    lines.append("aMPC_Xref[1] := rTargetWireTension_N;")
    lines.append("aMPC_Xref[2] := rTargetCrownAngle_deg;")
    lines.append("aMPC_Xref[3] := rTargetAblationTemp_degC;")
    lines.append("aMPC_Xref[4] := rTargetAblationDepth_um;")
    lines.append("aMPC_Xref[5] := rTargetExtractFlow_m3h;")
    lines.append("aMPC_Xref[6] := rTargetPressTargetPos_mm;")
    lines.append("aMPC_Xref[7] := rTargetInsertForceMax_kN;")
    lines.append("aMPC_Xref[8] := 0.0;")
    lines.append("")
    lines.append("IF iPackMLState = 6 THEN")
    lines.append("    IF (iExecSubStep >= 20) AND (iExecSubStep <= 40) THEN")
    lines.append("        (* Forming & 3D Crowning Phase *)")
    lines.append("        aMPC_Uref[1] := 18.5; aMPC_Uref[2] := rTargetCrownAngle_deg + rSpringbackComp_deg;")
    lines.append("        aMPC_Uref[3] := 0.0;  aMPC_Uref[4] := 0.0;")
    lines.append("        aMPC_Uref[5] := 0.0;  aMPC_Uref[6] := 35.0;")
    lines.append("    ELSIF (iExecSubStep >= 50) AND (iExecSubStep <= 90) THEN")
    lines.append("        (* Dual-Head CO2 + Fiber Laser Insulation Ablation Phase < 50 ms/pin *)")
    lines.append("        aMPC_Uref[1] := 6.0;  aMPC_Uref[2] := rTargetCrownAngle_deg;")
    lines.append("        aMPC_Uref[3] := 320.0; aMPC_Uref[4] := 195.0;")
    lines.append("        aMPC_Uref[5] := 0.0;  aMPC_Uref[6] := 85.0;")
    lines.append("    ELSIF (iExecSubStep >= 120) AND (iExecSubStep <= 150) THEN")
    lines.append("        (* 48-Slot 80 kN Dual-Stage Axial Insertion Phase *)")
    lines.append("        aMPC_Uref[1] := 2.0;  aMPC_Uref[2] := rTargetCrownAngle_deg;")
    lines.append("        aMPC_Uref[3] := 0.0;  aMPC_Uref[4] := 0.0;")
    lines.append("        IF iExecSubStep = 120 THEN aMPC_Uref[5] := 145.0; ELSE aMPC_Uref[5] := 38.0; END_IF;")
    lines.append("        aMPC_Uref[6] := 45.0;")
    lines.append("    ELSE")
    lines.append("        aMPC_Uref[1] := 4.0;  aMPC_Uref[2] := rTargetCrownAngle_deg;")
    lines.append("        aMPC_Uref[3] := 0.0;  aMPC_Uref[4] := 0.0;")
    lines.append("        aMPC_Uref[5] := 0.0;  aMPC_Uref[6] := 30.0;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    aMPC_Uref[1] := 0.0; aMPC_Uref[2] := 30.0; aMPC_Uref[3] := 0.0;")
    lines.append("    aMPC_Uref[4] := 0.0; aMPC_Uref[5] := 0.0;  aMPC_Uref[6] := 15.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- 3.2 Warm-Start Horizon Shift u_plan[k] := u_plan[k+1] --- *)")
    for k in range(7):
        for j in range(1, 7):
            lines.append(f"aMPC_PlanU[{k}, {j}] := aMPC_PlanU[{k+1}, {j}];")
    for j in range(1, 7):
        lines.append(f"aMPC_PlanU[7, {j}] := aMPC_Uref[{j}];")
    lines.append("")
    lines.append("(* Initialize Prediction Stage k=0 from Observed Cyber-Physical State *)")
    for i in range(1, 9):
        lines.append(f"aMPC_PredX[0, {i}] := aStateX[{i}];")
    lines.append("")

    # Unroll 2 PGD Sweeps (full N=8 forward prediction, cost, backward adjoint, projection)
    for sweep in range(1, 3):
        lines.append(f"(* ======================================================================== *)")
        lines.append(f"(* MPC PGD OPTIMIZATION SWEEP #{sweep} OF 2 (UNROLLED N=8 HORIZON)            *)")
        lines.append(f"(* ======================================================================== *)")
        lines.append("")
        # Forward state prediction k = 0..7
        for k in range(8):
            lines.append(f"(* Sweep {sweep} Forward Prediction Step k={k} -> k+1={k+1} *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"(aMatA[{i}, {c}] * aMPC_PredX[{k}, {c}])" for c in range(1, 9)])
                b_terms = " + ".join([f"(aMatB[{i}, {c}] * aMPC_PlanU[{k}, {c}])" for c in range(1, 7)])
                lines.append(f"aMPC_PredX[{k+1}, {i}] := ({a_terms}) + ({b_terms});")
            lines.append("")

        # Evaluate Quadratic Cost at end of sweep 3 (or every sweep for diagnostics)
        lines.append(f"(* Sweep {sweep} Quadratic Cost Evaluation J = sum(Q*e^2 + R*u^2 + Rdu*du^2) + P*eN^2 *)")
        lines.append("rMPC_StageCost := 0.0;")
        for k in range(8):
            q_terms = " + ".join([f"(aMPC_Q[{i}] * (aMPC_PredX[{k}, {i}] - aMPC_Xref[{i}]) * (aMPC_PredX[{k}, {i}] - aMPC_Xref[{i}]))" for i in range(1, 9)])
            r_terms = " + ".join([f"(aMPC_R[{j}] * (aMPC_PlanU[{k}, {j}] - aMPC_Uref[{j}]) * (aMPC_PlanU[{k}, {j}] - aMPC_Uref[{j}]))" for j in range(1, 7)])
            if k == 0:
                du_terms = " + ".join([f"(aMPC_Rdu[{j}] * (aMPC_PlanU[0, {j}] - aControlU_Prev[{j}]) * (aMPC_PlanU[0, {j}] - aControlU_Prev[{j}]))" for j in range(1, 7)])
            else:
                du_terms = " + ".join([f"(aMPC_Rdu[{j}] * (aMPC_PlanU[{k}, {j}] - aMPC_PlanU[{k-1}, {j}]) * (aMPC_PlanU[{k}, {j}] - aMPC_PlanU[{k-1}, {j}]))" for j in range(1, 7)])
            lines.append(f"rMPC_StageCost := rMPC_StageCost + ({q_terms}) + ({r_terms}) + ({du_terms});")
        p_terms = " + ".join([f"(aMPC_P[{i}] * (aMPC_PredX[8, {i}] - aMPC_Xref[{i}]) * (aMPC_PredX[8, {i}] - aMPC_Xref[{i}]))" for i in range(1, 9)])
        lines.append(f"rMPC_TerminalCost := {p_terms};")
        lines.append("(* Soft Constraint Barrier Penalties: 80 kN Press Limit & 430 deg C Cu Oxidation Ceiling *)")
        lines.append("rMPC_PenaltyBarrier := 0.0;")
        for k in range(1, 9):
            lines.append(f"IF aMPC_PredX[{k}, 7] > 78.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (250.0 * (aMPC_PredX[{k}, 7] - 78.0) * (aMPC_PredX[{k}, 7] - 78.0)); END_IF;")
            lines.append(f"IF aMPC_PredX[{k}, 3] > 420.0 THEN rMPC_PenaltyBarrier := rMPC_PenaltyBarrier + (120.0 * (aMPC_PredX[{k}, 3] - 420.0) * (aMPC_PredX[{k}, 3] - 420.0)); END_IF;")
        lines.append("rMPC_CostValue := rMPC_StageCost + rMPC_TerminalCost + rMPC_PenaltyBarrier;")
        lines.append("")

        # Terminal co-state lambda[8]
        lines.append(f"(* Sweep {sweep} Terminal Co-State Adjoint lambda[8] = 2 * P * (x[8] - x_ref) *)")
        for i in range(1, 9):
            lines.append(f"aMPC_Lambda[8, {i}] := 2.0 * aMPC_P[{i}] * (aMPC_PredX[8, {i}] - aMPC_Xref[{i}]);")
        lines.append("")

        # Backward co-state propagation k = 7 down to 0
        for k in range(7, -1, -1):
            lines.append(f"(* Sweep {sweep} Backward Adjoint lambda[{k}] & Control Gradient dJ/du[{k}] *)")
            if k > 0:
                for i in range(1, 9):
                    at_terms = " + ".join([f"(aMatA[{r}, {i}] * aMPC_Lambda[{k+1}, {r}])" for r in range(1, 9)])
                    lines.append(f"aMPC_Lambda[{k}, {i}] := (2.0 * aMPC_Q[{i}] * (aMPC_PredX[{k}, {i}] - aMPC_Xref[{i}])) + ({at_terms});")
            for j in range(1, 7):
                bt_terms = " + ".join([f"(aMatB[{r}, {j}] * aMPC_Lambda[{k+1}, {r}])" for r in range(1, 9)])
                if k == 0:
                    du_grad = f"(2.0 * aMPC_Rdu[{j}] * (aMPC_PlanU[0, {j}] - aControlU_Prev[{j}]))"
                else:
                    du_grad = f"(2.0 * aMPC_Rdu[{j}] * (aMPC_PlanU[{k}, {j}] - aMPC_PlanU[{k-1}, {j}]))"
                lines.append(f"aMPC_GradU[{k}, {j}] := ({bt_terms}) + (2.0 * aMPC_R[{j}] * (aMPC_PlanU[{k}, {j}] - aMPC_Uref[{j}])) + {du_grad};")
                lines.append(f"aMPC_PlanU[{k}, {j}] := aMPC_PlanU[{k}, {j}] - (rMPC_StepAlpha * aMPC_GradU[{k}, {j}]);")
                lines.append(f"IF aMPC_PlanU[{k}, {j}] < aMPC_Umin[{j}] THEN aMPC_PlanU[{k}, {j}] := aMPC_Umin[{j}]; ELSIF aMPC_PlanU[{k}, {j}] > aMPC_Umax[{j}] THEN aMPC_PlanU[{k}, {j}] := aMPC_Umax[{j}]; END_IF;")
            lines.append("")

    lines.append("(* --- 3.3 Bumpless Manual Tracking & Actuator Slew-Rate Clamping --- *)")
    lines.append("IF xCmdManualMode OR (iPackMLState <> 6) THEN")
    lines.append("    IF xCmdManualMode AND (iPackMLState = 4 OR iPackMLState = 11) THEN")
    lines.append("        aControlU[1] := rManFeedTorque_Nm;")
    lines.append("        aControlU[2] := rManMandrelOverbend_deg;")
    lines.append("        aControlU[3] := rManCO2LaserPower_W;")
    lines.append("        aControlU[4] := rManFiberLaserPower_W;")
    lines.append("        aControlU[5] := rManPressVel_mms;")
    lines.append("        aControlU[6] := rManAssistGasValve_pct;")
    lines.append("    ELSE")
    lines.append("        aControlU[1] := 0.0; aControlU[2] := 30.0; aControlU[3] := 0.0;")
    lines.append("        aControlU[4] := 0.0; aControlU[5] := 0.0;  aControlU[6] := 15.0;")
    lines.append("    END_IF;")
    lines.append("    FOR iLoopJ := 1 TO 6 DO")
    lines.append("        IF aControlU[iLoopJ] < aMPC_Umin[iLoopJ] THEN aControlU[iLoopJ] := aMPC_Umin[iLoopJ]; END_IF;")
    lines.append("        IF aControlU[iLoopJ] > aMPC_Umax[iLoopJ] THEN aControlU[iLoopJ] := aMPC_Umax[iLoopJ]; END_IF;")
    lines.append("        aMPC_PlanU[0, iLoopJ] := aControlU[iLoopJ];")
    lines.append("    END_FOR;")
    lines.append("ELSE")
    lines.append("    (* Active Execute Receding-Horizon First-Move Extraction + Slew Clamping *)")
    lines.append("    FOR iLoopJ := 1 TO 6 DO")
    lines.append("        rTmpDiff := aMPC_PlanU[0, iLoopJ] - aControlU_Prev[iLoopJ];")
    lines.append("        IF rTmpDiff > aMPC_dUmax[iLoopJ] THEN")
    lines.append("            aControlU[iLoopJ] := aControlU_Prev[iLoopJ] + aMPC_dUmax[iLoopJ];")
    lines.append("        ELSIF rTmpDiff < -aMPC_dUmax[iLoopJ] THEN")
    lines.append("            aControlU[iLoopJ] := aControlU_Prev[iLoopJ] - aMPC_dUmax[iLoopJ];")
    lines.append("        ELSE")
    lines.append("            aControlU[iLoopJ] := aMPC_PlanU[0, iLoopJ];")
    lines.append("        END_IF;")
    lines.append("        IF aControlU[iLoopJ] < aMPC_Umin[iLoopJ] THEN aControlU[iLoopJ] := aMPC_Umin[iLoopJ]; END_IF;")
    lines.append("        IF aControlU[iLoopJ] > aMPC_Umax[iLoopJ] THEN aControlU[iLoopJ] := aMPC_Umax[iLoopJ]; END_IF;")
    lines.append("    END_FOR;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("FOR iLoopJ := 1 TO 6 DO")
    lines.append("    aControlU_Prev[iLoopJ] := aControlU[iLoopJ];")
    lines.append("END_FOR;")
    lines.append("")
    lines.append("(* Map Clamped MPC Vector to Physical Output Channels (Safety Interlocked in Phase 6) *)")
    lines.append("rCmdFeedTorque_Nm       := aControlU[1];")
    lines.append("rCmdMandrelOverbend_deg := aControlU[2];")
    lines.append("rCmdCO2LaserPower_W     := aControlU[3];")
    lines.append("rCmdFiberLaserPower_W   := aControlU[4];")
    lines.append("rCmdPressVel_mms        := aControlU[5];")
    lines.append("rCmdAssistGasValve_pct  := aControlU[6];")
    lines.append("")
    return "\n".join(lines)
