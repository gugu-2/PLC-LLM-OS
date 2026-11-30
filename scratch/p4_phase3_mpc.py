# scratch/p4_phase3_mpc.py
# -*- coding: utf-8 -*-
"""
Part 4: Phase 3 Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD
Target: ~80,000 to 110,000 characters of detailed, unrolled IEC 61131-3 code.
"""

def get_phase3_mpc():
    lines = []
    lines.append("(* ============================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION          *)")
    lines.append("(* UNROLLED HORIZON N = 8 STEPS, 8 DYNAMIC STATES, 6 CONTROL ACTUATOR INPUTS     *)")
    lines.append("(* QUADRATIC STATE COST MATRIX Q, ACTUATOR REGULARIZATION R, TERMINAL COST P     *)")
    lines.append("(* 2 FULLY UNROLLED PROJECTED GRADIENT DESCENT (PGD) ITERATIONS                  *)")
    lines.append("(* DYNAMIC SECONDARY COOLING WATER-AIR MIST & SEGMENT DSR SCREWDOWN CLAMPING    *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    # Loop unrolling for 4 PGD iterations
    for it in range(1, 3):
        lines.append(f"(* ============================================================================== *)")
        lines.append(f"(* PGD ITERATION {it} OF 2: FULL FORWARD TRAJECTORY & ADJOINT BACKWARD RECURSION *)")
        lines.append(f"(* ============================================================================== *)")
        lines.append(f"nPGD_Iteration := {it};")
        lines.append("")

        # Step 1: Forward State Rollout (k = 0 to 7)
        lines.append(f"(* Iteration {it} - Sub-Step 3.1: Forward State Rollout Over Horizon N=8 *)")
        lines.append(f"(* Step k=0: Anchor Initial State Trajectory *)")
        for j in range(8):
            lines.append(f"x_traj[0, {j+1}] := x_state[{j+1}];")
        lines.append("")

        for k in range(8):
            lines.append(f"(* Forward Propagation k = {k} -> {k+1} *)")
            for i in range(8):
                row_terms = []
                for j in range(8):
                    row_terms.append(f"(A_mat[{i+1}, {j+1}] * x_traj[{k}, {j+1}])")
                for m in range(6):
                    row_terms.append(f"(B_mat[{i+1}, {m+1}] * u_traj[{k}, {m+1}])")
                lines.append(f"x_traj[{k+1}, {i+1}] := " + " + ".join(row_terms) + ";")
            lines.append("")

        # Step 2: Terminal Costate at k = 8
        lines.append(f"(* Iteration {it} - Sub-Step 3.2: Terminal Adjoint Costate Vector lambda[8] *)")
        for i in range(8):
            lines.append(f"lambda_traj[8, {i+1}] := P_diag[{i+1}] * (x_traj[8, {i+1}] - x_ref[{i+1}]);")
        lines.append("")

        # Step 3: Backward Adjoint Costate Propagation (k = 7 down to 0)
        lines.append(f"(* Iteration {it} - Sub-Step 3.3: Backward Adjoint Costate Propagation: lambda[k] = Q*(x[k]-x_ref) + A^T*lambda[k+1] *)")
        for k in range(7, -1, -1):
            lines.append(f"(* Backward Adjoint Step k = {k} *)")
            for i in range(8):
                at_terms = [f"(Q_diag[{i+1}] * (x_traj[{k}, {i+1}] - x_ref[{i+1}]))"]
                for j in range(8):
                    # Transpose of A: A_mat[j, i]
                    at_terms.append(f"(A_mat[{j+1}, {i+1}] * lambda_traj[{k+1}, {j+1}])")
                lines.append(f"lambda_traj[{k}, {i+1}] := " + " + ".join(at_terms) + ";")
            lines.append("")

        # Step 4: Gradient Evaluation & Projected Control Update
        lines.append(f"(* Iteration {it} - Sub-Step 3.4: Hamiltonian Gradient Evaluation & Projected Actuator Clamping *)")
        for k in range(8):
            lines.append(f"(* Step k = {k} Actuator Gradient & Update *)")
            for m in range(6):
                bt_terms = [f"(R_diag[{m+1}] * u_traj[{k}, {m+1}])"]
                for j in range(8):
                    # Transpose of B: B_mat[j, m]
                    bt_terms.append(f"(B_mat[{j+1}, {m+1}] * lambda_traj[{k+1}, {j+1}])")
                lines.append(f"grad_u[{k}, {m+1}] := " + " + ".join(bt_terms) + ";")
                lines.append(f"fTempCand := u_traj[{k}, {m+1}] - (fMPC_StepSize_Alpha * grad_u[{k}, {m+1}]);")
                
                # Physical projection constraints
                if m < 3:
                    # Water flow trim bounds: -120 to +250 l/min
                    lines.append(f"IF fTempCand > 250.00000000 THEN")
                    lines.append(f"    fTempCand := 250.00000000;")
                    lines.append(f"ELSIF fTempCand < -120.00000000 THEN")
                    lines.append(f"    fTempCand := -120.00000000;")
                    lines.append(f"END_IF;")
                else:
                    # DSR roll gap taper velocity bounds: -0.075 to +0.075 mm/s
                    lines.append(f"IF fTempCand > 0.07500000 THEN")
                    lines.append(f"    fTempCand := 0.07500000;")
                    lines.append(f"ELSIF fTempCand < -0.07500000 THEN")
                    lines.append(f"    fTempCand := -0.07500000;")
                    lines.append(f"END_IF;")
                lines.append(f"u_traj[{k}, {m+1}] := fTempCand;")
            lines.append("")

    # Optimal Control Extraction & Physical Actuator Distribution
    lines.append("(* ============================================================================== *)")
    lines.append("(* MPC OPTIMAL CONTROL CONVERSION & PHYSICAL ACTUATOR DEMAND SYNTHESIS             *)")
    lines.append("(* EXTRACT u*[0] AND MAP TO 12-ZONE SPRAY WATER VALVES & 8-SEGMENT HYDRAULIC GAP  *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    # Base water curves based on casting speed setpoint
    lines.append("(* Base Dynamic Water Flow Demands Scaled with Casting Speed *)")
    zone_base_factors = [140.0, 160.0, 150.0, 180.0, 200.0, 190.0, 175.0, 160.0, 140.0, 120.0, 100.0, 80.0]
    for z in range(12):
        u_idx = 1 if z < 4 else (2 if z < 8 else 3)
        lines.append(f"(* Zone {z+1} Water Flow Output *)")
        lines.append(f"fTempCand := ({zone_base_factors[z]:.8f} * fCastingSpeedSetpoint_mpmin) + u_traj[0, {u_idx}];")
        lines.append(f"IF fTempCand > fMaxWaterFlow_lpmin THEN")
        lines.append(f"    fZoneWaterFlowCmd_{z+1}_lpmin := fMaxWaterFlow_lpmin;")
        lines.append(f"ELSIF fTempCand < fMinWaterFlow_lpmin THEN")
        lines.append(f"    fZoneWaterFlowCmd_{z+1}_lpmin := fMinWaterFlow_lpmin;")
        lines.append(f"ELSE")
        lines.append(f"    fZoneWaterFlowCmd_{z+1}_lpmin := fTempCand;")
        lines.append(f"END_IF;")
        lines.append("")

        # Air Pressure Demands
        lines.append(f"(* Zone {z+1} Atomizing Air Pressure Output *)")
        lines.append(f"fTempCand := 3.20000000 + (0.01250000 * fZoneWaterFlowCmd_{z+1}_lpmin);")
        lines.append(f"IF fTempCand > 7.00000000 THEN")
        lines.append(f"    fZoneAirPressCmd_{z+1}_bar := 7.00000000;")
        lines.append(f"ELSIF fTempCand < 2.50000000 THEN")
        lines.append(f"    fZoneAirPressCmd_{z+1}_bar := 2.50000000;")
        lines.append(f"ELSE")
        lines.append(f"    fZoneAirPressCmd_{z+1}_bar := fTempCand;")
        lines.append(f"END_IF;")
        lines.append("")

    # 8-Segment DSR Roll Gap Taper Demands
    lines.append("(* Dynamic Soft Reduction (DSR) Roll Gap Taper Screwdown Commands *)")
    segment_nominal_gaps = [252.0, 251.8, 251.5, 250.8, 249.9, 248.8, 247.5, 246.2]
    for s in range(8):
        u_idx = 4 if s < 3 else (5 if s < 6 else 6)
        lines.append(f"(* Segment {s+1} Roll Gap & Hydraulic Clamping Command *)")
        lines.append(f"fTempCand := {segment_nominal_gaps[s]:.8f} - (u_traj[0, {u_idx}] * 12.50000000);")
        lines.append(f"IF fTempCand > fMaxRollGap_mm THEN")
        lines.append(f"    fSegmentGapCmd_{s+1}_mm := fMaxRollGap_mm;")
        lines.append(f"ELSIF fTempCand < fMinRollGap_mm THEN")
        lines.append(f"    fSegmentGapCmd_{s+1}_mm := fMinRollGap_mm;")
        lines.append(f"ELSE")
        lines.append(f"    fSegmentGapCmd_{s+1}_mm := fTempCand;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Hydraulic clamping pressure setpoint: base + correction for bulging force
        press_base = 180.0 + (s * 6.5)
        lines.append(f"fTempCand := {press_base:.8f} + (fPredictedBulgingStrain_mm * 45.00000000);")
        lines.append(f"IF fTempCand > 260.00000000 THEN")
        lines.append(f"    fSegmentPressCmd_{s+1}_bar := 260.00000000;")
        lines.append(f"ELSIF fTempCand < 110.00000000 THEN")
        lines.append(f"    fSegmentPressCmd_{s+1}_bar := 110.00000000;")
        lines.append(f"ELSE")
        lines.append(f"    fSegmentPressCmd_{s+1}_bar := fTempCand;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines) + "\n"
