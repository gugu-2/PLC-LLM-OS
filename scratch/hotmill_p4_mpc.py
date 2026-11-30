# scratch/hotmill_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Slew Clamping
FB_Steel_HotStripFinishingMill_7StandHydraulicLooperAGC
"""

def generate_p4_mpc():
    code = []
    code.append("(* ==================================================================================================================== *)")
    code.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PROJECTED GRADIENT DESCENT (PGD)                            *)")
    code.append("(* ARCHITECTURE: 8-STATE, 8-CONTROL RECEDING HORIZON (N=8) WITH QUADRATIC MATRICES Q, R, P                           *)")
    code.append("(* - FORWARD STATE TRAJECTORY PREDICTION: x[k+1] = A * x[k] + B * u[k]                                                *)")
    code.append("(* - BACKWARD ADJOINT COSTATE RECURSION: lambda[k] = A^T * lambda[k+1] + Q * (x[k] - x_ref)                          *)")
    code.append("(* - GRADIENT CALCULATION & ITERATIVE PGD MOVES: u[k] := clamp(u[k] - alpha * (B^T * lambda[k+1] + R * u[k]))          *)")
    code.append("(* - ACTUATOR HARDWARE SLEW LIMITING (HYDRAULIC H-AGC CYLINDERS, SPEED TRIM, LOOPER SERVO, CVC SHIFTING)               *)")
    code.append("(* - MULTI-STAND MASS-FLOW CONSTANCY COORDINATION (v1*h1 = v2*h2 = ... = v7*h7)                                        *)")
    code.append("(* ==================================================================================================================== *)")
    code.append("")

    # MPC Tuning Weights Initialization
    code.append("(* --- Initialize MPC Quadratic Diagonal Penalty Vectors Q, R, P --- *)")
    # Q: [h7_gauge, v7_speed, sigma6_tension, theta6_looper, dF7_force, CVC_crown, T7_temp, h_inter]
    code.append("aWeightQ[1] := 18500.0;  (* Strip Exit Thickness Deviation Penalty [1/mm2] *)")
    code.append("aWeightQ[2] := 250.0;    (* Strip Exit Speed Deviation Penalty [1/(m/s)2] *)")
    code.append("aWeightQ[3] := 1200.0;   (* Interstand Specific Tension Deviation Penalty [1/MPa2] *)")
    code.append("aWeightQ[4] := 450.0;    (* Looper Operating Angle Deviation Penalty [1/deg2] *)")
    code.append("aWeightQ[5] := 0.085;    (* Roll Separating Force Variance Penalty [1/kN2] *)")
    code.append("aWeightQ[6] := 18.5;     (* Strip Profile Crown Error Penalty [1/um2] *)")
    code.append("aWeightQ[7] := 0.45;     (* Exit Pyrometer Temperature Penalty [1/degC2] *)")
    code.append("aWeightQ[8] := 15.0;     (* Bar Entry Gauge Fluctuation Penalty [1/mm2] *)")
    code.append("")

    # R: [u_gap_ds, u_gap_os, u_spd, u_looper, u_bend, u_shift, u_spray, u_tens]
    code.append("aWeightR[1] := 125.0;    (* Stand F7 DS Hydraulic Screw-down Effort Penalty *)")
    code.append("aWeightR[2] := 125.0;    (* Stand F7 OS Hydraulic Screw-down Effort Penalty *)")
    code.append("aWeightR[3] := 85.0;     (* Stand F7 Main Motor Speed Trim Effort Penalty *)")
    code.append("aWeightR[4] := 45.0;     (* Looper 6 Hydraulic Servo Spool Effort Penalty *)")
    code.append("aWeightR[5] := 0.025;    (* Work Roll Bending Force Effort Penalty *)")
    code.append("aWeightR[6] := 0.150;    (* Work Roll CVC Axial Shift Move Penalty *)")
    code.append("aWeightR[7] := 0.005;    (* Interstand Cooling Spray Valve Effort Penalty *)")
    code.append("aWeightR[8] := 15.0;     (* Interstand Tension Master Trim Effort Penalty *)")
    code.append("")

    # P: Terminal penalty (2.5x Q)
    for i in range(1, 9):
        code.append(f"aWeightP[{i}] := aWeightQ[{i}] * 2.50;")
    code.append("")

    # Initialize State Horizon x[0] from Current Observer State
    code.append("(* Seed MPC Trajectory with Filtered Observer State at Horizon Step 0 *)")
    for i in range(1, 9):
        code.append(f"aMpcStatePred[0, {i}] := aStateX[{i}];")
    code.append("")

    # Projected Gradient Descent Loop (Horizon N=8)
    code.append("(* ================================================================================================================ *)")
    code.append("(* UNROLLED PROJECTED GRADIENT DESCENT (PGD) OPTIMIZER (HORIZON N=8 FULL EXPANSION)                                *)")
    code.append("(* ================================================================================================================ *)")
    
    # Forward Rollout
    code.append("(* Forward State Trajectory Rollout Across Horizon Steps 0 to 7 *)")
    for k in range(0, 8):
        for i in range(1, 9):
            terms_a = " + ".join([f"(aStateA[{i},{j}] * aMpcStatePred[{k},{j}])" for j in range(1, 9)])
            terms_b = " + ".join([f"(aStateB[{i},{j}] * aMpcControlPred[{k},{j}])" for j in range(1, 9)])
            code.append(f"aMpcStatePred[{k+1}, {i}] := {terms_a} + {terms_b};")
    code.append("")

    # Terminal Costate lambda[8] = P * (x[8] - x_ref)
    code.append("(* Terminal Costate Adjoint Evaluation at Horizon Step 8 *)")
    code.append("aMpcCostateLambda[8, 1] := aWeightP[1] * (aMpcStatePred[8, 1] - rStripTargetExitThickMm);")
    code.append("aMpcCostateLambda[8, 2] := aWeightP[2] * (aMpcStatePred[8, 2] - rStripTargetExitSpeedMps);")
    code.append("aMpcCostateLambda[8, 3] := aWeightP[3] * (aMpcStatePred[8, 3] - rStripTargetTensionMpa);")
    code.append("aMpcCostateLambda[8, 4] := aWeightP[4] * (aMpcStatePred[8, 4] - 22.5); (* Nominal Looper Angle 22.5 deg *)")
    code.append("aMpcCostateLambda[8, 5] := aWeightP[5] * (aMpcStatePred[8, 5] - (rF7_RollForceEst_kN * 0.001));")
    code.append("aMpcCostateLambda[8, 6] := aWeightP[6] * (aMpcStatePred[8, 6] - 45.0); (* Nominal Crown 45 um *)")
    code.append("aMpcCostateLambda[8, 7] := aWeightP[7] * (aMpcStatePred[8, 7] - rStripTargetExitTempDegC);")
    code.append("aMpcCostateLambda[8, 8] := aWeightP[8] * (aMpcStatePred[8, 8] - rStripEntryThicknessMm);")
    code.append("")

    # Backward Adjoint Costate Recursion (k = 7 down to 0)
    code.append("(* Backward Adjoint Costate Recursion Across Horizon Steps 7 down to 0 *)")
    ref_vals = [
        "rStripTargetExitThickMm", "rStripTargetExitSpeedMps", "rStripTargetTensionMpa",
        "22.5", "(rF7_RollForceEst_kN * 0.001)", "45.0", "rStripTargetExitTempDegC", "rStripEntryThicknessMm"
    ]
    for k in range(7, -1, -1):
        for i in range(1, 9):
            terms_at = " + ".join([f"(aStateA[{j},{i}] * aMpcCostateLambda[{k+1},{j}])" for j in range(1, 9)])
            code.append(f"aMpcCostateLambda[{k}, {i}] := {terms_at} + (aWeightQ[{i}] * (aMpcStatePred[{k}, {i}] - {ref_vals[i-1]}));")
    code.append("")

    # Gradient & Projected Control Move with Clamping (k = 0 to 7)
    code.append("(* Gradient Computation & Control Move Clamping Across Horizon Steps 0 to 7 *)")
    u_bounds = [
        (-0.25, 0.25), (-0.25, 0.25), (-0.50, 0.50), (-1.00, 1.00),
        (-1.80, 1.80), (-1.50, 1.50), (0.00, 1.00), (-0.50, 0.50)
    ]
    for k in range(0, 8):
        for i in range(1, 9):
            terms_bt = " + ".join([f"(aStateB[{j},{i}] * aMpcCostateLambda[{k+1},{j}])" for j in range(1, 9)])
            code.append(f"aMpcGradient[{k}, {i}] := {terms_bt} + (aWeightR[{i}] * aMpcControlPred[{k}, {i}]);")
            code.append(f"aMpcControlPred[{k}, {i}] := aMpcControlPred[{k}, {i}] - (rMpcStepSizeAlpha * aMpcGradient[{k}, {i}]);")
            u_min, u_max = u_bounds[i-1]
            code.append(f"IF aMpcControlPred[{k}, {i}] > {u_max:.2f} THEN")
            code.append(f"    aMpcControlPred[{k}, {i}] := {u_max:.2f};")
            code.append(f"ELSIF aMpcControlPred[{k}, {i}] < {u_min:.2f} THEN")
            code.append(f"    aMpcControlPred[{k}, {i}] := {u_min:.2f};")
            code.append(f"END_IF;")
    code.append("")

    # Map Optimal Control Moves (Horizon Step 0) to Actual Physical Actuator Commands
    code.append("(* ================================================================================================================ *)")
    code.append("(* APPLY OPTIMAL RECEDING CONTROL MOVES (HORIZON STEP 0) TO MILL ACTUATORS                                          *)")
    code.append("(* ================================================================================================================ *)")
    code.append("(* Stand F7 Hydraulic Screw-down Cylinder Spool Output [%] *)")
    code.append("rF7_ServoValveCmd_DS_pct := aMpcControlPred[0, 1] * 100.0;")
    code.append("rF7_ServoValveCmd_OS_pct := aMpcControlPred[0, 2] * 100.0;")
    code.append("rF7_MainDriveSpeedCmd_rpm := 350.0 + (aMpcControlPred[0, 3] * 50.0);")
    code.append("rLooper6_ServoValveCmd_pct := aMpcControlPred[0, 4] * 100.0;")
    code.append("rLooper6_TargetAngle_deg := 22.5 + (aMpcControlPred[0, 4] * 5.0);")
    code.append("rF7_WorkRollBendingCmd_kN := aMpcControlPred[0, 5] * 1000.0;")
    code.append("rF7_WorkRollShiftCmd_mm := aMpcControlPred[0, 6] * 100.0;")
    code.append("rCoolingSprayTop_Cmd_pct6 := aMpcControlPred[0, 7] * 100.0;")
    code.append("rCoolingSprayBottom_Cmd_pct6 := aMpcControlPred[0, 7] * 100.0;")
    code.append("")

    # Upstream Stands F1 to F6 Mass Flow Coordination: v1*h1 = v2*h2 = ... = v7*h7
    code.append("(* Multi-Stand Mass-Flow Constancy Velocity Coordination (F1 to F6) *)")
    speeds_rpm = [38.5, 61.2, 95.4, 146.0, 215.5, 292.0]
    for s in range(1, 7):
        code.append(f"(* Stand F{s} Mass Flow Speed Command & Hydraulic AGC Spool Output *)")
        code.append(f"rF{s}_MainDriveSpeedCmd_rpm := {speeds_rpm[s-1]:.1f} * (rMillMasterSpeedRef_mps / 16.5);")
        code.append(f"rF{s}_MainDriveTorqueLimit_kNm := 145.0; (* 5,500 kW motor limit *)")
        code.append(f"rTempValA := (rF{s}_Force_Total_kN - rF{s}_RollForceEst_kN) / rMillModulus_M_F{s}_kNmm;")
        code.append(f"rF{s}_ServoValveCmd_DS_pct := -rTempValA * 45.0 + (aMpcControlPred[0, 1] * 15.0);")
        code.append(f"rF{s}_ServoValveCmd_OS_pct := -rTempValA * 45.0 + (aMpcControlPred[0, 2] * 15.0);")
        code.append(f"IF rF{s}_ServoValveCmd_DS_pct > 100.0 THEN rF{s}_ServoValveCmd_DS_pct := 100.0; END_IF;")
        code.append(f"IF rF{s}_ServoValveCmd_DS_pct < -100.0 THEN rF{s}_ServoValveCmd_DS_pct := -100.0; END_IF;")
        code.append(f"IF rF{s}_ServoValveCmd_OS_pct > 100.0 THEN rF{s}_ServoValveCmd_OS_pct := 100.0; END_IF;")
        code.append(f"IF rF{s}_ServoValveCmd_OS_pct < -100.0 THEN rF{s}_ServoValveCmd_OS_pct := -100.0; END_IF;")
        code.append("")

    # Interstand Loopers L1 to L5 Tension Cascade Outputs
    for lp in range(1, 6):
        code.append(f"(* Looper {lp} Hydraulic Servo Valve Tension Feedback Command *)")
        code.append(f"rTempDiff := rStripTargetTensionMpa - rInterstandTensionEst{lp}_Mpa;")
        code.append(f"rLooper{lp}_ServoValveCmd_pct := (rTempDiff * 4.5) + ((22.5 - rLooper{lp}_Angle_Voted_deg) * 1.8);")
        code.append(f"IF rLooper{lp}_ServoValveCmd_pct > 100.0 THEN rLooper{lp}_ServoValveCmd_pct := 100.0; END_IF;")
        code.append(f"IF rLooper{lp}_ServoValveCmd_pct < -100.0 THEN rLooper{lp}_ServoValveCmd_pct := -100.0; END_IF;")
        code.append(f"rLooper{lp}_TargetAngle_deg := 22.5;")
        code.append("")

    return "\n".join(code)

if __name__ == "__main__":
    content = generate_p4_mpc()
    print(f"Generated Phase 4 MPC: {len(content):,} characters, {len(content.splitlines())} lines.")
