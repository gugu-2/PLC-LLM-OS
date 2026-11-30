# scratch/lrf/lrf_p1b_init.py
# -*- coding: utf-8 -*-
"""
Module 1b: First-Scan Cold Start & Parameter Re-Initialization
Initializes discrete state-space matrices A (8x8), B (8x5), C (8x8), D (8x5), L (8x8),
MPC quadratic penalty weights Q (8x8), R (5x5), P (8x8), 2oo3 TMR thresholds,
thermodynamic constants, alarm limits, and circular SPC quality buffers.
"""

def generate_cold_start_init():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* FIRST-SCAN COLD-START & PARAMETER RE-INITIALIZATION (IEC 61131-3 COMPLIANT)                         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("IF (NOT bCold_Start_Done) OR bCold_Start_Reset THEN")
    lines.append("    (* --- RESET INTERNAL EXECUTION SEQUENCER & SCAN METRICS --- *)")
    lines.append("    nScan_Counter := 0;")
    lines.append("    nPackML_State := 1; (* PackML STOPPED state *)")
    lines.append("    nPackML_PrevState := 0;")
    lines.append("    nPackML_DwellTimer_ms := 0;")
    lines.append("    bPackML_TransitionPermitted := FALSE;")
    lines.append("    nMetallurgical_Phase := 1; (* Phase 1: LADLE_CAR_IN_POSITION_AND_ARGON_CONNECT *)")
    lines.append("    nMetallurgical_PrevPhase := 0;")
    lines.append("    nPhase_DwellTimer_ms := 0;")
    lines.append("    rPhase_EnergyAccum_kWh := 0.0;")
    lines.append("    rTotal_Heat_Energy_kWh := 0.0;")
    lines.append("    rTotal_Heat_Argon_Nm3 := 0.0;")
    lines.append("    bLRF_Cycle_Complete := FALSE;")
    lines.append("    bLRF_Alarm_Summary := FALSE;")
    lines.append("    bSafety_Circuits_Healthy := TRUE;")
    lines.append("    bSIF_EmergencyDump_Latched := FALSE;")
    lines.append("    ")
    lines.append("    (* --- TARGET METALLURGICAL PRODUCTION SETPOINTS (150-TON LRF BATCH) --- *)")
    lines.append("    rTarget_Tapping_Temp_degC := 1620.0; (* Strict target +/- 3 deg C [deg C] *)")
    lines.append("    rTarget_Max_Sulfur_Pct := 0.0050;   (* Deep desulfurization limit < 50 ppm [%] *)")
    lines.append("    rTarget_Total_Al_Pct := 0.0350;     (* Killed steel deoxidation target 0.035% [%] *)")
    lines.append("    rPhaseA_Impedance_SP_mOhm := 4.25;  (* Tri-electrode balanced arc impedance setpoint [mOhm] *)")
    lines.append("    rPhaseB_Impedance_SP_mOhm := 4.25;  (* Tri-electrode balanced arc impedance setpoint [mOhm] *)")
    lines.append("    rPhaseC_Impedance_SP_mOhm := 4.25;  (* Tri-electrode balanced arc impedance setpoint [mOhm] *)")
    lines.append("    ")
    lines.append("    (* --- THERMODYNAMIC, FLUID DYNAMIC & REFRACTORY CONSTANTS --- *)")
    lines.append("    rBath_Mass_kg := 150000.0;                  (* Nominal 150.0 metric tons steel payload [kg] *)")
    lines.append("    rSpecificHeat_Steel_J_kg_K := 820.0;        (* Molten steel specific heat capacity at 1600 C [J/kg/K] *)")
    lines.append("    rLadle_Bath_Diameter_m := 3.40;             (* Ladle refractory inside average diameter [m] *)")
    lines.append("    rLadle_Bath_Depth_m := 2.65;                (* Molten steel liquid bath vertical depth [m] *)")
    lines.append("    rSteel_Density_kg_m3 := 7050.0;             (* Liquid metal mass density at 1600 C [kg/m3] *)")
    lines.append("    rSlag_Density_kg_m3 := 2800.0;              (* High-temperature liquid aluminate slag density [kg/m3] *)")
    lines.append("    rGas_Constant_R := 8.31446;                 (* Universal gas constant [J/mol/K] *)")
    lines.append("    rGravitational_Accel_m_s2 := 9.80665;       (* Local gravitational acceleration [m/s2] *)")
    lines.append("    rAtmospheric_Pressure_Pa := 101325.0;       (* Ambient barometric pressure [Pa] *)")
    lines.append("    rMolar_Mass_Steel_g_mol := 55.845;          (* Iron atomic weight [g/mol] *)")
    lines.append("    rSecondary_Reactance_mOhm := 2.85;          (* Transformer secondary busbar delta reactance [mOhm] *)")
    lines.append("    rArc_Voltage_Gradient_V_mm := 1.15;         (* Electric plasma potential field gradient [V/mm] *)")
    lines.append("    rArc_CathodeAnode_Drop_V := 35.0;           (* Total electrode electrode-metal voltage drop [V] *)")
    lines.append("    rArc_Deadband_Impedance_mOhm := 0.15;       (* Servo hunting suppression deadband width [mOhm] *)")
    lines.append("    rTurkdogan_ks_m_s := 0.000185;              (* Interfacial mass transfer velocity constant [m/s] *)")
    lines.append("    rSieverts_Constant_Hydrogen := 0.0480;      (* Sieverts coefficient for dissolved hydrogen [ppm/mbar^0.5] *)")
    lines.append("    rFilter_Alpha_Fast := 0.150;                (* Fast digital low-pass filter coefficient (63% in 6.6 scans) [ratio] *)")
    lines.append("    rFilter_Alpha_Slow := 0.025;                (* Slow digital low-pass filter coefficient [ratio] *)")
    lines.append("    ")
    lines.append("    (* --- 2oo3 TMR TOLERANCE LIMITS & TIMERS --- *)")
    lines.append("    rTol_Current_CT_kA := 3.50;                 (* 3.5 kA deviation between parallel CT channels [kA] *)")
    lines.append("    rTol_Voltage_PT_V := 18.0;                  (* 18.0 V deviation between parallel PT channels [V] *)")
    lines.append("    rTol_Mast_LVDT_mm := 5.0;                   (* 5.0 mm deviation between hydraulic mast LVDTs [mm] *)")
    lines.append("    rTol_Plug_Press_bar := 1.20;                (* 1.2 bar deviation between porous plug transmitters [bar] *)")
    lines.append("    rTol_Freeboard_Vac_mbar := 8.0;             (* 8.0 mbar deviation between vacuum gauges [mbar] *)")
    lines.append("    rTol_Dip_Temp_degC := 6.0;                  (* 6.0 deg C deviation between dual dip thermocouples [deg C] *)")
    lines.append("    rTol_Roof_RTD_degC := 2.5;                  (* 2.5 deg C deviation between roof water RTD elements [deg C] *)")
    lines.append("    nMax_Discrepancy_Time_ms := 500;            (* 500 ms maximum discrepancy before fault escalation [ms] *)")
    lines.append("    nTimer_Discrep_Current_ms := 0;")
    lines.append("    nTimer_Discrep_Voltage_ms := 0;")
    lines.append("    nTimer_Discrep_Mast1_ms := 0;")
    lines.append("    nTimer_Discrep_Mast2_ms := 0;")
    lines.append("    nTimer_Discrep_Mast3_ms := 0;")
    lines.append("    nTimer_Discrep_Plug1_ms := 0;")
    lines.append("    nTimer_Discrep_Plug2_ms := 0;")
    lines.append("    nTimer_Discrep_Vacuum_ms := 0;")
    lines.append("    nTimer_Discrep_DipTemp_ms := 0;")
    lines.append("    nTimer_Discrep_RoofRTD_ms := 0;")
    lines.append("    bDegraded_Current_Sensors := FALSE;")
    lines.append("    bDegraded_Mast_Sensors := FALSE;")
    lines.append("    bDegraded_Plug_Sensors := FALSE;")
    lines.append("    bDegraded_Vacuum_Sensors := FALSE;")
    lines.append("    ")
    lines.append("    (* --- MPC RECEDING-HORIZON SLEW RATES & BOUNDARY CLAMPS --- *)")
    lines.append("    rMPC_LearningRate_Alpha := 0.0125;          (* Projected gradient descent learning step alpha [ratio] *)")
    lines.append("    rMaxDeltaU_Mast_Pct := 8.0;                 (* 8% maximum hydraulic spool acceleration per 10 ms scan [%] *)")
    lines.append("    rMaxDeltaU_Argon_Nm3_h := 3.5;              (* 3.5 Nm3/h maximum argon flow change per scan [Nm3/h] *)")
    lines.append("    rMaxDeltaU_Wire_m_min := 15.0;              (* 15.0 m/min maximum cored-wire feed acceleration [m/min] *)")
    lines.append("    rU_Min_Mast_Pct := -100.0;                  (* Full downward hydraulic mast speed limit [%] *)")
    lines.append("    rU_Max_Mast_Pct := 100.0;                   (* Full upward hydraulic mast retract speed limit [%] *)")
    lines.append("    rU_Min_Argon_Nm3_h := 5.0;                  (* 5.0 Nm3/h minimum bottom stirring to prevent steel freezing in plug [Nm3/h] *)")
    lines.append("    rU_Max_Argon_Nm3_h := 150.0;                (* 150.0 Nm3/h violent boil desulfurization stirring limit [Nm3/h] *)")
    lines.append("    rU_Min_Wire_m_min := 0.0;                   (* Wire feeder standstill minimum [m/min] *)")
    lines.append("    rU_Max_Wire_m_min := 300.0;                 (* Wire feeder maximum speed limit [m/min] *)")
    lines.append("    ")
    lines.append("    (* --- ANSI/ISA-18.2 ALARM TRIP POINTS & DEBOUNCE LIMITS --- *)")
    lines.append("    rAlarm_SteelTemp_HH_degC := 1680.0;         (* High-High emergency trip: severe refractory dissolution [deg C] *)")
    lines.append("    rAlarm_SteelTemp_H_degC := 1645.0;          (* High operational alarm: power reduction required [deg C] *)")
    lines.append("    rAlarm_SteelTemp_L_degC := 1560.0;          (* Low operational alarm: power heating required [deg C] *)")
    lines.append("    rAlarm_SteelTemp_LL_degC := 1530.0;         (* Low-Low emergency trip: liquidus skulling risk [deg C] *)")
    lines.append("    rAlarm_SteelTemp_Hyst_degC := 4.0;          (* Temperature deadband hysteresis [deg C] *)")
    lines.append("    rAlarm_ArcCurrent_HH_kA := 55.0;            (* High-High transformer overcurrent trip [kA] *)")
    lines.append("    rAlarm_ArcCurrent_H_kA := 48.0;             (* High thermal transformer overload warning [kA] *)")
    lines.append("    rAlarm_ArcCurrent_Hyst_kA := 1.5;           (* Current deadband hysteresis [kA] *)")
    lines.append("    rAlarm_PlugPress_HH_bar := 18.0;            (* High-High porous plug infiltration blockage [bar] *)")
    lines.append("    rAlarm_PlugPress_LL_bar := 1.5;             (* Low-Low porous plug steel penetration breakout hazard [bar] *)")
    lines.append("    rAlarm_PlugPress_Hyst_bar := 0.5;           (* Pressure deadband hysteresis [bar] *)")
    lines.append("    rAlarm_RoofDeltaT_HH_degC := 12.0;          (* High-High roof delta-T steam flash hazard [deg C] *)")
    lines.append("    rAlarm_RoofDeltaT_H_degC := 8.5;            (* High roof delta-T thermal load warning [deg C] *)")
    lines.append("    rAlarm_RoofDeltaT_Hyst_degC := 1.0;         (* Roof delta-T deadband hysteresis [deg C] *)")
    lines.append("    rAlarm_RoofFlow_LL_m3_h := 280.0;           (* Low-Low cooling water flow collapse emergency trip [m3/h] *)")
    lines.append("    rAlarm_HydSupply_LL_bar := 110.0;           (* Low-Low hydraulic pressure mast safety freeze [bar] *)")
    lines.append("    rAlarm_HydSupply_HH_bar := 220.0;           (* High-High hydraulic relief valve safety trip [bar] *)")
    lines.append("    nDebounce_SteelTemp_HH_ms := 0;")
    lines.append("    nDebounce_SteelTemp_LL_ms := 0;")
    lines.append("    nDebounce_ArcCurrent_HH_ms := 0;")
    lines.append("    nDebounce_PlugPress_HH_ms := 0;")
    lines.append("    nDebounce_PlugPress_LL_ms := 0;")
    lines.append("    nDebounce_RoofDeltaT_HH_ms := 0;")
    lines.append("    nDebounce_RoofFlow_LL_ms := 0;")
    lines.append("    nDebounce_HydSupply_LL_ms := 0;")
    lines.append("    bAlarm_SteelTemp_HH_Latched := FALSE;")
    lines.append("    bAlarm_SteelTemp_LL_Latched := FALSE;")
    lines.append("    bAlarm_ArcCurrent_HH_Latched := FALSE;")
    lines.append("    bAlarm_Plug1_Clog_Latched := FALSE;")
    lines.append("    bAlarm_Plug2_Clog_Latched := FALSE;")
    lines.append("    bAlarm_Plug1_Breakout_Latched := FALSE;")
    lines.append("    bAlarm_Plug2_Breakout_Latched := FALSE;")
    lines.append("    bAlarm_RoofDeltaT_HH_Latched := FALSE;")
    lines.append("    bAlarm_RoofFlow_LL_Latched := FALSE;")
    lines.append("    bAlarm_HydSupply_LL_Latched := FALSE;")
    lines.append("    ")
    lines.append("    (* --- STATISTICAL PROCESS CONTROL (SPC) 10-HEAT BUFFER INITIALIZATION --- *)")
    lines.append("    nSPC_Heat_Counter := 0;")
    lines.append("    nSPC_Buffer_Head := 1;")
    lines.append("    nSPC_Valid_Samples := 0;")
    lines.append("    rUSL_TappingTemp_degC := 1630.0;")
    lines.append("    rLSL_TappingTemp_degC := 1610.0;")
    lines.append("    rTarget_TappingTemp_degC := 1620.0;")
    lines.append("    FOR i := 1 TO 10 DO")
    lines.append("        aSPC_TappingTemp_Buffer[i] := 1620.0; (* Seed with nominal tapping temperature [deg C] *)")
    lines.append("        aSPC_Sulfur_Buffer[i] := 0.0040;      (* Seed with nominal low sulfur [0.004%] *)")
    lines.append("        aSPC_Energy_Buffer[i] := 42.5;        (* Seed with nominal energy [42.5 kWh/ton] *)")
    lines.append("    END_FOR;")
    lines.append("    rTappingTemp_Mean_degC := 1620.0;")
    lines.append("    rTappingTemp_StdDev_degC := 1.50;")
    lines.append("    rTappingTemp_Cp := 2.22;")
    lines.append("    rTappingTemp_Cpk := 2.22;")
    lines.append("    rOEE_Furnace_Availability := 98.5;")
    lines.append("    ")
    lines.append("    (* --- STATE-SPACE TARGET SETPOINTS x_SP & INITIAL STATES --- *)")
    lines.append("    aState_x_SP[1] := 1620.0;  (* x1: Target Liquid Steel Temperature [deg C] *)")
    lines.append("    aState_x_SP[2] := 180.0;   (* x2: Target Slag-Metal Sulfur Partition Ls [ratio] *)")
    lines.append("    aState_x_SP[3] := 2.5;     (* x3: Target Dissolved Oxygen Activity [ppm] *)")
    lines.append("    aState_x_SP[4] := 1.8;     (* x4: Target Dissolved Hydrogen Content [ppm] *)")
    lines.append("    aState_x_SP[5] := 0.65;    (* x5: Target Slag (FeO + MnO) Activity [%] *)")
    lines.append("    aState_x_SP[6] := 18.5;    (* x6: Target Water-Cooled Roof Heat Flux [kW/m2] *)")
    lines.append("    aState_x_SP[7] := 1.20;    (* x7: Target Graphite Sublimation Rate [kg/min] *)")
    lines.append("    aState_x_SP[8] := 0.45;    (* x8: Target Argon Plume Eye Open Area [m2] *)")
    lines.append("    ")
    lines.append("    FOR i := 1 TO 8 DO")
    lines.append("        aState_x[i] := aState_x_SP[i];")
    lines.append("        aState_x_prev[i] := aState_x_SP[i];")
    lines.append("        aState_x_pred[i] := aState_x_SP[i];")
    lines.append("        aState_y_meas[i] := aState_x_SP[i];")
    lines.append("        aState_y_pred[i] := aState_x_SP[i];")
    lines.append("    END_FOR;")
    lines.append("    ")
    lines.append("    aControl_u_SP[1] := 14.5;  (* u1: Optimal Electric Arc Active Power [MW] *)")
    lines.append("    aControl_u_SP[2] := 45.0;  (* u2: Optimal Total Bottom Argon Stirring [Nm3/h] *)")
    lines.append("    aControl_u_SP[3] := 800.0; (* u3: Freeboard Chamber Atmospheric / Vacuum Pressure [mbar] *)")
    lines.append("    aControl_u_SP[4] := 0.0;   (* u4: Aluminum Wire Feeding Rate [kg/min] *)")
    lines.append("    aControl_u_SP[5] := 0.0;   (* u5: Synthetic Slag / Lime Addition Rate [kg/min] *)")
    lines.append("    ")
    lines.append("    FOR i := 1 TO 5 DO")
    lines.append("        aControl_u[i] := aControl_u_SP[i];")
    lines.append("        aControl_u_prev[i] := aControl_u_SP[i];")
    lines.append("    END_FOR;")
    lines.append("    ")
    lines.append("    (* --- UNROLLED DISCRETE STATE-SPACE MATRIX mA (8x8 SYSTEM DYNAMICS) --- *)")
    
    # 8x8 State-Space A-Matrix values representing Secondary Ladle Metallurgy:
    # State Vector x:
    # x1: T_steel [deg C] (Molten steel temperature)
    # x2: Ls [ratio] (Sulfur partition coefficient)
    # x3: a_O [ppm] (Dissolved oxygen activity)
    # x4: [H] [ppm] (Dissolved hydrogen)
    # x5: (FeO+MnO) [%] (Slag reducible oxides)
    # x6: Q_rad [kW/m2] (Roof thermal radiation flux)
    # x7: m_elec [kg/min] (Electrode graphite consumption)
    # x8: A_eye [m2] (Argon plume eye open area)
    mA_values = [
        [0.99450,  0.00120, -0.01500,  0.00000, -0.02400, -0.00850, -0.00420, -0.01200],
        [0.00280,  0.98200, -0.08500,  0.00000, -0.14500,  0.00000,  0.00000, -0.01800],
        [-0.00150, -0.00420,  0.92500,  0.00000,  0.06500,  0.00000,  0.00180,  0.04500],
        [0.00000,  0.00000,  0.00000,  0.97800,  0.00000,  0.00000,  0.00000,  0.00000],
        [-0.00080, -0.01250,  0.03800,  0.00000,  0.96500,  0.00000,  0.00120,  0.02200],
        [0.01850,  0.00000,  0.00000,  0.00000,  0.00000,  0.91500,  0.00850,  0.04500],
        [0.00450,  0.00000,  0.00820,  0.00000,  0.00250,  0.00000,  0.94200,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.88500]
    ]
    
    for r in range(1, 9):
        for c in range(1, 9):
            val = mA_values[r-1][c-1]
            sign = " " if val >= 0 else ""
            lines.append(f"    mA[{r}, {c}] := {sign}{val:10.5f}; (* Row {r}, Col {c} state-to-state coupling *)")
            
    lines.append("    ")
    lines.append("    (* --- UNROLLED INPUT MATRIX mB (8x5 ACTUATOR COUPLING) --- *)")
    # Inputs:
    # u1: P_arc [MW]
    # u2: Q_Ar [Nm3/h]
    # u3: P_vac [mbar]
    # u4: m_Al [kg/min]
    # u5: m_flux [kg/min]
    mB_values = [
        [ 0.14500, -0.02800, -0.00120,  0.01250, -0.03500], # x1: T_steel
        [ 0.00450,  0.08200, -0.00080,  0.04500,  0.12500], # x2: Ls
        [ 0.00120,  0.00450, -0.00045, -0.09500, -0.01800], # x3: a_O
        [ 0.00000, -0.01200,  0.00420,  0.00000,  0.00000], # x4: [H]
        [ 0.00280,  0.00850, -0.00015, -0.04200, -0.06500], # x5: (FeO+MnO)
        [ 0.38500,  0.04500, -0.00250,  0.00000, -0.08500], # x6: Q_rad
        [ 0.04800,  0.00250, -0.00080,  0.00000,  0.00150], # x7: m_elec
        [ 0.00000,  0.01850, -0.00010,  0.00000, -0.00450]  # x8: A_eye
    ]
    
    for r in range(1, 9):
        for c in range(1, 6):
            val = mB_values[r-1][c-1]
            sign = " " if val >= 0 else ""
            lines.append(f"    mB[{r}, {c}] := {sign}{val:10.5f}; (* State {r} input coupling from Actuator {c} *)")
            
    lines.append("    ")
    lines.append("    (* --- UNROLLED OUTPUT OBSERVATION MATRIX mC (8x8 IDENTITY / SENSOR TRANSFORM) --- *)")
    for r in range(1, 9):
        for c in range(1, 9):
            val = 1.0 if r == c else 0.0
            lines.append(f"    mC[{r}, {c}] := {val:10.5f};")
            
    lines.append("    ")
    lines.append("    (* --- UNROLLED DIRECT FEEDTHROUGH MATRIX mD (8x5 ZERO MATRICES) --- *)")
    for r in range(1, 9):
        for c in range(1, 6):
            lines.append(f"    mD[{r}, {c}] :=    0.00000;")
            
    lines.append("    ")
    lines.append("    (* --- UNROLLED LUENBERGER OBSERVER GAIN MATRIX mL (8x8 ESTIMATION UPDATE) --- *)")
    mL_values = [
        [0.24500, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.18500, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.32000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.28000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.19500, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.21000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.15000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.26500]
    ]
    for r in range(1, 9):
        for c in range(1, 9):
            val = mL_values[r-1][c-1]
            lines.append(f"    mL[{r}, {c}] := {val:10.5f};")
            
    lines.append("    ")
    lines.append("    (* --- UNROLLED MPC STATE PENALTY MATRIX mQ (8x8 QUADRATIC TRACKING WEIGHTS) --- *)")
    # State tracking priorities:
    # x1: T_steel (High priority: +/- 3 C tolerance): weight = 12.50
    # x2: Ls sulfur partition: weight = 8.50
    # x3: a_O dissolved oxygen: weight = 15.00
    # x4: [H] hydrogen: weight = 6.50
    # x5: (FeO+MnO) reducible oxides: weight = 10.00
    # x6: Q_rad roof thermal radiation: weight = 4.00
    # x7: m_elec graphite consumption: weight = 2.50
    # x8: A_eye plume eye area: weight = 3.50
    q_diag = [12.500, 8.500, 15.000, 6.500, 10.000, 4.000, 2.500, 3.500]
    for r in range(1, 9):
        for c in range(1, 9):
            val = q_diag[r-1] if r == c else 0.0
            lines.append(f"    mQ[{r}, {c}] := {val:10.5f};")
            
    lines.append("    ")
    lines.append("    (* --- UNROLLED MPC ACTUATOR PENALTY MATRIX mR (5x5 CONTROL EFFORT WEIGHTS) --- *)")
    # Actuator weights:
    # u1: Arc Power P_arc (electricity cost): weight = 1.85
    # u2: Argon Flow Q_Ar (gas cost / refractory wear): weight = 2.40
    # u3: Vacuum Pressure P_vac (steam ejector cost): weight = 1.20
    # u4: Al Wire Feed m_Al (pure Al raw material): weight = 5.50
    # u5: Flux Addition m_flux (synthetic slag cost): weight = 3.20
    r_diag = [1.850, 2.400, 1.200, 5.500, 3.200]
    for r in range(1, 6):
        for c in range(1, 6):
            val = r_diag[r-1] if r == c else 0.0
            lines.append(f"    mR[{r}, {c}] := {val:10.5f};")
            
    lines.append("    ")
    lines.append("    (* --- UNROLLED MPC TERMINAL COST MATRIX mP (8x8 TERMINAL LYAPUNOV WEIGHTS) --- *)")
    # Terminal cost matrix P (approx 2.5x to 3.0x Q for terminal state stability)
    p_diag = [32.500, 24.000, 42.000, 18.500, 28.000, 10.500, 6.800, 9.500]
    for r in range(1, 9):
        for c in range(1, 9):
            val = p_diag[r-1] if r == c else 0.0
            lines.append(f"    mP[{r}, {c}] := {val:10.5f};")
            
    lines.append("    ")
    lines.append("    (* --- LATCH FIRST-SCAN COLD START COMPLETION --- *)")
    lines.append("    bCold_Start_Done := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_cold_start_init()
    print(f"Cold Start Init generated: {len(content):,} characters, {len(content.splitlines()):,} lines")
