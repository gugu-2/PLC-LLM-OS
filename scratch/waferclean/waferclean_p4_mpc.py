"""
scratch/waferclean/waferclean_p4_mpc.py
Generates Phase 4: Receding-Horizon Model Predictive Control (MPC N=8) with Unrolled PGD.
Horizon N=8, State Dimension nx=8, Control Dimension nu=6.
Fully unrolled without loops:
  - Reference Trajectory Parameterization (k=0..8, s=1..8)
  - Horizon Initial State Assignment (k=0, s=1..8)
  - Projected Gradient Descent (PGD) Trajectory Optimization:
      * Forward State Prediction (k=0..7, s=1..8): x[k+1] = A*x[k] + B*u[k]
      * Terminal Costate Initialization (s=1..8): lambda[8] = P*(x[8] - x_ref[8])
      * Backward Adjoint Costate Recursion (k=7..0, s=1..8): lambda[k] = A^T * lambda[k+1] + Q*(x[k] - x_ref[k])
      * Control Gradient Evaluation (k=0..7, m=1..6): grad_u[k] = B^T * lambda[k+1] + R*u[k]
      * Projected Gradient Descent Update (k=0..7, m=1..6): u[k] = clip(u[k] - alpha * grad_u[k])
  - Actuator Commitment from u[0] with Hardware Slew Rate Limiters
"""

