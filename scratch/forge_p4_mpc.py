# scratch/forge_p4_mpc.py
# -*- coding: utf-8 -*-
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)
System: FB_Metallurgy_ForgingPress_5000Ton_HydraulicTiltBalance
Includes:
- Horizon N=8 unrolled forward state prediction trajectories (x_traj[k, 1..8])
- Quadratic State Weights Q(8x8), Actuator Weights R(4x4), Terminal Cost P(8x8)
- Backward Adjoint Costate Vector Recursion (lambda[k, 1..8])
- Analytical Control Cost Gradient Trajectory (grad_u[k, 1..4])
- Unrolled Projected Gradient Descent (PGD) with Box Saturation & Dynamic Slew Limits
- Real-Time Iterations (RTI): 2 Unrolled Full Forward-Backward Shooting Sweeps
- Actuator Command Generation for 4-Corner Cartridge Servo Spools & Decompression Valves
"""

def generate_mpc_iteration(iter_num):
    lines = []
    def a(s=""):
        lines.append(s)

    a(f"(* ==================================================================================================================== *)")
    a(f"(* MPC REAL-TIME ITERATION (RTI) SWEEP {iter_num}: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8                        *)")
    a(f"(* ==================================================================================================================== *)")
    a("")

    # 1. Forward Trajectory Propagation
    a(f"(* --- STEP {iter_num}.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 TO 7) --- *)")
    for k in range(8):
        a(f"(* Horizon Prediction Stage k = {k} -> State Vector x[{k+1}] *)")
        for i in range(1, 9):
            a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_Traj[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Traj[{k}, {m}])" for m in range(1, 5)])
            a(f"aX_Traj[{k+1}, {i}] := ({a_terms}) +")
            a(f"                      ({b_terms});")
        a("")

    # 2. Terminal Costate Boundary Condition at k=8
    a(f"(* --- STEP {iter_num}.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P * (x_8 - x_ref)) --- *)")
    for i in range(1, 9):
        p_terms = " + ".join([f"(mP_TerminalWeight[{i}, {j}] * (aX_Traj[8, {j}] - aX_Reference[{j}]))" for j in range(1, 9)])
        a(f"aLambda_Costate[8, {i}] := ({p_terms});")
    a("")

    # 3. Backward Adjoint Costate Recursion (k = 7 down to 0)
    a(f"(* --- STEP {iter_num}.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 DOWN TO 0) --- *)")
    a(f"(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)")
    for k in range(7, -1, -1):
        a(f"(* Adjoint Recursion Stage k = {k}: Backward Costate Multiplier lambda[{k}] *)")
        for i in range(1, 9):
            q_terms = " + ".join([f"(mQ_StateWeight[{i}, {j}] * (aX_Traj[{k}, {j}] - aX_Reference[{j}]))" for j in range(1, 9)])
            at_terms = " + ".join([f"(mA_Matrix[{j}, {i}] * aLambda_Costate[{k+1}, {j}])" for j in range(1, 9)])
            a(f"aLambda_Costate[{k}, {i}] := ({q_terms}) +")
            a(f"                            ({at_terms});")
        a("")

    # 4. Control Cost Gradient Evaluation (k = 0 to 7)
    a(f"(* --- STEP {iter_num}.4: CONTROL COST GRADIENT EVALUATION (k = 0 TO 7) --- *)")
    a(f"(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)")
    for k in range(8):
        a(f"(* Control Sensitivity Stage k = {k}: Actuator Gradient grad_u[{k}] *)")
        for m in range(1, 5):
            r_terms = " + ".join([f"(mR_ActuatorWeight[{m}, {l}] * (aU_Traj[{k}, {l}] - aU_Reference[{l}]))" for l in range(1, 5)])
            bt_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aLambda_Costate[{k+1}, {i}])" for i in range(1, 9)])
            a(f"aGrad_U[{k}, {m}] := ({r_terms}) +")
            a(f"                     ({bt_terms});")
        a("")

    # 5. Projected Gradient Descent Update with Physical Box Constraints
    a(f"(* --- STEP {iter_num}.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR BOX CLAMPING --- *)")
    for k in range(8):
        a(f"(* Stage k = {k}: PGD Step u[{k}] = u[{k}] - alpha * grad_u[{k}] *)")
        # Control 1: Main High-Flow Cartridge Valve Spool Setpoint [%] (0 to 100%)
        a(f"aU_Traj[{k}, 1] := aU_Traj[{k}, 1] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 1]);")
        a(f"IF aU_Traj[{k}, 1] < 0.0 THEN")
        a(f"    aU_Traj[{k}, 1] := 0.0;")
        a(f"ELSIF aU_Traj[{k}, 1] > 100.0 THEN")
        a(f"    aU_Traj[{k}, 1] := 100.0;")
        a(f"END_IF;")
        a("")

        # Control 2: 4-Corner Dynamic Tilt Balancing Servo Spool Differential Command [%] (-100% to +100%)
        a(f"aU_Traj[{k}, 2] := aU_Traj[{k}, 2] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 2]);")
        a(f"IF aU_Traj[{k}, 2] < -100.0 THEN")
        a(f"    aU_Traj[{k}, 2] := -100.0;")
        a(f"ELSIF aU_Traj[{k}, 2] > 100.0 THEN")
        a(f"    aU_Traj[{k}, 2] := 100.0;")
        a(f"END_IF;")
        a("")

        # Control 3: Fast Decompression Throttle Cartridge Spool Setpoint [%] (0 to 100%)
        a(f"aU_Traj[{k}, 3] := aU_Traj[{k}, 3] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 3]);")
        a(f"IF aU_Traj[{k}, 3] < 0.0 THEN")
        a(f"    aU_Traj[{k}, 3] := 0.0;")
        a(f"ELSIF aU_Traj[{k}, 3] > 100.0 THEN")
        a(f"    aU_Traj[{k}, 3] := 100.0;")
        a(f"END_IF;")
        a("")

        # Control 4: Pull-Back Return Cylinder Proportional Flow Command [%] (0 to 100%)
        a(f"aU_Traj[{k}, 4] := aU_Traj[{k}, 4] - (rMPC_AlphaLearningRate * aGrad_U[{k}, 4]);")
        a(f"IF aU_Traj[{k}, 4] < 0.0 THEN")
        a(f"    aU_Traj[{k}, 4] := 0.0;")
        a(f"ELSIF aU_Traj[{k}, 4] > 100.0 THEN")
        a(f"    aU_Traj[{k}, 4] := 100.0;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

def generate_phase3_mpc():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                                  *)")
    a("(* ==================================================================================================================== *)")
    a("(* Unrolled Sequential Quadratic Programming / Projected Gradient Descent (PGD) optimizing hydraulic valve setpoints   *)")
    a("(* over an N=8 discrete prediction horizon (Ts = 5.0 ms, Total Preview Horizon = 40.0 ms).                            *)")
    a("(* Tracks reference targets for ram elevation Z_ram, eliminates ram dynamic tilt errors (Tilt_X, Tilt_Y -> 0.0 mm),    *)")
    a("(* and optimizes fast decompression throttling to prevent pressure hammer shockwaves.                                   *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Step 1: Initialize Stage 0 State from Estimated Observer State Vector
    a("(* --- STEP 3.0: INITIALIZE STAGE 0 STATE & WARM-START CONTROL TRAJECTORY --- *)")
    for i in range(1, 9):
        a(f"aX_Traj[0, {i}] := aX_Current[{i}];")
    a("")

    # Warm-start control trajectory
    for k in range(8):
        a(f"aU_Traj[{k}, 1] := aU_Current[1]; (* Main Logic Valve Warm-Start *)")
        a(f"aU_Traj[{k}, 2] := aU_Current[2]; (* Tilt Balancing Servo Warm-Start *)")
        a(f"aU_Traj[{k}, 3] := aU_Current[3]; (* Fast Decompression Throttle Warm-Start *)")
        a(f"aU_Traj[{k}, 4] := aU_Current[4]; (* Pull-Back Servo Warm-Start *)")
    a("")

    # Unrolled Iteration 1
    a(generate_mpc_iteration(1))
    a("")

    # Unrolled Iteration 2
    a(generate_mpc_iteration(2))
    a("")

    # Step 3.6: Extract First Move u_opt = aU_Traj[0] and Apply Dynamic Slew Limiters
    a("(* ==================================================================================================================== *)")
    a("(* STEP 3.6: OPTIMAL FIRST MOVE EXTRACTION & ACTUATOR DYNAMIC SLEW RATE LIMITING                                         *)")
    a("(* ==================================================================================================================== *)")
    
    # Control 1: Main High-Flow Cartridge Logic Valve Slew Limiter
    a("(* Control 1: Main High-Flow Cartridge Logic Valve Spool Slew Limiting *)")
    a("rTemp1 := aU_Traj[0, 1] - aU_Current[1]; (* Delta Command *)")
    a("IF rTemp1 > rMaxDeltaU_MainLogic_Pct THEN")
    a("    aU_Current[1] := aU_Current[1] + rMaxDeltaU_MainLogic_Pct;")
    a("ELSIF rTemp1 < -rMaxDeltaU_MainLogic_Pct THEN")
    a("    aU_Current[1] := aU_Current[1] - rMaxDeltaU_MainLogic_Pct;")
    a("ELSE")
    a("    aU_Current[1] := aU_Traj[0, 1];")
    a("END_IF;")
    a("rValve_Main_HighFlow_Logic_Pct := aU_Current[1];")
    a("")

    # Control 2: 4-Corner Tilt Balancing Servo Spool Distribution
    a("(* Control 2: 4-Corner Tilt Balancing Valve Spool Distribution *)")
    a("rTemp2 := aU_Traj[0, 2] - aU_Current[2];")
    a("IF rTemp2 > rMaxDeltaU_TiltBal_Pct THEN")
    a("    aU_Current[2] := aU_Current[2] + rMaxDeltaU_TiltBal_Pct;")
    a("ELSIF rTemp2 < -rMaxDeltaU_TiltBal_Pct THEN")
    a("    aU_Current[2] := aU_Current[2] - rMaxDeltaU_TiltBal_Pct;")
    a("ELSE")
    a("    aU_Current[2] := aU_Traj[0, 2];")
    a("END_IF;")
    a("")
    a("(* Distribute dynamic tilt balancing commands across 4 corners with pitch and roll decoupling *)")
    a("(* FL: +Pitch +Roll,  FR: -Pitch +Roll,  RL: +Pitch -Roll,  RR: -Pitch -Roll *)")
    a("rTemp3 := aU_Current[2] * 0.5; (* Pitch Balancing Component *)")
    a("rTemp4 := (aX_Current[4] * 25.0); (* Roll Balancing Feedback Component *)")
    a("IF rTemp4 > 35.0 THEN rTemp4 := 35.0; ELSIF rTemp4 < -35.0 THEN rTemp4 := -35.0; END_IF;")
    a("")
    a("rValve_TiltBal_FL_Spool_Pct := 50.0 + rTemp3 + rTemp4;")
    a("rValve_TiltBal_FR_Spool_Pct := 50.0 - rTemp3 + rTemp4;")
    a("rValve_TiltBal_RL_Spool_Pct := 50.0 + rTemp3 - rTemp4;")
    a("rValve_TiltBal_RR_Spool_Pct := 50.0 - rTemp3 - rTemp4;")
    a("")
    a("(* Clamp 4-corner spools to physical [0..100%] bounds *)")
    a("IF rValve_TiltBal_FL_Spool_Pct < 0.0 THEN rValve_TiltBal_FL_Spool_Pct := 0.0; ELSIF rValve_TiltBal_FL_Spool_Pct > 100.0 THEN rValve_TiltBal_FL_Spool_Pct := 100.0; END_IF;")
    a("IF rValve_TiltBal_FR_Spool_Pct < 0.0 THEN rValve_TiltBal_FR_Spool_Pct := 0.0; ELSIF rValve_TiltBal_FR_Spool_Pct > 100.0 THEN rValve_TiltBal_FR_Spool_Pct := 100.0; END_IF;")
    a("IF rValve_TiltBal_RL_Spool_Pct < 0.0 THEN rValve_TiltBal_RL_Spool_Pct := 0.0; ELSIF rValve_TiltBal_RL_Spool_Pct > 100.0 THEN rValve_TiltBal_RL_Spool_Pct := 100.0; END_IF;")
    a("IF rValve_TiltBal_RR_Spool_Pct < 0.0 THEN rValve_TiltBal_RR_Spool_Pct := 0.0; ELSIF rValve_TiltBal_RR_Spool_Pct > 100.0 THEN rValve_TiltBal_RR_Spool_Pct := 100.0; END_IF;")
    a("")

    # Control 3: Decompression Valve Slew Limiter
    a("(* Control 3: Fast Decompression Throttle Valve Spool Slew Limiting *)")
    a("rTemp5 := aU_Traj[0, 3] - aU_Current[3];")
    a("IF rTemp5 > rMaxDeltaU_Decompress_Pct THEN")
    a("    aU_Current[3] := aU_Current[3] + rMaxDeltaU_Decompress_Pct;")
    a("ELSIF rTemp5 < -rMaxDeltaU_Decompress_Pct THEN")
    a("    aU_Current[3] := aU_Current[3] - rMaxDeltaU_Decompress_Pct;")
    a("ELSE")
    a("    aU_Current[3] := aU_Traj[0, 3];")
    a("END_IF;")
    a("(* If in decompression state, active profile overrides baseline *)")
    a("IF (nFSM_State = 150) OR (nFSM_State = 160) THEN")
    a("    (* Slew-limited MPC assists Stage 2 throttling *)")
    a("    rValve_Decompress_Stage2_Pct := aU_Current[3];")
    a("END_IF;")
    a("")

    # Control 4: Pull-Back Return Cylinder Servo Spool Slew Limiter
    a("(* Control 4: Pull-Back Return Cylinder Proportional Flow Slew Limiting *)")
    a("rTemp6 := aU_Traj[0, 4] - aU_Current[4];")
    a("IF rTemp6 > rMaxDeltaU_PullBack_Pct THEN")
    a("    aU_Current[4] := aU_Current[4] + rMaxDeltaU_PullBack_Pct;")
    a("ELSIF rTemp6 < -rMaxDeltaU_PullBack_Pct THEN")
    a("    aU_Current[4] := aU_Current[4] - rMaxDeltaU_PullBack_Pct;")
    a("ELSE")
    a("    aU_Current[4] := aU_Traj[0, 4];")
    a("END_IF;")
    a("rValve_PullBack_Servo_L_Pct := aU_Current[4];")
    a("rValve_PullBack_Servo_R_Pct := aU_Current[4];")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase3_mpc()
    print(f"Phase 3 MPC generated: {len(s):,} chars, {len(s.splitlines())} lines")
