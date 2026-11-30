"""
Phase 3: Receding-Horizon MPC Optimization (N=8) with Unrolled PGD,
Adjoint Costate Backpropagation, Box Bounds & Slew-Rate Projection
"""
from p0_config import banner


def build_mpc() -> str:
    parts = []
    parts.append(banner(
        "PHASE 3: RECEDING-HORIZON MPC OPTIMIZER (N=8) WITH UNROLLED PROJECTED GRADIENT DESCENT",
        "QUADRATIC STAGE COST Q, TERMINAL COST P, MOVE-SUPPRESSION R, BOX & SLEW PROJECTION"
    ))

    # Dynamic reference vector assembly based on PackML active phase
    parts.append(
        "(* --- DYNAMIC TRAJECTORY REFERENCE GENERATOR x_ref[1..8] --- *)\n"
        "IF (iPackML_State = 6) AND (iPackML_SubStep >= 200) AND (iPackML_SubStep < 300) THEN\n"
        "    (* Active 6 kW Laser Busbar Wobble-Welding Phase *)\n"
        "    vecX_Ref[1] := lrTargetMeltTemp_degC;   (* Target melt pool temp [deg C] *)\n"
        "    vecX_Ref[2] := lrTargetKeyholeDepth_um; (* Target keyhole depth [um] *)\n"
        "    vecX_Ref[3] := 180.0;                   (* Nominal busbar thermal diffusion [deg C] *)\n"
        "    vecX_Ref[4] := 0.0;                     (* Zero dynamic focal shift error [um] *)\n"
        "ELSE\n"
        "    (* Standby / Pre-Weld / Post-Weld Laser Idle *)\n"
        "    vecX_Ref[1] := lrBusbarSeamTemp_degC;\n"
        "    vecX_Ref[2] := 0.0;\n"
        "    vecX_Ref[3] := lrBusbarSeamTemp_degC;\n"
        "    vecX_Ref[4] := 0.0;\n"
        "END_IF;\n\n"
        "IF (iPackML_State = 6) AND (iPackML_SubStep >= 100) AND (iPackML_SubStep < 200) THEN\n"
        "    (* Active 2K Polyurethane Gap Filler Extrusion Phase *)\n"
        "    vecX_Ref[5] := lrTargetPastePressA_bar; (* Part-A manifold pressure [bar] *)\n"
        "    vecX_Ref[6] := lrTargetPastePressB_bar; (* Part-B manifold pressure [bar] *)\n"
        "ELSE\n"
        "    vecX_Ref[5] := 4.0;                     (* Recirculation standby pressure [bar] *)\n"
        "    vecX_Ref[6] := 4.0;\n"
        "END_IF;\n"
        "vecX_Ref[7] := lrTargetPasteTemp_degC;      (* Thermal paste conditioning temp [deg C] *)\n"
        "IF (iPackML_State = 6) AND (iPackML_SubStep >= 50) AND (iPackML_SubStep < 350) THEN\n"
        "    vecX_Ref[8] := 42.5;                    (* Locked pneumatic clamp LVDT datum [mm] *)\n"
        "ELSE\n"
        "    vecX_Ref[8] := 0.0;                     (* Retracted clamp datum [mm] *)\n"
        "END_IF;\n\n"
    )

    # Warm-start horizon shift U[k] <- U[k+1]
    parts.append(
        "(* --- RECEDING HORIZON WARM-START SHIFT U[k] <- U[k+1] --- *)\n"
        "FOR iLoopK := 0 TO 6 DO\n"
        "    FOR iLoopIdx := 1 TO 8 DO\n"
        "        matU_Horizon[iLoopK, iLoopIdx] := matU_Horizon[iLoopK + 1, iLoopIdx];\n"
        "    END_FOR;\n"
        "END_FOR;\n"
        "FOR iLoopIdx := 1 TO 8 DO\n"
        "    matU_Horizon[7, iLoopIdx] := matU_Horizon[6, iLoopIdx];\n"
        "    matX_Horizon[0, iLoopIdx] := vecX_Est[iLoopIdx];\n"
        "END_FOR;\n\n"
    )

    # Unrolled 4-Iteration Projected Gradient Descent Solver over N=8 horizon
    parts.append("(* --- UNROLLED PROJECTED GRADIENT DESCENT (4 PGD ITERATIONS x N=8 HORIZON) --- *)\n")
    parts.append("IF bMpcAutoMode AND (iPackML_State = 6) AND bLaserInterlockPermissive THEN\n")
    parts.append("    FOR iMpcIter := 1 TO 4 DO\n")

    # Forward rollout k = 0..7
    parts.append("        (* 1. Unrolled Forward Model Rollout X[k+1] = A(k)*X[k] + B(k)*U[k] for k = 0..7 *)\n")
    for k in range(8):
        parts.append(f"        (* Horizon Stage k = {k} -> {k+1} *)\n")
        for r in range(8):
            ax = " + ".join([f"(matA_Dyn[{r+1},{c+1}] * matX_Horizon[{k},{c+1}])" for c in range(8)])
            bu = " + ".join([f"(matB_Dyn[{r+1},{c+1}] * matU_Horizon[{k},{c+1}])" for c in range(8)])
            parts.append(f"        matX_Horizon[{k+1},{r+1}] := {ax} + {bu};\n")
        parts.append("\n")

    # Tracking error E[k] = X[k] - X_ref for k = 0..8
    parts.append("        (* 2. Trajectory Tracking Error Computation E[k] = X[k] - X_ref for k = 0..8 *)\n")
    for k in range(9):
        err_line = "        " + " ".join([f"matE_Horizon[{k},{r+1}] := matX_Horizon[{k},{r+1}] - vecX_Ref[{r+1}];" for r in range(8)])
        parts.append(err_line + "\n")
    parts.append("\n")

    # Terminal Adjoint Costate Lambda[8] = P * E[8]
    parts.append("        (* 3. Terminal Adjoint Costate Initialization Lambda[8] = P * E[8] *)\n")
    for r in range(8):
        pe = " + ".join([f"(matP_Term[{r+1},{c+1}] * matE_Horizon[8,{c+1}])" for c in range(8)])
        parts.append(f"        matLambda[8,{r+1}] := {pe};\n")
    parts.append("\n")

    # Backward Adjoint Costate Propagation k = 7 down to 0: Lambda[k] = Q*E[k] + A^T * Lambda[k+1]
    parts.append("        (* 4. Backward Adjoint Costate Propagation Lambda[k] = Q*E[k] + A^T * Lambda[k+1] *)\n")
    for k in range(7, -1, -1):
        parts.append(f"        (* Backward Costate Stage k = {k} *)\n")
        for r in range(8):
            qe = " + ".join([f"(matQ_State[{r+1},{c+1}] * matE_Horizon[{k},{c+1}])" for c in range(8)])
            at_lam = " + ".join([f"(matA_Dyn[{c+1},{r+1}] * matLambda[{k+1},{c+1}])" for c in range(8)])
            parts.append(f"        matLambda[{k},{r+1}] := ({qe}) + ({at_lam});\n")
        parts.append("\n")

    # Objective Gradient dJ/dU[k] = R*(U[k] - U[k-1]) + B^T * Lambda[k+1]
    parts.append("        (* 5. Explicit Input Gradient dJ/dU[k] = R*dU[k] + B^T * Lambda[k+1] for k = 0..7 *)\n")
    for k in range(8):
        parts.append(f"        (* Gradient Stage k = {k} *)\n")
        for r in range(8):
            if k == 0:
                rdu = " + ".join([f"(matR_Input[{r+1},{c+1}] * (matU_Horizon[0,{c+1}] - vecU_Prev[{c+1}]))" for c in range(8)])
            else:
                rdu = " + ".join([f"(matR_Input[{r+1},{c+1}] * (matU_Horizon[{k},{c+1}] - matU_Horizon[{k-1},{c+1}]))" for c in range(8)])
            bt_lam = " + ".join([f"(matB_Dyn[{c+1},{r+1}] * matLambda[{k+1},{c+1}])" for c in range(8)])
            parts.append(f"        matGradU[{k},{r+1}] := ({rdu}) + ({bt_lam});\n")
        parts.append("\n")

    # PGD Update + Box & Slew-Rate Projection
    parts.append(
        "        (* 6. Projected Gradient Descent Step + Box & Actuator Slew-Rate Projection *)\n"
        "        FOR iLoopK := 0 TO 7 DO\n"
        "            FOR iLoopIdx := 1 TO 8 DO\n"
        "                matU_Horizon[iLoopK, iLoopIdx] := matU_Horizon[iLoopK, iLoopIdx] - (lrMpcStepSize * matGradU[iLoopK, iLoopIdx]);\n"
        "                IF iLoopK = 0 THEN\n"
        "                    IF (matU_Horizon[0, iLoopIdx] - vecU_Prev[iLoopIdx]) > vecDU_Max[iLoopIdx] THEN\n"
        "                        matU_Horizon[0, iLoopIdx] := vecU_Prev[iLoopIdx] + vecDU_Max[iLoopIdx];\n"
        "                    ELSIF (matU_Horizon[0, iLoopIdx] - vecU_Prev[iLoopIdx]) < -vecDU_Max[iLoopIdx] THEN\n"
        "                        matU_Horizon[0, iLoopIdx] := vecU_Prev[iLoopIdx] - vecDU_Max[iLoopIdx];\n"
        "                    END_IF;\n"
        "                ELSE\n"
        "                    IF (matU_Horizon[iLoopK, iLoopIdx] - matU_Horizon[iLoopK - 1, iLoopIdx]) > vecDU_Max[iLoopIdx] THEN\n"
        "                        matU_Horizon[iLoopK, iLoopIdx] := matU_Horizon[iLoopK - 1, iLoopIdx] + vecDU_Max[iLoopIdx];\n"
        "                    ELSIF (matU_Horizon[iLoopK, iLoopIdx] - matU_Horizon[iLoopK - 1, iLoopIdx]) < -vecDU_Max[iLoopIdx] THEN\n"
        "                        matU_Horizon[iLoopK, iLoopIdx] := matU_Horizon[iLoopK - 1, iLoopIdx] - vecDU_Max[iLoopIdx];\n"
        "                    END_IF;\n"
        "                END_IF;\n"
        "                IF matU_Horizon[iLoopK, iLoopIdx] < vecU_Min[iLoopIdx] THEN\n"
        "                    matU_Horizon[iLoopK, iLoopIdx] := vecU_Min[iLoopIdx];\n"
        "                ELSIF matU_Horizon[iLoopK, iLoopIdx] > vecU_Max[iLoopIdx] THEN\n"
        "                    matU_Horizon[iLoopK, iLoopIdx] := vecU_Max[iLoopIdx];\n"
        "                END_IF;\n"
        "            END_FOR;\n"
        "        END_FOR;\n"
    )
    parts.append("    END_FOR;\n\n")

    # Explicit Quadratic Cost Evaluation J = Stage + Terminal + Move
    parts.append(
        "    (* --- EXPLICIT QUADRATIC OBJECTIVE COST EVALUATION J = J_stage + J_term + J_move --- *)\n"
        "    lrMpcStageCost := 0.0;\n"
        "    lrMpcMoveCost  := 0.0;\n"
        "    FOR iLoopK := 0 TO 7 DO\n"
        "        FOR iLoopIdx := 1 TO 8 DO\n"
        "            lrMpcStageCost := lrMpcStageCost + 0.5 * matQ_State[iLoopIdx, iLoopIdx] * matE_Horizon[iLoopK, iLoopIdx] * matE_Horizon[iLoopK, iLoopIdx];\n"
        "            IF iLoopK = 0 THEN\n"
        "                lrMpcMoveCost := lrMpcMoveCost + 0.5 * matR_Input[iLoopIdx, iLoopIdx] * (matU_Horizon[0, iLoopIdx] - vecU_Prev[iLoopIdx]) * (matU_Horizon[0, iLoopIdx] - vecU_Prev[iLoopIdx]);\n"
        "            ELSE\n"
        "                lrMpcMoveCost := lrMpcMoveCost + 0.5 * matR_Input[iLoopIdx, iLoopIdx] * (matU_Horizon[iLoopK, iLoopIdx] - matU_Horizon[iLoopK - 1, iLoopIdx]) * (matU_Horizon[iLoopK, iLoopIdx] - matU_Horizon[iLoopK - 1, iLoopIdx]);\n"
        "            END_IF;\n"
        "        END_FOR;\n"
        "    END_FOR;\n"
        "    lrMpcTermCost := 0.0;\n"
        "    FOR iLoopIdx := 1 TO 8 DO\n"
        "        lrMpcTermCost := lrMpcTermCost + 0.5 * matP_Term[iLoopIdx, iLoopIdx] * matE_Horizon[8, iLoopIdx] * matE_Horizon[8, iLoopIdx];\n"
        "    END_FOR;\n"
        "    lrMpcObjectiveCost := lrMpcStageCost + lrMpcTermCost + lrMpcMoveCost;\n\n"
        "    (* Bumpless Shadow Tracking Filter *)\n"
        "    lrMpcBumplessTrack_u1 := matU_Horizon[0, 1];\n"
        "    lrMpcBumplessTrack_u5 := matU_Horizon[0, 5];\n"
        "    lrMpcBumplessTrack_u6 := matU_Horizon[0, 6];\n"
    )
    parts.append(
        "ELSE\n"
        "    (* --- MANUAL / NON-EXECUTE BUMPLESS TRACKING MODE --- *)\n"
        "    lrMpcBumplessTrack_u1 := lrTargetWeldPower_kW + lrManualLaserTrim_kW;\n"
        "    lrMpcBumplessTrack_u5 := 45.0 + lrManualPumpTrim_rpm;\n"
        "    lrMpcBumplessTrack_u6 := 45.0 + lrManualPumpTrim_rpm;\n"
        "    FOR iLoopK := 0 TO 7 DO\n"
        "        matU_Horizon[iLoopK, 1] := lrMpcBumplessTrack_u1;\n"
        "        matU_Horizon[iLoopK, 2] := 350.0;\n"
        "        matU_Horizon[iLoopK, 3] := 0.0;\n"
        "        matU_Horizon[iLoopK, 4] := 50.0;\n"
        "        matU_Horizon[iLoopK, 5] := lrMpcBumplessTrack_u5;\n"
        "        matU_Horizon[iLoopK, 6] := lrMpcBumplessTrack_u6;\n"
        "        matU_Horizon[iLoopK, 7] := 35.0;\n"
        "        matU_Horizon[iLoopK, 8] := 6.0;\n"
        "    END_FOR;\n"
        "    lrMpcObjectiveCost := 0.0;\n"
        "END_IF;\n\n"
    )
    return "".join(parts)
