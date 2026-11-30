# scratch/prismatic_electrolyte_fill/part4_mpc_optimization.py
# -*- coding: utf-8 -*-
"""
Part 4: Phase 3 - Receding-Horizon MPC Optimization with Unrolled Projected Gradient Descent (PGD)
Horizon N = 8, 8 States, 6 Inputs, 2 Full Unrolled PGD Iterations
Target: FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas
"""

def get_part4():
    lines = []
    lines.append("""
(*
========================================================================================================================
PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS
========================================================================================================================
Optimization Formulation:
  Receding prediction horizon N = 8 discrete steps (Prediction Window = 8 * 0.002 s = 16.0 ms).
  Cost Functional:
    J = Sum_{k=1..8} [ (x[k] - x_ref[k])^T * Q * (x[k] - x_ref[k]) ]
      + Sum_{k=0..7} [ (u[k] - u_target[k])^T * R * (u[k] - u_target[k]) + (u[k] - u[k-1])^T * S * (u[k] - u[k-1]) ]
      + (x[8] - x_ref[8])^T * P * (x[8] - x_ref[8])

Unrolled Projected Gradient Descent (PGD) Engine:
  - 2 Sequential High-Performance Unrolled Descent Iterations with Fixed Learning Rate Step alpha = 0.0075
  - Dynamic Warm-Start Control Trajectory Seeding from Prior Scan u[k-1]
  - Forward State Trajectory Rollout (Stages j = 1 to 8): x[j] = A * x[j-1] + B * u[j-1]
  - Terminal Adjoint Boundary Condition: lambda[8] = P * (x[8] - x_ref[8])
  - Backward Adjoint Costate Recurrence (Stages j = 7 down to 0): lambda[j] = A^T * lambda[j+1] + Q * (x[j+1] - x_ref[j+1])
  - Control Gradient Computation: grad_u[j] = B^T * lambda[j] + R * (u[j] - u_target) + S * (u[j] - u[j-1])
  - Two-Sided Actuator Dynamic Slew Rate Clamping: -Delta_u_max <= u[j] - u[j-1] <= Delta_u_max
  - Actuator Box Constraint Clamping: u_min <= u[j] <= u_max
  - Total Quadratic Objective Value Accumulation
========================================================================================================================
*)
""")

    # 1. State Reference Trajectory Generation
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* 3.1 DYNAMIC RECIPE REFERENCE TRAJECTORY GENERATION ACROSS HORIZON N = 8                              *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* Seed Horizon Stage 0 State from Current Filtered State Estimate x_hat *)")
    for r in range(8):
        lines.append(f"aX_traj_0[{r}] := aX_hat[{r}];")

    lines.append("\n(* Establish Reference Target Vectors x_ref[0..8] based on PackML Active Operational Mode *)")
    lines.append("CASE n_PackMLStateIndex OF")
    lines.append("    6: (* Chamber Roughing Vacuum Pull *)")
    lines.append("        FOR iStage := 0 TO 8 DO")
    lines.append("            aX_ref_0[0] := 50.0; aX_ref_0[1] := 0.0; aX_ref_0[2] := 0.0; aX_ref_0[3] := 0.0;")
    lines.append("            aX_ref_0[4] := 21.5; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 0.0; aX_ref_0[7] := 0.0;")
    lines.append("        END_FOR;")
    lines.append("    7: (* Deep Vacuum Evacuation Pull (< 0.80 mbar) *)")
    lines.append("        FOR iStage := 0 TO 8 DO")
    lines.append("            aX_ref_0[0] := r_RecipeDeepVacuumTarget_mbar; aX_ref_0[1] := 0.0; aX_ref_0[2] := 0.0; aX_ref_0[3] := 0.0;")
    lines.append("            aX_ref_0[4] := 21.5; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 0.0; aX_ref_0[7] := 0.0;")
    lines.append("        END_FOR;")
    lines.append("    8: (* Deep Vacuum Electrolyte Dosing Injection *)")
    lines.append("        FOR iStage := 0 TO 8 DO")
    lines.append("            aX_ref_0[0] := 1.20; aX_ref_0[1] := r_RecipeTargetDoseMass_g; aX_ref_0[2] := 25.0; aX_ref_0[3] := 45.0;")
    lines.append("            aX_ref_0[4] := 22.0; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 5.0; aX_ref_0[7] := 0.0;")
    lines.append("        END_FOR;")
    lines.append("    9: (* Positive Pressure Nitrogen Soak Pulsation *)")
    lines.append("        FOR iStage := 0 TO 8 DO")
    lines.append("            aX_ref_0[0] := 1800.0; aX_ref_0[1] := r_RecipeTargetDoseMass_g; aX_ref_0[2] := 0.0; aX_ref_0[3] := 80.0;")
    lines.append("            aX_ref_0[4] := 22.5; aX_ref_0[5] := r_RecipeN2SoakPressureTarget_mbar; aX_ref_0[6] := 2.0; aX_ref_0[7] := 0.0;")
    lines.append("        END_FOR;")
    lines.append("    10: (* In-Situ Ultrasonic Wetting Verification *)")
    lines.append("        FOR iStage := 0 TO 8 DO")
    lines.append("            aX_ref_0[0] := 20.0; aX_ref_0[1] := r_RecipeTargetDoseMass_g; aX_ref_0[2] := 0.0; aX_ref_0[3] := r_RecipeWettingThreshold_Pct;")
    lines.append("            aX_ref_0[4] := 22.0; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 1.0; aX_ref_0[7] := 0.0;")
    lines.append("        END_FOR;")
    lines.append("    11: (* Centrifugal Planetary Degassing Spin *)")
    lines.append("        FOR iStage := 0 TO 8 DO")
    lines.append("            aX_ref_0[0] := 15.0; aX_ref_0[1] := r_RecipeTargetDoseMass_g; aX_ref_0[2] := 0.0; aX_ref_0[3] := 99.5;")
    lines.append("            aX_ref_0[4] := 23.0; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 1.5; aX_ref_0[7] := r_RecipeCentrifugeTargetSpeed_RPM;")
    lines.append("        END_FOR;")
    lines.append("    ELSE")
    lines.append("        FOR iStage := 0 TO 8 DO")
    lines.append("            aX_ref_0[0] := 1013.25; aX_ref_0[1] := 0.0; aX_ref_0[2] := 0.0; aX_ref_0[3] := 0.0;")
    lines.append("            aX_ref_0[4] := 21.5; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 0.5; aX_ref_0[7] := 0.0;")
    lines.append("        END_FOR;")
    lines.append("END_CASE;\n")

    # Replicate reference targets across all stages 1 to 8
    for s in range(1, 9):
        lines.append(f"(* Reference Vector Stage {s} Replication *)")
        for r in range(8):
            lines.append(f"aX_ref_{s}[{r}] := aX_ref_0[{r}];")

    lines.append("\n(* ==================================================================================================== *)")
    lines.append("(* 3.2 WARM-START HORIZON CONTROL TRAJECTORY INITIALIZATION                                             *)")
    lines.append("(* ==================================================================================================== *)")
    for s in range(8):
        for m in range(6):
            lines.append(f"aU_traj_{s}[{m}] := aU_prev[{m}];")

    # 3. Unrolled Projected Gradient Descent (2 Iterations)
    for it in range(1, 3):
        lines.append(f"\n(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* PROJECTED GRADIENT DESCENT ITERATION {it} OF 2                                                        *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")

        # Forward state rollout stages 1 to 8
        lines.append(f"(* Iteration {it}: Forward State Trajectory Rollout across Horizon Stages 1 to 8 *)")
        for s in range(1, 9):
            prev_s = s - 1
            lines.append(f"(* Stage {s} State Propagation from Stage {prev_s} *)")
            for r in range(8):
                term_A = " + ".join([f"(aA[{r}, {c}] * aX_traj_{prev_s}[{c}])" for c in range(8)])
                term_B = " + ".join([f"(aB[{r}, {m}] * aU_traj_{prev_s}[{m}])" for m in range(6)])
                lines.append(f"aX_traj_{s}[{r}] := {term_A} + {term_B};")

        # Terminal adjoint costate calculation at Stage 8: lambda_8 = P * (X_8 - X_ref_8)
        lines.append(f"\n(* Iteration {it}: Terminal Adjoint Costate Vector lambda_8 = aP * (aX_traj_8 - aX_ref_8) *)")
        for r in range(8):
            term_P = " + ".join([f"(aP[{r}, {c}] * (aX_traj_8[{c}] - aX_ref_8[{c}]))" for c in range(8)])
            lines.append(f"aLambda_8[{r}] := {term_P};")

        # Backward adjoint costate recurrence stages 7 down to 0: lambda_s = A^T * lambda_{s+1} + Q * (X_{s+1} - X_ref_{s+1})
        lines.append(f"\n(* Iteration {it}: Backward Adjoint Costate Recurrence across Stages 7 down to 0 *)")
        for s in range(7, -1, -1):
            next_s = s + 1
            lines.append(f"(* Adjoint Costate Vector Stage {s} from Stage {next_s} *)")
            for r in range(8):
                term_AT = " + ".join([f"(aA[{c}, {r}] * aLambda_{next_s}[{c}])" for c in range(8)])
                term_Q = " + ".join([f"(aQ[{r}, {c}] * (aX_traj_{next_s}[{c}] - aX_ref_{next_s}[{c}]))" for c in range(8)])
                lines.append(f"aLambda_{s}[{r}] := {term_AT} + {term_Q};")

        # Control gradient computation and box/slew projection across stages 0 to 7
        lines.append(f"\n(* Iteration {it}: Control Objective Gradient, Slew Projection & Box Clamping Stages 0 to 7 *)")
        for s in range(8):
            lines.append(f"(* Stage {s} Control Gradient & Actuator Updates *)")
            prior_s_str = f"aU_traj_{s-1}" if s > 0 else "aU_prev"
            for m in range(6):
                term_BT = " + ".join([f"(aB[{r}, {m}] * aLambda_{s}[{r}])" for r in range(8)])
                term_R = f"(aR[{m}, {m}] * (aU_traj_{s}[{m}] - aU_target[{m}]))"
                term_S = f"(aS[{m}, {m}] * (aU_traj_{s}[{m}] - {prior_s_str}[{m}]))"
                lines.append(f"aGrad_{s}[{m}] := {term_BT} + {term_R} + {term_S};")
                
                # Gradient update
                lines.append(f"rTrialControl := aU_traj_{s}[{m}] - (rMPC_AlphaStep * aGrad_{s}[{m}]);")
                
                # Slew rate clamping against prior stage
                lines.append(f"IF rTrialControl > ({prior_s_str}[{m}] + aDeltaU_max[{m}]) THEN")
                lines.append(f"    rTrialControl := {prior_s_str}[{m}] + aDeltaU_max[{m}];")
                lines.append(f"ELSIF rTrialControl < ({prior_s_str}[{m}] - aDeltaU_max[{m}]) THEN")
                lines.append(f"    rTrialControl := {prior_s_str}[{m}] - aDeltaU_max[{m}];")
                lines.append(f"END_IF;")
                
                # Box constraint clamping
                lines.append(f"IF rTrialControl > aU_max[{m}] THEN")
                lines.append(f"    rTrialControl := aU_max[{m}];")
                lines.append(f"ELSIF rTrialControl < aU_min[{m}] THEN")
                lines.append(f"    rTrialControl := aU_min[{m}];")
                lines.append(f"END_IF;")
                
                lines.append(f"aU_traj_{s}[{m}] := rTrialControl;")

    # 4. Total Quadratic Cost Evaluation
    lines.append("\n(* ==================================================================================================== *)")
    lines.append("(* 3.3 TOTAL QUADRATIC OBJECTIVE VALUE EVALUATION OVER PREDICTION HORIZON                               *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("rMPC_TotalCost := 0.0;")
    for s in range(1, 9):
        lines.append(f"(* Stage {s} State Deviation Cost Accumulation *)")
        for r in range(8):
            lines.append(f"rMPC_TotalCost := rMPC_TotalCost + (aQ[{r}, {r}] * (aX_traj_{s}[{r}] - aX_ref_{s}[{r}]) * (aX_traj_{s}[{r}] - aX_ref_{s}[{r}]));")

    for s in range(8):
        lines.append(f"(* Stage {s} Actuator Effort Cost Accumulation *)")
        prior_str = f"aU_traj_{s-1}" if s > 0 else "aU_prev"
        for m in range(6):
            lines.append(f"rMPC_TotalCost := rMPC_TotalCost + (aR[{m}, {m}] * (aU_traj_{s}[{m}] - aU_target[{m}]) * (aU_traj_{s}[{m}] - aU_target[{m}]));")
            lines.append(f"rMPC_TotalCost := rMPC_TotalCost + (aS[{m}, {m}] * (aU_traj_{s}[{m}] - {prior_str}[{m}]) * (aU_traj_{s}[{m}] - {prior_str}[{m}]));")

    lines.append("(* Terminal Horizon Stage 8 Cost *)")
    for r in range(8):
        lines.append(f"rMPC_TotalCost := rMPC_TotalCost + (aP[{r}, {r}] * (aX_traj_8[{r}] - aX_ref_8[{r}]) * (aX_traj_8[{r}] - aX_ref_8[{r}]));")

    # 5. Extract Optimal Stage 0 Control Demands
    lines.append("\n(* ==================================================================================================== *)")
    lines.append("(* 3.4 EXTRACT STAGE 0 OPTIMAL ACTUATOR DEMANDS & UPDATE MEMORY u_prev                                  *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("r_VacuumThrottleValveCommand_Pct := aU_traj_0[0];")
    lines.append("r_DosingPumpSpeedCommand_gs := aU_traj_0[1];")
    lines.append("r_N2SoakValveCommand_Pct := aU_traj_0[2];")
    lines.append("r_GloveboxPurgeBlowerCommand_Pct := aU_traj_0[3];")
    lines.append("r_CentrifugeSpeedDemand_RPM := aU_traj_0[4] * 18.0; (* Torque setpoint scaled to speed target demand *)")
    lines.append("r_UltraPulsePowerCommand_Pct := aU_traj_0[5];")

    for m in range(6):
        lines.append(f"aU_prev[{m}] := aU_traj_0[{m}];")

    return "\n".join(lines)

if __name__ == '__main__':
    p4 = get_part4()
    print(f"Part 4 character length: {len(p4)}")
