#!/usr/bin/env python3
"""Part 4: Unrolled Receding-Horizon MPC Optimization (N=8) with PGD & Slew Limits."""

def generate_p4_mpc() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N = 8) WITH UNROLLED PGD         *)")
    lines.append("(*   Minimize J = sum_{k=0}^{7} (e[k]^T Q e[k] + u[k]^T R u[k]) + e[8]^T P e[8] *)")
    lines.append("(*   Subject to: x[k+1] = A x[k] + B u[k], u_min <= u[k] <= u_max, |du| <= slew *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")
    lines.append("(* Step 3.0: Construct Target Reference Vector x_ref from PackML Sequence *)")
    lines.append("vecX_Ref[1] := rTargetDynoSpeed_RPM * 0.10471976; (* Target angular velocity [rad/s] *)")
    lines.append("vecX_Ref[2] := 0.0;                              (* Zero steady torsional windup [rad] *)")
    lines.append("vecX_Ref[3] := rTargetOilPress_bar;              (* Target lube oil gallery pressure [bar] *)")
    lines.append("vecX_Ref[4] := 18.50;                            (* Nominal motoring peak compression [bar] *)")
    lines.append("vecX_Ref[5] := rTargetCoolantTemp_degC;          (* Conditioned coolant bulk temp [deg C] *)")
    lines.append("vecX_Ref[6] := 38.0;                             (* Nominal cold friction torque [Nm] *)")
    lines.append("vecX_Ref[7] := 1.5;                              (* Nominal baseline head vibration [m/s2] *)")
    lines.append("vecX_Ref[8] := 12.0;                             (* Nominal baseline acoustic energy [Pa] *)")
    lines.append("")
    lines.append("(* Warm-start initial MPC horizon state x[0|t] and shift previous control sequence *)")
    for i in range(1, 9):
        lines.append(f"arrMpcX[0, {i}] := vecX[{i}];")
    lines.append("")
    for k in range(7):
        for m in range(1, 5):
            lines.append(f"arrMpcU[{k}, {m}] := arrMpcU[{k+1}, {m}];")
    for m in range(1, 5):
        lines.append(f"arrMpcU[7, {m}] := arrMpcU[6, {m}];")
    lines.append("")

    # Unroll 1 full Projected Gradient Descent (PGD) iteration over N=8 + final rollout
    for pgd_iter in range(1, 2):
        lines.append(f"(* --- MPC Projected Gradient Descent Iteration #{pgd_iter} (Horizon N = 8) --- *)")
        # Forward simulation k = 0..7
        for k in range(8):
            lines.append(f"(* Horizon Step k={k}: Forward State Rollout arrMpcX[{k+1}, i] = A*x[{k}] + B*u[{k}] *)")
            for i in range(1, 9):
                lines.append(f"arrMpcX[{k+1}, {i}] :=")
                for j in range(1, 9):
                    lines.append(f"    (matA[{i}, {j}] * arrMpcX[{k}, {j}]) +")
                for m in range(1, 4):
                    lines.append(f"    (matB[{i}, {m}] * arrMpcU[{k}, {m}]) +")
                lines.append(f"    (matB[{i}, 4] * arrMpcU[{k}, 4]);")
            lines.append("")

        # Terminal costate lambda[8] = P * (x[8] - x_ref)
        lines.append(f"(* Iteration #{pgd_iter}: Terminal Costate Adjoint Vector lambda[8] = P * (x[8] - x_ref) *)")
        for i in range(1, 9):
            lines.append(f"arrMpcLambda[8, {i}] :=")
            for j in range(1, 8):
                lines.append(f"    (matP[{i}, {j}] * (arrMpcX[8, {j}] - vecX_Ref[{j}])) +")
            lines.append(f"    (matP[{i}, 8] * (arrMpcX[8, 8] - vecX_Ref[8]));")
        lines.append("")

        # Backward costate sweep k = 7..0: lambda[k] = Q*(x[k] - x_ref) + A^T * lambda[k+1]
        for k in range(7, -1, -1):
            lines.append(f"(* Iteration #{pgd_iter}: Backward Adjoint Step k={k}: lambda[{k}] = Q*e[{k}] + A^T*lambda[{k+1}] *)")
            for i in range(1, 9):
                lines.append(f"arrMpcLambda[{k}, {i}] :=")
                for j in range(1, 9):
                    lines.append(f"    (matQ[{i}, {j}] * (arrMpcX[{k}, {j}] - vecX_Ref[{j}])) +")
                for j in range(1, 8):
                    lines.append(f"    (matA[{j}, {i}] * arrMpcLambda[{k+1}, {j}]) +")
                lines.append(f"    (matA[8, {i}] * arrMpcLambda[{k+1}, 8]);")
            lines.append("")
            lines.append(f"(* Iteration #{pgd_iter}: Control Gradient grad_u[{k}] = R*u[{k}] + B^T*lambda[{k+1}] & Box Projection *)")
            for m in range(1, 5):
                lines.append(f"arrMpcGradU[{k}, {m}] :=")
                for n in range(1, 5):
                    lines.append(f"    (matR[{m}, {n}] * arrMpcU[{k}, {n}]) +")
                for i in range(1, 8):
                    lines.append(f"    (matB[{i}, {m}] * arrMpcLambda[{k+1}, {i}]) +")
                lines.append(f"    (matB[8, {m}] * arrMpcLambda[{k+1}, 8]);")
                lines.append(f"arrMpcU[{k}, {m}] := arrMpcU[{k}, {m}] - (rMpcStepAlpha * arrMpcGradU[{k}, {m}]);")
                lines.append(f"IF arrMpcU[{k}, {m}] < vecU_Min[{m}] THEN")
                lines.append(f"    arrMpcU[{k}, {m}] := vecU_Min[{m}];")
                lines.append(f"ELSIF arrMpcU[{k}, {m}] > vecU_Max[{m}] THEN")
                lines.append(f"    arrMpcU[{k}, {m}] := vecU_Max[{m}];")
                lines.append(f"END_IF;")
            lines.append("")

    # Evaluate Total Quadratic Objective Cost J on final horizon trajectory
    lines.append("(* --- Final Horizon Rollout & Total Quadratic MPC Cost J Evaluation --- *)")
    for k in range(8):
        lines.append(f"(* Final Rollout Step k={k}: Evaluate state trajectory under updated control *)")
        for i in range(1, 9):
            lines.append(f"arrMpcX[{k+1}, {i}] :=")
            for j in range(1, 9):
                lines.append(f"    (matA[{i}, {j}] * arrMpcX[{k}, {j}]) +")
            for m in range(1, 4):
                lines.append(f"    (matB[{i}, {m}] * arrMpcU[{k}, {m}]) +")
            lines.append(f"    (matB[{i}, 4] * arrMpcU[{k}, 4]);")
        lines.append("")
    lines.append("rMpcCostJ := 0.0;")
    for k in range(8):
        lines.append(f"(* Cost contribution at stage k={k} *)")
        for i in range(1, 9):
            lines.append(f"rMpcCostJ := rMpcCostJ + (matQ[{i}, {i}] * (arrMpcX[{k}, {i}] - vecX_Ref[{i}]) * (arrMpcX[{k}, {i}] - vecX_Ref[{i}]));")
        for m in range(1, 5):
            lines.append(f"rMpcCostJ := rMpcCostJ + (matR[{m}, {m}] * arrMpcU[{k}, {m}] * arrMpcU[{k}, {m}]);")
    lines.append("(* Terminal state cost contribution at k=8 *)")
    for i in range(1, 9):
        lines.append(f"rMpcCostJ := rMpcCostJ + (matP[{i}, {i}] * (arrMpcX[8, {i}] - vecX_Ref[{i}]) * (arrMpcX[8, {i}] - vecX_Ref[{i}]));")
    lines.append("")

    lines.append("(* --- Apply First-Step Optimal Control u[0|t] with Actuator Slew-Rate Clamping --- *)")
    actuators = [
        (1, "rCmdDynoTorqueLimit_Nm", "Nm", "vecU_Min[1]", "vecU_Max[1]"),
        (2, "rCmdOilPumpVFD_pct", "pct", "vecU_Min[2]", "vecU_Max[2]"),
        (3, "rCmdCoolantValve_pct", "pct", "vecU_Min[3]", "vecU_Max[3]"),
        (4, "rCmdFuelRailPrV_pct", "pct", "vecU_Min[4]", "vecU_Max[4]"),
    ]
    lines.append("IF (iPackMLState = 5) AND bCmdDynoDriveEnable AND NOT bSafetyTripActive THEN")
    for m, var_name, unit, umin, umax in actuators:
        lines.append(f"    (* Slew-rate clamp actuator #{m}: {var_name} [{unit}] *)")
        lines.append(f"    rTmp1 := arrMpcU[0, {m}] - {var_name};")
        lines.append(f"    IF rTmp1 > vecDu_SlewMax[{m}] THEN")
        lines.append(f"        {var_name} := {var_name} + vecDu_SlewMax[{m}];")
        lines.append(f"    ELSIF rTmp1 < (-vecDu_SlewMax[{m}]) THEN")
        lines.append(f"        {var_name} := {var_name} - vecDu_SlewMax[{m}];")
        lines.append(f"    ELSE")
        lines.append(f"        {var_name} := arrMpcU[0, {m}];")
        lines.append(f"    END_IF;")
        lines.append(f"    IF {var_name} < {umin} THEN")
        lines.append(f"        {var_name} := {umin};")
        lines.append(f"    ELSIF {var_name} > {umax} THEN")
        lines.append(f"        {var_name} := {umax};")
        lines.append(f"    END_IF;")
    lines.append("    rCmdDynoSpeedSetpoint_RPM := rTargetDynoSpeed_RPM;")
    lines.append("ELSE")
    lines.append("    (* Non-EXECUTE or Safety-Tripped State: Zero motoring torque & ramp down *)")
    lines.append("    rCmdDynoSpeedSetpoint_RPM := 0.0;")
    lines.append("    rCmdDynoTorqueLimit_Nm    := 0.0;")
    lines.append("    rCmdOilPumpVFD_pct        := 0.0;")
    lines.append("    rCmdCoolantValve_pct      := 0.0;")
    lines.append("    rCmdFuelRailPrV_pct       := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_p4_mpc()
    print(f"p4_mpc chars: {len(s):,}")
