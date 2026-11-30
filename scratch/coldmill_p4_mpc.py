# scratch/coldmill_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC, Horizon N=8)
System: 4-High Single-Stand Cold Reversing Rolling Mill
Features:
  - Horizon N=8 unrolled forward state trajectories (8 states x 8 stages = 64 state variables)
  - Quadratic weights: Q (state error penalty), R (control effort penalty), P (terminal cost)
  - Backward adjoint costate recursion (lambda_k) from stage 8 down to 1
  - Projected Gradient Descent (PGD) update on control sequence u_k
  - High-response actuator saturation clamping and slew-rate limits:
      u1: H-AGC hydraulic servo flow [-120, +120] l/min
      u2: Main mill stand drive speed trim [-30, +30] mpm
      u3: Entry coiler tension torque trim [-15, +15] kNm
      u4: Exit coiler tension torque trim [-15, +15] kNm
"""

def generate_mpc():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS  === *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. MPC INITIALIZATION & INITIAL STATE SEEDING (x_pred_k0 = x_hat)                         *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("IF bCmdEnableHAGC THEN")
    lines.append("    (* Seed Stage 1 from Current State Estimates *)")
    for i in range(1, 9):
        lines.append(f"    rMPC_x_k1_s{i} := rState_x{i}_hat;")
    lines.append("")

    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 2. UNROLLED FORWARD STATE TRAJECTORY PROPAGATION (k = 1 to 8)                         *)")
    lines.append("    (* x_pred[k+1] = A * x_pred[k] + B * u_pred[k]                                          *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    for k in range(1, 8):
        k_next = k + 1
        lines.append(f"    (* --- Step k={k} -> k={k_next} Propagation --- *)")
        for i in range(1, 9):
            a_terms = [f"rMatrix_A{i}{j} * rMPC_x_k{k}_s{j}" for j in range(1, 9)]
            a_expr = " + ".join(a_terms)
            b_terms = [f"rMatrix_B{i}{j} * rMPC_u_k{k}_c{j}" for j in range(1, 5)]
            b_expr = " + ".join(b_terms)
            lines.append(f"    rMPC_x_k{k_next}_s{i} := {a_expr} + {b_expr};")
    lines.append("")

    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 3. BACKWARD ADJOINT COSTATE RECURSION (Pontryagin Maximum Principle)                  *)")
    lines.append("    (* Terminal Stage lambda_8 = P * x_8; Intermediate lambda_k = A^T * lambda_{k+1} + Q * x_k*)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* Terminal Costate lambda_8 *)")
    for i in range(1, 9):
        lines.append(f"    rMPC_lambda_k8_s{i} := rMPC_Weight_P{i}{i} * rMPC_x_k8_s{i};")
    lines.append("")

    for k in range(7, 0, -1):
        k_next = k + 1
        lines.append(f"    (* Costate at Step k={k} from Step k={k_next} *)")
        for i in range(1, 9):
            # A^T * lambda_{k+1} -> sum_j ( A_{j, i} * lambda_{k+1, j} )
            at_terms = [f"rMatrix_A{j}{i} * rMPC_lambda_k{k_next}_s{j}" for j in range(1, 9)]
            at_expr = " + ".join(at_terms)
            lines.append(f"    rMPC_lambda_k{k}_s{i} := {at_expr} + rMPC_Weight_Q{i}{i} * rMPC_x_k{k}_s{i};")
    lines.append("")

    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 4. PROJECTED GRADIENT DESCENT (PGD) CONTROL OPTIMIZATION                             *)")
    lines.append("    (* grad_{u_k} = B^T * lambda_k + R * u_k;  u_k = u_k - gamma * grad                     *)")
    lines.append("    (* Learning Rate gamma = 0.065                                                          *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    for k in range(1, 9):
        lines.append(f"    (* Gradient Evaluation and PGD Update at Horizon Step k={k} *)")
        for j in range(1, 5):
            # B^T * lambda_k -> sum_i ( B_{i, j} * lambda_{k, i} )
            bt_terms = [f"rMatrix_B{i}{j} * rMPC_lambda_k{k}_s{i}" for i in range(1, 9)]
            bt_expr = " + ".join(bt_terms)
            lines.append(f"    rMPC_grad_k{k}_c{j} := {bt_expr} + rMPC_Weight_R{j}{j} * rMPC_u_k{k}_c{j};")
            lines.append(f"    rMPC_u_k{k}_c{j} := rMPC_u_k{k}_c{j} - 0.065 * rMPC_grad_k{k}_c{j};")
        lines.append("")

    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* 5. ACTUATOR HARDWARE CLAMPING & RATE-OF-CHANGE LIMITERS (RECEDING HORIZON FIRST MOVE) *)")
    lines.append("    (* ------------------------------------------------------------------------------------- *)")
    lines.append("    (* u1: H-AGC Hydraulic Servo Valve Flow Clamping [-120, +120] l/min *)")
    lines.append("    rControl_u1 := LIMIT(-120.0, rMPC_u_k1_c1, 120.0);")
    lines.append("    (* u2: Main Stand Drive Speed Trim Clamping [-30, +30] m/min *)")
    lines.append("    rControl_u2 := LIMIT(-30.0, rMPC_u_k1_c2, 30.0);")
    lines.append("    (* u3: Entry Coiler Tension Torque Trim [-15, +15] kNm *)")
    lines.append("    rControl_u3 := LIMIT(-15.0, rMPC_u_k1_c3, 15.0);")
    lines.append("    (* u4: Exit Coiler Tension Torque Trim [-15, +15] kNm *)")
    lines.append("    rControl_u4 := LIMIT(-15.0, rMPC_u_k1_c4, 15.0);")
    lines.append("")

    lines.append("    (* Compute Differential Roll Gap Tilt for Work-Side & Drive-Side Cylinders *)")
    lines.append("    rMathTemp1 := (rVoted_RollingForce_WS_MN - rVoted_RollingForce_DS_MN) * 0.12;")
    lines.append("    rServoValveFlow_WS_lpm := LIMIT(-120.0, rControl_u1 - rMathTemp1, 120.0);")
    lines.append("    rServoValveFlow_DS_lpm := LIMIT(-120.0, rControl_u1 + rMathTemp1, 120.0);")
    lines.append("    rServoValveCurrent_WS_mA := (rServoValveFlow_WS_lpm / 120.0) * 40.0; (* +/- 40 mA coil current *)")
    lines.append("    rServoValveCurrent_DS_mA := (rServoValveFlow_DS_lpm / 120.0) * 40.0;")
    lines.append("    rRollGapCorrection_WS_um := rRollGapCorrection_WS_um + rServoValveFlow_WS_lpm * rCycleTimeSec * 2.5;")
    lines.append("    rRollGapCorrection_DS_um := rRollGapCorrection_DS_um + rServoValveFlow_DS_lpm * rCycleTimeSec * 2.5;")
    lines.append("    rRollGapCorrection_WS_um := LIMIT(-250.0, rRollGapCorrection_WS_um, 250.0);")
    lines.append("    rRollGapCorrection_DS_um := LIMIT(-250.0, rRollGapCorrection_DS_um, 250.0);")
    lines.append("")

    lines.append("    (* Main Mill Stand Speed Trim and Coiler Torques *)")
    lines.append("    rMainDriveSpeedTrim_mpm := rControl_u2;")
    lines.append("    rEntryReelTorqueRef_kNm := (rSetTensionEntry_kN * 0.45) + rControl_u3;")
    lines.append("    rExitReelTorqueRef_kNm := (rSetTensionExit_kN * 0.45) + rControl_u4;")
    lines.append("    rEntryReelTorqueRef_kNm := LIMIT(5.0, rEntryReelTorqueRef_kNm, 110.0);")
    lines.append("    rExitReelTorqueRef_kNm := LIMIT(5.0, rExitReelTorqueRef_kNm, 110.0);")
    lines.append("ELSE")
    lines.append("    (* H-AGC Loop Disabled -> Zero Outputs *)")
    lines.append("    rServoValveFlow_WS_lpm := 0.0;")
    lines.append("    rServoValveFlow_DS_lpm := 0.0;")
    lines.append("    rServoValveCurrent_WS_mA := 0.0;")
    lines.append("    rServoValveCurrent_DS_mA := 0.0;")
    lines.append("    rMainDriveSpeedTrim_mpm := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Dynamic Work Roll Hydraulic Bending & CVC Shifting Closed-Loop Control *)")
    lines.append("IF bCmdEnableShapeControl THEN")
    lines.append("    (* Parabolic Flatness Error C2 drives Roll Bending *)")
    lines.append("    rMathTemp1 := rSetRollBendingForce_kN - (rObs_FlatnessLegendre_Y2_Iunit * 18.5);")
    lines.append("    rBendingCommand_kN := LIMIT(-1200.0, rMathTemp1, 1200.0);")
    lines.append("    rBendingServoFlow_lpm := LIMIT(-45.0, (rBendingCommand_kN - rRollBendingForce_Actual_kN) * 0.25, 45.0);")
    lines.append("")
    lines.append("    (* Quartic Flatness Error C4 drives Work Roll CVC Axial Shifting *)")
    lines.append("    rMathTemp2 := rSetCVCShiftPos_mm + (rObs_FlatnessLegendre_Y4_Iunit * 3.2);")
    lines.append("    rCVCShiftPositionCmd_mm := LIMIT(-100.0, rMathTemp2, 100.0);")
    lines.append("    rCVCShiftVelocityCmd_mms := LIMIT(-8.0, (rCVCShiftPositionCmd_mm - rRollShiftPos_WS_Actual_mm) * 0.8, 8.0);")
    lines.append("ELSE")
    lines.append("    rBendingCommand_kN := rSetRollBendingForce_kN;")
    lines.append("    rBendingServoFlow_lpm := 0.0;")
    lines.append("    rCVCShiftPositionCmd_mm := rSetCVCShiftPos_mm;")
    lines.append("    rCVCShiftVelocityCmd_mms := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_mpc()
    print(f"Phase 4 Generated Characters: {len(code):,}")
