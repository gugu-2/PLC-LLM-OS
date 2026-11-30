"""
p4_mpc.py — Module 4: Phase 3 Receding-Horizon MPC Optimization (N=8) with Unrolled RTI-PGD & Slew Limits
"""

def generate_p4_mpc() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED REAL-TIME   *)")
    lines.append("(*          ITERATION PGD (RTI-PGD), CROSS-RAIL TWIST BALANCING & SLEW LIMITS   *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")
    lines.append("(* Compute subframe diagonal reaction torque imbalance (Left-Front+Right-Rear vs Right-Front+Left-Rear) [Nm] *)")
    lines.append("rMPC_SubframeTwistErr_Nm := (rSp1_Torq_Voted_Nm + rSp3_Torq_Voted_Nm + rSp6_Torq_Voted_Nm + rSp8_Torq_Voted_Nm)")
    lines.append("                          - (rSp2_Torq_Voted_Nm + rSp4_Torq_Voted_Nm + rSp5_Torq_Voted_Nm + rSp7_Torq_Voted_Nm);")
    lines.append("")
    lines.append("(* Step 3A: Synthesize 8-Step Reference Trajectory aMPC_Y_Ref[k, i] [Nm] per Spindle Tightening Stage *)")
    for s in range(1, 9):
        lines.append(f"(* Spindle {s} Stage-Aware Horizon Reference Trajectory [Nm] *)")
        lines.append(f"CASE iSp{s}_TightenStage OF")
        lines.append(f"    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)")
        for k in range(1, 9):
            lines.append(f"        aMPC_Y_Ref[{k},{s}] := 12.0;")
        lines.append(f"    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)")
        for k in range(1, 9):
            lines.append(f"        aMPC_Y_Ref[{k},{s}] := rSnugTorque_Nm * {0.65 + 0.04375 * k:.4f};")
        lines.append(f"    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)")
        for k in range(1, 9):
            lines.append(f"        aMPC_Y_Ref[{k},{s}] := rSnugTorque_Nm;")
        lines.append(f"    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)")
        for k in range(1, 9):
            lines.append(f"        aMPC_Y_Ref[{k},{s}] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * {0.125 * k:.4f});")
        lines.append(f"    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)")
        for k in range(1, 9):
            lines.append(f"        aMPC_Y_Ref[{k},{s}] := rTargetTorque_Nm;")
        lines.append(f"    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)")
        for k in range(1, 9):
            lines.append(f"        aMPC_Y_Ref[{k},{s}] := 0.0;")
        lines.append(f"END_CASE;")
    lines.append("")

    lines.append("(* Step 3B: Initialize Horizon State x_0 = aVec_X and Warm-Start Shift Control Sequence U_Plan *)")
    for i in range(1, 9):
        lines.append(f"aMPC_X_Pred[0,{i}] := aVec_X[{i}];")
    for k in range(1, 8):
        for i in range(1, 9):
            lines.append(f"aMPC_U_Plan[{k},{i}] := aMPC_U_Plan[{k+1},{i}];")
    for i in range(1, 9):
        lines.append(f"aMPC_U_Plan[8,{i}] := aMPC_U_Plan[7,{i}];")
    lines.append("")

    # 1 complete Real-Time Iteration (RTI) unrolled N=8 dense 8x8 forward rollout, adjoint, gradient & projection
    lines.append("(* ---------------------------------------------------------------------------- *)")
    lines.append("(* Step 3C: Unrolled N=8 Dense 8x8 Forward Rollout, Adjoint Backward & RTI-PGD  *)")
    lines.append("(* ---------------------------------------------------------------------------- *)")
    for k in range(1, 9):
        lines.append(f"(* Horizon Step k={k}: State Propagation X[{k}] = A*X[{k-1}] + B*U[{k}] and Output Y[{k}] = C*X[{k}] + D*U[{k}] [Nm] *)")
        for i in range(1, 9):
            a_sum = "+".join([f"aMat_A[{i},{j}]*aMPC_X_Pred[{k-1},{j}]" for j in range(1, 9)])
            b_sum = "+".join([f"aMat_B[{i},{j}]*aMPC_U_Plan[{k},{j}]" for j in range(1, 9)])
            lines.append(f"aMPC_X_Pred[{k},{i}] := {a_sum} + {b_sum};")
        for i in range(1, 9):
            lines.append(f"aMPC_Y_Pred[{k},{i}] := aMat_C[{i},{i}]*aMPC_X_Pred[{k},{i}] + aMat_D[{i},{i}]*aMPC_U_Plan[{k},{i}];")
    lines.append("")

    lines.append("(* Terminal Co-State Adjoint Lambda[8, 1..8] = P * (Y_Pred[8] - Y_Ref[8]) *)")
    for i in range(1, 9):
        p_sum = "+".join([f"aMat_MPC_P[{i},{j}]*(aMPC_Y_Pred[8,{j}]-aMPC_Y_Ref[8,{j}])" for j in range(1, 9)])
        lines.append(f"aMPC_Lambda[8,{i}] := {p_sum};")
    lines.append("")

    lines.append("(* Backward Adjoint Sensitivity Propagation k = 7..1: Lambda[k] = Q*e[k] + A^T*Lambda[k+1] *)")
    for k in range(7, 0, -1):
        for i in range(1, 9):
            q_err = "+".join([f"aMat_MPC_Q[{i},{j}]*(aMPC_Y_Pred[{k},{j}]-aMPC_Y_Ref[{k},{j}])" for j in range(1, 9)])
            a_adj = "+".join([f"aMat_A[{j},{i}]*aMPC_Lambda[{k+1},{j}]" for j in range(1, 9)])
            lines.append(f"aMPC_Lambda[{k},{i}] := {q_err} + {a_adj};")
    lines.append("")

    lines.append("(* Unrolled Control Gradient Grad_U = R*U + D^T*Q*e + B^T*Lambda & Box Constraint Projection [0..400 Nm] *)")
    for k in range(1, 9):
        for i in range(1, 9):
            b_lam = "+".join([f"aMat_B[{j},{i}]*aMPC_Lambda[{k},{j}]" for j in range(1, 9)])
            lines.append(f"aMPC_Grad_U[{k},{i}] := aMat_MPC_R[{i},{i}]*aMPC_U_Plan[{k},{i}] + aMat_D[{i},{i}]*aMat_MPC_Q[{i},{i}]*(aMPC_Y_Pred[{k},{i}]-aMPC_Y_Ref[{k},{i}]) + {b_lam};")
            lines.append(f"aMPC_U_Plan[{k},{i}] := aMPC_U_Plan[{k},{i}] - rMPC_StepSize_Alpha*aMPC_Grad_U[{k},{i}];")
            lines.append(f"IF aMPC_U_Plan[{k},{i}] < rMPC_U_Min_Nm THEN aMPC_U_Plan[{k},{i}] := rMPC_U_Min_Nm; END_IF;")
            lines.append(f"IF aMPC_U_Plan[{k},{i}] > rMPC_U_Max_Nm THEN aMPC_U_Plan[{k},{i}] := rMPC_U_Max_Nm; END_IF;")
    lines.append("")

    lines.append("(* Step 3D: Re-propagate Post-Update Horizon k=1..8 and Evaluate Total Quadratic Cost J *)")
    lines.append("rMPC_TotalCost_J := 0.0;")
    lines.append("FOR kIdx := 1 TO 8 DO")
    lines.append("    FOR iIdx := 1 TO 8 DO")
    lines.append("        aMPC_X_Pred[kIdx, iIdx] := 0.0;")
    lines.append("        FOR jIdx := 1 TO 8 DO")
    lines.append("            aMPC_X_Pred[kIdx, iIdx] := aMPC_X_Pred[kIdx, iIdx] + aMat_A[iIdx, jIdx]*aMPC_X_Pred[kIdx - 1, jIdx] + aMat_B[iIdx, jIdx]*aMPC_U_Plan[kIdx, jIdx];")
    lines.append("        END_FOR;")
    lines.append("        aMPC_Y_Pred[kIdx, iIdx] := aMat_C[iIdx, iIdx]*aMPC_X_Pred[kIdx, iIdx] + aMat_D[iIdx, iIdx]*aMPC_U_Plan[kIdx, iIdx];")
    lines.append("        rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_Q[iIdx, iIdx]*(aMPC_Y_Pred[kIdx, iIdx] - aMPC_Y_Ref[kIdx, iIdx])*(aMPC_Y_Pred[kIdx, iIdx] - aMPC_Y_Ref[kIdx, iIdx]) + aMat_MPC_R[iIdx, iIdx]*aMPC_U_Plan[kIdx, iIdx]*aMPC_U_Plan[kIdx, iIdx];")
    lines.append("    END_FOR;")
    lines.append("END_FOR;")
    for i in range(1, 9):
        lines.append(f"rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[{i},{i}]*(aMPC_Y_Pred[8,{i}]-aMPC_Y_Ref[8,{i}])*(aMPC_Y_Pred[8,{i}]-aMPC_Y_Ref[8,{i}]);")
    lines.append("")

    lines.append("(* Step 3E: Apply Receding-Horizon U_Plan[1, 1..8] with Actuator Slew-Rate Limits & Stage Speed Profiles *)")
    for s in range(1, 9):
        lines.append(f"(* Spindle {s} Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)")
        lines.append(f"IF (aMPC_U_Plan[1,{s}] - aMPC_U_Prev[{s}]) > rMPC_DeltaU_Max_Nm THEN")
        lines.append(f"    aMPC_U_Plan[1,{s}] := aMPC_U_Prev[{s}] + rMPC_DeltaU_Max_Nm;")
        lines.append(f"ELSIF (aMPC_U_Prev[{s}] - aMPC_U_Plan[1,{s}]) > rMPC_DeltaU_Max_Nm THEN")
        lines.append(f"    aMPC_U_Plan[1,{s}] := aMPC_U_Prev[{s}] - rMPC_DeltaU_Max_Nm;")
        lines.append(f"END_IF;")
        lines.append(f"IF aMPC_U_Plan[1,{s}] < 0.0 THEN aMPC_U_Plan[1,{s}] := 0.0; END_IF;")
        lines.append(f"IF aMPC_U_Plan[1,{s}] > 400.0 THEN aMPC_U_Plan[1,{s}] := 400.0; END_IF;")
        lines.append("")
        lines.append(f"(* Spindle {s} Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)")
        lines.append(f"IF bSafetyHealthy AND (iPackML_State = 6) THEN")
        lines.append(f"    CASE iSp{s}_TightenStage OF")
        lines.append(f"        1: (* Socket Engagement Search [rpm] / [Nm] *)")
        lines.append(f"            bCmdSp{s}_DriveEnable := TRUE;")
        lines.append(f"            rCmdSp{s}_Speed_rpm := 25.0;")
        lines.append(f"            rCmdSp{s}_TorqueLimit_Nm := 18.0;")
        lines.append(f"        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)")
        lines.append(f"            bCmdSp{s}_DriveEnable := TRUE;")
        lines.append(f"            rCmdSp{s}_Speed_rpm := rRundownSpeed_rpm;")
        lines.append(f"            rCmdSp{s}_TorqueLimit_Nm := aMPC_U_Plan[1,{s}];")
        lines.append(f"        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)")
        lines.append(f"            bCmdSp{s}_DriveEnable := TRUE;")
        lines.append(f"            rCmdSp{s}_Speed_rpm := 0.0;")
        lines.append(f"            rCmdSp{s}_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;")
        lines.append(f"        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)")
        lines.append(f"            bCmdSp{s}_DriveEnable := TRUE;")
        lines.append(f"            rCmdSp{s}_Speed_rpm := rFinalTightenSpeed_rpm;")
        lines.append(f"            rCmdSp{s}_TorqueLimit_Nm := aMPC_U_Plan[1,{s}];")
        lines.append(f"        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)")
        lines.append(f"            bCmdSp{s}_DriveEnable := TRUE;")
        lines.append(f"            rCmdSp{s}_Speed_rpm := 0.0;")
        lines.append(f"            rCmdSp{s}_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;")
        lines.append(f"        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)")
        lines.append(f"            bCmdSp{s}_DriveEnable := FALSE;")
        lines.append(f"            rCmdSp{s}_Speed_rpm := 0.0;")
        lines.append(f"            rCmdSp{s}_TorqueLimit_Nm := 0.0;")
        lines.append(f"    END_CASE;")
        lines.append(f"ELSE")
        lines.append(f"    bCmdSp{s}_DriveEnable := FALSE;")
        lines.append(f"    rCmdSp{s}_Speed_rpm := 0.0;")
        lines.append(f"    rCmdSp{s}_TorqueLimit_Nm := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"aMPC_U_Prev[{s}] := rCmdSp{s}_TorqueLimit_Nm;")
        lines.append("")

    return "\n".join(lines)
