"""
scratch/semicon_cmp/cmp_p4_mpc.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC N=8) with Unrolled PGD.
Unrolls:
  - Weight matrix initializations: Q (State penalty), R (Actuator effort), P (Terminal cost), R_Delta (Slew penalty)
  - Horizon N=8 reference trajectory calculation for 8 states across 9 steps (0..8)
  - Horizon Step 0 initialization from cyber-physical state observer
  - [FULL UNROLLED PGD OPTIMIZATION]:
      * Forward state propagation: x[k+1] = A * x[k] + B * u[k] (k=0..7, 1024 scalar terms)
      * Error calculation: e[k] = x[k] - x_ref[k] (k=0..8)
      * Quadratic stage costs & terminal cost calculation
      * Terminal costate initialization: lambda[8] = P * e[8]
      * Backward adjoint costate recursion: lambda[k] = A^T * lambda[k+1] + Q * e[k] (k=7..0, 1024 scalar terms)
      * Control gradient evaluation: grad_u[k] = B^T * lambda[k+1] + R * u[k] + R_Delta * DeltaU[k] (k=0..7, 1536 scalar terms)
      * Projected gradient update & multi-zone pressure saturation clamping
  - Actuator commitment from u[0] with hardware slew rate limiting and safety clamping.
"""

def generate_phase4_mpc() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS")
    lines.append("  PREDICTIVE MULTI-ZONE MEMBRANE PRESSURE PROFILE FOR UNIFORM WAFER PLANARIZATION")
    lines.append("  HORIZON: N = 8 PREDICTION STEPS (Ts = 10 ms, Horizon Window = 80 ms)")
    lines.append("  OPTIMIZATION ALGORITHM: FULL UNROLLED PROJECTED GRADIENT DESCENT (PGD)")
    lines.append("  COST FUNCTION: J = SUM_k [ e[k]^T * Q * e[k] + u[k]^T * R * u[k] + Delta_u[k]^T * R_d * Delta_u[k] ] + e[8]^T * P * e[8]")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("")
    
    # 1. Weight Matrix Initialization
    lines.append("(* Step 3.1: Initialize MPC Quadratic Weight Matrices Q, R, P, R_Delta *)")
    lines.append("IF NOT bMatrixCoefficientsLoaded THEN")
    
    # State weight matrix Q (8x8 diagonal / coupled)
    # High penalty on thickness tracking (Zones 1..5)
    for r in range(1, 9):
        for c in range(1, 9):
            if r == c:
                if r <= 5:
                    lines.append(f"    rMPC_Q_{r}_{c} := 125.0000; (* Zone {r} film thickness tracking weight *)")
                elif r == 6:
                    lines.append(f"    rMPC_Q_{r}_{c} := 15.5000;  (* Pad surface temperature penalty *)")
                elif r == 7:
                    lines.append(f"    rMPC_Q_{r}_{c} := 8.2500;   (* Slurry boundary layer penalty *)")
                else:
                    lines.append(f"    rMPC_Q_{r}_{c} := 45.0000;  (* Pad glaze / pore clogging penalty *)")
            elif abs(r - c) == 1 and r <= 5 and c <= 5:
                # Inter-zone non-uniformity coupling penalty (WIWNU reduction)
                lines.append(f"    rMPC_Q_{r}_{c} := -25.0000; (* Adjacent zone WIWNU coupling penalty *)")
            else:
                lines.append(f"    rMPC_Q_{r}_{c} := 0.0000;")
    lines.append("")
    
    # Control effort weight matrix R (8x8)
    for r in range(1, 9):
        for c in range(1, 9):
            if r == c:
                if r <= 5:
                    lines.append(f"    rMPC_R_{r}_{c} := 0.8500;   (* Zone {r} pressure actuator effort *)")
                elif r == 6:
                    lines.append(f"    rMPC_R_{r}_{c} := 0.6500;   (* Retaining ring actuator effort *)")
                elif r == 7:
                    lines.append(f"    rMPC_R_{r}_{c} := 0.0250;   (* Slurry pump flow effort *)")
                else:
                    lines.append(f"    rMPC_R_{r}_{c} := 0.1500;   (* Conditioner downforce effort *)")
            else:
                lines.append(f"    rMPC_R_{r}_{c} := 0.0000;")
    lines.append("")
    
    # Terminal cost matrix P (8x8)
    for r in range(1, 9):
        for c in range(1, 9):
            if r == c:
                if r <= 5:
                    lines.append(f"    rMPC_P_{r}_{c} := 350.0000; (* Terminal thickness accuracy weight *)")
                elif r == 6:
                    lines.append(f"    rMPC_P_{r}_{c} := 25.0000;  (* Terminal pad temperature penalty *)")
                elif r == 7:
                    lines.append(f"    rMPC_P_{r}_{c} := 12.0000;  (* Terminal slurry boundary film *)")
                else:
                    lines.append(f"    rMPC_P_{r}_{c} := 60.0000;  (* Terminal pad glaze penalty *)")
            elif abs(r - c) == 1 and r <= 5 and c <= 5:
                lines.append(f"    rMPC_P_{r}_{c} := -65.0000; (* Terminal WIWNU uniformity coupling *)")
            else:
                lines.append(f"    rMPC_P_{r}_{c} := 0.0000;")
    lines.append("")
    
    # Slew rate penalty matrix R_Delta (8x8)
    for r in range(1, 9):
        for c in range(1, 9):
            if r == c:
                if r <= 5:
                    lines.append(f"    rMPC_R_Delta_{r}_{c} := 2.5000; (* Pressure slew rate penalty *)")
                elif r == 6:
                    lines.append(f"    rMPC_R_Delta_{r}_{c} := 1.8500; (* Retaining ring slew rate penalty *)")
                elif r == 7:
                    lines.append(f"    rMPC_R_Delta_{r}_{c} := 0.0500; (* Slurry pump slew penalty *)")
                else:
                    lines.append(f"    rMPC_R_Delta_{r}_{c} := 0.7500; (* Conditioner force slew penalty *)")
            else:
                lines.append(f"    rMPC_R_Delta_{r}_{c} := 0.0000;")
    lines.append("")
    lines.append("END_IF;")
    lines.append("")
    
    # Step sizes
    lines.append("(* Step 3.2: PGD Step Size *)")
    lines.append("rMPC_Alpha_Step1 := 0.0042; (* PGD gradient step size *)")
    lines.append("")
    
    # Reference Trajectory Setup across Horizon 0..8
    lines.append("(* Step 3.3: Set Horizon N=8 Reference Trajectories x_ref *)")
    for k in range(0, 9):
        lines.append(f"(* Horizon Step {k} Reference Vector *)")
        decay_factor = 1.0 - (k * 0.015)
        for z in range(1, 6):
            lines.append(f"rMPC_X_Ref_{k}_{z} := rRecipeTargetFilmThickness_nm + (rX_Hat_{z} - rRecipeTargetFilmThickness_nm) * {decay_factor:.4f};")
        lines.append(f"rMPC_X_Ref_{k}_6 := 38.0; (* Target pad operating temperature [deg C] *)")
        lines.append(f"rMPC_X_Ref_{k}_7 := 14.5; (* Target slurry boundary lubrication film [um] *)")
        lines.append(f"rMPC_X_Ref_{k}_8 := 0.12; (* Target pad glaze / micro-roughness index *)")
        lines.append("")
        
    # Initial State Assignment for Horizon Step 0
    lines.append("(* Step 3.4: Horizon Step 0 State Vector Initialized from Cyber-Physical Observer *)")
    for s in range(1, 9):
        lines.append(f"rMPC_X_0_{s} := rX_Hat_{s};")
    lines.append("")
    
    # Initialize control trajectory u[k] from current commands
    lines.append("(* Initialize Baseline Control Trajectory across Horizon *)")
    for k in range(0, 8):
        lines.append(f"rMPC_U_{k}_1 := rZone1PressureCmd_kPa;")
        lines.append(f"rMPC_U_{k}_2 := rZone2PressureCmd_kPa;")
        lines.append(f"rMPC_U_{k}_3 := rZone3PressureCmd_kPa;")
        lines.append(f"rMPC_U_{k}_4 := rZone4PressureCmd_kPa;")
        lines.append(f"rMPC_U_{k}_5 := rZone5PressureCmd_kPa;")
        lines.append(f"rMPC_U_{k}_6 := rRetainingRingPressureCmd_kPa;")
        lines.append(f"rMPC_U_{k}_7 := rSlurryFlowCmdA_mL_min;")
        lines.append(f"rMPC_U_{k}_8 := rConditionerDownforceCmd_N;")
    lines.append("")
    
    # FULL UNROLLED PGD ITERATION
    lines.append("(* ========================================================================= *)")
    lines.append("(* MPC PGD ITERATION 1: UNROLLED TRAJECTORY OPTIMIZATION                     *)")
    lines.append("(* ========================================================================= *)")
    
    # 1. Forward State Prediction: x[k+1] = A * x[k] + B * u[k] for k=0..7
    lines.append("(* Step 3.5.1: Forward State Trajectory Prediction *)")
    for k in range(0, 8):
        lines.append(f"(* Propagate State Step {k} -> Step {k+1} *)")
        for r in range(1, 9):
            terms_a = " + ".join([f"rA_{r}_{c} * rMPC_X_{k}_{c}" for c in range(1, 9)])
            terms_b = " + ".join([f"rB_{r}_{c} * rMPC_U_{k}_{c}" for c in range(1, 9)])
            lines.append(f"rMPC_X_{k+1}_{r} := ({terms_a})")
            lines.append(f"                   + ({terms_b});")
        lines.append("")
        
    # 2. Tracking Error Vector: e[k] = x[k] - x_ref[k] for k=0..8
    lines.append("(* Step 3.5.2: Tracking Error Trajectory Evaluation *)")
    for k in range(0, 9):
        for s in range(1, 9):
            lines.append(f"rMPC_E_{k}_{s} := rMPC_X_{k}_{s} - rMPC_X_Ref_{k}_{s};")
    lines.append("")
    
    # 3. Control Slew Rate Evaluation: DeltaU[k] = u[k] - u[k-1] (k=0..7)
    lines.append("(* Step 3.5.3: Actuator Slew Rate Evaluation *)")
    for s in range(1, 9):
        lines.append(f"rMPC_DeltaU_0_{s} := rMPC_U_0_{s} - rU_Ctrl_{s};")
    for k in range(1, 8):
        for s in range(1, 9):
            lines.append(f"rMPC_DeltaU_{k}_{s} := rMPC_U_{k}_{s} - rMPC_U_{k-1}_{s};")
    lines.append("")
    
    # 4. Quadratic Stage Costs Evaluation
    lines.append("(* Step 3.5.4: Quadratic Stage Costs Evaluation *)")
    for k in range(0, 8):
        terms_q = " + ".join([f"rMPC_E_{k}_{r} * rMPC_Q_{r}_{r} * rMPC_E_{k}_{r}" for r in range(1, 9)])
        terms_r = " + ".join([f"rMPC_U_{k}_{r} * rMPC_R_{r}_{r} * rMPC_U_{k}_{r}" for r in range(1, 9)])
        terms_rd = " + ".join([f"rMPC_DeltaU_{k}_{r} * rMPC_R_Delta_{r}_{r} * rMPC_DeltaU_{k}_{r}" for r in range(1, 9)])
        lines.append(f"rMPC_StageCost_{k} := ({terms_q}) + ({terms_r}) + ({terms_rd});")
    terms_p = " + ".join([f"rMPC_E_8_{r} * rMPC_P_{r}_{r} * rMPC_E_8_{r}" for r in range(1, 9)])
    lines.append(f"rMPC_TerminalCost := ({terms_p});")
    lines.append(f"rMPC_TotalCost_Iter1 := rMPC_StageCost_0 + rMPC_StageCost_1 + rMPC_StageCost_2 + rMPC_StageCost_3")
    lines.append(f"                       + rMPC_StageCost_4 + rMPC_StageCost_5 + rMPC_StageCost_6 + rMPC_StageCost_7 + rMPC_TerminalCost;")
    lines.append("")
    
    # 5. Terminal Costate Initialization: lambda[8] = P * e[8]
    lines.append("(* Step 3.5.5: Terminal Costate Adjoint Vector lambda[8] = P * e[8] *)")
    for r in range(1, 9):
        terms = " + ".join([f"rMPC_P_{r}_{c} * rMPC_E_8_{c}" for c in range(1, 9)])
        lines.append(f"rMPC_Lambda_8_{r} := {terms};")
    lines.append("")
    
    # 6. Backward Costate Adjoint Recursion: lambda[k] = A^T * lambda[k+1] + Q * e[k] (k=7..0)
    lines.append("(* Step 3.5.6: Backward Adjoint Costate Recursion lambda[k] = A^T * lambda[k+1] + Q * e[k] *)")
    for k in range(7, -1, -1):
        lines.append(f"(* Backward Costate Step {k} *)")
        for r in range(1, 9):
            terms_at = " + ".join([f"rA_{c}_{r} * rMPC_Lambda_{k+1}_{c}" for c in range(1, 9)])
            terms_q = " + ".join([f"rMPC_Q_{r}_{c} * rMPC_E_{k}_{c}" for c in range(1, 9)])
            lines.append(f"rMPC_Lambda_{k}_{r} := ({terms_at}) + ({terms_q});")
        lines.append("")
        
    # 7. Control Gradient Evaluation: grad_u[k] = B^T * lambda[k+1] + R * u[k] + R_Delta * DeltaU[k]
    lines.append("(* Step 3.5.7: Control Hamiltonian Gradient Evaluation *)")
    for k in range(0, 8):
        lines.append(f"(* Gradient Step {k} *)")
        for r in range(1, 9):
            terms_bt = " + ".join([f"rB_{c}_{r} * rMPC_Lambda_{k+1}_{c}" for c in range(1, 9)])
            terms_r = " + ".join([f"rMPC_R_{r}_{c} * rMPC_U_{k}_{c}" for c in range(1, 9)])
            terms_rd = " + ".join([f"rMPC_R_Delta_{r}_{c} * rMPC_DeltaU_{k}_{c}" for c in range(1, 9)])
            lines.append(f"rMPC_GradU_{k}_{r} := ({terms_bt}) + ({terms_r}) + ({terms_rd});")
        lines.append("")
        
    # 8. Projected Gradient Descent Update & Saturation Clamping
    lines.append("(* Step 3.5.8: Projected Gradient Update & Physical Saturation Clamping *)")
    for k in range(0, 8):
        lines.append(f"(* PGD Step {k} Update *)")
        for s in range(1, 9):
            lines.append(f"rMPC_U_{k}_{s} := rMPC_U_{k}_{s} - (rMPC_Alpha_Step1 * rMPC_GradU_{k}_{s});")
            if s <= 5:
                lines.append(f"IF rMPC_U_{k}_{s} < 0.0 THEN rMPC_U_{k}_{s} := 0.0; ELSIF rMPC_U_{k}_{s} > 60.0 THEN rMPC_U_{k}_{s} := 60.0; END_IF;")
            elif s == 6:
                lines.append(f"IF rMPC_U_{k}_{s} < 0.0 THEN rMPC_U_{k}_{s} := 0.0; ELSIF rMPC_U_{k}_{s} > 70.0 THEN rMPC_U_{k}_{s} := 70.0; END_IF;")
            elif s == 7:
                lines.append(f"IF rMPC_U_{k}_{s} < 50.0 THEN rMPC_U_{k}_{s} := 50.0; ELSIF rMPC_U_{k}_{s} > 400.0 THEN rMPC_U_{k}_{s} := 400.0; END_IF;")
            else:
                lines.append(f"IF rMPC_U_{k}_{s} < 5.0 THEN rMPC_U_{k}_{s} := 5.0; ELSIF rMPC_U_{k}_{s} > 80.0 THEN rMPC_U_{k}_{s} := 80.0; END_IF;")
        lines.append("")

    # Real-Time Actuator Commitment from u[0] with Hardware Slew-Rate Limiting
    lines.append("(* ========================================================================= *)")
    lines.append("(* STEP 3.9: REAL-TIME ACTUATOR COMMITMENT FROM u[0] WITH HARDWARE SLEW RATE LIMITS *)")
    lines.append("(* ========================================================================= *)")
    lines.append("(* Only commit active MPC controls when in PRODUCING / EXECUTE state *)")
    lines.append("IF iPackML_CurrentState = 5 (* PRODUCING *) THEN")
    
    # Slew limit on membrane zone pressures
    for z in range(1, 6):
        lines.append(f"    IF (rMPC_U_0_{z} - rZone{z}PressureCmd_kPa) > 2.0 THEN")
        lines.append(f"        rZone{z}PressureCmd_kPa := rZone{z}PressureCmd_kPa + 2.0;")
        lines.append(f"    ELSIF (rMPC_U_0_{z} - rZone{z}PressureCmd_kPa) < -2.0 THEN")
        lines.append(f"        rZone{z}PressureCmd_kPa := rZone{z}PressureCmd_kPa - 2.0;")
        lines.append(f"    ELSE")
        lines.append(f"        rZone{z}PressureCmd_kPa := rMPC_U_0_{z};")
        lines.append(f"    END_IF;")
        
    # Retaining ring slew limit
    lines.append("    IF (rMPC_U_0_6 - rRetainingRingPressureCmd_kPa) > 2.5 THEN")
    lines.append("        rRetainingRingPressureCmd_kPa := rRetainingRingPressureCmd_kPa + 2.5;")
    lines.append("    ELSIF (rMPC_U_0_6 - rRetainingRingPressureCmd_kPa) < -2.5 THEN")
    lines.append("        rRetainingRingPressureCmd_kPa := rRetainingRingPressureCmd_kPa - 2.5;")
    lines.append("    ELSE")
    lines.append("        rRetainingRingPressureCmd_kPa := rMPC_U_0_6;")
    lines.append("    END_IF;")
    
    # Slurry flow slew limit
    lines.append("    IF (rMPC_U_0_7 - rSlurryFlowCmdA_mL_min) > 10.0 THEN")
    lines.append("        rSlurryFlowCmdA_mL_min := rSlurryFlowCmdA_mL_min + 10.0;")
    lines.append("    ELSIF (rMPC_U_0_7 - rSlurryFlowCmdA_mL_min) < -10.0 THEN")
    lines.append("        rSlurryFlowCmdA_mL_min := rSlurryFlowCmdA_mL_min - 10.0;")
    lines.append("    ELSE")
    lines.append("        rSlurryFlowCmdA_mL_min := rMPC_U_0_7;")
    lines.append("    END_IF;")
    
    # Conditioner downforce slew limit
    lines.append("    IF (rMPC_U_0_8 - rConditionerDownforceCmd_N) > 3.0 THEN")
    lines.append("        rConditionerDownforceCmd_N := rConditionerDownforceCmd_N + 3.0;")
    lines.append("    ELSIF (rMPC_U_0_8 - rConditionerDownforceCmd_N) < -3.0 THEN")
    lines.append("        rConditionerDownforceCmd_N := rConditionerDownforceCmd_N - 3.0;")
    lines.append("    ELSE")
    lines.append("        rConditionerDownforceCmd_N := rMPC_U_0_8;")
    lines.append("    END_IF;")
    
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase4_mpc()
    print(f"Generated Phase 4 MPC: {len(content):,} characters, {len(content.splitlines()):,} lines")
