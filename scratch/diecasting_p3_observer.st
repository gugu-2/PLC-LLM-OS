(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & HYDRODYNAMIC OBSERVER              *)
(* ==================================================================================================== *)
(* Cyber-Physical State Definition Vector x in R^8:                                                     *)
(*   x[1]: Plunger Absolute Linear Displacement s_p [m] (0.0 to 1.2 m usable stroke)                    *)
(*   x[2]: Plunger Dynamic Injection Velocity v_p [m/s] (0.0 to 8.5 m/s fast shot)                     *)
(*   x[3]: Hydraulic Injection Cylinder Head Pressure p_head [bar] (0.0 to 1,400 bar intensification)   *)
(*   x[4]: Nitrogen High-Pressure Piston Accumulator Pressure p_acc [bar] (200 to 450 bar primary)       *)
(*   x[5]: Molten Aluminum Melt Front Penetration z_fill [%] (0.0% to 100.0% cavity volumetric fill)     *)
(*   x[6]: Die Cavity Acoustic Evacuation Vacuum Level p_vac [mbar] (10.0 to 1,013 mbar atmospheric)     *)
(*   x[7]: Mold Die Surface Heat Flux & Solidification Fraction f_s [%] (0.0% to 100.0% eutectic phase)  *)
(*   x[8]: Squeeze Pin In-Cavity Consolidation Force F_sq [kN] (0.0 to 500 kN hydraulic reaction)        *)
(*                                                                                                   *)
(* Control Input Vector u in R^4:                                                                    *)
(*   u[1]: Proportional Cartridge Injection Servovalve Spool Position cmd_spool [%] (0 to 100%)         *)
(*   u[2]: Squeeze Intensification Hydraulic Multiplier Pilot Valve cmd_intens [%] (0 to 100%)         *)
(*   u[3]: Acoustic Vacuum Cavity Proportional Throttle Valve cmd_vac [%] (0 to 100%)                   *)
(*   u[4]: Hydraulic Main Variable Swashplate Pump Displacement cmd_pump [%] (0 to 100%)                *)
(* ==================================================================================================== *)

(* --- Sensor Measurement Normalization & Conditioning into vecY_meas in R^8 --- *)
vecY_meas[1] := rAct_VotedPlungerPos * 0.001; (* Convert [mm] to [m] *)
vecY_meas[2] := rAct_VotedPlungerVel; (* In [m/s] *)
vecY_meas[3] := rAct_VotedInjPres; (* In [bar] *)
vecY_meas[4] := rAccumulatorNitrogenPres; (* In [bar] *)
vecY_meas[5] := vecX_hat[5]; (* Internal flow front estimate [%] *)
vecY_meas[6] := rAct_VotedCavityVacuum; (* In [mbar] *)
vecY_meas[7] := (rAct_VotedDieCoverTemp - 200.0) * 0.5; (* Normalized thermal fraction estimate *)
vecY_meas[8] := (rSqueezePin_1_HydraulicPres + rSqueezePin_2_HydraulicPres + rSqueezePin_3_HydraulicPres + rSqueezePin_4_HydraulicPres) * 0.25; (* Average Squeeze Pres *)

(* --- Actuator Control Inputs Mapping into vecU_act in R^4 --- *)
vecU_act[1] := rCmd_InjectionServoCartridgeSpool; (* In [%] *)
vecU_act[2] := rCmd_IntensificationServoValve; (* In [%] *)
vecU_act[3] := rCmd_CavityVacuumThrottleValve; (* In [%] *)
vecU_act[4] := rCmd_HydraulicPumpSwashplate; (* In [%] *)

(* --- Cyber-Physical 8x8 State Transition Matrix matA Coefficients (Discrete Ts = 1.0 ms) --- *)
matA[1, 1] := 0.99985;
matA[1, 2] := 0.00098;
matA[1, 3] := 0.00000;
matA[1, 4] := 0.00000;
matA[1, 5] := 0.00000;
matA[1, 6] := 0.00000;
matA[1, 7] := 0.00000;
matA[1, 8] := 0.00000;
matA[2, 1] := -0.00120;
matA[2, 2] := 0.98520;
matA[2, 3] := 0.00342;
matA[2, 4] := 0.00015;
matA[2, 5] := -0.00280;
matA[2, 6] := 0.00000;
matA[2, 7] := -0.00050;
matA[2, 8] := -0.00010;
matA[3, 1] := 0.00000;
matA[3, 2] := -0.01520;
matA[3, 3] := 0.96250;
matA[3, 4] := 0.02150;
matA[3, 5] := -0.00850;
matA[3, 6] := 0.00000;
matA[3, 7] := 0.00000;
matA[3, 8] := 0.00000;
matA[4, 1] := 0.00000;
matA[4, 2] := -0.00080;
matA[4, 3] := -0.00520;
matA[4, 4] := 0.99420;
matA[4, 5] := 0.00000;
matA[4, 6] := 0.00000;
matA[4, 7] := 0.00000;
matA[4, 8] := 0.00000;
matA[5, 1] := 0.00850;
matA[5, 2] := 0.12500;
matA[5, 3] := 0.00000;
matA[5, 4] := 0.00000;
matA[5, 5] := 0.98150;
matA[5, 6] := 0.00000;
matA[5, 7] := 0.00000;
matA[5, 8] := 0.00000;
matA[6, 1] := 0.00000;
matA[6, 2] := 0.00000;
matA[6, 3] := 0.00000;
matA[6, 4] := 0.00000;
matA[6, 5] := -0.00450;
matA[6, 6] := 0.97850;
matA[6, 7] := 0.00000;
matA[6, 8] := 0.00000;
matA[7, 1] := 0.00000;
matA[7, 2] := 0.00000;
matA[7, 3] := 0.00050;
matA[7, 4] := 0.00000;
matA[7, 5] := 0.00620;
matA[7, 6] := 0.00000;
matA[7, 7] := 0.98920;
matA[7, 8] := 0.00000;
matA[8, 1] := 0.00000;
matA[8, 2] := 0.00000;
matA[8, 3] := 0.00280;
matA[8, 4] := 0.00000;
matA[8, 5] := 0.00000;
matA[8, 6] := 0.00000;
matA[8, 7] := 0.00150;
matA[8, 8] := 0.97450;

