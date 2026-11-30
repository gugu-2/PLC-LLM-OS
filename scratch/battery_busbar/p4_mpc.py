#!/usr/bin/env python3
"""
scratch/battery_busbar/p4_mpc.py
Generates Phase 3 ST: Receding-Horizon Model Predictive Control (MPC N=8)
Unrolled Forward Trajectories, Adjoint Costate Recursion, Projected Gradient Descent (PGD),
Box Saturation & Slew Rate Clamping, and Actuator Command Dispatch.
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
    lines.append("(* Initialize Initial State at Horizon Step 0 from Current Observer Estimates *)")
    for i in range(8):
        lines.append(f"aStateTraj[0, {i}] := aState_x[{i}];")
    lines.append("")

    lines.append("(* Load Dynamic Recipe Reference Setpoints for MPC Cost Evaluation *)")
    lines.append("aStateRef[0] := fRecipe_MoltenPoolTemp_Target;       (* Melt pool target temperature [deg C] *)")
    lines.append("aStateRef[1] := fRecipe_KeyholePenetration_Target;   (* Keyhole target penetration depth [um] *)")
    lines.append("aStateRef[2] := 1850.0;                              (* Target molten bead width [um] *)")
    lines.append("aStateRef[3] := 1.20;                                (* Target minimal Al2Cu IMC layer thickness [um] *)")
    lines.append("aStateRef[4] := 4.5;                                 (* Nominal low back-reflection target [%] *)")
    lines.append("aStateRef[5] := 0.0;                                 (* Zero galvanometer tracking error [um] *)")
    lines.append("aStateRef[6] := fRecipe_ClampForcePerFinger_Target;  (* Target clamping force [N] *)")
    lines.append("aStateRef[7] := 5.0;                                 (* Target optimal joint contact resistance [uOhm] *)")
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
            lines.append(f"fCostHorizon := fCostHorizon + (mR_Weight[{m}] * aControlTraj[{k}, {m}] * aControlTraj[{k}, {m}]);")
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
            at_terms = [f"(mA_Matrix[{i}, {j}] * aLambdaTraj[{k+1}, {i}])" for i in range(8)]
            expr_at = " +\n        ".join(at_terms)
            lines.append(f"aLambdaTraj[{k}, {j}] :=\n        {expr_at} +\n        (mQ_Weight[{j}] * (aStateTraj[{k}, {j}] - aStateRef[{j}]));")
            lines.append("")

        lines.append(f"(* Control Gradient Computation at Step k = {k}: grad_u = R * u_{k} + B^T * lambda_{k+1} *)")
        for m in range(8):
            bt_terms = [f"(mB_Matrix[{i}, {m}] * aLambdaTraj[{k+1}, {i}])" for i in range(8)]
            expr_bt = " +\n        ".join(bt_terms)
            lines.append(f"aGradTraj[{k}, {m}] :=\n        (mR_Weight[{m}] * aControlTraj[{k}, {m}]) +\n        {expr_bt};")
            lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.4: PROJECTED GRADIENT DESCENT (PGD) UPDATE, BOX CONSTRAINTS & ACTUATOR SLEW LIMITING              *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* PGD Step Update for Horizon Step k = {k} *)")
        for m in range(8):
            lines.append(f"(* Control Actuator m = {m} *)")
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
    lines.append("(* 3.5: ACTUATOR COMMAND DISPATCH & LASER FIBER POWER MODULATION MAPPING                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Only dispatch laser power and high-speed motion when in Pierce Ramp (9) or Active Weld (10) *)")
    lines.append("IF (nFSM_CurrentState = 9) OR (nFSM_CurrentState = 10) THEN")
    lines.append("    IF NOT bProcess_DryRunWithoutBeam THEN")
    lines.append("        fLaser_PowerCommand_W       := aControlTraj[0, 0];")
    lines.append("        bLaser_EmissionEnable       := TRUE;")
    lines.append("    ELSE")
    lines.append("        fLaser_PowerCommand_W       := 0.0;")
    lines.append("        bLaser_EmissionEnable       := FALSE;")
    lines.append("    END_IF;")
    lines.append("    fGalvo_DynamicWobbleFreq_Hz     := aControlTraj[0, 1];")
    lines.append("    fGalvo_DynamicWobbleAmp_mm      := aControlTraj[0, 2];")
    lines.append("    fGalvo_Command_Z_Focus_um       := aControlTraj[0, 6];")
    lines.append("ELSIF (nFSM_CurrentState = 11) THEN")
    lines.append("    (* Crater Fill Down-Ramp *)")
    lines.append("    fLaser_PowerCommand_W           := aControlTraj[0, 0] * 0.45;")
    lines.append("    bLaser_EmissionEnable           := NOT bProcess_DryRunWithoutBeam;")
    lines.append("    fGalvo_DynamicWobbleFreq_Hz     := aControlTraj[0, 1] * 1.20;")
    lines.append("    fGalvo_DynamicWobbleAmp_mm      := aControlTraj[0, 2] * 0.50;")
    lines.append("ELSE")
    lines.append("    (* Safe Zero Output Outside Firing States *)")
    lines.append("    fLaser_PowerCommand_W           := 0.0;")
    lines.append("    bLaser_EmissionEnable           := FALSE;")
    lines.append("    fGalvo_DynamicWobbleFreq_Hz     := 0.0;")
    lines.append("    fGalvo_DynamicWobbleAmp_mm      := 0.0;")
    lines.append("    fGalvo_Command_Z_Focus_um       := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Clamping Bar and Auxiliary Shielding Commands from Horizon Step 0 *)")
    lines.append("IF (nFSM_CurrentState >= 5) AND (nFSM_CurrentState <= 13) THEN")
    lines.append("    fClampBar_ProportionalPressure_bar := aControlTraj[0, 4];")
    lines.append("    fArgonFlow_MassFlowCmd_l_min       := aControlTraj[0, 5];")
    lines.append("    bArgonGas_MainSolenoidOpen         := TRUE;")
    lines.append("ELSE")
    lines.append("    fClampBar_ProportionalPressure_bar := 1.0;")
    lines.append("    fArgonFlow_MassFlowCmd_l_min       := 0.0;")
    lines.append("    bArgonGas_MainSolenoidOpen         := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase4_mpc()
    print(f"Generated Phase 4 MPC: {len(content):,} characters")
