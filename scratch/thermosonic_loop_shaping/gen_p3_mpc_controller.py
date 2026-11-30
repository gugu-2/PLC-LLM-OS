# scratch/thermosonic_loop_shaping/gen_p3_mpc_controller.py
"""
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Actuator Slew Limits.
Horizon N=8, 8 state variables, 4 control inputs.
Fully unrolled forward state prediction, backward adjoint costate recursion, analytical gradient,
and projected gradient descent updates across 2 iterations with actuator saturation and slew rate limiting.
Target Asset: High-Speed Thermosonic Multi-Die Ball-Wedge Wire Bonder (28 Wires/second).
"""

def generate_phase3() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)")
    a("(* Mathematical Formulation:                                                                            *)")
    a("(* min J = 0.5 * Sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k + Delta_u_k^T R_rate Delta_u_k ]*)")
    a("(*        + 0.5 * (x_8 - x_ref)^T P (x_8 - x_ref)                                                       *)")
    a("(* Subj to: x_{k+1} = A * x_k + B * u_k, u_min <= u_k <= u_max, |u_k - u_{k-1}| <= Delta_u_max         *)")
    a("(* Adjoint backward recursion: lambda_8 = P (x_8 - x_ref), lambda_k = Q (x_k - x_ref) + A^T lambda_{k+1}*)")
    a("(* Projected Gradient: grad_u_k = B^T lambda_{k+1} + R u_k + R_rate (u_k - u_{k-1})                    *)")
    a("(* ==================================================================================================== *)")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 1. DYNAMIC SEMICONDUCTOR WIRE BONDING REFERENCE TRAJECTORY GENERATION (x_Ref)                        *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* State 1: Voice Coil Z-Axis Displacement Tracking Error [um] -> Regulate to 0.0 um *)")
    a("x_Ref[1] := 0.0;")
    a("(* State 2: Voice Coil Velocity Target [um/s] -> Active Phase Profile *)")
    a("IF eBondCycle_SubState = 4 THEN")
    a("    x_Ref[2] := -rBond1_SearchVelocity_um_s; (* Controlled soft-touchdown velocity *)")
    a("ELSIF (eBondCycle_SubState = 7) OR (eBondCycle_SubState = 8) THEN")
    a("    x_Ref[2] := rLoop_TargetVZ_um_s;         (* Looping trajectory vertical velocity *)")
    a("ELSE")
    a("    x_Ref[2] := 0.0;")
    a("END_IF;")
    a("(* State 3: Dynamic Normal Bond Force Target [mN] *)")
    a("IF (eBondCycle_SubState = 5) THEN")
    a("    x_Ref[3] := rBond1_TargetBondForce_mN;   (* 1st Bond Ball contact force *)")
    a("ELSIF (eBondCycle_SubState = 10) THEN")
    a("    x_Ref[3] := rBond2_TargetBondForce_mN;   (* 2nd Bond Wedge contact force *)")
    a("ELSE")
    a("    x_Ref[3] := 0.0;")
    a("END_IF;")
    a("(* State 4: Ultrasonic Transducer PLL Phase Angle Error Target [deg] -> 0.0 deg Resonance *)")
    a("x_Ref[4] := 0.0;")
    a("(* State 5: Transducer Resonant Frequency Deviation Target [Hz] -> 0.0 Hz *)")
    a("x_Ref[5] := 0.0;")
    a("(* State 6: EFO Plasma Spark Arc Dynamic Resistance Target [Ohm] *)")
    a("IF eBondCycle_SubState = 1 THEN")
    a("    x_Ref[6] := 52.5; (* Nominal stable plasma arc resistance *)")
    a("ELSE")
    a("    x_Ref[6] := 0.0;")
    a("END_IF;")
    a("(* State 7: Thermosonic Flash Interface Temperature Rise Target [deg C] *)")
    a("IF (eBondCycle_SubState = 5) OR (eBondCycle_SubState = 10) THEN")
    a("    x_Ref[7] := 85.0; (* Optimal Au-Al/Cu intermetallic reaction temperature rise *)")
    a("ELSE")
    a("    x_Ref[7] := 0.0;")
    a("END_IF;")
    a("(* State 8: Wire Looping Trajectory Bending Curvature Tension [uN] *)")
    a("IF (eBondCycle_SubState >= 6) AND (eBondCycle_SubState <= 8) THEN")
    a("    x_Ref[8] := 45.0; (* Target anti-sag loop curvature tension [uN] *)")
    a("ELSE")
    a("    x_Ref[8] := 0.0;")
    a("END_IF;")
    a("")

    a("(* Initialize Initial Predicted State x_Pred[0, :] with Filtered Cyber-Physical States *)")
    for i in range(1, 9):
        a(f"x_Pred[0, {i}] := x_State[{i}];")
    a("")

    a("(* Warm-start future control sequence u_Pred[k, :] from current operating actuators *)")
    for k in range(0, 8):
        a(f"(* Time Step k={k} warm-start *)")
        a(f"u_Pred[{k}, 1] := u_Input[1]; (* Voice Coil Motor Drive Current [mA] *)")
        a(f"u_Pred[{k}, 2] := u_Input[2]; (* Ultrasonic Transducer RF Power [mW] *)")
        a(f"u_Pred[{k}, 3] := u_Input[3]; (* Ultrasonic PLL Frequency Tuning [rad/s] *)")
        a(f"u_Pred[{k}, 4] := u_Input[4]; (* EFO Spark Discharge Current [mA] *)")
    a("")

    a("(* ==================================================================================================== *)")
    a("(* UNROLLED OPTIMIZATION: 2 PROJECTED GRADIENT DESCENT (PGD) ITERATIONS OVER HORIZON N=8                *)")
    a("(* ==================================================================================================== *)")

    for iteration in range(1, 3):
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* PGD ITERATION #{iteration} / 2: FORWARD SIMULATION & ADJOINT BACKWARD RECURSION                    *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* Sub-Step A: Unrolled Forward State Trajectory Propagation across Horizon N=8 *)")
        for k in range(0, 8):
            a(f"(* Time Step k={k} -> k+1={k+1} State Propagation *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"aState_A[{i}, {j}] * x_Pred[{k}, {j}]" for j in range(1, 9)])
                b_terms = " + ".join([f"aState_B[{i}, {m}] * u_Pred[{k}, {m}]" for m in range(1, 5)])
                a(f"x_Pred[{k+1}, {i}] := ({a_terms}) + ({b_terms});")
            a("")

        a(f"(* Sub-Step B: Terminal Costate Multipliers Initialization: lambda_8 = P * (x_8 - x_ref) *)")
        for i in range(1, 9):
            a(f"lambda_Costate[8, {i}] := aP_Diag[{i}] * (x_Pred[8, {i}] - x_Ref[{i}]);")
        a("")

        a(f"(* Sub-Step C: Backward Adjoint Costate Multipliers Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{{k+1}} *)")
        for k in range(7, -1, -1):
            a(f"(* Adjoint Costate at Step k={k} *)")
            for i in range(1, 9):
                at_terms = " + ".join([f"aState_A[{j}, {i}] * lambda_Costate[{k+1}, {j}]" for j in range(1, 9)])
                a(f"lambda_Costate[{k}, {i}] := aQ_Diag[{i}] * (x_Pred[{k}, {i}] - x_Ref[{i}]) + ({at_terms});")
            a("")

        a(f"(* Sub-Step D: Gradient Computation & Projected Control Update with Slew-Rate Limiting *)")
        for k in range(0, 8):
            a(f"(* Step k={k}: Compute Gradient grad_U[{k}, m] = B^T * lambda_{{k+1}} + R * u_k + R_rate * (u_k - u_{{k-1}}) *)")
            for m in range(1, 5):
                bt_terms = " + ".join([f"aState_B[{j}, {m}] * lambda_Costate[{k+1}, {j}]" for j in range(1, 9)])
                if k == 0:
                    a(f"grad_U[{k}, {m}] := ({bt_terms}) + aR_Diag[{m}] * u_Pred[{k}, {m}] + aR_Rate[{m}] * (u_Pred[{k}, {m}] - u_Input_Prev[{m}]);")
                else:
                    a(f"grad_U[{k}, {m}] := ({bt_terms}) + aR_Diag[{m}] * u_Pred[{k}, {m}] + aR_Rate[{m}] * (u_Pred[{k}, {m}] - u_Pred[{k-1}, {m}]);")
            a("")

            a(f"(* Step k={k}: Projected Gradient Descent Step & Box Constraint Clamping *)")
            for m in range(1, 5):
                a(f"u_Pred[{k}, {m}] := u_Pred[{k}, {m}] - (rPGD_StepSize * grad_U[{k}, {m}]);")
                a(f"(* Hard Physical Actuator Saturation Clamping *)")
                a(f"IF u_Pred[{k}, {m}] > u_UpperBound[{m}] THEN")
                a(f"    u_Pred[{k}, {m}] := u_UpperBound[{m}];")
                a(f"ELSIF u_Pred[{k}, {m}] < u_LowerBound[{m}] THEN")
                a(f"    u_Pred[{k}, {m}] := u_LowerBound[{m}];")
                a(f"END_IF;")
                a(f"(* Hard Slew-Rate Limit Enforcement *)")
                if k == 0:
                    a(f"IF (u_Pred[{k}, {m}] - u_Input_Prev[{m}]) > u_MaxDelta[{m}] THEN")
                    a(f"    u_Pred[{k}, {m}] := u_Input_Prev[{m}] + u_MaxDelta[{m}];")
                    a(f"ELSIF (u_Pred[{k}, {m}] - u_Input_Prev[{m}]) < -u_MaxDelta[{m}] THEN")
                    a(f"    u_Pred[{k}, {m}] := u_Input_Prev[{m}] - u_MaxDelta[{m}];")
                    a(f"END_IF;")
                else:
                    a(f"IF (u_Pred[{k}, {m}] - u_Pred[{k-1}, {m}]) > u_MaxDelta[{m}] THEN")
                    a(f"    u_Pred[{k}, {m}] := u_Pred[{k-1}, {m}] + u_MaxDelta[{m}];")
                    a(f"ELSIF (u_Pred[{k}, {m}] - u_Pred[{k-1}, {m}]) < -u_MaxDelta[{m}] THEN")
                    a(f"    u_Pred[{k}, {m}] := u_Pred[{k-1}, {m}] - u_MaxDelta[{m}];")
                    a(f"END_IF;")
            a("")

    a("(* ==================================================================================================== *)")
    a("(* FIRST-STEP RECEDING HORIZON DEPLOYMENT TO PHYSICAL ACTUATOR OUTPUTS                                  *)")
    a("(* ==================================================================================================== *)")
    a("(* Save previous inputs for rate calculation *)")
    for m in range(1, 5):
        a(f"u_Input_Prev[{m}] := u_Input[{m}];")
    a("")
    a("(* Deploy u_Pred[0, :] to physical system actuators *)")
    a("IF bAutoModeSelected AND (nPackML_State = 5) THEN")
    a("    u_Input[1] := u_Pred[0, 1]; (* Voice Coil Motor Drive Current [mA] *)")
    a("    u_Input[2] := u_Pred[0, 2]; (* Ultrasonic Transducer Power [mW] *)")
    a("    u_Input[3] := u_Pred[0, 3]; (* Ultrasonic PLL Tuning [rad/s] *)")
    a("    u_Input[4] := u_Pred[0, 4]; (* EFO Spark Discharge Current [mA] *)")
    a("ELSIF bManualJogSelected THEN")
    a("    u_Input[1] := 150.0;        (* Safe manual jog voice coil current [mA] *)")
    a("    u_Input[2] := 0.0;")
    a("    u_Input[3] := 0.0;")
    a("    u_Input[4] := 0.0;")
    a("ELSE")
    a("    (* Safe Standby Hold Outputs *)")
    a("    u_Input[1] := 0.0;")
    a("    u_Input[2] := 0.0;")
    a("    u_Input[3] := 0.0;")
    a("    u_Input[4] := 0.0;")
    a("END_IF;")
    a("")
    a("(* Map to Physical Analog Output Drive Channels *)")
    a("rVoiceCoil_CurrentCmd_mA := u_Input[1];")
    a("rUS_PowerCmd_mW         := u_Input[2];")
    a("rEFO_CurrentCmd_mA       := u_Input[4];")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase3()
    print(f"Generated Phase 3: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
