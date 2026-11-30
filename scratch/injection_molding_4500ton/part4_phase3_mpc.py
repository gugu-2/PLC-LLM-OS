# scratch/injection_molding_4500ton/part4_phase3_mpc.py
"""
Part 4: Phase 3 — Receding-Horizon Model Predictive Control (MPC) Optimization
Domain: Plastics & Polymer Processing (Automotive Structural Component Molding)
"""

def generate_part4():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION WITH UNROLLED PGD")
    a(" * ====================================================================================================================")
    a(" * Control Objectives:")
    a(" *   1. Precise Tracking of Multi-Segment Injection Velocity Profiles (Stage 1 -> Stage 2 -> Stage 3)")
    a(" *   2. Dynamic Cavity Pressure Peak Damping to Prevent Tool Flash and Mold Parting Line Breathing")
    a(" *   3. Actuator Slew Rate Limitation: Screw Acceleration Clamped to <= 12.0 [m/s2] (12,000 [mm/s2])")
    a(" *   4. Quadratic State Tracking Penalty Q (8x8), Control Action Penalty R (4x4), Terminal Cost P (8x8)")
    a(" *   5. Unrolled N=8 Prediction Horizon with Backward Adjoint Costate Recursion (lambda_k)")
    a(" *   6. Projected Gradient Descent (PGD) with Physical Hydraulic Valve Saturation Clamping")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    # Section 3.1: Reference Trajectory Generation based on Active PackML State
    a("(* Section 3.1: Dynamic Reference Trajectory Generation *)")
    a("IF iPackML_State = 5 (* PACKML_EXEC_STAGE5_HIGH_VELOCITY_INJECT *) THEN")
    a("    (* Stage-Dependent Screw Velocity Reference Profile *)")
    a("    IF rState_x1 > rRecipe_InjectionSwitchPosition1_mm THEN")
    a("        rState_x2_ref := rRecipe_InjectionSpeed_Stage1_mms; (* High speed fill [mm/s] *)")
    a("    ELSIF rState_x1 > rRecipe_InjectionSwitchPosition2_mm THEN")
    a("        rState_x2_ref := rRecipe_InjectionSpeed_Stage2_mms; (* Intermediate speed fill [mm/s] *)")
    a("    ELSE")
    a("        rState_x2_ref := rRecipe_InjectionSpeed_Stage3_mms; (* Deceleration pre-VP fill [mm/s] *)")
    a("    END_IF;")
    a("    rState_x1_ref := rRecipe_VP_Switchover_Position_mm;")
    a("    rState_x3_ref := 165.0; (* Nominal injection hydraulic head pressure [bar] *)")
    a("    rState_x4_ref := 1150.0; (* Target melt pressure at nozzle tip [bar] *)")
    a("    rState_x5_ref := 850.0; (* Target runner manifold pressure [bar] *)")
    a("    rState_x6_ref := rRecipe_VP_Switchover_CavityPressure_bar; (* In-mold cavity switchover target [bar] *)")
    a("    rState_x7_ref := 235.0; (* Target bulk melt temperature [deg C] *)")
    a("    rState_x8_ref := 0.020; (* Toggle locked angle [rad] *)")
    a("ELSIF iPackML_State = 7 (* PACKML_EXEC_STAGE7_MULTI_STAGE_PACKING *) THEN")
    a("    rState_x2_ref := 2.5; (* Creep velocity during pack/hold [mm/s] *)")
    a("    rState_x1_ref := 12.0; (* Cushion target [mm] *)")
    a("    IF rPackML_HoldingTimer_s < rRecipe_HoldTime_Stage1_s THEN")
    a("        rState_x3_ref := rRecipe_HoldPressure_Stage1_bar * 0.18; (* Hydraulic pressure setpoint [bar] *)")
    a("        rState_x6_ref := rRecipe_HoldPressure_Stage1_bar; (* Cavity holding pressure 1 [bar] *)")
    a("    ELSIF rPackML_HoldingTimer_s < (rRecipe_HoldTime_Stage1_s + rRecipe_HoldTime_Stage2_s) THEN")
    a("        rState_x3_ref := rRecipe_HoldPressure_Stage2_bar * 0.18; (* Hydraulic pressure setpoint [bar] *)")
    a("        rState_x6_ref := rRecipe_HoldPressure_Stage2_bar; (* Cavity holding pressure 2 [bar] *)")
    a("    ELSE")
    a("        rState_x3_ref := rRecipe_HoldPressure_Stage3_bar * 0.18; (* Hydraulic pressure setpoint [bar] *)")
    a("        rState_x6_ref := rRecipe_HoldPressure_Stage3_bar; (* Cavity holding pressure 3 [bar] *)")
    a("    END_IF;")
    a("    rState_x4_ref := rState_x6_ref * 1.25;")
    a("    rState_x5_ref := rState_x6_ref * 1.10;")
    a("    rState_x7_ref := 230.0;")
    a("    rState_x8_ref := 0.020;")
    a("ELSE")
    a("    (* Standby / Dosing / Open References *)")
    a("    rState_x1_ref := rRecipe_Dosing_TargetPosition_mm;")
    a("    rState_x2_ref := 0.0;")
    a("    rState_x3_ref := rRecipe_Dosing_Backpressure_bar;")
    a("    rState_x4_ref := 120.0;")
    a("    rState_x5_ref := 50.0;")
    a("    rState_x6_ref := 0.0;")
    a("    rState_x7_ref := 230.0;")
    a("    rState_x8_ref := 0.020;")
    a("END_IF;")
    a("")

    # Section 3.2: Weight Matrix Configurations
    a("(* Section 3.2: Configure MPC Quadratic Penalty Weights *)")
    a("rMPC_Weight_Q_1 := 2.50;  (* Screw position error penalty *)")
    a("rMPC_Weight_Q_2 := 12.00; (* Screw velocity tracking error penalty *)")
    a("rMPC_Weight_Q_3 := 0.85;  (* Hydraulic pressure penalty *)")
    a("rMPC_Weight_Q_4 := 0.45;  (* Melt pressure penalty *)")
    a("rMPC_Weight_Q_5 := 0.35;  (* Runner pressure penalty *)")
    a("rMPC_Weight_Q_6 := 8.50;  (* In-mold cavity pressure peak damping penalty *)")
    a("rMPC_Weight_Q_7 := 0.15;  (* Melt temperature penalty *)")
    a("rMPC_Weight_Q_8 := 5.00;  (* Toggle clamp angle stability penalty *)")
    a("")
    a("rMPC_Weight_R_1 := 1.20;  (* Proportional flow valve effort penalty *)")
    a("rMPC_Weight_R_2 := 0.75;  (* Proportional pressure valve effort penalty *)")
    a("rMPC_Weight_R_3 := 0.10;  (* Extruder motor torque penalty *)")
    a("rMPC_Weight_R_4 := 1.50;  (* Toggle clamp valve effort penalty *)")
    a("")
    for s in range(1, 9):
        a(f"rMPC_Weight_P_{s} := rMPC_Weight_Q_{s} * 3.5; (* Terminal state penalty P[{s}] *)")
    a("")

    # Section 3.3: Horizon k=0 Initialization
    a("(* Section 3.3: Seed MPC Horizon Trajectory k=0 with Current State Estimates *)")
    for s in range(1, 9):
        a(f"rMPC_Traj_x{s}_k0 := rState_x{s};")
    for u in range(1, 5):
        a(f"rMPC_Traj_u{u}_k0 := rControl_u{u};")
    a("")

    # Section 3.4: Unrolled Forward State Propagation k=0..7
    a("(* Section 3.4: Unrolled Forward State Propagation across Horizon N=8 *)")
    for k in range(0, 8):
        a(f"(* Forward Prediction Step k={k} -> k={k+1} *)")
        for u in range(1, 5):
            if k > 0:
                a(f"rMPC_Traj_u{u}_k{k} := rMPC_Traj_u{u}_k0; (* Warm-start prior control action *)")
        for r in range(1, 9):
            terms_A = " + ".join([f"(rMatrix_A_{r}_{c} * rMPC_Traj_x{c}_k{k})" for c in range(1, 9)])
            terms_B = " + ".join([f"(rMatrix_B_{r}_{c} * rMPC_Traj_u{c}_k{k})" for c in range(1, 5)])
            a(f"rMPC_Traj_x{r}_k{k+1} := {terms_A} + {terms_B};")
        a("")

    # Section 3.5: Terminal Adjoint Costates k=8
    a("(* Section 3.5: Backward Adjoint Costate Terminal Boundary Evaluation at k=8 *)")
    for s in range(1, 9):
        a(f"rMPC_Costate_lambda{s}_k8 := rMPC_Weight_P_{s} * (rMPC_Traj_x{s}_k8 - rState_x{s}_ref);")
    a("")

    # Section 3.6: Backward Costate Recursion k=7..0
    a("(* Section 3.6: Backward Adjoint Costate Recursion (lambda_k = Q*(x_k - x_ref) + A^T * lambda_k+1) *)")
    for k in range(7, -1, -1):
        a(f"(* Backward Costate Recursion Step k={k} *)")
        for r in range(1, 9):
            # A^T * lambda: sum over rows of A where r is the column of A
            terms_AT = " + ".join([f"(rMatrix_A_{row}_{r} * rMPC_Costate_lambda{row}_k{k+1})" for row in range(1, 9)])
            a(f"rMPC_Costate_lambda{r}_k{k} := (rMPC_Weight_Q_{r} * (rMPC_Traj_x{r}_k{k} - rState_x{r}_ref)) + ({terms_AT});")
        a("")

    # Section 3.7: Control Gradient Calculation & Projected Gradient Descent Update
    a("(* Section 3.7: Compute Control Functional Gradients grad_u = R * u + B^T * lambda_1 *)")
    for u in range(1, 5):
        terms_BT = " + ".join([f"(rMatrix_B_{row}_{u} * rMPC_Costate_lambda{row}_k1)" for row in range(1, 9)])
        a(f"rControl_u{u}_grad := (rMPC_Weight_R_{u} * rMPC_Traj_u{u}_k0) + ({terms_BT});")
    a("")

    # Projected Gradient Descent step
    a("(* Apply Projected Gradient Descent Step: u_opt = u - alpha_pgd * grad_u *)")
    a("rMath_Temp1 := 0.0125; (* PGD learning rate alpha [-] *)")
    for u in range(1, 5):
        a(f"rControl_u{u} := rControl_u{u} - (rMath_Temp1 * rControl_u{u}_grad);")
    a("")

    # Section 3.8: Physical Actuator Clamping & Slew Rate Acceleration Limits
    a("(* Section 3.8: Physical Actuator Saturation & Acceleration Slew Rate Limiting *)")
    a("(* Actuator 1: Injection Proportional Servovalve Spool Position [0 - 100 %] *)")
    a("IF rControl_u1 > 100.0 THEN rControl_u1 := 100.0; ELSIF rControl_u1 < 0.0 THEN rControl_u1 := 0.0; END_IF;")
    a("")
    a("(* Slew Rate Clamping on Injection Velocity to Enforce Screw Acceleration <= 12.0 m/s2 *)")
    a("(* Maximum allowed velocity change per 2.0 ms scan: DeltaV_max = 12,000 mm/s2 * 0.002 s = 24.0 mm/s *)")
    a("(* Proportional valve 100% spool = 180 mm/s -> 1% spool = 1.8 mm/s *)")
    a("(* Maximum allowable spool position change per scan cycle = 24.0 / 1.8 = 13.33 % *)")
    a("rMath_Temp2 := 13.33; (* Max spool slew per scan [%] *)")
    a("IF (rControl_u1 - rControl_u1_prev) > rMath_Temp2 THEN")
    a("    rControl_u1 := rControl_u1_prev + rMath_Temp2;")
    a("ELSIF (rControl_u1_prev - rControl_u1) > rMath_Temp2 THEN")
    a("    rControl_u1 := rControl_u1_prev - rMath_Temp2;")
    a("END_IF;")
    a("rControl_u1_prev := rControl_u1;")
    a("")
    a("(* Actuator 2: Injection Proportional Pressure Relief Valve [10 - 225 bar] *)")
    a("IF rControl_u2 > 225.0 THEN rControl_u2 := 225.0; ELSIF rControl_u2 < 10.0 THEN rControl_u2 := 10.0; END_IF;")
    a("rMath_Temp3 := 25.0; (* Max pressure slew rate per scan [bar] *)")
    a("IF (rControl_u2 - rControl_u2_prev) > rMath_Temp3 THEN")
    a("    rControl_u2 := rControl_u2_prev + rMath_Temp3;")
    a("ELSIF (rControl_u2_prev - rControl_u2) > rMath_Temp3 THEN")
    a("    rControl_u2 := rControl_u2_prev - rMath_Temp3;")
    a("END_IF;")
    a("rControl_u2_prev := rControl_u2;")
    a("")
    a("(* Actuator 3: Extruder Screw Drive Motor Torque Setpoint [0 - 8,500 Nm] *)")
    a("IF rControl_u3 > 8500.0 THEN rControl_u3 := 8500.0; ELSIF rControl_u3 < 0.0 THEN rControl_u3 := 0.0; END_IF;")
    a("rControl_u3_prev := rControl_u3;")
    a("")
    a("(* Actuator 4: Clamping Proportional Valve Command [0 - 100 %] *)")
    a("IF rControl_u4 > 100.0 THEN rControl_u4 := 100.0; ELSIF rControl_u4 < 0.0 THEN rControl_u4 := 0.0; END_IF;")
    a("rControl_u4_prev := rControl_u4;")
    a("")

    # Map control signals to outputs when in auto injection/pack
    a("(* Assign MPC Optimized Control Actions to Machine Actuator Outputs *)")
    a("IF (iPackML_State = 5) OR (iPackML_State = 7) THEN")
    a("    rValve_Injection_FlowCommand_pct := rControl_u1;")
    a("    rValve_Injection_PressureCommand_bar := rControl_u2;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p4 = generate_part4()
    print(f"Part 4 generated successfully! Length: {len(p4)} characters, {p4.count('\n')} lines.")
