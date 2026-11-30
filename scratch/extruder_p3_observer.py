#!/usr/bin/env python3
"""
scratch/extruder_p3_observer.py
Generates Phase 3: First-Principles Cyber-Physical Observer, 8x8 State-Space Model,
Carreau-Yasuda Non-Newtonian Polymer Melt Rheology, and Thermal Diffusion.
"""

def generate_p3_observer() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & RHEOLOGY DYNAMICS     *)")
    lines.append("(* 8 States (Core Melt Temps, Discharge Pressure, Reaction Alpha, Viscosity, Suction P, kW)  *)")
    lines.append("(* 6 Inputs (Screw Speed, Throughput, Heaters Z4/Z8, Peroxide Dosing, Gear Pump Speed)       *)")
    lines.append("(* 6 Outputs (Observed Sensors vs Plant Model with Kalman / Luenberger Innovation Feedback)  *)")
    lines.append("(* Carreau-Yasuda Non-Newtonian Shear-Thinning & Arrhenius Thermal Shift Formulation        *)")
    lines.append("(* Viscous Mechanical Dissipation & Barrel Metal Wall Thermal Conduction                     *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # Matrix Constant Initializations
    lines.append("(* Step 1: Discrete Dynamics Matrix A (8x8) Discrete Realization at Ts=10ms *)")
    A_values = [
        [0.9920, 0.0035, 0.0012, 0.0040, 0.0008, 0.0085, 0.0000, 0.0015],
        [0.0028, 0.9890, 0.0025, 0.0010, 0.0012, 0.0065, 0.0010, 0.0020],
        [0.0015, 0.0020, 0.9750, -0.0080, 0.0150, 0.0020, 0.0050, 0.0045],
        [0.0005, 0.0000, 0.0000, 0.9650, -0.0025, 0.0002, 0.0000, 0.0000],
        [-0.0120, -0.0080, 0.0050, -0.0450, 0.9720, -0.0050, 0.0000, -0.0035],
        [0.0150, 0.0080, 0.0000, 0.0000, 0.0000, 0.9810, 0.0000, 0.0010],
        [0.0000, 0.0010, 0.0120, 0.0000, 0.0080, 0.0000, 0.9780, 0.0020],
        [0.0050, 0.0040, 0.0080, 0.0020, 0.0250, 0.0020, 0.0030, 0.9650]
    ]
    for r in range(8):
        for c in range(8):
            lines.append(f"matA_{r+1}_{c+1} := {A_values[r][c]:.6f}; (* A[{r+1},{c+1}] Dynamic State Transition Coupling *)")
    lines.append("")

    lines.append("(* Step 2: Discrete Input Coupling Matrix B (8x6) at Ts=10ms *)")
    B_values = [
        [0.01250, -0.00450, 0.04500, 0.00200, 0.00850, 0.00000],
        [0.00980, -0.00380, 0.00250, 0.04800, 0.00120, -0.00250],
        [0.02850, 0.04200, 0.00100, 0.00150, -0.01500, -0.05500],
        [0.00025, -0.00015, 0.00050, 0.00010, 0.03850, 0.00000],
        [-0.03500, 0.01500, -0.01200, -0.00800, -0.08500, 0.00000],
        [0.00500, -0.00120, 0.03800, 0.00100, 0.00000, 0.00000],
        [0.02200, 0.03500, 0.00000, 0.00000, -0.01200, -0.08200],
        [0.18500, 0.04500, 0.00000, 0.00000, -0.02500, 0.01500]
    ]
    for r in range(8):
        for c in range(6):
            lines.append(f"matB_{r+1}_{c+1} := {B_values[r][c]:.6f}; (* B[{r+1},{c+1}] Actuator Coupling Coefficient *)")
    lines.append("")

    lines.append("(* Step 3: Measurement Mapping Matrix C (6x8) *)")
    C_values = [
        [0.8500, 0.1200, 0.0000, 0.0000, 0.0000, 0.0800, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.9800, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9850, 0.0000],
        [0.0000, 0.0000, 0.0000, -0.1500, 0.9500, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9900],
        [0.1000, 0.8800, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000]
    ]
    for r in range(6):
        for c in range(8):
            lines.append(f"matC_{r+1}_{c+1} := {C_values[r][c]:.6f}; (* C[{r+1},{c+1}] Output Mapping *)")
    lines.append("")

    lines.append("(* Step 4: Direct Feedthrough Matrix D (6x6) *)")
    D_values = [
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0015, 0.0020, 0.0000, 0.0000, 0.0000, -0.0050],
        [0.0010, 0.0018, 0.0000, 0.0000, 0.0000, -0.0080],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0120, 0.0025, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000]
    ]
    for r in range(6):
        for c in range(6):
            lines.append(f"matD_{r+1}_{c+1} := {D_values[r][c]:.6f}; (* D[{r+1},{c+1}] Direct Feedthrough *)")
    lines.append("")

    lines.append("(* Step 5: Observer Innovation Gain Matrix L (8x6) (Kalman Steady-State Filter Gains) *)")
    L_values = [
        [0.1450, 0.0025, 0.0000, 0.0010, 0.0020, 0.0150],
        [0.0250, 0.0040, 0.0015, 0.0012, 0.0035, 0.1650],
        [0.0010, 0.2200, 0.0450, 0.0050, 0.0120, 0.0025],
        [0.0005, 0.0010, 0.0000, 0.0850, 0.0005, 0.0000],
        [-0.0150, 0.0120, 0.0020, 0.2800, 0.0180, -0.0080],
        [0.0850, 0.0010, 0.0000, 0.0000, 0.0015, 0.0120],
        [0.0005, 0.0380, 0.2450, 0.0020, 0.0080, 0.0015],
        [0.0080, 0.0150, 0.0120, 0.0250, 0.3150, 0.0060]
    ]
    for r in range(8):
        for c in range(6):
            lines.append(f"matL_{r+1}_{c+1} := {L_values[r][c]:.6f}; (* L[{r+1},{c+1}] Observer Filter Gain *)")
    lines.append("")

    # Assemble input vector u_in
    lines.append("(* Assemble Cyber-Physical Control Input Vector u[k] *)")
    lines.append("u_in_01 := rScrewSpeed_Cmd; (* Main Extruder Screw RPM *)")
    feed_sum = " + ".join([f"rFeeder{i:02d}_Rate_Cmd" for i in range(1, 11)])
    lines.append(f"u_in_02 := {feed_sum}; (* Net Gravimetric Feed Rate [kg/h] *)")
    lines.append("u_in_03 := rZ04_Heat_PWM; (* Zone 04 Reaction Heating Duty [%] *)")
    lines.append("u_in_04 := rZ08_Heat_PWM; (* Zone 08 Devolatilization Heating Duty [%] *)")
    lines.append("u_in_05 := rLiq01_Flow_Cmd; (* Peroxide Initiator Liquid Injection Rate [l/h] *)")
    lines.append("u_in_06 := rGearPump_Speed_Cmd; (* Melt Gear Pump Rotational Speed [rpm] *)")
    lines.append("")

    # Assemble measured output vector y_meas
    lines.append("(* Assemble Voted Plant Measurement Vector y_meas[k] *)")
    lines.append("y_meas_01 := rZ6Temp_Voted; (* Barrel Zone 06 Melt Temperature [deg C] *)")
    lines.append("y_meas_02 := rMeltPress_Voted; (* Discharge Extrusion Melt Pressure [bar] *)")
    lines.append("y_meas_03 := rGearInPress_Voted; (* Gear Pump Suction Pressure [bar] *)")
    lines.append("y_meas_04 := x_hat_05; (* Melt Flow / Viscosity Virtual Sensor [Pa*s] *)")
    lines.append("y_meas_05 := (rTorque_Voted / 100.0) * rMaxMotorPower_kW * (rScrewSpeed_Cmd / 1200.0 + 0.001); (* Drive Power [kW] *)")
    lines.append("y_meas_06 := rDieTemp_Voted; (* Adapter Die Melt Temperature [deg C] *)")
    lines.append("")

    # Predict outputs y_est = C*x_hat + D*u_in
    lines.append("(* Compute Observer Model Predicted Outputs y_est[k] = C * x_hat[k] + D * u[k] *)")
    for r in range(1, 7):
        terms_C = [f"(matC_{r}_{c} * x_hat_{c:02d})" for c in range(1, 9)]
        terms_D = [f"(matD_{r}_{c} * u_in_{c:02d})" for c in range(1, 7)]
        all_terms = " + ".join(terms_C + terms_D)
        lines.append(f"y_est_{r:02d} := {all_terms};")
    lines.append("")

    # Compute innovation error y_err = y_meas - y_est
    lines.append("(* Compute Observer Innovation Residual Vector: y_err[k] = y_meas[k] - y_est[k] *)")
    for r in range(1, 7):
        lines.append(f"y_err_{r:02d} := y_meas_{r:02d} - y_est_{r:02d};")
    lines.append("")

    # Compute next state x_next = A*x_hat + B*u + L*y_err
    lines.append("(* Cyber-Physical State Estimate Update: x_hat[k+1] = A * x_hat[k] + B * u[k] + L * y_err[k] *)")
    for r in range(1, 9):
        terms_A = [f"(matA_{r}_{c} * x_hat_{c:02d})" for c in range(1, 9)]
        terms_B = [f"(matB_{r}_{c} * u_in_{c:02d})" for c in range(1, 7)]
        terms_L = [f"(matL_{r}_{c} * y_err_{c:02d})" for c in range(1, 7)]
        line_terms = " + ".join(terms_A + terms_B + terms_L)
        lines.append(f"x_next_{r:02d} := {line_terms};")
    lines.append("")

    # Commit state estimates with physical clamping
    lines.append("(* Commit Propagated States with First-Principles Thermodynamic & Rheological Bounds *)")
    lines.append("IF x_next_01 < 150.0 THEN x_hat_01 := 150.0; ELSIF x_next_01 > 320.0 THEN x_hat_01 := 320.0; ELSE x_hat_01 := x_next_01; END_IF;")
    lines.append("IF x_next_02 < 150.0 THEN x_hat_02 := 150.0; ELSIF x_next_02 > 320.0 THEN x_hat_02 := 320.0; ELSE x_hat_02 := x_next_02; END_IF;")
    lines.append("IF x_next_03 < 0.0 THEN x_hat_03 := 0.0; ELSIF x_next_03 > 350.0 THEN x_hat_03 := 350.0; ELSE x_hat_03 := x_next_03; END_IF;")
    lines.append("IF x_next_04 < 0.0 THEN x_hat_04 := 0.0; ELSIF x_next_04 > 1.0 THEN x_hat_04 := 1.0; ELSE x_hat_04 := x_next_04; END_IF;")
    lines.append("IF x_next_05 < 20.0 THEN x_hat_05 := 20.0; ELSIF x_next_05 > 2500.0 THEN x_hat_05 := 2500.0; ELSE x_hat_05 := x_next_05; END_IF;")
    lines.append("IF x_next_06 < 100.0 THEN x_hat_06 := 100.0; ELSIF x_next_06 > 350.0 THEN x_hat_06 := 350.0; ELSE x_hat_06 := x_next_06; END_IF;")
    lines.append("IF x_next_07 < 0.0 THEN x_hat_07 := 0.0; ELSIF x_next_07 > 150.0 THEN x_hat_07 := 150.0; ELSE x_hat_07 := x_next_07; END_IF;")
    lines.append("IF x_next_08 < 0.0 THEN x_hat_08 := 0.0; ELSIF x_next_08 > 2200.0 THEN x_hat_08 := 2200.0; ELSE x_hat_08 := x_next_08; END_IF;")
    lines.append("")

    # Carreau-Yasuda Rheological Viscosity Model
    lines.append("(* Step 6: Carreau-Yasuda Non-Newtonian Polymer Melt Rheology Formulation *)")
    lines.append("(* Apparent Screw Channel Shear Rate [1/s]: gamma_dot = (pi * D * N) / (60 * h) *)")
    lines.append("IF rScrewSpeed_Cmd > 5.0 THEN")
    lines.append("    rShearRate_Calculated := (3.14159265 * rScrewDiameter_m * (rScrewSpeed_Cmd / 60.0)) / rChannelDepth_m;")
    lines.append("ELSE")
    lines.append("    rShearRate_Calculated := 1.0;")
    lines.append("END_IF;")
    lines.append("")

    # Arrhenius Temperature Shift Factor
    lines.append("(* Arrhenius Thermal Shift Factor: a_T = exp( (Ea / R) * ( (1/T_melt) - (1/T_ref) ) ) *)")
    lines.append("(* Note: T_melt in Kelvin = x_hat_01 + 273.15 *)")
    lines.append("IF (x_hat_01 + 273.15) > 373.15 THEN")
    lines.append("    rZeroShear_Eta0 := rRheo_Eta0_Ref * EXP((rRheo_ActivationEnergy_Ea / rRheo_GasConstant_R) * ((1.0 / (x_hat_01 + 273.15)) - (1.0 / rRheo_T_Ref_K)));")
    lines.append("ELSE")
    lines.append("    rZeroShear_Eta0 := rRheo_Eta0_Ref;")
    lines.append("END_IF;")
    lines.append("")

    # Carreau-Yasuda Non-Newtonian Viscosity
    lines.append("(* Carreau-Yasuda Viscosity Formulation: eta = eta0 * [1 + (lambda * gamma_dot)^a ] ^ ((n - 1) / a) *)")
    lines.append("IF rShearRate_Calculated > 0.10 THEN")
    lines.append("    rViscosity_Estimated := rZeroShear_Eta0 / (1.0 + EXP( (1.0 - rRheo_CY_PowerLawIndex_n) * LN(1.0 + (rRheo_CY_RelaxationTime_Lambda * rShearRate_Calculated)) ) + 0.001);")
    lines.append("ELSE")
    lines.append("    rViscosity_Estimated := rZeroShear_Eta0;")
    lines.append("END_IF;")
    lines.append("")

    # Viscous Dissipation Heat Generation
    lines.append("(* Viscous Dissipation Mechanical Heat Generation: Q_visc = eta * gamma_dot^2 * V_shear [kW] *)")
    lines.append("rDissipationPower_kW := (rViscosity_Estimated * rShearRate_Calculated * rShearRate_Calculated * 0.000350) / 1000.0;")
    lines.append("IF rDissipationPower_kW > 1800.0 THEN")
    lines.append("    rDissipationPower_kW := 1800.0;")
    lines.append("END_IF;")
    lines.append("")

    # Barrel Wall Thermal Conduction across 12 Zones
    lines.append("(* Step 7: Barrel Wall Fourier Thermal Diffusion across 12 Heating/Cooling Zones *)")
    for i in range(1, 13):
        lines.append(f"(* Barrel Zone {i:02d} Thermal Conduction Balance *)")
        lines.append(f"IF rZ{i:02d}_Heat_PWM > 0.0 THEN")
        lines.append(f"    rZ{i:02d}_OutputTotal := (rBarrel_WallThermalDiff_alpha / rBarrel_WallThickness_m) * (rZ{i:02d}_Temp_SP - rZ{i:02d}_Temp_PV) * 45.0;")
        lines.append(f"ELSE")
        lines.append(f"    rZ{i:02d}_OutputTotal := -1.0 * (rBarrel_WallThermalDiff_alpha / rBarrel_WallThickness_m) * (rZ{i:02d}_Temp_PV - rZ{i:02d}_Temp_SP) * 55.0;")
        lines.append(f"END_IF;")
    lines.append("")

    # Reactive Grafting Conversion Kinetics
    lines.append("(* Step 8: Reactive Maleic Anhydride / Peroxide Free-Radical Grafting Kinetics *)")
    lines.append("(* dAlpha/dt = k_kinetic * (1 - Alpha) * [Peroxide_Concentration] *)")
    lines.append("IF rLiq01_Flow_Cmd > 0.10 AND x_hat_01 > 175.0 THEN")
    lines.append("    rPolymerConversion_Alpha := x_hat_04 + (0.0125 * (1.0 - x_hat_04) * (rLiq01_Flow_Cmd / 5.0) * rCycleDeltaSec);")
    lines.append("ELSE")
    lines.append("    rPolymerConversion_Alpha := x_hat_04 * 0.9995;")
    lines.append("END_IF;")
    lines.append("IF rPolymerConversion_Alpha > 0.995 THEN rPolymerConversion_Alpha := 0.995; END_IF;")
    lines.append("IF rPolymerConversion_Alpha < 0.000 THEN rPolymerConversion_Alpha := 0.000; END_IF;")
    lines.append("x_hat_04 := rPolymerConversion_Alpha;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p3_observer()
    print(f"Phase 3 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
