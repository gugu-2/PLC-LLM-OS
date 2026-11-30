# scratch/lrf_180ton_arc/gen_p3_mpc.py
"""
Phase 3: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD
for FB_Metallurgy_LadleRefiningFurnace_180Ton_SlagArcImpedance.
Finite prediction horizon N = 8 stages (k = 0 .. 7).
Fully unrolled mathematical optimization:
  1) Reference trajectory generation adaptive to metallurgical refining sub-state
  2) Unrolled forward state prediction roll-out (x[h+1] = A*x[h] + B*u[h] + E*d[h])
  3) Quadratic tracking error and actuator effort cost evaluation (Q, R, S, P)
  4) Backward adjoint costate recursion (lambda[h] = Q*e[h] + A^T * lambda[h+1])
  5) Unrolled projected gradient descent (PGD) optimization (g = R*u + B^T * lambda)
  6) Actuator slew rate limiting and proportional hydraulic servo valve output mapping
"""

def generate_phase3():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD                           *)")
    lines.append("(* FINITE PREDICTION HORIZON N = 8 STAGES (h = 0 .. 7):                                                 *)")
    lines.append("(*   1. DYNAMIC METALLURGICAL REFERENCE TRAJECTORY GENERATION                                           *)")
    lines.append("(*   2. UNROLLED FORWARD STATE TRAJECTORY PREDICTION (x_pred[h+1] = A*x[h] + B*u[h] + E*d)               *)")
    lines.append("(*   3. QUADRATIC TRACKING COST PENALTY EVALUATION (STAGE COST Q, TERMINAL COST P, EFFORT R, SLEW S)   *)")
    lines.append("(*   4. BACKWARD ADJOINT COSTATE RECURSION (lambda[h] = Q*e[h] + A^T * lambda[h+1])                     *)")
    lines.append("(*   5. UNROLLED PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION (g = R*u + B^T * lambda)                 *)")
    lines.append("(*   6. ACTUATOR VELOCITY SATURATION & SERVO VALVE OUTPUT DRIVER MAPPING                                *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # -------------------------------------------------------------------------
    # STEP 3.1: DYNAMIC REFERENCE TRAJECTORY GENERATION
    # -------------------------------------------------------------------------
    lines.append("(* ==================== STEP 3.1: DYNAMIC REFERENCE TRAJECTORY GENERATION ==================== *)")
    lines.append("(* Target states: [1]=Z_arc_A [mOhm], [2]=Z_arc_B [mOhm], [3]=Z_arc_C [mOhm], [4]=T_bath [deg C], *)")
    lines.append("(*                [5]=a_O [ppm], [6]=[S] [%], [7]=(FeO+MnO) [%], [8]=epsilon_m [W/t]               *)")
    lines.append("")
    lines.append("aMPC_Setpoint_x[1] := rPhaseA_Impedance_SP_mOhm;")
    lines.append("aMPC_Setpoint_x[2] := rPhaseB_Impedance_SP_mOhm;")
    lines.append("aMPC_Setpoint_x[3] := rPhaseC_Impedance_SP_mOhm;")
    lines.append("aMPC_Setpoint_x[4] := rTarget_Steel_Temp_degC;")
    lines.append("aMPC_Setpoint_x[5] := 15.0; (* Aim deoxidized active oxygen [ppm] *)")
    lines.append("aMPC_Setpoint_x[6] := rTarget_Sulfur_Pct;")
    lines.append("aMPC_Setpoint_x[7] := 1.00; (* Aim low FeO+MnO in synthetic slag [%] *)")
    lines.append("")
    lines.append("IF bDesulfurization_Active THEN")
    lines.append("    aMPC_Setpoint_x[8] := 115.0; (* High-intensity argon stirring during desulfurization [W/t] *)")
    lines.append("ELSIF bSoftRinse_Active THEN")
    lines.append("    aMPC_Setpoint_x[8] := 25.0;  (* Gentle soft rinse for inclusion flotation [W/t] *)")
    lines.append("ELSE")
    lines.append("    aMPC_Setpoint_x[8] := 65.0;  (* Standard thermal homogenization stirring [W/t] *)")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # STEP 3.2: UNROLLED FORWARD STATE PREDICTION ROLL-OUT (N=8)
    # -------------------------------------------------------------------------
    lines.append("(* ==================== STEP 3.2: UNROLLED FORWARD PREDICTION ROLL-OUT (N=8) ==================== *)")
    lines.append("(* Horizon stage h = 0 initial state assignment from Kalman observer *)")
    for s in range(1, 9):
        lines.append(f"r_MPC_x_h0_{s} := r_State_x_est_{s}; aMPC_Traj_x[0, {s}] := r_MPC_x_h0_{s};")
    lines.append("")

    for h in range(8):
        next_h = h + 1
        lines.append(f"(* Forward State Propagation from Stage h = {h} to Stage h = {next_h} *)")
        for s in range(1, 9):
            terms_a = " + ".join([f"(r_MatrixA_{s}_{j} * r_MPC_x_h{h}_{j})" for j in range(1, 9)])
            terms_b = " + ".join([f"(r_MatrixB_{s}_{u} * r_MPC_u_h{h}_{u})" for u in range(1, 4)])
            terms_e = " + ".join([f"(r_MatrixE_{s}_{d} * aDisturbance_d[{d}])" for d in range(1, 5)])
            lines.append(f"r_MPC_x_h{next_h}_{s} := ({terms_a}) + ({terms_b}) + ({terms_e});")
            lines.append(f"aMPC_Traj_x[{next_h}, {s}] := r_MPC_x_h{next_h}_{s};")
        lines.append("")

    # -------------------------------------------------------------------------
    # STEP 3.3: QUADRATIC TRACKING COST EVALUATION
    # -------------------------------------------------------------------------
    lines.append("(* ==================== STEP 3.3: QUADRATIC OBJECTIVE COST EVALUATION ==================== *)")
    lines.append("rMPC_Cost_State := 0.0;")
    lines.append("rMPC_Cost_Effort := 0.0;")
    lines.append("rMPC_Cost_Slew := 0.0;")
    lines.append("")
    for h in range(8):
        lines.append(f"(* Stage h = {h} Tracking Error & Actuator Penalties *)")
        for s in range(1, 9):
            lines.append(f"rTempCalc1 := r_MPC_x_h{h}_{s} - aMPC_Setpoint_x[{s}];")
            lines.append(f"rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_{s} * rTempCalc1 * rTempCalc1);")
        for u in range(1, 4):
            lines.append(f"rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_{u} * r_MPC_u_h{h}_{u} * r_MPC_u_h{h}_{u});")
            if h > 0:
                prev_h = h - 1
                lines.append(f"rTempDiff1 := r_MPC_u_h{h}_{u} - r_MPC_u_h{prev_h}_{u};")
                lines.append(f"rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_{u} * rTempDiff1 * rTempDiff1);")
        lines.append("")

    lines.append("(* Terminal Stage h = 8 Quadratic Cost Penalty *)")
    for s in range(1, 9):
        lines.append(f"rTempCalc1 := r_MPC_x_h8_{s} - aMPC_Setpoint_x[{s}];")
        lines.append(f"rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_{s} * rTempCalc1 * rTempCalc1);")
    lines.append("rMPC_Cost_J := rMPC_Cost_State + rMPC_Cost_Effort + rMPC_Cost_Slew;")
    lines.append("")

    # -------------------------------------------------------------------------
    # STEP 3.4: BACKWARD ADJOINT COSTATE RECURSION (lambda[h] = Q*e[h] + A^T * lambda[h+1])
    # -------------------------------------------------------------------------
    lines.append("(* ==================== STEP 3.4: BACKWARD ADJOINT COSTATE RECURSION ==================== *)")
    lines.append("(* Terminal Horizon Step h = 7 Costate Initialization: lambda_7 = P * (x_8 - x_ref) *)")
    for s in range(1, 9):
        lines.append(f"r_MPC_lambda_h7_{s} := r_DiagP_TerminalCost_{s} * (r_MPC_x_h8_{s} - aMPC_Setpoint_x[{s}]);")
    lines.append("")

    for h in range(6, -1, -1):
        next_h = h + 1
        lines.append(f"(* Backward Adjoint Costate Propagation from Stage {next_h} to Stage {h} *)")
        for s in range(1, 9):
            # A^T multiplication: row s of A^T is column s of A: matA[j, s]
            terms_at = " + ".join([f"(r_MatrixA_{j}_{s} * r_MPC_lambda_h{next_h}_{j})" for j in range(1, 9)])
            lines.append(f"r_MPC_lambda_h{h}_{s} := (r_DiagQ_StateCost_{s} * (r_MPC_x_h{next_h}_{s} - aMPC_Setpoint_x[{s}])) + ({terms_at});")
        lines.append("")

    # -------------------------------------------------------------------------
    # STEP 3.5: UNROLLED PROJECTED GRADIENT DESCENT (PGD) & SATURATION PROJECTION
    # -------------------------------------------------------------------------
    lines.append("(* ==================== STEP 3.5: UNROLLED PGD GRADIENT COMPUTATION & ACTUATOR PROJECTION ==================== *)")
    for h in range(8):
        lines.append(f"(* Horizon Stage h = {h} Actuator Gradient & Velocity Projection *)")
        for u in range(1, 4):
            # B^T multiplication: row u of B^T is column u of B: matB[s, u]
            terms_bt = " + ".join([f"(r_MatrixB_{s}_{u} * r_MPC_lambda_h{h}_{s})" for s in range(1, 9)])
            lines.append(f"r_MPC_grad_h{h}_{u} := (r_DiagR_ActuatorCost_{u} * r_MPC_u_h{h}_{u}) + ({terms_bt});")
            lines.append(f"r_MPC_u_h{h}_{u} := r_MPC_u_h{h}_{u} - (rMPC_Step_Size * r_MPC_grad_h{h}_{u});")
            lines.append(f"IF r_MPC_u_h{h}_{u} > rMPC_u_Max THEN r_MPC_u_h{h}_{u} := rMPC_u_Max; END_IF;")
            lines.append(f"IF r_MPC_u_h{h}_{u} < rMPC_u_Min THEN r_MPC_u_h{h}_{u} := rMPC_u_Min; END_IF;")
        lines.append("")

    # -------------------------------------------------------------------------
    # STEP 3.6: ACTUATOR OUTPUT DRIVER & HYDRAULIC SERVO VALVE COMMAND MAPPING
    # -------------------------------------------------------------------------
    lines.append("(* ==================== STEP 3.6: ACTUATOR OUTPUT COMMAND MAPPING ==================== *)")
    lines.append("(* Extract Stage 0 optimal control velocity [mm/s] *)")
    lines.append("rMast1_Velocity_Cmd_mms := r_MPC_u_h0_1;")
    lines.append("rMast2_Velocity_Cmd_mms := r_MPC_u_h0_2;")
    lines.append("rMast3_Velocity_Cmd_mms := r_MPC_u_h0_3;")
    lines.append("")
    lines.append("(* Map vertical velocity [-120..+150 mm/s] to bipolar servo valve current [-40.0..+40.0 mA] *)")
    lines.append("IF rMast1_Velocity_Cmd_mms >= 0.0 THEN")
    lines.append("    rMast1_Servo_Valve_mA := (rMast1_Velocity_Cmd_mms / 150.0) * 40.0;")
    lines.append("ELSE")
    lines.append("    rMast1_Servo_Valve_mA := (rMast1_Velocity_Cmd_mms / 120.0) * 40.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF rMast2_Velocity_Cmd_mms >= 0.0 THEN")
    lines.append("    rMast2_Servo_Valve_mA := (rMast2_Velocity_Cmd_mms / 150.0) * 40.0;")
    lines.append("ELSE")
    lines.append("    rMast2_Servo_Valve_mA := (rMast2_Velocity_Cmd_mms / 120.0) * 40.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF rMast3_Velocity_Cmd_mms >= 0.0 THEN")
    lines.append("    rMast3_Servo_Valve_mA := (rMast3_Velocity_Cmd_mms / 150.0) * 40.0;")
    lines.append("ELSE")
    lines.append("    rMast3_Servo_Valve_mA := (rMast3_Velocity_Cmd_mms / 120.0) * 40.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Clamp servo valve currents to maximum permissible rating [-40.0..+40.0 mA] *)")
    lines.append("IF rMast1_Servo_Valve_mA > 40.0 THEN rMast1_Servo_Valve_mA := 40.0; END_IF;")
    lines.append("IF rMast1_Servo_Valve_mA < -40.0 THEN rMast1_Servo_Valve_mA := -40.0; END_IF;")
    lines.append("IF rMast2_Servo_Valve_mA > 40.0 THEN rMast2_Servo_Valve_mA := 40.0; END_IF;")
    lines.append("IF rMast2_Servo_Valve_mA < -40.0 THEN rMast2_Servo_Valve_mA := -40.0; END_IF;")
    lines.append("IF rMast3_Servo_Valve_mA > 40.0 THEN rMast3_Servo_Valve_mA := 40.0; END_IF;")
    lines.append("IF rMast3_Servo_Valve_mA < -40.0 THEN rMast3_Servo_Valve_mA := -40.0; END_IF;")
    lines.append("")
    lines.append("(* Transformer On-Load Tap Changer (OLTC) Supervisory Recommendation *)")
    lines.append("rTempCalc1 := (rTarget_Steel_Temp_degC - r_State_x_est_4); (* Thermal error [deg C] *)")
    lines.append("IF rTempCalc1 > 35.0 THEN")
    lines.append("    nTransformer_Tap_Recommended := 20; (* High heating power tap *)")
    lines.append("ELSIF rTempCalc1 > 15.0 THEN")
    lines.append("    nTransformer_Tap_Recommended := 16; (* Medium heating power tap *)")
    lines.append("ELSIF rTempCalc1 > 5.0 THEN")
    lines.append("    nTransformer_Tap_Recommended := 12; (* Holding/trimming tap *)")
    lines.append("ELSE")
    lines.append("    nTransformer_Tap_Recommended := 8;  (* Low thermal maintenance tap *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF nTransformer_Tap_Recommended > nTransformer_Tap_Actual THEN")
    lines.append("    bTransformer_Tap_Raise := TRUE;")
    lines.append("    bTransformer_Tap_Lower := FALSE;")
    lines.append("ELSIF nTransformer_Tap_Recommended < nTransformer_Tap_Actual THEN")
    lines.append("    bTransformer_Tap_Raise := FALSE;")
    lines.append("    bTransformer_Tap_Lower := TRUE;")
    lines.append("ELSE")
    lines.append("    bTransformer_Tap_Raise := FALSE;")
    lines.append("    bTransformer_Tap_Lower := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Bottom Porous Plug Mass Flow Rate Regulators *)")
    lines.append("IF bDesulfurization_Active THEN")
    lines.append("    rPlug1_Argon_Valve_Pct := 75.0;")
    lines.append("    rPlug2_Argon_Valve_Pct := 75.0;")
    lines.append("ELSIF bSoftRinse_Active THEN")
    lines.append("    rPlug1_Argon_Valve_Pct := 20.0;")
    lines.append("    rPlug2_Argon_Valve_Pct := 20.0;")
    lines.append("ELSE")
    lines.append("    rPlug1_Argon_Valve_Pct := 45.0;")
    lines.append("    rPlug2_Argon_Valve_Pct := 45.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    res = generate_phase3()
    print(f"Phase 3 characters: {len(res):,}")
    print(f"Phase 3 lines: {len(res.splitlines()):,}")
