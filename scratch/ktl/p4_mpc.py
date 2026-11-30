#!/usr/bin/env python3
"""
scratch/ktl/p4_mpc.py
Generates Phase 4: Receding-Horizon Model Predictive Control (MPC) with
horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P),
backward adjoint costate recursion (lambda_k), projected gradient descent (PGD),
and 12-zone thyristor firing angle mapping.
"""

def generate_phase4_mpc() -> str:
    lines = []
    
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                  *)")
    lines.append("(* UNROLLED FORWARD TRAJECTORIES, ADJOINT COSTATE RECURSION, PROJECTED GRADIENT DESCENT, & SLEW CLAMPS *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.1: HORIZON INITIALIZATION & REFERENCE TRAJECTORY REFRESH                                          *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        lines.append(f"aStateTraj[0, {i}] := aState_x[{i}];")
    lines.append("")
    lines.append("fCostHorizon := 0.0;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.2: UNROLLED FORWARD TRAJECTORY PROPAGATION (STEPS k = 0 TO 7)                                     *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* --- Prediction Horizon Step k = {k} -> {k+1} --- *)")
        for i in range(8):
            a_terms = [f"(mA_Matrix[{i}, {j}] * aStateTraj[{k}, {j}])" for j in range(8)]
            b_terms = [f"(mB_Matrix[{i}, {m}] * aControlTraj[{k}, {m}])" for m in range(8)]
            all_terms = a_terms + b_terms
            expr = " +\n        ".join(all_terms)
            lines.append(f"aStateTraj[{k+1}, {i}] :=\n        {expr};")
            lines.append("")

        lines.append(f"(* Step {k} Stage Cost Evaluation: J_{k} = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)")
        for i in range(8):
            lines.append(f"fCostHorizon := fCostHorizon + (mQ_Weight[{i}] * (aStateTraj[{k}, {i}] - aStateRef[{i}]) * (aStateTraj[{k}, {i}] - aStateRef[{i}]));")
        for m in range(8):
            lines.append(f"fCostHorizon := fCostHorizon + (mR_Weight[{m}] * aControlTraj[{k}, m] * aControlTraj[{k}, m]);")
        lines.append("")

    lines.append("(* Terminal Stage Cost at Horizon Boundary k = 8: J_term = (x_8 - x_ref)^T * P * (x_8 - x_ref) *)")
    for i in range(8):
        lines.append(f"fCostHorizon := fCostHorizon + (mP_TerminalWeight[{i}] * (aStateTraj[8, {i}] - aStateRef[{i}]) * (aStateTraj[8, {i}] - aStateRef[{i}]));")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.3: BACKWARD ADJOINT COSTATE RECURSION (lambda_8 down to lambda_0)                                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Terminal Costate Boundary Condition: lambda_8 = P * (x_8 - x_ref) *)")
    for i in range(8):
        lines.append(f"aLambdaTraj[8, {i}] := mP_TerminalWeight[{i}] * (aStateTraj[8, {i}] - aStateRef[{i}]);")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"(* Backward Recursion at Horizon Step k = {k}: lambda_{k} = A^T * lambda_{k+1} + Q * (x_{k} - x_ref) *)")
        for j in range(8):
            # A^T: row j of A^T is column j of A
            at_terms = [f"(mA_Matrix[{i}, {j}] * aLambdaTraj[{k+1}, {i}])" for i in range(8)]
            expr_at = " +\n        ".join(at_terms)
            lines.append(f"aLambdaTraj[{k}, {j}] :=\n        {expr_at} +\n        (mQ_Weight[{j}] * (aStateTraj[{k}, {j}] - aStateRef[{j}]));")
            lines.append("")

        lines.append(f"(* Control Gradient Computation at Step k = {k}: grad_u = R * u_{k} + B^T * lambda_{k+1} *)")
        for m in range(8):
            # B^T: row m of B^T is column m of B
            bt_terms = [f"(mB_Matrix[{i}, {m}] * aLambdaTraj[{k+1}, {i}])" for i in range(8)]
            expr_bt = " +\n        ".join(bt_terms)
            lines.append(f"aGradTraj[{k}, {m}] :=\n        (mR_Weight[{m}] * aControlTraj[{k}, {m}]) +\n        {expr_bt};")
            lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.4: PROJECTED GRADIENT DESCENT (PGD) UPDATE, BOX CONSTRAINTS & ACTUATOR SLEW LIMITING              *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* PGD Step Update for Step k = {k} *)")
        for m in range(8):
            lines.append(f"(* Control Variable m = {m} *)")
            lines.append(f"aControlTraj[{k}, {m}] := aControlTraj[{k}, {m}] - (fMPC_AlphaPGD * aGradTraj[{k}, {m}]);")
            lines.append(f"IF aControlTraj[{k}, {m}] > aControlMax[{m}] THEN")
            lines.append(f"    aControlTraj[{k}, {m}] := aControlMax[{m}];")
            lines.append(f"ELSIF aControlTraj[{k}, {m}] < aControlMin[{m}] THEN")
            lines.append(f"    aControlTraj[{k}, {m}] := aControlMin[{m}];")
            lines.append("END_IF;")
            if k > 0:
                lines.append(f"IF (aControlTraj[{k}, {m}] - aControlTraj[{k-1}, {m}]) > aControlSlewMax[{m}] THEN")
                lines.append(f"    aControlTraj[{k}, {m}] := aControlTraj[{k-1}, {m}] + aControlSlewMax[{m}];")
                lines.append(f"ELSIF (aControlTraj[{k-1}, {m}] - aControlTraj[{k}, {m}]) > aControlSlewMax[{m}] THEN")
                lines.append(f"    aControlTraj[{k}, {m}] := aControlTraj[{k-1}, {m}] - aControlSlewMax[{m}];")
                lines.append("END_IF;")
            lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.5: ACTUATOR COMMAND DISPATCH & 12-ZONE RECTIFIER THYRISTOR FIRING ANGLE GENERATION                 *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Only dispatch optimal control demands if system is in Active Production or Ready *)")
    lines.append("IF (nFSM_CurrentState >= 6) AND (nFSM_CurrentState <= 8) THEN")
    lines.append("    (* Rectifier Zone 1-4 Entry Demands *)")
    for z in range(1, 5):
        lines.append(f"    fRectifier_V_Cmd_{z:02d} := aControlTraj[0, 0];")
        lines.append(f"    bRectifier_Enable_{z:02d} := TRUE;")
        lines.append(f"    fRectifier_FiringAngle_{z:02d} := 165.0 - (fRectifier_V_Cmd_{z:02d} / 400.0) * 135.0;")
        lines.append(f"    IF fRectifier_FiringAngle_{z:02d} < 20.0 THEN fRectifier_FiringAngle_{z:02d} := 20.0; END_IF;")
        lines.append(f"    IF fRectifier_FiringAngle_{z:02d} > 165.0 THEN fRectifier_FiringAngle_{z:02d} := 165.0; END_IF;")
    lines.append("")
    lines.append("    (* Rectifier Zone 5-8 High-Field Main Demands *)")
    for z in range(5, 9):
        lines.append(f"    fRectifier_V_Cmd_{z:02d} := aControlTraj[0, 1];")
        lines.append(f"    bRectifier_Enable_{z:02d} := TRUE;")
        lines.append(f"    fRectifier_FiringAngle_{z:02d} := 165.0 - (fRectifier_V_Cmd_{z:02d} / 400.0) * 135.0;")
        lines.append(f"    IF fRectifier_FiringAngle_{z:02d} < 20.0 THEN fRectifier_FiringAngle_{z:02d} := 20.0; END_IF;")
        lines.append(f"    IF fRectifier_FiringAngle_{z:02d} > 165.0 THEN fRectifier_FiringAngle_{z:02d} := 165.0; END_IF;")
    lines.append("")
    lines.append("    (* Rectifier Zone 9-12 Leveling Voltage Demands *)")
    for z in range(9, 13):
        lines.append(f"    fRectifier_V_Cmd_{z:02d} := aControlTraj[0, 2];")
        lines.append(f"    bRectifier_Enable_{z:02d} := TRUE;")
        lines.append(f"    fRectifier_FiringAngle_{z:02d} := 165.0 - (fRectifier_V_Cmd_{z:02d} / 400.0) * 135.0;")
        lines.append(f"    IF fRectifier_FiringAngle_{z:02d} < 20.0 THEN fRectifier_FiringAngle_{z:02d} := 20.0; END_IF;")
        lines.append(f"    IF fRectifier_FiringAngle_{z:02d} > 165.0 THEN fRectifier_FiringAngle_{z:02d} := 165.0; END_IF;")
    lines.append("ELSE")
    lines.append("    (* Zero voltage demand and fully retarded firing angles when outside immersion zones *)")
    for z in range(1, 13):
        lines.append(f"    fRectifier_V_Cmd_{z:02d} := 0.0;")
        lines.append(f"    fRectifier_FiringAngle_{z:02d} := 165.0;")
        lines.append(f"    bRectifier_Enable_{z:02d} := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Utility Continuous Modulating Commands from Horizon Step 0 *)")
    lines.append("fAnolyteNeutralDose_Cmd := aControlTraj[0, 3];")
    lines.append("fChilledWaterValve_Cmd := aControlTraj[0, 4];")
    lines.append("fEductorPump_VFD_Cmd := aControlTraj[0, 5];")
    lines.append("fUF_PermeateCascadeFlow_Cmd := aControlTraj[0, 6];")
    lines.append("fMonorailSpeed_Cmd := aControlTraj[0, 7];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase4_mpc()
    print(f"Generated Phase 4 MPC: {len(content):,} characters")
