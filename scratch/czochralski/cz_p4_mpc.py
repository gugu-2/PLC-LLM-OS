"""
scratch/czochralski/cz_p4_mpc.py
Generates Phase 4: Receding-Horizon Model Predictive Control (MPC N=8) with 2 Unrolled PGD Iterations.
Unrolls:
  - Reference trajectory setup across horizon N=8
  - Horizon Step 0 initialization from observer
  - [ITERATION 1]:
      * Forward state prediction: x[k+1] = A * x[k] + B * u[k] (k=0..7)
      * Quadratic cost evaluation
      * Terminal costate initialization: lambda[8] = P * e[8]
      * Backward costate recursion: lambda[k] = A^T * lambda[k+1] + Q * e[k] (k=7..0)
      * Gradient computation: grad_u[k] = B^T * lambda[k+1] + R * u[k] + R_delta * DeltaU[k]
      * Projected gradient descent update u[k] = u[k] - alpha * grad_u[k] & physical saturation clamping
  - [ITERATION 2 (Fine Convergence Step)]:
      * Re-forward state prediction with updated u[k] trajectory (k=0..7)
      * Re-evaluate quadratic stage costs
      * Terminal costate update: lambda[8] = P * e[8]
      * Second backward costate recursion: lambda[k] = A^T * lambda[k+1] + Q * e[k] (k=7..0)
      * Second gradient update: grad_u[k] & fine PGD step
  - Real-time actuator commitment from u[0] with hardware slew rate limits.
"""

