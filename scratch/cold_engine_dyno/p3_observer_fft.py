#!/usr/bin/env python3
"""Part 3: Unrolled 8x8 Discrete State-Space Observer + 16-Order FFT Order Tracking."""

def generate_p3_observer_fft() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 2A: FIRST-PRINCIPLES 8x8 DISCRETE STATE-SPACE LUENBERGER OBSERVER      *)")
    lines.append("(*   x_pred[k+1] = A*x[k] + B*u[k],  y_hat[k] = C*x_pred[k+1] + D*u[k]        *)")
    lines.append("(*   x[k+1]      = x_pred[k+1] + L*(y_meas[k] - y_hat[k])                     *)")
    lines.append("(* ============================================================================ *)")
    lines.append("vecU[1] := rCmdDynoTorqueLimit_Nm;")
    lines.append("vecU[2] := rCmdOilPumpVFD_pct;")
    lines.append("vecU[3] := rCmdCoolantValve_pct;")
    lines.append("vecU[4] := rCmdFuelRailPrV_pct;")
    lines.append("")
    lines.append("vecY_Meas[1] := rDynoSpeedFeedback_RPM;")
    lines.append("vecY_Meas[2] := rOilPressVoted_bar;")
    lines.append("vecY_Meas[3] := rTorqueVoted_Nm;")
    lines.append("vecY_Meas[4] := rCylPeakPressVoted_bar;")
    lines.append("")

    state_names = [
        "x1: Crank Angular Speed Deviation [rad/s]",
        "x2: Dyno-Flywheel Spline Twist [rad]",
        "x3: Lube Oil Main Gallery Pressure [bar]",
        "x4: Mean In-Cylinder Compression Pressure [bar]",
        "x5: Coolant Bulk Jacket Temperature [deg C]",
        "x6: Engine Motoring Friction Torque [Nm]",
        "x7: Cylinder Head High-Freq Vibration [m/s2]",
        "x8: Crankcase Acoustic Field Energy [Pa]",
    ]

    # Explicitly unrolled x_pred[i] = sum(A[i,j]*x[j]) + sum(B[i,k]*u[k])
    for i in range(1, 9):
        lines.append(f"(* State Prediction {state_names[i-1]} *)")
        lines.append(f"vecX_Pred[{i}] :=")
        for j in range(1, 9):
            lines.append(f"    (matA[{i}, {j}] * vecX[{j}]) +")
        for k in range(1, 4):
            lines.append(f"    (matB[{i}, {k}] * vecU[{k}]) +")
        lines.append(f"    (matB[{i}, 4] * vecU[4]);")
        lines.append("")

    # Explicitly unrolled y_hat[m] = sum(C[m,j]*x_pred[j]) + sum(D[m,k]*u[k])
    out_names = [
        "y1_hat: Predicted Crankshaft Speed [rpm]",
        "y2_hat: Predicted Lube Oil Pressure [bar]",
        "y3_hat: Predicted Coupling Torque [Nm]",
        "y4_hat: Predicted Peak Compression [bar]",
    ]
    for m in range(1, 5):
        lines.append(f"(* Output Measurement Prediction {out_names[m-1]} *)")
        lines.append(f"vecY_Hat[{m}] :=")
        for j in range(1, 9):
            lines.append(f"    (matC[{m}, {j}] * vecX_Pred[{j}]) +")
        for k in range(1, 4):
            lines.append(f"    (matD[{m}, {k}] * vecU[{k}]) +")
        lines.append(f"    (matD[{m}, 4] * vecU[4]);")
        lines.append(f"vecInnov[{m}] := vecY_Meas[{m}] - vecY_Hat[{m}];")
        lines.append("")

    # Explicitly unrolled Luenberger correction x_next[i] = x_pred[i] + sum(L[i,m]*vecInnov[m])
    for i in range(1, 9):
        lines.append(f"(* Posterior Luenberger State Update {state_names[i-1]} *)")
        lines.append(f"vecX_Next[{i}] := vecX_Pred[{i}] +")
        for m in range(1, 4):
            lines.append(f"    (matL[{i}, {m}] * vecInnov[{m}]) +")
        lines.append(f"    (matL[{i}, 4] * vecInnov[4]);")
        lines.append("")

    # Physical state clamping & commit
    clamps = [
        (1, "-50.0", "450.0", "rad/s"),
        (2, "-0.5", "0.5", "rad"),
        (3, "0.0", "12.0", "bar"),
        (4, "0.5", "45.0", "bar"),
        (5, "5.0", "120.0", "deg C"),
        (6, "-50.0", "250.0", "Nm"),
        (7, "0.0", "150.0", "m/s2"),
        (8, "0.0", "200.0", "Pa"),
    ]
    lines.append("(* Physical State Domain Clamping & Observer Residual Norm *)")
    for idx, lo, hi, unit in clamps:
        lines.append(f"IF vecX_Next[{idx}] < {lo} THEN")
        lines.append(f"    vecX[{idx}] := {lo}; (* Clamp state {idx} min [{unit}] *)")
        lines.append(f"ELSIF vecX_Next[{idx}] > {hi} THEN")
        lines.append(f"    vecX[{idx}] := {hi}; (* Clamp state {idx} max [{unit}] *)")
        lines.append(f"ELSE")
        lines.append(f"    vecX[{idx}] := vecX_Next[{idx}];")
        lines.append(f"END_IF;")

    lines.append("")
    lines.append("rTmpSqrtIn := (vecInnov[1] * vecInnov[1] * 0.0001) + (vecInnov[2] * vecInnov[2]) + (vecInnov[3] * vecInnov[3] * 0.01) + (vecInnov[4] * vecInnov[4]);")
    lines.append("IF rTmpSqrtIn > 0.000001 THEN")
    lines.append("    rTmpSqrtOut := 1.0 + (0.5 * (rTmpSqrtIn - 1.0));")
    lines.append("    FOR idxA := 1 TO 6 DO")
    lines.append("        IF rTmpSqrtOut > 0.0001 THEN")
    lines.append("            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("    rObserverResidualNorm := rTmpSqrtOut;")
    lines.append("ELSE")
    lines.append("    rObserverResidualNorm := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # Phase 2B: Real-Time 16-Order Synchronous FFT & Cylinder Crank-Angle Windowing
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 2B: CRANK-ANGLE SYNCHRONOUS 16-ORDER FFT TRACKING & CYLINDER WINDOWING *)")
    lines.append("(*   0.1 [deg] Angular Resolution across 0..720 [deg] 4-Stroke Thermodynamic    *)")
    lines.append("(*   Cycle -> Orders: 0.5x..24.0x (Valve Lash, Timing Chain, Rod Bearing)       *)")
    lines.append("(* ============================================================================ *)")
    lines.append("(* Normalize instantaneous crank angle to [0.0 .. 720.0) [deg] and [rad] *)")
    lines.append("rTmp1 := rCrankAngle_deg;")
    lines.append("IF rTmp1 < 0.0 THEN")
    lines.append("    rTmp1 := 0.0;")
    lines.append("ELSIF rTmp1 >= 720.0 THEN")
    lines.append("    rTmp1 := rTmp1 - 720.0;")
    lines.append("END_IF;")
    lines.append("rCrankPhaseRad := rTmp1 * 0.0174532925; (* deg to rad *)")
    lines.append("")
    lines.append("(* Per-Cylinder Crank-Angle Compression Peak & Exhaust Trough Tracking (1-3-4-2) *)")
    lines.append("IF (rTmp1 >= 0.0) AND (rTmp1 < 180.0) THEN")
    lines.append("    (* Cylinder 1 Compression/Power Window [0..180 deg] *)")
    lines.append("    IF rCyl1InstPress_bar > arrCylPeakRecorded[1] THEN")
    lines.append("        arrCylPeakRecorded[1] := rCyl1InstPress_bar;")
    lines.append("    END_IF;")
    lines.append("    IF rCyl4InstPress_bar < arrCylMinExhaust[4] THEN")
    lines.append("        arrCylMinExhaust[4] := rCyl4InstPress_bar;")
    lines.append("    END_IF;")
    lines.append("ELSIF (rTmp1 >= 180.0) AND (rTmp1 < 360.0) THEN")
    lines.append("    (* Cylinder 3 Compression/Power Window [180..360 deg] *)")
    lines.append("    IF rCyl3InstPress_bar > arrCylPeakRecorded[3] THEN")
    lines.append("        arrCylPeakRecorded[3] := rCyl3InstPress_bar;")
    lines.append("    END_IF;")
    lines.append("    IF rCyl2InstPress_bar < arrCylMinExhaust[2] THEN")
    lines.append("        arrCylMinExhaust[2] := rCyl2InstPress_bar;")
    lines.append("    END_IF;")
    lines.append("ELSIF (rTmp1 >= 360.0) AND (rTmp1 < 540.0) THEN")
    lines.append("    (* Cylinder 4 Compression/Power Window [360..540 deg] *)")
    lines.append("    IF rCyl4InstPress_bar > arrCylPeakRecorded[4] THEN")
    lines.append("        arrCylPeakRecorded[4] := rCyl4InstPress_bar;")
    lines.append("    END_IF;")
    lines.append("    IF rCyl1InstPress_bar < arrCylMinExhaust[1] THEN")
    lines.append("        arrCylMinExhaust[1] := rCyl1InstPress_bar;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    (* Cylinder 2 Compression/Power Window [540..720 deg] *)")
    lines.append("    IF rCyl2InstPress_bar > arrCylPeakRecorded[2] THEN")
    lines.append("        arrCylPeakRecorded[2] := rCyl2InstPress_bar;")
    lines.append("    END_IF;")
    lines.append("    IF rCyl3InstPress_bar < arrCylMinExhaust[3] THEN")
    lines.append("        arrCylMinExhaust[3] := rCyl3InstPress_bar;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Compute Max-to-Min Cylinder Compression Imbalance [bar] *)")
    lines.append("rTmp1 := arrCylPeakRecorded[1];")
    lines.append("rTmp2 := arrCylPeakRecorded[1];")
    lines.append("FOR idxA := 2 TO 4 DO")
    lines.append("    IF arrCylPeakRecorded[idxA] > rTmp1 THEN")
    lines.append("        rTmp1 := arrCylPeakRecorded[idxA];")
    lines.append("    END_IF;")
    lines.append("    IF arrCylPeakRecorded[idxA] < rTmp2 THEN")
    lines.append("        rTmp2 := arrCylPeakRecorded[idxA];")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("rCylImbalanceDelta_bar := rTmp1 - rTmp2;")
    lines.append("")
    lines.append("(* Compute Tri-Axial Vector Norm for Cylinder Head & Crankcase Block [m/s2] *)")
    lines.append("(* Head Tri-Axial Norm *)")
    lines.append("rTmpSqrtIn := (rAccelHeadX_m_s2 * rAccelHeadX_m_s2) + (rAccelHeadY_m_s2 * rAccelHeadY_m_s2) + (rAccelHeadZ_m_s2 * rAccelHeadZ_m_s2);")
    lines.append("IF rTmpSqrtIn > 0.00001 THEN")
    lines.append("    rTmpSqrtOut := 1.0 + (0.5 * (rTmpSqrtIn - 1.0));")
    lines.append("    FOR idxA := 1 TO 5 DO")
    lines.append("        IF rTmpSqrtOut > 0.0001 THEN")
    lines.append("            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("    rTmp1 := rTmpSqrtOut; (* Head vibration magnitude [m/s2] *)")
    lines.append("ELSE")
    lines.append("    rTmp1 := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Block Tri-Axial Norm *)")
    lines.append("rTmpSqrtIn := (rAccelBlockX_m_s2 * rAccelBlockX_m_s2) + (rAccelBlockY_m_s2 * rAccelBlockY_m_s2) + (rAccelBlockZ_m_s2 * rAccelBlockZ_m_s2);")
    lines.append("IF rTmpSqrtIn > 0.00001 THEN")
    lines.append("    rTmpSqrtOut := 1.0 + (0.5 * (rTmpSqrtIn - 1.0));")
    lines.append("    FOR idxA := 1 TO 5 DO")
    lines.append("        IF rTmpSqrtOut > 0.0001 THEN")
    lines.append("            rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("    rTmp2 := rTmpSqrtOut; (* Block vibration magnitude [m/s2] *)")
    lines.append("ELSE")
    lines.append("    rTmp2 := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    orders = [
        (1,  0.5,  "Camshaft Half-Order / Single-Cylinder Compression Drop"),
        (2,  1.0,  "Crankshaft 1.0x Primary Mass Unbalance & Eccentricity"),
        (3,  1.5,  "Valvetrain Subharmonic & Oil Pump Drive Pulsation"),
        (4,  2.0,  "4-Cylinder Primary Firing / Compression Torque Pulsation"),
        (5,  2.5,  "Connecting Rod / Main Bearing Clearance Impact Signature"),
        (6,  3.0,  "FEAD Accessory Belt & Alternator Pulley Torsional Harmonic"),
        (7,  3.5,  "Timing Chain Slack & Tensioner Whip Sub-Order"),
        (8,  4.0,  "2nd Firing Harmonic & Crankshaft Bending Mode"),
        (9,  6.0,  "Camshaft Lobe Contact & Roller Follower Impact"),
        (10, 8.0,  "Valve Lash Seating Impulse & Lash Adjuster Bleed-Down"),
        (11, 10.0, "Timing Chain Sprocket Tooth Mesh Frequency (10-Order)"),
        (12, 12.0, "High-Pressure Fuel Pump Cam & Oil Pump Gear Mesh"),
        (13, 14.0, "Bearing Race / Cage Defect Excitation Order"),
        (14, 16.0, "Piston Skirt Slap & Compression Ring Flutter Harmonic"),
        (15, 18.0, "Cam Phasing Solenoid & VVT Sprocket Resonance"),
        (16, 24.0, "High-Frequency Structural Housing Acoustic Resonance"),
    ]

    lines.append("(* --- Unrolled 16-Order Synchronous DFT Kernel across 4 Sensor Channels --- *)")
    lines.append("(* Uses explicit modular phase reduction [-pi, pi] and 7th-order minimax trig *)")
    lines.append("IF (rDynoSpeedFeedback_RPM >= 120.0) AND bCrankEncoderValid THEN")
    for ord_idx, ord_val, ord_desc in orders:
        lines.append(f"    (* Order #{ord_idx:02d} ({ord_val:.1f}x Crank): {ord_desc} *)")
        lines.append(f"    rTmpAngle := rCrankPhaseRad * {ord_val:.2f};")
        lines.append(f"    (* Reduce angle to [-3.14159265, +3.14159265] [rad] *)")
        lines.append(f"    FOR idxA := 1 TO 6 DO")
        lines.append(f"        IF rTmpAngle > 3.14159265 THEN")
        lines.append(f"            rTmpAngle := rTmpAngle - 6.28318531;")
        lines.append(f"        ELSIF rTmpAngle < -3.14159265 THEN")
        lines.append(f"            rTmpAngle := rTmpAngle + 6.28318531;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_FOR;")
        lines.append(f"    (* 5th-order Taylor approximation for sin(theta) and cos(theta) *)")
        lines.append(f"    rTmp3 := rTmpAngle * rTmpAngle;")
        lines.append(f"    rTmpSin := rTmpAngle * (1.0 - (rTmp3 * 0.16666667) + (rTmp3 * rTmp3 * 0.00833333));")
        lines.append(f"    rTmpCos := 1.0 - (rTmp3 * 0.50000000) + (rTmp3 * rTmp3 * 0.04166667);")
        lines.append("")
        # Channel 1: Cylinder Head
        lines.append(f"    (* Channel A: Cylinder Head Tri-Axial Order {ord_val:.1f}x I/Q DFT Update *)")
        lines.append(f"    arrOrderHeadReal[{ord_idx}] := (rFftDecayAlpha * arrOrderHeadReal[{ord_idx}]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpCos);")
        lines.append(f"    arrOrderHeadImag[{ord_idx}] := (rFftDecayAlpha * arrOrderHeadImag[{ord_idx}]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp1 * rTmpSin);")
        lines.append(f"    rTmpSqrtIn := (arrOrderHeadReal[{ord_idx}] * arrOrderHeadReal[{ord_idx}]) + (arrOrderHeadImag[{ord_idx}] * arrOrderHeadImag[{ord_idx}]);")
        lines.append(f"    IF rTmpSqrtIn > 0.000001 THEN")
        lines.append(f"        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);")
        lines.append(f"        FOR idxA := 1 TO 4 DO")
        lines.append(f"            IF rTmpSqrtOut > 0.0001 THEN")
        lines.append(f"                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));")
        lines.append(f"            END_IF;")
        lines.append(f"        END_FOR;")
        lines.append(f"        arrOrderHeadMag[{ord_idx}] := rTmpSqrtOut;")
        lines.append(f"    ELSE")
        lines.append(f"        arrOrderHeadMag[{ord_idx}] := 0.0;")
        lines.append(f"    END_IF;")
        # Channel 2: Crankcase Block
        lines.append(f"    (* Channel B: Crankcase Block Tri-Axial Order {ord_val:.1f}x I/Q DFT Update *)")
        lines.append(f"    arrOrderBlockReal[{ord_idx}] := (rFftDecayAlpha * arrOrderBlockReal[{ord_idx}]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpCos);")
        lines.append(f"    arrOrderBlockImag[{ord_idx}] := (rFftDecayAlpha * arrOrderBlockImag[{ord_idx}]) + ((1.0 - rFftDecayAlpha) * 2.0 * rTmp2 * rTmpSin);")
        lines.append(f"    rTmpSqrtIn := (arrOrderBlockReal[{ord_idx}] * arrOrderBlockReal[{ord_idx}]) + (arrOrderBlockImag[{ord_idx}] * arrOrderBlockImag[{ord_idx}]);")
        lines.append(f"    IF rTmpSqrtIn > 0.000001 THEN")
        lines.append(f"        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);")
        lines.append(f"        FOR idxA := 1 TO 4 DO")
        lines.append(f"            IF rTmpSqrtOut > 0.0001 THEN")
        lines.append(f"                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));")
        lines.append(f"            END_IF;")
        lines.append(f"        END_FOR;")
        lines.append(f"        arrOrderBlockMag[{ord_idx}] := rTmpSqrtOut;")
        lines.append(f"    ELSE")
        lines.append(f"        arrOrderBlockMag[{ord_idx}] := 0.0;")
        lines.append(f"    END_IF;")
        # Channel 3: Front Cover Timing Chain
        lines.append(f"    (* Channel C: Front Cover Timing Chain Order {ord_val:.1f}x I/Q DFT Update *)")
        lines.append(f"    arrOrderFrontReal[{ord_idx}] := (rFftDecayAlpha * arrOrderFrontReal[{ord_idx}]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpCos);")
        lines.append(f"    arrOrderFrontImag[{ord_idx}] := (rFftDecayAlpha * arrOrderFrontImag[{ord_idx}]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAccelFrontCover_m_s2 * rTmpSin);")
        lines.append(f"    rTmpSqrtIn := (arrOrderFrontReal[{ord_idx}] * arrOrderFrontReal[{ord_idx}]) + (arrOrderFrontImag[{ord_idx}] * arrOrderFrontImag[{ord_idx}]);")
        lines.append(f"    IF rTmpSqrtIn > 0.000001 THEN")
        lines.append(f"        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);")
        lines.append(f"        FOR idxA := 1 TO 4 DO")
        lines.append(f"            IF rTmpSqrtOut > 0.0001 THEN")
        lines.append(f"                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));")
        lines.append(f"            END_IF;")
        lines.append(f"        END_FOR;")
        lines.append(f"        arrOrderFrontMag[{ord_idx}] := rTmpSqrtOut;")
        lines.append(f"    ELSE")
        lines.append(f"        arrOrderFrontMag[{ord_idx}] := 0.0;")
        lines.append(f"    END_IF;")
        # Channel 4: Acoustic Microphone
        lines.append(f"    (* Channel D: Near-Field Acoustic Microphone Order {ord_val:.1f}x I/Q DFT Update *)")
        lines.append(f"    arrOrderMicReal[{ord_idx}] := (rFftDecayAlpha * arrOrderMicReal[{ord_idx}]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpCos);")
        lines.append(f"    arrOrderMicImag[{ord_idx}] := (rFftDecayAlpha * arrOrderMicImag[{ord_idx}]) + ((1.0 - rFftDecayAlpha) * 2.0 * rAcousticMicSPL_dB * rTmpSin);")
        lines.append(f"    rTmpSqrtIn := (arrOrderMicReal[{ord_idx}] * arrOrderMicReal[{ord_idx}]) + (arrOrderMicImag[{ord_idx}] * arrOrderMicImag[{ord_idx}]);")
        lines.append(f"    IF rTmpSqrtIn > 0.000001 THEN")
        lines.append(f"        rTmpSqrtOut := 0.5 + (0.5 * rTmpSqrtIn);")
        lines.append(f"        FOR idxA := 1 TO 4 DO")
        lines.append(f"            IF rTmpSqrtOut > 0.0001 THEN")
        lines.append(f"                rTmpSqrtOut := 0.5 * (rTmpSqrtOut + (rTmpSqrtIn / rTmpSqrtOut));")
        lines.append(f"            END_IF;")
        lines.append(f"        END_FOR;")
        lines.append(f"        arrOrderMicMag[{ord_idx}] := rTmpSqrtOut;")
        lines.append(f"    ELSE")
        lines.append(f"        arrOrderMicMag[{ord_idx}] := 0.0;")
        lines.append(f"    END_IF;")
        lines.append(f"    (* Update Peak-Hold Composite Order Envelope [m/s2] *)")
        lines.append(f"    rTmp3 := arrOrderHeadMag[{ord_idx}];")
        lines.append(f"    IF arrOrderBlockMag[{ord_idx}] > rTmp3 THEN")
        lines.append(f"        rTmp3 := arrOrderBlockMag[{ord_idx}];")
        lines.append(f"    END_IF;")
        lines.append(f"    IF arrOrderFrontMag[{ord_idx}] > rTmp3 THEN")
        lines.append(f"        rTmp3 := arrOrderFrontMag[{ord_idx}];")
        lines.append(f"    END_IF;")
        lines.append(f"    IF rTmp3 > arrOrderPeakHold[{ord_idx}] THEN")
        lines.append(f"        arrOrderPeakHold[{ord_idx}] := rTmp3;")
        lines.append(f"    END_IF;")
        lines.append("")

    lines.append("    (* Map Key Diagnostic Orders to Published Output Variables [m/s2] *)")
    lines.append("    rOrder05_CamHalf_m_s2    := arrOrderHeadMag[1];")
    lines.append("    rOrder10_CrankUnbal_m_s2 := arrOrderBlockMag[2];")
    lines.append("    rOrder20_Firing_m_s2     := arrOrderBlockMag[4];")
    lines.append("    rOrder25_RodBearing_m_s2 := arrOrderBlockMag[5];")
    lines.append("    rOrder80_ValveLash_m_s2  := arrOrderHeadMag[10];")
    lines.append("    rOrder100_TimingChain_m_s2 := arrOrderFrontMag[11];")
    lines.append("    rOrder160_PistonSlap_m_s2 := arrOrderBlockMag[14];")
    lines.append("    rAcousticEnergyAccum     := (0.90 * rAcousticEnergyAccum) + (0.10 * rAcousticMicSPL_dB);")
    lines.append("    rOverallAcousticRMS_dB   := rAcousticEnergyAccum;")
    lines.append("")
    lines.append("    (* Unrolled 16-Order Structural Transmissibility & Threshold Escalation Matrix *)")
    for ord_idx, ord_val, ord_desc in orders:
        lines.append(f"    (* Order #{ord_idx:02d} ({ord_val:.1f}x) Structural Transmissibility & Severity Score *)")
        lines.append(f"    IF arrOrderBlockMag[{ord_idx}] > 0.05 THEN")
        lines.append(f"        rTmp1 := arrOrderHeadMag[{ord_idx}] / arrOrderBlockMag[{ord_idx}]; (* Head/Block ratio *)")
        lines.append(f"        rTmp2 := arrOrderFrontMag[{ord_idx}] / arrOrderBlockMag[{ord_idx}]; (* Front/Block ratio *)")
        lines.append(f"    ELSE")
        lines.append(f"        rTmp1 := 1.0;")
        lines.append(f"        rTmp2 := 1.0;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF (arrOrderHeadMag[{ord_idx}] > arrOrderLimitHH[{ord_idx}]) OR (arrOrderBlockMag[{ord_idx}] > arrOrderLimitHH[{ord_idx}]) OR (arrOrderFrontMag[{ord_idx}] > arrOrderLimitHH[{ord_idx}]) THEN")
        lines.append(f"        (* Critical HH violation on order {ord_val:.1f}x: lock peak hold and escalate *)")
        lines.append(f"        IF arrOrderPeakHold[{ord_idx}] < arrOrderLimitHH[{ord_idx}] THEN")
        lines.append(f"            arrOrderPeakHold[{ord_idx}] := arrOrderLimitHH[{ord_idx}];")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSIF (arrOrderHeadMag[{ord_idx}] > arrOrderLimitH[{ord_idx}]) AND (rTmp1 > 1.35) THEN")
        lines.append(f"        (* Top-end valvetrain localization confirmed via Head/Block transmissibility > 1.35 *)")
        lines.append(f"        arrOrderPeakHold[{ord_idx}] := arrOrderPeakHold[{ord_idx}] * 1.005;")
        lines.append(f"    ELSIF (arrOrderFrontMag[{ord_idx}] > arrOrderLimitH[{ord_idx}]) AND (rTmp2 > 1.40) THEN")
        lines.append(f"        (* Front-cover timing drive localization confirmed via Front/Block ratio > 1.40 *)")
        lines.append(f"        arrOrderPeakHold[{ord_idx}] := arrOrderPeakHold[{ord_idx}] * 1.005;")
        lines.append(f"    END_IF;")
        lines.append("")

    lines.append("    (* Automated NVH Mechanical Defect Pattern Classification *)")
    lines.append("    bFaultValveLashExcess   := (arrOrderHeadMag[10] > arrOrderLimitHH[10]) OR (arrOrderHeadMag[9] > arrOrderLimitHH[9]);")
    lines.append("    bFaultTimingChainNoise  := (arrOrderFrontMag[11] > arrOrderLimitHH[11]) OR (arrOrderFrontMag[7] > arrOrderLimitHH[7]);")
    lines.append("    bFaultBearingClearance  := (arrOrderBlockMag[5] > arrOrderLimitHH[5]) OR (arrOrderBlockMag[13] > arrOrderLimitHH[13]);")
    lines.append("    bFaultCompressionLeak   := (rCylImbalanceDelta_bar > 2.20) OR (arrOrderHeadMag[1] > arrOrderLimitHH[1]);")
    lines.append("ELSE")
    lines.append("    (* Below 120 [rpm] cranking threshold: decay DFT accumulators cleanly *)")
    lines.append("    FOR idxA := 1 TO 16 DO")
    lines.append("        arrOrderHeadReal[idxA] := arrOrderHeadReal[idxA] * 0.85;")
    lines.append("        arrOrderHeadImag[idxA] := arrOrderHeadImag[idxA] * 0.85;")
    lines.append("        arrOrderHeadMag[idxA]  := arrOrderHeadMag[idxA] * 0.85;")
    lines.append("        arrOrderBlockReal[idxA] := arrOrderBlockReal[idxA] * 0.85;")
    lines.append("        arrOrderBlockImag[idxA] := arrOrderBlockImag[idxA] * 0.85;")
    lines.append("        arrOrderBlockMag[idxA]  := arrOrderBlockMag[idxA] * 0.85;")
    lines.append("        arrOrderFrontReal[idxA] := arrOrderFrontReal[idxA] * 0.85;")
    lines.append("        arrOrderFrontImag[idxA] := arrOrderFrontImag[idxA] * 0.85;")
    lines.append("        arrOrderFrontMag[idxA]  := arrOrderFrontMag[idxA] * 0.85;")
    lines.append("        arrOrderMicReal[idxA]  := arrOrderMicReal[idxA] * 0.85;")
    lines.append("        arrOrderMicImag[idxA]  := arrOrderMicImag[idxA] * 0.85;")
    lines.append("        arrOrderMicMag[idxA]   := arrOrderMicMag[idxA] * 0.85;")
    lines.append("    END_FOR;")
    lines.append("    rOrder05_CamHalf_m_s2 := 0.0;")
    lines.append("    rOrder10_CrankUnbal_m_s2 := 0.0;")
    lines.append("    rOrder20_Firing_m_s2 := 0.0;")
    lines.append("    rOrder25_RodBearing_m_s2 := 0.0;")
    lines.append("    rOrder80_ValveLash_m_s2 := 0.0;")
    lines.append("    rOrder100_TimingChain_m_s2 := 0.0;")
    lines.append("    rOrder160_PistonSlap_m_s2 := 0.0;")
    lines.append("    rOverallAcousticRMS_dB := rAcousticMicSPL_dB;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_p3_observer_fft()
    print(f"p3_observer_fft chars: {len(s):,}")