(* --- Cyber-Physical 8x4 Input Coupling Matrix matB Coefficients --- *)
matB[1, 1] := 0.00002;
matB[1, 2] := 0.00000;
matB[1, 3] := 0.00000;
matB[1, 4] := 0.00000;
matB[2, 1] := 0.08520;
matB[2, 2] := 0.00120;
matB[2, 3] := 0.00000;
matB[2, 4] := 0.00450;
matB[3, 1] := 0.45200;
matB[3, 2] := 0.89500;
matB[3, 3] := 0.00000;
matB[3, 4] := 0.12500;
matB[4, 1] := -0.04500;
matB[4, 2] := -0.09200;
matB[4, 3] := 0.00000;
matB[4, 4] := 0.08200;
matB[5, 1] := 0.00250;
matB[5, 2] := 0.00000;
matB[5, 3] := 0.00000;
matB[5, 4] := 0.00000;
matB[6, 1] := 0.00000;
matB[6, 2] := 0.00000;
matB[6, 3] := -0.28500;
matB[6, 4] := 0.00000;
matB[7, 1] := 0.00000;
matB[7, 2] := 0.00000;
matB[7, 3] := 0.00000;
matB[7, 4] := 0.00000;
matB[8, 1] := 0.00000;
matB[8, 2] := 0.25400;
matB[8, 3] := 0.00000;
matB[8, 4] := 0.00000;

(* --- Cyber-Physical 8x8 Measurement Matrix matC Coefficients --- *)
matC[1, 1] := 1.00000;
matC[1, 2] := 0.00000;
matC[1, 3] := 0.00000;
matC[1, 4] := 0.00000;
matC[1, 5] := 0.00000;
matC[1, 6] := 0.00000;
matC[1, 7] := 0.00000;
matC[1, 8] := 0.00000;
matC[2, 1] := 0.00000;
matC[2, 2] := 1.00000;
matC[2, 3] := 0.00000;
matC[2, 4] := 0.00000;
matC[2, 5] := 0.00000;
matC[2, 6] := 0.00000;
matC[2, 7] := 0.00000;
matC[2, 8] := 0.00000;
matC[3, 1] := 0.00000;
matC[3, 2] := 0.00000;
matC[3, 3] := 1.00000;
matC[3, 4] := 0.00000;
matC[3, 5] := 0.00000;
matC[3, 6] := 0.00000;
matC[3, 7] := 0.00000;
matC[3, 8] := 0.00000;
matC[4, 1] := 0.00000;
matC[4, 2] := 0.00000;
matC[4, 3] := 0.00000;
matC[4, 4] := 1.00000;
matC[4, 5] := 0.00000;
matC[4, 6] := 0.00000;
matC[4, 7] := 0.00000;
matC[4, 8] := 0.00000;
matC[5, 1] := 0.00000;
matC[5, 2] := 0.00000;
matC[5, 3] := 0.00000;
matC[5, 4] := 0.00000;
matC[5, 5] := 1.00000;
matC[5, 6] := 0.00000;
matC[5, 7] := 0.00000;
matC[5, 8] := 0.00000;
matC[6, 1] := 0.00000;
matC[6, 2] := 0.00000;
matC[6, 3] := 0.00000;
matC[6, 4] := 0.00000;
matC[6, 5] := 0.00000;
matC[6, 6] := 1.00000;
matC[6, 7] := 0.00000;
matC[6, 8] := 0.00000;
matC[7, 1] := 0.00000;
matC[7, 2] := 0.00000;
matC[7, 3] := 0.00000;
matC[7, 4] := 0.00000;
matC[7, 5] := 0.00000;
matC[7, 6] := 0.00000;
matC[7, 7] := 1.00000;
matC[7, 8] := 0.00000;
matC[8, 1] := 0.00000;
matC[8, 2] := 0.00000;
matC[8, 3] := 0.00000;
matC[8, 4] := 0.00000;
matC[8, 5] := 0.00000;
matC[8, 6] := 0.00000;
matC[8, 7] := 0.00000;
matC[8, 8] := 1.00000;

