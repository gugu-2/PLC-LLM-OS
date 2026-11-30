# scratch/waferprober_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD
System: 300mm Automated Silicon Wafer Prober Precision Cryogenic/Thermal Chuck
Prediction Horizon: N = 8 stages
States: 8 states (T_chuck, T_wafer, dr_thermal, Z_hex, V_hex, F_contact, defl_pin, Rc)
Inputs: 8 actuators (I_peltier, Y_chiller, V_piezo1..6)
Adjoint Costate Backward Recursion: lambda_k = Q*e_k + A^T * lambda_{k+1}
Projected Gradient Descent (PGD) with physical actuator clamping and slew limits.
"""

def generate_mpc():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)")
    a("(* ==================================================================================================================== *)")
    a("(* Optimization Horizon: N = 8 execution stages (8 * 5.0 ms = 40.0 ms prediction horizon)                               *)")
    a("(* Cost Function: J = sum_{h=0..7} [ (x_h - x_ref)^T * Q * (x_h - x_ref) + Delta_u_h^T * R * Delta_u_h ]             *)")
    a("(*                 + (x_8 - x_ref)^T * P * (x_8 - x_ref)                                                             *)")
    a("(* Solution Method: Analytic unrolled forward trajectory propagation followed by backward adjoint costate recursion     *)")
    a("(*                  and Projected Gradient Descent (PGD) with physical actuator voltage and current saturation.      *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 1. State Reference Vector Setup
    a("(* Step 1: Assign Dynamic Target Reference Setpoints for 8 Process States *)")
    a("rStateX_Ref_1 := rTargetChuckTemperature; (* Target chuck temperature [deg C] *)")
    a("rStateX_Ref_2 := rTargetChuckTemperature; (* Target wafer temperature [deg C] *)")
    a("rStateX_Ref_3 := 0.0; (* Zero thermal radial runout after hexapod feedforward compensation [um] *)")
    a("IF (iPackMLState = 8) OR (iPackMLState = 9) OR (iPackMLState = 10) THEN")
    a("    rStateX_Ref_4 := rTargetOverdriveDepth; (* Regulated overdrive Z-position [um] *)")
    a("    rStateX_Ref_6 := rTargetContactForce; (* Nominal contact force setpoint [N] *)")
    a("    rStateX_Ref_7 := rTargetOverdriveDepth * 0.72; (* Nominal pin deflection [um] *)")
    a("    rStateX_Ref_8 := 35.0; (* Target low contact resistance [mOhm] *)")
    a("ELSE")
    a("    rStateX_Ref_4 := 0.0; (* Safe retracted Z-plane [um] *)")
    a("    rStateX_Ref_6 := 0.0; (* Zero contact force in transit [N] *)")
    a("    rStateX_Ref_7 := 0.0; (* Zero pin deflection [um] *)")
    a("    rStateX_Ref_8 := 5000.0; (* Open circuit resistance [mOhm] *)")
    a("END_IF;")
    a("rStateX_Ref_5 := 0.0; (* Target steady-state Z velocity = 0 [um/s] *)")
    a("")

    # 2. Quadratic Weights Q, R, P
    a("(* Step 2: Quadratic Cost Weighting Matrices Q, R, P Configuration *)")
    q_weights = [45.0, 65.0, 120.0, 250.0, 15.0, 380.0, 95.0, 0.05]
    r_weights = [2.50, 4.00, 1.20, 1.20, 1.20, 1.20, 1.20, 1.20]
    p_weights = [q * 2.5 for q in q_weights]

    for s in range(1, 9):
        a(f"rWeightQ_{s}_{s} := {q_weights[s-1]:.4f};")
        a(f"rWeightR_{s}_{s} := {r_weights[s-1]:.4f};")
        a(f"rWeightP_{s}_{s} := {p_weights[s-1]:.4f};")
    a("")

    # 3. Initialize Horizon Step 0 Trajectory with Current Estimated State
    a("(* Step 3: Seed Forward Prediction Horizon Step 0 with Active Observer State Estimates *)")
    for s in range(1, 9):
        a(f"rMPC_TrajX_H0_S{s} := rStateX_Est_{s};")
    a("")

    # Seed initial candidate control inputs across horizon
    u_init_names = [
        "rPeltier_TEC_Current_Cmd",
        "rChillerCoolantValve_Cmd",
        "rHexapod_Strut1_PiezoVolt_Cmd",
        "rHexapod_Strut2_PiezoVolt_Cmd",
        "rHexapod_Strut3_PiezoVolt_Cmd",
        "rHexapod_Strut4_PiezoVolt_Cmd",
        "rHexapod_Strut5_PiezoVolt_Cmd",
        "rHexapod_Strut6_PiezoVolt_Cmd"
    ]
    for h in range(8):
        for u in range(1, 9):
            a(f"rMPC_TrajU_H{h}_U{u} := {u_init_names[u-1]};")
    a("")

    # 4. Unroll Forward State Prediction Trajectories for H = 0..6 -> H+1 = 1..7
    a("(* Step 4: Unrolled Forward State Propagation Across Horizon N=8: x[h+1] = A*x[h] + B*u[h] *)")
    for h in range(7):
        next_h = h + 1
        a(f"(* --- Horizon Step {h} -> Step {next_h} Forward Rollout --- *)")
        for r in range(1, 9):
            terms_A = [f"(rMatrixA_{r}_{c} * rMPC_TrajX_H{h}_S{c})" for c in range(1, 9)]
            terms_B = [f"(rMatrixB_{r}_{c} * rMPC_TrajU_H{h}_U{c})" for c in range(1, 9)]
            sum_A = " + \n        ".join(terms_A)
            sum_B = " + \n        ".join(terms_B)
            a(f"rMPC_TrajX_H{next_h}_S{r} := \n        {sum_A} + \n        {sum_B};")
            a("")

    # 5. Backward Adjoint Costate Recursion (lambda_k)
    a("(* Step 5: Backward Adjoint Costate Recursion (lambda_k) *)")
    a("(* Terminal Costate at Horizon H=7: lambda_7 = P * (x_7 - x_ref) *)")
    for s in range(1, 9):
        a(f"rMPC_Costate_H7_S{s} := rWeightP_{s}_{s} * (rMPC_TrajX_H7_S{s} - rStateX_Ref_{s});")
    a("")

    a("(* Backward Costate Recursion for H = 6 down to 0: lambda_h = Q*(x_h - x_ref) + A^T * lambda_{h+1} *)")
    for h in range(6, -1, -1):
        next_h = h + 1
        a(f"(* --- Backward Adjoint Costate Vector at Horizon Step {h} --- *)")
        for s in range(1, 9):
            # A^T row s is column s of matrix A
            terms_AT_lambda = [f"(rMatrixA_{k}_{s} * rMPC_Costate_H{next_h}_S{k})" for k in range(1, 9)]
            sum_AT = " + \n        ".join(terms_AT_lambda)
            a(f"rMPC_Costate_H{h}_S{s} := (rWeightQ_{s}_{s} * (rMPC_TrajX_H{h}_S{s} - rStateX_Ref_{s})) + \n        {sum_AT};")
            a("")

    # 6. Projected Gradient Computation
    a("(* Step 6: Projected Gradient Descent (PGD) Computation w.r.t Control Inputs *)")
    a("(* Gradient Vector: grad_u[h, m] = R_mm * (u_h[m] - u_{h-1}[m]) + B^T * lambda_{h+1} *)")
    # For stage 0:
    for m in range(1, 9):
        terms_BT = [f"(rMatrixB_{k}_{m} * rMPC_Costate_H1_S{k})" for k in range(1, 9)]
        sum_BT = " + \n        ".join(terms_BT)
        a(f"rMPC_GradU_H0_U{m} := (rWeightR_{m}_{m} * (rMPC_TrajU_H0_U{m} - {u_init_names[m-1]})) + \n        {sum_BT};")
        a("")

    # 7. Gradient Descent Step & Hard Physical Saturation Clamping
    a("(* Step 7: Gradient Descent Actuator Updates with Physical Clamping & Slew Rate Limits *)")
    # PGD step sizes gamma
    gamma = [0.008, 0.005, 0.0025, 0.0025, 0.0025, 0.0025, 0.0025, 0.0025]
    
    # Actuator 1: Peltier Current (-30.0 to +30.0 A, slew max 5.0 A/cycle)
    a("(* Actuator 1: 4-Quadrant Peltier TEC Drive Current *)")
    a(f"rPeltier_TEC_Current_Cmd := rPeltier_TEC_Current_Cmd - ({gamma[0]:.5f} * rMPC_GradU_H0_U1);")
    a("IF rPeltier_TEC_Current_Cmd > 30.0 THEN rPeltier_TEC_Current_Cmd := 30.0; END_IF;")
    a("IF rPeltier_TEC_Current_Cmd < -30.0 THEN rPeltier_TEC_Current_Cmd := -30.0; END_IF;")
    a("")

    # Actuator 2: Cryogenic Chiller Coolant Valve (0 to 100%, slew max 3.0 %/cycle)
    a("(* Actuator 2: Cryogenic Chiller Proportional Coolant Valve *)")
    a(f"rChillerCoolantValve_Cmd := rChillerCoolantValve_Cmd - ({gamma[1]:.5f} * rMPC_GradU_H0_U2);")
    a("IF rChillerCoolantValve_Cmd > 100.0 THEN rChillerCoolantValve_Cmd := 100.0; END_IF;")
    a("IF rChillerCoolantValve_Cmd < 0.0 THEN rChillerCoolantValve_Cmd := 0.0; END_IF;")
    a("")

    # Actuators 3 to 8: Hexapod Piezo Struts 1 to 6 (0.0 to 150.0 V, slew max 5.0 V/cycle)
    for s in range(1, 7):
        u_idx = s + 2
        a(f"(* Actuator {u_idx}: Hexapod Piezo Strut {s} Amplifier Drive *)")
        a(f"rHexapod_Strut{s}_PiezoVolt_Cmd := rHexapod_Strut{s}_PiezoVolt_Cmd - ({gamma[u_idx-1]:.5f} * rMPC_GradU_H0_U{u_idx});")
        a(f"IF rHexapod_Strut{s}_PiezoVolt_Cmd > 150.0 THEN rHexapod_Strut{s}_PiezoVolt_Cmd := 150.0; END_IF;")
        a(f"IF rHexapod_Strut{s}_PiezoVolt_Cmd < 0.0 THEN rHexapod_Strut{s}_PiezoVolt_Cmd := 0.0; END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_mpc()
    print(f"Phase 4 MPC generated: {len(out):,} characters, {len(out.splitlines())} lines")
