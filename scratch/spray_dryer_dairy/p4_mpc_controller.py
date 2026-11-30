# -*- coding: utf-8 -*-
"""
p4_mpc_controller.py - Phase 3: Receding-Horizon Model Predictive Control (MPC)
with unrolled horizon N=8, adjoint costate propagation, and Projected Gradient Descent (PGD)
for FB_FoodBev_Dairy_SprayDryer_FluidizedBed_Agglomeration.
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

    # 8x8 Continuous/Discrete Plant Matrices A, B
    A = [
        [0.9820, -0.0450,  0.0120,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0008,  0.9650,  0.0210,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0150, 0.0850,  0.9420,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0480,  0.9510, -0.0120,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000, -0.0220,  0.9740,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.1250,  0.0850,  0.9860,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.8950, -0.0150],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9880]
    ]

    B = [
        [0.0850, -0.0045,  0.0320, -0.0280,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0002,  0.0018, -0.0012,  0.0015,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0085, 0.0052, -0.0022,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0012,  0.0000,  0.0000, -0.0145,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0350, -0.0280,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0820,  0.0650],
        [0.0000,  0.0000,  0.6500, -0.7200,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0250,  0.0000,  0.0450,  0.0000,  0.0000,  0.0000,  0.0180]
    ]

    lines.append("(* 3.1 Initialize MPC Cost Penalty Weights & Actuator Saturation Constraints *)")
    lines.append("Q_cost[1] := 2.80;   (* x1: Chamber Bulk Air Temperature penalty *)")
    lines.append("Q_cost[2] := 4.50;   (* x2: Exhaust Absolute Humidity penalty *)")
    lines.append("Q_cost[3] := 1.20;   (* x3: Droplet Evaporative Crust Moisture penalty *)")
    lines.append("Q_cost[4] := 6.50;   (* x4: Fluid Bed Zone 1 Powder Moisture penalty (Critical Quality Attribute) *)")
    lines.append("Q_cost[5] := 2.20;   (* x5: Fluid Bed Zone 2 Powder Temperature penalty *)")
    lines.append("Q_cost[6] := 3.40;   (* x6: Powder Agglomerate Median Particle Size D50 penalty *)")
    lines.append("Q_cost[7] := 1.80;   (* x7: Chamber Static Draft Differential Pressure penalty *)")
    lines.append("Q_cost[8] := 0.90;   (* x8: Baghouse Differential Pressure penalty *)")
    lines.append("")
    lines.append("R_cost[1] := 0.250;  (* u1: Burner gas modulating valve penalty *)")
    lines.append("R_cost[2] := 0.180;  (* u2: HP feed pump flow rate penalty *)")
    lines.append("R_cost[3] := 0.120;  (* u3: Supply air intake fan VFD penalty *)")
    lines.append("R_cost[4] := 0.140;  (* u4: Exhaust draft induced fan VFD penalty *)")
    lines.append("R_cost[5] := 0.220;  (* u5: Fluid bed Zone 1 steam heater valve penalty *)")
    lines.append("R_cost[6] := 0.160;  (* u6: Fluid bed Zone 3 cooling air damper penalty *)")
    lines.append("R_cost[7] := 0.350;  (* u7: Lecithin injection dosing pump penalty *)")
    lines.append("R_cost[8] := 0.200;  (* u8: Fines recycling pneumatic blower penalty *)")
    lines.append("")
    lines.append("P_term[1] := 5.60;   (* Terminal state penalty x1 *)")
    lines.append("P_term[2] := 9.00;   (* Terminal state penalty x2 *)")
    lines.append("P_term[3] := 2.40;   (* Terminal state penalty x3 *)")
    lines.append("P_term[4] := 13.00;  (* Terminal state penalty x4 *)")
    lines.append("P_term[5] := 4.40;   (* Terminal state penalty x5 *)")
    lines.append("P_term[6] := 6.80;   (* Terminal state penalty x6 *)")
    lines.append("P_term[7] := 3.60;   (* Terminal state penalty x7 *)")
    lines.append("P_term[8] := 1.80;   (* Terminal state penalty x8 *)")
    lines.append("")
    lines.append("u_min[1] := 10.0;    u_max[1] := 100.0;   du_max[1] := 2.50;  (* u1: Gas Valve [%] *)")
    lines.append("u_min[2] := 10.0;    u_max[2] := 120.0;   du_max[2] := 3.00;  (* u2: Feed Flow [x100 L/h] *)")
    lines.append("u_min[3] := 40.0;    u_max[3] := 100.0;   du_max[3] := 2.00;  (* u3: Intake Fan [%] *)")
    lines.append("u_min[4] := 40.0;    u_max[4] := 100.0;   du_max[4] := 2.00;  (* u4: Exhaust Fan [%] *)")
    lines.append("u_min[5] := 0.0;     u_max[5] := 100.0;   du_max[5] := 4.00;  (* u5: FB Steam [%] *)")
    lines.append("u_min[6] := 0.0;     u_max[6] := 100.0;   du_max[6] := 5.00;  (* u6: FB Cooling Damper [%] *)")
    lines.append("u_min[7] := 0.0;     u_max[7] := 100.0;   du_max[7] := 3.00;  (* u7: Lecithin Pump [%] *)")
    lines.append("u_min[8] := 20.0;    u_max[8] := 100.0;   du_max[8] := 4.00;  (* u8: Fines Blower [%] *)")
    lines.append("")

    lines.append("(* 3.2 Update Reference Target Setpoints x_ref *)")
    lines.append("x_ref[1] := 85.0;                            (* Target chamber drying air temp [deg C] *)")
    lines.append("x_ref[2] := 0.0450;                          (* Target exhaust absolute humidity ratio [kg/kg] *)")
    lines.append("x_ref[3] := 9.00;                            (* Target droplet semi-moist crust moisture [%] *)")
    lines.append("x_ref[4] := rTargetPowderMoisture_pct;       (* Target final powder moisture setpoint [%] *)")
    lines.append("x_ref[5] := 62.0;                            (* Target fluid bed Zone 2 powder temperature [deg C] *)")
    lines.append("x_ref[6] := 280.0;                           (* Target agglomerate median particle size D50 [um] *)")
    lines.append("x_ref[7] := -80.0;                           (* Target chamber static draft differential vacuum [Pa] *)")
    lines.append("x_ref[8] := 1150.0;                          (* Target baghouse filter differential pressure [Pa] *)")
    lines.append("")

    lines.append("IF bCmdMPCEnable AND (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN")
    lines.append("    (* 3.3 Seed Prediction Trajectory from Current State-Space Observer *)")
    for i in range(8):
        lines.append(f"    x_traj[0, {i+1}] := x_state[{i+1}];")
    lines.append("")
    lines.append("    (* Warm-start input trajectory from current applied control u_ctrl *)")
    for k in range(8):
        for m in range(8):
            lines.append(f"    u_traj[{k}, {m+1}] := u_ctrl[{m+1}];")
    lines.append("")

    lines.append("    (* 3.4 Unrolled Projected Gradient Descent (PGD) Optimization: 4 Complete Iterations *)")
    for it in range(1, 5):
        lines.append(f"    (* -------------------- PGD OPTIMIZATION ITERATION {it} OF 4 -------------------- *)")
        lines.append(f"    (* Step {it}.1: Forward State Propagation x_traj[k+1] = A * x_traj[k] + B * u_traj[k] *)")
        for k in range(8):
            for i in range(8):
                terms_a = [f"(A_mat[{i+1}, {j+1}] * x_traj[{k}, {j+1}])" for j in range(8) if abs(A[i][j]) > 1e-5]
                terms_b = [f"(B_mat[{i+1}, {m+1}] * u_traj[{k}, {m+1}])" for m in range(8) if abs(B[i][m]) > 1e-5]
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
                terms_at = [f"(A_mat[{j+1}, {i+1}] * lambda_costate[{k+1}, {j+1}])" for j in range(8) if abs(A[j][i]) > 1e-5]
                terms_all = [f"(Q_cost[{i+1}] * (x_traj[{k}, {i+1}] - x_ref[{i+1}]))"] + terms_at
                expr = " + ".join(terms_all)
                lines.append(f"    lambda_costate[{k}, {i+1}] := {expr};")
        lines.append("")

        lines.append(f"    (* Step {it}.4: Gradient Evaluation & Projected Actuator Update: grad_u = R*u + B^T*lambda *)")
        for k in range(8):
            for m in range(8):
                terms_bt = [f"(B_mat[{i+1}, {m+1}] * lambda_costate[{k+1}, {i+1}])" for i in range(8) if abs(B[i][m]) > 1e-5]
                terms_grad = [f"(R_cost[{m+1}] * u_traj[{k}, {m+1}])"] + terms_bt
                expr_grad = " + ".join(terms_grad)
                lines.append(f"    grad_u[{k}, {m+1}] := {expr_grad};")
                lines.append(f"    u_traj[{k}, {m+1}] := LIMIT(u_min[{m+1}], u_traj[{k}, {m+1}] - (rMPCGradStep * grad_u[{k}, {m+1}]), u_max[{m+1}]);")
        lines.append("")

    lines.append("    (* 3.5 Extract Receding Horizon Optimal Actuator Commands (Stage k=0) with Slew Limiting *)")
    lines.append("    (* Actuator 1: Direct-Fired Burner Gas Modulating Valve [%] *)")
    lines.append("    rBurnerGasValveCmd_pct := LIMIT(rBurnerGasValveCmd_pct - du_max[1], u_traj[0, 1], rBurnerGasValveCmd_pct + du_max[1]);")
    lines.append("    (* Actuator 2: High-Pressure Feed Pump Flow Rate [L/h] *)")
    lines.append("    rFeedConcentrateFlow_Lh := LIMIT(rFeedConcentrateFlow_Lh - (du_max[2] * 100.0), u_traj[0, 2] * 100.0, rFeedConcentrateFlow_Lh + (du_max[2] * 100.0));")
    lines.append("    (* Actuator 3: Fresh Air Supply Intake Fan VFD [%] *)")
    lines.append("    rIntakeAirFanCmd_pct := LIMIT(rIntakeAirFanCmd_pct - du_max[3], u_traj[0, 3], rIntakeAirFanCmd_pct + du_max[3]);")
    lines.append("    (* Actuator 4: Chamber Induced Draft Exhaust Fan VFD [%] *)")
    lines.append("    rExhaustDraftFanCmd_pct := LIMIT(rExhaustDraftFanCmd_pct - du_max[4], u_traj[0, 4], rExhaustDraftFanCmd_pct + du_max[4]);")
    lines.append("    (* Actuator 5: Fluid Bed Zone 1 Secondary Steam Heater Valve [%] *)")
    lines.append("    rFluidBedZ1SteamValveCmd_pct := LIMIT(rFluidBedZ1SteamValveCmd_pct - du_max[5], u_traj[0, 5], rFluidBedZ1SteamValveCmd_pct + du_max[5]);")
    lines.append("    (* Actuator 6: Fluid Bed Zone 3 Chilled Air Damper [%] *)")
    lines.append("    rFluidBedZ3CoolingDamperCmd_pct := LIMIT(rFluidBedZ3CoolingDamperCmd_pct - du_max[6], u_traj[0, 6], rFluidBedZ3CoolingDamperCmd_pct + du_max[6]);")
    lines.append("    (* Actuator 7: Lecithin Injection Dosing Pump [%] *)")
    lines.append("    rLecithinDosingPumpCmd_pct := LIMIT(rLecithinDosingPumpCmd_pct - du_max[7], u_traj[0, 7], rLecithinDosingPumpCmd_pct + du_max[7]);")
    lines.append("    (* Actuator 8: Fines Recycling Pneumatic Blower VFD [%] *)")
    lines.append("    rFinesBlowerSpeedCmd_pct := LIMIT(rFinesBlowerSpeedCmd_pct - du_max[8], u_traj[0, 8], rFinesBlowerSpeedCmd_pct + du_max[8]);")
    lines.append("ELSE")
    lines.append("    (* Feedforward Baseline Control when MPC is Disabled or Machine Not in Execute *)")
    lines.append("    IF (nPackMLStateCurrent = 6 (* EXECUTE *)) THEN")
    lines.append("        rBurnerGasValveCmd_pct          := 65.0;")
    lines.append("        rIntakeAirFanCmd_pct            := 82.0;")
    lines.append("        rExhaustDraftFanCmd_pct         := 85.0;")
    lines.append("        rFluidBedZ1SteamValveCmd_pct    := 55.0;")
    lines.append("        rFluidBedZ3CoolingDamperCmd_pct := 40.0;")
    lines.append("        rLecithinDosingPumpCmd_pct      := 35.0;")
    lines.append("        rFinesBlowerSpeedCmd_pct        := 50.0;")
    lines.append("    ELSE")
    lines.append("        rBurnerGasValveCmd_pct          := 15.0; (* Warm standby flame *)")
    lines.append("        rIntakeAirFanCmd_pct            := 45.0; (* Standby purge flow *)")
    lines.append("        rExhaustDraftFanCmd_pct         := 48.0;")
    lines.append("        rFluidBedZ1SteamValveCmd_pct    := 0.0;")
    lines.append("        rFluidBedZ3CoolingDamperCmd_pct := 0.0;")
    lines.append("        rLecithinDosingPumpCmd_pct      := 0.0;")
    lines.append("        rFinesBlowerSpeedCmd_pct        := 0.0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p4 = generate_p4_mpc_controller()
    print(f"p4_mpc_controller generated: {len(p4):,} characters")
