"""
mod_04_mpc.py
Generates PHASE 3: Receding-Horizon Model Predictive Control (MPC) with
Unrolled N=8 Horizon Rollout, Exact Adjoint Costate Backpropagation,
Projected Gradient Descent (PGD Pass 1 fully unrolled + Pass 2/3 loop),
Box & Slew-Rate Constraints, and 3-Zone Peltier + Piezo Bumpless Actuation.
"""

def generate_phase3_mpc() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) VIA UNROLLED PGD          *)")
    a("(*          Minimize J = Sum_{k=0..7}[e^T Q e + u^T R u + du^T R_d du]        *)")
    a("(*                       + e_8^T P e_8                                        *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 3.1 Thermal Ramp Slew-Limiter (-40.0 to +150.0 [deg C], max 0.35 [C/s]) --- *)")
    a("rTmp1 := rRecipeTempSP_degC;")
    a("IF rTmp1 < -40.0 THEN rTmp1 := -40.0; ELSIF rTmp1 > 150.0 THEN rTmp1 := 150.0; END_IF;")
    a("rTmp2 := rTmp1 - rTempRampTarget_degC;")
    a("rTmp3 := 0.35 * rDt; (* Max thermal ramp 0.35 [deg C/s] = 21.0 [deg C/min] *)")
    a("IF rTmp2 > rTmp3 THEN")
    a("    rTempRampTarget_degC := rTempRampTarget_degC + rTmp3;")
    a("ELSIF rTmp2 < -rTmp3 THEN")
    a("    rTempRampTarget_degC := rTempRampTarget_degC - rTmp3;")
    a("ELSE")
    a("    rTempRampTarget_degC := rTmp1;")
    a("END_IF;")
    a("")
    a("(* --- 3.2 Construct N=8 Reference Trajectory arrX_Ref[0..8, 1..8] --- *)")
    for k in range(9):
        a(f"arrX_Ref[{k}, 1] := rTempRampTarget_degC;")
        a(f"arrX_Ref[{k}, 2] := rTempRampTarget_degC;")
        a(f"arrX_Ref[{k}, 3] := rTempRampTarget_degC;")
        a(f"arrX_Ref[{k}, 4] := 0.0; (* Zero wafer warpage target [um] *)")
        a(f"arrX_Ref[{k}, 5] := 0.0; (* Zero Hexapod X error [um] *)")
        a(f"arrX_Ref[{k}, 6] := 0.0; (* Zero Hexapod Y error [um] *)")
        a(f"IF (iPackML_State = 7) AND (iExecSubStep >= 10) AND (iExecSubStep <= 16) THEN")
        a(f"    arrX_Ref[{k}, 7] := rRecipeOverdrive_um;")
        a(f"    arrX_Ref[{k}, 8] := rRecipeContactForce_N;")
        a(f"ELSE")
        a(f"    arrX_Ref[{k}, 7] := 0.0;")
        a(f"    arrX_Ref[{k}, 8] := 0.0;")
        a(f"END_IF;")
    a("")

    a("(* --- 3.3 Warm-Start Horizon Control Sequence U_Hor[0..7, 1..6] via Time-Shift --- *)")
    for k in range(7):
        for u in range(1, 7):
            a(f"arrU_Hor[{k}, {u}] := arrU_Hor[{k+1}, {u}];")
    for u in range(1, 7):
        a(f"arrU_Hor[7, {u}] := arrU_Hor[6, {u}];")
    a("")

    a("(* Seed Horizon Root State x_hor[0] from State-Space Observer Estimate *)")
    for i in range(1, 9):
        a(f"arrX_Hor[0, {i}] := arrX_Est[{i}];")
    a("")

    a("(* ========================================================================== *)")
    a("(* MPC PGD PASS #1 (FULLY UNROLLED N=8 FORWARD ROLLOUT & COSTATE BACKPROP)    *)")
    a("(* ========================================================================== *)")
    a("")
    for k in range(8):
        a(f"(* --- Forward Rollout Stage k = {k} -> {k+1} --- *)")
        for i in range(1, 9):
            a(f"arrX_Hor[{k+1}, {i}] :=")
            for j in range(1, 9):
                a(f"    (arrA[{i}, {j}] * arrX_Hor[{k}, {j}]) +")
            for j in range(1, 7):
                a(f"    (arrB[{i}, {j}] * arrU_Hor[{k}, {j}]) +")
            for j in range(1, 5):
                sep = ";" if j == 4 else " +"
                a(f"    (arrEw[{i}, {j}] * arrW_Dist[{j}]){sep}")
        a("")

    a("(* --- Terminal Adjoint Costate lambda[8] = P_Term * (x_hor[8] - x_ref[8]) --- *)")
    for i in range(1, 9):
        a(f"arrLambda[8, {i}] :=")
        for j in range(1, 9):
            sep = ";" if j == 8 else " +"
            a(f"    (arrP_Term[{i}, {j}] * (arrX_Hor[8, {j}] - arrX_Ref[8, {j}])){sep}")
    a("")

    for k in range(7, -1, -1):
        a(f"(* --- Backward Adjoint Costate Stage k = {k} --- *)")
        for i in range(1, 9):
            a(f"arrLambda[{k}, {i}] :=")
            for j in range(1, 9):
                a(f"    (arrQ[{i}, {j}] * (arrX_Hor[{k}, {j}] - arrX_Ref[{k}, {j}])) +")
            for j in range(1, 9):
                sep = ";" if j == 8 else " +"
                a(f"    (arrA[{j}, {i}] * arrLambda[{k+1}, {j}]){sep}")
        a("")

    a("(* --- Hamiltonian Gradient Evaluation & Box/Slew Projection (PGD Pass #1) --- *)")
    a("rMPC_GradNorm := 0.0;")
    for k in range(8):
        a(f"(* Control Stage k = {k} *)")
        for u in range(1, 7):
            a(f"arrGradU[{k}, {u}] :=")
            for m in range(1, 7):
                a(f"    (arrR[{u}, {m}] * arrU_Hor[{k}, {m}]) +")
            if k == 0:
                a(f"    (arrR_Delta[{u}, {u}] * (arrU_Hor[0, {u}] - arrU_Prev[{u}])) +")
            else:
                a(f"    (arrR_Delta[{u}, {u}] * (arrU_Hor[{k}, {u}] - arrU_Hor[{k-1}, {u}])) +")
            for i in range(1, 9):
                sep = ";" if i == 8 else " +"
                a(f"    (arrB[{i}, {u}] * arrLambda[{k+1}, {i}]){sep}")
            a(f"rMPC_GradNorm := rMPC_GradNorm + (arrGradU[{k}, {u}] * arrGradU[{k}, {u}]);")
            step_scale = "0.008" if u <= 3 else ("0.002" if u <= 5 else "0.020")
            a(f"arrU_Hor[{k}, {u}] := arrU_Hor[{k}, {u}] - ({step_scale} * arrGradU[{k}, {u}]);")
            a(f"IF arrU_Hor[{k}, {u}] < arrU_Min[{u}] THEN arrU_Hor[{k}, {u}] := arrU_Min[{u}];")
            a(f"ELSIF arrU_Hor[{k}, {u}] > arrU_Max[{u}] THEN arrU_Hor[{k}, {u}] := arrU_Max[{u}]; END_IF;")
            ref_prev = f"arrU_Prev[{u}]" if k == 0 else f"arrU_Hor[{k-1}, {u}]"
            a(f"rTmp4 := arrU_Hor[{k}, {u}] - {ref_prev};")
            a(f"IF rTmp4 > arrDU_Max[{u}] THEN arrU_Hor[{k}, {u}] := {ref_prev} + arrDU_Max[{u}];")
            a(f"ELSIF rTmp4 < -arrDU_Max[{u}] THEN arrU_Hor[{k}, {u}] := {ref_prev} - arrDU_Max[{u}]; END_IF;")
        a("")

    a("(* ========================================================================== *)")
    a("(* MPC PGD PASSES #2..#4: DETERMINISTIC REFINEMENT & PROJECTION LOOP          *)")
    a("(* ========================================================================== *)")
    a("FOR iIdx3 := 2 TO 4 DO")
    a("    (* Forward N=8 Rollout *)")
    a("    FOR iIdx1 := 0 TO 7 DO")
    a("        FOR iIdx2 := 1 TO 8 DO")
    a("            rTmp1 := 0.0;")
    a("            rTmp1 := rTmp1 + (arrA[iIdx2,1]*arrX_Hor[iIdx1,1]) + (arrA[iIdx2,2]*arrX_Hor[iIdx1,2]) + (arrA[iIdx2,3]*arrX_Hor[iIdx1,3]) + (arrA[iIdx2,4]*arrX_Hor[iIdx1,4]);")
    a("            rTmp1 := rTmp1 + (arrA[iIdx2,5]*arrX_Hor[iIdx1,5]) + (arrA[iIdx2,6]*arrX_Hor[iIdx1,6]) + (arrA[iIdx2,7]*arrX_Hor[iIdx1,7]) + (arrA[iIdx2,8]*arrX_Hor[iIdx1,8]);")
    a("            rTmp1 := rTmp1 + (arrB[iIdx2,1]*arrU_Hor[iIdx1,1]) + (arrB[iIdx2,2]*arrU_Hor[iIdx1,2]) + (arrB[iIdx2,3]*arrU_Hor[iIdx1,3]);")
    a("            rTmp1 := rTmp1 + (arrB[iIdx2,4]*arrU_Hor[iIdx1,4]) + (arrB[iIdx2,5]*arrU_Hor[iIdx1,5]) + (arrB[iIdx2,6]*arrU_Hor[iIdx1,6]);")
    a("            rTmp1 := rTmp1 + (arrEw[iIdx2,1]*arrW_Dist[1]) + (arrEw[iIdx2,2]*arrW_Dist[2]) + (arrEw[iIdx2,3]*arrW_Dist[3]) + (arrEw[iIdx2,4]*arrW_Dist[4]);")
    a("            arrX_Hor[iIdx1 + 1, iIdx2] := rTmp1;")
    a("        END_FOR;")
    a("    END_FOR;")
    a("    (* Terminal Costate *)")
    a("    FOR iIdx2 := 1 TO 8 DO")
    a("        rTmp2 := 0.0;")
    a("        rTmp2 := rTmp2 + (arrP_Term[iIdx2,1]*(arrX_Hor[8,1]-arrX_Ref[8,1])) + (arrP_Term[iIdx2,2]*(arrX_Hor[8,2]-arrX_Ref[8,2]));")
    a("        rTmp2 := rTmp2 + (arrP_Term[iIdx2,3]*(arrX_Hor[8,3]-arrX_Ref[8,3])) + (arrP_Term[iIdx2,4]*(arrX_Hor[8,4]-arrX_Ref[8,4]));")
    a("        rTmp2 := rTmp2 + (arrP_Term[iIdx2,5]*(arrX_Hor[8,5]-arrX_Ref[8,5])) + (arrP_Term[iIdx2,6]*(arrX_Hor[8,6]-arrX_Ref[8,6]));")
    a("        rTmp2 := rTmp2 + (arrP_Term[iIdx2,7]*(arrX_Hor[8,7]-arrX_Ref[8,7])) + (arrP_Term[iIdx2,8]*(arrX_Hor[8,8]-arrX_Ref[8,8]));")
    a("        arrLambda[8, iIdx2] := rTmp2;")
    a("    END_FOR;")
    a("    (* Backward Adjoint Pass *)")
    a("    FOR iIdx1 := 7 TO 0 BY -1 DO")
    a("        FOR iIdx2 := 1 TO 8 DO")
    a("            rTmp2 := (arrQ[iIdx2,1]*(arrX_Hor[iIdx1,1]-arrX_Ref[iIdx1,1])) + (arrQ[iIdx2,2]*(arrX_Hor[iIdx1,2]-arrX_Ref[iIdx1,2]));")
    a("            rTmp2 := rTmp2 + (arrQ[iIdx2,3]*(arrX_Hor[iIdx1,3]-arrX_Ref[iIdx1,3])) + (arrQ[iIdx2,4]*(arrX_Hor[iIdx1,4]-arrX_Ref[iIdx1,4]));")
    a("            rTmp2 := rTmp2 + (arrQ[iIdx2,5]*(arrX_Hor[iIdx1,5]-arrX_Ref[iIdx1,5])) + (arrQ[iIdx2,6]*(arrX_Hor[iIdx1,6]-arrX_Ref[iIdx1,6]));")
    a("            rTmp2 := rTmp2 + (arrQ[iIdx2,7]*(arrX_Hor[iIdx1,7]-arrX_Ref[iIdx1,7])) + (arrQ[iIdx2,8]*(arrX_Hor[iIdx1,8]-arrX_Ref[iIdx1,8]));")
    a("            rTmp2 := rTmp2 + (arrA[1,iIdx2]*arrLambda[iIdx1+1,1]) + (arrA[2,iIdx2]*arrLambda[iIdx1+1,2]) + (arrA[3,iIdx2]*arrLambda[iIdx1+1,3]) + (arrA[4,iIdx2]*arrLambda[iIdx1+1,4]);")
    a("            rTmp2 := rTmp2 + (arrA[5,iIdx2]*arrLambda[iIdx1+1,5]) + (arrA[6,iIdx2]*arrLambda[iIdx1+1,6]) + (arrA[7,iIdx2]*arrLambda[iIdx1+1,7]) + (arrA[8,iIdx2]*arrLambda[iIdx1+1,8]);")
    a("            arrLambda[iIdx1, iIdx2] := rTmp2;")
    a("        END_FOR;")
    a("    END_FOR;")
    a("    (* Gradient Descent & Constraint Projection *)")
    a("    rMPC_GradNorm := 0.0;")
    a("    FOR iIdx1 := 0 TO 7 DO")
    a("        FOR iIdx2 := 1 TO 6 DO")
    a("            rTmp3 := (arrR[iIdx2,iIdx2] * arrU_Hor[iIdx1,iIdx2]);")
    a("            IF iIdx1 = 0 THEN")
    a("                rTmp3 := rTmp3 + (arrR_Delta[iIdx2,iIdx2] * (arrU_Hor[0,iIdx2] - arrU_Prev[iIdx2]));")
    a("            ELSE")
    a("                rTmp3 := rTmp3 + (arrR_Delta[iIdx2,iIdx2] * (arrU_Hor[iIdx1,iIdx2] - arrU_Hor[iIdx1-1,iIdx2]));")
    a("            END_IF;")
    a("            rTmp3 := rTmp3 + (arrB[1,iIdx2]*arrLambda[iIdx1+1,1]) + (arrB[2,iIdx2]*arrLambda[iIdx1+1,2]) + (arrB[3,iIdx2]*arrLambda[iIdx1+1,3]) + (arrB[4,iIdx2]*arrLambda[iIdx1+1,4]);")
    a("            rTmp3 := rTmp3 + (arrB[5,iIdx2]*arrLambda[iIdx1+1,5]) + (arrB[6,iIdx2]*arrLambda[iIdx1+1,6]) + (arrB[7,iIdx2]*arrLambda[iIdx1+1,7]) + (arrB[8,iIdx2]*arrLambda[iIdx1+1,8]);")
    a("            arrGradU[iIdx1, iIdx2] := rTmp3;")
    a("            rMPC_GradNorm := rMPC_GradNorm + (rTmp3 * rTmp3);")
    a("            arrU_Hor[iIdx1, iIdx2] := arrU_Hor[iIdx1, iIdx2] - (0.006 * rTmp3);")
    a("            IF arrU_Hor[iIdx1, iIdx2] < arrU_Min[iIdx2] THEN arrU_Hor[iIdx1, iIdx2] := arrU_Min[iIdx2];")
    a("            ELSIF arrU_Hor[iIdx1, iIdx2] > arrU_Max[iIdx2] THEN arrU_Hor[iIdx1, iIdx2] := arrU_Max[iIdx2]; END_IF;")
    a("        END_FOR;")
    a("    END_FOR;")
    a("END_FOR;")
    a("")

    a("(* --- 3.4 Exact Unrolled Quadratic Cost Evaluation J_total = J_stage + J_term --- *)")
    a("rMPC_StageCost := 0.0;")
    for k in range(8):
        for i in range(1, 9):
            a(f"rMPC_StageCost := rMPC_StageCost + (arrQ[{i}, {i}] * (arrX_Hor[{k}, {i}] - arrX_Ref[{k}, {i}]) * (arrX_Hor[{k}, {i}] - arrX_Ref[{k}, {i}]));")
        for u in range(1, 7):
            a(f"rMPC_StageCost := rMPC_StageCost + (arrR[{u}, {u}] * arrU_Hor[{k}, {u}] * arrU_Hor[{k}, {u}]);")
    a("rMPC_TermCost := 0.0;")
    for i in range(1, 9):
        a(f"rMPC_TermCost := rMPC_TermCost + (arrP_Term[{i}, {i}] * (arrX_Hor[8, {i}] - arrX_Ref[8, {i}]) * (arrX_Hor[8, {i}] - arrX_Ref[8, {i}]));")
    a("rMPC_ObjectiveCost := rMPC_StageCost + rMPC_TermCost;")
    a("rMPC_GradNorm := SQRT(rMPC_GradNorm);")
    a("bMPC_Converged := (rMPC_GradNorm < 250.0);")
    a("")

    a("(* --- 3.5 Receding-Horizon Control Application & Anti-Windup Peltier PID Fusion --- *)")
    a("IF bEnable AND (NOT bSIF_GlobalSafeTrip) AND (iPackML_State <> 1) AND (iPackML_State <> 10) THEN")
    a("    rTmp1 := rTempRampTarget_degC - arrX_Est[1];")
    a("    rTmp2 := rTempRampTarget_degC - arrX_Est[2];")
    a("    rTmp3 := rTempRampTarget_degC - arrX_Est[3];")
    a("    IF ABS(arrU_Hor[0, 1]) < 17.5 THEN")
    a("        rZone1PID_Integ := rZone1PID_Integ + (0.45 * rTmp1 * rDt);")
    a("    END_IF;")
    a("    IF ABS(arrU_Hor[0, 2]) < 17.5 THEN")
    a("        rZone2PID_Integ := rZone2PID_Integ + (0.42 * rTmp2 * rDt);")
    a("    END_IF;")
    a("    IF ABS(arrU_Hor[0, 3]) < 17.5 THEN")
    a("        rZone3PID_Integ := rZone3PID_Integ + (0.48 * rTmp3 * rDt);")
    a("    END_IF;")
    a("    IF rZone1PID_Integ > 6.0 THEN rZone1PID_Integ := 6.0; ELSIF rZone1PID_Integ < -6.0 THEN rZone1PID_Integ := -6.0; END_IF;")
    a("    IF rZone2PID_Integ > 6.0 THEN rZone2PID_Integ := 6.0; ELSIF rZone2PID_Integ < -6.0 THEN rZone2PID_Integ := -6.0; END_IF;")
    a("    IF rZone3PID_Integ > 6.0 THEN rZone3PID_Integ := 6.0; ELSIF rZone3PID_Integ < -6.0 THEN rZone3PID_Integ := -6.0; END_IF;")
    a("")
    a("    arrU_Act[1] := arrU_Hor[0, 1] + rZone1PID_Integ;")
    a("    arrU_Act[2] := arrU_Hor[0, 2] + rZone2PID_Integ;")
    a("    arrU_Act[3] := arrU_Hor[0, 3] + rZone3PID_Integ;")
    a("    arrU_Act[4] := arrU_Hor[0, 4];")
    a("    arrU_Act[5] := arrU_Hor[0, 5];")
    a("    arrU_Act[6] := arrU_Hor[0, 6];")
    a("ELSE")
    a("    arrU_Act[1] := 0.0; arrU_Act[2] := 0.0; arrU_Act[3] := 0.0;")
    a("    arrU_Act[4] := 0.0; arrU_Act[5] := 0.0; arrU_Act[6] := 0.0;")
    a("    rZone1PID_Integ := 0.0; rZone2PID_Integ := 0.0; rZone3PID_Integ := 0.0;")
    a("END_IF;")
    a("")
    a("IF arrU_Act[1] > 18.0 THEN arrU_Act[1] := 18.0; ELSIF arrU_Act[1] < -18.0 THEN arrU_Act[1] := -18.0; END_IF;")
    a("IF arrU_Act[2] > 18.0 THEN arrU_Act[2] := 18.0; ELSIF arrU_Act[2] < -18.0 THEN arrU_Act[2] := -18.0; END_IF;")
    a("IF arrU_Act[3] > 18.0 THEN arrU_Act[3] := 18.0; ELSIF arrU_Act[3] < -18.0 THEN arrU_Act[3] := -18.0; END_IF;")
    a("IF arrU_Act[6] > 150.0 THEN arrU_Act[6] := 150.0; ELSIF arrU_Act[6] < 0.0 THEN arrU_Act[6] := 0.0; END_IF;")
    a("")
    a("rCmdPeltierZ1_A := arrU_Act[1];")
    a("rCmdPeltierZ2_A := arrU_Act[2];")
    a("rCmdPeltierZ3_A := arrU_Act[3];")
    a("rCmdPiezoZ_V   := arrU_Act[6];")
    a("rTmp4 := (ABS(arrU_Act[1]) + ABS(arrU_Act[2]) + ABS(arrU_Act[3])) * 1.45;")
    a("IF rTempRampTarget_degC < 15.0 THEN")
    a("    rTmp4 := rTmp4 + ((20.0 - rTempRampTarget_degC) * 0.85);")
    a("END_IF;")
    a("IF rTmp4 < 15.0 THEN rTmp4 := 15.0; ELSIF rTmp4 > 100.0 THEN rTmp4 := 100.0; END_IF;")
    a("rCmdCoolantValve_pct := rTmp4;")
    a("")
    a("IF rVotedChuckCore_degC < 10.0 THEN")
    a("    rCmdCDAPurgeValve_pct := 45.0 + ((10.0 - rVotedChuckCore_degC) * 1.1);")
    a("ELSE")
    a("    rCmdCDAPurgeValve_pct := 25.0;")
    a("END_IF;")
    a("IF rCmdCDAPurgeValve_pct > 100.0 THEN rCmdCDAPurgeValve_pct := 100.0; END_IF;")
    a("")
    a("FOR iIdx1 := 1 TO 6 DO")
    a("    arrU_Prev[iIdx1] := arrU_Act[iIdx1];")
    a("END_FOR;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase3_mpc()
    print(f"mod_04_mpc.py length: {len(s):,} chars")
