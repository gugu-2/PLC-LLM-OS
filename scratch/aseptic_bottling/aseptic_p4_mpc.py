#!/usr/bin/env python3
"""
scratch/aseptic_bottling/aseptic_p4_mpc.py
Generates Phase 3 ST: Receding-Horizon Model Predictive Control (MPC N=8)
Unrolled Forward Trajectories (8 states x 8 steps), Stage Cost Accumulation,
Terminal Cost Penalty, Backward Adjoint Costate Recursion (k=8 down to 0),
Projected Gradient Descent (PGD) with Box Constraints & Actuator Slew Rate Limiters,
and 72-Station Electronic Load Cell Dosing Trim & Anti-Drip Valve Piezo Actuator Control.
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
    lines.append("aStateRef[0] := 220.0;                             (* Target nominal mass dosing flow rate [g/s] *)")
    lines.append("aStateRef[1] := 185.0;                             (* Target container liquid meniscus fill height [mm] *)")
    lines.append("aStateRef[2] := 180.0;                             (* Target nozzle vertical submerged position [mm] *)")
    lines.append("aStateRef[3] := 45.0;                              (* Target cleanroom isolator positive overpressure [Pa] *)")
    lines.append("aStateRef[4] := 0.0;                               (* Target bubble froth foam height [mm] *)")
    lines.append("aStateRef[5] := 2.40;                              (* Target sanitary product manifold pressure [bar] *)")
    lines.append("aStateRef[6] := 0.45;                              (* Target sterile air HEPA laminar face velocity [m/s] *)")
    lines.append("aStateRef[7] := 0.10;                              (* Target liquid dissolved oxygen concentration [ppm] *)")
    lines.append("")

    lines.append("(* Load Quadratic Penalty Diagonal Weights: Q (States), R (Controls), P (Terminal) *)")
    q_weights = [1.2, 5.0, 4.0, 10.0, 8.0, 6.0, 12.0, 15.0]
    r_weights = [0.1, 0.05, 0.02, 0.08, 0.5, 0.2, 0.05, 0.1]
    p_weights = [2.5, 12.0, 8.0, 25.0, 18.0, 14.0, 28.0, 35.0]

    for i in range(8):
        lines.append(f"mQ_Weight[{i}] := {q_weights[i]:.2f};")
        lines.append(f"mR_Weight[{i}] := {r_weights[i]:.2f};")
        lines.append(f"mP_Weight[{i}] := {p_weights[i]:.2f};")
    lines.append("")

    lines.append("(* Actuator Box Saturation Limits & Maximum Permissible Slew Rates *)")
    u_min = [0.0, -350.0, 600.0, 0.0, 0.0, 0.0, 5.0, 0.0]
    u_max = [100.0, 250.0, 2800.0, 100.0, 50.0, 100.0, 95.0, 100.0]
    u_slew = [500.0, 1200.0, 400.0, 150.0, 100.0, 300.0, 80.0, 120.0]

    for m in range(8):
        lines.append(f"aControlLowerLimit[{m}] := {u_min[m]:.1f};")
        lines.append(f"aControlUpperLimit[{m}] := {u_max[m]:.1f};")
        lines.append(f"aControlSlewLimit[{m}]  := {u_slew[m]:.1f};")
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
            expr = " +\n        ".join(a_terms + b_terms)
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
    lines.append("(* 3.5: PHYSICAL ACTUATOR SLEW RATE LIMITING & DISPATCH                                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for m in range(8):
        lines.append(f"fTemp_MaxSlewDelta := aControlSlewLimit[{m}] * fCycleTime_s;")
        lines.append(f"fTemp_DeltaActuator := aControlTraj[0, {m}] - aControl_u[{m}];")
        lines.append(f"IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN")
        lines.append(f"    aControl_u[{m}] := aControl_u[{m}] + fTemp_MaxSlewDelta;")
        lines.append(f"ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN")
        lines.append(f"    aControl_u[{m}] := aControl_u[{m}] - fTemp_MaxSlewDelta;")
        lines.append("ELSE")
        lines.append(f"    aControl_u[{m}] := aControlTraj[0, {m}];")
        lines.append("END_IF;")
        lines.append("")

    lines.append("(* Actuator supervisory setpoint assignment *)")
    lines.append("rActuator_ManifoldRegValve_Pct       := aControl_u[3];")
    lines.append("rActuator_HEPA_FanSpeed_rpm          := aControl_u[2];")
    lines.append("rActuator_IsolatorExhaustDamper_Pct  := aControl_u[6];")
    lines.append("rActuator_VHP_InjectionValve_Pct     := aControl_u[7];")
    lines.append("rActuator_LN2_DosingPulse_ms         := aControl_u[4];")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.6: 72-STATION ELECTRONIC LOAD CELL DIRECT NET-WEIGHT PIEZO DOSING CONTROL LOOPS                  *)")
    lines.append("(* FAST GROSS FILLING (80%), SLOW FINE TRIM DOSING (100%), & PREDICTIVE IN-FLIGHT CUTOFF               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("FOR nIdx_Station := 0 TO 71 DO")
    lines.append("    (* Station Dosing Sequence Logic *)")
    lines.append("    CASE aHeadStateStep[nIdx_Station] OF")
    lines.append("        0: (* Station Idle / Waiting for Bottle Docking *)")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;")
    lines.append("            aNozzleServoTarget_mm[nIdx_Station] := 0.0; (* Retracted position *)")
    lines.append("            aHeadFillingDuration_ms[nIdx_Station] := 0.0;")
    lines.append("")
    lines.append("        1: (* Tare Weight Acquisition at Infeed Starwheel *)")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;")
    lines.append("            aContainerTareWeight_g[nIdx_Station] := aLoadCell_Filtered_g[nIdx_Station];")
    lines.append("")
    lines.append("        2: (* Nozzle Bottom-Up Diving Meniscus Search *)")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;")
    lines.append("            aNozzleServoTarget_mm[nIdx_Station] := rBottleTotalHeight_mm - 15.0; (* Deep bottom immersion *)")
    lines.append("")
    lines.append("        3: (* Fast Gross Weight Dosing (0% to 80% Volume) *)")
    lines.append("            (* Open piezo valve to fast fill opening setpoint with individual station trim *)")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 92.5 + aStationFillingValveTrim_Pct[nIdx_Station];")
    lines.append("            IF aValvePiezoCmd_Pct[nIdx_Station] > 100.0 THEN")
    lines.append("                aValvePiezoCmd_Pct[nIdx_Station] := 100.0;")
    lines.append("            END_IF;")
    lines.append("            aHeadFillingDuration_ms[nIdx_Station] := aHeadFillingDuration_ms[nIdx_Station] + 1.0;")
    lines.append("            (* Follow rising meniscus with bottom-up lift *)")
    lines.append("            aNozzleServoTarget_mm[nIdx_Station] := aState_x[1] + 5.0;")
    lines.append("            (* Transition to fine trim at 80% weight threshold *)")
    lines.append("            IF aContainerNetWeight_g[nIdx_Station] >= (0.80 * rTargetNetWeight_g) THEN")
    lines.append("                aHeadStateStep[nIdx_Station] := 4; (* Transition to Fine Trim Dosing *)")
    lines.append("            END_IF;")
    lines.append("")
    lines.append("        4: (* Slow Fine Trim Weight Dosing (80% to 100% Target) *)")
    lines.append("            (* Throttled laminar flow to prevent splashing and bubble entrainment *)")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 24.0 + (aStationFillingValveTrim_Pct[nIdx_Station] * 0.35);")
    lines.append("            aHeadFillingDuration_ms[nIdx_Station] := aHeadFillingDuration_ms[nIdx_Station] + 1.0;")
    lines.append("            aNozzleServoTarget_mm[nIdx_Station] := aState_x[1] + 5.0;")
    lines.append("            (* Check predictive cutoff threshold accounting for in-flight liquid column *)")
    lines.append("            IF aContainerNetWeight_g[nIdx_Station] >= aHeadCutoffWeightTarget_g[nIdx_Station] THEN")
    lines.append("                aValvePiezoCmd_Pct[nIdx_Station] := 0.0; (* Cut off dosing instantaneously *)")
    lines.append("                aHeadStateStep[nIdx_Station] := 5;       (* Transition to Anti-Drip Snift *)")
    lines.append("            END_IF;")
    lines.append("")
    lines.append("        5: (* Anti-Drip Vacuum Snift & Nozzle Retract *)")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;")
    lines.append("            aNozzleServoTarget_mm[nIdx_Station] := 0.0; (* Rapid retract up to clearance height *)")
    lines.append("")
    lines.append("        6: (* Outfeed Gross Weight Verification & Check-Weighing *)")
    lines.append("            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;")
    lines.append("            aContainerGrossWeight_g[nIdx_Station] := aLoadCell_Filtered_g[nIdx_Station];")
    lines.append("            aContainerNetWeight_g[nIdx_Station] :=")
    lines.append("                aContainerGrossWeight_g[nIdx_Station] - aContainerTareWeight_g[nIdx_Station] - aStationNetWeightTareTable_g[nIdx_Station];")
    lines.append("    END_CASE;")
    lines.append("END_FOR;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase4_mpc()
    print(f"Phase 4 generated: {len(s)} characters, {len(s.splitlines())} lines.")