def generate_phase4_mpc(num_iterations: int = 1) -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC N=8) WITH UNROLLED PGD OPTIMIZATION")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("(*")
    lines.append("  Horizon Length: N = 8 discrete steps | State Dimension: n_x = 8 | Control Dimension: n_u = 6")
    lines.append("  Cost Functional: J = 0.5 * sum_{k=0}^{7} [ (x_k - x_ref)'*Q*(x_k - x_ref) + u_k'*R*u_k ]")
    lines.append("                       + 0.5 * (x_8 - x_ref)'*P*(x_8 - x_ref)")
    lines.append("  Backward Adjoint Costate Recursion: lambda_k = A^T * lambda_{k+1} + Q * (x_k - x_ref)")
    lines.append("  Control Gradient: grad_{u_k}(J) = B^T * lambda_{k+1} + R * u_k")
    lines.append("  Projection Operator: Bounds clamping on physical actuator limits and slew rates.")
    lines.append("*)")
    lines.append("")
    
    # -------------------------------------------------------------------------
    # Step 4.1: Reference Trajectory Setup across Horizon N=8
    # -------------------------------------------------------------------------
    lines.append("(* Step 4.1: Parameterize Horizon Reference Trajectories x_ref[k, 1..8] based on Active Sub-Phase *)")
    for k in range(0, 9):
        lines.append(f"(* Horizon Step {k} Reference Vector *)")
        lines.append(f"IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Particle Strip *)")
        lines.append(f"    rMPC_X_Ref_{k}_1 := 45.0;                             (* Liquid film thickness: 45.0 um *)")
        lines.append(f"    rMPC_X_Ref_{k}_2 := 0.35;                             (* Radial flow velocity: 0.35 m/s *)")
        lines.append(f"    rMPC_X_Ref_{k}_3 := rRecipe_SC1_ChemicalTemp_degC;    (* Wafer surface temp: 65.0 C *)")
        lines.append(f"    rMPC_X_Ref_{k}_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)")
        lines.append(f"    rMPC_X_Ref_{k}_5 := 0.0;                              (* Native oxide etch: 0.0 nm *)")
        lines.append(f"    rMPC_X_Ref_{k}_6 := 0.17;                             (* Acoustic energy density: 0.17 W/cm2 *)")
        lines.append(f"    rMPC_X_Ref_{k}_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)")
        lines.append(f"    rMPC_X_Ref_{k}_8 := 0.0;                              (* Marangoni force: 0.0 mN *)")
        lines.append(f"ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)")
        lines.append(f"    rMPC_X_Ref_{k}_1 := 52.0;                             (* Liquid film thickness: 52.0 um *)")
        lines.append(f"    rMPC_X_Ref_{k}_2 := 0.28;                             (* Radial flow velocity: 0.28 m/s *)")
        lines.append(f"    rMPC_X_Ref_{k}_3 := 23.0;                             (* Wafer surface temp: 23.0 C *)")
        lines.append(f"    rMPC_X_Ref_{k}_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)")
        lines.append(f"    rMPC_X_Ref_{k}_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Target oxide etch: 2.50 nm *)")
        lines.append(f"    rMPC_X_Ref_{k}_6 := 0.0;                              (* Acoustic energy density: 0.0 W/cm2 *)")
        lines.append(f"    rMPC_X_Ref_{k}_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)")
        lines.append(f"    rMPC_X_Ref_{k}_8 := 0.0;                              (* Marangoni force: 0.0 mN *)")
        lines.append(f"ELSIF nSubPhase_Current = 10 THEN (* N2/IPA Marangoni Drying *)")
        lines.append(f"    rMPC_X_Ref_{k}_1 := 5.0;                              (* Ultra-thin boundary layer: 5.0 um *)")
        lines.append(f"    rMPC_X_Ref_{k}_2 := 0.12;                             (* Radial flow velocity: 0.12 m/s *)")
        lines.append(f"    rMPC_X_Ref_{k}_3 := 24.5;                             (* Wafer surface temp: 24.5 C *)")
        lines.append(f"    rMPC_X_Ref_{k}_4 := 0.0;                              (* Dissolved ozone: 0.0 ppm *)")
        lines.append(f"    rMPC_X_Ref_{k}_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)")
        lines.append(f"    rMPC_X_Ref_{k}_6 := 0.0;                              (* Acoustic energy: 0.0 W/cm2 *)")
        lines.append(f"    rMPC_X_Ref_{k}_7 := 4.2;                              (* Target IPA gradient: 4.2 %/mm *)")
        lines.append(f"    rMPC_X_Ref_{k}_8 := 18.5;                             (* Target Marangoni meniscus pull: 18.5 mN *)")
        lines.append(f"ELSE (* Default Cascade Rinse / Passivation *)")
        lines.append(f"    rMPC_X_Ref_{k}_1 := 65.0;                             (* Baseline UPW film thickness: 65.0 um *)")
        lines.append(f"    rMPC_X_Ref_{k}_2 := 0.45;                             (* Radial flow velocity: 0.45 m/s *)")
        lines.append(f"    rMPC_X_Ref_{k}_3 := 22.0;                             (* Baseline rinse temp: 22.0 C *)")
        lines.append(f"    rMPC_X_Ref_{k}_4 := rRecipe_DIO3_Concentration_ppm;   (* Passivation ozone: 25.0 ppm *)")
        lines.append(f"    rMPC_X_Ref_{k}_5 := rRecipe_DHF_TargetEtchDepth_nm;   (* Retained oxide etch: 2.50 nm *)")
        lines.append(f"    rMPC_X_Ref_{k}_6 := 0.05;                             (* Gentle acoustic rinse energy: 0.05 W/cm2 *)")
        lines.append(f"    rMPC_X_Ref_{k}_7 := 0.0;                              (* IPA gradient: 0.0 %/mm *)")
        lines.append(f"    rMPC_X_Ref_{k}_8 := 0.0;                              (* Marangoni force: 0.0 mN *)")
        lines.append(f"END_IF;")
        lines.append("")
    
    # Step 4.2: Horizon Initial State Step 0 Initialized from Cyber-Physical Observer
    lines.append("(* Step 4.2: Horizon Step 0 Initial State Initialization from Observer *)")
    for s in range(1, 9):
        lines.append(f"rMPC_X_0_{s} := rX_Hat_{s};")
    lines.append("")
    
    # Helper to generate one full PGD iteration
    def generate_iteration(iter_num: int, step_size: float):
        it_lines = []
        it_lines.append(f"(* ========================================================================= *)")
        it_lines.append(f"(* MPC PGD ITERATION {iter_num}: TRAJECTORY OPTIMIZATION (Step Size alpha = {step_size}) *)")
        it_lines.append(f"(* ========================================================================= *)")
        it_lines.append("")
        
        # 1. Forward State Prediction: x[k+1] = A * x[k] + B * u[k] for k = 0..7
        it_lines.append(f"(* Step 4.{iter_num}.1: Forward State Trajectory Propagation (k=0..7) *)")
        for k in range(0, 8):
            it_lines.append(f"(* Forward Propagation from Step {k} to Step {k+1} *)")
            for s in range(1, 9):
                terms_a = [f"(rMat_A_{s}_{j} * rMPC_X_{k}_{j})" for j in range(1, 9)]
                terms_b = [f"(rMat_B_{s}_{m} * rMPC_U_{k}_{m})" for m in range(1, 7)]
                full_rhs = " +\n        ".join(terms_a) + " +\n        " + " +\n        ".join(terms_b)
                it_lines.append(f"rMPC_X_{k+1}_{s} :=\n        {full_rhs};")
            it_lines.append("")
        
        # 2. Terminal Costate Evaluation at Horizon Step 8: lambda[8] = P * (x[8] - x_ref[8])
        it_lines.append(f"(* Step 4.{iter_num}.2: Terminal Costate Initialization at Step 8: lambda[8] = P * e[8] *)")
        for s in range(1, 9):
            terms_p = [f"(rMPC_P_{s}_{j} * (rMPC_X_8_{j} - rMPC_X_Ref_8_{j}))" for j in range(1, 9)]
            full_rhs = " +\n        ".join(terms_p)
            it_lines.append(f"rMPC_Lambda_8_{s} :=\n        {full_rhs};")
        it_lines.append("")
        
        # 3. Backward Adjoint Costate Recursion for k = 7 down to 0: lambda[k] = A^T * lambda[k+1] + Q * (x[k] - x_ref[k])
        it_lines.append(f"(* Step 4.{iter_num}.3: Backward Adjoint Costate Recursion (k=7 down to 0) *)")
        for k in range(7, -1, -1):
            it_lines.append(f"(* Costate at Horizon Step {k} from Adjoint at Step {k+1} *)")
            for s in range(1, 9):
                terms_at = [f"(rMat_A_{j}_{s} * rMPC_Lambda_{k+1}_{j})" for j in range(1, 9)]
                terms_q = [f"(rMPC_Q_{s}_{j} * (rMPC_X_{k}_{j} - rMPC_X_Ref_{k}_{j}))" for j in range(1, 9)]
                full_rhs = " +\n        ".join(terms_at) + " +\n        " + " +\n        ".join(terms_q)
                it_lines.append(f"rMPC_Lambda_{k}_{s} :=\n        {full_rhs};")
            it_lines.append("")
        
        # 4. Control Gradient Evaluation: grad_u[k] = B^T * lambda[k+1] + R * u[k] for k = 0..7
        it_lines.append(f"(* Step 4.{iter_num}.4: Control Trajectory Gradient Computation (k=0..7) *)")
        for k in range(0, 8):
            it_lines.append(f"(* Gradient Vector at Horizon Step {k} *)")
            for m in range(1, 7):
                terms_bt = [f"(rMat_B_{j}_{m} * rMPC_Lambda_{k+1}_{j})" for j in range(1, 9)]
                terms_r = [f"(rMPC_R_{m}_{c} * rMPC_U_{k}_{c})" for c in range(1, 7)]
                full_rhs = " +\n        ".join(terms_bt) + " +\n        " + " +\n        ".join(terms_r)
                it_lines.append(f"rMPC_GradU_{k}_{m} :=\n        {full_rhs};")
            it_lines.append("")
        
        # 5. Projected Gradient Descent Update & Physical Clamping: u[k] = clip(u[k] - alpha * grad_u[k])
        it_lines.append(f"(* Step 4.{iter_num}.5: Projected Gradient Descent Update with Physical Clamping (k=0..7) *)")
        clamp_limits = {
            1: (0.0, 4500.0, "Spindle Speed [rpm]"),
            2: (0.0, 250.0, "Megasonic RF Power [W]"),
            3: (0.0, 2500.0, "Chemical Dispense Flow [ml/min]"),
            4: (0.0, 160.0, "Arm Radial Position [mm]"),
            5: (0.0, 30.0, "IPA Vapor Mass Flow [slm]"),
            6: (-25.0, 0.0, "Chamber Exhaust Differential [mbar]")
        }
        for k in range(0, 8):
            it_lines.append(f"(* Update Control Inputs at Horizon Step {k} *)")
            for m in range(1, 7):
                min_v, max_v, desc = clamp_limits[m]
                it_lines.append(f"rMPC_U_{k}_{m} := rMPC_U_{k}_{m} - ({step_size} * rMPC_GradU_{k}_{m}); (* {desc} *)")
                it_lines.append(f"IF rMPC_U_{k}_{m} < {min_v:.1f} THEN")
                it_lines.append(f"    rMPC_U_{k}_{m} := {min_v:.1f};")
                it_lines.append(f"ELSIF rMPC_U_{k}_{m} > {max_v:.1f} THEN")
                it_lines.append(f"    rMPC_U_{k}_{m} := {max_v:.1f};")
                it_lines.append(f"END_IF;")
            it_lines.append("")
            
        return it_lines

    # Generate Iterations
    lines.extend(generate_iteration(iter_num=1, step_size=0.0150))
    if num_iterations > 1:
        lines.extend(generate_iteration(iter_num=2, step_size=0.0050))
    
    # -------------------------------------------------------------------------
    # Step 4.3: Real-Time Actuator Commitment from u[0] with Slew Rate Limiting
    # -------------------------------------------------------------------------
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  Step 4.3: REAL-TIME ACTUATOR COMMITMENT FROM u[0] WITH HARDWARE SLEW RATE LIMITING")
    lines.append("=========================================================================================")
    lines.append("*)")
    for m in range(1, 7):
        lines.append(f"rControl_u_opt_{m} := rMPC_U_0_{m};")
    lines.append("")
    
    lines.append("(* 1. Spindle Rotational Speed Setpoint with Acceleration/Deceleration Clamping *)")
    lines.append("IF (rControl_u_opt_1 - rChuck_Speed_Setpoint_rpm) > (rRecipe_ChuckAccel_rpm_s * rScanDeltaT) THEN")
    lines.append("    rChuck_Speed_Setpoint_rpm := rChuck_Speed_Setpoint_rpm + (rRecipe_ChuckAccel_rpm_s * rScanDeltaT);")
    lines.append("ELSIF (rChuck_Speed_Setpoint_rpm - rControl_u_opt_1) > (rRecipe_ChuckDecel_rpm_s * rScanDeltaT) THEN")
    lines.append("    rChuck_Speed_Setpoint_rpm := rChuck_Speed_Setpoint_rpm - (rRecipe_ChuckDecel_rpm_s * rScanDeltaT);")
    lines.append("ELSE")
    lines.append("    rChuck_Speed_Setpoint_rpm := rControl_u_opt_1;")
    lines.append("END_IF;")
    lines.append("(* Spindle motor torque command proportional to acceleration and viscous hydrodynamic drag *)")
    lines.append("rChuck_MotorTorque_Cmd_Nm := ((rChuck_Speed_Setpoint_rpm - rFiltered_ChuckSpeed) * 0.0085) + (rEstimated_LiquidFilmThickness * 0.00015);")
    lines.append("")
    
    lines.append("(* 2. Megasonic RF Forward Power Setpoint Clamping: Max 150.0 W/s slew rate *)")
    lines.append("IF (rControl_u_opt_2 - rMegasonic_RF_Power_Command_W) > (150.0 * rScanDeltaT) THEN")
    lines.append("    rMegasonic_RF_Power_Command_W := rMegasonic_RF_Power_Command_W + (150.0 * rScanDeltaT);")
    lines.append("ELSIF (rMegasonic_RF_Power_Command_W - rControl_u_opt_2) > (200.0 * rScanDeltaT) THEN")
    lines.append("    rMegasonic_RF_Power_Command_W := rMegasonic_RF_Power_Command_W - (200.0 * rScanDeltaT);")
    lines.append("ELSE")
    lines.append("    rMegasonic_RF_Power_Command_W := rControl_u_opt_2;")
    lines.append("END_IF;")
    lines.append("bMegasonic_RF_EnableCommand := (rMegasonic_RF_Power_Command_W > 2.0);")
    lines.append("rMegasonic_RF_Frequency_Cmd := rRecipe_MegasonicFreq_MHz;")
    lines.append("")
    
    lines.append("(* 3. Chemical Proportional Flow Control Valve Assignment *)")
    lines.append("IF nSubPhase_Current = 3 THEN (* SC1 Megasonic Clean *)")
    lines.append("    rChemical_SC1_ControlValve_pct := (rControl_u_opt_3 / 2500.0) * 100.0;")
    lines.append("    rChemical_DHF_ControlValve_pct := 0.0;")
    lines.append("    rChemical_UPW_ControlValve_pct := 0.0;")
    lines.append("    rChemical_DIO3_ControlValve_pct := 0.0;")
    lines.append("ELSIF nSubPhase_Current = 5 THEN (* DHF Native Oxide Etch *)")
    lines.append("    rChemical_SC1_ControlValve_pct := 0.0;")
    lines.append("    rChemical_DHF_ControlValve_pct := (rControl_u_opt_3 / 2000.0) * 100.0;")
    lines.append("    rChemical_UPW_ControlValve_pct := 0.0;")
    lines.append("    rChemical_DIO3_ControlValve_pct := 0.0;")
    lines.append("ELSIF nSubPhase_Current = 7 THEN (* DIO3 Passivation *)")
    lines.append("    rChemical_SC1_ControlValve_pct := 0.0;")
    lines.append("    rChemical_DHF_ControlValve_pct := 0.0;")
    lines.append("    rChemical_UPW_ControlValve_pct := 0.0;")
    lines.append("    rChemical_DIO3_ControlValve_pct := (rControl_u_opt_3 / 2000.0) * 100.0;")
    lines.append("ELSE (* Cascade and Final Decontamination Rinse *)")
    lines.append("    rChemical_SC1_ControlValve_pct := 0.0;")
    lines.append("    rChemical_DHF_ControlValve_pct := 0.0;")
    lines.append("    rChemical_UPW_ControlValve_pct := (rControl_u_opt_3 / 2500.0) * 100.0;")
    lines.append("    rChemical_DIO3_ControlValve_pct := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    
    lines.append("(* 4. Chemical Dispense Swing Arm Radial Positioning *)")
    lines.append("IF nSubPhase_Current = 3 OR nSubPhase_Current = 7 THEN")
    lines.append("    rArm1_RadialPosition_Cmd_mm := rControl_u_opt_4;")
    lines.append("    rArm1_ScanningVelocity_Cmd := 15.0;")
    lines.append("    rArm2_RadialPosition_Cmd_mm := 0.0; (* Retracted home *)")
    lines.append("ELSIF nSubPhase_Current = 5 THEN")
    lines.append("    rArm1_RadialPosition_Cmd_mm := 0.0; (* Retracted home *)")
    lines.append("    rArm2_RadialPosition_Cmd_mm := rControl_u_opt_4;")
    lines.append("    rArm2_ScanningVelocity_Cmd := 12.0;")
    lines.append("ELSE")
    lines.append("    rArm1_RadialPosition_Cmd_mm := 0.0;")
    lines.append("    rArm2_RadialPosition_Cmd_mm := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    
    lines.append("(* 5. N2 / IPA Marangoni Drying Delivery Actuators *)")
    lines.append("IF nSubPhase_Current = 10 THEN")
    lines.append("    rIPA_Vapor_Valve_Command_pct := (rControl_u_opt_5 / 30.0) * 100.0;")
    lines.append("    rN2_Drying_Valve_Command_pct := (rRecipe_N2CurtainFlow_slm / 150.0) * 100.0;")
    lines.append("    rDryingArm_Position_Cmd_mm := 150.0 - (rPhaseProgress_pct * 1.50); (* Radial inward sweep *)")
    lines.append("    rDryingArm_Velocity_Cmd := 6.5;")
    lines.append("ELSE")
    lines.append("    rIPA_Vapor_Valve_Command_pct := 0.0;")
    lines.append("    rN2_Drying_Valve_Command_pct := 0.0;")
    lines.append("    rDryingArm_Position_Cmd_mm := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase4_mpc()
    print(f"Generated Phase 4 length: {len(code):,} chars, {len(code.splitlines()):,} lines")
