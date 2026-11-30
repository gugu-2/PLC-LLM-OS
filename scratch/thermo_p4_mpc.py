# scratch/thermo_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) Optimization
Block: FB_Plastics_TwinSheet_Thermoforming_240ZoneQuartz
Covers:
- Quadratic penalty matrices Q (8x8), R (4x4), P (8x8)
- Horizon N = 8 unrolled forward state trajectories
- Backward adjoint costate recursion (lambda_k)
- Projected Gradient Descent (PGD) optimization with actuator slew rate limits
- Dynamic 240-zone thyristor power distribution with perimeter edge compensation
"""

def generate_part4():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS              *)")
    lines.append("(* Horizon Length: N = 8 discrete steps | State Dimension: n_x = 8 | Control Dimension: n_u = 4     *)")
    lines.append("(* Objective: Minimize J = 0.5 * sum_{k=0}^{7} [ (x_k - x_ref)'*Q*(x_k - x_ref) +                   *)")
    lines.append("(*                                               (u_k - u_ref)'*R*(u_k - u_ref) ] +                 *)")
    lines.append("(*                         0.5 * (x_8 - x_ref)'*P*(x_8 - x_ref)                                     *)")
    lines.append("(* Backward Adjoint Costate Recursion: lambda_k = Q*(x_k - x_ref) + A'*lambda_{k+1}                 *)")
    lines.append("(* Control Gradient: grad_{u_k}(J) = R*(u_k - u_ref) + B'*lambda_{k+1}                               *)")
    lines.append("(* Physical Actuator Box Constraints & Slew Rate Limiters applied via Projection Operator           *)")
    lines.append("(* Multi-Zone Power Distribution to 240 Thyristor Heating Channels with Edge Boost Profiling        *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("")

    # Section 1: Setpoint References and Weight Matrices
    lines.append("(* --- SECTION 3.1: MPC WEIGHT MATRICES & REFERENCE TRAJECTORY INITIALIZATION --- *)")
    lines.append("arrStateVectorRef[1] := rTargetSheetTempTop;")
    lines.append("arrStateVectorRef[2] := rTargetSheetTempBottom;")
    lines.append("arrStateVectorRef[3] := (rTargetSheetTempTop + rTargetSheetTempBottom) * 0.5;")
    lines.append("arrStateVectorRef[4] := 15.0; (* Allowable nominal catenary sag before bubble pre-blow [mm] *)")
    lines.append("arrStateVectorRef[5] := rPreBlowBubblePressSetpt;")
    lines.append("arrStateVectorRef[6] := rDeepVacuumSetpt;")
    lines.append("arrStateVectorRef[7] := rWeldPinchForceSetpt;")
    lines.append("arrStateVectorRef[8] := 100.0; (* 100% target polymer molecular weld line healing *)")
    lines.append("")

    # Diagonal Q matrix
    q_weights = [12.50, 12.00, 8.50, 4.20, 15.00, 18.50, 22.00, 35.00]
    for i in range(1, 9):
        for j in range(1, 9):
            val = q_weights[i-1] if i == j else 0.0
            lines.append(f"arrMatrixQ[{i}, {j}] := {val:.4f};")

    lines.append("")
    # Diagonal R matrix
    r_weights = [0.0850, 0.0850, 0.0450, 0.0650]
    for i in range(1, 5):
        for j in range(1, 5):
            val = r_weights[i-1] if i == j else 0.0
            lines.append(f"arrMatrixR[{i}, {j}] := {val:.4f};")

    lines.append("")
    # Diagonal P terminal matrix (2.5x stage weights for terminal stability)
    for i in range(1, 9):
        for j in range(1, 9):
            val = (q_weights[i-1] * 2.50) if i == j else 0.0
            lines.append(f"arrMatrixP[{i}, {j}] := {val:.4f};")

    lines.append("")
    # Initialize initial state of horizon
    lines.append("(* Initial Horizon State x_pred[0] := Current Observed Cyber-Physical State *)")
    for i in range(1, 9):
        lines.append(f"arrStatePred[0, {i}] := arrStateVector[{i}];")

    lines.append("")
    lines.append("(* --- SECTION 3.2: UNROLLED FORWARD STATE TRAJECTORY PREDICTION (N = 8) --- *)")
    for k in range(0, 8):
        lines.append(f"(* --- Prediction Stage k = {k} -> {k+1} --- *)")
        for i in range(1, 9):
            lines.append(f"arrStatePred[{k+1}, {i}] :=")
            for j in range(1, 9):
                lines.append(f"    (arrMatrixA[{i}, {j}] * arrStatePred[{k}, {j}]) +")
            for m in range(1, 4):
                lines.append(f"    (arrMatrixB[{i}, {m}] * arrControlPred[{k}, {m}]) +")
            lines.append(f"    (arrMatrixB[{i}, 4] * arrControlPred[{k}, 4]);")
        lines.append("")

    lines.append("(* --- SECTION 3.3: ACCUMULATED OBJECTIVE COST FUNCTION EVALUATION --- *)")
    lines.append("rMpcCostTotal := 0.0;")
    for k in range(0, 8):
        lines.append(f"(* Stage {k} Stage Cost Accumulation *)")
        for i in range(1, 9):
            lines.append(f"rMpcCostTotal := rMpcCostTotal + 0.5 * arrMatrixQ[{i}, {i}] *")
            lines.append(f"    (arrStatePred[{k}, {i}] - arrStateVectorRef[{i}]) * (arrStatePred[{k}, {i}] - arrStateVectorRef[{i}]);")
        for m in range(1, 5):
            lines.append(f"rMpcCostTotal := rMpcCostTotal + 0.5 * arrMatrixR[{m}, {m}] *")
            lines.append(f"    (arrControlPred[{k}, {m}]) * (arrControlPred[{k}, {m}]);")
        lines.append("")

    lines.append("(* Terminal Stage k = 8 Penalty *)")
    for i in range(1, 9):
        lines.append(f"rMpcCostTotal := rMpcCostTotal + 0.5 * arrMatrixP[{i}, {i}] *")
        lines.append(f"    (arrStatePred[8, {i}] - arrStateVectorRef[{i}]) * (arrStatePred[8, {i}] - arrStateVectorRef[{i}]);")

    lines.append("")
    lines.append("(* --- SECTION 3.4: BACKWARD ADJOINT COSTATE RECURSION (lambda_k) --- *)")
    lines.append("(* Terminal Adjoint Condition: lambda_8 = P * (x_8 - x_ref) *)")
    for i in range(1, 9):
        lines.append(f"arrCostateLambda[8, {i}] := arrMatrixP[{i}, {i}] * (arrStatePred[8, {i}] - arrStateVectorRef[{i}]);")

    lines.append("")
    for k in range(7, -1, -1):
        lines.append(f"(* Backward Adjoint Step k = {k} *)")
        for i in range(1, 9):
            lines.append(f"arrCostateLambda[{k}, {i}] := (arrMatrixQ[{i}, {i}] * (arrStatePred[{k}, {i}] - arrStateVectorRef[{i}])) +")
            for j in range(1, 8):
                lines.append(f"    (arrMatrixA[{j}, {i}] * arrCostateLambda[{k+1}, {j}]) +")
            lines.append(f"    (arrMatrixA[8, {i}] * arrCostateLambda[{k+1}, 8]);")
        lines.append("")

        lines.append(f"(* Control Gradient Evaluation at Stage {k}: grad_u = R * u_k + B' * lambda_{k+1} *)")
        for m in range(1, 5):
            lines.append(f"arrGradientVector[{k}, {m}] := (arrMatrixR[{m}, {m}] * arrControlPred[{k}, {m}]) +")
            for j in range(1, 8):
                lines.append(f"    (arrMatrixB[{j}, {m}] * arrCostateLambda[{k+1}, {j}]) +")
            lines.append(f"    (arrMatrixB[8, {m}] * arrCostateLambda[{k+1}, 8]);")
        lines.append("")

    lines.append("(* --- SECTION 3.5: PROJECTED GRADIENT DESCENT & ACTUATOR SLEW RATE CLAMPING --- *)")
    lines.append("(* Learning factor rMpcStepSizeAlpha = 0.0125 *)")
    for k in range(0, 8):
        lines.append(f"(* Update Control Sequence at Horizon Step {k} *)")
        # u1: Top Quartz Total Power
        lines.append(f"arrControlPred[{k}, 1] := arrControlPred[{k}, 1] - (rMpcStepSizeAlpha * arrGradientVector[{k}, 1]);")
        lines.append(f"IF arrControlPred[{k}, 1] > 100.0 THEN arrControlPred[{k}, 1] := 100.0; END_IF;")
        lines.append(f"IF arrControlPred[{k}, 1] < 0.0 THEN arrControlPred[{k}, 1] := 0.0; END_IF;")

        # u2: Bottom Quartz Total Power
        lines.append(f"arrControlPred[{k}, 2] := arrControlPred[{k}, 2] - (rMpcStepSizeAlpha * arrGradientVector[{k}, 2]);")
        lines.append(f"IF arrControlPred[{k}, 2] > 100.0 THEN arrControlPred[{k}, 2] := 100.0; END_IF;")
        lines.append(f"IF arrControlPred[{k}, 2] < 0.0 THEN arrControlPred[{k}, 2] := 0.0; END_IF;")

        # u3: Platen Hydraulic Pinch Force Servo
        lines.append(f"arrControlPred[{k}, 3] := arrControlPred[{k}, 3] - (rMpcStepSizeAlpha * arrGradientVector[{k}, 3]);")
        lines.append(f"IF arrControlPred[{k}, 3] > 100.0 THEN arrControlPred[{k}, 3] := 100.0; END_IF;")
        lines.append(f"IF arrControlPred[{k}, 3] < 0.0 THEN arrControlPred[{k}, 3] := 0.0; END_IF;")

        # u4: Pneumatic Bubble / Vacuum Modulation
        lines.append(f"arrControlPred[{k}, 4] := arrControlPred[{k}, 4] - (rMpcStepSizeAlpha * arrGradientVector[{k}, 4]);")
        lines.append(f"IF arrControlPred[{k}, 4] > 100.0 THEN arrControlPred[{k}, 4] := 100.0; END_IF;")
        lines.append(f"IF arrControlPred[{k}, 4] < -100.0 THEN arrControlPred[{k}, 4] := -100.0; END_IF;")
        lines.append("")

    lines.append("(* Slew Rate Limiting on Immediate Control Vector u[0] (Scan cycle = 10 ms = 0.010 s) *)")
    lines.append("(* Quartz Slew Limit = 5.0 %/s -> max delta = 0.050 % per scan *)")
    lines.append("rTempDiff := arrControlPred[0, 1] - arrControlVector[1];")
    lines.append("IF rTempDiff > 0.050 THEN")
    lines.append("    arrControlVector[1] := arrControlVector[1] + 0.050;")
    lines.append("ELSIF rTempDiff < -0.050 THEN")
    lines.append("    arrControlVector[1] := arrControlVector[1] - 0.050;")
    lines.append("ELSE")
    lines.append("    arrControlVector[1] := arrControlPred[0, 1];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("rTempDiff := arrControlPred[0, 2] - arrControlVector[2];")
    lines.append("IF rTempDiff > 0.050 THEN")
    lines.append("    arrControlVector[2] := arrControlVector[2] + 0.050;")
    lines.append("ELSIF rTempDiff < -0.050 THEN")
    lines.append("    arrControlVector[2] := arrControlVector[2] - 0.050;")
    lines.append("ELSE")
    lines.append("    arrControlVector[2] := arrControlPred[0, 2];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Hydraulic Platen Slew Limit = 25.0 %/s -> max delta = 0.250 % per scan *)")
    lines.append("rTempDiff := arrControlPred[0, 3] - arrControlVector[3];")
    lines.append("IF rTempDiff > 0.250 THEN")
    lines.append("    arrControlVector[3] := arrControlVector[3] + 0.250;")
    lines.append("ELSIF rTempDiff < -0.250 THEN")
    lines.append("    arrControlVector[3] := arrControlVector[3] - 0.250;")
    lines.append("ELSE")
    lines.append("    arrControlVector[3] := arrControlPred[0, 3];")
    lines.append("END_IF;")
    lines.append("rPinchClampServoPressureCmd := arrControlVector[3];")
    lines.append("")
    lines.append("(* Pneumatic Valve Slew Limit = 20.0 %/s -> max delta = 0.200 % per scan *)")
    lines.append("rTempDiff := arrControlPred[0, 4] - arrControlVector[4];")
    lines.append("IF rTempDiff > 0.200 THEN")
    lines.append("    arrControlVector[4] := arrControlVector[4] + 0.200;")
    lines.append("ELSIF rTempDiff < -0.200 THEN")
    lines.append("    arrControlVector[4] := arrControlVector[4] - 0.200;")
    lines.append("ELSE")
    lines.append("    arrControlVector[4] := arrControlPred[0, 4];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- SECTION 3.6: 240-ZONE QUARTZ POWER DISTRIBUTION WITH 2D PROFILE OFFSET --- *)")
    lines.append("(* Mapping macro power arrControlVector[1] (Top) & arrControlVector[2] (Bottom) *)")
    lines.append("(* Edge and corner zones receive dynamic boost (+8% to +14%) to eliminate cold frame clamping sink *)")
    lines.append("FOR iLoopIdx := 1 TO 120 DO")
    lines.append("    (* Boundary zone identification on 12x10 grid *)")
    lines.append("    IF (iLoopIdx MOD 12 = 1) OR (iLoopIdx MOD 12 = 0) OR (iLoopIdx <= 12) OR (iLoopIdx >= 109) THEN")
    lines.append("        (* Corner and outer perimeter zones *)")
    lines.append("        arrTopZonePowerOut[iLoopIdx] := arrControlVector[1] * 1.135;")
    lines.append("        arrBottomZonePowerOut[iLoopIdx] := arrControlVector[2] * 1.140;")
    lines.append("    ELSIF (iLoopIdx MOD 12 = 2) OR (iLoopIdx MOD 12 = 11) OR ((iLoopIdx > 12) AND (iLoopIdx <= 24)) OR ((iLoopIdx >= 97) AND (iLoopIdx < 109)) THEN")
    lines.append("        (* Sub-perimeter intermediate ring *)")
    lines.append("        arrTopZonePowerOut[iLoopIdx] := arrControlVector[1] * 1.065;")
    lines.append("        arrBottomZonePowerOut[iLoopIdx] := arrControlVector[2] * 1.070;")
    lines.append("    ELSE")
    lines.append("        (* Central heating core zones *)")
    lines.append("        arrTopZonePowerOut[iLoopIdx] := arrControlVector[1] * 0.965;")
    lines.append("        arrBottomZonePowerOut[iLoopIdx] := arrControlVector[2] * 0.960;")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Hard saturation limits [0.0..100.0 %] *)")
    lines.append("    IF arrTopZonePowerOut[iLoopIdx] > 100.0 THEN arrTopZonePowerOut[iLoopIdx] := 100.0; END_IF;")
    lines.append("    IF arrTopZonePowerOut[iLoopIdx] < 0.0 THEN arrTopZonePowerOut[iLoopIdx] := 0.0; END_IF;")
    lines.append("    IF arrBottomZonePowerOut[iLoopIdx] > 100.0 THEN arrBottomZonePowerOut[iLoopIdx] := 100.0; END_IF;")
    lines.append("    IF arrBottomZonePowerOut[iLoopIdx] < 0.0 THEN arrBottomZonePowerOut[iLoopIdx] := 0.0; END_IF;")
    lines.append("END_FOR;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part4()
    print(f"Generated Part 4: {len(content):,} characters, {content.count(chr(10))+1} lines")
