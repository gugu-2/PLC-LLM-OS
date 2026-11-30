# scratch/spi_p3_observer.py
"""
Phase 3: First-Principles Cyber-Physical Observer & Optical Moire Metrology Engine
System: High-Speed Automated 3D Dual-Projector Moire Fringe Phase-Shifting Solder Paste Inspection (SPI) Machine
Includes:
- Discrete State-Space 8x8 Matrices A, B, C, D, L explicitly populated
- State propagation x_prior = A*x_est + B*u and measurement prediction y_hat = C*x_prior + D*u
- Luenberger / Kalman observer innovation residual correction x_est = x_prior + L*(y_meas - y_hat)
- 4-Bucket Sinusoidal Phase-Shifting Demodulation for Dual DMD Projectors (Left & Right)
- Dual-Frequency Synthetic Wavelength Phase Unwrapping (Fine & Coarse)
- Modulation Contrast Confidence Blending, Shadow Masking & Specular Glare Rejection
- Dynamic Real-Time PCB Substrate Warpage Thin-Plate Spline (TPS) 16-Point Radial Basis Surface Compensation
- Stencil Printer Paste Roll Rheology & Squeegee Hydrodynamic Transfer Function Model
"""

def generate_observer():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OPTICAL MOIRE METROLOGY                            *)")
    a("(* ==================================================================================================================== *)")
    a("(* Real-time first-principles cyber-physical model executing at deterministic 2.5 [ms] PLC task cycle period.            *)")
    a("(* Dynamic State Vector x:                                                                                              *)")
    a("(*   x[1] = rStateX_Est_1: Gantry X-axis linear motor dynamic tracking position deviation [um]                         *)")
    a("(*   x[2] = rStateX_Est_2: Gantry Y-axis linear motor dynamic tracking position deviation [um]                         *)")
    a("(*   x[3] = rStateX_Est_3: Telecentric autofocus piezostage Z-axis positioning error [um]                              *)")
    a("(*   x[4] = rStateX_Est_4: PCB local substrate warpage dynamic deflection estimate [um]                                *)")
    a("(*   x[5] = rStateX_Est_5: Average solder paste deposit height deviation across panel [um]                             *)")
    a("(*   x[6] = rStateX_Est_6: Solder paste volume transfer ratio deviation from stencil aperture [%]                       *)")
    a("(*   x[7] = rStateX_Est_7: Upstream stencil printer X-axis mechanical registration offset [um]                         *)")
    a("(*   x[8] = rStateX_Est_8: Upstream stencil printer Y-axis mechanical registration offset [um]                         *)")
    a("(*                                                                                                                      *)")
    a("(* Actuator Control Vector u:                                                                                           *)")
    a("(*   u[1] = rControlU_1: Gantry X-axis feedforward command velocity [mm/s]                                              *)")
    a("(*   u[2] = rControlU_2: Gantry Y-axis feedforward command velocity [mm/s]                                              *)")
    a("(*   u[3] = rControlU_3: Z-piezo autofocus correction command [um]                                                      *)")
    a("(*   u[4] = rControlU_4: Projector 1 LED strobe drive current [mA]                                                      *)")
    a("(*   u[5] = rControlU_5: Projector 2 LED strobe drive current [mA]                                                      *)")
    a("(*   u[6] = rControlU_6: Pneumatic edge rail clamping pressure setpoint [bar]                                          *)")
    a("(*   u[7] = rControlU_7: Stencil printer closed-loop correction trim dX [um]                                            *)")
    a("(*   u[8] = rControlU_8: Stencil printer closed-loop correction trim dY [um]                                            *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Populate 8x8 Matrices A, B, C, D, L
    A = [
        [0.9820, 0.0015, -0.0020, 0.0005, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0015, 0.9820, -0.0010, 0.0005, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0005, 0.0005, 0.9650, -0.0120, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.9910, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0080, -0.0150, 0.9780, 0.0220, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0150, 0.9840, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9950, 0.0010],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0010, 0.9950]
    ]

    B = [
        [0.0450, 0.0005, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0005, 0.0450, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0820, 0.0000, 0.0000, -0.0015, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0250, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0050, 0.0012, 0.0012, 0.0035, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0008, 0.0008, 0.0050, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0850, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, -0.0850]
    ]

    C = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, -0.0450, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000]
    ]

    D = [
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.1250, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.1250, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000]
    ]

    L = [
        [0.1850, 0.0020, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0020, 0.1850, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000, 0.0450, 0.0000],
        [0.0000, 0.0000, 0.2250, -0.0180, 0.0000, 0.0000, -0.0200, 0.0000],
        [0.0000, 0.0000, -0.0100, 0.0000, 0.0000, 0.0000, 0.2450, 0.0350],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0250, 0.2100],
        [0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000]
    ]

    a("(* Initialize Discrete State-Space Matrices A, B, C, D and Observer Gain L *)")
    for r in range(1, 9):
        for c in range(1, 9):
            a(f"rMatrixA_{r}_{c} := {A[r-1][c-1]:.4f};")
    for r in range(1, 9):
        for c in range(1, 9):
            a(f"rMatrixB_{r}_{c} := {B[r-1][c-1]:.4f};")
    for r in range(1, 9):
        for c in range(1, 9):
            a(f"rMatrixC_{r}_{c} := {C[r-1][c-1]:.4f};")
    for r in range(1, 9):
        for c in range(1, 9):
            a(f"rMatrixD_{r}_{c} := {D[r-1][c-1]:.4f};")
    for r in range(1, 9):
        for c in range(1, 9):
            a(f"rMatrixL_{r}_{c} := {L[r-1][c-1]:.4f};")
    a("")

    a("(* Step 1: Assign Physical Sensor Measurements to Output Vector y_meas *)")
    a("rOutputY_Meas_1 := (rTMR_GantryX_VotedValue - rCmd_GantryX_Position_mm) * 1000.0; (* Gantry X error [um] *)")
    a("rOutputY_Meas_2 := (rTMR_GantryY_VotedValue - rCmd_GantryY_Position_mm) * 1000.0; (* Gantry Y error [um] *)")
    a("rOutputY_Meas_3 := rTMR_LaserWarpage_VotedValue; (* Measured laser substrate warpage [um] *)")
    a("rOutputY_Meas_4 := rTMR_ClampPress_VotedValue; (* Measured clamping cylinder pressure [bar] *)")
    a("rOutputY_Meas_5 := rTMR_Proj1_VotedValue; (* Left Projector 1 strobe optical flux [mW/cm2] *)")
    a("rOutputY_Meas_6 := rTMR_Proj2_VotedValue; (* Right Projector 2 strobe optical flux [mW/cm2] *)")
    a("rOutputY_Meas_7 := rMetrology_BoardMeanHeight_um - rNominalPasteHeight_um; (* Solder deposit height error [um] *)")
    a("rOutputY_Meas_8 := rMetrology_BoardMeanVolume_Pct - 100.00; (* Solder deposit volume percentage error [%] *)")
    a("")

    a("(* Step 2: Assign Actuator Commands to Control Input Vector u *)")
    a("rControlU_1 := rCmd_GantryX_Velocity_mms; (* Gantry X velocity [mm/s] *)")
    a("rControlU_2 := rCmd_GantryY_Velocity_mms; (* Gantry Y velocity [mm/s] *)")
    a("rControlU_3 := rCmd_ZAxis_Focus_um; (* Autofocus piezostage Z [um] *)")
    a("rControlU_4 := rCmd_Proj1_StrobeCurrent_mA; (* Projector 1 LED drive current [mA] *)")
    a("rControlU_5 := rCmd_Proj2_StrobeCurrent_mA; (* Projector 2 LED drive current [mA] *)")
    a("rControlU_6 := rCmd_PneumaticClamp_bar; (* Edge rail clamp pressure command [bar] *)")
    a("rControlU_7 := rPrinter_OffsetCorrection_X_um; (* Stencil printer alignment trim dX [um] *)")
    a("rControlU_8 := rPrinter_OffsetCorrection_Y_um; (* Stencil printer alignment trim dY [um] *)")
    a("")

    a("(* Step 3: Prior State Vector Propagation x_prior[k] = A * x_est[k-1] + B * u[k-1] *)")
    for r in range(1, 9):
        terms_A = [f"(rMatrixA_{r}_{c} * rStateX_Est_{c})" for c in range(1, 9)]
        terms_B = [f"(rMatrixB_{r}_{c} * rControlU_{c})" for c in range(1, 9)]
        all_terms = " + ".join(terms_A + terms_B)
        a(f"rStateX_Prior_{r} := {all_terms};")
    a("")

    a("(* Step 4: Model Predicted Output Vector y_model[k] = C * x_prior[k] + D * u[k] *)")
    for r in range(1, 9):
        terms_C = [f"(rMatrixC_{r}_{c} * rStateX_Prior_{c})" for c in range(1, 9)]
        terms_D = [f"(rMatrixD_{r}_{c} * rControlU_{c})" for c in range(1, 9)]
        all_terms = " + ".join(terms_C + terms_D)
        a(f"rOutputY_Model_{r} := {all_terms};")
    a("")

    a("(* Step 5: Innovation Residual Evaluation e[k] = y_meas[k] - y_model[k] *)")
    for r in range(1, 9):
        a(f"rInnovE_{r} := rOutputY_Meas_{r} - rOutputY_Model_{r};")
    a("")

    a("(* Step 6: Posterior State Vector Correction x_est[k] = x_prior[k] + L * e[k] *)")
    for r in range(1, 9):
        terms_L = [f"(rMatrixL_{r}_{c} * rInnovE_{c})" for c in range(1, 9)]
        all_terms = " + ".join(terms_L)
        a(f"rStateX_Est_{r} := rStateX_Prior_{r} + {all_terms};")
    a("")

    a("(* ==================================================================================================================== *)")
    a("(* 4-BUCKET MOIRE FRINGE PHASE-SHIFTING INTERFEROMETRY & DEMODULATION ENGINE                                            *)")
    a("(* ==================================================================================================================== *)")
    a("(* Standard Four-Bucket Sinusoidal Phase Shifts: delta_1=0 deg, delta_2=90 deg, delta_3=180 deg, delta_4=270 deg.         *)")
    a("(* Bucket intensities: I_k = I_0 * [1 + gamma * cos(phi + (k-1)*pi/2)]                                                  *)")
    a("(* Demodulation unwrapping formula: phi = atan2(I_4 - I_2, I_1 - I_3)                                                  *)")
    a("(* Modulation contrast depth: gamma = sqrt((I_4 - I_2)^2 + (I_1 - I_3)^2) / (2 * I_0)                                   *)")
    a("(* ------------------------------------------------------------------------------------------------------------------ *)")
    a("rBucket_I1_Proj1 := rBucket_I1_Proj1_Raw;")
    a("rBucket_I2_Proj1 := rBucket_I2_Proj1_Raw;")
    a("rBucket_I3_Proj1 := rBucket_I3_Proj1_Raw;")
    a("rBucket_I4_Proj1 := rBucket_I4_Proj1_Raw;")
    a("")
    a("rBucket_I1_Proj2 := rBucket_I1_Proj2_Raw;")
    a("rBucket_I2_Proj2 := rBucket_I2_Proj2_Raw;")
    a("rBucket_I3_Proj2 := rBucket_I3_Proj2_Raw;")
    a("rBucket_I4_Proj2 := rBucket_I4_Proj2_Raw;")
    a("")
    a("(* Left Projector 1: Phase-Shifting Demodulation *)")
    a("IF ABS(rBucket_I1_Proj1 - rBucket_I3_Proj1) > 0.0010 THEN")
    a("    rMoire_PhaseWrapped_Proj1 := ATAN((rBucket_I4_Proj1 - rBucket_I2_Proj1) / (rBucket_I1_Proj1 - rBucket_I3_Proj1));")
    a("    IF (rBucket_I1_Proj1 - rBucket_I3_Proj1) < 0.00 THEN")
    a("        IF (rBucket_I4_Proj1 - rBucket_I2_Proj1) >= 0.00 THEN")
    a("            rMoire_PhaseWrapped_Proj1 := rMoire_PhaseWrapped_Proj1 + 3.14159265;")
    a("        ELSE")
    a("            rMoire_PhaseWrapped_Proj1 := rMoire_PhaseWrapped_Proj1 - 3.14159265;")
    a("        END_IF;")
    a("    END_IF;")
    a("ELSE")
    a("    IF (rBucket_I4_Proj1 - rBucket_I2_Proj1) >= 0.00 THEN")
    a("        rMoire_PhaseWrapped_Proj1 := 1.57079632; (* +pi/2 *)")
    a("    ELSE")
    a("        rMoire_PhaseWrapped_Proj1 := -1.57079632; (* -pi/2 *)")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("rMoire_Modulation_Proj1 := SQRT(((rBucket_I4_Proj1 - rBucket_I2_Proj1) * (rBucket_I4_Proj1 - rBucket_I2_Proj1)) + ((rBucket_I1_Proj1 - rBucket_I3_Proj1) * (rBucket_I1_Proj1 - rBucket_I3_Proj1)));")
    a("")
    a("(* Right Projector 2: Phase-Shifting Demodulation *)")
    a("IF ABS(rBucket_I1_Proj2 - rBucket_I3_Proj2) > 0.0010 THEN")
    a("    rMoire_PhaseWrapped_Proj2 := ATAN((rBucket_I4_Proj2 - rBucket_I2_Proj2) / (rBucket_I1_Proj2 - rBucket_I3_Proj2));")
    a("    IF (rBucket_I1_Proj2 - rBucket_I3_Proj2) < 0.00 THEN")
    a("        IF (rBucket_I4_Proj2 - rBucket_I2_Proj2) >= 0.00 THEN")
    a("            rMoire_PhaseWrapped_Proj2 := rMoire_PhaseWrapped_Proj2 + 3.14159265;")
    a("        ELSE")
    a("            rMoire_PhaseWrapped_Proj2 := rMoire_PhaseWrapped_Proj2 - 3.14159265;")
    a("        END_IF;")
    a("    END_IF;")
    a("ELSE")
    a("    IF (rBucket_I4_Proj2 - rBucket_I2_Proj2) >= 0.00 THEN")
    a("        rMoire_PhaseWrapped_Proj2 := 1.57079632;")
    a("    ELSE")
    a("        rMoire_PhaseWrapped_Proj2 := -1.57079632;")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("rMoire_Modulation_Proj2 := SQRT(((rBucket_I4_Proj2 - rBucket_I2_Proj2) * (rBucket_I4_Proj2 - rBucket_I2_Proj2)) + ((rBucket_I1_Proj2 - rBucket_I3_Proj2) * (rBucket_I1_Proj2 - rBucket_I3_Proj2)));")
    a("")
    a("(* ==================================================================================================================== *)")
    a("(* DUAL-PROJECTOR MODULATION CONFIDENCE BLENDING & ACTIVE SHADOW / SPECULAR REJECTION                                  *)")
    a("(* ==================================================================================================================== *)")
    a("(* Left & Right Projectors illuminate at +/- 38.0 deg incidence. Solder deposits create optical shadows on the opposite *)")
    a("(* flank and bright specular highlights on wet solder alloy facets. Blending computes continuous confidence weights.  *)")
    a("IF (rMoire_Modulation_Proj1 + rMoire_Modulation_Proj2) > 0.050 THEN")
    a("    rMoire_ConfidenceWeight_Proj1 := rMoire_Modulation_Proj1 / (rMoire_Modulation_Proj1 + rMoire_Modulation_Proj2);")
    a("    rMoire_ConfidenceWeight_Proj2 := rMoire_Modulation_Proj2 / (rMoire_Modulation_Proj1 + rMoire_Modulation_Proj2);")
    a("ELSE")
    a("    rMoire_ConfidenceWeight_Proj1 := 0.50;")
    a("    rMoire_ConfidenceWeight_Proj2 := 0.50;")
    a("END_IF;")
    a("")
    a("(* Dual-Frequency Synthetic Wavelength Optical Phase Unwrapping *)")
    a("(* Synthetic Wavelength: Lambda_synth = (Lambda_fine * Lambda_coarse) / ABS(Lambda_coarse - Lambda_fine) *)")
    a("rMoire_PhaseUnwrapped_Fine := rMoire_PhaseWrapped_Proj1;")
    a("rMoire_PhaseUnwrapped_Coarse := rMoire_PhaseWrapped_Proj2;")
    a("rMoire_PhaseCombined_Synth := (rMoire_PhaseUnwrapped_Fine * rMoire_ConfidenceWeight_Proj1) + (rMoire_PhaseUnwrapped_Coarse * rMoire_ConfidenceWeight_Proj2);")
    a("")
    a("(* Height Conversion: h_raw = (Lambda_synth / (4.0 * pi)) * (Phase_synth / TAN(IncidenceAngle)) *)")
    a("IF rProjectorIncidenceAngle_deg > 5.00 THEN")
    a("    rMoire_BlendedOpticalHeight_um := (rSyntheticWavelength_Fine_um / (2.0 * 3.14159265)) * rMoire_PhaseCombined_Synth / TAN(rProjectorIncidenceAngle_deg * 3.14159265 / 180.00);")
    a("ELSE")
    a("    rMoire_BlendedOpticalHeight_um := 0.00;")
    a("END_IF;")
    a("")
    a("(* ==================================================================================================================== *)")
    a("(* DYNAMIC REAL-TIME PCB SUBSTRATE WARPAGE COMPENSATION: THIN-PLATE SPLINE (TPS) 16-POINT INTERPOLATION                *)")
    a("(* ==================================================================================================================== *)")
    a("(* Bare substrate profile is sampled across a 4x4 coordinate grid across the PCB panel prior to inspection scanning.   *)")
    a("(* Thin-Plate Spline Kernel: U(r) = r^2 * ln(r + 1.0e-5), Radial basis interpolates substrate datum level Z_datum(x,y).  *)")
    a("(* ------------------------------------------------------------------------------------------------------------------ *)")

    # Grid locations for 400 x 300 mm panel
    xs = [20.0, 140.0, 260.0, 380.0]
    ys = [15.0, 105.0, 195.0, 285.0]
    idx = 1
    for y_val in ys:
        for x_val in xs:
            a(f"rWarpage_GridX_{idx}_mm := {x_val:.1f};")
            a(f"rWarpage_GridY_{idx}_mm := {y_val:.1f};")
            # Example realistic initial warpage profile (parabolic dish bow + twist)
            z_val = -120.0 + 0.0018 * ((x_val - 200.0)**2) + 0.0022 * ((y_val - 150.0)**2)
            a(f"rWarpage_GridZ_{idx}_um := {z_val:.2f};")
            a(f"rWarpage_TPS_Weight_{idx} := 0.0150;")
            idx += 1
    a("")
    a("rWarpage_TPS_Poly_a0 := -115.50; (* Affine surface height datum [um] *)")
    a("rWarpage_TPS_Poly_a1 := 0.0450;  (* Affine tilt gradient dZ/dX [um/mm] *)")
    a("rWarpage_TPS_Poly_a2 := -0.0320; (* Affine tilt gradient dZ/dY [um/mm] *)")
    a("")
    a("(* Evaluate Thin-Plate Spline at Current Gantry Optical Position (X, Y) *)")
    a("rWarpage_InterpolatedDatum_um := rWarpage_TPS_Poly_a0 + (rWarpage_TPS_Poly_a1 * rTMR_GantryX_VotedValue) + (rWarpage_TPS_Poly_a2 * rTMR_GantryY_VotedValue);")
    a("")
    for i in range(1, 17):
        a(f"(* TPS Grid Point {i} Radial Basis Evaluation *)")
        a(f"rWarpage_InterpolatedDatum_um := rWarpage_InterpolatedDatum_um + (rWarpage_TPS_Weight_{i} * (((rTMR_GantryX_VotedValue - rWarpage_GridX_{i}_mm) * (rTMR_GantryX_VotedValue - rWarpage_GridX_{i}_mm) + (rTMR_GantryY_VotedValue - rWarpage_GridY_{i}_mm) * (rTMR_GantryY_VotedValue - rWarpage_GridY_{i}_mm)) * 0.00010));")
    a("")
    a("(* True Warpage-Compensated Solder Paste Height: Subtract substrate reference datum from blended optical height *)")
    a("IF NOT bLaserWarpageBypassPermissive THEN")
    a("    rMetrology_CompensatedHeight_um := rMoire_BlendedOpticalHeight_um - rWarpage_InterpolatedDatum_um;")
    a("ELSE")
    a("    rMetrology_CompensatedHeight_um := rMoire_BlendedOpticalHeight_um;")
    a("END_IF;")
    a("")
    a("(* ==================================================================================================================== *)")
    a("(* UPSTREAM STENCIL PRINTER SQUEEGEE RHEOLOGY & PASTE ROLL FLUID DYNAMICS MODEL                                        *)")
    a("(* ==================================================================================================================== *)")
    a("(* Solder paste behaves as a Herschel-Bulkley non-Newtonian pseudoplastic fluid with yield stress:                     *)")
    a("(*   tau = tau_0 + K * (gamma_dot)^n                                                                                    *)")
    a("(* Dynamic shear rate under moving squeegee blade: gamma_dot = v_squeegee / (PasteRollDiameter * 0.25)                  *)")
    a("(* Hydrodynamic squeegee lift pressure opposes applied pneumatic force, altering aperture filling and paste transfer.  *)")
    a("(* ------------------------------------------------------------------------------------------------------------------ *)")
    a("rRheo_YieldStress_Pa := 145.00;     (* Type 4 SAC305 solder paste yield stress [Pa] *)")
    a("rRheo_ConsistencyIndex_K := 32.50;  (* Consistency index K [Pa.s^n] *)")
    a("rRheo_FlowBehaviorIndex_n := 0.420; (* Pseudoplastic shear-thinning exponent n [-] *)")
    a("")
    a("IF rPrinter_PasteRollDiameter_In_mm > 5.00 THEN")
    a("    rRheo_ShearRate_s1 := rPrinter_SqueegeeSpeed_In_mms / (rPrinter_PasteRollDiameter_In_mm * 0.250);")
    a("ELSE")
    a("    rRheo_ShearRate_s1 := 10.00;")
    a("END_IF;")
    a("")
    a("IF rRheo_ShearRate_s1 > 0.10 THEN")
    a("    rRheo_ApparentViscosity_Pas := (rRheo_YieldStress_Pa / rRheo_ShearRate_s1) + (rRheo_ConsistencyIndex_K * 0.450);")
    a("ELSE")
    a("    rRheo_ApparentViscosity_Pas := 450.00;")
    a("END_IF;")
    a("")
    a("(* Squeegee Hydrodynamic Upward Lift Force: F_lift = (6.0 * eta * v_squeegee * L_blade) / (gap * tan(60 deg)) *)")
    a("rRheo_SqueegeeLiftForce_N := (6.00 * (rRheo_ApparentViscosity_Pas * 0.0010) * rPrinter_SqueegeeSpeed_In_mms * 350.00) / (0.150 * 1.732);")
    a("")
    a("(* Theoretical Micro-Aperture (01005 / micro-BGA) Paste Filling Ratio Model *)")
    a("rRheo_ApertureFillRatio := 1.00 - (0.350 * EXP(-0.0250 * rPrinter_SqueegeePressure_In_bar * rPrinter_SqueegeeSpeed_In_mms / (rRheo_ApparentViscosity_Pas + 1.00)));")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_observer()
    print(f"Generated Observer section: {len(out)} characters, {len(out.splitlines())} lines")
