#!/usr/bin/env python3
"""Part 2: Cyber-Physical Matrix Initialization & 4-Triad 2oo3 TMR Sensor Voting."""

def generate_p2_tmr() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 0: SCAN TIMING & EXPLICIT 8x8 STATE-SPACE / MPC MATRIX INITIALIZATION  *)")
    lines.append("(* ============================================================================ *)")
    lines.append("udiScanCounter := udiScanCounter + 1;")
    lines.append("IF (rCycleTime_ms >= 1.0) AND (rCycleTime_ms <= 100.0) THEN")
    lines.append("    rDt_s := rCycleTime_ms * 0.001;")
    lines.append("ELSE")
    lines.append("    rDt_s := 0.010;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF NOT bMatricesInitialized THEN")
    lines.append("    (* --- Discrete State Transition Matrix A (8x8) at dt = 10 [ms] --- *)")
    lines.append("    (* States: x1=Omega_err [rad/s], x2=ShaftTwist [rad], x3=OilPress [bar], *)")
    lines.append("    (*         x4=CylComp [bar], x5=CoolantTemp [deg C], x6=FrictionTrq [Nm], *)")
    lines.append("    (*         x7=HeadVibEnv [m/s2], x8=AcousticEnergy [Pa]                  *)")
    # Physically grounded 8x8 A matrix (diagonal dominant, coupled torsional & fluid dynamics)
    A = [
        [ 0.9620, -0.1850,  0.0040, -0.0120,  0.0010, -0.0450,  0.0000,  0.0000],
        [ 0.0098,  0.9850,  0.0000,  0.0005,  0.0000, -0.0012,  0.0000,  0.0000],
        [ 0.0145,  0.0000,  0.9410,  0.0000, -0.0085,  0.0020,  0.0000,  0.0000],
        [ 0.0320,  0.0040,  0.0015,  0.9180, -0.0030,  0.0000,  0.0000,  0.0000],
        [ 0.0004,  0.0000,  0.0002,  0.0008,  0.9965,  0.0015,  0.0000,  0.0000],
        [ 0.0110,  0.0025, -0.0180,  0.0060, -0.0140,  0.9550,  0.0030,  0.0000],
        [ 0.0240,  0.0160, -0.0090,  0.0140,  0.0005,  0.0080,  0.8850,  0.0210],
        [ 0.0180,  0.0080, -0.0040,  0.0190,  0.0002,  0.0065,  0.0420,  0.8700],
    ]
    A_desc = [
        "Crank angular velocity coupling",
        "Dyno-to-flywheel spline torsional stiffness coupling",
        "Lube oil gallery pressure hydraulic capacitance",
        "In-cylinder compression polytropic blow-by decay",
        "Coolant thermal jacket bulk enthalpy retention",
        "Stribeck boundary-hydrodynamic engine friction torque",
        "Cylinder head high-freq mechanical impact envelope",
        "Near-field crankcase acoustic pressure field decay",
    ]
    for i in range(8):
        lines.append(f"    (* Row {i+1}: {A_desc[i]} *)")
        for j in range(8):
            lines.append(f"    matA[{i+1}, {j+1}] := {A[i][j]:.6f};")

    lines.append("")
    lines.append("    (* --- Discrete Input Matrix B (8x4): u1=DynoTrq[Nm], u2=OilPump[%], u3=CoolVlv[%], u4=FuelPrV[%] --- *)")
    B = [
        [ 0.0420, -0.0005,  0.0000,  0.0000],
        [ 0.0018,  0.0000,  0.0000,  0.0000],
        [ 0.0008,  0.0580,  0.0000,  0.0000],
        [ 0.0035,  0.0010,  0.0000,  0.0120],
        [ 0.0001,  0.0002, -0.0145,  0.0000],
        [-0.0015, -0.0120,  0.0035,  0.0000],
        [ 0.0042, -0.0065,  0.0000,  0.0025],
        [ 0.0030, -0.0040,  0.0000,  0.0038],
    ]
    for i in range(8):
        for j in range(4):
            lines.append(f"    matB[{i+1}, {j+1}] := {B[i][j]:.6f};")

    lines.append("")
    lines.append("    (* --- Output Measurement Matrix C (4x8): y1=Speed[rpm], y2=Oil[bar], y3=Torque[Nm], y4=Comp[bar] --- *)")
    C = [
        [ 9.5493,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0000, 12.5000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000],
    ]
    for i in range(4):
        for j in range(8):
            lines.append(f"    matC[{i+1}, {j+1}] := {C[i][j]:.6f};")

    lines.append("")
    lines.append("    (* --- Direct Feedthrough Matrix D (4x4) --- *)")
    D = [
        [ 0.0000,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0120,  0.0000,  0.0000],
        [ 0.0250,  0.0000,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0080],
    ]
    for i in range(4):
        for j in range(4):
            lines.append(f"    matD[{i+1}, {j+1}] := {D[i][j]:.6f};")

    lines.append("")
    lines.append("    (* --- Luenberger State Observer Correction Gain Matrix L (8x4) --- *)")
    L = [
        [ 0.0480,  0.0020,  0.0150,  0.0010],
        [ 0.0035,  0.0000,  0.0280,  0.0000],
        [ 0.0012,  0.3400,  0.0000,  0.0020],
        [ 0.0020,  0.0010,  0.0015,  0.3800],
        [ 0.0002,  0.0015,  0.0000,  0.0005],
        [-0.0085, -0.0120,  0.2900,  0.0140],
        [ 0.0040, -0.0050,  0.0450,  0.0320],
        [ 0.0030, -0.0030,  0.0280,  0.0410],
    ]
    for i in range(8):
        for j in range(4):
            lines.append(f"    matL[{i+1}, {j+1}] := {L[i][j]:.6f};")

    lines.append("")
    lines.append("    (* --- MPC Quadratic State Cost Matrix Q (8x8) --- *)")
    Q_diag = [18.0, 25.0, 42.0, 12.0, 8.5, 6.0, 15.0, 10.0]
    for i in range(8):
        for j in range(8):
            val = Q_diag[i] if i == j else (0.25 if abs(i - j) == 1 else 0.0)
            lines.append(f"    matQ[{i+1}, {j+1}] := {val:.6f};")

    lines.append("")
    lines.append("    (* --- MPC Actuator Penalty Matrix R (4x4) --- *)")
    R_diag = [0.085, 0.240, 0.350, 0.300]
    for i in range(4):
        for j in range(4):
            val = R_diag[i] if i == j else 0.0
            lines.append(f"    matR[{i+1}, {j+1}] := {val:.6f};")

    lines.append("")
    lines.append("    (* --- MPC Terminal Riccati Cost Matrix P (8x8) --- *)")
    P_diag = [36.0, 50.0, 84.0, 24.0, 17.0, 12.0, 30.0, 20.0]
    for i in range(8):
        for j in range(8):
            val = P_diag[i] if i == j else (0.50 if abs(i - j) == 1 else 0.0)
            lines.append(f"    matP[{i+1}, {j+1}] := {val:.6f};")

    lines.append("")
    lines.append("    bMatricesInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # Now Phase 1: 4-Triad 2oo3 TMR Voting
    triads = [
        {
            "idx": 1,
            "name": "Lube Oil Gallery Pressure",
            "unit": "bar",
            "chA": "rOilGalleryPress_ChA_bar",
            "chB": "rOilGalleryPress_ChB_bar",
            "chC": "rOilGalleryPress_ChC_bar",
            "hA": "bOilPress_ChA_Healthy",
            "hB": "bOilPress_ChB_Healthy",
            "hC": "bOilPress_ChC_Healthy",
            "min_rng": "-0.5",
            "max_rng": "12.0",
            "tol": "rTmrMaxDelta_Oil_bar",
            "safe_val": "0.0",
            "slew_rate": "8.0",
            "out": "rOilPressVoted_bar",
        },
        {
            "idx": 2,
            "name": "In-Cylinder Piezo Compression Peak Pressure",
            "unit": "bar",
            "chA": "rCyl1PeakPress_ChA_bar",
            "chB": "rCyl1PeakPress_ChB_bar",
            "chC": "rCyl1PeakPress_ChC_bar",
            "hA": "bCylPress_ChA_Healthy",
            "hB": "bCylPress_ChB_Healthy",
            "hC": "bCylPress_ChC_Healthy",
            "min_rng": "0.0",
            "max_rng": "45.0",
            "tol": "rTmrMaxDelta_Cyl_bar",
            "safe_val": "1.013",
            "slew_rate": "35.0",
            "out": "rCylPeakPressVoted_bar",
        },
        {
            "idx": 3,
            "name": "Coolant Circuit Conditioning Supply Pressure",
            "unit": "bar",
            "chA": "rCoolantPress_ChA_bar",
            "chB": "rCoolantPress_ChB_bar",
            "chC": "rCoolantPress_ChC_bar",
            "hA": "bCoolantPress_ChA_Healthy",
            "hB": "bCoolantPress_ChB_Healthy",
            "hC": "bCoolantPress_ChC_Healthy",
            "min_rng": "-0.2",
            "max_rng": "6.0",
            "tol": "rTmrMaxDelta_Cool_bar",
            "safe_val": "0.0",
            "slew_rate": "5.0",
            "out": "rCoolantPressVoted_bar",
        },
        {
            "idx": 4,
            "name": "Rotary Shaft Strain-Gauge Torque Cell",
            "unit": "Nm",
            "chA": "rTorqueCell_ChA_Nm",
            "chB": "rTorqueCell_ChB_Nm",
            "chC": "rTorqueCell_ChC_Nm",
            "hA": "bTorqueCell_ChA_Healthy",
            "hB": "bTorqueCell_ChB_Healthy",
            "hC": "bTorqueCell_ChC_Healthy",
            "min_rng": "-250.0",
            "max_rng": "600.0",
            "tol": "rTmrMaxDelta_Trq_Nm",
            "safe_val": "0.0",
            "slew_rate": "180.0",
            "out": "rTorqueVoted_Nm",
        },
    ]

    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR VOTING WITH DISCREPANCY TIMERS & SLEW       *)")
    lines.append("(* ============================================================================ *)")

    for t in triads:
        k = t["idx"]
        lines.append(f"(* --- TMR Triad #{k}: {t['name']} [{t['unit']}] --- *)")
        lines.append(f"(* Step 1.{k}.1: Physical Range Sanity & Hardware Wire-Break Qualification *)")
        lines.append(f"IF {t['hA']} AND ({t['chA']} >= {t['min_rng']}) AND ({t['chA']} <= {t['max_rng']}) THEN")
        lines.append(f"    idxA := 1;")
        lines.append(f"ELSE")
        lines.append(f"    idxA := 0;")
        lines.append(f"END_IF;")
        lines.append(f"IF {t['hB']} AND ({t['chB']} >= {t['min_rng']}) AND ({t['chB']} <= {t['max_rng']}) THEN")
        lines.append(f"    idxB := 1;")
        lines.append(f"ELSE")
        lines.append(f"    idxB := 0;")
        lines.append(f"END_IF;")
        lines.append(f"IF {t['hC']} AND ({t['chC']} >= {t['min_rng']}) AND ({t['chC']} <= {t['max_rng']}) THEN")
        lines.append(f"    arrTmrHealthMask[{k}] := (idxA * 1) + (idxB * 2) + 4;")
        lines.append(f"ELSE")
        lines.append(f"    arrTmrHealthMask[{k}] := (idxA * 1) + (idxB * 2);")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.{k}.2: Pairwise Discrepancy Magnitude Evaluation [{t['unit']}] *)")
        lines.append(f"rTmp1 := ABS({t['chA']} - {t['chB']}); (* |ChA - ChB| [{t['unit']}] *)")
        lines.append(f"rTmp2 := ABS({t['chB']} - {t['chC']}); (* |ChB - ChC| [{t['unit']}] *)")
        lines.append(f"rTmp3 := ABS({t['chA']} - {t['chC']}); (* |ChA - ChC| [{t['unit']}] *)")
        lines.append("")
        lines.append(f"IF arrTmrHealthMask[{k}] = 7 THEN")
        lines.append(f"    (* All 3 hardware channels valid: check pairwise discrepancy against {t['tol']} *)")
        lines.append(f"    IF (rTmp1 > {t['tol']}) OR (rTmp2 > {t['tol']}) OR (rTmp3 > {t['tol']}) THEN")
        lines.append(f"        arrTmrDiscrepTimer_ms[{k}] := arrTmrDiscrepTimer_ms[{k}] + rCycleTime_ms;")
        lines.append(f"    ELSE")
        lines.append(f"        IF arrTmrDiscrepTimer_ms[{k}] > rCycleTime_ms THEN")
        lines.append(f"            arrTmrDiscrepTimer_ms[{k}] := arrTmrDiscrepTimer_ms[{k}] - rCycleTime_ms;")
        lines.append(f"        ELSE")
        lines.append(f"            arrTmrDiscrepTimer_ms[{k}] := 0.0;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append("")
        lines.append(f"    (* Isolate rogue channel if discrepancy persists beyond rTmrDiscrepLimit_ms [ms] *)")
        lines.append(f"    IF arrTmrDiscrepTimer_ms[{k}] >= rTmrDiscrepLimit_ms THEN")
        lines.append(f"        IF (rTmp1 <= {t['tol']}) AND (rTmp2 > {t['tol']}) AND (rTmp3 > {t['tol']}) THEN")
        lines.append(f"            (* ChA and ChB agree; ChC drifted -> degrade to 2oo2 (AB) *)")
        lines.append(f"            arrTmrMode[{k}] := 2;")
        lines.append(f"            arrTmrRawVoted[{k}] := 0.5 * ({t['chA']} + {t['chB']});")
        lines.append(f"        ELSIF (rTmp2 <= {t['tol']}) AND (rTmp1 > {t['tol']}) AND (rTmp3 > {t['tol']}) THEN")
        lines.append(f"            (* ChB and ChC agree; ChA drifted -> degrade to 2oo2 (BC) *)")
        lines.append(f"            arrTmrMode[{k}] := 2;")
        lines.append(f"            arrTmrRawVoted[{k}] := 0.5 * ({t['chB']} + {t['chC']});")
        lines.append(f"        ELSIF (rTmp3 <= {t['tol']}) AND (rTmp1 > {t['tol']}) AND (rTmp2 > {t['tol']}) THEN")
        lines.append(f"            (* ChA and ChC agree; ChB drifted -> degrade to 2oo2 (AC) *)")
        lines.append(f"            arrTmrMode[{k}] := 2;")
        lines.append(f"            arrTmrRawVoted[{k}] := 0.5 * ({t['chA']} + {t['chC']});")
        lines.append(f"        ELSE")
        lines.append(f"            (* All 3 channels diverge simultaneously: median vote + fault latch *)")
        lines.append(f"            arrTmrMode[{k}] := 0;")
        lines.append(f"            arrTmrFaultLatched[{k}] := TRUE;")
        lines.append(f"            IF (({t['chA']} >= {t['chB']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chA']} <= {t['chB']}) AND ({t['chA']} >= {t['chC']})) THEN")
        lines.append(f"                arrTmrRawVoted[{k}] := {t['chA']};")
        lines.append(f"            ELSIF (({t['chB']} >= {t['chA']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chB']} <= {t['chA']}) AND ({t['chB']} >= {t['chC']})) THEN")
        lines.append(f"                arrTmrRawVoted[{k}] := {t['chB']};")
        lines.append(f"            ELSE")
        lines.append(f"                arrTmrRawVoted[{k}] := {t['chC']};")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSE")
        lines.append(f"        (* Normal 2oo3 median voting across healthy triad *)")
        lines.append(f"        arrTmrMode[{k}] := 3;")
        lines.append(f"        arrTmrFaultLatched[{k}] := FALSE;")
        lines.append(f"        IF (({t['chA']} >= {t['chB']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chA']} <= {t['chB']}) AND ({t['chA']} >= {t['chC']})) THEN")
        lines.append(f"            arrTmrRawVoted[{k}] := {t['chA']};")
        lines.append(f"        ELSIF (({t['chB']} >= {t['chA']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chB']} <= {t['chA']}) AND ({t['chB']} >= {t['chC']})) THEN")
        lines.append(f"            arrTmrRawVoted[{k}] := {t['chB']};")
        lines.append(f"        ELSE")
        lines.append(f"            arrTmrRawVoted[{k}] := {t['chC']};")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF arrTmrHealthMask[{k}] = 3 THEN")
        lines.append(f"    (* Degraded 2oo2 mode: ChA + ChB healthy *)")
        lines.append(f"    arrTmrMode[{k}] := 2;")
        lines.append(f"    arrTmrRawVoted[{k}] := 0.5 * ({t['chA']} + {t['chB']});")
        lines.append(f"    IF rTmp1 > {t['tol']} THEN")
        lines.append(f"        arrTmrDiscrepTimer_ms[{k}] := arrTmrDiscrepTimer_ms[{k}] + rCycleTime_ms;")
        lines.append(f"        IF arrTmrDiscrepTimer_ms[{k}] >= rTmrDiscrepLimit_ms THEN")
        lines.append(f"            arrTmrFaultLatched[{k}] := TRUE;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF arrTmrHealthMask[{k}] = 5 THEN")
        lines.append(f"    (* Degraded 2oo2 mode: ChA + ChC healthy *)")
        lines.append(f"    arrTmrMode[{k}] := 2;")
        lines.append(f"    arrTmrRawVoted[{k}] := 0.5 * ({t['chA']} + {t['chC']});")
        lines.append(f"    IF rTmp3 > {t['tol']} THEN")
        lines.append(f"        arrTmrDiscrepTimer_ms[{k}] := arrTmrDiscrepTimer_ms[{k}] + rCycleTime_ms;")
        lines.append(f"        IF arrTmrDiscrepTimer_ms[{k}] >= rTmrDiscrepLimit_ms THEN")
        lines.append(f"            arrTmrFaultLatched[{k}] := TRUE;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF arrTmrHealthMask[{k}] = 6 THEN")
        lines.append(f"    (* Degraded 2oo2 mode: ChB + ChC healthy *)")
        lines.append(f"    arrTmrMode[{k}] := 2;")
        lines.append(f"    arrTmrRawVoted[{k}] := 0.5 * ({t['chB']} + {t['chC']});")
        lines.append(f"    IF rTmp2 > {t['tol']} THEN")
        lines.append(f"        arrTmrDiscrepTimer_ms[{k}] := arrTmrDiscrepTimer_ms[{k}] + rCycleTime_ms;")
        lines.append(f"        IF arrTmrDiscrepTimer_ms[{k}] >= rTmrDiscrepLimit_ms THEN")
        lines.append(f"            arrTmrFaultLatched[{k}] := TRUE;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF arrTmrHealthMask[{k}] = 1 THEN")
        lines.append(f"    (* Limp 1oo1 mode: only ChA healthy *)")
        lines.append(f"    arrTmrMode[{k}] := 1;")
        lines.append(f"    arrTmrRawVoted[{k}] := {t['chA']};")
        lines.append(f"ELSIF arrTmrHealthMask[{k}] = 2 THEN")
        lines.append(f"    (* Limp 1oo1 mode: only ChB healthy *)")
        lines.append(f"    arrTmrMode[{k}] := 1;")
        lines.append(f"    arrTmrRawVoted[{k}] := {t['chB']};")
        lines.append(f"ELSIF arrTmrHealthMask[{k}] = 4 THEN")
        lines.append(f"    (* Limp 1oo1 mode: only ChC healthy *)")
        lines.append(f"    arrTmrMode[{k}] := 1;")
        lines.append(f"    arrTmrRawVoted[{k}] := {t['chC']};")
        lines.append(f"ELSE")
        lines.append(f"    (* Total triad sensor failure 0oo3: hold safe fallback value *)")
        lines.append(f"    arrTmrMode[{k}] := 0;")
        lines.append(f"    arrTmrFaultLatched[{k}] := TRUE;")
        lines.append(f"    arrTmrRawVoted[{k}] := {t['safe_val']};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.{k}.3: Bumpless Transfer Slew-Rate Limiting [{t['unit']}/s] *)")
        lines.append(f"rTmp1 := {t['slew_rate']} * rDt_s;")
        lines.append(f"IF (arrTmrRawVoted[{k}] - arrTmrPrevVoted[{k}]) > rTmp1 THEN")
        lines.append(f"    {t['out']} := arrTmrPrevVoted[{k}] + rTmp1;")
        lines.append(f"ELSIF (arrTmrPrevVoted[{k}] - arrTmrRawVoted[{k}]) > rTmp1 THEN")
        lines.append(f"    {t['out']} := arrTmrPrevVoted[{k}] - rTmp1;")
        lines.append(f"ELSE")
        lines.append(f"    {t['out']} := arrTmrRawVoted[{k}];")
        lines.append(f"END_IF;")
        lines.append(f"arrTmrPrevVoted[{k}] := {t['out']};")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_p2_tmr()
    print(f"p2_tmr chars: {len(s):,}")
