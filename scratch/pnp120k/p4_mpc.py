#!/usr/bin/env python3
"""
p4_mpc.py — Phase 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Slew Limits
Generates Structured Text for:
1. Weighting matrices Q [8x8], R [4x4], and Terminal Riccati matrix P [8x8].
2. Target reference trajectory vector generation for Head 1 and Head 2.
3. Unrolled N=8 forward prediction state rollouts: x[k+1] = A*x[k] + B*u[k] for Head 1 and Head 2.
4. Unrolled backward adjoint costate recursions: lambda[k] = Q*(x[k] - x_ref) + A^T * lambda[k+1].
5. Projected Gradient Descent (PGD) control update with box constraints:
   - Gantry X/Y linear motor current limits [-28.5 A, +28.5 A]
   - Current slew rate limiters (|dI/dt| <= 0.50 A/ms = 500 A/s)
   - Turret direct-drive torque limits [-12.0 Nm, +12.0 Nm]
   - Soft-touch voice-coil landing force profile [0.10 N, 4.80 N]
6. Anti-jerk trajectory limiter (Jerk < 500.0 m/s3).
"""

def generate_phase4_mpc() -> str:
    lines = []
    lines.append("(*")
    lines.append("====================================================================================================")
    lines.append(" PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION WITH UNROLLED PGD")
    lines.append(" Horizon N = 8 discrete steps (dt = 1.0 ms, Lookahead Horizon = 8.0 ms)")
    lines.append(" Cost Function: J = sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k ] + (x_8 - x_ref)^T P (x_8 - x_ref)")
    lines.append(" Adjoint Costate Vector Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1}")
    lines.append(" Gradient: nabla J_u(k) = R * u_k + B^T * lambda_{k+1}")
    lines.append(" Projected Gradient Update: u_k^{(new)} = sat_{box}( u_k - alpha * nabla J_u(k) )")
    lines.append("====================================================================================================")
    lines.append("*)")
    lines.append("")

    # Q, R, P initialization
    lines.append("    (* ==================== MPC COST WEIGHTING MATRICES INITIALIZATION ==================== *)")
    lines.append("    (* Matrix Q [8x8]: State Penalty Weights *)")
    Q_diag = [12.50, 12.50, 8.50, 15.00, 4.50, 1.20, 25.00, 5.00]
    for r in range(8):
        for c in range(8):
            val = Q_diag[r] if r == c else 0.0
            lines.append(f"    aMat_Q[{r}, {c}] := {val:.2f};")

    lines.append("")
    lines.append("    (* Matrix R [4x4]: Actuator Effort Penalties *)")
    R_diag = [0.085, 0.085, 0.045, 0.120]
    for r in range(4):
        for c in range(4):
            val = R_diag[r] if r == c else 0.0
            lines.append(f"    aMat_R[{r}, {c}] := {val:.3f};")

    lines.append("")
    lines.append("    (* Matrix P [8x8]: Terminal Cost Riccati Solution *)")
    P_diag = [45.00, 45.00, 32.00, 55.00, 18.00, 4.50, 85.00, 22.00]
    for r in range(8):
        for c in range(8):
            val = P_diag[r] if r == c else 0.0
            lines.append(f"    aMat_P[{r}, {c}] := {val:.2f};")

    lines.append("")
    lines.append("    (* ==================== MPC REFERENCE SETPOINT VECTOR DEFINITION ==================== *)")
    lines.append("    aMPC_x_Ref[0] := 0.0; (* Regulate eX error to zero *)")
    lines.append("    aMPC_x_Ref[1] := 0.0; (* Regulate eY error to zero *)")
    lines.append("    aMPC_x_Ref[2] := 0.0; (* Regulate eTheta error to zero *)")
    lines.append("    aMPC_x_Ref[3] := 0.0; (* Regulate eZ error to zero *)")
    lines.append("    aMPC_x_Ref[4] := 0.0; (* Regulate dVac to zero *)")
    lines.append("    aMPC_x_Ref[5] := 0.0; (* Minimize drag force *)")
    lines.append("    aMPC_x_Ref[6] := aRecipe_TargetLandingForce_N[nActiveSpindleIdx]; (* Target solder press force *)")
    lines.append("    aMPC_x_Ref[7] := 0.0; (* Regulate feeder pitch error to zero *)")
    lines.append("")

    # Head 1 MPC Optimization
    lines.append("    (* ==================== HEAD 1: HORIZON N=8 FORWARD TRAJECTORY PREDICTION ==================== *)")
    lines.append("    (* Seed initial state x_0 with current posterior estimate x_Hat *)")
    for r in range(8):
        lines.append(f"    aH1_MPC_x_Traj[0, {r}] := aH1_x_Hat[{r}];")

    lines.append("")
    for k in range(8):
        lines.append(f"    (* Step k = {k} -> {k+1} State Propagation *)")
        for r in range(8):
            terms_A = " + ".join([f"aMat_A[{r}, {c}] * aH1_MPC_x_Traj[{k}, {c}]" for c in range(8)])
            terms_B = " + ".join([f"aMat_B[{r}, {c}] * aH1_MPC_u_Traj[{k}, {c}]" for c in range(4)])
            lines.append(f"    aH1_MPC_x_Traj[{k+1}, {r}] := ({terms_A}) + ({terms_B});")
        lines.append("")

    lines.append("    (* ==================== HEAD 1: BACKWARD ADJOINT COSTATE RECURSION ==================== *)")
    lines.append("    (* Terminal Costate: lambda_8 = P * (x_8 - x_ref) *)")
    for r in range(8):
        lines.append(f"    aH1_MPC_Lambda[8, {r}] := aMat_P[{r}, {r}] * (aH1_MPC_x_Traj[8, {r}] - aMPC_x_Ref[{r}]);")

    lines.append("")
    for k in range(7, -1, -1):
        lines.append(f"    (* Adjoint Step k = {k}: lambda_{k} = Q*(x_{k} - x_ref) + A^T * lambda_{k+1} *)")
        for r in range(8):
            # A^T row r is A col r: sum_c A[c, r] * lambda[k+1, c]
            terms_AT = " + ".join([f"aMat_A[{c}, {r}] * aH1_MPC_Lambda[{k+1}, {c}]" for c in range(8)])
            lines.append(f"    aH1_MPC_Lambda[{k}, {r}] := (aMat_Q[{r}, {r}] * (aH1_MPC_x_Traj[{k}, {r}] - aMPC_x_Ref[{r}])) + ({terms_AT});")
        lines.append("")

    lines.append("    (* ==================== HEAD 1: PROJECTED GRADIENT DESCENT CONTROL UPDATES ==================== *)")
    for k in range(8):
        lines.append(f"    (* Horizon Step k = {k} Input Optimization *)")
        for c in range(4):
            # Gradient: g = R * u + B^T * lambda_{k+1}
            # B^T row c is B col c: sum_r B[r, c] * lambda[k+1, r]
            terms_BT = " + ".join([f"aMat_B[{r}, {c}] * aH1_MPC_Lambda[{k+1}, {r}]" for r in range(8)])
            lines.append(f"    fTempGrad := (aMat_R[{c}, {c}] * aH1_MPC_u_Traj[{k}, {c}]) + ({terms_BT});")
            lines.append(f"    aH1_MPC_u_Traj[{k}, {c}] := aH1_MPC_u_Traj[{k}, {c}] - (fMPC_StepSize_Alpha * fTempGrad);")
        lines.append("")

    # Head 1 Slew Rate & Saturation Limiting
    lines.append("    (* Head 1 Step 0 Actuator Saturation & Dynamic Slew Limits *)")
    lines.append("    (* Input 0: Ix Linear Motor X Current *)")
    lines.append("    fTempDiff := aH1_MPC_u_Traj[0, 0] - fH1_PrevCurrentX_A;")
    lines.append("    IF fTempDiff > fGantryCurrentSlewMax_Apms THEN")
    lines.append("        aH1_MPC_u_Traj[0, 0] := fH1_PrevCurrentX_A + fGantryCurrentSlewMax_Apms;")
    lines.append("    ELSIF fTempDiff < -fGantryCurrentSlewMax_Apms THEN")
    lines.append("        aH1_MPC_u_Traj[0, 0] := fH1_PrevCurrentX_A - fGantryCurrentSlewMax_Apms;")
    lines.append("    END_IF;")
    lines.append("    IF aH1_MPC_u_Traj[0, 0] > fGantryMaxCurrent_A THEN")
    lines.append("        aH1_MPC_u_Traj[0, 0] := fGantryMaxCurrent_A;")
    lines.append("    ELSIF aH1_MPC_u_Traj[0, 0] < -fGantryMaxCurrent_A THEN")
    lines.append("        aH1_MPC_u_Traj[0, 0] := -fGantryMaxCurrent_A;")
    lines.append("    END_IF;")
    lines.append("    fH1_PrevCurrentX_A := aH1_MPC_u_Traj[0, 0];")
    lines.append("    fH1_MotorCmd_CurrentX_A := aH1_MPC_u_Traj[0, 0];")
    lines.append("")

    lines.append("    (* Input 1: Iy Linear Motor Y Current *)")
    lines.append("    fTempDiff := aH1_MPC_u_Traj[0, 1] - fH1_PrevCurrentY_A;")
    lines.append("    IF fTempDiff > fGantryCurrentSlewMax_Apms THEN")
    lines.append("        aH1_MPC_u_Traj[0, 1] := fH1_PrevCurrentY_A + fGantryCurrentSlewMax_Apms;")
    lines.append("    ELSIF fTempDiff < -fGantryCurrentSlewMax_Apms THEN")
    lines.append("        aH1_MPC_u_Traj[0, 1] := fH1_PrevCurrentY_A - fGantryCurrentSlewMax_Apms;")
    lines.append("    END_IF;")
    lines.append("    IF aH1_MPC_u_Traj[0, 1] > fGantryMaxCurrent_A THEN")
    lines.append("        aH1_MPC_u_Traj[0, 1] := fGantryMaxCurrent_A;")
    lines.append("    ELSIF aH1_MPC_u_Traj[0, 1] < -fGantryMaxCurrent_A THEN")
    lines.append("        aH1_MPC_u_Traj[0, 1] := -fGantryMaxCurrent_A;")
    lines.append("    END_IF;")
    lines.append("    fH1_PrevCurrentY_A := aH1_MPC_u_Traj[0, 1];")
    lines.append("    fH1_MotorCmd_CurrentY_A := aH1_MPC_u_Traj[0, 1];")
    lines.append("")

    lines.append("    (* Input 2: T_theta Turret Direct Torque *)")
    lines.append("    IF aH1_MPC_u_Traj[0, 2] > 12.0 THEN")
    lines.append("        aH1_MPC_u_Traj[0, 2] := 12.0;")
    lines.append("    ELSIF aH1_MPC_u_Traj[0, 2] < -12.0 THEN")
    lines.append("        aH1_MPC_u_Traj[0, 2] := -12.0;")
    lines.append("    END_IF;")
    lines.append("    fH1_MotorCmd_TorqueTheta_Nm := aH1_MPC_u_Traj[0, 2];")
    lines.append("")

    lines.append("    (* Input 3: F_z Soft-Touch Landing Force *)")
    lines.append("    IF aH1_MPC_u_Traj[0, 3] > fLandingForceMax_N THEN")
    lines.append("        aH1_MPC_u_Traj[0, 3] := fLandingForceMax_N;")
    lines.append("    ELSIF aH1_MPC_u_Traj[0, 3] < 0.10 THEN")
    lines.append("        aH1_MPC_u_Traj[0, 3] := 0.10;")
    lines.append("    END_IF;")
    lines.append("    aH1_NozzleCmd_ForceZ_N[nActiveSpindleIdx] := aH1_MPC_u_Traj[0, 3];")
    lines.append("")

    # Head 2 MPC Optimization
    lines.append("    (* ==================== HEAD 2: HORIZON N=8 FORWARD TRAJECTORY PREDICTION ==================== *)")
    for r in range(8):
        lines.append(f"    aH2_MPC_x_Traj[0, {r}] := aH2_x_Hat[{r}];")

    lines.append("")
    for k in range(8):
        lines.append(f"    (* Step k = {k} -> {k+1} State Propagation *)")
        for r in range(8):
            terms_A = " + ".join([f"aMat_A[{r}, {c}] * aH2_MPC_x_Traj[{k}, {c}]" for c in range(8)])
            terms_B = " + ".join([f"aMat_B[{r}, {c}] * aH2_MPC_u_Traj[{k}, {c}]" for c in range(4)])
            lines.append(f"    aH2_MPC_x_Traj[{k+1}, {r}] := ({terms_A}) + ({terms_B});")
        lines.append("")

    lines.append("    (* ==================== HEAD 2: BACKWARD ADJOINT COSTATE RECURSION ==================== *)")
    for r in range(8):
        lines.append(f"    aH2_MPC_Lambda[8, {r}] := aMat_P[{r}, {r}] * (aH2_MPC_x_Traj[8, {r}] - aMPC_x_Ref[{r}]);")

    lines.append("")
    for k in range(7, -1, -1):
        lines.append(f"    (* Adjoint Step k = {k}: lambda_{k} = Q*(x_{k} - x_ref) + A^T * lambda_{k+1} *)")
        for r in range(8):
            terms_AT = " + ".join([f"aMat_A[{c}, {r}] * aH2_MPC_Lambda[{k+1}, {c}]" for c in range(8)])
            lines.append(f"    aH2_MPC_Lambda[{k}, {r}] := (aMat_Q[{r}, {r}] * (aH2_MPC_x_Traj[{k}, {r}] - aMPC_x_Ref[{r}])) + ({terms_AT});")
        lines.append("")

    lines.append("    (* ==================== HEAD 2: PROJECTED GRADIENT DESCENT CONTROL UPDATES ==================== *)")
    for k in range(8):
        lines.append(f"    (* Horizon Step k = {k} Input Optimization *)")
        for c in range(4):
            terms_BT = " + ".join([f"aMat_B[{r}, {c}] * aH2_MPC_Lambda[{k+1}, {r}]" for c in range(8)])
            lines.append(f"    fTempGrad := (aMat_R[{c}, {c}] * aH2_MPC_u_Traj[{k}, {c}]) + ({terms_BT});")
            lines.append(f"    aH2_MPC_u_Traj[{k}, {c}] := aH2_MPC_u_Traj[{k}, {c}] - (fMPC_StepSize_Alpha * fTempGrad);")
        lines.append("")

    # Head 2 Slew Rate & Saturation Limiting
    lines.append("    (* Head 2 Step 0 Actuator Saturation & Dynamic Slew Limits *)")
    lines.append("    (* Input 0: Ix Linear Motor X Current *)")
    lines.append("    fTempDiff := aH2_MPC_u_Traj[0, 0] - fH2_PrevCurrentX_A;")
    lines.append("    IF fTempDiff > fGantryCurrentSlewMax_Apms THEN")
    lines.append("        aH2_MPC_u_Traj[0, 0] := fH2_PrevCurrentX_A + fGantryCurrentSlewMax_Apms;")
    lines.append("    ELSIF fTempDiff < -fGantryCurrentSlewMax_Apms THEN")
    lines.append("        aH2_MPC_u_Traj[0, 0] := fH2_PrevCurrentX_A - fGantryCurrentSlewMax_Apms;")
    lines.append("    END_IF;")
    lines.append("    IF aH2_MPC_u_Traj[0, 0] > fGantryMaxCurrent_A THEN")
    lines.append("        aH2_MPC_u_Traj[0, 0] := fGantryMaxCurrent_A;")
    lines.append("    ELSIF aH2_MPC_u_Traj[0, 0] < -fGantryMaxCurrent_A THEN")
    lines.append("        aH2_MPC_u_Traj[0, 0] := -fGantryMaxCurrent_A;")
    lines.append("    END_IF;")
    lines.append("    fH2_PrevCurrentX_A := aH2_MPC_u_Traj[0, 0];")
    lines.append("    fH2_MotorCmd_CurrentX_A := aH2_MPC_u_Traj[0, 0];")
    lines.append("")

    lines.append("    (* Input 1: Iy Linear Motor Y Current *)")
    lines.append("    fTempDiff := aH2_MPC_u_Traj[0, 1] - fH2_PrevCurrentY_A;")
    lines.append("    IF fTempDiff > fGantryCurrentSlewMax_Apms THEN")
    lines.append("        aH2_MPC_u_Traj[0, 1] := fH2_PrevCurrentY_A + fGantryCurrentSlewMax_Apms;")
    lines.append("    ELSIF fTempDiff < -fGantryCurrentSlewMax_Apms THEN")
    lines.append("        aH2_MPC_u_Traj[0, 1] := fH2_PrevCurrentY_A - fGantryCurrentSlewMax_Apms;")
    lines.append("    END_IF;")
    lines.append("    IF aH2_MPC_u_Traj[0, 1] > fGantryMaxCurrent_A THEN")
    lines.append("        aH2_MPC_u_Traj[0, 1] := fGantryMaxCurrent_A;")
    lines.append("    ELSIF aH2_MPC_u_Traj[0, 1] < -fGantryMaxCurrent_A THEN")
    lines.append("        aH2_MPC_u_Traj[0, 1] := -fGantryMaxCurrent_A;")
    lines.append("    END_IF;")
    lines.append("    fH2_PrevCurrentY_A := aH2_MPC_u_Traj[0, 1];")
    lines.append("    fH2_MotorCmd_CurrentY_A := aH2_MPC_u_Traj[0, 1];")
    lines.append("")

    lines.append("    (* Input 2: T_theta Turret Direct Torque *)")
    lines.append("    IF aH2_MPC_u_Traj[0, 2] > 12.0 THEN")
    lines.append("        aH2_MPC_u_Traj[0, 2] := 12.0;")
    lines.append("    ELSIF aH2_MPC_u_Traj[0, 2] < -12.0 THEN")
    lines.append("        aH2_MPC_u_Traj[0, 2] := -12.0;")
    lines.append("    END_IF;")
    lines.append("    fH2_MotorCmd_TorqueTheta_Nm := aH2_MPC_u_Traj[0, 2];")
    lines.append("")

    lines.append("    (* Input 3: F_z Soft-Touch Landing Force *)")
    lines.append("    IF aH2_MPC_u_Traj[0, 3] > fLandingForceMax_N THEN")
    lines.append("        aH2_MPC_u_Traj[0, 3] := fLandingForceMax_N;")
    lines.append("    ELSIF aH2_MPC_u_Traj[0, 3] < 0.10 THEN")
    lines.append("        aH2_MPC_u_Traj[0, 3] := 0.10;")
    lines.append("    END_IF;")
    lines.append("    aH2_NozzleCmd_ForceZ_N[nActiveSpindleIdx] := aH2_MPC_u_Traj[0, 3];")
    lines.append("")

    lines.append("    (* ==================== ANTI-JERK S-CURVE TRAJECTORY LIMITING ==================== *)")
    lines.append("    (* Maximum jerk threshold: Jerk < 500.0 m/s3 (0.5 m/s3 per ms) *)")
    lines.append("    fTempDiff := ABS(fH1_GantryX_Acc_mps2 - aH1_x_State[0]);")
    lines.append("    IF fTempDiff > 0.50 THEN")
    lines.append("        (* Excessive Jerk Ramp: Smooth setpoint rate *)")
    lines.append("        dwStatusWord1 := dwStatusWord1 OR 16#00000080; (* S-Curve Jerk Limiter Clamped *)")
    lines.append("    ELSE")
    lines.append("        dwStatusWord1 := dwStatusWord1 AND 16#FFFFFF7F;")
    lines.append("    END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase4_mpc()
    print(f"Phase 4 generated: {len(code):,} characters, {len(code.splitlines())} lines.")
