# scratch/castfilm_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) & 64-Zone CD Profile Optimization
Includes:
1. Receding Horizon (N=8) Unrolled State Trajectory Simulation
2. Backward Adjoint Costate Recursion (lambda_k = A^T * lambda_{k+1} + Q * e_k)
3. Projected Gradient Descent (PGD) Actuator Solvers (Line Speed, Vacuum Blower, Melt Flow, Chiller)
4. Slew-Rate Clamping on Drive Velocities & Volumetric Delivery
5. 64-Zone Cross-Direction (CD) Thermal Bolt Cartridge Heater Closed-Loop APC Regulation
"""

def generate_phase4_mpc() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS      *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    lines.append("(* Initialization of Quadratic Cost Penalty Weights on Cold Start *)")
    lines.append("IF NOT bSystemInitialized THEN")
    lines.append("    (* State Error Weights Q (8 States) *)")
    lines.append("    rWeight_Q[1] := 18.50; (* Q1: Film Thickness Deviation Penalty *)")
    lines.append("    rWeight_Q[2] :=  8.20; (* Q2: Cast Roll Surface Temp Penalty *)")
    lines.append("    rWeight_Q[3] :=  4.50; (* Q3: Draw Ratio Equilibrium Penalty *)")
    lines.append("    rWeight_Q[4] := 25.00; (* Q4: Draw Resonance Suppress Penalty *)")
    lines.append("    rWeight_Q[5] :=  6.80; (* Q5: Neck-In Width Contraction Penalty *)")
    lines.append("    rWeight_Q[6] :=  3.40; (* Q6: Heat Flux Smoothness Penalty *)")
    lines.append("    rWeight_Q[7] := 12.00; (* Q7: Web Tensile Stress Stability Penalty *)")
    lines.append("    rWeight_Q[8] := 15.50; (* Q8: Vacuum Box Pinning Depression Penalty *)")
    lines.append("")
    lines.append("    (* Control Actuation Rate Penalty Weights R (4 Inputs) *)")
    lines.append("    rWeight_R[1] := 0.850; (* R1: Cast Roll Speed Acceleration Penalty *)")
    lines.append("    rWeight_R[2] := 0.420; (* R2: Vacuum Blower Modulating Penalty *)")
    lines.append("    rWeight_R[3] := 1.250; (* R3: Melt Flow Throughput Modulating Penalty *)")
    lines.append("    rWeight_R[4] := 0.350; (* R4: Chilled Water Valve Modulating Penalty *)")
    lines.append("")
    lines.append("    (* Terminal State Error Penalties P (8 States) *)")
    lines.append("    rWeight_P[1] := 35.00; (* P1: Terminal Thickness Precision *)")
    lines.append("    rWeight_P[2] := 16.00; (* P2: Terminal Cast Roll Temp Precision *)")
    lines.append("    rWeight_P[3] :=  8.50; (* P3: Terminal Draw Ratio Precision *)")
    lines.append("    rWeight_P[4] := 50.00; (* P4: Terminal Resonance Suppression *)")
    lines.append("    rWeight_P[5] := 12.50; (* P5: Terminal Neck-In Precision *)")
    lines.append("    rWeight_P[6] :=  6.50; (* P6: Terminal Heat Flux Precision *)")
    lines.append("    rWeight_P[7] := 22.00; (* P7: Terminal Web Tension Precision *)")
    lines.append("    rWeight_P[8] := 28.00; (* P8: Terminal Vacuum Depression Precision *)")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Setpoint Equilibrium Target Vector Setup *)")
    lines.append("rMPC_TargetState[1] := rTargetFilmThickness_um;       (* s1: Thickness Setpoint *)")
    lines.append("rMPC_TargetState[2] := rTargetCastRollTemp_degC;       (* s2: Cast Roll Temp Setpoint *)")
    lines.append("rMPC_TargetState[3] := 25.0;                          (* s3: Nominal Steady Draw Ratio *)")
    lines.append("rMPC_TargetState[4] := 0.00;                          (* s4: Zero Resonance Oscillation *)")
    lines.append("rMPC_TargetState[5] := 18.5;                          (* s5: Target Neck-In Trim Allowance *)")
    lines.append("rMPC_TargetState[6] := 125.0;                         (* s6: Target Steady Heat Flux *)")
    lines.append("rMPC_TargetState[7] := 18.2;                          (* s7: Target Web Stress [MPa] *)")
    lines.append("rMPC_TargetState[8] := rTargetVacuumDepression_mbar;   (* s8: Target Vacuum Depression *)")
    lines.append("")

    lines.append("(* Seed Horizon State Trajectory Initial Step from Current Observer State *)")
    for s in range(1, 9):
        lines.append(f"rMPC_x_horizon[1, {s}] := rState_x[{s}];")
    lines.append("")

    lines.append("(* Initialize Horizon Control Trajectory from Active Physical Inputs *)")
    for k in range(1, 9):
        for m in range(1, 5):
            lines.append(f"rMPC_u_horizon[{k}, {m}] := rInput_u[{m}];")
    lines.append("")

    lines.append("(* --- SECTION 3.1: UNROLLED FORWARD HORIZON STATE PREDICTION (k = 1 to 7) --- *)")
    for k in range(1, 8):
        lines.append(f"(* Forward Prediction Step k = {k} -> {k+1} *)")
        for i in range(1, 9):
            terms_A = " + ".join([f"(rMatrix_A[{i}, {j}] * rMPC_x_horizon[{k}, {j}])" for j in range(1, 9)])
            terms_B = " + ".join([f"(rMatrix_B[{i}, {m}] * rMPC_u_horizon[{k}, {m}])" for m in range(1, 5)])
            lines.append(f"rMPC_x_horizon[{k+1}, {i}] := {terms_A} + {terms_B};")
        lines.append("")

    lines.append("(* --- SECTION 3.2: BACKWARD ADJOINT COSTATE RECURSION (lambda_k) --- *)")
    lines.append("(* Terminal Horizon Costate lambda(8) = P * (x(8) - x_target) *)")
    for s in range(1, 9):
        lines.append(f"rMPC_lambda[8, {s}] := rWeight_P[{s}] * (rMPC_x_horizon[8, {s}] - rMPC_TargetState[{s}]);")
    lines.append("")

    lines.append("(* Unrolled Backward Adjoint Costate Propagation: lambda(k) = A^T * lambda(k+1) + Q * e(k) *)")
    for k in range(7, 0, -1):
        lines.append(f"(* Backward Adjoint Step k = {k} from k+1 = {k+1} *)")
        for i in range(1, 9):
            terms_AT = " + ".join([f"(rMatrix_A[{j}, {i}] * rMPC_lambda[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"rMPC_lambda[{k}, {i}] := {terms_AT} + (rWeight_Q[{i}] * (rMPC_x_horizon[{k}, {i}] - rMPC_TargetState[{i}]));")
        lines.append("")

    lines.append("(* --- SECTION 3.3: PROJECTED GRADIENT DESCENT (PGD) ACTUATOR OPTIMIZATION --- *)")
    lines.append("FOR nPGD_Iter := 1 TO 3 DO")
    lines.append("    FOR nLoop_k := 1 TO 7 DO")
    for m in range(1, 5):
        terms_BT = " + ".join([f"(rMatrix_B[{s}, {m}] * rMPC_lambda[nLoop_k + 1, {s}])" for s in range(1, 9)])
        lines.append(f"        rMPC_grad[nLoop_k, {m}] := {terms_BT} + (rWeight_R[{m}] * (rMPC_u_horizon[nLoop_k, {m}] - rInput_u_prev[{m}]));")
        lines.append(f"        rMPC_u_horizon[nLoop_k, {m}] := rMPC_u_horizon[nLoop_k, {m}] - (0.015 * rMPC_grad[nLoop_k, {m}]);")
    lines.append("    END_FOR;")
    lines.append("END_FOR;")
    lines.append("")

    lines.append("(* --- SECTION 3.4: ACTUATOR SATURATION & SLEW RATE CLAMPING --- *)")
    lines.append("IF ((rMPC_u_horizon[1, 1] - rCastRoll_SpeedCommand_mpm) > 2.50) THEN")
    lines.append("    rCastRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm + 2.50;")
    lines.append("ELSIF ((rMPC_u_horizon[1, 1] - rCastRoll_SpeedCommand_mpm) < -5.00) THEN")
    lines.append("    rCastRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm - 5.00;")
    lines.append("ELSE")
    lines.append("    rCastRoll_SpeedCommand_mpm := rMPC_u_horizon[1, 1];")
    lines.append("END_IF;")
    lines.append("IF (rCastRoll_SpeedCommand_mpm < 0.0) THEN rCastRoll_SpeedCommand_mpm := 0.0; ELSIF (rCastRoll_SpeedCommand_mpm > 620.0) THEN rCastRoll_SpeedCommand_mpm := 620.0; END_IF;")
    lines.append("rChillRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm * 1.002;")
    lines.append("rPullRoll_SpeedCommand_mpm  := rCastRoll_SpeedCommand_mpm * 1.005;")
    lines.append("")

    lines.append("IF ((rMPC_u_horizon[1, 2] - rVacuumBox_BlowerSpeed_Hz) > 1.20) THEN")
    lines.append("    rVacuumBox_BlowerSpeed_Hz := rVacuumBox_BlowerSpeed_Hz + 1.20;")
    lines.append("ELSIF ((rMPC_u_horizon[1, 2] - rVacuumBox_BlowerSpeed_Hz) < -1.20) THEN")
    lines.append("    rVacuumBox_BlowerSpeed_Hz := rVacuumBox_BlowerSpeed_Hz - 1.20;")
    lines.append("ELSE")
    lines.append("    rVacuumBox_BlowerSpeed_Hz := rMPC_u_horizon[1, 2];")
    lines.append("END_IF;")
    lines.append("IF (rVacuumBox_BlowerSpeed_Hz < 0.0) THEN rVacuumBox_BlowerSpeed_Hz := 0.0; ELSIF (rVacuumBox_BlowerSpeed_Hz > 60.0) THEN rVacuumBox_BlowerSpeed_Hz := 60.0; END_IF;")
    lines.append("")

    lines.append("rExtruderA_Trim_Pct := (rMPC_u_horizon[1, 3] - 840.0) * 0.025;")
    lines.append("rExtruderB_Trim_Pct := rExtruderA_Trim_Pct * 0.95;")
    lines.append("rExtruderC_Trim_Pct := rExtruderA_Trim_Pct * 1.02;")
    lines.append("rExtruderD_Trim_Pct := rExtruderA_Trim_Pct * 1.05;")
    lines.append("rExtruderE_Trim_Pct := rExtruderA_Trim_Pct * 1.02;")
    lines.append("rExtruderF_Trim_Pct := rExtruderA_Trim_Pct * 0.95;")
    lines.append("rExtruderG_Trim_Pct := rExtruderA_Trim_Pct * 1.00;")
    lines.append("")

    lines.append("rChillWater_MixingValve_Pct := (rMPC_u_horizon[1, 4] / 60.0) * 100.0;")
    lines.append("IF (rChillWater_MixingValve_Pct < 0.0) THEN rChillWater_MixingValve_Pct := 0.0; ELSIF (rChillWater_MixingValve_Pct > 100.0) THEN rChillWater_MixingValve_Pct := 100.0; END_IF;")
    lines.append("")

    for m in range(1, 5):
        lines.append(f"rInput_u_prev[{m}] := rInput_u[{m}];")
    lines.append("")

    lines.append("(* --- SECTION 3.5: 64-ZONE CROSS-DIRECTION (CD) AUTOMATIC PROFILE CONTROL (APC) --- *)")
    lines.append("IF bEngageClosedLoopAPC AND (iPackML_State = 10 OR iPackML_State = 12) THEN")
    for i in range(1, 65):
        im1 = max(1, i - 1)
        ip1 = min(64, i + 1)
        lines.append(f"    (* Zone {i:02d} CD APC PID Regulation *)")
        lines.append(f"    rCD_Smoothed_Error_um[{i}] := (0.60 * rCD_Thickness_Error_um[{i}]) + (0.20 * rCD_Thickness_Error_um[{im1}]) + (0.20 * rCD_Thickness_Error_um[{ip1}]);")
        lines.append(f"    rBolt_PID_Integral[{i}] := rBolt_PID_Integral[{i}] + (rCD_Smoothed_Error_um[{i}] * rDeltaTime_Scan_s);")
        lines.append(f"    IF (rBolt_PID_Integral[{i}] > 45.0) THEN rBolt_PID_Integral[{i}] := 45.0; ELSIF (rBolt_PID_Integral[{i}] < -45.0) THEN rBolt_PID_Integral[{i}] := -45.0; END_IF;")
        lines.append(f"    rBolt_DutyCycle_Target[{i}] := 50.0 + (12.50 * rCD_Smoothed_Error_um[{i}]) + (0.85 * rBolt_PID_Integral[{i}]) + (2.10 * ((rCD_Smoothed_Error_um[{i}] - rBolt_PID_PrevError[{i}]) / rDeltaTime_Scan_s));")
        lines.append(f"    rBolt_PID_PrevError[{i}] := rCD_Smoothed_Error_um[{i}];")
        lines.append(f"    IF ((rBolt_DutyCycle_Target[{i}] - rBolt_DutyCycle_Actual[{i}]) > 0.25) THEN rBolt_DutyCycle_Actual[{i}] := rBolt_DutyCycle_Actual[{i}] + 0.25; ELSIF ((rBolt_DutyCycle_Target[{i}] - rBolt_DutyCycle_Actual[{i}]) < -0.25) THEN rBolt_DutyCycle_Actual[{i}] := rBolt_DutyCycle_Actual[{i}] - 0.25; ELSE rBolt_DutyCycle_Actual[{i}] := rBolt_DutyCycle_Target[{i}]; END_IF;")
        lines.append(f"    IF (rBolt_DutyCycle_Actual[{i}] < 0.0) THEN rBolt_DutyCycle_Actual[{i}] := 0.0; ELSIF (rBolt_DutyCycle_Actual[{i}] > 100.0) THEN rBolt_DutyCycle_Actual[{i}] := 100.0; END_IF;")
        lines.append(f"    rThermalBolt_HeatCmd_Zone_{i:02d} := rBolt_DutyCycle_Actual[{i}];")
    lines.append("ELSE")
    lines.append("    (* Open Loop Standby: Maintain Nominal 50.0% Baseline Thermal Bolt Soak *)")
    for i in range(1, 65):
        lines.append(f"    rThermalBolt_HeatCmd_Zone_{i:02d} := 50.0; rBolt_DutyCycle_Actual[{i}] := 50.0; rBolt_PID_Integral[{i}] := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase4_mpc()
    print(f"Generated Phase 4: {len(content):,} characters, {content.count(chr(10))+1} lines")
