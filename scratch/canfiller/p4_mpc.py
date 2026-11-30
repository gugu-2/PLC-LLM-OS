#!/usr/bin/env python3
"""
scratch/canfiller/p4_mpc.py
Generates Phase 4: Receding-Horizon Model Predictive Control (MPC) with 2-Pass Unrolled PGD.
Features:
- Prediction horizon N=8 with 8 discrete states and 4 control actuators.
- Pass 1: Forward trajectory simulation, Stage/Terminal Cost, Backward Adjoint Costate Recursion, Control Gradients, PGD Update.
- Pass 2: Re-simulation along updated trajectory, Second Costate Adjoint Pass, Fine Gradient Refinement, Second PGD Update.
- Slew rate limiting Delta_u_max per cycle and physical clamping [0..100%].
"""

def generate_phase4_mpc() -> str:
    lines = []
    lines.append("(* ========================================================================= *)")
    lines.append("(* PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH 2-PASS PGD  *)")
    lines.append("(* Horizon N = 8, State Dimension n = 8, Control Dimension m = 4             *)")
    lines.append("(* Cost Function: J = Sum_{k=0}^{7} (e[k]^T * Q * e[k] + u[k]^T * R * u[k])  *)")
    lines.append("(*                    + e[8]^T * P * e[8]                                    *)")
    lines.append("(* 2-Pass Sequential Projected Gradient Descent (PGD) with Adjoint Recursion *)")
    lines.append("(* ========================================================================= *)")
    lines.append("")

    A = [
        [0.9850,  0.0000, -0.0120,  0.0000,  0.0245,  0.0000, -0.0035,  0.0000],
        [-0.0004, 0.9780,  0.0085,  0.0000,  0.0000, -0.0015,  0.0000, -0.0008],
        [0.0001,  0.0000,  0.9920,  0.0000, -0.0012,  0.0000,  0.0005,  0.0000],
        [0.0000, -0.0450,  0.0000,  0.9650,  0.0000,  0.0000,  0.1200,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.9400,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0180,  0.0000,  0.0000,  0.0000,  0.9200,  0.0000,  0.0000],
        [0.0012,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.8800,  0.0000],
        [0.0000,  0.0000,  0.0220,  0.0000,  0.0000, -0.0040,  0.0350,  0.8500]
    ]

    B = [
        [0.0000,  0.0000,  0.0385,  0.0000],
        [0.0450,  0.0125,  0.0000, -0.0085],
        [0.0000,  0.0000,  0.0150,  0.0000],
        [-0.0250, -0.0180,  0.0000,  0.0000],
        [0.0000,  0.0000, -0.0350,  0.0000],
        [0.0000,  0.0000,  0.0000, -0.0520],
        [0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0085, -0.0040]
    ]

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 1: Initialize Reference Setpoints x_ref for Control Trajectory       *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("rMPC_xref_s1 := rSP_BowlLevel_mm * 2.7778;   (* [l] Desired liquid inventory *)")
    lines.append("rMPC_xref_s2 := 18.50;                       (* [kg] Nominal headspace CO2 mass *)")
    lines.append("rMPC_xref_s3 := rFeedTemp_Voted;             (* [deg C] Target product temperature *)")
    lines.append("rMPC_xref_s4 := 0.0;                         (* [ppb] Ideal dissolved oxygen target *)")
    lines.append("rMPC_xref_s5 := 4.50;                        (* [bar] Nominal supply pressure *)")
    lines.append("rMPC_xref_s6 := 0.25;                        (* [bar] Nominal snift backpressure *)")
    lines.append("rMPC_xref_s7 := 0.0;                         (* [mm] Ideal zero liquid sloshing *)")
    lines.append("rMPC_xref_s8 := 0.0;                         (* [mm] Ideal zero foam thickness *)")
    lines.append("")

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 2: Initialize Horizon Step 0 from Current Observer States            *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    for s in range(1, 9):
        lines.append(f"rMPC_x_h0_s{s} := x_obs_{s};")
    lines.append("")

    for iteration in (1, 2):
        lines.append(f"(* ========================================================================= *)")
        lines.append(f"(* PGD OPTIMIZATION PASS {iteration} OF 2: FORWARD / ADJOINT / GRADIENT CYCLE          *)")
        lines.append(f"(* ========================================================================= *)")
        lines.append("")
        
        lines.append(f"(* Pass {iteration}: Forward State Prediction Simulation across Horizon N=8 *)")
        for k in range(8):
            lines.append(f"(* --- Pass {iteration} Prediction Step k = {k} to k+1 = {k+1} --- *)")
            for i in range(1, 9):
                state_terms = []
                for j in range(1, 9):
                    coeff_a = A[i-1][j-1]
                    if coeff_a != 0.0:
                        state_terms.append(f"({coeff_a:+.4f} * rMPC_x_h{k}_s{j})")
                ctrl_terms = []
                for m in range(1, 5):
                    coeff_b = B[i-1][m-1]
                    if coeff_b != 0.0:
                        ctrl_terms.append(f"({coeff_b:+.4f} * rMPC_u_h{k}_m{m})")
                all_terms = state_terms + ctrl_terms
                rhs = " +\n        ".join(all_terms)
                lines.append(f"rMPC_x_h{k+1}_s{i} :=\n        {rhs};")
                lines.append("")

        lines.append(f"(* Pass {iteration}: Quadratic Objective Cost Functional Accumulation *)")
        lines.append("rMPC_CostStageAccum := 0.0;")
        for k in range(8):
            lines.append(f"(* Pass {iteration} Stage Cost at Horizon Step k = {k} *)")
            lines.append(f"rMPC_CostStageAccum := rMPC_CostStageAccum")
            for s in range(1, 9):
                lines.append(f"    + (rMPC_Weight_Q{s}{s} * (rMPC_x_h{k}_s{s} - rMPC_xref_s{s}) * (rMPC_x_h{k}_s{s} - rMPC_xref_s{s}))")
            for m in range(1, 5):
                lines.append(f"    + (rMPC_Weight_R{m}{m} * rMPC_u_h{k}_m{m} * rMPC_u_h{k}_m{m})")
            lines.append("    ;")
            lines.append("")

        lines.append(f"(* Pass {iteration} Terminal Cost at Horizon Step k = 8 *)")
        lines.append("rMPC_CostTerminal := 0.0")
        for s in range(1, 9):
            lines.append(f"    + (rMPC_Weight_P{s}{s} * (rMPC_x_h8_s{s} - rMPC_xref_s{s}) * (rMPC_x_h8_s{s} - rMPC_xref_s{s}))")
        lines.append("    ;")
        lines.append("rMPC_TotalCost := rMPC_CostStageAccum + rMPC_CostTerminal;")
        lines.append("")

        lines.append(f"(* Pass {iteration}: Backward Adjoint Costate Recursion (lambda_k) *)")
        lines.append("(* Terminal Boundary Condition at Horizon Step k = 8: lambda[8] = 2*P*(x[8] - xref) *)")
        for s in range(1, 9):
            lines.append(f"rMPC_lam_h8_s{s} := 2.0 * rMPC_Weight_P{s}{s} * (rMPC_x_h8_s{s} - rMPC_xref_s{s});")
        lines.append("")

        for k in range(7, -1, -1):
            lines.append(f"(* --- Pass {iteration} Backward Adjoint Step k = {k} --- *)")
            for s in range(1, 9):
                at_terms = []
                for j in range(1, 9):
                    coeff_at = A[j-1][s-1] # Transpose
                    if coeff_at != 0.0:
                        at_terms.append(f"({coeff_at:+.4f} * rMPC_lam_h{k+1}_s{j})")
                rhs_at = " +\n        ".join(at_terms)
                lines.append(f"rMPC_lam_h{k}_s{s} := (2.0 * rMPC_Weight_Q{s}{s} * (rMPC_x_h{k}_s{s} - rMPC_xref_s{s})) +\n        {rhs_at};")
                lines.append("")

        lines.append(f"(* Pass {iteration}: Control Cost Functional Gradient Computation (grad_J) *)")
        for k in range(8):
            lines.append(f"(* --- Pass {iteration} Control Gradient at Step k = {k} --- *)")
            for m in range(1, 5):
                bt_terms = []
                for j in range(1, 9):
                    coeff_bt = B[j-1][m-1] # B transpose
                    if coeff_bt != 0.0:
                        bt_terms.append(f"({coeff_bt:+.4f} * rMPC_lam_h{k+1}_s{j})")
                rhs_bt = " +\n        ".join(bt_terms)
                lines.append(f"rMPC_grad_h{k}_m{m} := (2.0 * rMPC_Weight_R{m}{m} * rMPC_u_h{k}_m{m}) +\n        {rhs_bt};")
                lines.append("")

        lines.append(f"(* Pass {iteration}: Projected Gradient Descent (PGD) Update *)")
        for k in range(8):
            lines.append(f"(* --- Pass {iteration} PGD Update at Step k = {k} --- *)")
            for m in range(1, 5):
                lines.append(f"rTempCalc1 := rMPC_u_h{k}_m{m} - (rMPC_StepSize_Alpha * rMPC_grad_h{k}_m{m});")
                lines.append(f"rMPC_u_h{k}_m{m} := LIMIT(0.0, rTempCalc1, 100.0);")
            lines.append("")

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 8: Actuator Slew Rate Limiting & First Step Deployment (Receding Horizon) *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Actuator 1: Bowl Pressure Makeup Regulator *)")
    lines.append("rTempCalc1 := LIMIT(u_act_1 - rMPC_SlewMax_u1, rMPC_u_h0_m1, u_act_1 + rMPC_SlewMax_u1);")
    lines.append("u_act_1 := LIMIT(0.0, rTempCalc1, 100.0);")
    lines.append("rCmd_BowlPressReg_Pct := u_act_1;")
    lines.append("")
    lines.append("(* Actuator 2: Counter-Pressure CO2 Equalization Valve *)")
    lines.append("rTempCalc2 := LIMIT(u_act_2 - rMPC_SlewMax_u2, rMPC_u_h0_m2, u_act_2 + rMPC_SlewMax_u2);")
    lines.append("u_act_2 := LIMIT(0.0, rTempCalc2, 100.0);")
    lines.append("")
    lines.append("(* Actuator 3: Modulating Product Infeed Valve *)")
    lines.append("rTempCalc3 := LIMIT(u_act_3 - rMPC_SlewMax_u3, rMPC_u_h0_m3, u_act_3 + rMPC_SlewMax_u3);")
    lines.append("u_act_3 := LIMIT(0.0, rTempCalc3, 100.0);")
    lines.append("rCmd_BowlInfeedValve_Pct := u_act_3;")
    lines.append("")
    lines.append("(* Actuator 4: Snift Header Return Throttle *)")
    lines.append("rTempCalc4 := LIMIT(u_act_4 - rMPC_SlewMax_u4, rMPC_u_h0_m4, u_act_4 + rMPC_SlewMax_u4);")
    lines.append("u_act_4 := LIMIT(0.0, rTempCalc4, 100.0);")
    lines.append("rCmd_SniftExhaustValve_Pct := u_act_4;")
    lines.append("")

    lines.append("(* Telemetry update: Set bit 0 of dwStatusWord4 for MPC normal convergence *)")
    lines.append("IF rMPC_TotalCost < 50000.0 THEN")
    lines.append("    dwStatusWord4 := dwStatusWord4 OR 16#00000001; (* MPC converged within acceptable cost envelope *)")
    lines.append("ELSE")
    lines.append("    dwStatusWord4 := dwStatusWord4 AND NOT 16#00000001; (* MPC high cost warning *)")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase4_mpc()
    print(f"Phase 4 Code Generated: {len(code):,} chars, {len(code.splitlines())} lines")
