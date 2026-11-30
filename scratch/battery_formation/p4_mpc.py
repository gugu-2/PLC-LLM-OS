#!/usr/bin/env python3
"""
scratch/battery_formation/p4_mpc.py
Generates Phase 3 ST: Receding-Horizon Model Predictive Control (MPC N=8)
Unrolled Forward Trajectories, Adjoint Costate Recursion, Projected Gradient Descent (PGD),
Box Saturation & Slew Rate Clamping, Cell Voltage Anti-Overcharge, & Actuator Command Dispatch.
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
    lines.append("(* Initialize State at Horizon Step 0 from Current Observer Estimates *)")
    for i in range(8):
        lines.append(f"aStateTraj[0, {i}] := aState_x[{i}];")
    lines.append("")

    lines.append("(* Load Dynamic Recipe Reference Setpoints for MPC Cost Evaluation *)")
    lines.append("aStateRef[0] := 100.0;                              (* Target State-of-Charge reference setpoint [%] *)")
    lines.append("aStateRef[1] := 100.0;                              (* Target State-of-Health retention reference [%] *)")
    lines.append("aStateRef[2] := fRecipe_AgingSoak_Temp_degC;        (* Target chamber temperature setpoint [deg C] *)")
    lines.append("aStateRef[3] := 0.02;                               (* Target minimum SEI growth rate [nm/h] *)")
    lines.append("aStateRef[4] := 6.50;                               (* Target minimum charge-transfer resistance [mOhm] *)")
    lines.append("aStateRef[5] := 1500.0;                             (* Target optimal double-layer capacitance [F] *)")
    lines.append("aStateRef[6] := 0.0;                                (* Target net zero DC bus power ripple [kW] *)")
    lines.append("aStateRef[7] := 150.0;                              (* Target nominal cold plate heat dissipation [W] *)")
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
        lines.append(f"fCostHorizon := fCostHorizon + (mP_Weight[{i}] * (aStateTraj[8, {i}] - aStateRef[{i}]) * (aStateTraj[8, {i}] - aStateRef[{i}]));")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.3: BACKWARD ADJOINT COSTATE RECURSION (STEPS k = 8 DOWN TO 0)                                     *)")
    lines.append("(* Terminal Boundary Condition: lambda_8 = P * (x_8 - x_ref)                                          *)")
    lines.append("(* Recursion: lambda_k = A^T * lambda_{k+1} + Q * (x_k - x_ref)                                        *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Terminal Costate at k = 8 *)")
    for i in range(8):
        lines.append(f"aAdjoint_lambda[8, {i}] := mP_Weight[{i}] * (aStateTraj[8, {i}] - aStateRef[{i}]);")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"(* Backward Adjoint Costate Step k = {k} *)")
        for i in range(8):
            # A^T multiplication: sum over rows j of A[j, i] * lambda[k+1, j]
            at_terms = [f"(mA_Matrix[{j}, {i}] * aAdjoint_lambda[{k+1}, {j}])" for j in range(8)]
            expr = " +\n        ".join(at_terms)
            lines.append(f"aAdjoint_lambda[{k}, {i}] :=\n        {expr} +\n        (mQ_Weight[{i}] * (aStateTraj[{k}, {i}] - aStateRef[{i}]));")
            lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.4: CONTROL GRADIENT COMPUTATION & PROJECTED GRADIENT DESCENT (PGD)                                *)")
    lines.append("(* Gradient: grad_u = B^T * lambda_{k+1} + R * u_k                                                     *)")
    lines.append("(* Candidate Update: u_cand = u - alpha * grad_u                                                        *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* Gradient & PGD Update for Horizon Step k = {k} *)")
        for m in range(8):
            # B^T multiplication: sum over j of B[j, m] * lambda[k+1, j]
            bt_terms = [f"(mB_Matrix[{j}, {m}] * aAdjoint_lambda[{k+1}, {j}])" for j in range(8)]
            expr = " + ".join(bt_terms)
            lines.append(f"fTemp_ControlGradSum := {expr} + (mR_Weight[{m}] * aControlTraj[{k}, {m}]);")
            lines.append(f"aControlGrad[{k}, {m}] := fTemp_ControlGradSum;")
            lines.append(f"fTemp_CandidateControl := aControlTraj[{k}, {m}] - (fAlpha_PGD * fTemp_ControlGradSum);")
            lines.append("")
            lines.append(f"(* Box constraint projection on candidate control *)")
            lines.append(f"IF fTemp_CandidateControl < aControlLowerLimit[{m}] THEN")
            lines.append(f"    aControlTraj[{k}, {m}] := aControlLowerLimit[{m}];")
            lines.append(f"ELSIF fTemp_CandidateControl > aControlUpperLimit[{m}] THEN")
            lines.append(f"    aControlTraj[{k}, {m}] := aControlUpperLimit[{m}];")
            lines.append("ELSE")
            lines.append(f"    aControlTraj[{k}, {m}] := fTemp_CandidateControl;")
            lines.append("END_IF;")
            lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.5: PHYSICAL ACTUATOR SLEW RATE LIMITING & ANTI-OVERCHARGE CEILING CLAMPING                        *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Control Input 0: Channel Current Setpoint Slew Clamping (dI/dt <= 50 A/s) *)")
    lines.append("fTemp_MaxSlewDelta := aControlSlewLimit[0] * fCycleTime_s;")
    lines.append("fTemp_DeltaCurrent := aControlTraj[0, 0] - aControl_u[0];")
    lines.append("IF fTemp_DeltaCurrent > fTemp_MaxSlewDelta THEN")
    lines.append("    aControl_u[0] := aControl_u[0] + fTemp_MaxSlewDelta;")
    lines.append("ELSIF fTemp_DeltaCurrent < -fTemp_MaxSlewDelta THEN")
    lines.append("    aControl_u[0] := aControl_u[0] - fTemp_MaxSlewDelta;")
    lines.append("ELSE")
    lines.append("    aControl_u[0] := aControlTraj[0, 0];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Cell Voltage Anti-Overcharge Protective Ceiling Clamp (V_cell <= 4.250 V) *)")
    lines.append("IF fStatus_TrayMaxCellVolt_V >= fRecipe_VoltageClampingCeiling_V THEN")
    lines.append("    (* Hard clamp: inhibit further positive charging current immediately *)")
    lines.append("    IF aControl_u[0] > 0.0 THEN")
    lines.append("        aControl_u[0] := 0.0;")
    lines.append("    END_IF;")
    lines.append("ELSIF fStatus_TrayMaxCellVolt_V >= 4.200 THEN")
    lines.append("    (* Linear taper derate entering CV zone *)")
    lines.append("    fTemp_DeratingFactor := (fRecipe_VoltageClampingCeiling_V - fStatus_TrayMaxCellVolt_V) / (fRecipe_VoltageClampingCeiling_V - 4.200);")
    lines.append("    IF fTemp_DeratingFactor < 0.05 THEN")
    lines.append("        fTemp_DeratingFactor := 0.05;")
    lines.append("    END_IF;")
    lines.append("    IF aControl_u[0] > 0.0 THEN")
    lines.append("        aControl_u[0] := aControl_u[0] * fTemp_DeratingFactor;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Cell High Temperature Derating Clamp (T_max >= 48.0 deg C) *)")
    lines.append("IF fStatus_TrayMaxCellTemp_degC >= 48.0 THEN")
    lines.append("    fTemp_DeratingFactor := (55.0 - fStatus_TrayMaxCellTemp_degC) / (55.0 - 48.0);")
    lines.append("    IF fTemp_DeratingFactor < 0.10 THEN")
    lines.append("        fTemp_DeratingFactor := 0.10;")
    lines.append("    ELSIF fTemp_DeratingFactor > 1.00 THEN")
    lines.append("        fTemp_DeratingFactor := 1.00;")
    lines.append("    END_IF;")
    lines.append("    aControl_u[0] := aControl_u[0] * fTemp_DeratingFactor;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Slew rate limiting and assignment for other 7 actuator channels *)")
    for m in range(1, 8):
        lines.append(f"fTemp_MaxSlewDelta := aControlSlewLimit[{m}] * fCycleTime_s;")
        lines.append(f"IF (aControlTraj[0, {m}] - aControl_u[{m}]) > fTemp_MaxSlewDelta THEN")
        lines.append(f"    aControl_u[{m}] := aControl_u[{m}] + fTemp_MaxSlewDelta;")
        lines.append(f"ELSIF (aControlTraj[0, {m}] - aControl_u[{m}]) < -fTemp_MaxSlewDelta THEN")
        lines.append(f"    aControl_u[{m}] := aControl_u[{m}] - fTemp_MaxSlewDelta;")
        lines.append("ELSE")
        lines.append(f"    aControl_u[{m}] := aControlTraj[0, {m}];")
        lines.append("END_IF;")
        lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.6: PHYSICAL ACTUATOR COMMAND DISPATCH & 512-CHANNEL PWM DUTY SYNTHESIS                            *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("fActuator_AFE_BoostDuty_Cmd_Pct   := aControl_u[1];")
    lines.append("fActuator_ChillerFlowValve_Pct    := aControl_u[3];")
    lines.append("fActuator_CirculationFanSpeed_rpm := aControl_u[4];")
    lines.append("fActuator_ExhaustDamper_Pct       := aControl_u[7];")
    lines.append("")
    lines.append("(* Real-Time SiC MOSFET Switching PWM Duty Synthesis across 512 Inverter Channels *)")
    lines.append("IF fTMR_DCBus_Voted_V > 50.0 THEN")
    lines.append("    FOR nIdx_Channel := 0 TO 511 DO")
    lines.append("        (* Synthesize pulse-width duty cycle based on individual cell terminal voltage *)")
    lines.append("        aCell_PWMDuty_Pct[nIdx_Channel] := (aCell_Voltage_V[nIdx_Channel] / fTMR_DCBus_Voted_V) * 100.0;")
    lines.append("        IF aCell_PWMDuty_Pct[nIdx_Channel] < 0.0 THEN")
    lines.append("            aCell_PWMDuty_Pct[nIdx_Channel] := 0.0;")
    lines.append("        ELSIF aCell_PWMDuty_Pct[nIdx_Channel] > 95.0 THEN")
    lines.append("            aCell_PWMDuty_Pct[nIdx_Channel] := 95.0;")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase4_mpc()
    print(f"p4_mpc: {len(content)} characters, {len(content.splitlines())} lines")