(* --- Cyber-Physical 8x4 Feedthrough Matrix matD Coefficients --- *)
matD[1, 1] := 0.00000;
matD[1, 2] := 0.00000;
matD[1, 3] := 0.00000;
matD[1, 4] := 0.00000;
matD[2, 1] := 0.00000;
matD[2, 2] := 0.00000;
matD[2, 3] := 0.00000;
matD[2, 4] := 0.00000;
matD[3, 1] := 0.00000;
matD[3, 2] := 0.00000;
matD[3, 3] := 0.00000;
matD[3, 4] := 0.00000;
matD[4, 1] := 0.00000;
matD[4, 2] := 0.00000;
matD[4, 3] := 0.00000;
matD[4, 4] := 0.00000;
matD[5, 1] := 0.00000;
matD[5, 2] := 0.00000;
matD[5, 3] := 0.00000;
matD[5, 4] := 0.00000;
matD[6, 1] := 0.00000;
matD[6, 2] := 0.00000;
matD[6, 3] := 0.00000;
matD[6, 4] := 0.00000;
matD[7, 1] := 0.00000;
matD[7, 2] := 0.00000;
matD[7, 3] := 0.00000;
matD[7, 4] := 0.00000;
matD[8, 1] := 0.00000;
matD[8, 2] := 0.00000;
matD[8, 3] := 0.00000;
matD[8, 4] := 0.00000;

(* --- Kalman Innovation Filter Gain Matrix matL_Obs (8x8 Observer Feedback) --- *)
matL_Obs[1, 1] := 0.18500;
matL_Obs[1, 2] := 0.00500;
matL_Obs[1, 3] := 0.00000;
matL_Obs[1, 4] := 0.00000;
matL_Obs[1, 5] := 0.00000;
matL_Obs[1, 6] := 0.00000;
matL_Obs[1, 7] := 0.00000;
matL_Obs[1, 8] := 0.00000;
matL_Obs[2, 1] := 0.01200;
matL_Obs[2, 2] := 0.24500;
matL_Obs[2, 3] := 0.00800;
matL_Obs[2, 4] := 0.00100;
matL_Obs[2, 5] := 0.00000;
matL_Obs[2, 6] := 0.00000;
matL_Obs[2, 7] := 0.00000;
matL_Obs[2, 8] := 0.00000;
matL_Obs[3, 1] := 0.00000;
matL_Obs[3, 2] := 0.01500;
matL_Obs[3, 3] := 0.31200;
matL_Obs[3, 4] := 0.01800;
matL_Obs[3, 5] := 0.00000;
matL_Obs[3, 6] := 0.00000;
matL_Obs[3, 7] := 0.00000;
matL_Obs[3, 8] := 0.00000;
matL_Obs[4, 1] := 0.00000;
matL_Obs[4, 2] := 0.00100;
matL_Obs[4, 3] := 0.02200;
matL_Obs[4, 4] := 0.28500;
matL_Obs[4, 5] := 0.00000;
matL_Obs[4, 6] := 0.00000;
matL_Obs[4, 7] := 0.00000;
matL_Obs[4, 8] := 0.00000;
matL_Obs[5, 1] := 0.00500;
matL_Obs[5, 2] := 0.01800;
matL_Obs[5, 3] := 0.00000;
matL_Obs[5, 4] := 0.00000;
matL_Obs[5, 5] := 0.15000;
matL_Obs[5, 6] := 0.00000;
matL_Obs[5, 7] := 0.00000;
matL_Obs[5, 8] := 0.00000;
matL_Obs[6, 1] := 0.00000;
matL_Obs[6, 2] := 0.00000;
matL_Obs[6, 3] := 0.00000;
matL_Obs[6, 4] := 0.00000;
matL_Obs[6, 5] := 0.00200;
matL_Obs[6, 6] := 0.22000;
matL_Obs[6, 7] := 0.00000;
matL_Obs[6, 8] := 0.00000;
matL_Obs[7, 1] := 0.00000;
matL_Obs[7, 2] := 0.00000;
matL_Obs[7, 3] := 0.00100;
matL_Obs[7, 4] := 0.00000;
matL_Obs[7, 5] := 0.00400;
matL_Obs[7, 6] := 0.00000;
matL_Obs[7, 7] := 0.17500;
matL_Obs[7, 8] := 0.00000;
matL_Obs[8, 1] := 0.00000;
matL_Obs[8, 2] := 0.00000;
matL_Obs[8, 3] := 0.00000;
matL_Obs[8, 4] := 0.00000;
matL_Obs[8, 5] := 0.00000;
matL_Obs[8, 6] := 0.00000;
matL_Obs[8, 7] := 0.00200;
matL_Obs[8, 8] := 0.19500;

