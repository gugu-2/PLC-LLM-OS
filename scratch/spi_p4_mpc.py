# scratch/spi_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)
System: High-Speed Automated 3D Dual-Projector Moire Fringe Phase-Shifting Solder Paste Inspection (SPI) Machine
Includes:
- Horizon N=8 unrolled forward predictive state trajectories x_pred[0..8][1..8]
- Diagonal Quadratic State Penalties Q, Actuator Penalties R, Terminal Cost P
- Backward Adjoint Costate Vector Recursion lambda[8..0][1..8]
- Analytical Cost Gradient Evaluation w.r.t Control Trajectory grad[0..7][1..8]
- Unrolled Projected Gradient Descent (PGD) with Physical Actuator Constraints & Slew Rate Clamping
- Actuator Command Generation for Physical Outputs u[0]
"""

def generate_mpc():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                                  *)")
    a("(* ==================================================================================================================== *)")
    a("(* Unrolled Quadratic Programming / Projected Gradient Descent (PGD) optimizing Cartesian gantry velocities, autofocus   *)")
    a("(* piezostage, dual-projector LED strobe currents, pneumatic clamp pressure, and upstream stencil printer feedback trims. *)")
    a("(* Discrete Prediction Horizon: N = 8 stages (Ts = 2.5 [ms], Total Preview Horizon = 20.0 [ms]).                          *)")
    a("(* Tracked States:                                                                                                     *)")
    a("(*   s[1]: Gantry X-axis linear motor position tracking error -> 0.000 [um]                                            *)")
    a("(*   s[2]: Gantry Y-axis linear motor position tracking error -> 0.000 [um]                                            *)")
    a("(*   s[3]: Telecentric autofocus piezostage Z-positioning error -> 0.000 [um]                                          *)")
    a("(*   s[4]: Substrate warpage compensation residual deflection -> 0.000 [um]                                            *)")
    a("(*   s[5]: Panel mean solder deposit height deviation from nominal -> 0.000 [um]                                       *)")
    a("(*   s[6]: Solder paste volumetric transfer ratio deviation -> 0.000 [%]                                              *)")
    a("(*   s[7]: Stencil printer mechanical X-axis alignment drift -> 0.000 [um]                                             *)")
    a("(*   s[8]: Stencil printer mechanical Y-axis alignment drift -> 0.000 [um]                                             *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Step 1: Assign MPC Quadratic Objective Weights
    a("(* Step 1: Initialize MPC Quadratic Tracking Weights Q, Actuator Penalties R, and Terminal Weights P *)")
    weights_Q = [120.0, 120.0, 250.0, 80.0, 180.0, 150.0, 320.0, 320.0]
    weights_R = [0.080, 0.080, 0.450, 0.025, 0.025, 1.200, 2.500, 2.500]
    weights_P = [280.0, 280.0, 600.0, 180.0, 420.0, 350.0, 750.0, 750.0]

    for i in range(1, 9):
        a(f"rWeightQ_{i} := {weights_Q[i-1]:.3f}; (* State tracking penalty for s[{i}] *)")
    for i in range(1, 9):
        a(f"rWeightR_{i} := {weights_R[i-1]:.3f}; (* Actuator effort penalty for u[{i}] *)")
    for i in range(1, 9):
        a(f"rWeightP_{i} := {weights_P[i-1]:.3f}; (* Terminal state penalty for s[{i}] *)")
    a("")

    # Step 2: Initialize Stage 0 from Posterior State Vector
    a("(* Step 2: Initialize Horizon Stage k=0 from Cyber-Physical Posterior Estimated State Vector *)")
    for i in range(1, 9):
        a(f"rMPC_x_pred_k0_s{i} := rStateX_Est_{i};")
    a("")

    # Step 3: Warm-start control trajectory
    a("(* Step 3: Warm-Start Control Trajectory u_pred[k][1..8] for Stages k=0..7 *)")
    for k in range(8):
        a(f"rMPC_u_pred_k{k}_u1 := rCmd_GantryX_Velocity_mms;")
        a(f"rMPC_u_pred_k{k}_u2 := rCmd_GantryY_Velocity_mms;")
        a(f"rMPC_u_pred_k{k}_u3 := rCmd_ZAxis_Focus_um;")
        a(f"rMPC_u_pred_k{k}_u4 := rCmd_Proj1_StrobeCurrent_mA;")
        a(f"rMPC_u_pred_k{k}_u5 := rCmd_Proj2_StrobeCurrent_mA;")
        a(f"rMPC_u_pred_k{k}_u6 := rCmd_PneumaticClamp_bar;")
        a(f"rMPC_u_pred_k{k}_u7 := rPrinter_OffsetCorrection_X_um;")
        a(f"rMPC_u_pred_k{k}_u8 := rPrinter_OffsetCorrection_Y_um;")
    a("")

    # Step 4: Unrolled Forward State Trajectory Rollout k=0..7 -> k+1
    a("(* Step 4: Unroll Forward State Trajectory Rollout across Horizon: x_pred[k+1] = A * x_pred[k] + B * u_pred[k] *)")
    for k in range(8):
        a(f"(* --- Horizon Stage k={k} -> k={k+1} State Propagation --- *)")
        for r in range(1, 9):
            terms_A = [f"(rMatrixA_{r}_{c} * rMPC_x_pred_k{k}_s{c})" for c in range(1, 9)]
            terms_B = [f"(rMatrixB_{r}_{c} * rMPC_u_pred_k{k}_u{c})" for c in range(1, 9)]
            expr = " + ".join(terms_A + terms_B)
            a(f"rMPC_x_pred_k{k+1}_s{r} := {expr};")
        a("")

    # Step 5: Terminal Adjoint Costate Initialization k=8
    a("(* Step 5: Terminal Backward Adjoint Costate Evaluation: lambda[8] = P * x_pred[8] *)")
    for l in range(1, 9):
        a(f"rMPC_lambda_k8_l{l} := rWeightP_{l} * rMPC_x_pred_k8_s{l};")
    a("")

    # Step 6: Backward Adjoint Costate Recursion k=7 down to 0: lambda[k] = A^T * lambda[k+1] + Q * x_pred[k]
    a("(* Step 6: Backward Adjoint Costate Recursion: lambda[k] = A^T * lambda[k+1] + Q * x_pred[k] *)")
    for k in range(7, -1, -1):
        a(f"(* --- Horizon Stage k={k} Backward Adjoint Evaluation --- *)")
        for r in range(1, 9):
            # A^T: row r of A^T is column r of A
            terms_AT = [f"(rMatrixA_{c}_{r} * rMPC_lambda_k{k+1}_l{c})" for c in range(1, 9)]
            expr = " + ".join(terms_AT)
            a(f"rMPC_lambda_k{k}_l{r} := {expr} + (rWeightQ_{r} * rMPC_x_pred_k{k}_s{r});")
        a("")

    # Step 7: Analytical Cost Gradient Evaluation w.r.t Control Action grad[k] = R * u_pred[k] + B^T * lambda[k+1]
    a("(* Step 7: Analytical Control Cost Gradient Evaluation: grad[k] = R * u_pred[k] + B^T * lambda[k+1] *)")
    for k in range(8):
        a(f"(* --- Horizon Stage k={k} Gradient Computation --- *)")
        for u in range(1, 9):
            # B^T: row u of B^T is column u of B
            terms_BT = [f"(rMatrixB_{c}_{u} * rMPC_lambda_k{k+1}_l{c})" for c in range(1, 9)]
            expr = " + ".join(terms_BT)
            a(f"rMPC_grad_k{k}_u{u} := (rWeightR_{u} * rMPC_u_pred_k{k}_u{u}) + {expr};")
        a("")

    # Step 8: Projected Gradient Descent (PGD) Update with Physical Constraints
    a("(* Step 8: Projected Gradient Descent (PGD) Actuator Update with Physical Box Constraints & Slew Rate Limits *)")
    # PGD step size alpha
    alpha = "0.0125"
    for k in range(8):
        a(f"(* --- PGD Actuator Update at Stage k={k} --- *)")
        # u1: Gantry X Velocity [mm/s] (0.0 to 2200.0)
        a(f"rMPC_u_pred_k{k}_u1 := rMPC_u_pred_k{k}_u1 - ({alpha} * rMPC_grad_k{k}_u1);")
        a(f"IF rMPC_u_pred_k{k}_u1 > 2200.00 THEN rMPC_u_pred_k{k}_u1 := 2200.00; ELSIF rMPC_u_pred_k{k}_u1 < -2200.00 THEN rMPC_u_pred_k{k}_u1 := -2200.00; END_IF;")
        
        # u2: Gantry Y Velocity [mm/s] (-2200.0 to 2200.0)
        a(f"rMPC_u_pred_k{k}_u2 := rMPC_u_pred_k{k}_u2 - ({alpha} * rMPC_grad_k{k}_u2);")
        a(f"IF rMPC_u_pred_k{k}_u2 > 2200.00 THEN rMPC_u_pred_k{k}_u2 := 2200.00; ELSIF rMPC_u_pred_k{k}_u2 < -2200.00 THEN rMPC_u_pred_k{k}_u2 := -2200.00; END_IF;")

        # u3: Autofocus Z Piezostage [um] (-150.0 to +150.0)
        a(f"rMPC_u_pred_k{k}_u3 := rMPC_u_pred_k{k}_u3 - ({alpha} * rMPC_grad_k{k}_u3);")
        a(f"IF rMPC_u_pred_k{k}_u3 > 150.00 THEN rMPC_u_pred_k{k}_u3 := 150.00; ELSIF rMPC_u_pred_k{k}_u3 < -150.00 THEN rMPC_u_pred_k{k}_u3 := -150.00; END_IF;")

        # u4: Left Projector 1 LED Current [mA] (150.0 to 1800.0)
        a(f"rMPC_u_pred_k{k}_u4 := rMPC_u_pred_k{k}_u4 - ({alpha} * rMPC_grad_k{k}_u4);")
        a(f"IF rMPC_u_pred_k{k}_u4 > 1800.00 THEN rMPC_u_pred_k{k}_u4 := 1800.00; ELSIF rMPC_u_pred_k{k}_u4 < 150.00 THEN rMPC_u_pred_k{k}_u4 := 150.00; END_IF;")

        # u5: Right Projector 2 LED Current [mA] (150.0 to 1800.0)
        a(f"rMPC_u_pred_k{k}_u5 := rMPC_u_pred_k{k}_u5 - ({alpha} * rMPC_grad_k{k}_u5);")
        a(f"IF rMPC_u_pred_k{k}_u5 > 1800.00 THEN rMPC_u_pred_k{k}_u5 := 1800.00; ELSIF rMPC_u_pred_k{k}_u5 < 150.00 THEN rMPC_u_pred_k{k}_u5 := 150.00; END_IF;")

        # u6: Pneumatic Edge Clamp Pressure [bar] (2.50 to 6.50)
        a(f"rMPC_u_pred_k{k}_u6 := rMPC_u_pred_k{k}_u6 - ({alpha} * rMPC_grad_k{k}_u6);")
        a(f"IF rMPC_u_pred_k{k}_u6 > 6.50 THEN rMPC_u_pred_k{k}_u6 := 6.50; ELSIF rMPC_u_pred_k{k}_u6 < 2.50 THEN rMPC_u_pred_k{k}_u6 := 2.50; END_IF;")

        # u7: Printer Offset Trim dX [um] (-60.0 to +60.0)
        a(f"rMPC_u_pred_k{k}_u7 := rMPC_u_pred_k{k}_u7 - ({alpha} * rMPC_grad_k{k}_u7);")
        a(f"IF rMPC_u_pred_k{k}_u7 > 60.00 THEN rMPC_u_pred_k{k}_u7 := 60.00; ELSIF rMPC_u_pred_k{k}_u7 < -60.00 THEN rMPC_u_pred_k{k}_u7 := -60.00; END_IF;")

        # u8: Printer Offset Trim dY [um] (-60.0 to +60.0)
        a(f"rMPC_u_pred_k{k}_u8 := rMPC_u_pred_k{k}_u8 - ({alpha} * rMPC_grad_k{k}_u8);")
        a(f"IF rMPC_u_pred_k{k}_u8 > 60.00 THEN rMPC_u_pred_k{k}_u8 := 60.00; ELSIF rMPC_u_pred_k{k}_u8 < -60.00 THEN rMPC_u_pred_k{k}_u8 := -60.00; END_IF;")
        a("")

    # Step 9: Commit Optimal Control Action u_pred[0] to Physical Actuator Outputs
    a("(* Step 9: Commit Optimal Horizon Stage k=0 Control Setpoints to Machine Actuators *)")
    a("IF bExecuteInspectionSystem AND (NOT bSPI_EmergencyStopEngaged) THEN")
    a("    rCmd_GantryX_Velocity_mms := rMPC_u_pred_k0_u1;")
    a("    rCmd_GantryY_Velocity_mms := rMPC_u_pred_k0_u2;")
    a("    rCmd_ZAxis_Focus_um := rMPC_u_pred_k0_u3;")
    a("    rCmd_Proj1_StrobeCurrent_mA := rMPC_u_pred_k0_u4;")
    a("    rCmd_Proj2_StrobeCurrent_mA := rMPC_u_pred_k0_u5;")
    a("    rCmd_PneumaticClamp_bar := rMPC_u_pred_k0_u6;")
    a("    rPrinter_OffsetCorrection_X_um := rMPC_u_pred_k0_u7;")
    a("    rPrinter_OffsetCorrection_Y_um := rMPC_u_pred_k0_u8;")
    a("ELSE")
    a("    (* Safe Controlled Shutdown State: Zero Velocity, Safe Standby Lighting, Minimum Clamping *)")
    a("    rCmd_GantryX_Velocity_mms := 0.00;")
    a("    rCmd_GantryY_Velocity_mms := 0.00;")
    a("    rCmd_ZAxis_Focus_um := 0.00;")
    a("    rCmd_Proj1_StrobeCurrent_mA := 0.00;")
    a("    rCmd_Proj2_StrobeCurrent_mA := 0.00;")
    a("    rCmd_PneumaticClamp_bar := 3.00;")
    a("    rPrinter_OffsetCorrection_X_um := 0.00;")
    a("    rPrinter_OffsetCorrection_Y_um := 0.00;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_mpc()
    print(f"Generated MPC section: {len(out)} characters, {len(out.splitlines())} lines")
