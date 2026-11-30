# phase2_statespace.py

def get_phase2():
    return """(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & MELT RHEOLOGY === *)

(* ---------------------------------------------------------------------------------------------- *)
(* NON-NEWTONIAN CROSS-WLF PET MELT RHEOLOGY & HOT RUNNER PRESSURE DROP EVALUATION               *)
(* ---------------------------------------------------------------------------------------------- *)
(* Calculate total volumetric injection flow rate Q_inj [cm3/s] *)
(* Q = v_piston [mm/s] * A_bore [cm2] * 0.1 [cm/mm] *)
rTempCalc1 := x_State[1] * rHydrPistonArea_cm2 * 0.1; (* Total flow [cm3/s] *)
IF rTempCalc1 < 0.1 THEN
    rTempCalc1 := 0.1; (* Prevent division by zero during dwell / recovery *)
END_IF;

(* Flow rate per individual preform cavity (96-cavity balanced tool) *)
rTempCalc2 := rTempCalc1 / 96.0; (* Volumetric flow per cavity [cm3/s] *)

(* Apparent shear rate in thermal gate nozzle orifice [1/s] *)
(* gamma_dot_wall = ((3n + 1)/(4n)) * (4 * Q_cav / (pi * R^3)) *)
rMeltShearRateInstant_s1 := ((3.0 * rCrossWLF_n_Index + 1.0) / (4.0 * rCrossWLF_n_Index)) *
                            ((4.0 * (rTempCalc2 * 1.0E-6)) / (3.14159265 * ((rGateOrificeRadius_mm * 1.0E-3) * (rGateOrificeRadius_mm * 1.0E-3) * (rGateOrificeRadius_mm * 1.0E-3))));

IF rMeltShearRateInstant_s1 < 10.0 THEN
    rMeltShearRateInstant_s1 := 10.0;
END_IF;

(* Temperature conversion to absolute Kelvin [K] *)
rTempCalc3 := x_State[3] + 273.15; (* Manifold melt temperature [K] *)

(* Cross-WLF Glass Transition Shift with Hydrostatic Pressure: T*(P) = D2 + D3 * P *)
rTempCalc4 := rCrossWLF_D2_K + (rCrossWLF_D3_KPa * (rVotedCavityPress_bar * 1.0E5));

(* WLF Free-Volume Parameter A2(P) = A2_0 + D3 * P *)
rTempCalc1 := rCrossWLF_A2_0 + (rCrossWLF_D3_KPa * (rVotedCavityPress_bar * 1.0E5));

(* WLF Shift Exponent Calculation *)
IF (rTempCalc1 + (rTempCalc3 - rTempCalc4)) > 1.0 THEN
    rTempCalc2 := (-rCrossWLF_A1 * (rTempCalc3 - rTempCalc4)) / (rTempCalc1 + (rTempCalc3 - rTempCalc4));
    (* Numerical clamp to prevent EXP overflow *)
    IF rTempCalc2 > 20.0 THEN
        rTempCalc2 := 20.0;
    ELSIF rTempCalc2 < -40.0 THEN
        rTempCalc2 := -40.0;
    END_IF;
    rMeltViscosityInstant_Pas := rCrossWLF_D1_Pas * EXP(rTempCalc2);
ELSE
    rMeltViscosityInstant_Pas := 120.0;
END_IF;

(* Cross Model Shear-Thinning Viscosity Attenuation *)
(* eta = eta_0 / (1.0 + (eta_0 * gamma_dot / tau_star)^(1 - n)) *)
rTempCalc1 := (rMeltViscosityInstant_Pas * rMeltShearRateInstant_s1) / rCrossWLF_TauStar_Pa;
IF rTempCalc1 > 0.001 THEN
    (* Exponentiation approximation: y = x^(1-n) *)
    rTempCalc2 := EXP((1.0 - rCrossWLF_n_Index) * LN(rTempCalc1));
    rMeltViscosityInstant_Pas := rMeltViscosityInstant_Pas / (1.0 + rTempCalc2);
END_IF;

(* Physical clamp on PET shear viscosity [5.0..800.0 Pa.s] *)
IF rMeltViscosityInstant_Pas < 5.0 THEN
    rMeltViscosityInstant_Pas := 5.0;
ELSIF rMeltViscosityInstant_Pas > 800.0 THEN
    rMeltViscosityInstant_Pas := 800.0;
END_IF;

(* Dynamic Wall Shear Stress: tau_wall = eta * gamma_dot *)
rTempCalc1 := rMeltViscosityInstant_Pas * rMeltShearRateInstant_s1; (* [Pa] *)

(* Gate Orifice Pressure Drop: Delta_P = 2 * (L / R) * tau_wall * 1E-5 [bar] *)
rMeltPressureDropNozzle_bar := 2.0 * (rGateLandLength_mm / rGateOrificeRadius_mm) * rTempCalc1 * 1.0E-5;
IF rMeltPressureDropNozzle_bar < 0.0 THEN
    rMeltPressureDropNozzle_bar := 0.0;
ELSIF rMeltPressureDropNozzle_bar > 450.0 THEN
    rMeltPressureDropNozzle_bar := 450.0;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* DISCRETE STATE-SPACE PROPAGATION: x[k+1] = A * x[k] + B * u[k]                                 *)
(* ---------------------------------------------------------------------------------------------- *)
(* Assemble state vector x[k] from plant telemetry *)
x_State[1] := rInjectionSpeedSP_mms * (rServoValveFlowCmd_pct / 100.0); (* Piston velocity [mm/s] *)
x_State[2] := rVotedCavityPress_bar;                                   (* Cavity melt pressure [bar] *)
x_State[3] := rManifoldTempSP_degC;                                    (* Manifold block temp [deg C] *)
x_State[4] := rEstimatedPreformSkinTemp_degC;                          (* Preform skin temp [deg C] *)

(* Assemble actuation vector u[k] *)
u_Control[1] := rServoValveFlowCmd_pct;      (* Proportional flow command [%] *)
u_Control[2] := rServoValvePressCmd_bar;     (* Hydraulic pressure command [bar] *)
u_Control[3] := arrBridgeManifoldPower_pct[1]; (* Representative manifold heater power [%] *)
u_Control[4] := rActualMoldWaterFlow_Lmin;   (* Chilled water circuit flow [L/min] *)

(* Dynamic Adaptation of Matrix A terms based on evaluated PET viscosity *)
A_Matrix[1, 2] := -0.0035 * (rMeltViscosityInstant_Pas / 142.5);
A_Matrix[2, 1] := 0.8540 * (rMeltBulkModulus_bar / 14500.0);

(* Explicit Unrolled Multiplication: Row 1 (Injection Piston Velocity) *)
x_StateNext[1] := (A_Matrix[1, 1] * x_State[1]) +
                  (A_Matrix[1, 2] * x_State[2]) +
                  (A_Matrix[1, 3] * x_State[3]) +
                  (A_Matrix[1, 4] * x_State[4]) +
                  (B_Matrix[1, 1] * u_Control[1]) +
                  (B_Matrix[1, 2] * u_Control[2]) +
                  (B_Matrix[1, 3] * u_Control[3]) +
                  (B_Matrix[1, 4] * u_Control[4]);

(* Explicit Unrolled Multiplication: Row 2 (Mold Cavity Melt Pressure) *)
x_StateNext[2] := (A_Matrix[2, 1] * x_State[1]) +
                  (A_Matrix[2, 2] * x_State[2]) +
                  (A_Matrix[2, 3] * x_State[3]) +
                  (A_Matrix[2, 4] * x_State[4]) +
                  (B_Matrix[2, 1] * u_Control[1]) +
                  (B_Matrix[2, 2] * u_Control[2]) +
                  (B_Matrix[2, 3] * u_Control[3]) +
                  (B_Matrix[2, 4] * u_Control[4]);

(* Explicit Unrolled Multiplication: Row 3 (Hot Runner Manifold Temperature) *)
x_StateNext[3] := (A_Matrix[3, 1] * x_State[1]) +
                  (A_Matrix[3, 2] * x_State[2]) +
                  (A_Matrix[3, 3] * x_State[3]) +
                  (A_Matrix[3, 4] * x_State[4]) +
                  (B_Matrix[3, 1] * u_Control[1]) +
                  (B_Matrix[3, 2] * u_Control[2]) +
                  (B_Matrix[3, 3] * u_Control[3]) +
                  (B_Matrix[3, 4] * u_Control[4]);

(* Explicit Unrolled Multiplication: Row 4 (Preform Skin Temperature) *)
x_StateNext[4] := (A_Matrix[4, 1] * x_State[1]) +
                  (A_Matrix[4, 2] * x_State[2]) +
                  (A_Matrix[4, 3] * x_State[3]) +
                  (A_Matrix[4, 4] * x_State[4]) +
                  (B_Matrix[4, 1] * u_Control[1]) +
                  (B_Matrix[4, 2] * u_Control[2]) +
                  (B_Matrix[4, 3] * u_Control[3]) +
                  (B_Matrix[4, 4] * u_Control[4]);

(* Output Vector Observation: y[k] = C * x_next[k] + D * u[k] *)
y_Output[1] := (C_Matrix[1, 1] * x_StateNext[1]) + (C_Matrix[1, 2] * x_StateNext[2]) +
               (C_Matrix[1, 3] * x_StateNext[3]) + (C_Matrix[1, 4] * x_StateNext[4]) +
               (D_Matrix[1, 1] * u_Control[1]) + (D_Matrix[1, 2] * u_Control[2]) +
               (D_Matrix[1, 3] * u_Control[3]) + (D_Matrix[1, 4] * u_Control[4]);

y_Output[2] := (C_Matrix[2, 1] * x_StateNext[1]) + (C_Matrix[2, 2] * x_StateNext[2]) +
               (C_Matrix[2, 3] * x_StateNext[3]) + (C_Matrix[2, 4] * x_StateNext[4]) +
               (D_Matrix[2, 1] * u_Control[1]) + (D_Matrix[2, 2] * u_Control[2]) +
               (D_Matrix[2, 3] * u_Control[3]) + (D_Matrix[2, 4] * u_Control[4]);

y_Output[3] := (C_Matrix[3, 1] * x_StateNext[1]) + (C_Matrix[3, 2] * x_StateNext[2]) +
               (C_Matrix[3, 3] * x_StateNext[3]) + (C_Matrix[3, 4] * x_StateNext[4]) +
               (D_Matrix[3, 1] * u_Control[1]) + (D_Matrix[3, 2] * u_Control[2]) +
               (D_Matrix[3, 3] * u_Control[3]) + (D_Matrix[3, 4] * u_Control[4]);

y_Output[4] := (C_Matrix[4, 1] * x_StateNext[1]) + (C_Matrix[4, 2] * x_StateNext[2]) +
               (C_Matrix[4, 3] * x_StateNext[3]) + (C_Matrix[4, 4] * x_StateNext[4]) +
               (D_Matrix[4, 1] * u_Control[1]) + (D_Matrix[4, 2] * u_Control[2]) +
               (D_Matrix[4, 3] * u_Control[3]) + (D_Matrix[4, 4] * u_Control[4]);

(* Observer Skin Temperature Update with Mold Contact Heat Flux *)
IF (nFSM_State = 8) OR (nFSM_State = 9) OR (nFSM_State = 10) OR (nFSM_State = 11) THEN
    (* Intensive turbulent water contact chilling inside robot take-out tubes *)
    (* Heat Flux q = h * (T_skin - T_water) *)
    rTempCalc1 := rMoldChilledWaterHeatTrans_Wm2K * (x_StateNext[4] - rActualMoldWaterTemp_degC);
    (* Temperature drop rate dT/dt = q / (rho * cp * (t_wall / 2)) *)
    rTempCalc2 := rTempCalc1 / (rPetDensitySolid_gcm3 * 1000.0 * rPetHeatCapacity_JkgK * ((rPreformWallThickness_mm * 1.0E-3) * 0.5));
    rEstimatedPreformSkinTemp_degC := x_StateNext[4] - (rTempCalc2 * rDeltaT_Scan_s);
    IF rEstimatedPreformSkinTemp_degC < rActualMoldWaterTemp_degC THEN
        rEstimatedPreformSkinTemp_degC := rActualMoldWaterTemp_degC;
    END_IF;
ELSIF nFSM_State = 3 THEN
    (* Fresh molten PET injected into cavity at 285 deg C *)
    rEstimatedPreformSkinTemp_degC := 0.95 * rEstimatedPreformSkinTemp_degC + 0.05 * rHotRunnerTempSP_degC;
ELSE
    rEstimatedPreformSkinTemp_degC := x_StateNext[4];
END_IF;
"""
