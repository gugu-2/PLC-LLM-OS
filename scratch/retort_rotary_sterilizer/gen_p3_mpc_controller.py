# scratch/retort_rotary_sterilizer/gen_p3_mpc_controller.py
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
    a("(* 1. DYNAMIC RETORT THERMAL & OVERPRESSURE REFERENCE TRAJECTORY (x_Ref)                                *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* State 1 Reference: Vessel Temperature Target [deg C] *)")
    a("x_Ref[1] := rSP_SterilizationTemp_degC;")
    a("(* State 2 Reference: Vessel Total Pressure Target [bar] (Calculated Saturation + Target Overpressure Margin) *)")
    a("x_Ref[2] := rSatPressure_Calc + rSP_OverpressureMargin_bar;")
    a("(* State 3 Reference: Steam Partial Pressure Target [bar] -> Driven by Saturation Pressure *)")
    a("x_Ref[3] := rSatPressure_Calc;")
    a("(* State 4 Reference: Air Partial Pressure Target [bar] -> Driven by Overpressure Margin *)")
    a("x_Ref[4] := rSP_OverpressureMargin_bar;")
    a("(* State 5 Reference: Packaging Surface Temperature Target [deg C] -> Close to Saturated Steam *)")
    a("x_Ref[5] := rSP_SterilizationTemp_degC;")
    a("(* State 6 Reference: Packaging Core Temperature Target [deg C] *)")
    a("x_Ref[6] := rSP_SterilizationTemp_degC - 0.50;")
    a("(* State 7 Reference: Rotor Reel Speed Target [rpm] *)")
    a("x_Ref[7] := rSP_NominalRotorSpeed_rpm;")
    a("(* State 8 Reference: Quench Heat Removal Rate Target [kW/m2] (0 during cook, active in cooling) *)")
    a("IF nPackML_SubPhase >= 7 AND nPackML_SubPhase <= 8 THEN")
    a("    x_Ref[8] := 45.0; (* Active cascade quench heat removal target *)")
    a("ELSE")
    a("    x_Ref[8] := 0.0; (* No quench heat flux during cook / preheat *)")
    a("END_IF;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 2. MPC WEIGHT MATRICES INITIALIZATION & STEP SIZE SETUP                                              *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* State Penalty Weights Q *)")
    a("aQ_Diag[1] := 12.5; (* T_vessel error penalty *)")
    a("aQ_Diag[2] := 25.0; (* P_vessel error penalty (critical for pouch seal integrity!) *)")
    a("aQ_Diag[3] := 8.0;  (* P_steam error penalty *)")
    a("aQ_Diag[4] := 18.0; (* P_air overpressure error penalty *)")
    a("aQ_Diag[5] := 5.0;  (* T_can_surf penalty *)")
    a("aQ_Diag[6] := 15.0; (* T_can_core lethality delivery penalty *)")
    a("aQ_Diag[7] := 4.0;  (* Rotor speed regulation penalty *)")
    a("aQ_Diag[8] := 6.0;  (* Quench flux penalty *)")
    a("")
    a("(* Terminal Cost Weights P *)")
    a("aP_Diag[1] := 25.0; (* Terminal T_vessel penalty *)")
    a("aP_Diag[2] := 50.0; (* Terminal P_vessel penalty *)")
    a("aP_Diag[3] := 16.0; (* Terminal P_steam penalty *)")
    a("aP_Diag[4] := 36.0; (* Terminal P_air penalty *)")
    a("aP_Diag[5] := 10.0; (* Terminal T_can_surf penalty *)")
    a("aP_Diag[6] := 30.0; (* Terminal T_can_core penalty *)")
    a("aP_Diag[7] := 8.0;  (* Terminal Rotor speed penalty *)")
    a("aP_Diag[8] := 12.0; (* Terminal Quench flux penalty *)")
    a("")
    a("(* Actuator Effort Penalties R *)")
    a("aR_Diag[1] := 0.045; (* Steam valve movement penalty *)")
    a("aR_Diag[2] := 0.060; (* Air overpressure valve movement penalty *)")
    a("aR_Diag[3] := 0.080; (* Exhaust bleed valve penalty *)")
    a("aR_Diag[4] := 0.050; (* Quench water valve penalty *)")
    a("")
    a("(* Actuator Slew Rate Penalties R_rate *)")
    a("aR_Rate[1] := 0.120; (* Steam valve slew penalty *)")
    a("aR_Rate[2] := 0.150; (* Air overpressure valve slew penalty *)")
    a("aR_Rate[3] := 0.200; (* Exhaust bleed valve slew penalty *)")
    a("aR_Rate[4] := 0.140; (* Quench water valve slew penalty *)")
    a("")
    a("(* Projected Gradient Descent Learning Rate Step Size *)")
    a("rMPC_StepSize := 0.0125;")
    a("")

    a("(* Initialize Initial Predicted State x_Pred[0, :] with Filtered Cyber-Physical States *)")
    for i in range(1, 9):
        a(f"x_Pred[0, {i}] := x_State[{i}];")
    a("")

    a("(* Warm-start future control sequence u_Pred[k, :] from current operating actuators *)")
    for k in range(0, 8):
        a(f"(* Time Step k={k} warm-start *)")
        a(f"u_Pred[{k}, 1] := u_Input[1]; (* Steam Valve [%] *)")
        a(f"u_Pred[{k}, 2] := u_Input[2]; (* Air Overpressure Valve [%] *)")
        a(f"u_Pred[{k}, 3] := u_Input[3]; (* Exhaust Bleed Valve [%] *)")
        a(f"u_Pred[{k}, 4] := u_Input[4]; (* Quench Cold Water Valve [%] *)")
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
                a(f"u_Pred[{k}, {m}] := u_Pred[{k}, {m}] - (rMPC_StepSize * grad_U[{k}, {m}]);")
                a(f"(* Hard Physical Box Constraints [0.0% to 100.0%] *)")
                a(f"IF u_Pred[{k}, {m}] < 0.0 THEN")
                a(f"    u_Pred[{k}, {m}] := 0.0;")
                a(f"ELSIF u_Pred[{k}, {m}] > 100.0 THEN")
                a(f"    u_Pred[{k}, {m}] := 100.0;")
                a(f"END_IF;")
                a("")

                a(f"(* Dynamic Actuator Slew Rate Limiting (Max 5.0% change per step) *)")
                if k == 0:
                    a(f"IF (u_Pred[0, {m}] - u_Input_Prev[{m}]) > 5.0 THEN")
                    a(f"    u_Pred[0, {m}] := u_Input_Prev[{m}] + 5.0;")
                    a(f"ELSIF (u_Pred[0, {m}] - u_Input_Prev[{m}]) < -5.0 THEN")
                    a(f"    u_Pred[0, {m}] := u_Input_Prev[{m}] - 5.0;")
                    a(f"END_IF;")
                else:
                    a(f"IF (u_Pred[{k}, {m}] - u_Pred[{k-1}, {m}]) > 5.0 THEN")
                    a(f"    u_Pred[{k}, {m}] := u_Pred[{k-1}, {m}] + 5.0;")
                    a(f"ELSIF (u_Pred[{k}, {m}] - u_Pred[{k-1}, {m}]) < -5.0 THEN")
                    a(f"    u_Pred[{k}, {m}] := u_Pred[{k-1}, {m}] - 5.0;")
                    a(f"END_IF;")
            a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 3. RECEDING HORIZON ACTION DISPATCH                                                                  *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Store previous applied input for slew rate calculation *)")
    for m in range(1, 5):
        a(f"u_Input_Prev[{m}] := u_Input[{m}];")
    a("")
    a("(* Dispatch first horizon step u_Pred[0, :] to plant actuators *)")
    for m in range(1, 5):
        a(f"u_Input[{m}] := u_Pred[0, {m}];")
    a("")

    a("(* Connect to physical output command channels *)")
    a("rOut_SteamValve_Cmd_pct := u_Input[1];")
    a("rOut_AirOverpressureValve_Cmd_pct := u_Input[2];")
    a("rOut_VesselBleedValve_Cmd_pct := u_Input[3];")
    a("rOut_QuenchWaterValve_Cmd_pct := u_Input[4];")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p3 = generate_phase3()
    print(f"Phase 3 generated: {len(p3):,d} characters, {len(p3.splitlines()):,d} lines")
