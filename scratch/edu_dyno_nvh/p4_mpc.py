#!/usr/bin/env python3
"""Part 4: Unrolled Receding-Horizon MPC Optimization (N=8) with 2 Full PGD Iterations & Slew Limits.
FB_Automotive_EV_EDU_Dyno_NVH_AcousticTesting
"""

def generate_p4_mpc() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N = 8) WITH UNROLLED PGD         *)")
    lines.append("(*   Minimize J = sum_{k=0}^{7} (e[k]^T Q e[k] + u[k]^T R u[k]) + e[8]^T P e[8] *)")
    lines.append("(*   Subject to: x[k+1] = A x[k] + B u[k], u_min <= u[k] <= u_max, |du| <= slew *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")
    lines.append("(* Step 3.0: Construct Reference Target State Vector vecX_Ref from PackML State *)")
    lines.append("vecX_Ref[1] := rTargetDynoSpeed_RPM * 0.10471976; (* Target angular speed [rad/s] *)")
    lines.append("vecX_Ref[2] := 0.0;                              (* Target steady torsional windup [rad] *)")
    lines.append("vecX_Ref[3] := 3.50;                             (* Nominal lubrication pressure [bar] *)")
    lines.append("vecX_Ref[4] := 65.00;                            (* Operating stator core temperature [deg C] *)")
    lines.append("vecX_Ref[5] := rATF_ConditioningTemp_degC;       (* ATF conditioned sump temperature [deg C] *)")
    lines.append("vecX_Ref[6] := 4.25;                             (* Nominal EDU internal parasitic drag [Nm] *)")
    lines.append("vecX_Ref[7] := 0.20;                             (* Baseline radial structural vibration [m/s2] *)")
    lines.append("vecX_Ref[8] := 0.05;                             (* Baseline acoustic enclosure pressure [Pa] *)")
    lines.append("")
    lines.append("(* Warm-Start Initial Horizon State x[0|t] from Current State Estimate *)")
    for i in range(1, 9):
        lines.append(f"arrMpcX[0, {i}] := vecX[{i}];")
    lines.append("")
    lines.append("(* Shift Previous Optimal Control Sequence for Warm-Starting Horizon *)")
    for k in range(7):
        for m in range(1, 5):
            lines.append(f"arrMpcU[{k}, {m}] := arrMpcU[{k+1}, {m}];")
    for m in range(1, 5):
        lines.append(f"arrMpcU[7, {m}] := arrMpcU[6, {m}];")
    lines.append("")

    state_names = [
        "x1: Rotor Speed [rad/s]",
        "x2: Shaft Windup [rad]",
        "x3: Lube Press [bar]",
        "x4: Stator Temp [deg C]",
        "x5: ATF Temp [deg C]",
        "x6: Drag Torq [Nm]",
        "x7: Casing Vib [m/s2]",
        "x8: Sound Energy [Pa]"
    ]
    control_names = [
        "u1: Input Dyno Torque [Nm]",
        "u2: ATF Pump Speed [%]",
        "u3: Heat Exchanger [%]",
        "u4: Axle Bias Torque [Nm]"
    ]

    # Unroll 2 full iterations of Projected Gradient Descent
    for pgd_iter in range(1, 3):
        lines.append(f"(* ============================================================================ *)")
        lines.append(f"(* MPC PROJECTED GRADIENT DESCENT ITERATION #{pgd_iter} (HORIZON N = 8)                 *)")
        lines.append(f"(* ============================================================================ *)")
        lines.append("")

        # 1. Forward state simulation: arrMpcX[k+1, i] = A * arrMpcX[k] + B * arrMpcU[k]
        lines.append(f"(* --- Iteration #{pgd_iter} Step A: Forward State Rollout Over N=8 Horizon --- *)")
        for k in range(8):
            lines.append(f"(* Horizon Stage k={k} -> k={k+1}: State Propagation *)")
            for i in range(1, 9):
                lines.append(f"arrMpcX[{k+1}, {i}] :=")
                for j in range(1, 9):
                    lines.append(f"    (matA[{i}, {j}] * arrMpcX[{k}, {j}]) +")
                for m in range(1, 4):
                    lines.append(f"    (matB[{i}, {m}] * arrMpcU[{k}, {m}]) +")
                lines.append(f"    (matB[{i}, 4] * arrMpcU[{k}, 4]);")
            lines.append("")

        # 2. Terminal costate calculation: lambda[8] = P * (x[8] - x_ref)
        lines.append(f"(* --- Iteration #{pgd_iter} Step B: Terminal Costate Adjoint Vector lambda[8] = P * (x[8] - x_ref) --- *)")
        for i in range(1, 9):
            lines.append(f"arrMpcLambda[8, {i}] :=")
            for j in range(1, 8):
                lines.append(f"    (matP[{i}, {j}] * (arrMpcX[8, {j}] - vecX_Ref[{j}])) +")
            lines.append(f"    (matP[{i}, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));")
        lines.append("")

        # 3. Backward adjoint costate sweep: lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1]
        lines.append(f"(* --- Iteration #{pgd_iter} Step C: Backward Adjoint Sweep k=7 down to 0 --- *)")
        for k in range(7, -1, -1):
            lines.append(f"(* Backward Stage k={k}: lambda[{k}] = Q * (x[{k}] - x_ref) + A^T * lambda[{k+1}] *)")
            for i in range(1, 9):
                lines.append(f"arrMpcLambda[{k}, {i}] :=")
                for j in range(1, 9):
                    lines.append(f"    (matQ[{i}, {j}] * (arrMpcX[{k}, {j}] - vecX_Ref[{j}])) +")
                for j in range(1, 8):
                    lines.append(f"    (matA[{j}, {i}] * arrMpcLambda[{k+1}, {j}]) +")
                lines.append(f"    (matA[8, {i}] * arrMpcLambda[{k+1}, 8]);")
            lines.append("")

            # 4. Control gradient: grad_u[k] = R * u[k] + B^T * lambda[k+1]
            lines.append(f"(* Stage k={k}: Control Gradient grad_u[{k}] = R * u[{k}] + B^T * lambda[{k+1}] & Box Projection *)")
            for m in range(1, 5):
                lines.append(f"arrMpcGradU[{k}, {m}] :=")
                for n in range(1, 5):
                    lines.append(f"    (matR[{m}, {n}] * arrMpcU[{k}, {n}]) +")
                for i in range(1, 8):
                    lines.append(f"    (matB[{i}, {m}] * arrMpcLambda[{k+1}, {i}]) +")
                lines.append(f"    (matB[8, {m}] * arrMpcLambda[{k+1}, 8]);")
                lines.append(f"arrMpcU[{k}, {m}] := arrMpcU[{k}, {m}] - (rMpcStepAlpha * arrMpcGradU[{k}, {m}]);")
                lines.append(f"IF arrMpcU[{k}, {m}] < vecU_Min[{m}] THEN")
                lines.append(f"    arrMpcU[{k}, {m}] := vecU_Min[{m}]; (* Box lower limit *)")
                lines.append(f"ELSIF arrMpcU[{k}, {m}] > vecU_Max[{m}] THEN")
                lines.append(f"    arrMpcU[{k}, {m}] := vecU_Max[{m}]; (* Box upper limit *)")
                lines.append(f"END_IF;")
            lines.append("")

    # Final forward state rollout and total quadratic cost J evaluation
    lines.append("(* ============================================================================ *)")
    lines.append("(* FINAL HORIZON ROLLOUT & QUADRATIC MPC OBJECTIVE COST EVALUATION             *)")
    lines.append("(* ============================================================================ *)")
    for k in range(8):
        lines.append(f"(* Final Rollout Stage k={k} -> k={k+1} *)")
        for i in range(1, 9):
            lines.append(f"arrMpcX[{k+1}, {i}] :=")
            for j in range(1, 9):
                lines.append(f"    (matA[{i}, {j}] * arrMpcX[{k}, {j}]) +")
            for m in range(1, 4):
                lines.append(f"    (matB[{i}, {m}] * arrMpcU[{k}, {m}]) +")
            lines.append(f"    (matB[{i}, 4] * arrMpcU[{k}, 4]);")
        lines.append("")

    lines.append("(* Evaluate Cumulative Quadratic Cost J over Horizon *)")
    lines.append("rMpcCostJ := 0.0;")
    for k in range(8):
        lines.append(f"(* Stage k={k} Cost Contribution *)")
        for i in range(1, 9):
            lines.append(f"rMpcCostJ := rMpcCostJ + (matQ[{i}, {i}] * (arrMpcX[{k}, {i}] - vecX_Ref[{i}]) * (arrMpcX[{k}, {i}] - vecX_Ref[{i}]));")
        for m in range(1, 5):
            lines.append(f"rMpcCostJ := rMpcCostJ + (matR[{m}, {m}] * arrMpcU[{k}, {m}] * arrMpcU[{k}, {m}]);")
        lines.append("")

    lines.append("(* Terminal State Cost Contribution at k=8 *)")
    for i in range(1, 9):
        lines.append(f"rMpcCostJ := rMpcCostJ + (matP[{i}, {i}] * (arrMpcX[8, {i}] - vecX_Ref[{i}]) * (arrMpcX[8, {i}] - vecX_Ref[{i}]));")
    lines.append("")

    lines.append("(* Slew Rate Limiting & Control Action Commit to Actuator Output Registers *)")
    lines.append("(* u1: Dyno Input Motoring / Loading Torque [Nm] *)")
    lines.append("rTmp1 := arrMpcU[0, 1] - rCmdDynoInputTorque_Nm;")
    lines.append("IF rTmp1 > (vecDeltaU_Max[1] * rCycleTime_ms * 0.001) THEN")
    lines.append("    rCmdDynoInputTorque_Nm := rCmdDynoInputTorque_Nm + (vecDeltaU_Max[1] * rCycleTime_ms * 0.001);")
    lines.append("ELSIF rTmp1 < -(vecDeltaU_Max[1] * rCycleTime_ms * 0.001) THEN")
    lines.append("    rCmdDynoInputTorque_Nm := rCmdDynoInputTorque_Nm - (vecDeltaU_Max[1] * rCycleTime_ms * 0.001);")
    lines.append("ELSE")
    lines.append("    rCmdDynoInputTorque_Nm := arrMpcU[0, 1];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* u2: ATF Circulation Pump Speed Command [%] *)")
    lines.append("rTmp2 := arrMpcU[0, 2] - rCmdATFPumpSpeed_pct;")
    lines.append("IF rTmp2 > (vecDeltaU_Max[2] * rCycleTime_ms * 0.001) THEN")
    lines.append("    rCmdATFPumpSpeed_pct := rCmdATFPumpSpeed_pct + (vecDeltaU_Max[2] * rCycleTime_ms * 0.001);")
    lines.append("ELSIF rTmp2 < -(vecDeltaU_Max[2] * rCycleTime_ms * 0.001) THEN")
    lines.append("    rCmdATFPumpSpeed_pct := rCmdATFPumpSpeed_pct - (vecDeltaU_Max[2] * rCycleTime_ms * 0.001);")
    lines.append("ELSE")
    lines.append("    rCmdATFPumpSpeed_pct := arrMpcU[0, 2];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* u3: ATF Heat Exchanger Thermal Proportional Valve [%] *)")
    lines.append("rTmp3 := arrMpcU[0, 3] - rCmdATFHeatExchangerValve_pct;")
    lines.append("IF rTmp3 > (vecDeltaU_Max[3] * rCycleTime_ms * 0.001) THEN")
    lines.append("    rCmdATFHeatExchangerValve_pct := rCmdATFHeatExchangerValve_pct + (vecDeltaU_Max[3] * rCycleTime_ms * 0.001);")
    lines.append("ELSIF rTmp3 < -(vecDeltaU_Max[3] * rCycleTime_ms * 0.001) THEN")
    lines.append("    rCmdATFHeatExchangerValve_pct := rCmdATFHeatExchangerValve_pct - (vecDeltaU_Max[3] * rCycleTime_ms * 0.001);")
    lines.append("ELSE")
    lines.append("    rCmdATFHeatExchangerValve_pct := arrMpcU[0, 3];")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* u4: Dual Axle Absorbing Dynamometer Torque Distribution [Nm] *)")
    lines.append("rCmdDynoLHAxleTorque_Nm := (0.5 * rTargetAxleTorque_Nm) + (0.5 * arrMpcU[0, 4]);")
    lines.append("rCmdDynoRHAxleTorque_Nm := (0.5 * rTargetAxleTorque_Nm) - (0.5 * arrMpcU[0, 4]);")
    lines.append("")

    return "\n".join(lines)


if __name__ == "__main__":
    content = generate_p4_mpc()
    print(f"Generated p4_mpc: {len(content):,} characters")
