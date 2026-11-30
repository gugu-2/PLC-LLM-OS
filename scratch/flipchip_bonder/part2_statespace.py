"""Part 2: Discrete 8x8 State-Space Matrix Init, First-Principles Physics & Unrolled Observer."""

def generate_part2() -> str:
    L = []
    L.append("(* ============================================================================ *)")
    L.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE MODEL & 8x8 OBSERVER  *)")
    L.append("(* ============================================================================ *)")
    L.append("(* State Vector x[0..7]:                                                      *)")
    L.append("(*   x[0]: Bond Head Z Position [um]         x[4]: Thermal Z-Drift [um]       *)")
    L.append("(*   x[1]: Bond Head Z Velocity [mm/s]       x[5]: Die-Pad Align X Err [um]   *)")
    L.append("(*   x[2]: Voice-Coil Z-Force [N]            x[6]: Die-Pad Align Y Err [um]   *)")
    L.append("(*   x[3]: Ceramic Pulse Heater Temp [deg C] x[7]: Chamber O2 Conc [ppm]      *)")
    L.append("(* Input Vector u[0..5]:                                                      *)")
    L.append("(*   u[0]: Voice-Coil Current [A]            u[3]: Piezo Fine Y Trim [um]     *)")
    L.append("(*   u[1]: Ceramic Pulse Heat PWM [%]        u[4]: Heated Anvil Power [%]     *)")
    L.append("(*   u[2]: Piezo Fine X Trim [um]            u[5]: N2 Purge MFC Flow [slpm]   *)")
    L.append("(* ============================================================================ *)")
    L.append("")
    L.append("IF NOT bMatricesInitialized THEN")
    L.append("    (* --- 2.1 Explicit 8x8 Discrete State Transition Matrix A_Sys (Ts=0.25ms) --- *)")
    A_mat = [
        [1.000000,  0.250000, -0.000420,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [-0.001200, 0.994480, -0.000172,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [0.018500, -0.042000,  0.986500,  0.000850,  0.001200,  0.000000,  0.000000,  0.000000],
        [0.000000,  0.000000,  0.000000,  0.999963,  0.000000,  0.000000,  0.000000, -0.000015],
        [0.000000,  0.000000, -0.000080,  0.000176,  0.998500,  0.000000,  0.000000,  0.000000],
        [0.000000,  0.000000,  0.000025,  0.000045,  0.000030,  0.992000,  0.000250,  0.000000],
        [0.000000,  0.000000,  0.000020,  0.000040,  0.000028, -0.000250,  0.992000,  0.000000],
        [0.000000,  0.000000,  0.000000,  0.000012,  0.000000,  0.000000,  0.000000,  0.999450],
    ]
    for r in range(8):
        for c in range(8):
            L.append(f"    A_Sys[{r},{c}] := {A_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.2 Explicit 8x6 Discrete Input Coupling Matrix B_Sys --- *)")
    B_mat = [
        [ 0.001045,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.008362,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.654000,  0.000120,  0.000000,  0.000000,  0.000000, -0.000040],
        [ 0.000000,  0.001053,  0.000000,  0.000000,  0.000045, -0.000180],
        [ 0.000000,  0.000018,  0.000000,  0.000000,  0.000012,  0.000000],
        [ 0.000015,  0.000000, -0.085000,  0.000400,  0.000000,  0.000000],
        [ 0.000012,  0.000000, -0.000400, -0.085000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000005, -0.000420],
    ]
    for r in range(8):
        for c in range(6):
            L.append(f"    B_Sys[{r},{c}] := {B_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.3 Explicit 8x8 Output Observation Matrix C_Sys --- *)")
    C_mat = [
        [ 1.000000,  0.000000,  0.000000,  0.000000,  1.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  1.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  1.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  1.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  1.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  1.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  1.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  1.000000],
    ]
    for r in range(8):
        for c in range(8):
            L.append(f"    C_Sys[{r},{c}] := {C_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.4 Explicit 8x6 Direct Feedthrough Matrix D_Sys --- *)")
    D_mat = [
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.025000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.012000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.012000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
    ]
    for r in range(8):
        for c in range(6):
            L.append(f"    D_Sys[{r},{c}] := {D_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.5 Explicit 8x8 Luenberger Observer Gain Matrix L_Obs --- *)")
    L_mat = [
        [ 0.420000,  0.035000, -0.000200,  0.000000, -0.150000,  0.000000,  0.000000,  0.000000],
        [ 0.085000,  0.380000, -0.000500,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.001000, -0.002000,  0.550000,  0.000400,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.480000,  0.000000,  0.000000,  0.000000, -0.000100],
        [ 0.002500,  0.000000,  0.000000,  0.018000,  0.220000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.520000,  0.004000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000, -0.004000,  0.520000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.350000],
    ]
    for r in range(8):
        for c in range(8):
            L.append(f"    L_Obs[{r},{c}] := {L_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.6 Explicit MPC Penalty Matrices Q_MPC (8x8), R_MPC (6x6), P_MPC (8x8) --- *)")
    Q_diag = [12.0, 2.5, 45.0, 38.0, 18.0, 120.0, 120.0, 15.0]
    for r in range(8):
        for c in range(8):
            val = Q_diag[r] if r == c else (0.35 if abs(r-c) == 1 and r in (5,6) else 0.0)
            L.append(f"    Q_MPC[{r},{c}] := {val:+.6f};")
    L.append("")
    R_diag = [1.80, 0.25, 2.40, 2.40, 0.45, 0.30]
    for r in range(6):
        for c in range(6):
            val = R_diag[r] if r == c else 0.0
            L.append(f"    R_MPC[{r},{c}] := {val:+.6f};")
    L.append("")
    P_diag = [28.0, 6.0, 95.0, 82.0, 40.0, 260.0, 260.0, 32.0]
    for r in range(8):
        for c in range(8):
            val = P_diag[r] if r == c else (0.85 if abs(r-c) == 1 and r in (5,6) else 0.0)
            L.append(f"    P_MPC[{r},{c}] := {val:+.6f};")
    L.append("")
    L.append("    (* --- 2.7 Actuator Box Bounds & Per-Scan Slew Rate Limits --- *)")
    u_mins = [-12.0, 0.0, -50.0, -50.0, 0.0, 2.0]
    u_maxs = [12.0, 100.0, 50.0, 50.0, 100.0, 80.0]
    du_maxs = [3.5, 25.0, 2.5, 2.5, 5.0, 4.0]
    for i in range(6):
        L.append(f"    u_Min[{i}] := {u_mins[i]:.4f}; u_Max[{i}] := {u_maxs[i]:.4f}; du_SlewMax[{i}] := {du_maxs[i]:.4f};")
    L.append("")
    L.append("    (* --- 2.8 Initial State Seed from Live Sensors --- *)")
    L.append("    x_State[0] := rVotedZPos_um;")
    L.append("    x_State[1] := 0.0;")
    L.append("    x_State[2] := rVotedZForce_N;")
    L.append("    x_State[3] := rVotedToolTemp_C;")
    L.append("    x_State[4] := 0.0;")
    L.append("    x_State[5] := 0.0;")
    L.append("    x_State[6] := 0.0;")
    L.append("    x_State[7] := rVotedO2Conc_ppm;")
    L.append("    bMatricesInitialized := TRUE;")
    L.append("END_IF;")
    L.append("")

    # First-principles nonlinear compensation & measurement assembly
    L.append("(* --- 2.9 First-Principles Cyber-Physical Compensation & Vision Fusion --- *)")
    L.append("rPhysZVelEst_mms := (rVotedZPos_um - rPrevZPosForVel_um) * 0.001 / rDt_s;")
    L.append("rPrevZPosForVel_um := rVotedZPos_um;")
    L.append("")
    L.append("(* Thermo-mechanical Z-column expansion drift model: dZ = CTE * L_eff * dT - Compliance * F *)")
    L.append("rPhysThermalDeltaT_K := rVotedToolTemp_C - rAmbientTemp_C;")
    L.append("rPhysThermalGrowth_um := rThermalExpansionCoeff * rEffectiveHeadLen_um * rPhysThermalDeltaT_K;")
    L.append("rPhysMechDeflect_um := rVotedZForce_N * 0.0115; (* 11.5 nm/N bond head structural compliance *)")
    L.append("rEstThermalZDrift_um := rPhysThermalGrowth_um - rPhysMechDeflect_um;")
    L.append("")
    L.append("(* Dual-camera die-to-substrate alignment fusion with Abbe tilt error cancellation *)")
    L.append("rPhysAbbeErrX_um := rAbbeOffsetZ_um * (rCoplanarityTiltX_urad * 1.0E-6);")
    L.append("rPhysAbbeErrY_um := rAbbeOffsetZ_um * (rCoplanarityTiltY_urad * 1.0E-6);")
    L.append("IF bVisionDataValid THEN")
    L.append("    rVisionAlignErrX_um := (rVisionDieX_um - rVisionSubX_um) - rSpAlignX_um + rPhysAbbeErrX_um;")
    L.append("    rVisionAlignErrY_um := (rVisionDieY_um - rVisionSubY_um) - rSpAlignY_um + rPhysAbbeErrY_um;")
    L.append("    rVisionAlignErrTh_urad := (rVisionDieTheta_urad - rVisionSubTheta_urad) - rSpAlignTheta_urad;")
    L.append("ELSE")
    L.append("    (* Dead-reckoning encoder propagation between camera strobe locks *)")
    L.append("    rVisionAlignErrX_um := (rStageX_Enc_um - rSpAlignX_um) * 0.05 + 0.95 * x_State[5];")
    L.append("    rVisionAlignErrY_um := (rStageY_Enc_um - rSpAlignY_um) * 0.05 + 0.95 * x_State[6];")
    L.append("    rVisionAlignErrTh_urad := rStageTheta_Enc_urad - rSpAlignTheta_urad;")
    L.append("END_IF;")
    L.append("rEstAlignRadialErr_nm := SQRT(rVisionAlignErrX_um * rVisionAlignErrX_um + rVisionAlignErrY_um * rVisionAlignErrY_um) * 1000.0;")
    L.append("")
    L.append("(* Assemble Measurement Vector y_Meas[0..7] *)")
    L.append("y_Meas[0] := rVotedZPos_um;")
    L.append("y_Meas[1] := rPhysZVelEst_mms;")
    L.append("y_Meas[2] := rVotedZForce_N;")
    L.append("y_Meas[3] := rVotedToolTemp_C;")
    L.append("y_Meas[4] := rEstThermalZDrift_um;")
    L.append("y_Meas[5] := rVisionAlignErrX_um;")
    L.append("y_Meas[6] := rVisionAlignErrY_um;")
    L.append("y_Meas[7] := rVotedO2Conc_ppm;")
    L.append("")

    # Completely unrolled y_Pred = C_Sys * x_State + D_Sys * u_Act
    L.append("(* --- 2.10 Unrolled Output Prediction: y_Pred = C_Sys * x_State + D_Sys * u_Act --- *)")
    for r in range(8):
        terms_c = [f"C_Sys[{r},{c}] * x_State[{c}]" for c in range(8)]
        terms_d = [f"D_Sys[{r},{c}] * u_Act[{c}]" for c in range(6)]
        expr = " +\n    ".join(terms_c + terms_d)
        L.append(f"y_Pred[{r}] :=\n    {expr};")
    L.append("")

    # Innovation vector
    L.append("(* --- 2.11 Observer Innovation Vector: y_Innov = y_Meas - y_Pred --- *)")
    for r in range(8):
        L.append(f"y_Innov[{r}] := y_Meas[{r}] - y_Pred[{r}];")
    L.append("")

    # Completely unrolled x_Next = A_Sys * x_State + B_Sys * u_Act + L_Obs * y_Innov
    L.append("(* --- 2.12 Unrolled State-Space Propagation & Luenberger Correction: x[k+1] = A*x + B*u + L*innov --- *)")
    for r in range(8):
        terms_a = [f"A_Sys[{r},{c}] * x_State[{c}]" for c in range(8)]
        terms_b = [f"B_Sys[{r},{c}] * u_Act[{c}]" for c in range(6)]
        terms_l = [f"L_Obs[{r},{c}] * y_Innov[{c}]" for c in range(8)]
        expr = " +\n    ".join(terms_a + terms_b + terms_l)
        L.append(f"x_Next[{r}] :=\n    {expr};")
    L.append("")
    L.append("(* --- 2.13 State Update & Nonlinear Squeeze-Film / Convective Boundary Clamp --- *)")
    for r in range(8):
        L.append(f"x_State[{r}] := x_Next[{r}];")
    L.append("IF x_State[3] < 10.0 THEN x_State[3] := 10.0; END_IF;")
    L.append("IF x_State[3] > 460.0 THEN x_State[3] := 460.0; END_IF;")
    L.append("IF x_State[7] < 0.1 THEN x_State[7] := 0.1; END_IF;")
    L.append("")
    return "\n".join(L)
