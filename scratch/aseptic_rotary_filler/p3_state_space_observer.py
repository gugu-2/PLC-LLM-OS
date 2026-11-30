"""
Phase 2: First-Principles Cyber-Physical 8x8 Discrete State-Space Estimation
& 60-Valve High-Speed Rotary Carousel Kinematics & Dosing Observer
Explicitly unrolls all 8x8 A, 8x6 B, 6x8 C, 6x6 D, 8x6 L matrix operations
and kinematics/dosing tracking across all 60 carousel filling valves.
"""

def generate_state_space_observer() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES 8x8 STATE-SPACE OBSERVER & 60-VALVE KINEMATICS    *)")
    lines.append("(* ============================================================================ *)")
    lines.append("(* --- 2.1 One-Time Discrete State-Space Matrix Initialization (Ts = 1.0 ms) --- *)")
    lines.append("IF bSysFirstScan OR (NOT bObsInitialized) THEN")
    lines.append("    (* Discrete Matrix A [8x8]: State Transition Dynamics *)")

    # Discrete A matrix (8x8) (Ts = 1 ms)
    A = [
        [0.9942,  0.0001, -0.0015,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0002,  0.9982,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0001],
        [0.0125, -0.0032,  0.9650,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.9890, -0.0028,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0385,  0.9720,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0082,  0.0450,  0.9810,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9915,  0.0000],
        [0.0000,  0.0008,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9998],
    ]

    # Discrete B matrix (8x6): Input Coupling
    B = [
        [0.0210,  0.0000, -0.0008,  0.0000,  0.0000,  0.0000],
        [0.0000, -0.0185,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0045,  0.0000,  0.0420,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000, -0.0012,  0.0285,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0820,  0.0150,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0340,  0.0085,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0380],
        [0.0000,  0.0002,  0.0000,  0.0000,  0.0000,  0.0000],
    ]

    # Discrete C matrix (6x8): Measurement Mapping
    C = [
        [1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000],
        [0.0000,  0.9200,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0550],
    ]

    # Discrete D matrix (6x6): Direct Feedthrough
    D = [
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0015],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0020,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0010,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
    ]

    # Luenberger Gain matrix L (8x6)
    L = [
        [0.3400,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.2800,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0450, -0.0120,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.3100,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0850,  0.0420,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0180,  0.3600,  0.0000],
        [0.0000,  0.0000,  0.3800,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0025,  0.0000,  0.0000,  0.0000,  0.0520],
    ]

    for i in range(8):
        for j in range(8):
            lines.append(f"    A_mat[{i+1}, {j+1}] := {A[i][j]:.4f};")
    lines.append("")
    for i in range(8):
        for m in range(6):
            lines.append(f"    B_mat[{i+1}, {m+1}] := {B[i][m]:.4f};")
    lines.append("")
    for i in range(6):
        for j in range(8):
            lines.append(f"    C_mat[{i+1}, {j+1}] := {C[i][j]:.4f};")
    lines.append("")
    for i in range(6):
        for m in range(6):
            lines.append(f"    D_mat[{i+1}, {m+1}] := {D[i][m]:.4f};")
    lines.append("")
    for i in range(8):
        for k in range(6):
            lines.append(f"    L_obs[{i+1}, {k+1}] := {L[i][k]:.4f};")
    lines.append("")

    lines.append("    (* Initial state seed *)")
    lines.append("    x_state[1] := rSpTankPressure_bar;      (* Manifold pressure [bar] *)")
    lines.append("    x_state[2] := rSpTankTemp_degC;          (* Manifold temp [deg C] *)")
    lines.append("    x_state[3] := 0.0;                       (* Fill volume deviation [mL] *)")
    lines.append("    x_state[4] := rSpLN2HeaderPress_bar;     (* LN2 cryo pressure [bar] *)")
    lines.append("    x_state[5] := rSpLN2DoseMass_mg;         (* Headspace N2 dose mass [mg] *)")
    lines.append("    x_state[6] := rSpHeadspacePress_bar;     (* Post-cap bottle pressure [bar] *)")
    lines.append("    x_state[7] := rSpIsolatorDiffPress_Pa;   (* Isolator overpressure [Pa] *)")
    lines.append("    x_state[8] := 0.0;                       (* Lethality rate Fo [min/s] *)")
    lines.append("")
    lines.append("    (* Initialize 60 filling valve angular pitch offsets (360 deg / 60 = 6.0 deg) *)")
    for v in range(1, 61):
        deg = (v - 1) * 6.0
        lines.append(f"    rValveAngleOffset_deg[{v}] := {deg:.1f};")
        lines.append(f"    rValveFillOffset_ms[{v}] := 0.0;")
        lines.append(f"    rValveDeliveredVol_mL[{v}] := 0.0;")
        lines.append(f"    rValvePistonPos_mm[{v}] := 0.0;")
        lines.append(f"    rValveFlowRate_mL_s[{v}] := 0.0;")
        lines.append(f"    rValveIntegralErr_mL[{v}] := 0.0;")
        lines.append(f"    bValveActive[{v}] := FALSE;")
        lines.append(f"    bValveHealthy[{v}] := TRUE;")
        lines.append(f"    bValveFault[{v}] := FALSE;")
        lines.append(f"    udiValveCycleCount[{v}] := 0;")
    lines.append("")
    lines.append("    bObsInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* --- 2.2 Unrolled Luenberger Observer State Estimation --- *)")
    lines.append("(* Step 1: Estimated measurement y_est[1..6] = C * x_state + D * u_curr *)")
    for i in range(1, 7):
        c_terms = " + ".join([f"(C_mat[{i}, {j}] * x_state[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(D_mat[{i}, {m}] * u_curr[{m}])" for m in range(1, 7)])
        lines.append(f"y_est[{i}] := {c_terms} + {d_terms};")
    lines.append("")

    lines.append("(* Step 2: Measurement innovation residual y_innov[1..6] = y_meas - y_est *)")
    for i in range(1, 7):
        lines.append(f"y_innov[{i}] := y_meas[{i}] - y_est[{i}];")
    lines.append("")

    lines.append("(* Step 3: Prior state prediction x_pred[1..8] = A * x_state + B * u_curr *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(A_mat[{i}, {j}] * x_state[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(B_mat[{i}, {m}] * u_curr[{m}])" for m in range(1, 7)])
        lines.append(f"x_pred[{i}] := {a_terms} + {b_terms};")
    lines.append("")

    lines.append("(* Step 4: A-Posteriori State Update x_state[1..8] = x_pred + L * y_innov *)")
    for i in range(1, 9):
        l_terms = " + ".join([f"(L_obs[{i}, {k}] * y_innov[{k}])" for k in range(1, 7)])
        lines.append(f"x_state[{i}] := x_pred[{i}] + {l_terms};")
    lines.append("")

    lines.append("(* --- 2.3 Individual 60-Valve Kinematic & Dynamic Metering Observers --- *)")
    lines.append("(* Turret rotary speed: 16.6667 rpm = 100.0 deg/s at nominal 60,000 bph line speed *)")
    lines.append("(* Active filling cam sector: 30.0 deg to 270.0 deg (240 deg filling window = 2.40 seconds) *)")
    lines.append("FOR iValveIdx := 1 TO 60 DO")
    lines.append("    (* Compute instantaneous turret angular position for valve [deg] *)")
    lines.append("    rTempA := rCarouselEncoder_deg + rValveAngleOffset_deg[iValveIdx];")
    lines.append("    WHILE rTempA >= 360.0 DO")
    lines.append("        rTempA := rTempA - 360.0;")
    lines.append("    END_WHILE;")
    lines.append("    WHILE rTempA < 0.0 DO")
    lines.append("        rTempA := rTempA + 360.0;")
    lines.append("    END_WHILE;")
    lines.append("")
    lines.append("    (* Check if valve is inside active filling sector [30.0 deg .. 270.0 deg] *)")
    lines.append("    IF (rTempA >= 30.0) AND (rTempA <= 270.0) AND (ePackMLState = 6) THEN")
    lines.append("        IF NOT bValveActive[iValveIdx] THEN")
    lines.append("            (* Valve entered filling sector: Start filling cycle *)")
    lines.append("            bValveActive[iValveIdx] := TRUE;")
    lines.append("            rValveDeliveredVol_mL[iValveIdx] := 0.0;")
    lines.append("            rValvePistonPos_mm[iValveIdx] := 0.0;")
    lines.append("            udiValveCycleCount[iValveIdx] := udiValveCycleCount[iValveIdx] + 1;")
    lines.append("        END_IF;")
    lines.append("")
    lines.append("        (* Dynamic flow rate based on manifold pressure x_state[1] and piston velocity *)")
    lines.append("        (* Nominal volumetric flow rate ~ 208.3 mL/s across 2.4 s window *)")
    lines.append("        rTempB := SQRT(MAX(0.1, x_state[1] / 2.20)); (* Pressure square-root orifice scaling *)")
    lines.append("        rValveFlowRate_mL_s[iValveIdx] := 208.33 * rTempB * (1.0 + (rValveFillOffset_ms[iValveIdx] * 0.002));")
    lines.append("        rValveDeliveredVol_mL[iValveIdx] := rValveDeliveredVol_mL[iValveIdx] + (rValveFlowRate_mL_s[iValveIdx] * (rScanTime_ms * 0.001));")
    lines.append("        rValvePistonPos_mm[iValveIdx] := (rValveDeliveredVol_mL[iValveIdx] / rSpFillVolume_mL) * 75.0; (* 75 mm stroke *)")
    lines.append("    ELSE")
    lines.append("        IF bValveActive[iValveIdx] THEN")
    lines.append("            (* Valve exited filling sector: Finalize dosing and update drift correction *)")
    lines.append("            bValveActive[iValveIdx] := FALSE;")
    lines.append("            rTempC := rValveDeliveredVol_mL[iValveIdx] - rSpFillVolume_mL;")
    lines.append("            rValveIntegralErr_mL[iValveIdx] := (0.95 * rValveIntegralErr_mL[iValveIdx]) + (0.05 * rTempC);")
    lines.append("            (* Adaptive micro-trim offset adjustment [ms] *)")
    lines.append("            rValveFillOffset_ms[iValveIdx] := LIMIT(-15.0, rValveFillOffset_ms[iValveIdx] - (0.45 * rValveIntegralErr_mL[iValveIdx]), 15.0);")
    lines.append("            (* Individual valve health and tolerance monitoring *)")
    lines.append("            IF ABS(rTempC) > (2.0 * rSpFillTolerance_mL) THEN")
    lines.append("                bValveFault[iValveIdx] := TRUE;")
    lines.append("                bValveHealthy[iValveIdx] := FALSE;")
    lines.append("            ELSE")
    lines.append("                bValveFault[iValveIdx] := FALSE;")
    lines.append("                bValveHealthy[iValveIdx] := TRUE;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")
    lines.append("        rValveFlowRate_mL_s[iValveIdx] := 0.0;")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    t = generate_state_space_observer()
    print(f"p3_state_space_observer chars: {len(t):,}")
