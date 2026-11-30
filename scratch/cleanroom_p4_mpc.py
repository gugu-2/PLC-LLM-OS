# scratch/cleanroom_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC, N=8)
with Unrolled Forward Trajectories, Backward Adjoint Costate Recursion,
and Projected Gradient Descent (PGD) with Actuator Slew Clamping
System: Semiconductor Class 1 / ISO 3 Cleanroom Precision Environmental Control System
"""

def generate_mpc():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, N=8) OPTIMIZATION & UNROLLED PGD                           *)")
    a("(* ==================================================================================================================== *)")
    a("(* Unrolled optimization framework:                                                                                     *)")
    a("(*   Min J = sum_{k=0}^{N-1} [ x(k)^T Q x(k) + u(k)^T R u(k) + delta_u(k)^T S delta_u(k) ] + x(N)^T P x(N)            *)")
    a("(* Subject to:                                                                                                         *)")
    a("(*   x(k+1) = A * x(k) + B * u(k)                                                                                      *)")
    a("(*   u_min <= u(k) <= u_max                                                                                            *)")
    a("(*   -du_max <= u(k) - u(k-1) <= du_max                                                                                *)")
    a("(*                                                                                                                     *)")
    a("(* Analytical Adjoint Pontryagin Maximum Principle Costate Recursion:                                                 *)")
    a("(*   lambda(N) = P * x(N)                                                                                              *)")
    a("(*   lambda(k) = Q * x(k) + A^T * lambda(k+1)                                                                          *)")
    a("(*   Gradient g(k) = R * u(k) + B^T * lambda(k+1) + S * (u(k) - u(k-1))                                                *)")
    a("(*   Projected Gradient Step: u^(iter+1) = Proj(u^(iter) - alpha * g(k))                                               *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Initialize candidate control vector from previous solution or warm-start
    a("(* Warm-start candidate control vector from previous control vector *)")
    for m in range(6):
        a(f"rControlVector_u_cand[{m}] := rControlVector_u[{m}];")
    a("")

    num_iterations = 2

    for iter_idx in range(1, num_iterations + 1):
        a(f"(* ============================================================================================== *)")
        a(f"(* PROJECTED GRADIENT DESCENT ITERATION {iter_idx} (HORIZON N=8 UNROLLED TRAJECTORIES)                  *)")
        a(f"(* ============================================================================================== *)")
        a("")
        a(f"(* Forward State Trajectory Propagation Horizon N=8 *)")
        a(f"(* Step 0: Initial condition x_horiz[0] = x_hat *)")
        for i in range(8):
            a(f"rHorizon_x[0,{i}] := rStateVector_x_hat[{i}];")
        a("")

        for k in range(8):
            a(f"(* Forward State Propagation k={k} -> k={k+1} *)")
            for i in range(8):
                terms_A = [f"(rMatrix_A[{i},{j}] * rHorizon_x[{k},{j}])" for j in range(8)]
                terms_B = [f"(rMatrix_B[{i},{m}] * rControlVector_u_cand[{m}])" for m in range(6)]
                expr_A = " + ".join(terms_A[:4]) + "\n                  + " + " + ".join(terms_A[4:])
                expr_B = " + ".join(terms_B[:3]) + "\n                  + " + " + ".join(terms_B[3:])
                a(f"rHorizon_x[{k+1},{i}] := {expr_A}\n                  + {expr_B};")
            a("")

        a(f"(* Terminal Costate Adjoint Evaluation at Horizon Boundary k=8 *)")
        for i in range(8):
            a(f"rHorizon_lambda[8,{i}] := rWeight_P_Terminal[{i}] * rHorizon_x[8,{i}];")
        a("")

        a(f"(* Backward Adjoint Costate Vector Recursion k=7 downto 0: lambda(k) = Q*x(k) + A^T*lambda(k+1) *)")
        for k in range(7, -1, -1):
            a(f"(* Adjoint vector at horizon step k={k} *)")
            for i in range(8):
                # Note: A^T means we multiply by rMatrix_A[j, i] (row j, col i)
                terms_AT = [f"(rMatrix_A[{j},{i}] * rHorizon_lambda[{k+1},{j}])" for j in range(8)]
                expr_AT = " + ".join(terms_AT[:4]) + "\n                       + " + " + ".join(terms_AT[4:])
                a(f"rHorizon_lambda[{k},{i}] := (rWeight_Q_State[{i}] * rHorizon_x[{k},{i}])\n                       + {expr_AT};")
            a("")

        a(f"(* Analytical Cost Gradient Calculation & Projected Gradient Update *)")
        for m in range(6):
            terms_BT = [f"(rMatrix_B[{j},{m}] * rHorizon_lambda[1,{j}])" for j in range(8)]
            expr_BT = " + ".join(terms_BT[:4]) + "\n                   + " + " + ".join(terms_BT[4:])
            a(f"(* Gradient component for actuator input u[{m}] *)")
            a(f"rGradient_J[{m}] := (rWeight_R_Actuator[{m}] * rControlVector_u_cand[{m}])\n                   + {expr_BT}\n                   + (rWeight_S_SlewRate[{m}] * (rControlVector_u_cand[{m}] - rControlVector_u_prev[{m}]));")
            a("")
            a(f"(* PGD Step Update with Learning Rate alpha = 0.0125 *)")
            a(f"rControlVector_u_cand[{m}] := rControlVector_u_cand[{m}] - (0.0125 * rGradient_J[{m}]);")
            a(f"(* Actuator Slew Rate Limit Clamping *)")
            a(f"rScratchDiff := rControlVector_u_cand[{m}] - rControlVector_u_prev[{m}];")
            a(f"rScratchDiff := LIMIT(-rControlVector_du_max[{m}], rScratchDiff, rControlVector_du_max[{m}]);")
            a(f"rControlVector_u_cand[{m}] := rControlVector_u_prev[{m}] + rScratchDiff;")
            a(f"(* Physical Box Constraint Projection *)")
            a(f"rControlVector_u_cand[{m}] := LIMIT(rControlVector_u_min[{m}], rControlVector_u_cand[{m}], rControlVector_u_max[{m}]);")
            a("")

    # Assign calculated optimal control vector
    a("(* Finalize Optimal MPC Control Vector and Update History *)")
    for m in range(6):
        a(f"rControlVector_u[{m}] := rControlVector_u_cand[{m}];")
        a(f"rControlVector_u_prev[{m}] := rControlVector_u[{m}];")
    a("")

    # Assign to Function Block Actuators
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* ASSIGN MPC CONTROL DEMANDS TO INDUSTRIAL FACILITY ACTUATOR OUTPUTS                                  *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("rCmd_ChilledWater_PrimaryValve_Pct := rControlVector_u[0];")
    a("rCmd_ChilledWater_TrimValve_Pct := rControlVector_u[1];")
    a("rCmd_ElectricReheat_Thyristor_Pct := rControlVector_u[2];")
    a("rCmd_Ultrasonic_Humidifier_Pct := rControlVector_u[3];")
    a("rCmd_Ultrasonic_MistRate_gh := (rControlVector_u[3] / 100.0) * 3500.0; (* Ultrasonic atomizing capacity *)")
    a("rCmd_MAU_FreshAirDamper_Pct := rControlVector_u[5];")
    a("rCmd_ExhaustReliefDamper_Pct := LIMIT(0.0, (rVoted_RoomOverpressure_Pa - 48.0) * 8.50, 100.0);")
    a("")
    a("(* 120 FFU Array Speed Commands across 8 Recirculation Groups with Zone Trims *)")
    for i in range(1, 9):
        a(f"rCmd_FFU_Group{i}_Speed_rpm := LIMIT(300.0, rControlVector_u[4] + rFFU_ZoneTrim_rpm[{i}], 1800.0);")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_mpc()
    print(f"Generated cleanroom_p4_mpc.py with {len(content)} characters and {len(content.splitlines())} lines.")
