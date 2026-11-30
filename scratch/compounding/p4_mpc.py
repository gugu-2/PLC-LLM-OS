"""
Module: p4_mpc.py
Generates Phase 3 of execution: Receding-Horizon Model Predictive Control (MPC)
Horizon N=8, unrolled forward state trajectories, quadratic cost evaluations,
backward adjoint costate recursion (Lambda), gradient computation w.r.t control inputs,
unrolled Projected Gradient Descent (PGD) with slew rate limits and box constraints,
and actuator command mapping.
"""

def generate_p4_mpc() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, HORIZON N=8)                     *)")
    lines.append("(* UNROLLED FORWARD STATE TRAJECTORY & BACKWARD ADJOINT COSTATE RECURSION                    *)")
    lines.append("(* PROJECTED GRADIENT DESCENT (PGD) WITH SLEW-RATE LIMITS & CAVITATION MITIGATION           *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    # Section 3.1: Initialization of initial trajectory condition X[0, :]
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.1: MPC INITIAL STATE SEEDING (X[0, :] = Current State x[k])                     *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    for s in range(8):
        lines.append(f"rMPC_PredX[0, {s}] := rState_x[{s}];")
    lines.append("")

    # Section 3.2: Seed initial control move trajectory U[0..7, :] from previous moves / setpoints
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.2: MPC WARM-START CONTROL TRAJECTORY SEEDING                                    *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* Step k={k} Control Horizon Seeding *)")
        lines.append(f"rMPC_CtrlU[{k}, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)")
        lines.append(f"rMPC_CtrlU[{k}, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)")
        lines.append(f"rMPC_CtrlU[{k}, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)")
        lines.append(f"rMPC_CtrlU[{k}, 3] := 85.0; (* Vacuum valve nominal position [%] *)")
        lines.append(f"rMPC_CtrlU[{k}, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)")
    lines.append("")

    # Section 3.3: Unrolled Forward State Propagation for Horizon N=8
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.3: UNROLLED FORWARD STATE TRAJECTORY PREDICTION (k = 0..7)                     *)")
    lines.append("(* X[k+1, i] = sum_j ( A[i, j] * X[k, j] ) + sum_m ( B[i, m] * U[k, m] )                   *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* === FORWARD STEP k = {k} -> PREDICT STEP k = {k+1} === *)")
        for i in range(8):
            terms_A = [f"(rMatA[{i}, {j}] * rMPC_PredX[{k}, {j}])" for j in range(8)]
            terms_B = [f"(rMatB[{i}, {m}] * rMPC_CtrlU[{k}, {m}])" for m in range(5)]
            part1 = " + ".join(terms_A[:4])
            part2 = " + ".join(terms_A[4:])
            part3 = " + ".join(terms_B)
            lines.append(f"rMPC_PredX[{k+1}, {i}] := {part1} +")
            lines.append(f"                         {part2} +")
            lines.append(f"                         {part3};")
        lines.append("")

    # Section 3.4: Cumulative Quadratic Objective Functional Evaluation
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.4: CUMULATIVE QUADRATIC OBJECTIVE FUNCTIONAL J                                  *)")
    lines.append("(* J = sum_{k=0}^{7} [ (X_k - X_sp)^T * Q * (X_k - X_sp) + (U_k - U_prev)^T * R * (U_k - U_prev) ] + (X_8 - X_sp)^T * P * (X_8 - X_sp) *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("rMPC_TotalCost := 0.0;")
    for k in range(8):
        lines.append(f"(* Step k={k} Quadratic Stage Cost *)")
        for s in range(8):
            lines.append(f"rTempDelta := rMPC_PredX[{k}, {s}] - rState_xSp[{s}];")
            lines.append(f"rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[{s}] * rTempDelta * rTempDelta);")
        for m in range(5):
            lines.append(f"rTempDelta := rMPC_CtrlU[{k}, {m}] - rInput_uPrev[{m}];")
            lines.append(f"rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[{m}] * rTempDelta * rTempDelta);")
        lines.append("")
    lines.append("(* Terminal Horizon Cost at k=8 with Terminal Penalty Matrix P *)")
    for s in range(8):
        lines.append(f"rTempDelta := rMPC_PredX[8, {s}] - rState_xSp[{s}];")
        lines.append(f"rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[{s}] * rTempDelta * rTempDelta);")
    lines.append("")

    # Section 3.5: Backward Adjoint Costate Recursion (Lambda_k)
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.5: UNROLLED BACKWARD ADJOINT COSTATE RECURSION (Lambda_k)                       *)")
    lines.append("(* Terminal Condition: Lambda[8, i] = 2 * P[i] * (X[8, i] - X_sp[i])                        *)")
    lines.append("(* Recursion: Lambda[k, i] = 2 * Q[i] * (X[k, i] - X_sp[i]) + sum_j ( A[j, i] * Lambda[k+1, j] ) *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* Terminal Costate Initialization at k=8 *)")
    for s in range(8):
        lines.append(f"rMPC_AdjointLam[8, {s}] := 2.0 * rMPC_WeightP[{s}] * (rMPC_PredX[8, {s}] - rState_xSp[{s}]);")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"(* Backward Adjoint Step k = {k} *)")
        for i in range(8):
            terms_AT = [f"(rMatA[{j}, {i}] * rMPC_AdjointLam[{k+1}, {j}])" for j in range(8)]
            part1 = f"(2.0 * rMPC_WeightQ[{i}] * (rMPC_PredX[{k}, {i}] - rState_xSp[{i}]))"
            part2 = " + ".join(terms_AT[:4])
            part3 = " + ".join(terms_AT[4:])
            lines.append(f"rMPC_AdjointLam[{k}, {i}] := {part1} +")
            lines.append(f"                            {part2} +")
            lines.append(f"                            {part3};")
        lines.append("")

    # Section 3.6: Unrolled Gradient Computation w.r.t Control Moves
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.6: UNROLLED COST GRADIENT EVALUATION dJ / dU[k, m]                              *)")
    lines.append("(* grad_U[k, m] = 2 * R[m] * (U[k, m] - U_prev[m]) + sum_j ( B[j, m] * Lambda[k+1, j] )     *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* Step k={k} Gradient Vectors for 5 Actuator Channels *)")
        for m in range(5):
            terms_B = [f"(rMatB[{j}, {m}] * rMPC_AdjointLam[{k+1}, {j}])" for j in range(8)]
            part1 = f"(2.0 * rMPC_WeightR[{m}] * (rMPC_CtrlU[{k}, {m}] - rInput_uPrev[{m}]))"
            part2 = " + ".join(terms_B[:4])
            part3 = " + ".join(terms_B[4:])
            lines.append(f"rMPC_GradU[{k}, {m}] := {part1} +")
            lines.append(f"                        {part2} +")
            lines.append(f"                        {part3};")
        lines.append("")

    # Section 3.7: Unrolled Projected Gradient Descent (PGD) Iterations
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.7: PROJECTED GRADIENT DESCENT ITERATIONS WITH SATURATION & SLEW BOUNDS          *)")
    lines.append("(* U_new = Proj( U_old - alpha * grad_U )                                                    *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    for it in range(1, 2):  # 1 comprehensive unrolled optimization pass
        lines.append(f"(* ==================== PGD OPTIMIZATION UPDATE PASS ==================== *)")
        for k in range(8):
            for m in range(5):
                lines.append(f"(* Step k={k}, Input m={m} Update *)")
                lines.append(f"rTempSat := rMPC_CtrlU[{k}, {m}] - (rMPC_AlphaPGD * rMPC_GradU[{k}, {m}]);")
                lines.append(f"IF (rTempSat < rMPC_MinU[{m}]) THEN rTempSat := rMPC_MinU[{m}];")
                lines.append(f"ELSIF (rTempSat > rMPC_MaxU[{m}]) THEN rTempSat := rMPC_MaxU[{m}]; END_IF;")
                lines.append(f"rTempDelta := rTempSat - rInput_uPrev[{m}];")
                lines.append(f"IF (rTempDelta > rMPC_SlewLimU[{m}]) THEN rTempSat := rInput_uPrev[{m}] + rMPC_SlewLimU[{m}];")
                lines.append(f"ELSIF (rTempDelta < -rMPC_SlewLimU[{m}]) THEN rTempSat := rInput_uPrev[{m}] - rMPC_SlewLimU[{m}]; END_IF;")
                lines.append(f"rMPC_CtrlU[{k}, {m}] := rTempSat;")
                lines.append("")

    # Section 3.8: Optimal Actuator Output Dispatching & Cavitation Protection
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.8: OPTIMAL ACTUATOR DISPATCHING (APPLYING U[0, :] TO PHYSICAL OUTPUTS)          *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* Net Barrel Thermal Command Distribution (u[0]) across 12 zones *)")
    lines.append("rTempAcc := rMPC_CtrlU[0, 0]; (* Optimized average thermal command [%] *)")
    for z in range(1, 13):
        lines.append(f"(* Barrel Zone {z:02d} Temperature Error Balancing *)")
        lines.append(f"rTempDelta := rBarrelZ{z:02d}_SpTemp - rBarrelZ{z:02d}_ActTemp;")
        lines.append(f"IF (rTempDelta > 0.5) THEN")
        lines.append(f"    rBarrelZ{z:02d}_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);")
        lines.append(f"    IF (rBarrelZ{z:02d}_HeatCmd > 100.0) THEN rBarrelZ{z:02d}_HeatCmd := 100.0; END_IF;")
        lines.append(f"    IF (rBarrelZ{z:02d}_HeatCmd < 0.0) THEN rBarrelZ{z:02d}_HeatCmd := 0.0; END_IF;")
        lines.append(f"    rBarrelZ{z:02d}_CoolCmd := 0.0;")
        lines.append(f"ELSIF (rTempDelta < -0.5) THEN")
        lines.append(f"    rBarrelZ{z:02d}_HeatCmd := 0.0;")
        lines.append(f"    rBarrelZ{z:02d}_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);")
        lines.append(f"    IF (rBarrelZ{z:02d}_CoolCmd > 100.0) THEN rBarrelZ{z:02d}_CoolCmd := 100.0; END_IF;")
        lines.append(f"    IF (rBarrelZ{z:02d}_CoolCmd < 0.0) THEN rBarrelZ{z:02d}_CoolCmd := 0.0; END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    rBarrelZ{z:02d}_HeatCmd := 0.0;")
        lines.append(f"    rBarrelZ{z:02d}_CoolCmd := 0.0;")
        lines.append(f"END_IF;")
    lines.append("")

    lines.append("(* Extruder Screw Speed Command (u[1]) *)")
    lines.append("rMainScrew_SpeedCmd := rMPC_CtrlU[0, 1];")
    lines.append("IF (rMainScrew_SpeedCmd > 1200.0) THEN")
    lines.append("    rMainScrew_SpeedCmd := 1200.0;")
    lines.append("ELSIF (rMainScrew_SpeedCmd < 0.0) THEN")
    lines.append("    rMainScrew_SpeedCmd := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Multi-Component Gravimetric Dosing Feeder Bank Dispatching (u[2]) *)")
    lines.append("rTempAcc := rMPC_CtrlU[0, 2]; (* Total mass throughput rate setpoint [kg/h] *)")
    lines.append("(* Formulated Recipe Fractions: 68% Base Resin, 25% Glass Fiber, 2% Liquid, 5% Compatibilizer *)")
    lines.append("rFeeder1_DosingRateCmd := rTempAcc * 0.680; (* Base polymer resin [kg/h] *)")
    lines.append("rFeeder2_DosingRateCmd := rTempAcc * 0.250; (* Glass roving side-feeder [kg/h] *)")
    lines.append("rFeeder3_DosingRateCmd := rTempAcc * 0.020; (* Liquid antioxidant / lubricant [kg/h] *)")
    lines.append("rFeeder4_DosingRateCmd := rTempAcc * 0.050; (* Maleic anhydride functional compatibilizer [kg/h] *)")
    lines.append("")

    lines.append("(* Vacuum Control Valve Command (u[3]) *)")
    lines.append("rVacuumValve_Cmd := rMPC_CtrlU[0, 3];")
    lines.append("IF (rVacuumValve_Cmd > 100.0) THEN rVacuumValve_Cmd := 100.0; END_IF;")
    lines.append("IF (rVacuumValve_Cmd < 0.0) THEN rVacuumValve_Cmd := 0.0; END_IF;")
    lines.append("")

    lines.append("(* Gear Pump Servo Speed Command (u[4]) with Anti-Cavitation Suction Protection *)")
    lines.append("rGearPump_SpeedCmd := rMPC_CtrlU[0, 4];")
    lines.append("(* Active Cavitation Override: If suction pressure drops below 18 bar, immediately throttle pump *)")
    lines.append("IF (rTMR_MeltPressSuct_VotedVal < 18.0) THEN")
    lines.append("    rGearPump_SpeedCmd := rGearPump_SpeedCmd * 0.65; (* Cut speed by 35% *)")
    lines.append("    IF (rTMR_MeltPressSuct_VotedVal < 12.0) THEN")
    lines.append("        rGearPump_SpeedCmd := 10.0; (* Minimum crawl speed to prevent bearing damage *)")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("IF (rGearPump_SpeedCmd > 180.0) THEN rGearPump_SpeedCmd := 180.0; END_IF;")
    lines.append("IF (rGearPump_SpeedCmd < 0.0) THEN rGearPump_SpeedCmd := 0.0; END_IF;")
    lines.append("")

    lines.append("(* Store Previous Actuator Commands for Slew Rate Filtering Next Scan *)")
    for m in range(5):
        lines.append(f"rInput_uPrev[{m}] := rMPC_CtrlU[0, {m}];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    st_text = generate_p4_mpc()
    print(f"P4 generated. Length: {len(st_text)} characters, Lines: {st_text.count(chr(10)) + 1}")
