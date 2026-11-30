# scratch/electrolyte_p4_mpc.py
"""
Lumina IEC 61131-3 Synthetic Data Generator - Phase 4: Receding-Horizon Model Predictive Control (MPC)
Target: FB_Automotive_EV_BatteryCell_VacuumElectrolyteInjection
"""

def get_part4_lines():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                *)")
    lines.append("(* Horizon N=8, 8 States, 6 Controls, Quadratic Penalties Q, R, P, Backward Adjoint Costate Lambda     *)")
    lines.append("(* Unrolled Explicit Numerical Optimization (Zero Truncation, Zero Iteration Loops in Real-Time Path) *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    # MPC Reference Trajectory Generation based on active PackML stage
    lines.append("(* Reference Trajectory Generation Over Horizon N=8 Based on Active Production Recipe Targets *)")
    lines.append("FOR nLoopHorizon := 0 TO 8 DO")
    lines.append("    (* Default State Reference Vector Targets *)")
    lines.append("    rX_Reference[nLoopHorizon, 0] := rRecipeVacStage4Target_mbar; (* Chamber pressure target [mbar] *)")
    lines.append("    rX_Reference[nLoopHorizon, 1] := rSupplyTankArgonPadPressure; (* Injection line target [bar] *)")
    lines.append("    rX_Reference[nLoopHorizon, 2] := rRecipeTargetDoseMass_g; (* Target electrolyte dosing mass [g] *)")
    lines.append("    rX_Reference[nLoopHorizon, 3] := 65.0; (* Full stack penetration target [mm] *)")
    lines.append("    rX_Reference[nLoopHorizon, 4] := 100.0; (* Full pore saturation target [%] *)")
    lines.append("    rX_Reference[nLoopHorizon, 5] := 0.8; (* Target dissolved gas bubble minimum [ppm] *)")
    lines.append("    rX_Reference[nLoopHorizon, 6] := rRecipeTargetWettingZct_mOhm; (* Wetting charge transfer impedance target [mOhm] *)")
    lines.append("    rX_Reference[nLoopHorizon, 7] := rRecipeTargetWettingR0_mOhm; (* Ohmic bulk resistance target [mOhm] *)")
    lines.append("")
    lines.append("    (* Process-Stage Adaptive Reference Shaping *)")
    lines.append("    IF (nPackML_State = 40) THEN")
    lines.append("        rX_Reference[nLoopHorizon, 0] := rRecipeVacStage1Target_mbar; (* Roughing target 100 mbar *)")
    lines.append("    ELSIF (nPackML_State = 50) THEN")
    lines.append("        rX_Reference[nLoopHorizon, 0] := rRecipeVacStage2Target_mbar; (* Roots target 10 mbar *)")
    lines.append("    ELSIF (nPackML_State = 60) THEN")
    lines.append("        rX_Reference[nLoopHorizon, 0] := rRecipeVacStage3Target_mbar; (* Fine target 1.0 mbar *)")
    lines.append("    ELSIF (nPackML_State = 70) OR (nPackML_State = 80) OR (nPackML_State = 90) THEN")
    lines.append("        rX_Reference[nLoopHorizon, 0] := rRecipeVacStage4Target_mbar; (* Deep vacuum target 0.05 mbar *)")
    lines.append("    ELSIF (nPackML_State = 110) THEN")
    lines.append("        rX_Reference[nLoopHorizon, 0] := rRecipePositiveSoakTarget_bar * 1000.0; (* Positive soak 1800 mbar *)")
    lines.append("    ELSIF (nPackML_State = 120) THEN")
    lines.append("        rX_Reference[nLoopHorizon, 0] := 1013.25; (* Controlled vent to 1013 mbar *)")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("")

    # Initialize k=0 trajectory with current estimated state
    lines.append("(* Step 0 Initial Condition: rX_MpcTraj[0, :] = rX_hat[:] *)")
    for i in range(8):
        lines.append(f"rX_MpcTraj[0, {i}] := rX_hat[{i}];")
    lines.append("")

    # UNROLLED FORWARD TRAJECTORY PREDICTION (k = 0 to 7)
    lines.append("(* ===================================================================================== *)")
    lines.append("(* UNROLLED FORWARD STATE TRAJECTORY PROPAGATION OVER HORIZON N=8                        *)")
    lines.append("(* x_{traj}[k+1] = A * x_{traj}[k] + B * u_{traj}[k] for k = 0..7                        *)")
    lines.append("(* ===================================================================================== *)")
    for k in range(8):
        lines.append(f"(* --- MPC Forward Prediction Step k = {k} -> {k+1} --- *)")
        for i in range(8):
            a_terms = " + ".join([f"(rStateA[{i}, {j}] * rX_MpcTraj[{k}, {j}])" for j in range(8)])
            b_terms = " + ".join([f"(rStateB[{i}, {m}] * rU_MpcTraj[{k}, {m}])" for m in range(6)])
            lines.append(f"rX_MpcTraj[{k+1}, {i}] := {a_terms} + {b_terms};")
        lines.append("")

    # QUADRATIC COST EVALUATION OVER HORIZON
    lines.append("(* ===================================================================================== *)")
    lines.append("(* QUADRATIC OBJECTIVE FUNCTION J_N EVALUATION OVER HORIZON                              *)")
    lines.append("(* J = sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k ] + Terminal Cost  *)")
    lines.append("(* ===================================================================================== *)")
    lines.append("rMpcTotalCost := 0.0;")
    for k in range(8):
        lines.append(f"(* Stage Cost at k = {k} *)")
        q_terms = " + ".join([f"(rQ_Weights[{i}] * (rX_MpcTraj[{k}, {i}] - rX_Reference[{k}, {i}]) * (rX_MpcTraj[{k}, {i}] - rX_Reference[{k}, {i}]))" for i in range(8)])
        r_terms = " + ".join([f"(rR_Weights[{m}] * rU_MpcTraj[{k}, {m}] * rU_MpcTraj[{k}, {m}])" for m in range(6)])
        lines.append(f"rMpcStageCost_State[{k}] := {q_terms};")
        lines.append(f"rMpcStageCost_Control[{k}] := {r_terms};")
        lines.append(f"rMpcTotalCost := rMpcTotalCost + rMpcStageCost_State[{k}] + rMpcStageCost_Control[{k}];")
        lines.append("")

    # Terminal Cost
    lines.append("(* Terminal Cost at k = 8 *)")
    p_terms = " + ".join([f"(rP_Weights[{i}] * (rX_MpcTraj[8, {i}] - rX_Reference[8, {i}]) * (rX_MpcTraj[8, {i}] - rX_Reference[8, {i}]))" for i in range(8)])
    lines.append(f"rMpcTerminalCost := {p_terms};")
    lines.append("rMpcTotalCost := rMpcTotalCost + rMpcTerminalCost;")
    lines.append("")

    # UNROLLED BACKWARD ADJOINT COSTATE RECURSION (lambda_k)
    lines.append("(* ===================================================================================== *)")
    lines.append("(* UNROLLED BACKWARD ADJOINT COSTATE RECURSION: lambda[k]                                *)")
    lines.append("(* Terminal Condition: lambda[8] = 2 * P * (x_traj[8] - x_ref[8])                        *)")
    lines.append("(* Backward Step: lambda[k] = A^T * lambda[k+1] + 2 * Q * (x_traj[k] - x_ref[k])         *)")
    lines.append("(* ===================================================================================== *)")
    lines.append("(* Terminal Adjoint Costate Initialization at k = 8 *)")
    for i in range(8):
        lines.append(f"rLambda_Adj[8, {i}] := 2.0 * rP_Weights[{i}] * (rX_MpcTraj[8, {i}] - rX_Reference[8, {i}]);")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"(* Backward Adjoint Costate at Step k = {k} *)")
        for i in range(8):
            a_trans_terms = " + ".join([f"(rStateATrans[{i}, {j}] * rLambda_Adj[{k+1}, {j}])" for j in range(8)])
            q_term = f"(2.0 * rQ_Weights[{i}] * (rX_MpcTraj[{k}, {i}] - rX_Reference[{k}, {i}]))"
            lines.append(f"rLambda_Adj[{k}, {i}] := {a_trans_terms} + {q_term};")
        lines.append("")

    # UNROLLED CONTROL GRADIENT EVALUATION (nabla_u J)
    lines.append("(* ===================================================================================== *)")
    lines.append("(* CONTROL GRADIENT EVALUATION: grad_u J[k, m] = B^T * lambda[k+1] + 2 * R * u[k]       *)")
    lines.append("(* ===================================================================================== *)")
    for k in range(8):
        lines.append(f"(* Control Gradient at Step k = {k} *)")
        for m in range(6):
            b_trans_terms = " + ".join([f"(rStateBTrans[{m}, {j}] * rLambda_Adj[{k+1}, {j}])" for j in range(8)])
            r_term = f"(2.0 * rR_Weights[{m}] * rU_MpcTraj[{k}, {m}])"
            lines.append(f"rGrad_CostU[{k}, {m}] := {b_trans_terms} + {r_term};")
        lines.append("")

    # PROJECTED GRADIENT DESCENT (PGD) UPDATE WITH ACTUATOR CONSTRAINTS
    lines.append("(* ===================================================================================== *)")
    lines.append("(* PROJECTED GRADIENT DESCENT (PGD) ACTUATOR UPDATE & SLEW RATE CONSTRAINTS             *)")
    lines.append("(* u_{new}[k] = sat(u[k] - alpha * grad_u J[k], u_min, u_max)                            *)")
    lines.append("(* ===================================================================================== *)")
    for k in range(8):
        lines.append(f"(* PGD Step k = {k} Actuator Update *)")
        for m in range(6):
            lines.append(f"rTempFloat1 := rU_MpcTraj[{k}, {m}] - (rMpcAlpha_StepSize * rGrad_CostU[{k}, {m}]);")
            # Lower / Upper Saturation
            lines.append(f"IF rTempFloat1 < rU_min_limits[{m}] THEN")
            lines.append(f"    rTempFloat1 := rU_min_limits[{m}];")
            lines.append(f"ELSIF rTempFloat1 > rU_max_limits[{m}] THEN")
            lines.append(f"    rTempFloat1 := rU_max_limits[{m}];")
            lines.append(f"END_IF;")
            
            # Slew rate constraint relative to previous step or previous applied
            if k == 0:
                lines.append(f"IF (rTempFloat1 - rU_applied_prev[{m}]) > rU_rate_limits[{m}] THEN")
                lines.append(f"    rTempFloat1 := rU_applied_prev[{m}] + rU_rate_limits[{m}];")
                lines.append(f"ELSIF (rU_applied_prev[{m}] - rTempFloat1) > rU_rate_limits[{m}] THEN")
                lines.append(f"    rTempFloat1 := rU_applied_prev[{m}] - rU_rate_limits[{m}];")
                lines.append(f"END_IF;")
            else:
                lines.append(f"IF (rTempFloat1 - rU_MpcTraj[{k-1}, {m}]) > rU_rate_limits[{m}] THEN")
                lines.append(f"    rTempFloat1 := rU_MpcTraj[{k-1}, {m}] + rU_rate_limits[{m}];")
                lines.append(f"ELSIF (rU_MpcTraj[{k-1}, {m}] - rTempFloat1) > rU_rate_limits[{m}] THEN")
                lines.append(f"    rTempFloat1 := rU_MpcTraj[{k-1}, {m}] - rU_rate_limits[{m}];")
                lines.append(f"END_IF;")
            lines.append(f"rU_MpcTraj[{k}, {m}] := rTempFloat1;")
        lines.append("")

    # Physical Actuator Dispatch from Step 0 of MPC Horizon
    lines.append("(* ===================================================================================== *)")
    lines.append("(* RECEDING-HORIZON OPTIMAL CONTROL DISPATCH: APPLY u_{opt}[0] TO ACTUATORS              *)")
    lines.append("(* ===================================================================================== *)")
    lines.append("(* Save applied command for previous-cycle slew reference *)")
    for m in range(6):
        lines.append(f"rU_applied_prev[{m}] := rU_MpcTraj[0, {m}];")
    lines.append("")
    
    lines.append("(* Actuator 0: Roughing Vacuum Conductance Throttle Butterfly Valve *)")
    lines.append("IF (nPackML_State = 40) OR (nPackML_State = 50) OR (nPackML_State = 60) OR (nPackML_State = 70) THEN")
    lines.append("    rVacThrottleValveCmd_Pct := rU_MpcTraj[0, 0];")
    lines.append("ELSE")
    lines.append("    rVacThrottleValveCmd_Pct := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Actuator 1: Turbomolecular / Cryo High-Vacuum Pendulum Gate Valve *)")
    lines.append("IF (nPackML_State = 70) OR (nPackML_State = 80) OR (nPackML_State = 90) THEN")
    lines.append("    IF rU_MpcTraj[0, 1] > 35.0 THEN")
    lines.append("        bVacDeepGateValveCmd := TRUE;")
    lines.append("    ELSE")
    lines.append("        bVacDeepGateValveCmd := FALSE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    bVacDeepGateValveCmd := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Actuator 2: Precision Piezo Micro-Dispensing Injection Valve Stroke *)")
    lines.append("IF (nPackML_State = 80) THEN")
    lines.append("    rPiezoDoseValveStroke_Pct := rU_MpcTraj[0, 2];")
    lines.append("    bPiezoFastCutoffValveCmd := TRUE;")
    lines.append("ELSE")
    lines.append("    rPiezoDoseValveStroke_Pct := 0.0;")
    lines.append("    bPiezoFastCutoffValveCmd := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Actuator 3: Argon Positive-Pressure Soak Ballast Valve *)")
    lines.append("IF (nPackML_State = 110) THEN")
    lines.append("    rArgonSoakPressurizeValve_Pct := rU_MpcTraj[0, 3];")
    lines.append("ELSE")
    lines.append("    rArgonSoakPressurizeValve_Pct := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Actuator 4: Ultrasonic Cavitation Degassing Transducer Horn *)")
    lines.append("IF (nPackML_State = 100) THEN")
    lines.append("    bUltrasonicGeneratorEnable := TRUE;")
    lines.append("    rUltrasonicPowerSet_Watts := (rU_MpcTraj[0, 4] / 100.0) * 500.0; (* 0..500 Watts acoustic *)")
    lines.append("    rUltrasonicFreqTarget_kHz := 28.0; (* Resonant sweep base frequency [kHz] *)")
    lines.append("ELSE")
    lines.append("    bUltrasonicGeneratorEnable := FALSE;")
    lines.append("    rUltrasonicPowerSet_Watts := 0.0;")
    lines.append("    rUltrasonicFreqTarget_kHz := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    return lines

if __name__ == "__main__":
    code = "\n".join(get_part4_lines())
    print(f"Phase 4 Line Count: {len(get_part4_lines()):,}")
    print(f"Phase 4 Character Count: {len(code):,}")
