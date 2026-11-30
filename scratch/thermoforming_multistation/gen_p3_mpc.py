# scratch/thermoforming_multistation/gen_p3_mpc.py
"""
Part 3: Phase 3 — Receding-Horizon Model Predictive Control (MPC) Optimization
Asset: High-Speed Multi-Station Continuous Inline Thermoforming Packaging Machine
Block: FB_Plastics_Thermoforming_MultiStation_InlineTrim_ServoPlug
"""

def generate_part3():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION WITH UNROLLED PGD")
    a(" * ====================================================================================================================")
    a(" * Control Objectives & Formulation:")
    a(" *   1. Multivariable Optimal Regulation across Unrolled N=8 Prediction Horizon (Steps k=0 to k=7)")
    a(" *   2. Dynamic Reference Trajectory Tracking based on active PackML operational stage:")
    a(" *      - Sheet Core Forming Temperature (Target: 142.5 [deg C] +/- 3.5 [deg C])")
    a(" *      - Thermal Sag Deflection Suppression via Pre-Blow Cushion Compensation (< 28.0 [mm])")
    a(" *      - Dynamic Toggle Mold Clamping Lockup Force (Target: 720.0 [kN] with platen deceleration)")
    a(" *      - In-Mold Forming Air Dynamic Pressure Blast (Target: 6.20 [bar] with vacuum -0.92 [bar])")
    a(" *   3. Quadratic State Penalty Q (8x8 Diagonal), Control Action Penalty R (4x4 Diagonal), Terminal Cost P (8x8)")
    a(" *   4. Backward Adjoint Costate Recursion (lambda_k = Q*e_k + A^T * lambda_{k+1})")
    a(" *   5. Hamiltonian Gradient Evaluation (grad_u_k = R*u_k + B^T * lambda_{k+1})")
    a(" *   6. Projected Gradient Descent (PGD) with Physical Actuator Saturation Clamping")
    a(" *   7. Actuator Slew Rate Limiting (Rate-of-Change Bounds on Heating SSRs, Valves, Toggle Servo Drives)")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    # Section 3.1: Dynamic Reference Trajectory Generation based on PackML State
    a("(* Section 3.1: Dynamic Reference Trajectory Generation *)")
    a("IF iFSM_CurrentState = 1 (* STAGE 1: HEATER PRE-WARM SOFT START *) THEN")
    a("    rState_x1_ref := 85.0;  (* Soft-start bakeout core temp [deg C] *)")
    a("    rState_x2_ref := 90.0;  (* Top surface bakeout [deg C] *)")
    a("    rState_x3_ref := 85.0;  (* Bottom surface bakeout [deg C] *)")
    a("    rState_x4_ref := 2.0;   (* Negligible sag [mm] *)")
    a("    rState_x5_ref := 0.0;   (* Open mold [kN] *)")
    a("    rState_x6_ref := 0.0;   (* Retracted plug [mm] *)")
    a("    rState_x7_ref := 0.0;   (* Atmospheric cavity [bar] *)")
    a("    rState_x8_ref := rRecipe_SheetNominalThickness_mm; (* Unstretched caliper [mm] *)")
    a("ELSIF (iFSM_CurrentState = 2) OR (iFSM_CurrentState = 4) (* STAGE 2/4: HEATING & SOAKING *) THEN")
    a("    rState_x1_ref := rRecipe_TargetSheetCoreTemp_degC; (* Target forming core temp [deg C] *)")
    a("    rState_x2_ref := rRecipe_TargetSheetCoreTemp_degC + 5.0; (* Top radiant skin [deg C] *)")
    a("    rState_x3_ref := rRecipe_TargetSheetCoreTemp_degC + 2.0; (* Bottom radiant skin [deg C] *)")
    a("    rState_x4_ref := 12.0;  (* Allowable controlled thermal sag [mm] *)")
    a("    rState_x5_ref := 0.0;   (* Mold open [kN] *)")
    a("    rState_x6_ref := 0.0;   (* Retracted plug [mm] *)")
    a("    rState_x7_ref := 0.0;   (* Atmospheric cavity [bar] *)")
    a("    rState_x8_ref := rRecipe_SheetNominalThickness_mm;")
    a("ELSIF (iFSM_CurrentState = 6) OR (iFSM_CurrentState = 7) (* STAGE 6/7: MOLD CLAMPING CLOSE & LOCKUP *) THEN")
    a("    rState_x1_ref := rRecipe_TargetSheetCoreTemp_degC;")
    a("    rState_x2_ref := rRecipe_TargetSheetCoreTemp_degC;")
    a("    rState_x3_ref := rRecipe_TargetSheetCoreTemp_degC;")
    a("    rState_x4_ref := 8.0;")
    a("    rState_x5_ref := rRecipe_MoldClampTonnageTarget_kN; (* Target 720 kN clamping force [kN] *)")
    a("    rState_x6_ref := 0.0;")
    a("    rState_x7_ref := 0.0;")
    a("    rState_x8_ref := rRecipe_SheetNominalThickness_mm;")
    a("ELSIF iFSM_CurrentState = 8 (* STAGE 8: PRE-BLOW BILLOW AIR *) THEN")
    a("    rState_x1_ref := rRecipe_TargetSheetCoreTemp_degC;")
    a("    rState_x2_ref := rRecipe_TargetSheetCoreTemp_degC;")
    a("    rState_x3_ref := rRecipe_TargetSheetCoreTemp_degC;")
    a("    rState_x4_ref := -15.0; (* Upward billow dome expansion [mm] *)")
    a("    rState_x5_ref := rRecipe_MoldClampTonnageTarget_kN;")
    a("    rState_x6_ref := 10.0;  (* Plug entering dome [mm] *)")
    a("    rState_x7_ref := rRecipe_PreBlowAirPressure_bar; (* Pre-blow pressure [bar] *)")
    a("    rState_x8_ref := rRecipe_SheetNominalThickness_mm * 0.90;")
    a("ELSIF (iFSM_CurrentState = 9) OR (iFSM_CurrentState = 10) (* STAGE 9/10: SERVO PLUG DRAW & FORMING AIR *) THEN")
    a("    rState_x1_ref := rRecipe_TargetSheetCoreTemp_degC - 8.0; (* Cooling during stretch [deg C] *)")
    a("    rState_x2_ref := rRecipe_TargetSheetCoreTemp_degC - 12.0;")
    a("    rState_x3_ref := rRecipe_TargetSheetCoreTemp_degC - 12.0;")
    a("    rState_x4_ref := 0.0;")
    a("    rState_x5_ref := rRecipe_MoldClampTonnageTarget_kN;")
    a("    rState_x6_ref := rRecipe_PlugAssistDepthTarget_mm; (* Target deep draw plunge depth [mm] *)")
    a("    rState_x7_ref := rRecipe_FormingAirPressureTarget_bar; (* Full 6.2 bar forming assist [bar] *)")
    a("    rState_x8_ref := rRecipe_SheetNominalThickness_mm * 0.38; (* Formed tray target base thickness [mm] *)")
    a("ELSE")
    a("    (* Standby / Idle Reference Profiles *)")
    a("    rState_x1_ref := 110.0;")
    a("    rState_x2_ref := 115.0;")
    a("    rState_x3_ref := 110.0;")
    a("    rState_x4_ref := 5.0;")
    a("    rState_x5_ref := 0.0;")
    a("    rState_x6_ref := 0.0;")
    a("    rState_x7_ref := 0.0;")
    a("    rState_x8_ref := rRecipe_SheetNominalThickness_mm;")
    a("END_IF;")
    a("")

    # Section 3.2: Configure MPC Quadratic Penalty Weights
    a("(* Section 3.2: Configure MPC Quadratic Penalty Weight Matrices *)")
    a("rMPC_Weight_Q_1 := 4.50;  (* Sheet Core Temperature tracking error penalty *)")
    a("rMPC_Weight_Q_2 := 2.20;  (* Top Surface Temperature tracking error penalty *)")
    a("rMPC_Weight_Q_3 := 2.20;  (* Bottom Surface Temperature tracking error penalty *)")
    a("rMPC_Weight_Q_4 := 8.80;  (* Thermal Sheet Sag deviation penalty (anti-sag priority) *)")
    a("rMPC_Weight_Q_5 := 5.40;  (* Mold Clamp Tonnage lockup tracking penalty *)")
    a("rMPC_Weight_Q_6 := 3.60;  (* Servo Plug Penetration Depth motion error penalty *)")
    a("rMPC_Weight_Q_7 := 6.50;  (* Cavity Forming Air Pressure regulation penalty *)")
    a("rMPC_Weight_Q_8 := 10.00; (* Formed Container Base Wall Thickness deviation penalty *)")
    a("")
    a("rMPC_Weight_R_1 := 0.85;  (* Top Heater SSR Duty control effort penalty *)")
    a("rMPC_Weight_R_2 := 0.85;  (* Bottom Heater SSR Duty control effort penalty *)")
    a("rMPC_Weight_R_3 := 1.25;  (* Platen Toggle Servo Torque control effort penalty *)")
    a("rMPC_Weight_R_4 := 1.50;  (* Forming Air Proportional Valve Spool effort penalty *)")
    a("")
    for s in range(1, 9):
        a(f"rMPC_Weight_P_{s} := rMPC_Weight_Q_{s} * 3.80; (* Terminal cost weight P[{s}] *)")
    a("")

    # Section 3.3: Seed Horizon k=0
    a("(* Section 3.3: Seed MPC Prediction Horizon k=0 with Current State & Control Values *)")
    for s in range(1, 9):
        a(f"rMPC_Traj_x{s}_k0 := rState_x{s};")
    for u in range(1, 5):
        a(f"rMPC_Traj_u{u}_k0 := rControl_u{u};")
    a("")

    # Section 3.4: Unrolled Forward State Propagation across N=8 Horizon
    a("(* Section 3.4: Unrolled Forward State Propagation Across Prediction Horizon (k=0 to k=7) *)")
    for k in range(0, 8):
        a(f"(* Forward Simulation Step k={k} -> k={k+1} *)")
        # Default control persistence across horizon
        if k > 0:
            for u in range(1, 5):
                a(f"rMPC_Traj_u{u}_k{k} := rMPC_Traj_u{u}_k{k-1};")
        for r in range(1, 9):
            terms_a = " + ".join([f"(rMatrix_A_{r}_{c} * rMPC_Traj_x{c}_k{k})" for c in range(1, 9)])
            terms_b = " + ".join([f"(rMatrix_B_{r}_{c} * rMPC_Traj_u{c}_k{k})" for c in range(1, 5)])
            a(f"rMPC_Traj_x{r}_k{k+1} := ({terms_a}) + ({terms_b});")
        a("")

    # Section 3.5: Cumulative Objective Function Cost Evaluation
    a("(* Section 3.5: Cumulative Objective Function Cost Evaluation *)")
    a("rMPC_TotalCost := 0.0;")
    for k in range(0, 8):
        a(f"(* Stage Cost at Step k={k} *)")
        terms_q = " + ".join([f"(rMPC_Weight_Q_{s} * (rMPC_Traj_x{s}_k{k} - rState_x{s}_ref) * (rMPC_Traj_x{s}_k{k} - rState_x{s}_ref))" for s in range(1, 9)])
        terms_r = " + ".join([f"(rMPC_Weight_R_{u} * rMPC_Traj_u{u}_k{k} * rMPC_Traj_u{u}_k{k})" for u in range(1, 5)])
        a(f"rMPC_TotalCost := rMPC_TotalCost + ({terms_q}) + ({terms_r});")
    a("(* Terminal Cost at Horizon Boundary k=8 *)")
    terms_p = " + ".join([f"(rMPC_Weight_P_{s} * (rMPC_Traj_x{s}_k8 - rState_x{s}_ref) * (rMPC_Traj_x{s}_k8 - rState_x{s}_ref))" for s in range(1, 9)])
    a(f"rMPC_TotalCost := rMPC_TotalCost + ({terms_p});")
    a("")

    # Section 3.6: Backward Adjoint Costate Recursion (lambda_k)
    a("(* Section 3.6: Backward Adjoint Costate Recursion (lambda_k = Q*e_k + A^T * lambda_{k+1}) *)")
    a("(* Boundary Condition: Terminal Costate lambda_8 = P * (x_8 - x_ref) *)")
    for s in range(1, 9):
        a(f"rMPC_Lambda_x{s}_k8 := rMPC_Weight_P_{s} * (rMPC_Traj_x{s}_k8 - rState_x{s}_ref);")
    a("")

    for k in range(7, -1, -1):
        a(f"(* Adjoint Costate Backward Propagation Step k={k} *)")
        for s in range(1, 9):
            # A^T multiplication: rMatrix_A_{r}_{s} transposed
            terms_at = " + ".join([f"(rMatrix_A_{r}_{s} * rMPC_Lambda_x{r}_k{k+1})" for r in range(1, 9)])
            a(f"rMPC_Lambda_x{s}_k{k} := (rMPC_Weight_Q_{s} * (rMPC_Traj_x{s}_k{k} - rState_x{s}_ref)) + ({terms_at});")
        a("")

    # Section 3.7: Hamiltonian Gradient Evaluation
    a("(* Section 3.7: Hamiltonian Control Gradient Evaluation (grad_u_k = R*u_k + B^T * lambda_{k+1}) *)")
    for k in range(0, 8):
        a(f"(* Control Gradient at Horizon Step k={k} *)")
        for u in range(1, 5):
            terms_bt = " + ".join([f"(rMatrix_B_{r}_{u} * rMPC_Lambda_x{r}_k{k+1})" for r in range(1, 9)])
            a(f"rMPC_Grad_u{u}_k{k} := (rMPC_Weight_R_{u} * rMPC_Traj_u{u}_k{k}) + ({terms_bt});")
        a("")

    # Section 3.8: Projected Gradient Descent (PGD) Update & Actuator Saturation Clamping
    a("(* Section 3.8: Projected Gradient Descent (PGD) Control Optimization *)")
    for u in range(1, 5):
        a(f"rMPC_Traj_u{u}_k0 := rMPC_Traj_u{u}_k0 - (rMPC_LearningRate_alpha * rMPC_Grad_u{u}_k0);")
    a("")
    a("(* Physical Actuator Saturation Projection Clamping *)")
    a("IF rMPC_Traj_u1_k0 > 100.0 THEN rMPC_Traj_u1_k0 := 100.0; ELSIF rMPC_Traj_u1_k0 < 0.0 THEN rMPC_Traj_u1_k0 := 0.0; END_IF;")
    a("IF rMPC_Traj_u2_k0 > 100.0 THEN rMPC_Traj_u2_k0 := 100.0; ELSIF rMPC_Traj_u2_k0 < 0.0 THEN rMPC_Traj_u2_k0 := 0.0; END_IF;")
    a("IF rMPC_Traj_u3_k0 > 350.0 THEN rMPC_Traj_u3_k0 := 350.0; ELSIF rMPC_Traj_u3_k0 < -350.0 THEN rMPC_Traj_u3_k0 := -350.0; END_IF;")
    a("IF rMPC_Traj_u4_k0 > 100.0 THEN rMPC_Traj_u4_k0 := 100.0; ELSIF rMPC_Traj_u4_k0 < 0.0 THEN rMPC_Traj_u4_k0 := 0.0; END_IF;")
    a("")

    # Section 3.9: Actuator Slew Rate Limiting
    a("(* Section 3.9: Actuator Slew Rate Limiting & Output Command Commitment *)")
    a("(* Heater SSR Max Slew: 4.5% per cycle *)")
    a("IF (rMPC_Traj_u1_k0 - rControl_u1_prev) > 4.5 THEN")
    a("    rControl_u1 := rControl_u1_prev + 4.5;")
    a("ELSIF (rMPC_Traj_u1_k0 - rControl_u1_prev) < -4.5 THEN")
    a("    rControl_u1 := rControl_u1_prev - 4.5;")
    a("ELSE")
    a("    rControl_u1 := rMPC_Traj_u1_k0;")
    a("END_IF;")
    a("")
    a("IF (rMPC_Traj_u2_k0 - rControl_u2_prev) > 4.5 THEN")
    a("    rControl_u2 := rControl_u2_prev + 4.5;")
    a("ELSIF (rMPC_Traj_u2_k0 - rControl_u2_prev) < -4.5 THEN")
    a("    rControl_u2 := rControl_u2_prev - 4.5;")
    a("ELSE")
    a("    rControl_u2 := rMPC_Traj_u2_k0;")
    a("END_IF;")
    a("")
    a("(* Platen Toggle Servo Torque Max Slew: 35.0 Nm per cycle *)")
    a("IF (rMPC_Traj_u3_k0 - rControl_u3_prev) > 35.0 THEN")
    a("    rControl_u3 := rControl_u3_prev + 35.0;")
    a("ELSIF (rMPC_Traj_u3_k0 - rControl_u3_prev) < -35.0 THEN")
    a("    rControl_u3 := rControl_u3_prev - 35.0;")
    a("ELSE")
    a("    rControl_u3 := rMPC_Traj_u3_k0;")
    a("END_IF;")
    a("")
    a("(* Forming Air Valve Max Slew: 12.0% per cycle *)")
    a("IF (rMPC_Traj_u4_k0 - rControl_u4_prev) > 12.0 THEN")
    a("    rControl_u4 := rControl_u4_prev + 12.0;")
    a("ELSIF (rMPC_Traj_u4_k0 - rControl_u4_prev) < -12.0 THEN")
    a("    rControl_u4 := rControl_u4_prev - 12.0;")
    a("ELSE")
    a("    rControl_u4 := rMPC_Traj_u4_k0;")
    a("END_IF;")
    a("")
    a("(* Commit Previous Control Values for Next Cycle *)")
    a("rControl_u1_prev := rControl_u1;")
    a("rControl_u2_prev := rControl_u2;")
    a("rControl_u3_prev := rControl_u3;")
    a("rControl_u4_prev := rControl_u4;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part3()
    print(f"Generated Part 3: {len(s):,} characters, {s.count(chr(10))+1:,} lines")
