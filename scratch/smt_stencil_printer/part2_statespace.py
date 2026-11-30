"""Part 2: Discrete 8x8 State-Space Matrix Init, First-Principles Rheology & Unrolled Observer."""

def generate_part2() -> str:
    L = []
    L.append("(* ============================================================================ *)")
    L.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE MODEL & 8x8 OBSERVER  *)")
    L.append("(* ============================================================================ *)")
    L.append("(* State Vector x[0..7]:                                                      *)")
    L.append("(*   x[0]: Front Squeegee Downforce [N]      x[4]: PCB-Stencil Align X Err [um]*)")
    L.append("(*   x[1]: Rear Squeegee Downforce [N]       x[5]: PCB-Stencil Align Y Err [um]*)")
    L.append("(*   x[2]: Squeegee Traverse Speed [mm/s]    x[6]: Solder Paste Visc Dev [Pa.s]*)")
    L.append("(*   x[3]: Z-Lift Separation Speed [um/s]    x[7]: Wiper Vacuum Level [mbar]   *)")
    L.append("(* Input Vector u[0..5]:                                                      *)")
    L.append("(*   u[0]: Front Force Valve Command [N]     u[3]: Z-Lift Separation Cmd [um/s]*)")
    L.append("(*   u[1]: Rear Force Valve Command [N]      u[4]: UVW Align Correction [um]   *)")
    L.append("(*   u[2]: Traverse Servo Velocity [mm/s]    u[5]: Wiper Vacuum Blower [%]     *)")
    L.append("(* ============================================================================ *)")
    L.append("")
    L.append("IF NOT bMatricesInitialized THEN")
    L.append("    (* --- 2.1 Explicit 8x8 Discrete State Transition Matrix A_Sys (Ts=0.50ms) --- *)")
    A_mat = [
        [0.985000,  0.000000, -0.012500,  0.000000,  0.000000,  0.000000,  0.004500,  0.000000],
        [0.000000,  0.985000,  0.012500,  0.000000,  0.000000,  0.000000,  0.004500,  0.000000],
        [-0.000850,  0.000850,  0.992000,  0.000000,  0.000000,  0.000000, -0.002800,  0.000000],
        [0.000000,  0.000000,  0.000000,  0.978000,  0.000000,  0.000000, -0.001500, -0.000250],
        [0.000000,  0.000000,  0.000150,  0.000000,  0.995000,  0.000120,  0.000000,  0.000000],
        [0.000000,  0.000000,  0.000120,  0.000000, -0.000120,  0.995000,  0.000000,  0.000000],
        [0.000350,  0.000350, -0.001850,  0.000000,  0.000000,  0.000000,  0.982000,  0.000000],
        [0.000000,  0.000000,  0.000000,  0.000150,  0.000000,  0.000000,  0.000000,  0.989000],
    ]
    for r in range(8):
        for c in range(8):
            L.append(f"    A_Sys[{r},{c}] := {A_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.2 Explicit 8x6 Discrete Input Coupling Matrix B_Sys --- *)")
    B_mat = [
        [ 0.015000,  0.000000,  0.000250,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.015000, -0.000250,  0.000000,  0.000000,  0.000000],
        [-0.000120,  0.000120,  0.008000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.022000,  0.000000,  0.000150],
        [ 0.000000,  0.000000,  0.000050,  0.000000, -0.095000,  0.000000],
        [ 0.000000,  0.000000,  0.000040,  0.000000, -0.000500,  0.000000],
        [ 0.000150,  0.000150, -0.000850,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000080,  0.000000, -0.350000],
    ]
    for r in range(8):
        for c in range(6):
            L.append(f"    B_Sys[{r},{c}] := {B_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.3 Explicit 8x8 Output Observation Matrix C_Sys --- *)")
    C_mat = [
        [ 1.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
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
        [ 0.005000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.005000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.002500,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.001500,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.008500,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000500,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000000,  0.000000,  0.015000],
    ]
    for r in range(8):
        for c in range(6):
            L.append(f"    D_Sys[{r},{c}] := {D_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.5 Explicit 8x8 Luenberger Observer Gain Matrix L_Obs --- *)")
    L_mat = [
        [ 0.285000,  0.000000, -0.002500,  0.000000,  0.000000,  0.000000,  0.001200,  0.000000],
        [ 0.000000,  0.285000,  0.002500,  0.000000,  0.000000,  0.000000,  0.001200,  0.000000],
        [-0.001500,  0.001500,  0.245000,  0.000000,  0.000000,  0.000000, -0.000850,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.315000,  0.000000,  0.000000, -0.000450, -0.000120],
        [ 0.000000,  0.000000,  0.000025,  0.000000,  0.345000,  0.000250,  0.000000,  0.000000],
        [ 0.000000,  0.000000,  0.000020,  0.000000, -0.000250,  0.345000,  0.000000,  0.000000],
        [ 0.000850,  0.000850, -0.000450,  0.000000,  0.000000,  0.000000,  0.265000,  0.000000],
        [ 0.000000,  0.000000,  0.000000,  0.000050,  0.000000,  0.000000,  0.000000,  0.275000],
    ]
    for r in range(8):
        for c in range(8):
            L.append(f"    L_Obs[{r},{c}] := {L_mat[r][c]:+.6f};")
    L.append("")
    L.append("    (* --- 2.6 Explicit MPC State Penalty Matrix Q_MPC (8x8) --- *)")
    Q_diag = [1.85, 1.85, 0.45, 1.25, 15.0, 15.0, 0.35, 0.08]
    for r in range(8):
        for c in range(8):
            if r == c:
                L.append(f"    Q_MPC[{r},{c}] := {Q_diag[r]:.6f};")
            elif (r == 4 and c == 5) or (r == 5 and c == 4):
                L.append(f"    Q_MPC[{r},{c}] := 0.250000;")
            else:
                L.append(f"    Q_MPC[{r},{c}] := 0.000000;")
    L.append("")
    L.append("    (* --- 2.7 Explicit MPC Control Penalty Matrix R_MPC (6x6) --- *)")
    R_diag = [0.12, 0.12, 0.06, 0.08, 0.45, 0.04]
    for r in range(6):
        for c in range(6):
            if r == c:
                L.append(f"    R_MPC[{r},{c}] := {R_diag[r]:.6f};")
            else:
                L.append(f"    R_MPC[{r},{c}] := 0.000000;")
    L.append("")
    L.append("    (* --- 2.8 Explicit MPC Terminal Riccati Matrix P_MPC (8x8) --- *)")
    P_diag = [4.20, 4.20, 1.15, 3.45, 38.0, 38.0, 0.95, 0.22]
    for r in range(8):
        for c in range(8):
            if r == c:
                L.append(f"    P_MPC[{r},{c}] := {P_diag[r]:.6f};")
            elif (r == 4 and c == 5) or (r == 5 and c == 4):
                L.append(f"    P_MPC[{r},{c}] := 0.850000;")
            else:
                L.append(f"    P_MPC[{r},{c}] := 0.000000;")
    L.append("")
    L.append("    (* --- 2.9 Actuator Box Limits & Maximum Slew Constraints --- *)")
    u_mins = ["0.0", "0.0", "-250.0", "0.0", "-25.0", "0.0"]
    u_maxs = ["250.0", "250.0", "250.0", "5000.0", "25.0", "100.0"]
    du_maxs = ["15.0", "15.0", "25.0", "250.0", "2.5", "10.0"]
    for c in range(6):
        L.append(f"    u_Min[{c}] := {u_mins[c]};")
        L.append(f"    u_Max[{c}] := {u_maxs[c]};")
        L.append(f"    deltaU_Max[{c}] := {du_maxs[c]};")
    L.append("")
    L.append("    bMatricesInitialized := TRUE;")
    L.append("END_IF;")
    L.append("")
    L.append("(* ============================================================================ *)")
    L.append("(* 2.10 NON-NEWTONIAN THIXOTROPIC SOLDER PASTE RHEOLOGY OBSERVER               *)")
    L.append("(* ============================================================================ *)")
    L.append("(* Solder Paste Shear Strain Rate under squeegee blade attack angle [1/s] *)")
    L.append("IF ABS(u_Control[2]) > 0.1 THEN")
    L.append("    rEstPasteShearRate_s1 := (ABS(u_Control[2]) * 1000.0 * COS(rSpPrintAngle_deg * 3.14159265 / 180.0)) / 150.0;")
    L.append("ELSE")
    L.append("    rEstPasteShearRate_s1 := 0.05;")
    L.append("END_IF;")
    L.append("")
    L.append("(* Herschel-Bulkley Non-Newtonian Apparent Viscosity Formulation [Pa.s] *)")
    L.append("rEstPasteViscosity_Pas := rPasteConsistency_K * EXP((rPasteFlowIndex_n - 1.0) * LN(MAX(rEstPasteShearRate_s1, 0.1))) +")
    L.append("                          (rPasteYieldStress_Pa / MAX(rEstPasteShearRate_s1, 0.1));")
    L.append("")
    L.append("(* Environmental Temperature and Humidity Compensation Factors *)")
    L.append("rEstPasteViscosity_Pas := rEstPasteViscosity_Pas * (1.0 - 0.015 * (rAmbientTemp_degC - 23.5)) *")
    L.append("                          (1.0 + 0.005 * (rAmbientHumidity_pct - 45.0));")
    L.append("")
    L.append("(* Paste Rolling Hydrodynamic Resistance Drag Force on Squeegee [N] *)")
    L.append("rEstPasteRollingDrag_N := 0.045 * (rPasteRollDia_mm * rPasteRollDia_mm) * (ABS(u_Control[2]) / 60.0);")
    L.append("")
    L.append("(* Real-Time Thixotropic Structural Parameter Evolution (Rebuilding vs Breakdown) *)")
    L.append("rPasteStructureParam := rPasteStructureParam + (rPasteThixRecoveryRate * (1.0 - rPasteStructureParam) -")
    L.append("                        rPasteThixBreakdownRate * rEstPasteShearRate_s1 * rPasteStructureParam) * rDt_s;")
    L.append("IF rPasteStructureParam > 1.0 THEN")
    L.append("    rPasteStructureParam := 1.0;")
    L.append("ELSIF rPasteStructureParam < 0.05 THEN")
    L.append("    rPasteStructureParam := 0.05;")
    L.append("END_IF;")
    L.append("")
    L.append("(* Solder Paste Stiffening on Idle Detection & Kneading Requirement *)")
    L.append("IF ABS(u_Control[2]) < 0.5 THEN")
    L.append("    rPrinterIdleTimer_s := rPrinterIdleTimer_s + rDt_s;")
    L.append("ELSE")
    L.append("    rPrinterIdleTimer_s := 0.0;")
    L.append("END_IF;")
    L.append("IF rPrinterIdleTimer_s >= rSpMaxIdleTimeBeforeKnead_s THEN")
    L.append("    bNeedKneadingCycle := TRUE;")
    L.append("END_IF;")
    L.append("")
    L.append("(* ============================================================================ *)")
    L.append("(* 2.11 DOWNSTREAM 3D SPI CLOSED-LOOP RECURSIVE OFFSET INTEGRATION             *)")
    L.append("(* ============================================================================ *)")
    L.append("IF bSpiDataValid THEN")
    L.append("    (* Chauvenet / Outlier Rejection Check *)")
    L.append("    IF (ABS(rSpiOffsetX_um) <= 30.0) AND (ABS(rSpiOffsetY_um) <= 30.0) AND (ABS(rSpiOffsetTheta_urad) <= 150.0) THEN")
    L.append("        (* Recursive EWMA Auto-Trim Filter with Deadband Elimination *)")
    L.append("        IF ABS(rSpiOffsetX_um) > rSpiDeadband_um THEN")
    L.append("            rSpiFilteredOffsetX_um := (1.0 - rSpiGainFactor) * rSpiFilteredOffsetX_um + rSpiGainFactor * rSpiOffsetX_um;")
    L.append("        END_IF;")
    L.append("        IF ABS(rSpiOffsetY_um) > rSpiDeadband_um THEN")
    L.append("            rSpiFilteredOffsetY_um := (1.0 - rSpiGainFactor) * rSpiFilteredOffsetY_um + rSpiGainFactor * rSpiOffsetY_um;")
    L.append("        END_IF;")
    L.append("        IF ABS(rSpiOffsetTheta_urad) > 1.5 THEN")
    L.append("            rSpiFilteredOffsetTheta_urad := (1.0 - rSpiGainFactor) * rSpiFilteredOffsetTheta_urad + rSpiGainFactor * rSpiOffsetTheta_urad;")
    L.append("        END_IF;")
    L.append("        iSpiConsecutiveAnomalies := 0;")
    L.append("    ELSE")
    L.append("        iSpiConsecutiveAnomalies := iSpiConsecutiveAnomalies + 1;")
    L.append("    END_IF;")
    L.append("")
    L.append("    (* Hard Saturation Clamp on Closed-Loop Offset Correction *)")
    L.append("    IF rSpiFilteredOffsetX_um > rSpiMaxCorrectionLimit_um THEN")
    L.append("        rSpiFilteredOffsetX_um := rSpiMaxCorrectionLimit_um;")
    L.append("    ELSIF rSpiFilteredOffsetX_um < -rSpiMaxCorrectionLimit_um THEN")
    L.append("        rSpiFilteredOffsetX_um := -rSpiMaxCorrectionLimit_um;")
    L.append("    END_IF;")
    L.append("    IF rSpiFilteredOffsetY_um > rSpiMaxCorrectionLimit_um THEN")
    L.append("        rSpiFilteredOffsetY_um := rSpiMaxCorrectionLimit_um;")
    L.append("    ELSIF rSpiFilteredOffsetY_um < -rSpiMaxCorrectionLimit_um THEN")
    L.append("        rSpiFilteredOffsetY_um := -rSpiMaxCorrectionLimit_um;")
    L.append("    END_IF;")
    L.append("END_IF;")
    L.append("rEstSpiCorrOffsetX_um := rSpiFilteredOffsetX_um;")
    L.append("rEstSpiCorrOffsetY_um := rSpiFilteredOffsetY_um;")
    L.append("rEstSpiCorrOffsetTheta_urad := rSpiFilteredOffsetTheta_urad;")
    L.append("")
    L.append("(* ============================================================================ *)")
    L.append("(* 2.12 SUB-MICRON MACHINE VISION PCB & STENCIL FIDUCIAL ALIGNMENT             *)")
    L.append("(* ============================================================================ *)")
    L.append("IF bPcbFidCaptured AND bStencilFidCaptured THEN")
    L.append("    rVisionAlignErrX_um := ((rCamPcbFid1_X_um + rCamPcbFid2_X_um) - (rCamStencilFid1_X_um + rCamStencilFid2_X_um)) * 0.5;")
    L.append("    rVisionAlignErrY_um := ((rCamPcbFid1_Y_um + rCamPcbFid2_Y_um) - (rCamStencilFid1_Y_um + rCamStencilFid2_Y_um)) * 0.5;")
    L.append("    rVisionAlignErrTheta_urad := ((rCamPcbFid2_Y_um - rCamPcbFid1_Y_um) - (rCamStencilFid2_Y_um - rCamStencilFid1_Y_um)) / 250.0;")
    L.append("    bVisionAligned := (ABS(rVisionAlignErrX_um) < 0.50) AND (ABS(rVisionAlignErrY_um) < 0.50) AND (ABS(rVisionAlignErrTheta_urad) < 2.50);")
    L.append("ELSE")
    L.append("    bVisionAligned := FALSE;")
    L.append("END_IF;")
    L.append("")
    L.append("(* ============================================================================ *)")
    L.append("(* 2.13 ASSEMBLE SENSOR MEASUREMENT VECTOR y_Meas[0..7]                        *)")
    L.append("(* ============================================================================ *)")
    L.append("y_Meas[0] := rVotedSqueegeeForceFront_N;")
    L.append("y_Meas[1] := rVotedSqueegeeForceRear_N;")
    L.append("y_Meas[2] := u_Control[2]; (* Squeegee velocity feedback [mm/s] *)")
    L.append("y_Meas[3] := u_Control[3]; (* Z-lift separation speed feedback [um/s] *)")
    L.append("y_Meas[4] := rVisionAlignErrX_um + rEstSpiCorrOffsetX_um;")
    L.append("y_Meas[5] := rVisionAlignErrY_um + rEstSpiCorrOffsetY_um;")
    L.append("y_Meas[6] := rEstPasteViscosity_Pas - 195.0; (* Viscosity deviation from nominal *)")
    L.append("y_Meas[7] := rVotedWiperVac_mbar;")
    L.append("")
    L.append("(* ============================================================================ *)")
    L.append("(* 2.14 UNROLLED LUENBERGER OBSERVER INNOVATION & NEXT STATE ESTIMATION         *)")
    L.append("(* ============================================================================ *)")
    # Output prediction y_Pred[r] = sum C[r,c]*x[c] + sum D[r,c]*u[c]
    for r in range(8):
        c_terms = [f"C_Sys[{r},{c}] * x_State[{c}]" for c in range(8) if C_mat[r][c] != 0.0]
        d_terms = [f"D_Sys[{r},{c}] * u_Control[{c}]" for c in range(6) if D_mat[r][c] != 0.0]
        all_terms = c_terms + d_terms
        rhs = " + ".join(all_terms) if all_terms else "0.0"
        L.append(f"y_Pred[{r}] := {rhs};")
    L.append("")
    # Innovation y_Innov[r] = y_Meas[r] - y_Pred[r]
    for r in range(8):
        L.append(f"y_Innov[{r}] := y_Meas[{r}] - y_Pred[{r}];")
    L.append("")
    # State update x_HatNext[r] = sum A[r,c]*x[c] + sum B[r,c]*u[c] + sum L[r,c]*y_Innov[c]
    for r in range(8):
        a_terms = [f"A_Sys[{r},{c}] * x_State[{c}]" for c in range(8)]
        b_terms = [f"B_Sys[{r},{c}] * u_Control[{c}]" for c in range(6)]
        l_terms = [f"L_Obs[{r},{c}] * y_Innov[{c}]" for c in range(8)]
        L.append(f"x_HatNext[{r}] := " + " + ".join(a_terms + b_terms + l_terms) + ";")
    L.append("")
    # Latch updated state
    for r in range(8):
        L.append(f"x_State[{r}] := x_HatNext[{r}];")
    L.append("")
    return "\n".join(L)

if __name__ == "__main__":
    txt = generate_part2()
    print(f"Part 2 generated: {len(txt):,d} characters")
