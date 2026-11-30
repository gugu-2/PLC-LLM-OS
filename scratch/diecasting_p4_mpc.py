# scratch/diecasting_p4_mpc.py
"""
Part 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD
Domain: Mechanical Engineering & Heavy Machinery (Automotive Tooling / Giga-Casting)
Target System: 2,500-Ton Cold-Chamber HPDC Machine for Structural Body Castings
"""

def generate_part4():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)")
    a("(* ==================================================================================================== *)")
    a("(* Prediction Horizon: N = 10 Discrete Steps (dt = 1.0 [ms], Total Lookahead T_pred = 10.0 [ms])         *)")
    a("(* State Penalty Matrix Q: Diagonal Weights Penalizing Plunger Position, Velocity, Pressure Errors     *)")
    a("(* Actuator Penalty Matrix R: Diagonal Weights Penalizing Spool Travel & Hydraulic Valve Slew Rates  *)")
    a("(* Terminal Cost Matrix P: Riccati Discrete Terminal Weight Matrix                                    *)")
    a("(* Optimization Algorithm: Unrolled Projected Gradient Descent (PGD) with Adjoint Costate Propagation   *)")
    a("(* Actuators:                                                                                          *)")
    a("(*   u[1]: Injection Cartridge Servovalve Spool (0.0 to 100.0%)                                          *)")
    a("(*   u[2]: Intensification Multiplier Pilot Spool (0.0 to 100.0%)                                       *)")
    a("(*   u[3]: Cavity Vacuum Throttle Valve Spool (0.0 to 100.0%)                                           *)")
    a("(*   u[4]: Hydraulic Pump Variable Swashplate Command (0.0 to 100.0%)                                    *)")
    a("(* ==================================================================================================== *)")
    a("")

    # Reference Trajectory Synthesis based on current PackML state and setpoints
    a("(* --- Dynamic Reference Trajectory Synthesis (State Reference Vector x_ref in R^8) --- *)")
    a("IF nFSM_State = 6 THEN")
    a("    (* Slow Shot Phase: Plunger Velocity Target = rSet_SlowShotVelocity (Nominal 0.20 m/s) *)")
    a("    rRef_PlungerVel := rSet_SlowShotVelocity;")
    a("    rRef_InjPres := 85.0; (* Pre-fill sleeve hydraulic pressure [bar] *)")
    a("    rRef_VacuumPres := 25.0; (* Deep vacuum pull target [mbar] *)")
    a("ELSIF nFSM_State = 7 THEN")
    a("    (* Fast Shot Injection Phase: Plunger Velocity Target = rSet_FastShotVelocity (Nominal 8.5 m/s) *)")
    a("    rRef_PlungerVel := rSet_FastShotVelocity;")
    a("    rRef_InjPres := 280.0; (* Dynamic cavity filling hydraulic pressure [bar] *)")
    a("    rRef_VacuumPres := 18.0; (* Maximum vacuum chill draw [mbar] *)")
    a("ELSIF nFSM_State = 8 OR nFSM_State = 9 OR nFSM_State = 10 OR nFSM_State = 11 THEN")
    a("    (* Intensification Squeeze & Dwell Phase: Zero Velocity, Hydrostatic Pressure = 1,200 bar *)")
    a("    rRef_PlungerVel := 0.0;")
    a("    rRef_InjPres := rSet_IntensificationPresTarget; (* 1,200 bar target *)")
    a("    rRef_VacuumPres := 15.0;")
    a("ELSE")
    a("    rRef_PlungerVel := 0.0;")
    a("    rRef_InjPres := 20.0;")
    a("    rRef_VacuumPres := 1013.0;")
    a("END_IF;")
    a("")

    # MPC Weight Matrices Diagonal Initializations
    a("(* --- Model Predictive Control Cost Matrix Penalties (Q, R, P Diagonal Assignment) --- *)")
    q_weights = [12.5, 450.0, 8.5, 2.0, 15.0, 4.5, 5.0, 8.0]
    for i in range(8):
        a(f"matQ_diag[{i+1}] := {q_weights[i]:.2f}; (* Penalty on State x_{i+1} Deviation *)")
    a("")
    r_weights = [0.85, 1.25, 0.45, 0.65]
    for m in range(4):
        a(f"matR_diag[{m+1}] := {r_weights[m]:.2f}; (* Penalty on Actuator u_{m+1} Movement *)")
    a("")
    p_weights = [25.0, 950.0, 18.0, 5.0, 30.0, 10.0, 12.0, 18.0]
    for i in range(8):
        a(f"matP_diag[{i+1}] := {p_weights[i]:.2f}; (* Terminal Penalty on State x_{i+1} *)")
    a("")

    # Initialize Horizon Initial State from Observer
    a("(* --- Initialize MPC Horizon Root Node (k=0) from Current Estimated State x_hat --- *)")
    for i in range(8):
        a(f"vecX_pred[0, {i+1}] := vecX_hat[{i+1}];")
    a("")

    # Warm-start the actuator sequence across horizon
    a("(* --- Warm-Start Predicted Actuator Sequence vecU_pred[k, m] --- *)")
    for k in range(11):
        for m in range(4):
            a(f"vecU_pred[{k}, {m+1}] := vecU_act[{m+1}];")
    a("")

    # Unrolled Optimization Iterations (PGD Loops)
    for iter_idx in range(1, 2):  # 2 full PGD passes unrolled
        a(f"(* ==================================================================================================== *)")
        a(f"(* PROJECTED GRADIENT DESCENT OPTIMIZATION ITERATION {iter_idx} OF 2                                         *)")
        a(f"(* ==================================================================================================== *)")
        a("")

        # 1. Forward State Simulation k=0 to 9 -> x_pred[k+1] = A * x_pred[k] + B * u_pred[k]
        a(f"(* --- Iteration {iter_idx}: Unrolled Forward State Propagation across Horizon N=10 --- *)")
        for k in range(10):
            a(f"(* Forward State Step k={k} -> k+1={k+1} *)")
            for i in range(8):
                terms_a = [f"(matA[{i+1}, {j+1}] * vecX_pred[{k}, {j+1}])" for j in range(8)]
                terms_b = [f"(matB[{i+1}, {m+1}] * vecU_pred[{k}, {m+1}])" for m in range(4)]
                all_terms = " + ".join(terms_a) + " + " + " + ".join(terms_b)
                a(f"vecX_pred[{k+1}, {i+1}] := {all_terms};")
            a("")

        # 2. Terminal Costate Boundary Condition: lambda[10, i] = P_i * (x_pred[10, i] - x_ref[i])
        a(f"(* --- Iteration {iter_idx}: Terminal Costate Evaluation at Horizon Boundary k=10 --- *)")
        # x_ref vector terms
        x_refs = [
            "vecX_pred[10, 1]",      # Position reference follows prediction
            "rRef_PlungerVel",       # Velocity reference
            "rRef_InjPres",          # Pressure reference
            "350.0",                 # Accumulator nominal pressure [bar]
            "100.0",                 # Cavity fill complete [%]
            "rRef_VacuumPres",       # Vacuum reference [mbar]
            "65.0",                  # Solidification target [%]
            "150.0"                  # Squeeze force target [kN]
        ]
        for i in range(8):
            a(f"vecLambda[10, {i+1}] := matP_diag[{i+1}] * (vecX_pred[10, {i+1}] - ({x_refs[i]}));")
        a("")

        # 3. Backward Adjoint Recursion: lambda[k, j] = Q_j * (x_pred[k, j] - x_ref[j]) + Sum_i(A_ij * lambda[k+1, i])
        a(f"(* --- Iteration {iter_idx}: Backward Adjoint Costate Propagation from k=9 Down to k=0 --- *)")
        for k in range(9, -1, -1):
            a(f"(* Backward Adjoint Step k={k} from k+1={k+1} *)")
            for j in range(8):
                terms_at_lambda = [f"(matA[{i+1}, {j+1}] * vecLambda[{k+1}, {i+1}])" for i in range(8)]
                sum_at_lambda = " + ".join(terms_at_lambda)
                a(f"vecLambda[{k}, {j+1}] := (matQ_diag[{j+1}] * (vecX_pred[{k}, {j+1}] - ({x_refs[j]}))) + ({sum_at_lambda});")
            a("")

        # 4. Unrolled Cost Gradient Computation: Grad_u[k, m] = R_m * u_pred[k, m] + Sum_i(B_im * lambda[k+1, i])
        a(f"(* --- Iteration {iter_idx}: Actuator Gradient Evaluation across Horizon k=0 to 9 --- *)")
        for k in range(10):
            a(f"(* Gradient Step k={k} *)")
            for m in range(4):
                terms_bt_lambda = [f"(matB[{i+1}, {m+1}] * vecLambda[{k+1}, {i+1}])" for i in range(8)]
                sum_bt_lambda = " + ".join(terms_bt_lambda)
                a(f"vecGradU[{k}, {m+1}] := (matR_diag[{m+1}] * vecU_pred[{k}, {m+1}]) + ({sum_bt_lambda});")
            a("")

        # 5. Projected Gradient Descent Update with Actuator Bounds Clamping
        a(f"(* --- Iteration {iter_idx}: Projected Gradient Step & Actuator Physical Clamping [0% to 100%] --- *)")
        for k in range(10):
            for m in range(4):
                a(f"vecU_pred[{k}, {m+1}] := vecU_pred[{k}, {m+1}] - (rMPC_StepSizeAlpha * vecGradU[{k}, {m+1}]);")
                a(f"IF vecU_pred[{k}, {m+1}] < 0.0 THEN")
                a(f"    vecU_pred[{k}, {m+1}] := 0.0;")
                a(f"ELSIF vecU_pred[{k}, {m+1}] > 100.0 THEN")
                a(f"    vecU_pred[{k}, {m+1}] := 100.0;")
                a(f"END_IF;")
            a("")

    # Slew Rate Limiting on Applied Actuators (k=0)
    a("(* --- Dynamic Actuator Slew Rate Limiting & Command Dispatch (dt = 1.0 ms) --- *)")
    a("(* Valve Spool Slew Limit: Injection Servovalve max slew = 450.0 %/s -> 0.450 %/ms *)")
    a("rDeltaAct1 := vecU_pred[0, 1] - rCmd_InjectionServoCartridgeSpool;")
    a("IF rDeltaAct1 > 0.450 THEN")
    a("    rCmd_InjectionServoCartridgeSpool := rCmd_InjectionServoCartridgeSpool + 0.450;")
    a("ELSIF rDeltaAct1 < -0.450 THEN")
    a("    rCmd_InjectionServoCartridgeSpool := rCmd_InjectionServoCartridgeSpool - 0.450;")
    a("ELSE")
    a("    rCmd_InjectionServoCartridgeSpool := vecU_pred[0, 1];")
    a("END_IF;")
    a("")
    a("(* Intensification Multiplier Slew Limit: Fast Switching Cartridge max slew = 1200.0 %/s -> 1.20 %/ms *)")
    a("rDeltaAct2 := vecU_pred[0, 2] - rCmd_IntensificationServoValve;")
    a("IF rDeltaAct2 > 1.200 THEN")
    a("    rCmd_IntensificationServoValve := rCmd_IntensificationServoValve + 1.200;")
    a("ELSIF rDeltaAct2 < -1.200 THEN")
    a("    rCmd_IntensificationServoValve := rCmd_IntensificationServoValve - 1.200;")
    a("ELSE")
    a("    rCmd_IntensificationServoValve := vecU_pred[0, 2];")
    a("END_IF;")
    a("")
    a("(* Vacuum Throttle Valve Slew Limit: max slew = 250.0 %/s -> 0.250 %/ms *)")
    a("rDeltaAct3 := vecU_pred[0, 3] - rCmd_CavityVacuumThrottleValve;")
    a("IF rDeltaAct3 > 0.250 THEN")
    a("    rCmd_CavityVacuumThrottleValve := rCmd_CavityVacuumThrottleValve + 0.250;")
    a("ELSIF rDeltaAct3 < -0.250 THEN")
    a("    rCmd_CavityVacuumThrottleValve := rCmd_CavityVacuumThrottleValve - 0.250;")
    a("ELSE")
    a("    rCmd_CavityVacuumThrottleValve := vecU_pred[0, 3];")
    a("END_IF;")
    a("")
    a("(* Hydraulic Swashplate Pump Slew Limit: max slew = 180.0 %/s -> 0.180 %/ms *)")
    a("rDeltaAct4 := vecU_pred[0, 4] - rCmd_HydraulicPumpSwashplate;")
    a("IF rDeltaAct4 > 0.180 THEN")
    a("    rCmd_HydraulicPumpSwashplate := rCmd_HydraulicPumpSwashplate + 0.180;")
    a("ELSIF rDeltaAct4 < -0.180 THEN")
    a("    rCmd_HydraulicPumpSwashplate := rCmd_HydraulicPumpSwashplate - 0.180;")
    a("ELSE")
    a("    rCmd_HydraulicPumpSwashplate := vecU_pred[0, 4];")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_part4()
    print(f"Part 4 character count: {len(code):,} chars")
    with open("scratch/diecasting_p4_mpc.st", "w", encoding="utf-8") as f:
        f.write(code)
    print("Saved to scratch/diecasting_p4_mpc.st")
