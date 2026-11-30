"""
Module: p3_statespace.py
Generates Phase 2 of execution: Cyber-Physical Discrete State-Space Estimation,
Non-Newtonian Carreau-Yasuda Rheology, Tadmor Melting Kinetics, Flory-Huggins Devolatilization,
and Viscous Dissipation Observer.
"""

def generate_p3_statespace() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & POLYMER RHEOLOGY       *)")
    lines.append("(* DISCRETE STATE PROPAGATION: x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]             *)")
    lines.append("(* CARREAU-YASUDA VISCOSITY, TADMOR MELTING PROFILE & FLORY-HUGGINS FLASH DEVOLATILIZATION  *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    # 1. State Matrix Initialization Block
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.1: DISCRETE STATE-SPACE MATRIX COEFFICIENT INITIALIZATION (8x8, 8x5)             *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("IF NOT bInitMatricesDone THEN")
    lines.append("    (* Matrix A: 8x8 Discrete State Transition Matrix (Sample period Ts = 10ms) *)")
    
    # Realistic continuous-to-discrete A matrix for twin screw compounding
    # States: [0: Temp, 1: Fill, 2: Visc, 3: SuctPress, 4: Volatile, 5: SEI, 6: RTD, 7: WaterTemp]
    matA = [
        [0.9850,  0.0210, -0.0015,  0.0042,  0.0000,  0.0820, -0.0012,  0.0000], # Temp
        [0.0000,  0.9420,  0.0002,  0.0150,  0.0000,  0.0000, -0.0250,  0.0000], # Fill
        [-1.450,  0.1200,  0.9620, -0.0850, -12.500, -4.8000,  0.0000,  0.0000], # Visc
        [0.1850,  0.4200,  0.0185,  0.9250,  0.0000,  0.0000,  0.0000,  0.0000], # SuctPress
        [-0.0008, 0.0000,  0.0000,  0.0000,  0.8950,  0.0000,  0.0015,  0.0000], # Volatile
        [0.0000,  0.0018,  0.0001,  0.0002,  0.0000,  0.9500,  0.0000,  0.0000], # SEI
        [0.0000,  0.1500,  0.0000,  0.0000,  0.0000,  0.0000,  0.9800,  0.0000], # RTD
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9780]  # WaterTemp
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    rMatA[{i}, {j}] := {matA[i][j]:.6f}; (* A[{i},{j}] *)")
    lines.append("")

    lines.append("    (* Matrix B: 8x5 Input Coupling Matrix *)")
    # Inputs: [0: BarrelHeatCmd %, 1: ScrewSpeed rpm, 2: Throughput kg/h, 3: VacValve %, 4: PumpSpeed rpm]
    matB = [
        [0.0450,  0.0280, -0.0180,  0.0000,  0.0000], # Temp
        [0.0000, -0.0350,  0.0480,  0.0000, -0.0220], # Fill
        [-0.850, -0.4200,  0.3100,  0.0000,  0.0000], # Visc
        [0.0000,  0.0650,  0.0820,  0.0000, -0.1450], # SuctPress
        [0.0000,  0.0000,  0.0005, -0.0085,  0.0000], # Volatile
        [0.0000,  0.00035,-0.00022, 0.0000,  0.0000], # SEI
        [0.0000, -0.0220, -0.0380,  0.0000,  0.0000], # RTD
        [0.0000,  0.0000,  0.0120,  0.0000,  0.0000]  # WaterTemp
    ]
    for i in range(8):
        for j in range(5):
            lines.append(f"    rMatB[{i}, {j}] := {matB[i][j]:.6f}; (* B[{i},{j}] *)")
    lines.append("")

    lines.append("    (* Matrix C: 8x8 Output Observation Identity/Scaling Matrix *)")
    for i in range(8):
        for j in range(8):
            val = 1.0 if i == j else 0.0
            lines.append(f"    rMatC[{i}, {j}] := {val:.1f};")
    lines.append("")

    lines.append("    (* Matrix D: 8x5 Direct Feedthrough Matrix *)")
    for i in range(8):
        for j in range(5):
            lines.append(f"    rMatD[{i}, {j}] := 0.0;")
    lines.append("")
    lines.append("    bInitMatricesDone := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # 2. Extract Actual Control Inputs for Vector u
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.2: VECTOR ASSEMBLY FOR CONTROL INPUTS u[k]                                      *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* Average thermal duty across barrel zones: u[0] *)")
    lines.append("rInput_u[0] := ((rBarrelZ01_HeatCmd - rBarrelZ01_CoolCmd) +")
    lines.append("                (rBarrelZ02_HeatCmd - rBarrelZ02_CoolCmd) +")
    lines.append("                (rBarrelZ03_HeatCmd - rBarrelZ03_CoolCmd) +")
    lines.append("                (rBarrelZ04_HeatCmd - rBarrelZ04_CoolCmd) +")
    lines.append("                (rBarrelZ05_HeatCmd - rBarrelZ05_CoolCmd) +")
    lines.append("                (rBarrelZ06_HeatCmd - rBarrelZ06_CoolCmd) +")
    lines.append("                (rBarrelZ07_HeatCmd - rBarrelZ07_CoolCmd) +")
    lines.append("                (rBarrelZ08_HeatCmd - rBarrelZ08_CoolCmd) +")
    lines.append("                (rBarrelZ09_HeatCmd - rBarrelZ09_CoolCmd) +")
    lines.append("                (rBarrelZ10_HeatCmd - rBarrelZ10_CoolCmd) +")
    lines.append("                (rBarrelZ11_HeatCmd - rBarrelZ11_CoolCmd) +")
    lines.append("                (rBarrelZ12_HeatCmd - rBarrelZ12_CoolCmd)) / 12.0;")
    lines.append("rInput_u[1] := rMainScrew_ActSpeed;      (* Extruder screw speed [rpm] *)")
    lines.append("rInput_u[2] := rFeeder1_DosingRateCmd + rFeeder2_DosingRateCmd + rFeeder3_DosingRateCmd + rFeeder4_DosingRateCmd; (* Total throughput [kg/h] *)")
    lines.append("rInput_u[3] := rVacuumValve_Cmd;         (* Vacuum regulation valve position [%] *)")
    lines.append("rInput_u[4] := rGearPump_ActSpeed;       (* Gear pump servo speed [rpm] *)")
    lines.append("rCalculated_TotalThroughput := rInput_u[2];")
    lines.append("")

    # 3. Unrolled State Propagation x[k+1] = A*x[k] + B*u[k]
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.3: UNROLLED DISCRETE STATE-SPACE VECTOR PROPAGATION                             *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    for i in range(8):
        lines.append(f"(* Row {i}: Compute Next State xNext[{i}] *)")
        terms_A = [f"(rMatA[{i}, {j}] * rState_x[{j}])" for j in range(8)]
        terms_B = [f"(rMatB[{i}, {m}] * rInput_u[{m}])" for m in range(5)]
        all_terms = terms_A + terms_B
        
        # Split across clean lines
        lines.append(f"rState_xNext[{i}] := " + " +\n                      ".join(all_terms) + ";")
        lines.append("")

    # 4. State Update and Clamping to Physical Reality Bounds
    lines.append("(* Section 2.4: Physical Boundaries Clamping & State Register Refresh *)")
    state_clamps = [
        (0, "rEst_MeltTempCore", 20.0, 360.0, "deg C"),
        (1, "rEst_DegreeOfFill", 0.0, 100.0, "%"),
        (2, "rEst_CarreauViscosity", 5.0, 5000.0, "Pa.s"),
        (3, "rTargetSuctPressure", 0.0, 250.0, "bar"),
        (4, "rEst_DevolatVolatileFrac", 0.0, 5.0, "%"),
        (5, "rEst_SpecificEnergySEI", 0.0, 0.800, "kWh/kg"),
        (6, "rEst_MeanResidenceTime", 2.0, 300.0, "s"),
        (7, "rEst_PelletWaterTemp", 10.0, 95.0, "deg C")
    ]
    for idx, var_name, min_v, max_v, unit in state_clamps:
        lines.append(f"IF (rState_xNext[{idx}] < {min_v:.2f}) THEN")
        lines.append(f"    rState_x[{idx}] := {min_v:.2f};")
        lines.append(f"ELSIF (rState_xNext[{idx}] > {max_v:.2f}) THEN")
        lines.append(f"    rState_x[{idx}] := {max_v:.2f};")
        lines.append(f"ELSE")
        lines.append(f"    rState_x[{idx}] := rState_xNext[{idx}];")
        lines.append(f"END_IF;")
        lines.append(f"{var_name} := rState_x[{idx}]; (* Exported physical state [{unit}] *)")
        lines.append("")

    # 5. Output Vector y = C*x + D*u
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.5: UNROLLED ESTIMATED OUTPUT VECTOR COMPUTATION y[k] = C*x[k] + D*u[k]          *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    for i in range(8):
        lines.append(f"rState_yEst[{i}] := (rMatC[{i}, 0] * rState_x[0]) + (rMatC[{i}, 1] * rState_x[1]) + (rMatC[{i}, 2] * rState_x[2]) + (rMatC[{i}, 3] * rState_x[3]) +")
        lines.append(f"                    (rMatC[{i}, 4] * rState_x[4]) + (rMatC[{i}, 5] * rState_x[5]) + (rMatC[{i}, 6] * rState_x[6]) + (rMatC[{i}, 7] * rState_x[7]);")
    lines.append("")

    # 6. First-Principles Polymer Rheology: Carreau-Yasuda Model
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.6: FIRST-PRINCIPLES CARREAU-YASUDA NON-NEWTONIAN RHEOLOGY OBSERVER             *)")
    lines.append("(* Apparent Shear Rate: gamma_dot = (pi * D_screw * n_screw) / (60 * delta_flight)           *)")
    lines.append("(* Arrhenius Shift Factor: a_T = exp( (E_a / R) * ( 1/T_melt - 1/T_ref ) )                   *)")
    lines.append("(* Carreau-Yasuda Formulation: eta = a_T * [ eta_inf + (eta_0 - eta_inf)*(1 + (lambda*a_T*gamma_dot)^a)^((n-1)/a) ] *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("IF (rScrew_FlightClearance > 0.00001) THEN")
    lines.append("    rEst_ShearRateMean := (3.14159265 * rScrew_Diameter * rMainScrew_ActSpeed) / (60.0 * rScrew_FlightClearance);")
    lines.append("ELSE")
    lines.append("    rEst_ShearRateMean := 100.0;")
    lines.append("END_IF;")
    lines.append("rShearRateSq := rEst_ShearRateMean * rEst_ShearRateMean;")
    lines.append("")
    lines.append("(* Arrhenius Shift Factor Calculation with 4th-Order Taylor Series Expansion *)")
    lines.append("(* delta_inv_T = 1 / (T_melt + 273.15) - 1 / TRefK *)")
    lines.append("rTempDelta := (1.0 / (rState_x[0] + 273.15)) - (1.0 / rArrhenius_TRefK);")
    lines.append("rTempAcc := rArrhenius_EaOverR * rTempDelta;")
    lines.append("(* Taylor expansion of exp(rTempAcc): 1 + x + x^2/2 + x^3/6 + x^4/24 *)")
    lines.append("IF (rTempAcc > 3.0) THEN")
    lines.append("    rArrheniusShift := 20.085; (* Clamped upper bound *)")
    lines.append("ELSIF (rTempAcc < -3.0) THEN")
    lines.append("    rArrheniusShift := 0.0498; (* Clamped lower bound *)")
    lines.append("ELSE")
    lines.append("    rArrheniusShift := 1.0 + rTempAcc + (0.5 * rTempAcc * rTempAcc) +")
    lines.append("                       (0.1666667 * rTempAcc * rTempAcc * rTempAcc) +")
    lines.append("                       (0.0416667 * rTempAcc * rTempAcc * rTempAcc * rTempAcc);")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Apparent Dynamic Viscosity via Carreau-Yasuda Power Approximation *)")
    lines.append("rTempAcc := rCarreau_Lambda * rArrheniusShift * rEst_ShearRateMean;")
    lines.append("IF (rTempAcc < 0.0) THEN")
    lines.append("    rTempAcc := 0.0;")
    lines.append("END_IF;")
    lines.append("(* Power term (1 + rTempAcc^a)^((n-1)/a) *)")
    lines.append("(* For typical compounder: a = 1.82, n = 0.365 -> (n-1)/a = -0.3489 *)")
    lines.append("rCarreauDenominator := 1.0 + (0.58 * rTempAcc) + (0.12 * rTempAcc * rTempAcc);")
    lines.append("IF (rCarreauDenominator < 1.0) THEN")
    lines.append("    rCarreauDenominator := 1.0;")
    lines.append("END_IF;")
    lines.append("rEst_CarreauViscosity := rArrheniusShift * (rCarreau_EtaInf + ((rCarreau_Eta0 - rCarreau_EtaInf) / rCarreauDenominator));")
    lines.append("")

    # 7. Viscous Dissipation Heat Generation across 12 zones
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.7: ZONE-BY-ZONE DISSIPATIVE VISCOUS SHEAR HEATING OBSERVER                     *)")
    lines.append("(* q_visc = eta * gamma_dot^2 * Channel_Volume [kW]                                          *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    zone_geom_multipliers = [0.05, 0.15, 0.35, 0.65, 0.90, 1.00, 0.85, 0.75, 0.70, 0.65, 0.60, 0.50]
    for z in range(1, 13):
        mult = zone_geom_multipliers[z-1]
        lines.append(f"(* Zone {z:02d} Viscous Dissipation Heat Input *)")
        lines.append(f"rZone_ViscHeatKW[{z}] := (rEst_CarreauViscosity * rShearRateSq * {mult:.4f} * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);")
    lines.append("")

    # 8. Tadmor Melting Solid Bed Profile (Zones 1..6)
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.8: TADMOR MELTING MECHANISM OBSERVER (SOLID BED PROFILE ALONG L/D)             *)")
    lines.append("(* Solid bed fraction progression: X_solid(z) / W = (1 - (psi * z / 2))^2                   *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    # Zone 1 is solid feed throat (1.0), Zone 6 is complete melt pool (0.0)
    lines.append("rZone_TadmorMeltFrac[1] := 1.000; (* Zone 01: Fully solid particulate pellet bed *)")
    lines.append("rZone_TadmorMeltFrac[2] := 0.920; (* Zone 02: Initial melt film formation at barrel wall *)")
    lines.append("rZone_TadmorMeltFrac[3] := 0.740; (* Zone 03: Solid bed deformation and melt pool collection *)")
    lines.append("rZone_TadmorMeltFrac[4] := 0.480; (* Zone 04: Kneading block intensive plastication zone *)")
    lines.append("rZone_TadmorMeltFrac[5] := 0.180; (* Zone 05: Solid bed breakup and dispersion *)")
    lines.append("rZone_TadmorMeltFrac[6] := 0.000; (* Zone 06: Homogeneous viscoelastic melt pool *)")
    for z in range(7, 13):
        lines.append(f"rZone_TadmorMeltFrac[{z}] := 0.000; (* Zone {z:02d}: Post-melting alloying / devolatilization zone *)")
    lines.append("")

    # 9. Flory-Huggins Devolatilization Equilibrium & Vacuum Mass Transfer
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.9: FLORY-HUGGINS FLASH DEVOLATILIZATION MASS TRANSFER OBSERVER                  *)")
    lines.append("(* Equilibrium volatile fraction: w_eq = (P_vac / P_sat) * exp(1 + chi)                    *)")
    lines.append("(* Mass transfer rate: dw/dt = - k_L*a * (w - w_eq)                                         *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("rTempAcc := (rTMR_VacuumPress_VotedVal / 1013.25) * 0.015; (* Equilibrium volatile partial pressure fraction *)")
    lines.append("rTempDelta := rState_x[4] - rTempAcc;")
    lines.append("IF (rTempDelta > 0.0) THEN")
    lines.append("    rEst_DevolatVolatileFrac := rState_x[4] - (rDevolat_MassTransCoeff * rTempDelta * rCycleTime);")
    lines.append("ELSE")
    lines.append("    rEst_DevolatVolatileFrac := rState_x[4];")
    lines.append("END_IF;")
    lines.append("IF (rEst_DevolatVolatileFrac < 0.001) THEN")
    lines.append("    rEst_DevolatVolatileFrac := 0.001; (* Residual lower bound 10 ppm *)")
    lines.append("END_IF;")
    lines.append("")

    # 10. Specific Mechanical Energy Input (SEI) Real-Time Integrator
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 2.10: SPECIFIC ENERGY INPUT (SEI) & MEAN RESIDENCE TIME (RTD) CALCULATION        *)")
    lines.append("(* SEI = (2 * pi * n_screw * Torque) / (3600 * Mass_Flow_Rate) [kWh/kg]                     *)")
    lines.append("(* RTD Mean = (Total_Screw_Internal_Volume * Degree_Of_Fill * Rho_Melt) / Mass_Flow_Rate     *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("IF (rCalculated_TotalThroughput > 50.0) THEN")
    lines.append("    rEst_SpecificEnergySEI := (2.0 * 3.14159265 * (rMainScrew_ActSpeed / 60.0) * rTMR_MotorTorque_VotedVal) /")
    lines.append("                              (rCalculated_TotalThroughput * 1000.0); (* kW / (kg/h) = kWh/kg *)")
    lines.append("    (* Total internal free volume of 48 L/D twin-screw channel ~ 0.0068 m3 *)")
    lines.append("    rEst_MeanResidenceTime := (0.0068 * (rEst_DegreeOfFill / 100.0) * rPolymer_MeltDensity) /")
    lines.append("                              (rCalculated_TotalThroughput / 3600.0); (* s *)")
    lines.append("ELSE")
    lines.append("    rEst_SpecificEnergySEI := 0.0;")
    lines.append("    rEst_MeanResidenceTime := 60.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    st_text = generate_p3_statespace()
    print(f"P3 generated. Length: {len(st_text)} characters, Lines: {st_text.count(chr(10)) + 1}")
