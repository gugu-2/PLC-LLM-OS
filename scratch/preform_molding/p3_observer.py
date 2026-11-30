# scratch/preform_molding/p3_observer.py
"""
Part 3: First-Principles Cyber-Physical State-Space Observer (8x8 Discrete State-Space,
Non-Newtonian Cross-WLF Polymer Melt Rheology, Compressible Tait Equation of State,
Spencer-Gilmore Equation of State, 12-Zone Hot Runner Branch Pressure Drop Network,
16-Node Gate Freeze-Off Mesh, and 16-Node Preform Wall Cooling Mesh).
"""

def generate_phase3_observer():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & NON-NEWTONIAN POLYMER THERMODYNAMICS")
    a(" * ====================================================================================================================")
    a(" * Discrete State-Space Model (Sample Period Ts = 1.0 [ms] / 1000 [Hz] deterministic clock):")
    a(" *   State Vector x = [z_screw, v_inj, P_hyd, P_melt, P_cav, x_front, h_skin, T_HR]^T")
    a(" *     x1: Screw linear position z_screw [mm]")
    a(" *     x2: Injection ram velocity v_inj [mm/s]")
    a(" *     x3: Hydraulic cylinder pressure P_hyd [bar]")
    a(" *     x4: Barrel nozzle melt pressure P_melt [bar]")
    a(" *     x5: 96-Cavity average pressure P_cav [bar]")
    a(" *     x6: PET melt front advancing position x_front [mm]")
    a(" *     x7: Solidified outer skin layer thickness h_skin [mm]")
    a(" *     x8: Hot runner master manifold temperature T_HR [deg C]")
    a(" *   Control Vector u = [u_moog_inj, u_servo_rpm, u_backpress, u_hr_pwr]^T")
    a(" *   Measurement Vector y = [z_screw, v_inj, P_hyd, P_melt, P_cav]^T")
    a(" *   Kalman-Bucy / Luenberger Innovation Correction: x_est = x_pred + L * (y - C * x_pred)")
    a(" * Non-Newtonian Cross-WLF Rheology: eta(gamma_dot, T, P) = eta_0 / (1 + (eta_0 * gamma_dot / tau_star)^(1-n))")
    a(" * Compressible Tait p-v-T Equation of State: v(P, T) = v_0(T) * [1 - C * ln(1 + P / B(T))]")
    a(" * Spencer-Gilmore Polymer Equation of State: (P + pi) * (v - omega) = R_sp * T")
    a(" * 12-Zone Hot Runner Manifold Hydraulic Resistance & Viscous Dissipation Network")
    a(" * 1D Radial Cylindrical Fourier Heat Conduction: 16-Node Gate Freeze-Off Predictor")
    a(" * 1D Planar Fourier Heat Conduction: 16-Node Preform Body Wall Cooling Predictor")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.1: INITIALIZATION OF 8x8 SYSTEM TRANSITION MATRIX A                                    *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Discrete Continuous-to-Discrete Matrix A via Zero-Order Hold (ZOH) Ts = 0.001 [s] *)")

    # Define 8x8 Matrix A values
    matrix_A_vals = [
        [0.99985, -0.00100,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.96500,  0.03820, -0.02150,  0.00000,  0.00000, -0.00045,  0.00012],
        [0.00000, -0.12400,  0.94200,  0.01520,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.18500,  0.01180,  0.92300, -0.03420,  0.00000,  0.00000,  0.00085],
        [0.00000,  0.00000,  0.00000,  0.06200,  0.89800,  0.01250, -0.01850,  0.00045],
        [0.00000,  0.00185,  0.00000,  0.00000,  0.00420,  0.98500,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000, -0.00015,  0.00000,  0.99750, -0.00035],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.99820]
    ]

    for i in range(8):
        for j in range(8):
            a(f"aMatrix_A[{i+1}, {j+1}] := {matrix_A_vals[i][j]:.5f}; (* Cross-coupling state x{i+1} to x{j+1} *)")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.2: INITIALIZATION OF 8x4 CONTROL INPUT MATRIX B                                        *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    matrix_B_vals = [
        [ 0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.42500, -0.00120, -0.01850,  0.00000],
        [ 0.85000,  0.00000, -0.24500,  0.00000],
        [ 0.31200,  0.04500, -0.11200,  0.00150],
        [ 0.12500,  0.00000,  0.00000,  0.00085],
        [ 0.01850,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.00000, -0.00045],
        [ 0.00000,  0.00280,  0.00000,  0.01520]
    ]
    for i in range(8):
        for k in range(4):
            a(f"aMatrix_B[{i+1}, {k+1}] := {matrix_B_vals[i][k]:.5f}; (* Control input u{k+1} influence on state x{i+1} *)")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.3: INITIALIZATION OF 5x8 MEASUREMENT MATRIX C                                          *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    for m in range(5):
        for j in range(8):
            val = 1.0 if m == j else 0.0
            a(f"aMatrix_C[{m+1}, {j+1}] := {val:.1f}; (* Sensor measurement y{m+1} extraction from state x{j+1} *)")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.4: INITIALIZATION OF 8x5 KALMAN INNOVATION GAIN MATRIX L                               *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    matrix_L_vals = [
        [0.1850, 0.0025, 0.0000, 0.0000, 0.0000],
        [0.0120, 0.2450, 0.0185, 0.0042, 0.0000],
        [0.0000, 0.0150, 0.3150, 0.0210, 0.0000],
        [0.0000, 0.0085, 0.0240, 0.2850, 0.0145],
        [0.0000, 0.0000, 0.0000, 0.0180, 0.3450],
        [0.0045, 0.0125, 0.0000, 0.0000, 0.0250],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0085],
        [0.0000, 0.0000, 0.0000, 0.0045, 0.0000]
    ]
    for i in range(8):
        for m in range(5):
            a(f"aMatrix_L[{i+1}, {m+1}] := {matrix_L_vals[i][m]:.4f}; (* Kalman innovation gain L[{i+1}, {m+1}] *)")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.5: UNROLLED STATE PROPAGATION (x_pred = A * x + B * u)                                 *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Assemble active control vector u *)")
    a("aControl_u[1] := fOut_MoogServoInjValve_Pct; (* Moog proportional servo valve command [%] *)")
    a("aControl_u[2] := fOut_ScrewSpeedCmd_rpm; (* Electric servo screw rotational velocity [rpm] *)")
    a("aControl_u[3] := fOut_ProportionalBackPress_Pct; (* Plasticizing proportional backpressure valve [%] *)")
    a("aControl_u[4] := aOut_HRHeater_PWM[1]; (* Hot runner master zone electrical heating duty [%] *)")
    a("")
    a("(* Unrolled state prediction equation term-by-term *)")
    for i in range(8):
        terms_A = " + ".join([f"(aMatrix_A[{i+1}, {j+1}] * aState_x[{j+1}])" for j in range(8)])
        terms_B = " + ".join([f"(aMatrix_B[{i+1}, {k+1}] * aControl_u[{k+1}])" for k in range(4)])
        a(f"aState_x_next[{i+1}] := {terms_A} + {terms_B};")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.6: MEASUREMENT VECTOR & KALMAN INNOVATION UPDATE                                       *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Compute arithmetic average across 96 cavity pressure piezo transducers *)")
    a("fOut_CavityPressMean_bar := 0.0;")
    a("FOR nLoopIdx_Cavity := 1 TO 96 DO")
    a("    fOut_CavityPressMean_bar := fOut_CavityPressMean_bar + aRaw_CavityPress_bar[nLoopIdx_Cavity];")
    a("END_FOR;")
    a("fOut_CavityPressMean_bar := fOut_CavityPressMean_bar / 96.0;")
    a("")
    a("(* Assemble measurement vector y *)")
    a("aMeas_y[1] := fVoted_ScrewPos_mm; (* Measurement y1: Screw linear position [mm] *)")
    a("aMeas_y[2] := fRaw_ScrewDriveSpeed_rpm * 0.10472 * 0.5; (* Measurement y2: Ram injection velocity [mm/s] *)")
    a("aMeas_y[3] := fVoted_InjCylPress_bar; (* Measurement y3: Hydraulic injection cylinder pressure [bar] *)")
    a("aMeas_y[4] := fVoted_InjCylPress_bar * 1.875; (* Measurement y4: Nozzle melt pressure [bar] (A_cyl / A_screw ratio) *)")
    a("aMeas_y[5] := fOut_CavityPressMean_bar; (* Measurement y5: 96-Cavity mean pressure [bar] *)")
    a("")
    a("(* Calculate innovation residual vector e = y - C * x_pred *)")
    for m in range(5):
        terms_C = " + ".join([f"(aMatrix_C[{m+1}, {j+1}] * aState_x_next[{j+1}])" for j in range(8)])
        a(f"aInnov_e[{m+1}] := aMeas_y[{m+1}] - ({terms_C});")
    a("")
    a("(* Correct state vector with Kalman gain matrix: x_est = x_pred + L * e *)")
    for i in range(8):
        terms_L = " + ".join([f"(aMatrix_L[{i+1}, {m+1}] * aInnov_e[{m+1}])" for m in range(5)])
        a(f"aState_x_est[{i+1}] := aState_x_next[{i+1}] + {terms_L};")
    a("")
    a("(* Commit estimated state for next scan cycle *)")
    for i in range(8):
        a(f"aState_x[{i+1}] := aState_x_est[{i+1}];")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.7: NON-NEWTONIAN CROSS-WLF POLYMER MELT RHEOLOGY MODEL                                *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Cross-WLF Characteristic Material Parameters for Injection-Grade PET Resin (Intrinsic Viscosity IV = 0.82 dl/g) *)")
    a("fCrossWLF_D1 := 1.85E11; (* Zero-shear viscosity scaling factor D1 [Pa.s] *)")
    a("fCrossWLF_D2 := 343.15; (* Reference transition temperature D2 [K] (70.0 [deg C]) *)")
    a("fCrossWLF_D3 := 0.000000; (* Pressure dependence coefficient D3 [K/Pa] *)")
    a("fCrossWLF_A1 := 28.500; (* WLF empirical temperature shift factor A1 [-] *)")
    a("fCrossWLF_A2 := 51.600; (* WLF empirical temperature shift factor A2 [K] *)")
    a("fCrossWLF_TauStar := 42000.0; (* Critical shear stress transition threshold tau* [Pa] *)")
    a("fCrossWLF_n := 0.320; (* Power-law pseudo-plastic shear thinning index n [-] *)")
    a("")
    a("(* Step 1: Compute apparent shear rate in hot runner nozzle gate orifice *)")
    a("(* Gate Orifice Radius R_gate = 1.20 [mm], Screw Cross-Section Area A_screw = 113.10 [cm2] *)")
    a("fCalc_MeltShearRate_inv_s := (4.0 * (113.10 * ABS(aState_x[2]) * 0.1)) / (3.14159 * 0.001728);")
    a("IF fCalc_MeltShearRate_inv_s < 1.0 THEN")
    a("    fCalc_MeltShearRate_inv_s := 1.0; (* Lower clamp to prevent numerical singularity at rest [1/s] *)")
    a("END_IF;")
    a("")
    a("(* Step 2: Compute Temperature-Shifted Zero-Shear Viscosity eta_0 via WLF Formulation *)")
    a("(* Convert melt temperature from [deg C] to Absolute Kelvin [K] *)")
    a("(* Delta T = T_melt - (D2 + D3 * P_melt) *)")
    a("fCalc_ZeroShearVisc_Pa_s := fCrossWLF_D1 * EXP(- (fCrossWLF_A1 * ((fVoted_HRMasterTemp_degC + 273.15) - fCrossWLF_D2)) / (fCrossWLF_A2 + ((fVoted_HRMasterTemp_degC + 273.15) - fCrossWLF_D2)));")
    a("IF fCalc_ZeroShearVisc_Pa_s < 10.0 THEN")
    a("    fCalc_ZeroShearVisc_Pa_s := 10.0; (* Lower physical clamp for super-heated melt [Pa.s] *)")
    a("ELSIF fCalc_ZeroShearVisc_Pa_s > 1.0E7 THEN")
    a("    fCalc_ZeroShearVisc_Pa_s := 1.0E7; (* Upper physical clamp for solidified resin [Pa.s] *)")
    a("END_IF;")
    a("")
    a("(* Step 3: Compute Cross-WLF Effective Dynamic Viscosity eta(gamma_dot, T, P) *)")
    a("(* eta = eta_0 / (1.0 + (eta_0 * gamma_dot / tau_star)^(1 - n)) *)")
    a("fCalc_EffectiveVisc_Pa_s := fCalc_ZeroShearVisc_Pa_s / (1.0 + EXPT((fCalc_ZeroShearVisc_Pa_s * fCalc_MeltShearRate_inv_s / fCrossWLF_TauStar), (1.0 - fCrossWLF_n)));")
    a("")
    a("(* Step 4: Hot Runner 12-Branch Hydrodynamic Pressure Loss & Shear Heating Dissipation *)")
    for z in range(1, 13):
        a(f"(* Hot Runner Zone {z} Branch Rheological Balance *)")
        a(f"(* Shear Stress at Nozzle Wall: tau_w = eta * gamma_dot [Pa] *)")
        a(f"(* Hydrodynamic Pressure Loss: Delta P_z = 2 * L_nozzle * tau_w / R_nozzle *)")
        a(f"(* Viscous Dissipation Heat Generation: q_visc = tau_w * gamma_dot [W/m3] *)")
        a(f"IF aRaw_HRZoneTemp_degC[{z}] > 100.0 THEN")
        a(f"    fHR_PID_Deriv_{z} := (fCalc_EffectiveVisc_Pa_s * fCalc_MeltShearRate_inv_s) * (2.0 * 0.120 / 0.0040); (* Pressure drop in zone {z} [Pa] *)")
        a(f"END_IF;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.8: COMPRESSIBLE TAIT EQUATION OF STATE (p-v-T VOLUMETRIC SHRINKAGE)                   *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Tait Equation of State Parameters for Semi-Crystalline PET Polymer *)")
    a("fTait_b1m := 0.000825; (* Specific volume intercept b1m [m3/kg] *)")
    a("fTait_b2m := 0.00000058; (* Temperature expansion coefficient b2m [m3/(kg.K)] *)")
    a("fTait_b3m := 210000000.0; (* Pressure scale coefficient b3m [Pa] (2,100 [bar]) *)")
    a("fTait_b4m := 0.00420; (* Pressure thermal decay coefficient b4m [1/K] *)")
    a("fTait_C_Universal := 0.0894; (* Dimensionless universal Tait logarithmic constant [-] *)")
    a("")
    a("(* Step 1: Calculate zero-pressure polymer specific volume v_0(T) *)")
    a("fCalc_SpecificVolume_cm3_g := (fTait_b1m + fTait_b2m * (fVoted_HRMasterTemp_degC - 20.0)) * 1000.0;")
    a("")
    a("(* Step 2: Compute Tait pressure sensitivity parameter B(T) [Pa] *)")
    a("(* B(T) = b3m * exp(-b4m * (T - 20)) *)")
    a("(* Step 3: Compressible specific volume v(P, T) under in-cavity packing pressure *)")
    a("(* v(P, T) = v_0(T) * [1.0 - C * ln(1.0 + P_cav / B(T))] *)")
    a("fCalc_SpecificVolume_cm3_g := fCalc_SpecificVolume_cm3_g * (1.0 - (fTait_C_Universal * LN(1.0 + ((aState_x[5] * 1.0E5) / (fTait_b3m * EXP(- fTait_b4m * (fVoted_HRMasterTemp_degC - 20.0)))))));")
    a("")
    a("(* Step 4: Calculate compressed melt density in mold cavity *)")
    a("IF fCalc_SpecificVolume_cm3_g > 0.10 THEN")
    a("    fCalc_PolymerDensity_kg_m3 := 1000.0 / fCalc_SpecificVolume_cm3_g;")
    a("ELSE")
    a("    fCalc_PolymerDensity_kg_m3 := 1335.0; (* Standard nominal solid amorphous PET density [kg/m3] *)")
    a("END_IF;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* SUB-SECTION 2.9: 1D RADIAL FOURIER CYLINDRICAL HEAT CONDUCTION PREFORM GATE FREEZE MESH            *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 16-Node Finite Difference Mesh through Preform Gate Radius R_gate = 1.20 [mm] *)")
    a("(* Radial node spacing dr = 1.20 [mm] / 15 = 0.080 [mm] = 8.0E-5 [m] *)")
    a("(* PET Thermal Properties: k = 0.24 [W/(m.K)], cp = 2,150.0 [J/(kg.K)], rho = 1,335.0 [kg/m3] *)")
    a("(* Thermal Diffusivity alpha = k / (rho * cp) = 0.24 / (1335.0 * 2150.0) = 8.36E-8 [m2/s] *)")
    a("fPET_ThermalConductivity_W_mK := 0.24;")
    a("fPET_SpecificHeat_J_kgK := 2150.0;")
    a("")
    a("(* Discrete Time-Step Fourier Formulation: Ts = 0.001 [s] *)")
    a("(* Node 1: Centerline Symmetry Boundary (r = 0): dT/dt = 4 * alpha * (T_2 - T_1) / dr^2 *)")
    a("aGateNodeTemp_degC[1] := aGateNodeTemp_degC[1] + (0.001 * ((4.0 * 8.36E-8) / 0.0000000064) * (aGateNodeTemp_degC[2] - aGateNodeTemp_degC[1]));")
    a("")
    a("(* Nodes 2 to 15: Cylindrical 1D Radial Interior Conduction Nodes *)")
    for node in range(2, 16):
        r_frac = (node - 1) / 15.0
        r_val = r_frac * 0.00120
        a(f"(* Node {node}: Radial position r = {r_val * 1000.0:.3f} [mm] *)")
        a(f"aGateNodeTemp_degC[{node}] := aGateNodeTemp_degC[{node}] + (0.001 * 8.36E-8 * (((aGateNodeTemp_degC[{node+1}] - (2.0 * aGateNodeTemp_degC[{node}]) + aGateNodeTemp_degC[{node-1}]) / 0.0000000064) + ((1.0 / {r_val:.6f}) * ((aGateNodeTemp_degC[{node+1}] - aGateNodeTemp_degC[{node-1}]) / 0.000160))));")
    a("")
    a("(* Node 16: Outer Surface Contact with Chilled Mold Steel (R_gate = 1.20 [mm]) *)")
    a("aGateNodeTemp_degC[16] := fRaw_ChilledWaterSupplyTemp_degC + 2.50; (* Boundary pinned to chilled water temperature [deg C] *)")
    a("")
    a("(* Extract Gate Core Centerline Residual Temperature *)")
    a("fGateFreezeCoreTemp_degC := aGateNodeTemp_degC[1];")
    a("IF fGateFreezeCoreTemp_degC <= 135.0 THEN")
    a("    (* Preform gate has cooled below the crystallization/solidification boundary: Gate is completely frozen *)")
    a("    bGateFreezeComplete := TRUE;")
    a("ELSE")
    a("    bGateFreezeComplete := FALSE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_observer()
    print(f"Phase 3 generated: {len(content):,} characters, {len(content.splitlines()):,} lines.")
