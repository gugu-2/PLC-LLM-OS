# scratch/cleanroom_p3_observer.py
"""
Phase 3: First-Principles Cyber-Physical Observer, 8x8 State-Space Matrices,
Psychrometric Thermodynamics, 120 FFU Plenum Aerodynamics, and AMC Scrubber Adsorption
System: Semiconductor Class 1 / ISO 3 Cleanroom Precision Environmental Control System
"""

def generate_observer():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & PSYCHROMETRIC OBSERVER                             *)")
    a("(* ==================================================================================================================== *)")
    a("(* State-space representation:                                                                                         *)")
    a("(*   x[k+1] = A * x[k] + B * u[k]                                                                                      *)")
    a("(*   y[k]   = C * x[k] + D * u[k]                                                                                      *)")
    a("(*   x_hat[k] = x_pred[k] + L * (y_meas[k] - y_pred[k])                                                                *)")
    a("(*                                                                                                                     *)")
    a("(* State Vector x[8]:                                                                                                  *)")
    a("(*   x[0] = e_Tbay   : Litho bay air temperature error [deg C]                                                         *)")
    a("(*   x[1] = e_Wbay   : Absolute humidity moisture ratio error [g/kg]                                                   *)")
    a("(*   x[2] = e_Pbay   : Litho bay room overpressure error [Pa]                                                          *)")
    a("(*   x[3] = e_Pplen  : Recirculation plenum static pressure error [Pa]                                                 *)")
    a("(*   x[4] = e_Vface  : Supply air laminar face velocity error [m/s]                                                    *)")
    a("(*   x[5] = e_Tcoil  : Chilled water cooling coil surface temperature error [deg C]                                    *)")
    a("(*   x[6] = e_Treheat: SCR thyristor reheat coil thermal discharge error [deg C]                                       *)")
    a("(*   x[7] = e_AMC    : Scrubber chemisorbent bed volatile contaminant load [ppb]                                       *)")
    a("(*                                                                                                                     *)")
    a("(* Control Vector u[6]:                                                                                                *)")
    a("(*   u[0] = u_ChilledWater_Primary : Primary cooling valve demand [%] (0 to 100)                                       *)")
    a("(*   u[1] = u_ChilledWater_Trim    : Fast trim cooling valve demand [%] (0 to 100)                                     *)")
    a("(*   u[2] = u_SCR_Reheat           : Electric reheat thyristor power [%] (0 to 100)                                    *)")
    a("(*   u[3] = u_Ultrasonic_Mist      : Ultrasonic humidifier generator [%] (0 to 100)                                    *)")
    a("(*   u[4] = u_FFU_MasterSpeed      : Recirculation FFU array speed [rpm] (300 to 1800)                                 *)")
    a("(*   u[5] = u_MAU_FreshAirDamper   : Fresh air cascade damper position [%] (0 to 100)                                  *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* First-Scan Power-Up Initialization of Model Matrices (Ts = 0.010 s) *)")
    a("IF NOT bInitExecuted THEN")
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    a("    (* 8x8 STATE TRANSITION MATRIX A                                                                        *)")
    a("    (* ---------------------------------------------------------------------------------------------------- *)")

    # A Matrix 8x8
    a_mat = [
        # Row 0: Litho bay temp error
        [0.98850,  0.00120,  0.00010,  0.00040, -0.01250,  0.01520,  0.01840,  0.00000],
        # Row 1: Absolute humidity error
        [0.00040,  0.99120,  0.00000,  0.00000, -0.00450, -0.00820,  0.00000,  0.00000],
        # Row 2: Bay room overpressure error
        [0.00020,  0.00000,  0.96500,  0.04250,  0.01800,  0.00000,  0.00000,  0.00000],
        # Row 3: Plenum static pressure error
        [0.00000,  0.00000,  0.01200,  0.95200, -0.03800,  0.00000,  0.00000,  0.00000],
        # Row 4: Supply air laminar velocity error
        [-0.00100, 0.00000,  0.00350,  0.01450,  0.96800,  0.00000,  0.00000,  0.00000],
        # Row 5: Cooling coil surface temp error
        [0.00450,  0.00200,  0.00000,  0.00000,  0.00850,  0.94500, -0.00120,  0.00000],
        # Row 6: Reheat discharge temp error
        [0.00250,  0.00000,  0.00000,  0.00000, -0.00620, -0.00250,  0.93200,  0.00000],
        # Row 7: AMC breakthrough load error
        [0.00000,  0.00010,  0.00000,  0.00000,  0.00550,  0.00000,  0.00000,  0.98200]
    ]

    a_comments = [
        "Litho Bay Air Temperature Dynamics [deg C]",
        "Bay Moisture Humidity Ratio Dynamics [g/kg]",
        "Litho Bay Overpressure Cascading [Pa]",
        "Recirculation Plenum Static Pressure Dynamics [Pa]",
        "Supply Air Laminar Face Velocity Dynamics [m/s]",
        "Chilled Water Cooling Coil Boundary Layer [deg C]",
        "SCR Thyristor Reheat Thermal Inertia [deg C]",
        "AMC Chemisorbent Adsorption Breakthrough [ppb]"
    ]

    for i in range(8):
        a(f"    (* Row {i}: {a_comments[i]} *)")
        for j in range(8):
            a(f"    rMatrix_A[{i},{j}] := {a_mat[i][j]:.5f};")
        a("")

    # B Matrix 8x6
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    a("    (* 8x6 CONTROL INPUT COUPLING MATRIX B                                                                  *)")
    a("    (* Inputs: u0=PrimaryCW [%], u1=TrimCW [%], u2=Reheat [%], u3=Mist [%], u4=FFU [rpm], u5=MAU [%]      *)")
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    b_mat = [
        # x0: Bay Temp
        [-0.01450, -0.00620,  0.01850, -0.00080, -0.00015,  0.00050],
        # x1: Humidity Ratio
        [-0.00820, -0.00350,  0.00000,  0.02450, -0.00005,  0.00180],
        # x2: Room Pressure
        [ 0.00000,  0.00000,  0.00000,  0.00000,  0.01250,  0.04800],
        # x3: Plenum Pressure
        [ 0.00000,  0.00000,  0.00000,  0.00000,  0.06500, -0.01500],
        # x4: Air Velocity
        [ 0.00000,  0.00000,  0.00000,  0.00000,  0.00085,  0.00012],
        # x5: Cooling Coil Temp
        [-0.04500, -0.02200,  0.00000,  0.00000, -0.00050,  0.00250],
        # x6: Reheat Temp
        [ 0.00000,  0.00000,  0.05500,  0.00000, -0.00080,  0.00000],
        # x7: AMC Load
        [ 0.00000,  0.00000,  0.00000,  0.00000,  0.00025, -0.01800]
    ]

    for i in range(8):
        a(f"    (* Input coupling for state x[{i}] *)")
        for j in range(6):
            a(f"    rMatrix_B[{i},{j}] := {b_mat[i][j]:.5f};")
        a("")

    # C Matrix 6x8
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    a("    (* 6x8 OUTPUT OBSERVATION MATRIX C                                                                      *)")
    a("    (* Outputs: y0=Temp [deg C], y1=RH [%RH], y2=Press [Pa], y3=Vel [m/s], y4=Plenum [Pa], y5=AMC [ppb]    *)")
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    c_mat = [
        # y0: Bay Temperature
        [1.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.04500,  0.06200,  0.00000],
        # y1: Bay Relative Humidity
        [-1.85000, 6.25000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        # y2: Bay Overpressure
        [0.00000,  0.00000,  1.00000,  0.01800,  0.00000,  0.00000,  0.00000,  0.00000],
        # y3: Supply Air Velocity
        [0.00000,  0.00000,  0.00000,  0.00000,  1.00000,  0.00000,  0.00000,  0.00000],
        # y4: Plenum Static Pressure
        [0.00000,  0.00000,  0.00000,  1.00000, -0.02500,  0.00000,  0.00000,  0.00000],
        # y5: AMC Outlet Concentration
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  1.00000]
    ]

    for i in range(6):
        a(f"    (* Observation mapping for output y[{i}] *)")
        for j in range(8):
            a(f"    rMatrix_C[{i},{j}] := {c_mat[i][j]:.5f};")
        a("")

    # D Matrix 6x6
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    a("    (* 6x6 DIRECT FEEDTHROUGH MATRIX D                                                                      *)")
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(6):
        for j in range(6):
            val = 0.00000
            if i == 2 and j == 5:
                val = 0.00500 # MAU damper slight direct pressure impulse
            a(f"    rMatrix_D[{i},{j}] := {val:.5f};")
    a("")

    # L Matrix 8x6 (Kalman Observer Innovation Gains)
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    a("    (* 8x6 KALMAN OBSERVER INNOVATION GAIN MATRIX L                                                         *)")
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    l_mat = [
        # x0: Temp error
        [0.34500, -0.01200,  0.00050,  0.00250,  0.00000,  0.00000],
        # x1: Humidity error
        [-0.01500, 0.41200,  0.00000,  0.00100,  0.00000,  0.00000],
        # x2: Room pressure error
        [0.00000,  0.00000,  0.48500,  0.01500,  0.03500,  0.00000],
        # x3: Plenum pressure error
        [0.00000,  0.00000,  0.02200, -0.01800,  0.51200,  0.00000],
        # x4: Velocity error
        [-0.00200, 0.00000,  0.00800,  0.38500,  0.01200,  0.00000],
        # x5: Cooling coil temp
        [0.18500,  0.04500,  0.00000,  0.00500,  0.00000,  0.00000],
        # x6: Reheat temp
        [0.21000, -0.00500,  0.00000, -0.00800,  0.00000,  0.00000],
        # x7: AMC load
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.42500]
    ]

    for i in range(8):
        a(f"    (* Kalman gain for state x[{i}] *)")
        for j in range(6):
            a(f"    rMatrix_L[{i},{j}] := {l_mat[i][j]:.5f};")
        a("")

    # MPC Weight Matrices initialization
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    a("    (* MPC QUADRATIC COST WEIGHT VECTORS (DIAGONAL APPROXIMATIONS)                                          *)")
    a("    (* ---------------------------------------------------------------------------------------------------- *)")
    q_weights = [150.0, 85.0, 60.0, 25.0, 45.0, 10.0, 15.0, 40.0]
    r_weights = [0.85, 0.45, 0.65, 0.50, 0.12, 0.35]
    p_weights = [350.0, 190.0, 120.0, 50.0, 90.0, 20.0, 30.0, 80.0]
    s_weights = [1.20, 0.60, 0.90, 0.75, 0.25, 0.50]

    for i in range(8):
        a(f"    rWeight_Q_State[{i}] := {q_weights[i]:.2f}; (* Penalty for x[{i}] *)")
        a(f"    rWeight_P_Terminal[{i}] := {p_weights[i]:.2f}; (* Terminal penalty for x[{i}] *)")
    for i in range(6):
        a(f"    rWeight_R_Actuator[{i}] := {r_weights[i]:.2f}; (* Effort penalty for u[{i}] *)")
        a(f"    rWeight_S_SlewRate[{i}] := {s_weights[i]:.2f}; (* Slew penalty for u[{i}] *)")
    a("")

    # Actuator limits
    a("    (* Physical Actuator Box Bounds & Slew Limits *)")
    a("    rControlVector_u_min[0] := 0.0;   rControlVector_u_max[0] := 100.0; rControlVector_du_max[0] := 2.50; (* Primary CW Valve [%] *)")
    a("    rControlVector_u_min[1] := 0.0;   rControlVector_u_max[1] := 100.0; rControlVector_du_max[1] := 5.00; (* Trim CW Valve [%] *)")
    a("    rControlVector_u_min[2] := 0.0;   rControlVector_u_max[2] := 100.0; rControlVector_du_max[2] := 4.00; (* Reheat SCR [%] *)")
    a("    rControlVector_u_min[3] := 0.0;   rControlVector_u_max[3] := 100.0; rControlVector_du_max[3] := 3.50; (* Ultrasonic Mist [%] *)")
    a("    rControlVector_u_min[4] := 300.0; rControlVector_u_max[4] := 1800.0; rControlVector_du_max[4] := 25.0; (* FFU Speed [rpm] *)")
    a("    rControlVector_u_min[5] := 5.0;   rControlVector_u_max[5] := 100.0; rControlVector_du_max[5] := 2.00; (* MAU Fresh Damper [%] *)")
    a("")

    # 120 FFU Zone aerodynamic conductance initialization
    a("    (* 120 FFU Aerodynamic Conductances for 8 Plenum Zones (15 Fans per Zone) *)")
    for i in range(1, 9):
        a(f"    rFFU_ZoneTrim_rpm[{i}] := 0.0;")
        a(f"    rFFU_ConductanceMatrix[{i}] := {145.0 + (i * 2.5):.2f}; (* Conductance [m3/h/Pa] *)")
        a(f"    rULPA_FilterFlowResistance[{i}] := {0.245 + (i * 0.008):.4f}; (* Darcy resistance [Pa/(m/s)] *)")
        a(f"    rFFU_PlenumBalancingIntegrator[{i}] := 0.0;")
    a("")
    a("    bInitExecuted := TRUE;")
    a("END_IF;")
    a("")

    # Psychrometric equations
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* FIRST-PRINCIPLES PSYCHROMETRIC MOIST AIR THERMODYNAMICS & ENTHALPY BALANCE                           *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Ambient dry air density calculation using ideal gas relation for moist cleanroom air:                *)")
    a("(*   rho = (P_atm * 1000.0) / (R_spec * (T_bay + 273.15)) [kg/m3]                                        *)")
    a("(* Absolute humidity ratio W:                                                                            *)")
    a("(*   W = 621.98 * (P_vapor / (P_atm - P_vapor)) [g/kg dry air]                                          *)")
    a("(* Specific moist air enthalpy h:                                                                       *)")
    a("(*   h = 1.006 * T + (W / 1000.0) * (2501.0 + 1.86 * T) [kJ/kg]                                         *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("rAirDensity_kgm3 := (rAtmosphericPressure_kPa * 1000.0) / (287.058 * (rVoted_BayTemperature_degC + 273.15));")
    a("rAirDensity_kgm3 := LIMIT(1.050, rAirDensity_kgm3, 1.350);")
    a("")
    a("(* Supply Air Moisture Content & Enthalpy *)")
    a("IF (rAtmosphericPressure_kPa > rActualVaporPress_kPa + 1.0) THEN")
    a("    rHumidityRatio_Bay_gkg := 621.98 * (rActualVaporPress_kPa / (rAtmosphericPressure_kPa - rActualVaporPress_kPa));")
    a("ELSE")
    a("    rHumidityRatio_Bay_gkg := 7.050; (* Standard 21 deg C, 45% RH baseline *)")
    a("END_IF;")
    a("rHumidityRatio_Bay_gkg := LIMIT(2.00, rHumidityRatio_Bay_gkg, 20.00);")
    a("")
    a("rSpecificEnthalpy_Bay_kJkg := (1.006 * rVoted_BayTemperature_degC) + ((rHumidityRatio_Bay_gkg / 1000.0) * (2501.0 + (1.86 * rVoted_BayTemperature_degC)));")
    a("")
    a("(* Lithography Stepper Thermal Tool Load Estimation (ASML Twinscan Sensible Load ~ 28.5 kW) *)")
    a("rSensibleHeatLoad_kW := 28.50 + (0.015 * rVoted_AirVelocity_mps * 3600.0 * 0.25);")
    a("rLatentMoistureLoad_kgh := 0.450; (* Gowned operator metabolic transpiration in litho bay [kg/h] *)")
    a("")

    # 120 FFU Dynamic Balancing Across 8 Groups
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 120 EC FAN FILTER UNIT (FFU) PLENUM STATIC PRESSURE BALANCING & ULPA FLOW RESISTANCE                 *)")
    a("(* Darcy-Forchheimer aerodynamic pressure drop: Delta_P = R_Darcy * V_face + Beta * V_face^2            *)")
    a("(* Dynamic integral balance loop adjusting trim RPM for each of the 8 FFU zones                         *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        a(f"(* FFU Zone {i} Aerodynamic Resistance and Static Balancing *)")
        a(f"rScratchDiff := rDiffPress_ULPA_Bank{i}_Pa - (rULPA_FilterFlowResistance[{i}] * rVoted_AirVelocity_mps * 350.0);")
        a(f"rFFU_PlenumBalancingIntegrator[{i}] := rFFU_PlenumBalancingIntegrator[{i}] + (rScratchDiff * 0.0015 * (rPLCScanCycleTimeMs / 1000.0));")
        a(f"rFFU_PlenumBalancingIntegrator[{i}] := LIMIT(-50.0, rFFU_PlenumBalancingIntegrator[{i}], 50.0);")
        a(f"rFFU_ZoneTrim_rpm[{i}] := -0.35 * rScratchDiff - rFFU_PlenumBalancingIntegrator[{i}];")
        a(f"rFFU_ZoneTrim_rpm[{i}] := LIMIT(-80.0, rFFU_ZoneTrim_rpm[{i}], 80.0);")
        a("")

    # AMC Chemical Scrubber Adsorption & Breakthrough Dynamics
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* AIRBORNE MOLECULAR CONTAMINATION (AMC) CHEMICAL SCRUBBER ADSORPTION BREAKTHROUGH DYNAMICS           *)")
    a("(* Wheeler-Jonas model: Bed saturation fraction theta propagation: dTheta/dt = k_a * C_in * (1 - Theta)  *)")
    a("(* Bypass damper modulating regulation when chemisorbent media approaches saturation                   *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("IF (rAMC_Acid_Inlet_ppb > 0.010) THEN")
    a("    rScratchDiff := (rAMC_Acid_Inlet_ppb - rAMC_Acid_Outlet_ppb) / rAMC_Acid_Inlet_ppb;")
    a("    rScratchDiff := LIMIT(0.0, rScratchDiff, 1.0); (* Fractional removal efficiency *)")
    a("ELSE")
    a("    rScratchDiff := 0.985;")
    a("END_IF;")
    a("")
    a("(* If scrubber outlet acid or base concentration spikes, modulate bypass damper *)")
    a("IF (rAMC_Acid_Outlet_ppb > rSet_AMC_MaxAcid_ppb) OR (rAMC_Base_Outlet_ppb > rSet_AMC_MaxBase_ppb) THEN")
    a("    rCmd_AMC_ScrubberBypassDamper_Pct := LIMIT(0.0, rCmd_AMC_ScrubberBypassDamper_Pct + 2.50, 100.0);")
    a("ELSE")
    a("    rCmd_AMC_ScrubberBypassDamper_Pct := LIMIT(0.0, rCmd_AMC_ScrubberBypassDamper_Pct - 1.00, 100.0);")
    a("END_IF;")
    a("")

    # Full Matrix Multiplication for Cyber-Physical State Space Observer
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* OBSERVER COMPUTATION STEP 1: FORM MEASURED FEEDBACK DEVIATION VECTOR y_meas[6]                       *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("rOutputVector_y_meas[0] := rVoted_BayTemperature_degC - rSet_LithoBay_Temperature_degC;")
    a("rOutputVector_y_meas[1] := rVoted_RelativeHumidity_PctRH - rSet_LithoBay_Humidity_PctRH;")
    a("rOutputVector_y_meas[2] := rVoted_RoomOverpressure_Pa - rSet_LithoBay_Pressure_Pa;")
    a("rOutputVector_y_meas[3] := rVoted_AirVelocity_mps - rSet_SupplyAir_LaminarVelocity_mps;")
    a("rOutputVector_y_meas[4] := rVoted_PlenumPressure_Pa - rSet_Plenum_StaticPressure_Pa;")
    a("rOutputVector_y_meas[5] := rAMC_Acid_Outlet_ppb - rSet_AMC_MaxAcid_ppb;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* OBSERVER COMPUTATION STEP 2: ONE-STEP FORWARD PREDICTION x_pred[k+1] = A * x_hat[k] + B * u[k]       *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        a(f"(* Unrolled state propagation for state x_pred[{i}] *)")
        terms_A = [f"(rMatrix_A[{i},{j}] * rStateVector_x_hat[{j}])" for j in range(8)]
        terms_B = [f"(rMatrix_B[{i},{m}] * rControlVector_u[{m}])" for m in range(6)]
        expr_A = " + ".join(terms_A[:4]) + "\n          + " + " + ".join(terms_A[4:])
        expr_B = " + ".join(terms_B[:3]) + "\n          + " + " + ".join(terms_B[3:])
        a(f"rStateVector_x_pred[{i}] := {expr_A}\n          + {expr_B};")
        a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* OBSERVER COMPUTATION STEP 3: PREDICTED OUTPUT VECTOR y_pred[k] = C * x_pred + D * u                 *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(6):
        a(f"(* Unrolled output observation for output y_pred[{i}] *)")
        terms_C = [f"(rMatrix_C[{i},{j}] * rStateVector_x_pred[{j}])" for j in range(8)]
        terms_D = [f"(rMatrix_D[{i},{m}] * rControlVector_u[{m}])" for m in range(6)]
        expr_C = " + ".join(terms_C[:4]) + "\n          + " + " + ".join(terms_C[4:])
        expr_D = " + ".join(terms_D[:3]) + "\n          + " + " + ".join(terms_D[3:])
        a(f"rOutputVector_y_pred[{i}] := {expr_C}\n          + {expr_D};")
        a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* OBSERVER COMPUTATION STEP 4: INNOVATION RESIDUAL rInnovationResidual = y_meas - y_pred              *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(6):
        a(f"rInnovationResidual[{i}] := rOutputVector_y_meas[{i}] - rOutputVector_y_pred[{i}];")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* OBSERVER COMPUTATION STEP 5: KALMAN INNOVATION UPDATE x_hat[k+1] = x_pred + L * residual            *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        a(f"(* Innovation update for state estimate x_hat[{i}] *)")
        terms_L = [f"(rMatrix_L[{i},{j}] * rInnovationResidual[{j}])" for j in range(6)]
        expr_L = " + ".join(terms_L[:3]) + "\n          + " + " + ".join(terms_L[3:])
        a(f"rStateVector_x_hat[{i}] := rStateVector_x_pred[{i}] + {expr_L};")
    a("")

    a("(* Transfer estimated states to Function Block outputs *)")
    a("rEst_BayTempError_degC := rStateVector_x_hat[0];")
    a("rEst_AbsoluteHumidityError_gkg := rStateVector_x_hat[1];")
    a("rEst_RoomPressureError_Pa := rStateVector_x_hat[2];")
    a("rEst_PlenumPressureError_Pa := rStateVector_x_hat[3];")
    a("rEst_AirVelocityError_mps := rStateVector_x_hat[4];")
    a("rEst_CoolingCoilSurfTemp_degC := rStateVector_x_hat[5];")
    a("rEst_ReheatDischargeTemp_degC := rStateVector_x_hat[6];")
    a("rEst_AMC_BreakthroughLoad_ppb := rStateVector_x_hat[7];")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_observer()
    print(f"Generated cleanroom_p3_observer.py with {len(content)} characters and {len(content.splitlines())} lines.")