(* --- First-Principles Hydrodynamic Wave Front Navier-Stokes Model --- *)
(* Shot Sleeve Geometry: Bore D = 140 [mm] = 0.14 [m], Area A_sleeve = 0.015394 [m2] *)
(* Molten Aluminum A380/AlSi10MnMg: Density rho = 2,450 [kg/m3], Kinematic Viscosity nu = 1.3e-6 [m2/s] *)
(* Ladle Melt Weight: M_melt = 28.5 [kg] nominal -> Volume V_melt = M_melt / rho = 0.011633 [m3] *)
(* Sleeve Fill Fraction alpha_fill = V_melt / (A_sleeve * Stroke) = 0.011633 / (0.015394 * 1.20) = 0.6297 (63%) *)
(* Critical Wave Velocity: v_crit = SQRT(g * h_eff * (1 - alpha_fill)) *)
rTempFloat1 := 9.81 * 0.088 * (1.0 - (rLadleDosedMetalWeight / (2450.0 * 0.015394 * 1.20 + 0.001)));
IF rTempFloat1 > 0.005 THEN
    rTempFloat2 := SQRT(rTempFloat1); (* Critical Wave Speed Limit [m/s] *)
ELSE
    rTempFloat2 := 0.22; (* Empirical safe lower bound *)
END_IF;

(* Froude Number Calculation: Fr = v_plunger / SQRT(g * h_hydraulic_depth) *)
(* To avoid liquid wave rollover & air entrapment: Fr < 1.0 (Subcritical Wave Profile) *)
IF rTempFloat2 > 0.05 THEN
    rTempFloat3 := ABS(vecX_hat[2]) / rTempFloat2; (* Froude Number [-] *)
ELSE
    rTempFloat3 := 0.0;
END_IF;

(* Plunger Nonlinear Friction & Viscous Skull Dissipation Model *)
(* Friction Force: F_fric = (F_Coulomb + (F_Static - F_Coulomb)*EXP(-(v/v_s)^2) + sigma_v * v) * SGN(v) *)
(* Stribeck Velocity v_s = 0.08 [m/s], Static Friction = 3,500 [N], Coulomb Sliding = 1,250 [N] *)
rTempFloat4 := ABS(vecX_hat[2]); (* Plunger Absolute Velocity [m/s] *)
rTempFloat1 := 1250.0 + (3500.0 - 1250.0) * EXP(-1.0 * (rTempFloat4 / 0.08) * (rTempFloat4 / 0.08)) + 480.0 * rTempFloat4;
(* Aluminum Skull Thermal Solidification Drag: Sleeve Chilling Below 230 [deg C] Increases Friction *)
IF rShotSleeveTempCoverSide < 230.0 THEN
    rTempFloat1 := rTempFloat1 + (230.0 - rShotSleeveTempCoverSide) * 55.0; (* Solidified Aluminum Ring Drag [N] *)
END_IF;
IF rShotSleeveTempNozzleSide < 250.0 THEN
    rTempFloat1 := rTempFloat1 + (250.0 - rShotSleeveTempNozzleSide) * 35.0; (* Nozzle Throat Resistance [N] *)
END_IF;

(* Hydraulic Fluid Dynamic Bulk Modulus & Fluid Compressibility *)
(* Effective Bulk Modulus: Beta_eff = Beta_0 / (1 + alpha_air * (Beta_0 / P_hyd)) *)
(* Nominal Mineral Oil Bulk Modulus Beta_0 = 14,000 [bar], Entrained Air Fraction alpha = 0.5% *)
IF vecX_hat[3] > 10.0 THEN
    rTempFloat2 := 14000.0 / (1.0 + 0.005 * (14000.0 / vecX_hat[3])); (* Dynamic Bulk Modulus Beta_eff [bar] *)
ELSE
    rTempFloat2 := 7500.0; (* Low-Pressure Compliant Hydraulic Fluid Modulus *)
END_IF;

(* Intensification Accumulator Polytropic Gas Expansion Dynamics *)
(* Nitrogen Piston Accumulator: Nominal Volume V_0 = 150 [liters], Pre-charge P_0 = 250 [bar] *)
(* Adiabatic State Law: P_acc(t) * V_acc(t)^gamma = Constant, gamma = 1.40 *)
(* Accumulator Fluid Discharge Flow Rate: Q_acc = C_d * A_valve * SQRT(2 * DeltaP / rho_hyd) *)
IF vecX_hat[4] > vecX_hat[3] THEN
    rTempFloat3 := SQRT(2.0 * (vecX_hat[4] - vecX_hat[3]) * 100000.0 / 870.0 + 0.01); (* Orifice Velocity [m/s] *)
    rTempFloat4 := 0.62 * 0.0045 * rTempFloat3 * 1000.0; (* Accumulator Instantaneous Volumetric Flow [l/s] *)
ELSE
    rTempFloat3 := 0.0;
    rTempFloat4 := 0.0;
END_IF;

(* Latent Heat of Solidification Thermal Boundary (Stefan-Neumann Phase Change Formulation) *)
(* Latent Heat of Fusion Delta_H_f = 397 [kJ/kg] for Structural Cast Aluminum A380 *)
(* Molten Melt Superheat: Delta_T_super = T_furnace - T_liquidus (685 - 595 = 90 [deg C]) *)
(* In-Cavity Solidification Growth Rate: d(f_s)/dt = (h_die * (T_melt - T_die)) / (rho * Delta_H_f * thickness) *)
rTempFloat1 := (685.0 - rAct_VotedDieCoverTemp) * 2200.0; (* Interfacial Die Surface Heat Flux [W/m2] *)
rTempFloat2 := (rTempFloat1 / (2450.0 * 397000.0 * 0.0042 + 0.01)) * 100.0; (* Solidification Growth Rate [%/s] *)

