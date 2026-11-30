"""
Phase 2: First-Principles Cyber-Physical 8x8 Discrete State-Space Estimation
& 12-Head High-Frequency Piezo Dynamic Seam Roll Radial/Axial Force Observer (< 1 ms)
Explicitly unrolls all 8x8 A, 8x4 B, 6x8 C, 6x4 D, 8x6 L matrix operations and all 12 heads.
"""

def generate_state_space_observer() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES 8x8 STATE-SPACE & <1 ms 12-HEAD PIEZO OBSERVER     *)")
    lines.append("(* ============================================================================ *)")
    lines.append("(* --- 2.1 One-Time Discrete State-Space Matrices Initialization (Ts = 1 ms) --- *)")
    lines.append("IF bSysFirstScan OR (NOT bObsInitialized) THEN")
    lines.append("    (* Initialize A_mat [8x8], B_mat [8x4], C_mat [6x8], D_mat [6x4], L_obs [8x6] *)")

    # Physically grounded 8x8 discrete A matrix (Ts = 1 ms)
    A = [
        [0.9965,  0.0000, -0.0004, -0.0003,  0.0000,  0.0000, -0.0001, -0.0002],
        [0.0573,  0.9880,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0001],
        [0.0012,  0.0000,  0.9420, -0.0140,  0.0000,  0.0000,  0.0018,  0.0025],
        [0.0008,  0.0000,  0.0320,  0.9350,  0.0000,  0.0000,  0.0024,  0.0031],
        [-0.0003, 0.0000,  0.0000,  0.0000,  0.9680,  0.0000,  0.0000,  0.0004],
        [0.0005,  0.0000,  0.0000,  0.0000, -0.0285,  0.9740,  0.0000,  0.0000],
        [0.0040,  0.0000, -0.0110, -0.0150,  0.0080,  0.0000,  0.9610, -0.0015],
        [0.0004,  0.0000,  0.0001,  0.0002,  0.0000,  0.0000,  0.0000,  0.9992],
    ]
    B = [
        [0.0038,  0.0000,  0.0000,  0.0000],
        [0.0002,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0540,  0.0000,  0.0012],
        [0.0000,  0.0680,  0.0000,  0.0035],
        [0.0000,  0.0000,  0.0195,  0.0000],
        [0.0000,  0.0000, -0.0145,  0.0000],
        [0.0000, -0.0020,  0.0000,  0.0480],
        [0.0001,  0.0000, -0.0002,  0.0000],
    ]
    C = [
        [1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0290,  0.0015,  0.0000,  0.0000,  0.0004,  0.0000],
        [0.0000,  0.0000,  0.0035,  0.0410,  0.0000,  0.0000,  0.0006,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000],
    ]
    D = [
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0015, 0.0000, 0.0002],
        [0.0000, 0.0022, 0.0000, 0.0004],
        [0.0000, 0.0000, 0.0040, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000],
    ]
    L = [
        [0.2800,  0.0120, -0.0040, -0.0030,  0.0000,  0.0000],
        [0.0150,  0.3400,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0020,  0.0000,  0.4200,  0.0450,  0.0000,  0.0000],
        [0.0015,  0.0000,  0.0350,  0.4600,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.3800, -0.0180],
        [0.0000,  0.0000,  0.0000,  0.0000, -0.0240,  0.3200],
        [0.0050,  0.0000,  0.0850,  0.1100,  0.0120,  0.0000],
        [0.0012,  0.0000,  0.0040,  0.0060,  0.0000,  0.0000],
    ]

    for i in range(8):
        for j in range(8):
            lines.append(f"    A_mat[{i+1}, {j+1}] := {A[i][j]:.5f};")
    for i in range(8):
        for m in range(4):
            lines.append(f"    B_mat[{i+1}, {m+1}] := {B[i][m]:.5f};")
    for p in range(6):
        for j in range(8):
            lines.append(f"    C_mat[{p+1}, {j+1}] := {C[p][j]:.5f};")
    for p in range(6):
        for m in range(4):
            lines.append(f"    D_mat[{p+1}, {m+1}] := {D[p][m]:.5f};")
    for i in range(8):
        for p in range(6):
            lines.append(f"    L_obs[{i+1}, {p+1}] := {L[i][p]:.5f};")

    lines.append("    (* Initialize state vector x_state[1..8] at safe nominal equilibrium *)")
    lines.append("    x_state[1] := rTMR_TurretSpd_Voted * 0.104719755; (* [rad/s] *)")
    lines.append("    x_state[2] := 0.0; (* Sync phase error [deg] *)")
    lines.append("    x_state[3] := 45.0; (* 1st-Op radial deflection [um] *)")
    lines.append("    x_state[4] := 55.0; (* 2nd-Op contact pressure [MPa] *)")
    lines.append("    x_state[5] := rTMR_GasPress_Voted; (* Under-cover gassing [bar] *)")
    lines.append("    x_state[6] := rHeadspaceO2Sensor_pct; (* Headspace O2 [%] *)")
    lines.append("    x_state[7] := rTMR_LiftFrc_Voted; (* Lifter spring load [N] *)")
    lines.append("    x_state[8] := rTMR_OilTemp_Voted; (* Thermal state [deg C] *)")
    lines.append("    bObsInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- 2.2 Speed-Dependent Gain Scheduling of State Transition Matrix A_mat --- *)")
    lines.append("(* Viscous shear damping and centrifugal chuck roll stiffness scale with turret speed *)")
    lines.append("rTempA := LIMIT(0.0, rTMR_TurretSpd_Voted / 166.6667, 1.25); (* Normalized speed ratio [0..1.25] *)")
    lines.append("A_mat[1, 1] := 0.9945 + (0.0025 * rTempA);")
    lines.append("A_mat[2, 1] := 0.0573 * (0.5 + 0.5 * rTempA);")
    lines.append("A_mat[3, 3] := 0.9380 + (0.0080 * rTempA);")
    lines.append("A_mat[4, 4] := 0.9310 + (0.0090 * rTempA);")
    lines.append("A_mat[8, 1] := 0.0002 + (0.0003 * rTempA);")
    lines.append("")

    lines.append("(* --- 2.3 High-Frequency (<1 ms) 12-Head Piezo Dynamic Force & Seam Geometry Observer --- *)")
    lines.append("(* Compute instantaneous cam phase for each of the 12 seaming heads separated by 30.0 deg *)")
    lines.append("(* Adjust IIR low-pass piezo filter alpha dynamically with sub-cycle oversampling ratio *)")
    lines.append("rPiezoFilterAlpha := LIMIT(0.15, rSubCyclePiezo_ms / (rSubCyclePiezo_ms + 0.35), 0.85);")
    lines.append("bAnyHeadCapturedThisScan := FALSE;")
    lines.append("")

    for h in range(1, 13):
        hs = f"{h:02d}"
        offset_deg = (h - 1) * 30.0
        lines.append(f"(* Head {hs}: Cam Angular Offset = {offset_deg:.1f} [deg] *)")
        lines.append(f"rH{hs}_CamPhaseLocal_deg := rTurretAngle_deg + {offset_deg:.1f};")
        lines.append(f"IF rH{hs}_CamPhaseLocal_deg >= 360.0 THEN")
        lines.append(f"    rH{hs}_CamPhaseLocal_deg := rH{hs}_CamPhaseLocal_deg - 360.0;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"(* Head {hs}: Sub-millisecond piezo force filtering [kN] & lifter axial load *)")
        lines.append(f"rH{hs}_Op1Filt_kN := (rPiezoFilterAlpha * rH{hs}_PiezoOp1Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH{hs}_Op1Filt_kN);")
        lines.append(f"rH{hs}_Op2Filt_kN := (rPiezoFilterAlpha * rH{hs}_PiezoOp2Force_kN) + ((1.0 - rPiezoFilterAlpha) * rH{hs}_Op2Filt_kN);")
        lines.append(f"rH{hs}_AxialFilt_kN := (0.25 * rH{hs}_PiezoAxialLoad_kN) + (0.75 * rH{hs}_AxialFilt_kN);")
        lines.append("")
        lines.append(f"(* Head {hs}: Cam Zone Gating - Op1 Curl [15..145 deg], Op2 Iron [155..290 deg] *)")
        lines.append(f"IF (rH{hs}_CamPhaseLocal_deg >= 15.0) AND (rH{hs}_CamPhaseLocal_deg <= 145.0) AND bH{hs}_CanDetected THEN")
        lines.append(f"    bH{hs}_InOp1Zone := TRUE;")
        lines.append(f"    bH{hs}_CycleCaptured := FALSE;")
        lines.append(f"    IF rH{hs}_Op1Filt_kN > rH{hs}_Op1PeakHold_kN THEN")
        lines.append(f"        rH{hs}_Op1PeakHold_kN := rH{hs}_Op1Filt_kN;")
        lines.append("    END_IF;")
        lines.append("ELSE")
        lines.append(f"    bH{hs}_InOp1Zone := FALSE;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"IF (rH{hs}_CamPhaseLocal_deg >= 155.0) AND (rH{hs}_CamPhaseLocal_deg <= 290.0) AND bH{hs}_CanDetected THEN")
        lines.append(f"    bH{hs}_InOp2Zone := TRUE;")
        lines.append(f"    IF rH{hs}_Op2Filt_kN > rH{hs}_Op2PeakHold_kN THEN")
        lines.append(f"        rH{hs}_Op2PeakHold_kN := rH{hs}_Op2Filt_kN;")
        lines.append("    END_IF;")
        lines.append("ELSE")
        lines.append(f"    IF bH{hs}_InOp2Zone AND (rH{hs}_CamPhaseLocal_deg > 290.0) THEN")
        lines.append(f"        (* Head {hs} exit of 2nd-Op zone: compute full double-seam geometry observer *)")
        lines.append(f"        bH{hs}_CycleCaptured := TRUE;")
        lines.append("        bAnyHeadCapturedThisScan := TRUE;")
        lines.append(f"        rH{hs}_ThermalDrift_um := 0.42 * (x_state[8] - 35.0) + (1.8 * rH{hs}_SpindleVib_mms);")
        lines.append(f"        (* First-principles elastoplastic double-seam constitutive observer *)")
        lines.append(f"        rTempA := rH{hs}_Op1PeakHold_kN - rSpOp1RadialForce_kN;")
        lines.append(f"        rTempB := rH{hs}_Op2PeakHold_kN - rSpOp2RadialForce_kN;")
        lines.append(f"        rTempC := (rH{hs}_LifterSpring_N - rSpLifterPreload_N) * 0.001; (* [kN] *)")
        lines.append(f"        rH{hs}_EstSeamThick_um := rSpSeamThicknessNom_um - (38.0 * rTempB) - (9.5 * rTempA) + (0.65 * rH{hs}_RollCamPos_um) - rH{hs}_ThermalDrift_um;")
        lines.append(f"        rH{hs}_EstBodyHook_um  := rSpBodyHookNom_um + (42.0 * rTempC) + (14.0 * rTempA) - (6.0 * ABS(rTempB));")
        lines.append(f"        rH{hs}_EstCoverHook_um := rSpCoverHookNom_um + (26.0 * rTempA) + (11.0 * rTempB) - (12.0 * rTempC);")
        lines.append(f"        rH{hs}_EstOverlap_um   := (rH{hs}_EstBodyHook_um + rH{hs}_EstCoverHook_um + 220.0) - (rH{hs}_EstSeamThick_um * 1.92);")
        lines.append(f"        rH{hs}_EstFreeSpace_pct := LIMIT(2.0, ((rH{hs}_EstSeamThick_um - 910.0) / MAX(100.0, rH{hs}_EstSeamThick_um)) * 100.0, 45.0);")
        lines.append(f"        rH{hs}_WrinkleIndex := LIMIT(0.0, (2.35 - rH{hs}_Op2PeakHold_kN) * 4.5 + (rH{hs}_EstFreeSpace_pct - 18.0) * 0.25, 10.0);")
        lines.append(f"        rLastCapturedThick_um := rH{hs}_EstSeamThick_um;")
        lines.append(f"        rLastCapturedOverlap_um := rH{hs}_EstOverlap_um;")
        lines.append(f"        rLastCapturedOp2_kN := rH{hs}_Op2PeakHold_kN;")
        lines.append(f"        (* Slow per-head micro-trim PI integrator [um] bounded to +/- 35 um *)")
        lines.append(f"        IF (ePackMLState = 6) THEN")
        lines.append(f"            rH{hs}_IntegTrim_um := LIMIT(-35.0, rH{hs}_IntegTrim_um + (0.045 * (rH{hs}_EstSeamThick_um - rSpSeamThicknessNom_um)), 35.0);")
        lines.append("        END_IF;")
        lines.append("    END_IF;")
        lines.append(f"    bH{hs}_InOp2Zone := FALSE;")
        lines.append("END_IF;")
        lines.append("")
        lines.append(f"IF (rH{hs}_CamPhaseLocal_deg < 10.0) THEN")
        lines.append(f"    rH{hs}_Op1PeakHold_kN := 0.0;")
        lines.append(f"    rH{hs}_Op2PeakHold_kN := 0.0;")
        lines.append("END_IF;")
        lines.append("")

    lines.append("(* --- 2.4 Compute Fleet Mean 1st-Op & 2nd-Op Forces & Seam Thickness --- *)")
    lines.append("rTempA := (rH01_Op1Filt_kN + rH02_Op1Filt_kN + rH03_Op1Filt_kN + rH04_Op1Filt_kN +")
    lines.append("           rH05_Op1Filt_kN + rH06_Op1Filt_kN + rH07_Op1Filt_kN + rH08_Op1Filt_kN +")
    lines.append("           rH09_Op1Filt_kN + rH10_Op1Filt_kN + rH11_Op1Filt_kN + rH12_Op1Filt_kN) / 12.0;")
    lines.append("rTempB := (rH01_Op2Filt_kN + rH02_Op2Filt_kN + rH03_Op2Filt_kN + rH04_Op2Filt_kN +")
    lines.append("           rH05_Op2Filt_kN + rH06_Op2Filt_kN + rH07_Op2Filt_kN + rH08_Op2Filt_kN +")
    lines.append("           rH09_Op2Filt_kN + rH10_Op2Filt_kN + rH11_Op2Filt_kN + rH12_Op2Filt_kN) / 12.0;")
    lines.append("rOutEstSeamThickness_um := (rH01_EstSeamThick_um + rH02_EstSeamThick_um + rH03_EstSeamThick_um + rH04_EstSeamThick_um +")
    lines.append("                            rH05_EstSeamThick_um + rH06_EstSeamThick_um + rH07_EstSeamThick_um + rH08_EstSeamThick_um +")
    lines.append("                            rH09_EstSeamThick_um + rH10_EstSeamThick_um + rH11_EstSeamThick_um + rH12_EstSeamThick_um) / 12.0;")
    lines.append("")

    lines.append("(* --- 2.5 Assemble Measurement Vector y_meas[1..6] --- *)")
    lines.append("y_meas[1] := rTMR_TurretSpd_Voted * 0.104719755; (* Turret angular velocity [rad/s] *)")
    lines.append("y_meas[2] := rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg; (* Sync phase error [deg] *)")
    lines.append("y_meas[3] := rTempA; (* Fleet mean 1st-Op force [kN] *)")
    lines.append("y_meas[4] := rTempB; (* Fleet mean 2nd-Op force [kN] *)")
    lines.append("y_meas[5] := rTMR_GasPress_Voted; (* Under-cover gassing pressure [bar] *)")
    lines.append("y_meas[6] := rHeadspaceO2Sensor_pct; (* Residual headspace O2 [%] *)")
    lines.append("")

    lines.append("(* --- 2.6 Explicit Unrolled State Propagation: x_pred = A_mat * x_state + B_mat * u_curr --- *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(A_mat[{i}, {j}] * x_state[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(B_mat[{i}, {m}] * u_curr[{m}])" for m in range(1, 5)])
        lines.append(f"x_pred[{i}] := {a_terms} + {b_terms};")
    lines.append("")

    lines.append("(* --- 2.7 Explicit Unrolled Output Prediction: y_hat = C_mat * x_pred + D_mat * u_curr --- *)")
    for p in range(1, 7):
        c_terms = " + ".join([f"(C_mat[{p}, {j}] * x_pred[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(D_mat[{p}, {m}] * u_curr[{m}])" for m in range(1, 5)])
        lines.append(f"y_hat[{p}] := {c_terms} + {d_terms};")
    lines.append("")

    lines.append("(* --- 2.8 Innovation Vector & Luenberger State Correction: x_state = x_pred + L_obs * e_innov --- *)")
    for p in range(1, 7):
        lines.append(f"e_innov[{p}] := y_meas[{p}] - y_hat[{p}];")
    lines.append("rObsResidualNorm := SQRT((e_innov[1]*e_innov[1]) + (e_innov[2]*e_innov[2]) + (e_innov[3]*e_innov[3]) +")
    lines.append("                         (e_innov[4]*e_innov[4]) + (e_innov[5]*e_innov[5]) + (e_innov[6]*e_innov[6]));")
    lines.append("")
    for i in range(1, 9):
        l_terms = " + ".join([f"(L_obs[{i}, {p}] * e_innov[{p}])" for p in range(1, 7)])
        lines.append(f"x_state[{i}] := x_pred[{i}] + {l_terms};")
    lines.append("")
    lines.append("(* Enforce physical state bounds on observer estimates *)")
    lines.append("x_state[1] := LIMIT(0.0, x_state[1], 25.0);")
    lines.append("x_state[2] := LIMIT(-30.0, x_state[2], 30.0);")
    lines.append("x_state[3] := LIMIT(0.0, x_state[3], 250.0);")
    lines.append("x_state[4] := LIMIT(0.0, x_state[4], 250.0);")
    lines.append("x_state[5] := LIMIT(0.0, x_state[5], 4.0);")
    lines.append("x_state[6] := LIMIT(0.0, x_state[6], 21.0);")
    lines.append("x_state[7] := LIMIT(0.0, x_state[7], 3500.0);")
    lines.append("x_state[8] := LIMIT(-10.0, x_state[8], 130.0);")
    lines.append("rOutEstHeadspaceO2_pct := x_state[6];")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_state_space_observer()
    print(f"p3_state_space_observer chars: {len(s)}")
