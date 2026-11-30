"""Phase 3: Receding-Horizon Model Predictive Control (N=8 Unrolled PGD)."""

def generate_p4_mpc() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 UNROLLED PGD & SLEW LIMITS)  *)")
    a("(* Solves constrained quadratic trajectory optimization over horizon N = 8:     *)")
    a("(*   min J = sum_{k=0..7} (||x[k]-xref||_Q^2 + ||u[k]-uref||_R^2 + ||du||_Rd^2)*)")
    a("(*         + ||x[8]-xref||_P^2                                                  *)")
    a("(* Employs 3 unrolled Projected Gradient Descent (PGD) sweeps with exact        *)")
    a("(* forward trajectory rollout, backward co-state adjoint propagation, box       *)")
    a("(* projection [u_min, u_max], and actuator slew-rate clamping [%/scan].         *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* Update Dynamic Steady-State Reference Targets x_ref[1..8] from Operator SPs *)")
    a("IF iProcessMode = 1 THEN (* PRODUCTION MODE *)")
    a("    rX_Ref[1] := rSP_PreheatTemp_C;")
    a("    rX_Ref[2] := rSP_InfusionTemp_C + 0.20;")
    a("    rX_Ref[3] := rSP_InfusionTemp_C;")
    a("    (* Flash outlet target temp tracks vacuum saturation + superheat delta *)")
    a("    rX_Ref[4] := 76.50 - ((rSP_FlashVacuum_kPa - 80.0) * 0.45);")
    a("    rX_Ref[5] := 45.0;")
    a("    rX_Ref[6] := rSP_HoldingPressure_bar;")
    a("    rX_Ref[7] := rSP_HomogStage1_bar + rSP_HomogStage2_bar;")
    a("    rX_Ref[8] := 0.0;")
    a("ELSIF iProcessMode = 2 THEN (* SIP STEAM STERILIZATION MODE *)")
    a("    rX_Ref[1] := 95.0;")
    a("    rX_Ref[2] := rSP_SIP_Temp_C + 2.0;")
    a("    rX_Ref[3] := rSP_SIP_Temp_C + 1.5;")
    a("    rX_Ref[4] := 105.0;")
    a("    rX_Ref[5] := 20.0;")
    a("    rX_Ref[6] := 3.20;")
    a("    rX_Ref[7] := 10.0;")
    a("    rX_Ref[8] := 0.0;")
    a("ELSIF iProcessMode = 3 THEN (* CIP CAUSTIC/ACID WASH MODE *)")
    a("    IF (iCIP_Step >= 20) AND (iCIP_Step < 30) THEN")
    a("        rX_Ref[1] := rSP_CIP_CausticTemp_C;")
    a("        rX_Ref[2] := rSP_CIP_CausticTemp_C;")
    a("        rX_Ref[3] := rSP_CIP_CausticTemp_C;")
    a("    ELSIF (iCIP_Step >= 40) AND (iCIP_Step < 50) THEN")
    a("        rX_Ref[1] := rSP_CIP_AcidTemp_C;")
    a("        rX_Ref[2] := rSP_CIP_AcidTemp_C;")
    a("        rX_Ref[3] := rSP_CIP_AcidTemp_C;")
    a("    ELSE")
    a("        rX_Ref[1] := 25.0; rX_Ref[2] := 25.0; rX_Ref[3] := 25.0;")
    a("    END_IF;")
    a("    rX_Ref[4] := 45.0; rX_Ref[5] := 35.0; rX_Ref[6] := 2.80; rX_Ref[7] := 20.0; rX_Ref[8] := 0.0;")
    a("ELSE (* STERILE WATER / STANDBY *)")
    a("    rX_Ref[1] := 80.0; rX_Ref[2] := 136.0; rX_Ref[3] := 135.5; rX_Ref[4] := 75.0;")
    a("    rX_Ref[5] := 45.0; rX_Ref[6] := 3.80;  rX_Ref[7] := 50.0;  rX_Ref[8] := 0.0;")
    a("END_IF;")
    a("")
    a("(* Warm-Start Shift Horizon Control Sequence u[0..6] <- u[1..7] *)")
    a("IF (iPackML_State = 5) OR (iPackML_State = 2) OR (iPackML_State = 4) THEN")
    a("    FOR iRow := 0 TO 6 DO")
    a("        FOR iCol := 1 TO 6 DO")
    a("            rMPC_U_Seq[iRow, iCol] := rMPC_U_Seq[iRow + 1, iCol];")
    a("        END_FOR;")
    a("    END_FOR;")
    a("    FOR iCol := 1 TO 6 DO")
    a("        rMPC_U_Seq[7, iCol] := rMPC_U_Seq[6, iCol];")
    a("    END_FOR;")
    a("ELSE")
    a("    (* Bumpless tracking of manual or safe-state outputs when MPC inactive *)")
    a("    FOR iRow := 0 TO 7 DO")
    a("        rMPC_U_Seq[iRow, 1] := rAO_CV102_PreheatSteam_pct;")
    a("        rMPC_U_Seq[iRow, 2] := rAO_CV201_DSI_Steam_pct;")
    a("        rMPC_U_Seq[iRow, 3] := rAO_PV202_HoldBackPress_pct;")
    a("        rMPC_U_Seq[iRow, 4] := rAO_P201_DSI_Extract_pct;")
    a("        rMPC_U_Seq[iRow, 5] := rAO_CV301_FlashCond_pct;")
    a("        rMPC_U_Seq[iRow, 6] := rAO_HM401_Stage1Act_pct;")
    a("    END_FOR;")
    a("END_IF;")
    a("")
    a("(* Initialize Horizon Root State x_pred[0, 1..8] := x_hat[1..8] *)")
    for s in range(1, 9):
        a(f"rMPC_X_Pred[0, {s}] := rX_Hat[{s}];")
    a("")

    a("(* Execute 3 Unrolled PGD Optimization Sweeps Only in Active Closed-Loop States *)")
    a("IF ((iPackML_State = 5) OR (iPackML_State = 2) OR (iPackML_State = 4)) AND NOT bManualOverrideMPC AND NOT bSafetyTripActive THEN")
    for sweep in range(1, 4):
        a(f"    (* ==================================================================== *)")
        a(f"    (* MPC PGD SWEEP {sweep} OF 3: FORWARD ROLLOUT, ADJOINT BACKPROP & UPDATE   *)")
        a(f"    (* ==================================================================== *)")
        a(f"    (* 1. Unrolled Forward Dynamics x[k+1] = A*x[k] + B*u[k], k = 0..7 *)")
        for k in range(8):
            a(f"    (* --- Horizon Step k = {k} -> {k+1} --- *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"(rA[{i},{j}] * rMPC_X_Pred[{k},{j}])" for j in range(1, 9)])
                b_terms = " + ".join([f"(rB[{i},{j}] * rMPC_U_Seq[{k},{j}])" for j in range(1, 7)])
                a(f"    rMPC_X_Pred[{k+1},{i}] := {a_terms} + {b_terms};")
            # Stage cost at step k
            q_terms = " + ".join([f"(rMPC_Q[{i}] * (rMPC_X_Pred[{k},{i}] - rX_Ref[{i}]) * (rMPC_X_Pred[{k},{i}] - rX_Ref[{i}]))" for i in range(1, 9)])
            r_terms = " + ".join([f"(rMPC_R[{j}] * (rMPC_U_Seq[{k},{j}] - rU_Ref[{j}]) * (rMPC_U_Seq[{k},{j}] - rU_Ref[{j}]))" for j in range(1, 7)])
            if k == 0:
                rd_terms = " + ".join([f"(rMPC_R_Delta[{j}] * (rMPC_U_Seq[0,{j}] - rU_Applied[{j}]) * (rMPC_U_Seq[0,{j}] - rU_Applied[{j}]))" for j in range(1, 7)])
            else:
                rd_terms = " + ".join([f"(rMPC_R_Delta[{j}] * (rMPC_U_Seq[{k},{j}] - rMPC_U_Seq[{k-1},{j}]) * (rMPC_U_Seq[{k},{j}] - rMPC_U_Seq[{k-1},{j}]))" for j in range(1, 7)])
            a(f"    rMPC_StageCost[{k}] := {q_terms} + {r_terms} + {rd_terms};")
        a("")
        # Terminal cost & co-state at k = 8
        p_terms = " + ".join([f"(rMPC_P_Term[{i}] * (rMPC_X_Pred[8,{i}] - rX_Ref[{i}]) * (rMPC_X_Pred[8,{i}] - rX_Ref[{i}]))" for i in range(1, 9)])
        a(f"    rMPC_TermCost := {p_terms};")
        a(f"    rMPC_ObjectiveCost := rMPC_StageCost[0] + rMPC_StageCost[1] + rMPC_StageCost[2] + rMPC_StageCost[3] +")
        a(f"                          rMPC_StageCost[4] + rMPC_StageCost[5] + rMPC_StageCost[6] + rMPC_StageCost[7] + rMPC_TermCost;")
        a("")
        a(f"    (* 2. Unrolled Backward Co-State Adjoint Propagation lambda[8..0] & Gradient dJ/du *)")
        for i in range(1, 9):
            a(f"    rMPC_Lambda[8,{i}] := 2.0 * rMPC_P_Term[{i}] * (rMPC_X_Pred[8,{i}] - rX_Ref[{i}]);")
        for k in range(7, -1, -1):
            a(f"    (* --- Backward Adjoint Step k = {k} --- *)")
            for j in range(1, 7):
                bt_terms = " + ".join([f"(rB[{i},{j}] * rMPC_Lambda[{k+1},{i}])" for i in range(1, 9)])
                if k == 0:
                    du_prev = f"(rMPC_U_Seq[0,{j}] - rU_Applied[{j}])"
                    du_next = f"(rMPC_U_Seq[1,{j}] - rMPC_U_Seq[0,{j}])"
                    slew_grad = f"(2.0 * rMPC_R_Delta[{j}] * ({du_prev} - {du_next}))"
                elif k < 7:
                    du_prev = f"(rMPC_U_Seq[{k},{j}] - rMPC_U_Seq[{k-1},{j}])"
                    du_next = f"(rMPC_U_Seq[{k+1},{j}] - rMPC_U_Seq[{k},{j}])"
                    slew_grad = f"(2.0 * rMPC_R_Delta[{j}] * ({du_prev} - {du_next}))"
                else:
                    du_prev = f"(rMPC_U_Seq[7,{j}] - rMPC_U_Seq[6,{j}])"
                    slew_grad = f"(2.0 * rMPC_R_Delta[{j}] * {du_prev})"
                a(f"    rMPC_GradU[{k},{j}] := (2.0 * rMPC_R[{j}] * (rMPC_U_Seq[{k},{j}] - rU_Ref[{j}])) + {slew_grad} + ({bt_terms});")
            if k > 0:
                for i in range(1, 9):
                    at_terms = " + ".join([f"(rA[{m},{i}] * rMPC_Lambda[{k+1},{m}])" for m in range(1, 9)])
                    a(f"    rMPC_Lambda[{k},{i}] := (2.0 * rMPC_Q[{i}] * (rMPC_X_Pred[{k},{i}] - rX_Ref[{i}])) + ({at_terms});")
        a("")
        a(f"    (* 3. Projected Gradient Descent Update & Box Saturation [u_min, u_max] *)")
        for k in range(8):
            for j in range(1, 7):
                a(f"    rTmpVal := rMPC_U_Seq[{k},{j}] - (rMPC_StepAlpha * rMPC_GradU[{k},{j}]);")
                a(f"    IF rTmpVal < rMPC_U_Min[{j}] THEN rMPC_U_Seq[{k},{j}] := rMPC_U_Min[{j}]; ELSIF rTmpVal > rMPC_U_Max[{j}] THEN rMPC_U_Seq[{k},{j}] := rMPC_U_Max[{j}]; ELSE rMPC_U_Seq[{k},{j}] := rTmpVal; END_IF;")
        a("")
    a("END_IF;")
    a("")
    a("(* --- Step 3.4: Actuator Slew-Rate Limiter & Bumpless Manual Override --- *)")
    act_map = [
        (1, "rAO_CV102_PreheatSteam_pct", "rMan_CV102_PreheatSteam_pct"),
        (2, "rAO_CV201_DSI_Steam_pct", "rMan_CV201_DSI_Steam_pct"),
        (3, "rAO_PV202_HoldBackPress_pct", "rMan_PV202_HoldBackPress_pct"),
        (4, "rAO_P201_DSI_Extract_pct", "rMan_P201_DSI_Extract_pct"),
        (5, "rAO_CV301_FlashCond_pct", "rMan_CV301_FlashCond_pct"),
        (6, "rAO_HM401_Stage1Act_pct", "rMan_HM401_HomogAct_pct"),
    ]
    for j, ao_var, man_var in act_map:
        a(f"IF bManualOverrideMPC THEN")
        a(f"    rTmpVal := {man_var};")
        a(f"ELSE")
        a(f"    rTmpVal := rMPC_U_Seq[0, {j}];")
        a(f"END_IF;")
        a(f"IF (rTmpVal - {ao_var}) > rMPC_SlewMax[{j}] THEN")
        a(f"    {ao_var} := {ao_var} + rMPC_SlewMax[{j}];")
        a(f"ELSIF ({ao_var} - rTmpVal) > rMPC_SlewMax[{j}] THEN")
        a(f"    {ao_var} := {ao_var} - rMPC_SlewMax[{j}];")
        a(f"ELSE")
        a(f"    {ao_var} := rTmpVal;")
        a(f"END_IF;")
        a(f"IF {ao_var} < rMPC_U_Min[{j}] THEN {ao_var} := rMPC_U_Min[{j}]; ELSIF {ao_var} > rMPC_U_Max[{j}] THEN {ao_var} := rMPC_U_Max[{j}]; END_IF;")
    a("")
    return "\n".join(lines)
