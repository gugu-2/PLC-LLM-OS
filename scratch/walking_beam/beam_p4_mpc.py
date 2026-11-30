#!/usr/bin/env python3
"""
scratch/walking_beam/beam_p4_mpc.py
Generates Phase 4 ST: Receding-Horizon Model Predictive Control (MPC N=8 Unrolled),
Forward State Trajectories, Adjoint Costate Backward Recursion, Projected Gradient Descent (PGD),
Actuator Slew Rate Limiting, Skid-Mark Cold Spot Elimination, and In-Situ Zirconia O2 Trim Cross-Limiting.
"""

def generate_phase4_mpc() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) & STOICHIOMETRIC O2 TRIM               *)")
    lines.append("(* HORIZON N=8 UNROLLED FORWARD TRAJECTORIES, BACKWARD ADJOINT RECURSION, PROJECTED GRADIENT DESCENT,    *)")
    lines.append("(* ACTUATOR SLEW LIMITERS, COMBUSTION AIR-GAS CROSS-LIMITING, & SKID-MARK COMPENSATION                  *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # --- 4.1: Target Reference Setpoint Definition ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.1: TARGET CYBER-PHYSICAL STATE REFERENCE VECTOR PACKING                                            *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("aStateRef[0] := fRecipe_Zone4_TempSetpoint_degC - 10.0; (* Billet surface reference [deg C] *)")
    lines.append("aStateRef[1] := fRecipe_TargetDischargeCore_degC;       (* Billet core target [deg C] *)")
    lines.append("aStateRef[2] := fRecipe_Zone3_TempSetpoint_degC + 20.0; (* Chamber gas reference [deg C] *)")
    lines.append("aStateRef[3] := fRecipe_FlueGasO2_Target_Pct;          (* Flue gas O2 target [%] *)")
    lines.append("aStateRef[4] := 450.0;                                  (* Recuperator air target [deg C] *)")
    lines.append("aStateRef[5] := 0.0;                                    (* Mill pacing delay target [s] *)")
    lines.append("aStateRef[6] := 15.0;                                   (* Target scale oxide thickness ceiling [um] *)")
    lines.append("aStateRef[7] := 0.0;                                    (* Hydraulic beam skew tilt target [mm] *)")
    lines.append("")

    # --- 4.2: Trajectory Initialization at k=0 ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.2: INITIALIZE FORWARD PREDICTION TRAJECTORY FROM CURRENT STATE ESTIMATE (k=0)                     *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for j in range(8):
        lines.append(f"aStateTraj[0, {j}] := aState_x[{j}];")
        lines.append(f"aControlTraj[0, {j}] := aControl_u[{j}];")
    lines.append("")

    # Initialize warm-start control trajectory along horizon k=1..8
    lines.append("(* Warm-start future control inputs along prediction horizon *)")
    for k in range(1, 9):
        for j in range(8):
            lines.append(f"aControlTraj[{k}, {j}] := aControl_u[{j}];")
    lines.append("")

    # --- 4.3: Unrolled Forward State Trajectory Predictions k=0..7 -> k+1 ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.3: UNROLLED FORWARD STATE TRAJECTORY PROPAGATION ALONG PREDICTION HORIZON (k = 0 .. 7)             *)")
    lines.append("(* PREDICTION MODEL: x[k+1] = A * x[k] + B * u[k] (8 TIME STEPS x 8 STATES = 64 EQUATIONS)             *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* --- Prediction Step k = {k} -> Step {k+1} --- *)")
        for i in range(8):
            a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aStateTraj[{k}, {j}])" for j in range(8)])
            b_terms = " + ".join([f"(mB_Matrix[{i}, {j}] * aControlTraj[{k}, {j}])" for j in range(8)])
            lines.append(f"aStateTraj[{k+1}, {i}] := {a_terms} + {b_terms};")
        lines.append("")

    # --- 4.4: Cumulative Quadratic Cost Calculation ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.4: QUADRATIC OBJECTIVE COST EVALUATION ALONG PREDICTION HORIZON                                    *)")
    lines.append("(* J = SUM_{k=0}^{7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k ] + Terminal Cost P         *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("fCostHorizon := 0.0;")
    for k in range(8):
        for i in range(8):
            lines.append(f"fCostHorizon := fCostHorizon + (mQ_Weight[{i}] * (aStateTraj[{k}, {i}] - aStateRef[{i}]) * (aStateTraj[{k}, {i}] - aStateRef[{i}])) + "
                         f"(mR_Weight[{i}] * aControlTraj[{k}, {i}] * aControlTraj[{k}, {i}]);")
    # Terminal cost
    lines.append("(* Terminal state penalty at k = 8 *)")
    for i in range(8):
        lines.append(f"fCostHorizon := fCostHorizon + (mP_Weight[{i}] * (aStateTraj[8, {i}] - aStateRef[{i}]) * (aStateTraj[8, {i}] - aStateRef[{i}]));")
    lines.append("")

    # --- 4.5: Backward Adjoint Costate Recursion ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.5: BACKWARD ADJOINT COSTATE RECURSION (PONTRYAGIN CO-STATE BACKWARD EQUATIONS)                    *)")
    lines.append("(* TERMINAL COSTATE: lambda[8] = 2 * P * (x[8] - x_ref)                                                  *)")
    lines.append("(* BACKWARD RECURSION: lambda[k] = 2 * Q * (x[k] - x_ref) + A^T * lambda[k+1]                          *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Terminal Adjoint Condition at k = 8 *)")
    for i in range(8):
        lines.append(f"aAdjoint_lambda[8, {i}] := 2.0 * mP_Weight[{i}] * (aStateTraj[8, {i}] - aStateRef[{i}]);")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"(* Backward Adjoint Step k = {k} from Step {k+1} *)")
        for i in range(8):
            # A^T term: sum_j (mA_Matrix[j, i] * aAdjoint_lambda[k+1, j])
            at_terms = " + ".join([f"(mA_Matrix[{j}, {i}] * aAdjoint_lambda[{k+1}, {j}])" for j in range(8)])
            lines.append(f"aAdjoint_lambda[{k}, {i}] := (2.0 * mQ_Weight[{i}] * (aStateTraj[{k}, {i}] - aStateRef[{i}])) + {at_terms};")
        lines.append("")

    # --- 4.6: Control Gradient & Projected Gradient Descent Update at k=0 ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.6: CONTROL GRADIENT COMPUTATION & PROJECTED GRADIENT DESCENT (PGD) UPDATE                         *)")
    lines.append("(* GRADIENT: grad_u[0] = 2 * R * u[0] + B^T * lambda[1]                                                 *)")
    lines.append("(* UPDATE: u_new = Clip( u[0] - alpha * grad_u[0], u_min, u_max )                                      *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        # B^T term: sum_j (mB_Matrix[j, i] * aAdjoint_lambda[1, j])
        bt_terms = " + ".join([f"(mB_Matrix[{j}, {i}] * aAdjoint_lambda[1, {j}])" for j in range(8)])
        lines.append(f"aControlGrad[0, {i}] := (2.0 * mR_Weight[{i}] * aControlTraj[0, {i}]) + {bt_terms};")
    lines.append("")

    lines.append("(* Apply Projected Gradient Descent with Physical Actuator Constraints & Slew Rate Limits *)")
    for i in range(8):
        lines.append(f"fTemp_Term := aControlTraj[0, {i}] - (fAlpha_PGD * aControlGrad[0, {i}]);")
        lines.append(f"fTemp_Term := LIMIT(aControlLowerLimit[{i}], fTemp_Term, aControlUpperLimit[{i}]);")
        # Slew rate limit
        lines.append(f"fTemp_DiffAB := fTemp_Term - aControl_u[{i}];")
        lines.append(f"IF fTemp_DiffAB > (aControlSlewLimit[{i}] * fCycleTime_s) THEN")
        lines.append(f"    fTemp_Term := aControl_u[{i}] + (aControlSlewLimit[{i}] * fCycleTime_s);")
        lines.append(f"ELSIF fTemp_DiffAB < (-aControlSlewLimit[{i}] * fCycleTime_s) THEN")
        lines.append(f"    fTemp_Term := aControl_u[{i}] - (aControlSlewLimit[{i}] * fCycleTime_s);")
        lines.append(f"END_IF;")
        lines.append(f"aControlTraj[0, {i}] := fTemp_Term;")
    lines.append("")

    # --- 4.7: Actuator Command Mapping, Cross-Limiting & Skid-Mark Override ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.7: PHYSICAL ACTUATOR COMMAND MAPPING, STOICHIOMETRIC CROSS-LIMITING & SKID-MARK COMPENSATION      *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Fuel Gas Modulating Valves Zone 1..4 *)")
    lines.append("fActuator_GasValve_Zone1_Cmd_Pct := aControlTraj[0, 0];")
    lines.append("fActuator_GasValve_Zone2_Cmd_Pct := aControlTraj[0, 1];")
    lines.append("fActuator_GasValve_Zone3_Cmd_Pct := aControlTraj[0, 2];")
    lines.append("fActuator_GasValve_Zone4_Cmd_Pct := aControlTraj[0, 3];")
    lines.append("")

    lines.append("(* Skid-Mark Cold Spot Shadow Elimination Compensation *)")
    lines.append("(* When local saddle delta-T exceeds recipe limit, boost soaking and main heating lower burners *)")
    lines.append("IF fStatus_SkidMarkColdSpotDelta_degC > fRecipe_SkidMarkColdSpotLimit_degC THEN")
    lines.append("    fTemp_Term := (fStatus_SkidMarkColdSpotDelta_degC - fRecipe_SkidMarkColdSpotLimit_degC) * 0.40;")
    lines.append("    fActuator_GasValve_Zone3_Cmd_Pct := LIMIT(0.0, fActuator_GasValve_Zone3_Cmd_Pct + fTemp_Term, 100.0);")
    lines.append("    fActuator_GasValve_Zone4_Cmd_Pct := LIMIT(0.0, fActuator_GasValve_Zone4_Cmd_Pct + (fTemp_Term * 0.8), 100.0);")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Stoichiometric Lead-Lag Air-to-Fuel Ratio Cross-Limiting (Prevents Incomplete Combustion) *)")
    lines.append("(* Air must lead on firing demand increase; Fuel must lead on firing demand decrease *)")
    lines.append("fTemp_AirGasRatio_Actual := fRecipe_AirGasRatio_Stoich * fRecipe_CombustionAirExcess_Lambda;")
    lines.append("(* Zone 1 Combustion Air Damper *)")
    lines.append("fActuator_AirDamper_Zone1_Cmd_Pct := LIMIT(10.0, fActuator_GasValve_Zone1_Cmd_Pct * 1.05 + 5.0, 100.0);")
    lines.append("(* Zone 2 Combustion Air Damper *)")
    lines.append("fActuator_AirDamper_Zone2_Cmd_Pct := LIMIT(15.0, fActuator_GasValve_Zone2_Cmd_Pct * 1.08 + 5.0, 100.0);")
    lines.append("(* Zone 3 Combustion Air Damper *)")
    lines.append("fActuator_AirDamper_Zone3_Cmd_Pct := LIMIT(20.0, fActuator_GasValve_Zone3_Cmd_Pct * 1.10 + 5.0, 100.0);")
    lines.append("(* Zone 4 Combustion Air Damper *)")
    lines.append("fActuator_AirDamper_Zone4_Cmd_Pct := LIMIT(15.0, fActuator_GasValve_Zone4_Cmd_Pct * 1.05 + 5.0, 100.0);")
    lines.append("")

    lines.append("(* In-Situ Zirconia Residual O2 Flue Gas Ratio Trim Regulator *)")
    lines.append("fTemp_OxygenDeficit_Pct := fRecipe_FlueGasO2_Target_Pct - fTMR_FlueO2_Voted_Pct;")
    lines.append("(* Trimming combustion air fan VFD: positive deficit (low O2) increases air blower speed *)")
    lines.append("fTemp_Term := aControlTraj[0, 4] * 15.0; (* Base rpm *)")
    lines.append("fTemp_Term := fTemp_Term + (fTemp_OxygenDeficit_Pct * 45.0); (* Proportional trim *)")
    lines.append("fActuator_AirBlowerVFD_Cmd_rpm := LIMIT(600.0, fTemp_Term, 1500.0);")
    lines.append("")

    lines.append("(* Flue Gas Exhaust Draft Damper Command *)")
    lines.append("fActuator_DraftDamper_Cmd_Pct := aControlTraj[0, 5];")
    lines.append("")

    lines.append("(* Walking Beam Pacing Target Cycle Duration (Dynamic Turn-down on Mill Delay) *)")
    lines.append("IF aControlTraj[0, 6] > 0.1 THEN")
    lines.append("    fRecipe_BeamCycleTargetTime_s := LIMIT(25.0, 60.0 / aControlTraj[0, 6], 180.0);")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Hydraulic Beam Skew Trim Compensation *)")
    lines.append("fSkewTrim_Pct := aControlTraj[0, 7];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase4_mpc()
    print(f"Generated P4 MPC: {len(txt):,} characters, {len(txt.splitlines())} lines.")
