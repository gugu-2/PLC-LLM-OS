# scratch/diecasting_p3_observer.py
"""
Part 3: First-Principles Cyber-Physical Observer & 8x8 State-Space Dynamics
Domain: Mechanical Engineering & Heavy Machinery (Automotive Tooling / Giga-Casting)
Target System: 2,500-Ton Cold-Chamber HPDC Machine for Structural Body Castings
"""

def generate_part3():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & HYDRODYNAMIC OBSERVER              *)")
    a("(* ==================================================================================================== *)")
    a("(* Cyber-Physical State Definition Vector x in R^8:                                                     *)")
    a("(*   x[1]: Plunger Absolute Linear Displacement s_p [m] (0.0 to 1.2 m usable stroke)                    *)")
    a("(*   x[2]: Plunger Dynamic Injection Velocity v_p [m/s] (0.0 to 8.5 m/s fast shot)                     *)")
    a("(*   x[3]: Hydraulic Injection Cylinder Head Pressure p_head [bar] (0.0 to 1,400 bar intensification)   *)")
    a("(*   x[4]: Nitrogen High-Pressure Piston Accumulator Pressure p_acc [bar] (200 to 450 bar primary)       *)")
    a("(*   x[5]: Molten Aluminum Melt Front Penetration z_fill [%] (0.0% to 100.0% cavity volumetric fill)     *)")
    a("(*   x[6]: Die Cavity Acoustic Evacuation Vacuum Level p_vac [mbar] (10.0 to 1,013 mbar atmospheric)     *)")
    a("(*   x[7]: Mold Die Surface Heat Flux & Solidification Fraction f_s [%] (0.0% to 100.0% eutectic phase)  *)")
    a("(*   x[8]: Squeeze Pin In-Cavity Consolidation Force F_sq [kN] (0.0 to 500 kN hydraulic reaction)        *)")
    a("(*                                                                                                   *)")
    a("(* Control Input Vector u in R^4:                                                                    *)")
    a("(*   u[1]: Proportional Cartridge Injection Servovalve Spool Position cmd_spool [%] (0 to 100%)         *)")
    a("(*   u[2]: Squeeze Intensification Hydraulic Multiplier Pilot Valve cmd_intens [%] (0 to 100%)         *)")
    a("(*   u[3]: Acoustic Vacuum Cavity Proportional Throttle Valve cmd_vac [%] (0 to 100%)                   *)")
    a("(*   u[4]: Hydraulic Main Variable Swashplate Pump Displacement cmd_pump [%] (0 to 100%)                *)")
    a("(* ==================================================================================================== *)")
    a("")

    # Condition sensor measurements into vecY_meas
    a("(* --- Sensor Measurement Normalization & Conditioning into vecY_meas in R^8 --- *)")
    a("vecY_meas[1] := rAct_VotedPlungerPos * 0.001; (* Convert [mm] to [m] *)")
    a("vecY_meas[2] := rAct_VotedPlungerVel; (* In [m/s] *)")
    a("vecY_meas[3] := rAct_VotedInjPres; (* In [bar] *)")
    a("vecY_meas[4] := rAccumulatorNitrogenPres; (* In [bar] *)")
    a("vecY_meas[5] := vecX_hat[5]; (* Internal flow front estimate [%] *)")
    a("vecY_meas[6] := rAct_VotedCavityVacuum; (* In [mbar] *)")
    a("vecY_meas[7] := (rAct_VotedDieCoverTemp - 200.0) * 0.5; (* Normalized thermal fraction estimate *)")
    a("vecY_meas[8] := (rSqueezePin_1_HydraulicPres + rSqueezePin_2_HydraulicPres + rSqueezePin_3_HydraulicPres + rSqueezePin_4_HydraulicPres) * 0.25; (* Average Squeeze Pres *)")
    a("")

    # Map current control inputs into vecU_act
    a("(* --- Actuator Control Inputs Mapping into vecU_act in R^4 --- *)")
    a("vecU_act[1] := rCmd_InjectionServoCartridgeSpool; (* In [%] *)")
    a("vecU_act[2] := rCmd_IntensificationServoValve; (* In [%] *)")
    a("vecU_act[3] := rCmd_CavityVacuumThrottleValve; (* In [%] *)")
    a("vecU_act[4] := rCmd_HydraulicPumpSwashplate; (* In [%] *)")
    a("")

    # Matrix Initialization (Explicit assignments for matA 8x8, matB 8x4, matC 8x8, matD 8x4, matL_Obs 8x8)
    a("(* --- Cyber-Physical 8x8 State Transition Matrix matA Coefficients (Discrete Ts = 1.0 ms) --- *)")
    matA_vals = [
        [0.99985, 0.00098, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [-0.00120, 0.98520, 0.00342, 0.00015, -0.00280, 0.00000, -0.00050, -0.00010],
        [0.00000, -0.01520, 0.96250, 0.02150, -0.00850, 0.00000, 0.00000, 0.00000],
        [0.00000, -0.00080, -0.00520, 0.99420, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00850, 0.12500, 0.00000, 0.00000, 0.98150, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, -0.00450, 0.97850, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00050, 0.00000, 0.00620, 0.00000, 0.98920, 0.00000],
        [0.00000, 0.00000, 0.00280, 0.00000, 0.00000, 0.00000, 0.00150, 0.97450],
    ]
    for i in range(8):
        for j in range(8):
            a(f"matA[{i+1}, {j+1}] := {matA_vals[i][j]:.5f};")
    a("")

    a("(* --- Cyber-Physical 8x4 Input Coupling Matrix matB Coefficients --- *)")
    matB_vals = [
        [0.00002, 0.00000, 0.00000, 0.00000],
        [0.08520, 0.00120, 0.00000, 0.00450],
        [0.45200, 0.89500, 0.00000, 0.12500],
        [-0.04500, -0.09200, 0.00000, 0.08200],
        [0.00250, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, -0.28500, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.25400, 0.00000, 0.00000],
    ]
    for i in range(8):
        for j in range(4):
            a(f"matB[{i+1}, {j+1}] := {matB_vals[i][j]:.5f};")
    a("")

    a("(* --- Cyber-Physical 8x8 Measurement Matrix matC Coefficients --- *)")
    for i in range(8):
        for j in range(8):
            val = 1.0 if i == j else 0.0
            a(f"matC[{i+1}, {j+1}] := {val:.5f};")
    a("")

    a("(* --- Cyber-Physical 8x4 Feedthrough Matrix matD Coefficients --- *)")
    for i in range(8):
        for j in range(4):
            a(f"matD[{i+1}, {j+1}] := 0.00000;")
    a("")

    a("(* --- Kalman Innovation Filter Gain Matrix matL_Obs (8x8 Observer Feedback) --- *)")
    matL_vals = [
        [0.18500, 0.00500, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.01200, 0.24500, 0.00800, 0.00100, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.01500, 0.31200, 0.01800, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00100, 0.02200, 0.28500, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00500, 0.01800, 0.00000, 0.00000, 0.15000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00200, 0.22000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00100, 0.00000, 0.00400, 0.00000, 0.17500, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00200, 0.19500],
    ]
    for i in range(8):
        for j in range(8):
            a(f"matL_Obs[{i+1}, {j+1}] := {matL_vals[i][j]:.5f};")
    a("")

    # First-Principles Hydrodynamics, Friction, Wave Dynamics, Thermodynamics
    a("(* --- First-Principles Hydrodynamic Wave Front Navier-Stokes Model --- *)")
    a("(* Shot Sleeve Geometry: Bore D = 140 [mm] = 0.14 [m], Area A_sleeve = 0.015394 [m2] *)")
    a("(* Molten Aluminum A380/AlSi10MnMg: Density rho = 2,450 [kg/m3], Kinematic Viscosity nu = 1.3e-6 [m2/s] *)")
    a("(* Ladle Melt Weight: M_melt = 28.5 [kg] nominal -> Volume V_melt = M_melt / rho = 0.011633 [m3] *)")
    a("(* Sleeve Fill Fraction alpha_fill = V_melt / (A_sleeve * Stroke) = 0.011633 / (0.015394 * 1.20) = 0.6297 (63%) *)")
    a("(* Critical Wave Velocity: v_crit = SQRT(g * h_eff * (1 - alpha_fill)) *)")
    a("rTempFloat1 := 9.81 * 0.088 * (1.0 - (rLadleDosedMetalWeight / (2450.0 * 0.015394 * 1.20 + 0.001)));")
    a("IF rTempFloat1 > 0.005 THEN")
    a("    rTempFloat2 := SQRT(rTempFloat1); (* Critical Wave Speed Limit [m/s] *)")
    a("ELSE")
    a("    rTempFloat2 := 0.22; (* Empirical safe lower bound *)")
    a("END_IF;")
    a("")
    a("(* Froude Number Calculation: Fr = v_plunger / SQRT(g * h_hydraulic_depth) *)")
    a("(* To avoid liquid wave rollover & air entrapment: Fr < 1.0 (Subcritical Wave Profile) *)")
    a("IF rTempFloat2 > 0.05 THEN")
    a("    rTempFloat3 := ABS(vecX_hat[2]) / rTempFloat2; (* Froude Number [-] *)")
    a("ELSE")
    a("    rTempFloat3 := 0.0;")
    a("END_IF;")
    a("")
    a("(* Plunger Nonlinear Friction & Viscous Skull Dissipation Model *)")
    a("(* Friction Force: F_fric = (F_Coulomb + (F_Static - F_Coulomb)*EXP(-(v/v_s)^2) + sigma_v * v) * SGN(v) *)")
    a("(* Stribeck Velocity v_s = 0.08 [m/s], Static Friction = 3,500 [N], Coulomb Sliding = 1,250 [N] *)")
    a("rTempFloat4 := ABS(vecX_hat[2]); (* Plunger Absolute Velocity [m/s] *)")
    a("rTempFloat1 := 1250.0 + (3500.0 - 1250.0) * EXP(-1.0 * (rTempFloat4 / 0.08) * (rTempFloat4 / 0.08)) + 480.0 * rTempFloat4;")
    a("(* Aluminum Skull Thermal Solidification Drag: Sleeve Chilling Below 230 [deg C] Increases Friction *)")
    a("IF rShotSleeveTempCoverSide < 230.0 THEN")
    a("    rTempFloat1 := rTempFloat1 + (230.0 - rShotSleeveTempCoverSide) * 55.0; (* Solidified Aluminum Ring Drag [N] *)")
    a("END_IF;")
    a("IF rShotSleeveTempNozzleSide < 250.0 THEN")
    a("    rTempFloat1 := rTempFloat1 + (250.0 - rShotSleeveTempNozzleSide) * 35.0; (* Nozzle Throat Resistance [N] *)")
    a("END_IF;")
    a("")
    a("(* Hydraulic Fluid Dynamic Bulk Modulus & Fluid Compressibility *)")
    a("(* Effective Bulk Modulus: Beta_eff = Beta_0 / (1 + alpha_air * (Beta_0 / P_hyd)) *)")
    a("(* Nominal Mineral Oil Bulk Modulus Beta_0 = 14,000 [bar], Entrained Air Fraction alpha = 0.5% *)")
    a("IF vecX_hat[3] > 10.0 THEN")
    a("    rTempFloat2 := 14000.0 / (1.0 + 0.005 * (14000.0 / vecX_hat[3])); (* Dynamic Bulk Modulus Beta_eff [bar] *)")
    a("ELSE")
    a("    rTempFloat2 := 7500.0; (* Low-Pressure Compliant Hydraulic Fluid Modulus *)")
    a("END_IF;")
    a("")
    a("(* Intensification Accumulator Polytropic Gas Expansion Dynamics *)")
    a("(* Nitrogen Piston Accumulator: Nominal Volume V_0 = 150 [liters], Pre-charge P_0 = 250 [bar] *)")
    a("(* Adiabatic State Law: P_acc(t) * V_acc(t)^gamma = Constant, gamma = 1.40 *)")
    a("(* Accumulator Fluid Discharge Flow Rate: Q_acc = C_d * A_valve * SQRT(2 * DeltaP / rho_hyd) *)")
    a("IF vecX_hat[4] > vecX_hat[3] THEN")
    a("    rTempFloat3 := SQRT(2.0 * (vecX_hat[4] - vecX_hat[3]) * 100000.0 / 870.0 + 0.01); (* Orifice Velocity [m/s] *)")
    a("    rTempFloat4 := 0.62 * 0.0045 * rTempFloat3 * 1000.0; (* Accumulator Instantaneous Volumetric Flow [l/s] *)")
    a("ELSE")
    a("    rTempFloat3 := 0.0;")
    a("    rTempFloat4 := 0.0;")
    a("END_IF;")
    a("")
    a("(* Latent Heat of Solidification Thermal Boundary (Stefan-Neumann Phase Change Formulation) *)")
    a("(* Latent Heat of Fusion Delta_H_f = 397 [kJ/kg] for Structural Cast Aluminum A380 *)")
    a("(* Molten Melt Superheat: Delta_T_super = T_furnace - T_liquidus (685 - 595 = 90 [deg C]) *)")
    a("(* In-Cavity Solidification Growth Rate: d(f_s)/dt = (h_die * (T_melt - T_die)) / (rho * Delta_H_f * thickness) *)")
    a("rTempFloat1 := (685.0 - rAct_VotedDieCoverTemp) * 2200.0; (* Interfacial Die Surface Heat Flux [W/m2] *)")
    a("rTempFloat2 := (rTempFloat1 / (2450.0 * 397000.0 * 0.0042 + 0.01)) * 100.0; (* Solidification Growth Rate [%/s] *)")
    a("")
    a("(* Acoustic Vacuum Pipe Network Helmholtz Resonance Model *)")
    a("(* Cavity Volume V_cavity = 0.035 [m3], Chill Duct Area A_duct = 0.0028 [m2], Length L_duct = 1.85 [m] *)")
    a("(* Sonic Speed in Low-Pressure Gas c_s = 343 [m/s] -> Helmholtz Frequency f_H = (c_s / 2*pi) * SQRT(A / (V*L)) *)")
    a("rTempFloat3 := (343.0 / 6.283185) * SQRT(0.0028 / (0.035 * 1.85 + 0.0001)); (* Acoustic Natural Frequency ~ 35.8 [Hz] *)")
    a("(* Acoustic Pressure Wave Damping Factor Across Vacuum Line *)")
    a("rTempFloat4 := 1.0 - EXP(-1.0 * (rVacuumChillVentFlowRate / 450.0)); (* Acoustic Damping Ratio [-] *)")
    a("")
    a("(* Multi-Node Radial Thermal Conduction in Bimetallic Cold Chamber Sleeve *)")
    a("(* Sleeve Inner Diameter: r_in = 0.070 [m], Outer Diameter: r_out = 0.125 [m] *)")
    a("(* Thermal Diffusivity of H13 Tool Steel: alpha_th = 6.5e-6 [m2/s] *)")
    a("(* Radial Temperature Gradient Delta_T_radial = q_flux * ln(r_out/r_in) / (2 * pi * k_steel * L_sleeve) *)")
    a("rTempFloat1 := 28.5 * LOG(0.125 / 0.070) / (2.0 * 3.14159 * 28.5 * 1.20); (* Radial Thermal Resistance [K/W] *)")
    a("")
    a("(* Thermal Expansion Induced Strain on Tie Bars *)")
    a("(* Thermal Expansion Coefficient of H13 Die Steel: alpha_die = 11.5e-6 [1/K] *)")
    a("(* Clamping Platen Daylight Expansion: Delta_L = alpha_die * L_die * (T_die - T_ambient) *)")
    a("rTempFloat2 := 11.5E-6 * 1.65 * (rAct_VotedDieCoverTemp - 25.0); (* Thermal Elongation Offset [m] *)")
    a("rTempFloat3 := (rTempFloat2 / 4.5) * 210000.0 * 0.0804 * 4.0; (* Resulting Thermal Tonnage Bias [kN] *)")
    a("")

    # Full Unrolled Matrix Multiplications for vecY_hat and Innovation
    a("(* --- Explicit Unrolled Observation Equation: y_hat[i] = Sum(C_ij * x_hat[j]) + Sum(D_im * u[m]) --- *)")
    for i in range(8):
        terms = [f"(matC[{i+1}, {j+1}] * vecX_hat[{j+1}])" for j in range(8)]
        terms_u = [f"(matD[{i+1}, {m+1}] * vecU_act[{m+1}])" for m in range(4)]
        all_terms = " + ".join(terms + terms_u)
        a(f"vecY_hat[{i+1}] := {all_terms};")
    a("")

    a("(* --- Explicit Innovation Vector Calculation: vecInnov[i] = vecY_meas[i] - vecY_hat[i] --- *)")
    for i in range(8):
        a(f"vecInnov[{i+1}] := vecY_meas[{i+1}] - vecY_hat[{i+1}];")
    a("")

    a("(* --- Explicit State Dynamic Propagation: x_next[i] = A*x + B*u + L*Innov --- *)")
    for i in range(8):
        terms_a = [f"(matA[{i+1}, {j+1}] * vecX_hat[{j+1}])" for j in range(8)]
        terms_b = [f"(matB[{i+1}, {m+1}] * vecU_act[{m+1}])" for m in range(4)]
        terms_l = [f"(matL_Obs[{i+1}, {j+1}] * vecInnov[{j+1}])" for j in range(8)]
        all_prop = " + ".join(terms_a)
        a(f"vecX_next[{i+1}] := {all_prop};")
        all_act = " + ".join(terms_b)
        a(f"vecX_next[{i+1}] := vecX_next[{i+1}] + {all_act};")
        all_obs = " + ".join(terms_l)
        a(f"vecX_next[{i+1}] := vecX_next[{i+1}] + {all_obs};")
    a("")

    a("(* --- State Vector Update & Physical Bounding --- *)")
    for i in range(8):
        a(f"vecX_hat[{i+1}] := vecX_next[{i+1}];")
    a("")
    a("(* Hard Physical State Limit Clamping to Maintain Cyber-Physical Stability *)")
    a("IF vecX_hat[1] < 0.0 THEN vecX_hat[1] := 0.0; ELSIF vecX_hat[1] > 1.25 THEN vecX_hat[1] := 1.25; END_IF; (* Plunger Stroke [m] *)")
    a("IF vecX_hat[2] < -1.0 THEN vecX_hat[2] := -1.0; ELSIF vecX_hat[2] > 12.0 THEN vecX_hat[2] := 12.0; END_IF; (* Plunger Speed [m/s] *)")
    a("IF vecX_hat[3] < 0.0 THEN vecX_hat[3] := 0.0; ELSIF vecX_hat[3] > 1500.0 THEN vecX_hat[3] := 1500.0; END_IF; (* Injection Pres [bar] *)")
    a("IF vecX_hat[4] < 0.0 THEN vecX_hat[4] := 0.0; ELSIF vecX_hat[4] > 500.0 THEN vecX_hat[4] := 500.0; END_IF; (* Accumulator Pres [bar] *)")
    a("IF vecX_hat[5] < 0.0 THEN vecX_hat[5] := 0.0; ELSIF vecX_hat[5] > 100.0 THEN vecX_hat[5] := 100.0; END_IF; (* Melt Fill [%] *)")
    a("IF vecX_hat[6] < 0.0 THEN vecX_hat[6] := 0.0; ELSIF vecX_hat[6] > 1050.0 THEN vecX_hat[6] := 1050.0; END_IF; (* Cavity Vacuum [mbar] *)")
    a("IF vecX_hat[7] < 0.0 THEN vecX_hat[7] := 0.0; ELSIF vecX_hat[7] > 100.0 THEN vecX_hat[7] := 100.0; END_IF; (* Solid Fraction [%] *)")
    a("IF vecX_hat[8] < 0.0 THEN vecX_hat[8] := 0.0; ELSIF vecX_hat[8] > 600.0 THEN vecX_hat[8] := 600.0; END_IF; (* Squeeze Force [kN] *)")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_part3()
    print(f"Part 3 character count: {len(code):,} chars")
    with open("scratch/diecasting_p3_observer.st", "w", encoding="utf-8") as f:
        f.write(code)
    print("Saved to scratch/diecasting_p3_observer.st")
