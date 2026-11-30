FUNCTION_BLOCK FB_Steel_LadleRefiningFurnace_ArgonBubblingDesulfurization
(* ==================================================================================================== *)
(* LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — IEC 61131-3 SYNTHETIC DATASET ARCHITECTURE                *)
(* CLASSIFICATION: HEAVY METALLURGY / SECONDARY STEELMAKING & LADLE REFINING FURNACE (LRF)             *)
(* TARGET ASSET: 150-TON SECONDARY LADLE REFINING FURNACE WITH TRI-ELECTRODE HYDRAULIC MASTS,         *)
(* DUAL POROUS PLUG DYNAMIC ARGON BOTTOM BUBBLING, DEEP DESULFURIZATION & VACUUM DEGASSING KINETICS,   *)
(* TURKDOGAN / SZEKELY TURBULENT PLUME MIXING OBSERVER, RECEDING-HORIZON MPC (N=8),                    *)
(* 4-CHANNEL CORED WIRE MICRO-ALLOYING (Al, CaSi, C, FeB), 17-STATE PACKML FSM, & ISO 13849-1 CAT 4   *)
(* BATCH CAPACITY: 150.0 METRIC TONS LIQUID STEEL | TARGET: [S] < 0.005%, TEMP TOLERANCE: +/- 3.0 deg C*)
(* ==================================================================================================== *)

VAR_INPUT
    (* --- MASTER PLC CLOCK, SAFETY SUPERVISORY & RUN PERMISSIVES --- *)
    bClock_Pulse_1ms              : BOOL;     (* High-resolution master synchronization task clock pulse [ms] *)
    bClock_Pulse_10ms             : BOOL;     (* Medium-resolution control task clock pulse [ms] *)
    bClock_Pulse_100ms            : BOOL;     (* Slow-resolution thermal task clock pulse [ms] *)
    bMaster_EmergencyStop_ChA     : BOOL;     (* ISO 13849-1 Cat 4 Emergency Stop push-button loop A (NC) [bool] *)
    bMaster_EmergencyStop_ChB     : BOOL;     (* ISO 13849-1 Cat 4 Emergency Stop push-button loop B (NC) [bool] *)
    bLRF_Permissive_Run           : BOOL;     (* Master secondary metallurgy furnace supervisory permissive [bool] *)
    bCold_Start_Reset             : BOOL;     (* First-scan warm-start reset command after power cycling [bool] *)
    bFault_Acknowledge            : BOOL;     (* ANSI/ISA-18.2 operator alarm acknowledge push-button [bool] *)
    bPackML_Start_Cmd             : BOOL;     (* PackML Start execution push-button [bool] *)
    bPackML_Stop_Cmd              : BOOL;     (* PackML Controlled stop push-button [bool] *)
    bPackML_Hold_Cmd              : BOOL;     (* PackML Process hold command push-button [bool] *)
    bPackML_Unhold_Cmd            : BOOL;     (* PackML Process unhold / resume command push-button [bool] *)
    bPackML_Reset_Cmd             : BOOL;     (* PackML Fault reset and clear command push-button [bool] *)
    
    (* --- TRI-ELECTRODE SECONDARY CURRENT 2oo3 TMR SENSORS --- *)
    aPhaseA_Current_CT_kA         : ARRAY[1..3] OF REAL; (* Electrode Mast 1 / Phase A secondary AC current Rogowski/CT triad [kA] *)
    aPhaseB_Current_CT_kA         : ARRAY[1..3] OF REAL; (* Electrode Mast 2 / Phase B secondary AC current Rogowski/CT triad [kA] *)
    aPhaseC_Current_CT_kA         : ARRAY[1..3] OF REAL; (* Electrode Mast 3 / Phase C secondary AC current Rogowski/CT triad [kA] *)
    
    (* --- TRI-ELECTRODE SECONDARY VOLTAGE 2oo3 TMR SENSORS --- *)
    aPhaseA_Voltage_PT_V          : ARRAY[1..3] OF REAL; (* Electrode Mast 1 to bath potential secondary PT sensor triad [V] *)
    aPhaseB_Voltage_PT_V          : ARRAY[1..3] OF REAL; (* Electrode Mast 2 to bath potential secondary PT sensor triad [V] *)
    aPhaseC_Voltage_PT_V          : ARRAY[1..3] OF REAL; (* Electrode Mast 3 to bath potential secondary PT sensor triad [V] *)
    
    (* --- FURNACE TRANSFORMER & IMPEDANCE SETPOINTS --- *)
    nTransformer_Tap_Position     : INT;      (* Heavy-duty on-load tap changer actual tap position (1..18) [tap] *)
    rTransformer_Power_MW         : REAL;     (* Total active electrical power input from 35 MVA transformer [MW] *)
    rTransformer_ReactivePower_MVAR: REAL;    (* Total reactive electrical power input [MVAR] *)
    rPhaseA_Impedance_SP_mOhm     : REAL;     (* Electrode Phase A target arc impedance setpoint [mOhm] *)
    rPhaseB_Impedance_SP_mOhm     : REAL;     (* Electrode Phase B target arc impedance setpoint [mOhm] *)
    rPhaseC_Impedance_SP_mOhm     : REAL;     (* Electrode Phase C target arc impedance setpoint [mOhm] *)
    
    (* --- TRI-ELECTRODE HYDRAULIC MAST POSITION 2oo3 TMR LVDT SENSORS --- *)
    aMast1_Position_LVDT_mm       : ARRAY[1..3] OF REAL; (* Electrode Mast 1 hydraulic cylinder stroke position LVDT triad [mm] *)
    aMast2_Position_LVDT_mm       : ARRAY[1..3] OF REAL; (* Electrode Mast 2 hydraulic cylinder stroke position LVDT triad [mm] *)
    aMast3_Position_LVDT_mm       : ARRAY[1..3] OF REAL; (* Electrode Mast 3 hydraulic cylinder stroke position LVDT triad [mm] *)
    rHydraulic_Supply_Press_bar   : REAL;     (* Proportional servo hydraulic power unit main delivery line pressure [bar] *)
    rHydraulic_Return_Press_bar   : REAL;     (* Proportional servo hydraulic return header tank line pressure [bar] *)
    rHydraulic_OilTemp_degC       : REAL;     (* Hydraulic mineral oil reservoir bulk fluid temperature [deg C] *)
    
    (* --- DUAL POROUS PLUG BOTTOM ARGON BUBBLING 2oo3 TMR PRESSURE SENSORS --- *)
    aPlug1_Argon_Press_bar        : ARRAY[1..3] OF REAL; (* Ladle bottom porous refractory plug 1 backpressure transmitter triad [bar] *)
    aPlug2_Argon_Press_bar        : ARRAY[1..3] OF REAL; (* Ladle bottom porous refractory plug 2 backpressure transmitter triad [bar] *)
    rPlug1_Argon_Flow_Nm3_h       : REAL;     (* Thermal mass flow meter actual argon delivery to plug 1 [Nm3/h] *)
    rPlug2_Argon_Flow_Nm3_h       : REAL;     (* Thermal mass flow meter actual argon delivery to plug 2 [Nm3/h] *)
    rArgon_Supply_Header_Press_bar: REAL;     (* Main argon gas manifold supply header delivery pressure [bar] *)
    bEmergency_N2_Available       : BOOL;     (* Emergency backup nitrogen cylinder bank pressure permissive [bool] *)
    
    (* --- LADLE FREEBOARD VACUUM DEGASSING 2oo3 TMR SENSORS --- *)
    aFreeboard_Vacuum_mbar        : ARRAY[1..3] OF REAL; (* Ladle vacuum roof freeboard pressure gauge triad (Pirani/Capacitance) [mbar] *)
    rSteamEjector_Stage1_Press_mbar: REAL;    (* Steam jet vacuum ejector stage 1 suction line pressure [mbar] *)
    rSteamEjector_Stage2_Press_mbar: REAL;    (* Steam jet vacuum ejector stage 2 intermediate stage pressure [mbar] *)
    bVacuumPump_Running           : BOOL;     (* Mechanical booster / vacuum pumping train running feedback [bool] *)
    
    (* --- IMMERSION THERMOCOUPLE & CELOX OXYGEN ACTIVITY SENSORS --- *)
    aDip_Temp_degC                : ARRAY[1..3] OF REAL; (* Sub-lance disposable immersion thermocouple Pt-Rh 30/6 triad [deg C] *)
    bDip_Probe_Immersed           : BOOL;     (* Sub-lance robotic arm fully lowered into bath limit switch [bool] *)
    rCelox_EMF_mV                 : REAL;     (* ZrO2 solid electrolyte oxygen concentration cell EMF voltage [mV] *)
    rCelox_Oxygen_Activity_ppm    : REAL;     (* Direct chemical dissolved active oxygen concentration in metal [ppm] *)
    rCelox_Aluminum_Pct           : REAL;     (* Calculated active dissolved acid-soluble aluminum content [%] *)
    rCelox_Bath_Temp_degC         : REAL;     (* Concurrent Celox thermocouple dip bath temperature reading [deg C] *)
    
    (* --- OPTICAL EMISSION SPECTROMETER (OES) STEEL CHEMISTRY TRANSMISSION --- *)
    rOES_C_Pct                    : REAL;     (* Metal sample carbon chemical concentration by optical emission [%] *)
    rOES_Si_Pct                   : REAL;     (* Metal sample silicon chemical concentration by optical emission [%] *)
    rOES_Mn_Pct                   : REAL;     (* Metal sample manganese chemical concentration by optical emission [%] *)
    rOES_P_Pct                    : REAL;     (* Metal sample phosphorus concentration by optical emission [%] *)
    rOES_S_Pct                    : REAL;     (* Metal sample sulfur concentration by optical emission [%] *)
    rOES_Al_Pct                   : REAL;     (* Metal sample total aluminum concentration by optical emission [%] *)
    rOES_Cr_Pct                   : REAL;     (* Metal sample chromium concentration by optical emission [%] *)
    rOES_Ni_Pct                   : REAL;     (* Metal sample nickel concentration by optical emission [%] *)
    rOES_Mo_Pct                   : REAL;     (* Metal sample molybdenum concentration by optical emission [%] *)
    rOES_V_Pct                    : REAL;     (* Metal sample vanadium concentration by optical emission [%] *)
    rOES_Ti_Pct                   : REAL;     (* Metal sample titanium concentration by optical emission [%] *)
    rOES_B_ppm                    : REAL;     (* Metal sample boron concentration by optical emission [ppm] *)
    rOES_N_ppm                    : REAL;     (* Metal sample dissolved nitrogen gas concentration [ppm] *)
    rOES_H_ppm                    : REAL;     (* Metal sample dissolved hydrogen gas concentration [ppm] *)
    bOES_Data_Valid_Pulse         : BOOL;     (* Automated pneumatic tube sample analysis valid data strobe [bool] *)
    
    (* --- REFINING SLAG X-RAY FLUORESCENCE (XRF) CHEMISTRY & LADLE MASS --- *)
    rSlag_CaO_Pct                 : REAL;     (* Top refining synthetic slag calcium oxide chemical concentration [%] *)
    rSlag_SiO2_Pct                : REAL;     (* Top refining synthetic slag silicon dioxide concentration [%] *)
    rSlag_Al2O3_Pct               : REAL;     (* Top refining synthetic slag aluminum oxide concentration [%] *)
    rSlag_MgO_Pct                 : REAL;     (* Top refining synthetic slag magnesium oxide refractory protector [%] *)
    rSlag_FeO_Pct                 : REAL;     (* Top refining synthetic slag iron monoxide reducible oxide [%] *)
    rSlag_MnO_Pct                 : REAL;     (* Top refining synthetic slag manganese monoxide reducible oxide [%] *)
    rSlag_CaF2_Pct                : REAL;     (* Top refining synthetic slag fluorspar liquefying agent [%] *)
    rLadle_NetSteel_Weight_ton    : REAL;     (* Transfer car load cell net liquid steel payload mass [ton] *)
    rSlag_Weight_ton              : REAL;     (* Calculated top slag cover total blanket mass [ton] *)
    
    (* --- MULTI-CHANNEL AUTOMATED CORED-WIRE FEEDERS (FEEDBACK) --- *)
    rWireFeeder1_Speed_m_min      : REAL;     (* Wire Feeder 1 (Pure Aluminum deoxidizer) actual linear pay-off speed [m/min] *)
    rWireFeeder1_LengthFed_m      : REAL;     (* Wire Feeder 1 total accumulated wire length delivered into bath [m] *)
    bWire1_Jam_Detected           : BOOL;     (* Wire Feeder 1 drive motor torque overload / guide tube pinch stall [bool] *)
    bWire1_Spool_Empty            : BOOL;     (* Wire Feeder 1 payload spool end-of-wire proximity sensor [bool] *)
    rWireFeeder2_Speed_m_min      : REAL;     (* Wire Feeder 2 (Calcium-Silicon CaSi modifier) actual feed speed [m/min] *)
    rWireFeeder2_LengthFed_m      : REAL;     (* Wire Feeder 2 total accumulated wire length delivered [m] *)
    bWire2_Jam_Detected           : BOOL;     (* Wire Feeder 2 drive motor torque overload stall [bool] *)
    bWire2_Spool_Empty            : BOOL;     (* Wire Feeder 2 payload spool end-of-wire proximity sensor [bool] *)
    rWireFeeder3_Speed_m_min      : REAL;     (* Wire Feeder 3 (Carbon Graphite C recarburizer) actual feed speed [m/min] *)
    rWireFeeder3_LengthFed_m      : REAL;     (* Wire Feeder 3 total accumulated wire length delivered [m] *)
    bWire3_Jam_Detected           : BOOL;     (* Wire Feeder 3 drive motor torque overload stall [bool] *)
    bWire3_Spool_Empty            : BOOL;     (* Wire Feeder 3 payload spool end-of-wire proximity sensor [bool] *)
    rWireFeeder4_Speed_m_min      : REAL;     (* Wire Feeder 4 (Ferro-Boron FeB micro-alloy) actual feed speed [m/min] *)
    rWireFeeder4_LengthFed_m      : REAL;     (* Wire Feeder 4 total accumulated wire length delivered [m] *)
    bWire4_Jam_Detected           : BOOL;     (* Wire Feeder 4 drive motor torque overload stall [bool] *)
    bWire4_Spool_Empty            : BOOL;     (* Wire Feeder 4 payload spool end-of-wire proximity sensor [bool] *)
    
    (* --- WATER-COOLED ROOF & FUME EXTRACTION THERMAL SENSORS --- *)
    aRoof_WaterInletTemp_degC     : ARRAY[1..3] OF REAL; (* Water-cooled furnace roof supply header RTD triad [deg C] *)
    aRoof_WaterOutletTemp_degC    : ARRAY[1..3] OF REAL; (* Water-cooled furnace roof return manifold RTD triad [deg C] *)
    rRoof_CoolingFlow_m3_h        : REAL;     (* Water-cooled roof vortex shedding primary volumetric flow rate [m3/h] *)
    rRoof_CoolingSupply_Press_bar : REAL;     (* Water-cooled roof cooling water booster pump discharge pressure [bar] *)
    rFumeHood_GasTemp_degC        : REAL;     (* Off-gas exhaust duct primary extraction intake thermocouple [deg C] *)
    rFumeHood_DraftPress_mbar     : REAL;     (* Off-gas baghouse evacuation duct static suction draft pressure [mbar] *)
    rFumeHood_CO_Pct              : REAL;     (* Off-gas optical laser continuous carbon monoxide gas analyzer [%] *)
    rFumeHood_O2_Pct              : REAL;     (* Off-gas paramagnetic continuous oxygen concentration gas analyzer [%] *)
    
    (* --- SAFETY INTERLOCKS, TURRET LOCKS & AREA SCANNERS --- *)
    bLadleCar_InPosition_ChA      : BOOL;     (* Ladle transfer car parked in refining pit position switch A [bool] *)
    bLadleCar_InPosition_ChB      : BOOL;     (* Ladle transfer car parked in refining pit position switch B [bool] *)
    bRoof_LoweredSealed_ChA       : BOOL;     (* Water-cooled roof fully lowered onto sand-seal limit switch A [bool] *)
    bRoof_LoweredSealed_ChB       : BOOL;     (* Water-cooled roof fully lowered onto sand-seal limit switch B [bool] *)
    bLadleTurret_Locked_ChA       : BOOL;     (* Ladle turret mechanical rotation indexing locking pin engaged A [bool] *)
    bLadleTurret_Locked_ChB       : BOOL;     (* Ladle turret mechanical rotation indexing locking pin engaged B [bool] *)
    bMast1_LatchOpen              : BOOL;     (* Mast 1 hydraulic cylinder mechanical drop safety latch released [bool] *)
    bMast2_LatchOpen              : BOOL;     (* Mast 2 hydraulic cylinder mechanical drop safety latch released [bool] *)
    bMast3_LatchOpen              : BOOL;     (* Mast 3 hydraulic cylinder mechanical drop safety latch released [bool] *)
    bLaserScanner_Field1_Clear    : BOOL;     (* Safety laser area scanner 1 (furnace pit floor) warning field clear [bool] *)
    bLaserScanner_Field2_Clear    : BOOL;     (* Safety laser area scanner 2 (electrode mast operating envelope) clear [bool] *)
    bArgon_QuickCoupler_Locked    : BOOL;     (* Bottom porous plug automated robotic pneumatic quick-coupler locked [bool] *)
END_VAR

VAR_OUTPUT
    (* --- TRI-ELECTRODE HYDRAULIC SERVO VALVE FLOW COMMANDS --- *)
    rMast1_ServoFlow_Pct          : REAL;     (* Mast 1 hydraulic servo proportional spool command (-100% down, +100% up) [%] *)
    rMast2_ServoFlow_Pct          : REAL;     (* Mast 2 hydraulic servo proportional spool command (-100% down, +100% up) [%] *)
    rMast3_ServoFlow_Pct          : REAL;     (* Mast 3 hydraulic servo proportional spool command (-100% down, +100% up) [%] *)
    bMast1_HydraulicBrake_Release : BOOL;     (* Mast 1 pilot-operated counterbalance anti-drift check valve pilot [bool] *)
    bMast2_HydraulicBrake_Release : BOOL;     (* Mast 2 pilot-operated counterbalance anti-drift check valve pilot [bool] *)
    bMast3_HydraulicBrake_Release : BOOL;     (* Mast 3 pilot-operated counterbalance anti-drift check valve pilot [bool] *)
    
    (* --- TRANSFORMER ON-LOAD TAP CHANGER COMMANDS --- *)
    bTapChanger_Raise_Cmd         : BOOL;     (* Motorized OLTC step raise pulse contactor command [bool] *)
    bTapChanger_Lower_Cmd         : BOOL;     (* Motorized OLTC step lower pulse contactor command [bool] *)
    nTarget_Tap_Position          : INT;      (* Model-computed optimal on-load tap changer target position (1..18) [tap] *)
    bTransformer_VacuumBreaker_Trip: BOOL;    (* 33 kV medium-voltage SF6 vacuum circuit breaker emergency trip [bool] *)
    
    (* --- DUAL POROUS PLUG ARGON BUBBLING MASS FLOW CONTROLLERS --- *)
    rPlug1_ArgonFlow_Cmd_Nm3_h    : REAL;     (* Plug 1 electronic proportional mass flow valve delivery setpoint [Nm3/h] *)
    rPlug2_ArgonFlow_Cmd_Nm3_h    : REAL;     (* Plug 2 electronic proportional mass flow valve delivery setpoint [Nm3/h] *)
    bPlug1_EmergencyN2_Trip       : BOOL;     (* Plug 1 emergency fast nitrogen purge valve solenoid trip [bool] *)
    bPlug2_EmergencyN2_Trip       : BOOL;     (* Plug 2 emergency fast nitrogen purge valve solenoid trip [bool] *)
    bPlug1_RinseFlow_Active       : BOOL;     (* Plug 1 soft-bubbling metallurgical rinse mode status [bool] *)
    bPlug2_RinseFlow_Active       : BOOL;     (* Plug 2 soft-bubbling metallurgical rinse mode status [bool] *)
    
    (* --- MULTI-CHANNEL CORED-WIRE FEEDER SERVO COMMANDS --- *)
    bWireFeeder1_Run              : BOOL;     (* Feeder 1 (Aluminum deoxidizer) DC drive run enable contactor [bool] *)
    rWireFeeder1_Speed_Cmd_m_min  : REAL;     (* Feeder 1 target pay-off wire velocity setpoint (0..300) [m/min] *)
    bWireFeeder2_Run              : BOOL;     (* Feeder 2 (Calcium-Silicon modifier) DC drive run enable contactor [bool] *)
    rWireFeeder2_Speed_Cmd_m_min  : REAL;     (* Feeder 2 target pay-off wire velocity setpoint (0..250) [m/min] *)
    bWireFeeder3_Run              : BOOL;     (* Feeder 3 (Carbon recarburizer) DC drive run enable contactor [bool] *)
    rWireFeeder3_Speed_Cmd_m_min  : REAL;     (* Feeder 3 target pay-off wire velocity setpoint (0..200) [m/min] *)
    bWireFeeder4_Run              : BOOL;     (* Feeder 4 (Ferro-Boron micro-alloy) DC drive run enable contactor [bool] *)
    rWireFeeder4_Speed_Cmd_m_min  : REAL;     (* Feeder 4 target pay-off wire velocity setpoint (0..200) [m/min] *)
    
    (* --- BULK ALLOY & SYNTHETIC SLAG HOPPER VIBRATORY FEEDERS --- *)
    bHopper_Lime_Discharge        : BOOL;     (* Burnt metallurgical lime (CaO) weighing hopper discharge feeder [bool] *)
    bHopper_Dolo_Discharge        : BOOL;     (* Calcined dolomitic lime (MgO) weighing hopper discharge feeder [bool] *)
    bHopper_CaF2_Discharge        : BOOL;     (* Fluorspar liquefier weighing hopper discharge feeder [bool] *)
    bHopper_FeMn_Discharge        : BOOL;     (* High-carbon ferromanganese bulk alloy vibratory feeder [bool] *)
    bHopper_FeSi_Discharge        : BOOL;     (* Ferrosilicon bulk deoxidizer vibratory feeder [bool] *)
    
    (* --- PACKML & METALLURGICAL PRODUCTION STATE TELEMETRY --- *)
    nPackML_State_Out             : INT;      (* ANSI/ISA-TR88.00.02 PackML current machine operational state [enum] *)
    nMetallurgical_Phase_Out      : INT;      (* Current secondary steelmaking metallurgical process sub-phase (1..12) [enum] *)
    bLRF_Cycle_Complete           : BOOL;     (* Ladle batch treatment completed, steel in spec and ready for caster [bool] *)
    bLRF_Alarm_Summary            : BOOL;     (* Common ANSI/ISA-18.2 plant supervisory active fault trip flag [bool] *)
    
    (* --- FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER TELEMETRY --- *)
    rEst_SteelTemp_degC           : REAL;     (* Observer continuously estimated liquid steel bulk bath temperature [deg C] *)
    rEst_SulfurPartition_Ls       : REAL;     (* Thermodynamic equilibrium slag-metal sulfur distribution coefficient Ls [ratio] *)
    rEst_OxygenActivity_ppm       : REAL;     (* Observer continuous dissolved active oxygen chemical concentration [ppm] *)
    rEst_HydrogenContent_ppm      : REAL;     (* Observer continuous dissolved hydrogen gas concentration [ppm] *)
    rEst_SteelSulfur_Pct          : REAL;     (* Observer continuous bath residual dissolved sulfur concentration [%] *)
    rEst_Slag_FeO_MnO_Pct         : REAL;     (* Combined reducible oxide activity in synthetic slag (FeO + MnO) [%] *)
    rEst_PlumeEye_Area_m2         : REAL;     (* Calculated open slag eye argon turbulent plume surface area [m2] *)
    rEst_Roof_HeatFlux_kW_m2      : REAL;     (* Radiative thermal heat flux absorbed by water-cooled roof panels [kW/m2] *)
    rEst_Graphite_BurnRate_kg_min : REAL;     (* Total tri-electrode graphite sublimative consumption rate [kg/min] *)
    rSpecific_Energy_kWh_ton      : REAL;     (* Total cumulative specific electric power consumed per ton of steel [kWh/ton] *)
    
    (* --- SAFETY INTEGRITY SYSTEM (SIS) TRIP FLAGS --- *)
    bTransformer_EmergencyTrip    : BOOL;     (* SIS Cat 4 / PL e Transformer immediate vacuum breaker isolation trip [bool] *)
    bMast_EmergencyFreeze         : BOOL;     (* SIS Cat 4 / PL e Hydraulic proportional mast safety freeze & park trip [bool] *)
    bRoof_Cooling_Fault_Trip      : BOOL;     (* SIS Cat 4 / PL e Roof cooling water loss of flow catastrophic trip [bool] *)
    bSafety_Circuits_Healthy      : BOOL;     (* ISO 13849-1 all dual-channel safety loops closed and verified [bool] *)
    
    (* --- 32-BIT BITFIELD STATUS WORDS --- *)
    dwStatusWord1                 : DWORD;    (* Packed bitfield status register 1: Furnace permissives & modes [hex] *)
    dwStatusWord2                 : DWORD;    (* Packed bitfield status register 2: Arc & hydraulic regulation [hex] *)
    dwStatusWord3                 : DWORD;    (* Packed bitfield status register 3: Argon, vacuum & wire feeders [hex] *)
    dwStatusWord4                 : DWORD;    (* Packed bitfield status register 4: Metallurgical phases & safety [hex] *)
    
    (* --- 32-BIT BITFIELD ALARM WORDS (ISA-18.2) --- *)
    dwAlarmWord1                  : DWORD;    (* Alarm register 1: Arc overcurrent & voltage trips [hex] *)
    dwAlarmWord2                  : DWORD;    (* Alarm register 2: Hydraulic power unit & mast LVDT faults [hex] *)
    dwAlarmWord3                  : DWORD;    (* Alarm register 3: Porous plug blockage & breakout alarms [hex] *)
    dwAlarmWord4                  : DWORD;    (* Alarm register 4: Water-cooled roof thermal & delta-T alarms [hex] *)
    dwAlarmWord5                  : DWORD;    (* Alarm register 5: Vacuum chamber leak & steam ejector alarms [hex] *)
    dwAlarmWord6                  : DWORD;    (* Alarm register 6: Steel over-temperature & dip probe faults [hex] *)
    dwAlarmWord7                  : DWORD;    (* Alarm register 7: Wire feeder jams & alloy hopper faults [hex] *)
    dwAlarmWord8                  : DWORD;    (* Alarm register 8: Safety interlock trips & laser fence breaches [hex] *)
    
    (* --- STATISTICAL PROCESS CONTROL (SPC) QUALITY METRICS --- *)
    rTappingTemp_Mean_degC        : REAL;     (* Heat-by-heat rolling statistical mean tapping temperature [deg C] *)
    rTappingTemp_StdDev_degC      : REAL;     (* Heat-by-heat rolling standard deviation of tapping temperature [deg C] *)
    rTappingTemp_Cp               : REAL;     (* Process capability index Cp for +/- 10 deg C target window [index] *)
    rTappingTemp_Cpk              : REAL;     (* Critical process capability index Cpk accounting for mean offset [index] *)
    rOEE_Furnace_Availability    : REAL;     (* Overall equipment effectiveness operational availability ratio [%] *)
END_VAR

VAR
    (* --- COLD START & SCAN MANAGEMENT --- *)
    bCold_Start_Done              : BOOL;     (* Latched first-scan initialization completed flag [bool] *)
    nScan_Counter                 : DINT;     (* Accumulated PLC execution scan loop counter [counts] *)
    
    (* --- 2oo3 TMR VOTED INTERMEDIATES & CHANNEL HEALTH --- *)
    rVoted_PhaseA_Current_kA      : REAL;     (* Voted Phase A electrode current after 2oo3 median filtering [kA] *)
    rVoted_PhaseB_Current_kA      : REAL;     (* Voted Phase B electrode current after 2oo3 median filtering [kA] *)
    rVoted_PhaseC_Current_kA      : REAL;     (* Voted Phase C electrode current after 2oo3 median filtering [kA] *)
    rVoted_PhaseA_Voltage_V       : REAL;     (* Voted Phase A arc voltage after 2oo3 median filtering [V] *)
    rVoted_PhaseB_Voltage_V       : REAL;     (* Voted Phase B arc voltage after 2oo3 median filtering [V] *)
    rVoted_PhaseC_Voltage_V       : REAL;     (* Voted Phase C arc voltage after 2oo3 median filtering [V] *)
    rVoted_Mast1_Pos_mm           : REAL;     (* Voted Mast 1 stroke position after 2oo3 median filtering [mm] *)
    rVoted_Mast2_Pos_mm           : REAL;     (* Voted Mast 2 stroke position after 2oo3 median filtering [mm] *)
    rVoted_Mast3_Pos_mm           : REAL;     (* Voted Mast 3 stroke position after 2oo3 median filtering [mm] *)
    rVoted_Plug1_Press_bar        : REAL;     (* Voted porous plug 1 backpressure after 2oo3 filtering [bar] *)
    rVoted_Plug2_Press_bar        : REAL;     (* Voted porous plug 2 backpressure after 2oo3 filtering [bar] *)
    rVoted_Freeboard_Vac_mbar     : REAL;     (* Voted ladle freeboard vacuum chamber pressure [mbar] *)
    rVoted_Dip_Temp_degC          : REAL;     (* Voted immersion thermocouple dip temperature reading [deg C] *)
    rVoted_Roof_InletTemp_degC    : REAL;     (* Voted roof water supply manifold temperature [deg C] *)
    rVoted_Roof_OutletTemp_degC   : REAL;     (* Voted roof water return header temperature [deg C] *)
    
    (* --- 2oo3 TMR DISCREPANCY TIMERS & DEVIATION TOLERANCES --- *)
    rTol_Current_CT_kA            : REAL;     (* Maximum allowable discrepancy between parallel current CTs [kA] *)
    rTol_Voltage_PT_V             : REAL;     (* Maximum allowable discrepancy between parallel voltage PTs [V] *)
    rTol_Mast_LVDT_mm             : REAL;     (* Maximum allowable discrepancy between mast LVDTs [mm] *)
    rTol_Plug_Press_bar           : REAL;     (* Maximum allowable discrepancy between plug pressure transmitters [bar] *)
    rTol_Freeboard_Vac_mbar       : REAL;     (* Maximum allowable discrepancy between vacuum sensors [mbar] *)
    rTol_Dip_Temp_degC            : REAL;     (* Maximum allowable discrepancy between dip thermocouple channels [deg C] *)
    rTol_Roof_RTD_degC            : REAL;     (* Maximum allowable discrepancy between cooling water RTDs [deg C] *)
    nMax_Discrepancy_Time_ms      : DINT;     (* Fault timer trip threshold for sensor channel disagreement [ms] *)
    nTimer_Discrep_Current_ms     : DINT;     (* Active discrepancy duration for electrode current CTs [ms] *)
    nTimer_Discrep_Voltage_ms     : DINT;     (* Active discrepancy duration for arc voltage PTs [ms] *)
    nTimer_Discrep_Mast1_ms       : DINT;     (* Active discrepancy duration for Mast 1 LVDTs [ms] *)
    nTimer_Discrep_Mast2_ms       : DINT;     (* Active discrepancy duration for Mast 2 LVDTs [ms] *)
    nTimer_Discrep_Mast3_ms       : DINT;     (* Active discrepancy duration for Mast 3 LVDTs [ms] *)
    nTimer_Discrep_Plug1_ms       : DINT;     (* Active discrepancy duration for Plug 1 pressure transmitters [ms] *)
    nTimer_Discrep_Plug2_ms       : DINT;     (* Active discrepancy duration for Plug 2 pressure transmitters [ms] *)
    nTimer_Discrep_Vacuum_ms      : DINT;     (* Active discrepancy duration for vacuum gauges [ms] *)
    nTimer_Discrep_DipTemp_ms     : DINT;     (* Active discrepancy duration for dip thermocouples [ms] *)
    nTimer_Discrep_RoofRTD_ms     : DINT;     (* Active discrepancy duration for roof water RTDs [ms] *)
    bDegraded_Current_Sensors     : BOOL;     (* TMR 1-channel failed, running on 2oo2 degradation mode [bool] *)
    bDegraded_Mast_Sensors        : BOOL;     (* Mast LVDT 1-channel failed, running degraded [bool] *)
    bDegraded_Plug_Sensors        : BOOL;     (* Plug pressure 1-channel failed, running degraded [bool] *)
    bDegraded_Vacuum_Sensors      : BOOL;     (* Vacuum gauge 1-channel failed, running degraded [bool] *)
    
    (* --- BUMPLESS FILTER STATE BUFFERS --- *)
    rFilt_PhaseA_Current_kA       : REAL;     (* Exponentially filtered Phase A electrode current [kA] *)
    rFilt_PhaseB_Current_kA       : REAL;     (* Exponentially filtered Phase B electrode current [kA] *)
    rFilt_PhaseC_Current_kA       : REAL;     (* Exponentially filtered Phase C electrode current [kA] *)
    rFilt_Mast1_Pos_mm            : REAL;     (* Exponentially filtered Mast 1 stroke position [mm] *)
    rFilt_Mast2_Pos_mm            : REAL;     (* Exponentially filtered Mast 2 stroke position [mm] *)
    rFilt_Mast3_Pos_mm            : REAL;     (* Exponentially filtered Mast 3 stroke position [mm] *)
    rFilt_Plug1_Press_bar         : REAL;     (* Exponentially filtered Plug 1 pressure [bar] *)
    rFilt_Plug2_Press_bar         : REAL;     (* Exponentially filtered Plug 2 pressure [bar] *)
    rFilt_Vacuum_mbar             : REAL;     (* Exponentially filtered vacuum level [mbar] *)
    rFilter_Alpha_Fast            : REAL;     (* Fast first-order low-pass filter smoothing coefficient [ratio] *)
    rFilter_Alpha_Slow            : REAL;     (* Slow first-order low-pass filter smoothing coefficient [ratio] *)
    
    (* --- ARC IMPEDANCE & ELECTRICAL BALANCING CALCULATIONS --- *)
    rArc_Impedance_PhaseA_mOhm    : REAL;     (* Calculated instantaneous arc impedance Phase A [mOhm] *)
    rArc_Impedance_PhaseB_mOhm    : REAL;     (* Calculated instantaneous arc impedance Phase B [mOhm] *)
    rArc_Impedance_PhaseC_mOhm    : REAL;     (* Calculated instantaneous arc impedance Phase C [mOhm] *)
    rArc_Resistance_PhaseA_mOhm   : REAL;     (* Deduced true plasma arc resistance Phase A [mOhm] *)
    rArc_Resistance_PhaseB_mOhm   : REAL;     (* Deduced true plasma arc resistance Phase B [mOhm] *)
    rArc_Resistance_PhaseC_mOhm   : REAL;     (* Deduced true plasma arc resistance Phase C [mOhm] *)
    rArc_Power_PhaseA_MW          : REAL;     (* Dissipated thermal plasma arc power Phase A [MW] *)
    rArc_Power_PhaseB_MW          : REAL;     (* Dissipated thermal plasma arc power Phase B [MW] *)
    rArc_Power_PhaseC_MW          : REAL;     (* Dissipated thermal plasma arc power Phase C [MW] *)
    rArc_Length_PhaseA_mm         : REAL;     (* Estimated electric arc column physical plasma length [mm] *)
    rArc_Length_PhaseB_mm         : REAL;     (* Estimated electric arc column physical plasma length [mm] *)
    rArc_Length_PhaseC_mm         : REAL;     (* Estimated electric arc column physical plasma length [mm] *)
    rSecondary_Reactance_mOhm     : REAL;     (* Transformer delta secondary busbar fixed reactance [mOhm] *)
    rArc_Voltage_Gradient_V_mm    : REAL;     (* Plasma arc column electric field potential gradient [V/mm] *)
    rArc_CathodeAnode_Drop_V      : REAL;     (* Total cathode and anode boundary layer voltage drop [V] *)
    rArc_Deadband_Impedance_mOhm  : REAL;     (* Hunting prevention hydraulic deadband band around setpoint [mOhm] *)
    
    (* --- THERMODYNAMIC & METALLURGICAL CONSTANTS --- *)
    rBath_Mass_kg                 : REAL;     (* Total liquid steel mass inside ladle [kg] *)
    rSpecificHeat_Steel_J_kg_K    : REAL;     (* High-temperature liquid steel isobaric heat capacity [J/kg/K] *)
    rLadle_Bath_Diameter_m        : REAL;     (* Internal ladle refractory refractory inside diameter [m] *)
    rLadle_Bath_Depth_m           : REAL;     (* Liquid metal total molten pool depth from bottom [m] *)
    rSteel_Density_kg_m3          : REAL;     (* High-temperature molten liquid steel density [kg/m3] *)
    rSlag_Density_kg_m3           : REAL;     (* High-temperature liquid synthetic slag density [kg/m3] *)
    rGas_Constant_R               : REAL;     (* Universal gas constant 8.31446 [J/mol/K] *)
    rGravitational_Accel_m_s2     : REAL;     (* Standard gravity acceleration 9.80665 [m/s2] *)
    rAtmospheric_Pressure_Pa      : REAL;     (* Ambient surface atmospheric pressure 101325.0 [Pa] *)
    rMolar_Mass_Steel_g_mol       : REAL;     (* Nominal atomic weight of iron matrix 55.845 [g/mol] *)
    rSpecific_Stirring_Power_W_ton: REAL;     (* Specific turbulent kinetic energy dissipation rate epsilon [W/ton] *)
    rMixing_Time_s                : REAL;     (* 95% chemical & thermal homogenization characteristic mixing time [s] *)
    rPlume_Eye_Area_m2            : REAL;     (* Subagyo-Brooks open argon eye surface area on top slag [m2] *)
    rInterfacial_Area_m2          : REAL;     (* Cassie-Baxter dynamic slag-metal emulsified contact surface [m2] *)
    rTurkdogan_ks_m_s             : REAL;     (* Turkdogan interfacial desulfurization mass transfer coefficient [m/s] *)
    rEquilibrium_Sulfur_Ls        : REAL;     (* Slag-metal thermodynamic equilibrium sulfur partition ratio [ratio] *)
    rSieverts_Constant_Hydrogen   : REAL;     (* Sieverts law equilibrium constant for hydrogen dissolution [ppm/mbar^0.5] *)
    rSlag_Basicity_B2             : REAL;     (* Standard optical basicity ratio CaO / SiO2 [ratio] *)
    rSlag_Basicity_B3             : REAL;     (* Multi-component basicity ratio (CaO+MgO)/(SiO2+Al2O3) [ratio] *)
    rSlag_Foam_Height_mm          : REAL;     (* Slag foaming index expansion thickness over arc zone [mm] *)
    rSlag_Radiation_Shield_Factor : REAL;     (* Slag foam thermal radiation attenuation factor to roof [ratio] *)
    
    (* --- 8x8 DISCRETE STATE-SPACE MATRICES (CYBER-PHYSICAL OBSERVER) --- *)
    (* States x: *)
    (* x1: Molten Steel Temperature T_steel [deg C] *)
    (* x2: Slag-Metal Sulfur Partition Ratio Ls [ratio] *)
    (* x3: Dissolved Active Oxygen a_O [ppm] *)
    (* x4: Dissolved Hydrogen Content [H] [ppm] *)
    (* x5: Slag Reducible Oxides (FeO + MnO) [%] *)
    (* x6: Roof Water-Cooled Heat Flux Q_rad [kW/m2] *)
    (* x7: Electrode Graphite Burn Rate [kg/min] *)
    (* x8: Argon Plume Eye Open Surface Area [m2] *)
    mA                            : ARRAY[1..8, 1..8] OF REAL; (* 8x8 Discrete State Transition Matrix A *)
    mB                            : ARRAY[1..8, 1..5] OF REAL; (* 8x5 Discrete Input Coupling Matrix B *)
    mC                            : ARRAY[1..8, 1..8] OF REAL; (* 8x8 Output Observation Matrix C *)
    mD                            : ARRAY[1..8, 1..5] OF REAL; (* 8x5 Direct Feedthrough Matrix D *)
    mL                            : ARRAY[1..8, 1..8] OF REAL; (* 8x8 Luenberger Observer Correction Gain Matrix L *)
    aState_x                      : ARRAY[1..8] OF REAL;       (* Current estimated state vector x[k] *)
    aState_x_prev                 : ARRAY[1..8] OF REAL;       (* Prior sample state vector x[k-1] *)
    aState_x_pred                 : ARRAY[1..8] OF REAL;       (* A-priori model predicted state vector x^[k] *)
    aState_x_SP                   : ARRAY[1..8] OF REAL;       (* Target metallurgical state setpoint vector x_sp *)
    aState_y_meas                 : ARRAY[1..8] OF REAL;       (* Physical measurement observation vector y[k] *)
    aState_y_pred                 : ARRAY[1..8] OF REAL;       (* Predicted observation vector y^[k] = C*x^[k] *)
    aControl_u                    : ARRAY[1..5] OF REAL;       (* Actual physical control input vector u[k] *)
    aControl_u_prev               : ARRAY[1..5] OF REAL;       (* Prior physical control input vector u[k-1] *)
    aControl_u_SP                 : ARRAY[1..5] OF REAL;       (* MPC optimal target control input vector u_sp *)
    
    (* --- RECEDING-HORIZON MPC (N=8) OPTIMIZATION MATRICES & BUFFERS --- *)
    mQ                            : ARRAY[1..8, 1..8] OF REAL; (* 8x8 State deviation quadratic penalty weight Q *)
    mR                            : ARRAY[1..5, 1..5] OF REAL; (* 5x5 Actuator effort quadratic penalty weight R *)
    mP                            : ARRAY[1..8, 1..8] OF REAL; (* 8x8 Terminal state cost penalty weight P *)
    aMPC_x_traj                   : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward state trajectory over horizon N=8 *)
    aMPC_u_traj                   : ARRAY[0..7, 1..5] OF REAL; (* Unrolled control input sequence over horizon N=8 *)
    aMPC_lambda                   : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate recursion vector lambda[k] *)
    aMPC_grad_u                   : ARRAY[0..7, 1..5] OF REAL; (* Projected Hamiltonian gradient with respect to u[k] *)
    rMPC_LearningRate_Alpha       : REAL;     (* Gradient descent step size optimization factor [ratio] *)
    rMPC_Max_Cost_J               : REAL;     (* Accumulated quadratic objective function cost value [cost] *)
    rMaxDeltaU_Mast_Pct           : REAL;     (* Maximum allowable hydraulic mast slew rate change per scan [%] *)
    rMaxDeltaU_Argon_Nm3_h        : REAL;     (* Maximum allowable bottom argon valve slew rate change [Nm3/h] *)
    rMaxDeltaU_Wire_m_min         : REAL;     (* Maximum allowable cored-wire feed speed acceleration [m/min] *)
    rU_Min_Mast_Pct               : REAL;     (* Mast actuator lower bound clamp (-100%) [%] *)
    rU_Max_Mast_Pct               : REAL;     (* Mast actuator upper bound clamp (+100%) [%] *)
    rU_Min_Argon_Nm3_h            : REAL;     (* Bottom argon lower bound clamp (5.0 Nm3/h anti-clogging) [Nm3/h] *)
    rU_Max_Argon_Nm3_h            : REAL;     (* Bottom argon upper bound clamp (150.0 Nm3/h violent boil) [Nm3/h] *)
    rU_Min_Wire_m_min             : REAL;     (* Wire feeder minimum speed (0.0 m/min) [m/min] *)
    rU_Max_Wire_m_min             : REAL;     (* Wire feeder maximum speed (300.0 m/min) [m/min] *)
    
    (* --- DETERMINISTIC PACKML FSM & METALLURGICAL SEQUENCER --- *)
    nPackML_State                 : INT;      (* Internal PackML machine state (1..17) [enum] *)
    nPackML_PrevState             : INT;      (* Internal PackML prior state buffer [enum] *)
    nPackML_DwellTimer_ms         : DINT;     (* Elapsed dwell time in current PackML state [ms] *)
    bPackML_TransitionPermitted   : BOOL;     (* Interlock conditions cleared for state transition [bool] *)
    nMetallurgical_Phase          : INT;      (* Active metallurgical process sub-phase (1..12) [enum] *)
    nMetallurgical_PrevPhase      : INT;      (* Prior metallurgical process sub-phase [enum] *)
    nPhase_DwellTimer_ms          : DINT;     (* Elapsed dwell time in active metallurgical phase [ms] *)
    rPhase_EnergyAccum_kWh        : REAL;     (* Electric arc energy consumed in current phase [kWh] *)
    rTotal_Heat_Energy_kWh        : REAL;     (* Total cumulative heat electric energy consumed [kWh] *)
    rTotal_Heat_Argon_Nm3         : REAL;     (* Total cumulative heat bottom argon gas consumed [Nm3] *)
    rTarget_Tapping_Temp_degC     : REAL;     (* Final required steel tapping temperature setpoint [deg C] *)
    rTarget_Max_Sulfur_Pct        : REAL;     (* Maximum allowable final sulfur limit (0.005%) [%] *)
    rTarget_Total_Al_Pct          : REAL;     (* Target final acid-soluble aluminum concentration [%] *)
    
    (* --- ANSI/ISA-18.2 MULTI-TIER ALARM LIMITS & DEBOUNCE TIMERS --- *)
    rAlarm_SteelTemp_HH_degC      : REAL;     (* Molten steel catastrophic over-temperature trip (1680.0) [deg C] *)
    rAlarm_SteelTemp_H_degC       : REAL;     (* Molten steel operational high temperature warning (1645.0) [deg C] *)
    rAlarm_SteelTemp_L_degC       : REAL;     (* Molten steel low temperature warning (1560.0) [deg C] *)
    rAlarm_SteelTemp_LL_degC      : REAL;     (* Molten steel skulling / freezing hazard trip (1530.0) [deg C] *)
    rAlarm_SteelTemp_Hyst_degC    : REAL;     (* Molten steel temperature alarm deadband hysteresis (4.0) [deg C] *)
    nDebounce_SteelTemp_HH_ms     : DINT;     (* Debounce timer for steel over-temperature HH [ms] *)
    nDebounce_SteelTemp_LL_ms     : DINT;     (* Debounce timer for steel low-temperature LL [ms] *)
    bAlarm_SteelTemp_HH_Latched   : BOOL;     (* Latched steel over-temperature trip flag [bool] *)
    bAlarm_SteelTemp_LL_Latched   : BOOL;     (* Latched steel skulling trip flag [bool] *)
    
    rAlarm_ArcCurrent_HH_kA       : REAL;     (* Transformer secondary instantaneous overcurrent trip (55.0) [kA] *)
    rAlarm_ArcCurrent_H_kA        : REAL;     (* Transformer secondary continuous thermal warning (48.0) [kA] *)
    rAlarm_ArcCurrent_Hyst_kA     : REAL;     (* Electrode current alarm deadband hysteresis (1.5) [kA] *)
    nDebounce_ArcCurrent_HH_ms    : DINT;     (* Debounce timer for transformer overcurrent HH [ms] *)
    bAlarm_ArcCurrent_HH_Latched  : BOOL;     (* Latched transformer overcurrent trip flag [bool] *)
    
    rAlarm_PlugPress_HH_bar       : REAL;     (* Porous plug backpressure clogging / skulling trip (18.0) [bar] *)
    rAlarm_PlugPress_LL_bar       : REAL;     (* Porous plug backpressure steel penetration / breakout trip (1.5) [bar] *)
    rAlarm_PlugPress_Hyst_bar     : REAL;     (* Porous plug pressure alarm deadband hysteresis (0.5) [bar] *)
    nDebounce_PlugPress_HH_ms     : DINT;     (* Debounce timer for plug clogging HH [ms] *)
    nDebounce_PlugPress_LL_ms     : DINT;     (* Debounce timer for plug breakout LL [ms] *)
    bAlarm_Plug1_Clog_Latched     : BOOL;     (* Latched plug 1 clogging alarm flag [bool] *)
    bAlarm_Plug2_Clog_Latched     : BOOL;     (* Latched plug 2 clogging alarm flag [bool] *)
    bAlarm_Plug1_Breakout_Latched : BOOL;     (* Latched plug 1 breakout emergency trip flag [bool] *)
    bAlarm_Plug2_Breakout_Latched : BOOL;     (* Latched plug 2 breakout emergency trip flag [bool] *)
    
    rAlarm_RoofDeltaT_HH_degC     : REAL;     (* Water-cooled roof delta-T steam explosion hazard trip (12.0) [deg C] *)
    rAlarm_RoofDeltaT_H_degC      : REAL;     (* Water-cooled roof delta-T thermal warning (8.5) [deg C] *)
    rAlarm_RoofDeltaT_Hyst_degC   : REAL;     (* Roof cooling water delta-T hysteresis (1.0) [deg C] *)
    rAlarm_RoofFlow_LL_m3_h       : REAL;     (* Water-cooled roof minimum cooling flow collapse trip (280.0) [m3/h] *)
    nDebounce_RoofDeltaT_HH_ms    : DINT;     (* Debounce timer for roof cooling delta-T HH [ms] *)
    nDebounce_RoofFlow_LL_ms      : DINT;     (* Debounce timer for roof cooling flow collapse LL [ms] *)
    bAlarm_RoofDeltaT_HH_Latched  : BOOL;     (* Latched roof cooling delta-T trip flag [bool] *)
    bAlarm_RoofFlow_LL_Latched    : BOOL;     (* Latched roof cooling flow collapse trip flag [bool] *)
    
    rAlarm_HydSupply_LL_bar       : REAL;     (* Proportional hydraulic pump low supply pressure trip (110.0) [bar] *)
    rAlarm_HydSupply_HH_bar       : REAL;     (* Proportional hydraulic line pressure relief trip (220.0) [bar] *)
    nDebounce_HydSupply_LL_ms     : DINT;     (* Debounce timer for hydraulic low pressure LL [ms] *)
    bAlarm_HydSupply_LL_Latched   : BOOL;     (* Latched hydraulic supply pressure failure trip flag [bool] *)
    
    (* --- SAFETY INTEGRITY SIF DUAL-CHANNEL MONITORING --- *)
    bSIF_EStop_Tripped            : BOOL;     (* SIF dual-channel E-Stop discrepancy or push-button opened [bool] *)
    bSIF_LadleCar_Lock_Tripped    : BOOL;     (* SIF ladle car positioning lock channel mismatch [bool] *)
    bSIF_Roof_Seal_Tripped        : BOOL;     (* SIF roof sand-seal positioning channel mismatch [bool] *)
    bSIF_Turret_Lock_Tripped      : BOOL;     (* SIF ladle turret mechanical locking pin channel mismatch [bool] *)
    bSIF_LaserScanner_Tripped     : BOOL;     (* SIF laser safety zone intrusion detected [bool] *)
    bSIF_MastAntiDrop_Tripped     : BOOL;     (* SIF mast anti-drift hydraulic check valve failure [bool] *)
    nSIF_Discrepancy_Timer_ms     : DINT;     (* Cross-channel discrepancy timer before latching safe trip [ms] *)
    bSIF_EmergencyDump_Latched    : BOOL;     (* Master Safety Latched trip forcing safe furnace de-energization [bool] *)
    
    (* --- ROLLING STATISTICAL PROCESS CONTROL (SPC) BUFFERS (10 HEATS) --- *)
    aSPC_TappingTemp_Buffer       : ARRAY[1..10] OF REAL; (* Circular buffer of final heat tapping temperatures [deg C] *)
    aSPC_Sulfur_Buffer            : ARRAY[1..10] OF REAL; (* Circular buffer of final heat sulfur concentrations [%] *)
    aSPC_Energy_Buffer            : ARRAY[1..10] OF REAL; (* Circular buffer of final heat specific energy consumptions [kWh/ton] *)
    nSPC_Heat_Counter             : INT;      (* Total accumulated completed heats counter [counts] *)
    nSPC_Buffer_Head              : INT;      (* Circular pointer index for latest heat insertion (1..10) [index] *)
    rUSL_TappingTemp_degC         : REAL;     (* Upper specification limit for steel tapping temperature (1630.0) [deg C] *)
    rLSL_TappingTemp_degC         : REAL;     (* Lower specification limit for steel tapping temperature (1610.0) [deg C] *)
    rTarget_TappingTemp_degC      : REAL;     (* Nominal target specification tapping temperature (1620.0) [deg C] *)
    rSPC_Sum_Temp                 : REAL;     (* Accumulator for running mean calculation [deg C] *)
    rSPC_SumSqDiff_Temp           : REAL;     (* Accumulator for running variance calculation [deg C^2] *)
    nSPC_Valid_Samples            : INT;      (* Number of valid historical heats in circular buffer [counts] *)
    
    (* --- LOOP COUNTERS & MATHEMATICAL TEMPORARIES --- *)
    i                             : INT;      (* Outer loop index for matrix operations [index] *)
    j                             : INT;      (* Inner loop index for matrix operations [index] *)
    k                             : INT;      (* Time step index for horizon propagation [index] *)
    rTemp_Calc1                   : REAL;     (* Temporary scratchpad arithmetic variable 1 [calc] *)
    rTemp_Calc2                   : REAL;     (* Temporary scratchpad arithmetic variable 2 [calc] *)
    rTemp_Calc3                   : REAL;     (* Temporary scratchpad arithmetic variable 3 [calc] *)
    rTemp_Calc4                   : REAL;     (* Temporary scratchpad arithmetic variable 4 [calc] *)
    rTemp_Diff12                  : REAL;     (* Channel 1 vs 2 discrepancy difference [calc] *)
    rTemp_Diff23                  : REAL;     (* Channel 2 vs 3 discrepancy difference [calc] *)
    rTemp_Diff31                  : REAL;     (* Channel 3 vs 1 discrepancy difference [calc] *)
END_VAR


(* ==================================================================================================== *)
(* FIRST-SCAN COLD-START & PARAMETER RE-INITIALIZATION (IEC 61131-3 COMPLIANT)                         *)
(* ==================================================================================================== *)
IF (NOT bCold_Start_Done) OR bCold_Start_Reset THEN
    (* --- RESET INTERNAL EXECUTION SEQUENCER & SCAN METRICS --- *)
    nScan_Counter := 0;
    nPackML_State := 1; (* PackML STOPPED state *)
    nPackML_PrevState := 0;
    nPackML_DwellTimer_ms := 0;
    bPackML_TransitionPermitted := FALSE;
    nMetallurgical_Phase := 1; (* Phase 1: LADLE_CAR_IN_POSITION_AND_ARGON_CONNECT *)
    nMetallurgical_PrevPhase := 0;
    nPhase_DwellTimer_ms := 0;
    rPhase_EnergyAccum_kWh := 0.0;
    rTotal_Heat_Energy_kWh := 0.0;
    rTotal_Heat_Argon_Nm3 := 0.0;
    bLRF_Cycle_Complete := FALSE;
    bLRF_Alarm_Summary := FALSE;
    bSafety_Circuits_Healthy := TRUE;
    bSIF_EmergencyDump_Latched := FALSE;
    
    (* --- TARGET METALLURGICAL PRODUCTION SETPOINTS (150-TON LRF BATCH) --- *)
    rTarget_Tapping_Temp_degC := 1620.0; (* Strict target +/- 3 deg C [deg C] *)
    rTarget_Max_Sulfur_Pct := 0.0050;   (* Deep desulfurization limit < 50 ppm [%] *)
    rTarget_Total_Al_Pct := 0.0350;     (* Killed steel deoxidation target 0.035% [%] *)
    rPhaseA_Impedance_SP_mOhm := 4.25;  (* Tri-electrode balanced arc impedance setpoint [mOhm] *)
    rPhaseB_Impedance_SP_mOhm := 4.25;  (* Tri-electrode balanced arc impedance setpoint [mOhm] *)
    rPhaseC_Impedance_SP_mOhm := 4.25;  (* Tri-electrode balanced arc impedance setpoint [mOhm] *)
    
    (* --- THERMODYNAMIC, FLUID DYNAMIC & REFRACTORY CONSTANTS --- *)
    rBath_Mass_kg := 150000.0;                  (* Nominal 150.0 metric tons steel payload [kg] *)
    rSpecificHeat_Steel_J_kg_K := 820.0;        (* Molten steel specific heat capacity at 1600 C [J/kg/K] *)
    rLadle_Bath_Diameter_m := 3.40;             (* Ladle refractory inside average diameter [m] *)
    rLadle_Bath_Depth_m := 2.65;                (* Molten steel liquid bath vertical depth [m] *)
    rSteel_Density_kg_m3 := 7050.0;             (* Liquid metal mass density at 1600 C [kg/m3] *)
    rSlag_Density_kg_m3 := 2800.0;              (* High-temperature liquid aluminate slag density [kg/m3] *)
    rGas_Constant_R := 8.31446;                 (* Universal gas constant [J/mol/K] *)
    rGravitational_Accel_m_s2 := 9.80665;       (* Local gravitational acceleration [m/s2] *)
    rAtmospheric_Pressure_Pa := 101325.0;       (* Ambient barometric pressure [Pa] *)
    rMolar_Mass_Steel_g_mol := 55.845;          (* Iron atomic weight [g/mol] *)
    rSecondary_Reactance_mOhm := 2.85;          (* Transformer secondary busbar delta reactance [mOhm] *)
    rArc_Voltage_Gradient_V_mm := 1.15;         (* Electric plasma potential field gradient [V/mm] *)
    rArc_CathodeAnode_Drop_V := 35.0;           (* Total electrode electrode-metal voltage drop [V] *)
    rArc_Deadband_Impedance_mOhm := 0.15;       (* Servo hunting suppression deadband width [mOhm] *)
    rTurkdogan_ks_m_s := 0.000185;              (* Interfacial mass transfer velocity constant [m/s] *)
    rSieverts_Constant_Hydrogen := 0.0480;      (* Sieverts coefficient for dissolved hydrogen [ppm/mbar^0.5] *)
    rFilter_Alpha_Fast := 0.150;                (* Fast digital low-pass filter coefficient (63% in 6.6 scans) [ratio] *)
    rFilter_Alpha_Slow := 0.025;                (* Slow digital low-pass filter coefficient [ratio] *)
    
    (* --- 2oo3 TMR TOLERANCE LIMITS & TIMERS --- *)
    rTol_Current_CT_kA := 3.50;                 (* 3.5 kA deviation between parallel CT channels [kA] *)
    rTol_Voltage_PT_V := 18.0;                  (* 18.0 V deviation between parallel PT channels [V] *)
    rTol_Mast_LVDT_mm := 5.0;                   (* 5.0 mm deviation between hydraulic mast LVDTs [mm] *)
    rTol_Plug_Press_bar := 1.20;                (* 1.2 bar deviation between porous plug transmitters [bar] *)
    rTol_Freeboard_Vac_mbar := 8.0;             (* 8.0 mbar deviation between vacuum gauges [mbar] *)
    rTol_Dip_Temp_degC := 6.0;                  (* 6.0 deg C deviation between dual dip thermocouples [deg C] *)
    rTol_Roof_RTD_degC := 2.5;                  (* 2.5 deg C deviation between roof water RTD elements [deg C] *)
    nMax_Discrepancy_Time_ms := 500;            (* 500 ms maximum discrepancy before fault escalation [ms] *)
    nTimer_Discrep_Current_ms := 0;
    nTimer_Discrep_Voltage_ms := 0;
    nTimer_Discrep_Mast1_ms := 0;
    nTimer_Discrep_Mast2_ms := 0;
    nTimer_Discrep_Mast3_ms := 0;
    nTimer_Discrep_Plug1_ms := 0;
    nTimer_Discrep_Plug2_ms := 0;
    nTimer_Discrep_Vacuum_ms := 0;
    nTimer_Discrep_DipTemp_ms := 0;
    nTimer_Discrep_RoofRTD_ms := 0;
    bDegraded_Current_Sensors := FALSE;
    bDegraded_Mast_Sensors := FALSE;
    bDegraded_Plug_Sensors := FALSE;
    bDegraded_Vacuum_Sensors := FALSE;
    
    (* --- MPC RECEDING-HORIZON SLEW RATES & BOUNDARY CLAMPS --- *)
    rMPC_LearningRate_Alpha := 0.0125;          (* Projected gradient descent learning step alpha [ratio] *)
    rMaxDeltaU_Mast_Pct := 8.0;                 (* 8% maximum hydraulic spool acceleration per 10 ms scan [%] *)
    rMaxDeltaU_Argon_Nm3_h := 3.5;              (* 3.5 Nm3/h maximum argon flow change per scan [Nm3/h] *)
    rMaxDeltaU_Wire_m_min := 15.0;              (* 15.0 m/min maximum cored-wire feed acceleration [m/min] *)
    rU_Min_Mast_Pct := -100.0;                  (* Full downward hydraulic mast speed limit [%] *)
    rU_Max_Mast_Pct := 100.0;                   (* Full upward hydraulic mast retract speed limit [%] *)
    rU_Min_Argon_Nm3_h := 5.0;                  (* 5.0 Nm3/h minimum bottom stirring to prevent steel freezing in plug [Nm3/h] *)
    rU_Max_Argon_Nm3_h := 150.0;                (* 150.0 Nm3/h violent boil desulfurization stirring limit [Nm3/h] *)
    rU_Min_Wire_m_min := 0.0;                   (* Wire feeder standstill minimum [m/min] *)
    rU_Max_Wire_m_min := 300.0;                 (* Wire feeder maximum speed limit [m/min] *)
    
    (* --- ANSI/ISA-18.2 ALARM TRIP POINTS & DEBOUNCE LIMITS --- *)
    rAlarm_SteelTemp_HH_degC := 1680.0;         (* High-High emergency trip: severe refractory dissolution [deg C] *)
    rAlarm_SteelTemp_H_degC := 1645.0;          (* High operational alarm: power reduction required [deg C] *)
    rAlarm_SteelTemp_L_degC := 1560.0;          (* Low operational alarm: power heating required [deg C] *)
    rAlarm_SteelTemp_LL_degC := 1530.0;         (* Low-Low emergency trip: liquidus skulling risk [deg C] *)
    rAlarm_SteelTemp_Hyst_degC := 4.0;          (* Temperature deadband hysteresis [deg C] *)
    rAlarm_ArcCurrent_HH_kA := 55.0;            (* High-High transformer overcurrent trip [kA] *)
    rAlarm_ArcCurrent_H_kA := 48.0;             (* High thermal transformer overload warning [kA] *)
    rAlarm_ArcCurrent_Hyst_kA := 1.5;           (* Current deadband hysteresis [kA] *)
    rAlarm_PlugPress_HH_bar := 18.0;            (* High-High porous plug infiltration blockage [bar] *)
    rAlarm_PlugPress_LL_bar := 1.5;             (* Low-Low porous plug steel penetration breakout hazard [bar] *)
    rAlarm_PlugPress_Hyst_bar := 0.5;           (* Pressure deadband hysteresis [bar] *)
    rAlarm_RoofDeltaT_HH_degC := 12.0;          (* High-High roof delta-T steam flash hazard [deg C] *)
    rAlarm_RoofDeltaT_H_degC := 8.5;            (* High roof delta-T thermal load warning [deg C] *)
    rAlarm_RoofDeltaT_Hyst_degC := 1.0;         (* Roof delta-T deadband hysteresis [deg C] *)
    rAlarm_RoofFlow_LL_m3_h := 280.0;           (* Low-Low cooling water flow collapse emergency trip [m3/h] *)
    rAlarm_HydSupply_LL_bar := 110.0;           (* Low-Low hydraulic pressure mast safety freeze [bar] *)
    rAlarm_HydSupply_HH_bar := 220.0;           (* High-High hydraulic relief valve safety trip [bar] *)
    nDebounce_SteelTemp_HH_ms := 0;
    nDebounce_SteelTemp_LL_ms := 0;
    nDebounce_ArcCurrent_HH_ms := 0;
    nDebounce_PlugPress_HH_ms := 0;
    nDebounce_PlugPress_LL_ms := 0;
    nDebounce_RoofDeltaT_HH_ms := 0;
    nDebounce_RoofFlow_LL_ms := 0;
    nDebounce_HydSupply_LL_ms := 0;
    bAlarm_SteelTemp_HH_Latched := FALSE;
    bAlarm_SteelTemp_LL_Latched := FALSE;
    bAlarm_ArcCurrent_HH_Latched := FALSE;
    bAlarm_Plug1_Clog_Latched := FALSE;
    bAlarm_Plug2_Clog_Latched := FALSE;
    bAlarm_Plug1_Breakout_Latched := FALSE;
    bAlarm_Plug2_Breakout_Latched := FALSE;
    bAlarm_RoofDeltaT_HH_Latched := FALSE;
    bAlarm_RoofFlow_LL_Latched := FALSE;
    bAlarm_HydSupply_LL_Latched := FALSE;
    
    (* --- STATISTICAL PROCESS CONTROL (SPC) 10-HEAT BUFFER INITIALIZATION --- *)
    nSPC_Heat_Counter := 0;
    nSPC_Buffer_Head := 1;
    nSPC_Valid_Samples := 0;
    rUSL_TappingTemp_degC := 1630.0;
    rLSL_TappingTemp_degC := 1610.0;
    rTarget_TappingTemp_degC := 1620.0;
    FOR i := 1 TO 10 DO
        aSPC_TappingTemp_Buffer[i] := 1620.0; (* Seed with nominal tapping temperature [deg C] *)
        aSPC_Sulfur_Buffer[i] := 0.0040;      (* Seed with nominal low sulfur [0.004%] *)
        aSPC_Energy_Buffer[i] := 42.5;        (* Seed with nominal energy [42.5 kWh/ton] *)
    END_FOR;
    rTappingTemp_Mean_degC := 1620.0;
    rTappingTemp_StdDev_degC := 1.50;
    rTappingTemp_Cp := 2.22;
    rTappingTemp_Cpk := 2.22;
    rOEE_Furnace_Availability := 98.5;
    
    (* --- STATE-SPACE TARGET SETPOINTS x_SP & INITIAL STATES --- *)
    aState_x_SP[1] := 1620.0;  (* x1: Target Liquid Steel Temperature [deg C] *)
    aState_x_SP[2] := 180.0;   (* x2: Target Slag-Metal Sulfur Partition Ls [ratio] *)
    aState_x_SP[3] := 2.5;     (* x3: Target Dissolved Oxygen Activity [ppm] *)
    aState_x_SP[4] := 1.8;     (* x4: Target Dissolved Hydrogen Content [ppm] *)
    aState_x_SP[5] := 0.65;    (* x5: Target Slag (FeO + MnO) Activity [%] *)
    aState_x_SP[6] := 18.5;    (* x6: Target Water-Cooled Roof Heat Flux [kW/m2] *)
    aState_x_SP[7] := 1.20;    (* x7: Target Graphite Sublimation Rate [kg/min] *)
    aState_x_SP[8] := 0.45;    (* x8: Target Argon Plume Eye Open Area [m2] *)
    
    FOR i := 1 TO 8 DO
        aState_x[i] := aState_x_SP[i];
        aState_x_prev[i] := aState_x_SP[i];
        aState_x_pred[i] := aState_x_SP[i];
        aState_y_meas[i] := aState_x_SP[i];
        aState_y_pred[i] := aState_x_SP[i];
    END_FOR;
    
    aControl_u_SP[1] := 14.5;  (* u1: Optimal Electric Arc Active Power [MW] *)
    aControl_u_SP[2] := 45.0;  (* u2: Optimal Total Bottom Argon Stirring [Nm3/h] *)
    aControl_u_SP[3] := 800.0; (* u3: Freeboard Chamber Atmospheric / Vacuum Pressure [mbar] *)
    aControl_u_SP[4] := 0.0;   (* u4: Aluminum Wire Feeding Rate [kg/min] *)
    aControl_u_SP[5] := 0.0;   (* u5: Synthetic Slag / Lime Addition Rate [kg/min] *)
    
    FOR i := 1 TO 5 DO
        aControl_u[i] := aControl_u_SP[i];
        aControl_u_prev[i] := aControl_u_SP[i];
    END_FOR;
    
    (* --- UNROLLED DISCRETE STATE-SPACE MATRIX mA (8x8 SYSTEM DYNAMICS) --- *)
    mA[1, 1] :=     0.99450; (* Row 1, Col 1 state-to-state coupling *)
    mA[1, 2] :=     0.00120; (* Row 1, Col 2 state-to-state coupling *)
    mA[1, 3] :=   -0.01500; (* Row 1, Col 3 state-to-state coupling *)
    mA[1, 4] :=     0.00000; (* Row 1, Col 4 state-to-state coupling *)
    mA[1, 5] :=   -0.02400; (* Row 1, Col 5 state-to-state coupling *)
    mA[1, 6] :=   -0.00850; (* Row 1, Col 6 state-to-state coupling *)
    mA[1, 7] :=   -0.00420; (* Row 1, Col 7 state-to-state coupling *)
    mA[1, 8] :=   -0.01200; (* Row 1, Col 8 state-to-state coupling *)
    mA[2, 1] :=     0.00280; (* Row 2, Col 1 state-to-state coupling *)
    mA[2, 2] :=     0.98200; (* Row 2, Col 2 state-to-state coupling *)
    mA[2, 3] :=   -0.08500; (* Row 2, Col 3 state-to-state coupling *)
    mA[2, 4] :=     0.00000; (* Row 2, Col 4 state-to-state coupling *)
    mA[2, 5] :=   -0.14500; (* Row 2, Col 5 state-to-state coupling *)
    mA[2, 6] :=     0.00000; (* Row 2, Col 6 state-to-state coupling *)
    mA[2, 7] :=     0.00000; (* Row 2, Col 7 state-to-state coupling *)
    mA[2, 8] :=   -0.01800; (* Row 2, Col 8 state-to-state coupling *)
    mA[3, 1] :=   -0.00150; (* Row 3, Col 1 state-to-state coupling *)
    mA[3, 2] :=   -0.00420; (* Row 3, Col 2 state-to-state coupling *)
    mA[3, 3] :=     0.92500; (* Row 3, Col 3 state-to-state coupling *)
    mA[3, 4] :=     0.00000; (* Row 3, Col 4 state-to-state coupling *)
    mA[3, 5] :=     0.06500; (* Row 3, Col 5 state-to-state coupling *)
    mA[3, 6] :=     0.00000; (* Row 3, Col 6 state-to-state coupling *)
    mA[3, 7] :=     0.00180; (* Row 3, Col 7 state-to-state coupling *)
    mA[3, 8] :=     0.04500; (* Row 3, Col 8 state-to-state coupling *)
    mA[4, 1] :=     0.00000; (* Row 4, Col 1 state-to-state coupling *)
    mA[4, 2] :=     0.00000; (* Row 4, Col 2 state-to-state coupling *)
    mA[4, 3] :=     0.00000; (* Row 4, Col 3 state-to-state coupling *)
    mA[4, 4] :=     0.97800; (* Row 4, Col 4 state-to-state coupling *)
    mA[4, 5] :=     0.00000; (* Row 4, Col 5 state-to-state coupling *)
    mA[4, 6] :=     0.00000; (* Row 4, Col 6 state-to-state coupling *)
    mA[4, 7] :=     0.00000; (* Row 4, Col 7 state-to-state coupling *)
    mA[4, 8] :=     0.00000; (* Row 4, Col 8 state-to-state coupling *)
    mA[5, 1] :=   -0.00080; (* Row 5, Col 1 state-to-state coupling *)
    mA[5, 2] :=   -0.01250; (* Row 5, Col 2 state-to-state coupling *)
    mA[5, 3] :=     0.03800; (* Row 5, Col 3 state-to-state coupling *)
    mA[5, 4] :=     0.00000; (* Row 5, Col 4 state-to-state coupling *)
    mA[5, 5] :=     0.96500; (* Row 5, Col 5 state-to-state coupling *)
    mA[5, 6] :=     0.00000; (* Row 5, Col 6 state-to-state coupling *)
    mA[5, 7] :=     0.00120; (* Row 5, Col 7 state-to-state coupling *)
    mA[5, 8] :=     0.02200; (* Row 5, Col 8 state-to-state coupling *)
    mA[6, 1] :=     0.01850; (* Row 6, Col 1 state-to-state coupling *)
    mA[6, 2] :=     0.00000; (* Row 6, Col 2 state-to-state coupling *)
    mA[6, 3] :=     0.00000; (* Row 6, Col 3 state-to-state coupling *)
    mA[6, 4] :=     0.00000; (* Row 6, Col 4 state-to-state coupling *)
    mA[6, 5] :=     0.00000; (* Row 6, Col 5 state-to-state coupling *)
    mA[6, 6] :=     0.91500; (* Row 6, Col 6 state-to-state coupling *)
    mA[6, 7] :=     0.00850; (* Row 6, Col 7 state-to-state coupling *)
    mA[6, 8] :=     0.04500; (* Row 6, Col 8 state-to-state coupling *)
    mA[7, 1] :=     0.00450; (* Row 7, Col 1 state-to-state coupling *)
    mA[7, 2] :=     0.00000; (* Row 7, Col 2 state-to-state coupling *)
    mA[7, 3] :=     0.00820; (* Row 7, Col 3 state-to-state coupling *)
    mA[7, 4] :=     0.00000; (* Row 7, Col 4 state-to-state coupling *)
    mA[7, 5] :=     0.00250; (* Row 7, Col 5 state-to-state coupling *)
    mA[7, 6] :=     0.00000; (* Row 7, Col 6 state-to-state coupling *)
    mA[7, 7] :=     0.94200; (* Row 7, Col 7 state-to-state coupling *)
    mA[7, 8] :=     0.00000; (* Row 7, Col 8 state-to-state coupling *)
    mA[8, 1] :=     0.00000; (* Row 8, Col 1 state-to-state coupling *)
    mA[8, 2] :=     0.00000; (* Row 8, Col 2 state-to-state coupling *)
    mA[8, 3] :=     0.00000; (* Row 8, Col 3 state-to-state coupling *)
    mA[8, 4] :=     0.00000; (* Row 8, Col 4 state-to-state coupling *)
    mA[8, 5] :=     0.00000; (* Row 8, Col 5 state-to-state coupling *)
    mA[8, 6] :=     0.00000; (* Row 8, Col 6 state-to-state coupling *)
    mA[8, 7] :=     0.00000; (* Row 8, Col 7 state-to-state coupling *)
    mA[8, 8] :=     0.88500; (* Row 8, Col 8 state-to-state coupling *)
    
    (* --- UNROLLED INPUT MATRIX mB (8x5 ACTUATOR COUPLING) --- *)
    mB[1, 1] :=     0.14500; (* State 1 input coupling from Actuator 1 *)
    mB[1, 2] :=   -0.02800; (* State 1 input coupling from Actuator 2 *)
    mB[1, 3] :=   -0.00120; (* State 1 input coupling from Actuator 3 *)
    mB[1, 4] :=     0.01250; (* State 1 input coupling from Actuator 4 *)
    mB[1, 5] :=   -0.03500; (* State 1 input coupling from Actuator 5 *)
    mB[2, 1] :=     0.00450; (* State 2 input coupling from Actuator 1 *)
    mB[2, 2] :=     0.08200; (* State 2 input coupling from Actuator 2 *)
    mB[2, 3] :=   -0.00080; (* State 2 input coupling from Actuator 3 *)
    mB[2, 4] :=     0.04500; (* State 2 input coupling from Actuator 4 *)
    mB[2, 5] :=     0.12500; (* State 2 input coupling from Actuator 5 *)
    mB[3, 1] :=     0.00120; (* State 3 input coupling from Actuator 1 *)
    mB[3, 2] :=     0.00450; (* State 3 input coupling from Actuator 2 *)
    mB[3, 3] :=   -0.00045; (* State 3 input coupling from Actuator 3 *)
    mB[3, 4] :=   -0.09500; (* State 3 input coupling from Actuator 4 *)
    mB[3, 5] :=   -0.01800; (* State 3 input coupling from Actuator 5 *)
    mB[4, 1] :=     0.00000; (* State 4 input coupling from Actuator 1 *)
    mB[4, 2] :=   -0.01200; (* State 4 input coupling from Actuator 2 *)
    mB[4, 3] :=     0.00420; (* State 4 input coupling from Actuator 3 *)
    mB[4, 4] :=     0.00000; (* State 4 input coupling from Actuator 4 *)
    mB[4, 5] :=     0.00000; (* State 4 input coupling from Actuator 5 *)
    mB[5, 1] :=     0.00280; (* State 5 input coupling from Actuator 1 *)
    mB[5, 2] :=     0.00850; (* State 5 input coupling from Actuator 2 *)
    mB[5, 3] :=   -0.00015; (* State 5 input coupling from Actuator 3 *)
    mB[5, 4] :=   -0.04200; (* State 5 input coupling from Actuator 4 *)
    mB[5, 5] :=   -0.06500; (* State 5 input coupling from Actuator 5 *)
    mB[6, 1] :=     0.38500; (* State 6 input coupling from Actuator 1 *)
    mB[6, 2] :=     0.04500; (* State 6 input coupling from Actuator 2 *)
    mB[6, 3] :=   -0.00250; (* State 6 input coupling from Actuator 3 *)
    mB[6, 4] :=     0.00000; (* State 6 input coupling from Actuator 4 *)
    mB[6, 5] :=   -0.08500; (* State 6 input coupling from Actuator 5 *)
    mB[7, 1] :=     0.04800; (* State 7 input coupling from Actuator 1 *)
    mB[7, 2] :=     0.00250; (* State 7 input coupling from Actuator 2 *)
    mB[7, 3] :=   -0.00080; (* State 7 input coupling from Actuator 3 *)
    mB[7, 4] :=     0.00000; (* State 7 input coupling from Actuator 4 *)
    mB[7, 5] :=     0.00150; (* State 7 input coupling from Actuator 5 *)
    mB[8, 1] :=     0.00000; (* State 8 input coupling from Actuator 1 *)
    mB[8, 2] :=     0.01850; (* State 8 input coupling from Actuator 2 *)
    mB[8, 3] :=   -0.00010; (* State 8 input coupling from Actuator 3 *)
    mB[8, 4] :=     0.00000; (* State 8 input coupling from Actuator 4 *)
    mB[8, 5] :=   -0.00450; (* State 8 input coupling from Actuator 5 *)
    
    (* --- UNROLLED OUTPUT OBSERVATION MATRIX mC (8x8 IDENTITY / SENSOR TRANSFORM) --- *)
    mC[1, 1] :=    1.00000;
    mC[1, 2] :=    0.00000;
    mC[1, 3] :=    0.00000;
    mC[1, 4] :=    0.00000;
    mC[1, 5] :=    0.00000;
    mC[1, 6] :=    0.00000;
    mC[1, 7] :=    0.00000;
    mC[1, 8] :=    0.00000;
    mC[2, 1] :=    0.00000;
    mC[2, 2] :=    1.00000;
    mC[2, 3] :=    0.00000;
    mC[2, 4] :=    0.00000;
    mC[2, 5] :=    0.00000;
    mC[2, 6] :=    0.00000;
    mC[2, 7] :=    0.00000;
    mC[2, 8] :=    0.00000;
    mC[3, 1] :=    0.00000;
    mC[3, 2] :=    0.00000;
    mC[3, 3] :=    1.00000;
    mC[3, 4] :=    0.00000;
    mC[3, 5] :=    0.00000;
    mC[3, 6] :=    0.00000;
    mC[3, 7] :=    0.00000;
    mC[3, 8] :=    0.00000;
    mC[4, 1] :=    0.00000;
    mC[4, 2] :=    0.00000;
    mC[4, 3] :=    0.00000;
    mC[4, 4] :=    1.00000;
    mC[4, 5] :=    0.00000;
    mC[4, 6] :=    0.00000;
    mC[4, 7] :=    0.00000;
    mC[4, 8] :=    0.00000;
    mC[5, 1] :=    0.00000;
    mC[5, 2] :=    0.00000;
    mC[5, 3] :=    0.00000;
    mC[5, 4] :=    0.00000;
    mC[5, 5] :=    1.00000;
    mC[5, 6] :=    0.00000;
    mC[5, 7] :=    0.00000;
    mC[5, 8] :=    0.00000;
    mC[6, 1] :=    0.00000;
    mC[6, 2] :=    0.00000;
    mC[6, 3] :=    0.00000;
    mC[6, 4] :=    0.00000;
    mC[6, 5] :=    0.00000;
    mC[6, 6] :=    1.00000;
    mC[6, 7] :=    0.00000;
    mC[6, 8] :=    0.00000;
    mC[7, 1] :=    0.00000;
    mC[7, 2] :=    0.00000;
    mC[7, 3] :=    0.00000;
    mC[7, 4] :=    0.00000;
    mC[7, 5] :=    0.00000;
    mC[7, 6] :=    0.00000;
    mC[7, 7] :=    1.00000;
    mC[7, 8] :=    0.00000;
    mC[8, 1] :=    0.00000;
    mC[8, 2] :=    0.00000;
    mC[8, 3] :=    0.00000;
    mC[8, 4] :=    0.00000;
    mC[8, 5] :=    0.00000;
    mC[8, 6] :=    0.00000;
    mC[8, 7] :=    0.00000;
    mC[8, 8] :=    1.00000;
    
    (* --- UNROLLED DIRECT FEEDTHROUGH MATRIX mD (8x5 ZERO MATRICES) --- *)
    mD[1, 1] :=    0.00000;
    mD[1, 2] :=    0.00000;
    mD[1, 3] :=    0.00000;
    mD[1, 4] :=    0.00000;
    mD[1, 5] :=    0.00000;
    mD[2, 1] :=    0.00000;
    mD[2, 2] :=    0.00000;
    mD[2, 3] :=    0.00000;
    mD[2, 4] :=    0.00000;
    mD[2, 5] :=    0.00000;
    mD[3, 1] :=    0.00000;
    mD[3, 2] :=    0.00000;
    mD[3, 3] :=    0.00000;
    mD[3, 4] :=    0.00000;
    mD[3, 5] :=    0.00000;
    mD[4, 1] :=    0.00000;
    mD[4, 2] :=    0.00000;
    mD[4, 3] :=    0.00000;
    mD[4, 4] :=    0.00000;
    mD[4, 5] :=    0.00000;
    mD[5, 1] :=    0.00000;
    mD[5, 2] :=    0.00000;
    mD[5, 3] :=    0.00000;
    mD[5, 4] :=    0.00000;
    mD[5, 5] :=    0.00000;
    mD[6, 1] :=    0.00000;
    mD[6, 2] :=    0.00000;
    mD[6, 3] :=    0.00000;
    mD[6, 4] :=    0.00000;
    mD[6, 5] :=    0.00000;
    mD[7, 1] :=    0.00000;
    mD[7, 2] :=    0.00000;
    mD[7, 3] :=    0.00000;
    mD[7, 4] :=    0.00000;
    mD[7, 5] :=    0.00000;
    mD[8, 1] :=    0.00000;
    mD[8, 2] :=    0.00000;
    mD[8, 3] :=    0.00000;
    mD[8, 4] :=    0.00000;
    mD[8, 5] :=    0.00000;
    
    (* --- UNROLLED LUENBERGER OBSERVER GAIN MATRIX mL (8x8 ESTIMATION UPDATE) --- *)
    mL[1, 1] :=    0.24500;
    mL[1, 2] :=    0.00000;
    mL[1, 3] :=    0.00000;
    mL[1, 4] :=    0.00000;
    mL[1, 5] :=    0.00000;
    mL[1, 6] :=    0.00000;
    mL[1, 7] :=    0.00000;
    mL[1, 8] :=    0.00000;
    mL[2, 1] :=    0.00000;
    mL[2, 2] :=    0.18500;
    mL[2, 3] :=    0.00000;
    mL[2, 4] :=    0.00000;
    mL[2, 5] :=    0.00000;
    mL[2, 6] :=    0.00000;
    mL[2, 7] :=    0.00000;
    mL[2, 8] :=    0.00000;
    mL[3, 1] :=    0.00000;
    mL[3, 2] :=    0.00000;
    mL[3, 3] :=    0.32000;
    mL[3, 4] :=    0.00000;
    mL[3, 5] :=    0.00000;
    mL[3, 6] :=    0.00000;
    mL[3, 7] :=    0.00000;
    mL[3, 8] :=    0.00000;
    mL[4, 1] :=    0.00000;
    mL[4, 2] :=    0.00000;
    mL[4, 3] :=    0.00000;
    mL[4, 4] :=    0.28000;
    mL[4, 5] :=    0.00000;
    mL[4, 6] :=    0.00000;
    mL[4, 7] :=    0.00000;
    mL[4, 8] :=    0.00000;
    mL[5, 1] :=    0.00000;
    mL[5, 2] :=    0.00000;
    mL[5, 3] :=    0.00000;
    mL[5, 4] :=    0.00000;
    mL[5, 5] :=    0.19500;
    mL[5, 6] :=    0.00000;
    mL[5, 7] :=    0.00000;
    mL[5, 8] :=    0.00000;
    mL[6, 1] :=    0.00000;
    mL[6, 2] :=    0.00000;
    mL[6, 3] :=    0.00000;
    mL[6, 4] :=    0.00000;
    mL[6, 5] :=    0.00000;
    mL[6, 6] :=    0.21000;
    mL[6, 7] :=    0.00000;
    mL[6, 8] :=    0.00000;
    mL[7, 1] :=    0.00000;
    mL[7, 2] :=    0.00000;
    mL[7, 3] :=    0.00000;
    mL[7, 4] :=    0.00000;
    mL[7, 5] :=    0.00000;
    mL[7, 6] :=    0.00000;
    mL[7, 7] :=    0.15000;
    mL[7, 8] :=    0.00000;
    mL[8, 1] :=    0.00000;
    mL[8, 2] :=    0.00000;
    mL[8, 3] :=    0.00000;
    mL[8, 4] :=    0.00000;
    mL[8, 5] :=    0.00000;
    mL[8, 6] :=    0.00000;
    mL[8, 7] :=    0.00000;
    mL[8, 8] :=    0.26500;
    
    (* --- UNROLLED MPC STATE PENALTY MATRIX mQ (8x8 QUADRATIC TRACKING WEIGHTS) --- *)
    mQ[1, 1] :=   12.50000;
    mQ[1, 2] :=    0.00000;
    mQ[1, 3] :=    0.00000;
    mQ[1, 4] :=    0.00000;
    mQ[1, 5] :=    0.00000;
    mQ[1, 6] :=    0.00000;
    mQ[1, 7] :=    0.00000;
    mQ[1, 8] :=    0.00000;
    mQ[2, 1] :=    0.00000;
    mQ[2, 2] :=    8.50000;
    mQ[2, 3] :=    0.00000;
    mQ[2, 4] :=    0.00000;
    mQ[2, 5] :=    0.00000;
    mQ[2, 6] :=    0.00000;
    mQ[2, 7] :=    0.00000;
    mQ[2, 8] :=    0.00000;
    mQ[3, 1] :=    0.00000;
    mQ[3, 2] :=    0.00000;
    mQ[3, 3] :=   15.00000;
    mQ[3, 4] :=    0.00000;
    mQ[3, 5] :=    0.00000;
    mQ[3, 6] :=    0.00000;
    mQ[3, 7] :=    0.00000;
    mQ[3, 8] :=    0.00000;
    mQ[4, 1] :=    0.00000;
    mQ[4, 2] :=    0.00000;
    mQ[4, 3] :=    0.00000;
    mQ[4, 4] :=    6.50000;
    mQ[4, 5] :=    0.00000;
    mQ[4, 6] :=    0.00000;
    mQ[4, 7] :=    0.00000;
    mQ[4, 8] :=    0.00000;
    mQ[5, 1] :=    0.00000;
    mQ[5, 2] :=    0.00000;
    mQ[5, 3] :=    0.00000;
    mQ[5, 4] :=    0.00000;
    mQ[5, 5] :=   10.00000;
    mQ[5, 6] :=    0.00000;
    mQ[5, 7] :=    0.00000;
    mQ[5, 8] :=    0.00000;
    mQ[6, 1] :=    0.00000;
    mQ[6, 2] :=    0.00000;
    mQ[6, 3] :=    0.00000;
    mQ[6, 4] :=    0.00000;
    mQ[6, 5] :=    0.00000;
    mQ[6, 6] :=    4.00000;
    mQ[6, 7] :=    0.00000;
    mQ[6, 8] :=    0.00000;
    mQ[7, 1] :=    0.00000;
    mQ[7, 2] :=    0.00000;
    mQ[7, 3] :=    0.00000;
    mQ[7, 4] :=    0.00000;
    mQ[7, 5] :=    0.00000;
    mQ[7, 6] :=    0.00000;
    mQ[7, 7] :=    2.50000;
    mQ[7, 8] :=    0.00000;
    mQ[8, 1] :=    0.00000;
    mQ[8, 2] :=    0.00000;
    mQ[8, 3] :=    0.00000;
    mQ[8, 4] :=    0.00000;
    mQ[8, 5] :=    0.00000;
    mQ[8, 6] :=    0.00000;
    mQ[8, 7] :=    0.00000;
    mQ[8, 8] :=    3.50000;
    
    (* --- UNROLLED MPC ACTUATOR PENALTY MATRIX mR (5x5 CONTROL EFFORT WEIGHTS) --- *)
    mR[1, 1] :=    1.85000;
    mR[1, 2] :=    0.00000;
    mR[1, 3] :=    0.00000;
    mR[1, 4] :=    0.00000;
    mR[1, 5] :=    0.00000;
    mR[2, 1] :=    0.00000;
    mR[2, 2] :=    2.40000;
    mR[2, 3] :=    0.00000;
    mR[2, 4] :=    0.00000;
    mR[2, 5] :=    0.00000;
    mR[3, 1] :=    0.00000;
    mR[3, 2] :=    0.00000;
    mR[3, 3] :=    1.20000;
    mR[3, 4] :=    0.00000;
    mR[3, 5] :=    0.00000;
    mR[4, 1] :=    0.00000;
    mR[4, 2] :=    0.00000;
    mR[4, 3] :=    0.00000;
    mR[4, 4] :=    5.50000;
    mR[4, 5] :=    0.00000;
    mR[5, 1] :=    0.00000;
    mR[5, 2] :=    0.00000;
    mR[5, 3] :=    0.00000;
    mR[5, 4] :=    0.00000;
    mR[5, 5] :=    3.20000;
    
    (* --- UNROLLED MPC TERMINAL COST MATRIX mP (8x8 TERMINAL LYAPUNOV WEIGHTS) --- *)
    mP[1, 1] :=   32.50000;
    mP[1, 2] :=    0.00000;
    mP[1, 3] :=    0.00000;
    mP[1, 4] :=    0.00000;
    mP[1, 5] :=    0.00000;
    mP[1, 6] :=    0.00000;
    mP[1, 7] :=    0.00000;
    mP[1, 8] :=    0.00000;
    mP[2, 1] :=    0.00000;
    mP[2, 2] :=   24.00000;
    mP[2, 3] :=    0.00000;
    mP[2, 4] :=    0.00000;
    mP[2, 5] :=    0.00000;
    mP[2, 6] :=    0.00000;
    mP[2, 7] :=    0.00000;
    mP[2, 8] :=    0.00000;
    mP[3, 1] :=    0.00000;
    mP[3, 2] :=    0.00000;
    mP[3, 3] :=   42.00000;
    mP[3, 4] :=    0.00000;
    mP[3, 5] :=    0.00000;
    mP[3, 6] :=    0.00000;
    mP[3, 7] :=    0.00000;
    mP[3, 8] :=    0.00000;
    mP[4, 1] :=    0.00000;
    mP[4, 2] :=    0.00000;
    mP[4, 3] :=    0.00000;
    mP[4, 4] :=   18.50000;
    mP[4, 5] :=    0.00000;
    mP[4, 6] :=    0.00000;
    mP[4, 7] :=    0.00000;
    mP[4, 8] :=    0.00000;
    mP[5, 1] :=    0.00000;
    mP[5, 2] :=    0.00000;
    mP[5, 3] :=    0.00000;
    mP[5, 4] :=    0.00000;
    mP[5, 5] :=   28.00000;
    mP[5, 6] :=    0.00000;
    mP[5, 7] :=    0.00000;
    mP[5, 8] :=    0.00000;
    mP[6, 1] :=    0.00000;
    mP[6, 2] :=    0.00000;
    mP[6, 3] :=    0.00000;
    mP[6, 4] :=    0.00000;
    mP[6, 5] :=    0.00000;
    mP[6, 6] :=   10.50000;
    mP[6, 7] :=    0.00000;
    mP[6, 8] :=    0.00000;
    mP[7, 1] :=    0.00000;
    mP[7, 2] :=    0.00000;
    mP[7, 3] :=    0.00000;
    mP[7, 4] :=    0.00000;
    mP[7, 5] :=    0.00000;
    mP[7, 6] :=    0.00000;
    mP[7, 7] :=    6.80000;
    mP[7, 8] :=    0.00000;
    mP[8, 1] :=    0.00000;
    mP[8, 2] :=    0.00000;
    mP[8, 3] :=    0.00000;
    mP[8, 4] :=    0.00000;
    mP[8, 5] :=    0.00000;
    mP[8, 6] :=    0.00000;
    mP[8, 7] :=    0.00000;
    mP[8, 8] :=    9.50000;
    
    (* --- LATCH FIRST-SCAN COLD START COMPLETION --- *)
    bCold_Start_Done := TRUE;
END_IF;


(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* ==================================================================================================== *)

(* --- CHANNEL 1: ELECTRODE PHASE A SECONDARY CURRENT (2oo3 TMR) --- *)
(* Functional Description: Electrode Phase A AC current measurement triad [kA] *)
rTemp_Diff12 := ABS(aPhaseA_Current_CT_kA[1] - aPhaseA_Current_CT_kA[2]);
rTemp_Diff23 := ABS(aPhaseA_Current_CT_kA[2] - aPhaseA_Current_CT_kA[3]);
rTemp_Diff31 := ABS(aPhaseA_Current_CT_kA[3] - aPhaseA_Current_CT_kA[1]);

IF (rTemp_Diff12 <= rTol_Current_CT_kA) AND (rTemp_Diff23 <= rTol_Current_CT_kA) AND (rTemp_Diff31 <= rTol_Current_CT_kA) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_PhaseA_Current_kA := (aPhaseA_Current_CT_kA[1] + aPhaseA_Current_CT_kA[2] + aPhaseA_Current_CT_kA[3]) / 3.0;
    nTimer_Discrep_Current_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Current_CT_kA) AND ((rTemp_Diff23 > rTol_Current_CT_kA) OR (rTemp_Diff31 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_PhaseA_Current_kA := (aPhaseA_Current_CT_kA[1] + aPhaseA_Current_CT_kA[2]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Current_CT_kA) AND ((rTemp_Diff12 > rTol_Current_CT_kA) OR (rTemp_Diff31 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_PhaseA_Current_kA := (aPhaseA_Current_CT_kA[2] + aPhaseA_Current_CT_kA[3]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Current_CT_kA) AND ((rTemp_Diff12 > rTol_Current_CT_kA) OR (rTemp_Diff23 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_PhaseA_Current_kA := (aPhaseA_Current_CT_kA[3] + aPhaseA_Current_CT_kA[1]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aPhaseA_Current_CT_kA[1] >= aPhaseA_Current_CT_kA[2] AND aPhaseA_Current_CT_kA[1] <= aPhaseA_Current_CT_kA[3]) OR (aPhaseA_Current_CT_kA[1] <= aPhaseA_Current_CT_kA[2] AND aPhaseA_Current_CT_kA[1] >= aPhaseA_Current_CT_kA[3]) THEN
        rVoted_PhaseA_Current_kA := aPhaseA_Current_CT_kA[1];
    ELSIF (aPhaseA_Current_CT_kA[2] >= aPhaseA_Current_CT_kA[1] AND aPhaseA_Current_CT_kA[2] <= aPhaseA_Current_CT_kA[3]) OR (aPhaseA_Current_CT_kA[2] <= aPhaseA_Current_CT_kA[1] AND aPhaseA_Current_CT_kA[2] >= aPhaseA_Current_CT_kA[3]) THEN
        rVoted_PhaseA_Current_kA := aPhaseA_Current_CT_kA[2];
    ELSE
        rVoted_PhaseA_Current_kA := aPhaseA_Current_CT_kA[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_PhaseA_Current_kA := rFilt_PhaseA_Current_kA + rFilter_Alpha_Fast * (rVoted_PhaseA_Current_kA - rFilt_PhaseA_Current_kA);

(* --- CHANNEL 2: ELECTRODE PHASE B SECONDARY CURRENT (2oo3 TMR) --- *)
(* Functional Description: Electrode Phase B AC current measurement triad [kA] *)
rTemp_Diff12 := ABS(aPhaseB_Current_CT_kA[1] - aPhaseB_Current_CT_kA[2]);
rTemp_Diff23 := ABS(aPhaseB_Current_CT_kA[2] - aPhaseB_Current_CT_kA[3]);
rTemp_Diff31 := ABS(aPhaseB_Current_CT_kA[3] - aPhaseB_Current_CT_kA[1]);

IF (rTemp_Diff12 <= rTol_Current_CT_kA) AND (rTemp_Diff23 <= rTol_Current_CT_kA) AND (rTemp_Diff31 <= rTol_Current_CT_kA) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_PhaseB_Current_kA := (aPhaseB_Current_CT_kA[1] + aPhaseB_Current_CT_kA[2] + aPhaseB_Current_CT_kA[3]) / 3.0;
    nTimer_Discrep_Current_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Current_CT_kA) AND ((rTemp_Diff23 > rTol_Current_CT_kA) OR (rTemp_Diff31 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_PhaseB_Current_kA := (aPhaseB_Current_CT_kA[1] + aPhaseB_Current_CT_kA[2]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Current_CT_kA) AND ((rTemp_Diff12 > rTol_Current_CT_kA) OR (rTemp_Diff31 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_PhaseB_Current_kA := (aPhaseB_Current_CT_kA[2] + aPhaseB_Current_CT_kA[3]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Current_CT_kA) AND ((rTemp_Diff12 > rTol_Current_CT_kA) OR (rTemp_Diff23 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_PhaseB_Current_kA := (aPhaseB_Current_CT_kA[3] + aPhaseB_Current_CT_kA[1]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aPhaseB_Current_CT_kA[1] >= aPhaseB_Current_CT_kA[2] AND aPhaseB_Current_CT_kA[1] <= aPhaseB_Current_CT_kA[3]) OR (aPhaseB_Current_CT_kA[1] <= aPhaseB_Current_CT_kA[2] AND aPhaseB_Current_CT_kA[1] >= aPhaseB_Current_CT_kA[3]) THEN
        rVoted_PhaseB_Current_kA := aPhaseB_Current_CT_kA[1];
    ELSIF (aPhaseB_Current_CT_kA[2] >= aPhaseB_Current_CT_kA[1] AND aPhaseB_Current_CT_kA[2] <= aPhaseB_Current_CT_kA[3]) OR (aPhaseB_Current_CT_kA[2] <= aPhaseB_Current_CT_kA[1] AND aPhaseB_Current_CT_kA[2] >= aPhaseB_Current_CT_kA[3]) THEN
        rVoted_PhaseB_Current_kA := aPhaseB_Current_CT_kA[2];
    ELSE
        rVoted_PhaseB_Current_kA := aPhaseB_Current_CT_kA[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_PhaseB_Current_kA := rFilt_PhaseB_Current_kA + rFilter_Alpha_Fast * (rVoted_PhaseB_Current_kA - rFilt_PhaseB_Current_kA);

(* --- CHANNEL 3: ELECTRODE PHASE C SECONDARY CURRENT (2oo3 TMR) --- *)
(* Functional Description: Electrode Phase C AC current measurement triad [kA] *)
rTemp_Diff12 := ABS(aPhaseC_Current_CT_kA[1] - aPhaseC_Current_CT_kA[2]);
rTemp_Diff23 := ABS(aPhaseC_Current_CT_kA[2] - aPhaseC_Current_CT_kA[3]);
rTemp_Diff31 := ABS(aPhaseC_Current_CT_kA[3] - aPhaseC_Current_CT_kA[1]);

IF (rTemp_Diff12 <= rTol_Current_CT_kA) AND (rTemp_Diff23 <= rTol_Current_CT_kA) AND (rTemp_Diff31 <= rTol_Current_CT_kA) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_PhaseC_Current_kA := (aPhaseC_Current_CT_kA[1] + aPhaseC_Current_CT_kA[2] + aPhaseC_Current_CT_kA[3]) / 3.0;
    nTimer_Discrep_Current_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Current_CT_kA) AND ((rTemp_Diff23 > rTol_Current_CT_kA) OR (rTemp_Diff31 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_PhaseC_Current_kA := (aPhaseC_Current_CT_kA[1] + aPhaseC_Current_CT_kA[2]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Current_CT_kA) AND ((rTemp_Diff12 > rTol_Current_CT_kA) OR (rTemp_Diff31 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_PhaseC_Current_kA := (aPhaseC_Current_CT_kA[2] + aPhaseC_Current_CT_kA[3]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Current_CT_kA) AND ((rTemp_Diff12 > rTol_Current_CT_kA) OR (rTemp_Diff23 > rTol_Current_CT_kA)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_PhaseC_Current_kA := (aPhaseC_Current_CT_kA[3] + aPhaseC_Current_CT_kA[1]) * 0.50;
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Current_ms := nTimer_Discrep_Current_ms + 10;
    IF nTimer_Discrep_Current_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aPhaseC_Current_CT_kA[1] >= aPhaseC_Current_CT_kA[2] AND aPhaseC_Current_CT_kA[1] <= aPhaseC_Current_CT_kA[3]) OR (aPhaseC_Current_CT_kA[1] <= aPhaseC_Current_CT_kA[2] AND aPhaseC_Current_CT_kA[1] >= aPhaseC_Current_CT_kA[3]) THEN
        rVoted_PhaseC_Current_kA := aPhaseC_Current_CT_kA[1];
    ELSIF (aPhaseC_Current_CT_kA[2] >= aPhaseC_Current_CT_kA[1] AND aPhaseC_Current_CT_kA[2] <= aPhaseC_Current_CT_kA[3]) OR (aPhaseC_Current_CT_kA[2] <= aPhaseC_Current_CT_kA[1] AND aPhaseC_Current_CT_kA[2] >= aPhaseC_Current_CT_kA[3]) THEN
        rVoted_PhaseC_Current_kA := aPhaseC_Current_CT_kA[2];
    ELSE
        rVoted_PhaseC_Current_kA := aPhaseC_Current_CT_kA[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_PhaseC_Current_kA := rFilt_PhaseC_Current_kA + rFilter_Alpha_Fast * (rVoted_PhaseC_Current_kA - rFilt_PhaseC_Current_kA);

(* --- CHANNEL 4: ELECTRODE PHASE A SECONDARY VOLTAGE (2oo3 TMR) --- *)
(* Functional Description: Electrode Phase A secondary potential PT triad [V] *)
rTemp_Diff12 := ABS(aPhaseA_Voltage_PT_V[1] - aPhaseA_Voltage_PT_V[2]);
rTemp_Diff23 := ABS(aPhaseA_Voltage_PT_V[2] - aPhaseA_Voltage_PT_V[3]);
rTemp_Diff31 := ABS(aPhaseA_Voltage_PT_V[3] - aPhaseA_Voltage_PT_V[1]);

IF (rTemp_Diff12 <= rTol_Voltage_PT_V) AND (rTemp_Diff23 <= rTol_Voltage_PT_V) AND (rTemp_Diff31 <= rTol_Voltage_PT_V) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_PhaseA_Voltage_V := (aPhaseA_Voltage_PT_V[1] + aPhaseA_Voltage_PT_V[2] + aPhaseA_Voltage_PT_V[3]) / 3.0;
    nTimer_Discrep_Voltage_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Voltage_PT_V) AND ((rTemp_Diff23 > rTol_Voltage_PT_V) OR (rTemp_Diff31 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_PhaseA_Voltage_V := (aPhaseA_Voltage_PT_V[1] + aPhaseA_Voltage_PT_V[2]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Voltage_PT_V) AND ((rTemp_Diff12 > rTol_Voltage_PT_V) OR (rTemp_Diff31 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_PhaseA_Voltage_V := (aPhaseA_Voltage_PT_V[2] + aPhaseA_Voltage_PT_V[3]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Voltage_PT_V) AND ((rTemp_Diff12 > rTol_Voltage_PT_V) OR (rTemp_Diff23 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_PhaseA_Voltage_V := (aPhaseA_Voltage_PT_V[3] + aPhaseA_Voltage_PT_V[1]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aPhaseA_Voltage_PT_V[1] >= aPhaseA_Voltage_PT_V[2] AND aPhaseA_Voltage_PT_V[1] <= aPhaseA_Voltage_PT_V[3]) OR (aPhaseA_Voltage_PT_V[1] <= aPhaseA_Voltage_PT_V[2] AND aPhaseA_Voltage_PT_V[1] >= aPhaseA_Voltage_PT_V[3]) THEN
        rVoted_PhaseA_Voltage_V := aPhaseA_Voltage_PT_V[1];
    ELSIF (aPhaseA_Voltage_PT_V[2] >= aPhaseA_Voltage_PT_V[1] AND aPhaseA_Voltage_PT_V[2] <= aPhaseA_Voltage_PT_V[3]) OR (aPhaseA_Voltage_PT_V[2] <= aPhaseA_Voltage_PT_V[1] AND aPhaseA_Voltage_PT_V[2] >= aPhaseA_Voltage_PT_V[3]) THEN
        rVoted_PhaseA_Voltage_V := aPhaseA_Voltage_PT_V[2];
    ELSE
        rVoted_PhaseA_Voltage_V := aPhaseA_Voltage_PT_V[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rTemp_Calc1 := rTemp_Calc1 + rFilter_Alpha_Fast * (rVoted_PhaseA_Voltage_V - rTemp_Calc1);

(* --- CHANNEL 5: ELECTRODE PHASE B SECONDARY VOLTAGE (2oo3 TMR) --- *)
(* Functional Description: Electrode Phase B secondary potential PT triad [V] *)
rTemp_Diff12 := ABS(aPhaseB_Voltage_PT_V[1] - aPhaseB_Voltage_PT_V[2]);
rTemp_Diff23 := ABS(aPhaseB_Voltage_PT_V[2] - aPhaseB_Voltage_PT_V[3]);
rTemp_Diff31 := ABS(aPhaseB_Voltage_PT_V[3] - aPhaseB_Voltage_PT_V[1]);

IF (rTemp_Diff12 <= rTol_Voltage_PT_V) AND (rTemp_Diff23 <= rTol_Voltage_PT_V) AND (rTemp_Diff31 <= rTol_Voltage_PT_V) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_PhaseB_Voltage_V := (aPhaseB_Voltage_PT_V[1] + aPhaseB_Voltage_PT_V[2] + aPhaseB_Voltage_PT_V[3]) / 3.0;
    nTimer_Discrep_Voltage_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Voltage_PT_V) AND ((rTemp_Diff23 > rTol_Voltage_PT_V) OR (rTemp_Diff31 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_PhaseB_Voltage_V := (aPhaseB_Voltage_PT_V[1] + aPhaseB_Voltage_PT_V[2]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Voltage_PT_V) AND ((rTemp_Diff12 > rTol_Voltage_PT_V) OR (rTemp_Diff31 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_PhaseB_Voltage_V := (aPhaseB_Voltage_PT_V[2] + aPhaseB_Voltage_PT_V[3]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Voltage_PT_V) AND ((rTemp_Diff12 > rTol_Voltage_PT_V) OR (rTemp_Diff23 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_PhaseB_Voltage_V := (aPhaseB_Voltage_PT_V[3] + aPhaseB_Voltage_PT_V[1]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aPhaseB_Voltage_PT_V[1] >= aPhaseB_Voltage_PT_V[2] AND aPhaseB_Voltage_PT_V[1] <= aPhaseB_Voltage_PT_V[3]) OR (aPhaseB_Voltage_PT_V[1] <= aPhaseB_Voltage_PT_V[2] AND aPhaseB_Voltage_PT_V[1] >= aPhaseB_Voltage_PT_V[3]) THEN
        rVoted_PhaseB_Voltage_V := aPhaseB_Voltage_PT_V[1];
    ELSIF (aPhaseB_Voltage_PT_V[2] >= aPhaseB_Voltage_PT_V[1] AND aPhaseB_Voltage_PT_V[2] <= aPhaseB_Voltage_PT_V[3]) OR (aPhaseB_Voltage_PT_V[2] <= aPhaseB_Voltage_PT_V[1] AND aPhaseB_Voltage_PT_V[2] >= aPhaseB_Voltage_PT_V[3]) THEN
        rVoted_PhaseB_Voltage_V := aPhaseB_Voltage_PT_V[2];
    ELSE
        rVoted_PhaseB_Voltage_V := aPhaseB_Voltage_PT_V[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rTemp_Calc2 := rTemp_Calc2 + rFilter_Alpha_Fast * (rVoted_PhaseB_Voltage_V - rTemp_Calc2);

(* --- CHANNEL 6: ELECTRODE PHASE C SECONDARY VOLTAGE (2oo3 TMR) --- *)
(* Functional Description: Electrode Phase C secondary potential PT triad [V] *)
rTemp_Diff12 := ABS(aPhaseC_Voltage_PT_V[1] - aPhaseC_Voltage_PT_V[2]);
rTemp_Diff23 := ABS(aPhaseC_Voltage_PT_V[2] - aPhaseC_Voltage_PT_V[3]);
rTemp_Diff31 := ABS(aPhaseC_Voltage_PT_V[3] - aPhaseC_Voltage_PT_V[1]);

IF (rTemp_Diff12 <= rTol_Voltage_PT_V) AND (rTemp_Diff23 <= rTol_Voltage_PT_V) AND (rTemp_Diff31 <= rTol_Voltage_PT_V) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_PhaseC_Voltage_V := (aPhaseC_Voltage_PT_V[1] + aPhaseC_Voltage_PT_V[2] + aPhaseC_Voltage_PT_V[3]) / 3.0;
    nTimer_Discrep_Voltage_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Voltage_PT_V) AND ((rTemp_Diff23 > rTol_Voltage_PT_V) OR (rTemp_Diff31 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_PhaseC_Voltage_V := (aPhaseC_Voltage_PT_V[1] + aPhaseC_Voltage_PT_V[2]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Voltage_PT_V) AND ((rTemp_Diff12 > rTol_Voltage_PT_V) OR (rTemp_Diff31 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_PhaseC_Voltage_V := (aPhaseC_Voltage_PT_V[2] + aPhaseC_Voltage_PT_V[3]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Voltage_PT_V) AND ((rTemp_Diff12 > rTol_Voltage_PT_V) OR (rTemp_Diff23 > rTol_Voltage_PT_V)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_PhaseC_Voltage_V := (aPhaseC_Voltage_PT_V[3] + aPhaseC_Voltage_PT_V[1]) * 0.50;
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Voltage_ms := nTimer_Discrep_Voltage_ms + 10;
    IF nTimer_Discrep_Voltage_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aPhaseC_Voltage_PT_V[1] >= aPhaseC_Voltage_PT_V[2] AND aPhaseC_Voltage_PT_V[1] <= aPhaseC_Voltage_PT_V[3]) OR (aPhaseC_Voltage_PT_V[1] <= aPhaseC_Voltage_PT_V[2] AND aPhaseC_Voltage_PT_V[1] >= aPhaseC_Voltage_PT_V[3]) THEN
        rVoted_PhaseC_Voltage_V := aPhaseC_Voltage_PT_V[1];
    ELSIF (aPhaseC_Voltage_PT_V[2] >= aPhaseC_Voltage_PT_V[1] AND aPhaseC_Voltage_PT_V[2] <= aPhaseC_Voltage_PT_V[3]) OR (aPhaseC_Voltage_PT_V[2] <= aPhaseC_Voltage_PT_V[1] AND aPhaseC_Voltage_PT_V[2] >= aPhaseC_Voltage_PT_V[3]) THEN
        rVoted_PhaseC_Voltage_V := aPhaseC_Voltage_PT_V[2];
    ELSE
        rVoted_PhaseC_Voltage_V := aPhaseC_Voltage_PT_V[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rTemp_Calc3 := rTemp_Calc3 + rFilter_Alpha_Fast * (rVoted_PhaseC_Voltage_V - rTemp_Calc3);

(* --- CHANNEL 7: ELECTRODE MAST 1 HYDRAULIC CYLINDER LVDT (2oo3 TMR) --- *)
(* Functional Description: Mast 1 hydraulic actuator stroke position LVDT triad [mm] *)
rTemp_Diff12 := ABS(aMast1_Position_LVDT_mm[1] - aMast1_Position_LVDT_mm[2]);
rTemp_Diff23 := ABS(aMast1_Position_LVDT_mm[2] - aMast1_Position_LVDT_mm[3]);
rTemp_Diff31 := ABS(aMast1_Position_LVDT_mm[3] - aMast1_Position_LVDT_mm[1]);

IF (rTemp_Diff12 <= rTol_Mast_LVDT_mm) AND (rTemp_Diff23 <= rTol_Mast_LVDT_mm) AND (rTemp_Diff31 <= rTol_Mast_LVDT_mm) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Mast1_Pos_mm := (aMast1_Position_LVDT_mm[1] + aMast1_Position_LVDT_mm[2] + aMast1_Position_LVDT_mm[3]) / 3.0;
    nTimer_Discrep_Mast1_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff23 > rTol_Mast_LVDT_mm) OR (rTemp_Diff31 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Mast1_Pos_mm := (aMast1_Position_LVDT_mm[1] + aMast1_Position_LVDT_mm[2]) * 0.50;
    nTimer_Discrep_Mast1_ms := nTimer_Discrep_Mast1_ms + 10;
    IF nTimer_Discrep_Mast1_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff12 > rTol_Mast_LVDT_mm) OR (rTemp_Diff31 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Mast1_Pos_mm := (aMast1_Position_LVDT_mm[2] + aMast1_Position_LVDT_mm[3]) * 0.50;
    nTimer_Discrep_Mast1_ms := nTimer_Discrep_Mast1_ms + 10;
    IF nTimer_Discrep_Mast1_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff12 > rTol_Mast_LVDT_mm) OR (rTemp_Diff23 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Mast1_Pos_mm := (aMast1_Position_LVDT_mm[3] + aMast1_Position_LVDT_mm[1]) * 0.50;
    nTimer_Discrep_Mast1_ms := nTimer_Discrep_Mast1_ms + 10;
    IF nTimer_Discrep_Mast1_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Mast1_ms := nTimer_Discrep_Mast1_ms + 10;
    IF nTimer_Discrep_Mast1_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aMast1_Position_LVDT_mm[1] >= aMast1_Position_LVDT_mm[2] AND aMast1_Position_LVDT_mm[1] <= aMast1_Position_LVDT_mm[3]) OR (aMast1_Position_LVDT_mm[1] <= aMast1_Position_LVDT_mm[2] AND aMast1_Position_LVDT_mm[1] >= aMast1_Position_LVDT_mm[3]) THEN
        rVoted_Mast1_Pos_mm := aMast1_Position_LVDT_mm[1];
    ELSIF (aMast1_Position_LVDT_mm[2] >= aMast1_Position_LVDT_mm[1] AND aMast1_Position_LVDT_mm[2] <= aMast1_Position_LVDT_mm[3]) OR (aMast1_Position_LVDT_mm[2] <= aMast1_Position_LVDT_mm[1] AND aMast1_Position_LVDT_mm[2] >= aMast1_Position_LVDT_mm[3]) THEN
        rVoted_Mast1_Pos_mm := aMast1_Position_LVDT_mm[2];
    ELSE
        rVoted_Mast1_Pos_mm := aMast1_Position_LVDT_mm[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_Mast1_Pos_mm := rFilt_Mast1_Pos_mm + rFilter_Alpha_Fast * (rVoted_Mast1_Pos_mm - rFilt_Mast1_Pos_mm);

(* --- CHANNEL 8: ELECTRODE MAST 2 HYDRAULIC CYLINDER LVDT (2oo3 TMR) --- *)
(* Functional Description: Mast 2 hydraulic actuator stroke position LVDT triad [mm] *)
rTemp_Diff12 := ABS(aMast2_Position_LVDT_mm[1] - aMast2_Position_LVDT_mm[2]);
rTemp_Diff23 := ABS(aMast2_Position_LVDT_mm[2] - aMast2_Position_LVDT_mm[3]);
rTemp_Diff31 := ABS(aMast2_Position_LVDT_mm[3] - aMast2_Position_LVDT_mm[1]);

IF (rTemp_Diff12 <= rTol_Mast_LVDT_mm) AND (rTemp_Diff23 <= rTol_Mast_LVDT_mm) AND (rTemp_Diff31 <= rTol_Mast_LVDT_mm) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Mast2_Pos_mm := (aMast2_Position_LVDT_mm[1] + aMast2_Position_LVDT_mm[2] + aMast2_Position_LVDT_mm[3]) / 3.0;
    nTimer_Discrep_Mast2_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff23 > rTol_Mast_LVDT_mm) OR (rTemp_Diff31 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Mast2_Pos_mm := (aMast2_Position_LVDT_mm[1] + aMast2_Position_LVDT_mm[2]) * 0.50;
    nTimer_Discrep_Mast2_ms := nTimer_Discrep_Mast2_ms + 10;
    IF nTimer_Discrep_Mast2_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff12 > rTol_Mast_LVDT_mm) OR (rTemp_Diff31 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Mast2_Pos_mm := (aMast2_Position_LVDT_mm[2] + aMast2_Position_LVDT_mm[3]) * 0.50;
    nTimer_Discrep_Mast2_ms := nTimer_Discrep_Mast2_ms + 10;
    IF nTimer_Discrep_Mast2_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff12 > rTol_Mast_LVDT_mm) OR (rTemp_Diff23 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Mast2_Pos_mm := (aMast2_Position_LVDT_mm[3] + aMast2_Position_LVDT_mm[1]) * 0.50;
    nTimer_Discrep_Mast2_ms := nTimer_Discrep_Mast2_ms + 10;
    IF nTimer_Discrep_Mast2_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Mast2_ms := nTimer_Discrep_Mast2_ms + 10;
    IF nTimer_Discrep_Mast2_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aMast2_Position_LVDT_mm[1] >= aMast2_Position_LVDT_mm[2] AND aMast2_Position_LVDT_mm[1] <= aMast2_Position_LVDT_mm[3]) OR (aMast2_Position_LVDT_mm[1] <= aMast2_Position_LVDT_mm[2] AND aMast2_Position_LVDT_mm[1] >= aMast2_Position_LVDT_mm[3]) THEN
        rVoted_Mast2_Pos_mm := aMast2_Position_LVDT_mm[1];
    ELSIF (aMast2_Position_LVDT_mm[2] >= aMast2_Position_LVDT_mm[1] AND aMast2_Position_LVDT_mm[2] <= aMast2_Position_LVDT_mm[3]) OR (aMast2_Position_LVDT_mm[2] <= aMast2_Position_LVDT_mm[1] AND aMast2_Position_LVDT_mm[2] >= aMast2_Position_LVDT_mm[3]) THEN
        rVoted_Mast2_Pos_mm := aMast2_Position_LVDT_mm[2];
    ELSE
        rVoted_Mast2_Pos_mm := aMast2_Position_LVDT_mm[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_Mast2_Pos_mm := rFilt_Mast2_Pos_mm + rFilter_Alpha_Fast * (rVoted_Mast2_Pos_mm - rFilt_Mast2_Pos_mm);

(* --- CHANNEL 9: ELECTRODE MAST 3 HYDRAULIC CYLINDER LVDT (2oo3 TMR) --- *)
(* Functional Description: Mast 3 hydraulic actuator stroke position LVDT triad [mm] *)
rTemp_Diff12 := ABS(aMast3_Position_LVDT_mm[1] - aMast3_Position_LVDT_mm[2]);
rTemp_Diff23 := ABS(aMast3_Position_LVDT_mm[2] - aMast3_Position_LVDT_mm[3]);
rTemp_Diff31 := ABS(aMast3_Position_LVDT_mm[3] - aMast3_Position_LVDT_mm[1]);

IF (rTemp_Diff12 <= rTol_Mast_LVDT_mm) AND (rTemp_Diff23 <= rTol_Mast_LVDT_mm) AND (rTemp_Diff31 <= rTol_Mast_LVDT_mm) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Mast3_Pos_mm := (aMast3_Position_LVDT_mm[1] + aMast3_Position_LVDT_mm[2] + aMast3_Position_LVDT_mm[3]) / 3.0;
    nTimer_Discrep_Mast3_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff23 > rTol_Mast_LVDT_mm) OR (rTemp_Diff31 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Mast3_Pos_mm := (aMast3_Position_LVDT_mm[1] + aMast3_Position_LVDT_mm[2]) * 0.50;
    nTimer_Discrep_Mast3_ms := nTimer_Discrep_Mast3_ms + 10;
    IF nTimer_Discrep_Mast3_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff12 > rTol_Mast_LVDT_mm) OR (rTemp_Diff31 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Mast3_Pos_mm := (aMast3_Position_LVDT_mm[2] + aMast3_Position_LVDT_mm[3]) * 0.50;
    nTimer_Discrep_Mast3_ms := nTimer_Discrep_Mast3_ms + 10;
    IF nTimer_Discrep_Mast3_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Mast_LVDT_mm) AND ((rTemp_Diff12 > rTol_Mast_LVDT_mm) OR (rTemp_Diff23 > rTol_Mast_LVDT_mm)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Mast3_Pos_mm := (aMast3_Position_LVDT_mm[3] + aMast3_Position_LVDT_mm[1]) * 0.50;
    nTimer_Discrep_Mast3_ms := nTimer_Discrep_Mast3_ms + 10;
    IF nTimer_Discrep_Mast3_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Mast3_ms := nTimer_Discrep_Mast3_ms + 10;
    IF nTimer_Discrep_Mast3_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Mast_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aMast3_Position_LVDT_mm[1] >= aMast3_Position_LVDT_mm[2] AND aMast3_Position_LVDT_mm[1] <= aMast3_Position_LVDT_mm[3]) OR (aMast3_Position_LVDT_mm[1] <= aMast3_Position_LVDT_mm[2] AND aMast3_Position_LVDT_mm[1] >= aMast3_Position_LVDT_mm[3]) THEN
        rVoted_Mast3_Pos_mm := aMast3_Position_LVDT_mm[1];
    ELSIF (aMast3_Position_LVDT_mm[2] >= aMast3_Position_LVDT_mm[1] AND aMast3_Position_LVDT_mm[2] <= aMast3_Position_LVDT_mm[3]) OR (aMast3_Position_LVDT_mm[2] <= aMast3_Position_LVDT_mm[1] AND aMast3_Position_LVDT_mm[2] >= aMast3_Position_LVDT_mm[3]) THEN
        rVoted_Mast3_Pos_mm := aMast3_Position_LVDT_mm[2];
    ELSE
        rVoted_Mast3_Pos_mm := aMast3_Position_LVDT_mm[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_Mast3_Pos_mm := rFilt_Mast3_Pos_mm + rFilter_Alpha_Fast * (rVoted_Mast3_Pos_mm - rFilt_Mast3_Pos_mm);

(* --- CHANNEL 10: POROUS PLUG 1 BOTTOM ARGON BACKPRESSURE (2oo3 TMR) --- *)
(* Functional Description: Ladle bottom porous plug 1 line pressure transmitter triad [bar] *)
rTemp_Diff12 := ABS(aPlug1_Argon_Press_bar[1] - aPlug1_Argon_Press_bar[2]);
rTemp_Diff23 := ABS(aPlug1_Argon_Press_bar[2] - aPlug1_Argon_Press_bar[3]);
rTemp_Diff31 := ABS(aPlug1_Argon_Press_bar[3] - aPlug1_Argon_Press_bar[1]);

IF (rTemp_Diff12 <= rTol_Plug_Press_bar) AND (rTemp_Diff23 <= rTol_Plug_Press_bar) AND (rTemp_Diff31 <= rTol_Plug_Press_bar) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Plug1_Press_bar := (aPlug1_Argon_Press_bar[1] + aPlug1_Argon_Press_bar[2] + aPlug1_Argon_Press_bar[3]) / 3.0;
    nTimer_Discrep_Plug1_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Plug_Press_bar) AND ((rTemp_Diff23 > rTol_Plug_Press_bar) OR (rTemp_Diff31 > rTol_Plug_Press_bar)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Plug1_Press_bar := (aPlug1_Argon_Press_bar[1] + aPlug1_Argon_Press_bar[2]) * 0.50;
    nTimer_Discrep_Plug1_ms := nTimer_Discrep_Plug1_ms + 10;
    IF nTimer_Discrep_Plug1_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Plug_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Plug_Press_bar) AND ((rTemp_Diff12 > rTol_Plug_Press_bar) OR (rTemp_Diff31 > rTol_Plug_Press_bar)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Plug1_Press_bar := (aPlug1_Argon_Press_bar[2] + aPlug1_Argon_Press_bar[3]) * 0.50;
    nTimer_Discrep_Plug1_ms := nTimer_Discrep_Plug1_ms + 10;
    IF nTimer_Discrep_Plug1_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Plug_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Plug_Press_bar) AND ((rTemp_Diff12 > rTol_Plug_Press_bar) OR (rTemp_Diff23 > rTol_Plug_Press_bar)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Plug1_Press_bar := (aPlug1_Argon_Press_bar[3] + aPlug1_Argon_Press_bar[1]) * 0.50;
    nTimer_Discrep_Plug1_ms := nTimer_Discrep_Plug1_ms + 10;
    IF nTimer_Discrep_Plug1_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Plug_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Plug1_ms := nTimer_Discrep_Plug1_ms + 10;
    IF nTimer_Discrep_Plug1_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Plug_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aPlug1_Argon_Press_bar[1] >= aPlug1_Argon_Press_bar[2] AND aPlug1_Argon_Press_bar[1] <= aPlug1_Argon_Press_bar[3]) OR (aPlug1_Argon_Press_bar[1] <= aPlug1_Argon_Press_bar[2] AND aPlug1_Argon_Press_bar[1] >= aPlug1_Argon_Press_bar[3]) THEN
        rVoted_Plug1_Press_bar := aPlug1_Argon_Press_bar[1];
    ELSIF (aPlug1_Argon_Press_bar[2] >= aPlug1_Argon_Press_bar[1] AND aPlug1_Argon_Press_bar[2] <= aPlug1_Argon_Press_bar[3]) OR (aPlug1_Argon_Press_bar[2] <= aPlug1_Argon_Press_bar[1] AND aPlug1_Argon_Press_bar[2] >= aPlug1_Argon_Press_bar[3]) THEN
        rVoted_Plug1_Press_bar := aPlug1_Argon_Press_bar[2];
    ELSE
        rVoted_Plug1_Press_bar := aPlug1_Argon_Press_bar[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_Plug1_Press_bar := rFilt_Plug1_Press_bar + rFilter_Alpha_Slow * (rVoted_Plug1_Press_bar - rFilt_Plug1_Press_bar);

(* --- CHANNEL 11: POROUS PLUG 2 BOTTOM ARGON BACKPRESSURE (2oo3 TMR) --- *)
(* Functional Description: Ladle bottom porous plug 2 line pressure transmitter triad [bar] *)
rTemp_Diff12 := ABS(aPlug2_Argon_Press_bar[1] - aPlug2_Argon_Press_bar[2]);
rTemp_Diff23 := ABS(aPlug2_Argon_Press_bar[2] - aPlug2_Argon_Press_bar[3]);
rTemp_Diff31 := ABS(aPlug2_Argon_Press_bar[3] - aPlug2_Argon_Press_bar[1]);

IF (rTemp_Diff12 <= rTol_Plug_Press_bar) AND (rTemp_Diff23 <= rTol_Plug_Press_bar) AND (rTemp_Diff31 <= rTol_Plug_Press_bar) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Plug2_Press_bar := (aPlug2_Argon_Press_bar[1] + aPlug2_Argon_Press_bar[2] + aPlug2_Argon_Press_bar[3]) / 3.0;
    nTimer_Discrep_Plug2_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Plug_Press_bar) AND ((rTemp_Diff23 > rTol_Plug_Press_bar) OR (rTemp_Diff31 > rTol_Plug_Press_bar)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Plug2_Press_bar := (aPlug2_Argon_Press_bar[1] + aPlug2_Argon_Press_bar[2]) * 0.50;
    nTimer_Discrep_Plug2_ms := nTimer_Discrep_Plug2_ms + 10;
    IF nTimer_Discrep_Plug2_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Plug_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Plug_Press_bar) AND ((rTemp_Diff12 > rTol_Plug_Press_bar) OR (rTemp_Diff31 > rTol_Plug_Press_bar)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Plug2_Press_bar := (aPlug2_Argon_Press_bar[2] + aPlug2_Argon_Press_bar[3]) * 0.50;
    nTimer_Discrep_Plug2_ms := nTimer_Discrep_Plug2_ms + 10;
    IF nTimer_Discrep_Plug2_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Plug_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Plug_Press_bar) AND ((rTemp_Diff12 > rTol_Plug_Press_bar) OR (rTemp_Diff23 > rTol_Plug_Press_bar)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Plug2_Press_bar := (aPlug2_Argon_Press_bar[3] + aPlug2_Argon_Press_bar[1]) * 0.50;
    nTimer_Discrep_Plug2_ms := nTimer_Discrep_Plug2_ms + 10;
    IF nTimer_Discrep_Plug2_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Plug_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Plug2_ms := nTimer_Discrep_Plug2_ms + 10;
    IF nTimer_Discrep_Plug2_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Plug_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aPlug2_Argon_Press_bar[1] >= aPlug2_Argon_Press_bar[2] AND aPlug2_Argon_Press_bar[1] <= aPlug2_Argon_Press_bar[3]) OR (aPlug2_Argon_Press_bar[1] <= aPlug2_Argon_Press_bar[2] AND aPlug2_Argon_Press_bar[1] >= aPlug2_Argon_Press_bar[3]) THEN
        rVoted_Plug2_Press_bar := aPlug2_Argon_Press_bar[1];
    ELSIF (aPlug2_Argon_Press_bar[2] >= aPlug2_Argon_Press_bar[1] AND aPlug2_Argon_Press_bar[2] <= aPlug2_Argon_Press_bar[3]) OR (aPlug2_Argon_Press_bar[2] <= aPlug2_Argon_Press_bar[1] AND aPlug2_Argon_Press_bar[2] >= aPlug2_Argon_Press_bar[3]) THEN
        rVoted_Plug2_Press_bar := aPlug2_Argon_Press_bar[2];
    ELSE
        rVoted_Plug2_Press_bar := aPlug2_Argon_Press_bar[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_Plug2_Press_bar := rFilt_Plug2_Press_bar + rFilter_Alpha_Slow * (rVoted_Plug2_Press_bar - rFilt_Plug2_Press_bar);

(* --- CHANNEL 12: LADLE FREEBOARD VACUUM CHAMBER PRESSURE (2oo3 TMR) --- *)
(* Functional Description: Vacuum degassing freeboard capacitive diaphragm gauge triad [mbar] *)
rTemp_Diff12 := ABS(aFreeboard_Vacuum_mbar[1] - aFreeboard_Vacuum_mbar[2]);
rTemp_Diff23 := ABS(aFreeboard_Vacuum_mbar[2] - aFreeboard_Vacuum_mbar[3]);
rTemp_Diff31 := ABS(aFreeboard_Vacuum_mbar[3] - aFreeboard_Vacuum_mbar[1]);

IF (rTemp_Diff12 <= rTol_Freeboard_Vac_mbar) AND (rTemp_Diff23 <= rTol_Freeboard_Vac_mbar) AND (rTemp_Diff31 <= rTol_Freeboard_Vac_mbar) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Freeboard_Vac_mbar := (aFreeboard_Vacuum_mbar[1] + aFreeboard_Vacuum_mbar[2] + aFreeboard_Vacuum_mbar[3]) / 3.0;
    nTimer_Discrep_Vacuum_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Freeboard_Vac_mbar) AND ((rTemp_Diff23 > rTol_Freeboard_Vac_mbar) OR (rTemp_Diff31 > rTol_Freeboard_Vac_mbar)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Freeboard_Vac_mbar := (aFreeboard_Vacuum_mbar[1] + aFreeboard_Vacuum_mbar[2]) * 0.50;
    nTimer_Discrep_Vacuum_ms := nTimer_Discrep_Vacuum_ms + 10;
    IF nTimer_Discrep_Vacuum_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Vacuum_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Freeboard_Vac_mbar) AND ((rTemp_Diff12 > rTol_Freeboard_Vac_mbar) OR (rTemp_Diff31 > rTol_Freeboard_Vac_mbar)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Freeboard_Vac_mbar := (aFreeboard_Vacuum_mbar[2] + aFreeboard_Vacuum_mbar[3]) * 0.50;
    nTimer_Discrep_Vacuum_ms := nTimer_Discrep_Vacuum_ms + 10;
    IF nTimer_Discrep_Vacuum_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Vacuum_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Freeboard_Vac_mbar) AND ((rTemp_Diff12 > rTol_Freeboard_Vac_mbar) OR (rTemp_Diff23 > rTol_Freeboard_Vac_mbar)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Freeboard_Vac_mbar := (aFreeboard_Vacuum_mbar[3] + aFreeboard_Vacuum_mbar[1]) * 0.50;
    nTimer_Discrep_Vacuum_ms := nTimer_Discrep_Vacuum_ms + 10;
    IF nTimer_Discrep_Vacuum_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Vacuum_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_Vacuum_ms := nTimer_Discrep_Vacuum_ms + 10;
    IF nTimer_Discrep_Vacuum_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Vacuum_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aFreeboard_Vacuum_mbar[1] >= aFreeboard_Vacuum_mbar[2] AND aFreeboard_Vacuum_mbar[1] <= aFreeboard_Vacuum_mbar[3]) OR (aFreeboard_Vacuum_mbar[1] <= aFreeboard_Vacuum_mbar[2] AND aFreeboard_Vacuum_mbar[1] >= aFreeboard_Vacuum_mbar[3]) THEN
        rVoted_Freeboard_Vac_mbar := aFreeboard_Vacuum_mbar[1];
    ELSIF (aFreeboard_Vacuum_mbar[2] >= aFreeboard_Vacuum_mbar[1] AND aFreeboard_Vacuum_mbar[2] <= aFreeboard_Vacuum_mbar[3]) OR (aFreeboard_Vacuum_mbar[2] <= aFreeboard_Vacuum_mbar[1] AND aFreeboard_Vacuum_mbar[2] >= aFreeboard_Vacuum_mbar[3]) THEN
        rVoted_Freeboard_Vac_mbar := aFreeboard_Vacuum_mbar[2];
    ELSE
        rVoted_Freeboard_Vac_mbar := aFreeboard_Vacuum_mbar[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rFilt_Vacuum_mbar := rFilt_Vacuum_mbar + rFilter_Alpha_Slow * (rVoted_Freeboard_Vac_mbar - rFilt_Vacuum_mbar);

(* --- CHANNEL 13: IMMERSION THERMOCOUPLE DIP PROBE (2oo3 TMR) --- *)
(* Functional Description: Pt-Rh disposable sub-lance immersion temperature dip triad [deg C] *)
rTemp_Diff12 := ABS(aDip_Temp_degC[1] - aDip_Temp_degC[2]);
rTemp_Diff23 := ABS(aDip_Temp_degC[2] - aDip_Temp_degC[3]);
rTemp_Diff31 := ABS(aDip_Temp_degC[3] - aDip_Temp_degC[1]);

IF (rTemp_Diff12 <= rTol_Dip_Temp_degC) AND (rTemp_Diff23 <= rTol_Dip_Temp_degC) AND (rTemp_Diff31 <= rTol_Dip_Temp_degC) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Dip_Temp_degC := (aDip_Temp_degC[1] + aDip_Temp_degC[2] + aDip_Temp_degC[3]) / 3.0;
    nTimer_Discrep_DipTemp_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Dip_Temp_degC) AND ((rTemp_Diff23 > rTol_Dip_Temp_degC) OR (rTemp_Diff31 > rTol_Dip_Temp_degC)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Dip_Temp_degC := (aDip_Temp_degC[1] + aDip_Temp_degC[2]) * 0.50;
    nTimer_Discrep_DipTemp_ms := nTimer_Discrep_DipTemp_ms + 10;
    IF nTimer_Discrep_DipTemp_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Dip_Temp_degC) AND ((rTemp_Diff12 > rTol_Dip_Temp_degC) OR (rTemp_Diff31 > rTol_Dip_Temp_degC)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Dip_Temp_degC := (aDip_Temp_degC[2] + aDip_Temp_degC[3]) * 0.50;
    nTimer_Discrep_DipTemp_ms := nTimer_Discrep_DipTemp_ms + 10;
    IF nTimer_Discrep_DipTemp_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Dip_Temp_degC) AND ((rTemp_Diff12 > rTol_Dip_Temp_degC) OR (rTemp_Diff23 > rTol_Dip_Temp_degC)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Dip_Temp_degC := (aDip_Temp_degC[3] + aDip_Temp_degC[1]) * 0.50;
    nTimer_Discrep_DipTemp_ms := nTimer_Discrep_DipTemp_ms + 10;
    IF nTimer_Discrep_DipTemp_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_DipTemp_ms := nTimer_Discrep_DipTemp_ms + 10;
    IF nTimer_Discrep_DipTemp_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aDip_Temp_degC[1] >= aDip_Temp_degC[2] AND aDip_Temp_degC[1] <= aDip_Temp_degC[3]) OR (aDip_Temp_degC[1] <= aDip_Temp_degC[2] AND aDip_Temp_degC[1] >= aDip_Temp_degC[3]) THEN
        rVoted_Dip_Temp_degC := aDip_Temp_degC[1];
    ELSIF (aDip_Temp_degC[2] >= aDip_Temp_degC[1] AND aDip_Temp_degC[2] <= aDip_Temp_degC[3]) OR (aDip_Temp_degC[2] <= aDip_Temp_degC[1] AND aDip_Temp_degC[2] >= aDip_Temp_degC[3]) THEN
        rVoted_Dip_Temp_degC := aDip_Temp_degC[2];
    ELSE
        rVoted_Dip_Temp_degC := aDip_Temp_degC[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rTemp_Calc4 := rTemp_Calc4 + rFilter_Alpha_Slow * (rVoted_Dip_Temp_degC - rTemp_Calc4);

(* --- CHANNEL 14: WATER-COOLED ROOF SUPPLY WATER RTD (2oo3 TMR) --- *)
(* Functional Description: Furnace roof primary cooling water supply manifold RTD triad [deg C] *)
rTemp_Diff12 := ABS(aRoof_WaterInletTemp_degC[1] - aRoof_WaterInletTemp_degC[2]);
rTemp_Diff23 := ABS(aRoof_WaterInletTemp_degC[2] - aRoof_WaterInletTemp_degC[3]);
rTemp_Diff31 := ABS(aRoof_WaterInletTemp_degC[3] - aRoof_WaterInletTemp_degC[1]);

IF (rTemp_Diff12 <= rTol_Roof_RTD_degC) AND (rTemp_Diff23 <= rTol_Roof_RTD_degC) AND (rTemp_Diff31 <= rTol_Roof_RTD_degC) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Roof_InletTemp_degC := (aRoof_WaterInletTemp_degC[1] + aRoof_WaterInletTemp_degC[2] + aRoof_WaterInletTemp_degC[3]) / 3.0;
    nTimer_Discrep_RoofRTD_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Roof_RTD_degC) AND ((rTemp_Diff23 > rTol_Roof_RTD_degC) OR (rTemp_Diff31 > rTol_Roof_RTD_degC)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Roof_InletTemp_degC := (aRoof_WaterInletTemp_degC[1] + aRoof_WaterInletTemp_degC[2]) * 0.50;
    nTimer_Discrep_RoofRTD_ms := nTimer_Discrep_RoofRTD_ms + 10;
    IF nTimer_Discrep_RoofRTD_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Roof_RTD_degC) AND ((rTemp_Diff12 > rTol_Roof_RTD_degC) OR (rTemp_Diff31 > rTol_Roof_RTD_degC)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Roof_InletTemp_degC := (aRoof_WaterInletTemp_degC[2] + aRoof_WaterInletTemp_degC[3]) * 0.50;
    nTimer_Discrep_RoofRTD_ms := nTimer_Discrep_RoofRTD_ms + 10;
    IF nTimer_Discrep_RoofRTD_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Roof_RTD_degC) AND ((rTemp_Diff12 > rTol_Roof_RTD_degC) OR (rTemp_Diff23 > rTol_Roof_RTD_degC)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Roof_InletTemp_degC := (aRoof_WaterInletTemp_degC[3] + aRoof_WaterInletTemp_degC[1]) * 0.50;
    nTimer_Discrep_RoofRTD_ms := nTimer_Discrep_RoofRTD_ms + 10;
    IF nTimer_Discrep_RoofRTD_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_RoofRTD_ms := nTimer_Discrep_RoofRTD_ms + 10;
    IF nTimer_Discrep_RoofRTD_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aRoof_WaterInletTemp_degC[1] >= aRoof_WaterInletTemp_degC[2] AND aRoof_WaterInletTemp_degC[1] <= aRoof_WaterInletTemp_degC[3]) OR (aRoof_WaterInletTemp_degC[1] <= aRoof_WaterInletTemp_degC[2] AND aRoof_WaterInletTemp_degC[1] >= aRoof_WaterInletTemp_degC[3]) THEN
        rVoted_Roof_InletTemp_degC := aRoof_WaterInletTemp_degC[1];
    ELSIF (aRoof_WaterInletTemp_degC[2] >= aRoof_WaterInletTemp_degC[1] AND aRoof_WaterInletTemp_degC[2] <= aRoof_WaterInletTemp_degC[3]) OR (aRoof_WaterInletTemp_degC[2] <= aRoof_WaterInletTemp_degC[1] AND aRoof_WaterInletTemp_degC[2] >= aRoof_WaterInletTemp_degC[3]) THEN
        rVoted_Roof_InletTemp_degC := aRoof_WaterInletTemp_degC[2];
    ELSE
        rVoted_Roof_InletTemp_degC := aRoof_WaterInletTemp_degC[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rTemp_Calc1 := rTemp_Calc1 + rFilter_Alpha_Slow * (rVoted_Roof_InletTemp_degC - rTemp_Calc1);

(* --- CHANNEL 15: WATER-COOLED ROOF DISCHARGE WATER RTD (2oo3 TMR) --- *)
(* Functional Description: Furnace roof primary cooling water discharge header RTD triad [deg C] *)
rTemp_Diff12 := ABS(aRoof_WaterOutletTemp_degC[1] - aRoof_WaterOutletTemp_degC[2]);
rTemp_Diff23 := ABS(aRoof_WaterOutletTemp_degC[2] - aRoof_WaterOutletTemp_degC[3]);
rTemp_Diff31 := ABS(aRoof_WaterOutletTemp_degC[3] - aRoof_WaterOutletTemp_degC[1]);

IF (rTemp_Diff12 <= rTol_Roof_RTD_degC) AND (rTemp_Diff23 <= rTol_Roof_RTD_degC) AND (rTemp_Diff31 <= rTol_Roof_RTD_degC) THEN
    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)
    rVoted_Roof_OutletTemp_degC := (aRoof_WaterOutletTemp_degC[1] + aRoof_WaterOutletTemp_degC[2] + aRoof_WaterOutletTemp_degC[3]) / 3.0;
    nTimer_Discrep_RoofRTD_ms := 0;
ELSIF (rTemp_Diff12 <= rTol_Roof_RTD_degC) AND ((rTemp_Diff23 > rTol_Roof_RTD_degC) OR (rTemp_Diff31 > rTol_Roof_RTD_degC)) THEN
    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)
    rVoted_Roof_OutletTemp_degC := (aRoof_WaterOutletTemp_degC[1] + aRoof_WaterOutletTemp_degC[2]) * 0.50;
    nTimer_Discrep_RoofRTD_ms := nTimer_Discrep_RoofRTD_ms + 10;
    IF nTimer_Discrep_RoofRTD_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;
    END_IF;
ELSIF (rTemp_Diff23 <= rTol_Roof_RTD_degC) AND ((rTemp_Diff12 > rTol_Roof_RTD_degC) OR (rTemp_Diff31 > rTol_Roof_RTD_degC)) THEN
    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)
    rVoted_Roof_OutletTemp_degC := (aRoof_WaterOutletTemp_degC[2] + aRoof_WaterOutletTemp_degC[3]) * 0.50;
    nTimer_Discrep_RoofRTD_ms := nTimer_Discrep_RoofRTD_ms + 10;
    IF nTimer_Discrep_RoofRTD_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;
    END_IF;
ELSIF (rTemp_Diff31 <= rTol_Roof_RTD_degC) AND ((rTemp_Diff12 > rTol_Roof_RTD_degC) OR (rTemp_Diff23 > rTol_Roof_RTD_degC)) THEN
    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)
    rVoted_Roof_OutletTemp_degC := (aRoof_WaterOutletTemp_degC[3] + aRoof_WaterOutletTemp_degC[1]) * 0.50;
    nTimer_Discrep_RoofRTD_ms := nTimer_Discrep_RoofRTD_ms + 10;
    IF nTimer_Discrep_RoofRTD_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;
    END_IF;
ELSE
    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)
    nTimer_Discrep_RoofRTD_ms := nTimer_Discrep_RoofRTD_ms + 10;
    IF nTimer_Discrep_RoofRTD_ms >= nMax_Discrepancy_Time_ms THEN
        bDegraded_Current_Sensors := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;
    END_IF;
    (* Failover strategy: Select median value to prevent step discontinuity *)
    IF (aRoof_WaterOutletTemp_degC[1] >= aRoof_WaterOutletTemp_degC[2] AND aRoof_WaterOutletTemp_degC[1] <= aRoof_WaterOutletTemp_degC[3]) OR (aRoof_WaterOutletTemp_degC[1] <= aRoof_WaterOutletTemp_degC[2] AND aRoof_WaterOutletTemp_degC[1] >= aRoof_WaterOutletTemp_degC[3]) THEN
        rVoted_Roof_OutletTemp_degC := aRoof_WaterOutletTemp_degC[1];
    ELSIF (aRoof_WaterOutletTemp_degC[2] >= aRoof_WaterOutletTemp_degC[1] AND aRoof_WaterOutletTemp_degC[2] <= aRoof_WaterOutletTemp_degC[3]) OR (aRoof_WaterOutletTemp_degC[2] <= aRoof_WaterOutletTemp_degC[1] AND aRoof_WaterOutletTemp_degC[2] >= aRoof_WaterOutletTemp_degC[3]) THEN
        rVoted_Roof_OutletTemp_degC := aRoof_WaterOutletTemp_degC[2];
    ELSE
        rVoted_Roof_OutletTemp_degC := aRoof_WaterOutletTemp_degC[3];
    END_IF;
END_IF;

(* Digital First-Order Low-Pass Bumpless Filtering *)
rTemp_Calc2 := rTemp_Calc2 + rFilter_Alpha_Slow * (rVoted_Roof_OutletTemp_degC - rTemp_Calc2);


(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & METALLURGICAL KINETICS OBSERVER   *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 2.1: TRI-ELECTRODE ARC IMPEDANCE, RESISTANCE & PLASMA COLUMN LENGTH ESTIMATION               *)
(* ---------------------------------------------------------------------------------------------------- *)
(* --- PHASEA (Mast 1) IMPEDANCE & POWER DECOMPOSITION --- *)
IF rFilt_PhaseA_Current_kA > 0.50 THEN
    rArc_Impedance_PhaseA_mOhm := rVoted_PhaseA_Voltage_V / rFilt_PhaseA_Current_kA;
ELSE
    rArc_Impedance_PhaseA_mOhm := 99.9;
END_IF;

(* Deduct fixed secondary busbar delta reactance to extract true plasma resistance *)
IF rArc_Impedance_PhaseA_mOhm > rSecondary_Reactance_mOhm THEN
    rArc_Resistance_PhaseA_mOhm := SQRT((rArc_Impedance_PhaseA_mOhm * rArc_Impedance_PhaseA_mOhm) - (rSecondary_Reactance_mOhm * rSecondary_Reactance_mOhm));
ELSE
    rArc_Resistance_PhaseA_mOhm := 0.25; (* Minimum short-circuit arc resistance [mOhm] *)
END_IF;

(* Active Joule heating dissipated plasma power: P = I^2 * R *)
rArc_Power_PhaseA_MW := (rFilt_PhaseA_Current_kA * rFilt_PhaseA_Current_kA) * rArc_Resistance_PhaseA_mOhm * 0.001;

(* Arc physical plasma column length estimation: L_arc = (V_arc - V_drop) / E_grad *)
IF rVoted_PhaseA_Voltage_V > rArc_CathodeAnode_Drop_V THEN
    rArc_Length_PhaseA_mm := (rVoted_PhaseA_Voltage_V - rArc_CathodeAnode_Drop_V) / rArc_Voltage_Gradient_V_mm;
ELSE
    rArc_Length_PhaseA_mm := 2.0; (* Arc striking proximity boundary [mm] *)
END_IF;

(* --- PHASEB (Mast 2) IMPEDANCE & POWER DECOMPOSITION --- *)
IF rFilt_PhaseB_Current_kA > 0.50 THEN
    rArc_Impedance_PhaseB_mOhm := rVoted_PhaseB_Voltage_V / rFilt_PhaseB_Current_kA;
ELSE
    rArc_Impedance_PhaseB_mOhm := 99.9;
END_IF;

(* Deduct fixed secondary busbar delta reactance to extract true plasma resistance *)
IF rArc_Impedance_PhaseB_mOhm > rSecondary_Reactance_mOhm THEN
    rArc_Resistance_PhaseB_mOhm := SQRT((rArc_Impedance_PhaseB_mOhm * rArc_Impedance_PhaseB_mOhm) - (rSecondary_Reactance_mOhm * rSecondary_Reactance_mOhm));
ELSE
    rArc_Resistance_PhaseB_mOhm := 0.25; (* Minimum short-circuit arc resistance [mOhm] *)
END_IF;

(* Active Joule heating dissipated plasma power: P = I^2 * R *)
rArc_Power_PhaseB_MW := (rFilt_PhaseB_Current_kA * rFilt_PhaseB_Current_kA) * rArc_Resistance_PhaseB_mOhm * 0.001;

(* Arc physical plasma column length estimation: L_arc = (V_arc - V_drop) / E_grad *)
IF rVoted_PhaseB_Voltage_V > rArc_CathodeAnode_Drop_V THEN
    rArc_Length_PhaseB_mm := (rVoted_PhaseB_Voltage_V - rArc_CathodeAnode_Drop_V) / rArc_Voltage_Gradient_V_mm;
ELSE
    rArc_Length_PhaseB_mm := 2.0; (* Arc striking proximity boundary [mm] *)
END_IF;

(* --- PHASEC (Mast 3) IMPEDANCE & POWER DECOMPOSITION --- *)
IF rFilt_PhaseC_Current_kA > 0.50 THEN
    rArc_Impedance_PhaseC_mOhm := rVoted_PhaseC_Voltage_V / rFilt_PhaseC_Current_kA;
ELSE
    rArc_Impedance_PhaseC_mOhm := 99.9;
END_IF;

(* Deduct fixed secondary busbar delta reactance to extract true plasma resistance *)
IF rArc_Impedance_PhaseC_mOhm > rSecondary_Reactance_mOhm THEN
    rArc_Resistance_PhaseC_mOhm := SQRT((rArc_Impedance_PhaseC_mOhm * rArc_Impedance_PhaseC_mOhm) - (rSecondary_Reactance_mOhm * rSecondary_Reactance_mOhm));
ELSE
    rArc_Resistance_PhaseC_mOhm := 0.25; (* Minimum short-circuit arc resistance [mOhm] *)
END_IF;

(* Active Joule heating dissipated plasma power: P = I^2 * R *)
rArc_Power_PhaseC_MW := (rFilt_PhaseC_Current_kA * rFilt_PhaseC_Current_kA) * rArc_Resistance_PhaseC_mOhm * 0.001;

(* Arc physical plasma column length estimation: L_arc = (V_arc - V_drop) / E_grad *)
IF rVoted_PhaseC_Voltage_V > rArc_CathodeAnode_Drop_V THEN
    rArc_Length_PhaseC_mm := (rVoted_PhaseC_Voltage_V - rArc_CathodeAnode_Drop_V) / rArc_Voltage_Gradient_V_mm;
ELSE
    rArc_Length_PhaseC_mm := 2.0; (* Arc striking proximity boundary [mm] *)
END_IF;

(* Total active electrical power delivered to ladle bath *)
rTransformer_Power_MW := rArc_Power_PhaseA_MW + rArc_Power_PhaseB_MW + rArc_Power_PhaseC_MW;
rControl_u[1] := rTransformer_Power_MW;

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 2.2: SZEKELY & ASAI TURBULENT PLUME STIRRING & HOMOGENIZATION KINETICS                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Total active argon gas injection rate through bottom dual porous refractory plugs *)
rControl_u[2] := rPlug1_Argon_Flow_Nm3_h + rPlug2_Argon_Flow_Nm3_h;
IF rControl_u[2] < 2.0 THEN
    rControl_u[2] := 2.0; (* Minimum purging flow rate clamp [Nm3/h] *)
END_IF;

(* Specific turbulent kinetic energy dissipation rate epsilon [W/ton]: *)
(* epsilon = (2 * R * T * Q_Ar / (M_steel * V_mol)) * ln(1 + (rho_steel * g * H_bath / P_0)) *)
rTemp_Calc1 := (rEst_SteelTemp_degC + 273.15); (* Absolute steel temperature in Kelvin [K] *)
rTemp_Calc2 := 1.0 + (rSteel_Density_kg_m3 * rGravitational_Accel_m_s2 * rLadle_Bath_Depth_m / rAtmospheric_Pressure_Pa);
rTemp_Calc3 := LN(rTemp_Calc2);
rSpecific_Stirring_Power_W_ton := (2.0 * rGas_Constant_R * rTemp_Calc1 * (rControl_u[2] / 3600.0) / (rBath_Mass_kg * 0.001 * 0.022414)) * rTemp_Calc3;
IF rSpecific_Stirring_Power_W_ton < 0.10 THEN
    rSpecific_Stirring_Power_W_ton := 0.10;
END_IF;

(* Szekely characteristic 95% thermal and chemical bath mixing time: *)
(* t_mix = 800 * (epsilon)^(-0.333) * (D_ladle / H_bath)^0.5 *)
rTemp_Calc4 := EXPT(rSpecific_Stirring_Power_W_ton, -0.33333);
rMixing_Time_s := 800.0 * rTemp_Calc4 * SQRT(rLadle_Bath_Diameter_m / rLadle_Bath_Depth_m);

(* Subagyo-Brooks open argon plume eye surface area on top slag cover: *)
(* A_eye = 0.042 * (Q_Ar^2 / (g * H^5))^0.25 * (rho_steel / (rho_steel - rho_slag))^0.5 * H^2 *)
rTemp_Calc1 := (rControl_u[2] / 3600.0) * (rControl_u[2] / 3600.0);
rTemp_Calc2 := rGravitational_Accel_m_s2 * EXPT(rLadle_Bath_Depth_m, 5.0);
rTemp_Calc3 := EXPT((rTemp_Calc1 / rTemp_Calc2), 0.25);
rTemp_Calc4 := SQRT(rSteel_Density_kg_m3 / (rSteel_Density_kg_m3 - rSlag_Density_kg_m3));
rPlume_Eye_Area_m2 := 0.042 * rTemp_Calc3 * rTemp_Calc4 * (rLadle_Bath_Depth_m * rLadle_Bath_Depth_m);
IF rPlume_Eye_Area_m2 < 0.05 THEN
    rPlume_Eye_Area_m2 := 0.05;
ELSIF rPlume_Eye_Area_m2 > 3.20 THEN
    rPlume_Eye_Area_m2 := 3.20;
END_IF;
rEst_PlumeEye_Area_m2 := rPlume_Eye_Area_m2;

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 2.3: SYNTHETIC SLAG THERMODYNAMICS & TURKDOGAN INTERFACIAL DESULFURIZATION                  *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Slag optical and chemical basicity ratios *)
IF rSlag_SiO2_Pct > 0.50 THEN
    rSlag_Basicity_B2 := rSlag_CaO_Pct / rSlag_SiO2_Pct;
ELSE
    rSlag_Basicity_B2 := 6.50; (* High basicity saturation boundary *)
END_IF;
IF (rSlag_SiO2_Pct + rSlag_Al2O3_Pct) > 1.0 THEN
    rSlag_Basicity_B3 := (rSlag_CaO_Pct + rSlag_MgO_Pct) / (rSlag_SiO2_Pct + rSlag_Al2O3_Pct);
ELSE
    rSlag_Basicity_B3 := 2.50;
END_IF;

(* Combined reducible oxides in refining top slag: FeO + MnO [%] *)
rEst_Slag_FeO_MnO_Pct := rSlag_FeO_Pct + rSlag_MnO_Pct;

(* Cassie-Baxter dynamic slag-metal interfacial area under intense plume emulsification: *)
(* A_int = A_geom * (1 + 0.045 * sqrt(epsilon)) *)
rTemp_Calc1 := 3.14159265 * (rLadle_Bath_Diameter_m * 0.50) * (rLadle_Bath_Diameter_m * 0.50);
rInterfacial_Area_m2 := rTemp_Calc1 * (1.0 + 0.055 * SQRT(rSpecific_Stirring_Power_W_ton));

(* Thermodynamic equilibrium sulfur partition coefficient Ls: *)
(* log10(Ls) = -935 / T + 1.375 + 0.50 * B2 - 0.12 * (FeO+MnO) - log10(a_O) *)
rTemp_Calc1 := (-935.0 / (rEst_SteelTemp_degC + 273.15)) + 1.375 + (0.50 * rSlag_Basicity_B2) - (0.12 * rEst_Slag_FeO_MnO_Pct);
IF rEst_OxygenActivity_ppm > 0.20 THEN
    rTemp_Calc2 := LN(rEst_OxygenActivity_ppm) / 2.302585;
ELSE
    rTemp_Calc2 := -0.69897; (* Corresponds to 0.2 ppm oxygen *)
END_IF;
rTemp_Calc3 := rTemp_Calc1 - rTemp_Calc2; (* log10(Ls) *)
rEquilibrium_Sulfur_Ls := EXPT(10.0, rTemp_Calc3);
IF rEquilibrium_Sulfur_Ls < 15.0 THEN
    rEquilibrium_Sulfur_Ls := 15.0;
ELSIF rEquilibrium_Sulfur_Ls > 450.0 THEN
    rEquilibrium_Sulfur_Ls := 450.0;
END_IF;
rEst_SulfurPartition_Ls := rEquilibrium_Sulfur_Ls;

(* Turkdogan dynamic interfacial sulfur extraction mass transfer kinetics: *)
(* d[S]/dt = -k_s * (A_int / V_bath) * ([S] - (S_slag / Ls)) *)
rTemp_Calc1 := rBath_Mass_kg / rSteel_Density_kg_m3; (* Liquid steel bath volume V_bath [m3] *)
rTemp_Calc2 := rTurkdogan_ks_m_s * (rInterfacial_Area_m2 / rTemp_Calc1); (* Rate constant [1/s] *)
rTemp_Calc3 := (rSlag_Weight_ton * 1000.0 * 0.015) / (rEquilibrium_Sulfur_Ls + 0.001); (* Equilibrium sulfur in steel [%] *)
IF rOES_S_Pct > rTemp_Calc3 THEN
    rEst_SteelSulfur_Pct := rOES_S_Pct - (rTemp_Calc2 * (rOES_S_Pct - rTemp_Calc3) * 0.010); (* 10 ms integration *)
ELSE
    rEst_SteelSulfur_Pct := rOES_S_Pct;
END_IF;
IF rEst_SteelSulfur_Pct < 0.0010 THEN
    rEst_SteelSulfur_Pct := 0.0010; (* 10 ppm sulfur floor *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 2.4: SIEVERTS LAW VACUUM DEGASSING HYDROGEN REMOVAL KINETICS                                *)
(* ---------------------------------------------------------------------------------------------------- *)
rControl_u[3] := rFilt_Vacuum_mbar;
(* Sieverts equilibrium dissolved hydrogen concentration: [H]_eq = K_H * sqrt(P_vac) *)
rTemp_Calc1 := rSieverts_Constant_Hydrogen * SQRT(rControl_u[3]);
IF rFilt_Vacuum_mbar < 50.0 THEN
    (* Deep vacuum degassing active *)
    rTemp_Calc2 := 0.00035 * (rInterfacial_Area_m2 / (rBath_Mass_kg / rSteel_Density_kg_m3));
    rEst_HydrogenContent_ppm := rEst_HydrogenContent_ppm - rTemp_Calc2 * (rEst_HydrogenContent_ppm - rTemp_Calc1) * 0.010;
ELSE
    (* Atmospheric / low vacuum condition: slight atmospheric moisture pickup *)
    rEst_HydrogenContent_ppm := rEst_HydrogenContent_ppm + 0.000005 * 0.010;
END_IF;
IF rEst_HydrogenContent_ppm < 0.80 THEN
    rEst_HydrogenContent_ppm := 0.80; (* Physical vacuum extraction limit [ppm] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 2.5: SLAG FOAMING EXPANSION & RADIATIVE HEAT FLUX TO WATER-COOLED ROOF                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Slag foaming height as a function of decarburization CO gas evolution and slag basicity *)
rSlag_Foam_Height_mm := 85.0 + (32.0 * rEst_Slag_FeO_MnO_Pct) + (18.0 * rControl_u[2]);
IF rSlag_Foam_Height_mm > 450.0 THEN
    rSlag_Foam_Height_mm := 450.0;
END_IF;
(* Radiative shielding factor: thicker foam attenuates arc radiation to roof panels *)
rSlag_Radiation_Shield_Factor := EXP(-0.0042 * rSlag_Foam_Height_mm);
rEst_Roof_HeatFlux_kW_m2 := (14.5 + (2.15 * rTransformer_Power_MW)) * rSlag_Radiation_Shield_Factor;

(* Electrode graphite sublimative consumption rate [kg/min] *)
rEst_Graphite_BurnRate_kg_min := 0.18 + (0.052 * rTransformer_Power_MW) + (0.0085 * rControl_u[2]);

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 2.6: SPECIFIC ENERGY TOTALIZATION & OXYGEN SENSOR UPDATES                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Integrate power: 1 MW * 10 ms = (1000 kW * 0.010 s) / 3600 = 0.0027778 kWh *)
rPhase_EnergyAccum_kWh := rPhase_EnergyAccum_kWh + (rTransformer_Power_MW * 1000.0 * 0.010 / 3600.0);
rTotal_Heat_Energy_kWh := rTotal_Heat_Energy_kWh + (rTransformer_Power_MW * 1000.0 * 0.010 / 3600.0);
rSpecific_Energy_kWh_ton := rTotal_Heat_Energy_kWh / (rBath_Mass_kg * 0.001);

(* Incorporate Celox direct oxygen activity measurement when probe valid *)
IF rCelox_Oxygen_Activity_ppm > 0.10 AND rCelox_Oxygen_Activity_ppm < 120.0 THEN
    rEst_OxygenActivity_ppm := rEst_OxygenActivity_ppm + 0.080 * (rCelox_Oxygen_Activity_ppm - rEst_OxygenActivity_ppm);
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 2.7: UNROLLED 8x8 DISCRETE STATE-SPACE PROPAGATION: x^[k+1] = A*x[k] + B*u[k]                *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Populate input vector u[k] *)
aControl_u[1] := rTransformer_Power_MW;         (* u1: Total Arc Power [MW] *)
aControl_u[2] := rControl_u[2];                  (* u2: Total Argon Flow [Nm3/h] *)
aControl_u[3] := rFilt_Vacuum_mbar;             (* u3: Vacuum Level [mbar] *)
aControl_u[4] := rWireFeeder1_Speed_m_min * 0.125; (* u4: Al deoxidation mass rate [kg/min] *)
aControl_u[5] := 0.0;                           (* u5: Synthetic flux rate [kg/min] *)
IF bHopper_Lime_Discharge THEN aControl_u[5] := aControl_u[5] + 45.0; END_IF;
IF bHopper_Dolo_Discharge THEN aControl_u[5] := aControl_u[5] + 25.0; END_IF;
IF bHopper_CaF2_Discharge THEN aControl_u[5] := aControl_u[5] + 15.0; END_IF;

(* --- STATE 1 PREDICTION: x1: Molten Steel Temperature T_steel [deg C] --- *)
aState_x_pred[1] := (mA[1, 1] * aState_x[1]) + (mA[1, 2] * aState_x[2]) + (mA[1, 3] * aState_x[3]) + (mA[1, 4] * aState_x[4]) + (mA[1, 5] * aState_x[5]) + (mA[1, 6] * aState_x[6]) + (mA[1, 7] * aState_x[7]) + (mA[1, 8] * aState_x[8]) + (mB[1, 1] * aControl_u[1]) + (mB[1, 2] * aControl_u[2]) + (mB[1, 3] * aControl_u[3]) + (mB[1, 4] * aControl_u[4]) + (mB[1, 5] * aControl_u[5]);

(* --- STATE 2 PREDICTION: x2: Slag-Metal Sulfur Partition Ls [ratio] --- *)
aState_x_pred[2] := (mA[2, 1] * aState_x[1]) + (mA[2, 2] * aState_x[2]) + (mA[2, 3] * aState_x[3]) + (mA[2, 4] * aState_x[4]) + (mA[2, 5] * aState_x[5]) + (mA[2, 6] * aState_x[6]) + (mA[2, 7] * aState_x[7]) + (mA[2, 8] * aState_x[8]) + (mB[2, 1] * aControl_u[1]) + (mB[2, 2] * aControl_u[2]) + (mB[2, 3] * aControl_u[3]) + (mB[2, 4] * aControl_u[4]) + (mB[2, 5] * aControl_u[5]);

(* --- STATE 3 PREDICTION: x3: Dissolved Active Oxygen a_O [ppm] --- *)
aState_x_pred[3] := (mA[3, 1] * aState_x[1]) + (mA[3, 2] * aState_x[2]) + (mA[3, 3] * aState_x[3]) + (mA[3, 4] * aState_x[4]) + (mA[3, 5] * aState_x[5]) + (mA[3, 6] * aState_x[6]) + (mA[3, 7] * aState_x[7]) + (mA[3, 8] * aState_x[8]) + (mB[3, 1] * aControl_u[1]) + (mB[3, 2] * aControl_u[2]) + (mB[3, 3] * aControl_u[3]) + (mB[3, 4] * aControl_u[4]) + (mB[3, 5] * aControl_u[5]);

(* --- STATE 4 PREDICTION: x4: Dissolved Hydrogen Content [H] [ppm] --- *)
aState_x_pred[4] := (mA[4, 1] * aState_x[1]) + (mA[4, 2] * aState_x[2]) + (mA[4, 3] * aState_x[3]) + (mA[4, 4] * aState_x[4]) + (mA[4, 5] * aState_x[5]) + (mA[4, 6] * aState_x[6]) + (mA[4, 7] * aState_x[7]) + (mA[4, 8] * aState_x[8]) + (mB[4, 1] * aControl_u[1]) + (mB[4, 2] * aControl_u[2]) + (mB[4, 3] * aControl_u[3]) + (mB[4, 4] * aControl_u[4]) + (mB[4, 5] * aControl_u[5]);

(* --- STATE 5 PREDICTION: x5: Slag Reducible Oxides (FeO + MnO) [%] --- *)
aState_x_pred[5] := (mA[5, 1] * aState_x[1]) + (mA[5, 2] * aState_x[2]) + (mA[5, 3] * aState_x[3]) + (mA[5, 4] * aState_x[4]) + (mA[5, 5] * aState_x[5]) + (mA[5, 6] * aState_x[6]) + (mA[5, 7] * aState_x[7]) + (mA[5, 8] * aState_x[8]) + (mB[5, 1] * aControl_u[1]) + (mB[5, 2] * aControl_u[2]) + (mB[5, 3] * aControl_u[3]) + (mB[5, 4] * aControl_u[4]) + (mB[5, 5] * aControl_u[5]);

(* --- STATE 6 PREDICTION: x6: Roof Water-Cooled Heat Flux Q_rad [kW/m2] --- *)
aState_x_pred[6] := (mA[6, 1] * aState_x[1]) + (mA[6, 2] * aState_x[2]) + (mA[6, 3] * aState_x[3]) + (mA[6, 4] * aState_x[4]) + (mA[6, 5] * aState_x[5]) + (mA[6, 6] * aState_x[6]) + (mA[6, 7] * aState_x[7]) + (mA[6, 8] * aState_x[8]) + (mB[6, 1] * aControl_u[1]) + (mB[6, 2] * aControl_u[2]) + (mB[6, 3] * aControl_u[3]) + (mB[6, 4] * aControl_u[4]) + (mB[6, 5] * aControl_u[5]);

(* --- STATE 7 PREDICTION: x7: Electrode Graphite Burn Rate [kg/min] --- *)
aState_x_pred[7] := (mA[7, 1] * aState_x[1]) + (mA[7, 2] * aState_x[2]) + (mA[7, 3] * aState_x[3]) + (mA[7, 4] * aState_x[4]) + (mA[7, 5] * aState_x[5]) + (mA[7, 6] * aState_x[6]) + (mA[7, 7] * aState_x[7]) + (mA[7, 8] * aState_x[8]) + (mB[7, 1] * aControl_u[1]) + (mB[7, 2] * aControl_u[2]) + (mB[7, 3] * aControl_u[3]) + (mB[7, 4] * aControl_u[4]) + (mB[7, 5] * aControl_u[5]);

(* --- STATE 8 PREDICTION: x8: Argon Plume Eye Open Surface Area [m2] --- *)
aState_x_pred[8] := (mA[8, 1] * aState_x[1]) + (mA[8, 2] * aState_x[2]) + (mA[8, 3] * aState_x[3]) + (mA[8, 4] * aState_x[4]) + (mA[8, 5] * aState_x[5]) + (mA[8, 6] * aState_x[6]) + (mA[8, 7] * aState_x[7]) + (mA[8, 8] * aState_x[8]) + (mB[8, 1] * aControl_u[1]) + (mB[8, 2] * aControl_u[2]) + (mB[8, 3] * aControl_u[3]) + (mB[8, 4] * aControl_u[4]) + (mB[8, 5] * aControl_u[5]);

(* --- OBSERVATION VECTOR MAPPING y_meas[k] --- *)
aState_y_meas[1] := rVoted_Dip_Temp_degC;
aState_y_meas[2] := rEquilibrium_Sulfur_Ls;
aState_y_meas[3] := rEst_OxygenActivity_ppm;
aState_y_meas[4] := rEst_HydrogenContent_ppm;
aState_y_meas[5] := rEst_Slag_FeO_MnO_Pct;
aState_y_meas[6] := rEst_Roof_HeatFlux_kW_m2;
aState_y_meas[7] := rEst_Graphite_BurnRate_kg_min;
aState_y_meas[8] := rPlume_Eye_Area_m2;

(* --- UNROLLED LUENBERGER OBSERVER CORRECTION: x[k] = x^[k] + L * (y_meas - C * x^[k]) --- *)
(* Predicted observation y^[k] component 1 *)
aState_y_pred[1] := (mC[1, 1] * aState_x_pred[1]) + (mC[1, 2] * aState_x_pred[2]) + (mC[1, 3] * aState_x_pred[3]) + (mC[1, 4] * aState_x_pred[4]) + (mC[1, 5] * aState_x_pred[5]) + (mC[1, 6] * aState_x_pred[6]) + (mC[1, 7] * aState_x_pred[7]) + (mC[1, 8] * aState_x_pred[8]);

(* Innovation correction for State 1 *)
aState_x[1] := aState_x_pred[1] + (mL[1, 1] * (aState_y_meas[1] - aState_y_pred[1])) + (mL[1, 2] * (aState_y_meas[2] - aState_y_pred[2])) + (mL[1, 3] * (aState_y_meas[3] - aState_y_pred[3])) + (mL[1, 4] * (aState_y_meas[4] - aState_y_pred[4])) + (mL[1, 5] * (aState_y_meas[5] - aState_y_pred[5])) + (mL[1, 6] * (aState_y_meas[6] - aState_y_pred[6])) + (mL[1, 7] * (aState_y_meas[7] - aState_y_pred[7])) + (mL[1, 8] * (aState_y_meas[8] - aState_y_pred[8]));

(* Predicted observation y^[k] component 2 *)
aState_y_pred[2] := (mC[2, 1] * aState_x_pred[1]) + (mC[2, 2] * aState_x_pred[2]) + (mC[2, 3] * aState_x_pred[3]) + (mC[2, 4] * aState_x_pred[4]) + (mC[2, 5] * aState_x_pred[5]) + (mC[2, 6] * aState_x_pred[6]) + (mC[2, 7] * aState_x_pred[7]) + (mC[2, 8] * aState_x_pred[8]);

(* Innovation correction for State 2 *)
aState_x[2] := aState_x_pred[2] + (mL[2, 1] * (aState_y_meas[1] - aState_y_pred[1])) + (mL[2, 2] * (aState_y_meas[2] - aState_y_pred[2])) + (mL[2, 3] * (aState_y_meas[3] - aState_y_pred[3])) + (mL[2, 4] * (aState_y_meas[4] - aState_y_pred[4])) + (mL[2, 5] * (aState_y_meas[5] - aState_y_pred[5])) + (mL[2, 6] * (aState_y_meas[6] - aState_y_pred[6])) + (mL[2, 7] * (aState_y_meas[7] - aState_y_pred[7])) + (mL[2, 8] * (aState_y_meas[8] - aState_y_pred[8]));

(* Predicted observation y^[k] component 3 *)
aState_y_pred[3] := (mC[3, 1] * aState_x_pred[1]) + (mC[3, 2] * aState_x_pred[2]) + (mC[3, 3] * aState_x_pred[3]) + (mC[3, 4] * aState_x_pred[4]) + (mC[3, 5] * aState_x_pred[5]) + (mC[3, 6] * aState_x_pred[6]) + (mC[3, 7] * aState_x_pred[7]) + (mC[3, 8] * aState_x_pred[8]);

(* Innovation correction for State 3 *)
aState_x[3] := aState_x_pred[3] + (mL[3, 1] * (aState_y_meas[1] - aState_y_pred[1])) + (mL[3, 2] * (aState_y_meas[2] - aState_y_pred[2])) + (mL[3, 3] * (aState_y_meas[3] - aState_y_pred[3])) + (mL[3, 4] * (aState_y_meas[4] - aState_y_pred[4])) + (mL[3, 5] * (aState_y_meas[5] - aState_y_pred[5])) + (mL[3, 6] * (aState_y_meas[6] - aState_y_pred[6])) + (mL[3, 7] * (aState_y_meas[7] - aState_y_pred[7])) + (mL[3, 8] * (aState_y_meas[8] - aState_y_pred[8]));

(* Predicted observation y^[k] component 4 *)
aState_y_pred[4] := (mC[4, 1] * aState_x_pred[1]) + (mC[4, 2] * aState_x_pred[2]) + (mC[4, 3] * aState_x_pred[3]) + (mC[4, 4] * aState_x_pred[4]) + (mC[4, 5] * aState_x_pred[5]) + (mC[4, 6] * aState_x_pred[6]) + (mC[4, 7] * aState_x_pred[7]) + (mC[4, 8] * aState_x_pred[8]);

(* Innovation correction for State 4 *)
aState_x[4] := aState_x_pred[4] + (mL[4, 1] * (aState_y_meas[1] - aState_y_pred[1])) + (mL[4, 2] * (aState_y_meas[2] - aState_y_pred[2])) + (mL[4, 3] * (aState_y_meas[3] - aState_y_pred[3])) + (mL[4, 4] * (aState_y_meas[4] - aState_y_pred[4])) + (mL[4, 5] * (aState_y_meas[5] - aState_y_pred[5])) + (mL[4, 6] * (aState_y_meas[6] - aState_y_pred[6])) + (mL[4, 7] * (aState_y_meas[7] - aState_y_pred[7])) + (mL[4, 8] * (aState_y_meas[8] - aState_y_pred[8]));

(* Predicted observation y^[k] component 5 *)
aState_y_pred[5] := (mC[5, 1] * aState_x_pred[1]) + (mC[5, 2] * aState_x_pred[2]) + (mC[5, 3] * aState_x_pred[3]) + (mC[5, 4] * aState_x_pred[4]) + (mC[5, 5] * aState_x_pred[5]) + (mC[5, 6] * aState_x_pred[6]) + (mC[5, 7] * aState_x_pred[7]) + (mC[5, 8] * aState_x_pred[8]);

(* Innovation correction for State 5 *)
aState_x[5] := aState_x_pred[5] + (mL[5, 1] * (aState_y_meas[1] - aState_y_pred[1])) + (mL[5, 2] * (aState_y_meas[2] - aState_y_pred[2])) + (mL[5, 3] * (aState_y_meas[3] - aState_y_pred[3])) + (mL[5, 4] * (aState_y_meas[4] - aState_y_pred[4])) + (mL[5, 5] * (aState_y_meas[5] - aState_y_pred[5])) + (mL[5, 6] * (aState_y_meas[6] - aState_y_pred[6])) + (mL[5, 7] * (aState_y_meas[7] - aState_y_pred[7])) + (mL[5, 8] * (aState_y_meas[8] - aState_y_pred[8]));

(* Predicted observation y^[k] component 6 *)
aState_y_pred[6] := (mC[6, 1] * aState_x_pred[1]) + (mC[6, 2] * aState_x_pred[2]) + (mC[6, 3] * aState_x_pred[3]) + (mC[6, 4] * aState_x_pred[4]) + (mC[6, 5] * aState_x_pred[5]) + (mC[6, 6] * aState_x_pred[6]) + (mC[6, 7] * aState_x_pred[7]) + (mC[6, 8] * aState_x_pred[8]);

(* Innovation correction for State 6 *)
aState_x[6] := aState_x_pred[6] + (mL[6, 1] * (aState_y_meas[1] - aState_y_pred[1])) + (mL[6, 2] * (aState_y_meas[2] - aState_y_pred[2])) + (mL[6, 3] * (aState_y_meas[3] - aState_y_pred[3])) + (mL[6, 4] * (aState_y_meas[4] - aState_y_pred[4])) + (mL[6, 5] * (aState_y_meas[5] - aState_y_pred[5])) + (mL[6, 6] * (aState_y_meas[6] - aState_y_pred[6])) + (mL[6, 7] * (aState_y_meas[7] - aState_y_pred[7])) + (mL[6, 8] * (aState_y_meas[8] - aState_y_pred[8]));

(* Predicted observation y^[k] component 7 *)
aState_y_pred[7] := (mC[7, 1] * aState_x_pred[1]) + (mC[7, 2] * aState_x_pred[2]) + (mC[7, 3] * aState_x_pred[3]) + (mC[7, 4] * aState_x_pred[4]) + (mC[7, 5] * aState_x_pred[5]) + (mC[7, 6] * aState_x_pred[6]) + (mC[7, 7] * aState_x_pred[7]) + (mC[7, 8] * aState_x_pred[8]);

(* Innovation correction for State 7 *)
aState_x[7] := aState_x_pred[7] + (mL[7, 1] * (aState_y_meas[1] - aState_y_pred[1])) + (mL[7, 2] * (aState_y_meas[2] - aState_y_pred[2])) + (mL[7, 3] * (aState_y_meas[3] - aState_y_pred[3])) + (mL[7, 4] * (aState_y_meas[4] - aState_y_pred[4])) + (mL[7, 5] * (aState_y_meas[5] - aState_y_pred[5])) + (mL[7, 6] * (aState_y_meas[6] - aState_y_pred[6])) + (mL[7, 7] * (aState_y_meas[7] - aState_y_pred[7])) + (mL[7, 8] * (aState_y_meas[8] - aState_y_pred[8]));

(* Predicted observation y^[k] component 8 *)
aState_y_pred[8] := (mC[8, 1] * aState_x_pred[1]) + (mC[8, 2] * aState_x_pred[2]) + (mC[8, 3] * aState_x_pred[3]) + (mC[8, 4] * aState_x_pred[4]) + (mC[8, 5] * aState_x_pred[5]) + (mC[8, 6] * aState_x_pred[6]) + (mC[8, 7] * aState_x_pred[7]) + (mC[8, 8] * aState_x_pred[8]);

(* Innovation correction for State 8 *)
aState_x[8] := aState_x_pred[8] + (mL[8, 1] * (aState_y_meas[1] - aState_y_pred[1])) + (mL[8, 2] * (aState_y_meas[2] - aState_y_pred[2])) + (mL[8, 3] * (aState_y_meas[3] - aState_y_pred[3])) + (mL[8, 4] * (aState_y_meas[4] - aState_y_pred[4])) + (mL[8, 5] * (aState_y_meas[5] - aState_y_pred[5])) + (mL[8, 6] * (aState_y_meas[6] - aState_y_pred[6])) + (mL[8, 7] * (aState_y_meas[7] - aState_y_pred[7])) + (mL[8, 8] * (aState_y_meas[8] - aState_y_pred[8]));

(* Assign primary observer outputs to interface variables *)
rEst_SteelTemp_degC := aState_x[1];
rEst_SulfurPartition_Ls := aState_x[2];
rEst_OxygenActivity_ppm := aState_x[3];
rEst_HydrogenContent_ppm := aState_x[4];
rEst_Slag_FeO_MnO_Pct := aState_x[5];
rEst_Roof_HeatFlux_kW_m2 := aState_x[6];
rEst_Graphite_BurnRate_kg_min := aState_x[7];
rEst_PlumeEye_Area_m2 := aState_x[8];


(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 3.1: SEED HORIZON INITIAL STATE & CONTROL TRAJECTORIES (N=8)                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Horizon step k=0 state is initialized with the current observer estimated state vector *)
aMPC_x_traj[0, 1] := aState_x[1];
aMPC_x_traj[0, 2] := aState_x[2];
aMPC_x_traj[0, 3] := aState_x[3];
aMPC_x_traj[0, 4] := aState_x[4];
aMPC_x_traj[0, 5] := aState_x[5];
aMPC_x_traj[0, 6] := aState_x[6];
aMPC_x_traj[0, 7] := aState_x[7];
aMPC_x_traj[0, 8] := aState_x[8];

(* Horizon control sequence seed: replicate current control inputs across steps k=0..7 *)
aMPC_u_traj[0, 1] := aControl_u[1];
aMPC_u_traj[0, 2] := aControl_u[2];
aMPC_u_traj[0, 3] := aControl_u[3];
aMPC_u_traj[0, 4] := aControl_u[4];
aMPC_u_traj[0, 5] := aControl_u[5];
aMPC_u_traj[1, 1] := aControl_u[1];
aMPC_u_traj[1, 2] := aControl_u[2];
aMPC_u_traj[1, 3] := aControl_u[3];
aMPC_u_traj[1, 4] := aControl_u[4];
aMPC_u_traj[1, 5] := aControl_u[5];
aMPC_u_traj[2, 1] := aControl_u[1];
aMPC_u_traj[2, 2] := aControl_u[2];
aMPC_u_traj[2, 3] := aControl_u[3];
aMPC_u_traj[2, 4] := aControl_u[4];
aMPC_u_traj[2, 5] := aControl_u[5];
aMPC_u_traj[3, 1] := aControl_u[1];
aMPC_u_traj[3, 2] := aControl_u[2];
aMPC_u_traj[3, 3] := aControl_u[3];
aMPC_u_traj[3, 4] := aControl_u[4];
aMPC_u_traj[3, 5] := aControl_u[5];
aMPC_u_traj[4, 1] := aControl_u[1];
aMPC_u_traj[4, 2] := aControl_u[2];
aMPC_u_traj[4, 3] := aControl_u[3];
aMPC_u_traj[4, 4] := aControl_u[4];
aMPC_u_traj[4, 5] := aControl_u[5];
aMPC_u_traj[5, 1] := aControl_u[1];
aMPC_u_traj[5, 2] := aControl_u[2];
aMPC_u_traj[5, 3] := aControl_u[3];
aMPC_u_traj[5, 4] := aControl_u[4];
aMPC_u_traj[5, 5] := aControl_u[5];
aMPC_u_traj[6, 1] := aControl_u[1];
aMPC_u_traj[6, 2] := aControl_u[2];
aMPC_u_traj[6, 3] := aControl_u[3];
aMPC_u_traj[6, 4] := aControl_u[4];
aMPC_u_traj[6, 5] := aControl_u[5];
aMPC_u_traj[7, 1] := aControl_u[1];
aMPC_u_traj[7, 2] := aControl_u[2];
aMPC_u_traj[7, 3] := aControl_u[3];
aMPC_u_traj[7, 4] := aControl_u[4];
aMPC_u_traj[7, 5] := aControl_u[5];

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 3.2: UNROLLED FORWARD STATE TRAJECTORY PROPAGATION: x[k+1] = A*x[k] + B*u[k]                *)
(* ---------------------------------------------------------------------------------------------------- *)
(* --- FORWARD STEP k=0 -> k=1 --- *)
aMPC_x_traj[1, 1] := (mA[1, 1] * aMPC_x_traj[0, 1]) + (mA[1, 2] * aMPC_x_traj[0, 2]) + (mA[1, 3] * aMPC_x_traj[0, 3]) + (mA[1, 4] * aMPC_x_traj[0, 4]) + (mA[1, 5] * aMPC_x_traj[0, 5]) + (mA[1, 6] * aMPC_x_traj[0, 6]) + (mA[1, 7] * aMPC_x_traj[0, 7]) + (mA[1, 8] * aMPC_x_traj[0, 8]) + (mB[1, 1] * aMPC_u_traj[0, 1]) + (mB[1, 2] * aMPC_u_traj[0, 2]) + (mB[1, 3] * aMPC_u_traj[0, 3]) + (mB[1, 4] * aMPC_u_traj[0, 4]) + (mB[1, 5] * aMPC_u_traj[0, 5]);
aMPC_x_traj[1, 2] := (mA[2, 1] * aMPC_x_traj[0, 1]) + (mA[2, 2] * aMPC_x_traj[0, 2]) + (mA[2, 3] * aMPC_x_traj[0, 3]) + (mA[2, 4] * aMPC_x_traj[0, 4]) + (mA[2, 5] * aMPC_x_traj[0, 5]) + (mA[2, 6] * aMPC_x_traj[0, 6]) + (mA[2, 7] * aMPC_x_traj[0, 7]) + (mA[2, 8] * aMPC_x_traj[0, 8]) + (mB[2, 1] * aMPC_u_traj[0, 1]) + (mB[2, 2] * aMPC_u_traj[0, 2]) + (mB[2, 3] * aMPC_u_traj[0, 3]) + (mB[2, 4] * aMPC_u_traj[0, 4]) + (mB[2, 5] * aMPC_u_traj[0, 5]);
aMPC_x_traj[1, 3] := (mA[3, 1] * aMPC_x_traj[0, 1]) + (mA[3, 2] * aMPC_x_traj[0, 2]) + (mA[3, 3] * aMPC_x_traj[0, 3]) + (mA[3, 4] * aMPC_x_traj[0, 4]) + (mA[3, 5] * aMPC_x_traj[0, 5]) + (mA[3, 6] * aMPC_x_traj[0, 6]) + (mA[3, 7] * aMPC_x_traj[0, 7]) + (mA[3, 8] * aMPC_x_traj[0, 8]) + (mB[3, 1] * aMPC_u_traj[0, 1]) + (mB[3, 2] * aMPC_u_traj[0, 2]) + (mB[3, 3] * aMPC_u_traj[0, 3]) + (mB[3, 4] * aMPC_u_traj[0, 4]) + (mB[3, 5] * aMPC_u_traj[0, 5]);
aMPC_x_traj[1, 4] := (mA[4, 1] * aMPC_x_traj[0, 1]) + (mA[4, 2] * aMPC_x_traj[0, 2]) + (mA[4, 3] * aMPC_x_traj[0, 3]) + (mA[4, 4] * aMPC_x_traj[0, 4]) + (mA[4, 5] * aMPC_x_traj[0, 5]) + (mA[4, 6] * aMPC_x_traj[0, 6]) + (mA[4, 7] * aMPC_x_traj[0, 7]) + (mA[4, 8] * aMPC_x_traj[0, 8]) + (mB[4, 1] * aMPC_u_traj[0, 1]) + (mB[4, 2] * aMPC_u_traj[0, 2]) + (mB[4, 3] * aMPC_u_traj[0, 3]) + (mB[4, 4] * aMPC_u_traj[0, 4]) + (mB[4, 5] * aMPC_u_traj[0, 5]);
aMPC_x_traj[1, 5] := (mA[5, 1] * aMPC_x_traj[0, 1]) + (mA[5, 2] * aMPC_x_traj[0, 2]) + (mA[5, 3] * aMPC_x_traj[0, 3]) + (mA[5, 4] * aMPC_x_traj[0, 4]) + (mA[5, 5] * aMPC_x_traj[0, 5]) + (mA[5, 6] * aMPC_x_traj[0, 6]) + (mA[5, 7] * aMPC_x_traj[0, 7]) + (mA[5, 8] * aMPC_x_traj[0, 8]) + (mB[5, 1] * aMPC_u_traj[0, 1]) + (mB[5, 2] * aMPC_u_traj[0, 2]) + (mB[5, 3] * aMPC_u_traj[0, 3]) + (mB[5, 4] * aMPC_u_traj[0, 4]) + (mB[5, 5] * aMPC_u_traj[0, 5]);
aMPC_x_traj[1, 6] := (mA[6, 1] * aMPC_x_traj[0, 1]) + (mA[6, 2] * aMPC_x_traj[0, 2]) + (mA[6, 3] * aMPC_x_traj[0, 3]) + (mA[6, 4] * aMPC_x_traj[0, 4]) + (mA[6, 5] * aMPC_x_traj[0, 5]) + (mA[6, 6] * aMPC_x_traj[0, 6]) + (mA[6, 7] * aMPC_x_traj[0, 7]) + (mA[6, 8] * aMPC_x_traj[0, 8]) + (mB[6, 1] * aMPC_u_traj[0, 1]) + (mB[6, 2] * aMPC_u_traj[0, 2]) + (mB[6, 3] * aMPC_u_traj[0, 3]) + (mB[6, 4] * aMPC_u_traj[0, 4]) + (mB[6, 5] * aMPC_u_traj[0, 5]);
aMPC_x_traj[1, 7] := (mA[7, 1] * aMPC_x_traj[0, 1]) + (mA[7, 2] * aMPC_x_traj[0, 2]) + (mA[7, 3] * aMPC_x_traj[0, 3]) + (mA[7, 4] * aMPC_x_traj[0, 4]) + (mA[7, 5] * aMPC_x_traj[0, 5]) + (mA[7, 6] * aMPC_x_traj[0, 6]) + (mA[7, 7] * aMPC_x_traj[0, 7]) + (mA[7, 8] * aMPC_x_traj[0, 8]) + (mB[7, 1] * aMPC_u_traj[0, 1]) + (mB[7, 2] * aMPC_u_traj[0, 2]) + (mB[7, 3] * aMPC_u_traj[0, 3]) + (mB[7, 4] * aMPC_u_traj[0, 4]) + (mB[7, 5] * aMPC_u_traj[0, 5]);
aMPC_x_traj[1, 8] := (mA[8, 1] * aMPC_x_traj[0, 1]) + (mA[8, 2] * aMPC_x_traj[0, 2]) + (mA[8, 3] * aMPC_x_traj[0, 3]) + (mA[8, 4] * aMPC_x_traj[0, 4]) + (mA[8, 5] * aMPC_x_traj[0, 5]) + (mA[8, 6] * aMPC_x_traj[0, 6]) + (mA[8, 7] * aMPC_x_traj[0, 7]) + (mA[8, 8] * aMPC_x_traj[0, 8]) + (mB[8, 1] * aMPC_u_traj[0, 1]) + (mB[8, 2] * aMPC_u_traj[0, 2]) + (mB[8, 3] * aMPC_u_traj[0, 3]) + (mB[8, 4] * aMPC_u_traj[0, 4]) + (mB[8, 5] * aMPC_u_traj[0, 5]);

(* --- FORWARD STEP k=1 -> k=2 --- *)
aMPC_x_traj[2, 1] := (mA[1, 1] * aMPC_x_traj[1, 1]) + (mA[1, 2] * aMPC_x_traj[1, 2]) + (mA[1, 3] * aMPC_x_traj[1, 3]) + (mA[1, 4] * aMPC_x_traj[1, 4]) + (mA[1, 5] * aMPC_x_traj[1, 5]) + (mA[1, 6] * aMPC_x_traj[1, 6]) + (mA[1, 7] * aMPC_x_traj[1, 7]) + (mA[1, 8] * aMPC_x_traj[1, 8]) + (mB[1, 1] * aMPC_u_traj[1, 1]) + (mB[1, 2] * aMPC_u_traj[1, 2]) + (mB[1, 3] * aMPC_u_traj[1, 3]) + (mB[1, 4] * aMPC_u_traj[1, 4]) + (mB[1, 5] * aMPC_u_traj[1, 5]);
aMPC_x_traj[2, 2] := (mA[2, 1] * aMPC_x_traj[1, 1]) + (mA[2, 2] * aMPC_x_traj[1, 2]) + (mA[2, 3] * aMPC_x_traj[1, 3]) + (mA[2, 4] * aMPC_x_traj[1, 4]) + (mA[2, 5] * aMPC_x_traj[1, 5]) + (mA[2, 6] * aMPC_x_traj[1, 6]) + (mA[2, 7] * aMPC_x_traj[1, 7]) + (mA[2, 8] * aMPC_x_traj[1, 8]) + (mB[2, 1] * aMPC_u_traj[1, 1]) + (mB[2, 2] * aMPC_u_traj[1, 2]) + (mB[2, 3] * aMPC_u_traj[1, 3]) + (mB[2, 4] * aMPC_u_traj[1, 4]) + (mB[2, 5] * aMPC_u_traj[1, 5]);
aMPC_x_traj[2, 3] := (mA[3, 1] * aMPC_x_traj[1, 1]) + (mA[3, 2] * aMPC_x_traj[1, 2]) + (mA[3, 3] * aMPC_x_traj[1, 3]) + (mA[3, 4] * aMPC_x_traj[1, 4]) + (mA[3, 5] * aMPC_x_traj[1, 5]) + (mA[3, 6] * aMPC_x_traj[1, 6]) + (mA[3, 7] * aMPC_x_traj[1, 7]) + (mA[3, 8] * aMPC_x_traj[1, 8]) + (mB[3, 1] * aMPC_u_traj[1, 1]) + (mB[3, 2] * aMPC_u_traj[1, 2]) + (mB[3, 3] * aMPC_u_traj[1, 3]) + (mB[3, 4] * aMPC_u_traj[1, 4]) + (mB[3, 5] * aMPC_u_traj[1, 5]);
aMPC_x_traj[2, 4] := (mA[4, 1] * aMPC_x_traj[1, 1]) + (mA[4, 2] * aMPC_x_traj[1, 2]) + (mA[4, 3] * aMPC_x_traj[1, 3]) + (mA[4, 4] * aMPC_x_traj[1, 4]) + (mA[4, 5] * aMPC_x_traj[1, 5]) + (mA[4, 6] * aMPC_x_traj[1, 6]) + (mA[4, 7] * aMPC_x_traj[1, 7]) + (mA[4, 8] * aMPC_x_traj[1, 8]) + (mB[4, 1] * aMPC_u_traj[1, 1]) + (mB[4, 2] * aMPC_u_traj[1, 2]) + (mB[4, 3] * aMPC_u_traj[1, 3]) + (mB[4, 4] * aMPC_u_traj[1, 4]) + (mB[4, 5] * aMPC_u_traj[1, 5]);
aMPC_x_traj[2, 5] := (mA[5, 1] * aMPC_x_traj[1, 1]) + (mA[5, 2] * aMPC_x_traj[1, 2]) + (mA[5, 3] * aMPC_x_traj[1, 3]) + (mA[5, 4] * aMPC_x_traj[1, 4]) + (mA[5, 5] * aMPC_x_traj[1, 5]) + (mA[5, 6] * aMPC_x_traj[1, 6]) + (mA[5, 7] * aMPC_x_traj[1, 7]) + (mA[5, 8] * aMPC_x_traj[1, 8]) + (mB[5, 1] * aMPC_u_traj[1, 1]) + (mB[5, 2] * aMPC_u_traj[1, 2]) + (mB[5, 3] * aMPC_u_traj[1, 3]) + (mB[5, 4] * aMPC_u_traj[1, 4]) + (mB[5, 5] * aMPC_u_traj[1, 5]);
aMPC_x_traj[2, 6] := (mA[6, 1] * aMPC_x_traj[1, 1]) + (mA[6, 2] * aMPC_x_traj[1, 2]) + (mA[6, 3] * aMPC_x_traj[1, 3]) + (mA[6, 4] * aMPC_x_traj[1, 4]) + (mA[6, 5] * aMPC_x_traj[1, 5]) + (mA[6, 6] * aMPC_x_traj[1, 6]) + (mA[6, 7] * aMPC_x_traj[1, 7]) + (mA[6, 8] * aMPC_x_traj[1, 8]) + (mB[6, 1] * aMPC_u_traj[1, 1]) + (mB[6, 2] * aMPC_u_traj[1, 2]) + (mB[6, 3] * aMPC_u_traj[1, 3]) + (mB[6, 4] * aMPC_u_traj[1, 4]) + (mB[6, 5] * aMPC_u_traj[1, 5]);
aMPC_x_traj[2, 7] := (mA[7, 1] * aMPC_x_traj[1, 1]) + (mA[7, 2] * aMPC_x_traj[1, 2]) + (mA[7, 3] * aMPC_x_traj[1, 3]) + (mA[7, 4] * aMPC_x_traj[1, 4]) + (mA[7, 5] * aMPC_x_traj[1, 5]) + (mA[7, 6] * aMPC_x_traj[1, 6]) + (mA[7, 7] * aMPC_x_traj[1, 7]) + (mA[7, 8] * aMPC_x_traj[1, 8]) + (mB[7, 1] * aMPC_u_traj[1, 1]) + (mB[7, 2] * aMPC_u_traj[1, 2]) + (mB[7, 3] * aMPC_u_traj[1, 3]) + (mB[7, 4] * aMPC_u_traj[1, 4]) + (mB[7, 5] * aMPC_u_traj[1, 5]);
aMPC_x_traj[2, 8] := (mA[8, 1] * aMPC_x_traj[1, 1]) + (mA[8, 2] * aMPC_x_traj[1, 2]) + (mA[8, 3] * aMPC_x_traj[1, 3]) + (mA[8, 4] * aMPC_x_traj[1, 4]) + (mA[8, 5] * aMPC_x_traj[1, 5]) + (mA[8, 6] * aMPC_x_traj[1, 6]) + (mA[8, 7] * aMPC_x_traj[1, 7]) + (mA[8, 8] * aMPC_x_traj[1, 8]) + (mB[8, 1] * aMPC_u_traj[1, 1]) + (mB[8, 2] * aMPC_u_traj[1, 2]) + (mB[8, 3] * aMPC_u_traj[1, 3]) + (mB[8, 4] * aMPC_u_traj[1, 4]) + (mB[8, 5] * aMPC_u_traj[1, 5]);

(* --- FORWARD STEP k=2 -> k=3 --- *)
aMPC_x_traj[3, 1] := (mA[1, 1] * aMPC_x_traj[2, 1]) + (mA[1, 2] * aMPC_x_traj[2, 2]) + (mA[1, 3] * aMPC_x_traj[2, 3]) + (mA[1, 4] * aMPC_x_traj[2, 4]) + (mA[1, 5] * aMPC_x_traj[2, 5]) + (mA[1, 6] * aMPC_x_traj[2, 6]) + (mA[1, 7] * aMPC_x_traj[2, 7]) + (mA[1, 8] * aMPC_x_traj[2, 8]) + (mB[1, 1] * aMPC_u_traj[2, 1]) + (mB[1, 2] * aMPC_u_traj[2, 2]) + (mB[1, 3] * aMPC_u_traj[2, 3]) + (mB[1, 4] * aMPC_u_traj[2, 4]) + (mB[1, 5] * aMPC_u_traj[2, 5]);
aMPC_x_traj[3, 2] := (mA[2, 1] * aMPC_x_traj[2, 1]) + (mA[2, 2] * aMPC_x_traj[2, 2]) + (mA[2, 3] * aMPC_x_traj[2, 3]) + (mA[2, 4] * aMPC_x_traj[2, 4]) + (mA[2, 5] * aMPC_x_traj[2, 5]) + (mA[2, 6] * aMPC_x_traj[2, 6]) + (mA[2, 7] * aMPC_x_traj[2, 7]) + (mA[2, 8] * aMPC_x_traj[2, 8]) + (mB[2, 1] * aMPC_u_traj[2, 1]) + (mB[2, 2] * aMPC_u_traj[2, 2]) + (mB[2, 3] * aMPC_u_traj[2, 3]) + (mB[2, 4] * aMPC_u_traj[2, 4]) + (mB[2, 5] * aMPC_u_traj[2, 5]);
aMPC_x_traj[3, 3] := (mA[3, 1] * aMPC_x_traj[2, 1]) + (mA[3, 2] * aMPC_x_traj[2, 2]) + (mA[3, 3] * aMPC_x_traj[2, 3]) + (mA[3, 4] * aMPC_x_traj[2, 4]) + (mA[3, 5] * aMPC_x_traj[2, 5]) + (mA[3, 6] * aMPC_x_traj[2, 6]) + (mA[3, 7] * aMPC_x_traj[2, 7]) + (mA[3, 8] * aMPC_x_traj[2, 8]) + (mB[3, 1] * aMPC_u_traj[2, 1]) + (mB[3, 2] * aMPC_u_traj[2, 2]) + (mB[3, 3] * aMPC_u_traj[2, 3]) + (mB[3, 4] * aMPC_u_traj[2, 4]) + (mB[3, 5] * aMPC_u_traj[2, 5]);
aMPC_x_traj[3, 4] := (mA[4, 1] * aMPC_x_traj[2, 1]) + (mA[4, 2] * aMPC_x_traj[2, 2]) + (mA[4, 3] * aMPC_x_traj[2, 3]) + (mA[4, 4] * aMPC_x_traj[2, 4]) + (mA[4, 5] * aMPC_x_traj[2, 5]) + (mA[4, 6] * aMPC_x_traj[2, 6]) + (mA[4, 7] * aMPC_x_traj[2, 7]) + (mA[4, 8] * aMPC_x_traj[2, 8]) + (mB[4, 1] * aMPC_u_traj[2, 1]) + (mB[4, 2] * aMPC_u_traj[2, 2]) + (mB[4, 3] * aMPC_u_traj[2, 3]) + (mB[4, 4] * aMPC_u_traj[2, 4]) + (mB[4, 5] * aMPC_u_traj[2, 5]);
aMPC_x_traj[3, 5] := (mA[5, 1] * aMPC_x_traj[2, 1]) + (mA[5, 2] * aMPC_x_traj[2, 2]) + (mA[5, 3] * aMPC_x_traj[2, 3]) + (mA[5, 4] * aMPC_x_traj[2, 4]) + (mA[5, 5] * aMPC_x_traj[2, 5]) + (mA[5, 6] * aMPC_x_traj[2, 6]) + (mA[5, 7] * aMPC_x_traj[2, 7]) + (mA[5, 8] * aMPC_x_traj[2, 8]) + (mB[5, 1] * aMPC_u_traj[2, 1]) + (mB[5, 2] * aMPC_u_traj[2, 2]) + (mB[5, 3] * aMPC_u_traj[2, 3]) + (mB[5, 4] * aMPC_u_traj[2, 4]) + (mB[5, 5] * aMPC_u_traj[2, 5]);
aMPC_x_traj[3, 6] := (mA[6, 1] * aMPC_x_traj[2, 1]) + (mA[6, 2] * aMPC_x_traj[2, 2]) + (mA[6, 3] * aMPC_x_traj[2, 3]) + (mA[6, 4] * aMPC_x_traj[2, 4]) + (mA[6, 5] * aMPC_x_traj[2, 5]) + (mA[6, 6] * aMPC_x_traj[2, 6]) + (mA[6, 7] * aMPC_x_traj[2, 7]) + (mA[6, 8] * aMPC_x_traj[2, 8]) + (mB[6, 1] * aMPC_u_traj[2, 1]) + (mB[6, 2] * aMPC_u_traj[2, 2]) + (mB[6, 3] * aMPC_u_traj[2, 3]) + (mB[6, 4] * aMPC_u_traj[2, 4]) + (mB[6, 5] * aMPC_u_traj[2, 5]);
aMPC_x_traj[3, 7] := (mA[7, 1] * aMPC_x_traj[2, 1]) + (mA[7, 2] * aMPC_x_traj[2, 2]) + (mA[7, 3] * aMPC_x_traj[2, 3]) + (mA[7, 4] * aMPC_x_traj[2, 4]) + (mA[7, 5] * aMPC_x_traj[2, 5]) + (mA[7, 6] * aMPC_x_traj[2, 6]) + (mA[7, 7] * aMPC_x_traj[2, 7]) + (mA[7, 8] * aMPC_x_traj[2, 8]) + (mB[7, 1] * aMPC_u_traj[2, 1]) + (mB[7, 2] * aMPC_u_traj[2, 2]) + (mB[7, 3] * aMPC_u_traj[2, 3]) + (mB[7, 4] * aMPC_u_traj[2, 4]) + (mB[7, 5] * aMPC_u_traj[2, 5]);
aMPC_x_traj[3, 8] := (mA[8, 1] * aMPC_x_traj[2, 1]) + (mA[8, 2] * aMPC_x_traj[2, 2]) + (mA[8, 3] * aMPC_x_traj[2, 3]) + (mA[8, 4] * aMPC_x_traj[2, 4]) + (mA[8, 5] * aMPC_x_traj[2, 5]) + (mA[8, 6] * aMPC_x_traj[2, 6]) + (mA[8, 7] * aMPC_x_traj[2, 7]) + (mA[8, 8] * aMPC_x_traj[2, 8]) + (mB[8, 1] * aMPC_u_traj[2, 1]) + (mB[8, 2] * aMPC_u_traj[2, 2]) + (mB[8, 3] * aMPC_u_traj[2, 3]) + (mB[8, 4] * aMPC_u_traj[2, 4]) + (mB[8, 5] * aMPC_u_traj[2, 5]);

(* --- FORWARD STEP k=3 -> k=4 --- *)
aMPC_x_traj[4, 1] := (mA[1, 1] * aMPC_x_traj[3, 1]) + (mA[1, 2] * aMPC_x_traj[3, 2]) + (mA[1, 3] * aMPC_x_traj[3, 3]) + (mA[1, 4] * aMPC_x_traj[3, 4]) + (mA[1, 5] * aMPC_x_traj[3, 5]) + (mA[1, 6] * aMPC_x_traj[3, 6]) + (mA[1, 7] * aMPC_x_traj[3, 7]) + (mA[1, 8] * aMPC_x_traj[3, 8]) + (mB[1, 1] * aMPC_u_traj[3, 1]) + (mB[1, 2] * aMPC_u_traj[3, 2]) + (mB[1, 3] * aMPC_u_traj[3, 3]) + (mB[1, 4] * aMPC_u_traj[3, 4]) + (mB[1, 5] * aMPC_u_traj[3, 5]);
aMPC_x_traj[4, 2] := (mA[2, 1] * aMPC_x_traj[3, 1]) + (mA[2, 2] * aMPC_x_traj[3, 2]) + (mA[2, 3] * aMPC_x_traj[3, 3]) + (mA[2, 4] * aMPC_x_traj[3, 4]) + (mA[2, 5] * aMPC_x_traj[3, 5]) + (mA[2, 6] * aMPC_x_traj[3, 6]) + (mA[2, 7] * aMPC_x_traj[3, 7]) + (mA[2, 8] * aMPC_x_traj[3, 8]) + (mB[2, 1] * aMPC_u_traj[3, 1]) + (mB[2, 2] * aMPC_u_traj[3, 2]) + (mB[2, 3] * aMPC_u_traj[3, 3]) + (mB[2, 4] * aMPC_u_traj[3, 4]) + (mB[2, 5] * aMPC_u_traj[3, 5]);
aMPC_x_traj[4, 3] := (mA[3, 1] * aMPC_x_traj[3, 1]) + (mA[3, 2] * aMPC_x_traj[3, 2]) + (mA[3, 3] * aMPC_x_traj[3, 3]) + (mA[3, 4] * aMPC_x_traj[3, 4]) + (mA[3, 5] * aMPC_x_traj[3, 5]) + (mA[3, 6] * aMPC_x_traj[3, 6]) + (mA[3, 7] * aMPC_x_traj[3, 7]) + (mA[3, 8] * aMPC_x_traj[3, 8]) + (mB[3, 1] * aMPC_u_traj[3, 1]) + (mB[3, 2] * aMPC_u_traj[3, 2]) + (mB[3, 3] * aMPC_u_traj[3, 3]) + (mB[3, 4] * aMPC_u_traj[3, 4]) + (mB[3, 5] * aMPC_u_traj[3, 5]);
aMPC_x_traj[4, 4] := (mA[4, 1] * aMPC_x_traj[3, 1]) + (mA[4, 2] * aMPC_x_traj[3, 2]) + (mA[4, 3] * aMPC_x_traj[3, 3]) + (mA[4, 4] * aMPC_x_traj[3, 4]) + (mA[4, 5] * aMPC_x_traj[3, 5]) + (mA[4, 6] * aMPC_x_traj[3, 6]) + (mA[4, 7] * aMPC_x_traj[3, 7]) + (mA[4, 8] * aMPC_x_traj[3, 8]) + (mB[4, 1] * aMPC_u_traj[3, 1]) + (mB[4, 2] * aMPC_u_traj[3, 2]) + (mB[4, 3] * aMPC_u_traj[3, 3]) + (mB[4, 4] * aMPC_u_traj[3, 4]) + (mB[4, 5] * aMPC_u_traj[3, 5]);
aMPC_x_traj[4, 5] := (mA[5, 1] * aMPC_x_traj[3, 1]) + (mA[5, 2] * aMPC_x_traj[3, 2]) + (mA[5, 3] * aMPC_x_traj[3, 3]) + (mA[5, 4] * aMPC_x_traj[3, 4]) + (mA[5, 5] * aMPC_x_traj[3, 5]) + (mA[5, 6] * aMPC_x_traj[3, 6]) + (mA[5, 7] * aMPC_x_traj[3, 7]) + (mA[5, 8] * aMPC_x_traj[3, 8]) + (mB[5, 1] * aMPC_u_traj[3, 1]) + (mB[5, 2] * aMPC_u_traj[3, 2]) + (mB[5, 3] * aMPC_u_traj[3, 3]) + (mB[5, 4] * aMPC_u_traj[3, 4]) + (mB[5, 5] * aMPC_u_traj[3, 5]);
aMPC_x_traj[4, 6] := (mA[6, 1] * aMPC_x_traj[3, 1]) + (mA[6, 2] * aMPC_x_traj[3, 2]) + (mA[6, 3] * aMPC_x_traj[3, 3]) + (mA[6, 4] * aMPC_x_traj[3, 4]) + (mA[6, 5] * aMPC_x_traj[3, 5]) + (mA[6, 6] * aMPC_x_traj[3, 6]) + (mA[6, 7] * aMPC_x_traj[3, 7]) + (mA[6, 8] * aMPC_x_traj[3, 8]) + (mB[6, 1] * aMPC_u_traj[3, 1]) + (mB[6, 2] * aMPC_u_traj[3, 2]) + (mB[6, 3] * aMPC_u_traj[3, 3]) + (mB[6, 4] * aMPC_u_traj[3, 4]) + (mB[6, 5] * aMPC_u_traj[3, 5]);
aMPC_x_traj[4, 7] := (mA[7, 1] * aMPC_x_traj[3, 1]) + (mA[7, 2] * aMPC_x_traj[3, 2]) + (mA[7, 3] * aMPC_x_traj[3, 3]) + (mA[7, 4] * aMPC_x_traj[3, 4]) + (mA[7, 5] * aMPC_x_traj[3, 5]) + (mA[7, 6] * aMPC_x_traj[3, 6]) + (mA[7, 7] * aMPC_x_traj[3, 7]) + (mA[7, 8] * aMPC_x_traj[3, 8]) + (mB[7, 1] * aMPC_u_traj[3, 1]) + (mB[7, 2] * aMPC_u_traj[3, 2]) + (mB[7, 3] * aMPC_u_traj[3, 3]) + (mB[7, 4] * aMPC_u_traj[3, 4]) + (mB[7, 5] * aMPC_u_traj[3, 5]);
aMPC_x_traj[4, 8] := (mA[8, 1] * aMPC_x_traj[3, 1]) + (mA[8, 2] * aMPC_x_traj[3, 2]) + (mA[8, 3] * aMPC_x_traj[3, 3]) + (mA[8, 4] * aMPC_x_traj[3, 4]) + (mA[8, 5] * aMPC_x_traj[3, 5]) + (mA[8, 6] * aMPC_x_traj[3, 6]) + (mA[8, 7] * aMPC_x_traj[3, 7]) + (mA[8, 8] * aMPC_x_traj[3, 8]) + (mB[8, 1] * aMPC_u_traj[3, 1]) + (mB[8, 2] * aMPC_u_traj[3, 2]) + (mB[8, 3] * aMPC_u_traj[3, 3]) + (mB[8, 4] * aMPC_u_traj[3, 4]) + (mB[8, 5] * aMPC_u_traj[3, 5]);

(* --- FORWARD STEP k=4 -> k=5 --- *)
aMPC_x_traj[5, 1] := (mA[1, 1] * aMPC_x_traj[4, 1]) + (mA[1, 2] * aMPC_x_traj[4, 2]) + (mA[1, 3] * aMPC_x_traj[4, 3]) + (mA[1, 4] * aMPC_x_traj[4, 4]) + (mA[1, 5] * aMPC_x_traj[4, 5]) + (mA[1, 6] * aMPC_x_traj[4, 6]) + (mA[1, 7] * aMPC_x_traj[4, 7]) + (mA[1, 8] * aMPC_x_traj[4, 8]) + (mB[1, 1] * aMPC_u_traj[4, 1]) + (mB[1, 2] * aMPC_u_traj[4, 2]) + (mB[1, 3] * aMPC_u_traj[4, 3]) + (mB[1, 4] * aMPC_u_traj[4, 4]) + (mB[1, 5] * aMPC_u_traj[4, 5]);
aMPC_x_traj[5, 2] := (mA[2, 1] * aMPC_x_traj[4, 1]) + (mA[2, 2] * aMPC_x_traj[4, 2]) + (mA[2, 3] * aMPC_x_traj[4, 3]) + (mA[2, 4] * aMPC_x_traj[4, 4]) + (mA[2, 5] * aMPC_x_traj[4, 5]) + (mA[2, 6] * aMPC_x_traj[4, 6]) + (mA[2, 7] * aMPC_x_traj[4, 7]) + (mA[2, 8] * aMPC_x_traj[4, 8]) + (mB[2, 1] * aMPC_u_traj[4, 1]) + (mB[2, 2] * aMPC_u_traj[4, 2]) + (mB[2, 3] * aMPC_u_traj[4, 3]) + (mB[2, 4] * aMPC_u_traj[4, 4]) + (mB[2, 5] * aMPC_u_traj[4, 5]);
aMPC_x_traj[5, 3] := (mA[3, 1] * aMPC_x_traj[4, 1]) + (mA[3, 2] * aMPC_x_traj[4, 2]) + (mA[3, 3] * aMPC_x_traj[4, 3]) + (mA[3, 4] * aMPC_x_traj[4, 4]) + (mA[3, 5] * aMPC_x_traj[4, 5]) + (mA[3, 6] * aMPC_x_traj[4, 6]) + (mA[3, 7] * aMPC_x_traj[4, 7]) + (mA[3, 8] * aMPC_x_traj[4, 8]) + (mB[3, 1] * aMPC_u_traj[4, 1]) + (mB[3, 2] * aMPC_u_traj[4, 2]) + (mB[3, 3] * aMPC_u_traj[4, 3]) + (mB[3, 4] * aMPC_u_traj[4, 4]) + (mB[3, 5] * aMPC_u_traj[4, 5]);
aMPC_x_traj[5, 4] := (mA[4, 1] * aMPC_x_traj[4, 1]) + (mA[4, 2] * aMPC_x_traj[4, 2]) + (mA[4, 3] * aMPC_x_traj[4, 3]) + (mA[4, 4] * aMPC_x_traj[4, 4]) + (mA[4, 5] * aMPC_x_traj[4, 5]) + (mA[4, 6] * aMPC_x_traj[4, 6]) + (mA[4, 7] * aMPC_x_traj[4, 7]) + (mA[4, 8] * aMPC_x_traj[4, 8]) + (mB[4, 1] * aMPC_u_traj[4, 1]) + (mB[4, 2] * aMPC_u_traj[4, 2]) + (mB[4, 3] * aMPC_u_traj[4, 3]) + (mB[4, 4] * aMPC_u_traj[4, 4]) + (mB[4, 5] * aMPC_u_traj[4, 5]);
aMPC_x_traj[5, 5] := (mA[5, 1] * aMPC_x_traj[4, 1]) + (mA[5, 2] * aMPC_x_traj[4, 2]) + (mA[5, 3] * aMPC_x_traj[4, 3]) + (mA[5, 4] * aMPC_x_traj[4, 4]) + (mA[5, 5] * aMPC_x_traj[4, 5]) + (mA[5, 6] * aMPC_x_traj[4, 6]) + (mA[5, 7] * aMPC_x_traj[4, 7]) + (mA[5, 8] * aMPC_x_traj[4, 8]) + (mB[5, 1] * aMPC_u_traj[4, 1]) + (mB[5, 2] * aMPC_u_traj[4, 2]) + (mB[5, 3] * aMPC_u_traj[4, 3]) + (mB[5, 4] * aMPC_u_traj[4, 4]) + (mB[5, 5] * aMPC_u_traj[4, 5]);
aMPC_x_traj[5, 6] := (mA[6, 1] * aMPC_x_traj[4, 1]) + (mA[6, 2] * aMPC_x_traj[4, 2]) + (mA[6, 3] * aMPC_x_traj[4, 3]) + (mA[6, 4] * aMPC_x_traj[4, 4]) + (mA[6, 5] * aMPC_x_traj[4, 5]) + (mA[6, 6] * aMPC_x_traj[4, 6]) + (mA[6, 7] * aMPC_x_traj[4, 7]) + (mA[6, 8] * aMPC_x_traj[4, 8]) + (mB[6, 1] * aMPC_u_traj[4, 1]) + (mB[6, 2] * aMPC_u_traj[4, 2]) + (mB[6, 3] * aMPC_u_traj[4, 3]) + (mB[6, 4] * aMPC_u_traj[4, 4]) + (mB[6, 5] * aMPC_u_traj[4, 5]);
aMPC_x_traj[5, 7] := (mA[7, 1] * aMPC_x_traj[4, 1]) + (mA[7, 2] * aMPC_x_traj[4, 2]) + (mA[7, 3] * aMPC_x_traj[4, 3]) + (mA[7, 4] * aMPC_x_traj[4, 4]) + (mA[7, 5] * aMPC_x_traj[4, 5]) + (mA[7, 6] * aMPC_x_traj[4, 6]) + (mA[7, 7] * aMPC_x_traj[4, 7]) + (mA[7, 8] * aMPC_x_traj[4, 8]) + (mB[7, 1] * aMPC_u_traj[4, 1]) + (mB[7, 2] * aMPC_u_traj[4, 2]) + (mB[7, 3] * aMPC_u_traj[4, 3]) + (mB[7, 4] * aMPC_u_traj[4, 4]) + (mB[7, 5] * aMPC_u_traj[4, 5]);
aMPC_x_traj[5, 8] := (mA[8, 1] * aMPC_x_traj[4, 1]) + (mA[8, 2] * aMPC_x_traj[4, 2]) + (mA[8, 3] * aMPC_x_traj[4, 3]) + (mA[8, 4] * aMPC_x_traj[4, 4]) + (mA[8, 5] * aMPC_x_traj[4, 5]) + (mA[8, 6] * aMPC_x_traj[4, 6]) + (mA[8, 7] * aMPC_x_traj[4, 7]) + (mA[8, 8] * aMPC_x_traj[4, 8]) + (mB[8, 1] * aMPC_u_traj[4, 1]) + (mB[8, 2] * aMPC_u_traj[4, 2]) + (mB[8, 3] * aMPC_u_traj[4, 3]) + (mB[8, 4] * aMPC_u_traj[4, 4]) + (mB[8, 5] * aMPC_u_traj[4, 5]);

(* --- FORWARD STEP k=5 -> k=6 --- *)
aMPC_x_traj[6, 1] := (mA[1, 1] * aMPC_x_traj[5, 1]) + (mA[1, 2] * aMPC_x_traj[5, 2]) + (mA[1, 3] * aMPC_x_traj[5, 3]) + (mA[1, 4] * aMPC_x_traj[5, 4]) + (mA[1, 5] * aMPC_x_traj[5, 5]) + (mA[1, 6] * aMPC_x_traj[5, 6]) + (mA[1, 7] * aMPC_x_traj[5, 7]) + (mA[1, 8] * aMPC_x_traj[5, 8]) + (mB[1, 1] * aMPC_u_traj[5, 1]) + (mB[1, 2] * aMPC_u_traj[5, 2]) + (mB[1, 3] * aMPC_u_traj[5, 3]) + (mB[1, 4] * aMPC_u_traj[5, 4]) + (mB[1, 5] * aMPC_u_traj[5, 5]);
aMPC_x_traj[6, 2] := (mA[2, 1] * aMPC_x_traj[5, 1]) + (mA[2, 2] * aMPC_x_traj[5, 2]) + (mA[2, 3] * aMPC_x_traj[5, 3]) + (mA[2, 4] * aMPC_x_traj[5, 4]) + (mA[2, 5] * aMPC_x_traj[5, 5]) + (mA[2, 6] * aMPC_x_traj[5, 6]) + (mA[2, 7] * aMPC_x_traj[5, 7]) + (mA[2, 8] * aMPC_x_traj[5, 8]) + (mB[2, 1] * aMPC_u_traj[5, 1]) + (mB[2, 2] * aMPC_u_traj[5, 2]) + (mB[2, 3] * aMPC_u_traj[5, 3]) + (mB[2, 4] * aMPC_u_traj[5, 4]) + (mB[2, 5] * aMPC_u_traj[5, 5]);
aMPC_x_traj[6, 3] := (mA[3, 1] * aMPC_x_traj[5, 1]) + (mA[3, 2] * aMPC_x_traj[5, 2]) + (mA[3, 3] * aMPC_x_traj[5, 3]) + (mA[3, 4] * aMPC_x_traj[5, 4]) + (mA[3, 5] * aMPC_x_traj[5, 5]) + (mA[3, 6] * aMPC_x_traj[5, 6]) + (mA[3, 7] * aMPC_x_traj[5, 7]) + (mA[3, 8] * aMPC_x_traj[5, 8]) + (mB[3, 1] * aMPC_u_traj[5, 1]) + (mB[3, 2] * aMPC_u_traj[5, 2]) + (mB[3, 3] * aMPC_u_traj[5, 3]) + (mB[3, 4] * aMPC_u_traj[5, 4]) + (mB[3, 5] * aMPC_u_traj[5, 5]);
aMPC_x_traj[6, 4] := (mA[4, 1] * aMPC_x_traj[5, 1]) + (mA[4, 2] * aMPC_x_traj[5, 2]) + (mA[4, 3] * aMPC_x_traj[5, 3]) + (mA[4, 4] * aMPC_x_traj[5, 4]) + (mA[4, 5] * aMPC_x_traj[5, 5]) + (mA[4, 6] * aMPC_x_traj[5, 6]) + (mA[4, 7] * aMPC_x_traj[5, 7]) + (mA[4, 8] * aMPC_x_traj[5, 8]) + (mB[4, 1] * aMPC_u_traj[5, 1]) + (mB[4, 2] * aMPC_u_traj[5, 2]) + (mB[4, 3] * aMPC_u_traj[5, 3]) + (mB[4, 4] * aMPC_u_traj[5, 4]) + (mB[4, 5] * aMPC_u_traj[5, 5]);
aMPC_x_traj[6, 5] := (mA[5, 1] * aMPC_x_traj[5, 1]) + (mA[5, 2] * aMPC_x_traj[5, 2]) + (mA[5, 3] * aMPC_x_traj[5, 3]) + (mA[5, 4] * aMPC_x_traj[5, 4]) + (mA[5, 5] * aMPC_x_traj[5, 5]) + (mA[5, 6] * aMPC_x_traj[5, 6]) + (mA[5, 7] * aMPC_x_traj[5, 7]) + (mA[5, 8] * aMPC_x_traj[5, 8]) + (mB[5, 1] * aMPC_u_traj[5, 1]) + (mB[5, 2] * aMPC_u_traj[5, 2]) + (mB[5, 3] * aMPC_u_traj[5, 3]) + (mB[5, 4] * aMPC_u_traj[5, 4]) + (mB[5, 5] * aMPC_u_traj[5, 5]);
aMPC_x_traj[6, 6] := (mA[6, 1] * aMPC_x_traj[5, 1]) + (mA[6, 2] * aMPC_x_traj[5, 2]) + (mA[6, 3] * aMPC_x_traj[5, 3]) + (mA[6, 4] * aMPC_x_traj[5, 4]) + (mA[6, 5] * aMPC_x_traj[5, 5]) + (mA[6, 6] * aMPC_x_traj[5, 6]) + (mA[6, 7] * aMPC_x_traj[5, 7]) + (mA[6, 8] * aMPC_x_traj[5, 8]) + (mB[6, 1] * aMPC_u_traj[5, 1]) + (mB[6, 2] * aMPC_u_traj[5, 2]) + (mB[6, 3] * aMPC_u_traj[5, 3]) + (mB[6, 4] * aMPC_u_traj[5, 4]) + (mB[6, 5] * aMPC_u_traj[5, 5]);
aMPC_x_traj[6, 7] := (mA[7, 1] * aMPC_x_traj[5, 1]) + (mA[7, 2] * aMPC_x_traj[5, 2]) + (mA[7, 3] * aMPC_x_traj[5, 3]) + (mA[7, 4] * aMPC_x_traj[5, 4]) + (mA[7, 5] * aMPC_x_traj[5, 5]) + (mA[7, 6] * aMPC_x_traj[5, 6]) + (mA[7, 7] * aMPC_x_traj[5, 7]) + (mA[7, 8] * aMPC_x_traj[5, 8]) + (mB[7, 1] * aMPC_u_traj[5, 1]) + (mB[7, 2] * aMPC_u_traj[5, 2]) + (mB[7, 3] * aMPC_u_traj[5, 3]) + (mB[7, 4] * aMPC_u_traj[5, 4]) + (mB[7, 5] * aMPC_u_traj[5, 5]);
aMPC_x_traj[6, 8] := (mA[8, 1] * aMPC_x_traj[5, 1]) + (mA[8, 2] * aMPC_x_traj[5, 2]) + (mA[8, 3] * aMPC_x_traj[5, 3]) + (mA[8, 4] * aMPC_x_traj[5, 4]) + (mA[8, 5] * aMPC_x_traj[5, 5]) + (mA[8, 6] * aMPC_x_traj[5, 6]) + (mA[8, 7] * aMPC_x_traj[5, 7]) + (mA[8, 8] * aMPC_x_traj[5, 8]) + (mB[8, 1] * aMPC_u_traj[5, 1]) + (mB[8, 2] * aMPC_u_traj[5, 2]) + (mB[8, 3] * aMPC_u_traj[5, 3]) + (mB[8, 4] * aMPC_u_traj[5, 4]) + (mB[8, 5] * aMPC_u_traj[5, 5]);

(* --- FORWARD STEP k=6 -> k=7 --- *)
aMPC_x_traj[7, 1] := (mA[1, 1] * aMPC_x_traj[6, 1]) + (mA[1, 2] * aMPC_x_traj[6, 2]) + (mA[1, 3] * aMPC_x_traj[6, 3]) + (mA[1, 4] * aMPC_x_traj[6, 4]) + (mA[1, 5] * aMPC_x_traj[6, 5]) + (mA[1, 6] * aMPC_x_traj[6, 6]) + (mA[1, 7] * aMPC_x_traj[6, 7]) + (mA[1, 8] * aMPC_x_traj[6, 8]) + (mB[1, 1] * aMPC_u_traj[6, 1]) + (mB[1, 2] * aMPC_u_traj[6, 2]) + (mB[1, 3] * aMPC_u_traj[6, 3]) + (mB[1, 4] * aMPC_u_traj[6, 4]) + (mB[1, 5] * aMPC_u_traj[6, 5]);
aMPC_x_traj[7, 2] := (mA[2, 1] * aMPC_x_traj[6, 1]) + (mA[2, 2] * aMPC_x_traj[6, 2]) + (mA[2, 3] * aMPC_x_traj[6, 3]) + (mA[2, 4] * aMPC_x_traj[6, 4]) + (mA[2, 5] * aMPC_x_traj[6, 5]) + (mA[2, 6] * aMPC_x_traj[6, 6]) + (mA[2, 7] * aMPC_x_traj[6, 7]) + (mA[2, 8] * aMPC_x_traj[6, 8]) + (mB[2, 1] * aMPC_u_traj[6, 1]) + (mB[2, 2] * aMPC_u_traj[6, 2]) + (mB[2, 3] * aMPC_u_traj[6, 3]) + (mB[2, 4] * aMPC_u_traj[6, 4]) + (mB[2, 5] * aMPC_u_traj[6, 5]);
aMPC_x_traj[7, 3] := (mA[3, 1] * aMPC_x_traj[6, 1]) + (mA[3, 2] * aMPC_x_traj[6, 2]) + (mA[3, 3] * aMPC_x_traj[6, 3]) + (mA[3, 4] * aMPC_x_traj[6, 4]) + (mA[3, 5] * aMPC_x_traj[6, 5]) + (mA[3, 6] * aMPC_x_traj[6, 6]) + (mA[3, 7] * aMPC_x_traj[6, 7]) + (mA[3, 8] * aMPC_x_traj[6, 8]) + (mB[3, 1] * aMPC_u_traj[6, 1]) + (mB[3, 2] * aMPC_u_traj[6, 2]) + (mB[3, 3] * aMPC_u_traj[6, 3]) + (mB[3, 4] * aMPC_u_traj[6, 4]) + (mB[3, 5] * aMPC_u_traj[6, 5]);
aMPC_x_traj[7, 4] := (mA[4, 1] * aMPC_x_traj[6, 1]) + (mA[4, 2] * aMPC_x_traj[6, 2]) + (mA[4, 3] * aMPC_x_traj[6, 3]) + (mA[4, 4] * aMPC_x_traj[6, 4]) + (mA[4, 5] * aMPC_x_traj[6, 5]) + (mA[4, 6] * aMPC_x_traj[6, 6]) + (mA[4, 7] * aMPC_x_traj[6, 7]) + (mA[4, 8] * aMPC_x_traj[6, 8]) + (mB[4, 1] * aMPC_u_traj[6, 1]) + (mB[4, 2] * aMPC_u_traj[6, 2]) + (mB[4, 3] * aMPC_u_traj[6, 3]) + (mB[4, 4] * aMPC_u_traj[6, 4]) + (mB[4, 5] * aMPC_u_traj[6, 5]);
aMPC_x_traj[7, 5] := (mA[5, 1] * aMPC_x_traj[6, 1]) + (mA[5, 2] * aMPC_x_traj[6, 2]) + (mA[5, 3] * aMPC_x_traj[6, 3]) + (mA[5, 4] * aMPC_x_traj[6, 4]) + (mA[5, 5] * aMPC_x_traj[6, 5]) + (mA[5, 6] * aMPC_x_traj[6, 6]) + (mA[5, 7] * aMPC_x_traj[6, 7]) + (mA[5, 8] * aMPC_x_traj[6, 8]) + (mB[5, 1] * aMPC_u_traj[6, 1]) + (mB[5, 2] * aMPC_u_traj[6, 2]) + (mB[5, 3] * aMPC_u_traj[6, 3]) + (mB[5, 4] * aMPC_u_traj[6, 4]) + (mB[5, 5] * aMPC_u_traj[6, 5]);
aMPC_x_traj[7, 6] := (mA[6, 1] * aMPC_x_traj[6, 1]) + (mA[6, 2] * aMPC_x_traj[6, 2]) + (mA[6, 3] * aMPC_x_traj[6, 3]) + (mA[6, 4] * aMPC_x_traj[6, 4]) + (mA[6, 5] * aMPC_x_traj[6, 5]) + (mA[6, 6] * aMPC_x_traj[6, 6]) + (mA[6, 7] * aMPC_x_traj[6, 7]) + (mA[6, 8] * aMPC_x_traj[6, 8]) + (mB[6, 1] * aMPC_u_traj[6, 1]) + (mB[6, 2] * aMPC_u_traj[6, 2]) + (mB[6, 3] * aMPC_u_traj[6, 3]) + (mB[6, 4] * aMPC_u_traj[6, 4]) + (mB[6, 5] * aMPC_u_traj[6, 5]);
aMPC_x_traj[7, 7] := (mA[7, 1] * aMPC_x_traj[6, 1]) + (mA[7, 2] * aMPC_x_traj[6, 2]) + (mA[7, 3] * aMPC_x_traj[6, 3]) + (mA[7, 4] * aMPC_x_traj[6, 4]) + (mA[7, 5] * aMPC_x_traj[6, 5]) + (mA[7, 6] * aMPC_x_traj[6, 6]) + (mA[7, 7] * aMPC_x_traj[6, 7]) + (mA[7, 8] * aMPC_x_traj[6, 8]) + (mB[7, 1] * aMPC_u_traj[6, 1]) + (mB[7, 2] * aMPC_u_traj[6, 2]) + (mB[7, 3] * aMPC_u_traj[6, 3]) + (mB[7, 4] * aMPC_u_traj[6, 4]) + (mB[7, 5] * aMPC_u_traj[6, 5]);
aMPC_x_traj[7, 8] := (mA[8, 1] * aMPC_x_traj[6, 1]) + (mA[8, 2] * aMPC_x_traj[6, 2]) + (mA[8, 3] * aMPC_x_traj[6, 3]) + (mA[8, 4] * aMPC_x_traj[6, 4]) + (mA[8, 5] * aMPC_x_traj[6, 5]) + (mA[8, 6] * aMPC_x_traj[6, 6]) + (mA[8, 7] * aMPC_x_traj[6, 7]) + (mA[8, 8] * aMPC_x_traj[6, 8]) + (mB[8, 1] * aMPC_u_traj[6, 1]) + (mB[8, 2] * aMPC_u_traj[6, 2]) + (mB[8, 3] * aMPC_u_traj[6, 3]) + (mB[8, 4] * aMPC_u_traj[6, 4]) + (mB[8, 5] * aMPC_u_traj[6, 5]);

(* --- FORWARD STEP k=7 -> k=8 --- *)
aMPC_x_traj[8, 1] := (mA[1, 1] * aMPC_x_traj[7, 1]) + (mA[1, 2] * aMPC_x_traj[7, 2]) + (mA[1, 3] * aMPC_x_traj[7, 3]) + (mA[1, 4] * aMPC_x_traj[7, 4]) + (mA[1, 5] * aMPC_x_traj[7, 5]) + (mA[1, 6] * aMPC_x_traj[7, 6]) + (mA[1, 7] * aMPC_x_traj[7, 7]) + (mA[1, 8] * aMPC_x_traj[7, 8]) + (mB[1, 1] * aMPC_u_traj[7, 1]) + (mB[1, 2] * aMPC_u_traj[7, 2]) + (mB[1, 3] * aMPC_u_traj[7, 3]) + (mB[1, 4] * aMPC_u_traj[7, 4]) + (mB[1, 5] * aMPC_u_traj[7, 5]);
aMPC_x_traj[8, 2] := (mA[2, 1] * aMPC_x_traj[7, 1]) + (mA[2, 2] * aMPC_x_traj[7, 2]) + (mA[2, 3] * aMPC_x_traj[7, 3]) + (mA[2, 4] * aMPC_x_traj[7, 4]) + (mA[2, 5] * aMPC_x_traj[7, 5]) + (mA[2, 6] * aMPC_x_traj[7, 6]) + (mA[2, 7] * aMPC_x_traj[7, 7]) + (mA[2, 8] * aMPC_x_traj[7, 8]) + (mB[2, 1] * aMPC_u_traj[7, 1]) + (mB[2, 2] * aMPC_u_traj[7, 2]) + (mB[2, 3] * aMPC_u_traj[7, 3]) + (mB[2, 4] * aMPC_u_traj[7, 4]) + (mB[2, 5] * aMPC_u_traj[7, 5]);
aMPC_x_traj[8, 3] := (mA[3, 1] * aMPC_x_traj[7, 1]) + (mA[3, 2] * aMPC_x_traj[7, 2]) + (mA[3, 3] * aMPC_x_traj[7, 3]) + (mA[3, 4] * aMPC_x_traj[7, 4]) + (mA[3, 5] * aMPC_x_traj[7, 5]) + (mA[3, 6] * aMPC_x_traj[7, 6]) + (mA[3, 7] * aMPC_x_traj[7, 7]) + (mA[3, 8] * aMPC_x_traj[7, 8]) + (mB[3, 1] * aMPC_u_traj[7, 1]) + (mB[3, 2] * aMPC_u_traj[7, 2]) + (mB[3, 3] * aMPC_u_traj[7, 3]) + (mB[3, 4] * aMPC_u_traj[7, 4]) + (mB[3, 5] * aMPC_u_traj[7, 5]);
aMPC_x_traj[8, 4] := (mA[4, 1] * aMPC_x_traj[7, 1]) + (mA[4, 2] * aMPC_x_traj[7, 2]) + (mA[4, 3] * aMPC_x_traj[7, 3]) + (mA[4, 4] * aMPC_x_traj[7, 4]) + (mA[4, 5] * aMPC_x_traj[7, 5]) + (mA[4, 6] * aMPC_x_traj[7, 6]) + (mA[4, 7] * aMPC_x_traj[7, 7]) + (mA[4, 8] * aMPC_x_traj[7, 8]) + (mB[4, 1] * aMPC_u_traj[7, 1]) + (mB[4, 2] * aMPC_u_traj[7, 2]) + (mB[4, 3] * aMPC_u_traj[7, 3]) + (mB[4, 4] * aMPC_u_traj[7, 4]) + (mB[4, 5] * aMPC_u_traj[7, 5]);
aMPC_x_traj[8, 5] := (mA[5, 1] * aMPC_x_traj[7, 1]) + (mA[5, 2] * aMPC_x_traj[7, 2]) + (mA[5, 3] * aMPC_x_traj[7, 3]) + (mA[5, 4] * aMPC_x_traj[7, 4]) + (mA[5, 5] * aMPC_x_traj[7, 5]) + (mA[5, 6] * aMPC_x_traj[7, 6]) + (mA[5, 7] * aMPC_x_traj[7, 7]) + (mA[5, 8] * aMPC_x_traj[7, 8]) + (mB[5, 1] * aMPC_u_traj[7, 1]) + (mB[5, 2] * aMPC_u_traj[7, 2]) + (mB[5, 3] * aMPC_u_traj[7, 3]) + (mB[5, 4] * aMPC_u_traj[7, 4]) + (mB[5, 5] * aMPC_u_traj[7, 5]);
aMPC_x_traj[8, 6] := (mA[6, 1] * aMPC_x_traj[7, 1]) + (mA[6, 2] * aMPC_x_traj[7, 2]) + (mA[6, 3] * aMPC_x_traj[7, 3]) + (mA[6, 4] * aMPC_x_traj[7, 4]) + (mA[6, 5] * aMPC_x_traj[7, 5]) + (mA[6, 6] * aMPC_x_traj[7, 6]) + (mA[6, 7] * aMPC_x_traj[7, 7]) + (mA[6, 8] * aMPC_x_traj[7, 8]) + (mB[6, 1] * aMPC_u_traj[7, 1]) + (mB[6, 2] * aMPC_u_traj[7, 2]) + (mB[6, 3] * aMPC_u_traj[7, 3]) + (mB[6, 4] * aMPC_u_traj[7, 4]) + (mB[6, 5] * aMPC_u_traj[7, 5]);
aMPC_x_traj[8, 7] := (mA[7, 1] * aMPC_x_traj[7, 1]) + (mA[7, 2] * aMPC_x_traj[7, 2]) + (mA[7, 3] * aMPC_x_traj[7, 3]) + (mA[7, 4] * aMPC_x_traj[7, 4]) + (mA[7, 5] * aMPC_x_traj[7, 5]) + (mA[7, 6] * aMPC_x_traj[7, 6]) + (mA[7, 7] * aMPC_x_traj[7, 7]) + (mA[7, 8] * aMPC_x_traj[7, 8]) + (mB[7, 1] * aMPC_u_traj[7, 1]) + (mB[7, 2] * aMPC_u_traj[7, 2]) + (mB[7, 3] * aMPC_u_traj[7, 3]) + (mB[7, 4] * aMPC_u_traj[7, 4]) + (mB[7, 5] * aMPC_u_traj[7, 5]);
aMPC_x_traj[8, 8] := (mA[8, 1] * aMPC_x_traj[7, 1]) + (mA[8, 2] * aMPC_x_traj[7, 2]) + (mA[8, 3] * aMPC_x_traj[7, 3]) + (mA[8, 4] * aMPC_x_traj[7, 4]) + (mA[8, 5] * aMPC_x_traj[7, 5]) + (mA[8, 6] * aMPC_x_traj[7, 6]) + (mA[8, 7] * aMPC_x_traj[7, 7]) + (mA[8, 8] * aMPC_x_traj[7, 8]) + (mB[8, 1] * aMPC_u_traj[7, 1]) + (mB[8, 2] * aMPC_u_traj[7, 2]) + (mB[8, 3] * aMPC_u_traj[7, 3]) + (mB[8, 4] * aMPC_u_traj[7, 4]) + (mB[8, 5] * aMPC_u_traj[7, 5]);

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 3.3: BACKWARD ADJOINT COSTATE RECURSION: lambda_N = P*e_N, lambda_k = A^T*lambda_{k+1} + Q*e_k *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Terminal costate evaluation at horizon end k=8 *)
aMPC_lambda[8, 1] := (mP[1, 1] * (aMPC_x_traj[8, 1] - aState_x_SP[1])) + (mP[1, 2] * (aMPC_x_traj[8, 2] - aState_x_SP[2])) + (mP[1, 3] * (aMPC_x_traj[8, 3] - aState_x_SP[3])) + (mP[1, 4] * (aMPC_x_traj[8, 4] - aState_x_SP[4])) + (mP[1, 5] * (aMPC_x_traj[8, 5] - aState_x_SP[5])) + (mP[1, 6] * (aMPC_x_traj[8, 6] - aState_x_SP[6])) + (mP[1, 7] * (aMPC_x_traj[8, 7] - aState_x_SP[7])) + (mP[1, 8] * (aMPC_x_traj[8, 8] - aState_x_SP[8]));
aMPC_lambda[8, 2] := (mP[2, 1] * (aMPC_x_traj[8, 1] - aState_x_SP[1])) + (mP[2, 2] * (aMPC_x_traj[8, 2] - aState_x_SP[2])) + (mP[2, 3] * (aMPC_x_traj[8, 3] - aState_x_SP[3])) + (mP[2, 4] * (aMPC_x_traj[8, 4] - aState_x_SP[4])) + (mP[2, 5] * (aMPC_x_traj[8, 5] - aState_x_SP[5])) + (mP[2, 6] * (aMPC_x_traj[8, 6] - aState_x_SP[6])) + (mP[2, 7] * (aMPC_x_traj[8, 7] - aState_x_SP[7])) + (mP[2, 8] * (aMPC_x_traj[8, 8] - aState_x_SP[8]));
aMPC_lambda[8, 3] := (mP[3, 1] * (aMPC_x_traj[8, 1] - aState_x_SP[1])) + (mP[3, 2] * (aMPC_x_traj[8, 2] - aState_x_SP[2])) + (mP[3, 3] * (aMPC_x_traj[8, 3] - aState_x_SP[3])) + (mP[3, 4] * (aMPC_x_traj[8, 4] - aState_x_SP[4])) + (mP[3, 5] * (aMPC_x_traj[8, 5] - aState_x_SP[5])) + (mP[3, 6] * (aMPC_x_traj[8, 6] - aState_x_SP[6])) + (mP[3, 7] * (aMPC_x_traj[8, 7] - aState_x_SP[7])) + (mP[3, 8] * (aMPC_x_traj[8, 8] - aState_x_SP[8]));
aMPC_lambda[8, 4] := (mP[4, 1] * (aMPC_x_traj[8, 1] - aState_x_SP[1])) + (mP[4, 2] * (aMPC_x_traj[8, 2] - aState_x_SP[2])) + (mP[4, 3] * (aMPC_x_traj[8, 3] - aState_x_SP[3])) + (mP[4, 4] * (aMPC_x_traj[8, 4] - aState_x_SP[4])) + (mP[4, 5] * (aMPC_x_traj[8, 5] - aState_x_SP[5])) + (mP[4, 6] * (aMPC_x_traj[8, 6] - aState_x_SP[6])) + (mP[4, 7] * (aMPC_x_traj[8, 7] - aState_x_SP[7])) + (mP[4, 8] * (aMPC_x_traj[8, 8] - aState_x_SP[8]));
aMPC_lambda[8, 5] := (mP[5, 1] * (aMPC_x_traj[8, 1] - aState_x_SP[1])) + (mP[5, 2] * (aMPC_x_traj[8, 2] - aState_x_SP[2])) + (mP[5, 3] * (aMPC_x_traj[8, 3] - aState_x_SP[3])) + (mP[5, 4] * (aMPC_x_traj[8, 4] - aState_x_SP[4])) + (mP[5, 5] * (aMPC_x_traj[8, 5] - aState_x_SP[5])) + (mP[5, 6] * (aMPC_x_traj[8, 6] - aState_x_SP[6])) + (mP[5, 7] * (aMPC_x_traj[8, 7] - aState_x_SP[7])) + (mP[5, 8] * (aMPC_x_traj[8, 8] - aState_x_SP[8]));
aMPC_lambda[8, 6] := (mP[6, 1] * (aMPC_x_traj[8, 1] - aState_x_SP[1])) + (mP[6, 2] * (aMPC_x_traj[8, 2] - aState_x_SP[2])) + (mP[6, 3] * (aMPC_x_traj[8, 3] - aState_x_SP[3])) + (mP[6, 4] * (aMPC_x_traj[8, 4] - aState_x_SP[4])) + (mP[6, 5] * (aMPC_x_traj[8, 5] - aState_x_SP[5])) + (mP[6, 6] * (aMPC_x_traj[8, 6] - aState_x_SP[6])) + (mP[6, 7] * (aMPC_x_traj[8, 7] - aState_x_SP[7])) + (mP[6, 8] * (aMPC_x_traj[8, 8] - aState_x_SP[8]));
aMPC_lambda[8, 7] := (mP[7, 1] * (aMPC_x_traj[8, 1] - aState_x_SP[1])) + (mP[7, 2] * (aMPC_x_traj[8, 2] - aState_x_SP[2])) + (mP[7, 3] * (aMPC_x_traj[8, 3] - aState_x_SP[3])) + (mP[7, 4] * (aMPC_x_traj[8, 4] - aState_x_SP[4])) + (mP[7, 5] * (aMPC_x_traj[8, 5] - aState_x_SP[5])) + (mP[7, 6] * (aMPC_x_traj[8, 6] - aState_x_SP[6])) + (mP[7, 7] * (aMPC_x_traj[8, 7] - aState_x_SP[7])) + (mP[7, 8] * (aMPC_x_traj[8, 8] - aState_x_SP[8]));
aMPC_lambda[8, 8] := (mP[8, 1] * (aMPC_x_traj[8, 1] - aState_x_SP[1])) + (mP[8, 2] * (aMPC_x_traj[8, 2] - aState_x_SP[2])) + (mP[8, 3] * (aMPC_x_traj[8, 3] - aState_x_SP[3])) + (mP[8, 4] * (aMPC_x_traj[8, 4] - aState_x_SP[4])) + (mP[8, 5] * (aMPC_x_traj[8, 5] - aState_x_SP[5])) + (mP[8, 6] * (aMPC_x_traj[8, 6] - aState_x_SP[6])) + (mP[8, 7] * (aMPC_x_traj[8, 7] - aState_x_SP[7])) + (mP[8, 8] * (aMPC_x_traj[8, 8] - aState_x_SP[8]));

(* --- BACKWARD ADJOINT STEP k=7 FROM k=8 --- *)
aMPC_lambda[7, 1] := (mA[1, 1] * aMPC_lambda[8, 1]) + (mA[2, 1] * aMPC_lambda[8, 2]) + (mA[3, 1] * aMPC_lambda[8, 3]) + (mA[4, 1] * aMPC_lambda[8, 4]) + (mA[5, 1] * aMPC_lambda[8, 5]) + (mA[6, 1] * aMPC_lambda[8, 6]) + (mA[7, 1] * aMPC_lambda[8, 7]) + (mA[8, 1] * aMPC_lambda[8, 8]) + (mQ[1, 1] * (aMPC_x_traj[7, 1] - aState_x_SP[1])) + (mQ[1, 2] * (aMPC_x_traj[7, 2] - aState_x_SP[2])) + (mQ[1, 3] * (aMPC_x_traj[7, 3] - aState_x_SP[3])) + (mQ[1, 4] * (aMPC_x_traj[7, 4] - aState_x_SP[4])) + (mQ[1, 5] * (aMPC_x_traj[7, 5] - aState_x_SP[5])) + (mQ[1, 6] * (aMPC_x_traj[7, 6] - aState_x_SP[6])) + (mQ[1, 7] * (aMPC_x_traj[7, 7] - aState_x_SP[7])) + (mQ[1, 8] * (aMPC_x_traj[7, 8] - aState_x_SP[8]));
aMPC_lambda[7, 2] := (mA[1, 2] * aMPC_lambda[8, 1]) + (mA[2, 2] * aMPC_lambda[8, 2]) + (mA[3, 2] * aMPC_lambda[8, 3]) + (mA[4, 2] * aMPC_lambda[8, 4]) + (mA[5, 2] * aMPC_lambda[8, 5]) + (mA[6, 2] * aMPC_lambda[8, 6]) + (mA[7, 2] * aMPC_lambda[8, 7]) + (mA[8, 2] * aMPC_lambda[8, 8]) + (mQ[2, 1] * (aMPC_x_traj[7, 1] - aState_x_SP[1])) + (mQ[2, 2] * (aMPC_x_traj[7, 2] - aState_x_SP[2])) + (mQ[2, 3] * (aMPC_x_traj[7, 3] - aState_x_SP[3])) + (mQ[2, 4] * (aMPC_x_traj[7, 4] - aState_x_SP[4])) + (mQ[2, 5] * (aMPC_x_traj[7, 5] - aState_x_SP[5])) + (mQ[2, 6] * (aMPC_x_traj[7, 6] - aState_x_SP[6])) + (mQ[2, 7] * (aMPC_x_traj[7, 7] - aState_x_SP[7])) + (mQ[2, 8] * (aMPC_x_traj[7, 8] - aState_x_SP[8]));
aMPC_lambda[7, 3] := (mA[1, 3] * aMPC_lambda[8, 1]) + (mA[2, 3] * aMPC_lambda[8, 2]) + (mA[3, 3] * aMPC_lambda[8, 3]) + (mA[4, 3] * aMPC_lambda[8, 4]) + (mA[5, 3] * aMPC_lambda[8, 5]) + (mA[6, 3] * aMPC_lambda[8, 6]) + (mA[7, 3] * aMPC_lambda[8, 7]) + (mA[8, 3] * aMPC_lambda[8, 8]) + (mQ[3, 1] * (aMPC_x_traj[7, 1] - aState_x_SP[1])) + (mQ[3, 2] * (aMPC_x_traj[7, 2] - aState_x_SP[2])) + (mQ[3, 3] * (aMPC_x_traj[7, 3] - aState_x_SP[3])) + (mQ[3, 4] * (aMPC_x_traj[7, 4] - aState_x_SP[4])) + (mQ[3, 5] * (aMPC_x_traj[7, 5] - aState_x_SP[5])) + (mQ[3, 6] * (aMPC_x_traj[7, 6] - aState_x_SP[6])) + (mQ[3, 7] * (aMPC_x_traj[7, 7] - aState_x_SP[7])) + (mQ[3, 8] * (aMPC_x_traj[7, 8] - aState_x_SP[8]));
aMPC_lambda[7, 4] := (mA[1, 4] * aMPC_lambda[8, 1]) + (mA[2, 4] * aMPC_lambda[8, 2]) + (mA[3, 4] * aMPC_lambda[8, 3]) + (mA[4, 4] * aMPC_lambda[8, 4]) + (mA[5, 4] * aMPC_lambda[8, 5]) + (mA[6, 4] * aMPC_lambda[8, 6]) + (mA[7, 4] * aMPC_lambda[8, 7]) + (mA[8, 4] * aMPC_lambda[8, 8]) + (mQ[4, 1] * (aMPC_x_traj[7, 1] - aState_x_SP[1])) + (mQ[4, 2] * (aMPC_x_traj[7, 2] - aState_x_SP[2])) + (mQ[4, 3] * (aMPC_x_traj[7, 3] - aState_x_SP[3])) + (mQ[4, 4] * (aMPC_x_traj[7, 4] - aState_x_SP[4])) + (mQ[4, 5] * (aMPC_x_traj[7, 5] - aState_x_SP[5])) + (mQ[4, 6] * (aMPC_x_traj[7, 6] - aState_x_SP[6])) + (mQ[4, 7] * (aMPC_x_traj[7, 7] - aState_x_SP[7])) + (mQ[4, 8] * (aMPC_x_traj[7, 8] - aState_x_SP[8]));
aMPC_lambda[7, 5] := (mA[1, 5] * aMPC_lambda[8, 1]) + (mA[2, 5] * aMPC_lambda[8, 2]) + (mA[3, 5] * aMPC_lambda[8, 3]) + (mA[4, 5] * aMPC_lambda[8, 4]) + (mA[5, 5] * aMPC_lambda[8, 5]) + (mA[6, 5] * aMPC_lambda[8, 6]) + (mA[7, 5] * aMPC_lambda[8, 7]) + (mA[8, 5] * aMPC_lambda[8, 8]) + (mQ[5, 1] * (aMPC_x_traj[7, 1] - aState_x_SP[1])) + (mQ[5, 2] * (aMPC_x_traj[7, 2] - aState_x_SP[2])) + (mQ[5, 3] * (aMPC_x_traj[7, 3] - aState_x_SP[3])) + (mQ[5, 4] * (aMPC_x_traj[7, 4] - aState_x_SP[4])) + (mQ[5, 5] * (aMPC_x_traj[7, 5] - aState_x_SP[5])) + (mQ[5, 6] * (aMPC_x_traj[7, 6] - aState_x_SP[6])) + (mQ[5, 7] * (aMPC_x_traj[7, 7] - aState_x_SP[7])) + (mQ[5, 8] * (aMPC_x_traj[7, 8] - aState_x_SP[8]));
aMPC_lambda[7, 6] := (mA[1, 6] * aMPC_lambda[8, 1]) + (mA[2, 6] * aMPC_lambda[8, 2]) + (mA[3, 6] * aMPC_lambda[8, 3]) + (mA[4, 6] * aMPC_lambda[8, 4]) + (mA[5, 6] * aMPC_lambda[8, 5]) + (mA[6, 6] * aMPC_lambda[8, 6]) + (mA[7, 6] * aMPC_lambda[8, 7]) + (mA[8, 6] * aMPC_lambda[8, 8]) + (mQ[6, 1] * (aMPC_x_traj[7, 1] - aState_x_SP[1])) + (mQ[6, 2] * (aMPC_x_traj[7, 2] - aState_x_SP[2])) + (mQ[6, 3] * (aMPC_x_traj[7, 3] - aState_x_SP[3])) + (mQ[6, 4] * (aMPC_x_traj[7, 4] - aState_x_SP[4])) + (mQ[6, 5] * (aMPC_x_traj[7, 5] - aState_x_SP[5])) + (mQ[6, 6] * (aMPC_x_traj[7, 6] - aState_x_SP[6])) + (mQ[6, 7] * (aMPC_x_traj[7, 7] - aState_x_SP[7])) + (mQ[6, 8] * (aMPC_x_traj[7, 8] - aState_x_SP[8]));
aMPC_lambda[7, 7] := (mA[1, 7] * aMPC_lambda[8, 1]) + (mA[2, 7] * aMPC_lambda[8, 2]) + (mA[3, 7] * aMPC_lambda[8, 3]) + (mA[4, 7] * aMPC_lambda[8, 4]) + (mA[5, 7] * aMPC_lambda[8, 5]) + (mA[6, 7] * aMPC_lambda[8, 6]) + (mA[7, 7] * aMPC_lambda[8, 7]) + (mA[8, 7] * aMPC_lambda[8, 8]) + (mQ[7, 1] * (aMPC_x_traj[7, 1] - aState_x_SP[1])) + (mQ[7, 2] * (aMPC_x_traj[7, 2] - aState_x_SP[2])) + (mQ[7, 3] * (aMPC_x_traj[7, 3] - aState_x_SP[3])) + (mQ[7, 4] * (aMPC_x_traj[7, 4] - aState_x_SP[4])) + (mQ[7, 5] * (aMPC_x_traj[7, 5] - aState_x_SP[5])) + (mQ[7, 6] * (aMPC_x_traj[7, 6] - aState_x_SP[6])) + (mQ[7, 7] * (aMPC_x_traj[7, 7] - aState_x_SP[7])) + (mQ[7, 8] * (aMPC_x_traj[7, 8] - aState_x_SP[8]));
aMPC_lambda[7, 8] := (mA[1, 8] * aMPC_lambda[8, 1]) + (mA[2, 8] * aMPC_lambda[8, 2]) + (mA[3, 8] * aMPC_lambda[8, 3]) + (mA[4, 8] * aMPC_lambda[8, 4]) + (mA[5, 8] * aMPC_lambda[8, 5]) + (mA[6, 8] * aMPC_lambda[8, 6]) + (mA[7, 8] * aMPC_lambda[8, 7]) + (mA[8, 8] * aMPC_lambda[8, 8]) + (mQ[8, 1] * (aMPC_x_traj[7, 1] - aState_x_SP[1])) + (mQ[8, 2] * (aMPC_x_traj[7, 2] - aState_x_SP[2])) + (mQ[8, 3] * (aMPC_x_traj[7, 3] - aState_x_SP[3])) + (mQ[8, 4] * (aMPC_x_traj[7, 4] - aState_x_SP[4])) + (mQ[8, 5] * (aMPC_x_traj[7, 5] - aState_x_SP[5])) + (mQ[8, 6] * (aMPC_x_traj[7, 6] - aState_x_SP[6])) + (mQ[8, 7] * (aMPC_x_traj[7, 7] - aState_x_SP[7])) + (mQ[8, 8] * (aMPC_x_traj[7, 8] - aState_x_SP[8]));

(* --- BACKWARD ADJOINT STEP k=6 FROM k=7 --- *)
aMPC_lambda[6, 1] := (mA[1, 1] * aMPC_lambda[7, 1]) + (mA[2, 1] * aMPC_lambda[7, 2]) + (mA[3, 1] * aMPC_lambda[7, 3]) + (mA[4, 1] * aMPC_lambda[7, 4]) + (mA[5, 1] * aMPC_lambda[7, 5]) + (mA[6, 1] * aMPC_lambda[7, 6]) + (mA[7, 1] * aMPC_lambda[7, 7]) + (mA[8, 1] * aMPC_lambda[7, 8]) + (mQ[1, 1] * (aMPC_x_traj[6, 1] - aState_x_SP[1])) + (mQ[1, 2] * (aMPC_x_traj[6, 2] - aState_x_SP[2])) + (mQ[1, 3] * (aMPC_x_traj[6, 3] - aState_x_SP[3])) + (mQ[1, 4] * (aMPC_x_traj[6, 4] - aState_x_SP[4])) + (mQ[1, 5] * (aMPC_x_traj[6, 5] - aState_x_SP[5])) + (mQ[1, 6] * (aMPC_x_traj[6, 6] - aState_x_SP[6])) + (mQ[1, 7] * (aMPC_x_traj[6, 7] - aState_x_SP[7])) + (mQ[1, 8] * (aMPC_x_traj[6, 8] - aState_x_SP[8]));
aMPC_lambda[6, 2] := (mA[1, 2] * aMPC_lambda[7, 1]) + (mA[2, 2] * aMPC_lambda[7, 2]) + (mA[3, 2] * aMPC_lambda[7, 3]) + (mA[4, 2] * aMPC_lambda[7, 4]) + (mA[5, 2] * aMPC_lambda[7, 5]) + (mA[6, 2] * aMPC_lambda[7, 6]) + (mA[7, 2] * aMPC_lambda[7, 7]) + (mA[8, 2] * aMPC_lambda[7, 8]) + (mQ[2, 1] * (aMPC_x_traj[6, 1] - aState_x_SP[1])) + (mQ[2, 2] * (aMPC_x_traj[6, 2] - aState_x_SP[2])) + (mQ[2, 3] * (aMPC_x_traj[6, 3] - aState_x_SP[3])) + (mQ[2, 4] * (aMPC_x_traj[6, 4] - aState_x_SP[4])) + (mQ[2, 5] * (aMPC_x_traj[6, 5] - aState_x_SP[5])) + (mQ[2, 6] * (aMPC_x_traj[6, 6] - aState_x_SP[6])) + (mQ[2, 7] * (aMPC_x_traj[6, 7] - aState_x_SP[7])) + (mQ[2, 8] * (aMPC_x_traj[6, 8] - aState_x_SP[8]));
aMPC_lambda[6, 3] := (mA[1, 3] * aMPC_lambda[7, 1]) + (mA[2, 3] * aMPC_lambda[7, 2]) + (mA[3, 3] * aMPC_lambda[7, 3]) + (mA[4, 3] * aMPC_lambda[7, 4]) + (mA[5, 3] * aMPC_lambda[7, 5]) + (mA[6, 3] * aMPC_lambda[7, 6]) + (mA[7, 3] * aMPC_lambda[7, 7]) + (mA[8, 3] * aMPC_lambda[7, 8]) + (mQ[3, 1] * (aMPC_x_traj[6, 1] - aState_x_SP[1])) + (mQ[3, 2] * (aMPC_x_traj[6, 2] - aState_x_SP[2])) + (mQ[3, 3] * (aMPC_x_traj[6, 3] - aState_x_SP[3])) + (mQ[3, 4] * (aMPC_x_traj[6, 4] - aState_x_SP[4])) + (mQ[3, 5] * (aMPC_x_traj[6, 5] - aState_x_SP[5])) + (mQ[3, 6] * (aMPC_x_traj[6, 6] - aState_x_SP[6])) + (mQ[3, 7] * (aMPC_x_traj[6, 7] - aState_x_SP[7])) + (mQ[3, 8] * (aMPC_x_traj[6, 8] - aState_x_SP[8]));
aMPC_lambda[6, 4] := (mA[1, 4] * aMPC_lambda[7, 1]) + (mA[2, 4] * aMPC_lambda[7, 2]) + (mA[3, 4] * aMPC_lambda[7, 3]) + (mA[4, 4] * aMPC_lambda[7, 4]) + (mA[5, 4] * aMPC_lambda[7, 5]) + (mA[6, 4] * aMPC_lambda[7, 6]) + (mA[7, 4] * aMPC_lambda[7, 7]) + (mA[8, 4] * aMPC_lambda[7, 8]) + (mQ[4, 1] * (aMPC_x_traj[6, 1] - aState_x_SP[1])) + (mQ[4, 2] * (aMPC_x_traj[6, 2] - aState_x_SP[2])) + (mQ[4, 3] * (aMPC_x_traj[6, 3] - aState_x_SP[3])) + (mQ[4, 4] * (aMPC_x_traj[6, 4] - aState_x_SP[4])) + (mQ[4, 5] * (aMPC_x_traj[6, 5] - aState_x_SP[5])) + (mQ[4, 6] * (aMPC_x_traj[6, 6] - aState_x_SP[6])) + (mQ[4, 7] * (aMPC_x_traj[6, 7] - aState_x_SP[7])) + (mQ[4, 8] * (aMPC_x_traj[6, 8] - aState_x_SP[8]));
aMPC_lambda[6, 5] := (mA[1, 5] * aMPC_lambda[7, 1]) + (mA[2, 5] * aMPC_lambda[7, 2]) + (mA[3, 5] * aMPC_lambda[7, 3]) + (mA[4, 5] * aMPC_lambda[7, 4]) + (mA[5, 5] * aMPC_lambda[7, 5]) + (mA[6, 5] * aMPC_lambda[7, 6]) + (mA[7, 5] * aMPC_lambda[7, 7]) + (mA[8, 5] * aMPC_lambda[7, 8]) + (mQ[5, 1] * (aMPC_x_traj[6, 1] - aState_x_SP[1])) + (mQ[5, 2] * (aMPC_x_traj[6, 2] - aState_x_SP[2])) + (mQ[5, 3] * (aMPC_x_traj[6, 3] - aState_x_SP[3])) + (mQ[5, 4] * (aMPC_x_traj[6, 4] - aState_x_SP[4])) + (mQ[5, 5] * (aMPC_x_traj[6, 5] - aState_x_SP[5])) + (mQ[5, 6] * (aMPC_x_traj[6, 6] - aState_x_SP[6])) + (mQ[5, 7] * (aMPC_x_traj[6, 7] - aState_x_SP[7])) + (mQ[5, 8] * (aMPC_x_traj[6, 8] - aState_x_SP[8]));
aMPC_lambda[6, 6] := (mA[1, 6] * aMPC_lambda[7, 1]) + (mA[2, 6] * aMPC_lambda[7, 2]) + (mA[3, 6] * aMPC_lambda[7, 3]) + (mA[4, 6] * aMPC_lambda[7, 4]) + (mA[5, 6] * aMPC_lambda[7, 5]) + (mA[6, 6] * aMPC_lambda[7, 6]) + (mA[7, 6] * aMPC_lambda[7, 7]) + (mA[8, 6] * aMPC_lambda[7, 8]) + (mQ[6, 1] * (aMPC_x_traj[6, 1] - aState_x_SP[1])) + (mQ[6, 2] * (aMPC_x_traj[6, 2] - aState_x_SP[2])) + (mQ[6, 3] * (aMPC_x_traj[6, 3] - aState_x_SP[3])) + (mQ[6, 4] * (aMPC_x_traj[6, 4] - aState_x_SP[4])) + (mQ[6, 5] * (aMPC_x_traj[6, 5] - aState_x_SP[5])) + (mQ[6, 6] * (aMPC_x_traj[6, 6] - aState_x_SP[6])) + (mQ[6, 7] * (aMPC_x_traj[6, 7] - aState_x_SP[7])) + (mQ[6, 8] * (aMPC_x_traj[6, 8] - aState_x_SP[8]));
aMPC_lambda[6, 7] := (mA[1, 7] * aMPC_lambda[7, 1]) + (mA[2, 7] * aMPC_lambda[7, 2]) + (mA[3, 7] * aMPC_lambda[7, 3]) + (mA[4, 7] * aMPC_lambda[7, 4]) + (mA[5, 7] * aMPC_lambda[7, 5]) + (mA[6, 7] * aMPC_lambda[7, 6]) + (mA[7, 7] * aMPC_lambda[7, 7]) + (mA[8, 7] * aMPC_lambda[7, 8]) + (mQ[7, 1] * (aMPC_x_traj[6, 1] - aState_x_SP[1])) + (mQ[7, 2] * (aMPC_x_traj[6, 2] - aState_x_SP[2])) + (mQ[7, 3] * (aMPC_x_traj[6, 3] - aState_x_SP[3])) + (mQ[7, 4] * (aMPC_x_traj[6, 4] - aState_x_SP[4])) + (mQ[7, 5] * (aMPC_x_traj[6, 5] - aState_x_SP[5])) + (mQ[7, 6] * (aMPC_x_traj[6, 6] - aState_x_SP[6])) + (mQ[7, 7] * (aMPC_x_traj[6, 7] - aState_x_SP[7])) + (mQ[7, 8] * (aMPC_x_traj[6, 8] - aState_x_SP[8]));
aMPC_lambda[6, 8] := (mA[1, 8] * aMPC_lambda[7, 1]) + (mA[2, 8] * aMPC_lambda[7, 2]) + (mA[3, 8] * aMPC_lambda[7, 3]) + (mA[4, 8] * aMPC_lambda[7, 4]) + (mA[5, 8] * aMPC_lambda[7, 5]) + (mA[6, 8] * aMPC_lambda[7, 6]) + (mA[7, 8] * aMPC_lambda[7, 7]) + (mA[8, 8] * aMPC_lambda[7, 8]) + (mQ[8, 1] * (aMPC_x_traj[6, 1] - aState_x_SP[1])) + (mQ[8, 2] * (aMPC_x_traj[6, 2] - aState_x_SP[2])) + (mQ[8, 3] * (aMPC_x_traj[6, 3] - aState_x_SP[3])) + (mQ[8, 4] * (aMPC_x_traj[6, 4] - aState_x_SP[4])) + (mQ[8, 5] * (aMPC_x_traj[6, 5] - aState_x_SP[5])) + (mQ[8, 6] * (aMPC_x_traj[6, 6] - aState_x_SP[6])) + (mQ[8, 7] * (aMPC_x_traj[6, 7] - aState_x_SP[7])) + (mQ[8, 8] * (aMPC_x_traj[6, 8] - aState_x_SP[8]));

(* --- BACKWARD ADJOINT STEP k=5 FROM k=6 --- *)
aMPC_lambda[5, 1] := (mA[1, 1] * aMPC_lambda[6, 1]) + (mA[2, 1] * aMPC_lambda[6, 2]) + (mA[3, 1] * aMPC_lambda[6, 3]) + (mA[4, 1] * aMPC_lambda[6, 4]) + (mA[5, 1] * aMPC_lambda[6, 5]) + (mA[6, 1] * aMPC_lambda[6, 6]) + (mA[7, 1] * aMPC_lambda[6, 7]) + (mA[8, 1] * aMPC_lambda[6, 8]) + (mQ[1, 1] * (aMPC_x_traj[5, 1] - aState_x_SP[1])) + (mQ[1, 2] * (aMPC_x_traj[5, 2] - aState_x_SP[2])) + (mQ[1, 3] * (aMPC_x_traj[5, 3] - aState_x_SP[3])) + (mQ[1, 4] * (aMPC_x_traj[5, 4] - aState_x_SP[4])) + (mQ[1, 5] * (aMPC_x_traj[5, 5] - aState_x_SP[5])) + (mQ[1, 6] * (aMPC_x_traj[5, 6] - aState_x_SP[6])) + (mQ[1, 7] * (aMPC_x_traj[5, 7] - aState_x_SP[7])) + (mQ[1, 8] * (aMPC_x_traj[5, 8] - aState_x_SP[8]));
aMPC_lambda[5, 2] := (mA[1, 2] * aMPC_lambda[6, 1]) + (mA[2, 2] * aMPC_lambda[6, 2]) + (mA[3, 2] * aMPC_lambda[6, 3]) + (mA[4, 2] * aMPC_lambda[6, 4]) + (mA[5, 2] * aMPC_lambda[6, 5]) + (mA[6, 2] * aMPC_lambda[6, 6]) + (mA[7, 2] * aMPC_lambda[6, 7]) + (mA[8, 2] * aMPC_lambda[6, 8]) + (mQ[2, 1] * (aMPC_x_traj[5, 1] - aState_x_SP[1])) + (mQ[2, 2] * (aMPC_x_traj[5, 2] - aState_x_SP[2])) + (mQ[2, 3] * (aMPC_x_traj[5, 3] - aState_x_SP[3])) + (mQ[2, 4] * (aMPC_x_traj[5, 4] - aState_x_SP[4])) + (mQ[2, 5] * (aMPC_x_traj[5, 5] - aState_x_SP[5])) + (mQ[2, 6] * (aMPC_x_traj[5, 6] - aState_x_SP[6])) + (mQ[2, 7] * (aMPC_x_traj[5, 7] - aState_x_SP[7])) + (mQ[2, 8] * (aMPC_x_traj[5, 8] - aState_x_SP[8]));
aMPC_lambda[5, 3] := (mA[1, 3] * aMPC_lambda[6, 1]) + (mA[2, 3] * aMPC_lambda[6, 2]) + (mA[3, 3] * aMPC_lambda[6, 3]) + (mA[4, 3] * aMPC_lambda[6, 4]) + (mA[5, 3] * aMPC_lambda[6, 5]) + (mA[6, 3] * aMPC_lambda[6, 6]) + (mA[7, 3] * aMPC_lambda[6, 7]) + (mA[8, 3] * aMPC_lambda[6, 8]) + (mQ[3, 1] * (aMPC_x_traj[5, 1] - aState_x_SP[1])) + (mQ[3, 2] * (aMPC_x_traj[5, 2] - aState_x_SP[2])) + (mQ[3, 3] * (aMPC_x_traj[5, 3] - aState_x_SP[3])) + (mQ[3, 4] * (aMPC_x_traj[5, 4] - aState_x_SP[4])) + (mQ[3, 5] * (aMPC_x_traj[5, 5] - aState_x_SP[5])) + (mQ[3, 6] * (aMPC_x_traj[5, 6] - aState_x_SP[6])) + (mQ[3, 7] * (aMPC_x_traj[5, 7] - aState_x_SP[7])) + (mQ[3, 8] * (aMPC_x_traj[5, 8] - aState_x_SP[8]));
aMPC_lambda[5, 4] := (mA[1, 4] * aMPC_lambda[6, 1]) + (mA[2, 4] * aMPC_lambda[6, 2]) + (mA[3, 4] * aMPC_lambda[6, 3]) + (mA[4, 4] * aMPC_lambda[6, 4]) + (mA[5, 4] * aMPC_lambda[6, 5]) + (mA[6, 4] * aMPC_lambda[6, 6]) + (mA[7, 4] * aMPC_lambda[6, 7]) + (mA[8, 4] * aMPC_lambda[6, 8]) + (mQ[4, 1] * (aMPC_x_traj[5, 1] - aState_x_SP[1])) + (mQ[4, 2] * (aMPC_x_traj[5, 2] - aState_x_SP[2])) + (mQ[4, 3] * (aMPC_x_traj[5, 3] - aState_x_SP[3])) + (mQ[4, 4] * (aMPC_x_traj[5, 4] - aState_x_SP[4])) + (mQ[4, 5] * (aMPC_x_traj[5, 5] - aState_x_SP[5])) + (mQ[4, 6] * (aMPC_x_traj[5, 6] - aState_x_SP[6])) + (mQ[4, 7] * (aMPC_x_traj[5, 7] - aState_x_SP[7])) + (mQ[4, 8] * (aMPC_x_traj[5, 8] - aState_x_SP[8]));
aMPC_lambda[5, 5] := (mA[1, 5] * aMPC_lambda[6, 1]) + (mA[2, 5] * aMPC_lambda[6, 2]) + (mA[3, 5] * aMPC_lambda[6, 3]) + (mA[4, 5] * aMPC_lambda[6, 4]) + (mA[5, 5] * aMPC_lambda[6, 5]) + (mA[6, 5] * aMPC_lambda[6, 6]) + (mA[7, 5] * aMPC_lambda[6, 7]) + (mA[8, 5] * aMPC_lambda[6, 8]) + (mQ[5, 1] * (aMPC_x_traj[5, 1] - aState_x_SP[1])) + (mQ[5, 2] * (aMPC_x_traj[5, 2] - aState_x_SP[2])) + (mQ[5, 3] * (aMPC_x_traj[5, 3] - aState_x_SP[3])) + (mQ[5, 4] * (aMPC_x_traj[5, 4] - aState_x_SP[4])) + (mQ[5, 5] * (aMPC_x_traj[5, 5] - aState_x_SP[5])) + (mQ[5, 6] * (aMPC_x_traj[5, 6] - aState_x_SP[6])) + (mQ[5, 7] * (aMPC_x_traj[5, 7] - aState_x_SP[7])) + (mQ[5, 8] * (aMPC_x_traj[5, 8] - aState_x_SP[8]));
aMPC_lambda[5, 6] := (mA[1, 6] * aMPC_lambda[6, 1]) + (mA[2, 6] * aMPC_lambda[6, 2]) + (mA[3, 6] * aMPC_lambda[6, 3]) + (mA[4, 6] * aMPC_lambda[6, 4]) + (mA[5, 6] * aMPC_lambda[6, 5]) + (mA[6, 6] * aMPC_lambda[6, 6]) + (mA[7, 6] * aMPC_lambda[6, 7]) + (mA[8, 6] * aMPC_lambda[6, 8]) + (mQ[6, 1] * (aMPC_x_traj[5, 1] - aState_x_SP[1])) + (mQ[6, 2] * (aMPC_x_traj[5, 2] - aState_x_SP[2])) + (mQ[6, 3] * (aMPC_x_traj[5, 3] - aState_x_SP[3])) + (mQ[6, 4] * (aMPC_x_traj[5, 4] - aState_x_SP[4])) + (mQ[6, 5] * (aMPC_x_traj[5, 5] - aState_x_SP[5])) + (mQ[6, 6] * (aMPC_x_traj[5, 6] - aState_x_SP[6])) + (mQ[6, 7] * (aMPC_x_traj[5, 7] - aState_x_SP[7])) + (mQ[6, 8] * (aMPC_x_traj[5, 8] - aState_x_SP[8]));
aMPC_lambda[5, 7] := (mA[1, 7] * aMPC_lambda[6, 1]) + (mA[2, 7] * aMPC_lambda[6, 2]) + (mA[3, 7] * aMPC_lambda[6, 3]) + (mA[4, 7] * aMPC_lambda[6, 4]) + (mA[5, 7] * aMPC_lambda[6, 5]) + (mA[6, 7] * aMPC_lambda[6, 6]) + (mA[7, 7] * aMPC_lambda[6, 7]) + (mA[8, 7] * aMPC_lambda[6, 8]) + (mQ[7, 1] * (aMPC_x_traj[5, 1] - aState_x_SP[1])) + (mQ[7, 2] * (aMPC_x_traj[5, 2] - aState_x_SP[2])) + (mQ[7, 3] * (aMPC_x_traj[5, 3] - aState_x_SP[3])) + (mQ[7, 4] * (aMPC_x_traj[5, 4] - aState_x_SP[4])) + (mQ[7, 5] * (aMPC_x_traj[5, 5] - aState_x_SP[5])) + (mQ[7, 6] * (aMPC_x_traj[5, 6] - aState_x_SP[6])) + (mQ[7, 7] * (aMPC_x_traj[5, 7] - aState_x_SP[7])) + (mQ[7, 8] * (aMPC_x_traj[5, 8] - aState_x_SP[8]));
aMPC_lambda[5, 8] := (mA[1, 8] * aMPC_lambda[6, 1]) + (mA[2, 8] * aMPC_lambda[6, 2]) + (mA[3, 8] * aMPC_lambda[6, 3]) + (mA[4, 8] * aMPC_lambda[6, 4]) + (mA[5, 8] * aMPC_lambda[6, 5]) + (mA[6, 8] * aMPC_lambda[6, 6]) + (mA[7, 8] * aMPC_lambda[6, 7]) + (mA[8, 8] * aMPC_lambda[6, 8]) + (mQ[8, 1] * (aMPC_x_traj[5, 1] - aState_x_SP[1])) + (mQ[8, 2] * (aMPC_x_traj[5, 2] - aState_x_SP[2])) + (mQ[8, 3] * (aMPC_x_traj[5, 3] - aState_x_SP[3])) + (mQ[8, 4] * (aMPC_x_traj[5, 4] - aState_x_SP[4])) + (mQ[8, 5] * (aMPC_x_traj[5, 5] - aState_x_SP[5])) + (mQ[8, 6] * (aMPC_x_traj[5, 6] - aState_x_SP[6])) + (mQ[8, 7] * (aMPC_x_traj[5, 7] - aState_x_SP[7])) + (mQ[8, 8] * (aMPC_x_traj[5, 8] - aState_x_SP[8]));

(* --- BACKWARD ADJOINT STEP k=4 FROM k=5 --- *)
aMPC_lambda[4, 1] := (mA[1, 1] * aMPC_lambda[5, 1]) + (mA[2, 1] * aMPC_lambda[5, 2]) + (mA[3, 1] * aMPC_lambda[5, 3]) + (mA[4, 1] * aMPC_lambda[5, 4]) + (mA[5, 1] * aMPC_lambda[5, 5]) + (mA[6, 1] * aMPC_lambda[5, 6]) + (mA[7, 1] * aMPC_lambda[5, 7]) + (mA[8, 1] * aMPC_lambda[5, 8]) + (mQ[1, 1] * (aMPC_x_traj[4, 1] - aState_x_SP[1])) + (mQ[1, 2] * (aMPC_x_traj[4, 2] - aState_x_SP[2])) + (mQ[1, 3] * (aMPC_x_traj[4, 3] - aState_x_SP[3])) + (mQ[1, 4] * (aMPC_x_traj[4, 4] - aState_x_SP[4])) + (mQ[1, 5] * (aMPC_x_traj[4, 5] - aState_x_SP[5])) + (mQ[1, 6] * (aMPC_x_traj[4, 6] - aState_x_SP[6])) + (mQ[1, 7] * (aMPC_x_traj[4, 7] - aState_x_SP[7])) + (mQ[1, 8] * (aMPC_x_traj[4, 8] - aState_x_SP[8]));
aMPC_lambda[4, 2] := (mA[1, 2] * aMPC_lambda[5, 1]) + (mA[2, 2] * aMPC_lambda[5, 2]) + (mA[3, 2] * aMPC_lambda[5, 3]) + (mA[4, 2] * aMPC_lambda[5, 4]) + (mA[5, 2] * aMPC_lambda[5, 5]) + (mA[6, 2] * aMPC_lambda[5, 6]) + (mA[7, 2] * aMPC_lambda[5, 7]) + (mA[8, 2] * aMPC_lambda[5, 8]) + (mQ[2, 1] * (aMPC_x_traj[4, 1] - aState_x_SP[1])) + (mQ[2, 2] * (aMPC_x_traj[4, 2] - aState_x_SP[2])) + (mQ[2, 3] * (aMPC_x_traj[4, 3] - aState_x_SP[3])) + (mQ[2, 4] * (aMPC_x_traj[4, 4] - aState_x_SP[4])) + (mQ[2, 5] * (aMPC_x_traj[4, 5] - aState_x_SP[5])) + (mQ[2, 6] * (aMPC_x_traj[4, 6] - aState_x_SP[6])) + (mQ[2, 7] * (aMPC_x_traj[4, 7] - aState_x_SP[7])) + (mQ[2, 8] * (aMPC_x_traj[4, 8] - aState_x_SP[8]));
aMPC_lambda[4, 3] := (mA[1, 3] * aMPC_lambda[5, 1]) + (mA[2, 3] * aMPC_lambda[5, 2]) + (mA[3, 3] * aMPC_lambda[5, 3]) + (mA[4, 3] * aMPC_lambda[5, 4]) + (mA[5, 3] * aMPC_lambda[5, 5]) + (mA[6, 3] * aMPC_lambda[5, 6]) + (mA[7, 3] * aMPC_lambda[5, 7]) + (mA[8, 3] * aMPC_lambda[5, 8]) + (mQ[3, 1] * (aMPC_x_traj[4, 1] - aState_x_SP[1])) + (mQ[3, 2] * (aMPC_x_traj[4, 2] - aState_x_SP[2])) + (mQ[3, 3] * (aMPC_x_traj[4, 3] - aState_x_SP[3])) + (mQ[3, 4] * (aMPC_x_traj[4, 4] - aState_x_SP[4])) + (mQ[3, 5] * (aMPC_x_traj[4, 5] - aState_x_SP[5])) + (mQ[3, 6] * (aMPC_x_traj[4, 6] - aState_x_SP[6])) + (mQ[3, 7] * (aMPC_x_traj[4, 7] - aState_x_SP[7])) + (mQ[3, 8] * (aMPC_x_traj[4, 8] - aState_x_SP[8]));
aMPC_lambda[4, 4] := (mA[1, 4] * aMPC_lambda[5, 1]) + (mA[2, 4] * aMPC_lambda[5, 2]) + (mA[3, 4] * aMPC_lambda[5, 3]) + (mA[4, 4] * aMPC_lambda[5, 4]) + (mA[5, 4] * aMPC_lambda[5, 5]) + (mA[6, 4] * aMPC_lambda[5, 6]) + (mA[7, 4] * aMPC_lambda[5, 7]) + (mA[8, 4] * aMPC_lambda[5, 8]) + (mQ[4, 1] * (aMPC_x_traj[4, 1] - aState_x_SP[1])) + (mQ[4, 2] * (aMPC_x_traj[4, 2] - aState_x_SP[2])) + (mQ[4, 3] * (aMPC_x_traj[4, 3] - aState_x_SP[3])) + (mQ[4, 4] * (aMPC_x_traj[4, 4] - aState_x_SP[4])) + (mQ[4, 5] * (aMPC_x_traj[4, 5] - aState_x_SP[5])) + (mQ[4, 6] * (aMPC_x_traj[4, 6] - aState_x_SP[6])) + (mQ[4, 7] * (aMPC_x_traj[4, 7] - aState_x_SP[7])) + (mQ[4, 8] * (aMPC_x_traj[4, 8] - aState_x_SP[8]));
aMPC_lambda[4, 5] := (mA[1, 5] * aMPC_lambda[5, 1]) + (mA[2, 5] * aMPC_lambda[5, 2]) + (mA[3, 5] * aMPC_lambda[5, 3]) + (mA[4, 5] * aMPC_lambda[5, 4]) + (mA[5, 5] * aMPC_lambda[5, 5]) + (mA[6, 5] * aMPC_lambda[5, 6]) + (mA[7, 5] * aMPC_lambda[5, 7]) + (mA[8, 5] * aMPC_lambda[5, 8]) + (mQ[5, 1] * (aMPC_x_traj[4, 1] - aState_x_SP[1])) + (mQ[5, 2] * (aMPC_x_traj[4, 2] - aState_x_SP[2])) + (mQ[5, 3] * (aMPC_x_traj[4, 3] - aState_x_SP[3])) + (mQ[5, 4] * (aMPC_x_traj[4, 4] - aState_x_SP[4])) + (mQ[5, 5] * (aMPC_x_traj[4, 5] - aState_x_SP[5])) + (mQ[5, 6] * (aMPC_x_traj[4, 6] - aState_x_SP[6])) + (mQ[5, 7] * (aMPC_x_traj[4, 7] - aState_x_SP[7])) + (mQ[5, 8] * (aMPC_x_traj[4, 8] - aState_x_SP[8]));
aMPC_lambda[4, 6] := (mA[1, 6] * aMPC_lambda[5, 1]) + (mA[2, 6] * aMPC_lambda[5, 2]) + (mA[3, 6] * aMPC_lambda[5, 3]) + (mA[4, 6] * aMPC_lambda[5, 4]) + (mA[5, 6] * aMPC_lambda[5, 5]) + (mA[6, 6] * aMPC_lambda[5, 6]) + (mA[7, 6] * aMPC_lambda[5, 7]) + (mA[8, 6] * aMPC_lambda[5, 8]) + (mQ[6, 1] * (aMPC_x_traj[4, 1] - aState_x_SP[1])) + (mQ[6, 2] * (aMPC_x_traj[4, 2] - aState_x_SP[2])) + (mQ[6, 3] * (aMPC_x_traj[4, 3] - aState_x_SP[3])) + (mQ[6, 4] * (aMPC_x_traj[4, 4] - aState_x_SP[4])) + (mQ[6, 5] * (aMPC_x_traj[4, 5] - aState_x_SP[5])) + (mQ[6, 6] * (aMPC_x_traj[4, 6] - aState_x_SP[6])) + (mQ[6, 7] * (aMPC_x_traj[4, 7] - aState_x_SP[7])) + (mQ[6, 8] * (aMPC_x_traj[4, 8] - aState_x_SP[8]));
aMPC_lambda[4, 7] := (mA[1, 7] * aMPC_lambda[5, 1]) + (mA[2, 7] * aMPC_lambda[5, 2]) + (mA[3, 7] * aMPC_lambda[5, 3]) + (mA[4, 7] * aMPC_lambda[5, 4]) + (mA[5, 7] * aMPC_lambda[5, 5]) + (mA[6, 7] * aMPC_lambda[5, 6]) + (mA[7, 7] * aMPC_lambda[5, 7]) + (mA[8, 7] * aMPC_lambda[5, 8]) + (mQ[7, 1] * (aMPC_x_traj[4, 1] - aState_x_SP[1])) + (mQ[7, 2] * (aMPC_x_traj[4, 2] - aState_x_SP[2])) + (mQ[7, 3] * (aMPC_x_traj[4, 3] - aState_x_SP[3])) + (mQ[7, 4] * (aMPC_x_traj[4, 4] - aState_x_SP[4])) + (mQ[7, 5] * (aMPC_x_traj[4, 5] - aState_x_SP[5])) + (mQ[7, 6] * (aMPC_x_traj[4, 6] - aState_x_SP[6])) + (mQ[7, 7] * (aMPC_x_traj[4, 7] - aState_x_SP[7])) + (mQ[7, 8] * (aMPC_x_traj[4, 8] - aState_x_SP[8]));
aMPC_lambda[4, 8] := (mA[1, 8] * aMPC_lambda[5, 1]) + (mA[2, 8] * aMPC_lambda[5, 2]) + (mA[3, 8] * aMPC_lambda[5, 3]) + (mA[4, 8] * aMPC_lambda[5, 4]) + (mA[5, 8] * aMPC_lambda[5, 5]) + (mA[6, 8] * aMPC_lambda[5, 6]) + (mA[7, 8] * aMPC_lambda[5, 7]) + (mA[8, 8] * aMPC_lambda[5, 8]) + (mQ[8, 1] * (aMPC_x_traj[4, 1] - aState_x_SP[1])) + (mQ[8, 2] * (aMPC_x_traj[4, 2] - aState_x_SP[2])) + (mQ[8, 3] * (aMPC_x_traj[4, 3] - aState_x_SP[3])) + (mQ[8, 4] * (aMPC_x_traj[4, 4] - aState_x_SP[4])) + (mQ[8, 5] * (aMPC_x_traj[4, 5] - aState_x_SP[5])) + (mQ[8, 6] * (aMPC_x_traj[4, 6] - aState_x_SP[6])) + (mQ[8, 7] * (aMPC_x_traj[4, 7] - aState_x_SP[7])) + (mQ[8, 8] * (aMPC_x_traj[4, 8] - aState_x_SP[8]));

(* --- BACKWARD ADJOINT STEP k=3 FROM k=4 --- *)
aMPC_lambda[3, 1] := (mA[1, 1] * aMPC_lambda[4, 1]) + (mA[2, 1] * aMPC_lambda[4, 2]) + (mA[3, 1] * aMPC_lambda[4, 3]) + (mA[4, 1] * aMPC_lambda[4, 4]) + (mA[5, 1] * aMPC_lambda[4, 5]) + (mA[6, 1] * aMPC_lambda[4, 6]) + (mA[7, 1] * aMPC_lambda[4, 7]) + (mA[8, 1] * aMPC_lambda[4, 8]) + (mQ[1, 1] * (aMPC_x_traj[3, 1] - aState_x_SP[1])) + (mQ[1, 2] * (aMPC_x_traj[3, 2] - aState_x_SP[2])) + (mQ[1, 3] * (aMPC_x_traj[3, 3] - aState_x_SP[3])) + (mQ[1, 4] * (aMPC_x_traj[3, 4] - aState_x_SP[4])) + (mQ[1, 5] * (aMPC_x_traj[3, 5] - aState_x_SP[5])) + (mQ[1, 6] * (aMPC_x_traj[3, 6] - aState_x_SP[6])) + (mQ[1, 7] * (aMPC_x_traj[3, 7] - aState_x_SP[7])) + (mQ[1, 8] * (aMPC_x_traj[3, 8] - aState_x_SP[8]));
aMPC_lambda[3, 2] := (mA[1, 2] * aMPC_lambda[4, 1]) + (mA[2, 2] * aMPC_lambda[4, 2]) + (mA[3, 2] * aMPC_lambda[4, 3]) + (mA[4, 2] * aMPC_lambda[4, 4]) + (mA[5, 2] * aMPC_lambda[4, 5]) + (mA[6, 2] * aMPC_lambda[4, 6]) + (mA[7, 2] * aMPC_lambda[4, 7]) + (mA[8, 2] * aMPC_lambda[4, 8]) + (mQ[2, 1] * (aMPC_x_traj[3, 1] - aState_x_SP[1])) + (mQ[2, 2] * (aMPC_x_traj[3, 2] - aState_x_SP[2])) + (mQ[2, 3] * (aMPC_x_traj[3, 3] - aState_x_SP[3])) + (mQ[2, 4] * (aMPC_x_traj[3, 4] - aState_x_SP[4])) + (mQ[2, 5] * (aMPC_x_traj[3, 5] - aState_x_SP[5])) + (mQ[2, 6] * (aMPC_x_traj[3, 6] - aState_x_SP[6])) + (mQ[2, 7] * (aMPC_x_traj[3, 7] - aState_x_SP[7])) + (mQ[2, 8] * (aMPC_x_traj[3, 8] - aState_x_SP[8]));
aMPC_lambda[3, 3] := (mA[1, 3] * aMPC_lambda[4, 1]) + (mA[2, 3] * aMPC_lambda[4, 2]) + (mA[3, 3] * aMPC_lambda[4, 3]) + (mA[4, 3] * aMPC_lambda[4, 4]) + (mA[5, 3] * aMPC_lambda[4, 5]) + (mA[6, 3] * aMPC_lambda[4, 6]) + (mA[7, 3] * aMPC_lambda[4, 7]) + (mA[8, 3] * aMPC_lambda[4, 8]) + (mQ[3, 1] * (aMPC_x_traj[3, 1] - aState_x_SP[1])) + (mQ[3, 2] * (aMPC_x_traj[3, 2] - aState_x_SP[2])) + (mQ[3, 3] * (aMPC_x_traj[3, 3] - aState_x_SP[3])) + (mQ[3, 4] * (aMPC_x_traj[3, 4] - aState_x_SP[4])) + (mQ[3, 5] * (aMPC_x_traj[3, 5] - aState_x_SP[5])) + (mQ[3, 6] * (aMPC_x_traj[3, 6] - aState_x_SP[6])) + (mQ[3, 7] * (aMPC_x_traj[3, 7] - aState_x_SP[7])) + (mQ[3, 8] * (aMPC_x_traj[3, 8] - aState_x_SP[8]));
aMPC_lambda[3, 4] := (mA[1, 4] * aMPC_lambda[4, 1]) + (mA[2, 4] * aMPC_lambda[4, 2]) + (mA[3, 4] * aMPC_lambda[4, 3]) + (mA[4, 4] * aMPC_lambda[4, 4]) + (mA[5, 4] * aMPC_lambda[4, 5]) + (mA[6, 4] * aMPC_lambda[4, 6]) + (mA[7, 4] * aMPC_lambda[4, 7]) + (mA[8, 4] * aMPC_lambda[4, 8]) + (mQ[4, 1] * (aMPC_x_traj[3, 1] - aState_x_SP[1])) + (mQ[4, 2] * (aMPC_x_traj[3, 2] - aState_x_SP[2])) + (mQ[4, 3] * (aMPC_x_traj[3, 3] - aState_x_SP[3])) + (mQ[4, 4] * (aMPC_x_traj[3, 4] - aState_x_SP[4])) + (mQ[4, 5] * (aMPC_x_traj[3, 5] - aState_x_SP[5])) + (mQ[4, 6] * (aMPC_x_traj[3, 6] - aState_x_SP[6])) + (mQ[4, 7] * (aMPC_x_traj[3, 7] - aState_x_SP[7])) + (mQ[4, 8] * (aMPC_x_traj[3, 8] - aState_x_SP[8]));
aMPC_lambda[3, 5] := (mA[1, 5] * aMPC_lambda[4, 1]) + (mA[2, 5] * aMPC_lambda[4, 2]) + (mA[3, 5] * aMPC_lambda[4, 3]) + (mA[4, 5] * aMPC_lambda[4, 4]) + (mA[5, 5] * aMPC_lambda[4, 5]) + (mA[6, 5] * aMPC_lambda[4, 6]) + (mA[7, 5] * aMPC_lambda[4, 7]) + (mA[8, 5] * aMPC_lambda[4, 8]) + (mQ[5, 1] * (aMPC_x_traj[3, 1] - aState_x_SP[1])) + (mQ[5, 2] * (aMPC_x_traj[3, 2] - aState_x_SP[2])) + (mQ[5, 3] * (aMPC_x_traj[3, 3] - aState_x_SP[3])) + (mQ[5, 4] * (aMPC_x_traj[3, 4] - aState_x_SP[4])) + (mQ[5, 5] * (aMPC_x_traj[3, 5] - aState_x_SP[5])) + (mQ[5, 6] * (aMPC_x_traj[3, 6] - aState_x_SP[6])) + (mQ[5, 7] * (aMPC_x_traj[3, 7] - aState_x_SP[7])) + (mQ[5, 8] * (aMPC_x_traj[3, 8] - aState_x_SP[8]));
aMPC_lambda[3, 6] := (mA[1, 6] * aMPC_lambda[4, 1]) + (mA[2, 6] * aMPC_lambda[4, 2]) + (mA[3, 6] * aMPC_lambda[4, 3]) + (mA[4, 6] * aMPC_lambda[4, 4]) + (mA[5, 6] * aMPC_lambda[4, 5]) + (mA[6, 6] * aMPC_lambda[4, 6]) + (mA[7, 6] * aMPC_lambda[4, 7]) + (mA[8, 6] * aMPC_lambda[4, 8]) + (mQ[6, 1] * (aMPC_x_traj[3, 1] - aState_x_SP[1])) + (mQ[6, 2] * (aMPC_x_traj[3, 2] - aState_x_SP[2])) + (mQ[6, 3] * (aMPC_x_traj[3, 3] - aState_x_SP[3])) + (mQ[6, 4] * (aMPC_x_traj[3, 4] - aState_x_SP[4])) + (mQ[6, 5] * (aMPC_x_traj[3, 5] - aState_x_SP[5])) + (mQ[6, 6] * (aMPC_x_traj[3, 6] - aState_x_SP[6])) + (mQ[6, 7] * (aMPC_x_traj[3, 7] - aState_x_SP[7])) + (mQ[6, 8] * (aMPC_x_traj[3, 8] - aState_x_SP[8]));
aMPC_lambda[3, 7] := (mA[1, 7] * aMPC_lambda[4, 1]) + (mA[2, 7] * aMPC_lambda[4, 2]) + (mA[3, 7] * aMPC_lambda[4, 3]) + (mA[4, 7] * aMPC_lambda[4, 4]) + (mA[5, 7] * aMPC_lambda[4, 5]) + (mA[6, 7] * aMPC_lambda[4, 6]) + (mA[7, 7] * aMPC_lambda[4, 7]) + (mA[8, 7] * aMPC_lambda[4, 8]) + (mQ[7, 1] * (aMPC_x_traj[3, 1] - aState_x_SP[1])) + (mQ[7, 2] * (aMPC_x_traj[3, 2] - aState_x_SP[2])) + (mQ[7, 3] * (aMPC_x_traj[3, 3] - aState_x_SP[3])) + (mQ[7, 4] * (aMPC_x_traj[3, 4] - aState_x_SP[4])) + (mQ[7, 5] * (aMPC_x_traj[3, 5] - aState_x_SP[5])) + (mQ[7, 6] * (aMPC_x_traj[3, 6] - aState_x_SP[6])) + (mQ[7, 7] * (aMPC_x_traj[3, 7] - aState_x_SP[7])) + (mQ[7, 8] * (aMPC_x_traj[3, 8] - aState_x_SP[8]));
aMPC_lambda[3, 8] := (mA[1, 8] * aMPC_lambda[4, 1]) + (mA[2, 8] * aMPC_lambda[4, 2]) + (mA[3, 8] * aMPC_lambda[4, 3]) + (mA[4, 8] * aMPC_lambda[4, 4]) + (mA[5, 8] * aMPC_lambda[4, 5]) + (mA[6, 8] * aMPC_lambda[4, 6]) + (mA[7, 8] * aMPC_lambda[4, 7]) + (mA[8, 8] * aMPC_lambda[4, 8]) + (mQ[8, 1] * (aMPC_x_traj[3, 1] - aState_x_SP[1])) + (mQ[8, 2] * (aMPC_x_traj[3, 2] - aState_x_SP[2])) + (mQ[8, 3] * (aMPC_x_traj[3, 3] - aState_x_SP[3])) + (mQ[8, 4] * (aMPC_x_traj[3, 4] - aState_x_SP[4])) + (mQ[8, 5] * (aMPC_x_traj[3, 5] - aState_x_SP[5])) + (mQ[8, 6] * (aMPC_x_traj[3, 6] - aState_x_SP[6])) + (mQ[8, 7] * (aMPC_x_traj[3, 7] - aState_x_SP[7])) + (mQ[8, 8] * (aMPC_x_traj[3, 8] - aState_x_SP[8]));

(* --- BACKWARD ADJOINT STEP k=2 FROM k=3 --- *)
aMPC_lambda[2, 1] := (mA[1, 1] * aMPC_lambda[3, 1]) + (mA[2, 1] * aMPC_lambda[3, 2]) + (mA[3, 1] * aMPC_lambda[3, 3]) + (mA[4, 1] * aMPC_lambda[3, 4]) + (mA[5, 1] * aMPC_lambda[3, 5]) + (mA[6, 1] * aMPC_lambda[3, 6]) + (mA[7, 1] * aMPC_lambda[3, 7]) + (mA[8, 1] * aMPC_lambda[3, 8]) + (mQ[1, 1] * (aMPC_x_traj[2, 1] - aState_x_SP[1])) + (mQ[1, 2] * (aMPC_x_traj[2, 2] - aState_x_SP[2])) + (mQ[1, 3] * (aMPC_x_traj[2, 3] - aState_x_SP[3])) + (mQ[1, 4] * (aMPC_x_traj[2, 4] - aState_x_SP[4])) + (mQ[1, 5] * (aMPC_x_traj[2, 5] - aState_x_SP[5])) + (mQ[1, 6] * (aMPC_x_traj[2, 6] - aState_x_SP[6])) + (mQ[1, 7] * (aMPC_x_traj[2, 7] - aState_x_SP[7])) + (mQ[1, 8] * (aMPC_x_traj[2, 8] - aState_x_SP[8]));
aMPC_lambda[2, 2] := (mA[1, 2] * aMPC_lambda[3, 1]) + (mA[2, 2] * aMPC_lambda[3, 2]) + (mA[3, 2] * aMPC_lambda[3, 3]) + (mA[4, 2] * aMPC_lambda[3, 4]) + (mA[5, 2] * aMPC_lambda[3, 5]) + (mA[6, 2] * aMPC_lambda[3, 6]) + (mA[7, 2] * aMPC_lambda[3, 7]) + (mA[8, 2] * aMPC_lambda[3, 8]) + (mQ[2, 1] * (aMPC_x_traj[2, 1] - aState_x_SP[1])) + (mQ[2, 2] * (aMPC_x_traj[2, 2] - aState_x_SP[2])) + (mQ[2, 3] * (aMPC_x_traj[2, 3] - aState_x_SP[3])) + (mQ[2, 4] * (aMPC_x_traj[2, 4] - aState_x_SP[4])) + (mQ[2, 5] * (aMPC_x_traj[2, 5] - aState_x_SP[5])) + (mQ[2, 6] * (aMPC_x_traj[2, 6] - aState_x_SP[6])) + (mQ[2, 7] * (aMPC_x_traj[2, 7] - aState_x_SP[7])) + (mQ[2, 8] * (aMPC_x_traj[2, 8] - aState_x_SP[8]));
aMPC_lambda[2, 3] := (mA[1, 3] * aMPC_lambda[3, 1]) + (mA[2, 3] * aMPC_lambda[3, 2]) + (mA[3, 3] * aMPC_lambda[3, 3]) + (mA[4, 3] * aMPC_lambda[3, 4]) + (mA[5, 3] * aMPC_lambda[3, 5]) + (mA[6, 3] * aMPC_lambda[3, 6]) + (mA[7, 3] * aMPC_lambda[3, 7]) + (mA[8, 3] * aMPC_lambda[3, 8]) + (mQ[3, 1] * (aMPC_x_traj[2, 1] - aState_x_SP[1])) + (mQ[3, 2] * (aMPC_x_traj[2, 2] - aState_x_SP[2])) + (mQ[3, 3] * (aMPC_x_traj[2, 3] - aState_x_SP[3])) + (mQ[3, 4] * (aMPC_x_traj[2, 4] - aState_x_SP[4])) + (mQ[3, 5] * (aMPC_x_traj[2, 5] - aState_x_SP[5])) + (mQ[3, 6] * (aMPC_x_traj[2, 6] - aState_x_SP[6])) + (mQ[3, 7] * (aMPC_x_traj[2, 7] - aState_x_SP[7])) + (mQ[3, 8] * (aMPC_x_traj[2, 8] - aState_x_SP[8]));
aMPC_lambda[2, 4] := (mA[1, 4] * aMPC_lambda[3, 1]) + (mA[2, 4] * aMPC_lambda[3, 2]) + (mA[3, 4] * aMPC_lambda[3, 3]) + (mA[4, 4] * aMPC_lambda[3, 4]) + (mA[5, 4] * aMPC_lambda[3, 5]) + (mA[6, 4] * aMPC_lambda[3, 6]) + (mA[7, 4] * aMPC_lambda[3, 7]) + (mA[8, 4] * aMPC_lambda[3, 8]) + (mQ[4, 1] * (aMPC_x_traj[2, 1] - aState_x_SP[1])) + (mQ[4, 2] * (aMPC_x_traj[2, 2] - aState_x_SP[2])) + (mQ[4, 3] * (aMPC_x_traj[2, 3] - aState_x_SP[3])) + (mQ[4, 4] * (aMPC_x_traj[2, 4] - aState_x_SP[4])) + (mQ[4, 5] * (aMPC_x_traj[2, 5] - aState_x_SP[5])) + (mQ[4, 6] * (aMPC_x_traj[2, 6] - aState_x_SP[6])) + (mQ[4, 7] * (aMPC_x_traj[2, 7] - aState_x_SP[7])) + (mQ[4, 8] * (aMPC_x_traj[2, 8] - aState_x_SP[8]));
aMPC_lambda[2, 5] := (mA[1, 5] * aMPC_lambda[3, 1]) + (mA[2, 5] * aMPC_lambda[3, 2]) + (mA[3, 5] * aMPC_lambda[3, 3]) + (mA[4, 5] * aMPC_lambda[3, 4]) + (mA[5, 5] * aMPC_lambda[3, 5]) + (mA[6, 5] * aMPC_lambda[3, 6]) + (mA[7, 5] * aMPC_lambda[3, 7]) + (mA[8, 5] * aMPC_lambda[3, 8]) + (mQ[5, 1] * (aMPC_x_traj[2, 1] - aState_x_SP[1])) + (mQ[5, 2] * (aMPC_x_traj[2, 2] - aState_x_SP[2])) + (mQ[5, 3] * (aMPC_x_traj[2, 3] - aState_x_SP[3])) + (mQ[5, 4] * (aMPC_x_traj[2, 4] - aState_x_SP[4])) + (mQ[5, 5] * (aMPC_x_traj[2, 5] - aState_x_SP[5])) + (mQ[5, 6] * (aMPC_x_traj[2, 6] - aState_x_SP[6])) + (mQ[5, 7] * (aMPC_x_traj[2, 7] - aState_x_SP[7])) + (mQ[5, 8] * (aMPC_x_traj[2, 8] - aState_x_SP[8]));
aMPC_lambda[2, 6] := (mA[1, 6] * aMPC_lambda[3, 1]) + (mA[2, 6] * aMPC_lambda[3, 2]) + (mA[3, 6] * aMPC_lambda[3, 3]) + (mA[4, 6] * aMPC_lambda[3, 4]) + (mA[5, 6] * aMPC_lambda[3, 5]) + (mA[6, 6] * aMPC_lambda[3, 6]) + (mA[7, 6] * aMPC_lambda[3, 7]) + (mA[8, 6] * aMPC_lambda[3, 8]) + (mQ[6, 1] * (aMPC_x_traj[2, 1] - aState_x_SP[1])) + (mQ[6, 2] * (aMPC_x_traj[2, 2] - aState_x_SP[2])) + (mQ[6, 3] * (aMPC_x_traj[2, 3] - aState_x_SP[3])) + (mQ[6, 4] * (aMPC_x_traj[2, 4] - aState_x_SP[4])) + (mQ[6, 5] * (aMPC_x_traj[2, 5] - aState_x_SP[5])) + (mQ[6, 6] * (aMPC_x_traj[2, 6] - aState_x_SP[6])) + (mQ[6, 7] * (aMPC_x_traj[2, 7] - aState_x_SP[7])) + (mQ[6, 8] * (aMPC_x_traj[2, 8] - aState_x_SP[8]));
aMPC_lambda[2, 7] := (mA[1, 7] * aMPC_lambda[3, 1]) + (mA[2, 7] * aMPC_lambda[3, 2]) + (mA[3, 7] * aMPC_lambda[3, 3]) + (mA[4, 7] * aMPC_lambda[3, 4]) + (mA[5, 7] * aMPC_lambda[3, 5]) + (mA[6, 7] * aMPC_lambda[3, 6]) + (mA[7, 7] * aMPC_lambda[3, 7]) + (mA[8, 7] * aMPC_lambda[3, 8]) + (mQ[7, 1] * (aMPC_x_traj[2, 1] - aState_x_SP[1])) + (mQ[7, 2] * (aMPC_x_traj[2, 2] - aState_x_SP[2])) + (mQ[7, 3] * (aMPC_x_traj[2, 3] - aState_x_SP[3])) + (mQ[7, 4] * (aMPC_x_traj[2, 4] - aState_x_SP[4])) + (mQ[7, 5] * (aMPC_x_traj[2, 5] - aState_x_SP[5])) + (mQ[7, 6] * (aMPC_x_traj[2, 6] - aState_x_SP[6])) + (mQ[7, 7] * (aMPC_x_traj[2, 7] - aState_x_SP[7])) + (mQ[7, 8] * (aMPC_x_traj[2, 8] - aState_x_SP[8]));
aMPC_lambda[2, 8] := (mA[1, 8] * aMPC_lambda[3, 1]) + (mA[2, 8] * aMPC_lambda[3, 2]) + (mA[3, 8] * aMPC_lambda[3, 3]) + (mA[4, 8] * aMPC_lambda[3, 4]) + (mA[5, 8] * aMPC_lambda[3, 5]) + (mA[6, 8] * aMPC_lambda[3, 6]) + (mA[7, 8] * aMPC_lambda[3, 7]) + (mA[8, 8] * aMPC_lambda[3, 8]) + (mQ[8, 1] * (aMPC_x_traj[2, 1] - aState_x_SP[1])) + (mQ[8, 2] * (aMPC_x_traj[2, 2] - aState_x_SP[2])) + (mQ[8, 3] * (aMPC_x_traj[2, 3] - aState_x_SP[3])) + (mQ[8, 4] * (aMPC_x_traj[2, 4] - aState_x_SP[4])) + (mQ[8, 5] * (aMPC_x_traj[2, 5] - aState_x_SP[5])) + (mQ[8, 6] * (aMPC_x_traj[2, 6] - aState_x_SP[6])) + (mQ[8, 7] * (aMPC_x_traj[2, 7] - aState_x_SP[7])) + (mQ[8, 8] * (aMPC_x_traj[2, 8] - aState_x_SP[8]));

(* --- BACKWARD ADJOINT STEP k=1 FROM k=2 --- *)
aMPC_lambda[1, 1] := (mA[1, 1] * aMPC_lambda[2, 1]) + (mA[2, 1] * aMPC_lambda[2, 2]) + (mA[3, 1] * aMPC_lambda[2, 3]) + (mA[4, 1] * aMPC_lambda[2, 4]) + (mA[5, 1] * aMPC_lambda[2, 5]) + (mA[6, 1] * aMPC_lambda[2, 6]) + (mA[7, 1] * aMPC_lambda[2, 7]) + (mA[8, 1] * aMPC_lambda[2, 8]) + (mQ[1, 1] * (aMPC_x_traj[1, 1] - aState_x_SP[1])) + (mQ[1, 2] * (aMPC_x_traj[1, 2] - aState_x_SP[2])) + (mQ[1, 3] * (aMPC_x_traj[1, 3] - aState_x_SP[3])) + (mQ[1, 4] * (aMPC_x_traj[1, 4] - aState_x_SP[4])) + (mQ[1, 5] * (aMPC_x_traj[1, 5] - aState_x_SP[5])) + (mQ[1, 6] * (aMPC_x_traj[1, 6] - aState_x_SP[6])) + (mQ[1, 7] * (aMPC_x_traj[1, 7] - aState_x_SP[7])) + (mQ[1, 8] * (aMPC_x_traj[1, 8] - aState_x_SP[8]));
aMPC_lambda[1, 2] := (mA[1, 2] * aMPC_lambda[2, 1]) + (mA[2, 2] * aMPC_lambda[2, 2]) + (mA[3, 2] * aMPC_lambda[2, 3]) + (mA[4, 2] * aMPC_lambda[2, 4]) + (mA[5, 2] * aMPC_lambda[2, 5]) + (mA[6, 2] * aMPC_lambda[2, 6]) + (mA[7, 2] * aMPC_lambda[2, 7]) + (mA[8, 2] * aMPC_lambda[2, 8]) + (mQ[2, 1] * (aMPC_x_traj[1, 1] - aState_x_SP[1])) + (mQ[2, 2] * (aMPC_x_traj[1, 2] - aState_x_SP[2])) + (mQ[2, 3] * (aMPC_x_traj[1, 3] - aState_x_SP[3])) + (mQ[2, 4] * (aMPC_x_traj[1, 4] - aState_x_SP[4])) + (mQ[2, 5] * (aMPC_x_traj[1, 5] - aState_x_SP[5])) + (mQ[2, 6] * (aMPC_x_traj[1, 6] - aState_x_SP[6])) + (mQ[2, 7] * (aMPC_x_traj[1, 7] - aState_x_SP[7])) + (mQ[2, 8] * (aMPC_x_traj[1, 8] - aState_x_SP[8]));
aMPC_lambda[1, 3] := (mA[1, 3] * aMPC_lambda[2, 1]) + (mA[2, 3] * aMPC_lambda[2, 2]) + (mA[3, 3] * aMPC_lambda[2, 3]) + (mA[4, 3] * aMPC_lambda[2, 4]) + (mA[5, 3] * aMPC_lambda[2, 5]) + (mA[6, 3] * aMPC_lambda[2, 6]) + (mA[7, 3] * aMPC_lambda[2, 7]) + (mA[8, 3] * aMPC_lambda[2, 8]) + (mQ[3, 1] * (aMPC_x_traj[1, 1] - aState_x_SP[1])) + (mQ[3, 2] * (aMPC_x_traj[1, 2] - aState_x_SP[2])) + (mQ[3, 3] * (aMPC_x_traj[1, 3] - aState_x_SP[3])) + (mQ[3, 4] * (aMPC_x_traj[1, 4] - aState_x_SP[4])) + (mQ[3, 5] * (aMPC_x_traj[1, 5] - aState_x_SP[5])) + (mQ[3, 6] * (aMPC_x_traj[1, 6] - aState_x_SP[6])) + (mQ[3, 7] * (aMPC_x_traj[1, 7] - aState_x_SP[7])) + (mQ[3, 8] * (aMPC_x_traj[1, 8] - aState_x_SP[8]));
aMPC_lambda[1, 4] := (mA[1, 4] * aMPC_lambda[2, 1]) + (mA[2, 4] * aMPC_lambda[2, 2]) + (mA[3, 4] * aMPC_lambda[2, 3]) + (mA[4, 4] * aMPC_lambda[2, 4]) + (mA[5, 4] * aMPC_lambda[2, 5]) + (mA[6, 4] * aMPC_lambda[2, 6]) + (mA[7, 4] * aMPC_lambda[2, 7]) + (mA[8, 4] * aMPC_lambda[2, 8]) + (mQ[4, 1] * (aMPC_x_traj[1, 1] - aState_x_SP[1])) + (mQ[4, 2] * (aMPC_x_traj[1, 2] - aState_x_SP[2])) + (mQ[4, 3] * (aMPC_x_traj[1, 3] - aState_x_SP[3])) + (mQ[4, 4] * (aMPC_x_traj[1, 4] - aState_x_SP[4])) + (mQ[4, 5] * (aMPC_x_traj[1, 5] - aState_x_SP[5])) + (mQ[4, 6] * (aMPC_x_traj[1, 6] - aState_x_SP[6])) + (mQ[4, 7] * (aMPC_x_traj[1, 7] - aState_x_SP[7])) + (mQ[4, 8] * (aMPC_x_traj[1, 8] - aState_x_SP[8]));
aMPC_lambda[1, 5] := (mA[1, 5] * aMPC_lambda[2, 1]) + (mA[2, 5] * aMPC_lambda[2, 2]) + (mA[3, 5] * aMPC_lambda[2, 3]) + (mA[4, 5] * aMPC_lambda[2, 4]) + (mA[5, 5] * aMPC_lambda[2, 5]) + (mA[6, 5] * aMPC_lambda[2, 6]) + (mA[7, 5] * aMPC_lambda[2, 7]) + (mA[8, 5] * aMPC_lambda[2, 8]) + (mQ[5, 1] * (aMPC_x_traj[1, 1] - aState_x_SP[1])) + (mQ[5, 2] * (aMPC_x_traj[1, 2] - aState_x_SP[2])) + (mQ[5, 3] * (aMPC_x_traj[1, 3] - aState_x_SP[3])) + (mQ[5, 4] * (aMPC_x_traj[1, 4] - aState_x_SP[4])) + (mQ[5, 5] * (aMPC_x_traj[1, 5] - aState_x_SP[5])) + (mQ[5, 6] * (aMPC_x_traj[1, 6] - aState_x_SP[6])) + (mQ[5, 7] * (aMPC_x_traj[1, 7] - aState_x_SP[7])) + (mQ[5, 8] * (aMPC_x_traj[1, 8] - aState_x_SP[8]));
aMPC_lambda[1, 6] := (mA[1, 6] * aMPC_lambda[2, 1]) + (mA[2, 6] * aMPC_lambda[2, 2]) + (mA[3, 6] * aMPC_lambda[2, 3]) + (mA[4, 6] * aMPC_lambda[2, 4]) + (mA[5, 6] * aMPC_lambda[2, 5]) + (mA[6, 6] * aMPC_lambda[2, 6]) + (mA[7, 6] * aMPC_lambda[2, 7]) + (mA[8, 6] * aMPC_lambda[2, 8]) + (mQ[6, 1] * (aMPC_x_traj[1, 1] - aState_x_SP[1])) + (mQ[6, 2] * (aMPC_x_traj[1, 2] - aState_x_SP[2])) + (mQ[6, 3] * (aMPC_x_traj[1, 3] - aState_x_SP[3])) + (mQ[6, 4] * (aMPC_x_traj[1, 4] - aState_x_SP[4])) + (mQ[6, 5] * (aMPC_x_traj[1, 5] - aState_x_SP[5])) + (mQ[6, 6] * (aMPC_x_traj[1, 6] - aState_x_SP[6])) + (mQ[6, 7] * (aMPC_x_traj[1, 7] - aState_x_SP[7])) + (mQ[6, 8] * (aMPC_x_traj[1, 8] - aState_x_SP[8]));
aMPC_lambda[1, 7] := (mA[1, 7] * aMPC_lambda[2, 1]) + (mA[2, 7] * aMPC_lambda[2, 2]) + (mA[3, 7] * aMPC_lambda[2, 3]) + (mA[4, 7] * aMPC_lambda[2, 4]) + (mA[5, 7] * aMPC_lambda[2, 5]) + (mA[6, 7] * aMPC_lambda[2, 6]) + (mA[7, 7] * aMPC_lambda[2, 7]) + (mA[8, 7] * aMPC_lambda[2, 8]) + (mQ[7, 1] * (aMPC_x_traj[1, 1] - aState_x_SP[1])) + (mQ[7, 2] * (aMPC_x_traj[1, 2] - aState_x_SP[2])) + (mQ[7, 3] * (aMPC_x_traj[1, 3] - aState_x_SP[3])) + (mQ[7, 4] * (aMPC_x_traj[1, 4] - aState_x_SP[4])) + (mQ[7, 5] * (aMPC_x_traj[1, 5] - aState_x_SP[5])) + (mQ[7, 6] * (aMPC_x_traj[1, 6] - aState_x_SP[6])) + (mQ[7, 7] * (aMPC_x_traj[1, 7] - aState_x_SP[7])) + (mQ[7, 8] * (aMPC_x_traj[1, 8] - aState_x_SP[8]));
aMPC_lambda[1, 8] := (mA[1, 8] * aMPC_lambda[2, 1]) + (mA[2, 8] * aMPC_lambda[2, 2]) + (mA[3, 8] * aMPC_lambda[2, 3]) + (mA[4, 8] * aMPC_lambda[2, 4]) + (mA[5, 8] * aMPC_lambda[2, 5]) + (mA[6, 8] * aMPC_lambda[2, 6]) + (mA[7, 8] * aMPC_lambda[2, 7]) + (mA[8, 8] * aMPC_lambda[2, 8]) + (mQ[8, 1] * (aMPC_x_traj[1, 1] - aState_x_SP[1])) + (mQ[8, 2] * (aMPC_x_traj[1, 2] - aState_x_SP[2])) + (mQ[8, 3] * (aMPC_x_traj[1, 3] - aState_x_SP[3])) + (mQ[8, 4] * (aMPC_x_traj[1, 4] - aState_x_SP[4])) + (mQ[8, 5] * (aMPC_x_traj[1, 5] - aState_x_SP[5])) + (mQ[8, 6] * (aMPC_x_traj[1, 6] - aState_x_SP[6])) + (mQ[8, 7] * (aMPC_x_traj[1, 7] - aState_x_SP[7])) + (mQ[8, 8] * (aMPC_x_traj[1, 8] - aState_x_SP[8]));

(* --- BACKWARD ADJOINT STEP k=0 FROM k=1 --- *)
aMPC_lambda[0, 1] := (mA[1, 1] * aMPC_lambda[1, 1]) + (mA[2, 1] * aMPC_lambda[1, 2]) + (mA[3, 1] * aMPC_lambda[1, 3]) + (mA[4, 1] * aMPC_lambda[1, 4]) + (mA[5, 1] * aMPC_lambda[1, 5]) + (mA[6, 1] * aMPC_lambda[1, 6]) + (mA[7, 1] * aMPC_lambda[1, 7]) + (mA[8, 1] * aMPC_lambda[1, 8]) + (mQ[1, 1] * (aMPC_x_traj[0, 1] - aState_x_SP[1])) + (mQ[1, 2] * (aMPC_x_traj[0, 2] - aState_x_SP[2])) + (mQ[1, 3] * (aMPC_x_traj[0, 3] - aState_x_SP[3])) + (mQ[1, 4] * (aMPC_x_traj[0, 4] - aState_x_SP[4])) + (mQ[1, 5] * (aMPC_x_traj[0, 5] - aState_x_SP[5])) + (mQ[1, 6] * (aMPC_x_traj[0, 6] - aState_x_SP[6])) + (mQ[1, 7] * (aMPC_x_traj[0, 7] - aState_x_SP[7])) + (mQ[1, 8] * (aMPC_x_traj[0, 8] - aState_x_SP[8]));
aMPC_lambda[0, 2] := (mA[1, 2] * aMPC_lambda[1, 1]) + (mA[2, 2] * aMPC_lambda[1, 2]) + (mA[3, 2] * aMPC_lambda[1, 3]) + (mA[4, 2] * aMPC_lambda[1, 4]) + (mA[5, 2] * aMPC_lambda[1, 5]) + (mA[6, 2] * aMPC_lambda[1, 6]) + (mA[7, 2] * aMPC_lambda[1, 7]) + (mA[8, 2] * aMPC_lambda[1, 8]) + (mQ[2, 1] * (aMPC_x_traj[0, 1] - aState_x_SP[1])) + (mQ[2, 2] * (aMPC_x_traj[0, 2] - aState_x_SP[2])) + (mQ[2, 3] * (aMPC_x_traj[0, 3] - aState_x_SP[3])) + (mQ[2, 4] * (aMPC_x_traj[0, 4] - aState_x_SP[4])) + (mQ[2, 5] * (aMPC_x_traj[0, 5] - aState_x_SP[5])) + (mQ[2, 6] * (aMPC_x_traj[0, 6] - aState_x_SP[6])) + (mQ[2, 7] * (aMPC_x_traj[0, 7] - aState_x_SP[7])) + (mQ[2, 8] * (aMPC_x_traj[0, 8] - aState_x_SP[8]));
aMPC_lambda[0, 3] := (mA[1, 3] * aMPC_lambda[1, 1]) + (mA[2, 3] * aMPC_lambda[1, 2]) + (mA[3, 3] * aMPC_lambda[1, 3]) + (mA[4, 3] * aMPC_lambda[1, 4]) + (mA[5, 3] * aMPC_lambda[1, 5]) + (mA[6, 3] * aMPC_lambda[1, 6]) + (mA[7, 3] * aMPC_lambda[1, 7]) + (mA[8, 3] * aMPC_lambda[1, 8]) + (mQ[3, 1] * (aMPC_x_traj[0, 1] - aState_x_SP[1])) + (mQ[3, 2] * (aMPC_x_traj[0, 2] - aState_x_SP[2])) + (mQ[3, 3] * (aMPC_x_traj[0, 3] - aState_x_SP[3])) + (mQ[3, 4] * (aMPC_x_traj[0, 4] - aState_x_SP[4])) + (mQ[3, 5] * (aMPC_x_traj[0, 5] - aState_x_SP[5])) + (mQ[3, 6] * (aMPC_x_traj[0, 6] - aState_x_SP[6])) + (mQ[3, 7] * (aMPC_x_traj[0, 7] - aState_x_SP[7])) + (mQ[3, 8] * (aMPC_x_traj[0, 8] - aState_x_SP[8]));
aMPC_lambda[0, 4] := (mA[1, 4] * aMPC_lambda[1, 1]) + (mA[2, 4] * aMPC_lambda[1, 2]) + (mA[3, 4] * aMPC_lambda[1, 3]) + (mA[4, 4] * aMPC_lambda[1, 4]) + (mA[5, 4] * aMPC_lambda[1, 5]) + (mA[6, 4] * aMPC_lambda[1, 6]) + (mA[7, 4] * aMPC_lambda[1, 7]) + (mA[8, 4] * aMPC_lambda[1, 8]) + (mQ[4, 1] * (aMPC_x_traj[0, 1] - aState_x_SP[1])) + (mQ[4, 2] * (aMPC_x_traj[0, 2] - aState_x_SP[2])) + (mQ[4, 3] * (aMPC_x_traj[0, 3] - aState_x_SP[3])) + (mQ[4, 4] * (aMPC_x_traj[0, 4] - aState_x_SP[4])) + (mQ[4, 5] * (aMPC_x_traj[0, 5] - aState_x_SP[5])) + (mQ[4, 6] * (aMPC_x_traj[0, 6] - aState_x_SP[6])) + (mQ[4, 7] * (aMPC_x_traj[0, 7] - aState_x_SP[7])) + (mQ[4, 8] * (aMPC_x_traj[0, 8] - aState_x_SP[8]));
aMPC_lambda[0, 5] := (mA[1, 5] * aMPC_lambda[1, 1]) + (mA[2, 5] * aMPC_lambda[1, 2]) + (mA[3, 5] * aMPC_lambda[1, 3]) + (mA[4, 5] * aMPC_lambda[1, 4]) + (mA[5, 5] * aMPC_lambda[1, 5]) + (mA[6, 5] * aMPC_lambda[1, 6]) + (mA[7, 5] * aMPC_lambda[1, 7]) + (mA[8, 5] * aMPC_lambda[1, 8]) + (mQ[5, 1] * (aMPC_x_traj[0, 1] - aState_x_SP[1])) + (mQ[5, 2] * (aMPC_x_traj[0, 2] - aState_x_SP[2])) + (mQ[5, 3] * (aMPC_x_traj[0, 3] - aState_x_SP[3])) + (mQ[5, 4] * (aMPC_x_traj[0, 4] - aState_x_SP[4])) + (mQ[5, 5] * (aMPC_x_traj[0, 5] - aState_x_SP[5])) + (mQ[5, 6] * (aMPC_x_traj[0, 6] - aState_x_SP[6])) + (mQ[5, 7] * (aMPC_x_traj[0, 7] - aState_x_SP[7])) + (mQ[5, 8] * (aMPC_x_traj[0, 8] - aState_x_SP[8]));
aMPC_lambda[0, 6] := (mA[1, 6] * aMPC_lambda[1, 1]) + (mA[2, 6] * aMPC_lambda[1, 2]) + (mA[3, 6] * aMPC_lambda[1, 3]) + (mA[4, 6] * aMPC_lambda[1, 4]) + (mA[5, 6] * aMPC_lambda[1, 5]) + (mA[6, 6] * aMPC_lambda[1, 6]) + (mA[7, 6] * aMPC_lambda[1, 7]) + (mA[8, 6] * aMPC_lambda[1, 8]) + (mQ[6, 1] * (aMPC_x_traj[0, 1] - aState_x_SP[1])) + (mQ[6, 2] * (aMPC_x_traj[0, 2] - aState_x_SP[2])) + (mQ[6, 3] * (aMPC_x_traj[0, 3] - aState_x_SP[3])) + (mQ[6, 4] * (aMPC_x_traj[0, 4] - aState_x_SP[4])) + (mQ[6, 5] * (aMPC_x_traj[0, 5] - aState_x_SP[5])) + (mQ[6, 6] * (aMPC_x_traj[0, 6] - aState_x_SP[6])) + (mQ[6, 7] * (aMPC_x_traj[0, 7] - aState_x_SP[7])) + (mQ[6, 8] * (aMPC_x_traj[0, 8] - aState_x_SP[8]));
aMPC_lambda[0, 7] := (mA[1, 7] * aMPC_lambda[1, 1]) + (mA[2, 7] * aMPC_lambda[1, 2]) + (mA[3, 7] * aMPC_lambda[1, 3]) + (mA[4, 7] * aMPC_lambda[1, 4]) + (mA[5, 7] * aMPC_lambda[1, 5]) + (mA[6, 7] * aMPC_lambda[1, 6]) + (mA[7, 7] * aMPC_lambda[1, 7]) + (mA[8, 7] * aMPC_lambda[1, 8]) + (mQ[7, 1] * (aMPC_x_traj[0, 1] - aState_x_SP[1])) + (mQ[7, 2] * (aMPC_x_traj[0, 2] - aState_x_SP[2])) + (mQ[7, 3] * (aMPC_x_traj[0, 3] - aState_x_SP[3])) + (mQ[7, 4] * (aMPC_x_traj[0, 4] - aState_x_SP[4])) + (mQ[7, 5] * (aMPC_x_traj[0, 5] - aState_x_SP[5])) + (mQ[7, 6] * (aMPC_x_traj[0, 6] - aState_x_SP[6])) + (mQ[7, 7] * (aMPC_x_traj[0, 7] - aState_x_SP[7])) + (mQ[7, 8] * (aMPC_x_traj[0, 8] - aState_x_SP[8]));
aMPC_lambda[0, 8] := (mA[1, 8] * aMPC_lambda[1, 1]) + (mA[2, 8] * aMPC_lambda[1, 2]) + (mA[3, 8] * aMPC_lambda[1, 3]) + (mA[4, 8] * aMPC_lambda[1, 4]) + (mA[5, 8] * aMPC_lambda[1, 5]) + (mA[6, 8] * aMPC_lambda[1, 6]) + (mA[7, 8] * aMPC_lambda[1, 7]) + (mA[8, 8] * aMPC_lambda[1, 8]) + (mQ[8, 1] * (aMPC_x_traj[0, 1] - aState_x_SP[1])) + (mQ[8, 2] * (aMPC_x_traj[0, 2] - aState_x_SP[2])) + (mQ[8, 3] * (aMPC_x_traj[0, 3] - aState_x_SP[3])) + (mQ[8, 4] * (aMPC_x_traj[0, 4] - aState_x_SP[4])) + (mQ[8, 5] * (aMPC_x_traj[0, 5] - aState_x_SP[5])) + (mQ[8, 6] * (aMPC_x_traj[0, 6] - aState_x_SP[6])) + (mQ[8, 7] * (aMPC_x_traj[0, 7] - aState_x_SP[7])) + (mQ[8, 8] * (aMPC_x_traj[0, 8] - aState_x_SP[8]));

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 3.4: PROJECTED GRADIENT DESCENT (PGD) EVALUATION FOR OPTIMAL CONTROL INPUTS                  *)
(* ---------------------------------------------------------------------------------------------------- *)
(* --- GRADIENT COMPUTATION AT HORIZON STEP k=0 --- *)
aMPC_grad_u[0, 1] := (mR[1, 1] * (aMPC_u_traj[0, 1] - aControl_u_SP[1])) + (mR[1, 2] * (aMPC_u_traj[0, 2] - aControl_u_SP[2])) + (mR[1, 3] * (aMPC_u_traj[0, 3] - aControl_u_SP[3])) + (mR[1, 4] * (aMPC_u_traj[0, 4] - aControl_u_SP[4])) + (mR[1, 5] * (aMPC_u_traj[0, 5] - aControl_u_SP[5])) + (mB[1, 1] * aMPC_lambda[1, 1]) + (mB[2, 1] * aMPC_lambda[1, 2]) + (mB[3, 1] * aMPC_lambda[1, 3]) + (mB[4, 1] * aMPC_lambda[1, 4]) + (mB[5, 1] * aMPC_lambda[1, 5]) + (mB[6, 1] * aMPC_lambda[1, 6]) + (mB[7, 1] * aMPC_lambda[1, 7]) + (mB[8, 1] * aMPC_lambda[1, 8]);
aMPC_grad_u[0, 2] := (mR[2, 1] * (aMPC_u_traj[0, 1] - aControl_u_SP[1])) + (mR[2, 2] * (aMPC_u_traj[0, 2] - aControl_u_SP[2])) + (mR[2, 3] * (aMPC_u_traj[0, 3] - aControl_u_SP[3])) + (mR[2, 4] * (aMPC_u_traj[0, 4] - aControl_u_SP[4])) + (mR[2, 5] * (aMPC_u_traj[0, 5] - aControl_u_SP[5])) + (mB[1, 2] * aMPC_lambda[1, 1]) + (mB[2, 2] * aMPC_lambda[1, 2]) + (mB[3, 2] * aMPC_lambda[1, 3]) + (mB[4, 2] * aMPC_lambda[1, 4]) + (mB[5, 2] * aMPC_lambda[1, 5]) + (mB[6, 2] * aMPC_lambda[1, 6]) + (mB[7, 2] * aMPC_lambda[1, 7]) + (mB[8, 2] * aMPC_lambda[1, 8]);
aMPC_grad_u[0, 3] := (mR[3, 1] * (aMPC_u_traj[0, 1] - aControl_u_SP[1])) + (mR[3, 2] * (aMPC_u_traj[0, 2] - aControl_u_SP[2])) + (mR[3, 3] * (aMPC_u_traj[0, 3] - aControl_u_SP[3])) + (mR[3, 4] * (aMPC_u_traj[0, 4] - aControl_u_SP[4])) + (mR[3, 5] * (aMPC_u_traj[0, 5] - aControl_u_SP[5])) + (mB[1, 3] * aMPC_lambda[1, 1]) + (mB[2, 3] * aMPC_lambda[1, 2]) + (mB[3, 3] * aMPC_lambda[1, 3]) + (mB[4, 3] * aMPC_lambda[1, 4]) + (mB[5, 3] * aMPC_lambda[1, 5]) + (mB[6, 3] * aMPC_lambda[1, 6]) + (mB[7, 3] * aMPC_lambda[1, 7]) + (mB[8, 3] * aMPC_lambda[1, 8]);
aMPC_grad_u[0, 4] := (mR[4, 1] * (aMPC_u_traj[0, 1] - aControl_u_SP[1])) + (mR[4, 2] * (aMPC_u_traj[0, 2] - aControl_u_SP[2])) + (mR[4, 3] * (aMPC_u_traj[0, 3] - aControl_u_SP[3])) + (mR[4, 4] * (aMPC_u_traj[0, 4] - aControl_u_SP[4])) + (mR[4, 5] * (aMPC_u_traj[0, 5] - aControl_u_SP[5])) + (mB[1, 4] * aMPC_lambda[1, 1]) + (mB[2, 4] * aMPC_lambda[1, 2]) + (mB[3, 4] * aMPC_lambda[1, 3]) + (mB[4, 4] * aMPC_lambda[1, 4]) + (mB[5, 4] * aMPC_lambda[1, 5]) + (mB[6, 4] * aMPC_lambda[1, 6]) + (mB[7, 4] * aMPC_lambda[1, 7]) + (mB[8, 4] * aMPC_lambda[1, 8]);
aMPC_grad_u[0, 5] := (mR[5, 1] * (aMPC_u_traj[0, 1] - aControl_u_SP[1])) + (mR[5, 2] * (aMPC_u_traj[0, 2] - aControl_u_SP[2])) + (mR[5, 3] * (aMPC_u_traj[0, 3] - aControl_u_SP[3])) + (mR[5, 4] * (aMPC_u_traj[0, 4] - aControl_u_SP[4])) + (mR[5, 5] * (aMPC_u_traj[0, 5] - aControl_u_SP[5])) + (mB[1, 5] * aMPC_lambda[1, 1]) + (mB[2, 5] * aMPC_lambda[1, 2]) + (mB[3, 5] * aMPC_lambda[1, 3]) + (mB[4, 5] * aMPC_lambda[1, 4]) + (mB[5, 5] * aMPC_lambda[1, 5]) + (mB[6, 5] * aMPC_lambda[1, 6]) + (mB[7, 5] * aMPC_lambda[1, 7]) + (mB[8, 5] * aMPC_lambda[1, 8]);

(* --- GRADIENT COMPUTATION AT HORIZON STEP k=1 --- *)
aMPC_grad_u[1, 1] := (mR[1, 1] * (aMPC_u_traj[1, 1] - aControl_u_SP[1])) + (mR[1, 2] * (aMPC_u_traj[1, 2] - aControl_u_SP[2])) + (mR[1, 3] * (aMPC_u_traj[1, 3] - aControl_u_SP[3])) + (mR[1, 4] * (aMPC_u_traj[1, 4] - aControl_u_SP[4])) + (mR[1, 5] * (aMPC_u_traj[1, 5] - aControl_u_SP[5])) + (mB[1, 1] * aMPC_lambda[2, 1]) + (mB[2, 1] * aMPC_lambda[2, 2]) + (mB[3, 1] * aMPC_lambda[2, 3]) + (mB[4, 1] * aMPC_lambda[2, 4]) + (mB[5, 1] * aMPC_lambda[2, 5]) + (mB[6, 1] * aMPC_lambda[2, 6]) + (mB[7, 1] * aMPC_lambda[2, 7]) + (mB[8, 1] * aMPC_lambda[2, 8]);
aMPC_grad_u[1, 2] := (mR[2, 1] * (aMPC_u_traj[1, 1] - aControl_u_SP[1])) + (mR[2, 2] * (aMPC_u_traj[1, 2] - aControl_u_SP[2])) + (mR[2, 3] * (aMPC_u_traj[1, 3] - aControl_u_SP[3])) + (mR[2, 4] * (aMPC_u_traj[1, 4] - aControl_u_SP[4])) + (mR[2, 5] * (aMPC_u_traj[1, 5] - aControl_u_SP[5])) + (mB[1, 2] * aMPC_lambda[2, 1]) + (mB[2, 2] * aMPC_lambda[2, 2]) + (mB[3, 2] * aMPC_lambda[2, 3]) + (mB[4, 2] * aMPC_lambda[2, 4]) + (mB[5, 2] * aMPC_lambda[2, 5]) + (mB[6, 2] * aMPC_lambda[2, 6]) + (mB[7, 2] * aMPC_lambda[2, 7]) + (mB[8, 2] * aMPC_lambda[2, 8]);
aMPC_grad_u[1, 3] := (mR[3, 1] * (aMPC_u_traj[1, 1] - aControl_u_SP[1])) + (mR[3, 2] * (aMPC_u_traj[1, 2] - aControl_u_SP[2])) + (mR[3, 3] * (aMPC_u_traj[1, 3] - aControl_u_SP[3])) + (mR[3, 4] * (aMPC_u_traj[1, 4] - aControl_u_SP[4])) + (mR[3, 5] * (aMPC_u_traj[1, 5] - aControl_u_SP[5])) + (mB[1, 3] * aMPC_lambda[2, 1]) + (mB[2, 3] * aMPC_lambda[2, 2]) + (mB[3, 3] * aMPC_lambda[2, 3]) + (mB[4, 3] * aMPC_lambda[2, 4]) + (mB[5, 3] * aMPC_lambda[2, 5]) + (mB[6, 3] * aMPC_lambda[2, 6]) + (mB[7, 3] * aMPC_lambda[2, 7]) + (mB[8, 3] * aMPC_lambda[2, 8]);
aMPC_grad_u[1, 4] := (mR[4, 1] * (aMPC_u_traj[1, 1] - aControl_u_SP[1])) + (mR[4, 2] * (aMPC_u_traj[1, 2] - aControl_u_SP[2])) + (mR[4, 3] * (aMPC_u_traj[1, 3] - aControl_u_SP[3])) + (mR[4, 4] * (aMPC_u_traj[1, 4] - aControl_u_SP[4])) + (mR[4, 5] * (aMPC_u_traj[1, 5] - aControl_u_SP[5])) + (mB[1, 4] * aMPC_lambda[2, 1]) + (mB[2, 4] * aMPC_lambda[2, 2]) + (mB[3, 4] * aMPC_lambda[2, 3]) + (mB[4, 4] * aMPC_lambda[2, 4]) + (mB[5, 4] * aMPC_lambda[2, 5]) + (mB[6, 4] * aMPC_lambda[2, 6]) + (mB[7, 4] * aMPC_lambda[2, 7]) + (mB[8, 4] * aMPC_lambda[2, 8]);
aMPC_grad_u[1, 5] := (mR[5, 1] * (aMPC_u_traj[1, 1] - aControl_u_SP[1])) + (mR[5, 2] * (aMPC_u_traj[1, 2] - aControl_u_SP[2])) + (mR[5, 3] * (aMPC_u_traj[1, 3] - aControl_u_SP[3])) + (mR[5, 4] * (aMPC_u_traj[1, 4] - aControl_u_SP[4])) + (mR[5, 5] * (aMPC_u_traj[1, 5] - aControl_u_SP[5])) + (mB[1, 5] * aMPC_lambda[2, 1]) + (mB[2, 5] * aMPC_lambda[2, 2]) + (mB[3, 5] * aMPC_lambda[2, 3]) + (mB[4, 5] * aMPC_lambda[2, 4]) + (mB[5, 5] * aMPC_lambda[2, 5]) + (mB[6, 5] * aMPC_lambda[2, 6]) + (mB[7, 5] * aMPC_lambda[2, 7]) + (mB[8, 5] * aMPC_lambda[2, 8]);

(* --- GRADIENT COMPUTATION AT HORIZON STEP k=2 --- *)
aMPC_grad_u[2, 1] := (mR[1, 1] * (aMPC_u_traj[2, 1] - aControl_u_SP[1])) + (mR[1, 2] * (aMPC_u_traj[2, 2] - aControl_u_SP[2])) + (mR[1, 3] * (aMPC_u_traj[2, 3] - aControl_u_SP[3])) + (mR[1, 4] * (aMPC_u_traj[2, 4] - aControl_u_SP[4])) + (mR[1, 5] * (aMPC_u_traj[2, 5] - aControl_u_SP[5])) + (mB[1, 1] * aMPC_lambda[3, 1]) + (mB[2, 1] * aMPC_lambda[3, 2]) + (mB[3, 1] * aMPC_lambda[3, 3]) + (mB[4, 1] * aMPC_lambda[3, 4]) + (mB[5, 1] * aMPC_lambda[3, 5]) + (mB[6, 1] * aMPC_lambda[3, 6]) + (mB[7, 1] * aMPC_lambda[3, 7]) + (mB[8, 1] * aMPC_lambda[3, 8]);
aMPC_grad_u[2, 2] := (mR[2, 1] * (aMPC_u_traj[2, 1] - aControl_u_SP[1])) + (mR[2, 2] * (aMPC_u_traj[2, 2] - aControl_u_SP[2])) + (mR[2, 3] * (aMPC_u_traj[2, 3] - aControl_u_SP[3])) + (mR[2, 4] * (aMPC_u_traj[2, 4] - aControl_u_SP[4])) + (mR[2, 5] * (aMPC_u_traj[2, 5] - aControl_u_SP[5])) + (mB[1, 2] * aMPC_lambda[3, 1]) + (mB[2, 2] * aMPC_lambda[3, 2]) + (mB[3, 2] * aMPC_lambda[3, 3]) + (mB[4, 2] * aMPC_lambda[3, 4]) + (mB[5, 2] * aMPC_lambda[3, 5]) + (mB[6, 2] * aMPC_lambda[3, 6]) + (mB[7, 2] * aMPC_lambda[3, 7]) + (mB[8, 2] * aMPC_lambda[3, 8]);
aMPC_grad_u[2, 3] := (mR[3, 1] * (aMPC_u_traj[2, 1] - aControl_u_SP[1])) + (mR[3, 2] * (aMPC_u_traj[2, 2] - aControl_u_SP[2])) + (mR[3, 3] * (aMPC_u_traj[2, 3] - aControl_u_SP[3])) + (mR[3, 4] * (aMPC_u_traj[2, 4] - aControl_u_SP[4])) + (mR[3, 5] * (aMPC_u_traj[2, 5] - aControl_u_SP[5])) + (mB[1, 3] * aMPC_lambda[3, 1]) + (mB[2, 3] * aMPC_lambda[3, 2]) + (mB[3, 3] * aMPC_lambda[3, 3]) + (mB[4, 3] * aMPC_lambda[3, 4]) + (mB[5, 3] * aMPC_lambda[3, 5]) + (mB[6, 3] * aMPC_lambda[3, 6]) + (mB[7, 3] * aMPC_lambda[3, 7]) + (mB[8, 3] * aMPC_lambda[3, 8]);
aMPC_grad_u[2, 4] := (mR[4, 1] * (aMPC_u_traj[2, 1] - aControl_u_SP[1])) + (mR[4, 2] * (aMPC_u_traj[2, 2] - aControl_u_SP[2])) + (mR[4, 3] * (aMPC_u_traj[2, 3] - aControl_u_SP[3])) + (mR[4, 4] * (aMPC_u_traj[2, 4] - aControl_u_SP[4])) + (mR[4, 5] * (aMPC_u_traj[2, 5] - aControl_u_SP[5])) + (mB[1, 4] * aMPC_lambda[3, 1]) + (mB[2, 4] * aMPC_lambda[3, 2]) + (mB[3, 4] * aMPC_lambda[3, 3]) + (mB[4, 4] * aMPC_lambda[3, 4]) + (mB[5, 4] * aMPC_lambda[3, 5]) + (mB[6, 4] * aMPC_lambda[3, 6]) + (mB[7, 4] * aMPC_lambda[3, 7]) + (mB[8, 4] * aMPC_lambda[3, 8]);
aMPC_grad_u[2, 5] := (mR[5, 1] * (aMPC_u_traj[2, 1] - aControl_u_SP[1])) + (mR[5, 2] * (aMPC_u_traj[2, 2] - aControl_u_SP[2])) + (mR[5, 3] * (aMPC_u_traj[2, 3] - aControl_u_SP[3])) + (mR[5, 4] * (aMPC_u_traj[2, 4] - aControl_u_SP[4])) + (mR[5, 5] * (aMPC_u_traj[2, 5] - aControl_u_SP[5])) + (mB[1, 5] * aMPC_lambda[3, 1]) + (mB[2, 5] * aMPC_lambda[3, 2]) + (mB[3, 5] * aMPC_lambda[3, 3]) + (mB[4, 5] * aMPC_lambda[3, 4]) + (mB[5, 5] * aMPC_lambda[3, 5]) + (mB[6, 5] * aMPC_lambda[3, 6]) + (mB[7, 5] * aMPC_lambda[3, 7]) + (mB[8, 5] * aMPC_lambda[3, 8]);

(* --- GRADIENT COMPUTATION AT HORIZON STEP k=3 --- *)
aMPC_grad_u[3, 1] := (mR[1, 1] * (aMPC_u_traj[3, 1] - aControl_u_SP[1])) + (mR[1, 2] * (aMPC_u_traj[3, 2] - aControl_u_SP[2])) + (mR[1, 3] * (aMPC_u_traj[3, 3] - aControl_u_SP[3])) + (mR[1, 4] * (aMPC_u_traj[3, 4] - aControl_u_SP[4])) + (mR[1, 5] * (aMPC_u_traj[3, 5] - aControl_u_SP[5])) + (mB[1, 1] * aMPC_lambda[4, 1]) + (mB[2, 1] * aMPC_lambda[4, 2]) + (mB[3, 1] * aMPC_lambda[4, 3]) + (mB[4, 1] * aMPC_lambda[4, 4]) + (mB[5, 1] * aMPC_lambda[4, 5]) + (mB[6, 1] * aMPC_lambda[4, 6]) + (mB[7, 1] * aMPC_lambda[4, 7]) + (mB[8, 1] * aMPC_lambda[4, 8]);
aMPC_grad_u[3, 2] := (mR[2, 1] * (aMPC_u_traj[3, 1] - aControl_u_SP[1])) + (mR[2, 2] * (aMPC_u_traj[3, 2] - aControl_u_SP[2])) + (mR[2, 3] * (aMPC_u_traj[3, 3] - aControl_u_SP[3])) + (mR[2, 4] * (aMPC_u_traj[3, 4] - aControl_u_SP[4])) + (mR[2, 5] * (aMPC_u_traj[3, 5] - aControl_u_SP[5])) + (mB[1, 2] * aMPC_lambda[4, 1]) + (mB[2, 2] * aMPC_lambda[4, 2]) + (mB[3, 2] * aMPC_lambda[4, 3]) + (mB[4, 2] * aMPC_lambda[4, 4]) + (mB[5, 2] * aMPC_lambda[4, 5]) + (mB[6, 2] * aMPC_lambda[4, 6]) + (mB[7, 2] * aMPC_lambda[4, 7]) + (mB[8, 2] * aMPC_lambda[4, 8]);
aMPC_grad_u[3, 3] := (mR[3, 1] * (aMPC_u_traj[3, 1] - aControl_u_SP[1])) + (mR[3, 2] * (aMPC_u_traj[3, 2] - aControl_u_SP[2])) + (mR[3, 3] * (aMPC_u_traj[3, 3] - aControl_u_SP[3])) + (mR[3, 4] * (aMPC_u_traj[3, 4] - aControl_u_SP[4])) + (mR[3, 5] * (aMPC_u_traj[3, 5] - aControl_u_SP[5])) + (mB[1, 3] * aMPC_lambda[4, 1]) + (mB[2, 3] * aMPC_lambda[4, 2]) + (mB[3, 3] * aMPC_lambda[4, 3]) + (mB[4, 3] * aMPC_lambda[4, 4]) + (mB[5, 3] * aMPC_lambda[4, 5]) + (mB[6, 3] * aMPC_lambda[4, 6]) + (mB[7, 3] * aMPC_lambda[4, 7]) + (mB[8, 3] * aMPC_lambda[4, 8]);
aMPC_grad_u[3, 4] := (mR[4, 1] * (aMPC_u_traj[3, 1] - aControl_u_SP[1])) + (mR[4, 2] * (aMPC_u_traj[3, 2] - aControl_u_SP[2])) + (mR[4, 3] * (aMPC_u_traj[3, 3] - aControl_u_SP[3])) + (mR[4, 4] * (aMPC_u_traj[3, 4] - aControl_u_SP[4])) + (mR[4, 5] * (aMPC_u_traj[3, 5] - aControl_u_SP[5])) + (mB[1, 4] * aMPC_lambda[4, 1]) + (mB[2, 4] * aMPC_lambda[4, 2]) + (mB[3, 4] * aMPC_lambda[4, 3]) + (mB[4, 4] * aMPC_lambda[4, 4]) + (mB[5, 4] * aMPC_lambda[4, 5]) + (mB[6, 4] * aMPC_lambda[4, 6]) + (mB[7, 4] * aMPC_lambda[4, 7]) + (mB[8, 4] * aMPC_lambda[4, 8]);
aMPC_grad_u[3, 5] := (mR[5, 1] * (aMPC_u_traj[3, 1] - aControl_u_SP[1])) + (mR[5, 2] * (aMPC_u_traj[3, 2] - aControl_u_SP[2])) + (mR[5, 3] * (aMPC_u_traj[3, 3] - aControl_u_SP[3])) + (mR[5, 4] * (aMPC_u_traj[3, 4] - aControl_u_SP[4])) + (mR[5, 5] * (aMPC_u_traj[3, 5] - aControl_u_SP[5])) + (mB[1, 5] * aMPC_lambda[4, 1]) + (mB[2, 5] * aMPC_lambda[4, 2]) + (mB[3, 5] * aMPC_lambda[4, 3]) + (mB[4, 5] * aMPC_lambda[4, 4]) + (mB[5, 5] * aMPC_lambda[4, 5]) + (mB[6, 5] * aMPC_lambda[4, 6]) + (mB[7, 5] * aMPC_lambda[4, 7]) + (mB[8, 5] * aMPC_lambda[4, 8]);

(* --- GRADIENT COMPUTATION AT HORIZON STEP k=4 --- *)
aMPC_grad_u[4, 1] := (mR[1, 1] * (aMPC_u_traj[4, 1] - aControl_u_SP[1])) + (mR[1, 2] * (aMPC_u_traj[4, 2] - aControl_u_SP[2])) + (mR[1, 3] * (aMPC_u_traj[4, 3] - aControl_u_SP[3])) + (mR[1, 4] * (aMPC_u_traj[4, 4] - aControl_u_SP[4])) + (mR[1, 5] * (aMPC_u_traj[4, 5] - aControl_u_SP[5])) + (mB[1, 1] * aMPC_lambda[5, 1]) + (mB[2, 1] * aMPC_lambda[5, 2]) + (mB[3, 1] * aMPC_lambda[5, 3]) + (mB[4, 1] * aMPC_lambda[5, 4]) + (mB[5, 1] * aMPC_lambda[5, 5]) + (mB[6, 1] * aMPC_lambda[5, 6]) + (mB[7, 1] * aMPC_lambda[5, 7]) + (mB[8, 1] * aMPC_lambda[5, 8]);
aMPC_grad_u[4, 2] := (mR[2, 1] * (aMPC_u_traj[4, 1] - aControl_u_SP[1])) + (mR[2, 2] * (aMPC_u_traj[4, 2] - aControl_u_SP[2])) + (mR[2, 3] * (aMPC_u_traj[4, 3] - aControl_u_SP[3])) + (mR[2, 4] * (aMPC_u_traj[4, 4] - aControl_u_SP[4])) + (mR[2, 5] * (aMPC_u_traj[4, 5] - aControl_u_SP[5])) + (mB[1, 2] * aMPC_lambda[5, 1]) + (mB[2, 2] * aMPC_lambda[5, 2]) + (mB[3, 2] * aMPC_lambda[5, 3]) + (mB[4, 2] * aMPC_lambda[5, 4]) + (mB[5, 2] * aMPC_lambda[5, 5]) + (mB[6, 2] * aMPC_lambda[5, 6]) + (mB[7, 2] * aMPC_lambda[5, 7]) + (mB[8, 2] * aMPC_lambda[5, 8]);
aMPC_grad_u[4, 3] := (mR[3, 1] * (aMPC_u_traj[4, 1] - aControl_u_SP[1])) + (mR[3, 2] * (aMPC_u_traj[4, 2] - aControl_u_SP[2])) + (mR[3, 3] * (aMPC_u_traj[4, 3] - aControl_u_SP[3])) + (mR[3, 4] * (aMPC_u_traj[4, 4] - aControl_u_SP[4])) + (mR[3, 5] * (aMPC_u_traj[4, 5] - aControl_u_SP[5])) + (mB[1, 3] * aMPC_lambda[5, 1]) + (mB[2, 3] * aMPC_lambda[5, 2]) + (mB[3, 3] * aMPC_lambda[5, 3]) + (mB[4, 3] * aMPC_lambda[5, 4]) + (mB[5, 3] * aMPC_lambda[5, 5]) + (mB[6, 3] * aMPC_lambda[5, 6]) + (mB[7, 3] * aMPC_lambda[5, 7]) + (mB[8, 3] * aMPC_lambda[5, 8]);
aMPC_grad_u[4, 4] := (mR[4, 1] * (aMPC_u_traj[4, 1] - aControl_u_SP[1])) + (mR[4, 2] * (aMPC_u_traj[4, 2] - aControl_u_SP[2])) + (mR[4, 3] * (aMPC_u_traj[4, 3] - aControl_u_SP[3])) + (mR[4, 4] * (aMPC_u_traj[4, 4] - aControl_u_SP[4])) + (mR[4, 5] * (aMPC_u_traj[4, 5] - aControl_u_SP[5])) + (mB[1, 4] * aMPC_lambda[5, 1]) + (mB[2, 4] * aMPC_lambda[5, 2]) + (mB[3, 4] * aMPC_lambda[5, 3]) + (mB[4, 4] * aMPC_lambda[5, 4]) + (mB[5, 4] * aMPC_lambda[5, 5]) + (mB[6, 4] * aMPC_lambda[5, 6]) + (mB[7, 4] * aMPC_lambda[5, 7]) + (mB[8, 4] * aMPC_lambda[5, 8]);
aMPC_grad_u[4, 5] := (mR[5, 1] * (aMPC_u_traj[4, 1] - aControl_u_SP[1])) + (mR[5, 2] * (aMPC_u_traj[4, 2] - aControl_u_SP[2])) + (mR[5, 3] * (aMPC_u_traj[4, 3] - aControl_u_SP[3])) + (mR[5, 4] * (aMPC_u_traj[4, 4] - aControl_u_SP[4])) + (mR[5, 5] * (aMPC_u_traj[4, 5] - aControl_u_SP[5])) + (mB[1, 5] * aMPC_lambda[5, 1]) + (mB[2, 5] * aMPC_lambda[5, 2]) + (mB[3, 5] * aMPC_lambda[5, 3]) + (mB[4, 5] * aMPC_lambda[5, 4]) + (mB[5, 5] * aMPC_lambda[5, 5]) + (mB[6, 5] * aMPC_lambda[5, 6]) + (mB[7, 5] * aMPC_lambda[5, 7]) + (mB[8, 5] * aMPC_lambda[5, 8]);

(* --- GRADIENT COMPUTATION AT HORIZON STEP k=5 --- *)
aMPC_grad_u[5, 1] := (mR[1, 1] * (aMPC_u_traj[5, 1] - aControl_u_SP[1])) + (mR[1, 2] * (aMPC_u_traj[5, 2] - aControl_u_SP[2])) + (mR[1, 3] * (aMPC_u_traj[5, 3] - aControl_u_SP[3])) + (mR[1, 4] * (aMPC_u_traj[5, 4] - aControl_u_SP[4])) + (mR[1, 5] * (aMPC_u_traj[5, 5] - aControl_u_SP[5])) + (mB[1, 1] * aMPC_lambda[6, 1]) + (mB[2, 1] * aMPC_lambda[6, 2]) + (mB[3, 1] * aMPC_lambda[6, 3]) + (mB[4, 1] * aMPC_lambda[6, 4]) + (mB[5, 1] * aMPC_lambda[6, 5]) + (mB[6, 1] * aMPC_lambda[6, 6]) + (mB[7, 1] * aMPC_lambda[6, 7]) + (mB[8, 1] * aMPC_lambda[6, 8]);
aMPC_grad_u[5, 2] := (mR[2, 1] * (aMPC_u_traj[5, 1] - aControl_u_SP[1])) + (mR[2, 2] * (aMPC_u_traj[5, 2] - aControl_u_SP[2])) + (mR[2, 3] * (aMPC_u_traj[5, 3] - aControl_u_SP[3])) + (mR[2, 4] * (aMPC_u_traj[5, 4] - aControl_u_SP[4])) + (mR[2, 5] * (aMPC_u_traj[5, 5] - aControl_u_SP[5])) + (mB[1, 2] * aMPC_lambda[6, 1]) + (mB[2, 2] * aMPC_lambda[6, 2]) + (mB[3, 2] * aMPC_lambda[6, 3]) + (mB[4, 2] * aMPC_lambda[6, 4]) + (mB[5, 2] * aMPC_lambda[6, 5]) + (mB[6, 2] * aMPC_lambda[6, 6]) + (mB[7, 2] * aMPC_lambda[6, 7]) + (mB[8, 2] * aMPC_lambda[6, 8]);
aMPC_grad_u[5, 3] := (mR[3, 1] * (aMPC_u_traj[5, 1] - aControl_u_SP[1])) + (mR[3, 2] * (aMPC_u_traj[5, 2] - aControl_u_SP[2])) + (mR[3, 3] * (aMPC_u_traj[5, 3] - aControl_u_SP[3])) + (mR[3, 4] * (aMPC_u_traj[5, 4] - aControl_u_SP[4])) + (mR[3, 5] * (aMPC_u_traj[5, 5] - aControl_u_SP[5])) + (mB[1, 3] * aMPC_lambda[6, 1]) + (mB[2, 3] * aMPC_lambda[6, 2]) + (mB[3, 3] * aMPC_lambda[6, 3]) + (mB[4, 3] * aMPC_lambda[6, 4]) + (mB[5, 3] * aMPC_lambda[6, 5]) + (mB[6, 3] * aMPC_lambda[6, 6]) + (mB[7, 3] * aMPC_lambda[6, 7]) + (mB[8, 3] * aMPC_lambda[6, 8]);
aMPC_grad_u[5, 4] := (mR[4, 1] * (aMPC_u_traj[5, 1] - aControl_u_SP[1])) + (mR[4, 2] * (aMPC_u_traj[5, 2] - aControl_u_SP[2])) + (mR[4, 3] * (aMPC_u_traj[5, 3] - aControl_u_SP[3])) + (mR[4, 4] * (aMPC_u_traj[5, 4] - aControl_u_SP[4])) + (mR[4, 5] * (aMPC_u_traj[5, 5] - aControl_u_SP[5])) + (mB[1, 4] * aMPC_lambda[6, 1]) + (mB[2, 4] * aMPC_lambda[6, 2]) + (mB[3, 4] * aMPC_lambda[6, 3]) + (mB[4, 4] * aMPC_lambda[6, 4]) + (mB[5, 4] * aMPC_lambda[6, 5]) + (mB[6, 4] * aMPC_lambda[6, 6]) + (mB[7, 4] * aMPC_lambda[6, 7]) + (mB[8, 4] * aMPC_lambda[6, 8]);
aMPC_grad_u[5, 5] := (mR[5, 1] * (aMPC_u_traj[5, 1] - aControl_u_SP[1])) + (mR[5, 2] * (aMPC_u_traj[5, 2] - aControl_u_SP[2])) + (mR[5, 3] * (aMPC_u_traj[5, 3] - aControl_u_SP[3])) + (mR[5, 4] * (aMPC_u_traj[5, 4] - aControl_u_SP[4])) + (mR[5, 5] * (aMPC_u_traj[5, 5] - aControl_u_SP[5])) + (mB[1, 5] * aMPC_lambda[6, 1]) + (mB[2, 5] * aMPC_lambda[6, 2]) + (mB[3, 5] * aMPC_lambda[6, 3]) + (mB[4, 5] * aMPC_lambda[6, 4]) + (mB[5, 5] * aMPC_lambda[6, 5]) + (mB[6, 5] * aMPC_lambda[6, 6]) + (mB[7, 5] * aMPC_lambda[6, 7]) + (mB[8, 5] * aMPC_lambda[6, 8]);

(* --- GRADIENT COMPUTATION AT HORIZON STEP k=6 --- *)
aMPC_grad_u[6, 1] := (mR[1, 1] * (aMPC_u_traj[6, 1] - aControl_u_SP[1])) + (mR[1, 2] * (aMPC_u_traj[6, 2] - aControl_u_SP[2])) + (mR[1, 3] * (aMPC_u_traj[6, 3] - aControl_u_SP[3])) + (mR[1, 4] * (aMPC_u_traj[6, 4] - aControl_u_SP[4])) + (mR[1, 5] * (aMPC_u_traj[6, 5] - aControl_u_SP[5])) + (mB[1, 1] * aMPC_lambda[7, 1]) + (mB[2, 1] * aMPC_lambda[7, 2]) + (mB[3, 1] * aMPC_lambda[7, 3]) + (mB[4, 1] * aMPC_lambda[7, 4]) + (mB[5, 1] * aMPC_lambda[7, 5]) + (mB[6, 1] * aMPC_lambda[7, 6]) + (mB[7, 1] * aMPC_lambda[7, 7]) + (mB[8, 1] * aMPC_lambda[7, 8]);
aMPC_grad_u[6, 2] := (mR[2, 1] * (aMPC_u_traj[6, 1] - aControl_u_SP[1])) + (mR[2, 2] * (aMPC_u_traj[6, 2] - aControl_u_SP[2])) + (mR[2, 3] * (aMPC_u_traj[6, 3] - aControl_u_SP[3])) + (mR[2, 4] * (aMPC_u_traj[6, 4] - aControl_u_SP[4])) + (mR[2, 5] * (aMPC_u_traj[6, 5] - aControl_u_SP[5])) + (mB[1, 2] * aMPC_lambda[7, 1]) + (mB[2, 2] * aMPC_lambda[7, 2]) + (mB[3, 2] * aMPC_lambda[7, 3]) + (mB[4, 2] * aMPC_lambda[7, 4]) + (mB[5, 2] * aMPC_lambda[7, 5]) + (mB[6, 2] * aMPC_lambda[7, 6]) + (mB[7, 2] * aMPC_lambda[7, 7]) + (mB[8, 2] * aMPC_lambda[7, 8]);
aMPC_grad_u[6, 3] := (mR[3, 1] * (aMPC_u_traj[6, 1] - aControl_u_SP[1])) + (mR[3, 2] * (aMPC_u_traj[6, 2] - aControl_u_SP[2])) + (mR[3, 3] * (aMPC_u_traj[6, 3] - aControl_u_SP[3])) + (mR[3, 4] * (aMPC_u_traj[6, 4] - aControl_u_SP[4])) + (mR[3, 5] * (aMPC_u_traj[6, 5] - aControl_u_SP[5])) + (mB[1, 3] * aMPC_lambda[7, 1]) + (mB[2, 3] * aMPC_lambda[7, 2]) + (mB[3, 3] * aMPC_lambda[7, 3]) + (mB[4, 3] * aMPC_lambda[7, 4]) + (mB[5, 3] * aMPC_lambda[7, 5]) + (mB[6, 3] * aMPC_lambda[7, 6]) + (mB[7, 3] * aMPC_lambda[7, 7]) + (mB[8, 3] * aMPC_lambda[7, 8]);
aMPC_grad_u[6, 4] := (mR[4, 1] * (aMPC_u_traj[6, 1] - aControl_u_SP[1])) + (mR[4, 2] * (aMPC_u_traj[6, 2] - aControl_u_SP[2])) + (mR[4, 3] * (aMPC_u_traj[6, 3] - aControl_u_SP[3])) + (mR[4, 4] * (aMPC_u_traj[6, 4] - aControl_u_SP[4])) + (mR[4, 5] * (aMPC_u_traj[6, 5] - aControl_u_SP[5])) + (mB[1, 4] * aMPC_lambda[7, 1]) + (mB[2, 4] * aMPC_lambda[7, 2]) + (mB[3, 4] * aMPC_lambda[7, 3]) + (mB[4, 4] * aMPC_lambda[7, 4]) + (mB[5, 4] * aMPC_lambda[7, 5]) + (mB[6, 4] * aMPC_lambda[7, 6]) + (mB[7, 4] * aMPC_lambda[7, 7]) + (mB[8, 4] * aMPC_lambda[7, 8]);
aMPC_grad_u[6, 5] := (mR[5, 1] * (aMPC_u_traj[6, 1] - aControl_u_SP[1])) + (mR[5, 2] * (aMPC_u_traj[6, 2] - aControl_u_SP[2])) + (mR[5, 3] * (aMPC_u_traj[6, 3] - aControl_u_SP[3])) + (mR[5, 4] * (aMPC_u_traj[6, 4] - aControl_u_SP[4])) + (mR[5, 5] * (aMPC_u_traj[6, 5] - aControl_u_SP[5])) + (mB[1, 5] * aMPC_lambda[7, 1]) + (mB[2, 5] * aMPC_lambda[7, 2]) + (mB[3, 5] * aMPC_lambda[7, 3]) + (mB[4, 5] * aMPC_lambda[7, 4]) + (mB[5, 5] * aMPC_lambda[7, 5]) + (mB[6, 5] * aMPC_lambda[7, 6]) + (mB[7, 5] * aMPC_lambda[7, 7]) + (mB[8, 5] * aMPC_lambda[7, 8]);

(* --- GRADIENT COMPUTATION AT HORIZON STEP k=7 --- *)
aMPC_grad_u[7, 1] := (mR[1, 1] * (aMPC_u_traj[7, 1] - aControl_u_SP[1])) + (mR[1, 2] * (aMPC_u_traj[7, 2] - aControl_u_SP[2])) + (mR[1, 3] * (aMPC_u_traj[7, 3] - aControl_u_SP[3])) + (mR[1, 4] * (aMPC_u_traj[7, 4] - aControl_u_SP[4])) + (mR[1, 5] * (aMPC_u_traj[7, 5] - aControl_u_SP[5])) + (mB[1, 1] * aMPC_lambda[8, 1]) + (mB[2, 1] * aMPC_lambda[8, 2]) + (mB[3, 1] * aMPC_lambda[8, 3]) + (mB[4, 1] * aMPC_lambda[8, 4]) + (mB[5, 1] * aMPC_lambda[8, 5]) + (mB[6, 1] * aMPC_lambda[8, 6]) + (mB[7, 1] * aMPC_lambda[8, 7]) + (mB[8, 1] * aMPC_lambda[8, 8]);
aMPC_grad_u[7, 2] := (mR[2, 1] * (aMPC_u_traj[7, 1] - aControl_u_SP[1])) + (mR[2, 2] * (aMPC_u_traj[7, 2] - aControl_u_SP[2])) + (mR[2, 3] * (aMPC_u_traj[7, 3] - aControl_u_SP[3])) + (mR[2, 4] * (aMPC_u_traj[7, 4] - aControl_u_SP[4])) + (mR[2, 5] * (aMPC_u_traj[7, 5] - aControl_u_SP[5])) + (mB[1, 2] * aMPC_lambda[8, 1]) + (mB[2, 2] * aMPC_lambda[8, 2]) + (mB[3, 2] * aMPC_lambda[8, 3]) + (mB[4, 2] * aMPC_lambda[8, 4]) + (mB[5, 2] * aMPC_lambda[8, 5]) + (mB[6, 2] * aMPC_lambda[8, 6]) + (mB[7, 2] * aMPC_lambda[8, 7]) + (mB[8, 2] * aMPC_lambda[8, 8]);
aMPC_grad_u[7, 3] := (mR[3, 1] * (aMPC_u_traj[7, 1] - aControl_u_SP[1])) + (mR[3, 2] * (aMPC_u_traj[7, 2] - aControl_u_SP[2])) + (mR[3, 3] * (aMPC_u_traj[7, 3] - aControl_u_SP[3])) + (mR[3, 4] * (aMPC_u_traj[7, 4] - aControl_u_SP[4])) + (mR[3, 5] * (aMPC_u_traj[7, 5] - aControl_u_SP[5])) + (mB[1, 3] * aMPC_lambda[8, 1]) + (mB[2, 3] * aMPC_lambda[8, 2]) + (mB[3, 3] * aMPC_lambda[8, 3]) + (mB[4, 3] * aMPC_lambda[8, 4]) + (mB[5, 3] * aMPC_lambda[8, 5]) + (mB[6, 3] * aMPC_lambda[8, 6]) + (mB[7, 3] * aMPC_lambda[8, 7]) + (mB[8, 3] * aMPC_lambda[8, 8]);
aMPC_grad_u[7, 4] := (mR[4, 1] * (aMPC_u_traj[7, 1] - aControl_u_SP[1])) + (mR[4, 2] * (aMPC_u_traj[7, 2] - aControl_u_SP[2])) + (mR[4, 3] * (aMPC_u_traj[7, 3] - aControl_u_SP[3])) + (mR[4, 4] * (aMPC_u_traj[7, 4] - aControl_u_SP[4])) + (mR[4, 5] * (aMPC_u_traj[7, 5] - aControl_u_SP[5])) + (mB[1, 4] * aMPC_lambda[8, 1]) + (mB[2, 4] * aMPC_lambda[8, 2]) + (mB[3, 4] * aMPC_lambda[8, 3]) + (mB[4, 4] * aMPC_lambda[8, 4]) + (mB[5, 4] * aMPC_lambda[8, 5]) + (mB[6, 4] * aMPC_lambda[8, 6]) + (mB[7, 4] * aMPC_lambda[8, 7]) + (mB[8, 4] * aMPC_lambda[8, 8]);
aMPC_grad_u[7, 5] := (mR[5, 1] * (aMPC_u_traj[7, 1] - aControl_u_SP[1])) + (mR[5, 2] * (aMPC_u_traj[7, 2] - aControl_u_SP[2])) + (mR[5, 3] * (aMPC_u_traj[7, 3] - aControl_u_SP[3])) + (mR[5, 4] * (aMPC_u_traj[7, 4] - aControl_u_SP[4])) + (mR[5, 5] * (aMPC_u_traj[7, 5] - aControl_u_SP[5])) + (mB[1, 5] * aMPC_lambda[8, 1]) + (mB[2, 5] * aMPC_lambda[8, 2]) + (mB[3, 5] * aMPC_lambda[8, 3]) + (mB[4, 5] * aMPC_lambda[8, 4]) + (mB[5, 5] * aMPC_lambda[8, 5]) + (mB[6, 5] * aMPC_lambda[8, 6]) + (mB[7, 5] * aMPC_lambda[8, 7]) + (mB[8, 5] * aMPC_lambda[8, 8]);

(* Apply gradient descent update to current control step k=0 *)
aControl_u_SP[1] := aControl_u[1] - (rMPC_LearningRate_Alpha * aMPC_grad_u[0, 1]);
aControl_u_SP[2] := aControl_u[2] - (rMPC_LearningRate_Alpha * aMPC_grad_u[0, 2]);
aControl_u_SP[3] := aControl_u[3] - (rMPC_LearningRate_Alpha * aMPC_grad_u[0, 3]);
aControl_u_SP[4] := aControl_u[4] - (rMPC_LearningRate_Alpha * aMPC_grad_u[0, 4]);
aControl_u_SP[5] := aControl_u[5] - (rMPC_LearningRate_Alpha * aMPC_grad_u[0, 5]);

(* ---------------------------------------------------------------------------------------------------- *)
(* SECTION 3.5: ACTUATOR SLEW LIMITERS & HYDRAULIC ARC IMPEDANCE REGULATION                            *)
(* ---------------------------------------------------------------------------------------------------- *)
(* --- MAST1 HYDRAULIC PROPORTIONAL SERVO IMPEDANCE REGULATOR --- *)
rTemp_Calc1 := rArc_Impedance_PhaseA_mOhm - rPhaseA_Impedance_SP_mOhm;
IF ABS(rTemp_Calc1) <= rArc_Deadband_Impedance_mOhm THEN
    (* Inside deadband: suppress servo jitter to prevent hydraulic hunting and wear *)
    rTemp_Calc2 := 0.0;
ELSE
    (* Proportional impedance error response *)
    (* If Impedance is HIGH, arc is long -> LOWER electrode (negative command) *)
    (* If Impedance is LOW, arc is short -> RAISE electrode (positive command) *)
    rTemp_Calc2 := -1.0 * rTemp_Calc1 * 25.0;
END_IF;

(* Slew rate limiter for Mast1 *)
rTemp_Diff12 := rTemp_Calc2 - rMast1_ServoFlow_Pct;
IF rTemp_Diff12 > rMaxDeltaU_Mast_Pct THEN
    rMast1_ServoFlow_Pct := rMast1_ServoFlow_Pct + rMaxDeltaU_Mast_Pct;
ELSIF rTemp_Diff12 < -rMaxDeltaU_Mast_Pct THEN
    rMast1_ServoFlow_Pct := rMast1_ServoFlow_Pct - rMaxDeltaU_Mast_Pct;
ELSE
    rMast1_ServoFlow_Pct := rTemp_Calc2;
END_IF;

(* Actuator physical saturation clamping *)
IF rMast1_ServoFlow_Pct > rU_Max_Mast_Pct THEN
    rMast1_ServoFlow_Pct := rU_Max_Mast_Pct;
ELSIF rMast1_ServoFlow_Pct < rU_Min_Mast_Pct THEN
    rMast1_ServoFlow_Pct := rU_Min_Mast_Pct;
END_IF;

(* Pilot-operated check valve brake release permissive *)
bMast1_HydraulicBrake_Release := (ABS(rMast1_ServoFlow_Pct) > 1.0) AND bLRF_Permissive_Run AND (NOT bMast_EmergencyFreeze);

(* --- MAST2 HYDRAULIC PROPORTIONAL SERVO IMPEDANCE REGULATOR --- *)
rTemp_Calc1 := rArc_Impedance_PhaseB_mOhm - rPhaseB_Impedance_SP_mOhm;
IF ABS(rTemp_Calc1) <= rArc_Deadband_Impedance_mOhm THEN
    (* Inside deadband: suppress servo jitter to prevent hydraulic hunting and wear *)
    rTemp_Calc2 := 0.0;
ELSE
    (* Proportional impedance error response *)
    (* If Impedance is HIGH, arc is long -> LOWER electrode (negative command) *)
    (* If Impedance is LOW, arc is short -> RAISE electrode (positive command) *)
    rTemp_Calc2 := -1.0 * rTemp_Calc1 * 25.0;
END_IF;

(* Slew rate limiter for Mast2 *)
rTemp_Diff12 := rTemp_Calc2 - rMast2_ServoFlow_Pct;
IF rTemp_Diff12 > rMaxDeltaU_Mast_Pct THEN
    rMast2_ServoFlow_Pct := rMast2_ServoFlow_Pct + rMaxDeltaU_Mast_Pct;
ELSIF rTemp_Diff12 < -rMaxDeltaU_Mast_Pct THEN
    rMast2_ServoFlow_Pct := rMast2_ServoFlow_Pct - rMaxDeltaU_Mast_Pct;
ELSE
    rMast2_ServoFlow_Pct := rTemp_Calc2;
END_IF;

(* Actuator physical saturation clamping *)
IF rMast2_ServoFlow_Pct > rU_Max_Mast_Pct THEN
    rMast2_ServoFlow_Pct := rU_Max_Mast_Pct;
ELSIF rMast2_ServoFlow_Pct < rU_Min_Mast_Pct THEN
    rMast2_ServoFlow_Pct := rU_Min_Mast_Pct;
END_IF;

(* Pilot-operated check valve brake release permissive *)
bMast2_HydraulicBrake_Release := (ABS(rMast2_ServoFlow_Pct) > 1.0) AND bLRF_Permissive_Run AND (NOT bMast_EmergencyFreeze);

(* --- MAST3 HYDRAULIC PROPORTIONAL SERVO IMPEDANCE REGULATOR --- *)
rTemp_Calc1 := rArc_Impedance_PhaseC_mOhm - rPhaseC_Impedance_SP_mOhm;
IF ABS(rTemp_Calc1) <= rArc_Deadband_Impedance_mOhm THEN
    (* Inside deadband: suppress servo jitter to prevent hydraulic hunting and wear *)
    rTemp_Calc2 := 0.0;
ELSE
    (* Proportional impedance error response *)
    (* If Impedance is HIGH, arc is long -> LOWER electrode (negative command) *)
    (* If Impedance is LOW, arc is short -> RAISE electrode (positive command) *)
    rTemp_Calc2 := -1.0 * rTemp_Calc1 * 25.0;
END_IF;

(* Slew rate limiter for Mast3 *)
rTemp_Diff12 := rTemp_Calc2 - rMast3_ServoFlow_Pct;
IF rTemp_Diff12 > rMaxDeltaU_Mast_Pct THEN
    rMast3_ServoFlow_Pct := rMast3_ServoFlow_Pct + rMaxDeltaU_Mast_Pct;
ELSIF rTemp_Diff12 < -rMaxDeltaU_Mast_Pct THEN
    rMast3_ServoFlow_Pct := rMast3_ServoFlow_Pct - rMaxDeltaU_Mast_Pct;
ELSE
    rMast3_ServoFlow_Pct := rTemp_Calc2;
END_IF;

(* Actuator physical saturation clamping *)
IF rMast3_ServoFlow_Pct > rU_Max_Mast_Pct THEN
    rMast3_ServoFlow_Pct := rU_Max_Mast_Pct;
ELSIF rMast3_ServoFlow_Pct < rU_Min_Mast_Pct THEN
    rMast3_ServoFlow_Pct := rU_Min_Mast_Pct;
END_IF;

(* Pilot-operated check valve brake release permissive *)
bMast3_HydraulicBrake_Release := (ABS(rMast3_ServoFlow_Pct) > 1.0) AND bLRF_Permissive_Run AND (NOT bMast_EmergencyFreeze);

(* --- DUAL POROUS PLUG ARGON MASS FLOW REGULATOR --- *)
(* Distribute optimal MPC argon flow setpoint aControl_u_SP[2] equally between plugs *)
rTemp_Calc1 := aControl_u_SP[2] * 0.50;
IF rTemp_Calc1 < rU_Min_Argon_Nm3_h THEN
    rTemp_Calc1 := rU_Min_Argon_Nm3_h;
ELSIF rTemp_Calc1 > (rU_Max_Argon_Nm3_h * 0.50) THEN
    rTemp_Calc1 := rU_Max_Argon_Nm3_h * 0.50;
END_IF;

(* Slew rate limiter for Plug 1 *)
rTemp_Diff12 := rTemp_Calc1 - rPlug1_ArgonFlow_Cmd_Nm3_h;
IF rTemp_Diff12 > rMaxDeltaU_Argon_Nm3_h THEN
    rPlug1_ArgonFlow_Cmd_Nm3_h := rPlug1_ArgonFlow_Cmd_Nm3_h + rMaxDeltaU_Argon_Nm3_h;
ELSIF rTemp_Diff12 < -rMaxDeltaU_Argon_Nm3_h THEN
    rPlug1_ArgonFlow_Cmd_Nm3_h := rPlug1_ArgonFlow_Cmd_Nm3_h - rMaxDeltaU_Argon_Nm3_h;
ELSE
    rPlug1_ArgonFlow_Cmd_Nm3_h := rTemp_Calc1;
END_IF;

(* Slew rate limiter for Plug 2 *)
rTemp_Diff23 := rTemp_Calc1 - rPlug2_ArgonFlow_Cmd_Nm3_h;
IF rTemp_Diff23 > rMaxDeltaU_Argon_Nm3_h THEN
    rPlug2_ArgonFlow_Cmd_Nm3_h := rPlug2_ArgonFlow_Cmd_Nm3_h + rMaxDeltaU_Argon_Nm3_h;
ELSIF rTemp_Diff23 < -rMaxDeltaU_Argon_Nm3_h THEN
    rPlug2_ArgonFlow_Cmd_Nm3_h := rPlug2_ArgonFlow_Cmd_Nm3_h - rMaxDeltaU_Argon_Nm3_h;
ELSE
    rPlug2_ArgonFlow_Cmd_Nm3_h := rTemp_Calc1;
END_IF;

(* --- MULTI-CHANNEL CORED-WIRE FEEDER REGULATOR --- *)
(* Feeder 1: Aluminum deoxidation wire *)
IF aControl_u_SP[4] > 0.50 THEN
    bWireFeeder1_Run := TRUE;
    rTemp_Calc1 := aControl_u_SP[4] / 0.125; (* Convert kg/min to linear m/min *)
    IF rTemp_Calc1 > rU_Max_Wire_m_min THEN rTemp_Calc1 := rU_Max_Wire_m_min; END_IF;
    rWireFeeder1_Speed_Cmd_m_min := rTemp_Calc1;
ELSE
    bWireFeeder1_Run := FALSE;
    rWireFeeder1_Speed_Cmd_m_min := 0.0;
END_IF;

(* --- TRANSFORMER ON-LOAD TAP CHANGER (OLTC) REGULATION --- *)
(* Select target transformer tap based on MPC optimal active power aControl_u_SP[1] *)
IF aControl_u_SP[1] > 20.0 THEN
    nTarget_Tap_Position := 16; (* Heavy power melting tap *)
ELSIF aControl_u_SP[1] > 15.0 THEN
    nTarget_Tap_Position := 12; (* Medium heating tap *)
ELSIF aControl_u_SP[1] > 8.0 THEN
    nTarget_Tap_Position := 8;  (* Holding & slag liquefaction tap *)
ELSE
    nTarget_Tap_Position := 4;  (* Soft low-power trim tap *)
END_IF;

(* Generate pulsed contactor commands for OLTC motor drive *)
IF nTransformer_Tap_Position < nTarget_Tap_Position THEN
    bTapChanger_Raise_Cmd := TRUE;
    bTapChanger_Lower_Cmd := FALSE;
ELSIF nTransformer_Tap_Position > nTarget_Tap_Position THEN
    bTapChanger_Raise_Cmd := FALSE;
    bTapChanger_Lower_Cmd := TRUE;
ELSE
    bTapChanger_Raise_Cmd := FALSE;
    bTapChanger_Lower_Cmd := FALSE;
END_IF;


(* ==================================================================================================== *)
(* PHASE 4: 16/17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                           *)
(* ==================================================================================================== *)

(* Update internal dwell timer for PackML state *)
nPackML_DwellTimer_ms := nPackML_DwellTimer_ms + 10;
nPhase_DwellTimer_ms := nPhase_DwellTimer_ms + 10;

(* Supervisory Emergency Check: Force ABORTING on SIS trip *)
IF bSIF_EmergencyDump_Latched OR (NOT bSafety_Circuits_Healthy) THEN
    IF nPackML_State <> 13 AND nPackML_State <> 14 THEN
        nPackML_PrevState := nPackML_State;
        nPackML_State := 13; (* ABORTING *)
        nPackML_DwellTimer_ms := 0;
    END_IF;
END_IF;

CASE nPackML_State OF
    1: (* State 1: STOPPED — All actuators unpowered, electrodes parked *)
        nPackML_State_Out := 1;
        bTransformer_VacuumBreaker_Trip := TRUE;
        rMast1_ServoFlow_Pct := 0.0;
        rMast2_ServoFlow_Pct := 0.0;
        rMast3_ServoFlow_Pct := 0.0;
        bWireFeeder1_Run := FALSE;
        bWireFeeder2_Run := FALSE;
        bWireFeeder3_Run := FALSE;
        bWireFeeder4_Run := FALSE;
        bHopper_Lime_Discharge := FALSE;
        bHopper_Dolo_Discharge := FALSE;
        bHopper_CaF2_Discharge := FALSE;
        IF bPackML_Reset_Cmd AND bLRF_Permissive_Run AND bSafety_Circuits_Healthy THEN
            nPackML_PrevState := 1;
            nPackML_State := 15; (* CLEARING *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    2: (* State 2: STARTING — Initializing hydraulic power units & cooling systems *)
        nPackML_State_Out := 2;
        IF (rRoof_CoolingFlow_m3_h > 300.0) AND (rFilt_Plug1_Press_bar > 2.0) AND (nPackML_DwellTimer_ms >= 1500) THEN
            nPackML_PrevState := 2;
            nPackML_State := 3; (* IDLE *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    3: (* State 3: IDLE — Ready for ladle car arrival and heat recipe dispatch *)
        nPackML_State_Out := 3;
        IF bPackML_Start_Cmd AND bLadleCar_InPosition_ChA AND bLadleCar_InPosition_ChB THEN
            nPackML_PrevState := 3;
            nPackML_State := 10; (* EXECUTE *)
            nPackML_DwellTimer_ms := 0;
            nMetallurgical_Phase := 1;
            nPhase_DwellTimer_ms := 0;
            rPhase_EnergyAccum_kWh := 0.0;
            rTotal_Heat_Energy_kWh := 0.0;
        END_IF;
        IF bPackML_Stop_Cmd THEN
            nPackML_PrevState := 3;
            nPackML_State := 16; (* STOPPING *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    4: (* State 4: SUSPENDING — External pause requested, softening arc *)
        nPackML_State_Out := 4;
        rMast1_ServoFlow_Pct := 15.0; (* Raise electrodes slightly *)
        rMast2_ServoFlow_Pct := 15.0;
        rMast3_ServoFlow_Pct := 15.0;
        IF nPackML_DwellTimer_ms >= 2000 THEN
            nPackML_PrevState := 4;
            nPackML_State := 5; (* SUSPENDED *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    5: (* State 5: SUSPENDED — Holding at low argon purge without arc *)
        nPackML_State_Out := 5;
        rPlug1_ArgonFlow_Cmd_Nm3_h := 8.0;
        rPlug2_ArgonFlow_Cmd_Nm3_h := 8.0;
        IF bPackML_Start_Cmd THEN
            nPackML_PrevState := 5;
            nPackML_State := 6; (* UNSUSPENDING *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    6: (* State 6: UNSUSPENDING — Re-establishing arc and restoring setpoints *)
        nPackML_State_Out := 6;
        IF nPackML_DwellTimer_ms >= 1500 THEN
            nPackML_PrevState := 6;
            nPackML_State := 10; (* Back to EXECUTE *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    7: (* State 7: HOLDING — Operator commanded thermal holding pattern *)
        nPackML_State_Out := 7;
        IF nPackML_DwellTimer_ms >= 1000 THEN
            nPackML_PrevState := 7;
            nPackML_State := 8; (* HELD *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    8: (* State 8: HELD — Low power arc holding tap 6, gentle rinse bubbling *)
        nPackML_State_Out := 8;
        rPlug1_ArgonFlow_Cmd_Nm3_h := 12.0;
        rPlug2_ArgonFlow_Cmd_Nm3_h := 12.0;
        IF bPackML_Unhold_Cmd THEN
            nPackML_PrevState := 8;
            nPackML_State := 9; (* UNHOLDING *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    9: (* State 9: UNHOLDING — Ramping back to execution schedule *)
        nPackML_State_Out := 9;
        IF nPackML_DwellTimer_ms >= 1000 THEN
            nPackML_PrevState := 9;
            nPackML_State := 10; (* Back to EXECUTE *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    10: (* State 10: EXECUTE — 12-Stage Metallurgical Secondary Refining Sequence *)
        nPackML_State_Out := 10;
        IF bPackML_Hold_Cmd THEN
            nPackML_PrevState := 10;
            nPackML_State := 7; (* HOLDING *)
            nPackML_DwellTimer_ms := 0;
        END_IF;
        IF bPackML_Stop_Cmd THEN
            nPackML_PrevState := 10;
            nPackML_State := 16; (* STOPPING *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

        (* --- 12-STAGE METALLURGICAL SUB-PHASE SEQUENCER --- *)
        CASE nMetallurgical_Phase OF
            1: (* Phase 1: LADLE CAR IN-POSITION & ARGON QUICK-CONNECT *)
                nMetallurgical_Phase_Out := 1;
                rPlug1_ArgonFlow_Cmd_Nm3_h := 10.0; (* Pre-purge flow *)
                rPlug2_ArgonFlow_Cmd_Nm3_h := 10.0;
                IF bLadleCar_InPosition_ChA AND bLadleCar_InPosition_ChB AND bArgon_QuickCoupler_Locked AND (rFilt_Plug1_Press_bar > 2.5) THEN
                    IF nPhase_DwellTimer_ms >= 10000 THEN (* 10 s confirmation *)
                        nMetallurgical_PrevPhase := 1;
                        nMetallurgical_Phase := 2; (* Roof Lowering *)
                        nPhase_DwellTimer_ms := 0;
                    END_IF;
                END_IF;

            2: (* Phase 2: WATER-COOLED ROOF LOWERING & FUME EXTRACTION HOOD SEAL *)
                nMetallurgical_Phase_Out := 2;
                IF bRoof_LoweredSealed_ChA AND bRoof_LoweredSealed_ChB AND (rRoof_CoolingFlow_m3_h > 350.0) AND (rFumeHood_DraftPress_mbar < -0.5) THEN
                    IF nPhase_DwellTimer_ms >= 8000 THEN
                        nMetallurgical_PrevPhase := 2;
                        nMetallurgical_Phase := 3; (* Initial Dip *)
                        nPhase_DwellTimer_ms := 0;
                    END_IF;
                END_IF;

            3: (* Phase 3: INITIAL TEMPERATURE DIP & CELOX OXYGEN SAMPLING *)
                nMetallurgical_Phase_Out := 3;
                rPlug1_ArgonFlow_Cmd_Nm3_h := 25.0; (* Moderate bath mixing for temperature probe *)
                rPlug2_ArgonFlow_Cmd_Nm3_h := 25.0;
                IF (rVoted_Dip_Temp_degC > 1520.0) AND (rVoted_Dip_Temp_degC < 1670.0) THEN
                    IF nPhase_DwellTimer_ms >= 15000 THEN (* Probe measurement complete *)
                        nMetallurgical_PrevPhase := 3;
                        nMetallurgical_Phase := 4; (* Soft Arc Ignition *)
                        nPhase_DwellTimer_ms := 0;
                    END_IF;
                END_IF;

            4: (* Phase 4: ELECTRODE SOFT ARC IGNITION & TRANSFORMER TAP RAMP-UP *)
                nMetallurgical_Phase_Out := 4;
                bTransformer_VacuumBreaker_Trip := FALSE; (* Close primary breaker *)
                IF (rFilt_PhaseA_Current_kA > 15.0) AND (rFilt_PhaseB_Current_kA > 15.0) AND (rFilt_PhaseC_Current_kA > 15.0) THEN
                    IF nPhase_DwellTimer_ms >= 12000 THEN (* Stable arc column established *)
                        nMetallurgical_PrevPhase := 4;
                        nMetallurgical_Phase := 5; (* Slag Liquefaction *)
                        nPhase_DwellTimer_ms := 0;
                    END_IF;
                END_IF;

            5: (* Phase 5: DYNAMIC POWER RAMP & SLAG LIQUEFACTION *)
                nMetallurgical_Phase_Out := 5;
                IF (rPhase_EnergyAccum_kWh >= 1200.0) OR (nPhase_DwellTimer_ms >= 180000) THEN (* 3 min slag melting *)
                    nMetallurgical_PrevPhase := 5;
                    nMetallurgical_Phase := 6; (* Desulfurization Boil *)
                    nPhase_DwellTimer_ms := 0;
                END_IF;

            6: (* Phase 6: ARGON HIGH-FLOW DESULFURIZATION BOILING *)
                nMetallurgical_Phase_Out := 6;
                rPlug1_ArgonFlow_Cmd_Nm3_h := 55.0; (* Total 110 Nm3/h violent plume boil *)
                rPlug2_ArgonFlow_Cmd_Nm3_h := 55.0;
                IF (rEst_SteelSulfur_Pct <= 0.0060) OR (nPhase_DwellTimer_ms >= 360000) THEN (* 6 min boil *)
                    nMetallurgical_PrevPhase := 6;
                    nMetallurgical_Phase := 7; (* Flux Addition *)
                    nPhase_DwellTimer_ms := 0;
                END_IF;

            7: (* Phase 7: AUTOMATED SYNTHETIC SLAG / LIME ADDITION & BASICITY CONDITIONING *)
                nMetallurgical_Phase_Out := 7;
                IF nPhase_DwellTimer_ms < 20000 THEN
                    bHopper_Lime_Discharge := TRUE;
                    bHopper_Dolo_Discharge := TRUE;
                    bHopper_CaF2_Discharge := FALSE;
                ELSIF nPhase_DwellTimer_ms < 35000 THEN
                    bHopper_Lime_Discharge := FALSE;
                    bHopper_Dolo_Discharge := FALSE;
                    bHopper_CaF2_Discharge := TRUE;
                ELSE
                    bHopper_Lime_Discharge := FALSE;
                    bHopper_Dolo_Discharge := FALSE;
                    bHopper_CaF2_Discharge := FALSE;
                    IF (rSlag_Basicity_B2 >= 3.20) AND (nPhase_DwellTimer_ms >= 45000) THEN
                        nMetallurgical_PrevPhase := 7;
                        nMetallurgical_Phase := 8; (* Micro-Alloying *)
                        nPhase_DwellTimer_ms := 0;
                    END_IF;
                END_IF;

            8: (* Phase 8: SECONDARY MICRO-ALLOYING WIRE INJECTION (Al, CaSi, C, FeB) *)
                nMetallurgical_Phase_Out := 8;
                rPlug1_ArgonFlow_Cmd_Nm3_h := 20.0; (* Moderate stirring to assimilate wire *)
                rPlug2_ArgonFlow_Cmd_Nm3_h := 20.0;
                IF nPhase_DwellTimer_ms < 25000 THEN
                    bWireFeeder1_Run := TRUE;  (* Al deoxidation wire *)
                    rWireFeeder1_Speed_Cmd_m_min := 180.0;
                ELSIF nPhase_DwellTimer_ms < 45000 THEN
                    bWireFeeder1_Run := FALSE;
                    rWireFeeder1_Speed_Cmd_m_min := 0.0;
                    bWireFeeder2_Run := TRUE;  (* CaSi modification wire *)
                    rWireFeeder2_Speed_Cmd_m_min := 150.0;
                ELSIF nPhase_DwellTimer_ms < 60000 THEN
                    bWireFeeder2_Run := FALSE;
                    rWireFeeder2_Speed_Cmd_m_min := 0.0;
                    bWireFeeder3_Run := TRUE;  (* Carbon graphite trim wire *)
                    rWireFeeder3_Speed_Cmd_m_min := 120.0;
                ELSE
                    bWireFeeder3_Run := FALSE;
                    rWireFeeder3_Speed_Cmd_m_min := 0.0;
                    IF nPhase_DwellTimer_ms >= 75000 THEN
                        nMetallurgical_PrevPhase := 8;
                        nMetallurgical_Phase := 9; (* Homogenization Rinse *)
                        nPhase_DwellTimer_ms := 0;
                    END_IF;
                END_IF;

            9: (* Phase 9: THERMAL & CHEMICAL HOMOGENIZATION SOFT BUBBLING RINSE *)
                nMetallurgical_Phase_Out := 9;
                rPlug1_ArgonFlow_Cmd_Nm3_h := 12.0; (* Gentle rinse for inclusion flotation *)
                rPlug2_ArgonFlow_Cmd_Nm3_h := 12.0;
                bPlug1_RinseFlow_Active := TRUE;
                bPlug2_RinseFlow_Active := TRUE;
                IF (nPhase_DwellTimer_ms >= 180000) AND (ABS(rEst_SteelTemp_degC - rTarget_Tapping_Temp_degC) <= 3.0) THEN
                    nMetallurgical_PrevPhase := 9;
                    nMetallurgical_Phase := 10; (* Verification Dip *)
                    nPhase_DwellTimer_ms := 0;
                END_IF;

            10: (* Phase 10: FINAL CHEMISTRY VERIFICATION DIP & TEMPERATURE VALIDATION *)
                nMetallurgical_Phase_Out := 10;
                IF (rVoted_Dip_Temp_degC >= 1617.0) AND (rVoted_Dip_Temp_degC <= 1623.0) AND (rEst_SteelSulfur_Pct <= rTarget_Max_Sulfur_Pct) THEN
                    IF nPhase_DwellTimer_ms >= 20000 THEN (* Verification dip stable *)
                        nMetallurgical_PrevPhase := 10;
                        nMetallurgical_Phase := 11; (* Electrode Park *)
                        nPhase_DwellTimer_ms := 0;
                    END_IF;
                END_IF;

            11: (* Phase 11: ELECTRODE MAST FULL RETRACT TO UPPER PARK POSITION *)
                nMetallurgical_Phase_Out := 11;
                bTransformer_VacuumBreaker_Trip := TRUE; (* Open 33 kV circuit breaker *)
                rMast1_ServoFlow_Pct := 65.0; (* Fast raise to park *)
                rMast2_ServoFlow_Pct := 65.0;
                rMast3_ServoFlow_Pct := 65.0;
                IF (rVoted_Mast1_Pos_mm > 3100.0) AND (rVoted_Mast2_Pos_mm > 3100.0) AND (rVoted_Mast3_Pos_mm > 3100.0) THEN
                    IF nPhase_DwellTimer_ms >= 15000 THEN
                        nMetallurgical_PrevPhase := 11;
                        nMetallurgical_Phase := 12; (* Ladle Outfeed *)
                        nPhase_DwellTimer_ms := 0;
                    END_IF;
                END_IF;

            12: (* Phase 12: LADLE CAR OUTFEED HANDSHAKE TO CONTINUOUS CASTER *)
                nMetallurgical_Phase_Out := 12;
                rMast1_ServoFlow_Pct := 0.0;
                rMast2_ServoFlow_Pct := 0.0;
                rMast3_ServoFlow_Pct := 0.0;
                bLRF_Cycle_Complete := TRUE;
                IF nPhase_DwellTimer_ms >= 10000 THEN
                    nPackML_PrevState := 10;
                    nPackML_State := 11; (* COMPLETING *)
                    nPackML_DwellTimer_ms := 0;
                END_IF;
        END_CASE;

    11: (* State 11: COMPLETING — Updating heat record & SPC buffers *)
        nPackML_State_Out := 11;
        IF nPackML_DwellTimer_ms >= 1500 THEN
            nPackML_PrevState := 11;
            nPackML_State := 12; (* COMPLETE *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    12: (* State 12: COMPLETE — Awaiting operator acknowledgement & new ladle arrival *)
        nPackML_State_Out := 12;
        IF bPackML_Reset_Cmd THEN
            nPackML_PrevState := 12;
            nPackML_State := 17; (* RESETTING *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    13: (* State 13: ABORTING — Emergency de-energization & safe park sequence *)
        nPackML_State_Out := 13;
        bTransformer_VacuumBreaker_Trip := TRUE;
        rMast1_ServoFlow_Pct := 40.0; (* Safety retract *)
        rMast2_ServoFlow_Pct := 40.0;
        rMast3_ServoFlow_Pct := 40.0;
        bWireFeeder1_Run := FALSE;
        bWireFeeder2_Run := FALSE;
        bWireFeeder3_Run := FALSE;
        bWireFeeder4_Run := FALSE;
        bHopper_Lime_Discharge := FALSE;
        bHopper_Dolo_Discharge := FALSE;
        bHopper_CaF2_Discharge := FALSE;
        IF nPackML_DwellTimer_ms >= 3000 THEN
            nPackML_PrevState := 13;
            nPackML_State := 14; (* ABORTED *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    14: (* State 14: ABORTED — Machine safe standstill, awaiting fault clearance *)
        nPackML_State_Out := 14;
        rMast1_ServoFlow_Pct := 0.0;
        rMast2_ServoFlow_Pct := 0.0;
        rMast3_ServoFlow_Pct := 0.0;
        IF bPackML_Reset_Cmd AND (NOT bSIF_EmergencyDump_Latched) AND bSafety_Circuits_Healthy THEN
            nPackML_PrevState := 14;
            nPackML_State := 15; (* CLEARING *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    15: (* State 15: CLEARING — Resetting fault latches and verifying sensors *)
        nPackML_State_Out := 15;
        bAlarm_SteelTemp_HH_Latched := FALSE;
        bAlarm_SteelTemp_LL_Latched := FALSE;
        bAlarm_ArcCurrent_HH_Latched := FALSE;
        bAlarm_Plug1_Clog_Latched := FALSE;
        bAlarm_Plug2_Clog_Latched := FALSE;
        bAlarm_Plug1_Breakout_Latched := FALSE;
        bAlarm_Plug2_Breakout_Latched := FALSE;
        bAlarm_RoofDeltaT_HH_Latched := FALSE;
        bAlarm_RoofFlow_LL_Latched := FALSE;
        bAlarm_HydSupply_LL_Latched := FALSE;
        bLRF_Alarm_Summary := FALSE;
        IF nPackML_DwellTimer_ms >= 2000 THEN
            nPackML_PrevState := 15;
            nPackML_State := 1; (* STOPPED *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    16: (* State 16: STOPPING — Controlled ramp-down of power and stirring *)
        nPackML_State_Out := 16;
        bTransformer_VacuumBreaker_Trip := TRUE;
        rMast1_ServoFlow_Pct := 20.0;
        rMast2_ServoFlow_Pct := 20.0;
        rMast3_ServoFlow_Pct := 20.0;
        IF nPackML_DwellTimer_ms >= 2500 THEN
            nPackML_PrevState := 16;
            nPackML_State := 1; (* STOPPED *)
            nPackML_DwellTimer_ms := 0;
        END_IF;

    17: (* State 17: RESETTING — Re-arming machine for next production heat *)
        nPackML_State_Out := 17;
        bLRF_Cycle_Complete := FALSE;
        IF nPackML_DwellTimer_ms >= 1500 THEN
            nPackML_PrevState := 17;
            nPackML_State := 3; (* IDLE *)
            nPackML_DwellTimer_ms := 0;
        END_IF;
END_CASE;


(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE               *)
(* ==================================================================================================== *)

dwAlarmWord1 := 16#00000000;
dwAlarmWord2 := 16#00000000;
dwAlarmWord3 := 16#00000000;
dwAlarmWord4 := 16#00000000;
dwAlarmWord5 := 16#00000000;
dwAlarmWord6 := 16#00000000;
dwAlarmWord7 := 16#00000000;
dwAlarmWord8 := 16#00000000;

(* --- ALARM GROUP 1: MOLTEN STEEL BATH TEMPERATURE --- *)
(* High-High (HH): Severe refractory dissolution & burn-through hazard (> 1680.0 deg C) *)
IF rEst_SteelTemp_degC >= rAlarm_SteelTemp_HH_degC THEN
    nDebounce_SteelTemp_HH_ms := nDebounce_SteelTemp_HH_ms + 10;
    IF nDebounce_SteelTemp_HH_ms >= 500 THEN (* 500 ms debounce *)
        bAlarm_SteelTemp_HH_Latched := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord6 := dwAlarmWord6 OR 16#00000001;
    END_IF;
ELSIF rEst_SteelTemp_degC < (rAlarm_SteelTemp_HH_degC - rAlarm_SteelTemp_Hyst_degC) THEN
    nDebounce_SteelTemp_HH_ms := 0;
END_IF;

(* High (H): Power reduction advisory (> 1645.0 deg C) *)
IF (rEst_SteelTemp_degC >= rAlarm_SteelTemp_H_degC) AND (rEst_SteelTemp_degC < rAlarm_SteelTemp_HH_degC) THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000002;
END_IF;

(* Low-Low (LL): Liquidus skulling & nozzle freezing hazard (< 1530.0 deg C) *)
IF rEst_SteelTemp_degC <= rAlarm_SteelTemp_LL_degC THEN
    nDebounce_SteelTemp_LL_ms := nDebounce_SteelTemp_LL_ms + 10;
    IF nDebounce_SteelTemp_LL_ms >= 1000 THEN
        bAlarm_SteelTemp_LL_Latched := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord6 := dwAlarmWord6 OR 16#00000004;
    END_IF;
ELSIF rEst_SteelTemp_degC > (rAlarm_SteelTemp_LL_degC + rAlarm_SteelTemp_Hyst_degC) THEN
    nDebounce_SteelTemp_LL_ms := 0;
END_IF;

(* Low (L): Pre-heating required advisory (< 1560.0 deg C) *)
IF (rEst_SteelTemp_degC <= rAlarm_SteelTemp_L_degC) AND (rEst_SteelTemp_degC > rAlarm_SteelTemp_LL_degC) THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000008;
END_IF;

(* --- ALARM GROUP 2: TRANSFORMER SECONDARY PHASE OVERCURRENT --- *)
(* PhaseA (Mast 1) High-High (HH): Instantaneous overcurrent trip (> 55.0 kA) *)
IF rFilt_PhaseA_Current_kA >= rAlarm_ArcCurrent_HH_kA THEN
    nDebounce_ArcCurrent_HH_ms := nDebounce_ArcCurrent_HH_ms + 10;
    IF nDebounce_ArcCurrent_HH_ms >= 100 THEN (* 100 ms fast trip *)
        bAlarm_ArcCurrent_HH_Latched := TRUE;
        bTransformer_VacuumBreaker_Trip := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000010;
    END_IF;
ELSIF rFilt_PhaseA_Current_kA < (rAlarm_ArcCurrent_HH_kA - rAlarm_ArcCurrent_Hyst_kA) THEN
    nDebounce_ArcCurrent_HH_ms := 0;
END_IF;

(* PhaseA High (H): Thermal warning (> 48.0 kA) *)
IF (rFilt_PhaseA_Current_kA >= rAlarm_ArcCurrent_H_kA) AND (rFilt_PhaseA_Current_kA < rAlarm_ArcCurrent_HH_kA) THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000020;
END_IF;

(* PhaseB (Mast 2) High-High (HH): Instantaneous overcurrent trip (> 55.0 kA) *)
IF rFilt_PhaseB_Current_kA >= rAlarm_ArcCurrent_HH_kA THEN
    nDebounce_ArcCurrent_HH_ms := nDebounce_ArcCurrent_HH_ms + 10;
    IF nDebounce_ArcCurrent_HH_ms >= 100 THEN (* 100 ms fast trip *)
        bAlarm_ArcCurrent_HH_Latched := TRUE;
        bTransformer_VacuumBreaker_Trip := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000040;
    END_IF;
ELSIF rFilt_PhaseB_Current_kA < (rAlarm_ArcCurrent_HH_kA - rAlarm_ArcCurrent_Hyst_kA) THEN
    nDebounce_ArcCurrent_HH_ms := 0;
END_IF;

(* PhaseB High (H): Thermal warning (> 48.0 kA) *)
IF (rFilt_PhaseB_Current_kA >= rAlarm_ArcCurrent_H_kA) AND (rFilt_PhaseB_Current_kA < rAlarm_ArcCurrent_HH_kA) THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000080;
END_IF;

(* PhaseC (Mast 3) High-High (HH): Instantaneous overcurrent trip (> 55.0 kA) *)
IF rFilt_PhaseC_Current_kA >= rAlarm_ArcCurrent_HH_kA THEN
    nDebounce_ArcCurrent_HH_ms := nDebounce_ArcCurrent_HH_ms + 10;
    IF nDebounce_ArcCurrent_HH_ms >= 100 THEN (* 100 ms fast trip *)
        bAlarm_ArcCurrent_HH_Latched := TRUE;
        bTransformer_VacuumBreaker_Trip := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000100;
    END_IF;
ELSIF rFilt_PhaseC_Current_kA < (rAlarm_ArcCurrent_HH_kA - rAlarm_ArcCurrent_Hyst_kA) THEN
    nDebounce_ArcCurrent_HH_ms := 0;
END_IF;

(* PhaseC High (H): Thermal warning (> 48.0 kA) *)
IF (rFilt_PhaseC_Current_kA >= rAlarm_ArcCurrent_H_kA) AND (rFilt_PhaseC_Current_kA < rAlarm_ArcCurrent_HH_kA) THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000200;
END_IF;

(* --- ALARM GROUP 3: POROUS REFRACTORY PLUG PRESSURE ANOMALIES --- *)
(* Plug1 High-High (HH): Porous plug refractory infiltration / blockage (> 18.0 bar) *)
IF rFilt_Plug1_Press_bar >= rAlarm_PlugPress_HH_bar THEN
    nDebounce_PlugPress_HH_ms := nDebounce_PlugPress_HH_ms + 10;
    IF nDebounce_PlugPress_HH_ms >= 1500 THEN
        bAlarm_Plug1_Clog_Latched := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord3 := dwAlarmWord3 OR 16#00000001;
    END_IF;
ELSIF rFilt_Plug1_Press_bar < (rAlarm_PlugPress_HH_bar - rAlarm_PlugPress_Hyst_bar) THEN
    nDebounce_PlugPress_HH_ms := 0;
END_IF;

(* Plug1 Low-Low (LL): Molten steel breakout hazard (< 1.5 bar with positive flow) *)
IF (rFilt_Plug1_Press_bar <= rAlarm_PlugPress_LL_bar) AND (rPlug1_Argon_Flow_Nm3_h > 5.0) THEN
    nDebounce_PlugPress_LL_ms := nDebounce_PlugPress_LL_ms + 10;
    IF nDebounce_PlugPress_LL_ms >= 500 THEN
        bAlarm_Plug1_Breakout_Latched := TRUE;
        bPlug1_EmergencyN2_Trip := TRUE; (* Fast emergency N2 blast to push back steel *)
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord3 := dwAlarmWord3 OR 16#00000002;
    END_IF;
ELSIF rFilt_Plug1_Press_bar > (rAlarm_PlugPress_LL_bar + rAlarm_PlugPress_Hyst_bar) THEN
    nDebounce_PlugPress_LL_ms := 0;
END_IF;

(* Plug2 High-High (HH): Porous plug refractory infiltration / blockage (> 18.0 bar) *)
IF rFilt_Plug2_Press_bar >= rAlarm_PlugPress_HH_bar THEN
    nDebounce_PlugPress_HH_ms := nDebounce_PlugPress_HH_ms + 10;
    IF nDebounce_PlugPress_HH_ms >= 1500 THEN
        bAlarm_Plug2_Clog_Latched := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord3 := dwAlarmWord3 OR 16#00000004;
    END_IF;
ELSIF rFilt_Plug2_Press_bar < (rAlarm_PlugPress_HH_bar - rAlarm_PlugPress_Hyst_bar) THEN
    nDebounce_PlugPress_HH_ms := 0;
END_IF;

(* Plug2 Low-Low (LL): Molten steel breakout hazard (< 1.5 bar with positive flow) *)
IF (rFilt_Plug2_Press_bar <= rAlarm_PlugPress_LL_bar) AND (rPlug2_Argon_Flow_Nm3_h > 5.0) THEN
    nDebounce_PlugPress_LL_ms := nDebounce_PlugPress_LL_ms + 10;
    IF nDebounce_PlugPress_LL_ms >= 500 THEN
        bAlarm_Plug2_Breakout_Latched := TRUE;
        bPlug2_EmergencyN2_Trip := TRUE; (* Fast emergency N2 blast to push back steel *)
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord3 := dwAlarmWord3 OR 16#00000008;
    END_IF;
ELSIF rFilt_Plug2_Press_bar > (rAlarm_PlugPress_LL_bar + rAlarm_PlugPress_Hyst_bar) THEN
    nDebounce_PlugPress_LL_ms := 0;
END_IF;

(* --- ALARM GROUP 4: WATER-COOLED ROOF COOLING SAFETY --- *)
rTemp_Calc1 := rVoted_Roof_OutletTemp_degC - rVoted_Roof_InletTemp_degC; (* Delta-T *)
IF rTemp_Calc1 >= rAlarm_RoofDeltaT_HH_degC THEN
    nDebounce_RoofDeltaT_HH_ms := nDebounce_RoofDeltaT_HH_ms + 10;
    IF nDebounce_RoofDeltaT_HH_ms >= 500 THEN
        bAlarm_RoofDeltaT_HH_Latched := TRUE;
        bRoof_Cooling_Fault_Trip := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord4 := dwAlarmWord4 OR 16#00000001;
    END_IF;
ELSIF rTemp_Calc1 < (rAlarm_RoofDeltaT_HH_degC - rAlarm_RoofDeltaT_Hyst_degC) THEN
    nDebounce_RoofDeltaT_HH_ms := 0;
END_IF;

IF (rTemp_Calc1 >= rAlarm_RoofDeltaT_H_degC) AND (rTemp_Calc1 < rAlarm_RoofDeltaT_HH_degC) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002;
END_IF;

(* Low-Low Cooling Water Flow Rate Collapse (< 280.0 m3/h) *)
IF rRoof_CoolingFlow_m3_h <= rAlarm_RoofFlow_LL_m3_h THEN
    nDebounce_RoofFlow_LL_ms := nDebounce_RoofFlow_LL_ms + 10;
    IF nDebounce_RoofFlow_LL_ms >= 200 THEN
        bAlarm_RoofFlow_LL_Latched := TRUE;
        bRoof_Cooling_Fault_Trip := TRUE;
        bTransformer_VacuumBreaker_Trip := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord4 := dwAlarmWord4 OR 16#00000004;
    END_IF;
ELSIF rRoof_CoolingFlow_m3_h > (rAlarm_RoofFlow_LL_m3_h + 15.0) THEN
    nDebounce_RoofFlow_LL_ms := 0;
END_IF;

(* --- ALARM GROUP 5: VACUUM CHAMBER LEAK & DEGASSING ALARMS --- *)
IF (nMetallurgical_Phase = 6) AND (rFilt_Vacuum_mbar > 250.0) THEN
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; (* Vacuum loss during deep degassing *)
END_IF;
IF rSteamEjector_Stage1_Press_mbar > 120.0 THEN
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; (* Stage 1 ejector stall *)
END_IF;

(* --- ALARM GROUP 6: HYDRAULIC POWER UNIT ALARMS --- *)
IF rHydraulic_Supply_Press_bar <= rAlarm_HydSupply_LL_bar THEN
    nDebounce_HydSupply_LL_ms := nDebounce_HydSupply_LL_ms + 10;
    IF nDebounce_HydSupply_LL_ms >= 300 THEN
        bAlarm_HydSupply_LL_Latched := TRUE;
        bMast_EmergencyFreeze := TRUE;
        bLRF_Alarm_Summary := TRUE;
        dwAlarmWord2 := dwAlarmWord2 OR 16#00000010;
    END_IF;
ELSIF rHydraulic_Supply_Press_bar > (rAlarm_HydSupply_LL_bar + 5.0) THEN
    nDebounce_HydSupply_LL_ms := 0;
END_IF;

IF rHydraulic_Supply_Press_bar >= rAlarm_HydSupply_HH_bar THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; (* Pressure relief pop *)
END_IF;
IF rHydraulic_OilTemp_degC > 65.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; (* Oil overheat warning *)
END_IF;

(* --- ALARM GROUP 7: CORED-WIRE FEEDER OVERLOAD & SPOOL EMPTY --- *)
IF bWire1_Jam_Detected THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
IF bWire1_Spool_Empty THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;
IF bWire2_Jam_Detected THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;
IF bWire2_Spool_Empty THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000008; END_IF;
IF bWire3_Jam_Detected THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000010; END_IF;
IF bWire3_Spool_Empty THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000020; END_IF;
IF bWire4_Jam_Detected THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000040; END_IF;
IF bWire4_Spool_Empty THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000080; END_IF;

(* --- ALARM GROUP 8: SAFETY FIELD INTRUSIONS & PLATFORM INTERLOCKS --- *)
IF NOT bLaserScanner_Field1_Clear THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF NOT bLaserScanner_Field2_Clear THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF (NOT bLadleCar_InPosition_ChA) OR (NOT bLadleCar_InPosition_ChB) THEN
    IF nPackML_State = 10 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;
END_IF;

(* --- ALARM ACKNOWLEDGE & RESET LOGIC --- *)
IF bFault_Acknowledge THEN
    IF NOT (rEst_SteelTemp_degC >= rAlarm_SteelTemp_HH_degC) THEN bAlarm_SteelTemp_HH_Latched := FALSE; END_IF;
    IF NOT (rEst_SteelTemp_degC <= rAlarm_SteelTemp_LL_degC) THEN bAlarm_SteelTemp_LL_Latched := FALSE; END_IF;
    IF NOT (rFilt_PhaseA_Current_kA >= rAlarm_ArcCurrent_HH_kA) THEN bAlarm_ArcCurrent_HH_Latched := FALSE; END_IF;
    IF NOT (rFilt_Plug1_Press_bar >= rAlarm_PlugPress_HH_bar) THEN bAlarm_Plug1_Clog_Latched := FALSE; END_IF;
    IF NOT (rFilt_Plug2_Press_bar >= rAlarm_PlugPress_HH_bar) THEN bAlarm_Plug2_Clog_Latched := FALSE; END_IF;
    IF NOT (rRoof_CoolingFlow_m3_h <= rAlarm_RoofFlow_LL_m3_h) THEN bAlarm_RoofFlow_LL_Latched := FALSE; END_IF;
    IF NOT (rHydraulic_Supply_Press_bar <= rAlarm_HydSupply_LL_bar) THEN bAlarm_HydSupply_LL_Latched := FALSE; END_IF;
    IF (dwAlarmWord1 = 0) AND (dwAlarmWord2 = 0) AND (dwAlarmWord3 = 0) AND (dwAlarmWord4 = 0) AND
       (dwAlarmWord5 = 0) AND (dwAlarmWord6 = 0) AND (dwAlarmWord7 = 0) AND (dwAlarmWord8 = 0) THEN
        bLRF_Alarm_Summary := FALSE;
    END_IF;
END_IF;


(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* ==================================================================================================== *)

(* --- SIF 1: DUAL-CHANNEL EMERGENCY STOP SAFETY LOOP (CAT 4 / PL e) --- *)
IF (NOT bMaster_EmergencyStop_ChA) OR (NOT bMaster_EmergencyStop_ChB) THEN
    bSIF_EStop_Tripped := TRUE;
    bSIF_EmergencyDump_Latched := TRUE;
    bTransformer_VacuumBreaker_Trip := TRUE;
    bMast_EmergencyFreeze := TRUE;
    bSafety_Circuits_Healthy := FALSE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000010;
END_IF;
(* Cross-channel discrepancy timer between loop A and loop B *)
IF (bMaster_EmergencyStop_ChA XOR bMaster_EmergencyStop_ChB) THEN
    nSIF_Discrepancy_Timer_ms := nSIF_Discrepancy_Timer_ms + 10;
    IF nSIF_Discrepancy_Timer_ms >= 100 THEN (* 100 ms discrepancy limit *)
        bSIF_EmergencyDump_Latched := TRUE;
        bSafety_Circuits_Healthy := FALSE;
        dwAlarmWord8 := dwAlarmWord8 OR 16#00000020; (* E-Stop contact discrepancy *)
    END_IF;
ELSE
    nSIF_Discrepancy_Timer_ms := 0;
END_IF;

(* --- SIF 2: LADLE CAR REFINING PIT POSITION LOCK (CAT 4 / PL e) --- *)
IF (bLadleCar_InPosition_ChA XOR bLadleCar_InPosition_ChB) THEN
    bSIF_LadleCar_Lock_Tripped := TRUE;
    bTransformer_VacuumBreaker_Trip := TRUE;
    bSafety_Circuits_Healthy := FALSE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000040;
END_IF;
IF (nPackML_State = 10) AND ((NOT bLadleCar_InPosition_ChA) OR (NOT bLadleCar_InPosition_ChB)) THEN
    (* Immediate power kill if ladle car departs pit during active refining *)
    bSIF_EmergencyDump_Latched := TRUE;
    bTransformer_VacuumBreaker_Trip := TRUE;
    bMast_EmergencyFreeze := TRUE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000080;
END_IF;

(* --- SIF 3: WATER-COOLED ROOF LOWERED & SAND-SEAL INSERTION (CAT 4 / PL e) --- *)
IF (bRoof_LoweredSealed_ChA XOR bRoof_LoweredSealed_ChB) THEN
    bSIF_Roof_Seal_Tripped := TRUE;
    bTransformer_VacuumBreaker_Trip := TRUE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000100;
END_IF;
IF (nPackML_State = 10) AND (nMetallurgical_Phase >= 4) AND ((NOT bRoof_LoweredSealed_ChA) OR (NOT bRoof_LoweredSealed_ChB)) THEN
    (* Roof lift attempted while arc active: trip transformer instantly *)
    bTransformer_VacuumBreaker_Trip := TRUE;
    bSIF_EmergencyDump_Latched := TRUE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000200;
END_IF;

(* --- SIF 4: LADLE TURRET ROTATION INDEXING LOCK (CAT 4 / PL e) --- *)
IF (bLadleTurret_Locked_ChA XOR bLadleTurret_Locked_ChB) THEN
    bSIF_Turret_Lock_Tripped := TRUE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000400;
END_IF;

(* --- SIF 5: HYDRAULIC MAST ANTI-DROP SAFETY VALVE & DROP-LATCHES (CAT 4 / PL e) --- *)
IF bMast_EmergencyFreeze THEN
    (* Force pilot check valves closed: hydraulic lock prevents 15-ton mast gravity descent *)
    bMast1_HydraulicBrake_Release := FALSE;
    bMast2_HydraulicBrake_Release := FALSE;
    bMast3_HydraulicBrake_Release := FALSE;
    rMast1_ServoFlow_Pct := 0.0;
    rMast2_ServoFlow_Pct := 0.0;
    rMast3_ServoFlow_Pct := 0.0;
END_IF;

(* --- SIF 6: LASER SAFETY SCANNER INTRUSION FIELD (CAT 4 / PL e) --- *)
IF (NOT bLaserScanner_Field1_Clear) OR (NOT bLaserScanner_Field2_Clear) THEN
    bSIF_LaserScanner_Tripped := TRUE;
    (* Operator stepped onto furnace pit platform: inhibit mast movement and power *)
    bTransformer_VacuumBreaker_Trip := TRUE;
    bMast_EmergencyFreeze := TRUE;
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000800;
END_IF;

(* Summary Safety Verification *)
IF bMaster_EmergencyStop_ChA AND bMaster_EmergencyStop_ChB AND
   bLadleCar_InPosition_ChA AND bLadleCar_InPosition_ChB AND
   bRoof_LoweredSealed_ChA AND bRoof_LoweredSealed_ChB AND
   bLaserScanner_Field1_Clear AND bLaserScanner_Field2_Clear AND
   (NOT bRoof_Cooling_Fault_Trip) AND (NOT bMast_EmergencyFreeze) THEN
    bSafety_Circuits_Healthy := TRUE;
ELSE
    bSafety_Circuits_Healthy := FALSE;
END_IF;


(* ==================================================================================================== *)
(* PHASE 7: 32-BIT INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING STATISTICAL PROCESS CONTROL (SPC)       *)
(* ==================================================================================================== *)

(* --- STATUS WORD 1: FURNACE OPERATIONAL STATES & SAFETY PERMISSIVES --- *)
dwStatusWord1 := 16#00000000;
IF bLRF_Permissive_Run THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bCold_Start_Done THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bSafety_Circuits_Healthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF nPackML_State = 10 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* EXECUTE *)
IF NOT bTransformer_VacuumBreaker_Trip THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Breaker Closed *)
IF bRoof_LoweredSealed_ChA AND bRoof_LoweredSealed_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bLadleCar_InPosition_ChA AND bLadleCar_InPosition_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bLadleTurret_Locked_ChA AND bLadleTurret_Locked_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF bArgon_QuickCoupler_Locked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF bVacuumPump_Running THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF bMaster_EmergencyStop_ChA AND bMaster_EmergencyStop_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;
IF bLaserScanner_Field1_Clear AND bLaserScanner_Field2_Clear THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;
IF bLRF_Alarm_Summary THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;
IF bDegraded_Current_Sensors OR bDegraded_Mast_Sensors OR bDegraded_Plug_Sensors THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;
IF bLRF_Cycle_Complete THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;

(* --- STATUS WORD 2: ARC REGULATION & HYDRAULIC MASTS --- *)
dwStatusWord2 := 16#00000000;
IF rTransformer_Power_MW > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF ABS(rMast1_ServoFlow_Pct) > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF ABS(rMast2_ServoFlow_Pct) > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF ABS(rMast3_ServoFlow_Pct) > 1.0 THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF bMast1_HydraulicBrake_Release THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF bMast2_HydraulicBrake_Release THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF bMast3_HydraulicBrake_Release THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF bTapChanger_Raise_Cmd THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;
IF bTapChanger_Lower_Cmd THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF;
IF rHydraulic_Supply_Press_bar > rAlarm_HydSupply_LL_bar THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;

(* --- STATUS WORD 3: ARGON BUBBLING, VACUUM & WIRE FEEDERS --- *)
dwStatusWord3 := 16#00000000;
IF rPlug1_Argon_Flow_Nm3_h > 2.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF rPlug2_Argon_Flow_Nm3_h > 2.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF bPlug1_RinseFlow_Active THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF bPlug2_RinseFlow_Active THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF bWireFeeder1_Run THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF bWireFeeder2_Run THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF bWireFeeder3_Run THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;
IF bWireFeeder4_Run THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF;
IF bHopper_Lime_Discharge THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF;
IF bHopper_Dolo_Discharge THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF;
IF bHopper_CaF2_Discharge THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF;
IF rFilt_Vacuum_mbar < 50.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF;
IF bOES_Data_Valid_Pulse THEN dwStatusWord3 := dwStatusWord3 OR 16#00001000; END_IF;

(* --- STATUS WORD 4: METALLURGICAL SUB-PHASES (1..12) --- *)
dwStatusWord4 := 16#00000000;
IF nMetallurgical_Phase = 1 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF nMetallurgical_Phase = 2 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF nMetallurgical_Phase = 3 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF nMetallurgical_Phase = 4 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF nMetallurgical_Phase = 5 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF nMetallurgical_Phase = 6 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;
IF nMetallurgical_Phase = 7 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;
IF nMetallurgical_Phase = 8 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;
IF nMetallurgical_Phase = 9 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000100; END_IF;
IF nMetallurgical_Phase = 10 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000200; END_IF;
IF nMetallurgical_Phase = 11 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000400; END_IF;
IF nMetallurgical_Phase = 12 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000800; END_IF;

(* --- SECTION 7.2: ROLLING STATISTICAL PROCESS CONTROL (SPC) BUFFER UPDATE --- *)
(* On batch completion, record final tapping metrics into circular 10-heat FIFO *)
IF bLRF_Cycle_Complete AND (nPackML_State = 11) AND (nPackML_DwellTimer_ms = 10) THEN
    aSPC_TappingTemp_Buffer[nSPC_Buffer_Head] := rEst_SteelTemp_degC;
    aSPC_Sulfur_Buffer[nSPC_Buffer_Head] := rEst_SteelSulfur_Pct;
    aSPC_Energy_Buffer[nSPC_Buffer_Head] := rSpecific_Energy_kWh_ton;
    
    nSPC_Buffer_Head := nSPC_Buffer_Head + 1;
    IF nSPC_Buffer_Head > 10 THEN nSPC_Buffer_Head := 1; END_IF;
    nSPC_Heat_Counter := nSPC_Heat_Counter + 1;
    IF nSPC_Valid_Samples < 10 THEN nSPC_Valid_Samples := nSPC_Valid_Samples + 1; END_IF;
END_IF;

(* Continuous rolling SPC Mean, Variance & Standard Deviation calculation *)
IF nSPC_Valid_Samples > 0 THEN
    rSPC_Sum_Temp := 0.0;
    FOR i := 1 TO nSPC_Valid_Samples DO
        rSPC_Sum_Temp := rSPC_Sum_Temp + aSPC_TappingTemp_Buffer[i];
    END_FOR;
    rTappingTemp_Mean_degC := rSPC_Sum_Temp / INT_TO_REAL(nSPC_Valid_Samples);
    
    IF nSPC_Valid_Samples > 1 THEN
        rSPC_SumSqDiff_Temp := 0.0;
        FOR i := 1 TO nSPC_Valid_Samples DO
            rTemp_Calc1 := aSPC_TappingTemp_Buffer[i] - rTappingTemp_Mean_degC;
            rSPC_SumSqDiff_Temp := rSPC_SumSqDiff_Temp + (rTemp_Calc1 * rTemp_Calc1);
        END_FOR;
        rTappingTemp_StdDev_degC := SQRT(rSPC_SumSqDiff_Temp / INT_TO_REAL(nSPC_Valid_Samples - 1));
    ELSE
        rTappingTemp_StdDev_degC := 1.25;
    END_IF;
    
    (* Process capability index Cp and Cpk calculation *)
    IF rTappingTemp_StdDev_degC > 0.10 THEN
        rTappingTemp_Cp := (rUSL_TappingTemp_degC - rLSL_TappingTemp_degC) / (6.0 * rTappingTemp_StdDev_degC);
        rTemp_Calc1 := (rUSL_TappingTemp_degC - rTappingTemp_Mean_degC) / (3.0 * rTappingTemp_StdDev_degC);
        rTemp_Calc2 := (rTappingTemp_Mean_degC - rLSL_TappingTemp_degC) / (3.0 * rTappingTemp_StdDev_degC);
        IF rTemp_Calc1 < rTemp_Calc2 THEN
            rTappingTemp_Cpk := rTemp_Calc1;
        ELSE
            rTappingTemp_Cpk := rTemp_Calc2;
        END_IF;
    END_IF;
END_IF;

(* PLC Scan Counter Increment *)
nScan_Counter := nScan_Counter + 1;

END_FUNCTION_BLOCK