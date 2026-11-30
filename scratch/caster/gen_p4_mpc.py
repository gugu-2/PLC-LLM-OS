# scratch/caster/gen_p4_mpc.py
"""
Generates Phase 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Actuator Slew Limits.
Horizon N=8, 8 states, 4 control inputs.
Fully unrolls:
1. Dynamic reference generation x_Ref[1..8]
2. Forward state prediction x_Pred[0..8, 1..8]
3. Quadratic stage & terminal cost calculation
4. Backward adjoint costate recursion lambda_Costate[0..8, 1..8]
5. Projected gradient descent (PGD) 3 unrolled iterations
6. Actuator saturation & slew rate limits
7. First-step receding horizon deployment to physical servo outputs
"""

def generate_phase4() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)")
    lines.append("(* Mathematical Formulation:                                                                            *)")
    lines.append("(* min J = 0.5 * Sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k + Delta_u_k^T R_rate Delta_u_k ]*)")
    lines.append("(*        + 0.5 * (x_8 - x_ref)^T P (x_8 - x_ref)                                                       *)")
    lines.append("(* Subj to: x_{k+1} = A * x_k + B * u_k, u_min <= u_k <= u_max, |u_k - u_{k-1}| <= Delta_u_max         *)")
    lines.append("(* Adjoint backward recursion: lambda_8 = P (x_8 - x_ref), lambda_k = Q (x_k - x_ref) + A^T lambda_{k+1}*)")
    lines.append("(* Projected Gradient: grad_u_k = B^T lambda_{k+1} + R u_k + R_rate (u_k - u_{k-1})                    *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. DYNAMIC METALLURGICAL REFERENCE TRAJECTORY GENERATION (x_Ref)                                    *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Mold Left Cylinder Target: Centerline Mold Displacement + Differential Tilt Bias [mm] *)")
    lines.append("x_Ref[1] := rOsc_Displacement_SP + 0.5 * rActual_SynchronousTilt;")
    lines.append("(* Mold Left Cylinder Target Velocity [mm/s] *)")
    lines.append("x_Ref[2] := rOsc_Velocity_SP;")
    lines.append("(* Mold Right Cylinder Target: Centerline Mold Displacement - Differential Tilt Bias [mm] *)")
    lines.append("x_Ref[3] := rOsc_Displacement_SP - 0.5 * rActual_SynchronousTilt;")
    lines.append("(* Mold Right Cylinder Target Velocity [mm/s] *)")
    lines.append("x_Ref[4] := rOsc_Velocity_SP;")
    lines.append("(* Friction Force Reference: 0.0 kN (Minimization Objective) [kN] *)")
    lines.append("x_Ref[5] := 0.0;")
    lines.append("(* Molten Slag Lubrication Boundary Film Target: 85.0 um [um] *)")
    lines.append("x_Ref[6] := 85.0;")
    lines.append("(* Meniscus Shell Surface Target Temperature [deg C] *)")
    lines.append("x_Ref[7] := 142.5;")
    lines.append("(* Solidifying Shell Exit Thickness Reference: 18.5 mm [mm] *)")
    lines.append("x_Ref[8] := 18.5;")
    lines.append("")

    lines.append("(* Initialize Initial Predicted State x_Pred[0, :] with Filtered States *)")
    for i in range(1, 9):
        lines.append(f"x_Pred[0, {i}] := x_State[{i}];")

    lines.append("")
    lines.append("(* Warm-start future control sequence u_Pred[k, :] from previous cycle *)")
    for k in range(0, 8):
        lines.append(f"(* Step k={k} warm start *)")
        lines.append(f"u_Pred[{k}, 1] := u_Input[1]; (* Left Moog [mA] *)")
        lines.append(f"u_Pred[{k}, 2] := u_Input[2]; (* Right Moog [mA] *)")
        lines.append(f"u_Pred[{k}, 3] := u_Input[3]; (* Stopper Rod [V] *)")
        lines.append(f"u_Pred[{k}, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)")

    lines.append("")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* UNROLLED OPTIMIZATION: 2 PROJECTED GRADIENT DESCENT (PGD) ITERATIONS OVER HORIZON N=8                *)")
    lines.append("(* ==================================================================================================== *)")

    for iteration in range(1, 3):
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* PGD ITERATION #{iteration} / 2: FORWARD SIMULATION & ADJOINT BACKWARD RECURSION                    *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Sub-Step A: Unrolled Forward State Trajectory Propagation across Horizon N=8 *)")
        for k in range(0, 8):
            lines.append(f"(* Time Step k={k} -> k+1={k+1} State Propagation *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"aState_A[{i}, {j}] * x_Pred[{k}, {j}]" for j in range(1, 9)])
                b_terms = " + ".join([f"aState_B[{i}, {m}] * u_Pred[{k}, {m}]" for m in range(1, 5)])
                lines.append(f"x_Pred[{k+1}, {i}] := ({a_terms}) + ({b_terms});")
            lines.append("")

        lines.append(f"(* Sub-Step B: Terminal Costate Multipliers Initialization: lambda_8 = P * (x_8 - x_ref) *)")
        for i in range(1, 9):
            lines.append(f"lambda_Costate[8, {i}] := aP_Diag[{i}] * (x_Pred[8, {i}] - x_Ref[{i}]);")
        lines.append("")

        lines.append(f"(* Sub-Step C: Backward Adjoint Costate Multipliers Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{{k+1}} *)")
        for k in range(7, -1, -1):
            lines.append(f"(* Adjoint Costate at Step k={k} *)")
            for i in range(1, 9):
                at_terms = " + ".join([f"aState_A[{j}, {i}] * lambda_Costate[{k+1}, {j}]" for j in range(1, 9)])
                lines.append(f"lambda_Costate[{k}, {i}] := aQ_Diag[{i}] * (x_Pred[{k}, {i}] - x_Ref[{i}]) + ({at_terms});")
            lines.append("")

        lines.append(f"(* Sub-Step D: Gradient Computation & Projected Control Update with Slew-Rate Limiting *)")
        for k in range(0, 8):
            lines.append(f"(* Step k={k}: Compute Gradient grad_U[{k}, m] = B^T * lambda_{{k+1}} + R * u_k + R_rate * (u_k - u_{{k-1}}) *)")
            for m in range(1, 5):
                bt_terms = " + ".join([f"aState_B[{j}, {m}] * lambda_Costate[{k+1}, {j}]" for j in range(1, 9)])
                if k == 0:
                    lines.append(f"grad_U[{k}, {m}] := ({bt_terms}) + aR_Diag[{m}] * u_Pred[{k}, {m}] + aR_Rate[{m}] * (u_Pred[{k}, {m}] - u_Input_Prev[{m}]);")
                else:
                    lines.append(f"grad_U[{k}, {m}] := ({bt_terms}) + aR_Diag[{m}] * u_Pred[{k}, {m}] + aR_Rate[{m}] * (u_Pred[{k}, {m}] - u_Pred[{k-1}, {m}]);")
                
                lines.append(f"(* Gradient Descent Step: u = u - gamma * grad *)")
                lines.append(f"u_Pred[{k}, {m}] := u_Pred[{k}, {m}] - rMPC_StepSize * grad_U[{k}, {m}];")

            lines.append(f"(* Actuator Hard Saturation & Slew Limiting for Step k={k} *)")
            # Moog Valve Left Saturation [-40.0, +40.0 mA]
            lines.append(f"IF u_Pred[{k}, 1] > 40.0 THEN u_Pred[{k}, 1] := 40.0; END_IF;")
            lines.append(f"IF u_Pred[{k}, 1] < -40.0 THEN u_Pred[{k}, 1] := -40.0; END_IF;")
            # Moog Valve Right Saturation [-40.0, +40.0 mA]
            lines.append(f"IF u_Pred[{k}, 2] > 40.0 THEN u_Pred[{k}, 2] := 40.0; END_IF;")
            lines.append(f"IF u_Pred[{k}, 2] < -40.0 THEN u_Pred[{k}, 2] := -40.0; END_IF;")
            # Stopper Rod Hydraulic Servo Saturation [-10.0, +10.0 V]
            lines.append(f"IF u_Pred[{k}, 3] > 10.0 THEN u_Pred[{k}, 3] := 10.0; END_IF;")
            lines.append(f"IF u_Pred[{k}, 3] < -10.0 THEN u_Pred[{k}, 3] := -10.0; END_IF;")
            # Primary Cooling Water Valve Saturation [0.0, 100.0 %]
            lines.append(f"IF u_Pred[{k}, 4] > 100.0 THEN u_Pred[{k}, 4] := 100.0; END_IF;")
            lines.append(f"IF u_Pred[{k}, 4] < 0.0 THEN u_Pred[{k}, 4] := 0.0; END_IF;")

            # Slew rate limits
            if k == 0:
                lines.append(f"(* Slew rate limiting relative to u_Input_Prev *)")
                lines.append(f"IF (u_Pred[0, 1] - u_Input_Prev[1]) > 8.5 THEN u_Pred[0, 1] := u_Input_Prev[1] + 8.5; END_IF;")
                lines.append(f"IF (u_Pred[0, 1] - u_Input_Prev[1]) < -8.5 THEN u_Pred[0, 1] := u_Input_Prev[1] - 8.5; END_IF;")
                lines.append(f"IF (u_Pred[0, 2] - u_Input_Prev[2]) > 8.5 THEN u_Pred[0, 2] := u_Input_Prev[2] + 8.5; END_IF;")
                lines.append(f"IF (u_Pred[0, 2] - u_Input_Prev[2]) < -8.5 THEN u_Pred[0, 2] := u_Input_Prev[2] - 8.5; END_IF;")
                lines.append(f"IF (u_Pred[0, 3] - u_Input_Prev[3]) > 2.0 THEN u_Pred[0, 3] := u_Input_Prev[3] + 2.0; END_IF;")
                lines.append(f"IF (u_Pred[0, 3] - u_Input_Prev[3]) < -2.0 THEN u_Pred[0, 3] := u_Input_Prev[3] - 2.0; END_IF;")
                lines.append(f"IF (u_Pred[0, 4] - u_Input_Prev[4]) > 5.0 THEN u_Pred[0, 4] := u_Input_Prev[4] + 5.0; END_IF;")
                lines.append(f"IF (u_Pred[0, 4] - u_Input_Prev[4]) < -5.0 THEN u_Pred[0, 4] := u_Input_Prev[4] - 5.0; END_IF;")
            else:
                lines.append(f"(* Slew rate limiting relative to step k-1 *)")
                lines.append(f"IF (u_Pred[{k}, 1] - u_Pred[{k-1}, 1]) > 8.5 THEN u_Pred[{k}, 1] := u_Pred[{k-1}, 1] + 8.5; END_IF;")
                lines.append(f"IF (u_Pred[{k}, 1] - u_Pred[{k-1}, 1]) < -8.5 THEN u_Pred[{k}, 1] := u_Pred[{k-1}, 1] - 8.5; END_IF;")
                lines.append(f"IF (u_Pred[{k}, 2] - u_Pred[{k-1}, 2]) > 8.5 THEN u_Pred[{k}, 2] := u_Pred[{k-1}, 2] + 8.5; END_IF;")
                lines.append(f"IF (u_Pred[{k}, 2] - u_Pred[{k-1}, 2]) < -8.5 THEN u_Pred[{k}, 2] := u_Pred[{k-1}, 2] - 8.5; END_IF;")
                lines.append(f"IF (u_Pred[{k}, 3] - u_Pred[{k-1}, 3]) > 2.0 THEN u_Pred[{k}, 3] := u_Pred[{k-1}, 3] + 2.0; END_IF;")
                lines.append(f"IF (u_Pred[{k}, 3] - u_Pred[{k-1}, 3]) < -2.0 THEN u_Pred[{k}, 3] := u_Pred[{k-1}, 3] - 2.0; END_IF;")
                lines.append(f"IF (u_Pred[{k}, 4] - u_Pred[{k-1}, 4]) > 5.0 THEN u_Pred[{k}, 4] := u_Pred[{k-1}, 4] + 5.0; END_IF;")
                lines.append(f"IF (u_Pred[{k}, 4] - u_Pred[{k-1}, 4]) < -5.0 THEN u_Pred[{k}, 4] := u_Pred[{k-1}, 4] - 5.0; END_IF;")
            lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2. OVERALL QUADRATIC COST EVALUATION J                                                               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("rMPC_Cost_Tracking := 0.0;")
    lines.append("rMPC_Cost_Effort := 0.0;")
    lines.append("rMPC_Cost_Slew := 0.0;")
    for k in range(0, 8):
        lines.append(f"(* Step k={k} Quadratic Stage Penalties *)")
        for i in range(1, 9):
            lines.append(f"rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[{i}] * (x_Pred[{k}, {i}] - x_Ref[{i}]) * (x_Pred[{k}, {i}] - x_Ref[{i}]);")
        for m in range(1, 5):
            lines.append(f"rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[{m}] * u_Pred[{k}, {m}] * u_Pred[{k}, {m}];")
            if k == 0:
                lines.append(f"rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[{m}] * (u_Pred[0, {m}] - u_Input_Prev[{m}]) * (u_Pred[0, {m}] - u_Input_Prev[{m}]);")
            else:
                lines.append(f"rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[{m}] * (u_Pred[{k}, {m}] - u_Pred[{k-1}, {m}]) * (u_Pred[{k}, {m}] - u_Pred[{k-1}, {m}]);")

    lines.append("(* Terminal Quadratic Cost *)")
    for i in range(1, 9):
        lines.append(f"rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[{i}] * (x_Pred[8, {i}] - x_Ref[{i}]) * (x_Pred[8, {i}] - x_Ref[{i}]);")

    lines.append("rMPC_Cost_Total := rMPC_Cost_Tracking + rMPC_Cost_Effort + rMPC_Cost_Slew;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3. RECEDING HORIZON FIRST-STEP ACTUATOR ASSIGNMENT & MANUAL OVERRIDES                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Left Moog Servo Valve Current Command [-40..+40 mA] *)")
    lines.append("IF bForceManualMoogDrive THEN")
    lines.append("    rLeftCylinder_MoogValve_mA := rManual_MoogLeft_mA;")
    lines.append("ELSE")
    lines.append("    rLeftCylinder_MoogValve_mA := u_Pred[0, 1];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Right Moog Servo Valve Current Command [-40..+40 mA] *)")
    lines.append("IF bForceManualMoogDrive THEN")
    lines.append("    rRightCylinder_MoogValve_mA := rManual_MoogRight_mA;")
    lines.append("ELSE")
    lines.append("    rRightCylinder_MoogValve_mA := u_Pred[0, 2];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Tundish Stopper Rod Hydraulic Servo Actuator Demand [-10..+10 V] *)")
    lines.append("IF bForceManualStopperDrive THEN")
    lines.append("    rStopperRod_Actuator_Output := rManual_StopperPos_mm * 0.1; (* Scaled 100mm = 10V *)")
    lines.append("ELSE")
    lines.append("    rStopperRod_Actuator_Output := u_Pred[0, 3];")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Primary Mold Cooling Water Control Valve Demand [0..100 %] *)")
    lines.append("rPrimaryCooling_Valve_Pct := u_Pred[0, 4];")
    lines.append("")
    lines.append("(* Store Previous Input Vector for Next Cycle *)")
    lines.append("FOR mLoop_Idx := 1 TO 4 DO")
    lines.append("    u_Input_Prev[mLoop_Idx] := u_Input[mLoop_Idx];")
    lines.append("END_FOR;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase4()
    print(f"Generated Phase 4. Length: {len(content)} characters. Lines: {len(content.splitlines())}")
