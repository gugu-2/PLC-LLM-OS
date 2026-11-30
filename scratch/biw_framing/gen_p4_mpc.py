# scratch/biw_framing/gen_p4_mpc.py
"""
Generates Phase 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD,
Adjoint Backward Costate Recursion, Actuator Slew Limits, and S-Curve Anti-Jerk Trajectories.
Horizon N=8, 8 states, 8 control inputs.
"""

def generate_p4():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)")
    lines.append("(* Mathematical Formulation:                                                                            *)")
    lines.append("(* min J = 0.5 * Sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k ]                       *)")
    lines.append("(*        + 0.5 * (x_8 - x_ref)^T P (x_8 - x_ref)                                                       *)")
    lines.append("(* Subject to: x_{k+1} = A * x_k + B * u_k, u_min <= u_k <= u_max, |u_k - u_{k-1}| <= Delta_u_max       *)")
    lines.append("(* Backward Adjoint Recursion: lambda_8 = P * (x_8 - x_ref), lambda_k = Q*(x_k - x_ref) + A^T*lambda_{k+1}*)")
    lines.append("(* Control Gradient: grad_u_k = R * u_k + B^T * lambda_{k+1}                                            *)")
    lines.append("(* Unrolled Projected Gradient Descent (PGD) over Horizon N=8 across 8 states & 8 control inputs.        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # 1. Target Reference Setpoints (x_ref)
    lines.append("(* 1. AUTOMOTIVE BIW GEOMETRIC TARGET REFERENCE SETPOINTS (x_ref) *)")
    lines.append("x_ref[1] := 0.0;    (* Gate lateral docking target error [mm] *)")
    lines.append("x_ref[2] := 0.0;    (* Gate vertical docking target error [mm] *)")
    lines.append("x_ref[3] := 0.0;    (* Body side X elastic deflection target [mm] *)")
    lines.append("x_ref[4] := 0.0;    (* Body side Y elastic deflection target [mm] *)")
    lines.append("x_ref[5] := 1.250;  (* Master locating pin nominal seating force target [kN] *)")
    lines.append("x_ref[6] := 6.000;  (* Clamping manifold optimal pressure target [bar] *)")
    lines.append("x_ref[7] := 0.0;    (* Unibody assembly target torsion moment [N*m] *)")
    lines.append("x_ref[8] := 0.0;    (* Framing gate target vibration amplitude [mm/s^2] *)")
    lines.append("")

    # 2. Penalty Matrices Q, R, P
    lines.append("(* 2. QUADRATIC PENALTY MATRICES (Q, R, P) INITIALIZATION *)")
    q_diag = [25.0, 25.0, 45.0, 45.0, 15.0, 8.0, 35.0, 12.0]
    r_diag = [0.15, 0.15, 0.25, 0.08, 0.10, 0.12, 0.05, 0.02]
    p_diag = [50.0, 50.0, 90.0, 90.0, 30.0, 16.0, 70.0, 24.0]

    for i in range(1, 9):
        for j in range(1, 9):
            val_q = q_diag[i-1] if i == j else 0.0
            val_r = r_diag[i-1] if i == j else 0.0
            val_p = p_diag[i-1] if i == j else 0.0
            lines.append(f"matQ[{i}, {j}] := {val_q:.2f}; matR[{i}, {j}] := {val_r:.2f}; matP[{i}, {j}] := {val_p:.2f};")

    lines.append("")

    # 3. Initialize prediction horizon
    lines.append("(* 3. INITIALIZE PREDICTION HORIZON BASE STEP x_pred[0, :] & CONTROL SEQUENCE u_pred *)")
    for i in range(1, 9):
        lines.append(f"x_pred[0, {i}] := x_state[{i}];")

    lines.append("")
    for k in range(0, 8):
        lines.append(f"(* Step k={k} warm-start control inputs *)")
        for m in range(1, 9):
            lines.append(f"u_pred[{k}, {m}] := u_control[{m}];")

    lines.append("")

    # 4. Unrolled Forward State Prediction
    lines.append("(* 4. UNROLLED FORWARD STATE TRAJECTORY PROPAGATION (N=8) *)")
    for k in range(0, 8):
        lines.append(f"(* Forward propagation step k={k} -> k={k+1} *)")
        for i in range(1, 9):
            a_str = f"(matA[{i},1]*x_pred[{k},1] + matA[{i},2]*x_pred[{k},2] + matA[{i},3]*x_pred[{k},3] + matA[{i},4]*x_pred[{k},4] + matA[{i},5]*x_pred[{k},5] + matA[{i},6]*x_pred[{k},6] + matA[{i},7]*x_pred[{k},7] + matA[{i},8]*x_pred[{k},8])"
            b_str = f"(matB[{i},1]*u_pred[{k},1] + matB[{i},2]*u_pred[{k},2] + matB[{i},3]*u_pred[{k},3] + matB[{i},4]*u_pred[{k},4] + matB[{i},5]*u_pred[{k},5] + matB[{i},6]*u_pred[{k},6] + matB[{i},7]*u_pred[{k},7] + matB[{i},8]*u_pred[{k},8])"
            lines.append(f"x_pred[{k+1}, {i}] := {a_str} + {b_str};")
        lines.append("")

    # 5. Backward Adjoint Costate Recursion
    lines.append("(* 5. UNROLLED BACKWARD ADJOINT COSTATE RECURSION (lambda_8 down to lambda_0) *)")
    lines.append("(* Terminal Costate: lambda_costate[8, :] = P * (x_pred[8, :] - x_ref[:]) *)")
    for i in range(1, 9):
        p_str = f"(matP[{i},1]*(x_pred[8,1]-x_ref[1]) + matP[{i},2]*(x_pred[8,2]-x_ref[2]) + matP[{i},3]*(x_pred[8,3]-x_ref[3]) + matP[{i},4]*(x_pred[8,4]-x_ref[4]) + matP[{i},5]*(x_pred[8,5]-x_ref[5]) + matP[{i},6]*(x_pred[8,6]-x_ref[6]) + matP[{i},7]*(x_pred[8,7]-x_ref[7]) + matP[{i},8]*(x_pred[8,8]-x_ref[8]))"
        lines.append(f"lambda_costate[8, {i}] := {p_str};")
    lines.append("")

    for k in range(7, -1, -1):
        lines.append(f"(* Backward costate recursion step k={k} *)")
        for i in range(1, 9):
            q_str = f"(matQ[{i},1]*(x_pred[{k},1]-x_ref[1]) + matQ[{i},2]*(x_pred[{k},2]-x_ref[2]) + matQ[{i},3]*(x_pred[{k},3]-x_ref[3]) + matQ[{i},4]*(x_pred[{k},4]-x_ref[4]) + matQ[{i},5]*(x_pred[{k},5]-x_ref[5]) + matQ[{i},6]*(x_pred[{k},6]-x_ref[6]) + matQ[{i},7]*(x_pred[{k},7]-x_ref[7]) + matQ[{i},8]*(x_pred[{k},8]-x_ref[8]))"
            at_str = f"(matA[1,{i}]*lambda_costate[{k+1},1] + matA[2,{i}]*lambda_costate[{k+1},2] + matA[3,{i}]*lambda_costate[{k+1},3] + matA[4,{i}]*lambda_costate[{k+1},4] + matA[5,{i}]*lambda_costate[{k+1},5] + matA[6,{i}]*lambda_costate[{k+1},6] + matA[7,{i}]*lambda_costate[{k+1},7] + matA[8,{i}]*lambda_costate[{k+1},8])"
            lines.append(f"lambda_costate[{k}, {i}] := {q_str} + {at_str};")
        lines.append("")

    # 6. Control Gradient & Projected Gradient Update
    lines.append("(* 6. CONTROL GRADIENT COMPUTATION & ACTUATOR PROJECTION *)")
    u_limits = [
        (-45.0, 45.0),   # u1: gate lat torque [N*m]
        (-45.0, 45.0),   # u2: gate vert torque [N*m]
        (0.5, 4.5),      # u3: pin force limit [kN]
        (4.5, 7.5),      # u4: pressure reg [bar]
        (0.5, 5.0),      # u5: hyd damping [kN]
        (1.0, 8.0),      # u6: tension force [kN]
        (-150.0, 150.0), # u7: mass damper [N]
        (-2.0, 2.0)      # u8: robot thermal ff [mm]
    ]

    for k in range(0, 8):
        lines.append(f"(* Step k={k} Control Gradient & Update *)")
        for m in range(1, 9):
            r_str = f"(matR[{m},1]*u_pred[{k},1] + matR[{m},2]*u_pred[{k},2] + matR[{m},3]*u_pred[{k},3] + matR[{m},4]*u_pred[{k},4] + matR[{m},5]*u_pred[{k},5] + matR[{m},6]*u_pred[{k},6] + matR[{m},7]*u_pred[{k},7] + matR[{m},8]*u_pred[{k},8])"
            bt_str = f"(matB[1,{m}]*lambda_costate[{k+1},1] + matB[2,{m}]*lambda_costate[{k+1},2] + matB[3,{m}]*lambda_costate[{k+1},3] + matB[4,{m}]*lambda_costate[{k+1},4] + matB[5,{m}]*lambda_costate[{k+1},5] + matB[6,{m}]*lambda_costate[{k+1},6] + matB[7,{m}]*lambda_costate[{k+1},7] + matB[8,{m}]*lambda_costate[{k+1},8])"
            lines.append(f"grad_u[{k}, {m}] := {r_str} + {bt_str};")
            lines.append(f"u_pred[{k}, {m}] := u_pred[{k}, {m}] - (rMPC_AlphaStep * grad_u[{k}, {m}]);")
            u_min, u_max = u_limits[m-1]
            lines.append(f"IF u_pred[{k}, {m}] < {u_min:.2f} THEN")
            lines.append(f"    u_pred[{k}, {m}] := {u_min:.2f};")
            lines.append(f"ELSIF u_pred[{k}, {m}] > {u_max:.2f} THEN")
            lines.append(f"    u_pred[{k}, {m}] := {u_max:.2f};")
            lines.append(f"END_IF;")
        lines.append("")

    # 7. Slew rate limiting & Deployment of u_pred[0, :]
    lines.append("(* 7. RECEDING HORIZON DEPLOYMENT & ACTUATOR SLEW RATE LIMITING (u_pred[0, :]) *)")
    for m in range(1, 9):
        lines.append(f"rTempDiff := u_pred[0, {m}] - u_prev_cycle[{m}];")
        lines.append(f"IF rTempDiff > rMPC_SlewMax THEN")
        lines.append(f"    u_pred[0, {m}] := u_prev_cycle[{m}] + rMPC_SlewMax;")
        lines.append(f"ELSIF rTempDiff < -rMPC_SlewMax THEN")
        lines.append(f"    u_pred[0, {m}] := u_prev_cycle[{m}] - rMPC_SlewMax;")
        lines.append(f"END_IF;")
        lines.append(f"u_prev_cycle[{m}] := u_pred[0, {m}];")
    lines.append("")

    lines.append("(* Assign optimal MPC control outputs to plant actuators *)")
    lines.append("rGate1_LH_TorqueLimitCmd := u_pred[0, 1];                     (* Gate 1 lateral torque limit [N*m] *)")
    lines.append("rGate2_RH_TorqueLimitCmd := u_pred[0, 2];                     (* Gate 2 vertical torque limit [N*m] *)")
    lines.append("rPin1_UnderbodyFrontLH_MaxForceLimitSetpt := u_pred[0, 3];     (* Pin 1 force setpoint limit [kN] *)")
    lines.append("rManifoldPressure_Cmd := u_pred[0, 4];                         (* Proportional pneumatic regulator setpoint [bar] *)")
    lines.append("")

    # 8. S-Curve 7-Segment Kinematic Trajectory Planning for Gates 1..4
    lines.append("(* 8. S-CURVE 7-SEGMENT ANTI-JERK KINEMATIC TRAJECTORY GENERATOR (GATES 1..4) *)")
    gate_prefixes = [
        ("Gate1_LH", "rGate1_LH_VelocityCmd", "rGate1_LH_TargetPos", "Left Body Side Framing Gate"),
        ("Gate2_RH", "rGate2_RH_VelocityCmd", "rGate2_RH_TargetPos", "Right Body Side Framing Gate"),
        ("Gate3_Roof", "rGate3_Roof_VelocityCmd", "rGate3_Roof_TargetPos", "Roof Bows Framing Gate"),
        ("Gate4_End", "rGate4_End_VelocityCmd", "rGate4_End_TargetPos", "Underbody & Rear End Gate")
    ]

    for g_pref, v_cmd, tgt_pos, g_desc in gate_prefixes:
        lines.append(f"(* S-Curve Profile: {g_desc} *)")
        lines.append(f"CASE i{g_pref}_ProfileSegment OF")
        lines.append(f"    0: (* Standby at dock / home *)")
        lines.append(f"        r{g_pref}_TrajVel := 0.0;")
        lines.append(f"        r{g_pref}_TrajAcc := 0.0;")
        lines.append(f"        r{g_pref}_TrajJerk := 0.0;")
        lines.append(f"        IF bFramingInExecution THEN")
        lines.append(f"            i{g_pref}_ProfileSegment := 1; (* Start acceleration phase *)")
        lines.append(f"        END_IF;")
        lines.append(f"    1: (* Seg 1: Positive jerk ramping acceleration *)")
        lines.append(f"        r{g_pref}_TrajJerk := 2500.0; (* [mm/s^3] *)")
        lines.append(f"        r{g_pref}_TrajAcc := r{g_pref}_TrajAcc + (r{g_pref}_TrajJerk * 0.010); (* [mm/s^2] *)")
        lines.append(f"        r{g_pref}_TrajVel := r{g_pref}_TrajVel + (r{g_pref}_TrajAcc * 0.010); (* [mm/s] *)")
        lines.append(f"        r{g_pref}_TrajPos := r{g_pref}_TrajPos + (r{g_pref}_TrajVel * 0.010); (* [mm] *)")
        lines.append(f"        IF r{g_pref}_TrajAcc >= 800.0 THEN")
        lines.append(f"            i{g_pref}_ProfileSegment := 2; (* Switch to constant accel *)")
        lines.append(f"        END_IF;")
        lines.append(f"    2: (* Seg 2: Constant acceleration *)")
        lines.append(f"        r{g_pref}_TrajJerk := 0.0;")
        lines.append(f"        r{g_pref}_TrajVel := r{g_pref}_TrajVel + (r{g_pref}_TrajAcc * 0.010);")
        lines.append(f"        r{g_pref}_TrajPos := r{g_pref}_TrajPos + (r{g_pref}_TrajVel * 0.010);")
        lines.append(f"        IF r{g_pref}_TrajVel >= 250.0 THEN")
        lines.append(f"            i{g_pref}_ProfileSegment := 3; (* Switch to deceleration to cruise *)")
        lines.append(f"        END_IF;")
        lines.append(f"    3: (* Seg 3: Negative jerk to zero accel *)")
        lines.append(f"        r{g_pref}_TrajJerk := -2500.0;")
        lines.append(f"        r{g_pref}_TrajAcc := r{g_pref}_TrajAcc + (r{g_pref}_TrajJerk * 0.010);")
        lines.append(f"        r{g_pref}_TrajVel := r{g_pref}_TrajVel + (r{g_pref}_TrajAcc * 0.010);")
        lines.append(f"        r{g_pref}_TrajPos := r{g_pref}_TrajPos + (r{g_pref}_TrajVel * 0.010);")
        lines.append(f"        IF r{g_pref}_TrajAcc <= 0.0 THEN")
        lines.append(f"            r{g_pref}_TrajAcc := 0.0;")
        lines.append(f"            i{g_pref}_ProfileSegment := 4; (* Switch to cruise *)")
        lines.append(f"        END_IF;")
        lines.append(f"    4: (* Seg 4: Constant cruise velocity *)")
        lines.append(f"        r{g_pref}_TrajJerk := 0.0;")
        lines.append(f"        r{g_pref}_TrajAcc := 0.0;")
        lines.append(f"        r{g_pref}_TrajPos := r{g_pref}_TrajPos + (r{g_pref}_TrajVel * 0.010);")
        lines.append(f"        IF r{g_pref}_TrajPos >= ({tgt_pos} - 280.0) THEN")
        lines.append(f"            i{g_pref}_ProfileSegment := 5; (* Initiate deceleration *)")
        lines.append(f"        END_IF;")
        lines.append(f"    5: (* Seg 5: Negative jerk ramping decel *)")
        lines.append(f"        r{g_pref}_TrajJerk := -2500.0;")
        lines.append(f"        r{g_pref}_TrajAcc := r{g_pref}_TrajAcc + (r{g_pref}_TrajJerk * 0.010);")
        lines.append(f"        r{g_pref}_TrajVel := r{g_pref}_TrajVel + (r{g_pref}_TrajAcc * 0.010);")
        lines.append(f"        r{g_pref}_TrajPos := r{g_pref}_TrajPos + (r{g_pref}_TrajVel * 0.010);")
        lines.append(f"        IF r{g_pref}_TrajAcc <= -800.0 THEN")
        lines.append(f"            i{g_pref}_ProfileSegment := 6;")
        lines.append(f"        END_IF;")
        lines.append(f"    6: (* Seg 6: Constant deceleration *)")
        lines.append(f"        r{g_pref}_TrajJerk := 0.0;")
        lines.append(f"        r{g_pref}_TrajVel := r{g_pref}_TrajVel + (r{g_pref}_TrajAcc * 0.010);")
        lines.append(f"        r{g_pref}_TrajPos := r{g_pref}_TrajPos + (r{g_pref}_TrajVel * 0.010);")
        lines.append(f"        IF r{g_pref}_TrajVel <= 35.0 THEN")
        lines.append(f"            i{g_pref}_ProfileSegment := 7; (* Creep to precision dock *)")
        lines.append(f"        END_IF;")
        lines.append(f"    7: (* Seg 7: Positive jerk settling to target *)")
        lines.append(f"        r{g_pref}_TrajJerk := 2500.0;")
        lines.append(f"        r{g_pref}_TrajAcc := r{g_pref}_TrajAcc + (r{g_pref}_TrajJerk * 0.010);")
        lines.append(f"        r{g_pref}_TrajVel := r{g_pref}_TrajVel + (r{g_pref}_TrajAcc * 0.010);")
        lines.append(f"        r{g_pref}_TrajPos := r{g_pref}_TrajPos + (r{g_pref}_TrajVel * 0.010);")
        lines.append(f"        IF r{g_pref}_TrajPos >= {tgt_pos} THEN")
        lines.append(f"            r{g_pref}_TrajPos := {tgt_pos};")
        lines.append(f"            r{g_pref}_TrajVel := 0.0;")
        lines.append(f"            r{g_pref}_TrajAcc := 0.0;")
        lines.append(f"            i{g_pref}_ProfileSegment := 0;")
        lines.append(f"        END_IF;")
        lines.append(f"END_CASE;")
        lines.append(f"{v_cmd} := r{g_pref}_TrajVel;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p4()
    print(f"Phase 4 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
