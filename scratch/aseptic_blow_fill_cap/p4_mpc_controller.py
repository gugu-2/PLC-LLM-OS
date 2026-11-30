# -*- coding: utf-8 -*-
"""
p4_mpc_controller.py - Phase 3: Receding-Horizon Model Predictive Control (MPC)
with unrolled horizon N=8, adjoint costate propagation, and Projected Gradient Descent (PGD)
for FB_FoodBev_Aseptic_RotaryBlowFillCap_AsepticMonoblock.
"""

def generate_p4_mpc_controller() -> str:
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED HORIZON N=8 & PGD OPTIMIZATION                     *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* Minimizes Quadratic Cost Function:                                                                                       *)")
    lines.append("(*   J = 0.5 * sum_{k=0}^{N-1} [ (x[k] - x_ref)^T * Q * (x[k] - x_ref) + u[k]^T * R * u[k] ]                              *)")
    lines.append("(*       + 0.5 * (x[N] - x_ref)^T * P * (x[N] - x_ref)                                                                     *)")
    lines.append("(* Subject to discrete cyber-physical plant state dynamics and convex actuator constraints:                                 *)")
    lines.append("(*   x[k+1] = A * x[k] + B * u[k],    u_min <= u[k] <= u_max,    |u[k] - u[k-1]| <= du_max                                  *)")
    lines.append("(* Optimization Algorithm: Unrolled Projected Gradient Descent (PGD) with adjoint backward costate propagation:             *)")
    lines.append("(*   lambda[N] = P * (x[N] - x_ref)                                                                                         *)")
    lines.append("(*   lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1]                                                                     *)")
    lines.append("(*   grad_u[k] = R * u[k] + B^T * lambda[k+1]                                                                              *)")
    lines.append("(*   u[k] <- clip(u[k] - alpha * grad_u[k], u_min, u_max)                                                                   *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("")

    # A and B matrices from system
    A = [
        [0.9955,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0018,  0.9880,  0.0042, -0.0025,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000, -0.0120,  0.9620,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0215,  0.0000,  0.9810,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.9912,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9845, -0.0085,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0450,  0.9520,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9780],
    ]

    B = [
        [0.0185,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0035,  0.0450, -0.0180,  0.0000,  0.0000],
        [0.0000,  0.0820,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0380,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0240,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.0125],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0750],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
    ]

    lines.append("(* 3.1 Initialize MPC Cost Weights & Actuator Saturation Constraints *)")
    lines.append("Q_cost[1] := 2.50;   (* x1: Preform Temperature penalty *)")
    lines.append("Q_cost[2] := 1.80;   (* x2: Cavity Pressure penalty *)")
    lines.append("Q_cost[3] := 0.45;   (* x3: Stretch Rod Velocity penalty *)")
    lines.append("Q_cost[4] := 0.85;   (* x4: Air Recovery Tank Pressure penalty *)")
    lines.append("Q_cost[5] := 4.20;   (* x5: Isolator Cleanroom Overpressure penalty *)")
    lines.append("Q_cost[6] := 3.10;   (* x6: Dosing Manifold Pressure penalty *)")
    lines.append("Q_cost[7] := 1.25;   (* x7: Dosing Liquid Velocity penalty *)")
    lines.append("Q_cost[8] := 2.10;   (* x8: Capping Tightening Torque penalty *)")
    lines.append("")
    lines.append("R_cost[1] := 0.150;  (* u1: Infrared lamp power penalty *)")
    lines.append("R_cost[2] := 0.080;  (* u2: Stretch rod motor torque current penalty *)")
    lines.append("R_cost[3] := 0.220;  (* u3: Blow valve pilot duty penalty *)")
    lines.append("R_cost[4] := 0.180;  (* u4: ARS air recovery recycling valve penalty *)")
    lines.append("R_cost[5] := 0.350;  (* u5: Isolator HEPA blower fan inverter penalty *)")
    lines.append("R_cost[6] := 0.280;  (* u6: Product dosing valve lift penalty *)")
    lines.append("")
    lines.append("P_term[1] := 5.00;   (* Terminal state penalty x1 *)")
    lines.append("P_term[2] := 3.60;   (* Terminal state penalty x2 *)")
    lines.append("P_term[3] := 0.90;   (* Terminal state penalty x3 *)")
    lines.append("P_term[4] := 1.70;   (* Terminal state penalty x4 *)")
    lines.append("P_term[5] := 8.40;   (* Terminal state penalty x5 *)")
    lines.append("P_term[6] := 6.20;   (* Terminal state penalty x6 *)")
    lines.append("P_term[7] := 2.50;   (* Terminal state penalty x7 *)")
    lines.append("P_term[8] := 4.20;   (* Terminal state penalty x8 *)")
    lines.append("")
    lines.append("u_min[1] := 0.0;     u_max[1] := 100.0;   du_max[1] := 5.0;   (* u1: Lamp Power [%] *)")
    lines.append("u_min[2] := -10.0;   u_max[2] := 25.0;    du_max[2] := 3.0;   (* u2: Stretch Current [A] *)")
    lines.append("u_min[3] := 0.0;     u_max[3] := 100.0;   du_max[3] := 15.0;  (* u3: Blow Duty [%] *)")
    lines.append("u_min[4] := 0.0;     u_max[4] := 100.0;   du_max[4] := 10.0;  (* u4: ARS Valve [%] *)")
    lines.append("u_min[5] := 10.0;    u_max[5] := 100.0;   du_max[5] := 2.0;   (* u5: Isolator Blower [%] *)")
    lines.append("u_min[6] := 0.0;     u_max[6] := 100.0;   du_max[6] := 20.0;  (* u6: Dosing Lift [%] *)")
    lines.append("")

    lines.append("(* 3.2 Update Reference Target Setpoints x_ref *)")
    lines.append("x_ref[1] := rSpPreformTemp_degC;          (* Target preform body temp [deg C] *)")
    lines.append("IF bCmdP2FinalBlowValve THEN")
    lines.append("    x_ref[2] := rSpP2FinalBlowPress_bar;   (* Target P2 final blow [bar] *)")
    lines.append("ELSIF bCmdP1PreBlowValve THEN")
    lines.append("    x_ref[2] := rSpP1PreBlowPress_bar;     (* Target P1 pre-blow [bar] *)")
    lines.append("ELSE")
    lines.append("    x_ref[2] := 0.0;                       (* Target atmospheric baseline [bar] *)")
    lines.append("END_IF;")
    lines.append("x_ref[3] := rSpStretchSpeed_mms;           (* Target stretch velocity [mm/s] *)")
    lines.append("x_ref[4] := rSpAirRecoveryPress_bar;       (* Target air recovery accumulator [bar] *)")
    lines.append("x_ref[5] := rSpIsolatorDiffPress_Pa;       (* Target isolator cleanroom overpressure [Pa] *)")
    lines.append("x_ref[6] := rSpProductTankPress_bar;       (* Target product manifold pressure [bar] *)")
    lines.append("x_ref[7] := 3.20;                          (* Target laminar fluid jet velocity [m/s] *)")
    lines.append("x_ref[8] := rSpCapperTorqueTarget_Nm;      (* Target capping application torque [Nm] *)")
    lines.append("")

    lines.append("IF bCmdMPCEnable AND (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN")
    lines.append("    (* 3.3 Seed Prediction Trajectory from Current State-Space Observer *)")
    for i in range(8):
        lines.append(f"    x_traj[0, {i+1}] := x_state[{i+1}];")
    lines.append("")
    lines.append("    (* Warm-start input trajectory from previous applied control u_ctrl *)")
    for k in range(8):
        for m in range(6):
            lines.append(f"    u_traj[{k}, {m+1}] := u_ctrl[{m+1}];")
    lines.append("")

    lines.append("    (* 3.4 Unrolled Projected Gradient Descent (PGD) Optimization: 4 Complete Iterations *)")
    for it in range(1, 5):
        lines.append(f"    (* -------------------- PGD OPTIMIZATION ITERATION {it} OF 4 -------------------- *)")
        lines.append(f"    (* Step {it}.1: Forward State Propagation x_traj[k+1] = A * x_traj[k] + B * u_traj[k] *)")
        for k in range(8):
            for i in range(8):
                terms_a = [f"(A_mat[{i+1}, {j+1}] * x_traj[{k}, {j+1}])" for j in range(8) if abs(A[i][j]) > 1e-6]
                terms_b = [f"(B_mat[{i+1}, {m+1}] * u_traj[{k}, {m+1}])" for m in range(6) if abs(B[i][m]) > 1e-6]
                expr = " + ".join(terms_a + terms_b)
                lines.append(f"    x_traj[{k+1}, {i+1}] := {expr};")
        lines.append("")

        lines.append(f"    (* Step {it}.2: Terminal Costate Evaluation at Horizon N=8: lambda[8] = P * (x[8] - x_ref) *)")
        for i in range(8):
            lines.append(f"    lambda_costate[8, {i+1}] := P_term[{i+1}] * (x_traj[8, {i+1}] - x_ref[{i+1}]);")
        lines.append("")

        lines.append(f"    (* Step {it}.3: Backward Adjoint Costate Propagation: lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)")
        for k in range(7, -1, -1):
            for i in range(8):
                terms_at = [f"(A_mat[{j+1}, {i+1}] * lambda_costate[{k+1}, {j+1}])" for j in range(8) if abs(A[j][i]) > 1e-6]
                terms_all = [f"(Q_cost[{i+1}] * (x_traj[{k}, {i+1}] - x_ref[{i+1}]))"] + terms_at
                expr = " + ".join(terms_all)
                lines.append(f"    lambda_costate[{k}, {i+1}] := {expr};")
        lines.append("")

        lines.append(f"    (* Step {it}.4: Gradient Evaluation & Projected Actuator Update: grad_u = R*u + B^T*lambda *)")
        for k in range(8):
            for m in range(6):
                terms_bt = [f"(B_mat[{i+1}, {m+1}] * lambda_costate[{k+1}, {i+1}])" for i in range(8) if abs(B[i][m]) > 1e-6]
                terms_grad = [f"(R_cost[{m+1}] * u_traj[{k}, {m+1}])"] + terms_bt
                expr_grad = " + ".join(terms_grad)
                lines.append(f"    grad_u[{k}, {m+1}] := {expr_grad};")
                lines.append(f"    u_traj[{k}, {m+1}] := LIMIT(u_min[{m+1}], u_traj[{k}, {m+1}] - (rMPCGradStep * grad_u[{k}, {m+1}]), u_max[{m+1}]);")
        lines.append("")

    lines.append("    (* 3.5 Extract Receding Horizon Optimal Actuator Commands (Stage k=0) with Slew Limiting *)")
    lines.append("    (* Actuator 1: Infrared Heating Lamp Power [%] *)")
    lines.append("    rInfraredLampPower_pct := LIMIT(rInfraredLampPower_pct - du_max[1], u_traj[0, 1], rInfraredLampPower_pct + du_max[1]);")
    lines.append("    (* Actuator 2: Servo Stretch Rod Speed [mm/s] *)")
    lines.append("    rServoStretchSpeed_mms := LIMIT(rServoStretchSpeed_mms - (du_max[2] * 250.0), u_traj[0, 2] * 250.0, rServoStretchSpeed_mms + (du_max[2] * 250.0));")
    lines.append("    (* Actuator 5: Cleanroom Isolator HEPA Supply Blower Speed [%] *)")
    lines.append("    rIsolatorFanVFD_pct := LIMIT(rIsolatorFanVFD_pct - du_max[5], u_traj[0, 5], rIsolatorFanVFD_pct + du_max[5]);")
    lines.append("    (* Actuator 6: Sanitary Dosing Valve Proportional Lift [%] *)")
    lines.append("    rProductDosingValveLift_pct := LIMIT(rProductDosingValveLift_pct - du_max[6], u_traj[0, 6], rProductDosingValveLift_pct + du_max[6]);")
    lines.append("ELSE")
    lines.append("    (* Feedforward Baseline Control when MPC is Disabled or Machine Not in Execute *)")
    lines.append("    IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN")
    lines.append("        rInfraredLampPower_pct := 72.5;")
    lines.append("        rServoStretchSpeed_mms := rSpStretchSpeed_mms;")
    lines.append("        rIsolatorFanVFD_pct := 65.0;")
    lines.append("        rProductDosingValveLift_pct := 100.0;")
    lines.append("    ELSE")
    lines.append("        rInfraredLampPower_pct := 15.0; (* Standby warm-up power *)")
    lines.append("        rServoStretchSpeed_mms := 0.0;")
    lines.append("        rIsolatorFanVFD_pct := 40.0;    (* Minimum barrier purge *)")
    lines.append("        rProductDosingValveLift_pct := 0.0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p4 = generate_p4_mpc_controller()
    print(f"p4_mpc_controller generated: {len(p4):,} characters")
