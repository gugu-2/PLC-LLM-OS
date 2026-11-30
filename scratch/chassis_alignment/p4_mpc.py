"""p4_mpc.py — Phase 3: Unrolled Receding-Horizon MPC (N=8) with Adjoint PGD & Slew Limits"""

def generate_p4_mpc() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8 HORIZON)            *)")
    a("(*          Unrolled Forward Rollout, Adjoint Co-State Backprop,              *)")
    a("(*          Projected Gradient Descent (PGD) & Actuator Slew-Rate Clamping    *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- Step 3.1: Update Dynamic Reference Vector vecX_ref[1..8] --- *)")
    a("vecX_ref[1] := rDynoRampTarget_kmh; (* FL roller speed setpoint [km/h] *)")
    a("vecX_ref[2] := rDynoRampTarget_kmh; (* FR roller speed setpoint [km/h] *)")
    a("vecX_ref[3] := rDynoRampTarget_kmh; (* RL roller speed setpoint [km/h] *)")
    a("vecX_ref[4] := rDynoRampTarget_kmh; (* RR roller speed setpoint [km/h] *)")
    a("vecX_ref[5] := 0.0;                 (* Zero chassis yaw skew target [mrad] *)")
    a("vecX_ref[6] := 0.0;                 (* Zero chassis yaw skew rate target [mrad/s] *)")
    a("vecX_ref[7] := 0.0;                 (* Zero axle setback slip target [mm] *)")
    a("vecX_ref[8] := 0.0;                 (* Zero steering compliance torque target [Nm] *)")
    a("")
    a("(* Warm-Start Horizon Control Trajectory mpcU[0..7, 1..4] via Horizon Shift *)")
    for k in range(7):
        for j in range(1, 5):
            a(f"mpcU[{k},{j}] := mpcU[{k+1},{j}]; (* Warm-start shift u[{k},{j}] [Nm] *)")
    for j in range(1, 5):
        a(f"mpcU[7,{j}] := mpcU[6,{j}]; (* Terminal warm-start copy u[7,{j}] [Nm] *)")
    a("")
    a("(* Anchor Initial Horizon State mpcX[0, 1..8] to Observer State vecX_hat *)")
    for i in range(1, 9):
        a(f"mpcX[0,{i}] := vecX_hat[{i}];")
    a("")
    a("IF bCmd_DynoServoEnable AND bSafetyChainHealthy AND (NOT bOut_SafeTorqueOff_STO) THEN")

    # Two explicit unrolled PGD iterations for N=8 horizon
    for pgd_iter in range(1, 3):
        a(f"    (* ====================================================================== *)")
        a(f"    (* MPC PGD ITERATION {pgd_iter} OF 2 (EXPLICIT UNROLLED N=8 HORIZON)              *)")
        a(f"    (* ====================================================================== *)")
        a(f"    (* Forward State Trajectory Rollout k = 0..7 *)")
        for k in range(8):
            a(f"    (* Horizon Step k = {k} -> {k+1} *)")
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
            for m in range(1, 5):
                r_terms = " + ".join([f"(matR[{m},{j}] * mpcU[{k},{j}])" for j in range(1, 5)])
                bt_terms = " + ".join([f"(matB[{j},{m}] * mpcLambda[{k+1},{j}])" for j in range(1, 9)])
                a(f"    mpcGradU[{k},{m}] := {r_terms}")
                a(f"                     + {bt_terms};")
                a(f"    mpcU[{k},{m}] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, mpcU[{k},{m}] - (rMPC_PGD_Alpha * mpcGradU[{k},{m}])));")
        a("")

    a("    (* --- Step 3.2: Evaluate Exact Quadratic Stage & Terminal Cost J(x, u) --- *)")
    a("    rMPC_StageCost := 0.0;")
    for k in range(8):
        a(f"    (* Stage Cost Contribution at k = {k} *)")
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
    a("    (* --- Step 3.3: Extract Receding First Control Move u*[0] with Slew-Rate Clamping --- *)")
    for m, out_name in [(1, "rCmd_Roller_FL_Torque_Nm"), (2, "rCmd_Roller_FR_Torque_Nm"), (3, "rCmd_Roller_RL_Torque_Nm"), (4, "rCmd_Roller_RR_Torque_Nm")]:
        a(f"    IF (mpcU[0,{m}] - mpcU_Prev[{m}]) > (rMaxTorqueSlew_Nm_s * rTs) THEN")
        a(f"        vecU_applied[{m}] := mpcU_Prev[{m}] + (rMaxTorqueSlew_Nm_s * rTs);")
        a(f"    ELSIF (mpcU_Prev[{m}] - mpcU[0,{m}]) > (rMaxTorqueSlew_Nm_s * rTs) THEN")
        a(f"        vecU_applied[{m}] := mpcU_Prev[{m}] - (rMaxTorqueSlew_Nm_s * rTs);")
        a(f"    ELSE")
        a(f"        vecU_applied[{m}] := mpcU[0,{m}];")
        a(f"    END_IF;")
        a(f"    vecU_applied[{m}] := MAX(-rMaxRollerTorque_Nm, MIN(rMaxRollerTorque_Nm, vecU_applied[{m}]));")
        a(f"    mpcU_Prev[{m}] := vecU_applied[{m}];")
        a(f"    {out_name} := vecU_applied[{m}]; (* Commit roller torque [Nm] *)")
    a("ELSE")
    a("    (* Drive Disabled or STO Active -> Zero Torque & Reset MPC Horizon *)")
    a("    rMPC_ObjectiveJ := 0.0;")
    for m, out_name in [(1, "rCmd_Roller_FL_Torque_Nm"), (2, "rCmd_Roller_FR_Torque_Nm"), (3, "rCmd_Roller_RL_Torque_Nm"), (4, "rCmd_Roller_RR_Torque_Nm")]:
        a(f"    vecU_applied[{m}] := 0.0;")
        a(f"    mpcU_Prev[{m}] := 0.0;")
        a(f"    {out_name} := 0.0;")
    a("END_IF;")
    a("")
    a("(* Speed Reference Synchronization Outputs [km/h] *)")
    a("rCmd_Roller_FL_SpeedRef_kmh := rDynoRampTarget_kmh;")
    a("rCmd_Roller_FR_SpeedRef_kmh := rDynoRampTarget_kmh;")
    a("rCmd_Roller_RL_SpeedRef_kmh := rDynoRampTarget_kmh;")
    a("rCmd_Roller_RR_SpeedRef_kmh := rDynoRampTarget_kmh;")
    a("")
    return "\n".join(lines)
