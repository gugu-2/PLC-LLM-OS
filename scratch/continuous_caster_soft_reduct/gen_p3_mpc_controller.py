# scratch/continuous_caster_soft_reduct/gen_p3_mpc_controller.py
"""
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Actuator Slew Limits.
Horizon N=8, 8 state variables, 4 control inputs.
Fully unrolled forward state prediction, backward adjoint costate recursion, analytical gradient,
and projected gradient descent updates across 2 iterations with actuator saturation and slew rate limiting.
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
    a("(* 1. DYNAMIC METALLURGICAL REFERENCE TRAJECTORY GENERATION (x_Ref)                                    *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* State 1: Meniscus Level Error Reference [mm] -> Regulate to 0.0 mm *)")
    a("x_Ref[1] := 0.0;")
    a("(* State 2: Stopper Rod Nominal Throttling Position [mm] *)")
    a("x_Ref[2] := 18.5 + (12.0 * aTMR_VotedValue[7] / 2.0);")
    a("(* State 3: Mould Oscillator Displacement Target [mm] *)")
    a("x_Ref[3] := rOsc_Displacement_SP;")
    a("(* State 4: Mould Oscillator Velocity Target [mm/s] *)")
    a("x_Ref[4] := rOsc_Velocity_SP;")
    a("(* State 5: Mould Net Friction Force Target [kN] -> Minimization Objective *)")
    a("x_Ref[5] := 0.0;")
    a("(* State 6: M-EMS Fluid Swirl Velocity Target [m/s] *)")
    a("x_Ref[6] := 0.45;")
    a("(* State 7: Mould Exit Solid Shell Thickness Target [mm] *)")
    a("x_Ref[7] := 19.5;")
    a("(* State 8: DSR Active Segment 6 Squeeze Roll Gap Target [mm] *)")
    a("x_Ref[8] := aDSR_Seg_TargetGap_mm[6] - rBloomSection_Thickness;")
    a("")

    a("(* Initialize Initial Predicted State x_Pred[0, :] with Filtered Cyber-Physical States *)")
    for i in range(1, 9):
        a(f"x_Pred[0, {i}] := x_State[{i}];")
    a("")

    a("(* Warm-start future control sequence u_Pred[k, :] from current operating actuators *)")
    for k in range(0, 8):
        a(f"(* Time Step k={k} warm-start *)")
        a(f"u_Pred[{k}, 1] := u_Input[1]; (* Stopper Moog Servo Current [mA] *)")
        a(f"u_Pred[{k}, 2] := u_Input[2]; (* Oscillator Moog Servo Current [mA] *)")
        a(f"u_Pred[{k}, 3] := u_Input[3]; (* Secondary Spray Flow Modulation [%] *)")
        a(f"u_Pred[{k}, 4] := u_Input[4]; (* DSR Hydraulic Cylinder Pressure [bar] *)")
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
    a("    u_Input[1] := u_Pred[0, 1]; (* Stopper Moog Drive Current [mA] *)")
    a("    u_Input[2] := u_Pred[0, 2]; (* Oscillator Left/Right Moog Current [mA] *)")
    a("    u_Input[3] := u_Pred[0, 3]; (* Secondary Spray Flow Modulation [%] *)")
    a("    u_Input[4] := u_Pred[0, 4]; (* DSR Dynamic Squeeze Pressure [bar] *)")
    a("ELSIF bManualJogSelected THEN")
    a("    u_Input[1] := rManual_StopperDriveCurrent_mA;")
    a("    u_Input[2] := rManual_OscLeftDriveCurrent_mA;")
    a("    u_Input[3] := 100.0;")
    a("    u_Input[4] := rManual_DSR_CylPressure_bar;")
    a("ELSE")
    a("    (* Safe Standby Hold Outputs *)")
    a("    u_Input[1] := 0.0;")
    a("    u_Input[2] := 0.0;")
    a("    u_Input[3] := 80.0;")
    a("    u_Input[4] := 75.0;")
    a("END_IF;")
    a("")
    a("(* Map to Physical Analog Output Drive Channels *)")
    a("rStopper_MoogDriveCurrent_mA := u_Input[1];")
    a("rOscLeft_MoogDriveCurrent_mA := u_Input[2] + (0.5 * rCalculated_OscTilt_mm * 15.0); (* Tilt differential compensation *)")
    a("rOscRight_MoogDriveCurrent_mA := u_Input[2] - (0.5 * rCalculated_OscTilt_mm * 15.0);")
    a("rSecondarySpray_Z1_ValveCmd_pct := u_Input[3] * 1.15;")
    a("rSecondarySpray_Z2_ValveCmd_pct := u_Input[3] * 1.05;")
    a("rSecondarySpray_Z3_ValveCmd_pct := u_Input[3] * 0.95;")
    a("rSecondarySpray_Z4_ValveCmd_pct := u_Input[3] * 0.85;")
    a("rSecondarySpray_Z5_ValveCmd_pct := u_Input[3] * 0.75;")
    a("rDSR_Seg5_HydraulicPressureCmd_bar := aDSR_Seg_HydPressure_bar[5];")
    a("rDSR_Seg6_HydraulicPressureCmd_bar := u_Input[4];")
    a("rDSR_Seg7_HydraulicPressureCmd_bar := aDSR_Seg_HydPressure_bar[7];")
    a("rDSR_Seg8_HydraulicPressureCmd_bar := aDSR_Seg_HydPressure_bar[8];")
    a("rMEMS_InverterFreqCmd_Hz := rMEMS_Frequency_SP;")
    a("rMEMS_InverterCurrentCmd_A := rMEMS_Current_SP;")
    a("rArgonGas_FlowValveCmd_pct := 55.0 + (0.45 * rArgonCloggingFactor_pct);")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase3()
    print(f"Generated Phase 3: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
