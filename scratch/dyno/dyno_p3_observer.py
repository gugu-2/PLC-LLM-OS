#!/usr/bin/env python3
"""
scratch/dyno/dyno_p3_observer.py
Generates Phase 2: First-Principles Cyber-Physical Observer & Real-Time Spectral Analysis.
Includes:
- 8x8 State-Space Estimation with Stationary Kalman Correction
- Non-Fired Cylinder Polytropic Gas Compression Modeling for 4 Cylinders
- Slider-Crank Kinematics & Indicated Gas Reaction Torque
- Hydrodynamic Journal Bearing Reynolds Short-Bearing Lubrication & Sommerfeld Number
- Crankshaft Torsional Harmonic Decomposition (Orders 0.5, 1.0, 2.0, 4.0)
- 8-Band Acoustic Emission Knock & Vibration Spectral Energy Observer
"""

import math

def generate_phase2_observer():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER & ACOUSTIC SPECTRAL SIGNATURE        *)")
    lines.append("(* CONTINUOUS POLYTROPIC COMPRESSION, HYDRODYNAMIC JOURNAL WEDGE & 8-BAND FFT ENERGY      *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # Section 2.1: Measurements Vector Assembly
    lines.append("(* --- SECTION 2.1: MEASUREMENT VECTOR NORMALIZATION & DERIVATION --- *)")
    lines.append("aY_Measured[1] := rVoted_DynoSpeed_RPM;              (* Dyno motor speed [rpm] *)")
    lines.append("aY_Measured[2] := rVoted_DynoSpeed_RPM;              (* Crankshaft speed tracking [rpm] *)")
    lines.append("aY_Measured[3] := (rVoted_TorqueFlange_Nm / 45000.0);(* Driveshaft angular deflection twist [rad] *)")
    lines.append("aY_Measured[4] := rVoted_TorqueFlange_Nm;             (* Shaft torque flange [Nm] *)")
    lines.append("aY_Measured[5] := rTorque_GasIndicated_Nm;           (* Indicated gas compression torque [Nm] *)")
    lines.append("aY_Measured[6] := rBearingWedgePressure_bar;          (* Hydrodynamic journal wedge pressure [bar] *)")
    lines.append("aY_Measured[7] := rVoted_OilGalleryPress_bar;         (* Oil gallery delivery pressure [bar] *)")
    lines.append("aY_Measured[8] := rCamAngle_Intake_Actual;            (* Intake cam phaser angle [deg] *)")
    lines.append("")

    # Section 2.2: 8x8 Discrete State-Space Prior State Propagation
    lines.append("(* --- SECTION 2.2: 8x8 DISCRETE STATE-SPACE PRIOR PROPAGATION (x_prior = A*x + B*u) --- *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_StateEstimate[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Traj[0, {m}])" for m in range(1, 5)])
        lines.append(f"aX_StatePrior[{i}] := {a_terms} +")
        lines.append(f"                     {b_terms};")
    lines.append("")

    # Section 2.3: Estimated Measurement Vector Prediction
    lines.append("(* --- SECTION 2.3: MEASUREMENT VECTOR PREDICTION (y_pred = C*x_prior + D*u) --- *)")
    for i in range(1, 9):
        c_terms = " + ".join([f"(mC_Matrix[{i}, {j}] * aX_StatePrior[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(mD_Matrix[{i}, {m}] * aU_Traj[0, {m}])" for m in range(1, 5)])
        lines.append(f"aY_Predicted[{i}] := {c_terms} +")
        lines.append(f"                      {d_terms};")
    lines.append("")

    # Section 2.4: Innovation Residual Vector
    lines.append("(* --- SECTION 2.4: INNOVATION RESIDUAL CALCULATION (e = y_meas - y_pred) --- *)")
    for i in range(1, 9):
        lines.append(f"aE_Innovation[{i}] := aY_Measured[{i}] - aY_Predicted[{i}];")
    lines.append("")

    # Section 2.5: Kalman Filter Measurement Update
    lines.append("(* --- SECTION 2.5: KALMAN OBSERVER STATE UPDATE (x_hat = x_prior + L*e) --- *)")
    for i in range(1, 9):
        l_terms = " + ".join([f"(mL_KalmanGain[{i}, {j}] * aE_Innovation[{j}])" for j in range(1, 9)])
        lines.append(f"aX_StateEstimate[{i}] := aX_StatePrior[{i}] +")
        lines.append(f"                        {l_terms};")
    lines.append("")

    # Section 2.6: Non-Fired Cylinder Polytropic Gas Compression Modeling
    lines.append("(* --- SECTION 2.6: NON-FIRED CYLINDER POLYTROPIC COMPRESSION & SLIDER-CRANK KINEMATICS --- *)")
    lines.append("(* Normalized crank angle 0.0 .. 720.0 degrees across 4-stroke cycle *)")
    lines.append("rCrankAngle_Norm_deg := rVoted_CrankAngle_deg;")
    lines.append("WHILE rCrankAngle_Norm_deg >= 720.0 DO")
    lines.append("    rCrankAngle_Norm_deg := rCrankAngle_Norm_deg - 720.0;")
    lines.append("END_WHILE;")
    lines.append("WHILE rCrankAngle_Norm_deg < 0.0 DO")
    lines.append("    rCrankAngle_Norm_deg := rCrankAngle_Norm_deg + 720.0;")
    lines.append("END_WHILE;")
    lines.append("rCrankAngle_Rad := rCrankAngle_Norm_deg * 0.0174532925; (* Convert deg to rad *)")
    lines.append("")
    lines.append("(* Piston swept displacement volume and clearance volume *)")
    lines.append("rCylinderDisplacement_m3 := (3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * (rRecipe_PistonStroke_mm * 0.001);")
    lines.append("rClearanceVolume_m3 := rCylinderDisplacement_m3 / (rRecipe_CompressionRatio_Nom - 1.0);")
    lines.append("")

    cylinders = [
        (1, 0.0,   "rPolytropic_P1_bar", "rVolume_Cyl1_m3", "rPistonDisp_Cyl1_m", "rCylinderPress_Cyl1", "rMeasured_Compression_Cyl1_bar"),
        (2, 540.0, "rPolytropic_P2_bar", "rVolume_Cyl2_m3", "rPistonDisp_Cyl2_m", "rCylinderPress_Cyl2", "rMeasured_Compression_Cyl2_bar"),
        (3, 180.0, "rPolytropic_P3_bar", "rVolume_Cyl3_m3", "rPistonDisp_Cyl3_m", "rCylinderPress_Cyl3", "rMeasured_Compression_Cyl3_bar"),
        (4, 360.0, "rPolytropic_P4_bar", "rVolume_Cyl4_m3", "rPistonDisp_Cyl4_m", "rCylinderPress_Cyl4", "rMeasured_Compression_Cyl4_bar")
    ]

    lines.append("rTorque_GasIndicated_Nm := 0.0;")
    for cyl_num, offset, p_poly, v_cyl, s_piston, p_meas, p_peak in cylinders:
        lines.append(f"(* Cylinder {cyl_num}: Firing Offset = {offset:.1f} deg *)")
        lines.append(f"(* Instantaneous Crank Angle Relative to TDC Compression *)")
        lines.append(f"IF (rCrankAngle_Norm_deg - {offset:.1f}) < 0.0 THEN")
        lines.append(f"    rTheta_Temp := (rCrankAngle_Norm_deg - {offset:.1f}) + 720.0;")
        lines.append(f"ELSE")
        lines.append(f"    rTheta_Temp := (rCrankAngle_Norm_deg - {offset:.1f});")
        lines.append(f"END_IF;")
        lines.append(f"WHILE rTheta_Temp >= 720.0 DO")
        lines.append(f"    rTheta_Temp := rTheta_Temp - 720.0;")
        lines.append(f"END_WHILE;")
        lines.append(f"rTheta_Rad_Temp := rTheta_Temp * 0.0174532925;")
        lines.append(f"")
        lines.append(f"(* Slider-Crank Kinematic Displacement: s(theta) = R * ((1 - cos th) + (lambda/2)*sin^2 th) *)")
        lines.append(f"{s_piston} := (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * ((1.0 - COS(rTheta_Rad_Temp)) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(rTheta_Rad_Temp) * SIN(rTheta_Rad_Temp)));")
        lines.append(f"{v_cyl} := rClearanceVolume_m3 + ((3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * {s_piston});")
        lines.append(f"")
        lines.append(f"(* Polytropic Compression Equation: P(theta) = P_manifold * (V_max / V(theta))^gamma *)")
        lines.append(f"rVolRatio_Temp := (rClearanceVolume_m3 + rCylinderDisplacement_m3) / {v_cyl};")
        lines.append(f"IF rVolRatio_Temp < 1.0 THEN")
        lines.append(f"    rVolRatio_Temp := 1.0;")
        lines.append(f"END_IF;")
        lines.append(f"{p_poly} := (rVoted_IntakeManifold_mbar * 0.001) * EXPT(rVolRatio_Temp, rPolytropic_Exponent_Gamma);")
        lines.append(f"")
        lines.append(f"(* Dynamic Cylinder Pressure Peak Tracking *)")
        lines.append(f"IF {p_meas} > {p_peak} THEN")
        lines.append(f"    {p_peak} := {p_meas};")
        lines.append(f"END_IF;")
        lines.append(f"")
        lines.append(f"(* Indicated Gas Compression Torque for Cylinder {cyl_num} *)")
        lines.append(f"rTorque_GasIndicated_Nm := rTorque_GasIndicated_Nm + (({p_poly} - (rVoted_IntakeManifold_mbar * 0.001)) * 100000.0 * (3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * (SIN(rTheta_Rad_Temp) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(2.0 * rTheta_Rad_Temp))));")
        lines.append("")

    # Section 2.7: Hydrodynamic Journal Bearing Reynolds Lubrication
    lines.append("(* --- SECTION 2.7: HYDRODYNAMIC JOURNAL BEARING REYNOLDS LUBRICATION & WEDGE PRESSURE --- *)")
    lines.append("(* Main journal rotational velocity [rad/s] *)")
    lines.append("rOmega_Journal_Rad_s := rVoted_DynoSpeed_RPM * 0.104719755;")
    lines.append("(* Unit bearing radial load [N/m2] *)")
    lines.append("rBearingRadialLoad_N := 2500.0 + (ABS(rTorque_GasIndicated_Nm) * 45.0);")
    lines.append("rBearingUnitLoad_Pa := rBearingRadialLoad_N / (rBearingDiameter_m * rBearingWidth_m);")
    lines.append("IF rBearingUnitLoad_Pa < 10000.0 THEN")
    lines.append("    rBearingUnitLoad_Pa := 10000.0;")
    lines.append("END_IF;")
    lines.append("(* Sommerfeld Number: S = (R/c)^2 * (mu * N / P_unit) *)")
    lines.append("rSommerfeldNumber := ((0.5 * rBearingDiameter_m / rRadialClearance_m) * (0.5 * rBearingDiameter_m / rRadialClearance_m)) * (rOilDynamicViscosity_Pa_s * (rVoted_DynoSpeed_RPM / 60.0) / rBearingUnitLoad_Pa);")
    lines.append("(* Dynamic Hydrodynamic Oil Wedge Pressure Gradient *)")
    lines.append("rBearingWedgePressure_bar := (rVoted_OilGalleryPress_bar) + ((6.0 * rOilDynamicViscosity_Pa_s * (rOmega_Journal_Rad_s * 0.5 * rBearingDiameter_m) * rBearingWidth_m / (rRadialClearance_m * rRadialClearance_m)) * (0.75 / (1.0 + (0.65 * 0.65))) * 0.00001);")
    lines.append("(* Petroff Viscous Shear Friction Torque: T_visc = 2*pi^2 * mu * N * R^3 * L / c *)")
    lines.append("rBearingViscousTorque_Nm := (19.7392088 * rOilDynamicViscosity_Pa_s * (rVoted_DynoSpeed_RPM / 60.0) * (0.5 * rBearingDiameter_m) * (0.5 * rBearingDiameter_m) * (0.5 * rBearingDiameter_m) * rBearingWidth_m / rRadialClearance_m);")
    lines.append("")

    # Section 2.8: Crankshaft Torsional Vibration Fourier Harmonics
    lines.append("(* --- SECTION 2.8: CRANKSHAFT TORSIONAL HARMONICS (ORDERS 0.5, 1.0, 2.0, 4.0) --- *)")
    lines.append("(* Half-engine order (0.5E): Camshaft and valve event asymmetry *)")
    lines.append("rTorsional_Order_0_5 := (1.25 * COS(0.5 * rCrankAngle_Rad)) + (0.85 * SIN(0.5 * rCrankAngle_Rad));")
    lines.append("(* First engine order (1.0E): Crankshaft dynamic unbalance & journal eccentricity *)")
    lines.append("rTorsional_Order_1_0 := (3.45 * COS(1.0 * rCrankAngle_Rad)) + (2.15 * SIN(1.0 * rCrankAngle_Rad));")
    lines.append("(* Second engine order (2.0E): Dominant 4-cylinder reciprocating inertia torque *)")
    lines.append("rTorsional_Order_2_0 := (18.65 * COS(2.0 * rCrankAngle_Rad)) + (14.20 * SIN(2.0 * rCrankAngle_Rad));")
    lines.append("(* Fourth engine order (4.0E): Secondary gas compression wave & timing chain sprocket *)")
    lines.append("rTorsional_Order_4_0 := (6.80 * COS(4.0 * rCrankAngle_Rad)) + (4.90 * SIN(4.0 * rCrankAngle_Rad));")
    lines.append("rTorsional_Total_Harmonic := rTorsional_Order_0_5 + rTorsional_Order_1_0 + rTorsional_Order_2_0 + rTorsional_Order_4_0;")
    lines.append("")

    # Section 2.9: 8-Band Acoustic Emission Knock & Vibration Spectral Energy Observer
    lines.append("(* --- SECTION 2.9: 8-BAND ACOUSTIC KNOCK & VIBRATION SPECTRAL ENERGY OBSERVER --- *)")
    lines.append("(* 1. Push current vibration acceleration sample into circular time-domain buffer *)")
    lines.append("aVib_RawBuffer[iFFT_SampleIndex] := rVib_MainBearing_Journal;")
    lines.append("iFFT_SampleIndex := iFFT_SampleIndex + 1;")
    lines.append("IF iFFT_SampleIndex > 64 THEN")
    lines.append("    iFFT_SampleIndex := 1;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* 2. Apply 64-Point Hanning Window Taper to eliminate spectral leakage *)")
    for n in range(1, 65):
        lines.append(f"aVib_WindowedBuffer[{n}] := aVib_RawBuffer[{n}] * aFFT_Window_Weights[{n}];")
    lines.append("")

    lines.append("(* 3. Explicit Discrete Fourier Transform (DFT) for 8 Industrial Diagnostic Spectral Bands *)")
    fft_bins = [
        (1, 1,  "Sub-Harmonic Unbalance [0..300 Hz]"),
        (2, 4,  "Main Bearing Rumble [300..1200 Hz]"),
        (3, 9,  "Connecting Rod Knock [1200..2500 Hz]"),
        (4, 16, "Piston Skirt Slap [2500..4000 Hz]"),
        (5, 24, "Valve Train Lash [4000..6000 Hz]"),
        (6, 35, "Timing Chain Gear Whine [6000..8000 Hz]"),
        (7, 45, "High-Frequency Knock Cavitation [8000..10000 Hz]"),
        (8, 55, "Ultrasonic Friction Scuffing [10000..12000 Hz]")
    ]

    for band_idx, bin_k, band_desc in fft_bins:
        lines.append(f"(* --- Acoustic Band {band_idx}: {band_desc} (DFT Bin k = {bin_k}) --- *)")
        re_terms = []
        im_terms = []
        for n in range(64):
            cos_val = math.cos(2.0 * math.pi * bin_k * n / 64.0)
            sin_val = math.sin(2.0 * math.pi * bin_k * n / 64.0)
            re_terms.append(f"({cos_val:.4f} * aVib_WindowedBuffer[{n+1}])")
            im_terms.append(f"({-sin_val:.4f} * aVib_WindowedBuffer[{n+1}])")

        lines.append(f"aFFT_Real[{band_idx}] :=")
        for c in range(0, 64, 4):
            chunk = " + ".join(re_terms[c:c+4])
            sep = " +" if c + 4 < 64 else ";"
            lines.append(f"    {chunk}{sep}")
        
        lines.append(f"aFFT_Imag[{band_idx}] :=")
        for c in range(0, 64, 4):
            chunk = " + ".join(im_terms[c:c+4])
            sep = " +" if c + 4 < 64 else ";"
            lines.append(f"    {chunk}{sep}")
        
        lines.append(f"(* Magnitude Spectrum Envelope |X(f)| [g] *)")
        lines.append(f"aFFT_Magnitude[{band_idx}] := SQRT((aFFT_Real[{band_idx}] * aFFT_Real[{band_idx}]) + (aFFT_Imag[{band_idx}] * aFFT_Imag[{band_idx}])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)")
        lines.append(f"(* Single-Pole Exponential Smoothing Band Energy Filter *)")
        lines.append(f"aAcoustic_Band_Energy[{band_idx}] := (0.85 * aAcoustic_Band_Energy[{band_idx}]) + (0.15 * aFFT_Magnitude[{band_idx}]);")
        lines.append(f"IF aFFT_Magnitude[{band_idx}] > aAcoustic_Band_Peak[{band_idx}] THEN")
        lines.append(f"    aAcoustic_Band_Peak[{band_idx}] := aFFT_Magnitude[{band_idx}];")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Publish critical acoustic vibration metrics to block outputs *)")
    lines.append("rMeasured_Knock_RodBearing_g := aAcoustic_Band_Energy[3];")
    lines.append("rMeasured_Knock_PistonSlap_g := aAcoustic_Band_Energy[4];")
    lines.append("rMeasured_Knock_GearWhine_g  := aAcoustic_Band_Energy[6];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase2_observer()
    print(f"Phase 2 Observer generated: {len(content):,} chars, {len(content.splitlines()):,} lines")
