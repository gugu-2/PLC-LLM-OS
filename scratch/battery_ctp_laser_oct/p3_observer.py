"""
Phase 2: First-Principles 8x8 Discrete Cyber-Physical State-Space Estimation
x[k+1] = A(k)*x[k] + B(k)*u[k] + L*(y_meas[k] - y_hat[k])
y_hat[k] = C*x[k] + D*u[k]
"""
from p0_config import banner


def build_observer() -> str:
    parts = []
    parts.append(banner(
        "PHASE 2: FIRST-PRINCIPLES 8x8 CYBER-PHYSICAL STATE-SPACE OBSERVER",
        "STATES: [KeyholeDepth, MeltTemp, HazTemp, JointGap, ClampForce, GasFlow, GalvoErr, OpticTemp]"
    ))

    # Nominal 8x8 A matrix (physically realistic discrete time step Ts ~ 2 ms)
    A_nom = [
        [0.9150,  0.0240,  0.0080, -0.0150,  0.0035,  0.0020, -0.0040,  0.0000],
        [0.0185,  0.9380,  0.0350, -0.0080,  0.0012, -0.0015, -0.0025,  0.0000],
        [0.0060,  0.0220,  0.9650, -0.0020,  0.0008,  0.0000,  0.0000,  0.0000],
        [-0.0025, -0.0010,  0.0000,  0.8850, -0.0450,  0.0000,  0.0015,  0.0000],
        [0.0000,  0.0000,  0.0000, -0.0015,  0.9250,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9420,  0.0000, -0.0080],
        [-0.0008,  0.0012,  0.0000,  0.0020,  0.0000,  0.0000,  0.8520,  0.0015],
        [0.0005,  0.0015,  0.0000,  0.0000,  0.0000, -0.0025,  0.0010,  0.9780],
    ]

    # Nominal 8x8 B matrix: u[1..8] = [LaserPwr_kW, GalvoVel_mms, WobbleFreq_Hz, WobbleAmp_mm, ClampPress_bar, GasFlow_Lpm, KnifePress_bar, FocusShift_um]
    B_nom = [
        [48.5000, -0.0650,  0.0045, -8.5000,  0.1200,  0.0250,  0.0000, -0.4500],
        [42.0000, -0.0820, -0.0035, -5.2000,  0.0400, -0.0850,  0.0000, -0.2200],
        [ 8.5000, -0.0180,  0.0010,  1.8000,  0.0250, -0.0150,  0.0000, -0.0500],
        [-1.2000,  0.0050,  0.0000,  0.4500, -4.8000,  0.0000,  0.0000,  0.0100],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  1.8500,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.8500, -0.0120,  0.0000],
        [ 0.0050,  0.0180,  0.0085,  4.2000,  0.0000,  0.0000,  0.0000,  0.0250],
        [ 0.0850,  0.0000,  0.0000,  0.0000,  0.0000, -0.0045, -0.0180,  0.0080],
    ]

    # Output observation matrix C (8x8)
    C_obs = [
        [1.0000,  0.0080,  0.0000, -0.1200,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0150,  1.0000,  0.0350,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0040,  0.0250,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  1.0000, -0.0250,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000],
    ]

    # Feedthrough matrix D (8x8)
    D_obs = [
        [0.2500, -0.0020,  0.0000, -0.0500,  0.0000,  0.0000,  0.0000, -0.0100],
        [0.1800,  0.0000,  0.0000, -0.0250,  0.0000, -0.0050,  0.0000,  0.0000],
        [0.0200,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000, -0.0400,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0850,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0500, -0.0010,  0.0000],
        [0.0000,  0.0025,  0.0010,  0.0800,  0.0000,  0.0000,  0.0000,  0.0050],
        [0.0040,  0.0000,  0.0000,  0.0000,  0.0000, -0.0010, -0.0020,  0.0000],
    ]

    # Luenberger Observer Gain L (8x8)
    L_gain = [
        [0.3200,  0.0180,  0.0050, -0.0120,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0220,  0.2950,  0.0250, -0.0050,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0080,  0.0150,  0.2450,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0040, -0.0020,  0.0000,  0.3100, -0.0150,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000, -0.0080,  0.2850,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.2650,  0.0000, -0.0020],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.3400,  0.0000],
        [0.0010,  0.0020,  0.0000,  0.0000,  0.0000, -0.0010,  0.0000,  0.2250],
    ]

    # MPC Cost Matrices Q, P, R (8x8)
    Q_diag = [0.0150, 0.0090, 0.0025, 0.0350, 0.5500, 0.1200, 0.0450, 0.8500]
    P_diag = [0.0450, 0.0280, 0.0080, 0.0950, 1.4500, 0.3500, 0.1250, 2.4000]
    R_diag = [2.2000, 0.0015, 0.0008, 1.8500, 0.0120, 0.0065, 0.0045, 0.0020]

    parts.append("(* --- FIRST-SCAN INITIALIZATION OF 8x8 STATE-SPACE & MPC COST MATRICES --- *)\n")
    parts.append("IF NOT bFirstScanDone THEN\n")
    for name, mat, comment in [
        ("matA_Nom", A_nom, "Nominal discrete system dynamics A [dimless]"),
        ("matB_Nom", B_nom, "Nominal discrete control input matrix B [phys/u]"),
        ("matC_Obs", C_obs, "State observation matrix C [y/x]"),
        ("matD_Obs", D_obs, "Direct feedthrough matrix D [y/u]"),
        ("matL_Gain", L_gain, "Luenberger observer innovation gain L [x/y]"),
    ]:
        parts.append(f"    (* {comment} *)\n")
        for r in range(8):
            row_str = "    "
            for c in range(8):
                row_str += f"{name}[{r+1},{c+1}] := {mat[r][c]:.4f}; "
            parts.append(row_str + "\n")
        parts.append("\n")

    # Initialize Q, P, R with slight off-diagonal cross-coupling
    parts.append("    (* MPC State Penalty Matrix Q, Terminal Cost P, Input Suppression R *)\n")
    for r in range(8):
        for c in range(8):
            q_val = Q_diag[r] if r == c else (0.0012 if (r == 0 and c == 1) or (r == 1 and c == 0) else (0.0008 if (r == 3 and c == 4) or (r == 4 and c == 3) else 0.0))
            p_val = P_diag[r] if r == c else (0.0035 if (r == 0 and c == 1) or (r == 1 and c == 0) else (0.0022 if (r == 3 and c == 4) or (r == 4 and c == 3) else 0.0))
            r_val = R_diag[r] if r == c else (0.0005 if (r == 2 and c == 3) or (r == 3 and c == 2) else 0.0)
            parts.append(f"    matQ_State[{r+1},{c+1}] := {q_val:.4f}; matP_Term[{r+1},{c+1}] := {p_val:.4f}; matR_Input[{r+1},{c+1}] := {r_val:.4f};\n")

    # Bounds and initial states
    # u = [LaserPwr_kW, GalvoVel_mms, WobbleFreq_Hz, WobbleAmp_mm, ClampPress_bar, GasFlow_Lpm, KnifePress_bar, FocusShift_um]
    u_min = [0.0, 20.0, 100.0, 0.10, 0.5, 5.0, 2.0, -400.0]
    u_max = [6.0, 600.0, 1000.0, 1.80, 8.0, 50.0, 8.0, 400.0]
    du_max = [0.60, 45.0, 80.0, 0.15, 0.75, 4.0, 0.50, 40.0]
    x_init = [0.0, 25.0, 25.0, 18.0, 0.0, 0.0, 0.0, 23.0]

    parts.append("\n    (* Initial state vector x[1..8] and actuator bounds u_min, u_max, du_max *)\n")
    for i in range(8):
        parts.append(
            f"    vecX_Est[{i+1}] := {x_init[i]:.4f}; vecX_Next[{i+1}] := {x_init[i]:.4f}; "
            f"vecU_Act[{i+1}] := 0.0; vecU_Prev[{i+1}] := 0.0;\n"
            f"    vecU_Min[{i+1}] := {u_min[i]:.4f}; vecU_Max[{i+1}] := {u_max[i]:.4f}; vecDU_Max[{i+1}] := {du_max[i]:.4f};\n"
        )

    parts.append("\n    (* Initialize 32-joint quality arrays and 50-pack SPC circular buffers *)\n")
    parts.append("    FOR iLoopIdx := 1 TO 32 DO\n")
    parts.append("        arrJointKeyholeDepth_um[iLoopIdx] := 0.0;\n")
    parts.append("        arrJointPulseEnergy_J[iLoopIdx] := 0.0;\n")
    parts.append("        arrJointMeltTemp_degC[iLoopIdx] := 25.0;\n")
    parts.append("        arrJointPreWeldGap_um[iLoopIdx] := 0.0;\n")
    parts.append("        arrJointPostWeldBead_um[iLoopIdx] := 0.0;\n")
    parts.append("        arrJointQualityPass[iLoopIdx] := FALSE;\n")
    parts.append("    END_FOR;\n")
    parts.append("    FOR iLoopIdx := 1 TO 24 DO\n")
    parts.append("        arrAlmActive[iLoopIdx] := FALSE;\n")
    parts.append("        arrAlmLatched[iLoopIdx] := FALSE;\n")
    parts.append("        arrAlmAcked[iLoopIdx] := TRUE;\n")
    parts.append("        arrAlmShelved[iLoopIdx] := FALSE;\n")
    parts.append("        arrAlmTier[iLoopIdx] := 0;\n")
    parts.append("        arrAlmPriority[iLoopIdx] := 4;\n")
    parts.append("        arrAlmOnDelay_ms[iLoopIdx] := 0.0;\n")
    parts.append("        arrAlmOffDelay_ms[iLoopIdx] := 0.0;\n")
    parts.append("        arrAlmShelveTimer_ms[iLoopIdx] := 0.0;\n")
    parts.append("        arrAlmEscalateTimer_ms[iLoopIdx] := 0.0;\n")
    parts.append("    END_FOR;\n")
    parts.append("    FOR iLoopIdx := 1 TO 50 DO\n")
    parts.append("        arrSpcDepth_um[iLoopIdx] := 1250.0;\n")
    parts.append("        arrSpcEnergy_J[iLoopIdx] := 86.4;\n")
    parts.append("        arrSpcMeltTemp_degC[iLoopIdx] := 1480.0;\n")
    parts.append("        arrSpcClampForce_kN[iLoopIdx] := 14.0;\n")
    parts.append("        arrSpcJointGap_um[iLoopIdx] := 18.0;\n")
    parts.append("        arrSpcBeadHeight_um[iLoopIdx] := 120.0;\n")
    parts.append("    END_FOR;\n")
    parts.append("    bFirstScanDone := TRUE;\n")
    parts.append("END_IF;\n\n")

    # First-principles nonlinear parameter scheduling
    parts.append(
        "(* --- FIRST-PRINCIPLES NONLINEAR COUPLING & GAIN SCHEDULING --- *)\n"
        "(* 1. 1070 nm Fiber Laser Keyhole Absorption Efficiency eta(T_melt, BackReflection) *)\n"
        "IF lrVotedLaserPwr_kW > 0.30 THEN\n"
        "    lrKeyholeAbsorptionEta := 0.88 - (0.32 * (lrLaserBackReflection_W / (lrVotedLaserPwr_kW * 1000.0)));\n"
        "ELSE\n"
        "    lrKeyholeAbsorptionEta := 0.58;\n"
        "END_IF;\n"
        "IF lrKeyholeAbsorptionEta < 0.38 THEN\n"
        "    lrKeyholeAbsorptionEta := 0.38;\n"
        "ELSIF lrKeyholeAbsorptionEta > 0.95 THEN\n"
        "    lrKeyholeAbsorptionEta := 0.95;\n"
        "END_IF;\n\n"
        "(* 2. Copper/Aluminum Busbar Thermal Diffusion Coupling Alpha(T_substrate) *)\n"
        "lrThermalCouplingAlpha := 1.0 + (0.0016 * (lrBusbarSubstrateTemp_degC - 25.0));\n"
        "IF lrThermalCouplingAlpha < 0.82 THEN\n"
        "    lrThermalCouplingAlpha := 0.82;\n"
        "ELSIF lrThermalCouplingAlpha > 1.38 THEN\n"
        "    lrThermalCouplingAlpha := 1.38;\n"
        "END_IF;\n\n"
        "(* 3. Wobble Plume Shielding Suppression Efficiency Factor *)\n"
        "IF lrTargetWobbleFreq_Hz > 150.0 THEN\n"
        "    lrWobblePlasmaCoupling := 1.0 + (0.00045 * (lrTargetWobbleFreq_Hz - 150.0));\n"
        "ELSE\n"
        "    lrWobblePlasmaCoupling := 1.0;\n"
        "END_IF;\n"
        "IF lrWobblePlasmaCoupling > 1.40 THEN\n"
        "    lrWobblePlasmaCoupling := 1.40;\n"
        "END_IF;\n\n"
    )

    # Explicit assignment of matA_Dyn and matB_Dyn (all 64 entries explicitly mapped!)
    parts.append("(* --- EXPLICIT GAIN-SCHEDULED STATE-SPACE MATRICES A(k) AND B(k) (8x8) --- *)\n")
    for r in range(8):
        for c in range(8):
            if r in (0, 1, 2) and c in (0, 1, 2):
                parts.append(f"matA_Dyn[{r+1},{c+1}] := matA_Nom[{r+1},{c+1}] * (0.94 + 0.06 * lrThermalCouplingAlpha);\n")
            elif r == 0 and c == 3:
                parts.append(f"matA_Dyn[{r+1},{c+1}] := matA_Nom[{r+1},{c+1}] * lrWobblePlasmaCoupling;\n")
            else:
                parts.append(f"matA_Dyn[{r+1},{c+1}] := matA_Nom[{r+1},{c+1}];\n")
    parts.append("\n")
    for r in range(8):
        for c in range(8):
            if r in (0, 1) and c == 0:
                parts.append(f"matB_Dyn[{r+1},{c+1}] := matB_Nom[{r+1},{c+1}] * (lrKeyholeAbsorptionEta / 0.85) * lrThermalCouplingAlpha;\n")
            elif r == 0 and c in (2, 3):
                parts.append(f"matB_Dyn[{r+1},{c+1}] := matB_Nom[{r+1},{c+1}] * lrWobblePlasmaCoupling;\n")
            else:
                parts.append(f"matB_Dyn[{r+1},{c+1}] := matB_Nom[{r+1},{c+1}];\n")
    parts.append("\n")

    # Assemble conditioned measurement vector vecY_Meas[1..8]
    parts.append(
        "(* --- MAP CONDITIONED 2oo3 TMR & FIELD SENSORS TO MEASUREMENT VECTOR y[1..8] --- *)\n"
        "vecY_Meas[1] := lrVotedOctDepth_um;        (* Coaxial OCT keyhole penetration [um] *)\n"
        "vecY_Meas[2] := lrVotedMeltTemp_degC;      (* Coaxial two-color melt pyrometer [deg C] *)\n"
        "vecY_Meas[3] := lrBusbarSubstrateTemp_degC;(* Substrate HAZ temperature [deg C] *)\n"
        "vecY_Meas[4] := lrOctPreWeldSeamGap_um;    (* Pre-weld OCT busbar seam micro-gap [um] *)\n"
        "vecY_Meas[5] := lrVotedClampForceZ1_kN;    (* Clamping matrix Zone 1 load cell [kN] *)\n"
        "vecY_Meas[6] := lrVotedGasFlow_Lpm;        (* Shielding gas volumetric flow [L/min] *)\n"
        "vecY_Meas[7] := lrGalvoContourError_um;    (* 2D Galvo contouring error vector [um] *)\n"
        "vecY_Meas[8] := lrOpticCoverGlassTemp_degC;(* Scanning optics protective slide [deg C] *)\n\n"
    )

    # Explicit unrolled y_hat[k] = C*x[k] + D*u[k] and innovation e_y[k] = y_meas - y_hat
    parts.append("(* --- EXPLICIT UNROLLED OUTPUT EQUATION: y_hat[k] = C*x[k] + D*u[k] & INNOVATION --- *)\n")
    for r in range(8):
        cx_terms = " + ".join([f"(matC_Obs[{r+1},{c+1}] * vecX_Est[{c+1}])" for c in range(8)])
        du_terms = " + ".join([f"(matD_Obs[{r+1},{c+1}] * vecU_Act[{c+1}])" for c in range(8)])
        parts.append(f"vecY_Hat[{r+1}] := {cx_terms} + {du_terms};\n")
        parts.append(f"vecInnov[{r+1}] := vecY_Meas[{r+1}] - vecY_Hat[{r+1}];\n")

    parts.append("\n(* --- OBSERVER INNOVATION EUCLIDEAN NORM DIAGNOSTIC --- *)\n")
    innov_sq = " + ".join([f"(vecInnov[{r+1}] * vecInnov[{r+1}])" for r in range(8)])
    parts.append(f"lrObsResidualNorm := SQRT({innov_sq});\n\n")

    # Explicit unrolled x[k+1] = A(k)*x[k] + B(k)*u[k] + L*(y_meas[k] - y_hat[k])
    parts.append("(* --- EXPLICIT UNROLLED STATE PROPAGATION: x[k+1] = A(k)*x[k] + B(k)*u[k] + L*e_y[k] --- *)\n")
    for r in range(8):
        ax_terms = " + ".join([f"(matA_Dyn[{r+1},{c+1}] * vecX_Est[{c+1}])" for c in range(8)])
        bu_terms = " + ".join([f"(matB_Dyn[{r+1},{c+1}] * vecU_Act[{c+1}])" for c in range(8)])
        le_terms = " + ".join([f"(matL_Gain[{r+1},{c+1}] * vecInnov[{c+1}])" for c in range(8)])
        parts.append(f"vecX_Next[{r+1}] := {ax_terms}\n")
        parts.append(f"                 + {bu_terms}\n")
        parts.append(f"                 + {le_terms};\n")

    # Physical state bounds clamping
    state_bounds = [
        (1, 0.0, 3500.0, "Keyhole capillary penetration depth [um]"),
        (2, 15.0, 3200.0, "Melt pool core peak temperature [deg C]"),
        (3, 15.0, 850.0, "Busbar substrate HAZ temperature [deg C]"),
        (4, 0.0, 450.0, "Busbar-to-terminal micro-gap width [um]"),
        (5, 0.0, 25.0, "Clamping matrix reaction force [kN]"),
        (6, 0.0, 60.0, "Shielding gas boundary flow rate [L/min]"),
        (7, -350.0, 350.0, "Galvo 2D contouring tracking error [um]"),
        (8, 15.0, 95.0, "Scanning lens cover glass temperature [deg C]"),
    ]
    parts.append("\n(* --- PHYSICAL STATE BOUNDS ENFORCEMENT & STATE UPDATE --- *)\n")
    for idx, smin, smax, sdesc in state_bounds:
        parts.append(
            f"IF vecX_Next[{idx}] < {smin} THEN\n"
            f"    vecX_Next[{idx}] := {smin};\n"
            f"ELSIF vecX_Next[{idx}] > {smax} THEN\n"
            f"    vecX_Next[{idx}] := {smax};\n"
            f"END_IF;\n"
            f"vecX_Est[{idx}] := vecX_Next[{idx}]; (* {sdesc} *)\n"
        )
    parts.append("\nlrObsKeyholeDepth_um := vecX_Est[1];\n")
    parts.append("lrObsMeltTemp_degC     := vecX_Est[2];\n")
    parts.append("lrObsHazTemp_degC      := vecX_Est[3];\n\n")
    return "".join(parts)


if __name__ == "__main__":
    text = build_observer()
    print(f"p3_observer chars: {len(text):,}")
