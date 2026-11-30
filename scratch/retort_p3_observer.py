# scratch/retort_p3_observer.py
"""
Phase 3: First-Principles Cyber-Physical Observer & State-Space Propagation
System: Continuous Rotary Overpressure Hydrostatic Retort Autoclave Sterilization Line
Includes:
- Discrete State-Space 8x8 Matrices A, B, C, D explicitly populated for Ts = 0.010 s
- Dynamic Ball Formula Conduction Penetration (j = 1.65, fh = 11.20 min)
- Continuous Bigelow Microbiological Lethality Accumulator (F0 = Integral 10^((T-121.11)/10) dt)
- Saturated Steam Antoine Equation & Can Headspace Ideal Gas Thermal Expansion Model
- Container Internal vs. Retort Differential Mechanical Stress Observer (Delta P = P_int - P_retort)
- Unrolled Matrix-Vector State Propagation x[k+1] = A*x[k] + B*u[k]
- Unrolled Measurement Output Equation y[k] = C*x[k] + D*u[k]
"""

def generate_observer():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & THERMODYNAMIC OBSERVER                             *)")
    a("(* ==================================================================================================================== *)")
    a("(* Real-time execution at deterministic 10.0 [ms] PLC scan period (Ts = 0.010 s).                                      *)")
    a("(* Process State Vector x (8 states):                                                                                   *)")
    a("(*   x[1] = rStateX_Est_1: Retort Vessel Steam Temperature Tv [deg C]                                                   *)")
    a("(*   x[2] = rStateX_Est_2: Retort Vessel Total Pressure Pv [bar]                                                       *)")
    a("(*   x[3] = rStateX_Est_3: Container External Surface Temperature Tcs [deg C]                                          *)")
    a("(*   x[4] = rStateX_Est_4: Container Cold Point Geometric Core Temperature Tcp [deg C]                                  *)")
    a("(*   x[5] = rStateX_Est_5: Container Total Internal Vapor + Headspace Pressure Pint [bar]                              *)")
    a("(*   x[6] = rStateX_Est_6: Accumulated Microbiological Sterilization Lethality Fo [min]                                *)")
    a("(*   x[7] = rStateX_Est_7: Retort Cooling Water Sump Return Temperature Tw [deg C]                                     *)")
    a("(*   x[8] = rStateX_Est_8: Retort Helical Reel Rotor Angular Velocity Omega_r [rpm]                                     *)")
    a("(*                                                                                                                      *)")
    a("(* Actuator Control Vector u (8 inputs):                                                                                *)")
    a("(*   u[1] = rControlU_Cmd_1: Steam Admission Proportional Valve Position Ysteam [0-100 %]                              *)")
    a("(*   u[2] = rControlU_Cmd_2: Sterile Compressed Air Overpressure Valve Position Yair [0-100 %]                         *)")
    a("(*   u[3] = rControlU_Cmd_3: Vessel Top Vent & Pressure Bleed Valve Position Yvent [0-100 %]                           *)")
    a("(*   u[4] = rControlU_Cmd_4: Cold Water Spray Quenching Valve Position Yspray [0-100 %]                                 *)")
    a("(*   u[5] = rControlU_Cmd_5: Sump Water Evacuation & Drainage Valve Position Ydrain [0-100 %]                          *)")
    a("(*   u[6] = rControlU_Cmd_6: Retort Main Drive Rotor Speed Reference Omega_cmd [rpm]                                 *)")
    a("(*   u[7] = rControlU_Cmd_7: Infeed Pocket Starwheel Servo Torque Reference M_infeed [Nm]                               *)")
    a("(*   u[8] = rControlU_Cmd_8: Discharge Starwheel Servo Speed Sync Ratio K_sync [ratio]                                  *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Step 1: Populate Discrete State-Space Matrices A, B, C, D
    a("(* Step 1: Discrete State-Space Matrix Definitions for Retort Cyber-Physical Dynamics (Ts = 0.010 s) *)")
    a("(* Matrix A (8x8): System Thermal-Hydraulic and Kinetic State Propagation *)")
    A = [
        [0.98820,  0.00140,  0.00280,  0.00000,  0.00000,  0.00000, -0.00120,  0.00000],
        [0.00110,  0.98250,  0.00000,  0.00000,  0.00000,  0.00000, -0.00080,  0.00000],
        [0.01450,  0.00000,  0.97120,  0.01180,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00890,  0.99080,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00760,  0.98540,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00018,  0.00000,  1.00000,  0.00000,  0.00000],
        [0.00350,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.98100,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.97600]
    ]
    for r in range(8):
        for c in range(8):
            a(f"rMatrixA_{r+1}_{c+1} := {A[r][c]:.5f};")
    a("")

    a("(* Matrix B (8x8): Actuator Coupling & Energy/Mass Influx Matrices *)")
    B = [
        [ 0.01580,  0.00000, -0.00840, -0.01250,  0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00820,  0.01850, -0.01920, -0.00450, -0.00180,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.00000, -0.01800,  0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.00000,  0.02450, -0.01800,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.02400, -0.00150,  0.00080]
    ]
    for r in range(8):
        for c in range(8):
            a(f"rMatrixB_{r+1}_{c+1} := {B[r][c]:.5f};")
    a("")

    a("(* Matrix C (8x8): Physical Sensor Measurement Mapping *)")
    C = [
        [1.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 1.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 1.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000,-1.00000, 0.00000, 0.00000, 1.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 1.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 1.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 1.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 30.0000]
    ]
    for r in range(8):
        for c in range(8):
            a(f"rMatrixC_{r+1}_{c+1} := {C[r][c]:.5f};")
    a("")

    a("(* Matrix D (8x8): Direct Actuator Feedthrough (Nominally Zero) *)")
    for r in range(8):
        for c in range(8):
            a(f"rMatrixD_{r+1}_{c+1} := 0.00000;")
    a("")

    # Step 2: First-Principles Physical Conduction and Thermodynamics
    a("(* Step 2: First-Principles Non-Linear Thermodynamics & Heat Conduction Calculations *)")
    a("(* Saturated Steam Pressure Calculation via Antoine Relation: P_sat [bar] *)")
    a("rTempRetortK := rStateX_Est_1 + 273.15; (* Convert vessel temperature to Kelvin [K] *)")
    a("IF (rStateX_Est_1 > 40.0) THEN")
    a("    (* High-fidelity Antoine evaluation for saturated steam between 80 C and 145 C *)")
    a("    rSatSteamPressCalcBar := EXP(11.6834 - (3816.44 / (rStateX_Est_1 + 227.02)));")
    a("ELSE")
    a("    rSatSteamPressCalcBar := 0.0738; (* Saturated vapor pressure at 40 C [bar] *)")
    a("END_IF;")
    a("")

    a("(* Calculated Compressed Air Cushion Partial Overpressure *)")
    a("IF (rStateX_Est_2 > rSatSteamPressCalcBar) THEN")
    a("    rAirPartialPressCalcBar := rStateX_Est_2 - rSatSteamPressCalcBar;")
    a("ELSE")
    a("    rAirPartialPressCalcBar := 0.0;")
    a("END_IF;")
    a("")

    a("(* First-Principles Ball Conduction Formula for Can Geometric Cold Point *)")
    a("(* Conduction thermal driving gradient between can outer surface and geometric cold point *)")
    a("rTempGradRetortToSurface := rStateX_Est_1 - rStateX_Est_3; (* Retort fluid to can surface [deg C] *)")
    a("rTempGradSurfaceToCore := rStateX_Est_3 - rStateX_Est_4; (* Can surface to cold point [deg C] *)")
    a("(* Conduction thermal rate constant derived from Ball slope index fh: tau = fh / ln(10) *)")
    a("rStateX_Est_3 := rStateX_Est_3 + (rTempGradRetortToSurface * 0.0450 * (rPLCScanCycleTimeMs / 1000.0));")
    a("rStateX_Est_4 := rStateX_Est_4 + (rTempGradSurfaceToCore * (2.3026 / (rBallSlopeIndex_fh * 60.0)) * (rPLCScanCycleTimeMs / 1000.0) * rBallLagFactor_j);")
    a("")

    a("(* First-Principles Container Internal Vapor & Headspace Gas Pressure Dynamics *)")
    a("rTempCanCoreK := rStateX_Est_4 + 273.15; (* Can core temperature in Kelvin [K] *)")
    a("IF (rStateX_Est_4 > 35.0) THEN")
    a("    rWaterVaporPressCanBar := EXP(11.6834 - (3816.44 / (rStateX_Est_4 + 227.02)));")
    a("ELSE")
    a("    rWaterVaporPressCanBar := 0.0562;")
    a("END_IF;")
    a("(* Ideal gas expansion in sealed container headspace: P_hs = P0 * (T_k / T0_k) *)")
    a("rHeadspaceGasPressBar := 1.013 * (rTempCanCoreK / (rInitialCanCoreTemperature + 273.15)) * (rCanHeadspaceVolumePct / 10.0);")
    a("rStateX_Est_5 := rWaterVaporPressCanBar + rHeadspaceGasPressBar;")
    a("")

    a("(* Mechanical Differential Stress across Container Wall: Delta P = P_internal - P_retort [bar] *)")
    a("rCanDifferentialStress_Val := rStateX_Est_5 - rStateX_Est_2;")
    a("rCanInternalPressure_Est := rStateX_Est_5;")
    a("rCanColdPointTemp_Est := rStateX_Est_4;")
    a("")

    # Step 3: Bigelow Microbiological Lethality Accumulation
    a("(* Step 3: Continuous Microbiological Fo Lethality Accumulation (Bigelow Model, z = 10.0 C) *)")
    a("(* Lethal rate equation: L(t) = 10^((T_core - 121.11) / 10.0) [1/min] *)")
    a("IF (rStateX_Est_4 >= 90.00) THEN")
    a("    rExpLethalPower := (rStateX_Est_4 - 121.11) / 10.00;")
    a("    (* Compute 10^rExpLethalPower via exponential function: 10^x = exp(x * 2.302585) *)")
    a("    rMathExpTerm := EXP(rExpLethalPower * 2.3025851);")
    a("    rInstantLethalRate_Val := rMathExpTerm;")
    a("    (* Continuous numerical trapezoidal / Euler integration for Fo: Fo = Integral L dt [min] *)")
    a("    rStateX_Est_6 := rStateX_Est_6 + (rInstantLethalRate_Val * (rPLCScanCycleTimeMs / 60000.0));")
    a("ELSE")
    a("    rInstantLethalRate_Val := 0.0;")
    a("END_IF;")
    a("rAccumulatedFoLethality_Val := rStateX_Est_6;")
    a("")

    # Step 4: Observer Measurement Innovation & Sensor Fusion
    a("(* Step 4: Observer Measurement Innovation Injection (Kalman-Bucy Correction) *)")
    a("IF (bTMR_PressVessel_ChA_Healthy OR bTMR_PressVessel_ChB_Healthy OR bTMR_PressVessel_ChC_Healthy) THEN")
    a("    rStateX_Est_2 := rStateX_Est_2 + 0.1250 * (rVotedVesselPressure_Bar - rStateX_Est_2);")
    a("END_IF;")
    a("IF (bTMR_TempVessel_ChA_Healthy OR bTMR_TempVessel_ChB_Healthy OR bTMR_TempVessel_ChC_Healthy) THEN")
    a("    rStateX_Est_1 := rStateX_Est_1 + 0.0950 * (rVotedVesselTemperature_DegC - rStateX_Est_1);")
    a("END_IF;")
    a("IF (bTMR_RotorSpeed_ChA_Healthy OR bTMR_RotorSpeed_ChB_Healthy OR bTMR_RotorSpeed_ChC_Healthy) THEN")
    a("    rStateX_Est_8 := rStateX_Est_8 + 0.1800 * (rVotedRotorSpeed_Rpm - rStateX_Est_8);")
    a("END_IF;")
    a("")

    # Step 5: Unrolled Discrete State Propagation x[k+1] = A*x[k] + B*u[k]
    a("(* Step 5: Unrolled Discrete State Propagation: x[k+1] = A * x[k] + B * u[k] *)")
    for r in range(1, 9):
        terms_A = [f"(rMatrixA_{r}_{c} * rStateX_Est_{c})" for c in range(1, 9)]
        terms_B = [f"(rMatrixB_{r}_{c} * rControlU_Cmd_{c})" for c in range(1, 9)]
        all_terms = " + ".join(terms_A + terms_B)
        a(f"rStateX_Next_{r} := {all_terms};")
    a("")

    a("(* Commit State Propagation to Active Dynamic State Registers *)")
    for r in range(1, 9):
        a(f"rStateX_Est_{r} := rStateX_Next_{r};")
    a("")

    # Step 6: Measurement Output Calculation y[k] = C*x[k] + D*u[k]
    a("(* Step 6: Unrolled Measurement Output Calculation: y[k] = C * x[k] + D * u[k] *)")
    for r in range(1, 9):
        terms_C = [f"(rMatrixC_{r}_{c} * rStateX_Est_{c})" for c in range(1, 9)]
        terms_D = [f"(rMatrixD_{r}_{c} * rControlU_Cmd_{c})" for c in range(1, 9)]
        all_terms = " + ".join(terms_C + terms_D)
        a(f"rOutputY_Est_{r} := {all_terms};")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_observer()
    print(f"Generated Observer logic: {len(code):,} characters, {len(code.splitlines())} lines.")