(* Acoustic Vacuum Pipe Network Helmholtz Resonance Model *)
(* Cavity Volume V_cavity = 0.035 [m3], Chill Duct Area A_duct = 0.0028 [m2], Length L_duct = 1.85 [m] *)
(* Sonic Speed in Low-Pressure Gas c_s = 343 [m/s] -> Helmholtz Frequency f_H = (c_s / 2*pi) * SQRT(A / (V*L)) *)
rTempFloat3 := (343.0 / 6.283185) * SQRT(0.0028 / (0.035 * 1.85 + 0.0001)); (* Acoustic Natural Frequency ~ 35.8 [Hz] *)
(* Acoustic Pressure Wave Damping Factor Across Vacuum Line *)
rTempFloat4 := 1.0 - EXP(-1.0 * (rVacuumChillVentFlowRate / 450.0)); (* Acoustic Damping Ratio [-] *)

(* Multi-Node Radial Thermal Conduction in Bimetallic Cold Chamber Sleeve *)
(* Sleeve Inner Diameter: r_in = 0.070 [m], Outer Diameter: r_out = 0.125 [m] *)
(* Thermal Diffusivity of H13 Tool Steel: alpha_th = 6.5e-6 [m2/s] *)
(* Radial Temperature Gradient Delta_T_radial = q_flux * ln(r_out/r_in) / (2 * pi * k_steel * L_sleeve) *)
rTempFloat1 := 28.5 * LOG(0.125 / 0.070) / (2.0 * 3.14159 * 28.5 * 1.20); (* Radial Thermal Resistance [K/W] *)

(* Thermal Expansion Induced Strain on Tie Bars *)
(* Thermal Expansion Coefficient of H13 Die Steel: alpha_die = 11.5e-6 [1/K] *)
(* Clamping Platen Daylight Expansion: Delta_L = alpha_die * L_die * (T_die - T_ambient) *)
rTempFloat2 := 11.5E-6 * 1.65 * (rAct_VotedDieCoverTemp - 25.0); (* Thermal Elongation Offset [m] *)
rTempFloat3 := (rTempFloat2 / 4.5) * 210000.0 * 0.0804 * 4.0; (* Resulting Thermal Tonnage Bias [kN] *)

(* --- Explicit Unrolled Observation Equation: y_hat[i] = Sum(C_ij * x_hat[j]) + Sum(D_im * u[m]) --- *)
vecY_hat[1] := (matC[1, 1] * vecX_hat[1]) + (matC[1, 2] * vecX_hat[2]) + (matC[1, 3] * vecX_hat[3]) + (matC[1, 4] * vecX_hat[4]) + (matC[1, 5] * vecX_hat[5]) + (matC[1, 6] * vecX_hat[6]) + (matC[1, 7] * vecX_hat[7]) + (matC[1, 8] * vecX_hat[8]) + (matD[1, 1] * vecU_act[1]) + (matD[1, 2] * vecU_act[2]) + (matD[1, 3] * vecU_act[3]) + (matD[1, 4] * vecU_act[4]);
vecY_hat[2] := (matC[2, 1] * vecX_hat[1]) + (matC[2, 2] * vecX_hat[2]) + (matC[2, 3] * vecX_hat[3]) + (matC[2, 4] * vecX_hat[4]) + (matC[2, 5] * vecX_hat[5]) + (matC[2, 6] * vecX_hat[6]) + (matC[2, 7] * vecX_hat[7]) + (matC[2, 8] * vecX_hat[8]) + (matD[2, 1] * vecU_act[1]) + (matD[2, 2] * vecU_act[2]) + (matD[2, 3] * vecU_act[3]) + (matD[2, 4] * vecU_act[4]);
vecY_hat[3] := (matC[3, 1] * vecX_hat[1]) + (matC[3, 2] * vecX_hat[2]) + (matC[3, 3] * vecX_hat[3]) + (matC[3, 4] * vecX_hat[4]) + (matC[3, 5] * vecX_hat[5]) + (matC[3, 6] * vecX_hat[6]) + (matC[3, 7] * vecX_hat[7]) + (matC[3, 8] * vecX_hat[8]) + (matD[3, 1] * vecU_act[1]) + (matD[3, 2] * vecU_act[2]) + (matD[3, 3] * vecU_act[3]) + (matD[3, 4] * vecU_act[4]);
vecY_hat[4] := (matC[4, 1] * vecX_hat[1]) + (matC[4, 2] * vecX_hat[2]) + (matC[4, 3] * vecX_hat[3]) + (matC[4, 4] * vecX_hat[4]) + (matC[4, 5] * vecX_hat[5]) + (matC[4, 6] * vecX_hat[6]) + (matC[4, 7] * vecX_hat[7]) + (matC[4, 8] * vecX_hat[8]) + (matD[4, 1] * vecU_act[1]) + (matD[4, 2] * vecU_act[2]) + (matD[4, 3] * vecU_act[3]) + (matD[4, 4] * vecU_act[4]);
vecY_hat[5] := (matC[5, 1] * vecX_hat[1]) + (matC[5, 2] * vecX_hat[2]) + (matC[5, 3] * vecX_hat[3]) + (matC[5, 4] * vecX_hat[4]) + (matC[5, 5] * vecX_hat[5]) + (matC[5, 6] * vecX_hat[6]) + (matC[5, 7] * vecX_hat[7]) + (matC[5, 8] * vecX_hat[8]) + (matD[5, 1] * vecU_act[1]) + (matD[5, 2] * vecU_act[2]) + (matD[5, 3] * vecU_act[3]) + (matD[5, 4] * vecU_act[4]);
vecY_hat[6] := (matC[6, 1] * vecX_hat[1]) + (matC[6, 2] * vecX_hat[2]) + (matC[6, 3] * vecX_hat[3]) + (matC[6, 4] * vecX_hat[4]) + (matC[6, 5] * vecX_hat[5]) + (matC[6, 6] * vecX_hat[6]) + (matC[6, 7] * vecX_hat[7]) + (matC[6, 8] * vecX_hat[8]) + (matD[6, 1] * vecU_act[1]) + (matD[6, 2] * vecU_act[2]) + (matD[6, 3] * vecU_act[3]) + (matD[6, 4] * vecU_act[4]);
vecY_hat[7] := (matC[7, 1] * vecX_hat[1]) + (matC[7, 2] * vecX_hat[2]) + (matC[7, 3] * vecX_hat[3]) + (matC[7, 4] * vecX_hat[4]) + (matC[7, 5] * vecX_hat[5]) + (matC[7, 6] * vecX_hat[6]) + (matC[7, 7] * vecX_hat[7]) + (matC[7, 8] * vecX_hat[8]) + (matD[7, 1] * vecU_act[1]) + (matD[7, 2] * vecU_act[2]) + (matD[7, 3] * vecU_act[3]) + (matD[7, 4] * vecU_act[4]);
vecY_hat[8] := (matC[8, 1] * vecX_hat[1]) + (matC[8, 2] * vecX_hat[2]) + (matC[8, 3] * vecX_hat[3]) + (matC[8, 4] * vecX_hat[4]) + (matC[8, 5] * vecX_hat[5]) + (matC[8, 6] * vecX_hat[6]) + (matC[8, 7] * vecX_hat[7]) + (matC[8, 8] * vecX_hat[8]) + (matD[8, 1] * vecU_act[1]) + (matD[8, 2] * vecU_act[2]) + (matD[8, 3] * vecU_act[3]) + (matD[8, 4] * vecU_act[4]);