def generate_phase4_mpc() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) WITH 2 UNROLLED PGD ITERATIONS")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("(* Set Horizon N=8 Reference Trajectories x_ref based on Active Recipe Setpoints *)")
    
    # Setup reference trajectory for all 8 states across horizon 0..8
    for k in range(0, 9):
        lines.append(f"(* Horizon Step {k} Reference Vector *)")
        lines.append(f"rMPC_X_Ref_{k}_1 := rRecipeTargetDiameter_mm;        (* Target Diameter: 300.0 mm *)")
        lines.append(f"rMPC_X_Ref_{k}_2 := rRecipeTargetPullSpeed_mm_h;     (* Baseline Pull Speed: 85.0 mm/h *)")
        lines.append(f"rMPC_X_Ref_{k}_3 := 6.85;                             (* Equilibrium Meniscus Height: 6.85 mm *)")
        lines.append(f"rMPC_X_Ref_{k}_4 := 1424.0;                           (* Target Bulk Melt Temp: 1424.0 C *)")
        lines.append(f"rMPC_X_Ref_{k}_5 := 32.5;                             (* Target Interface Gradient Gs: 32.5 K/mm *)")
        lines.append(f"rMPC_X_Ref_{k}_6 := 0.0;                              (* Target Interface Level Deviation: 0.0 mm *)")
        lines.append(f"rMPC_X_Ref_{k}_7 := rRecipeTargetOxygen_ppma;         (* Target Oxygen Content: 18.0 ppma *)")
        lines.append(f"rMPC_X_Ref_{k}_8 := 0.85;                             (* Target Magnetic Damping Factor *)")
        lines.append("")

    # Horizon initial state assignment
    lines.append("(* Horizon Initial State Step 0 Initialized from Cyber-Physical Observer Estimates *)")
    for s in range(1, 9):
        lines.append(f"rMPC_X_0_{s} := rX_Hat_{s};")
    lines.append("")

    # =========================================================================
    # ITERATION 1: COARSE OPTIMIZATION
    # =========================================================================
    lines.append("(* ========================================================================= *)")
    lines.append("(* MPC PGD ITERATION 1: COARSE TRAJECTORY OPTIMIZATION                       *)")
    lines.append("(* ========================================================================= *)")
    
    # 1. Forward Prediction: x[k+1] = A * x[k] + B * u[k] for k = 0..7
    lines.append("(* Step 4.1.1: Forward State Trajectory Prediction (Iteration 1) *)")
    for k in range(0, 8):
        lines.append(f"(* --- Horizon Forward Prediction Step k = {k} -> {k+1} --- *)")
        for s in range(1, 9):
            lines.append(f"rMPC_X_{k+1}_{s} :=")
            for c in range(1, 9):
                prefix = "    " if c == 1 else "  + "
                lines.append(f"{prefix}(rA_{s}_{c} * rMPC_X_{k}_{c})")
            for u in range(1, 5):
                lines.append(f"  + (rB_{s}_{u} * rMPC_U_{k}_{u})")
            lines[-1] = lines[-1] + ";"
        lines.append("")

    # 2. Quadratic Cost Evaluation (Iteration 1)
    lines.append("(* Step 4.1.2: Quadratic Cost Function Evaluation (Iteration 1) *)")
    lines.append("rMPC_StateCost := 0.0;")
    lines.append("rMPC_InputCost := 0.0;")
    for k in range(0, 8):
        lines.append(f"(* Step {k} Stage Tracking Cost *)")
        for s in range(1, 9):
            lines.append(f"rMPC_StateCost := rMPC_StateCost + (rMPC_Q_Diag_{s} * (rMPC_X_{k}_{s} - rMPC_X_Ref_{k}_{s}) * (rMPC_X_{k}_{s} - rMPC_X_Ref_{k}_{s}));")
        lines.append(f"(* Step {k} Actuator Effort Cost *)")
        for u in range(1, 5):
            lines.append(f"rMPC_InputCost := rMPC_InputCost + (rMPC_R_Diag_{u} * rMPC_U_{k}_{u} * rMPC_U_{k}_{u});")
            if k == 0:
                lines.append(f"rMPC_DeltaU_{k}_{u} := rMPC_U_{k}_{u} - rU_Prev_{u};")
            else:
                lines.append(f"rMPC_DeltaU_{k}_{u} := rMPC_U_{k}_{u} - rMPC_U_{k-1}_{u};")
            lines.append(f"rMPC_InputCost := rMPC_InputCost + (rMPC_RDelta_Diag_{u} * rMPC_DeltaU_{k}_{u} * rMPC_DeltaU_{k}_{u});")
        lines.append("")
        
    for s in range(1, 9):
        lines.append(f"rMPC_StateCost := rMPC_StateCost + (rMPC_P_Diag_{s} * (rMPC_X_8_{s} - rMPC_X_Ref_8_{s}) * (rMPC_X_8_{s} - rMPC_X_Ref_8_{s}));")
    lines.append("rMPC_TotalCost := rMPC_StateCost + rMPC_InputCost;")
    lines.append("")

    # 3. Terminal Costate Boundary Condition: lambda[8] = P * (x[8] - x_ref[8])
    lines.append("(* Step 4.1.3: Terminal Costate Boundary Condition (Iteration 1) *)")
    for s in range(1, 9):
        lines.append(f"rMPC_Lambda_8_{s} := rMPC_P_Diag_{s} * (rMPC_X_8_{s} - rMPC_X_Ref_8_{s});")
    lines.append("")

    # 4. Backward Adjoint Costate Recursion: lambda[k] = A^T * lambda[k+1] + Q * (x[k] - x_ref[k]) for k = 7..0
    lines.append("(* Step 4.1.4: Backward Adjoint Costate Recursion (Iteration 1) *)")
    for k in range(7, -1, -1):
        lines.append(f"(* --- Horizon Backward Costate Step k = {k} --- *)")
        for s in range(1, 9):
            lines.append(f"rMPC_Lambda_{k}_{s} :=")
            for r in range(1, 9):
                prefix = "    " if r == 1 else "  + "
                lines.append(f"{prefix}(rA_{r}_{s} * rMPC_Lambda_{k+1}_{r})")
            lines.append(f"  + (rMPC_Q_Diag_{s} * (rMPC_X_{k}_{s} - rMPC_X_Ref_{k}_{s}));")
        lines.append("")

    # 5. Projected Gradient Descent Updates (Iteration 1)
    lines.append("(* Step 4.1.5: PGD Gradient Updates & Clamping (Iteration 1) *)")
    for k in range(0, 8):
        lines.append(f"(* Control Gradient & Step k = {k} *)")
        for u in range(1, 5):
            lines.append(f"rMPC_Grad_{k}_{u} :=")
            for r in range(1, 9):
                prefix = "    " if r == 1 else "  + "
                lines.append(f"{prefix}(rB_{r}_{u} * rMPC_Lambda_{k+1}_{r})")
            lines.append(f"  + (rMPC_R_Diag_{u} * rMPC_U_{k}_{u})")
            lines.append(f"  + (rMPC_RDelta_Diag_{u} * rMPC_DeltaU_{k}_{u});")
            lines.append(f"rMPC_U_{k}_{u} := rMPC_U_{k}_{u} - (rMPC_AlphaPGD * rMPC_Grad_{k}_{u});")
            lines.append("")

        lines.append(f"IF rMPC_U_{k}_1 < 0.0 THEN rMPC_U_{k}_1 := 0.0; ELSIF rMPC_U_{k}_1 > 1500.0 THEN rMPC_U_{k}_1 := 1500.0; END_IF;")
        lines.append(f"IF rMPC_U_{k}_2 < 0.0 THEN rMPC_U_{k}_2 := 0.0; ELSIF rMPC_U_{k}_2 > 500.0 THEN rMPC_U_{k}_2 := 500.0; END_IF;")
        lines.append(f"IF rMPC_U_{k}_3 < 0.0 THEN rMPC_U_{k}_3 := 0.0; ELSIF rMPC_U_{k}_3 > 200.0 THEN rMPC_U_{k}_3 := 200.0; END_IF;")
        lines.append(f"IF rMPC_U_{k}_4 < 0.0 THEN rMPC_U_{k}_4 := 0.0; ELSIF rMPC_U_{k}_4 > 800.0 THEN rMPC_U_{k}_4 := 800.0; END_IF;")
        lines.append("")

    # =========================================================================
    # ITERATION 2: FINE CONVERGENCE STEP
    # =========================================================================
    lines.append("(* ========================================================================= *)")
    lines.append("(* MPC PGD ITERATION 2: FINE RESOLUTION CONVERGENCE RECURSION                *)")
    lines.append("(* ========================================================================= *)")
    
    # 1. Re-Forward Prediction
    lines.append("(* Step 4.2.1: Re-Forward State Trajectory Prediction (Iteration 2) *)")
    for k in range(0, 8):
        lines.append(f"(* --- Horizon Re-Forward Prediction Step k = {k} -> {k+1} --- *)")
        for s in range(1, 9):
            lines.append(f"rMPC_X_{k+1}_{s} :=")
            for c in range(1, 9):
                prefix = "    " if c == 1 else "  + "
                lines.append(f"{prefix}(rA_{s}_{c} * rMPC_X_{k}_{c})")
            for u in range(1, 5):
                lines.append(f"  + (rB_{s}_{u} * rMPC_U_{k}_{u})")
            lines[-1] = lines[-1] + ";"
        lines.append("")

    # 2. Re-Costate Boundary Condition
    lines.append("(* Step 4.2.2: Terminal Costate Re-Evaluation (Iteration 2) *)")
    for s in range(1, 9):
        lines.append(f"rMPC_Lambda_8_{s} := rMPC_P_Diag_{s} * (rMPC_X_8_{s} - rMPC_X_Ref_8_{s});")
    lines.append("")

    # 3. Second Backward Adjoint Costate Recursion
    lines.append("(* Step 4.2.3: Second Backward Adjoint Costate Recursion (Iteration 2) *)")
    for k in range(7, -1, -1):
        lines.append(f"(* --- Horizon Re-Backward Costate Step k = {k} --- *)")
        for s in range(1, 9):
            lines.append(f"rMPC_Lambda_{k}_{s} :=")
            for r in range(1, 9):
                prefix = "    " if r == 1 else "  + "
                lines.append(f"{prefix}(rA_{r}_{s} * rMPC_Lambda_{k+1}_{r})")
            lines.append(f"  + (rMPC_Q_Diag_{s} * (rMPC_X_{k}_{s} - rMPC_X_Ref_{k}_{s}));")
        lines.append("")

    # 4. Second Gradient Update & Clamping
    lines.append("(* Step 4.2.4: Second Fine Gradient Updates & Clamping (Iteration 2) *)")
    for k in range(0, 8):
        lines.append(f"(* Re-Calculated Control Gradient & Fine Step k = {k} *)")
        for u in range(1, 5):
            lines.append(f"rMPC_Grad_{k}_{u} :=")
            for r in range(1, 9):
                prefix = "    " if r == 1 else "  + "
                lines.append(f"{prefix}(rB_{r}_{u} * rMPC_Lambda_{k+1}_{r})")
            lines.append(f"  + (rMPC_R_Diag_{u} * rMPC_U_{k}_{u})")
            lines.append(f"  + (rMPC_RDelta_Diag_{u} * rMPC_DeltaU_{k}_{u});")
            lines.append(f"rMPC_U_{k}_{u} := rMPC_U_{k}_{u} - ((rMPC_AlphaPGD * 0.5) * rMPC_Grad_{k}_{u});")
            lines.append("")

        lines.append(f"IF rMPC_U_{k}_1 < 0.0 THEN rMPC_U_{k}_1 := 0.0; ELSIF rMPC_U_{k}_1 > 1500.0 THEN rMPC_U_{k}_1 := 1500.0; END_IF;")
        lines.append(f"IF rMPC_U_{k}_2 < 0.0 THEN rMPC_U_{k}_2 := 0.0; ELSIF rMPC_U_{k}_2 > 500.0 THEN rMPC_U_{k}_2 := 500.0; END_IF;")
        lines.append(f"IF rMPC_U_{k}_3 < 0.0 THEN rMPC_U_{k}_3 := 0.0; ELSIF rMPC_U_{k}_3 > 200.0 THEN rMPC_U_{k}_3 := 200.0; END_IF;")
        lines.append(f"IF rMPC_U_{k}_4 < 0.0 THEN rMPC_U_{k}_4 := 0.0; ELSIF rMPC_U_{k}_4 > 800.0 THEN rMPC_U_{k}_4 := 800.0; END_IF;")
        lines.append("")

    # =========================================================================
    # ACTUATOR DISPATCH
    # =========================================================================
    lines.append("(* ========================================================================= *)")
    lines.append("(* Step 4.3: RECEDING-HORIZON ACTUATOR COMMITMENT (u[0] -> ACTUATORS)        *)")
    lines.append("(* ========================================================================= *)")
    lines.append("rTempCalcVar1 := rMPC_U_0_1 - rU_Prev_1;")
    lines.append("IF rTempCalcVar1 > 0.50 THEN")
    lines.append("    rHeaterPowerSetpoint_kW := rU_Prev_1 + 0.50;")
    lines.append("ELSIF rTempCalcVar1 < -0.50 THEN")
    lines.append("    rHeaterPowerSetpoint_kW := rU_Prev_1 - 0.50;")
    lines.append("ELSE")
    lines.append("    rHeaterPowerSetpoint_kW := rMPC_U_0_1;")
    lines.append("END_IF;")
    lines.append("rU_Prev_1 := rHeaterPowerSetpoint_kW;")
    lines.append("")

    lines.append("rTempCalcVar2 := rMPC_U_0_2 - rU_Prev_2;")
    lines.append("IF rTempCalcVar2 > 0.15 THEN")
    lines.append("    rSeedLiftVelocityCmd_mm_h := rU_Prev_2 + 0.15;")
    lines.append("ELSIF rTempCalcVar2 < -0.15 THEN")
    lines.append("    rSeedLiftVelocityCmd_mm_h := rU_Prev_2 - 0.15;")
    lines.append("ELSE")
    lines.append("    rSeedLiftVelocityCmd_mm_h := rMPC_U_0_2;")
    lines.append("END_IF;")
    lines.append("rU_Prev_2 := rSeedLiftVelocityCmd_mm_h;")
    lines.append("")

    lines.append("rCrucibleLiftVelocityCmd_mm_h := rMPC_U_0_3;")
    lines.append("rU_Prev_3 := rCrucibleLiftVelocityCmd_mm_h;")
    lines.append("")

    lines.append("rCuspUpperCoilCurrentCmd_A := rMPC_U_0_4;")
    lines.append("rCuspLowerCoilCurrentCmd_A := rMPC_U_0_4;")
    lines.append("rU_Prev_4 := rMPC_U_0_4;")
    lines.append("")

    lines.append("IF rHeaterPowerSetpoint_kW > 10.0 THEN")
    lines.append("    rTempCalcVar1 := rHeaterPowerSetpoint_kW / 1500.0;")
    lines.append("    IF rTempCalcVar1 > 1.0 THEN rTempCalcVar1 := 1.0; END_IF;")
    lines.append("    rHeaterPWM_DutyCycle_pct := rTempCalcVar1 * 100.0;")
    lines.append("    rHeaterThyristorFiringAngle_deg := (1.0 - rTempCalcVar1) * 90.0;")
    lines.append("ELSE")
    lines.append("    rHeaterPWM_DutyCycle_pct := 0.0;")
    lines.append("    rHeaterThyristorFiringAngle_deg := 180.0;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase4_mpc()
    print(f"Generated Phase 4 MPC: {len(code):,} characters, {len(code.splitlines())} lines.")
