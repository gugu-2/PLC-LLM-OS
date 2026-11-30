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
        "STATES: [MeltTemp, KeyholeDepth, BusbarDiff, FocusErr, PressA, PressB, MixerTemp, ClampDeflect]"
    ))

    # Nominal 8x8 A matrix (physically realistic discrete time step Ts ~ 2 ms)
    A_nom = [
        [0.9420,  0.0185,  0.0320, -0.0045,  0.0000,  0.0000,  0.0000,  0.0012],
        [0.0240,  0.9150,  0.0085, -0.0120,  0.0000,  0.0000,  0.0000,  0.0035],
        [0.0190,  0.0060,  0.9680, -0.0015,  0.0000,  0.0000,  0.0000,  0.0008],
        [-0.0012, 0.0008,  0.0022,  0.8650,  0.0000,  0.0000,  0.0000,  0.0140],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.9350,  0.0120, -0.0180,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0120,  0.9350, -0.0180,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0025,  0.0025,  0.9880,  0.0000],
        [0.0002,  0.0000,  0.0005,  0.0010,  0.0000,  0.0000,  0.0000,  0.9100],
    ]

    # Nominal 8x8 B matrix: u[1..8] = [LaserPwr_kW, GalvoVel_mms, FocusCmd_mm, ArgonValve_pct, PumpA_rpm, PumpB_rpm, Heater_pct, ClampPress_bar]
    B_nom = [
        [38.5000, -0.0420, -1.8500, -0.1800,  0.0000,  0.0000,  0.0000,  0.0500],
        [42.0000, -0.0550, -2.4000,  0.1200,  0.0000,  0.0000,  0.0000,  0.1500],
        [ 6.8000, -0.0150, -0.2500, -0.0800,  0.0000,  0.0000,  0.0000,  0.0400],
        [ 0.4500,  0.0040, 18.5000,  0.0100,  0.0000,  0.0000,  0.0000, -0.2200],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0850,  0.0080, -0.0120,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0080,  0.0850, -0.0120,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0015,  0.0015,  0.0450,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0320],
    ]

    # Output observation matrix C (8x8)
    C_obs = [
        [1.0000,  0.0120,  0.0450,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0080,  1.0000,  0.0000, -0.1500,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0250,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0800],
        [0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0050,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0050,  1.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000],
    ]

    # Feedthrough matrix D (8x8)
    D_obs = [
        [0.1200,  0.0000,  0.0000, -0.0050,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.2500, -0.0020, -0.0500,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0150,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.1000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0040,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0040,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0020,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0050],
    ]

    # Luenberger Observer Gain L (8x8)
    L_gain = [
        [0.2850,  0.0150,  0.0220, -0.0040,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0180,  0.3100,  0.0050, -0.0120,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0120,  0.0040,  0.2450,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000, -0.0020,  0.0000,  0.3400,  0.0000,  0.0000,  0.0000,  0.0150],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.2950,  0.0100, -0.0050,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0100,  0.2950, -0.0050,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0020,  0.0020,  0.2200,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0020,  0.0000,  0.0000,  0.0000,  0.2750],
    ]

    # MPC Cost Matrices Q, P, R (8x8)
    Q_diag = [0.0085, 0.0140, 0.0020, 0.0250, 0.4500, 0.4500, 0.1800, 1.2000]
    P_diag = [0.0240, 0.0420, 0.0065, 0.0680, 1.1500, 1.1500, 0.5200, 3.2000]
    R_diag = [1.8000, 0.0012, 2.4000, 0.0450, 0.0085, 0.0085, 0.0650, 0.9500]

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
            q_val = Q_diag[r] if r == c else (0.0015 if (r == 4 and c == 5) or (r == 5 and c == 4) else (0.0008 if (r == 0 and c == 1) or (r == 1 and c == 0) else 0.0))
            p_val = P_diag[r] if r == c else (0.0040 if (r == 4 and c == 5) or (r == 5 and c == 4) else (0.0020 if (r == 0 and c == 1) or (r == 1 and c == 0) else 0.0))
            r_val = R_diag[r] if r == c else (0.0010 if (r == 4 and c == 5) or (r == 5 and c == 4) else 0.0)
            parts.append(f"    matQ_State[{r+1},{c+1}] := {q_val:.4f}; matP_Term[{r+1},{c+1}] := {p_val:.4f}; matR_Input[{r+1},{c+1}] := {r_val:.4f};\n")

    # Bounds and initial states
    u_min = [0.0, 10.0, -3.5, 0.0, 0.0, 0.0, 0.0, 0.0]
    u_max = [6.0, 1200.0, 3.5, 100.0, 180.0, 180.0, 100.0, 8.0]
    du_max = [0.65, 120.0, 0.45, 8.0, 18.0, 18.0, 12.0, 0.65]
    x_init = [25.0, 0.0, 25.0, 0.0, 0.0, 0.0, 32.0, 0.0]

    parts.append("\n    (* Initial state vector x[1..8] and actuator bounds u_min, u_max, du_max *)\n")
    for i in range(8):
        parts.append(
            f"    vecX_Est[{i+1}] := {x_init[i]:.4f}; vecX_Next[{i+1}] := {x_init[i]:.4f}; "
            f"vecU_Act[{i+1}] := 0.0; vecU_Prev[{i+1}] := 0.0;\n"
            f"    vecU_Min[{i+1}] := {u_min[i]:.4f}; vecU_Max[{i+1}] := {u_max[i]:.4f}; vecDU_Max[{i+1}] := {du_max[i]:.4f};\n"
        )

    parts.append("\n    (* Initialize 24-tab quality arrays and 50-module SPC circular buffers *)\n")
    parts.append("    FOR iLoopIdx := 1 TO 24 DO\n")
    parts.append("        arrTabEnergy_J[iLoopIdx] := 0.0;\n")
    parts.append("        arrTabDepth_um[iLoopIdx] := 0.0;\n")
    parts.append("        arrTabPass[iLoopIdx] := FALSE;\n")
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
    parts.append("        arrSpcDepth_um[iLoopIdx] := 1450.0;\n")
    parts.append("        arrSpcEnergy_J[iLoopIdx] := 168.0;\n")
    parts.append("        arrSpcMeltTemp_degC[iLoopIdx] := 1380.0;\n")
    parts.append("        arrSpcBeadMass_g[iLoopIdx] := 185.0;\n")
    parts.append("        arrSpcMixRatio_pct[iLoopIdx] := 0.0;\n")
    parts.append("        arrSpcClampForce_kN[iLoopIdx] := 12.5;\n")
    parts.append("    END_FOR;\n")
    parts.append("    bFirstScanDone := TRUE;\n")
    parts.append("END_IF;\n\n")

    # First-principles nonlinear parameter scheduling
    parts.append(
        "(* --- FIRST-PRINCIPLES NONLINEAR COUPLING & GAIN SCHEDULING --- *)\n"
        "(* 1. 1070 nm Fiber Laser Keyhole Absorption Efficiency eta(T_melt, BackReflection) *)\n"
        "IF lrVotedLaserPwr_kW > 0.25 THEN\n"
        "    lrKeyholeEfficiencyEta := 0.86 - (0.28 * (lrBackReflection_W / (lrVotedLaserPwr_kW * 1000.0)));\n"
        "ELSE\n"
        "    lrKeyholeEfficiencyEta := 0.55;\n"
        "END_IF;\n"
        "IF lrKeyholeEfficiencyEta < 0.35 THEN\n"
        "    lrKeyholeEfficiencyEta := 0.35;\n"
        "ELSIF lrKeyholeEfficiencyEta > 0.94 THEN\n"
        "    lrKeyholeEfficiencyEta := 0.94;\n"
        "END_IF;\n\n"
        "(* 2. Copper/Aluminum Busbar Intermetallic Thermal Coupling Factor alpha(T_seam) *)\n"
        "lrThermalCouplingAlpha := 1.0 + (0.0018 * (lrBusbarSeamTemp_degC - 25.0));\n"
        "IF lrThermalCouplingAlpha < 0.85 THEN\n"
        "    lrThermalCouplingAlpha := 0.85;\n"
        "ELSIF lrThermalCouplingAlpha > 1.35 THEN\n"
        "    lrThermalCouplingAlpha := 1.35;\n"
        "END_IF;\n\n"
        "(* 3. Arrhenius Polyurethane Gap Filler Viscosity Model mu(T_mixer) [Pa*s] *)\n"
        "lrViscosityArrheniusFactor := EXP(0.032 * (35.0 - lrPasteMixerTemp_degC));\n"
        "IF lrViscosityArrheniusFactor < 0.45 THEN\n"
        "    lrViscosityArrheniusFactor := 0.45;\n"
        "ELSIF lrViscosityArrheniusFactor > 2.40 THEN\n"
        "    lrViscosityArrheniusFactor := 2.40;\n"
        "END_IF;\n"
        "lrObsViscosity_Pas := 12.5 * lrViscosityArrheniusFactor;\n\n"
    )

    # Explicit assignment of matA_Dyn and matB_Dyn (all 64 entries explicitly mapped!)
    parts.append("(* --- EXPLICIT GAIN-SCHEDULED STATE-SPACE MATRICES A(k) AND B(k) (8x8) --- *)\n")
    for r in range(8):
        for c in range(8):
            if r in (0, 1, 2) and c in (0, 1, 2):
                parts.append(f"matA_Dyn[{r+1},{c+1}] := matA_Nom[{r+1},{c+1}] * (0.95 + 0.05 * lrThermalCouplingAlpha);\n")
            elif r in (4, 5) and c in (4, 5):
                parts.append(f"matA_Dyn[{r+1},{c+1}] := matA_Nom[{r+1},{c+1}] * (0.92 + 0.08 * lrViscosityArrheniusFactor);\n")
            else:
                parts.append(f"matA_Dyn[{r+1},{c+1}] := matA_Nom[{r+1},{c+1}];\n")
    parts.append("\n")
    for r in range(8):
        for c in range(8):
            if r in (0, 1) and c == 0:
                parts.append(f"matB_Dyn[{r+1},{c+1}] := matB_Nom[{r+1},{c+1}] * (lrKeyholeEfficiencyEta / 0.82) * lrThermalCouplingAlpha;\n")
            elif r in (4, 5) and c in (4, 5):
                parts.append(f"matB_Dyn[{r+1},{c+1}] := matB_Nom[{r+1},{c+1}] * lrViscosityArrheniusFactor;\n")
            else:
                parts.append(f"matB_Dyn[{r+1},{c+1}] := matB_Nom[{r+1},{c+1}];\n")
    parts.append("\n")

    # Assemble conditioned measurement vector vecY_Meas[1..8]
    parts.append(
        "(* --- MAP CONDITIONED 2oo3 TMR & FIELD SENSORS TO MEASUREMENT VECTOR y[1..8] --- *)\n"
        "vecY_Meas[1] := lrVotedMeltTemp_degC;  (* Melt pool pyrometer [deg C] *)\n"
        "vecY_Meas[2] := lrOctKeyholeDepth_um;  (* OCT optical keyhole depth [um] *)\n"
        "vecY_Meas[3] := lrBusbarSeamTemp_degC; (* Busbar substrate IR temp [deg C] *)\n"
        "vecY_Meas[4] := lrGalvoFollowErr_um;   (* 3D Galvo focal tracking error [um] *)\n"
        "vecY_Meas[5] := lrVotedPressA_bar;     (* Part-A resin manifold pressure [bar] *)\n"
        "vecY_Meas[6] := lrVotedPressB_bar;     (* Part-B hardener manifold pressure [bar] *)\n"
        "vecY_Meas[7] := lrPasteMixerTemp_degC; (* Static mixer paste temp [deg C] *)\n"
        "vecY_Meas[8] := lrVotedClampPos_mm;    (* Clamp tooling LVDT displacement [mm] *)\n\n"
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
        (1, 15.0, 3200.0, "Melt pool peak temperature [deg C]"),
        (2, 0.0, 4500.0, "Keyhole penetration depth [um]"),
        (3, 15.0, 800.0, "Busbar intermetallic thermal diffusion [deg C]"),
        (4, -500.0, 500.0, "3D Galvo dynamic focal shift error [um]"),
        (5, 0.0, 150.0, "Gap filler Part-A pressure [bar]"),
        (6, 0.0, 150.0, "Gap filler Part-B pressure [bar]"),
        (7, 15.0, 85.0, "Static mixer paste temperature [deg C]"),
        (8, 0.0, 160.0, "Module clamp deflection/displacement [mm]"),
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
    parts.append("\nlrObsKeyholeDepth_um := vecX_Est[2];\n\n")
    return "".join(parts)