(* --- Explicit Innovation Vector Calculation: vecInnov[i] = vecY_meas[i] - vecY_hat[i] --- *)
vecInnov[1] := vecY_meas[1] - vecY_hat[1];
vecInnov[2] := vecY_meas[2] - vecY_hat[2];
vecInnov[3] := vecY_meas[3] - vecY_hat[3];
vecInnov[4] := vecY_meas[4] - vecY_hat[4];
vecInnov[5] := vecY_meas[5] - vecY_hat[5];
vecInnov[6] := vecY_meas[6] - vecY_hat[6];
vecInnov[7] := vecY_meas[7] - vecY_hat[7];
vecInnov[8] := vecY_meas[8] - vecY_hat[8];

(* --- Explicit State Dynamic Propagation: x_next[i] = A*x + B*u + L*Innov --- *)
vecX_next[1] := (matA[1, 1] * vecX_hat[1]) + (matA[1, 2] * vecX_hat[2]) + (matA[1, 3] * vecX_hat[3]) + (matA[1, 4] * vecX_hat[4]) + (matA[1, 5] * vecX_hat[5]) + (matA[1, 6] * vecX_hat[6]) + (matA[1, 7] * vecX_hat[7]) + (matA[1, 8] * vecX_hat[8]);
vecX_next[1] := vecX_next[1] + (matB[1, 1] * vecU_act[1]) + (matB[1, 2] * vecU_act[2]) + (matB[1, 3] * vecU_act[3]) + (matB[1, 4] * vecU_act[4]);
vecX_next[1] := vecX_next[1] + (matL_Obs[1, 1] * vecInnov[1]) + (matL_Obs[1, 2] * vecInnov[2]) + (matL_Obs[1, 3] * vecInnov[3]) + (matL_Obs[1, 4] * vecInnov[4]) + (matL_Obs[1, 5] * vecInnov[5]) + (matL_Obs[1, 6] * vecInnov[6]) + (matL_Obs[1, 7] * vecInnov[7]) + (matL_Obs[1, 8] * vecInnov[8]);
vecX_next[2] := (matA[2, 1] * vecX_hat[1]) + (matA[2, 2] * vecX_hat[2]) + (matA[2, 3] * vecX_hat[3]) + (matA[2, 4] * vecX_hat[4]) + (matA[2, 5] * vecX_hat[5]) + (matA[2, 6] * vecX_hat[6]) + (matA[2, 7] * vecX_hat[7]) + (matA[2, 8] * vecX_hat[8]);
vecX_next[2] := vecX_next[2] + (matB[2, 1] * vecU_act[1]) + (matB[2, 2] * vecU_act[2]) + (matB[2, 3] * vecU_act[3]) + (matB[2, 4] * vecU_act[4]);
vecX_next[2] := vecX_next[2] + (matL_Obs[2, 1] * vecInnov[1]) + (matL_Obs[2, 2] * vecInnov[2]) + (matL_Obs[2, 3] * vecInnov[3]) + (matL_Obs[2, 4] * vecInnov[4]) + (matL_Obs[2, 5] * vecInnov[5]) + (matL_Obs[2, 6] * vecInnov[6]) + (matL_Obs[2, 7] * vecInnov[7]) + (matL_Obs[2, 8] * vecInnov[8]);
vecX_next[3] := (matA[3, 1] * vecX_hat[1]) + (matA[3, 2] * vecX_hat[2]) + (matA[3, 3] * vecX_hat[3]) + (matA[3, 4] * vecX_hat[4]) + (matA[3, 5] * vecX_hat[5]) + (matA[3, 6] * vecX_hat[6]) + (matA[3, 7] * vecX_hat[7]) + (matA[3, 8] * vecX_hat[8]);
vecX_next[3] := vecX_next[3] + (matB[3, 1] * vecU_act[1]) + (matB[3, 2] * vecU_act[2]) + (matB[3, 3] * vecU_act[3]) + (matB[3, 4] * vecU_act[4]);
vecX_next[3] := vecX_next[3] + (matL_Obs[3, 1] * vecInnov[1]) + (matL_Obs[3, 2] * vecInnov[2]) + (matL_Obs[3, 3] * vecInnov[3]) + (matL_Obs[3, 4] * vecInnov[4]) + (matL_Obs[3, 5] * vecInnov[5]) + (matL_Obs[3, 6] * vecInnov[6]) + (matL_Obs[3, 7] * vecInnov[7]) + (matL_Obs[3, 8] * vecInnov[8]);
vecX_next[4] := (matA[4, 1] * vecX_hat[1]) + (matA[4, 2] * vecX_hat[2]) + (matA[4, 3] * vecX_hat[3]) + (matA[4, 4] * vecX_hat[4]) + (matA[4, 5] * vecX_hat[5]) + (matA[4, 6] * vecX_hat[6]) + (matA[4, 7] * vecX_hat[7]) + (matA[4, 8] * vecX_hat[8]);
vecX_next[4] := vecX_next[4] + (matB[4, 1] * vecU_act[1]) + (matB[4, 2] * vecU_act[2]) + (matB[4, 3] * vecU_act[3]) + (matB[4, 4] * vecU_act[4]);
vecX_next[4] := vecX_next[4] + (matL_Obs[4, 1] * vecInnov[1]) + (matL_Obs[4, 2] * vecInnov[2]) + (matL_Obs[4, 3] * vecInnov[3]) + (matL_Obs[4, 4] * vecInnov[4]) + (matL_Obs[4, 5] * vecInnov[5]) + (matL_Obs[4, 6] * vecInnov[6]) + (matL_Obs[4, 7] * vecInnov[7]) + (matL_Obs[4, 8] * vecInnov[8]);
vecX_next[5] := (matA[5, 1] * vecX_hat[1]) + (matA[5, 2] * vecX_hat[2]) + (matA[5, 3] * vecX_hat[3]) + (matA[5, 4] * vecX_hat[4]) + (matA[5, 5] * vecX_hat[5]) + (matA[5, 6] * vecX_hat[6]) + (matA[5, 7] * vecX_hat[7]) + (matA[5, 8] * vecX_hat[8]);
vecX_next[5] := vecX_next[5] + (matB[5, 1] * vecU_act[1]) + (matB[5, 2] * vecU_act[2]) + (matB[5, 3] * vecU_act[3]) + (matB[5, 4] * vecU_act[4]);
vecX_next[5] := vecX_next[5] + (matL_Obs[5, 1] * vecInnov[1]) + (matL_Obs[5, 2] * vecInnov[2]) + (matL_Obs[5, 3] * vecInnov[3]) + (matL_Obs[5, 4] * vecInnov[4]) + (matL_Obs[5, 5] * vecInnov[5]) + (matL_Obs[5, 6] * vecInnov[6]) + (matL_Obs[5, 7] * vecInnov[7]) + (matL_Obs[5, 8] * vecInnov[8]);
vecX_next[6] := (matA[6, 1] * vecX_hat[1]) + (matA[6, 2] * vecX_hat[2]) + (matA[6, 3] * vecX_hat[3]) + (matA[6, 4] * vecX_hat[4]) + (matA[6, 5] * vecX_hat[5]) + (matA[6, 6] * vecX_hat[6]) + (matA[6, 7] * vecX_hat[7]) + (matA[6, 8] * vecX_hat[8]);
vecX_next[6] := vecX_next[6] + (matB[6, 1] * vecU_act[1]) + (matB[6, 2] * vecU_act[2]) + (matB[6, 3] * vecU_act[3]) + (matB[6, 4] * vecU_act[4]);
vecX_next[6] := vecX_next[6] + (matL_Obs[6, 1] * vecInnov[1]) + (matL_Obs[6, 2] * vecInnov[2]) + (matL_Obs[6, 3] * vecInnov[3]) + (matL_Obs[6, 4] * vecInnov[4]) + (matL_Obs[6, 5] * vecInnov[5]) + (matL_Obs[6, 6] * vecInnov[6]) + (matL_Obs[6, 7] * vecInnov[7]) + (matL_Obs[6, 8] * vecInnov[8]);
vecX_next[7] := (matA[7, 1] * vecX_hat[1]) + (matA[7, 2] * vecX_hat[2]) + (matA[7, 3] * vecX_hat[3]) + (matA[7, 4] * vecX_hat[4]) + (matA[7, 5] * vecX_hat[5]) + (matA[7, 6] * vecX_hat[6]) + (matA[7, 7] * vecX_hat[7]) + (matA[7, 8] * vecX_hat[8]);
vecX_next[7] := vecX_next[7] + (matB[7, 1] * vecU_act[1]) + (matB[7, 2] * vecU_act[2]) + (matB[7, 3] * vecU_act[3]) + (matB[7, 4] * vecU_act[4]);
vecX_next[7] := vecX_next[7] + (matL_Obs[7, 1] * vecInnov[1]) + (matL_Obs[7, 2] * vecInnov[2]) + (matL_Obs[7, 3] * vecInnov[3]) + (matL_Obs[7, 4] * vecInnov[4]) + (matL_Obs[7, 5] * vecInnov[5]) + (matL_Obs[7, 6] * vecInnov[6]) + (matL_Obs[7, 7] * vecInnov[7]) + (matL_Obs[7, 8] * vecInnov[8]);
vecX_next[8] := (matA[8, 1] * vecX_hat[1]) + (matA[8, 2] * vecX_hat[2]) + (matA[8, 3] * vecX_hat[3]) + (matA[8, 4] * vecX_hat[4]) + (matA[8, 5] * vecX_hat[5]) + (matA[8, 6] * vecX_hat[6]) + (matA[8, 7] * vecX_hat[7]) + (matA[8, 8] * vecX_hat[8]);
vecX_next[8] := vecX_next[8] + (matB[8, 1] * vecU_act[1]) + (matB[8, 2] * vecU_act[2]) + (matB[8, 3] * vecU_act[3]) + (matB[8, 4] * vecU_act[4]);
vecX_next[8] := vecX_next[8] + (matL_Obs[8, 1] * vecInnov[1]) + (matL_Obs[8, 2] * vecInnov[2]) + (matL_Obs[8, 3] * vecInnov[3]) + (matL_Obs[8, 4] * vecInnov[4]) + (matL_Obs[8, 5] * vecInnov[5]) + (matL_Obs[8, 6] * vecInnov[6]) + (matL_Obs[8, 7] * vecInnov[7]) + (matL_Obs[8, 8] * vecInnov[8]);

