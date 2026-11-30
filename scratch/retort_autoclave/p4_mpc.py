#!/usr/bin/env python3
"""
p4_mpc.py — Phase 3: Receding-Horizon MPC Optimization (N=8) with Unrolled Forward Rollout,
            Quadratic Cost + Slew Regularization + Dual-Shell Overpressure Barrier Gradients & PGD
Target: FB_FoodBev_ContinuousRotaryRetort_OverpressureComp
"""

def generate_p4_mpc() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================================================ *)")
    a("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED PGD & ACTUATOR SLEW LIMITS            === *)")
    a("(* ============================================================================================================ *)")
    a("(* --- 3.1 COMPUTE DYNAMIC STEADY-STATE REFERENCE VECTOR x_ref[1..8] FROM ACTIVE PROCESS TARGETS --- *)")
    a("x_ref[1] := LIMIT(90.0, rCookerTemp_SP_degC, 145.0);")
    a("rRefTemp_K := x_ref[1] + 273.15;")
    a("rRefSatPress_bar := EXP(11.7128 - (3825.8 / (rRefTemp_K - 46.13)));")
    a("x_ref[4] := MAX(rEst_CanInternalPress_bar, rRefSatPress_bar - 0.15);")
    a("x_ref[2] := x_ref[4] + (rOverpressBias_SP_mbar / 1000.0);")
    a("x_ref[3] := x_ref[1] - 1.80;")
    a("x_ref[5] := MAX(x_ref[2] - rRefSatPress_bar, 0.08);")
    a("x_ref[6] := LIMIT(15.0, rCoolerTemp_SP_degC, 65.0);")
    a("x_ref[7] := x_ref[4] + ((rOverpressBias_SP_mbar + 60.0) / 1000.0);")
    a("x_ref[8] := x_hat[8];")
    a("")
    a("(* --- 3.2 WARM-START CONTROL HORIZON U_hor[1..4, 1..8] BY SHIFTING PREVIOUS OPTIMAL SEQUENCE --- *)")
    a("FOR iIdx_1 := 1 TO 4 DO")
    a("    U_hor[iIdx_1, 1] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 2], rMPC_U_Max[iIdx_1]);")
    a("    U_hor[iIdx_1, 2] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 3], rMPC_U_Max[iIdx_1]);")
    a("    U_hor[iIdx_1, 3] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 4], rMPC_U_Max[iIdx_1]);")
    a("    U_hor[iIdx_1, 4] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 5], rMPC_U_Max[iIdx_1]);")
    a("    U_hor[iIdx_1, 5] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 6], rMPC_U_Max[iIdx_1]);")
    a("    U_hor[iIdx_1, 6] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 7], rMPC_U_Max[iIdx_1]);")
    a("    U_hor[iIdx_1, 7] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 8], rMPC_U_Max[iIdx_1]);")
    a("    U_hor[iIdx_1, 8] := LIMIT(rMPC_U_Min[iIdx_1], U_hor_best[iIdx_1, 8], rMPC_U_Max[iIdx_1]);")
    a("END_FOR;")
    a("rMPC_BestCost := 1.0E18;")
    a("rMPC_SlewWeight := 0.85;")
    a("")
    a("(* --- 3.3 DETERMINISTIC PROJECTED GRADIENT DESCENT (PGD) MPC OPTIMIZATION LOOP (4 ITERATIONS) --- *)")
    a("FOR iMpcIter := 1 TO 4 DO")
    a("    (* Adaptive PGD step-size schedule: coarse global descent -> fine polish *)")
    a("    IF iMpcIter <= 2 THEN")
    a("        rMPC_StepSize_alpha := 0.016;")
    a("    ELSE")
    a("        rMPC_StepSize_alpha := 0.008;")
    a("    END_IF;")
    a("")
    a("    (* ======================================================================================== *)")
    a("    (* 3.3.A: EXPLICIT UNROLLED N=8 FORWARD STATE PREDICTION X_hor[1..8, k=1..8]                *)")
    a("    (* ======================================================================================== *)")

    for k in range(1, 9):
        a(f"    (* --- Prediction Horizon Step k = {k} --- *)")
        for i in range(1, 9):
            if k == 1:
                ax_terms = " + ".join([f"(A_mat[{i},{j}] * x_hat[{j}])" for j in range(1, 9)])
            else:
                ax_terms = " + ".join([f"(A_mat[{i},{j}] * X_hor[{j},{k-1}])" for j in range(1, 9)])
            bu_terms = " + ".join([f"(B_mat[{i},{m}] * U_hor[{m},{k}])" for m in range(1, 5)])
            a(f"    X_hor[{i},{k}] := {ax_terms} + {bu_terms};")
        a("")

    a("    (* ======================================================================================== *)")
    a("    (* 3.3.B: QUADRATIC OBJECTIVE J + SLEW SMOOTHING + DUAL-SHELL <50 mbar OVERPRESSURE BARRIER *)")
    a("    (* ======================================================================================== *)")
    a("    rMPC_CostCurr := 0.0;")
    for k in range(1, 8):
        a(f"    (* Stage k = {k} State Deviation e_k = X_hor[1..8,{k}] - x_ref[1..8] *)")
        for i in range(1, 9):
            a(f"    rErr_{i} := X_hor[{i},{k}] - x_ref[{i}];")
        a(f"    rMPC_StageQ := (Q_mpc[1,1]*rErr_1*rErr_1) + (Q_mpc[2,2]*rErr_2*rErr_2) + (Q_mpc[3,3]*rErr_3*rErr_3) + (Q_mpc[4,4]*rErr_4*rErr_4) +")
        a(f"                   (Q_mpc[5,5]*rErr_5*rErr_5) + (Q_mpc[6,6]*rErr_6*rErr_6) + (Q_mpc[7,7]*rErr_7*rErr_7) + (Q_mpc[8,8]*rErr_8*rErr_8) +")
        a(f"                   (2.0*Q_mpc[2,4]*rErr_2*rErr_4) + (2.0*Q_mpc[7,4]*rErr_7*rErr_4);")
        a(f"    rMPC_StageR := (R_mpc[1,1]*U_hor[1,{k}]*U_hor[1,{k}]) + (R_mpc[2,2]*U_hor[2,{k}]*U_hor[2,{k}]) +")
        a(f"                   (R_mpc[3,3]*U_hor[3,{k}]*U_hor[3,{k}]) + (R_mpc[4,4]*U_hor[4,{k}]*U_hor[4,{k}]) +")
        a(f"                   (2.0*R_mpc[2,3]*U_hor[2,{k}]*U_hor[3,{k}]);")
        if k == 1:
            a(f"    rMPC_dU1 := U_hor[1,1] - u_prev[1]; rMPC_dU2 := U_hor[2,1] - u_prev[2];")
            a(f"    rMPC_dU3 := U_hor[3,1] - u_prev[3]; rMPC_dU4 := U_hor[4,1] - u_prev[4];")
        else:
            a(f"    rMPC_dU1 := U_hor[1,{k}] - U_hor[1,{k-1}]; rMPC_dU2 := U_hor[2,{k}] - U_hor[2,{k-1}];")
            a(f"    rMPC_dU3 := U_hor[3,{k}] - U_hor[3,{k-1}]; rMPC_dU4 := U_hor[4,{k}] - U_hor[4,{k-1}];")
        a(f"    rMPC_StageSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));")
        a(f"    (* Cooker & Cooler Overpressure Differential Barriers (< 50 mbar target envelope = 0.050 bar) *)")
        a(f"    rMPC_dP_Err_bar := (X_hor[2,{k}] - X_hor[4,{k}]) - (rOverpressBias_SP_mbar / 1000.0);")
        a(f"    rMPC_Cool_dP_Err_bar := (X_hor[7,{k}] - X_hor[4,{k}]) - ((rOverpressBias_SP_mbar + 60.0) / 1000.0);")
        a(f"    rMPC_BarrierGrad2[{k}] := 0.0; rMPC_BarrierGrad4[{k}] := 0.0; rMPC_BarrierGrad7[{k}] := 0.0;")
        a(f"    rMPC_Barrier := 0.0;")
        a(f"    IF rMPC_dP_Err_bar > 0.045 THEN")
        a(f"        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045));")
        a(f"        rMPC_BarrierGrad2[{k}] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);")
        a(f"        rMPC_BarrierGrad4[{k}] := -rMPC_BarrierGrad2[{k}];")
        a(f"    ELSIF rMPC_dP_Err_bar < -0.045 THEN")
        a(f"        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045));")
        a(f"        rMPC_BarrierGrad2[{k}] := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);")
        a(f"        rMPC_BarrierGrad4[{k}] := -rMPC_BarrierGrad2[{k}];")
        a(f"    END_IF;")
        a(f"    IF rMPC_Cool_dP_Err_bar > 0.045 THEN")
        a(f"        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045) * (rMPC_Cool_dP_Err_bar - 0.045));")
        a(f"        rMPC_BarrierGrad7[{k}] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar - 0.045);")
        a(f"        rMPC_BarrierGrad4[{k}] := rMPC_BarrierGrad4[{k}] - rMPC_BarrierGrad7[{k}];")
        a(f"    ELSIF rMPC_Cool_dP_Err_bar < -0.045 THEN")
        a(f"        rMPC_Barrier := rMPC_Barrier + (rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045) * (rMPC_Cool_dP_Err_bar + 0.045));")
        a(f"        rMPC_BarrierGrad7[{k}] := 2.0 * rMPC_BarrierWeight * (rMPC_Cool_dP_Err_bar + 0.045);")
        a(f"        rMPC_BarrierGrad4[{k}] := rMPC_BarrierGrad4[{k}] - rMPC_BarrierGrad7[{k}];")
        a(f"    END_IF;")
        a(f"    rMPC_CostCurr := rMPC_CostCurr + rMPC_StageQ + rMPC_StageR + rMPC_StageSlew + rMPC_Barrier;")
        a("")

    a("    (* Terminal Stage k = 8 Cost with Riccati Matrix P_mpc, Slew Effort & Terminal Barrier *)")
    for i in range(1, 9):
        a(f"    rErr_{i} := X_hor[{i},8] - x_ref[{i}];")
    a("    rMPC_TermP := (P_mpc[1,1]*rErr_1*rErr_1) + (P_mpc[2,2]*rErr_2*rErr_2) + (P_mpc[3,3]*rErr_3*rErr_3) + (P_mpc[4,4]*rErr_4*rErr_4) +")
    a("                  (P_mpc[5,5]*rErr_5*rErr_5) + (P_mpc[6,6]*rErr_6*rErr_6) + (P_mpc[7,7]*rErr_7*rErr_7) + (P_mpc[8,8]*rErr_8*rErr_8) +")
    a("                  (2.0*P_mpc[2,4]*rErr_2*rErr_4) + (2.0*P_mpc[7,4]*rErr_7*rErr_4);")
    a("    rMPC_TermR := (R_mpc[1,1]*U_hor[1,8]*U_hor[1,8]) + (R_mpc[2,2]*U_hor[2,8]*U_hor[2,8]) +")
    a("                  (R_mpc[3,3]*U_hor[3,8]*U_hor[3,8]) + (R_mpc[4,4]*U_hor[4,8]*U_hor[4,8]) +")
    a("                  (2.0*R_mpc[2,3]*U_hor[2,8]*U_hor[3,8]);")
    a("    rMPC_dU1 := U_hor[1,8] - U_hor[1,7]; rMPC_dU2 := U_hor[2,8] - U_hor[2,7];")
    a("    rMPC_dU3 := U_hor[3,8] - U_hor[3,7]; rMPC_dU4 := U_hor[4,8] - U_hor[4,7];")
    a("    rMPC_TermSlew := rMPC_SlewWeight * ((rMPC_dU1*rMPC_dU1) + (rMPC_dU2*rMPC_dU2) + (rMPC_dU3*rMPC_dU3) + (rMPC_dU4*rMPC_dU4));")
    a("    rMPC_dP_Err_bar := (X_hor[2,8] - X_hor[4,8]) - (rOverpressBias_SP_mbar / 1000.0);")
    a("    rMPC_BarrierGrad2[8] := 0.0; rMPC_BarrierGrad4[8] := 0.0; rMPC_BarrierGrad7[8] := 0.0;")
    a("    rMPC_TermBarrier := 0.0;")
    a("    IF rMPC_dP_Err_bar > 0.045 THEN")
    a("        rMPC_TermBarrier := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045) * (rMPC_dP_Err_bar - 0.045);")
    a("        rMPC_BarrierGrad2[8] := 4.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar - 0.045);")
    a("        rMPC_BarrierGrad4[8] := -rMPC_BarrierGrad2[8];")
    a("    ELSIF rMPC_dP_Err_bar < -0.045 THEN")
    a("        rMPC_TermBarrier := 2.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045) * (rMPC_dP_Err_bar + 0.045);")
    a("        rMPC_BarrierGrad2[8] := 4.0 * rMPC_BarrierWeight * (rMPC_dP_Err_bar + 0.045);")
    a("        rMPC_BarrierGrad4[8] := -rMPC_BarrierGrad2[8];")
    a("    END_IF;")
    a("    rMPC_CostCurr := rMPC_CostCurr + rMPC_TermP + rMPC_TermR + rMPC_TermSlew + rMPC_TermBarrier;")
    a("")
    a("    IF rMPC_CostCurr < rMPC_BestCost THEN")
    a("        rMPC_BestCost := rMPC_CostCurr;")
    a("        FOR iIdx_1 := 1 TO 4 DO")
    a("            FOR iIdx_2 := 1 TO 8 DO")
    a("                U_hor_best[iIdx_1, iIdx_2] := U_hor[iIdx_1, iIdx_2];")
    a("            END_FOR;")
    a("        END_FOR;")
    a("    END_IF;")
    a("")
    a("    (* ======================================================================================== *)")
    a("    (* 3.3.C: EXPLICIT UNROLLED ADJOINT BACKPROPAGATION WITH BARRIER SENSITIVITIES              *)")
    a("    (* ======================================================================================== *)")
    a("    (* Terminal Adjoint Vector Lambda_hor[1..8, 8] = 2 * P_mpc * (X_hor[8] - x_ref) + dBarrier/dX[8] *)")
    for i in range(1, 9):
        p_terms = " + ".join([f"(P_mpc[{i},{j}] * (X_hor[{j},8] - x_ref[{j}]))" for j in range(1, 9)])
        b_add = ""
        if i == 2:
            b_add = " + rMPC_BarrierGrad2[8]"
        elif i == 4:
            b_add = " + rMPC_BarrierGrad4[8]"
        elif i == 7:
            b_add = " + rMPC_BarrierGrad7[8]"
        a(f"    Lambda_hor[{i},8] := (2.0 * ({p_terms})){b_add};")
    a("")
    for k in range(7, 0, -1):
        a(f"    (* Backward Adjoint Step k = {k}: Lambda[k] = 2*Q*(X[k] - x_ref) + dBarrier/dX[k] + A^T * Lambda[k+1] *)")
        for i in range(1, 9):
            q_terms = " + ".join([f"(Q_mpc[{i},{j}] * (X_hor[{j},{k}] - x_ref[{j}]))" for j in range(1, 9)])
            at_terms = " + ".join([f"(A_mat[{j},{i}] * Lambda_hor[{j},{k+1}])" for j in range(1, 9)])
            b_add = ""
            if i == 2:
                b_add = f" + rMPC_BarrierGrad2[{k}]"
            elif i == 4:
                b_add = f" + rMPC_BarrierGrad4[{k}]"
            elif i == 7:
                b_add = f" + rMPC_BarrierGrad7[{k}]"
            a(f"    Lambda_hor[{i},{k}] := (2.0 * ({q_terms})){b_add} + {at_terms};")
        a("")

    a("    (* ======================================================================================== *)")
    a("    (* 3.3.D: COMPUTE ANALYTICAL GRADIENT Grad_U (WITH SLEW PENALTY) & PROJECT ONTO BOUNDS      *)")
    a("    (* ======================================================================================== *)")
    a("    rMPC_GradNormSq := 0.0;")
    for k in range(1, 9):
        a(f"    (* Gradient & Projected Descent Step at Horizon k = {k} *)")
        for m in range(1, 5):
            r_terms = " + ".join([f"(R_mpc[{m},{n}] * U_hor[{n},{k}])" for n in range(1, 5)])
            bt_terms = " + ".join([f"(B_mat[{i},{m}] * Lambda_hor[{i},{k}])" for i in range(1, 9)])
            if k == 1:
                slew_term = f"(2.0 * rMPC_SlewWeight * ((U_hor[{m},1] - u_prev[{m}]) - (U_hor[{m},2] - U_hor[{m},1])))"
            elif k < 8:
                slew_term = f"(2.0 * rMPC_SlewWeight * ((U_hor[{m},{k}] - U_hor[{m},{k-1}]) - (U_hor[{m},{k+1}] - U_hor[{m},{k}])))"
            else:
                slew_term = f"(2.0 * rMPC_SlewWeight * (U_hor[{m},8] - U_hor[{m},7]))"
            a(f"    Grad_U[{m},{k}] := (2.0 * ({r_terms})) + {slew_term} + {bt_terms};")
            a(f"    rMPC_GradNormSq := rMPC_GradNormSq + (Grad_U[{m},{k}] * Grad_U[{m},{k}]);")
            a(f"    U_hor[{m},{k}] := LIMIT(rMPC_U_Min[{m}], U_hor[{m},{k}] - (rMPC_StepSize_alpha * Grad_U[{m},{k}]), rMPC_U_Max[{m}]);")
        a("")
    a("    rMPC_GradNorm := SQRT(rMPC_GradNormSq);")
    a("END_FOR;")
    a("")
    a("rMPC_ObjectiveCost_J := rMPC_BestCost;")
    a("")
    a("(* --- 3.4 OPTIMAL HORIZON TRAJECTORY RE-ROLLOUT & <50 mbar OVERPRESSURE ENVELOPE AUDIT (k=1..8) --- *)")
    a("rMPC_PredMaxBuckle_mbar := -1000.0;")
    a("rMPC_PredMaxPeak_mbar   := -1000.0;")
    a("bMPC_HorizonEnvelopeOk  := TRUE;")
    for k in range(1, 9):
        a(f"(* Optimal Trajectory Audit Step k = {k} *)")
        for i in range(1, 9):
            if k == 1:
                ax_terms = " + ".join([f"(A_mat[{i},{j}] * x_hat[{j}])" for j in range(1, 9)])
            else:
                ax_terms = " + ".join([f"(A_mat[{i},{j}] * X_hor[{j},{k-1}])" for j in range(1, 9)])
            bu_terms = " + ".join([f"(B_mat[{i},{m}] * U_hor_best[{m},{k}])" for m in range(1, 5)])
            a(f"X_hor[{i},{k}] := {ax_terms} + {bu_terms};")
        a(f"rMPC_Step_dP_mbar := (X_hor[2,{k}] - X_hor[4,{k}]) * 1000.0;")
        a(f"IF rMPC_Step_dP_mbar > rMPC_PredMaxBuckle_mbar THEN rMPC_PredMaxBuckle_mbar := rMPC_Step_dP_mbar; END_IF;")
        a(f"IF (-rMPC_Step_dP_mbar) > rMPC_PredMaxPeak_mbar THEN rMPC_PredMaxPeak_mbar := -rMPC_Step_dP_mbar; END_IF;")
        a(f"IF ABS(rMPC_Step_dP_mbar - rOverpressBias_SP_mbar) >= 50.0 THEN bMPC_HorizonEnvelopeOk := FALSE; END_IF;")
        a("")

    a("(* --- 3.5 FEEDFORWARD DISTURBANCE REJECTION & ACTUATOR SLEW-RATE LIMITING --- *)")
    a("(* Steam Header Pressure Feedforward: compensate header sag below 8.5 bar *)")
    a("rFF_SteamGain := SQRT(8.50 / MAX(rSteamHeaderPress_bar, 2.0));")
    a("(* Container Throughput Thermal Load Feedforward: nominal 1,200 cans/min *)")
    a("rFF_LoadTrim_pct := ((rCanInfeedRate_cpm - 1200.0) / 1200.0) * 8.5;")
    a("(* Compressed Air Header Pressure Feedforward: compensate header sag below 7.2 bar *)")
    a("rFF_AirGain := SQRT(7.20 / MAX(rAirHeaderPress_bar, 2.0));")
    a("")
    a("FOR iIdx_1 := 1 TO 4 DO")
    a("    rMPC_RawMove := U_hor_best[iIdx_1, 1];")
    a("    IF iIdx_1 = 1 THEN rMPC_RawMove := (rMPC_RawMove * rFF_SteamGain) + rFF_LoadTrim_pct; END_IF;")
    a("    IF iIdx_1 = 2 THEN rMPC_RawMove := rMPC_RawMove * rFF_AirGain; END_IF;")
    a("    rMPC_RawMove := LIMIT(rMPC_U_Min[iIdx_1], rMPC_RawMove, rMPC_U_Max[iIdx_1]);")
    a("    rMPC_DeltaU := LIMIT(-rMPC_SlewMax[iIdx_1], rMPC_RawMove - u_prev[iIdx_1], rMPC_SlewMax[iIdx_1]);")
    a("    u_curr[iIdx_1] := LIMIT(rMPC_U_Min[iIdx_1], u_prev[iIdx_1] + rMPC_DeltaU, rMPC_U_Max[iIdx_1]);")
    a("END_FOR;")
    a("")
    a("(* --- 3.6 PRE-HEATER, COOLING WATER & CONDENSATE AUXILIARY FEEDBACK LOOPS --- *)")
    a("rPreHeat_Err := 98.5 - rPreHeatTemp_degC;")
    a("rPreHeat_SteamCmd_pct := LIMIT(0.0, 42.0 + (4.5 * rPreHeat_Err), 100.0);")
    a("rCooler_TempErr := rCoolerWaterTemp_degC - rCoolerTemp_SP_degC;")
    a("rCooler_WaterCmd_pct := LIMIT(5.0, 35.0 + (3.8 * rCooler_TempErr) + (0.015 * rCmd_Throughput_cpm), 100.0);")
    a("rCondensate_Err := rCondensateLevel_mm - 45.0;")
    a("rCondensate_Cmd_pct := LIMIT(0.0, 15.0 + (1.2 * rCondensate_Err), 100.0);")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_p4_mpc()
    print(f"p4_mpc length: {len(txt):,} chars")
