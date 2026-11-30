"""p4_mpc.py — Phase 3: Receding-Horizon Model Predictive Control (N=8 Horizon)
with Unrolled Forward Rollout, Adjoint Co-State Backprop, Projected Gradient Descent (PGD)
and Slew-Rate Clamping
"""

def generate_p4_mpc() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8 HORIZON)                                     *)")
    a("(*          Unrolled Forward Rollout, Adjoint Co-State Backprop,                                        *)")
    a("(*          Projected Gradient Descent (PGD) & Actuator Slew-Rate Clamping                              *)")
    a("(* ==================================================================================================== *)")
    a("")
    a("(* --- Step 3.1: Horizon Control Initialization via Trajectory Warm-Start Shift --- *)")
    for k in range(7):
        for j in range(1, 5):
            a(f"mpcU[{k},{j}] := mpcU[{k+1},{j}]; (* Shift horizon move u[{k},{j}] *)")
    for j in range(1, 5):
        a(f"mpcU[7,{j}] := mpcU[6,{j}]; (* Copy terminal warm-start u[7,{j}] *)")
    a("")
    a("(* Anchor Initial Horizon State mpcX[0, 1..8] to Current Observer State vecX_hat *)")
    for i in range(1, 9):
        a(f"mpcX[0,{i}] := vecX_hat[{i}];")
    a("")
    a("IF bCmd_SystemEnable AND bSafetyChainHealthy AND (NOT bOut_SafeTorqueOff_STO) THEN")

    # 2 unrolled PGD iterations for N=8 horizon
    for pgd_iter in range(1, 3):
        a(f"    (* ============================================================================================== *)")
        a(f"    (* MPC PGD ITERATION {pgd_iter} OF 2 (EXPLICIT UNROLLED N=8 HORIZON)                                      *)")
        a(f"    (* ============================================================================================== *)")
        a(f"    (* Forward State Trajectory Rollout k = 0..7 *)")
        for k in range(8):
            a(f"    (* Forward Step k = {k} -> {k+1} *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"(matA[{i},{j}] * mpcX[{k},{j}])" for j in range(1, 9)])
                b_terms = " + ".join([f"(matB[{i},{j}] * mpcU[{k},{j}])" for j in range(1, 5)])
                a(f"    mpcX[{k+1},{i}] := {a_terms}")
                a(f"                 + {b_terms};")
        a("")
        a(f"    (* Terminal Adjoint Co-State Boundary Condition: lambda[8] = P_term * (x[8] - x_ref) *)")
        for i in range(1, 9):
            p_terms = " + ".join([f"(matP_Term[{i},{j}] * (mpcX[8,{j}] - vecX_ref[{j}]))" for j in range(1, 9)])
            a(f"    mpcLambda[8,{i}] := {p_terms};")
        a("")
        a(f"    (* Backward Adjoint Co-State Propagation k = 7 DOWNTO 0: lambda[k] = Q*(x[k]-x_ref) + A^T*lambda[k+1] *)")
        for k in range(7, -1, -1):
            a(f"    (* Adjoint Step k = {k} *)")
            for i in range(1, 9):
                q_terms = " + ".join([f"(matQ[{i},{j}] * (mpcX[{k},{j}] - vecX_ref[{j}]))" for j in range(1, 9)])
                at_terms = " + ".join([f"(matA[{j},{i}] * mpcLambda[{k+1},{j}])" for j in range(1, 9)])
                a(f"    mpcLambda[{k},{i}] := {q_terms}")
                a(f"                     + {at_terms};")
        a("")
        a(f"    (* Control Gradient Evaluation & Projected Gradient Step k = 0..7: gradU = R*u + B^T*lambda[k+1] *)")
        for k in range(8):
            a(f"    (* Gradient & Box Projection at Horizon Step k = {k} *)")
            # m=1: Servo Rod A Velocity [-5.0 .. rMaxServoVelA_mms]
            r_terms1 = " + ".join([f"(matR[1,{j}] * mpcU[{k},{j}])" for j in range(1, 5)])
            bt_terms1 = " + ".join([f"(matB[{j},1] * mpcLambda[{k+1},{j}])" for j in range(1, 9)])
            a(f"    mpcGradU[{k},1] := {r_terms1}")
            a(f"                     + {bt_terms1};")
            a(f"    mpcU[{k},1] := MAX(-5.0, MIN(rMaxServoVelA_mms, mpcU[{k},1] - (rMPC_PGD_Alpha * mpcGradU[{k},1])));")

            # m=2: Servo Rod B Velocity [-5.0 .. rMaxServoVelB_mms]
            r_terms2 = " + ".join([f"(matR[2,{j}] * mpcU[{k},{j}])" for j in range(1, 5)])
            bt_terms2 = " + ".join([f"(matB[{j},2] * mpcLambda[{k+1},{j}])" for j in range(1, 9)])
            a(f"    mpcGradU[{k},2] := {r_terms2}")
            a(f"                     + {bt_terms2};")
            a(f"    mpcU[{k},2] := MAX(-5.0, MIN(rMaxServoVelB_mms, mpcU[{k},2] - (rMPC_PGD_Alpha * mpcGradU[{k},2])));")

            # m=3: Dynamic Mixer Speed [0.0 .. 2500.0 RPM]
            r_terms3 = " + ".join([f"(matR[3,{j}] * mpcU[{k},{j}])" for j in range(1, 5)])
            bt_terms3 = " + ".join([f"(matB[{j},3] * mpcLambda[{k+1},{j}])" for j in range(1, 9)])
            a(f"    mpcGradU[{k},3] := {r_terms3}")
            a(f"                     + {bt_terms3};")
            a(f"    mpcU[{k},3] := MAX(0.0, MIN(2500.0, mpcU[{k},3] - (rMPC_PGD_Alpha * mpcGradU[{k},3])));")

            # m=4: Degas Vacuum Pump [0.0 .. 100.0 %]
            r_terms4 = " + ".join([f"(matR[4,{j}] * mpcU[{k},{j}])" for j in range(1, 5)])
            bt_terms4 = " + ".join([f"(matB[{j},4] * mpcLambda[{k+1},{j}])" for j in range(1, 9)])
            a(f"    mpcGradU[{k},4] := {r_terms4}")
            a(f"                     + {bt_terms4};")
            a(f"    mpcU[{k},4] := MAX(0.0, MIN(100.0, mpcU[{k},4] - (rMPC_PGD_Alpha * mpcGradU[{k},4])));")
        a("")

    a("    (* --- Step 3.2: Evaluate Exact Quadratic Stage & Terminal Cost J(x, u) --- *)")
    a("    rMPC_StageCost := 0.0;")
    for k in range(8):
        a(f"    (* Stage Cost Contribution at Horizon Step k = {k} *)")
        for i in range(1, 9):
            q_row = " + ".join([f"(matQ[{i},{j}] * (mpcX[{k},{j}] - vecX_ref[{j}]))" for j in range(1, 9)])
            a(f"    rMPC_StageCost := rMPC_StageCost + ((mpcX[{k},{i}] - vecX_ref[{i}]) * ({q_row}));")
        for m in range(1, 5):
            r_row = " + ".join([f"(matR[{m},{j}] * mpcU[{k},{j}])" for j in range(1, 5)])
            a(f"    rMPC_StageCost := rMPC_StageCost + (mpcU[{k},{m}] * ({r_row}));")
    a("")
    a("    rMPC_TerminalCost := 0.0;")
    for i in range(1, 9):
        p_row = " + ".join([f"(matP_Term[{i},{j}] * (mpcX[8,{j}] - vecX_ref[{j}]))" for j in range(1, 9)])
        a(f"    rMPC_TerminalCost := rMPC_TerminalCost + ((mpcX[8,{i}] - vecX_ref[{i}]) * ({p_row}));")
    a("    rMPC_ObjectiveJ := rMPC_StageCost + rMPC_TerminalCost; (* Total MPC objective J [cost] *)")
    a("")
    a("    (* --- Step 3.3: Extract Receding First Move u*[0] with Slew-Rate Acceleration Clamping --- *)")
    # Control 1: Rod A velocity
    a("    IF (mpcU[0,1] - mpcU_Prev[1]) > (rMaxSlewServoVelA_mms2 * rTs) THEN")
    a("        vecU_applied[1] := mpcU_Prev[1] + (rMaxSlewServoVelA_mms2 * rTs);")
    a("    ELSIF (mpcU_Prev[1] - mpcU[0,1]) > (rMaxSlewServoVelA_mms2 * rTs) THEN")
    a("        vecU_applied[1] := mpcU_Prev[1] - (rMaxSlewServoVelA_mms2 * rTs);")
    a("    ELSE")
    a("        vecU_applied[1] := mpcU[0,1];")
    a("    END_IF;")
    # Control 2: Rod B velocity
    a("    IF (mpcU[0,2] - mpcU_Prev[2]) > (rMaxSlewServoVelB_mms2 * rTs) THEN")
    a("        vecU_applied[2] := mpcU_Prev[2] + (rMaxSlewServoVelB_mms2 * rTs);")
    a("    ELSIF (mpcU_Prev[2] - mpcU[0,2]) > (rMaxSlewServoVelB_mms2 * rTs) THEN")
    a("        vecU_applied[2] := mpcU_Prev[2] - (rMaxSlewServoVelB_mms2 * rTs);")
    a("    ELSE")
    a("        vecU_applied[2] := mpcU[0,2];")
    a("    END_IF;")
    # Control 3: Dynamic Mixer RPM
    a("    IF (mpcU[0,3] - mpcU_Prev[3]) > (1200.0 * rTs) THEN")
    a("        vecU_applied[3] := mpcU_Prev[3] + (1200.0 * rTs);")
    a("    ELSIF (mpcU_Prev[3] - mpcU[0,3]) > (1200.0 * rTs) THEN")
    a("        vecU_applied[3] := mpcU_Prev[3] - (1200.0 * rTs);")
    a("    ELSE")
    a("        vecU_applied[3] := mpcU[0,3];")
    a("    END_IF;")
    # Control 4: Vacuum Pump %
    a("    IF (mpcU[0,4] - mpcU_Prev[4]) > (40.0 * rTs) THEN")
    a("        vecU_applied[4] := mpcU_Prev[4] + (40.0 * rTs);")
    a("    ELSIF (mpcU_Prev[4] - mpcU[0,4]) > (40.0 * rTs) THEN")
    a("        vecU_applied[4] := mpcU_Prev[4] - (40.0 * rTs);")
    a("    ELSE")
    a("        vecU_applied[4] := mpcU[0,4];")
    a("    END_IF;")
    a("")
    a("    (* Latch Previous Applied Control Moves *)")
    a("    mpcU_Prev[1] := vecU_applied[1];")
    a("    mpcU_Prev[2] := vecU_applied[2];")
    a("    mpcU_Prev[3] := vecU_applied[3];")
    a("    mpcU_Prev[4] := vecU_applied[4];")
    a("ELSE")
    a("    (* SIF Trip / System Inactive: Zero Out Control Outputs *)")
    a("    vecU_applied[1] := 0.0;")
    a("    vecU_applied[2] := 0.0;")
    a("    vecU_applied[3] := 0.0;")
    a("    vecU_applied[4] := 0.0;")
    a("    mpcU_Prev[1] := 0.0;")
    a("    mpcU_Prev[2] := 0.0;")
    a("    mpcU_Prev[3] := 0.0;")
    a("    mpcU_Prev[4] := 0.0;")
    a("END_IF;")
    a("")
    a("(* Output Actuator Velocity Commands (when PackML is in EXECUTE or PURGE) *)")
    a("IF (ePackML_CurrentState = 8) AND (NOT bOut_PurgeActive) THEN")
    a("    rCmd_ServoRodA_Velocity_mms := vecU_applied[1];")
    a("    rCmd_ServoRodB_Velocity_mms := vecU_applied[2];")
    a("    rCmd_DynamicMixerMotor_RPM  := vecU_applied[3];")
    a("    rCmd_VacuumPumpSpeed_Pct    := vecU_applied[4];")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p4_mpc()
    print(f"p4_mpc: {len(content):,} chars, {len(content.splitlines()):,} lines")