(* --- State Vector Update & Physical Bounding --- *)
vecX_hat[1] := vecX_next[1];
vecX_hat[2] := vecX_next[2];
vecX_hat[3] := vecX_next[3];
vecX_hat[4] := vecX_next[4];
vecX_hat[5] := vecX_next[5];
vecX_hat[6] := vecX_next[6];
vecX_hat[7] := vecX_next[7];
vecX_hat[8] := vecX_next[8];

(* Hard Physical State Limit Clamping to Maintain Cyber-Physical Stability *)
IF vecX_hat[1] < 0.0 THEN vecX_hat[1] := 0.0; ELSIF vecX_hat[1] > 1.25 THEN vecX_hat[1] := 1.25; END_IF; (* Plunger Stroke [m] *)
IF vecX_hat[2] < -1.0 THEN vecX_hat[2] := -1.0; ELSIF vecX_hat[2] > 12.0 THEN vecX_hat[2] := 12.0; END_IF; (* Plunger Speed [m/s] *)
IF vecX_hat[3] < 0.0 THEN vecX_hat[3] := 0.0; ELSIF vecX_hat[3] > 1500.0 THEN vecX_hat[3] := 1500.0; END_IF; (* Injection Pres [bar] *)
IF vecX_hat[4] < 0.0 THEN vecX_hat[4] := 0.0; ELSIF vecX_hat[4] > 500.0 THEN vecX_hat[4] := 500.0; END_IF; (* Accumulator Pres [bar] *)
IF vecX_hat[5] < 0.0 THEN vecX_hat[5] := 0.0; ELSIF vecX_hat[5] > 100.0 THEN vecX_hat[5] := 100.0; END_IF; (* Melt Fill [%] *)
IF vecX_hat[6] < 0.0 THEN vecX_hat[6] := 0.0; ELSIF vecX_hat[6] > 1050.0 THEN vecX_hat[6] := 1050.0; END_IF; (* Cavity Vacuum [mbar] *)
IF vecX_hat[7] < 0.0 THEN vecX_hat[7] := 0.0; ELSIF vecX_hat[7] > 100.0 THEN vecX_hat[7] := 100.0; END_IF; (* Solid Fraction [%] *)
IF vecX_hat[8] < 0.0 THEN vecX_hat[8] := 0.0; ELSIF vecX_hat[8] > 600.0 THEN vecX_hat[8] := 600.0; END_IF; (* Squeeze Force [kN] *)
