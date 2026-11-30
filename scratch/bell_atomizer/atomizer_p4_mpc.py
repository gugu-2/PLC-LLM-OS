"""
atomizer_p4_mpc.py — Receding-Horizon Model Predictive Control (MPC) Horizon N=8 (2-Iteration Unrolled PGD)
Generates Phase 3 code for:
- Reference Trajectory Mapping & Cost Weight Formulation
- Iteration 1:
  * Unrolled N=8 Forward State Trajectory Propagation (8 states x 8 steps = 64 state evaluations)
  * Unrolled N=8 Backward Adjoint Costate Recursion (lambda_k = Q*(x-xref) + A^T * lambda_k+1)
  * Unrolled N=8 Control Gradient Formulation (g_k = R*(u-uref) + B^T * lambda_k+1)
  * Intermediate Control Trajectory Update with Slew Rate & Saturation Bounds
- Iteration 2:
  * Re-Evaluated Unrolled N=8 Forward State Trajectory Propagation
  * Re-Evaluated Unrolled N=8 Backward Adjoint Costate Recursion
  * Final Control Gradient Formulation at Step k=0
  * Projected Gradient Descent (PGD) Final Actuator Commands with Anti-Spark Fast Rollback
"""

def generate_p4() -> str:
    lines = []
    lines.append("(*")
    lines.append("====================================================================================================")
    lines.append(" PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)")
    lines.append(" ARCHITECTURE: 2-ITERATION UNROLLED ADJOINT COSTATE DUAL-OPTIMIZER WITH PROJECTED GRADIENT DESCENT")
    lines.append(" OBJECTIVE FUNCTION:")
    lines.append("  J = 0.5 * sum_{k=0}^{7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + (u_k - u_ref)^T * R * (u_k - u_ref) ]")
    lines.append("    + 0.5 * (x_8 - x_ref)^T * P * (x_8 - x_ref)")
    lines.append(" SUBJECT TO:")
    lines.append("  x_{k+1} = A * x_k + B * u_k")
    lines.append("  u_{min} <= u_k <= u_{max}")
    lines.append("  |u_{k} - u_{k-1}| <= Delta_u_{max}")
    lines.append("====================================================================================================")
    lines.append("*)")
    lines.append("")

    # --- Section 3.1: Reference Trajectories and Nominal Actuator Baselines ---
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.1 TARGET STATE REFERENCE TRAJECTORIES & NOMINAL CONTROL BASELINES                               *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("rX_Ref_1 := rSet_TurbineSpeed_RPM;             (* Target Turbine Speed [rpm] *)")
    lines.append("rX_Ref_2 := rSet_CascadeVoltage_kV;            (* Target High Voltage [kV] *)")
    lines.append("rX_Ref_3 := rSet_SprayPatternWidth_mm;         (* Target Pattern Envelope Width [mm] *)")
    lines.append("rX_Ref_4 := 18.5;                              (* Target Droplet Sauter Mean Diameter d32 [um] *)")
    lines.append("rX_Ref_5 := 88.0;                              (* Target Electrostatic Transfer Efficiency [%] *)")
    lines.append("rX_Ref_6 := rSet_PaintFlowRate_mlpm;           (* Target Paint Mass Flow Rate [ml/min] *)")
    lines.append("rX_Ref_7 := 125.0;                             (* Target Annular Shroud Velocity [m/s] *)")
    lines.append("rX_Ref_8 := 15.0;                              (* Target Air Bearing Gas Film Clearance [um] *)")
    lines.append("")
    lines.append("(* Control Baselines derived from Inverted Nominal Equilibrium *)")
    lines.append("rU_Ref_1 := (rSet_TurbineSpeed_RPM / 70000.0) * 100.0;")
    lines.append("rU_Ref_2 := rSet_CascadeVoltage_kV;")
    lines.append("rU_Ref_3 := (rSet_InnerShapingAir_Nlpm / 400.0) * 100.0;")
    lines.append("rU_Ref_4 := (rSet_OuterShapingAir_Nlpm / 500.0) * 100.0;")
    lines.append("rU_Ref_5 := rSet_PaintFlowRate_mlpm / 2.40; (* Gear pump displacement: 2.40 ml/rev *)")
    lines.append("")

    # --- Section 3.2: Seed Horizon Step k=0 with Current State and Controls ---
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.2 INITIALIZE PREDICTION HORIZON k=0 WITH ESTIMATED PLANT STATES                                  *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        lines.append(f"rX_Pred_k0_{i} := rX_State_{i};")
    for m in range(1, 6):
        lines.append(f"rU_Pred_k0_{m} := rU_Ctrl_{m};")
    for k in range(1, 8):
        for m in range(1, 6):
            lines.append(f"rU_Pred_k{k}_{m} := rU_Ctrl_{m};")
    lines.append("")

    # =========================================================================
    # OPTIMIZATION ITERATION 1
    # =========================================================================
    lines.append("(* ================================================================================================= *)")
    lines.append("(* 3.3 MPC OPTIMIZATION ITERATION 1: UNROLLED FORWARD PROPAGATION & ADJOINT BACKWARD RECURSION       *)")
    lines.append("(* ================================================================================================= *)")
    for k in range(0, 8):
        lines.append(f"(* --- Iteration 1: Forward Step k={k} -> k={k+1} --- *)")
        for i in range(1, 9):
            terms = []
            for j in range(1, 9):
                terms.append(f"(rMatA_{i}{j} * rX_Pred_k{k}_{j})")
            for m in range(1, 6):
                terms.append(f"(rMatB_{i}{m} * rU_Pred_k{k}_{m})")
            lines.append(f"rX_Pred_k{k+1}_{i} :=")
            for t_idx in range(0, len(terms), 4):
                chunk = " + ".join(terms[t_idx:t_idx+4])
                prefix = "    " if t_idx == 0 else "    + "
                suffix = ";" if t_idx + 4 >= len(terms) else ""
                lines.append(f"{prefix}{chunk}{suffix}")
        lines.append("")

    lines.append("(* Iteration 1: Terminal Adjoint Condition at k=8: lambda_8 = P * (x_8 - x_ref) *)")
    for i in range(1, 9):
        lines.append(f"rLambda_k8_{i} := rMatP_{i}{i} * (rX_Pred_k8_{i} - rX_Ref_{i});")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"(* --- Iteration 1: Backward Adjoint Step k={k} from Costate k={k+1} --- *)")
        for i in range(1, 9):
            terms = [f"(rMatQ_{i}{i} * (rX_Pred_k{k}_{i} - rX_Ref_{i}))"]
            for j in range(1, 9):
                terms.append(f"(rMatA_{j}{i} * rLambda_k{k+1}_{j})")
            lines.append(f"rLambda_k{k}_{i} :=")
            for t_idx in range(0, len(terms), 4):
                chunk = " + ".join(terms[t_idx:t_idx+4])
                prefix = "    " if t_idx == 0 else "    + "
                suffix = ";" if t_idx + 4 >= len(terms) else ""
                lines.append(f"{prefix}{chunk}{suffix}")
        lines.append("")

    lines.append("(* --- Iteration 1: Control Gradient Computation across Horizon --- *)")
    for k in range(0, 8):
        for m in range(1, 6):
            terms = [f"(rMatR_{m}{m} * (rU_Pred_k{k}_{m} - rU_Ref_{m}))"]
            for j in range(1, 9):
                terms.append(f"(rMatB_{j}{m} * rLambda_k{k+1}_{j})")
            lines.append(f"rGrad_k{k}_{m} :=")
            for t_idx in range(0, len(terms), 4):
                chunk = " + ".join(terms[t_idx:t_idx+4])
                prefix = "    " if t_idx == 0 else "    + "
                suffix = ";" if t_idx + 4 >= len(terms) else ""
                lines.append(f"{prefix}{chunk}{suffix}")
    lines.append("")

    lines.append("(* --- Iteration 1: Intermediate Control Trajectory Update --- *)")
    for k in range(0, 8):
        for m in range(1, 6):
            lines.append(f"rU_Pred_k{k}_{m} := rU_Pred_k{k}_{m} - (0.5 * rAlpha_PGD_{m} * rGrad_k{k}_{m});")
    lines.append("")

    # =========================================================================
    # OPTIMIZATION ITERATION 2
    # =========================================================================
    lines.append("(* ================================================================================================= *)")
    lines.append("(* 3.4 MPC OPTIMIZATION ITERATION 2: SECOND-PASS REFINEMENT FOR CONVERGENCE & RESIDUAL REDUCTION     *)")
    lines.append("(* ================================================================================================= *)")
    for k in range(0, 8):
        lines.append(f"(* --- Iteration 2: Forward Step k={k} -> k={k+1} --- *)")
        for i in range(1, 9):
            terms = []
            for j in range(1, 9):
                terms.append(f"(rMatA_{i}{j} * rX_Pred_k{k}_{j})")
            for m in range(1, 6):
                terms.append(f"(rMatB_{i}{m} * rU_Pred_k{k}_{m})")
            lines.append(f"rX_Pred_k{k+1}_{i} :=")
            for t_idx in range(0, len(terms), 4):
                chunk = " + ".join(terms[t_idx:t_idx+4])
                prefix = "    " if t_idx == 0 else "    + "
                suffix = ";" if t_idx + 4 >= len(terms) else ""
                lines.append(f"{prefix}{chunk}{suffix}")
        lines.append("")

    lines.append("(* Iteration 2: Terminal Adjoint Condition at k=8 *)")
    for i in range(1, 9):
        lines.append(f"rLambda_k8_{i} := rMatP_{i}{i} * (rX_Pred_k8_{i} - rX_Ref_{i});")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"(* --- Iteration 2: Backward Adjoint Step k={k} --- *)")
        for i in range(1, 9):
            terms = [f"(rMatQ_{i}{i} * (rX_Pred_k{k}_{i} - rX_Ref_{i}))"]
            for j in range(1, 9):
                terms.append(f"(rMatA_{j}{i} * rLambda_k{k+1}_{j})")
            lines.append(f"rLambda_k{k}_{i} :=")
            for t_idx in range(0, len(terms), 4):
                chunk = " + ".join(terms[t_idx:t_idx+4])
                prefix = "    " if t_idx == 0 else "    + "
                suffix = ";" if t_idx + 4 >= len(terms) else ""
                lines.append(f"{prefix}{chunk}{suffix}")
        lines.append("")

    lines.append("(* --- Iteration 2: Final Control Gradient Formulation at Horizon Step k=0 --- *)")
    for m in range(1, 6):
        terms = [f"(rMatR_{m}{m} * (rU_Pred_k0_{m} - rU_Ref_{m}))"]
        for j in range(1, 9):
            terms.append(f"(rMatB_{j}{m} * rLambda_k1_{j})")
        lines.append(f"rGrad_k0_{m} :=")
        for t_idx in range(0, len(terms), 4):
            chunk = " + ".join(terms[t_idx:t_idx+4])
            prefix = "    " if t_idx == 0 else "    + "
            suffix = ";" if t_idx + 4 >= len(terms) else ""
            lines.append(f"{prefix}{chunk}{suffix}")
    lines.append("")

    # --- Section 3.5: Projected Gradient Descent Step for Actuators at Step k=0 ---
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3.5 FINAL PROJECTED GRADIENT DESCENT UPDATE WITH ACTUATOR SLEW & HARD SATURATION BOUNDS           *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    # Actuator 1: Turbine Drive Valve [0..100 %]
    lines.append("(* Actuator 1: Turbine Drive Proportional Air Valve [0..100 %] *)")
    lines.append("rDeltaU_1 := -rAlpha_PGD_1 * rGrad_k0_1;")
    lines.append("IF rDeltaU_1 > rSlewMax_1 THEN rDeltaU_1 := rSlewMax_1; END_IF;")
    lines.append("IF rDeltaU_1 < -rSlewMax_1 THEN rDeltaU_1 := -rSlewMax_1; END_IF;")
    lines.append("rCmd_TurbineDriveValve_Pct := rU_Ctrl_1 + rDeltaU_1;")
    lines.append("IF rCmd_TurbineDriveValve_Pct > 100.0 THEN rCmd_TurbineDriveValve_Pct := 100.0; END_IF;")
    lines.append("IF rCmd_TurbineDriveValve_Pct < 0.0 THEN rCmd_TurbineDriveValve_Pct := 0.0; END_IF;")
    lines.append("")

    # Actuator 2: Cascade High Voltage [0..90 kV] with Arc-Over Rollback
    lines.append("(* Actuator 2: Electrostatic High-Voltage Cascade Setpoint [0..90 kV] *)")
    lines.append("rDeltaU_2 := -rAlpha_PGD_2 * rGrad_k0_2;")
    lines.append("IF rDeltaU_2 > rSlewMax_2 THEN rDeltaU_2 := rSlewMax_2; END_IF;")
    lines.append("IF rDeltaU_2 < -rSlewMax_2 THEN rDeltaU_2 := -rSlewMax_2; END_IF;")
    lines.append("rCmd_CascadeVoltage_kV := rU_Ctrl_2 + rDeltaU_2;")
    lines.append("(* Automatic Current Limiting (ACL) Dynamic Voltage Foldback *)")
    lines.append("IF rVoted_CascadeCurrent_uA > 85.0 THEN")
    lines.append("    (* Soft current rollback to prevent hard spark crowbar trip *)")
    lines.append("    rCmd_CascadeVoltage_kV := rCmd_CascadeVoltage_kV - (0.5 * (rVoted_CascadeCurrent_uA - 85.0));")
    lines.append("END_IF;")
    lines.append("IF rCmd_CascadeVoltage_kV > 90.0 THEN rCmd_CascadeVoltage_kV := 90.0; END_IF;")
    lines.append("IF rCmd_CascadeVoltage_kV < 0.0 THEN rCmd_CascadeVoltage_kV := 0.0; END_IF;")
    lines.append("")

    # Actuator 3: Inner Shaping Air [10..100 %]
    lines.append("(* Actuator 3: Inner Shaping Air Collimation Valve [10..100 %] *)")
    lines.append("rDeltaU_3 := -rAlpha_PGD_3 * rGrad_k0_3;")
    lines.append("IF rDeltaU_3 > rSlewMax_3 THEN rDeltaU_3 := rSlewMax_3; END_IF;")
    lines.append("IF rDeltaU_3 < -rSlewMax_3 THEN rDeltaU_3 := -rSlewMax_3; END_IF;")
    lines.append("rCmd_InnerShapingAir_Valve_Pct := rU_Ctrl_3 + rDeltaU_3;")
    lines.append("IF rCmd_InnerShapingAir_Valve_Pct > 95.0 THEN rCmd_InnerShapingAir_Valve_Pct := 95.0; END_IF;")
    lines.append("IF rCmd_InnerShapingAir_Valve_Pct < 10.0 THEN rCmd_InnerShapingAir_Valve_Pct := 10.0; END_IF;")
    lines.append("")

    # Actuator 4: Outer Shaping Air [10..100 %]
    lines.append("(* Actuator 4: Outer Shaping Air Fan Expansion Valve [10..100 %] *)")
    lines.append("rDeltaU_4 := -rAlpha_PGD_4 * rGrad_k0_4;")
    lines.append("IF rDeltaU_4 > rSlewMax_4 THEN rDeltaU_4 := rSlewMax_4; END_IF;")
    lines.append("IF rDeltaU_4 < -rSlewMax_4 THEN rDeltaU_4 := -rSlewMax_4; END_IF;")
    lines.append("rCmd_OuterShapingAir_Valve_Pct := rU_Ctrl_4 + rDeltaU_4;")
    lines.append("IF rCmd_OuterShapingAir_Valve_Pct > 95.0 THEN rCmd_OuterShapingAir_Valve_Pct := 95.0; END_IF;")
    lines.append("IF rCmd_OuterShapingAir_Valve_Pct < 10.0 THEN rCmd_OuterShapingAir_Valve_Pct := 10.0; END_IF;")
    lines.append("")

    # Actuator 5: Color Dosing Gear Pump [0..350 rpm]
    lines.append("(* Actuator 5: Color Dosing Gear Pump Servo Speed [0..350 rpm] *)")
    lines.append("rDeltaU_5 := -rAlpha_PGD_5 * rGrad_k0_5;")
    lines.append("IF rDeltaU_5 > rSlewMax_5 THEN rDeltaU_5 := rSlewMax_5; END_IF;")
    lines.append("IF rDeltaU_5 < -rSlewMax_5 THEN rDeltaU_5 := -rSlewMax_5; END_IF;")
    lines.append("rCmd_DosingPump_Speed_RPM := rU_Ctrl_5 + rDeltaU_5;")
    lines.append("IF rCmd_DosingPump_Speed_RPM > 333.3 THEN rCmd_DosingPump_Speed_RPM := 333.3; END_IF; (* 800 ml/min cap *)")
    lines.append("IF rCmd_DosingPump_Speed_RPM < 0.0 THEN rCmd_DosingPump_Speed_RPM := 0.0; END_IF;")
    lines.append("rCmd_DosingPump_Torque_Nm := 4.5; (* Limiting operating torque [Nm] *)")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    p4 = generate_p4()
    print(f"P4 generated: {len(p4):,} characters")
