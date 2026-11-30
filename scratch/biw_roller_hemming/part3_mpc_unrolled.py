"""
part3_mpc_unrolled.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) with N=8
Explicitly Unrolled Forward State Prediction, Backward Adjoint Costate Propagation,
Analytical Gradient Evaluation, Projected Gradient Descent (PGD), Box & Slew-Rate Projection,
and Quadratic Objective Cost Evaluation across Multiple Unrolled PGD Iterations.
"""

def generate_part3() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 UNROLLED PGD SOLVER)        *)")
    a("(* Objective: min Sum_{k=1..8} (e_k^T Q e_k + du_k^T R du_k + Slew) + e_8^T P e_8 *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 3.1 Dynamic Setpoint Reference Trajectory Adaptation --- *)")
    a("(* Setpoint Selection Based on Closure Recipe & Hemming Pass *)")
    a("IF bOut_Hem_Pass1_PreHemActive THEN")
    a("    (* Pass 1: Pre-Hem 30 deg Flange Fold *)")
    a("    arX_ref[1] := 1400.0;     (* Target Normal Compaction Force Fz [N] *)")
    a("    arX_ref[2] := 0.00;       (* Target Lateral Tracking Error [mm] *)")
    a("    arX_ref[3] := 30.0;       (* Target Flange Bend Angle [deg] *)")
    a("    arX_ref[4] := 2.20;       (* Target Crease Radius [mm] *)")
    a("    arX_ref[5] := MAX(150.0, MIN(450.0, 300.0 * (rIn_LineSpeedFeed_Pct * 0.01))); (* Tool Speed [mm/s] *)")
    a("    arX_ref[6] := 1450.0;     (* Target Mastic Flow [mg/s] *)")
    a("    arX_ref[7] := 38.0;       (* Nominal Roller Wheel Temp [deg C] *)")
    a("    arX_ref[8] := 18.0;       (* Anvil Clamping Reaction [kN] *)")
    a("    arU_ref[1] := 0.0;        (* Compliance Velocity Offset [mm/s] *)")
    a("    arU_ref[2] := 0.0;        (* Lateral Offset [mm] *)")
    a("    arU_ref[3] := 1.2;        (* Pre-Hem Tool Pitch Bias [deg] *)")
    a("    arU_ref[4] := rIn_LineSpeedFeed_Pct; (* Feedrate Override [%] *)")
    a("    arU_ref[5] := 125.0;      (* Mastic Pump RPM *)")
    a("    arU_ref[6] := 140.0;      (* Clamping Pressure [bar] *)")
    a("ELSIF bOut_Hem_Pass2_InterHemActive THEN")
    a("    (* Pass 2: Intermediate 60 deg Flange Fold *)")
    a("    arX_ref[1] := 2000.0;     (* Target Normal Compaction Force Fz [N] *)")
    a("    arX_ref[2] := 0.00;       (* Target Lateral Tracking Error [mm] *)")
    a("    arX_ref[3] := 60.0;       (* Target Flange Bend Angle [deg] *)")
    a("    arX_ref[4] := 1.60;       (* Target Crease Radius [mm] *)")
    a("    arX_ref[5] := MAX(150.0, MIN(450.0, 280.0 * (rIn_LineSpeedFeed_Pct * 0.01))); (* Tool Speed [mm/s] *)")
    a("    arX_ref[6] := 0.0;        (* No mastic dispense in pass 2 *)")
    a("    arX_ref[7] := 45.0;       (* Nominal Roller Wheel Temp [deg C] *)")
    a("    arX_ref[8] := 20.0;       (* Anvil Clamping Reaction [kN] *)")
    a("    arU_ref[1] := 0.0;        (* Compliance Velocity Offset [mm/s] *)")
    a("    arU_ref[2] := 0.0;        (* Lateral Offset [mm] *)")
    a("    arU_ref[3] := 2.5;        (* Intermediate Tool Pitch Bias [deg] *)")
    a("    arU_ref[4] := rIn_LineSpeedFeed_Pct; (* Feedrate Override [%] *)")
    a("    arU_ref[5] := 0.0;        (* Mastic Pump Off *)")
    a("    arU_ref[6] := 160.0;      (* Clamping Pressure [bar] *)")
    a("ELSIF bOut_Hem_Pass3_FinalHemActive THEN")
    a("    (* Pass 3: Final Flat Hemming (Flat Compaction) *)")
    a("    arX_ref[1] := 2800.0;     (* Target Final Compaction Force Fz [N] *)")
    a("    arX_ref[2] := 0.00;       (* Target Lateral Tracking Error [mm] *)")
    a("    arX_ref[3] := 0.0;        (* Target Flat Flange Angle [deg] *)")
    a("    arX_ref[4] := 1.10;       (* Target Crease Radius [mm] *)")
    a("    arX_ref[5] := MAX(120.0, MIN(400.0, 240.0 * (rIn_LineSpeedFeed_Pct * 0.01))); (* Tool Speed [mm/s] *)")
    a("    arX_ref[6] := 0.0;        (* No mastic dispense in pass 3 *)")
    a("    arX_ref[7] := 52.0;       (* Nominal Roller Wheel Temp [deg C] *)")
    a("    arX_ref[8] := 24.0;       (* Anvil Clamping Reaction [kN] *)")
    a("    arU_ref[1] := 0.0;        (* Compliance Velocity Offset [mm/s] *)")
    a("    arU_ref[2] := 0.0;        (* Lateral Offset [mm] *)")
    a("    arU_ref[3] := -0.5;       (* Flat Roller Negative Roll-in Bias [deg] *)")
    a("    arU_ref[4] := rIn_LineSpeedFeed_Pct; (* Feedrate Override [%] *)")
    a("    arU_ref[5] := 0.0;        (* Mastic Pump Off *)")
    a("    arU_ref[6] := 180.0;      (* High Clamping Pressure [bar] *)")
    a("ELSE")
    a("    (* Standby / Inspection / Handoff References *)")
    a("    arX_ref[1] := 0.0;")
    a("    arX_ref[2] := 0.0;")
    a("    arX_ref[3] := 90.0;")
    a("    arX_ref[4] := 1.50;")
    a("    arX_ref[5] := 0.0;")
    a("    arX_ref[6] := 0.0;")
    a("    arX_ref[7] := 25.0;")
    a("    arX_ref[8] := 0.0;")
    a("    arU_ref[1] := 0.0;")
    a("    arU_ref[2] := 0.0;")
    a("    arU_ref[3] := 0.0;")
    a("    arU_ref[4] := 0.0;")
    a("    arU_ref[5] := 0.0;")
    a("    arU_ref[6] := 50.0;")
    a("END_IF;")
    a("")

    a("(* --- 3.2 Receding-Horizon Warm-Start Shift (u_seq[k] <- u_seq[k+1]) --- *)")
    for k in range(1, 8):
        for j in range(1, 7):
            a(f"aU_seq[{k},{j}] := aU_seq[{k+1},{j}];")
    for j in range(1, 7):
        a(f"aU_seq[8,{j}] := arU_ref[{j}];")
    a("")
    a("IF iState_PackML <> cPACKML_EXECUTE THEN")
    a("    (* Hold MPC input sequence anchored to baseline references when not in EXECUTE *)")
    for k in range(1, 9):
        for j in range(1, 7):
            a(f"    aU_seq[{k},{j}] := arU_ref[{j}];")
    a("END_IF;")
    a("")

    # Generate TWO fully unrolled PGD iterations (Pass 1 and Pass 2)
    for pgd_iter in [1, 2]:
        a(f"(* ======================================================================== *)")
        a(f"(* MPC PROJECTED GRADIENT DESCENT PASS #{pgd_iter} (UNROLLED HORIZON N=8)       *)")
        a(f"(* ======================================================================== *)")
        a(f"(* --- Pass {pgd_iter}.A: Explicit Unrolled Forward State Prediction k = 1..8 --- *)")
        for k in range(1, 9):
            a(f"(* Horizon Step k = {k} *)")
            for i in range(1, 9):
                if k == 1:
                    a_terms = " + ".join([f"(aA_mat[{i},{m}] * arX_hat[{m}])" for m in range(1, 9)])
                else:
                    a_terms = " + ".join([f"(aA_mat[{i},{m}] * aX_pred[{k-1},{m}])" for m in range(1, 9)])
                b_terms = " + ".join([f"(aB_mat[{i},{m}] * aU_seq[{k},{m}])" for m in range(1, 7)])
                a(f"aX_pred[{k},{i}] := ({a_terms}) + ({b_terms});")

        a("")
        a(f"(* --- Pass {pgd_iter}.B: Explicit Backward Adjoint Costate Propagation --- *)")
        a(f"(* Terminal Costate at k = 8: lambda[8, i] = P_term[i] * (x_pred[8, i] - x_ref[i]) *)")
        for i in range(1, 9):
            a(f"aLambda[8,{i}] := aP_term_diag[{i}] * (aX_pred[8,{i}] - arX_ref[{i}]);")

        a("")
        a(f"(* Costates for k = 7 down to 1: lambda[k, i] = Q[i]*(x_pred[k,i]-x_ref[i]) + Sum(A[m,i]*lambda[k+1,m]) *)")
        for k in range(7, 0, -1):
            a(f"(* Horizon Step k = {k} *)")
            for i in range(1, 9):
                at_terms = " + ".join([f"(aA_mat[{m},{i}] * aLambda[{k+1},{m}])" for m in range(1, 9)])
                a(f"aLambda[{k},{i}] := (aQ_diag[{i}] * (aX_pred[{k},{i}] - arX_ref[{i}])) + ({at_terms});")

        a("")
        a(f"(* --- Pass {pgd_iter}.C: Gradient Evaluation, Box Projection & Slew Rate Limits --- *)")
        for k in range(1, 9):
            a(f"(* Control Horizon Step k = {k} *)")
            for m in range(1, 7):
                bt_terms = " + ".join([f"(aB_mat[{i},{m}] * aLambda[{k},{i}])" for i in range(1, 9)])
                if k == 1:
                    slew_term = f"(aR_delta_diag[{m}] * (aU_seq[1,{m}] - arU_prev[{m}]))"
                else:
                    slew_term = f"(aR_delta_diag[{m}] * (aU_seq[{k},{m}] - aU_seq[{k-1},{m}]))"
                a(f"rTmp_Grad := (aR_diag[{m}] * (aU_seq[{k},{m}] - arU_ref[{m}])) + {slew_term} + ({bt_terms});")
                a(f"rTmp_Term := aU_seq[{k},{m}] - (rMPC_StepSize_alpha * rTmp_Grad);")
                a(f"(* Apply Box Saturation Limits *)")
                a(f"rTmp_Term := MAX(arU_BoxMin[{m}], MIN(arU_BoxMax[{m}], rTmp_Term));")
                a(f"(* Apply Actuator Slew Rate Limiter *)")
                if k == 1:
                    a(f"rTmp_DeltaU := rTmp_Term - arU_prev[{m}];")
                    a(f"IF rTmp_DeltaU > arU_SlewMax[{m}] THEN")
                    a(f"    aU_seq[1,{m}] := arU_prev[{m}] + arU_SlewMax[{m}];")
                    a(f"ELSIF rTmp_DeltaU < (-arU_SlewMax[{m}]) THEN")
                    a(f"    aU_seq[1,{m}] := arU_prev[{m}] - arU_SlewMax[{m}];")
                    a(f"ELSE")
                    a(f"    aU_seq[1,{m}] := rTmp_Term;")
                    a(f"END_IF;")
                else:
                    a(f"rTmp_DeltaU := rTmp_Term - aU_seq[{k-1},{m}];")
                    a(f"IF rTmp_DeltaU > arU_SlewMax[{m}] THEN")
                    a(f"    aU_seq[{k},{m}] := aU_seq[{k-1},{m}] + arU_SlewMax[{m}];")
                    a(f"ELSIF rTmp_DeltaU < (-arU_SlewMax[{m}]) THEN")
                    a(f"    aU_seq[{k},{m}] := aU_seq[{k-1},{m}] - arU_SlewMax[{m}];")
                    a(f"ELSE")
                    a(f"    aU_seq[{k},{m}] := rTmp_Term;")
                    a(f"END_IF;")
            a("")

    a("(* ======================================================================== *)")
    a("(* FINAL CONVERGED HORIZON ROLLOUT & TOTAL QUADRATIC COST EVALUATION        *)")
    a("(* ======================================================================== *)")
    a("rMPC_StageCost := 0.0;")
    a("rMPC_TerminalCost := 0.0;")
    a("")
    for k in range(1, 9):
        a(f"(* Step k = {k} Forward State Propagation *)")
        for i in range(1, 9):
            if k == 1:
                a_terms = " + ".join([f"(aA_mat[{i},{m}] * arX_hat[{m}])" for m in range(1, 9)])
            else:
                a_terms = " + ".join([f"(aA_mat[{i},{m}] * aX_pred[{k-1},{m}])" for m in range(1, 9)])
            b_terms = " + ".join([f"(aB_mat[{i},{m}] * aU_seq[{k},{m}])" for m in range(1, 7)])
            a(f"aX_pred[{k},{i}] := ({a_terms}) + ({b_terms});")

        a(f"(* Stage Cost Contribution at Step {k} *)")
        q_err_terms = " + ".join([f"(aQ_diag[{i}] * (aX_pred[{k},{i}] - arX_ref[{i}]) * (aX_pred[{k},{i}] - arX_ref[{i}]))" for i in range(1, 9)])
        r_u_terms = " + ".join([f"(aR_diag[{m}] * (aU_seq[{k},{m}] - arU_ref[{m}]) * (aU_seq[{k},{m}] - arU_ref[{m}]))" for m in range(1, 7)])
        if k == 1:
            r_du_terms = " + ".join([f"(aR_delta_diag[{m}] * (aU_seq[1,{m}] - arU_prev[{m}]) * (aU_seq[1,{m}] - arU_prev[{m}]))" for m in range(1, 7)])
        else:
            r_du_terms = " + ".join([f"(aR_delta_diag[{m}] * (aU_seq[{k},{m}] - aU_seq[{k-1},{m}]) * (aU_seq[{k},{m}] - aU_seq[{k-1},{m}]))" for m in range(1, 7)])
        a(f"rMPC_StageCost := rMPC_StageCost + ({q_err_terms}) + ({r_u_terms}) + ({r_du_terms});")
        a("")

    a("(* Terminal Penalty at Horizon Step N=8 *)")
    p_err_terms = " + ".join([f"(aP_term_diag[{i}] * (aX_pred[8,{i}] - arX_ref[{i}]) * (aX_pred[8,{i}] - arX_ref[{i}]))" for i in range(1, 9)])
    a(f"rMPC_TerminalCost := {p_err_terms};")
    a("rMPC_ObjectiveCost := (0.5 * rMPC_StageCost) + (0.5 * rMPC_TerminalCost);")
    a("")

    a("(* --- 3.3 First Control Action Extraction & Physical Actuation Mapping --- *)")
    for m in range(1, 7):
        a(f"arU_curr[{m}] := aU_seq[1,{m}];")

    a("")
    a("(* Map MPC Optimal Inputs to Physical System Actuators *)")
    a("(* u[1]: Robot Tool Normal Z-Velocity Correction -> Integrate into DeltaZ Offset *)")
    a("IF bOut_FT_ContactEstablished AND (iState_PackML = cPACKML_EXECUTE) THEN")
    a("    rOut_Robot_DeltaZ_mm := rOut_Robot_DeltaZ_mm + (arU_curr[1] * rDt_s);")
    a("    rOut_Robot_DeltaZ_mm := MAX(-10.0, MIN(10.0, rOut_Robot_DeltaZ_mm));")
    a("ELSE")
    a("    rOut_Robot_DeltaZ_mm := 0.0;")
    a("END_IF;")
    a("")
    a("(* u[2]: Robot Lateral Seam Tracking Offset DeltaY *)")
    a("rOut_Robot_DeltaY_mm := MAX(-4.0, MIN(4.0, arU_curr[2]));")
    a("")
    a("(* u[3]: Robot Tool Pitch / Tilt Correction *)")
    a("rOut_Robot_DeltaPitch_deg := MAX(-5.0, MIN(5.0, arU_curr[3]));")
    a("")
    a("(* u[4]: Robot TCP Feedrate Override [%] *)")
    a("rOut_Robot_FeedOverride_Pct := MAX(10.0, MIN(110.0, arU_curr[4]));")
    a("")
    a("(* u[5]: Polyurethane Mastic Gear Pump Speed Command [rpm] *)")
    a("IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Hem_Pass1_PreHemActive AND NOT bIn_DryRunMode THEN")
    a("    rOut_Mastic_PumpRPM_SP := MAX(0.0, MIN(220.0, arU_curr[5]));")
    a("ELSE")
    a("    rOut_Mastic_PumpRPM_SP := 0.0;")
    a("END_IF;")
    a("")
    a("(* u[6]: Anvil Hydraulic Fixture Clamping Pressure Setpoint [bar] *)")
    a("rTmp_A := MAX(50.0, MIN(250.0, arU_curr[6]));")
    a("bOut_Anvil_ClampCloseCmd := (iState_PackML = cPACKML_EXECUTE) OR (iState_PackML = cPACKML_STARTING);")
    a("")
    a("(* Store u_curr into u_prev for Next Scan Cycle *)")
    for m in range(1, 7):
        a(f"arU_prev[{m}] := arU_curr[{m}];")

    a("")
    a("(* Track Force Tracking Deviation Error *)")
    a("rOut_FT_ForceTrackingError_N := arX_ref[1] - rOut_FT_ActiveNormalForce_N;")
    a("bOut_Robot_PathCorrectionValid := (rIn_Laser_OpticalConfidence_Pct > 70.0) AND NOT bIn_Laser_TargetTrackLost;")
    a("")

    return "\n".join(lines)
