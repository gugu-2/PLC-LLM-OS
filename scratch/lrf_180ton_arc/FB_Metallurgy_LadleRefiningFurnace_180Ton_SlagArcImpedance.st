FUNCTION_BLOCK FB_Metallurgy_LadleRefiningFurnace_180Ton_SlagArcImpedance
(* ==================================================================================================== *)
(* LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — IEC 61131-3 SYNTHETIC BENCHMARK DATASET                  *)
(* CLASSIFICATION: HEAVY COMMERCIAL METALLURGY / SECONDARY STEELMAKING & LADLE REFINING FURNACE (LRF)  *)
(* TARGET ASSET: 180-TON SECONDARY LADLE REFINING FURNACE (LRF) STATION WITH:                         *)
(*   1) 3-PHASE AC ELECTRIC ARC DYNAMIC IMPEDANCE REGULATION (3x 35 MVA TRANSFORMER, 24-TAP OLTC)       *)
(*   2) TRI-ELECTRODE HYDRAULIC MAST SERVO CYLINDER PROPORTIONAL POSITIONING (LVDT FEEDBACK)           *)
(*   3) DYNAMIC SYNTHETIC SLAG BASICITY (B2, B3, LAMBDA) & S/O DEOXIDATION KINETICS OBSERVER          *)
(*   4) DUAL POROUS PLUG DYNAMIC ARGON BOTTOM BUBBLING FLOW/PRESSURE DECOUPLING CONTROL                 *)
(*   5) 6-ZONE LADLE ROOF WATER-COOLED PANEL HEAT FLUX & THERMAL LOSS OBSERVATION (STEFAN-BOLTZMANN)   *)
(*   6) ISO 13849-1 CATEGORY 4 PL e SAFETY DUAL-CHANNEL INTERLOCKS & ARC FAST-TRIP SAFEGUARD           *)
(*   7) RECEDING-HORIZON MODEL PREDICTIVE CONTROL (N=8) WITH UNROLLED PROJECTED GRADIENT DESCENT        *)
(*   8) 17-STAGE DETERMINISTIC PRODUCTION PACKML FSM WITH MULTI-STEP REFINING SEQUENCE                *)
(*   9) ANSI/ISA-18.2 32-CHANNEL MULTI-TIER DEBOUNCED PROCESS ALARMS WITH PRIORITY ESCALATION           *)
(*  10) 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, EVENT RING BUFFER & ROLLING 50-HEAT SPC CPK ANALYTICS   *)
(* DESIGN CAPACITY: 180.0 METRIC TONS LIQUID STEEL | BATH TEMP: 1550..1680 deg C | [S] AIM < 0.003%   *)
(* ==================================================================================================== *)

VAR_INPUT
    (* --- MASTER PLC CLOCK, SYNCHRONIZATION & COMMAND PERMISSIVES --- *)
    bClock_Pulse_1ms              : BOOL;     (* High-resolution master synchronization task clock pulse [ms] *)
    bClock_Pulse_10ms             : BOOL;     (* Fast control loop periodic clock pulse for hydraulic servo [ms] *)
    bClock_Pulse_100ms            : BOOL;     (* Medium thermal and chemical kinetics observer periodic pulse [ms] *)
    bClock_Pulse_1000ms           : BOOL;     (* Slow supervisory, telemetry and SPC update clock pulse [ms] *)
    bReset_Master                 : BOOL;     (* Master warm/cold system reset trigger command [bool] *)
    bAcknowledge_Alarms           : BOOL;     (* ANSI/ISA-18.2 operator alarm acknowledge and silence push-button [bool] *)
    
    (* --- ISO 13849-1 CATEGORY 4 SAFETY DUAL-CHANNEL HARDWARE INTERLOCK SIGNALS --- *)
    bSafety_EStop_ChA             : BOOL;     (* Master emergency stop dual-channel push-button circuit A (NC) [bool] *)
    bSafety_EStop_ChB             : BOOL;     (* Master emergency stop dual-channel push-button circuit B (NC) [bool] *)
    bSafety_Gate_Interlock_ChA    : BOOL;     (* Refining pit and ladle car perimeter interlock fence gate A (NC) [bool] *)
    bSafety_Gate_Interlock_ChB    : BOOL;     (* Refining pit and ladle car perimeter interlock fence gate B (NC) [bool] *)
    bRoof_Hydraulic_Locked_ChA    : BOOL;     (* Ladle roof hydraulic swing/hoist mechanical lock pin engaged loop A [bool] *)
    bRoof_Hydraulic_Locked_ChB    : BOOL;     (* Ladle roof hydraulic swing/hoist mechanical lock pin engaged loop B [bool] *)
    bHydraulic_Pressure_Safe_ChA  : BOOL;     (* Mast hydraulic accumulator safety pressure switch loop A (> 120 bar) [bool] *)
    bHydraulic_Pressure_Safe_ChB  : BOOL;     (* Mast hydraulic accumulator safety pressure switch loop B (> 120 bar) [bool] *)
    bTransformer_Oil_Level_Trip   : BOOL;     (* Furnace transformer Buchholz relay oil level fail-safe trip (NC) [bool] *)
    bTransformer_Pressure_Relief  : BOOL;     (* Furnace transformer sudden overpressure relief valve trip (NC) [bool] *)
    
    (* --- 3-PHASE SECONDARY AC ELECTRICAL SENSORS (2oo3 TMR TRIADS) --- *)
    aPhaseA_Current_CT_kA         : ARRAY[1..3] OF REAL; (* Mast 1 / Phase A secondary AC current Rogowski/CT triad [kA] *)
    aPhaseB_Current_CT_kA         : ARRAY[1..3] OF REAL; (* Mast 2 / Phase B secondary AC current Rogowski/CT triad [kA] *)
    aPhaseC_Current_CT_kA         : ARRAY[1..3] OF REAL; (* Mast 3 / Phase C secondary AC current Rogowski/CT triad [kA] *)
    aPhaseA_Voltage_PT_V          : ARRAY[1..3] OF REAL; (* Phase A electrode-to-bath secondary potential PT sensor triad [V] *)
    aPhaseB_Voltage_PT_V          : ARRAY[1..3] OF REAL; (* Phase B electrode-to-bath secondary potential PT sensor triad [V] *)
    aPhaseC_Voltage_PT_V          : ARRAY[1..3] OF REAL; (* Phase C electrode-to-bath secondary potential PT sensor triad [V] *)
    rPhaseA_ActivePower_MW        : REAL;     (* Phase A measured active power input to secondary arc column [MW] *)
    rPhaseB_ActivePower_MW        : REAL;     (* Phase B measured active power input to secondary arc column [MW] *)
    rPhaseC_ActivePower_MW        : REAL;     (* Phase C measured active power input to secondary arc column [MW] *)
    rTotal_ReactivePower_MVAR     : REAL;     (* 3-Phase aggregate reactive power consumption [MVAR] *)
    nTransformer_Tap_Actual       : INT;      (* Furnace transformer on-load tap changer (OLTC) actual tap position [tap] (1..24) *)
    bTransformer_VCB_Closed       : BOOL;     (* Furnace vacuum circuit breaker high-voltage main status feedback [bool] *)
    rPhaseA_Impedance_SP_mOhm     : REAL;     (* Electrode Phase A target arc impedance setpoint [mOhm] *)
    rPhaseB_Impedance_SP_mOhm     : REAL;     (* Electrode Phase B target arc impedance setpoint [mOhm] *)
    rPhaseC_Impedance_SP_mOhm     : REAL;     (* Electrode Phase C target arc impedance setpoint [mOhm] *)
    
    (* --- TRI-ELECTRODE HYDRAULIC MAST POSITION & PRESSURE TRANSDUCERS (2oo3 TMR) --- *)
    aMast1_Position_LVDT_mm       : ARRAY[1..3] OF REAL; (* Electrode Mast 1 hydraulic cylinder stroke position LVDT triad [mm] *)
    aMast2_Position_LVDT_mm       : ARRAY[1..3] OF REAL; (* Electrode Mast 2 hydraulic cylinder stroke position LVDT triad [mm] *)
    aMast3_Position_LVDT_mm       : ARRAY[1..3] OF REAL; (* Electrode Mast 3 hydraulic cylinder stroke position LVDT triad [mm] *)
    rMast1_Head_Pressure_bar      : REAL;     (* Mast 1 hydraulic cylinder cap/head end working fluid pressure [bar] *)
    rMast1_Rod_Pressure_bar       : REAL;     (* Mast 1 hydraulic cylinder rod end counter-balance line pressure [bar] *)
    rMast2_Head_Pressure_bar      : REAL;     (* Mast 2 hydraulic cylinder cap/head end working fluid pressure [bar] *)
    rMast2_Rod_Pressure_bar       : REAL;     (* Mast 2 hydraulic cylinder rod end counter-balance line pressure [bar] *)
    rMast3_Head_Pressure_bar      : REAL;     (* Mast 3 hydraulic cylinder cap/head end working fluid pressure [bar] *)
    rMast3_Rod_Pressure_bar       : REAL;     (* Mast 3 hydraulic cylinder rod end counter-balance line pressure [bar] *)
    rHydraulic_Supply_Press_bar   : REAL;     (* Servo hydraulic power unit main delivery manifold pressure [bar] *)
    rHydraulic_Return_Press_bar   : REAL;     (* Servo hydraulic return header collection tank pressure [bar] *)
    rHydraulic_Oil_Temp_degC      : REAL;     (* Hydraulic mineral oil reservoir bulk operating fluid temperature [deg C] *)
    
    (* --- DUAL POROUS PLUG BOTTOM ARGON BUBBLING SENSORS (2oo3 TMR) --- *)
    aPorousPlug1_Press_bar        : ARRAY[1..3] OF REAL; (* Ladle bottom porous refractory plug 1 backpressure sensor triad [bar] *)
    aPorousPlug2_Press_bar        : ARRAY[1..3] OF REAL; (* Ladle bottom porous refractory plug 2 backpressure sensor triad [bar] *)
    rPorousPlug1_Argon_Flow_Nm3h  : REAL;     (* Bottom porous plug 1 mass flowmeter actual argon flow rate [Nm3/h] *)
    rPorousPlug2_Argon_Flow_Nm3h  : REAL;     (* Bottom porous plug 2 mass flowmeter actual argon flow rate [Nm3/h] *)
    rArgon_Header_Press_bar       : REAL;     (* High-pressure argon gas supply manifold delivery header pressure [bar] *)
    bEmergency_N2_Backup_Ready    : BOOL;     (* Emergency backup nitrogen purge cylinder bank pressure permissive [bool] *)
    
    (* --- 6-ZONE LADLE ROOF WATER-COOLED PANEL THERMAL SENSORS --- *)
    aRoof_Panel_DeltaT_degC       : ARRAY[1..6, 1..3] OF REAL; (* Water-cooled roof panels 1..6 differential temp RTD triads [deg C] *)
    aRoof_Panel_WaterFlow_m3h     : ARRAY[1..6] OF REAL; (* Water-cooled roof panels 1..6 inlet magnetic flowmeter readings [m3/h] *)
    rRoof_Cooling_Supply_Press_bar: REAL;     (* Cooling water distribution header supply pressure [bar] *)
    rRoof_Cooling_Return_Press_bar: REAL;     (* Cooling water return collection manifold backpressure [bar] *)
    
    (* --- LADLE MASS, SUB-LANCE TEMPERATURE & DISPOSABLE PROBE IMMERSION SENSORS --- *)
    rLadle_Gross_Weight_t         : REAL;     (* Ladle transfer car 4-point shear-beam load cell gross weight [t] *)
    rLadle_Tare_Weight_t          : REAL;     (* Empty ladle steel shell refractory tare weight [t] *)
    rBath_Dip_Temp_degC           : REAL;     (* Sub-lance Pt-Rh 30/6 disposable immersion thermocouple reading [deg C] *)
    bBath_Dip_Valid               : BOOL;     (* Sub-lance thermocouple liquidus plateau stabilization valid flag [bool] *)
    rCelox_EMF_mV                 : REAL;     (* Solid-electrolyte ZrO2 oxygen concentration cell electrochemical EMF [mV] *)
    rCelox_Oxygen_Activity_ppm    : REAL;     (* Dissolved active oxygen chemical concentration in liquid steel bath [ppm] *)
    rCelox_Soluble_Al_Pct         : REAL;     (* Calculated thermodynamic acid-soluble dissolved aluminum content [%] *)
    
    (* --- OPTICAL EMISSION SPECTROMETER (OES) BATH CHEMICAL COMPOSITION --- *)
    rOES_C_Pct                    : REAL;     (* Liquid metal sample carbon concentration by optical emission [%] *)
    rOES_Si_Pct                   : REAL;     (* Liquid metal sample silicon concentration by optical emission [%] *)
    rOES_Mn_Pct                   : REAL;     (* Liquid metal sample manganese concentration by optical emission [%] *)
    rOES_P_Pct                    : REAL;     (* Liquid metal sample phosphorus concentration by optical emission [%] *)
    rOES_S_Pct                    : REAL;     (* Liquid metal sample sulfur concentration by optical emission [%] *)
    rOES_Al_Pct                   : REAL;     (* Liquid metal sample total aluminum concentration by optical emission [%] *)
    rOES_Cr_Pct                   : REAL;     (* Liquid metal sample chromium concentration by optical emission [%] *)
    rOES_Ni_Pct                   : REAL;     (* Liquid metal sample nickel concentration by optical emission [%] *)
    rOES_Mo_Pct                   : REAL;     (* Liquid metal sample molybdenum concentration by optical emission [%] *)
    rOES_Ti_Pct                   : REAL;     (* Liquid metal sample titanium concentration by optical emission [%] *)
    rOES_Ca_Pct                   : REAL;     (* Liquid metal sample calcium concentration by optical emission [%] *)
    rOES_N_ppm                    : REAL;     (* Liquid metal sample dissolved nitrogen content by thermal conductivity [ppm] *)
    
    (* --- SYNTHETIC SLAG ADDITIONS & FLUX INGREDIENTS --- *)
    rBatch_Added_CaO_kg           : REAL;     (* Bulk hopper cumulative lime addition to synthetic slag [kg] *)
    rBatch_Added_SiO2_kg          : REAL;     (* Bulk hopper cumulative quartz/sand addition to synthetic slag [kg] *)
    rBatch_Added_Al2O3_kg         : REAL;     (* Bulk hopper cumulative bauxite/alumina addition to synthetic slag [kg] *)
    rBatch_Added_MgO_kg           : REAL;     (* Bulk hopper cumulative calcined magnesite / doloma addition [kg] *)
    rBatch_Added_CaF2_kg          : REAL;     (* Bulk hopper cumulative fluorspar flux addition to synthetic slag [kg] *)
    
    (* --- PACKML OPERATOR CONTROL COMMANDS --- *)
    bCmd_PackML_Start             : BOOL;     (* PackML operator start heat refining sequence command push-button [bool] *)
    bCmd_PackML_Stop              : BOOL;     (* PackML operator controlled normal cycle termination command [bool] *)
    bCmd_PackML_Hold              : BOOL;     (* PackML operator process hold command (suspend arc power) [bool] *)
    bCmd_PackML_Unhold            : BOOL;     (* PackML operator process unhold command (resume arc power) [bool] *)
    bCmd_PackML_Reset             : BOOL;     (* PackML operator reset command to transition from Complete to Idle [bool] *)
    bCmd_PackML_Abort             : BOOL;     (* PackML operator fast process abort push-button [bool] *)
    bCmd_PackML_Clear             : BOOL;     (* PackML operator clear command to transition from Aborted to Stopped [bool] *)
    
    (* --- METALLURGICAL RECIPE TARGET SPECIFICATIONS --- *)
    rTarget_Steel_Temp_degC       : REAL;     (* Ladle tapping aim steel bath temperature setpoint [deg C] *)
    rTarget_Sulfur_Pct            : REAL;     (* Secondary metallurgy final aim maximum sulfur specification [%] *)
    rTarget_Aluminum_Pct          : REAL;     (* Secondary metallurgy final aim dissolved aluminum specification [%] *)
    rSlag_Thickness_Initial_mm    : REAL;     (* Operator calibrated initial synthetic slag layer cover thickness [mm] *)
END_VAR

VAR_OUTPUT
    (* --- ELECTRODE HYDRAULIC PROPORTIONAL SERVO VALVE COMMAND OUTPUTS --- *)
    rMast1_Servo_Valve_mA         : REAL;     (* Mast 1 hydraulic proportional servo valve bipolar current output [-40.0..+40.0 mA] *)
    rMast2_Servo_Valve_mA         : REAL;     (* Mast 2 hydraulic proportional servo valve bipolar current output [-40.0..+40.0 mA] *)
    rMast3_Servo_Valve_mA         : REAL;     (* Mast 3 hydraulic proportional servo valve bipolar current output [-40.0..+40.0 mA] *)
    
    (* --- TRANSFORMER ON-LOAD TAP CHANGER (OLTC) SUPERVISORY SIGNALS --- *)
    bTransformer_Tap_Raise        : BOOL;     (* Pulse command to step-raise furnace transformer OLTC tap [bool] *)
    bTransformer_Tap_Lower        : BOOL;     (* Pulse command to step-lower furnace transformer OLTC tap [bool] *)
    nTransformer_Tap_Recommended  : INT;      (* MPC supervisory recommended optimal transformer tap position [tap] *)
    
    (* --- DYNAMIC ARC ELECTRICAL OBSERVER VALUES --- *)
    rPhaseA_Impedance_Actual_mOhm : REAL;     (* Phase A measured dynamic electric arc impedance [mOhm] *)
    rPhaseB_Impedance_Actual_mOhm : REAL;     (* Phase B measured dynamic electric arc impedance [mOhm] *)
    rPhaseC_Impedance_Actual_mOhm : REAL;     (* Phase C measured dynamic electric arc impedance [mOhm] *)
    rPhaseA_Resistance_mOhm       : REAL;     (* Phase A calculated real arc plasma column resistance [mOhm] *)
    rPhaseB_Resistance_mOhm       : REAL;     (* Phase B calculated real arc plasma column resistance [mOhm] *)
    rPhaseC_Resistance_mOhm       : REAL;     (* Phase C calculated real arc plasma column resistance [mOhm] *)
    rPhaseA_Reactance_mOhm        : REAL;     (* Phase A calculated secondary circuit line + arc reactance [mOhm] *)
    rPhaseB_Reactance_mOhm        : REAL;     (* Phase B calculated secondary circuit line + arc reactance [mOhm] *)
    rPhaseC_Reactance_mOhm        : REAL;     (* Phase C calculated secondary circuit line + arc reactance [mOhm] *)
    rPhaseA_Arc_Length_mm         : REAL;     (* Phase A estimated physical plasma arc length above molten bath [mm] *)
    rPhaseB_Arc_Length_mm         : REAL;     (* Phase B estimated physical plasma arc length above molten bath [mm] *)
    rPhaseC_Arc_Length_mm         : REAL;     (* Phase C estimated physical plasma arc length above molten bath [mm] *)
    rTotal_Active_Power_MW        : REAL;     (* Aggregate 3-phase active thermal power released in slag/metal [MW] *)
    rOverall_Power_Factor_CosPhi  : REAL;     (* Total electrical operating power factor cos(phi) [-] *)
    
    (* --- SYNTHETIC SLAG BASICITY & DEOXIDATION KINETICS OUTPUTS --- *)
    rDynamic_Basicity_B2          : REAL;     (* Synthetic slag binary basicity ratio CaO/SiO2 [-] *)
    rDynamic_Basicity_B3          : REAL;     (* Synthetic slag ternary basicity ratio (CaO+MgO)/SiO2 [-] *)
    rOptical_Basicity_Lambda      : REAL;     (* Duffy-Ingram optical basicity index of synthetic slag cover [-] *)
    rSlag_Sulfur_Partition_Ls     : REAL;     (* Thermodynamic slag-metal equilibrium sulfur partition ratio (wt% S)/[wt% S] [-] *)
    rEstimated_Bath_Sulfur_Pct    : REAL;     (* First-principles observer real-time estimate of dissolved bath sulfur [%] *)
    rSlag_Foaming_Index_s         : REAL;     (* Dynamic synthetic slag foaming kinetic retention index [s] *)
    rSlag_Estimated_Thickness_mm  : REAL;     (* Calculated synthetic slag expanded foaming thickness [mm] *)
    rSlag_Arc_Shielding_Ratio     : REAL;     (* Degree of arc submersion in foaming slag (1.0 = fully submerged) [-] *)
    
    (* --- BOTTOM POROUS PLUG ARGON BUBBLING ACTUATOR OUTPUTS --- *)
    rPlug1_Argon_Valve_Pct        : REAL;     (* Porous plug 1 mass flow control valve throttling output [%] *)
    rPlug2_Argon_Valve_Pct        : REAL;     (* Porous plug 2 mass flow control valve throttling output [%] *)
    rStirring_Energy_W_t          : REAL;     (* Specific bath bottom bubbling turbulent energy dissipation rate [W/t] *)
    rBath_Homogenization_Time_s   : REAL;     (* Turkdogan-Szekely calculated 95% bath chemical mixing time [s] *)
    bPlug1_Clogged_Alarm          : BOOL;     (* Porous plug 1 excessive backpressure clogging warning [bool] *)
    bPlug2_Clogged_Alarm          : BOOL;     (* Porous plug 2 excessive backpressure clogging warning [bool] *)
    
    (* --- WATER-COOLED ROOF THERMAL PROTECTION OUTPUTS --- *)
    rRoof_Total_Heat_Loss_MW      : REAL;     (* Total water-cooled roof panel cooling thermal power dissipation [MW] *)
    rRoof_Peak_Heat_Flux_kW_m2    : REAL;     (* Maximum localized panel heat flux density [kW/m2] *)
    bRoof_Heat_Flux_Alert         : BOOL;     (* High radiative arc flare heat flux warning to avoid panel burnout [bool] *)
    bRoof_Water_Leak_Hazard       : BOOL;     (* Water flow discrepancy leak hazard to avoid water-steel explosion [bool] *)
    
    (* --- PACKML FINITE STATE MACHINE STATUS REGISTERS --- *)
    dwPackML_Current_State        : DWORD;    (* 32-bit PackML active state enumeration value [dword] *)
    sPackML_State_String          : STRING[32];(* Human-readable PackML ASCII state name [string] *)
    nPackML_Execute_SubState      : INT;      (* Metallurgy multi-step execution recipe sub-state index [int] *)
    bPackML_Status_Executing      : BOOL;     (* High when FSM is actively in EXECUTE state [bool] *)
    bPackML_Status_Holding        : BOOL;     (* High when FSM is actively in HOLDING/HELD state [bool] *)
    bPackML_Status_Faulted        : BOOL;     (* High when FSM is actively in STOPPING/STOPPED/ABORTED due to fault [bool] *)
    
    (* --- ANSI/ISA-18.2 MULTI-TIER ALARM REGISTERS --- *)
    dwISA182_Alarm_Word_01        : DWORD;    (* ANSI/ISA-18.2 Critical Emergency trips bitmask [dword] *)
    dwISA182_Alarm_Word_02        : DWORD;    (* ANSI/ISA-18.2 High priority process deviation alarms bitmask [dword] *)
    dwISA182_Alarm_Word_03        : DWORD;    (* ANSI/ISA-18.2 Medium priority maintenance and advisory warnings [dword] *)
    dwISA182_Alarm_Word_04        : DWORD;    (* ANSI/ISA-18.2 Low priority informational alerts bitmask [dword] *)
    bAlarm_Summary_Critical       : BOOL;     (* Aggregated active unacknowledged critical emergency trip summary [bool] *)
    bAlarm_Summary_High           : BOOL;     (* Aggregated active unacknowledged high-priority alarm summary [bool] *)
    
    (* --- ISO 13849-1 CAT 4 PL e SAFETY INTERLOCK & TRIP STATUS --- *)
    dwSafety_Status_Word          : DWORD;    (* 32-bit hardware safety interlock status register [dword] *)
    bSafety_Master_Tripped        : BOOL;     (* Master safety interlock trip command to open vacuum circuit breaker [bool] *)
    bSafety_Discrepancy_Fault     : BOOL;     (* Dual-channel hardware discrepancy timer timeout fault (> 50 ms) [bool] *)
    
    (* --- STATISTICAL PROCESS CONTROL (SPC) 50-HEAT CAPABILITY INDICES --- *)
    rSPC_Impedance_Cp             : REAL;     (* 50-heat process capability index Cp for arc dynamic impedance [-] *)
    rSPC_Impedance_Cpk            : REAL;     (* 50-heat minimum process capability index Cpk for arc impedance [-] *)
    rSPC_Temp_Cp                  : REAL;     (* 50-heat process capability index Cp for bath final tap temperature [-] *)
    rSPC_Temp_Cpk                 : REAL;     (* 50-heat minimum process capability index Cpk for bath tap temperature [-] *)
    rSPC_Sulfur_Cp                : REAL;     (* 50-heat process capability index Cp for bath desulfurization accuracy [-] *)
    rSPC_Sulfur_Cpk               : REAL;     (* 50-heat minimum process capability index Cpk for bath desulfurization [-] *)
    
    (* --- 32-BIT INDUSTRIAL TELEMETRY REGISTERS --- *)
    dwTelemetry_Status_01         : DWORD;    (* Industrial telemetry: electrical, mast, and transformer state [dword] *)
    dwTelemetry_Status_02         : DWORD;    (* Industrial telemetry: slag, desulfurization, and argon bubbling [dword] *)
    dwTelemetry_Status_03         : DWORD;    (* Industrial telemetry: roof heat flux, cooling water, and hydraulic state [dword] *)
    dwTelemetry_Status_04         : DWORD;    (* Industrial telemetry: SPC heat count, PackML, and safety health [dword] *)
END_VAR

VAR
    (* ========================================================================= *)
    (* INTERNAL CONSTANTS & PHYSICAL COEFFICIENTS                               *)
    (* ========================================================================= *)
    rPI                           : REAL := 3.14159265; (* Circle circumference ratio constant [-] *)
    rSTEFAN_BOLTZMANN             : REAL := 5.67037E-8; (* Stefan-Boltzmann radiation constant [W/(m2*K4)] *)
    rGRAVITY_ACCEL                : REAL := 9.80665;    (* Gravitational acceleration [m/s2] *)
    rSTEEL_DENSITY_LIQUID         : REAL := 7020.0;     (* Liquid carbon steel bath mass density at 1600 C [kg/m3] *)
    rSTEEL_HEAT_CAPACITY          : REAL := 820.0;      (* Specific heat capacity of molten carbon steel [J/(kg*K)] *)
    rWATER_HEAT_CAPACITY          : REAL := 4186.0;     (* Specific heat capacity of panel cooling water [J/(kg*K)] *)
    rWATER_DENSITY                : REAL := 1000.0;     (* Water mass density at 25 C [kg/m3] *)
    rGAS_CONSTANT_R               : REAL := 8.31446;    (* Universal molar gas constant [J/(mol*K)] *)
    rFARADAY_CONSTANT             : REAL := 96485.3;    (* Faraday electrochemical constant [C/mol] *)
    rSLAG_DENSITY                 : REAL := 2850.0;     (* Molten synthetic slag liquid density at 1600 C [kg/m3] *)
    rARC_VOLTAGE_GRADIENT         : REAL := 1.15;       (* AC electric arc plasma column voltage drop gradient [V/mm] *)
    rARC_CATHODE_ANODE_DROP       : REAL := 40.0;       (* Aggregate cathode and anode plasma electrode sheath drop [V] *)
    
    (* ========================================================================= *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING STRUCTURES & TIMERS         *)
    (* ========================================================================= *)
    rTMR_Current_PhaseA_Voted_kA  : REAL;     (* Voted Phase A secondary current [kA] *)
    rTMR_Current_PhaseB_Voted_kA  : REAL;     (* Voted Phase B secondary current [kA] *)
    rTMR_Current_PhaseC_Voted_kA  : REAL;     (* Voted Phase C secondary current [kA] *)
    aCurrent_PhaseA_Discrepancy   : ARRAY[1..3] OF BOOL; (* Phase A channel discrepancy flags *)
    aCurrent_PhaseB_Discrepancy   : ARRAY[1..3] OF BOOL; (* Phase B channel discrepancy flags *)
    aCurrent_PhaseC_Discrepancy   : ARRAY[1..3] OF BOOL; (* Phase C channel discrepancy flags *)
    aCurrent_PhaseA_Dwell_ms      : ARRAY[1..3] OF DINT; (* Phase A discrepancy dwell accumulators [ms] *)
    aCurrent_PhaseB_Dwell_ms      : ARRAY[1..3] OF DINT; (* Phase B discrepancy dwell accumulators [ms] *)
    aCurrent_PhaseC_Dwell_ms      : ARRAY[1..3] OF DINT; (* Phase C discrepancy dwell accumulators [ms] *)
    nHealth_Current_PhaseA        : INT := 3; (* Health score (3=healthy, 2=degraded, 1=critical, 0=fault) *)
    nHealth_Current_PhaseB        : INT := 3; (* Health score (3=healthy, 2=degraded, 1=critical, 0=fault) *)
    nHealth_Current_PhaseC        : INT := 3; (* Health score (3=healthy, 2=degraded, 1=critical, 0=fault) *)
    
    rTMR_Voltage_PhaseA_Voted_V   : REAL;     (* Voted Phase A secondary arc voltage [V] *)
    rTMR_Voltage_PhaseB_Voted_V   : REAL;     (* Voted Phase B secondary arc voltage [V] *)
    rTMR_Voltage_PhaseC_Voted_V   : REAL;     (* Voted Phase C secondary arc voltage [V] *)
    aVoltage_PhaseA_Discrepancy   : ARRAY[1..3] OF BOOL; (* Phase A voltage channel discrepancy flags *)
    aVoltage_PhaseB_Discrepancy   : ARRAY[1..3] OF BOOL; (* Phase B voltage channel discrepancy flags *)
    aVoltage_PhaseC_Discrepancy   : ARRAY[1..3] OF BOOL; (* Phase C voltage channel discrepancy flags *)
    aVoltage_PhaseA_Dwell_ms      : ARRAY[1..3] OF DINT; (* Phase A voltage discrepancy dwell [ms] *)
    aVoltage_PhaseB_Dwell_ms      : ARRAY[1..3] OF DINT; (* Phase B voltage discrepancy dwell [ms] *)
    aVoltage_PhaseC_Dwell_ms      : ARRAY[1..3] OF DINT; (* Phase C voltage discrepancy dwell [ms] *)
    nHealth_Voltage_PhaseA        : INT := 3; (* Voltage triad health score *)
    nHealth_Voltage_PhaseB        : INT := 3; (* Voltage triad health score *)
    nHealth_Voltage_PhaseC        : INT := 3; (* Voltage triad health score *)
    
    rTMR_Mast1_Pos_Voted_mm       : REAL;     (* Voted Mast 1 cylinder stroke position [mm] *)
    rTMR_Mast2_Pos_Voted_mm       : REAL;     (* Voted Mast 2 cylinder stroke position [mm] *)
    rTMR_Mast3_Pos_Voted_mm       : REAL;     (* Voted Mast 3 cylinder stroke position [mm] *)
    aMast1_Pos_Discrepancy        : ARRAY[1..3] OF BOOL; (* Mast 1 LVDT discrepancy flags *)
    aMast2_Pos_Discrepancy        : ARRAY[1..3] OF BOOL; (* Mast 2 LVDT discrepancy flags *)
    aMast3_Pos_Discrepancy        : ARRAY[1..3] OF BOOL; (* Mast 3 LVDT discrepancy flags *)
    aMast1_Pos_Dwell_ms           : ARRAY[1..3] OF DINT; (* Mast 1 LVDT discrepancy dwell [ms] *)
    aMast2_Pos_Dwell_ms           : ARRAY[1..3] OF DINT; (* Mast 2 LVDT discrepancy dwell [ms] *)
    aMast3_Pos_Dwell_ms           : ARRAY[1..3] OF DINT; (* Mast 3 LVDT discrepancy dwell [ms] *)
    nHealth_Mast1_Pos             : INT := 3; (* Mast 1 LVDT health score *)
    nHealth_Mast2_Pos             : INT := 3; (* Mast 2 LVDT health score *)
    nHealth_Mast3_Pos             : INT := 3; (* Mast 3 LVDT health score *)
    
    rTMR_Plug1_Press_Voted_bar    : REAL;     (* Voted Plug 1 backpressure [bar] *)
    rTMR_Plug2_Press_Voted_bar    : REAL;     (* Voted Plug 2 backpressure [bar] *)
    aPlug1_Press_Discrepancy      : ARRAY[1..3] OF BOOL; (* Plug 1 pressure discrepancy flags *)
    aPlug2_Press_Discrepancy      : ARRAY[1..3] OF BOOL; (* Plug 2 pressure discrepancy flags *)
    aPlug1_Press_Dwell_ms         : ARRAY[1..3] OF DINT; (* Plug 1 pressure discrepancy dwell [ms] *)
    aPlug2_Press_Dwell_ms         : ARRAY[1..3] OF DINT; (* Plug 2 pressure discrepancy dwell [ms] *)
    nHealth_Plug1_Press           : INT := 3; (* Plug 1 pressure health score *)
    nHealth_Plug2_Press           : INT := 3; (* Plug 2 pressure health score *)
    
    (* ========================================================================= *)
    (* 8x8 DISCRETE STATE-SPACE MATRICES & COEFFICIENTS                         *)
    (* x[k+1] = A * x[k] + B * u[k] + E * d[k] + L * (y[k] - C * x[k])          *)
    (* States:                                                                  *)
    (*   x1: Phase A Arc Length / Impedance deviation [mOhm]                    *)
    (*   x2: Phase B Arc Length / Impedance deviation [mOhm]                    *)
    (*   x3: Phase C Arc Length / Impedance deviation [mOhm]                    *)
    (*   x4: Molten Steel Bulk Bath Temperature [deg C]                         *)
    (*   x5: Dissolved Active Oxygen Chemical Activity a_O [ppm]                *)
    (*   x6: Dissolved Liquid Steel Sulfur Concentration [wt %]                 *)
    (*   x7: Synthetic Slag (FeO + MnO) Reducible Oxides Activity [%]           *)
    (*   x8: Bottom Argon Plume Specific Dissipation Energy epsilon [W/t]       *)
    (* ========================================================================= *)
    matA                          : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A [8x8] *)
    matB                          : ARRAY[1..8, 1..3] OF REAL; (* Control input coupling matrix B [8x3] *)
    matE                          : ARRAY[1..8, 1..4] OF REAL; (* Process disturbance matrix E [8x4] *)
    matC                          : ARRAY[1..8, 1..8] OF REAL; (* Observation measurement matrix C [8x8] *)
    matD                          : ARRAY[1..8, 1..3] OF REAL; (* Direct feedthrough matrix D [8x3] *)
    matL                          : ARRAY[1..8, 1..8] OF REAL; (* Kalman observer gain matrix L [8x8] *)
    
    (* Explicit Scalar State Transition Elements r_MatrixA_i_j *)
    r_MatrixA_1_1                  : REAL;     (* Discrete A matrix row 1 column 1 transition coefficient [-] *)
    r_MatrixA_1_2                  : REAL;     (* Discrete A matrix row 1 column 2 transition coefficient [-] *)
    r_MatrixA_1_3                  : REAL;     (* Discrete A matrix row 1 column 3 transition coefficient [-] *)
    r_MatrixA_1_4                  : REAL;     (* Discrete A matrix row 1 column 4 transition coefficient [-] *)
    r_MatrixA_1_5                  : REAL;     (* Discrete A matrix row 1 column 5 transition coefficient [-] *)
    r_MatrixA_1_6                  : REAL;     (* Discrete A matrix row 1 column 6 transition coefficient [-] *)
    r_MatrixA_1_7                  : REAL;     (* Discrete A matrix row 1 column 7 transition coefficient [-] *)
    r_MatrixA_1_8                  : REAL;     (* Discrete A matrix row 1 column 8 transition coefficient [-] *)
    r_MatrixA_2_1                  : REAL;     (* Discrete A matrix row 2 column 1 transition coefficient [-] *)
    r_MatrixA_2_2                  : REAL;     (* Discrete A matrix row 2 column 2 transition coefficient [-] *)
    r_MatrixA_2_3                  : REAL;     (* Discrete A matrix row 2 column 3 transition coefficient [-] *)
    r_MatrixA_2_4                  : REAL;     (* Discrete A matrix row 2 column 4 transition coefficient [-] *)
    r_MatrixA_2_5                  : REAL;     (* Discrete A matrix row 2 column 5 transition coefficient [-] *)
    r_MatrixA_2_6                  : REAL;     (* Discrete A matrix row 2 column 6 transition coefficient [-] *)
    r_MatrixA_2_7                  : REAL;     (* Discrete A matrix row 2 column 7 transition coefficient [-] *)
    r_MatrixA_2_8                  : REAL;     (* Discrete A matrix row 2 column 8 transition coefficient [-] *)
    r_MatrixA_3_1                  : REAL;     (* Discrete A matrix row 3 column 1 transition coefficient [-] *)
    r_MatrixA_3_2                  : REAL;     (* Discrete A matrix row 3 column 2 transition coefficient [-] *)
    r_MatrixA_3_3                  : REAL;     (* Discrete A matrix row 3 column 3 transition coefficient [-] *)
    r_MatrixA_3_4                  : REAL;     (* Discrete A matrix row 3 column 4 transition coefficient [-] *)
    r_MatrixA_3_5                  : REAL;     (* Discrete A matrix row 3 column 5 transition coefficient [-] *)
    r_MatrixA_3_6                  : REAL;     (* Discrete A matrix row 3 column 6 transition coefficient [-] *)
    r_MatrixA_3_7                  : REAL;     (* Discrete A matrix row 3 column 7 transition coefficient [-] *)
    r_MatrixA_3_8                  : REAL;     (* Discrete A matrix row 3 column 8 transition coefficient [-] *)
    r_MatrixA_4_1                  : REAL;     (* Discrete A matrix row 4 column 1 transition coefficient [-] *)
    r_MatrixA_4_2                  : REAL;     (* Discrete A matrix row 4 column 2 transition coefficient [-] *)
    r_MatrixA_4_3                  : REAL;     (* Discrete A matrix row 4 column 3 transition coefficient [-] *)
    r_MatrixA_4_4                  : REAL;     (* Discrete A matrix row 4 column 4 transition coefficient [-] *)
    r_MatrixA_4_5                  : REAL;     (* Discrete A matrix row 4 column 5 transition coefficient [-] *)
    r_MatrixA_4_6                  : REAL;     (* Discrete A matrix row 4 column 6 transition coefficient [-] *)
    r_MatrixA_4_7                  : REAL;     (* Discrete A matrix row 4 column 7 transition coefficient [-] *)
    r_MatrixA_4_8                  : REAL;     (* Discrete A matrix row 4 column 8 transition coefficient [-] *)
    r_MatrixA_5_1                  : REAL;     (* Discrete A matrix row 5 column 1 transition coefficient [-] *)
    r_MatrixA_5_2                  : REAL;     (* Discrete A matrix row 5 column 2 transition coefficient [-] *)
    r_MatrixA_5_3                  : REAL;     (* Discrete A matrix row 5 column 3 transition coefficient [-] *)
    r_MatrixA_5_4                  : REAL;     (* Discrete A matrix row 5 column 4 transition coefficient [-] *)
    r_MatrixA_5_5                  : REAL;     (* Discrete A matrix row 5 column 5 transition coefficient [-] *)
    r_MatrixA_5_6                  : REAL;     (* Discrete A matrix row 5 column 6 transition coefficient [-] *)
    r_MatrixA_5_7                  : REAL;     (* Discrete A matrix row 5 column 7 transition coefficient [-] *)
    r_MatrixA_5_8                  : REAL;     (* Discrete A matrix row 5 column 8 transition coefficient [-] *)
    r_MatrixA_6_1                  : REAL;     (* Discrete A matrix row 6 column 1 transition coefficient [-] *)
    r_MatrixA_6_2                  : REAL;     (* Discrete A matrix row 6 column 2 transition coefficient [-] *)
    r_MatrixA_6_3                  : REAL;     (* Discrete A matrix row 6 column 3 transition coefficient [-] *)
    r_MatrixA_6_4                  : REAL;     (* Discrete A matrix row 6 column 4 transition coefficient [-] *)
    r_MatrixA_6_5                  : REAL;     (* Discrete A matrix row 6 column 5 transition coefficient [-] *)
    r_MatrixA_6_6                  : REAL;     (* Discrete A matrix row 6 column 6 transition coefficient [-] *)
    r_MatrixA_6_7                  : REAL;     (* Discrete A matrix row 6 column 7 transition coefficient [-] *)
    r_MatrixA_6_8                  : REAL;     (* Discrete A matrix row 6 column 8 transition coefficient [-] *)
    r_MatrixA_7_1                  : REAL;     (* Discrete A matrix row 7 column 1 transition coefficient [-] *)
    r_MatrixA_7_2                  : REAL;     (* Discrete A matrix row 7 column 2 transition coefficient [-] *)
    r_MatrixA_7_3                  : REAL;     (* Discrete A matrix row 7 column 3 transition coefficient [-] *)
    r_MatrixA_7_4                  : REAL;     (* Discrete A matrix row 7 column 4 transition coefficient [-] *)
    r_MatrixA_7_5                  : REAL;     (* Discrete A matrix row 7 column 5 transition coefficient [-] *)
    r_MatrixA_7_6                  : REAL;     (* Discrete A matrix row 7 column 6 transition coefficient [-] *)
    r_MatrixA_7_7                  : REAL;     (* Discrete A matrix row 7 column 7 transition coefficient [-] *)
    r_MatrixA_7_8                  : REAL;     (* Discrete A matrix row 7 column 8 transition coefficient [-] *)
    r_MatrixA_8_1                  : REAL;     (* Discrete A matrix row 8 column 1 transition coefficient [-] *)
    r_MatrixA_8_2                  : REAL;     (* Discrete A matrix row 8 column 2 transition coefficient [-] *)
    r_MatrixA_8_3                  : REAL;     (* Discrete A matrix row 8 column 3 transition coefficient [-] *)
    r_MatrixA_8_4                  : REAL;     (* Discrete A matrix row 8 column 4 transition coefficient [-] *)
    r_MatrixA_8_5                  : REAL;     (* Discrete A matrix row 8 column 5 transition coefficient [-] *)
    r_MatrixA_8_6                  : REAL;     (* Discrete A matrix row 8 column 6 transition coefficient [-] *)
    r_MatrixA_8_7                  : REAL;     (* Discrete A matrix row 8 column 7 transition coefficient [-] *)
    r_MatrixA_8_8                  : REAL;     (* Discrete A matrix row 8 column 8 transition coefficient [-] *)
    
    (* Explicit Scalar Input Coupling Elements r_MatrixB_i_j *)
    r_MatrixB_1_1                  : REAL;     (* Discrete B matrix row 1 input 1 gain coefficient [-] *)
    r_MatrixB_1_2                  : REAL;     (* Discrete B matrix row 1 input 2 gain coefficient [-] *)
    r_MatrixB_1_3                  : REAL;     (* Discrete B matrix row 1 input 3 gain coefficient [-] *)
    r_MatrixB_2_1                  : REAL;     (* Discrete B matrix row 2 input 1 gain coefficient [-] *)
    r_MatrixB_2_2                  : REAL;     (* Discrete B matrix row 2 input 2 gain coefficient [-] *)
    r_MatrixB_2_3                  : REAL;     (* Discrete B matrix row 2 input 3 gain coefficient [-] *)
    r_MatrixB_3_1                  : REAL;     (* Discrete B matrix row 3 input 1 gain coefficient [-] *)
    r_MatrixB_3_2                  : REAL;     (* Discrete B matrix row 3 input 2 gain coefficient [-] *)
    r_MatrixB_3_3                  : REAL;     (* Discrete B matrix row 3 input 3 gain coefficient [-] *)
    r_MatrixB_4_1                  : REAL;     (* Discrete B matrix row 4 input 1 gain coefficient [-] *)
    r_MatrixB_4_2                  : REAL;     (* Discrete B matrix row 4 input 2 gain coefficient [-] *)
    r_MatrixB_4_3                  : REAL;     (* Discrete B matrix row 4 input 3 gain coefficient [-] *)
    r_MatrixB_5_1                  : REAL;     (* Discrete B matrix row 5 input 1 gain coefficient [-] *)
    r_MatrixB_5_2                  : REAL;     (* Discrete B matrix row 5 input 2 gain coefficient [-] *)
    r_MatrixB_5_3                  : REAL;     (* Discrete B matrix row 5 input 3 gain coefficient [-] *)
    r_MatrixB_6_1                  : REAL;     (* Discrete B matrix row 6 input 1 gain coefficient [-] *)
    r_MatrixB_6_2                  : REAL;     (* Discrete B matrix row 6 input 2 gain coefficient [-] *)
    r_MatrixB_6_3                  : REAL;     (* Discrete B matrix row 6 input 3 gain coefficient [-] *)
    r_MatrixB_7_1                  : REAL;     (* Discrete B matrix row 7 input 1 gain coefficient [-] *)
    r_MatrixB_7_2                  : REAL;     (* Discrete B matrix row 7 input 2 gain coefficient [-] *)
    r_MatrixB_7_3                  : REAL;     (* Discrete B matrix row 7 input 3 gain coefficient [-] *)
    r_MatrixB_8_1                  : REAL;     (* Discrete B matrix row 8 input 1 gain coefficient [-] *)
    r_MatrixB_8_2                  : REAL;     (* Discrete B matrix row 8 input 2 gain coefficient [-] *)
    r_MatrixB_8_3                  : REAL;     (* Discrete B matrix row 8 input 3 gain coefficient [-] *)
    
    (* Explicit Scalar Disturbance Coupling Elements r_MatrixE_i_j *)
    r_MatrixE_1_1                  : REAL;     (* Discrete E disturbance matrix row 1 disturbance 1 gain [-] *)
    r_MatrixE_1_2                  : REAL;     (* Discrete E disturbance matrix row 1 disturbance 2 gain [-] *)
    r_MatrixE_1_3                  : REAL;     (* Discrete E disturbance matrix row 1 disturbance 3 gain [-] *)
    r_MatrixE_1_4                  : REAL;     (* Discrete E disturbance matrix row 1 disturbance 4 gain [-] *)
    r_MatrixE_2_1                  : REAL;     (* Discrete E disturbance matrix row 2 disturbance 1 gain [-] *)
    r_MatrixE_2_2                  : REAL;     (* Discrete E disturbance matrix row 2 disturbance 2 gain [-] *)
    r_MatrixE_2_3                  : REAL;     (* Discrete E disturbance matrix row 2 disturbance 3 gain [-] *)
    r_MatrixE_2_4                  : REAL;     (* Discrete E disturbance matrix row 2 disturbance 4 gain [-] *)
    r_MatrixE_3_1                  : REAL;     (* Discrete E disturbance matrix row 3 disturbance 1 gain [-] *)
    r_MatrixE_3_2                  : REAL;     (* Discrete E disturbance matrix row 3 disturbance 2 gain [-] *)
    r_MatrixE_3_3                  : REAL;     (* Discrete E disturbance matrix row 3 disturbance 3 gain [-] *)
    r_MatrixE_3_4                  : REAL;     (* Discrete E disturbance matrix row 3 disturbance 4 gain [-] *)
    r_MatrixE_4_1                  : REAL;     (* Discrete E disturbance matrix row 4 disturbance 1 gain [-] *)
    r_MatrixE_4_2                  : REAL;     (* Discrete E disturbance matrix row 4 disturbance 2 gain [-] *)
    r_MatrixE_4_3                  : REAL;     (* Discrete E disturbance matrix row 4 disturbance 3 gain [-] *)
    r_MatrixE_4_4                  : REAL;     (* Discrete E disturbance matrix row 4 disturbance 4 gain [-] *)
    r_MatrixE_5_1                  : REAL;     (* Discrete E disturbance matrix row 5 disturbance 1 gain [-] *)
    r_MatrixE_5_2                  : REAL;     (* Discrete E disturbance matrix row 5 disturbance 2 gain [-] *)
    r_MatrixE_5_3                  : REAL;     (* Discrete E disturbance matrix row 5 disturbance 3 gain [-] *)
    r_MatrixE_5_4                  : REAL;     (* Discrete E disturbance matrix row 5 disturbance 4 gain [-] *)
    r_MatrixE_6_1                  : REAL;     (* Discrete E disturbance matrix row 6 disturbance 1 gain [-] *)
    r_MatrixE_6_2                  : REAL;     (* Discrete E disturbance matrix row 6 disturbance 2 gain [-] *)
    r_MatrixE_6_3                  : REAL;     (* Discrete E disturbance matrix row 6 disturbance 3 gain [-] *)
    r_MatrixE_6_4                  : REAL;     (* Discrete E disturbance matrix row 6 disturbance 4 gain [-] *)
    r_MatrixE_7_1                  : REAL;     (* Discrete E disturbance matrix row 7 disturbance 1 gain [-] *)
    r_MatrixE_7_2                  : REAL;     (* Discrete E disturbance matrix row 7 disturbance 2 gain [-] *)
    r_MatrixE_7_3                  : REAL;     (* Discrete E disturbance matrix row 7 disturbance 3 gain [-] *)
    r_MatrixE_7_4                  : REAL;     (* Discrete E disturbance matrix row 7 disturbance 4 gain [-] *)
    r_MatrixE_8_1                  : REAL;     (* Discrete E disturbance matrix row 8 disturbance 1 gain [-] *)
    r_MatrixE_8_2                  : REAL;     (* Discrete E disturbance matrix row 8 disturbance 2 gain [-] *)
    r_MatrixE_8_3                  : REAL;     (* Discrete E disturbance matrix row 8 disturbance 3 gain [-] *)
    r_MatrixE_8_4                  : REAL;     (* Discrete E disturbance matrix row 8 disturbance 4 gain [-] *)
    
    (* Explicit Scalar Output Observation Elements r_MatrixC_i_j *)
    r_MatrixC_1_1                  : REAL;     (* Discrete C observation matrix row 1 state 1 scale [-] *)
    r_MatrixC_1_2                  : REAL;     (* Discrete C observation matrix row 1 state 2 scale [-] *)
    r_MatrixC_1_3                  : REAL;     (* Discrete C observation matrix row 1 state 3 scale [-] *)
    r_MatrixC_1_4                  : REAL;     (* Discrete C observation matrix row 1 state 4 scale [-] *)
    r_MatrixC_1_5                  : REAL;     (* Discrete C observation matrix row 1 state 5 scale [-] *)
    r_MatrixC_1_6                  : REAL;     (* Discrete C observation matrix row 1 state 6 scale [-] *)
    r_MatrixC_1_7                  : REAL;     (* Discrete C observation matrix row 1 state 7 scale [-] *)
    r_MatrixC_1_8                  : REAL;     (* Discrete C observation matrix row 1 state 8 scale [-] *)
    r_MatrixC_2_1                  : REAL;     (* Discrete C observation matrix row 2 state 1 scale [-] *)
    r_MatrixC_2_2                  : REAL;     (* Discrete C observation matrix row 2 state 2 scale [-] *)
    r_MatrixC_2_3                  : REAL;     (* Discrete C observation matrix row 2 state 3 scale [-] *)
    r_MatrixC_2_4                  : REAL;     (* Discrete C observation matrix row 2 state 4 scale [-] *)
    r_MatrixC_2_5                  : REAL;     (* Discrete C observation matrix row 2 state 5 scale [-] *)
    r_MatrixC_2_6                  : REAL;     (* Discrete C observation matrix row 2 state 6 scale [-] *)
    r_MatrixC_2_7                  : REAL;     (* Discrete C observation matrix row 2 state 7 scale [-] *)
    r_MatrixC_2_8                  : REAL;     (* Discrete C observation matrix row 2 state 8 scale [-] *)
    r_MatrixC_3_1                  : REAL;     (* Discrete C observation matrix row 3 state 1 scale [-] *)
    r_MatrixC_3_2                  : REAL;     (* Discrete C observation matrix row 3 state 2 scale [-] *)
    r_MatrixC_3_3                  : REAL;     (* Discrete C observation matrix row 3 state 3 scale [-] *)
    r_MatrixC_3_4                  : REAL;     (* Discrete C observation matrix row 3 state 4 scale [-] *)
    r_MatrixC_3_5                  : REAL;     (* Discrete C observation matrix row 3 state 5 scale [-] *)
    r_MatrixC_3_6                  : REAL;     (* Discrete C observation matrix row 3 state 6 scale [-] *)
    r_MatrixC_3_7                  : REAL;     (* Discrete C observation matrix row 3 state 7 scale [-] *)
    r_MatrixC_3_8                  : REAL;     (* Discrete C observation matrix row 3 state 8 scale [-] *)
    r_MatrixC_4_1                  : REAL;     (* Discrete C observation matrix row 4 state 1 scale [-] *)
    r_MatrixC_4_2                  : REAL;     (* Discrete C observation matrix row 4 state 2 scale [-] *)
    r_MatrixC_4_3                  : REAL;     (* Discrete C observation matrix row 4 state 3 scale [-] *)
    r_MatrixC_4_4                  : REAL;     (* Discrete C observation matrix row 4 state 4 scale [-] *)
    r_MatrixC_4_5                  : REAL;     (* Discrete C observation matrix row 4 state 5 scale [-] *)
    r_MatrixC_4_6                  : REAL;     (* Discrete C observation matrix row 4 state 6 scale [-] *)
    r_MatrixC_4_7                  : REAL;     (* Discrete C observation matrix row 4 state 7 scale [-] *)
    r_MatrixC_4_8                  : REAL;     (* Discrete C observation matrix row 4 state 8 scale [-] *)
    r_MatrixC_5_1                  : REAL;     (* Discrete C observation matrix row 5 state 1 scale [-] *)
    r_MatrixC_5_2                  : REAL;     (* Discrete C observation matrix row 5 state 2 scale [-] *)
    r_MatrixC_5_3                  : REAL;     (* Discrete C observation matrix row 5 state 3 scale [-] *)
    r_MatrixC_5_4                  : REAL;     (* Discrete C observation matrix row 5 state 4 scale [-] *)
    r_MatrixC_5_5                  : REAL;     (* Discrete C observation matrix row 5 state 5 scale [-] *)
    r_MatrixC_5_6                  : REAL;     (* Discrete C observation matrix row 5 state 6 scale [-] *)
    r_MatrixC_5_7                  : REAL;     (* Discrete C observation matrix row 5 state 7 scale [-] *)
    r_MatrixC_5_8                  : REAL;     (* Discrete C observation matrix row 5 state 8 scale [-] *)
    r_MatrixC_6_1                  : REAL;     (* Discrete C observation matrix row 6 state 1 scale [-] *)
    r_MatrixC_6_2                  : REAL;     (* Discrete C observation matrix row 6 state 2 scale [-] *)
    r_MatrixC_6_3                  : REAL;     (* Discrete C observation matrix row 6 state 3 scale [-] *)
    r_MatrixC_6_4                  : REAL;     (* Discrete C observation matrix row 6 state 4 scale [-] *)
    r_MatrixC_6_5                  : REAL;     (* Discrete C observation matrix row 6 state 5 scale [-] *)
    r_MatrixC_6_6                  : REAL;     (* Discrete C observation matrix row 6 state 6 scale [-] *)
    r_MatrixC_6_7                  : REAL;     (* Discrete C observation matrix row 6 state 7 scale [-] *)
    r_MatrixC_6_8                  : REAL;     (* Discrete C observation matrix row 6 state 8 scale [-] *)
    r_MatrixC_7_1                  : REAL;     (* Discrete C observation matrix row 7 state 1 scale [-] *)
    r_MatrixC_7_2                  : REAL;     (* Discrete C observation matrix row 7 state 2 scale [-] *)
    r_MatrixC_7_3                  : REAL;     (* Discrete C observation matrix row 7 state 3 scale [-] *)
    r_MatrixC_7_4                  : REAL;     (* Discrete C observation matrix row 7 state 4 scale [-] *)
    r_MatrixC_7_5                  : REAL;     (* Discrete C observation matrix row 7 state 5 scale [-] *)
    r_MatrixC_7_6                  : REAL;     (* Discrete C observation matrix row 7 state 6 scale [-] *)
    r_MatrixC_7_7                  : REAL;     (* Discrete C observation matrix row 7 state 7 scale [-] *)
    r_MatrixC_7_8                  : REAL;     (* Discrete C observation matrix row 7 state 8 scale [-] *)
    r_MatrixC_8_1                  : REAL;     (* Discrete C observation matrix row 8 state 1 scale [-] *)
    r_MatrixC_8_2                  : REAL;     (* Discrete C observation matrix row 8 state 2 scale [-] *)
    r_MatrixC_8_3                  : REAL;     (* Discrete C observation matrix row 8 state 3 scale [-] *)
    r_MatrixC_8_4                  : REAL;     (* Discrete C observation matrix row 8 state 4 scale [-] *)
    r_MatrixC_8_5                  : REAL;     (* Discrete C observation matrix row 8 state 5 scale [-] *)
    r_MatrixC_8_6                  : REAL;     (* Discrete C observation matrix row 8 state 6 scale [-] *)
    r_MatrixC_8_7                  : REAL;     (* Discrete C observation matrix row 8 state 7 scale [-] *)
    r_MatrixC_8_8                  : REAL;     (* Discrete C observation matrix row 8 state 8 scale [-] *)
    
    (* Explicit Scalar Direct Feedthrough Elements r_MatrixD_i_j *)
    r_MatrixD_1_1                  : REAL;     (* Discrete D direct feedthrough row 1 column 1 [-] *)
    r_MatrixD_1_2                  : REAL;     (* Discrete D direct feedthrough row 1 column 2 [-] *)
    r_MatrixD_1_3                  : REAL;     (* Discrete D direct feedthrough row 1 column 3 [-] *)
    r_MatrixD_2_1                  : REAL;     (* Discrete D direct feedthrough row 2 column 1 [-] *)
    r_MatrixD_2_2                  : REAL;     (* Discrete D direct feedthrough row 2 column 2 [-] *)
    r_MatrixD_2_3                  : REAL;     (* Discrete D direct feedthrough row 2 column 3 [-] *)
    r_MatrixD_3_1                  : REAL;     (* Discrete D direct feedthrough row 3 column 1 [-] *)
    r_MatrixD_3_2                  : REAL;     (* Discrete D direct feedthrough row 3 column 2 [-] *)
    r_MatrixD_3_3                  : REAL;     (* Discrete D direct feedthrough row 3 column 3 [-] *)
    r_MatrixD_4_1                  : REAL;     (* Discrete D direct feedthrough row 4 column 1 [-] *)
    r_MatrixD_4_2                  : REAL;     (* Discrete D direct feedthrough row 4 column 2 [-] *)
    r_MatrixD_4_3                  : REAL;     (* Discrete D direct feedthrough row 4 column 3 [-] *)
    r_MatrixD_5_1                  : REAL;     (* Discrete D direct feedthrough row 5 column 1 [-] *)
    r_MatrixD_5_2                  : REAL;     (* Discrete D direct feedthrough row 5 column 2 [-] *)
    r_MatrixD_5_3                  : REAL;     (* Discrete D direct feedthrough row 5 column 3 [-] *)
    r_MatrixD_6_1                  : REAL;     (* Discrete D direct feedthrough row 6 column 1 [-] *)
    r_MatrixD_6_2                  : REAL;     (* Discrete D direct feedthrough row 6 column 2 [-] *)
    r_MatrixD_6_3                  : REAL;     (* Discrete D direct feedthrough row 6 column 3 [-] *)
    r_MatrixD_7_1                  : REAL;     (* Discrete D direct feedthrough row 7 column 1 [-] *)
    r_MatrixD_7_2                  : REAL;     (* Discrete D direct feedthrough row 7 column 2 [-] *)
    r_MatrixD_7_3                  : REAL;     (* Discrete D direct feedthrough row 7 column 3 [-] *)
    r_MatrixD_8_1                  : REAL;     (* Discrete D direct feedthrough row 8 column 1 [-] *)
    r_MatrixD_8_2                  : REAL;     (* Discrete D direct feedthrough row 8 column 2 [-] *)
    r_MatrixD_8_3                  : REAL;     (* Discrete D direct feedthrough row 8 column 3 [-] *)
    
    (* Explicit Scalar Observer Kalman Gain Elements r_MatrixL_i_j *)
    r_MatrixL_1_1                  : REAL;     (* Kalman observer innovation gain row 1 innovation 1 [-] *)
    r_MatrixL_1_2                  : REAL;     (* Kalman observer innovation gain row 1 innovation 2 [-] *)
    r_MatrixL_1_3                  : REAL;     (* Kalman observer innovation gain row 1 innovation 3 [-] *)
    r_MatrixL_1_4                  : REAL;     (* Kalman observer innovation gain row 1 innovation 4 [-] *)
    r_MatrixL_1_5                  : REAL;     (* Kalman observer innovation gain row 1 innovation 5 [-] *)
    r_MatrixL_1_6                  : REAL;     (* Kalman observer innovation gain row 1 innovation 6 [-] *)
    r_MatrixL_1_7                  : REAL;     (* Kalman observer innovation gain row 1 innovation 7 [-] *)
    r_MatrixL_1_8                  : REAL;     (* Kalman observer innovation gain row 1 innovation 8 [-] *)
    r_MatrixL_2_1                  : REAL;     (* Kalman observer innovation gain row 2 innovation 1 [-] *)
    r_MatrixL_2_2                  : REAL;     (* Kalman observer innovation gain row 2 innovation 2 [-] *)
    r_MatrixL_2_3                  : REAL;     (* Kalman observer innovation gain row 2 innovation 3 [-] *)
    r_MatrixL_2_4                  : REAL;     (* Kalman observer innovation gain row 2 innovation 4 [-] *)
    r_MatrixL_2_5                  : REAL;     (* Kalman observer innovation gain row 2 innovation 5 [-] *)
    r_MatrixL_2_6                  : REAL;     (* Kalman observer innovation gain row 2 innovation 6 [-] *)
    r_MatrixL_2_7                  : REAL;     (* Kalman observer innovation gain row 2 innovation 7 [-] *)
    r_MatrixL_2_8                  : REAL;     (* Kalman observer innovation gain row 2 innovation 8 [-] *)
    r_MatrixL_3_1                  : REAL;     (* Kalman observer innovation gain row 3 innovation 1 [-] *)
    r_MatrixL_3_2                  : REAL;     (* Kalman observer innovation gain row 3 innovation 2 [-] *)
    r_MatrixL_3_3                  : REAL;     (* Kalman observer innovation gain row 3 innovation 3 [-] *)
    r_MatrixL_3_4                  : REAL;     (* Kalman observer innovation gain row 3 innovation 4 [-] *)
    r_MatrixL_3_5                  : REAL;     (* Kalman observer innovation gain row 3 innovation 5 [-] *)
    r_MatrixL_3_6                  : REAL;     (* Kalman observer innovation gain row 3 innovation 6 [-] *)
    r_MatrixL_3_7                  : REAL;     (* Kalman observer innovation gain row 3 innovation 7 [-] *)
    r_MatrixL_3_8                  : REAL;     (* Kalman observer innovation gain row 3 innovation 8 [-] *)
    r_MatrixL_4_1                  : REAL;     (* Kalman observer innovation gain row 4 innovation 1 [-] *)
    r_MatrixL_4_2                  : REAL;     (* Kalman observer innovation gain row 4 innovation 2 [-] *)
    r_MatrixL_4_3                  : REAL;     (* Kalman observer innovation gain row 4 innovation 3 [-] *)
    r_MatrixL_4_4                  : REAL;     (* Kalman observer innovation gain row 4 innovation 4 [-] *)
    r_MatrixL_4_5                  : REAL;     (* Kalman observer innovation gain row 4 innovation 5 [-] *)
    r_MatrixL_4_6                  : REAL;     (* Kalman observer innovation gain row 4 innovation 6 [-] *)
    r_MatrixL_4_7                  : REAL;     (* Kalman observer innovation gain row 4 innovation 7 [-] *)
    r_MatrixL_4_8                  : REAL;     (* Kalman observer innovation gain row 4 innovation 8 [-] *)
    r_MatrixL_5_1                  : REAL;     (* Kalman observer innovation gain row 5 innovation 1 [-] *)
    r_MatrixL_5_2                  : REAL;     (* Kalman observer innovation gain row 5 innovation 2 [-] *)
    r_MatrixL_5_3                  : REAL;     (* Kalman observer innovation gain row 5 innovation 3 [-] *)
    r_MatrixL_5_4                  : REAL;     (* Kalman observer innovation gain row 5 innovation 4 [-] *)
    r_MatrixL_5_5                  : REAL;     (* Kalman observer innovation gain row 5 innovation 5 [-] *)
    r_MatrixL_5_6                  : REAL;     (* Kalman observer innovation gain row 5 innovation 6 [-] *)
    r_MatrixL_5_7                  : REAL;     (* Kalman observer innovation gain row 5 innovation 7 [-] *)
    r_MatrixL_5_8                  : REAL;     (* Kalman observer innovation gain row 5 innovation 8 [-] *)
    r_MatrixL_6_1                  : REAL;     (* Kalman observer innovation gain row 6 innovation 1 [-] *)
    r_MatrixL_6_2                  : REAL;     (* Kalman observer innovation gain row 6 innovation 2 [-] *)
    r_MatrixL_6_3                  : REAL;     (* Kalman observer innovation gain row 6 innovation 3 [-] *)
    r_MatrixL_6_4                  : REAL;     (* Kalman observer innovation gain row 6 innovation 4 [-] *)
    r_MatrixL_6_5                  : REAL;     (* Kalman observer innovation gain row 6 innovation 5 [-] *)
    r_MatrixL_6_6                  : REAL;     (* Kalman observer innovation gain row 6 innovation 6 [-] *)
    r_MatrixL_6_7                  : REAL;     (* Kalman observer innovation gain row 6 innovation 7 [-] *)
    r_MatrixL_6_8                  : REAL;     (* Kalman observer innovation gain row 6 innovation 8 [-] *)
    r_MatrixL_7_1                  : REAL;     (* Kalman observer innovation gain row 7 innovation 1 [-] *)
    r_MatrixL_7_2                  : REAL;     (* Kalman observer innovation gain row 7 innovation 2 [-] *)
    r_MatrixL_7_3                  : REAL;     (* Kalman observer innovation gain row 7 innovation 3 [-] *)
    r_MatrixL_7_4                  : REAL;     (* Kalman observer innovation gain row 7 innovation 4 [-] *)
    r_MatrixL_7_5                  : REAL;     (* Kalman observer innovation gain row 7 innovation 5 [-] *)
    r_MatrixL_7_6                  : REAL;     (* Kalman observer innovation gain row 7 innovation 6 [-] *)
    r_MatrixL_7_7                  : REAL;     (* Kalman observer innovation gain row 7 innovation 7 [-] *)
    r_MatrixL_7_8                  : REAL;     (* Kalman observer innovation gain row 7 innovation 8 [-] *)
    r_MatrixL_8_1                  : REAL;     (* Kalman observer innovation gain row 8 innovation 1 [-] *)
    r_MatrixL_8_2                  : REAL;     (* Kalman observer innovation gain row 8 innovation 2 [-] *)
    r_MatrixL_8_3                  : REAL;     (* Kalman observer innovation gain row 8 innovation 3 [-] *)
    r_MatrixL_8_4                  : REAL;     (* Kalman observer innovation gain row 8 innovation 4 [-] *)
    r_MatrixL_8_5                  : REAL;     (* Kalman observer innovation gain row 8 innovation 5 [-] *)
    r_MatrixL_8_6                  : REAL;     (* Kalman observer innovation gain row 8 innovation 6 [-] *)
    r_MatrixL_8_7                  : REAL;     (* Kalman observer innovation gain row 8 innovation 7 [-] *)
    r_MatrixL_8_8                  : REAL;     (* Kalman observer innovation gain row 8 innovation 8 [-] *)
    
    (* State Vectors & Kalman Estimates *)
    aState_x                      : ARRAY[1..8] OF REAL; (* State vector x[k] *)
    aState_x_next                 : ARRAY[1..8] OF REAL; (* Propagated state vector x[k+1] *)
    aState_x_est                  : ARRAY[1..8] OF REAL; (* Observer estimated state vector *)
    aState_x_err                  : ARRAY[1..8] OF REAL; (* State estimation error e[k] = y[k] - C*x[k] *)
    aControl_u                    : ARRAY[1..3] OF REAL; (* Control inputs u: [Mast1_Vel, Mast2_Vel, Mast3_Vel] [mm/s] *)
    aDisturbance_d                : ARRAY[1..4] OF REAL; (* Disturbance inputs d *)
    aOutput_y                     : ARRAY[1..8] OF REAL; (* Measured output vector y[k] *)
    aOutput_y_model               : ARRAY[1..8] OF REAL; (* Model predicted output vector y_model = C * x *)
    r_State_x_est_1                : REAL;     (* State 1 Kalman filtered estimated value *)
    r_State_x_pred_1               : REAL;     (* State 1 one-step forward predicted value *)
    r_Output_y_meas_1              : REAL;     (* Measurement output channel 1 engineering value *)
    r_Output_y_est_1               : REAL;     (* Estimated observation output channel 1 value *)
    r_State_x_est_2                : REAL;     (* State 2 Kalman filtered estimated value *)
    r_State_x_pred_2               : REAL;     (* State 2 one-step forward predicted value *)
    r_Output_y_meas_2              : REAL;     (* Measurement output channel 2 engineering value *)
    r_Output_y_est_2               : REAL;     (* Estimated observation output channel 2 value *)
    r_State_x_est_3                : REAL;     (* State 3 Kalman filtered estimated value *)
    r_State_x_pred_3               : REAL;     (* State 3 one-step forward predicted value *)
    r_Output_y_meas_3              : REAL;     (* Measurement output channel 3 engineering value *)
    r_Output_y_est_3               : REAL;     (* Estimated observation output channel 3 value *)
    r_State_x_est_4                : REAL;     (* State 4 Kalman filtered estimated value *)
    r_State_x_pred_4               : REAL;     (* State 4 one-step forward predicted value *)
    r_Output_y_meas_4              : REAL;     (* Measurement output channel 4 engineering value *)
    r_Output_y_est_4               : REAL;     (* Estimated observation output channel 4 value *)
    r_State_x_est_5                : REAL;     (* State 5 Kalman filtered estimated value *)
    r_State_x_pred_5               : REAL;     (* State 5 one-step forward predicted value *)
    r_Output_y_meas_5              : REAL;     (* Measurement output channel 5 engineering value *)
    r_Output_y_est_5               : REAL;     (* Estimated observation output channel 5 value *)
    r_State_x_est_6                : REAL;     (* State 6 Kalman filtered estimated value *)
    r_State_x_pred_6               : REAL;     (* State 6 one-step forward predicted value *)
    r_Output_y_meas_6              : REAL;     (* Measurement output channel 6 engineering value *)
    r_Output_y_est_6               : REAL;     (* Estimated observation output channel 6 value *)
    r_State_x_est_7                : REAL;     (* State 7 Kalman filtered estimated value *)
    r_State_x_pred_7               : REAL;     (* State 7 one-step forward predicted value *)
    r_Output_y_meas_7              : REAL;     (* Measurement output channel 7 engineering value *)
    r_Output_y_est_7               : REAL;     (* Estimated observation output channel 7 value *)
    r_State_x_est_8                : REAL;     (* State 8 Kalman filtered estimated value *)
    r_State_x_pred_8               : REAL;     (* State 8 one-step forward predicted value *)
    r_Output_y_meas_8              : REAL;     (* Measurement output channel 8 engineering value *)
    r_Output_y_est_8               : REAL;     (* Estimated observation output channel 8 value *)
    r_Input_u_cmd_1                : REAL;     (* Actuator control input command channel 1 *)
    r_Input_u_cmd_2                : REAL;     (* Actuator control input command channel 2 *)
    r_Input_u_cmd_3                : REAL;     (* Actuator control input command channel 3 *)
    bModel_Initialized            : BOOL := FALSE;
    
    (* ========================================================================= *)
    (* RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, N=8) VARIABLES           *)
    (* Horizon Stages h = 0 .. 7 (8-step unrolled optimization)                  *)
    (* ========================================================================= *)
    matQ_Diag                     : ARRAY[1..8] OF REAL;
    matR_Diag                     : ARRAY[1..3] OF REAL;
    matS_Diag                     : ARRAY[1..3] OF REAL;
    matP_Diag                     : ARRAY[1..8] OF REAL;
    r_DiagQ_StateCost_1            : REAL;     (* MPC Stage quadratic tracking penalty weight for state 1 *)
    r_DiagP_TerminalCost_1         : REAL;     (* MPC Terminal quadratic penalty weight for state 1 *)
    r_DiagQ_StateCost_2            : REAL;     (* MPC Stage quadratic tracking penalty weight for state 2 *)
    r_DiagP_TerminalCost_2         : REAL;     (* MPC Terminal quadratic penalty weight for state 2 *)
    r_DiagQ_StateCost_3            : REAL;     (* MPC Stage quadratic tracking penalty weight for state 3 *)
    r_DiagP_TerminalCost_3         : REAL;     (* MPC Terminal quadratic penalty weight for state 3 *)
    r_DiagQ_StateCost_4            : REAL;     (* MPC Stage quadratic tracking penalty weight for state 4 *)
    r_DiagP_TerminalCost_4         : REAL;     (* MPC Terminal quadratic penalty weight for state 4 *)
    r_DiagQ_StateCost_5            : REAL;     (* MPC Stage quadratic tracking penalty weight for state 5 *)
    r_DiagP_TerminalCost_5         : REAL;     (* MPC Terminal quadratic penalty weight for state 5 *)
    r_DiagQ_StateCost_6            : REAL;     (* MPC Stage quadratic tracking penalty weight for state 6 *)
    r_DiagP_TerminalCost_6         : REAL;     (* MPC Terminal quadratic penalty weight for state 6 *)
    r_DiagQ_StateCost_7            : REAL;     (* MPC Stage quadratic tracking penalty weight for state 7 *)
    r_DiagP_TerminalCost_7         : REAL;     (* MPC Terminal quadratic penalty weight for state 7 *)
    r_DiagQ_StateCost_8            : REAL;     (* MPC Stage quadratic tracking penalty weight for state 8 *)
    r_DiagP_TerminalCost_8         : REAL;     (* MPC Terminal quadratic penalty weight for state 8 *)
    r_DiagR_ActuatorCost_1         : REAL;     (* MPC Actuator effort quadratic penalty weight for input 1 *)
    r_DiagS_SlewCost_1             : REAL;     (* MPC Actuator rate-of-change slew penalty weight for input 1 *)
    r_DiagR_ActuatorCost_2         : REAL;     (* MPC Actuator effort quadratic penalty weight for input 2 *)
    r_DiagS_SlewCost_2             : REAL;     (* MPC Actuator rate-of-change slew penalty weight for input 2 *)
    r_DiagR_ActuatorCost_3         : REAL;     (* MPC Actuator effort quadratic penalty weight for input 3 *)
    r_DiagS_SlewCost_3             : REAL;     (* MPC Actuator rate-of-change slew penalty weight for input 3 *)
    
    (* Explicit MPC Forward State Trajectory Elements r_MPC_x_h{h}_{s} *)
    r_MPC_x_h0_1                 : REAL;     (* Horizon step 0 predicted state 1 *)
    r_MPC_x_h0_2                 : REAL;     (* Horizon step 0 predicted state 2 *)
    r_MPC_x_h0_3                 : REAL;     (* Horizon step 0 predicted state 3 *)
    r_MPC_x_h0_4                 : REAL;     (* Horizon step 0 predicted state 4 *)
    r_MPC_x_h0_5                 : REAL;     (* Horizon step 0 predicted state 5 *)
    r_MPC_x_h0_6                 : REAL;     (* Horizon step 0 predicted state 6 *)
    r_MPC_x_h0_7                 : REAL;     (* Horizon step 0 predicted state 7 *)
    r_MPC_x_h0_8                 : REAL;     (* Horizon step 0 predicted state 8 *)
    r_MPC_x_h1_1                 : REAL;     (* Horizon step 1 predicted state 1 *)
    r_MPC_x_h1_2                 : REAL;     (* Horizon step 1 predicted state 2 *)
    r_MPC_x_h1_3                 : REAL;     (* Horizon step 1 predicted state 3 *)
    r_MPC_x_h1_4                 : REAL;     (* Horizon step 1 predicted state 4 *)
    r_MPC_x_h1_5                 : REAL;     (* Horizon step 1 predicted state 5 *)
    r_MPC_x_h1_6                 : REAL;     (* Horizon step 1 predicted state 6 *)
    r_MPC_x_h1_7                 : REAL;     (* Horizon step 1 predicted state 7 *)
    r_MPC_x_h1_8                 : REAL;     (* Horizon step 1 predicted state 8 *)
    r_MPC_x_h2_1                 : REAL;     (* Horizon step 2 predicted state 1 *)
    r_MPC_x_h2_2                 : REAL;     (* Horizon step 2 predicted state 2 *)
    r_MPC_x_h2_3                 : REAL;     (* Horizon step 2 predicted state 3 *)
    r_MPC_x_h2_4                 : REAL;     (* Horizon step 2 predicted state 4 *)
    r_MPC_x_h2_5                 : REAL;     (* Horizon step 2 predicted state 5 *)
    r_MPC_x_h2_6                 : REAL;     (* Horizon step 2 predicted state 6 *)
    r_MPC_x_h2_7                 : REAL;     (* Horizon step 2 predicted state 7 *)
    r_MPC_x_h2_8                 : REAL;     (* Horizon step 2 predicted state 8 *)
    r_MPC_x_h3_1                 : REAL;     (* Horizon step 3 predicted state 1 *)
    r_MPC_x_h3_2                 : REAL;     (* Horizon step 3 predicted state 2 *)
    r_MPC_x_h3_3                 : REAL;     (* Horizon step 3 predicted state 3 *)
    r_MPC_x_h3_4                 : REAL;     (* Horizon step 3 predicted state 4 *)
    r_MPC_x_h3_5                 : REAL;     (* Horizon step 3 predicted state 5 *)
    r_MPC_x_h3_6                 : REAL;     (* Horizon step 3 predicted state 6 *)
    r_MPC_x_h3_7                 : REAL;     (* Horizon step 3 predicted state 7 *)
    r_MPC_x_h3_8                 : REAL;     (* Horizon step 3 predicted state 8 *)
    r_MPC_x_h4_1                 : REAL;     (* Horizon step 4 predicted state 1 *)
    r_MPC_x_h4_2                 : REAL;     (* Horizon step 4 predicted state 2 *)
    r_MPC_x_h4_3                 : REAL;     (* Horizon step 4 predicted state 3 *)
    r_MPC_x_h4_4                 : REAL;     (* Horizon step 4 predicted state 4 *)
    r_MPC_x_h4_5                 : REAL;     (* Horizon step 4 predicted state 5 *)
    r_MPC_x_h4_6                 : REAL;     (* Horizon step 4 predicted state 6 *)
    r_MPC_x_h4_7                 : REAL;     (* Horizon step 4 predicted state 7 *)
    r_MPC_x_h4_8                 : REAL;     (* Horizon step 4 predicted state 8 *)
    r_MPC_x_h5_1                 : REAL;     (* Horizon step 5 predicted state 1 *)
    r_MPC_x_h5_2                 : REAL;     (* Horizon step 5 predicted state 2 *)
    r_MPC_x_h5_3                 : REAL;     (* Horizon step 5 predicted state 3 *)
    r_MPC_x_h5_4                 : REAL;     (* Horizon step 5 predicted state 4 *)
    r_MPC_x_h5_5                 : REAL;     (* Horizon step 5 predicted state 5 *)
    r_MPC_x_h5_6                 : REAL;     (* Horizon step 5 predicted state 6 *)
    r_MPC_x_h5_7                 : REAL;     (* Horizon step 5 predicted state 7 *)
    r_MPC_x_h5_8                 : REAL;     (* Horizon step 5 predicted state 8 *)
    r_MPC_x_h6_1                 : REAL;     (* Horizon step 6 predicted state 1 *)
    r_MPC_x_h6_2                 : REAL;     (* Horizon step 6 predicted state 2 *)
    r_MPC_x_h6_3                 : REAL;     (* Horizon step 6 predicted state 3 *)
    r_MPC_x_h6_4                 : REAL;     (* Horizon step 6 predicted state 4 *)
    r_MPC_x_h6_5                 : REAL;     (* Horizon step 6 predicted state 5 *)
    r_MPC_x_h6_6                 : REAL;     (* Horizon step 6 predicted state 6 *)
    r_MPC_x_h6_7                 : REAL;     (* Horizon step 6 predicted state 7 *)
    r_MPC_x_h6_8                 : REAL;     (* Horizon step 6 predicted state 8 *)
    r_MPC_x_h7_1                 : REAL;     (* Horizon step 7 predicted state 1 *)
    r_MPC_x_h7_2                 : REAL;     (* Horizon step 7 predicted state 2 *)
    r_MPC_x_h7_3                 : REAL;     (* Horizon step 7 predicted state 3 *)
    r_MPC_x_h7_4                 : REAL;     (* Horizon step 7 predicted state 4 *)
    r_MPC_x_h7_5                 : REAL;     (* Horizon step 7 predicted state 5 *)
    r_MPC_x_h7_6                 : REAL;     (* Horizon step 7 predicted state 6 *)
    r_MPC_x_h7_7                 : REAL;     (* Horizon step 7 predicted state 7 *)
    r_MPC_x_h7_8                 : REAL;     (* Horizon step 7 predicted state 8 *)
    r_MPC_x_h8_1                 : REAL;     (* Horizon step 8 predicted state 1 *)
    r_MPC_x_h8_2                 : REAL;     (* Horizon step 8 predicted state 2 *)
    r_MPC_x_h8_3                 : REAL;     (* Horizon step 8 predicted state 3 *)
    r_MPC_x_h8_4                 : REAL;     (* Horizon step 8 predicted state 4 *)
    r_MPC_x_h8_5                 : REAL;     (* Horizon step 8 predicted state 5 *)
    r_MPC_x_h8_6                 : REAL;     (* Horizon step 8 predicted state 6 *)
    r_MPC_x_h8_7                 : REAL;     (* Horizon step 8 predicted state 7 *)
    r_MPC_x_h8_8                 : REAL;     (* Horizon step 8 predicted state 8 *)
    
    (* Explicit MPC Control Input Trajectory Elements r_MPC_u_h{h}_{u} *)
    r_MPC_u_h0_1                 : REAL;     (* Horizon step 0 planned control input 1 *)
    r_MPC_grad_h0_1              : REAL;     (* Horizon step 0 cost gradient with respect to control 1 *)
    r_MPC_u_h0_2                 : REAL;     (* Horizon step 0 planned control input 2 *)
    r_MPC_grad_h0_2              : REAL;     (* Horizon step 0 cost gradient with respect to control 2 *)
    r_MPC_u_h0_3                 : REAL;     (* Horizon step 0 planned control input 3 *)
    r_MPC_grad_h0_3              : REAL;     (* Horizon step 0 cost gradient with respect to control 3 *)
    r_MPC_u_h1_1                 : REAL;     (* Horizon step 1 planned control input 1 *)
    r_MPC_grad_h1_1              : REAL;     (* Horizon step 1 cost gradient with respect to control 1 *)
    r_MPC_u_h1_2                 : REAL;     (* Horizon step 1 planned control input 2 *)
    r_MPC_grad_h1_2              : REAL;     (* Horizon step 1 cost gradient with respect to control 2 *)
    r_MPC_u_h1_3                 : REAL;     (* Horizon step 1 planned control input 3 *)
    r_MPC_grad_h1_3              : REAL;     (* Horizon step 1 cost gradient with respect to control 3 *)
    r_MPC_u_h2_1                 : REAL;     (* Horizon step 2 planned control input 1 *)
    r_MPC_grad_h2_1              : REAL;     (* Horizon step 2 cost gradient with respect to control 1 *)
    r_MPC_u_h2_2                 : REAL;     (* Horizon step 2 planned control input 2 *)
    r_MPC_grad_h2_2              : REAL;     (* Horizon step 2 cost gradient with respect to control 2 *)
    r_MPC_u_h2_3                 : REAL;     (* Horizon step 2 planned control input 3 *)
    r_MPC_grad_h2_3              : REAL;     (* Horizon step 2 cost gradient with respect to control 3 *)
    r_MPC_u_h3_1                 : REAL;     (* Horizon step 3 planned control input 1 *)
    r_MPC_grad_h3_1              : REAL;     (* Horizon step 3 cost gradient with respect to control 1 *)
    r_MPC_u_h3_2                 : REAL;     (* Horizon step 3 planned control input 2 *)
    r_MPC_grad_h3_2              : REAL;     (* Horizon step 3 cost gradient with respect to control 2 *)
    r_MPC_u_h3_3                 : REAL;     (* Horizon step 3 planned control input 3 *)
    r_MPC_grad_h3_3              : REAL;     (* Horizon step 3 cost gradient with respect to control 3 *)
    r_MPC_u_h4_1                 : REAL;     (* Horizon step 4 planned control input 1 *)
    r_MPC_grad_h4_1              : REAL;     (* Horizon step 4 cost gradient with respect to control 1 *)
    r_MPC_u_h4_2                 : REAL;     (* Horizon step 4 planned control input 2 *)
    r_MPC_grad_h4_2              : REAL;     (* Horizon step 4 cost gradient with respect to control 2 *)
    r_MPC_u_h4_3                 : REAL;     (* Horizon step 4 planned control input 3 *)
    r_MPC_grad_h4_3              : REAL;     (* Horizon step 4 cost gradient with respect to control 3 *)
    r_MPC_u_h5_1                 : REAL;     (* Horizon step 5 planned control input 1 *)
    r_MPC_grad_h5_1              : REAL;     (* Horizon step 5 cost gradient with respect to control 1 *)
    r_MPC_u_h5_2                 : REAL;     (* Horizon step 5 planned control input 2 *)
    r_MPC_grad_h5_2              : REAL;     (* Horizon step 5 cost gradient with respect to control 2 *)
    r_MPC_u_h5_3                 : REAL;     (* Horizon step 5 planned control input 3 *)
    r_MPC_grad_h5_3              : REAL;     (* Horizon step 5 cost gradient with respect to control 3 *)
    r_MPC_u_h6_1                 : REAL;     (* Horizon step 6 planned control input 1 *)
    r_MPC_grad_h6_1              : REAL;     (* Horizon step 6 cost gradient with respect to control 1 *)
    r_MPC_u_h6_2                 : REAL;     (* Horizon step 6 planned control input 2 *)
    r_MPC_grad_h6_2              : REAL;     (* Horizon step 6 cost gradient with respect to control 2 *)
    r_MPC_u_h6_3                 : REAL;     (* Horizon step 6 planned control input 3 *)
    r_MPC_grad_h6_3              : REAL;     (* Horizon step 6 cost gradient with respect to control 3 *)
    r_MPC_u_h7_1                 : REAL;     (* Horizon step 7 planned control input 1 *)
    r_MPC_grad_h7_1              : REAL;     (* Horizon step 7 cost gradient with respect to control 1 *)
    r_MPC_u_h7_2                 : REAL;     (* Horizon step 7 planned control input 2 *)
    r_MPC_grad_h7_2              : REAL;     (* Horizon step 7 cost gradient with respect to control 2 *)
    r_MPC_u_h7_3                 : REAL;     (* Horizon step 7 planned control input 3 *)
    r_MPC_grad_h7_3              : REAL;     (* Horizon step 7 cost gradient with respect to control 3 *)
    
    (* Explicit MPC Backward Adjoint Costate Elements r_MPC_lambda_h{h}_{s} *)
    r_MPC_lambda_h0_1            : REAL;     (* Horizon step 0 adjoint costate multiplier for state 1 *)
    r_MPC_lambda_h0_2            : REAL;     (* Horizon step 0 adjoint costate multiplier for state 2 *)
    r_MPC_lambda_h0_3            : REAL;     (* Horizon step 0 adjoint costate multiplier for state 3 *)
    r_MPC_lambda_h0_4            : REAL;     (* Horizon step 0 adjoint costate multiplier for state 4 *)
    r_MPC_lambda_h0_5            : REAL;     (* Horizon step 0 adjoint costate multiplier for state 5 *)
    r_MPC_lambda_h0_6            : REAL;     (* Horizon step 0 adjoint costate multiplier for state 6 *)
    r_MPC_lambda_h0_7            : REAL;     (* Horizon step 0 adjoint costate multiplier for state 7 *)
    r_MPC_lambda_h0_8            : REAL;     (* Horizon step 0 adjoint costate multiplier for state 8 *)
    r_MPC_lambda_h1_1            : REAL;     (* Horizon step 1 adjoint costate multiplier for state 1 *)
    r_MPC_lambda_h1_2            : REAL;     (* Horizon step 1 adjoint costate multiplier for state 2 *)
    r_MPC_lambda_h1_3            : REAL;     (* Horizon step 1 adjoint costate multiplier for state 3 *)
    r_MPC_lambda_h1_4            : REAL;     (* Horizon step 1 adjoint costate multiplier for state 4 *)
    r_MPC_lambda_h1_5            : REAL;     (* Horizon step 1 adjoint costate multiplier for state 5 *)
    r_MPC_lambda_h1_6            : REAL;     (* Horizon step 1 adjoint costate multiplier for state 6 *)
    r_MPC_lambda_h1_7            : REAL;     (* Horizon step 1 adjoint costate multiplier for state 7 *)
    r_MPC_lambda_h1_8            : REAL;     (* Horizon step 1 adjoint costate multiplier for state 8 *)
    r_MPC_lambda_h2_1            : REAL;     (* Horizon step 2 adjoint costate multiplier for state 1 *)
    r_MPC_lambda_h2_2            : REAL;     (* Horizon step 2 adjoint costate multiplier for state 2 *)
    r_MPC_lambda_h2_3            : REAL;     (* Horizon step 2 adjoint costate multiplier for state 3 *)
    r_MPC_lambda_h2_4            : REAL;     (* Horizon step 2 adjoint costate multiplier for state 4 *)
    r_MPC_lambda_h2_5            : REAL;     (* Horizon step 2 adjoint costate multiplier for state 5 *)
    r_MPC_lambda_h2_6            : REAL;     (* Horizon step 2 adjoint costate multiplier for state 6 *)
    r_MPC_lambda_h2_7            : REAL;     (* Horizon step 2 adjoint costate multiplier for state 7 *)
    r_MPC_lambda_h2_8            : REAL;     (* Horizon step 2 adjoint costate multiplier for state 8 *)
    r_MPC_lambda_h3_1            : REAL;     (* Horizon step 3 adjoint costate multiplier for state 1 *)
    r_MPC_lambda_h3_2            : REAL;     (* Horizon step 3 adjoint costate multiplier for state 2 *)
    r_MPC_lambda_h3_3            : REAL;     (* Horizon step 3 adjoint costate multiplier for state 3 *)
    r_MPC_lambda_h3_4            : REAL;     (* Horizon step 3 adjoint costate multiplier for state 4 *)
    r_MPC_lambda_h3_5            : REAL;     (* Horizon step 3 adjoint costate multiplier for state 5 *)
    r_MPC_lambda_h3_6            : REAL;     (* Horizon step 3 adjoint costate multiplier for state 6 *)
    r_MPC_lambda_h3_7            : REAL;     (* Horizon step 3 adjoint costate multiplier for state 7 *)
    r_MPC_lambda_h3_8            : REAL;     (* Horizon step 3 adjoint costate multiplier for state 8 *)
    r_MPC_lambda_h4_1            : REAL;     (* Horizon step 4 adjoint costate multiplier for state 1 *)
    r_MPC_lambda_h4_2            : REAL;     (* Horizon step 4 adjoint costate multiplier for state 2 *)
    r_MPC_lambda_h4_3            : REAL;     (* Horizon step 4 adjoint costate multiplier for state 3 *)
    r_MPC_lambda_h4_4            : REAL;     (* Horizon step 4 adjoint costate multiplier for state 4 *)
    r_MPC_lambda_h4_5            : REAL;     (* Horizon step 4 adjoint costate multiplier for state 5 *)
    r_MPC_lambda_h4_6            : REAL;     (* Horizon step 4 adjoint costate multiplier for state 6 *)
    r_MPC_lambda_h4_7            : REAL;     (* Horizon step 4 adjoint costate multiplier for state 7 *)
    r_MPC_lambda_h4_8            : REAL;     (* Horizon step 4 adjoint costate multiplier for state 8 *)
    r_MPC_lambda_h5_1            : REAL;     (* Horizon step 5 adjoint costate multiplier for state 1 *)
    r_MPC_lambda_h5_2            : REAL;     (* Horizon step 5 adjoint costate multiplier for state 2 *)
    r_MPC_lambda_h5_3            : REAL;     (* Horizon step 5 adjoint costate multiplier for state 3 *)
    r_MPC_lambda_h5_4            : REAL;     (* Horizon step 5 adjoint costate multiplier for state 4 *)
    r_MPC_lambda_h5_5            : REAL;     (* Horizon step 5 adjoint costate multiplier for state 5 *)
    r_MPC_lambda_h5_6            : REAL;     (* Horizon step 5 adjoint costate multiplier for state 6 *)
    r_MPC_lambda_h5_7            : REAL;     (* Horizon step 5 adjoint costate multiplier for state 7 *)
    r_MPC_lambda_h5_8            : REAL;     (* Horizon step 5 adjoint costate multiplier for state 8 *)
    r_MPC_lambda_h6_1            : REAL;     (* Horizon step 6 adjoint costate multiplier for state 1 *)
    r_MPC_lambda_h6_2            : REAL;     (* Horizon step 6 adjoint costate multiplier for state 2 *)
    r_MPC_lambda_h6_3            : REAL;     (* Horizon step 6 adjoint costate multiplier for state 3 *)
    r_MPC_lambda_h6_4            : REAL;     (* Horizon step 6 adjoint costate multiplier for state 4 *)
    r_MPC_lambda_h6_5            : REAL;     (* Horizon step 6 adjoint costate multiplier for state 5 *)
    r_MPC_lambda_h6_6            : REAL;     (* Horizon step 6 adjoint costate multiplier for state 6 *)
    r_MPC_lambda_h6_7            : REAL;     (* Horizon step 6 adjoint costate multiplier for state 7 *)
    r_MPC_lambda_h6_8            : REAL;     (* Horizon step 6 adjoint costate multiplier for state 8 *)
    r_MPC_lambda_h7_1            : REAL;     (* Horizon step 7 adjoint costate multiplier for state 1 *)
    r_MPC_lambda_h7_2            : REAL;     (* Horizon step 7 adjoint costate multiplier for state 2 *)
    r_MPC_lambda_h7_3            : REAL;     (* Horizon step 7 adjoint costate multiplier for state 3 *)
    r_MPC_lambda_h7_4            : REAL;     (* Horizon step 7 adjoint costate multiplier for state 4 *)
    r_MPC_lambda_h7_5            : REAL;     (* Horizon step 7 adjoint costate multiplier for state 5 *)
    r_MPC_lambda_h7_6            : REAL;     (* Horizon step 7 adjoint costate multiplier for state 6 *)
    r_MPC_lambda_h7_7            : REAL;     (* Horizon step 7 adjoint costate multiplier for state 7 *)
    r_MPC_lambda_h7_8            : REAL;     (* Horizon step 7 adjoint costate multiplier for state 8 *)
    
    rMPC_Step_Size                : REAL := 0.015;             (* PGD descent step size alpha *)
    rMPC_Cost_J                   : REAL;                      (* Total evaluated quadratic objective cost *)
    rMPC_Cost_State               : REAL;                      (* State tracking error cost component *)
    rMPC_Cost_Effort              : REAL;                      (* Control magnitude penalty component *)
    rMPC_Cost_Slew                : REAL;                      (* Control slew rate penalty component *)
    nMPC_Iterations_Max           : INT := 12;                 (* Maximum unrolled gradient descent iterations *)
    rMPC_u_Min                    : REAL := -120.0;            (* Lower mast velocity limit [mm/s] (lowering) *)
    rMPC_u_Max                    : REAL := 150.0;             (* Upper mast velocity limit [mm/s] (raising) *)
    rMPC_du_Max                   : REAL := 25.0;              (* Maximum acceleration rate limit [mm/s2] *)
    rMast1_Position_SP_mm         : REAL;
    rMast2_Position_SP_mm         : REAL;
    rMast3_Position_SP_mm         : REAL;
    rMast1_Velocity_Cmd_mms       : REAL;
    rMast2_Velocity_Cmd_mms       : REAL;
    rMast3_Velocity_Cmd_mms       : REAL;
    rMast1_Pos_Err_mm             : REAL;
    rMast2_Pos_Err_mm             : REAL;
    rMast3_Pos_Err_mm             : REAL;
    rMast1_Pos_Err_Integral       : REAL;
    rMast2_Pos_Err_Integral       : REAL;
    rMast3_Pos_Err_Integral       : REAL;
    
    (* ========================================================================= *)
    (* 17-STAGE DETERMINISTIC PACKML FINITE STATE MACHINE VARIABLES             *)
    (* ========================================================================= *)
    nPackML_State                 : INT := 1; (* Initial state: CLEARING *)
    nPackML_NextState             : INT := 1;
    nPackML_PrevState             : INT := 1;
    dintPackML_State_Timer_ms     : DINT := 0; (* Dwell timer in active state [ms] *)
    bPackML_State_Complete        : BOOL := FALSE;
    bPackML_Transition_Trigger    : BOOL := FALSE;
    nSubState_Step                : INT := 0;
    dintSubState_Timer_ms         : DINT := 0;
    rArc_Heating_Energy_Total_kWh : REAL := 0.0;
    rArgon_Total_Injected_Nm3     : REAL := 0.0;
    bElectrode_BoreIn_Active      : BOOL := FALSE;
    bDesulfurization_Active       : BOOL := FALSE;
    bSoftRinse_Active             : BOOL := FALSE;
    
    (* ========================================================================= *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM DATA STRUCTURES (32 CHANNELS)     *)
    (* ========================================================================= *)
    (* Alarm Channel 01: PhaseA_Impedance [mOhm] *)
    r_Alm_PV_01                : REAL;     (* Channel 01 Process Variable [mOhm] *)
    r_Alm_HH_Lim_01            : REAL;     (* Channel 01 High-High Trip Threshold [mOhm] *)
    r_Alm_H_Lim_01             : REAL;     (* Channel 01 High Warning Threshold [mOhm] *)
    r_Alm_L_Lim_01             : REAL;     (* Channel 01 Low Warning Threshold [mOhm] *)
    r_Alm_LL_Lim_01            : REAL;     (* Channel 01 Low-Low Trip Threshold [mOhm] *)
    r_Alm_DB_01                : REAL;     (* Channel 01 Hysteresis Deadband [mOhm] *)
    b_Alm_Act_HH_01            : BOOL;     (* Channel 01 High-High Active Flag *)
    b_Alm_Act_H_01             : BOOL;     (* Channel 01 High Active Flag *)
    b_Alm_Act_L_01             : BOOL;     (* Channel 01 Low Active Flag *)
    b_Alm_Act_LL_01            : BOOL;     (* Channel 01 Low-Low Active Flag *)
    b_Alm_Ack_HH_01            : BOOL;     (* Channel 01 High-High Acknowledged Flag *)
    b_Alm_Ack_H_01             : BOOL;     (* Channel 01 High Acknowledged Flag *)
    b_Alm_Ack_L_01             : BOOL;     (* Channel 01 Low Acknowledged Flag *)
    b_Alm_Ack_LL_01            : BOOL;     (* Channel 01 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_01          : INT;      (* Channel 01 Filter Debounce Counter *)
    dint_Alm_Escalate_01_ms    : DINT;     (* Channel 01 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 02: PhaseB_Impedance [mOhm] *)
    r_Alm_PV_02                : REAL;     (* Channel 02 Process Variable [mOhm] *)
    r_Alm_HH_Lim_02            : REAL;     (* Channel 02 High-High Trip Threshold [mOhm] *)
    r_Alm_H_Lim_02             : REAL;     (* Channel 02 High Warning Threshold [mOhm] *)
    r_Alm_L_Lim_02             : REAL;     (* Channel 02 Low Warning Threshold [mOhm] *)
    r_Alm_LL_Lim_02            : REAL;     (* Channel 02 Low-Low Trip Threshold [mOhm] *)
    r_Alm_DB_02                : REAL;     (* Channel 02 Hysteresis Deadband [mOhm] *)
    b_Alm_Act_HH_02            : BOOL;     (* Channel 02 High-High Active Flag *)
    b_Alm_Act_H_02             : BOOL;     (* Channel 02 High Active Flag *)
    b_Alm_Act_L_02             : BOOL;     (* Channel 02 Low Active Flag *)
    b_Alm_Act_LL_02            : BOOL;     (* Channel 02 Low-Low Active Flag *)
    b_Alm_Ack_HH_02            : BOOL;     (* Channel 02 High-High Acknowledged Flag *)
    b_Alm_Ack_H_02             : BOOL;     (* Channel 02 High Acknowledged Flag *)
    b_Alm_Ack_L_02             : BOOL;     (* Channel 02 Low Acknowledged Flag *)
    b_Alm_Ack_LL_02            : BOOL;     (* Channel 02 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_02          : INT;      (* Channel 02 Filter Debounce Counter *)
    dint_Alm_Escalate_02_ms    : DINT;     (* Channel 02 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 03: PhaseC_Impedance [mOhm] *)
    r_Alm_PV_03                : REAL;     (* Channel 03 Process Variable [mOhm] *)
    r_Alm_HH_Lim_03            : REAL;     (* Channel 03 High-High Trip Threshold [mOhm] *)
    r_Alm_H_Lim_03             : REAL;     (* Channel 03 High Warning Threshold [mOhm] *)
    r_Alm_L_Lim_03             : REAL;     (* Channel 03 Low Warning Threshold [mOhm] *)
    r_Alm_LL_Lim_03            : REAL;     (* Channel 03 Low-Low Trip Threshold [mOhm] *)
    r_Alm_DB_03                : REAL;     (* Channel 03 Hysteresis Deadband [mOhm] *)
    b_Alm_Act_HH_03            : BOOL;     (* Channel 03 High-High Active Flag *)
    b_Alm_Act_H_03             : BOOL;     (* Channel 03 High Active Flag *)
    b_Alm_Act_L_03             : BOOL;     (* Channel 03 Low Active Flag *)
    b_Alm_Act_LL_03            : BOOL;     (* Channel 03 Low-Low Active Flag *)
    b_Alm_Ack_HH_03            : BOOL;     (* Channel 03 High-High Acknowledged Flag *)
    b_Alm_Ack_H_03             : BOOL;     (* Channel 03 High Acknowledged Flag *)
    b_Alm_Ack_L_03             : BOOL;     (* Channel 03 Low Acknowledged Flag *)
    b_Alm_Ack_LL_03            : BOOL;     (* Channel 03 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_03          : INT;      (* Channel 03 Filter Debounce Counter *)
    dint_Alm_Escalate_03_ms    : DINT;     (* Channel 03 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 04: PhaseA_Current [kA] *)
    r_Alm_PV_04                : REAL;     (* Channel 04 Process Variable [kA] *)
    r_Alm_HH_Lim_04            : REAL;     (* Channel 04 High-High Trip Threshold [kA] *)
    r_Alm_H_Lim_04             : REAL;     (* Channel 04 High Warning Threshold [kA] *)
    r_Alm_L_Lim_04             : REAL;     (* Channel 04 Low Warning Threshold [kA] *)
    r_Alm_LL_Lim_04            : REAL;     (* Channel 04 Low-Low Trip Threshold [kA] *)
    r_Alm_DB_04                : REAL;     (* Channel 04 Hysteresis Deadband [kA] *)
    b_Alm_Act_HH_04            : BOOL;     (* Channel 04 High-High Active Flag *)
    b_Alm_Act_H_04             : BOOL;     (* Channel 04 High Active Flag *)
    b_Alm_Act_L_04             : BOOL;     (* Channel 04 Low Active Flag *)
    b_Alm_Act_LL_04            : BOOL;     (* Channel 04 Low-Low Active Flag *)
    b_Alm_Ack_HH_04            : BOOL;     (* Channel 04 High-High Acknowledged Flag *)
    b_Alm_Ack_H_04             : BOOL;     (* Channel 04 High Acknowledged Flag *)
    b_Alm_Ack_L_04             : BOOL;     (* Channel 04 Low Acknowledged Flag *)
    b_Alm_Ack_LL_04            : BOOL;     (* Channel 04 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_04          : INT;      (* Channel 04 Filter Debounce Counter *)
    dint_Alm_Escalate_04_ms    : DINT;     (* Channel 04 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 05: PhaseB_Current [kA] *)
    r_Alm_PV_05                : REAL;     (* Channel 05 Process Variable [kA] *)
    r_Alm_HH_Lim_05            : REAL;     (* Channel 05 High-High Trip Threshold [kA] *)
    r_Alm_H_Lim_05             : REAL;     (* Channel 05 High Warning Threshold [kA] *)
    r_Alm_L_Lim_05             : REAL;     (* Channel 05 Low Warning Threshold [kA] *)
    r_Alm_LL_Lim_05            : REAL;     (* Channel 05 Low-Low Trip Threshold [kA] *)
    r_Alm_DB_05                : REAL;     (* Channel 05 Hysteresis Deadband [kA] *)
    b_Alm_Act_HH_05            : BOOL;     (* Channel 05 High-High Active Flag *)
    b_Alm_Act_H_05             : BOOL;     (* Channel 05 High Active Flag *)
    b_Alm_Act_L_05             : BOOL;     (* Channel 05 Low Active Flag *)
    b_Alm_Act_LL_05            : BOOL;     (* Channel 05 Low-Low Active Flag *)
    b_Alm_Ack_HH_05            : BOOL;     (* Channel 05 High-High Acknowledged Flag *)
    b_Alm_Ack_H_05             : BOOL;     (* Channel 05 High Acknowledged Flag *)
    b_Alm_Ack_L_05             : BOOL;     (* Channel 05 Low Acknowledged Flag *)
    b_Alm_Ack_LL_05            : BOOL;     (* Channel 05 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_05          : INT;      (* Channel 05 Filter Debounce Counter *)
    dint_Alm_Escalate_05_ms    : DINT;     (* Channel 05 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 06: PhaseC_Current [kA] *)
    r_Alm_PV_06                : REAL;     (* Channel 06 Process Variable [kA] *)
    r_Alm_HH_Lim_06            : REAL;     (* Channel 06 High-High Trip Threshold [kA] *)
    r_Alm_H_Lim_06             : REAL;     (* Channel 06 High Warning Threshold [kA] *)
    r_Alm_L_Lim_06             : REAL;     (* Channel 06 Low Warning Threshold [kA] *)
    r_Alm_LL_Lim_06            : REAL;     (* Channel 06 Low-Low Trip Threshold [kA] *)
    r_Alm_DB_06                : REAL;     (* Channel 06 Hysteresis Deadband [kA] *)
    b_Alm_Act_HH_06            : BOOL;     (* Channel 06 High-High Active Flag *)
    b_Alm_Act_H_06             : BOOL;     (* Channel 06 High Active Flag *)
    b_Alm_Act_L_06             : BOOL;     (* Channel 06 Low Active Flag *)
    b_Alm_Act_LL_06            : BOOL;     (* Channel 06 Low-Low Active Flag *)
    b_Alm_Ack_HH_06            : BOOL;     (* Channel 06 High-High Acknowledged Flag *)
    b_Alm_Ack_H_06             : BOOL;     (* Channel 06 High Acknowledged Flag *)
    b_Alm_Ack_L_06             : BOOL;     (* Channel 06 Low Acknowledged Flag *)
    b_Alm_Ack_LL_06            : BOOL;     (* Channel 06 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_06          : INT;      (* Channel 06 Filter Debounce Counter *)
    dint_Alm_Escalate_06_ms    : DINT;     (* Channel 06 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 07: PhaseA_Voltage [V] *)
    r_Alm_PV_07                : REAL;     (* Channel 07 Process Variable [V] *)
    r_Alm_HH_Lim_07            : REAL;     (* Channel 07 High-High Trip Threshold [V] *)
    r_Alm_H_Lim_07             : REAL;     (* Channel 07 High Warning Threshold [V] *)
    r_Alm_L_Lim_07             : REAL;     (* Channel 07 Low Warning Threshold [V] *)
    r_Alm_LL_Lim_07            : REAL;     (* Channel 07 Low-Low Trip Threshold [V] *)
    r_Alm_DB_07                : REAL;     (* Channel 07 Hysteresis Deadband [V] *)
    b_Alm_Act_HH_07            : BOOL;     (* Channel 07 High-High Active Flag *)
    b_Alm_Act_H_07             : BOOL;     (* Channel 07 High Active Flag *)
    b_Alm_Act_L_07             : BOOL;     (* Channel 07 Low Active Flag *)
    b_Alm_Act_LL_07            : BOOL;     (* Channel 07 Low-Low Active Flag *)
    b_Alm_Ack_HH_07            : BOOL;     (* Channel 07 High-High Acknowledged Flag *)
    b_Alm_Ack_H_07             : BOOL;     (* Channel 07 High Acknowledged Flag *)
    b_Alm_Ack_L_07             : BOOL;     (* Channel 07 Low Acknowledged Flag *)
    b_Alm_Ack_LL_07            : BOOL;     (* Channel 07 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_07          : INT;      (* Channel 07 Filter Debounce Counter *)
    dint_Alm_Escalate_07_ms    : DINT;     (* Channel 07 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 08: PhaseB_Voltage [V] *)
    r_Alm_PV_08                : REAL;     (* Channel 08 Process Variable [V] *)
    r_Alm_HH_Lim_08            : REAL;     (* Channel 08 High-High Trip Threshold [V] *)
    r_Alm_H_Lim_08             : REAL;     (* Channel 08 High Warning Threshold [V] *)
    r_Alm_L_Lim_08             : REAL;     (* Channel 08 Low Warning Threshold [V] *)
    r_Alm_LL_Lim_08            : REAL;     (* Channel 08 Low-Low Trip Threshold [V] *)
    r_Alm_DB_08                : REAL;     (* Channel 08 Hysteresis Deadband [V] *)
    b_Alm_Act_HH_08            : BOOL;     (* Channel 08 High-High Active Flag *)
    b_Alm_Act_H_08             : BOOL;     (* Channel 08 High Active Flag *)
    b_Alm_Act_L_08             : BOOL;     (* Channel 08 Low Active Flag *)
    b_Alm_Act_LL_08            : BOOL;     (* Channel 08 Low-Low Active Flag *)
    b_Alm_Ack_HH_08            : BOOL;     (* Channel 08 High-High Acknowledged Flag *)
    b_Alm_Ack_H_08             : BOOL;     (* Channel 08 High Acknowledged Flag *)
    b_Alm_Ack_L_08             : BOOL;     (* Channel 08 Low Acknowledged Flag *)
    b_Alm_Ack_LL_08            : BOOL;     (* Channel 08 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_08          : INT;      (* Channel 08 Filter Debounce Counter *)
    dint_Alm_Escalate_08_ms    : DINT;     (* Channel 08 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 09: PhaseC_Voltage [V] *)
    r_Alm_PV_09                : REAL;     (* Channel 09 Process Variable [V] *)
    r_Alm_HH_Lim_09            : REAL;     (* Channel 09 High-High Trip Threshold [V] *)
    r_Alm_H_Lim_09             : REAL;     (* Channel 09 High Warning Threshold [V] *)
    r_Alm_L_Lim_09             : REAL;     (* Channel 09 Low Warning Threshold [V] *)
    r_Alm_LL_Lim_09            : REAL;     (* Channel 09 Low-Low Trip Threshold [V] *)
    r_Alm_DB_09                : REAL;     (* Channel 09 Hysteresis Deadband [V] *)
    b_Alm_Act_HH_09            : BOOL;     (* Channel 09 High-High Active Flag *)
    b_Alm_Act_H_09             : BOOL;     (* Channel 09 High Active Flag *)
    b_Alm_Act_L_09             : BOOL;     (* Channel 09 Low Active Flag *)
    b_Alm_Act_LL_09            : BOOL;     (* Channel 09 Low-Low Active Flag *)
    b_Alm_Ack_HH_09            : BOOL;     (* Channel 09 High-High Acknowledged Flag *)
    b_Alm_Ack_H_09             : BOOL;     (* Channel 09 High Acknowledged Flag *)
    b_Alm_Ack_L_09             : BOOL;     (* Channel 09 Low Acknowledged Flag *)
    b_Alm_Ack_LL_09            : BOOL;     (* Channel 09 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_09          : INT;      (* Channel 09 Filter Debounce Counter *)
    dint_Alm_Escalate_09_ms    : DINT;     (* Channel 09 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 10: Mast1_Head_Press [bar] *)
    r_Alm_PV_10                : REAL;     (* Channel 10 Process Variable [bar] *)
    r_Alm_HH_Lim_10            : REAL;     (* Channel 10 High-High Trip Threshold [bar] *)
    r_Alm_H_Lim_10             : REAL;     (* Channel 10 High Warning Threshold [bar] *)
    r_Alm_L_Lim_10             : REAL;     (* Channel 10 Low Warning Threshold [bar] *)
    r_Alm_LL_Lim_10            : REAL;     (* Channel 10 Low-Low Trip Threshold [bar] *)
    r_Alm_DB_10                : REAL;     (* Channel 10 Hysteresis Deadband [bar] *)
    b_Alm_Act_HH_10            : BOOL;     (* Channel 10 High-High Active Flag *)
    b_Alm_Act_H_10             : BOOL;     (* Channel 10 High Active Flag *)
    b_Alm_Act_L_10             : BOOL;     (* Channel 10 Low Active Flag *)
    b_Alm_Act_LL_10            : BOOL;     (* Channel 10 Low-Low Active Flag *)
    b_Alm_Ack_HH_10            : BOOL;     (* Channel 10 High-High Acknowledged Flag *)
    b_Alm_Ack_H_10             : BOOL;     (* Channel 10 High Acknowledged Flag *)
    b_Alm_Ack_L_10             : BOOL;     (* Channel 10 Low Acknowledged Flag *)
    b_Alm_Ack_LL_10            : BOOL;     (* Channel 10 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_10          : INT;      (* Channel 10 Filter Debounce Counter *)
    dint_Alm_Escalate_10_ms    : DINT;     (* Channel 10 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 11: Mast2_Head_Press [bar] *)
    r_Alm_PV_11                : REAL;     (* Channel 11 Process Variable [bar] *)
    r_Alm_HH_Lim_11            : REAL;     (* Channel 11 High-High Trip Threshold [bar] *)
    r_Alm_H_Lim_11             : REAL;     (* Channel 11 High Warning Threshold [bar] *)
    r_Alm_L_Lim_11             : REAL;     (* Channel 11 Low Warning Threshold [bar] *)
    r_Alm_LL_Lim_11            : REAL;     (* Channel 11 Low-Low Trip Threshold [bar] *)
    r_Alm_DB_11                : REAL;     (* Channel 11 Hysteresis Deadband [bar] *)
    b_Alm_Act_HH_11            : BOOL;     (* Channel 11 High-High Active Flag *)
    b_Alm_Act_H_11             : BOOL;     (* Channel 11 High Active Flag *)
    b_Alm_Act_L_11             : BOOL;     (* Channel 11 Low Active Flag *)
    b_Alm_Act_LL_11            : BOOL;     (* Channel 11 Low-Low Active Flag *)
    b_Alm_Ack_HH_11            : BOOL;     (* Channel 11 High-High Acknowledged Flag *)
    b_Alm_Ack_H_11             : BOOL;     (* Channel 11 High Acknowledged Flag *)
    b_Alm_Ack_L_11             : BOOL;     (* Channel 11 Low Acknowledged Flag *)
    b_Alm_Ack_LL_11            : BOOL;     (* Channel 11 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_11          : INT;      (* Channel 11 Filter Debounce Counter *)
    dint_Alm_Escalate_11_ms    : DINT;     (* Channel 11 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 12: Mast3_Head_Press [bar] *)
    r_Alm_PV_12                : REAL;     (* Channel 12 Process Variable [bar] *)
    r_Alm_HH_Lim_12            : REAL;     (* Channel 12 High-High Trip Threshold [bar] *)
    r_Alm_H_Lim_12             : REAL;     (* Channel 12 High Warning Threshold [bar] *)
    r_Alm_L_Lim_12             : REAL;     (* Channel 12 Low Warning Threshold [bar] *)
    r_Alm_LL_Lim_12            : REAL;     (* Channel 12 Low-Low Trip Threshold [bar] *)
    r_Alm_DB_12                : REAL;     (* Channel 12 Hysteresis Deadband [bar] *)
    b_Alm_Act_HH_12            : BOOL;     (* Channel 12 High-High Active Flag *)
    b_Alm_Act_H_12             : BOOL;     (* Channel 12 High Active Flag *)
    b_Alm_Act_L_12             : BOOL;     (* Channel 12 Low Active Flag *)
    b_Alm_Act_LL_12            : BOOL;     (* Channel 12 Low-Low Active Flag *)
    b_Alm_Ack_HH_12            : BOOL;     (* Channel 12 High-High Acknowledged Flag *)
    b_Alm_Ack_H_12             : BOOL;     (* Channel 12 High Acknowledged Flag *)
    b_Alm_Ack_L_12             : BOOL;     (* Channel 12 Low Acknowledged Flag *)
    b_Alm_Ack_LL_12            : BOOL;     (* Channel 12 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_12          : INT;      (* Channel 12 Filter Debounce Counter *)
    dint_Alm_Escalate_12_ms    : DINT;     (* Channel 12 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 13: HPU_Supply_Press [bar] *)
    r_Alm_PV_13                : REAL;     (* Channel 13 Process Variable [bar] *)
    r_Alm_HH_Lim_13            : REAL;     (* Channel 13 High-High Trip Threshold [bar] *)
    r_Alm_H_Lim_13             : REAL;     (* Channel 13 High Warning Threshold [bar] *)
    r_Alm_L_Lim_13             : REAL;     (* Channel 13 Low Warning Threshold [bar] *)
    r_Alm_LL_Lim_13            : REAL;     (* Channel 13 Low-Low Trip Threshold [bar] *)
    r_Alm_DB_13                : REAL;     (* Channel 13 Hysteresis Deadband [bar] *)
    b_Alm_Act_HH_13            : BOOL;     (* Channel 13 High-High Active Flag *)
    b_Alm_Act_H_13             : BOOL;     (* Channel 13 High Active Flag *)
    b_Alm_Act_L_13             : BOOL;     (* Channel 13 Low Active Flag *)
    b_Alm_Act_LL_13            : BOOL;     (* Channel 13 Low-Low Active Flag *)
    b_Alm_Ack_HH_13            : BOOL;     (* Channel 13 High-High Acknowledged Flag *)
    b_Alm_Ack_H_13             : BOOL;     (* Channel 13 High Acknowledged Flag *)
    b_Alm_Ack_L_13             : BOOL;     (* Channel 13 Low Acknowledged Flag *)
    b_Alm_Ack_LL_13            : BOOL;     (* Channel 13 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_13          : INT;      (* Channel 13 Filter Debounce Counter *)
    dint_Alm_Escalate_13_ms    : DINT;     (* Channel 13 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 14: Hydraulic_Oil_Temp [deg C] *)
    r_Alm_PV_14                : REAL;     (* Channel 14 Process Variable [deg C] *)
    r_Alm_HH_Lim_14            : REAL;     (* Channel 14 High-High Trip Threshold [deg C] *)
    r_Alm_H_Lim_14             : REAL;     (* Channel 14 High Warning Threshold [deg C] *)
    r_Alm_L_Lim_14             : REAL;     (* Channel 14 Low Warning Threshold [deg C] *)
    r_Alm_LL_Lim_14            : REAL;     (* Channel 14 Low-Low Trip Threshold [deg C] *)
    r_Alm_DB_14                : REAL;     (* Channel 14 Hysteresis Deadband [deg C] *)
    b_Alm_Act_HH_14            : BOOL;     (* Channel 14 High-High Active Flag *)
    b_Alm_Act_H_14             : BOOL;     (* Channel 14 High Active Flag *)
    b_Alm_Act_L_14             : BOOL;     (* Channel 14 Low Active Flag *)
    b_Alm_Act_LL_14            : BOOL;     (* Channel 14 Low-Low Active Flag *)
    b_Alm_Ack_HH_14            : BOOL;     (* Channel 14 High-High Acknowledged Flag *)
    b_Alm_Ack_H_14             : BOOL;     (* Channel 14 High Acknowledged Flag *)
    b_Alm_Ack_L_14             : BOOL;     (* Channel 14 Low Acknowledged Flag *)
    b_Alm_Ack_LL_14            : BOOL;     (* Channel 14 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_14          : INT;      (* Channel 14 Filter Debounce Counter *)
    dint_Alm_Escalate_14_ms    : DINT;     (* Channel 14 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 15: PorousPlug1_Press [bar] *)
    r_Alm_PV_15                : REAL;     (* Channel 15 Process Variable [bar] *)
    r_Alm_HH_Lim_15            : REAL;     (* Channel 15 High-High Trip Threshold [bar] *)
    r_Alm_H_Lim_15             : REAL;     (* Channel 15 High Warning Threshold [bar] *)
    r_Alm_L_Lim_15             : REAL;     (* Channel 15 Low Warning Threshold [bar] *)
    r_Alm_LL_Lim_15            : REAL;     (* Channel 15 Low-Low Trip Threshold [bar] *)
    r_Alm_DB_15                : REAL;     (* Channel 15 Hysteresis Deadband [bar] *)
    b_Alm_Act_HH_15            : BOOL;     (* Channel 15 High-High Active Flag *)
    b_Alm_Act_H_15             : BOOL;     (* Channel 15 High Active Flag *)
    b_Alm_Act_L_15             : BOOL;     (* Channel 15 Low Active Flag *)
    b_Alm_Act_LL_15            : BOOL;     (* Channel 15 Low-Low Active Flag *)
    b_Alm_Ack_HH_15            : BOOL;     (* Channel 15 High-High Acknowledged Flag *)
    b_Alm_Ack_H_15             : BOOL;     (* Channel 15 High Acknowledged Flag *)
    b_Alm_Ack_L_15             : BOOL;     (* Channel 15 Low Acknowledged Flag *)
    b_Alm_Ack_LL_15            : BOOL;     (* Channel 15 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_15          : INT;      (* Channel 15 Filter Debounce Counter *)
    dint_Alm_Escalate_15_ms    : DINT;     (* Channel 15 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 16: PorousPlug2_Press [bar] *)
    r_Alm_PV_16                : REAL;     (* Channel 16 Process Variable [bar] *)
    r_Alm_HH_Lim_16            : REAL;     (* Channel 16 High-High Trip Threshold [bar] *)
    r_Alm_H_Lim_16             : REAL;     (* Channel 16 High Warning Threshold [bar] *)
    r_Alm_L_Lim_16             : REAL;     (* Channel 16 Low Warning Threshold [bar] *)
    r_Alm_LL_Lim_16            : REAL;     (* Channel 16 Low-Low Trip Threshold [bar] *)
    r_Alm_DB_16                : REAL;     (* Channel 16 Hysteresis Deadband [bar] *)
    b_Alm_Act_HH_16            : BOOL;     (* Channel 16 High-High Active Flag *)
    b_Alm_Act_H_16             : BOOL;     (* Channel 16 High Active Flag *)
    b_Alm_Act_L_16             : BOOL;     (* Channel 16 Low Active Flag *)
    b_Alm_Act_LL_16            : BOOL;     (* Channel 16 Low-Low Active Flag *)
    b_Alm_Ack_HH_16            : BOOL;     (* Channel 16 High-High Acknowledged Flag *)
    b_Alm_Ack_H_16             : BOOL;     (* Channel 16 High Acknowledged Flag *)
    b_Alm_Ack_L_16             : BOOL;     (* Channel 16 Low Acknowledged Flag *)
    b_Alm_Ack_LL_16            : BOOL;     (* Channel 16 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_16          : INT;      (* Channel 16 Filter Debounce Counter *)
    dint_Alm_Escalate_16_ms    : DINT;     (* Channel 16 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 17: Plug1_Argon_Flow [Nm3/h] *)
    r_Alm_PV_17                : REAL;     (* Channel 17 Process Variable [Nm3/h] *)
    r_Alm_HH_Lim_17            : REAL;     (* Channel 17 High-High Trip Threshold [Nm3/h] *)
    r_Alm_H_Lim_17             : REAL;     (* Channel 17 High Warning Threshold [Nm3/h] *)
    r_Alm_L_Lim_17             : REAL;     (* Channel 17 Low Warning Threshold [Nm3/h] *)
    r_Alm_LL_Lim_17            : REAL;     (* Channel 17 Low-Low Trip Threshold [Nm3/h] *)
    r_Alm_DB_17                : REAL;     (* Channel 17 Hysteresis Deadband [Nm3/h] *)
    b_Alm_Act_HH_17            : BOOL;     (* Channel 17 High-High Active Flag *)
    b_Alm_Act_H_17             : BOOL;     (* Channel 17 High Active Flag *)
    b_Alm_Act_L_17             : BOOL;     (* Channel 17 Low Active Flag *)
    b_Alm_Act_LL_17            : BOOL;     (* Channel 17 Low-Low Active Flag *)
    b_Alm_Ack_HH_17            : BOOL;     (* Channel 17 High-High Acknowledged Flag *)
    b_Alm_Ack_H_17             : BOOL;     (* Channel 17 High Acknowledged Flag *)
    b_Alm_Ack_L_17             : BOOL;     (* Channel 17 Low Acknowledged Flag *)
    b_Alm_Ack_LL_17            : BOOL;     (* Channel 17 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_17          : INT;      (* Channel 17 Filter Debounce Counter *)
    dint_Alm_Escalate_17_ms    : DINT;     (* Channel 17 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 18: Plug2_Argon_Flow [Nm3/h] *)
    r_Alm_PV_18                : REAL;     (* Channel 18 Process Variable [Nm3/h] *)
    r_Alm_HH_Lim_18            : REAL;     (* Channel 18 High-High Trip Threshold [Nm3/h] *)
    r_Alm_H_Lim_18             : REAL;     (* Channel 18 High Warning Threshold [Nm3/h] *)
    r_Alm_L_Lim_18             : REAL;     (* Channel 18 Low Warning Threshold [Nm3/h] *)
    r_Alm_LL_Lim_18            : REAL;     (* Channel 18 Low-Low Trip Threshold [Nm3/h] *)
    r_Alm_DB_18                : REAL;     (* Channel 18 Hysteresis Deadband [Nm3/h] *)
    b_Alm_Act_HH_18            : BOOL;     (* Channel 18 High-High Active Flag *)
    b_Alm_Act_H_18             : BOOL;     (* Channel 18 High Active Flag *)
    b_Alm_Act_L_18             : BOOL;     (* Channel 18 Low Active Flag *)
    b_Alm_Act_LL_18            : BOOL;     (* Channel 18 Low-Low Active Flag *)
    b_Alm_Ack_HH_18            : BOOL;     (* Channel 18 High-High Acknowledged Flag *)
    b_Alm_Ack_H_18             : BOOL;     (* Channel 18 High Acknowledged Flag *)
    b_Alm_Ack_L_18             : BOOL;     (* Channel 18 Low Acknowledged Flag *)
    b_Alm_Ack_LL_18            : BOOL;     (* Channel 18 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_18          : INT;      (* Channel 18 Filter Debounce Counter *)
    dint_Alm_Escalate_18_ms    : DINT;     (* Channel 18 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 19: Argon_Header_Press [bar] *)
    r_Alm_PV_19                : REAL;     (* Channel 19 Process Variable [bar] *)
    r_Alm_HH_Lim_19            : REAL;     (* Channel 19 High-High Trip Threshold [bar] *)
    r_Alm_H_Lim_19             : REAL;     (* Channel 19 High Warning Threshold [bar] *)
    r_Alm_L_Lim_19             : REAL;     (* Channel 19 Low Warning Threshold [bar] *)
    r_Alm_LL_Lim_19            : REAL;     (* Channel 19 Low-Low Trip Threshold [bar] *)
    r_Alm_DB_19                : REAL;     (* Channel 19 Hysteresis Deadband [bar] *)
    b_Alm_Act_HH_19            : BOOL;     (* Channel 19 High-High Active Flag *)
    b_Alm_Act_H_19             : BOOL;     (* Channel 19 High Active Flag *)
    b_Alm_Act_L_19             : BOOL;     (* Channel 19 Low Active Flag *)
    b_Alm_Act_LL_19            : BOOL;     (* Channel 19 Low-Low Active Flag *)
    b_Alm_Ack_HH_19            : BOOL;     (* Channel 19 High-High Acknowledged Flag *)
    b_Alm_Ack_H_19             : BOOL;     (* Channel 19 High Acknowledged Flag *)
    b_Alm_Ack_L_19             : BOOL;     (* Channel 19 Low Acknowledged Flag *)
    b_Alm_Ack_LL_19            : BOOL;     (* Channel 19 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_19          : INT;      (* Channel 19 Filter Debounce Counter *)
    dint_Alm_Escalate_19_ms    : DINT;     (* Channel 19 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 20: Roof_Panel1_DeltaT [deg C] *)
    r_Alm_PV_20                : REAL;     (* Channel 20 Process Variable [deg C] *)
    r_Alm_HH_Lim_20            : REAL;     (* Channel 20 High-High Trip Threshold [deg C] *)
    r_Alm_H_Lim_20             : REAL;     (* Channel 20 High Warning Threshold [deg C] *)
    r_Alm_L_Lim_20             : REAL;     (* Channel 20 Low Warning Threshold [deg C] *)
    r_Alm_LL_Lim_20            : REAL;     (* Channel 20 Low-Low Trip Threshold [deg C] *)
    r_Alm_DB_20                : REAL;     (* Channel 20 Hysteresis Deadband [deg C] *)
    b_Alm_Act_HH_20            : BOOL;     (* Channel 20 High-High Active Flag *)
    b_Alm_Act_H_20             : BOOL;     (* Channel 20 High Active Flag *)
    b_Alm_Act_L_20             : BOOL;     (* Channel 20 Low Active Flag *)
    b_Alm_Act_LL_20            : BOOL;     (* Channel 20 Low-Low Active Flag *)
    b_Alm_Ack_HH_20            : BOOL;     (* Channel 20 High-High Acknowledged Flag *)
    b_Alm_Ack_H_20             : BOOL;     (* Channel 20 High Acknowledged Flag *)
    b_Alm_Ack_L_20             : BOOL;     (* Channel 20 Low Acknowledged Flag *)
    b_Alm_Ack_LL_20            : BOOL;     (* Channel 20 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_20          : INT;      (* Channel 20 Filter Debounce Counter *)
    dint_Alm_Escalate_20_ms    : DINT;     (* Channel 20 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 21: Roof_Panel2_DeltaT [deg C] *)
    r_Alm_PV_21                : REAL;     (* Channel 21 Process Variable [deg C] *)
    r_Alm_HH_Lim_21            : REAL;     (* Channel 21 High-High Trip Threshold [deg C] *)
    r_Alm_H_Lim_21             : REAL;     (* Channel 21 High Warning Threshold [deg C] *)
    r_Alm_L_Lim_21             : REAL;     (* Channel 21 Low Warning Threshold [deg C] *)
    r_Alm_LL_Lim_21            : REAL;     (* Channel 21 Low-Low Trip Threshold [deg C] *)
    r_Alm_DB_21                : REAL;     (* Channel 21 Hysteresis Deadband [deg C] *)
    b_Alm_Act_HH_21            : BOOL;     (* Channel 21 High-High Active Flag *)
    b_Alm_Act_H_21             : BOOL;     (* Channel 21 High Active Flag *)
    b_Alm_Act_L_21             : BOOL;     (* Channel 21 Low Active Flag *)
    b_Alm_Act_LL_21            : BOOL;     (* Channel 21 Low-Low Active Flag *)
    b_Alm_Ack_HH_21            : BOOL;     (* Channel 21 High-High Acknowledged Flag *)
    b_Alm_Ack_H_21             : BOOL;     (* Channel 21 High Acknowledged Flag *)
    b_Alm_Ack_L_21             : BOOL;     (* Channel 21 Low Acknowledged Flag *)
    b_Alm_Ack_LL_21            : BOOL;     (* Channel 21 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_21          : INT;      (* Channel 21 Filter Debounce Counter *)
    dint_Alm_Escalate_21_ms    : DINT;     (* Channel 21 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 22: Roof_Panel3_DeltaT [deg C] *)
    r_Alm_PV_22                : REAL;     (* Channel 22 Process Variable [deg C] *)
    r_Alm_HH_Lim_22            : REAL;     (* Channel 22 High-High Trip Threshold [deg C] *)
    r_Alm_H_Lim_22             : REAL;     (* Channel 22 High Warning Threshold [deg C] *)
    r_Alm_L_Lim_22             : REAL;     (* Channel 22 Low Warning Threshold [deg C] *)
    r_Alm_LL_Lim_22            : REAL;     (* Channel 22 Low-Low Trip Threshold [deg C] *)
    r_Alm_DB_22                : REAL;     (* Channel 22 Hysteresis Deadband [deg C] *)
    b_Alm_Act_HH_22            : BOOL;     (* Channel 22 High-High Active Flag *)
    b_Alm_Act_H_22             : BOOL;     (* Channel 22 High Active Flag *)
    b_Alm_Act_L_22             : BOOL;     (* Channel 22 Low Active Flag *)
    b_Alm_Act_LL_22            : BOOL;     (* Channel 22 Low-Low Active Flag *)
    b_Alm_Ack_HH_22            : BOOL;     (* Channel 22 High-High Acknowledged Flag *)
    b_Alm_Ack_H_22             : BOOL;     (* Channel 22 High Acknowledged Flag *)
    b_Alm_Ack_L_22             : BOOL;     (* Channel 22 Low Acknowledged Flag *)
    b_Alm_Ack_LL_22            : BOOL;     (* Channel 22 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_22          : INT;      (* Channel 22 Filter Debounce Counter *)
    dint_Alm_Escalate_22_ms    : DINT;     (* Channel 22 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 23: Roof_Panel4_DeltaT [deg C] *)
    r_Alm_PV_23                : REAL;     (* Channel 23 Process Variable [deg C] *)
    r_Alm_HH_Lim_23            : REAL;     (* Channel 23 High-High Trip Threshold [deg C] *)
    r_Alm_H_Lim_23             : REAL;     (* Channel 23 High Warning Threshold [deg C] *)
    r_Alm_L_Lim_23             : REAL;     (* Channel 23 Low Warning Threshold [deg C] *)
    r_Alm_LL_Lim_23            : REAL;     (* Channel 23 Low-Low Trip Threshold [deg C] *)
    r_Alm_DB_23                : REAL;     (* Channel 23 Hysteresis Deadband [deg C] *)
    b_Alm_Act_HH_23            : BOOL;     (* Channel 23 High-High Active Flag *)
    b_Alm_Act_H_23             : BOOL;     (* Channel 23 High Active Flag *)
    b_Alm_Act_L_23             : BOOL;     (* Channel 23 Low Active Flag *)
    b_Alm_Act_LL_23            : BOOL;     (* Channel 23 Low-Low Active Flag *)
    b_Alm_Ack_HH_23            : BOOL;     (* Channel 23 High-High Acknowledged Flag *)
    b_Alm_Ack_H_23             : BOOL;     (* Channel 23 High Acknowledged Flag *)
    b_Alm_Ack_L_23             : BOOL;     (* Channel 23 Low Acknowledged Flag *)
    b_Alm_Ack_LL_23            : BOOL;     (* Channel 23 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_23          : INT;      (* Channel 23 Filter Debounce Counter *)
    dint_Alm_Escalate_23_ms    : DINT;     (* Channel 23 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 24: Roof_Panel5_DeltaT [deg C] *)
    r_Alm_PV_24                : REAL;     (* Channel 24 Process Variable [deg C] *)
    r_Alm_HH_Lim_24            : REAL;     (* Channel 24 High-High Trip Threshold [deg C] *)
    r_Alm_H_Lim_24             : REAL;     (* Channel 24 High Warning Threshold [deg C] *)
    r_Alm_L_Lim_24             : REAL;     (* Channel 24 Low Warning Threshold [deg C] *)
    r_Alm_LL_Lim_24            : REAL;     (* Channel 24 Low-Low Trip Threshold [deg C] *)
    r_Alm_DB_24                : REAL;     (* Channel 24 Hysteresis Deadband [deg C] *)
    b_Alm_Act_HH_24            : BOOL;     (* Channel 24 High-High Active Flag *)
    b_Alm_Act_H_24             : BOOL;     (* Channel 24 High Active Flag *)
    b_Alm_Act_L_24             : BOOL;     (* Channel 24 Low Active Flag *)
    b_Alm_Act_LL_24            : BOOL;     (* Channel 24 Low-Low Active Flag *)
    b_Alm_Ack_HH_24            : BOOL;     (* Channel 24 High-High Acknowledged Flag *)
    b_Alm_Ack_H_24             : BOOL;     (* Channel 24 High Acknowledged Flag *)
    b_Alm_Ack_L_24             : BOOL;     (* Channel 24 Low Acknowledged Flag *)
    b_Alm_Ack_LL_24            : BOOL;     (* Channel 24 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_24          : INT;      (* Channel 24 Filter Debounce Counter *)
    dint_Alm_Escalate_24_ms    : DINT;     (* Channel 24 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 25: Roof_Panel6_DeltaT [deg C] *)
    r_Alm_PV_25                : REAL;     (* Channel 25 Process Variable [deg C] *)
    r_Alm_HH_Lim_25            : REAL;     (* Channel 25 High-High Trip Threshold [deg C] *)
    r_Alm_H_Lim_25             : REAL;     (* Channel 25 High Warning Threshold [deg C] *)
    r_Alm_L_Lim_25             : REAL;     (* Channel 25 Low Warning Threshold [deg C] *)
    r_Alm_LL_Lim_25            : REAL;     (* Channel 25 Low-Low Trip Threshold [deg C] *)
    r_Alm_DB_25                : REAL;     (* Channel 25 Hysteresis Deadband [deg C] *)
    b_Alm_Act_HH_25            : BOOL;     (* Channel 25 High-High Active Flag *)
    b_Alm_Act_H_25             : BOOL;     (* Channel 25 High Active Flag *)
    b_Alm_Act_L_25             : BOOL;     (* Channel 25 Low Active Flag *)
    b_Alm_Act_LL_25            : BOOL;     (* Channel 25 Low-Low Active Flag *)
    b_Alm_Ack_HH_25            : BOOL;     (* Channel 25 High-High Acknowledged Flag *)
    b_Alm_Ack_H_25             : BOOL;     (* Channel 25 High Acknowledged Flag *)
    b_Alm_Ack_L_25             : BOOL;     (* Channel 25 Low Acknowledged Flag *)
    b_Alm_Ack_LL_25            : BOOL;     (* Channel 25 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_25          : INT;      (* Channel 25 Filter Debounce Counter *)
    dint_Alm_Escalate_25_ms    : DINT;     (* Channel 25 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 26: Roof_Total_Heat_Loss [MW] *)
    r_Alm_PV_26                : REAL;     (* Channel 26 Process Variable [MW] *)
    r_Alm_HH_Lim_26            : REAL;     (* Channel 26 High-High Trip Threshold [MW] *)
    r_Alm_H_Lim_26             : REAL;     (* Channel 26 High Warning Threshold [MW] *)
    r_Alm_L_Lim_26             : REAL;     (* Channel 26 Low Warning Threshold [MW] *)
    r_Alm_LL_Lim_26            : REAL;     (* Channel 26 Low-Low Trip Threshold [MW] *)
    r_Alm_DB_26                : REAL;     (* Channel 26 Hysteresis Deadband [MW] *)
    b_Alm_Act_HH_26            : BOOL;     (* Channel 26 High-High Active Flag *)
    b_Alm_Act_H_26             : BOOL;     (* Channel 26 High Active Flag *)
    b_Alm_Act_L_26             : BOOL;     (* Channel 26 Low Active Flag *)
    b_Alm_Act_LL_26            : BOOL;     (* Channel 26 Low-Low Active Flag *)
    b_Alm_Ack_HH_26            : BOOL;     (* Channel 26 High-High Acknowledged Flag *)
    b_Alm_Ack_H_26             : BOOL;     (* Channel 26 High Acknowledged Flag *)
    b_Alm_Ack_L_26             : BOOL;     (* Channel 26 Low Acknowledged Flag *)
    b_Alm_Ack_LL_26            : BOOL;     (* Channel 26 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_26          : INT;      (* Channel 26 Filter Debounce Counter *)
    dint_Alm_Escalate_26_ms    : DINT;     (* Channel 26 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 27: Roof_Peak_Heat_Flux [kW/m2] *)
    r_Alm_PV_27                : REAL;     (* Channel 27 Process Variable [kW/m2] *)
    r_Alm_HH_Lim_27            : REAL;     (* Channel 27 High-High Trip Threshold [kW/m2] *)
    r_Alm_H_Lim_27             : REAL;     (* Channel 27 High Warning Threshold [kW/m2] *)
    r_Alm_L_Lim_27             : REAL;     (* Channel 27 Low Warning Threshold [kW/m2] *)
    r_Alm_LL_Lim_27            : REAL;     (* Channel 27 Low-Low Trip Threshold [kW/m2] *)
    r_Alm_DB_27                : REAL;     (* Channel 27 Hysteresis Deadband [kW/m2] *)
    b_Alm_Act_HH_27            : BOOL;     (* Channel 27 High-High Active Flag *)
    b_Alm_Act_H_27             : BOOL;     (* Channel 27 High Active Flag *)
    b_Alm_Act_L_27             : BOOL;     (* Channel 27 Low Active Flag *)
    b_Alm_Act_LL_27            : BOOL;     (* Channel 27 Low-Low Active Flag *)
    b_Alm_Ack_HH_27            : BOOL;     (* Channel 27 High-High Acknowledged Flag *)
    b_Alm_Ack_H_27             : BOOL;     (* Channel 27 High Acknowledged Flag *)
    b_Alm_Ack_L_27             : BOOL;     (* Channel 27 Low Acknowledged Flag *)
    b_Alm_Ack_LL_27            : BOOL;     (* Channel 27 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_27          : INT;      (* Channel 27 Filter Debounce Counter *)
    dint_Alm_Escalate_27_ms    : DINT;     (* Channel 27 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 28: Molten_Steel_Temp [deg C] *)
    r_Alm_PV_28                : REAL;     (* Channel 28 Process Variable [deg C] *)
    r_Alm_HH_Lim_28            : REAL;     (* Channel 28 High-High Trip Threshold [deg C] *)
    r_Alm_H_Lim_28             : REAL;     (* Channel 28 High Warning Threshold [deg C] *)
    r_Alm_L_Lim_28             : REAL;     (* Channel 28 Low Warning Threshold [deg C] *)
    r_Alm_LL_Lim_28            : REAL;     (* Channel 28 Low-Low Trip Threshold [deg C] *)
    r_Alm_DB_28                : REAL;     (* Channel 28 Hysteresis Deadband [deg C] *)
    b_Alm_Act_HH_28            : BOOL;     (* Channel 28 High-High Active Flag *)
    b_Alm_Act_H_28             : BOOL;     (* Channel 28 High Active Flag *)
    b_Alm_Act_L_28             : BOOL;     (* Channel 28 Low Active Flag *)
    b_Alm_Act_LL_28            : BOOL;     (* Channel 28 Low-Low Active Flag *)
    b_Alm_Ack_HH_28            : BOOL;     (* Channel 28 High-High Acknowledged Flag *)
    b_Alm_Ack_H_28             : BOOL;     (* Channel 28 High Acknowledged Flag *)
    b_Alm_Ack_L_28             : BOOL;     (* Channel 28 Low Acknowledged Flag *)
    b_Alm_Ack_LL_28            : BOOL;     (* Channel 28 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_28          : INT;      (* Channel 28 Filter Debounce Counter *)
    dint_Alm_Escalate_28_ms    : DINT;     (* Channel 28 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 29: Dissolved_Oxygen_Act [ppm] *)
    r_Alm_PV_29                : REAL;     (* Channel 29 Process Variable [ppm] *)
    r_Alm_HH_Lim_29            : REAL;     (* Channel 29 High-High Trip Threshold [ppm] *)
    r_Alm_H_Lim_29             : REAL;     (* Channel 29 High Warning Threshold [ppm] *)
    r_Alm_L_Lim_29             : REAL;     (* Channel 29 Low Warning Threshold [ppm] *)
    r_Alm_LL_Lim_29            : REAL;     (* Channel 29 Low-Low Trip Threshold [ppm] *)
    r_Alm_DB_29                : REAL;     (* Channel 29 Hysteresis Deadband [ppm] *)
    b_Alm_Act_HH_29            : BOOL;     (* Channel 29 High-High Active Flag *)
    b_Alm_Act_H_29             : BOOL;     (* Channel 29 High Active Flag *)
    b_Alm_Act_L_29             : BOOL;     (* Channel 29 Low Active Flag *)
    b_Alm_Act_LL_29            : BOOL;     (* Channel 29 Low-Low Active Flag *)
    b_Alm_Ack_HH_29            : BOOL;     (* Channel 29 High-High Acknowledged Flag *)
    b_Alm_Ack_H_29             : BOOL;     (* Channel 29 High Acknowledged Flag *)
    b_Alm_Ack_L_29             : BOOL;     (* Channel 29 Low Acknowledged Flag *)
    b_Alm_Ack_LL_29            : BOOL;     (* Channel 29 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_29          : INT;      (* Channel 29 Filter Debounce Counter *)
    dint_Alm_Escalate_29_ms    : DINT;     (* Channel 29 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 30: Bath_Sulfur_Content [wt %] *)
    r_Alm_PV_30                : REAL;     (* Channel 30 Process Variable [wt %] *)
    r_Alm_HH_Lim_30            : REAL;     (* Channel 30 High-High Trip Threshold [wt %] *)
    r_Alm_H_Lim_30             : REAL;     (* Channel 30 High Warning Threshold [wt %] *)
    r_Alm_L_Lim_30             : REAL;     (* Channel 30 Low Warning Threshold [wt %] *)
    r_Alm_LL_Lim_30            : REAL;     (* Channel 30 Low-Low Trip Threshold [wt %] *)
    r_Alm_DB_30                : REAL;     (* Channel 30 Hysteresis Deadband [wt %] *)
    b_Alm_Act_HH_30            : BOOL;     (* Channel 30 High-High Active Flag *)
    b_Alm_Act_H_30             : BOOL;     (* Channel 30 High Active Flag *)
    b_Alm_Act_L_30             : BOOL;     (* Channel 30 Low Active Flag *)
    b_Alm_Act_LL_30            : BOOL;     (* Channel 30 Low-Low Active Flag *)
    b_Alm_Ack_HH_30            : BOOL;     (* Channel 30 High-High Acknowledged Flag *)
    b_Alm_Ack_H_30             : BOOL;     (* Channel 30 High Acknowledged Flag *)
    b_Alm_Ack_L_30             : BOOL;     (* Channel 30 Low Acknowledged Flag *)
    b_Alm_Ack_LL_30            : BOOL;     (* Channel 30 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_30          : INT;      (* Channel 30 Filter Debounce Counter *)
    dint_Alm_Escalate_30_ms    : DINT;     (* Channel 30 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 31: Slag_FeO_MnO_Act [%] *)
    r_Alm_PV_31                : REAL;     (* Channel 31 Process Variable [%] *)
    r_Alm_HH_Lim_31            : REAL;     (* Channel 31 High-High Trip Threshold [%] *)
    r_Alm_H_Lim_31             : REAL;     (* Channel 31 High Warning Threshold [%] *)
    r_Alm_L_Lim_31             : REAL;     (* Channel 31 Low Warning Threshold [%] *)
    r_Alm_LL_Lim_31            : REAL;     (* Channel 31 Low-Low Trip Threshold [%] *)
    r_Alm_DB_31                : REAL;     (* Channel 31 Hysteresis Deadband [%] *)
    b_Alm_Act_HH_31            : BOOL;     (* Channel 31 High-High Active Flag *)
    b_Alm_Act_H_31             : BOOL;     (* Channel 31 High Active Flag *)
    b_Alm_Act_L_31             : BOOL;     (* Channel 31 Low Active Flag *)
    b_Alm_Act_LL_31            : BOOL;     (* Channel 31 Low-Low Active Flag *)
    b_Alm_Ack_HH_31            : BOOL;     (* Channel 31 High-High Acknowledged Flag *)
    b_Alm_Ack_H_31             : BOOL;     (* Channel 31 High Acknowledged Flag *)
    b_Alm_Ack_L_31             : BOOL;     (* Channel 31 Low Acknowledged Flag *)
    b_Alm_Ack_LL_31            : BOOL;     (* Channel 31 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_31          : INT;      (* Channel 31 Filter Debounce Counter *)
    dint_Alm_Escalate_31_ms    : DINT;     (* Channel 31 Priority Escalation Dwell [ms] *)
    (* Alarm Channel 32: Slag_Foam_Thickness [mm] *)
    r_Alm_PV_32                : REAL;     (* Channel 32 Process Variable [mm] *)
    r_Alm_HH_Lim_32            : REAL;     (* Channel 32 High-High Trip Threshold [mm] *)
    r_Alm_H_Lim_32             : REAL;     (* Channel 32 High Warning Threshold [mm] *)
    r_Alm_L_Lim_32             : REAL;     (* Channel 32 Low Warning Threshold [mm] *)
    r_Alm_LL_Lim_32            : REAL;     (* Channel 32 Low-Low Trip Threshold [mm] *)
    r_Alm_DB_32                : REAL;     (* Channel 32 Hysteresis Deadband [mm] *)
    b_Alm_Act_HH_32            : BOOL;     (* Channel 32 High-High Active Flag *)
    b_Alm_Act_H_32             : BOOL;     (* Channel 32 High Active Flag *)
    b_Alm_Act_L_32             : BOOL;     (* Channel 32 Low Active Flag *)
    b_Alm_Act_LL_32            : BOOL;     (* Channel 32 Low-Low Active Flag *)
    b_Alm_Ack_HH_32            : BOOL;     (* Channel 32 High-High Acknowledged Flag *)
    b_Alm_Ack_H_32             : BOOL;     (* Channel 32 High Acknowledged Flag *)
    b_Alm_Ack_L_32             : BOOL;     (* Channel 32 Low Acknowledged Flag *)
    b_Alm_Ack_LL_32            : BOOL;     (* Channel 32 Low-Low Acknowledged Flag *)
    i_Alm_Debounce_32          : INT;      (* Channel 32 Filter Debounce Counter *)
    dint_Alm_Escalate_32_ms    : DINT;     (* Channel 32 Priority Escalation Dwell [ms] *)
    
    (* ========================================================================= *)
    (* ISO 13849-1 CATEGORY 4 PL e SAFETY SYSTEM INTERNAL REGISTERS            *)
    (* ========================================================================= *)
    bSafety_ChannelA_Healthy      : BOOL := TRUE;
    bSafety_ChannelB_Healthy      : BOOL := TRUE;
    dintDiscrepancy_EStop_ms      : DINT := 0;
    dintDiscrepancy_Gate_ms       : DINT := 0;
    dintDiscrepancy_RoofLock_ms   : DINT := 0;
    dintDiscrepancy_HydrPress_ms  : DINT := 0;
    bSafety_Pulse_Test_Active     : BOOL := FALSE;
    dintSafety_Test_Timer_ms      : DINT := 0;
    bSafety_Fast_Trip_Latched     : BOOL := FALSE;
    bRoof_AntiDrop_Valve_Energized: BOOL := FALSE;
    
    (* ========================================================================= *)
    (* STATISTICAL PROCESS CONTROL (SPC) 50-HEAT ROLLING BUFFERS                *)
    (* ========================================================================= *)
    r_SPC_Hist_Impedance_01      : REAL;     (* Heat 01 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_01           : REAL;     (* Heat 01 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_01         : REAL;     (* Heat 01 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_02      : REAL;     (* Heat 02 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_02           : REAL;     (* Heat 02 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_02         : REAL;     (* Heat 02 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_03      : REAL;     (* Heat 03 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_03           : REAL;     (* Heat 03 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_03         : REAL;     (* Heat 03 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_04      : REAL;     (* Heat 04 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_04           : REAL;     (* Heat 04 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_04         : REAL;     (* Heat 04 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_05      : REAL;     (* Heat 05 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_05           : REAL;     (* Heat 05 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_05         : REAL;     (* Heat 05 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_06      : REAL;     (* Heat 06 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_06           : REAL;     (* Heat 06 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_06         : REAL;     (* Heat 06 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_07      : REAL;     (* Heat 07 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_07           : REAL;     (* Heat 07 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_07         : REAL;     (* Heat 07 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_08      : REAL;     (* Heat 08 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_08           : REAL;     (* Heat 08 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_08         : REAL;     (* Heat 08 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_09      : REAL;     (* Heat 09 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_09           : REAL;     (* Heat 09 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_09         : REAL;     (* Heat 09 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_10      : REAL;     (* Heat 10 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_10           : REAL;     (* Heat 10 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_10         : REAL;     (* Heat 10 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_11      : REAL;     (* Heat 11 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_11           : REAL;     (* Heat 11 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_11         : REAL;     (* Heat 11 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_12      : REAL;     (* Heat 12 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_12           : REAL;     (* Heat 12 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_12         : REAL;     (* Heat 12 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_13      : REAL;     (* Heat 13 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_13           : REAL;     (* Heat 13 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_13         : REAL;     (* Heat 13 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_14      : REAL;     (* Heat 14 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_14           : REAL;     (* Heat 14 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_14         : REAL;     (* Heat 14 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_15      : REAL;     (* Heat 15 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_15           : REAL;     (* Heat 15 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_15         : REAL;     (* Heat 15 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_16      : REAL;     (* Heat 16 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_16           : REAL;     (* Heat 16 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_16         : REAL;     (* Heat 16 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_17      : REAL;     (* Heat 17 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_17           : REAL;     (* Heat 17 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_17         : REAL;     (* Heat 17 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_18      : REAL;     (* Heat 18 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_18           : REAL;     (* Heat 18 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_18         : REAL;     (* Heat 18 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_19      : REAL;     (* Heat 19 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_19           : REAL;     (* Heat 19 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_19         : REAL;     (* Heat 19 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_20      : REAL;     (* Heat 20 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_20           : REAL;     (* Heat 20 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_20         : REAL;     (* Heat 20 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_21      : REAL;     (* Heat 21 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_21           : REAL;     (* Heat 21 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_21         : REAL;     (* Heat 21 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_22      : REAL;     (* Heat 22 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_22           : REAL;     (* Heat 22 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_22         : REAL;     (* Heat 22 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_23      : REAL;     (* Heat 23 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_23           : REAL;     (* Heat 23 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_23         : REAL;     (* Heat 23 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_24      : REAL;     (* Heat 24 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_24           : REAL;     (* Heat 24 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_24         : REAL;     (* Heat 24 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_25      : REAL;     (* Heat 25 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_25           : REAL;     (* Heat 25 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_25         : REAL;     (* Heat 25 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_26      : REAL;     (* Heat 26 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_26           : REAL;     (* Heat 26 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_26         : REAL;     (* Heat 26 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_27      : REAL;     (* Heat 27 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_27           : REAL;     (* Heat 27 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_27         : REAL;     (* Heat 27 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_28      : REAL;     (* Heat 28 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_28           : REAL;     (* Heat 28 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_28         : REAL;     (* Heat 28 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_29      : REAL;     (* Heat 29 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_29           : REAL;     (* Heat 29 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_29         : REAL;     (* Heat 29 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_30      : REAL;     (* Heat 30 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_30           : REAL;     (* Heat 30 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_30         : REAL;     (* Heat 30 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_31      : REAL;     (* Heat 31 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_31           : REAL;     (* Heat 31 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_31         : REAL;     (* Heat 31 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_32      : REAL;     (* Heat 32 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_32           : REAL;     (* Heat 32 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_32         : REAL;     (* Heat 32 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_33      : REAL;     (* Heat 33 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_33           : REAL;     (* Heat 33 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_33         : REAL;     (* Heat 33 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_34      : REAL;     (* Heat 34 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_34           : REAL;     (* Heat 34 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_34         : REAL;     (* Heat 34 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_35      : REAL;     (* Heat 35 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_35           : REAL;     (* Heat 35 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_35         : REAL;     (* Heat 35 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_36      : REAL;     (* Heat 36 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_36           : REAL;     (* Heat 36 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_36         : REAL;     (* Heat 36 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_37      : REAL;     (* Heat 37 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_37           : REAL;     (* Heat 37 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_37         : REAL;     (* Heat 37 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_38      : REAL;     (* Heat 38 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_38           : REAL;     (* Heat 38 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_38         : REAL;     (* Heat 38 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_39      : REAL;     (* Heat 39 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_39           : REAL;     (* Heat 39 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_39         : REAL;     (* Heat 39 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_40      : REAL;     (* Heat 40 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_40           : REAL;     (* Heat 40 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_40         : REAL;     (* Heat 40 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_41      : REAL;     (* Heat 41 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_41           : REAL;     (* Heat 41 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_41         : REAL;     (* Heat 41 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_42      : REAL;     (* Heat 42 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_42           : REAL;     (* Heat 42 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_42         : REAL;     (* Heat 42 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_43      : REAL;     (* Heat 43 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_43           : REAL;     (* Heat 43 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_43         : REAL;     (* Heat 43 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_44      : REAL;     (* Heat 44 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_44           : REAL;     (* Heat 44 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_44         : REAL;     (* Heat 44 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_45      : REAL;     (* Heat 45 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_45           : REAL;     (* Heat 45 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_45         : REAL;     (* Heat 45 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_46      : REAL;     (* Heat 46 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_46           : REAL;     (* Heat 46 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_46         : REAL;     (* Heat 46 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_47      : REAL;     (* Heat 47 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_47           : REAL;     (* Heat 47 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_47         : REAL;     (* Heat 47 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_48      : REAL;     (* Heat 48 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_48           : REAL;     (* Heat 48 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_48         : REAL;     (* Heat 48 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_49      : REAL;     (* Heat 49 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_49           : REAL;     (* Heat 49 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_49         : REAL;     (* Heat 49 Final Dissolved Bath Sulfur Content [wt %] *)
    r_SPC_Hist_Impedance_50      : REAL;     (* Heat 50 Arc Impedance Regulation Error [mOhm] *)
    r_SPC_Hist_Temp_50           : REAL;     (* Heat 50 Bath Final Tapping Temperature Error [deg C] *)
    r_SPC_Hist_Sulfur_50         : REAL;     (* Heat 50 Final Dissolved Bath Sulfur Content [wt %] *)
    nSPC_Heat_Index               : INT := 1;             (* Ring buffer write head pointer (1..50) *)
    nSPC_Heat_Count_Total         : DINT := 0;            (* Total processed heats counter *)
    bSPC_Buffer_Full              : BOOL := FALSE;        (* True once 50 heats have been buffered *)
    rSPC_Sum_Impedance            : REAL := 0.0;
    rSPC_SumSq_Impedance          : REAL := 0.0;
    rSPC_Mean_Impedance           : REAL := 0.0;
    rSPC_StdDev_Impedance         : REAL := 0.0;
    rSPC_Sum_Temp                 : REAL := 0.0;
    rSPC_SumSq_Temp               : REAL := 0.0;
    rSPC_Mean_Temp                : REAL := 0.0;
    rSPC_StdDev_Temp              : REAL := 0.0;
    rSPC_Sum_Sulfur               : REAL := 0.0;
    rSPC_SumSq_Sulfur             : REAL := 0.0;
    rSPC_Mean_Sulfur              : REAL := 0.0;
    rSPC_StdDev_Sulfur            : REAL := 0.0;
    rSPC_USL_Impedance            : REAL := 0.25;  (* Upper spec limit for impedance deviation [mOhm] *)
    rSPC_LSL_Impedance            : REAL := -0.25; (* Lower spec limit for impedance deviation [mOhm] *)
    rSPC_USL_Temp                 : REAL := 5.0;   (* Upper spec limit for bath tapping temp error [deg C] *)
    rSPC_LSL_Temp                 : REAL := -5.0;  (* Lower spec limit for bath tapping temp error [deg C] *)
    rSPC_USL_Sulfur               : REAL := 0.005; (* Upper spec limit for sulfur content [wt %] *)
    rSPC_LSL_Sulfur               : REAL := 0.000; (* Lower spec limit for sulfur content [wt %] *)
    
    (* ========================================================================= *)
    (* TELEMETRY FIFO EVENT RING BUFFER (16 SLOTS x 4 WORDS)                    *)
    (* ========================================================================= *)
    dint_FIFO_Time_01            : DINT;     (* Telemetry FIFO Slot 01 Timestamp [ms] *)
    dw_FIFO_Code_01              : DWORD;    (* Telemetry FIFO Slot 01 Event Bitmask Code *)
    r_FIFO_Val1_01               : REAL;     (* Telemetry FIFO Slot 01 Floating Point Parameter 1 *)
    r_FIFO_Val2_01               : REAL;     (* Telemetry FIFO Slot 01 Floating Point Parameter 2 *)
    dint_FIFO_Time_02            : DINT;     (* Telemetry FIFO Slot 02 Timestamp [ms] *)
    dw_FIFO_Code_02              : DWORD;    (* Telemetry FIFO Slot 02 Event Bitmask Code *)
    r_FIFO_Val1_02               : REAL;     (* Telemetry FIFO Slot 02 Floating Point Parameter 1 *)
    r_FIFO_Val2_02               : REAL;     (* Telemetry FIFO Slot 02 Floating Point Parameter 2 *)
    dint_FIFO_Time_03            : DINT;     (* Telemetry FIFO Slot 03 Timestamp [ms] *)
    dw_FIFO_Code_03              : DWORD;    (* Telemetry FIFO Slot 03 Event Bitmask Code *)
    r_FIFO_Val1_03               : REAL;     (* Telemetry FIFO Slot 03 Floating Point Parameter 1 *)
    r_FIFO_Val2_03               : REAL;     (* Telemetry FIFO Slot 03 Floating Point Parameter 2 *)
    dint_FIFO_Time_04            : DINT;     (* Telemetry FIFO Slot 04 Timestamp [ms] *)
    dw_FIFO_Code_04              : DWORD;    (* Telemetry FIFO Slot 04 Event Bitmask Code *)
    r_FIFO_Val1_04               : REAL;     (* Telemetry FIFO Slot 04 Floating Point Parameter 1 *)
    r_FIFO_Val2_04               : REAL;     (* Telemetry FIFO Slot 04 Floating Point Parameter 2 *)
    dint_FIFO_Time_05            : DINT;     (* Telemetry FIFO Slot 05 Timestamp [ms] *)
    dw_FIFO_Code_05              : DWORD;    (* Telemetry FIFO Slot 05 Event Bitmask Code *)
    r_FIFO_Val1_05               : REAL;     (* Telemetry FIFO Slot 05 Floating Point Parameter 1 *)
    r_FIFO_Val2_05               : REAL;     (* Telemetry FIFO Slot 05 Floating Point Parameter 2 *)
    dint_FIFO_Time_06            : DINT;     (* Telemetry FIFO Slot 06 Timestamp [ms] *)
    dw_FIFO_Code_06              : DWORD;    (* Telemetry FIFO Slot 06 Event Bitmask Code *)
    r_FIFO_Val1_06               : REAL;     (* Telemetry FIFO Slot 06 Floating Point Parameter 1 *)
    r_FIFO_Val2_06               : REAL;     (* Telemetry FIFO Slot 06 Floating Point Parameter 2 *)
    dint_FIFO_Time_07            : DINT;     (* Telemetry FIFO Slot 07 Timestamp [ms] *)
    dw_FIFO_Code_07              : DWORD;    (* Telemetry FIFO Slot 07 Event Bitmask Code *)
    r_FIFO_Val1_07               : REAL;     (* Telemetry FIFO Slot 07 Floating Point Parameter 1 *)
    r_FIFO_Val2_07               : REAL;     (* Telemetry FIFO Slot 07 Floating Point Parameter 2 *)
    dint_FIFO_Time_08            : DINT;     (* Telemetry FIFO Slot 08 Timestamp [ms] *)
    dw_FIFO_Code_08              : DWORD;    (* Telemetry FIFO Slot 08 Event Bitmask Code *)
    r_FIFO_Val1_08               : REAL;     (* Telemetry FIFO Slot 08 Floating Point Parameter 1 *)
    r_FIFO_Val2_08               : REAL;     (* Telemetry FIFO Slot 08 Floating Point Parameter 2 *)
    dint_FIFO_Time_09            : DINT;     (* Telemetry FIFO Slot 09 Timestamp [ms] *)
    dw_FIFO_Code_09              : DWORD;    (* Telemetry FIFO Slot 09 Event Bitmask Code *)
    r_FIFO_Val1_09               : REAL;     (* Telemetry FIFO Slot 09 Floating Point Parameter 1 *)
    r_FIFO_Val2_09               : REAL;     (* Telemetry FIFO Slot 09 Floating Point Parameter 2 *)
    dint_FIFO_Time_10            : DINT;     (* Telemetry FIFO Slot 10 Timestamp [ms] *)
    dw_FIFO_Code_10              : DWORD;    (* Telemetry FIFO Slot 10 Event Bitmask Code *)
    r_FIFO_Val1_10               : REAL;     (* Telemetry FIFO Slot 10 Floating Point Parameter 1 *)
    r_FIFO_Val2_10               : REAL;     (* Telemetry FIFO Slot 10 Floating Point Parameter 2 *)
    dint_FIFO_Time_11            : DINT;     (* Telemetry FIFO Slot 11 Timestamp [ms] *)
    dw_FIFO_Code_11              : DWORD;    (* Telemetry FIFO Slot 11 Event Bitmask Code *)
    r_FIFO_Val1_11               : REAL;     (* Telemetry FIFO Slot 11 Floating Point Parameter 1 *)
    r_FIFO_Val2_11               : REAL;     (* Telemetry FIFO Slot 11 Floating Point Parameter 2 *)
    dint_FIFO_Time_12            : DINT;     (* Telemetry FIFO Slot 12 Timestamp [ms] *)
    dw_FIFO_Code_12              : DWORD;    (* Telemetry FIFO Slot 12 Event Bitmask Code *)
    r_FIFO_Val1_12               : REAL;     (* Telemetry FIFO Slot 12 Floating Point Parameter 1 *)
    r_FIFO_Val2_12               : REAL;     (* Telemetry FIFO Slot 12 Floating Point Parameter 2 *)
    dint_FIFO_Time_13            : DINT;     (* Telemetry FIFO Slot 13 Timestamp [ms] *)
    dw_FIFO_Code_13              : DWORD;    (* Telemetry FIFO Slot 13 Event Bitmask Code *)
    r_FIFO_Val1_13               : REAL;     (* Telemetry FIFO Slot 13 Floating Point Parameter 1 *)
    r_FIFO_Val2_13               : REAL;     (* Telemetry FIFO Slot 13 Floating Point Parameter 2 *)
    dint_FIFO_Time_14            : DINT;     (* Telemetry FIFO Slot 14 Timestamp [ms] *)
    dw_FIFO_Code_14              : DWORD;    (* Telemetry FIFO Slot 14 Event Bitmask Code *)
    r_FIFO_Val1_14               : REAL;     (* Telemetry FIFO Slot 14 Floating Point Parameter 1 *)
    r_FIFO_Val2_14               : REAL;     (* Telemetry FIFO Slot 14 Floating Point Parameter 2 *)
    dint_FIFO_Time_15            : DINT;     (* Telemetry FIFO Slot 15 Timestamp [ms] *)
    dw_FIFO_Code_15              : DWORD;    (* Telemetry FIFO Slot 15 Event Bitmask Code *)
    r_FIFO_Val1_15               : REAL;     (* Telemetry FIFO Slot 15 Floating Point Parameter 1 *)
    r_FIFO_Val2_15               : REAL;     (* Telemetry FIFO Slot 15 Floating Point Parameter 2 *)
    dint_FIFO_Time_16            : DINT;     (* Telemetry FIFO Slot 16 Timestamp [ms] *)
    dw_FIFO_Code_16              : DWORD;    (* Telemetry FIFO Slot 16 Event Bitmask Code *)
    r_FIFO_Val1_16               : REAL;     (* Telemetry FIFO Slot 16 Floating Point Parameter 1 *)
    r_FIFO_Val2_16               : REAL;     (* Telemetry FIFO Slot 16 Floating Point Parameter 2 *)
    nEvent_FIFO_Head              : INT := 1;
    nEvent_FIFO_Count             : INT := 0;
    
    (* Auxiliary Computation & Iterator Registers *)
    iIdx                          : INT;
    jIdx                          : INT;
    kIdx                          : INT;
    rTempCalc1                    : REAL;
    rTempCalc2                    : REAL;
    rTempCalc3                    : REAL;
    rTempCalc4                    : REAL;
    rTempCalc5                    : REAL;
    rTempCalc6                    : REAL;
    rTempDiff1                    : REAL;
    rTempDiff2                    : REAL;
    rTempDiff3                    : REAL;
    rTempTolerance                : REAL;
    bTempCondition                : BOOL;
    rSqrtGuess                    : REAL;
    rSqrtX                        : REAL;
    iSqrtIter                     : INT;
    rSteel_Mass_t                 : REAL;
    rSteel_Mass_kg                : REAL;
    rSlag_Total_Mass_kg           : REAL;
    rSlag_Pct_CaO                 : REAL;
    rSlag_Pct_SiO2                : REAL;
    rSlag_Pct_Al2O3               : REAL;
    rSlag_Pct_MgO                 : REAL;
    rSlag_Pct_CaF2                : REAL;
    rSlag_Pct_FeO_MnO             : REAL;
    rSlag_Sulfide_Capacity_Cs     : REAL;
    rEquilibrium_Constant_K_Al_O  : REAL;
    rDeoxidation_Affinity_dG      : REAL;
    rArgon_Total_Flow_Nm3h        : REAL;
    rPlume_Gas_Velocity_ms        : REAL;
    rPanel_Heat_Flux_kW_m2        : REAL;
    rPanel_Water_Density          : REAL;
    rPanel_DeltaT_Actual          : REAL;
    rPanel_Cooling_Power_kW       : REAL;
    rPanel_Radiation_Power_kW     : REAL;
    rArc_Plasma_Radius_mm         : REAL;
    rArc_Radiation_Emissivity     : REAL;
    bFirst_Scan_Done              : BOOL := FALSE;
END_VAR

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* Reference Standards: IEC 61508 SIL 3 Architectural Constraints, ISO 13849-1 Cat 4 Hardware Metrics    *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.1: PHASE A SECONDARY CURRENT (2oo3 TMR VOTING)                                               *)
(* ---------------------------------------------------------------------------------------------------- *)
rTempTolerance := 2.5; (* Secondary current discrepancy threshold: 2.5 kA *)
rTempDiff1 := ABS(aPhaseA_Current_CT_kA[1] - aPhaseA_Current_CT_kA[2]);
rTempDiff2 := ABS(aPhaseA_Current_CT_kA[2] - aPhaseA_Current_CT_kA[3]);
rTempDiff3 := ABS(aPhaseA_Current_CT_kA[3] - aPhaseA_Current_CT_kA[1]);

(* Discrepancy dwell timer integration for Phase A Current *)
IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN
        aCurrent_PhaseA_Dwell_ms[1] := aCurrent_PhaseA_Dwell_ms[1] + 10;
    ELSE
        IF aCurrent_PhaseA_Dwell_ms[1] > 0 THEN
            aCurrent_PhaseA_Dwell_ms[1] := aCurrent_PhaseA_Dwell_ms[1] - 5;
        END_IF;
    END_IF;
    
    IF rTempDiff2 > rTempTolerance THEN
        aCurrent_PhaseA_Dwell_ms[2] := aCurrent_PhaseA_Dwell_ms[2] + 10;
    ELSE
        IF aCurrent_PhaseA_Dwell_ms[2] > 0 THEN
            aCurrent_PhaseA_Dwell_ms[2] := aCurrent_PhaseA_Dwell_ms[2] - 5;
        END_IF;
    END_IF;
    
    IF rTempDiff3 > rTempTolerance THEN
        aCurrent_PhaseA_Dwell_ms[3] := aCurrent_PhaseA_Dwell_ms[3] + 10;
    ELSE
        IF aCurrent_PhaseA_Dwell_ms[3] > 0 THEN
            aCurrent_PhaseA_Dwell_ms[3] := aCurrent_PhaseA_Dwell_ms[3] - 5;
        END_IF;
    END_IF;
END_IF;

(* Discrepancy channel latching: 60 ms dwell timeout *)
aCurrent_PhaseA_Discrepancy[1] := (aCurrent_PhaseA_Dwell_ms[1] >= 60);
aCurrent_PhaseA_Discrepancy[2] := (aCurrent_PhaseA_Dwell_ms[2] >= 60);
aCurrent_PhaseA_Discrepancy[3] := (aCurrent_PhaseA_Dwell_ms[3] >= 60);

(* Bumpless degradation voting logic for Phase A Current *)
IF NOT aCurrent_PhaseA_Discrepancy[1] AND NOT aCurrent_PhaseA_Discrepancy[2] AND NOT aCurrent_PhaseA_Discrepancy[3] THEN
    (* Fully healthy: Median Selection *)
    IF (aPhaseA_Current_CT_kA[1] >= aPhaseA_Current_CT_kA[2] AND aPhaseA_Current_CT_kA[1] <= aPhaseA_Current_CT_kA[3]) OR
       (aPhaseA_Current_CT_kA[1] <= aPhaseA_Current_CT_kA[2] AND aPhaseA_Current_CT_kA[1] >= aPhaseA_Current_CT_kA[3]) THEN
        rTMR_Current_PhaseA_Voted_kA := aPhaseA_Current_CT_kA[1];
    ELSIF (aPhaseA_Current_CT_kA[2] >= aPhaseA_Current_CT_kA[1] AND aPhaseA_Current_CT_kA[2] <= aPhaseA_Current_CT_kA[3]) OR
          (aPhaseA_Current_CT_kA[2] <= aPhaseA_Current_CT_kA[1] AND aPhaseA_Current_CT_kA[2] >= aPhaseA_Current_CT_kA[3]) THEN
        rTMR_Current_PhaseA_Voted_kA := aPhaseA_Current_CT_kA[2];
    ELSE
        rTMR_Current_PhaseA_Voted_kA := aPhaseA_Current_CT_kA[3];
    END_IF;
    nHealth_Current_PhaseA := 3; (* Triad 100% healthy *)
ELSIF aCurrent_PhaseA_Discrepancy[1] AND NOT aCurrent_PhaseA_Discrepancy[2] AND NOT aCurrent_PhaseA_Discrepancy[3] THEN
    (* Channel 1 failed, average Channel 2 & 3 *)
    rTMR_Current_PhaseA_Voted_kA := 0.5 * (aPhaseA_Current_CT_kA[2] + aPhaseA_Current_CT_kA[3]);
    nHealth_Current_PhaseA := 2; (* Degraded 1oo2 *)
ELSIF NOT aCurrent_PhaseA_Discrepancy[1] AND aCurrent_PhaseA_Discrepancy[2] AND NOT aCurrent_PhaseA_Discrepancy[3] THEN
    (* Channel 2 failed, average Channel 1 & 3 *)
    rTMR_Current_PhaseA_Voted_kA := 0.5 * (aPhaseA_Current_CT_kA[1] + aPhaseA_Current_CT_kA[3]);
    nHealth_Current_PhaseA := 2; (* Degraded 1oo2 *)
ELSIF NOT aCurrent_PhaseA_Discrepancy[1] AND NOT aCurrent_PhaseA_Discrepancy[2] AND aCurrent_PhaseA_Discrepancy[3] THEN
    (* Channel 3 failed, average Channel 1 & 2 *)
    rTMR_Current_PhaseA_Voted_kA := 0.5 * (aPhaseA_Current_CT_kA[1] + aPhaseA_Current_CT_kA[2]);
    nHealth_Current_PhaseA := 2; (* Degraded 1oo2 *)
ELSIF NOT aCurrent_PhaseA_Discrepancy[1] THEN
    rTMR_Current_PhaseA_Voted_kA := aPhaseA_Current_CT_kA[1];
    nHealth_Current_PhaseA := 1; (* Degraded 1oo1 single channel *)
ELSIF NOT aCurrent_PhaseA_Discrepancy[2] THEN
    rTMR_Current_PhaseA_Voted_kA := aPhaseA_Current_CT_kA[2];
    nHealth_Current_PhaseA := 1; (* Degraded 1oo1 single channel *)
ELSIF NOT aCurrent_PhaseA_Discrepancy[3] THEN
    rTMR_Current_PhaseA_Voted_kA := aPhaseA_Current_CT_kA[3];
    nHealth_Current_PhaseA := 1; (* Degraded 1oo1 single channel *)
ELSE
    (* Complete Triad Failure: clamp to safe limit and flag emergency *)
    rTMR_Current_PhaseA_Voted_kA := 0.0;
    nHealth_Current_PhaseA := 0; (* Triad Tripped *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.2: PHASE B SECONDARY CURRENT (2oo3 TMR VOTING)                                               *)
(* ---------------------------------------------------------------------------------------------------- *)
rTempDiff1 := ABS(aPhaseB_Current_CT_kA[1] - aPhaseB_Current_CT_kA[2]);
rTempDiff2 := ABS(aPhaseB_Current_CT_kA[2] - aPhaseB_Current_CT_kA[3]);
rTempDiff3 := ABS(aPhaseB_Current_CT_kA[3] - aPhaseB_Current_CT_kA[1]);

IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN
        aCurrent_PhaseB_Dwell_ms[1] := aCurrent_PhaseB_Dwell_ms[1] + 10;
    ELSE
        IF aCurrent_PhaseB_Dwell_ms[1] > 0 THEN
            aCurrent_PhaseB_Dwell_ms[1] := aCurrent_PhaseB_Dwell_ms[1] - 5;
        END_IF;
    END_IF;
    
    IF rTempDiff2 > rTempTolerance THEN
        aCurrent_PhaseB_Dwell_ms[2] := aCurrent_PhaseB_Dwell_ms[2] + 10;
    ELSE
        IF aCurrent_PhaseB_Dwell_ms[2] > 0 THEN
            aCurrent_PhaseB_Dwell_ms[2] := aCurrent_PhaseB_Dwell_ms[2] - 5;
        END_IF;
    END_IF;
    
    IF rTempDiff3 > rTempTolerance THEN
        aCurrent_PhaseB_Dwell_ms[3] := aCurrent_PhaseB_Dwell_ms[3] + 10;
    ELSE
        IF aCurrent_PhaseB_Dwell_ms[3] > 0 THEN
            aCurrent_PhaseB_Dwell_ms[3] := aCurrent_PhaseB_Dwell_ms[3] - 5;
        END_IF;
    END_IF;
END_IF;

aCurrent_PhaseB_Discrepancy[1] := (aCurrent_PhaseB_Dwell_ms[1] >= 60);
aCurrent_PhaseB_Discrepancy[2] := (aCurrent_PhaseB_Dwell_ms[2] >= 60);
aCurrent_PhaseB_Discrepancy[3] := (aCurrent_PhaseB_Dwell_ms[3] >= 60);

IF NOT aCurrent_PhaseB_Discrepancy[1] AND NOT aCurrent_PhaseB_Discrepancy[2] AND NOT aCurrent_PhaseB_Discrepancy[3] THEN
    IF (aPhaseB_Current_CT_kA[1] >= aPhaseB_Current_CT_kA[2] AND aPhaseB_Current_CT_kA[1] <= aPhaseB_Current_CT_kA[3]) OR
       (aPhaseB_Current_CT_kA[1] <= aPhaseB_Current_CT_kA[2] AND aPhaseB_Current_CT_kA[1] >= aPhaseB_Current_CT_kA[3]) THEN
        rTMR_Current_PhaseB_Voted_kA := aPhaseB_Current_CT_kA[1];
    ELSIF (aPhaseB_Current_CT_kA[2] >= aPhaseB_Current_CT_kA[1] AND aPhaseB_Current_CT_kA[2] <= aPhaseB_Current_CT_kA[3]) OR
          (aPhaseB_Current_CT_kA[2] <= aPhaseB_Current_CT_kA[1] AND aPhaseB_Current_CT_kA[2] >= aPhaseB_Current_CT_kA[3]) THEN
        rTMR_Current_PhaseB_Voted_kA := aPhaseB_Current_CT_kA[2];
    ELSE
        rTMR_Current_PhaseB_Voted_kA := aPhaseB_Current_CT_kA[3];
    END_IF;
    nHealth_Current_PhaseB := 3;
ELSIF aCurrent_PhaseB_Discrepancy[1] AND NOT aCurrent_PhaseB_Discrepancy[2] AND NOT aCurrent_PhaseB_Discrepancy[3] THEN
    rTMR_Current_PhaseB_Voted_kA := 0.5 * (aPhaseB_Current_CT_kA[2] + aPhaseB_Current_CT_kA[3]);
    nHealth_Current_PhaseB := 2;
ELSIF NOT aCurrent_PhaseB_Discrepancy[1] AND aCurrent_PhaseB_Discrepancy[2] AND NOT aCurrent_PhaseB_Discrepancy[3] THEN
    rTMR_Current_PhaseB_Voted_kA := 0.5 * (aPhaseB_Current_CT_kA[1] + aPhaseB_Current_CT_kA[3]);
    nHealth_Current_PhaseB := 2;
ELSIF NOT aCurrent_PhaseB_Discrepancy[1] AND NOT aCurrent_PhaseB_Discrepancy[2] AND aCurrent_PhaseB_Discrepancy[3] THEN
    rTMR_Current_PhaseB_Voted_kA := 0.5 * (aPhaseB_Current_CT_kA[1] + aPhaseB_Current_CT_kA[2]);
    nHealth_Current_PhaseB := 2;
ELSIF NOT aCurrent_PhaseB_Discrepancy[1] THEN
    rTMR_Current_PhaseB_Voted_kA := aPhaseB_Current_CT_kA[1];
    nHealth_Current_PhaseB := 1;
ELSIF NOT aCurrent_PhaseB_Discrepancy[2] THEN
    rTMR_Current_PhaseB_Voted_kA := aPhaseB_Current_CT_kA[2];
    nHealth_Current_PhaseB := 1;
ELSIF NOT aCurrent_PhaseB_Discrepancy[3] THEN
    rTMR_Current_PhaseB_Voted_kA := aPhaseB_Current_CT_kA[3];
    nHealth_Current_PhaseB := 1;
ELSE
    rTMR_Current_PhaseB_Voted_kA := 0.0;
    nHealth_Current_PhaseB := 0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.3: PHASE C SECONDARY CURRENT (2oo3 TMR VOTING)                                               *)
(* ---------------------------------------------------------------------------------------------------- *)
rTempDiff1 := ABS(aPhaseC_Current_CT_kA[1] - aPhaseC_Current_CT_kA[2]);
rTempDiff2 := ABS(aPhaseC_Current_CT_kA[2] - aPhaseC_Current_CT_kA[3]);
rTempDiff3 := ABS(aPhaseC_Current_CT_kA[3] - aPhaseC_Current_CT_kA[1]);

IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN
        aCurrent_PhaseC_Dwell_ms[1] := aCurrent_PhaseC_Dwell_ms[1] + 10;
    ELSE
        IF aCurrent_PhaseC_Dwell_ms[1] > 0 THEN
            aCurrent_PhaseC_Dwell_ms[1] := aCurrent_PhaseC_Dwell_ms[1] - 5;
        END_IF;
    END_IF;
    
    IF rTempDiff2 > rTempTolerance THEN
        aCurrent_PhaseC_Dwell_ms[2] := aCurrent_PhaseC_Dwell_ms[2] + 10;
    ELSE
        IF aCurrent_PhaseC_Dwell_ms[2] > 0 THEN
            aCurrent_PhaseC_Dwell_ms[2] := aCurrent_PhaseC_Dwell_ms[2] - 5;
        END_IF;
    END_IF;
    
    IF rTempDiff3 > rTempTolerance THEN
        aCurrent_PhaseC_Dwell_ms[3] := aCurrent_PhaseC_Dwell_ms[3] + 10;
    ELSE
        IF aCurrent_PhaseC_Dwell_ms[3] > 0 THEN
            aCurrent_PhaseC_Dwell_ms[3] := aCurrent_PhaseC_Dwell_ms[3] - 5;
        END_IF;
    END_IF;
END_IF;

aCurrent_PhaseC_Discrepancy[1] := (aCurrent_PhaseC_Dwell_ms[1] >= 60);
aCurrent_PhaseC_Discrepancy[2] := (aCurrent_PhaseC_Dwell_ms[2] >= 60);
aCurrent_PhaseC_Discrepancy[3] := (aCurrent_PhaseC_Dwell_ms[3] >= 60);

IF NOT aCurrent_PhaseC_Discrepancy[1] AND NOT aCurrent_PhaseC_Discrepancy[2] AND NOT aCurrent_PhaseC_Discrepancy[3] THEN
    IF (aPhaseC_Current_CT_kA[1] >= aPhaseC_Current_CT_kA[2] AND aPhaseC_Current_CT_kA[1] <= aPhaseC_Current_CT_kA[3]) OR
       (aPhaseC_Current_CT_kA[1] <= aPhaseC_Current_CT_kA[2] AND aPhaseC_Current_CT_kA[1] >= aPhaseC_Current_CT_kA[3]) THEN
        rTMR_Current_PhaseC_Voted_kA := aPhaseC_Current_CT_kA[1];
    ELSIF (aPhaseC_Current_CT_kA[2] >= aPhaseC_Current_CT_kA[1] AND aPhaseC_Current_CT_kA[2] <= aPhaseC_Current_CT_kA[3]) OR
          (aPhaseC_Current_CT_kA[2] <= aPhaseC_Current_CT_kA[1] AND aPhaseC_Current_CT_kA[2] >= aPhaseC_Current_CT_kA[3]) THEN
        rTMR_Current_PhaseC_Voted_kA := aPhaseC_Current_CT_kA[2];
    ELSE
        rTMR_Current_PhaseC_Voted_kA := aPhaseC_Current_CT_kA[3];
    END_IF;
    nHealth_Current_PhaseC := 3;
ELSIF aCurrent_PhaseC_Discrepancy[1] AND NOT aCurrent_PhaseC_Discrepancy[2] AND NOT aCurrent_PhaseC_Discrepancy[3] THEN
    rTMR_Current_PhaseC_Voted_kA := 0.5 * (aPhaseC_Current_CT_kA[2] + aPhaseC_Current_CT_kA[3]);
    nHealth_Current_PhaseC := 2;
ELSIF NOT aCurrent_PhaseC_Discrepancy[1] AND aCurrent_PhaseC_Discrepancy[2] AND NOT aCurrent_PhaseC_Discrepancy[3] THEN
    rTMR_Current_PhaseC_Voted_kA := 0.5 * (aPhaseC_Current_CT_kA[1] + aPhaseC_Current_CT_kA[3]);
    nHealth_Current_PhaseC := 2;
ELSIF NOT aCurrent_PhaseC_Discrepancy[1] AND NOT aCurrent_PhaseC_Discrepancy[2] AND aCurrent_PhaseC_Discrepancy[3] THEN
    rTMR_Current_PhaseC_Voted_kA := 0.5 * (aPhaseC_Current_CT_kA[1] + aPhaseC_Current_CT_kA[2]);
    nHealth_Current_PhaseC := 2;
ELSIF NOT aCurrent_PhaseC_Discrepancy[1] THEN
    rTMR_Current_PhaseC_Voted_kA := aPhaseC_Current_CT_kA[1];
    nHealth_Current_PhaseC := 1;
ELSIF NOT aCurrent_PhaseC_Discrepancy[2] THEN
    rTMR_Current_PhaseC_Voted_kA := aPhaseC_Current_CT_kA[2];
    nHealth_Current_PhaseC := 1;
ELSIF NOT aCurrent_PhaseC_Discrepancy[3] THEN
    rTMR_Current_PhaseC_Voted_kA := aPhaseC_Current_CT_kA[3];
    nHealth_Current_PhaseC := 1;
ELSE
    rTMR_Current_PhaseC_Voted_kA := 0.0;
    nHealth_Current_PhaseC := 0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.4: PHASE A SECONDARY VOLTAGE (2oo3 TMR VOTING)                                               *)
(* ---------------------------------------------------------------------------------------------------- *)
rTempTolerance := 12.0; (* Secondary voltage discrepancy threshold: 12.0 V *)
rTempDiff1 := ABS(aPhaseA_Voltage_PT_V[1] - aPhaseA_Voltage_PT_V[2]);
rTempDiff2 := ABS(aPhaseA_Voltage_PT_V[2] - aPhaseA_Voltage_PT_V[3]);
rTempDiff3 := ABS(aPhaseA_Voltage_PT_V[3] - aPhaseA_Voltage_PT_V[1]);

IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN
        aVoltage_PhaseA_Dwell_ms[1] := aVoltage_PhaseA_Dwell_ms[1] + 10;
    ELSE
        IF aVoltage_PhaseA_Dwell_ms[1] > 0 THEN
            aVoltage_PhaseA_Dwell_ms[1] := aVoltage_PhaseA_Dwell_ms[1] - 5;
        END_IF;
    END_IF;
    
    IF rTempDiff2 > rTempTolerance THEN
        aVoltage_PhaseA_Dwell_ms[2] := aVoltage_PhaseA_Dwell_ms[2] + 10;
    ELSE
        IF aVoltage_PhaseA_Dwell_ms[2] > 0 THEN
            aVoltage_PhaseA_Dwell_ms[2] := aVoltage_PhaseA_Dwell_ms[2] - 5;
        END_IF;
    END_IF;
    
    IF rTempDiff3 > rTempTolerance THEN
        aVoltage_PhaseA_Dwell_ms[3] := aVoltage_PhaseA_Dwell_ms[3] + 10;
    ELSE
        IF aVoltage_PhaseA_Dwell_ms[3] > 0 THEN
            aVoltage_PhaseA_Dwell_ms[3] := aVoltage_PhaseA_Dwell_ms[3] - 5;
        END_IF;
    END_IF;
END_IF;

aVoltage_PhaseA_Discrepancy[1] := (aVoltage_PhaseA_Dwell_ms[1] >= 60);
aVoltage_PhaseA_Discrepancy[2] := (aVoltage_PhaseA_Dwell_ms[2] >= 60);
aVoltage_PhaseA_Discrepancy[3] := (aVoltage_PhaseA_Dwell_ms[3] >= 60);

IF NOT aVoltage_PhaseA_Discrepancy[1] AND NOT aVoltage_PhaseA_Discrepancy[2] AND NOT aVoltage_PhaseA_Discrepancy[3] THEN
    IF (aPhaseA_Voltage_PT_V[1] >= aPhaseA_Voltage_PT_V[2] AND aPhaseA_Voltage_PT_V[1] <= aPhaseA_Voltage_PT_V[3]) OR
       (aPhaseA_Voltage_PT_V[1] <= aPhaseA_Voltage_PT_V[2] AND aPhaseA_Voltage_PT_V[1] >= aPhaseA_Voltage_PT_V[3]) THEN
        rTMR_Voltage_PhaseA_Voted_V := aPhaseA_Voltage_PT_V[1];
    ELSIF (aPhaseA_Voltage_PT_V[2] >= aPhaseA_Voltage_PT_V[1] AND aPhaseA_Voltage_PT_V[2] <= aPhaseA_Voltage_PT_V[3]) OR
          (aPhaseA_Voltage_PT_V[2] <= aPhaseA_Voltage_PT_V[1] AND aPhaseA_Voltage_PT_V[2] >= aPhaseA_Voltage_PT_V[3]) THEN
        rTMR_Voltage_PhaseA_Voted_V := aPhaseA_Voltage_PT_V[2];
    ELSE
        rTMR_Voltage_PhaseA_Voted_V := aPhaseA_Voltage_PT_V[3];
    END_IF;
    nHealth_Voltage_PhaseA := 3;
ELSIF aVoltage_PhaseA_Discrepancy[1] AND NOT aVoltage_PhaseA_Discrepancy[2] AND NOT aVoltage_PhaseA_Discrepancy[3] THEN
    rTMR_Voltage_PhaseA_Voted_V := 0.5 * (aPhaseA_Voltage_PT_V[2] + aPhaseA_Voltage_PT_V[3]);
    nHealth_Voltage_PhaseA := 2;
ELSIF NOT aVoltage_PhaseA_Discrepancy[1] AND aVoltage_PhaseA_Discrepancy[2] AND NOT aVoltage_PhaseA_Discrepancy[3] THEN
    rTMR_Voltage_PhaseA_Voted_V := 0.5 * (aPhaseA_Voltage_PT_V[1] + aPhaseA_Voltage_PT_V[3]);
    nHealth_Voltage_PhaseA := 2;
ELSIF NOT aVoltage_PhaseA_Discrepancy[1] AND NOT aVoltage_PhaseA_Discrepancy[2] AND aVoltage_PhaseA_Discrepancy[3] THEN
    rTMR_Voltage_PhaseA_Voted_V := 0.5 * (aPhaseA_Voltage_PT_V[1] + aPhaseA_Voltage_PT_V[2]);
    nHealth_Voltage_PhaseA := 2;
ELSIF NOT aVoltage_PhaseA_Discrepancy[1] THEN
    rTMR_Voltage_PhaseA_Voted_V := aPhaseA_Voltage_PT_V[1];
    nHealth_Voltage_PhaseA := 1;
ELSIF NOT aVoltage_PhaseA_Discrepancy[2] THEN
    rTMR_Voltage_PhaseA_Voted_V := aPhaseA_Voltage_PT_V[2];
    nHealth_Voltage_PhaseA := 1;
ELSIF NOT aVoltage_PhaseA_Discrepancy[3] THEN
    rTMR_Voltage_PhaseA_Voted_V := aPhaseA_Voltage_PT_V[3];
    nHealth_Voltage_PhaseA := 1;
ELSE
    rTMR_Voltage_PhaseA_Voted_V := 0.0;
    nHealth_Voltage_PhaseA := 0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.5: PHASE B SECONDARY VOLTAGE (2oo3 TMR VOTING)                                               *)
(* ---------------------------------------------------------------------------------------------------- *)
rTempDiff1 := ABS(aPhaseB_Voltage_PT_V[1] - aPhaseB_Voltage_PT_V[2]);
rTempDiff2 := ABS(aPhaseB_Voltage_PT_V[2] - aPhaseB_Voltage_PT_V[3]);
rTempDiff3 := ABS(aPhaseB_Voltage_PT_V[3] - aPhaseB_Voltage_PT_V[1]);

IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN
        aVoltage_PhaseB_Dwell_ms[1] := aVoltage_PhaseB_Dwell_ms[1] + 10;
    ELSE
        IF aVoltage_PhaseB_Dwell_ms[1] > 0 THEN
            aVoltage_PhaseB_Dwell_ms[1] := aVoltage_PhaseB_Dwell_ms[1] - 5;
        END_IF;
    END_IF;
    IF rTempDiff2 > rTempTolerance THEN
        aVoltage_PhaseB_Dwell_ms[2] := aVoltage_PhaseB_Dwell_ms[2] + 10;
    ELSE
        IF aVoltage_PhaseB_Dwell_ms[2] > 0 THEN
            aVoltage_PhaseB_Dwell_ms[2] := aVoltage_PhaseB_Dwell_ms[2] - 5;
        END_IF;
    END_IF;
    IF rTempDiff3 > rTempTolerance THEN
        aVoltage_PhaseB_Dwell_ms[3] := aVoltage_PhaseB_Dwell_ms[3] + 10;
    ELSE
        IF aVoltage_PhaseB_Dwell_ms[3] > 0 THEN
            aVoltage_PhaseB_Dwell_ms[3] := aVoltage_PhaseB_Dwell_ms[3] - 5;
        END_IF;
    END_IF;
END_IF;

aVoltage_PhaseB_Discrepancy[1] := (aVoltage_PhaseB_Dwell_ms[1] >= 60);
aVoltage_PhaseB_Discrepancy[2] := (aVoltage_PhaseB_Dwell_ms[2] >= 60);
aVoltage_PhaseB_Discrepancy[3] := (aVoltage_PhaseB_Dwell_ms[3] >= 60);

IF NOT aVoltage_PhaseB_Discrepancy[1] AND NOT aVoltage_PhaseB_Discrepancy[2] AND NOT aVoltage_PhaseB_Discrepancy[3] THEN
    IF (aPhaseB_Voltage_PT_V[1] >= aPhaseB_Voltage_PT_V[2] AND aPhaseB_Voltage_PT_V[1] <= aPhaseB_Voltage_PT_V[3]) OR
       (aPhaseB_Voltage_PT_V[1] <= aPhaseB_Voltage_PT_V[2] AND aPhaseB_Voltage_PT_V[1] >= aPhaseB_Voltage_PT_V[3]) THEN
        rTMR_Voltage_PhaseB_Voted_V := aPhaseB_Voltage_PT_V[1];
    ELSIF (aPhaseB_Voltage_PT_V[2] >= aPhaseB_Voltage_PT_V[1] AND aPhaseB_Voltage_PT_V[2] <= aPhaseB_Voltage_PT_V[3]) OR
          (aPhaseB_Voltage_PT_V[2] <= aPhaseB_Voltage_PT_V[1] AND aPhaseB_Voltage_PT_V[2] >= aPhaseB_Voltage_PT_V[3]) THEN
        rTMR_Voltage_PhaseB_Voted_V := aPhaseB_Voltage_PT_V[2];
    ELSE
        rTMR_Voltage_PhaseB_Voted_V := aPhaseB_Voltage_PT_V[3];
    END_IF;
    nHealth_Voltage_PhaseB := 3;
ELSIF aVoltage_PhaseB_Discrepancy[1] AND NOT aVoltage_PhaseB_Discrepancy[2] AND NOT aVoltage_PhaseB_Discrepancy[3] THEN
    rTMR_Voltage_PhaseB_Voted_V := 0.5 * (aPhaseB_Voltage_PT_V[2] + aPhaseB_Voltage_PT_V[3]);
    nHealth_Voltage_PhaseB := 2;
ELSIF NOT aVoltage_PhaseB_Discrepancy[1] AND aVoltage_PhaseB_Discrepancy[2] AND NOT aVoltage_PhaseB_Discrepancy[3] THEN
    rTMR_Voltage_PhaseB_Voted_V := 0.5 * (aPhaseB_Voltage_PT_V[1] + aPhaseB_Voltage_PT_V[3]);
    nHealth_Voltage_PhaseB := 2;
ELSIF NOT aVoltage_PhaseB_Discrepancy[1] AND NOT aVoltage_PhaseB_Discrepancy[2] AND aVoltage_PhaseB_Discrepancy[3] THEN
    rTMR_Voltage_PhaseB_Voted_V := 0.5 * (aPhaseB_Voltage_PT_V[1] + aPhaseB_Voltage_PT_V[2]);
    nHealth_Voltage_PhaseB := 2;
ELSIF NOT aVoltage_PhaseB_Discrepancy[1] THEN
    rTMR_Voltage_PhaseB_Voted_V := aPhaseB_Voltage_PT_V[1];
    nHealth_Voltage_PhaseB := 1;
ELSIF NOT aVoltage_PhaseB_Discrepancy[2] THEN
    rTMR_Voltage_PhaseB_Voted_V := aPhaseB_Voltage_PT_V[2];
    nHealth_Voltage_PhaseB := 1;
ELSIF NOT aVoltage_PhaseB_Discrepancy[3] THEN
    rTMR_Voltage_PhaseB_Voted_V := aPhaseB_Voltage_PT_V[3];
    nHealth_Voltage_PhaseB := 1;
ELSE
    rTMR_Voltage_PhaseB_Voted_V := 0.0;
    nHealth_Voltage_PhaseB := 0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 1.6: PHASE C SECONDARY VOLTAGE (2oo3 TMR VOTING)                                               *)
(* ---------------------------------------------------------------------------------------------------- *)
rTempDiff1 := ABS(aPhaseC_Voltage_PT_V[1] - aPhaseC_Voltage_PT_V[2]);
rTempDiff2 := ABS(aPhaseC_Voltage_PT_V[2] - aPhaseC_Voltage_PT_V[3]);
rTempDiff3 := ABS(aPhaseC_Voltage_PT_V[3] - aPhaseC_Voltage_PT_V[1]);

IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN
        aVoltage_PhaseC_Dwell_ms[1] := aVoltage_PhaseC_Dwell_ms[1] + 10;
    ELSE
        IF aVoltage_PhaseC_Dwell_ms[1] > 0 THEN
            aVoltage_PhaseC_Dwell_ms[1] := aVoltage_PhaseC_Dwell_ms[1] - 5;
        END_IF;
    END_IF;
    IF rTempDiff2 > rTempTolerance THEN
        aVoltage_PhaseC_Dwell_ms[2] := aVoltage_PhaseC_Dwell_ms[2] + 10;
    ELSE
        IF aVoltage_PhaseC_Dwell_ms[2] > 0 THEN
            aVoltage_PhaseC_Dwell_ms[2] := aVoltage_PhaseC_Dwell_ms[2] - 5;
        END_IF;
    END_IF;
    IF rTempDiff3 > rTempTolerance THEN
        aVoltage_PhaseC_Dwell_ms[3] := aVoltage_PhaseC_Dwell_ms[3] + 10;
    ELSE
        IF aVoltage_PhaseC_Dwell_ms[3] > 0 THEN
            aVoltage_PhaseC_Dwell_ms[3] := aVoltage_PhaseC_Dwell_ms[3] - 5;
        END_IF;
    END_IF;
END_IF;

aVoltage_PhaseC_Discrepancy[1] := (aVoltage_PhaseC_Dwell_ms[1] >= 60);
aVoltage_PhaseC_Discrepancy[2] := (aVoltage_PhaseC_Dwell_ms[2] >= 60);
aVoltage_PhaseC_Discrepancy[3] := (aVoltage_PhaseC_Dwell_ms[3] >= 60);

IF NOT aVoltage_PhaseC_Discrepancy[1] AND NOT aVoltage_PhaseC_Discrepancy[2] AND NOT aVoltage_PhaseC_Discrepancy[3] THEN
    IF (aPhaseC_Voltage_PT_V[1] >= aPhaseC_Voltage_PT_V[2] AND aPhaseC_Voltage_PT_V[1] <= aPhaseC_Voltage_PT_V[3]) OR
       (aPhaseC_Voltage_PT_V[1] <= aPhaseC_Voltage_PT_V[2] AND aPhaseC_Voltage_PT_V[1] >= aPhaseC_Voltage_PT_V[3]) THEN
        rTMR_Voltage_PhaseC_Voted_V := aPhaseC_Voltage_PT_V[1];
    ELSIF (aPhaseC_Voltage_PT_V[2] >= aPhaseC_Voltage_PT_V[1] AND aPhaseC_Voltage_PT_V[2] <= aPhaseC_Voltage_PT_V[3]) OR
          (aPhaseC_Voltage_PT_V[2] <= aPhaseC_Voltage_PT_V[1] AND aPhaseC_Voltage_PT_V[2] >= aPhaseC_Voltage_PT_V[3]) THEN
        rTMR_Voltage_PhaseC_Voted_V := aPhaseC_Voltage_PT_V[2];
    ELSE
        rTMR_Voltage_PhaseC_Voted_V := aPhaseC_Voltage_PT_V[3];
    END_IF;
    nHealth_Voltage_PhaseC := 3;
ELSIF aVoltage_PhaseC_Discrepancy[1] AND NOT aVoltage_PhaseC_Discrepancy[2] AND NOT aVoltage_PhaseC_Discrepancy[3] THEN
    rTMR_Voltage_PhaseC_Voted_V := 0.5 * (aPhaseC_Voltage_PT_V[2] + aPhaseC_Voltage_PT_V[3]);
    nHealth_Voltage_PhaseC := 2;
ELSIF NOT aVoltage_PhaseC_Discrepancy[1] AND aVoltage_PhaseC_Discrepancy[2] AND NOT aVoltage_PhaseC_Discrepancy[3] THEN
    rTMR_Voltage_PhaseC_Voted_V := 0.5 * (aPhaseC_Voltage_PT_V[1] + aPhaseC_Voltage_PT_V[3]);
    nHealth_Voltage_PhaseC := 2;
ELSIF NOT aVoltage_PhaseC_Discrepancy[1] AND NOT aVoltage_PhaseC_Discrepancy[2] AND aVoltage_PhaseC_Discrepancy[3] THEN
    rTMR_Voltage_PhaseC_Voted_V := 0.5 * (aPhaseC_Voltage_PT_V[1] + aPhaseC_Voltage_PT_V[2]);
    nHealth_Voltage_PhaseC := 2;
ELSIF NOT aVoltage_PhaseC_Discrepancy[1] THEN
    rTMR_Voltage_PhaseC_Voted_V := aPhaseC_Voltage_PT_V[1];
    nHealth_Voltage_PhaseC := 1;
ELSIF NOT aVoltage_PhaseC_Discrepancy[2] THEN
    rTMR_Voltage_PhaseC_Voted_V := aPhaseC_Voltage_PT_V[2];
    nHealth_Voltage_PhaseC := 1;
ELSIF NOT aVoltage_PhaseC_Discrepancy[3] THEN
    rTMR_Voltage_PhaseC_Voted_V := aPhaseC_Voltage_PT_V[3];
    nHealth_Voltage_PhaseC := 1;
ELSE
    rTMR_Voltage_PhaseC_Voted_V := 0.0;
    nHealth_Voltage_PhaseC := 0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* FIRST-PRINCIPLES ELECTRICAL IMPEDANCE VECTOR COMPUTATION                                              *)
(* Z = V / I [mOhm], R = P / (I^2) [mOhm], X = sqrt(Z^2 - R^2) [mOhm], L_arc = (V - V0)/grad [mm]       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Phase A Electrical Vector *)
IF rTMR_Current_PhaseA_Voted_kA > 1.0 THEN
    rPhaseA_Impedance_Actual_mOhm := rTMR_Voltage_PhaseA_Voted_V / rTMR_Current_PhaseA_Voted_kA;
    rPhaseA_Resistance_mOhm := (rPhaseA_ActivePower_MW * 1000.0) / (rTMR_Current_PhaseA_Voted_kA * rTMR_Current_PhaseA_Voted_kA);
    IF rPhaseA_Resistance_mOhm > rPhaseA_Impedance_Actual_mOhm THEN
        rPhaseA_Resistance_mOhm := rPhaseA_Impedance_Actual_mOhm * 0.98;
    END_IF;
    rSqrtX := (rPhaseA_Impedance_Actual_mOhm * rPhaseA_Impedance_Actual_mOhm) - (rPhaseA_Resistance_mOhm * rPhaseA_Resistance_mOhm);
    IF rSqrtX > 0.0 THEN
        rSqrtGuess := rPhaseA_Impedance_Actual_mOhm * 0.7;
        FOR iSqrtIter := 1 TO 6 DO
            rSqrtGuess := 0.5 * (rSqrtGuess + (rSqrtX / rSqrtGuess));
        END_FOR;
        rPhaseA_Reactance_mOhm := rSqrtGuess;
    ELSE
        rPhaseA_Reactance_mOhm := 0.0;
    END_IF;
    IF rTMR_Voltage_PhaseA_Voted_V > rARC_CATHODE_ANODE_DROP THEN
        rPhaseA_Arc_Length_mm := (rTMR_Voltage_PhaseA_Voted_V - rARC_CATHODE_ANODE_DROP) / rARC_VOLTAGE_GRADIENT;
    ELSE
        rPhaseA_Arc_Length_mm := 0.0;
    END_IF;
ELSE
    rPhaseA_Impedance_Actual_mOhm := 999.0; (* Arc open circuit / extinguished *)
    rPhaseA_Resistance_mOhm := 999.0;
    rPhaseA_Reactance_mOhm := 0.0;
    rPhaseA_Arc_Length_mm := 0.0;
END_IF;

(* Phase B Electrical Vector *)
IF rTMR_Current_PhaseB_Voted_kA > 1.0 THEN
    rPhaseB_Impedance_Actual_mOhm := rTMR_Voltage_PhaseB_Voted_V / rTMR_Current_PhaseB_Voted_kA;
    rPhaseB_Resistance_mOhm := (rPhaseB_ActivePower_MW * 1000.0) / (rTMR_Current_PhaseB_Voted_kA * rTMR_Current_PhaseB_Voted_kA);
    IF rPhaseB_Resistance_mOhm > rPhaseB_Impedance_Actual_mOhm THEN
        rPhaseB_Resistance_mOhm := rPhaseB_Impedance_Actual_mOhm * 0.98;
    END_IF;
    rSqrtX := (rPhaseB_Impedance_Actual_mOhm * rPhaseB_Impedance_Actual_mOhm) - (rPhaseB_Resistance_mOhm * rPhaseB_Resistance_mOhm);
    IF rSqrtX > 0.0 THEN
        rSqrtGuess := rPhaseB_Impedance_Actual_mOhm * 0.7;
        FOR iSqrtIter := 1 TO 6 DO
            rSqrtGuess := 0.5 * (rSqrtGuess + (rSqrtX / rSqrtGuess));
        END_FOR;
        rPhaseB_Reactance_mOhm := rSqrtGuess;
    ELSE
        rPhaseB_Reactance_mOhm := 0.0;
    END_IF;
    IF rTMR_Voltage_PhaseB_Voted_V > rARC_CATHODE_ANODE_DROP THEN
        rPhaseB_Arc_Length_mm := (rTMR_Voltage_PhaseB_Voted_V - rARC_CATHODE_ANODE_DROP) / rARC_VOLTAGE_GRADIENT;
    ELSE
        rPhaseB_Arc_Length_mm := 0.0;
    END_IF;
ELSE
    rPhaseB_Impedance_Actual_mOhm := 999.0;
    rPhaseB_Resistance_mOhm := 999.0;
    rPhaseB_Reactance_mOhm := 0.0;
    rPhaseB_Arc_Length_mm := 0.0;
END_IF;

(* Phase C Electrical Vector *)
IF rTMR_Current_PhaseC_Voted_kA > 1.0 THEN
    rPhaseC_Impedance_Actual_mOhm := rTMR_Voltage_PhaseC_Voted_V / rTMR_Current_PhaseC_Voted_kA;
    rPhaseC_Resistance_mOhm := (rPhaseC_ActivePower_MW * 1000.0) / (rTMR_Current_PhaseC_Voted_kA * rTMR_Current_PhaseC_Voted_kA);
    IF rPhaseC_Resistance_mOhm > rPhaseC_Impedance_Actual_mOhm THEN
        rPhaseC_Resistance_mOhm := rPhaseC_Impedance_Actual_mOhm * 0.98;
    END_IF;
    rSqrtX := (rPhaseC_Impedance_Actual_mOhm * rPhaseC_Impedance_Actual_mOhm) - (rPhaseC_Resistance_mOhm * rPhaseC_Resistance_mOhm);
    IF rSqrtX > 0.0 THEN
        rSqrtGuess := rPhaseC_Impedance_Actual_mOhm * 0.7;
        FOR iSqrtIter := 1 TO 6 DO
            rSqrtGuess := 0.5 * (rSqrtGuess + (rSqrtX / rSqrtGuess));
        END_FOR;
        rPhaseC_Reactance_mOhm := rSqrtGuess;
    ELSE
        rPhaseC_Reactance_mOhm := 0.0;
    END_IF;
    IF rTMR_Voltage_PhaseC_Voted_V > rARC_CATHODE_ANODE_DROP THEN
        rPhaseC_Arc_Length_mm := (rTMR_Voltage_PhaseC_Voted_V - rARC_CATHODE_ANODE_DROP) / rARC_VOLTAGE_GRADIENT;
    ELSE
        rPhaseC_Arc_Length_mm := 0.0;
    END_IF;
ELSE
    rPhaseC_Impedance_Actual_mOhm := 999.0;
    rPhaseC_Resistance_mOhm := 999.0;
    rPhaseC_Reactance_mOhm := 0.0;
    rPhaseC_Arc_Length_mm := 0.0;
END_IF;

(* Total active power and overall power factor cos(phi) *)
rTotal_Active_Power_MW := rPhaseA_ActivePower_MW + rPhaseB_ActivePower_MW + rPhaseC_ActivePower_MW;
rTempCalc1 := (rTotal_Active_Power_MW * rTotal_Active_Power_MW) + (rTotal_ReactivePower_MVAR * rTotal_ReactivePower_MVAR);
IF rTempCalc1 > 0.01 THEN
    rSqrtGuess := rTotal_Active_Power_MW + (0.5 * rTotal_ReactivePower_MVAR);
    FOR iSqrtIter := 1 TO 6 DO
        rSqrtGuess := 0.5 * (rSqrtGuess + (rTempCalc1 / rSqrtGuess));
    END_FOR;
    rOverall_Power_Factor_CosPhi := rTotal_Active_Power_MW / rSqrtGuess;
ELSE
    rOverall_Power_Factor_CosPhi := 1.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 2: TRI-ELECTRODE HYDRAULIC MAST LVDT POSITION TRANSDUCERS (mm)                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
rTempTolerance := 5.0; (* LVDT position discrepancy threshold: 5.0 mm *)

(* --- Mast1 LVDT 2oo3 Voting --- *)
rTempDiff1 := ABS(aMast1_Position_LVDT_mm[1] - aMast1_Position_LVDT_mm[2]);
rTempDiff2 := ABS(aMast1_Position_LVDT_mm[2] - aMast1_Position_LVDT_mm[3]);
rTempDiff3 := ABS(aMast1_Position_LVDT_mm[3] - aMast1_Position_LVDT_mm[1]);
IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN aMast1_Pos_Dwell_ms[1] := aMast1_Pos_Dwell_ms[1] + 10;
    ELSE IF aMast1_Pos_Dwell_ms[1] > 0 THEN aMast1_Pos_Dwell_ms[1] := aMast1_Pos_Dwell_ms[1] - 5; END_IF; END_IF;
    IF rTempDiff2 > rTempTolerance THEN aMast1_Pos_Dwell_ms[2] := aMast1_Pos_Dwell_ms[2] + 10;
    ELSE IF aMast1_Pos_Dwell_ms[2] > 0 THEN aMast1_Pos_Dwell_ms[2] := aMast1_Pos_Dwell_ms[2] - 5; END_IF; END_IF;
    IF rTempDiff3 > rTempTolerance THEN aMast1_Pos_Dwell_ms[3] := aMast1_Pos_Dwell_ms[3] + 10;
    ELSE IF aMast1_Pos_Dwell_ms[3] > 0 THEN aMast1_Pos_Dwell_ms[3] := aMast1_Pos_Dwell_ms[3] - 5; END_IF; END_IF;
END_IF;
aMast1_Pos_Discrepancy[1] := (aMast1_Pos_Dwell_ms[1] >= 80);
aMast1_Pos_Discrepancy[2] := (aMast1_Pos_Dwell_ms[2] >= 80);
aMast1_Pos_Discrepancy[3] := (aMast1_Pos_Dwell_ms[3] >= 80);
IF NOT aMast1_Pos_Discrepancy[1] AND NOT aMast1_Pos_Discrepancy[2] AND NOT aMast1_Pos_Discrepancy[3] THEN
    IF (aMast1_Position_LVDT_mm[1] >= aMast1_Position_LVDT_mm[2] AND aMast1_Position_LVDT_mm[1] <= aMast1_Position_LVDT_mm[3]) OR
       (aMast1_Position_LVDT_mm[1] <= aMast1_Position_LVDT_mm[2] AND aMast1_Position_LVDT_mm[1] >= aMast1_Position_LVDT_mm[3]) THEN
        rTMR_Mast1_Pos_Voted_mm := aMast1_Position_LVDT_mm[1];
    ELSIF (aMast1_Position_LVDT_mm[2] >= aMast1_Position_LVDT_mm[1] AND aMast1_Position_LVDT_mm[2] <= aMast1_Position_LVDT_mm[3]) OR
          (aMast1_Position_LVDT_mm[2] <= aMast1_Position_LVDT_mm[1] AND aMast1_Position_LVDT_mm[2] >= aMast1_Position_LVDT_mm[3]) THEN
        rTMR_Mast1_Pos_Voted_mm := aMast1_Position_LVDT_mm[2];
    ELSE
        rTMR_Mast1_Pos_Voted_mm := aMast1_Position_LVDT_mm[3];
    END_IF;
    nHealth_Mast1_Pos := 3;
ELSIF aMast1_Pos_Discrepancy[1] AND NOT aMast1_Pos_Discrepancy[2] AND NOT aMast1_Pos_Discrepancy[3] THEN
    rTMR_Mast1_Pos_Voted_mm := 0.5 * (aMast1_Position_LVDT_mm[2] + aMast1_Position_LVDT_mm[3]);
    nHealth_Mast1_Pos := 2;
ELSIF NOT aMast1_Pos_Discrepancy[1] AND aMast1_Pos_Discrepancy[2] AND NOT aMast1_Pos_Discrepancy[3] THEN
    rTMR_Mast1_Pos_Voted_mm := 0.5 * (aMast1_Position_LVDT_mm[1] + aMast1_Position_LVDT_mm[3]);
    nHealth_Mast1_Pos := 2;
ELSIF NOT aMast1_Pos_Discrepancy[1] AND NOT aMast1_Pos_Discrepancy[2] AND aMast1_Pos_Discrepancy[3] THEN
    rTMR_Mast1_Pos_Voted_mm := 0.5 * (aMast1_Position_LVDT_mm[1] + aMast1_Position_LVDT_mm[2]);
    nHealth_Mast1_Pos := 2;
ELSIF NOT aMast1_Pos_Discrepancy[1] THEN
    rTMR_Mast1_Pos_Voted_mm := aMast1_Position_LVDT_mm[1];
    nHealth_Mast1_Pos := 1;
ELSIF NOT aMast1_Pos_Discrepancy[2] THEN
    rTMR_Mast1_Pos_Voted_mm := aMast1_Position_LVDT_mm[2];
    nHealth_Mast1_Pos := 1;
ELSIF NOT aMast1_Pos_Discrepancy[3] THEN
    rTMR_Mast1_Pos_Voted_mm := aMast1_Position_LVDT_mm[3];
    nHealth_Mast1_Pos := 1;
ELSE
    rTMR_Mast1_Pos_Voted_mm := 0.0;
    nHealth_Mast1_Pos := 0;
END_IF;

(* --- Mast2 LVDT 2oo3 Voting --- *)
rTempDiff1 := ABS(aMast2_Position_LVDT_mm[1] - aMast2_Position_LVDT_mm[2]);
rTempDiff2 := ABS(aMast2_Position_LVDT_mm[2] - aMast2_Position_LVDT_mm[3]);
rTempDiff3 := ABS(aMast2_Position_LVDT_mm[3] - aMast2_Position_LVDT_mm[1]);
IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN aMast2_Pos_Dwell_ms[1] := aMast2_Pos_Dwell_ms[1] + 10;
    ELSE IF aMast2_Pos_Dwell_ms[1] > 0 THEN aMast2_Pos_Dwell_ms[1] := aMast2_Pos_Dwell_ms[1] - 5; END_IF; END_IF;
    IF rTempDiff2 > rTempTolerance THEN aMast2_Pos_Dwell_ms[2] := aMast2_Pos_Dwell_ms[2] + 10;
    ELSE IF aMast2_Pos_Dwell_ms[2] > 0 THEN aMast2_Pos_Dwell_ms[2] := aMast2_Pos_Dwell_ms[2] - 5; END_IF; END_IF;
    IF rTempDiff3 > rTempTolerance THEN aMast2_Pos_Dwell_ms[3] := aMast2_Pos_Dwell_ms[3] + 10;
    ELSE IF aMast2_Pos_Dwell_ms[3] > 0 THEN aMast2_Pos_Dwell_ms[3] := aMast2_Pos_Dwell_ms[3] - 5; END_IF; END_IF;
END_IF;
aMast2_Pos_Discrepancy[1] := (aMast2_Pos_Dwell_ms[1] >= 80);
aMast2_Pos_Discrepancy[2] := (aMast2_Pos_Dwell_ms[2] >= 80);
aMast2_Pos_Discrepancy[3] := (aMast2_Pos_Dwell_ms[3] >= 80);
IF NOT aMast2_Pos_Discrepancy[1] AND NOT aMast2_Pos_Discrepancy[2] AND NOT aMast2_Pos_Discrepancy[3] THEN
    IF (aMast2_Position_LVDT_mm[1] >= aMast2_Position_LVDT_mm[2] AND aMast2_Position_LVDT_mm[1] <= aMast2_Position_LVDT_mm[3]) OR
       (aMast2_Position_LVDT_mm[1] <= aMast2_Position_LVDT_mm[2] AND aMast2_Position_LVDT_mm[1] >= aMast2_Position_LVDT_mm[3]) THEN
        rTMR_Mast2_Pos_Voted_mm := aMast2_Position_LVDT_mm[1];
    ELSIF (aMast2_Position_LVDT_mm[2] >= aMast2_Position_LVDT_mm[1] AND aMast2_Position_LVDT_mm[2] <= aMast2_Position_LVDT_mm[3]) OR
          (aMast2_Position_LVDT_mm[2] <= aMast2_Position_LVDT_mm[1] AND aMast2_Position_LVDT_mm[2] >= aMast2_Position_LVDT_mm[3]) THEN
        rTMR_Mast2_Pos_Voted_mm := aMast2_Position_LVDT_mm[2];
    ELSE
        rTMR_Mast2_Pos_Voted_mm := aMast2_Position_LVDT_mm[3];
    END_IF;
    nHealth_Mast2_Pos := 3;
ELSIF aMast2_Pos_Discrepancy[1] AND NOT aMast2_Pos_Discrepancy[2] AND NOT aMast2_Pos_Discrepancy[3] THEN
    rTMR_Mast2_Pos_Voted_mm := 0.5 * (aMast2_Position_LVDT_mm[2] + aMast2_Position_LVDT_mm[3]);
    nHealth_Mast2_Pos := 2;
ELSIF NOT aMast2_Pos_Discrepancy[1] AND aMast2_Pos_Discrepancy[2] AND NOT aMast2_Pos_Discrepancy[3] THEN
    rTMR_Mast2_Pos_Voted_mm := 0.5 * (aMast2_Position_LVDT_mm[1] + aMast2_Position_LVDT_mm[3]);
    nHealth_Mast2_Pos := 2;
ELSIF NOT aMast2_Pos_Discrepancy[1] AND NOT aMast2_Pos_Discrepancy[2] AND aMast2_Pos_Discrepancy[3] THEN
    rTMR_Mast2_Pos_Voted_mm := 0.5 * (aMast2_Position_LVDT_mm[1] + aMast2_Position_LVDT_mm[2]);
    nHealth_Mast2_Pos := 2;
ELSIF NOT aMast2_Pos_Discrepancy[1] THEN
    rTMR_Mast2_Pos_Voted_mm := aMast2_Position_LVDT_mm[1];
    nHealth_Mast2_Pos := 1;
ELSIF NOT aMast2_Pos_Discrepancy[2] THEN
    rTMR_Mast2_Pos_Voted_mm := aMast2_Position_LVDT_mm[2];
    nHealth_Mast2_Pos := 1;
ELSIF NOT aMast2_Pos_Discrepancy[3] THEN
    rTMR_Mast2_Pos_Voted_mm := aMast2_Position_LVDT_mm[3];
    nHealth_Mast2_Pos := 1;
ELSE
    rTMR_Mast2_Pos_Voted_mm := 0.0;
    nHealth_Mast2_Pos := 0;
END_IF;

(* --- Mast3 LVDT 2oo3 Voting --- *)
rTempDiff1 := ABS(aMast3_Position_LVDT_mm[1] - aMast3_Position_LVDT_mm[2]);
rTempDiff2 := ABS(aMast3_Position_LVDT_mm[2] - aMast3_Position_LVDT_mm[3]);
rTempDiff3 := ABS(aMast3_Position_LVDT_mm[3] - aMast3_Position_LVDT_mm[1]);
IF bClock_Pulse_10ms THEN
    IF rTempDiff1 > rTempTolerance THEN aMast3_Pos_Dwell_ms[1] := aMast3_Pos_Dwell_ms[1] + 10;
    ELSE IF aMast3_Pos_Dwell_ms[1] > 0 THEN aMast3_Pos_Dwell_ms[1] := aMast3_Pos_Dwell_ms[1] - 5; END_IF; END_IF;
    IF rTempDiff2 > rTempTolerance THEN aMast3_Pos_Dwell_ms[2] := aMast3_Pos_Dwell_ms[2] + 10;
    ELSE IF aMast3_Pos_Dwell_ms[2] > 0 THEN aMast3_Pos_Dwell_ms[2] := aMast3_Pos_Dwell_ms[2] - 5; END_IF; END_IF;
    IF rTempDiff3 > rTempTolerance THEN aMast3_Pos_Dwell_ms[3] := aMast3_Pos_Dwell_ms[3] + 10;
    ELSE IF aMast3_Pos_Dwell_ms[3] > 0 THEN aMast3_Pos_Dwell_ms[3] := aMast3_Pos_Dwell_ms[3] - 5; END_IF; END_IF;
END_IF;
aMast3_Pos_Discrepancy[1] := (aMast3_Pos_Dwell_ms[1] >= 80);
aMast3_Pos_Discrepancy[2] := (aMast3_Pos_Dwell_ms[2] >= 80);
aMast3_Pos_Discrepancy[3] := (aMast3_Pos_Dwell_ms[3] >= 80);
IF NOT aMast3_Pos_Discrepancy[1] AND NOT aMast3_Pos_Discrepancy[2] AND NOT aMast3_Pos_Discrepancy[3] THEN
    IF (aMast3_Position_LVDT_mm[1] >= aMast3_Position_LVDT_mm[2] AND aMast3_Position_LVDT_mm[1] <= aMast3_Position_LVDT_mm[3]) OR
       (aMast3_Position_LVDT_mm[1] <= aMast3_Position_LVDT_mm[2] AND aMast3_Position_LVDT_mm[1] >= aMast3_Position_LVDT_mm[3]) THEN
        rTMR_Mast3_Pos_Voted_mm := aMast3_Position_LVDT_mm[1];
    ELSIF (aMast3_Position_LVDT_mm[2] >= aMast3_Position_LVDT_mm[1] AND aMast3_Position_LVDT_mm[2] <= aMast3_Position_LVDT_mm[3]) OR
          (aMast3_Position_LVDT_mm[2] <= aMast3_Position_LVDT_mm[1] AND aMast3_Position_LVDT_mm[2] >= aMast3_Position_LVDT_mm[3]) THEN
        rTMR_Mast3_Pos_Voted_mm := aMast3_Position_LVDT_mm[2];
    ELSE
        rTMR_Mast3_Pos_Voted_mm := aMast3_Position_LVDT_mm[3];
    END_IF;
    nHealth_Mast3_Pos := 3;
ELSIF aMast3_Pos_Discrepancy[1] AND NOT aMast3_Pos_Discrepancy[2] AND NOT aMast3_Pos_Discrepancy[3] THEN
    rTMR_Mast3_Pos_Voted_mm := 0.5 * (aMast3_Position_LVDT_mm[2] + aMast3_Position_LVDT_mm[3]);
    nHealth_Mast3_Pos := 2;
ELSIF NOT aMast3_Pos_Discrepancy[1] AND aMast3_Pos_Discrepancy[2] AND NOT aMast3_Pos_Discrepancy[3] THEN
    rTMR_Mast3_Pos_Voted_mm := 0.5 * (aMast3_Position_LVDT_mm[1] + aMast3_Position_LVDT_mm[3]);
    nHealth_Mast3_Pos := 2;
ELSIF NOT aMast3_Pos_Discrepancy[1] AND NOT aMast3_Pos_Discrepancy[2] AND aMast3_Pos_Discrepancy[3] THEN
    rTMR_Mast3_Pos_Voted_mm := 0.5 * (aMast3_Position_LVDT_mm[1] + aMast3_Position_LVDT_mm[2]);
    nHealth_Mast3_Pos := 2;
ELSIF NOT aMast3_Pos_Discrepancy[1] THEN
    rTMR_Mast3_Pos_Voted_mm := aMast3_Position_LVDT_mm[1];
    nHealth_Mast3_Pos := 1;
ELSIF NOT aMast3_Pos_Discrepancy[2] THEN
    rTMR_Mast3_Pos_Voted_mm := aMast3_Position_LVDT_mm[2];
    nHealth_Mast3_Pos := 1;
ELSIF NOT aMast3_Pos_Discrepancy[3] THEN
    rTMR_Mast3_Pos_Voted_mm := aMast3_Position_LVDT_mm[3];
    nHealth_Mast3_Pos := 1;
ELSE
    rTMR_Mast3_Pos_Voted_mm := 0.0;
    nHealth_Mast3_Pos := 0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 3: BOTTOM POROUS PLUG ARGON BACKPRESSURE TRANSDUCERS (bar)                                     *)
(* ---------------------------------------------------------------------------------------------------- *)
rTempTolerance := 0.8; (* Pressure discrepancy threshold: 0.8 bar *)

(* --- Plug1 Pressure 2oo3 Voting --- *)
rTempDiff1 := ABS(aPorousPlug1_Press_bar[1] - aPorousPlug1_Press_bar[2]);
rTempDiff2 := ABS(aPorousPlug1_Press_bar[2] - aPorousPlug1_Press_bar[3]);
rTempDiff3 := ABS(aPorousPlug1_Press_bar[3] - aPorousPlug1_Press_bar[1]);
IF bClock_Pulse_100ms THEN
    IF rTempDiff1 > rTempTolerance THEN aPlug1_Press_Dwell_ms[1] := aPlug1_Press_Dwell_ms[1] + 100;
    ELSE IF aPlug1_Press_Dwell_ms[1] > 0 THEN aPlug1_Press_Dwell_ms[1] := aPlug1_Press_Dwell_ms[1] - 50; END_IF; END_IF;
    IF rTempDiff2 > rTempTolerance THEN aPlug1_Press_Dwell_ms[2] := aPlug1_Press_Dwell_ms[2] + 100;
    ELSE IF aPlug1_Press_Dwell_ms[2] > 0 THEN aPlug1_Press_Dwell_ms[2] := aPlug1_Press_Dwell_ms[2] - 50; END_IF; END_IF;
    IF rTempDiff3 > rTempTolerance THEN aPlug1_Press_Dwell_ms[3] := aPlug1_Press_Dwell_ms[3] + 100;
    ELSE IF aPlug1_Press_Dwell_ms[3] > 0 THEN aPlug1_Press_Dwell_ms[3] := aPlug1_Press_Dwell_ms[3] - 50; END_IF; END_IF;
END_IF;
aPlug1_Press_Discrepancy[1] := (aPlug1_Press_Dwell_ms[1] >= 500);
aPlug1_Press_Discrepancy[2] := (aPlug1_Press_Dwell_ms[2] >= 500);
aPlug1_Press_Discrepancy[3] := (aPlug1_Press_Dwell_ms[3] >= 500);
IF NOT aPlug1_Press_Discrepancy[1] AND NOT aPlug1_Press_Discrepancy[2] AND NOT aPlug1_Press_Discrepancy[3] THEN
    IF (aPorousPlug1_Press_bar[1] >= aPorousPlug1_Press_bar[2] AND aPorousPlug1_Press_bar[1] <= aPorousPlug1_Press_bar[3]) OR
       (aPorousPlug1_Press_bar[1] <= aPorousPlug1_Press_bar[2] AND aPorousPlug1_Press_bar[1] >= aPorousPlug1_Press_bar[3]) THEN
        rTMR_Plug1_Press_Voted_bar := aPorousPlug1_Press_bar[1];
    ELSIF (aPorousPlug1_Press_bar[2] >= aPorousPlug1_Press_bar[1] AND aPorousPlug1_Press_bar[2] <= aPorousPlug1_Press_bar[3]) OR
          (aPorousPlug1_Press_bar[2] <= aPorousPlug1_Press_bar[1] AND aPorousPlug1_Press_bar[2] >= aPorousPlug1_Press_bar[3]) THEN
        rTMR_Plug1_Press_Voted_bar := aPorousPlug1_Press_bar[2];
    ELSE
        rTMR_Plug1_Press_Voted_bar := aPorousPlug1_Press_bar[3];
    END_IF;
    nHealth_Plug1_Press := 3;
ELSIF aPlug1_Press_Discrepancy[1] AND NOT aPlug1_Press_Discrepancy[2] AND NOT aPlug1_Press_Discrepancy[3] THEN
    rTMR_Plug1_Press_Voted_bar := 0.5 * (aPorousPlug1_Press_bar[2] + aPorousPlug1_Press_bar[3]);
    nHealth_Plug1_Press := 2;
ELSIF NOT aPlug1_Press_Discrepancy[1] AND aPlug1_Press_Discrepancy[2] AND NOT aPlug1_Press_Discrepancy[3] THEN
    rTMR_Plug1_Press_Voted_bar := 0.5 * (aPorousPlug1_Press_bar[1] + aPorousPlug1_Press_bar[3]);
    nHealth_Plug1_Press := 2;
ELSIF NOT aPlug1_Press_Discrepancy[1] AND NOT aPlug1_Press_Discrepancy[2] AND aPlug1_Press_Discrepancy[3] THEN
    rTMR_Plug1_Press_Voted_bar := 0.5 * (aPorousPlug1_Press_bar[1] + aPorousPlug1_Press_bar[2]);
    nHealth_Plug1_Press := 2;
ELSIF NOT aPlug1_Press_Discrepancy[1] THEN
    rTMR_Plug1_Press_Voted_bar := aPorousPlug1_Press_bar[1];
    nHealth_Plug1_Press := 1;
ELSIF NOT aPlug1_Press_Discrepancy[2] THEN
    rTMR_Plug1_Press_Voted_bar := aPorousPlug1_Press_bar[2];
    nHealth_Plug1_Press := 1;
ELSIF NOT aPlug1_Press_Discrepancy[3] THEN
    rTMR_Plug1_Press_Voted_bar := aPorousPlug1_Press_bar[3];
    nHealth_Plug1_Press := 1;
ELSE
    rTMR_Plug1_Press_Voted_bar := 0.0;
    nHealth_Plug1_Press := 0;
END_IF;

(* --- Plug2 Pressure 2oo3 Voting --- *)
rTempDiff1 := ABS(aPorousPlug2_Press_bar[1] - aPorousPlug2_Press_bar[2]);
rTempDiff2 := ABS(aPorousPlug2_Press_bar[2] - aPorousPlug2_Press_bar[3]);
rTempDiff3 := ABS(aPorousPlug2_Press_bar[3] - aPorousPlug2_Press_bar[1]);
IF bClock_Pulse_100ms THEN
    IF rTempDiff1 > rTempTolerance THEN aPlug2_Press_Dwell_ms[1] := aPlug2_Press_Dwell_ms[1] + 100;
    ELSE IF aPlug2_Press_Dwell_ms[1] > 0 THEN aPlug2_Press_Dwell_ms[1] := aPlug2_Press_Dwell_ms[1] - 50; END_IF; END_IF;
    IF rTempDiff2 > rTempTolerance THEN aPlug2_Press_Dwell_ms[2] := aPlug2_Press_Dwell_ms[2] + 100;
    ELSE IF aPlug2_Press_Dwell_ms[2] > 0 THEN aPlug2_Press_Dwell_ms[2] := aPlug2_Press_Dwell_ms[2] - 50; END_IF; END_IF;
    IF rTempDiff3 > rTempTolerance THEN aPlug2_Press_Dwell_ms[3] := aPlug2_Press_Dwell_ms[3] + 100;
    ELSE IF aPlug2_Press_Dwell_ms[3] > 0 THEN aPlug2_Press_Dwell_ms[3] := aPlug2_Press_Dwell_ms[3] - 50; END_IF; END_IF;
END_IF;
aPlug2_Press_Discrepancy[1] := (aPlug2_Press_Dwell_ms[1] >= 500);
aPlug2_Press_Discrepancy[2] := (aPlug2_Press_Dwell_ms[2] >= 500);
aPlug2_Press_Discrepancy[3] := (aPlug2_Press_Dwell_ms[3] >= 500);
IF NOT aPlug2_Press_Discrepancy[1] AND NOT aPlug2_Press_Discrepancy[2] AND NOT aPlug2_Press_Discrepancy[3] THEN
    IF (aPorousPlug2_Press_bar[1] >= aPorousPlug2_Press_bar[2] AND aPorousPlug2_Press_bar[1] <= aPorousPlug2_Press_bar[3]) OR
       (aPorousPlug2_Press_bar[1] <= aPorousPlug2_Press_bar[2] AND aPorousPlug2_Press_bar[1] >= aPorousPlug2_Press_bar[3]) THEN
        rTMR_Plug2_Press_Voted_bar := aPorousPlug2_Press_bar[1];
    ELSIF (aPorousPlug2_Press_bar[2] >= aPorousPlug2_Press_bar[1] AND aPorousPlug2_Press_bar[2] <= aPorousPlug2_Press_bar[3]) OR
          (aPorousPlug2_Press_bar[2] <= aPorousPlug2_Press_bar[1] AND aPorousPlug2_Press_bar[2] >= aPorousPlug2_Press_bar[3]) THEN
        rTMR_Plug2_Press_Voted_bar := aPorousPlug2_Press_bar[2];
    ELSE
        rTMR_Plug2_Press_Voted_bar := aPorousPlug2_Press_bar[3];
    END_IF;
    nHealth_Plug2_Press := 3;
ELSIF aPlug2_Press_Discrepancy[1] AND NOT aPlug2_Press_Discrepancy[2] AND NOT aPlug2_Press_Discrepancy[3] THEN
    rTMR_Plug2_Press_Voted_bar := 0.5 * (aPorousPlug2_Press_bar[2] + aPorousPlug2_Press_bar[3]);
    nHealth_Plug2_Press := 2;
ELSIF NOT aPlug2_Press_Discrepancy[1] AND aPlug2_Press_Discrepancy[2] AND NOT aPlug2_Press_Discrepancy[3] THEN
    rTMR_Plug2_Press_Voted_bar := 0.5 * (aPorousPlug2_Press_bar[1] + aPorousPlug2_Press_bar[3]);
    nHealth_Plug2_Press := 2;
ELSIF NOT aPlug2_Press_Discrepancy[1] AND NOT aPlug2_Press_Discrepancy[2] AND aPlug2_Press_Discrepancy[3] THEN
    rTMR_Plug2_Press_Voted_bar := 0.5 * (aPorousPlug2_Press_bar[1] + aPorousPlug2_Press_bar[2]);
    nHealth_Plug2_Press := 2;
ELSIF NOT aPlug2_Press_Discrepancy[1] THEN
    rTMR_Plug2_Press_Voted_bar := aPorousPlug2_Press_bar[1];
    nHealth_Plug2_Press := 1;
ELSIF NOT aPlug2_Press_Discrepancy[2] THEN
    rTMR_Plug2_Press_Voted_bar := aPorousPlug2_Press_bar[2];
    nHealth_Plug2_Press := 1;
ELSIF NOT aPlug2_Press_Discrepancy[3] THEN
    rTMR_Plug2_Press_Voted_bar := aPorousPlug2_Press_bar[3];
    nHealth_Plug2_Press := 1;
ELSE
    rTMR_Plug2_Press_Voted_bar := 0.0;
    nHealth_Plug2_Press := 0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD 4: 6-ZONE LADLE ROOF WATER-COOLED PANEL DIFFERENTIAL TEMPERATURES (deg C)                     *)
(* ---------------------------------------------------------------------------------------------------- *)
rRoof_Total_Heat_Loss_MW := 0.0;
rRoof_Peak_Heat_Flux_kW_m2 := 0.0;

FOR iIdx := 1 TO 6 DO
    (* Median voting of 3 RTDs on each water panel *)
    rTempCalc1 := aRoof_Panel_DeltaT_degC[iIdx, 1];
    rTempCalc2 := aRoof_Panel_DeltaT_degC[iIdx, 2];
    rTempCalc3 := aRoof_Panel_DeltaT_degC[iIdx, 3];
    IF (rTempCalc1 >= rTempCalc2 AND rTempCalc1 <= rTempCalc3) OR (rTempCalc1 <= rTempCalc2 AND rTempCalc1 >= rTempCalc3) THEN
        rPanel_DeltaT_Actual := rTempCalc1;
    ELSIF (rTempCalc2 >= rTempCalc1 AND rTempCalc2 <= rTempCalc3) OR (rTempCalc2 <= rTempCalc1 AND rTempCalc2 >= rTempCalc3) THEN
        rPanel_DeltaT_Actual := rTempCalc2;
    ELSE
        rPanel_DeltaT_Actual := rTempCalc3;
    END_IF;
    
    (* Thermal power dissipated: Q_dot = m_dot * Cp * DeltaT [kW] *)
    (* Mass flow = Volume Flow [m3/h] * Density [1000 kg/m3] / 3600 [kg/s] *)
    rPanel_Cooling_Power_kW := (aRoof_Panel_WaterFlow_m3h[iIdx] * 1000.0 / 3600.0) * (rWATER_HEAT_CAPACITY / 1000.0) * rPanel_DeltaT_Actual;
    rRoof_Total_Heat_Loss_MW := rRoof_Total_Heat_Loss_MW + (rPanel_Cooling_Power_kW / 1000.0);
    
    (* Panel surface area ~ 3.5 m2 per quadrant/sector *)
    rPanel_Heat_Flux_kW_m2 := rPanel_Cooling_Power_kW / 3.5;
    IF rPanel_Heat_Flux_kW_m2 > rRoof_Peak_Heat_Flux_kW_m2 THEN
        rRoof_Peak_Heat_Flux_kW_m2 := rPanel_Heat_Flux_kW_m2;
    END_IF;
END_FOR;

(* Water-Cooled Roof Panel Boil-Over Alert *)
bRoof_Heat_Flux_Alert := (rRoof_Peak_Heat_Flux_kW_m2 > 350.0); (* 350 kW/m2 burn-out danger limit *)

(* Water leakage flow discrepancy check: supply vs return pressure & panel flow balance *)
rTempCalc4 := 0.0;
FOR iIdx := 1 TO 6 DO
    rTempCalc4 := rTempCalc4 + aRoof_Panel_WaterFlow_m3h[iIdx];
END_FOR;
(* Expected total circuit flow > 120 m3/h, supply pressure > 4.5 bar *)
IF (rRoof_Cooling_Supply_Press_bar < 3.8) OR (rTempCalc4 < 100.0) THEN
    bRoof_Water_Leak_Hazard := TRUE;
ELSE
    bRoof_Water_Leak_Hazard := FALSE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & METALLURGY KINETICS                *)
(* x[k+1] = A*x[k] + B*u[k] + E*d[k] + L*(y[k] - C*x[k]), y = C*x + D*u                                *)
(* References: Turkdogan Secondary Metallurgy, Szekely Fluid Flow in Ladles, Duffy-Ingram Basicity     *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* MATRIX INITIALIZATION ON FIRST SCAN OR SYSTEM MASTER RESET                                           *)
(* ---------------------------------------------------------------------------------------------------- *)
IF NOT bModel_Initialized OR bReset_Master THEN
    (* Matrix A (8x8): Discrete system dynamics transition (Ts = 10 ms fast electrical / 100 ms chemical) *)
    matA[1, 1] := 0.9450; r_MatrixA_1_1 := 0.9450;
    matA[1, 2] := 0.0080; r_MatrixA_1_2 := 0.0080;
    matA[1, 3] := 0.0080; r_MatrixA_1_3 := 0.0080;
    matA[1, 4] := 0.0001; r_MatrixA_1_4 := 0.0001;
    matA[1, 5] := 0.0000; r_MatrixA_1_5 := 0.0000;
    matA[1, 6] := 0.0000; r_MatrixA_1_6 := 0.0000;
    matA[1, 7] := 0.0015; r_MatrixA_1_7 := 0.0015;
    matA[1, 8] := 0.0005; r_MatrixA_1_8 := 0.0005;
    matA[2, 1] := 0.0080; r_MatrixA_2_1 := 0.0080;
    matA[2, 2] := 0.9450; r_MatrixA_2_2 := 0.9450;
    matA[2, 3] := 0.0080; r_MatrixA_2_3 := 0.0080;
    matA[2, 4] := 0.0001; r_MatrixA_2_4 := 0.0001;
    matA[2, 5] := 0.0000; r_MatrixA_2_5 := 0.0000;
    matA[2, 6] := 0.0000; r_MatrixA_2_6 := 0.0000;
    matA[2, 7] := 0.0015; r_MatrixA_2_7 := 0.0015;
    matA[2, 8] := 0.0005; r_MatrixA_2_8 := 0.0005;
    matA[3, 1] := 0.0080; r_MatrixA_3_1 := 0.0080;
    matA[3, 2] := 0.0080; r_MatrixA_3_2 := 0.0080;
    matA[3, 3] := 0.9450; r_MatrixA_3_3 := 0.9450;
    matA[3, 4] := 0.0001; r_MatrixA_3_4 := 0.0001;
    matA[3, 5] := 0.0000; r_MatrixA_3_5 := 0.0000;
    matA[3, 6] := 0.0000; r_MatrixA_3_6 := 0.0000;
    matA[3, 7] := 0.0015; r_MatrixA_3_7 := 0.0015;
    matA[3, 8] := 0.0005; r_MatrixA_3_8 := 0.0005;
    matA[4, 1] := 0.0240; r_MatrixA_4_1 := 0.0240;
    matA[4, 2] := 0.0240; r_MatrixA_4_2 := 0.0240;
    matA[4, 3] := 0.0240; r_MatrixA_4_3 := 0.0240;
    matA[4, 4] := 0.9985; r_MatrixA_4_4 := 0.9985;
    matA[4, 5] := 0.0005; r_MatrixA_4_5 := 0.0005;
    matA[4, 6] := 0.0000; r_MatrixA_4_6 := 0.0000;
    matA[4, 7] := 0.0010; r_MatrixA_4_7 := 0.0010;
    matA[4, 8] := -0.0080; r_MatrixA_4_8 := -0.0080;
    matA[5, 1] := 0.0000; r_MatrixA_5_1 := 0.0000;
    matA[5, 2] := 0.0000; r_MatrixA_5_2 := 0.0000;
    matA[5, 3] := 0.0000; r_MatrixA_5_3 := 0.0000;
    matA[5, 4] := 0.0025; r_MatrixA_5_4 := 0.0025;
    matA[5, 5] := 0.9850; r_MatrixA_5_5 := 0.9850;
    matA[5, 6] := 0.0000; r_MatrixA_5_6 := 0.0000;
    matA[5, 7] := 0.0120; r_MatrixA_5_7 := 0.0120;
    matA[5, 8] := -0.0015; r_MatrixA_5_8 := -0.0015;
    matA[6, 1] := 0.0000; r_MatrixA_6_1 := 0.0000;
    matA[6, 2] := 0.0000; r_MatrixA_6_2 := 0.0000;
    matA[6, 3] := 0.0000; r_MatrixA_6_3 := 0.0000;
    matA[6, 4] := -0.0005; r_MatrixA_6_4 := -0.0005;
    matA[6, 5] := 0.0001; r_MatrixA_6_5 := 0.0001;
    matA[6, 6] := 0.9920; r_MatrixA_6_6 := 0.9920;
    matA[6, 7] := 0.0050; r_MatrixA_6_7 := 0.0050;
    matA[6, 8] := -0.0035; r_MatrixA_6_8 := -0.0035;
    matA[7, 1] := 0.0000; r_MatrixA_7_1 := 0.0000;
    matA[7, 2] := 0.0000; r_MatrixA_7_2 := 0.0000;
    matA[7, 3] := 0.0000; r_MatrixA_7_3 := 0.0000;
    matA[7, 4] := 0.0002; r_MatrixA_7_4 := 0.0002;
    matA[7, 5] := 0.0015; r_MatrixA_7_5 := 0.0015;
    matA[7, 6] := 0.0000; r_MatrixA_7_6 := 0.0000;
    matA[7, 7] := 0.9950; r_MatrixA_7_7 := 0.9950;
    matA[7, 8] := -0.0008; r_MatrixA_7_8 := -0.0008;
    matA[8, 1] := 0.0000; r_MatrixA_8_1 := 0.0000;
    matA[8, 2] := 0.0000; r_MatrixA_8_2 := 0.0000;
    matA[8, 3] := 0.0000; r_MatrixA_8_3 := 0.0000;
    matA[8, 4] := 0.0010; r_MatrixA_8_4 := 0.0010;
    matA[8, 5] := 0.0000; r_MatrixA_8_5 := 0.0000;
    matA[8, 6] := 0.0000; r_MatrixA_8_6 := 0.0000;
    matA[8, 7] := 0.0000; r_MatrixA_8_7 := 0.0000;
    matA[8, 8] := 0.9200; r_MatrixA_8_8 := 0.9200;

    (* Matrix B (8x3): Control actuation input gain [mm/s mast vertical velocities] *)
    matB[1, 1] := 0.0385; r_MatrixB_1_1 := 0.0385;
    matB[1, 2] := 0.0015; r_MatrixB_1_2 := 0.0015;
    matB[1, 3] := 0.0015; r_MatrixB_1_3 := 0.0015;
    matB[2, 1] := 0.0015; r_MatrixB_2_1 := 0.0015;
    matB[2, 2] := 0.0385; r_MatrixB_2_2 := 0.0385;
    matB[2, 3] := 0.0015; r_MatrixB_2_3 := 0.0015;
    matB[3, 1] := 0.0015; r_MatrixB_3_1 := 0.0015;
    matB[3, 2] := 0.0015; r_MatrixB_3_2 := 0.0015;
    matB[3, 3] := 0.0385; r_MatrixB_3_3 := 0.0385;
    matB[4, 1] := 0.0008; r_MatrixB_4_1 := 0.0008;
    matB[4, 2] := 0.0008; r_MatrixB_4_2 := 0.0008;
    matB[4, 3] := 0.0008; r_MatrixB_4_3 := 0.0008;
    matB[5, 1] := 0.0000; r_MatrixB_5_1 := 0.0000;
    matB[5, 2] := 0.0000; r_MatrixB_5_2 := 0.0000;
    matB[5, 3] := 0.0000; r_MatrixB_5_3 := 0.0000;
    matB[6, 1] := 0.0000; r_MatrixB_6_1 := 0.0000;
    matB[6, 2] := 0.0000; r_MatrixB_6_2 := 0.0000;
    matB[6, 3] := 0.0000; r_MatrixB_6_3 := 0.0000;
    matB[7, 1] := 0.0000; r_MatrixB_7_1 := 0.0000;
    matB[7, 2] := 0.0000; r_MatrixB_7_2 := 0.0000;
    matB[7, 3] := 0.0000; r_MatrixB_7_3 := 0.0000;
    matB[8, 1] := 0.0000; r_MatrixB_8_1 := 0.0000;
    matB[8, 2] := 0.0000; r_MatrixB_8_2 := 0.0000;
    matB[8, 3] := 0.0000; r_MatrixB_8_3 := 0.0000;

    (* Matrix E (8x4): Process disturbance coupling *)
    matE[1, 1] := 0.0250; r_MatrixE_1_1 := 0.0250;
    matE[1, 2] := -0.0012; r_MatrixE_1_2 := -0.0012;
    matE[1, 3] := 0.0045; r_MatrixE_1_3 := 0.0045;
    matE[1, 4] := 0.0000; r_MatrixE_1_4 := 0.0000;
    matE[2, 1] := 0.0250; r_MatrixE_2_1 := 0.0250;
    matE[2, 2] := -0.0012; r_MatrixE_2_2 := -0.0012;
    matE[2, 3] := 0.0045; r_MatrixE_2_3 := 0.0045;
    matE[2, 4] := 0.0000; r_MatrixE_2_4 := 0.0000;
    matE[3, 1] := 0.0250; r_MatrixE_3_1 := 0.0250;
    matE[3, 2] := -0.0012; r_MatrixE_3_2 := -0.0012;
    matE[3, 3] := 0.0045; r_MatrixE_3_3 := 0.0045;
    matE[3, 4] := 0.0000; r_MatrixE_3_4 := 0.0000;
    matE[4, 1] := 0.0550; r_MatrixE_4_1 := 0.0550;
    matE[4, 2] := -0.0150; r_MatrixE_4_2 := -0.0150;
    matE[4, 3] := -0.0080; r_MatrixE_4_3 := -0.0080;
    matE[4, 4] := 0.0220; r_MatrixE_4_4 := 0.0220;
    matE[5, 1] := 0.0000; r_MatrixE_5_1 := 0.0000;
    matE[5, 2] := 0.0005; r_MatrixE_5_2 := 0.0005;
    matE[5, 3] := 0.0010; r_MatrixE_5_3 := 0.0010;
    matE[5, 4] := -0.8500; r_MatrixE_5_4 := -0.8500;
    matE[6, 1] := 0.0000; r_MatrixE_6_1 := 0.0000;
    matE[6, 2] := -0.0025; r_MatrixE_6_2 := -0.0025;
    matE[6, 3] := -0.0015; r_MatrixE_6_3 := -0.0015;
    matE[6, 4] := -0.0040; r_MatrixE_6_4 := -0.0040;
    matE[7, 1] := 0.0000; r_MatrixE_7_1 := 0.0000;
    matE[7, 2] := 0.0008; r_MatrixE_7_2 := 0.0008;
    matE[7, 3] := 0.0020; r_MatrixE_7_3 := 0.0020;
    matE[7, 4] := -0.0850; r_MatrixE_7_4 := -0.0850;
    matE[8, 1] := 0.0000; r_MatrixE_8_1 := 0.0000;
    matE[8, 2] := 0.2850; r_MatrixE_8_2 := 0.2850;
    matE[8, 3] := 0.0000; r_MatrixE_8_3 := 0.0000;
    matE[8, 4] := 0.0000; r_MatrixE_8_4 := 0.0000;

    (* Matrix C (8x8): Output state observation coupling *)
    matC[1, 1] := 1.0000; r_MatrixC_1_1 := 1.0000;
    matC[1, 2] := 0.0000; r_MatrixC_1_2 := 0.0000;
    matC[1, 3] := 0.0000; r_MatrixC_1_3 := 0.0000;
    matC[1, 4] := 0.0000; r_MatrixC_1_4 := 0.0000;
    matC[1, 5] := 0.0000; r_MatrixC_1_5 := 0.0000;
    matC[1, 6] := 0.0000; r_MatrixC_1_6 := 0.0000;
    matC[1, 7] := 0.0000; r_MatrixC_1_7 := 0.0000;
    matC[1, 8] := 0.0000; r_MatrixC_1_8 := 0.0000;
    matC[2, 1] := 0.0000; r_MatrixC_2_1 := 0.0000;
    matC[2, 2] := 1.0000; r_MatrixC_2_2 := 1.0000;
    matC[2, 3] := 0.0000; r_MatrixC_2_3 := 0.0000;
    matC[2, 4] := 0.0000; r_MatrixC_2_4 := 0.0000;
    matC[2, 5] := 0.0000; r_MatrixC_2_5 := 0.0000;
    matC[2, 6] := 0.0000; r_MatrixC_2_6 := 0.0000;
    matC[2, 7] := 0.0000; r_MatrixC_2_7 := 0.0000;
    matC[2, 8] := 0.0000; r_MatrixC_2_8 := 0.0000;
    matC[3, 1] := 0.0000; r_MatrixC_3_1 := 0.0000;
    matC[3, 2] := 0.0000; r_MatrixC_3_2 := 0.0000;
    matC[3, 3] := 1.0000; r_MatrixC_3_3 := 1.0000;
    matC[3, 4] := 0.0000; r_MatrixC_3_4 := 0.0000;
    matC[3, 5] := 0.0000; r_MatrixC_3_5 := 0.0000;
    matC[3, 6] := 0.0000; r_MatrixC_3_6 := 0.0000;
    matC[3, 7] := 0.0000; r_MatrixC_3_7 := 0.0000;
    matC[3, 8] := 0.0000; r_MatrixC_3_8 := 0.0000;
    matC[4, 1] := 0.0000; r_MatrixC_4_1 := 0.0000;
    matC[4, 2] := 0.0000; r_MatrixC_4_2 := 0.0000;
    matC[4, 3] := 0.0000; r_MatrixC_4_3 := 0.0000;
    matC[4, 4] := 1.0000; r_MatrixC_4_4 := 1.0000;
    matC[4, 5] := 0.0000; r_MatrixC_4_5 := 0.0000;
    matC[4, 6] := 0.0000; r_MatrixC_4_6 := 0.0000;
    matC[4, 7] := 0.0000; r_MatrixC_4_7 := 0.0000;
    matC[4, 8] := 0.0000; r_MatrixC_4_8 := 0.0000;
    matC[5, 1] := 0.0000; r_MatrixC_5_1 := 0.0000;
    matC[5, 2] := 0.0000; r_MatrixC_5_2 := 0.0000;
    matC[5, 3] := 0.0000; r_MatrixC_5_3 := 0.0000;
    matC[5, 4] := 0.0000; r_MatrixC_5_4 := 0.0000;
    matC[5, 5] := 1.0000; r_MatrixC_5_5 := 1.0000;
    matC[5, 6] := 0.0000; r_MatrixC_5_6 := 0.0000;
    matC[5, 7] := 0.0000; r_MatrixC_5_7 := 0.0000;
    matC[5, 8] := 0.0000; r_MatrixC_5_8 := 0.0000;
    matC[6, 1] := 0.0000; r_MatrixC_6_1 := 0.0000;
    matC[6, 2] := 0.0000; r_MatrixC_6_2 := 0.0000;
    matC[6, 3] := 0.0000; r_MatrixC_6_3 := 0.0000;
    matC[6, 4] := 0.0000; r_MatrixC_6_4 := 0.0000;
    matC[6, 5] := 0.0000; r_MatrixC_6_5 := 0.0000;
    matC[6, 6] := 1.0000; r_MatrixC_6_6 := 1.0000;
    matC[6, 7] := 0.0000; r_MatrixC_6_7 := 0.0000;
    matC[6, 8] := 0.0000; r_MatrixC_6_8 := 0.0000;
    matC[7, 1] := 0.0000; r_MatrixC_7_1 := 0.0000;
    matC[7, 2] := 0.0000; r_MatrixC_7_2 := 0.0000;
    matC[7, 3] := 0.0000; r_MatrixC_7_3 := 0.0000;
    matC[7, 4] := 0.0000; r_MatrixC_7_4 := 0.0000;
    matC[7, 5] := 0.0000; r_MatrixC_7_5 := 0.0000;
    matC[7, 6] := 0.0000; r_MatrixC_7_6 := 0.0000;
    matC[7, 7] := 1.0000; r_MatrixC_7_7 := 1.0000;
    matC[7, 8] := 0.0000; r_MatrixC_7_8 := 0.0000;
    matC[8, 1] := 0.0000; r_MatrixC_8_1 := 0.0000;
    matC[8, 2] := 0.0000; r_MatrixC_8_2 := 0.0000;
    matC[8, 3] := 0.0000; r_MatrixC_8_3 := 0.0000;
    matC[8, 4] := 0.0000; r_MatrixC_8_4 := 0.0000;
    matC[8, 5] := 0.0000; r_MatrixC_8_5 := 0.0000;
    matC[8, 6] := 0.0000; r_MatrixC_8_6 := 0.0000;
    matC[8, 7] := 0.0000; r_MatrixC_8_7 := 0.0000;
    matC[8, 8] := 1.0000; r_MatrixC_8_8 := 1.0000;

    (* Matrix D (8x3): Direct feedthrough (null) *)
    matD[1, 1] := 0.0000; r_MatrixD_1_1 := 0.0000;
    matD[1, 2] := 0.0000; r_MatrixD_1_2 := 0.0000;
    matD[1, 3] := 0.0000; r_MatrixD_1_3 := 0.0000;
    matD[2, 1] := 0.0000; r_MatrixD_2_1 := 0.0000;
    matD[2, 2] := 0.0000; r_MatrixD_2_2 := 0.0000;
    matD[2, 3] := 0.0000; r_MatrixD_2_3 := 0.0000;
    matD[3, 1] := 0.0000; r_MatrixD_3_1 := 0.0000;
    matD[3, 2] := 0.0000; r_MatrixD_3_2 := 0.0000;
    matD[3, 3] := 0.0000; r_MatrixD_3_3 := 0.0000;
    matD[4, 1] := 0.0000; r_MatrixD_4_1 := 0.0000;
    matD[4, 2] := 0.0000; r_MatrixD_4_2 := 0.0000;
    matD[4, 3] := 0.0000; r_MatrixD_4_3 := 0.0000;
    matD[5, 1] := 0.0000; r_MatrixD_5_1 := 0.0000;
    matD[5, 2] := 0.0000; r_MatrixD_5_2 := 0.0000;
    matD[5, 3] := 0.0000; r_MatrixD_5_3 := 0.0000;
    matD[6, 1] := 0.0000; r_MatrixD_6_1 := 0.0000;
    matD[6, 2] := 0.0000; r_MatrixD_6_2 := 0.0000;
    matD[6, 3] := 0.0000; r_MatrixD_6_3 := 0.0000;
    matD[7, 1] := 0.0000; r_MatrixD_7_1 := 0.0000;
    matD[7, 2] := 0.0000; r_MatrixD_7_2 := 0.0000;
    matD[7, 3] := 0.0000; r_MatrixD_7_3 := 0.0000;
    matD[8, 1] := 0.0000; r_MatrixD_8_1 := 0.0000;
    matD[8, 2] := 0.0000; r_MatrixD_8_2 := 0.0000;
    matD[8, 3] := 0.0000; r_MatrixD_8_3 := 0.0000;

    (* Matrix L (8x8): Steady-state Kalman filter observer innovation gain *)
    matL[1, 1] := 0.2850; r_MatrixL_1_1 := 0.2850;
    matL[1, 2] := 0.0120; r_MatrixL_1_2 := 0.0120;
    matL[1, 3] := 0.0120; r_MatrixL_1_3 := 0.0120;
    matL[1, 4] := 0.0000; r_MatrixL_1_4 := 0.0000;
    matL[1, 5] := 0.0000; r_MatrixL_1_5 := 0.0000;
    matL[1, 6] := 0.0000; r_MatrixL_1_6 := 0.0000;
    matL[1, 7] := 0.0000; r_MatrixL_1_7 := 0.0000;
    matL[1, 8] := 0.0000; r_MatrixL_1_8 := 0.0000;
    matL[2, 1] := 0.0120; r_MatrixL_2_1 := 0.0120;
    matL[2, 2] := 0.2850; r_MatrixL_2_2 := 0.2850;
    matL[2, 3] := 0.0120; r_MatrixL_2_3 := 0.0120;
    matL[2, 4] := 0.0000; r_MatrixL_2_4 := 0.0000;
    matL[2, 5] := 0.0000; r_MatrixL_2_5 := 0.0000;
    matL[2, 6] := 0.0000; r_MatrixL_2_6 := 0.0000;
    matL[2, 7] := 0.0000; r_MatrixL_2_7 := 0.0000;
    matL[2, 8] := 0.0000; r_MatrixL_2_8 := 0.0000;
    matL[3, 1] := 0.0120; r_MatrixL_3_1 := 0.0120;
    matL[3, 2] := 0.0120; r_MatrixL_3_2 := 0.0120;
    matL[3, 3] := 0.2850; r_MatrixL_3_3 := 0.2850;
    matL[3, 4] := 0.0000; r_MatrixL_3_4 := 0.0000;
    matL[3, 5] := 0.0000; r_MatrixL_3_5 := 0.0000;
    matL[3, 6] := 0.0000; r_MatrixL_3_6 := 0.0000;
    matL[3, 7] := 0.0000; r_MatrixL_3_7 := 0.0000;
    matL[3, 8] := 0.0000; r_MatrixL_3_8 := 0.0000;
    matL[4, 1] := 0.0050; r_MatrixL_4_1 := 0.0050;
    matL[4, 2] := 0.0050; r_MatrixL_4_2 := 0.0050;
    matL[4, 3] := 0.0050; r_MatrixL_4_3 := 0.0050;
    matL[4, 4] := 0.3500; r_MatrixL_4_4 := 0.3500;
    matL[4, 5] := 0.0000; r_MatrixL_4_5 := 0.0000;
    matL[4, 6] := 0.0000; r_MatrixL_4_6 := 0.0000;
    matL[4, 7] := 0.0000; r_MatrixL_4_7 := 0.0000;
    matL[4, 8] := 0.0000; r_MatrixL_4_8 := 0.0000;
    matL[5, 1] := 0.0000; r_MatrixL_5_1 := 0.0000;
    matL[5, 2] := 0.0000; r_MatrixL_5_2 := 0.0000;
    matL[5, 3] := 0.0000; r_MatrixL_5_3 := 0.0000;
    matL[5, 4] := 0.0000; r_MatrixL_5_4 := 0.0000;
    matL[5, 5] := 0.4200; r_MatrixL_5_5 := 0.4200;
    matL[5, 6] := 0.0000; r_MatrixL_5_6 := 0.0000;
    matL[5, 7] := 0.0020; r_MatrixL_5_7 := 0.0020;
    matL[5, 8] := 0.0000; r_MatrixL_5_8 := 0.0000;
    matL[6, 1] := 0.0000; r_MatrixL_6_1 := 0.0000;
    matL[6, 2] := 0.0000; r_MatrixL_6_2 := 0.0000;
    matL[6, 3] := 0.0000; r_MatrixL_6_3 := 0.0000;
    matL[6, 4] := 0.0000; r_MatrixL_6_4 := 0.0000;
    matL[6, 5] := 0.0000; r_MatrixL_6_5 := 0.0000;
    matL[6, 6] := 0.3800; r_MatrixL_6_6 := 0.3800;
    matL[6, 7] := 0.0010; r_MatrixL_6_7 := 0.0010;
    matL[6, 8] := 0.0000; r_MatrixL_6_8 := 0.0000;
    matL[7, 1] := 0.0000; r_MatrixL_7_1 := 0.0000;
    matL[7, 2] := 0.0000; r_MatrixL_7_2 := 0.0000;
    matL[7, 3] := 0.0000; r_MatrixL_7_3 := 0.0000;
    matL[7, 4] := 0.0000; r_MatrixL_7_4 := 0.0000;
    matL[7, 5] := 0.0010; r_MatrixL_7_5 := 0.0010;
    matL[7, 6] := 0.0000; r_MatrixL_7_6 := 0.0000;
    matL[7, 7] := 0.3200; r_MatrixL_7_7 := 0.3200;
    matL[7, 8] := 0.0000; r_MatrixL_7_8 := 0.0000;
    matL[8, 1] := 0.0000; r_MatrixL_8_1 := 0.0000;
    matL[8, 2] := 0.0000; r_MatrixL_8_2 := 0.0000;
    matL[8, 3] := 0.0000; r_MatrixL_8_3 := 0.0000;
    matL[8, 4] := 0.0000; r_MatrixL_8_4 := 0.0000;
    matL[8, 5] := 0.0000; r_MatrixL_8_5 := 0.0000;
    matL[8, 6] := 0.0000; r_MatrixL_8_6 := 0.0000;
    matL[8, 7] := 0.0000; r_MatrixL_8_7 := 0.0000;
    matL[8, 8] := 0.4500; r_MatrixL_8_8 := 0.4500;

    (* MPC Diagonal Quadratic Weights (Q, R, S, P) *)
    matQ_Diag[1] := 1.50; r_DiagQ_StateCost_1 := 1.50;
    matP_Diag[1] := 3.00; r_DiagP_TerminalCost_1 := 3.00;
    matQ_Diag[2] := 1.50; r_DiagQ_StateCost_2 := 1.50;
    matP_Diag[2] := 3.00; r_DiagP_TerminalCost_2 := 3.00;
    matQ_Diag[3] := 1.50; r_DiagQ_StateCost_3 := 1.50;
    matP_Diag[3] := 3.00; r_DiagP_TerminalCost_3 := 3.00;
    matQ_Diag[4] := 0.85; r_DiagQ_StateCost_4 := 0.85;
    matP_Diag[4] := 1.80; r_DiagP_TerminalCost_4 := 1.80;
    matQ_Diag[5] := 0.65; r_DiagQ_StateCost_5 := 0.65;
    matP_Diag[5] := 1.20; r_DiagP_TerminalCost_5 := 1.20;
    matQ_Diag[6] := 2.50; r_DiagQ_StateCost_6 := 2.50;
    matP_Diag[6] := 5.00; r_DiagP_TerminalCost_6 := 5.00;
    matQ_Diag[7] := 0.40; r_DiagQ_StateCost_7 := 0.40;
    matP_Diag[7] := 0.80; r_DiagP_TerminalCost_7 := 0.80;
    matQ_Diag[8] := 0.20; r_DiagQ_StateCost_8 := 0.20;
    matP_Diag[8] := 0.40; r_DiagP_TerminalCost_8 := 0.40;
    matR_Diag[1] := 0.08; r_DiagR_ActuatorCost_1 := 0.08;
    matS_Diag[1] := 0.15; r_DiagS_SlewCost_1 := 0.15;
    matR_Diag[2] := 0.08; r_DiagR_ActuatorCost_2 := 0.08;
    matS_Diag[2] := 0.15; r_DiagS_SlewCost_2 := 0.15;
    matR_Diag[3] := 0.08; r_DiagR_ActuatorCost_3 := 0.08;
    matS_Diag[3] := 0.15; r_DiagS_SlewCost_3 := 0.15;

    (* Initial state values *)
    aState_x[1] := 3.25;
    aState_x_est[1] := 3.25;
    r_State_x_est_1 := 3.25;
    r_State_x_pred_1 := 3.25;
    aState_x[2] := 3.25;
    aState_x_est[2] := 3.25;
    r_State_x_est_2 := 3.25;
    r_State_x_pred_2 := 3.25;
    aState_x[3] := 3.25;
    aState_x_est[3] := 3.25;
    r_State_x_est_3 := 3.25;
    r_State_x_pred_3 := 3.25;
    aState_x[4] := 1585.0;
    aState_x_est[4] := 1585.0;
    r_State_x_est_4 := 1585.0;
    r_State_x_pred_4 := 1585.0;
    aState_x[5] := 25.0;
    aState_x_est[5] := 25.0;
    r_State_x_est_5 := 25.0;
    r_State_x_pred_5 := 25.0;
    aState_x[6] := 0.018;
    aState_x_est[6] := 0.018;
    r_State_x_est_6 := 0.018;
    r_State_x_pred_6 := 0.018;
    aState_x[7] := 1.2;
    aState_x_est[7] := 1.2;
    r_State_x_est_7 := 1.2;
    r_State_x_pred_7 := 1.2;
    aState_x[8] := 65.0;
    aState_x_est[8] := 65.0;
    r_State_x_est_8 := 65.0;
    r_State_x_pred_8 := 65.0;
    bModel_Initialized := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SYNTHETIC SLAG MASS BALANCE, DYNAMIC OPTICAL BASICITY & SULFIDE CAPACITY                             *)
(* ---------------------------------------------------------------------------------------------------- *)
rSteel_Mass_t := rLadle_Gross_Weight_t - rLadle_Tare_Weight_t;
IF rSteel_Mass_t < 120.0 THEN
    rSteel_Mass_t := 180.0; (* Default to 180 metric tons *)
END_IF;
rSteel_Mass_kg := rSteel_Mass_t * 1000.0;

rSlag_Total_Mass_kg := 1800.0 + rBatch_Added_CaO_kg + rBatch_Added_SiO2_kg + rBatch_Added_Al2O3_kg + rBatch_Added_MgO_kg + rBatch_Added_CaF2_kg;
IF rSlag_Total_Mass_kg < 500.0 THEN rSlag_Total_Mass_kg := 2500.0; END_IF;

rSlag_Pct_CaO   := ((1000.0 + rBatch_Added_CaO_kg)   / rSlag_Total_Mass_kg) * 100.0;
rSlag_Pct_SiO2  := (( 350.0 + rBatch_Added_SiO2_kg)  / rSlag_Total_Mass_kg) * 100.0;
rSlag_Pct_Al2O3 := (( 250.0 + rBatch_Added_Al2O3_kg) / rSlag_Total_Mass_kg) * 100.0;
rSlag_Pct_MgO   := (( 150.0 + rBatch_Added_MgO_kg)   / rSlag_Total_Mass_kg) * 100.0;
rSlag_Pct_CaF2  := ((  50.0 + rBatch_Added_CaF2_kg)  / rSlag_Total_Mass_kg) * 100.0;
rSlag_Pct_FeO_MnO := r_State_x_est_7;

IF rSlag_Pct_SiO2 > 1.0 THEN
    rDynamic_Basicity_B2 := rSlag_Pct_CaO / rSlag_Pct_SiO2;
    rDynamic_Basicity_B3 := (rSlag_Pct_CaO + rSlag_Pct_MgO) / rSlag_Pct_SiO2;
ELSE
    rDynamic_Basicity_B2 := 3.2;
    rDynamic_Basicity_B3 := 3.8;
END_IF;

(* Optical Basicity Lambda (Duffy-Ingram Method) *)
rTempCalc1 := (rSlag_Pct_CaO / 56.08) * 1.0;
rTempCalc2 := (rSlag_Pct_SiO2 / 60.08) * 2.0;
rTempCalc3 := (rSlag_Pct_Al2O3 / 101.96) * 3.0;
rTempCalc4 := (rSlag_Pct_MgO / 40.30) * 1.0;
rTempCalc5 := (rSlag_Pct_CaF2 / 78.08) * 1.0;
rTempCalc6 := (rSlag_Pct_FeO_MnO / 71.84) * 1.0;
rTempDiff1 := rTempCalc1 + rTempCalc2 + rTempCalc3 + rTempCalc4 + rTempCalc5 + rTempCalc6;
IF rTempDiff1 > 0.01 THEN
    rOptical_Basicity_Lambda := ((rTempCalc1 * 1.00) + (rTempCalc2 * 0.48) + (rTempCalc3 * 0.60) + (rTempCalc4 * 0.78) + (rTempCalc5 * 1.20) + (rTempCalc6 * 1.00)) / rTempDiff1;
ELSE
    rOptical_Basicity_Lambda := 0.75;
END_IF;

(* Slag Sulfide Capacity log10(Cs) [Sosinsky-Sommerville / Young's Model] *)
rTempCalc1 := r_State_x_est_4 + 273.15; (* Absolute temperature in Kelvin *)
rTempCalc2 := ((22690.0 - (54640.0 * rOptical_Basicity_Lambda)) / rTempCalc1) + (43.6 * rOptical_Basicity_Lambda) - 25.2;
rTempCalc3 := 2.302585 * rTempCalc2;
IF rTempCalc3 > -20.0 AND rTempCalc3 < 5.0 THEN
    rSlag_Sulfide_Capacity_Cs := 1.0 + rTempCalc3 + (0.5 * rTempCalc3 * rTempCalc3) + (0.166667 * rTempCalc3 * rTempCalc3 * rTempCalc3);
    IF rSlag_Sulfide_Capacity_Cs < 0.0001 THEN rSlag_Sulfide_Capacity_Cs := 0.0001; END_IF;
ELSE
    rSlag_Sulfide_Capacity_Cs := 0.0085;
END_IF;

(* Thermodynamic Equilibrium Sulfur Partition Ratio Ls = (%S) / [%S] *)
rTempCalc4 := (-935.0 / rTempCalc1) + 1.375;
rTempCalc5 := 1.0 + (2.302585 * rTempCalc4) + (0.5 * 2.302585 * 2.302585 * rTempCalc4 * rTempCalc4); (* K_S *)
IF r_State_x_est_5 > 0.5 THEN
    rSlag_Sulfur_Partition_Ls := (rSlag_Sulfide_Capacity_Cs * rTempCalc5 * 10000.0) / r_State_x_est_5;
    IF rSlag_Sulfur_Partition_Ls > 450.0 THEN rSlag_Sulfur_Partition_Ls := 450.0; END_IF;
ELSE
    rSlag_Sulfur_Partition_Ls := 450.0;
END_IF;

(* Dissolved Aluminum - Oxygen Chemical Equilibrium *)
rEquilibrium_Constant_K_Al_O := (-64000.0 / rTempCalc1) + 20.57;

(* ---------------------------------------------------------------------------------------------------- *)
(* SZEKELY / TURKDOGAN BOTTOM ARGON PLUME TURBULENT STIRRING & HOMOGENIZATION MODEL                     *)
(* ---------------------------------------------------------------------------------------------------- *)
rArgon_Total_Flow_Nm3h := rPorousPlug1_Argon_Flow_Nm3h + rPorousPlug2_Argon_Flow_Nm3h;
IF rSteel_Mass_t > 50.0 THEN
    rStirring_Energy_W_t := (371.0 * (rArgon_Total_Flow_Nm3h / 60.0) * rTempCalc1 * 1.1537) / (rSteel_Mass_t * 1000.0);
ELSE
    rStirring_Energy_W_t := 45.0;
END_IF;

IF rStirring_Energy_W_t > 1.0 THEN
    rTempCalc1 := rStirring_Energy_W_t;
    rTempCalc2 := 1.0 / (rTempCalc1 * 0.4 + 1.0);
    rBath_Homogenization_Time_s := 800.0 * rTempCalc2 * 0.98;
    IF rBath_Homogenization_Time_s < 45.0 THEN rBath_Homogenization_Time_s := 45.0; END_IF;
    IF rBath_Homogenization_Time_s > 350.0 THEN rBath_Homogenization_Time_s := 350.0; END_IF;
ELSE
    rBath_Homogenization_Time_s := 400.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SYNTHETIC SLAG FOAMING KINETICS & ARC SUBMERSION SHIELDING                                           *)
(* ---------------------------------------------------------------------------------------------------- *)
rSlag_Foaming_Index_s := 1.25 + (0.05 * rDynamic_Basicity_B2) - (0.02 * r_State_x_est_7);
IF rSlag_Foaming_Index_s < 0.5 THEN rSlag_Foaming_Index_s := 0.5; END_IF;

rSlag_Estimated_Thickness_mm := rSlag_Thickness_Initial_mm + (rSlag_Foaming_Index_s * rArgon_Total_Flow_Nm3h * 1.8);
IF rSlag_Estimated_Thickness_mm > 450.0 THEN rSlag_Estimated_Thickness_mm := 450.0; END_IF;

rTempCalc1 := (rPhaseA_Arc_Length_mm + rPhaseB_Arc_Length_mm + rPhaseC_Arc_Length_mm) / 3.0;
IF rTempCalc1 > 5.0 THEN
    rSlag_Arc_Shielding_Ratio := rSlag_Estimated_Thickness_mm / rTempCalc1;
    IF rSlag_Arc_Shielding_Ratio > 1.0 THEN rSlag_Arc_Shielding_Ratio := 1.0; END_IF;
    IF rSlag_Arc_Shielding_Ratio < 0.1 THEN rSlag_Arc_Shielding_Ratio := 0.1; END_IF;
ELSE
    rSlag_Arc_Shielding_Ratio := 1.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* VOTED MEASUREMENT VECTOR FORMULATION                                                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
r_Output_y_meas_1 := rPhaseA_Impedance_Actual_mOhm; aOutput_y[1] := r_Output_y_meas_1;
r_Output_y_meas_2 := rPhaseB_Impedance_Actual_mOhm; aOutput_y[2] := r_Output_y_meas_2;
r_Output_y_meas_3 := rPhaseC_Impedance_Actual_mOhm; aOutput_y[3] := r_Output_y_meas_3;
IF bBath_Dip_Valid THEN
    r_Output_y_meas_4 := rBath_Dip_Temp_degC;
ELSE
    r_Output_y_meas_4 := r_State_x_est_4;
END_IF;
aOutput_y[4] := r_Output_y_meas_4;
IF rCelox_Oxygen_Activity_ppm > 0.1 THEN
    r_Output_y_meas_5 := rCelox_Oxygen_Activity_ppm;
ELSE
    r_Output_y_meas_5 := r_State_x_est_5;
END_IF;
aOutput_y[5] := r_Output_y_meas_5;
IF rOES_S_Pct > 0.0001 THEN
    r_Output_y_meas_6 := rOES_S_Pct;
ELSE
    r_Output_y_meas_6 := r_State_x_est_6;
END_IF;
aOutput_y[6] := r_Output_y_meas_6;
r_Output_y_meas_7 := r_State_x_est_7; aOutput_y[7] := r_Output_y_meas_7;
r_Output_y_meas_8 := rStirring_Energy_W_t; aOutput_y[8] := r_Output_y_meas_8;

r_Input_u_cmd_1 := rMast1_Velocity_Cmd_mms; aControl_u[1] := r_Input_u_cmd_1;
r_Input_u_cmd_2 := rMast2_Velocity_Cmd_mms; aControl_u[2] := r_Input_u_cmd_2;
r_Input_u_cmd_3 := rMast3_Velocity_Cmd_mms; aControl_u[3] := r_Input_u_cmd_3;

aDisturbance_d[1] := INT_TO_REAL(nTransformer_Tap_Actual - 12) * 8.5;
aDisturbance_d[2] := rArgon_Total_Flow_Nm3h;
aDisturbance_d[3] := rSlag_Estimated_Thickness_mm - 120.0;
aDisturbance_d[4] := rCelox_Soluble_Al_Pct;

(* ---------------------------------------------------------------------------------------------------- *)
(* UNROLLED STATE PREDICTION (x_pred = A*x_est + B*u + E*d)                                             *)
(* ---------------------------------------------------------------------------------------------------- *)
r_State_x_pred_1 := ((r_MatrixA_1_1 * r_State_x_est_1) + (r_MatrixA_1_2 * r_State_x_est_2) + (r_MatrixA_1_3 * r_State_x_est_3) + (r_MatrixA_1_4 * r_State_x_est_4) + (r_MatrixA_1_5 * r_State_x_est_5) + (r_MatrixA_1_6 * r_State_x_est_6) + (r_MatrixA_1_7 * r_State_x_est_7) + (r_MatrixA_1_8 * r_State_x_est_8)) + ((r_MatrixB_1_1 * r_Input_u_cmd_1) + (r_MatrixB_1_2 * r_Input_u_cmd_2) + (r_MatrixB_1_3 * r_Input_u_cmd_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aState_x_next[1] := r_State_x_pred_1;
r_State_x_pred_2 := ((r_MatrixA_2_1 * r_State_x_est_1) + (r_MatrixA_2_2 * r_State_x_est_2) + (r_MatrixA_2_3 * r_State_x_est_3) + (r_MatrixA_2_4 * r_State_x_est_4) + (r_MatrixA_2_5 * r_State_x_est_5) + (r_MatrixA_2_6 * r_State_x_est_6) + (r_MatrixA_2_7 * r_State_x_est_7) + (r_MatrixA_2_8 * r_State_x_est_8)) + ((r_MatrixB_2_1 * r_Input_u_cmd_1) + (r_MatrixB_2_2 * r_Input_u_cmd_2) + (r_MatrixB_2_3 * r_Input_u_cmd_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aState_x_next[2] := r_State_x_pred_2;
r_State_x_pred_3 := ((r_MatrixA_3_1 * r_State_x_est_1) + (r_MatrixA_3_2 * r_State_x_est_2) + (r_MatrixA_3_3 * r_State_x_est_3) + (r_MatrixA_3_4 * r_State_x_est_4) + (r_MatrixA_3_5 * r_State_x_est_5) + (r_MatrixA_3_6 * r_State_x_est_6) + (r_MatrixA_3_7 * r_State_x_est_7) + (r_MatrixA_3_8 * r_State_x_est_8)) + ((r_MatrixB_3_1 * r_Input_u_cmd_1) + (r_MatrixB_3_2 * r_Input_u_cmd_2) + (r_MatrixB_3_3 * r_Input_u_cmd_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aState_x_next[3] := r_State_x_pred_3;
r_State_x_pred_4 := ((r_MatrixA_4_1 * r_State_x_est_1) + (r_MatrixA_4_2 * r_State_x_est_2) + (r_MatrixA_4_3 * r_State_x_est_3) + (r_MatrixA_4_4 * r_State_x_est_4) + (r_MatrixA_4_5 * r_State_x_est_5) + (r_MatrixA_4_6 * r_State_x_est_6) + (r_MatrixA_4_7 * r_State_x_est_7) + (r_MatrixA_4_8 * r_State_x_est_8)) + ((r_MatrixB_4_1 * r_Input_u_cmd_1) + (r_MatrixB_4_2 * r_Input_u_cmd_2) + (r_MatrixB_4_3 * r_Input_u_cmd_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aState_x_next[4] := r_State_x_pred_4;
r_State_x_pred_5 := ((r_MatrixA_5_1 * r_State_x_est_1) + (r_MatrixA_5_2 * r_State_x_est_2) + (r_MatrixA_5_3 * r_State_x_est_3) + (r_MatrixA_5_4 * r_State_x_est_4) + (r_MatrixA_5_5 * r_State_x_est_5) + (r_MatrixA_5_6 * r_State_x_est_6) + (r_MatrixA_5_7 * r_State_x_est_7) + (r_MatrixA_5_8 * r_State_x_est_8)) + ((r_MatrixB_5_1 * r_Input_u_cmd_1) + (r_MatrixB_5_2 * r_Input_u_cmd_2) + (r_MatrixB_5_3 * r_Input_u_cmd_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aState_x_next[5] := r_State_x_pred_5;
r_State_x_pred_6 := ((r_MatrixA_6_1 * r_State_x_est_1) + (r_MatrixA_6_2 * r_State_x_est_2) + (r_MatrixA_6_3 * r_State_x_est_3) + (r_MatrixA_6_4 * r_State_x_est_4) + (r_MatrixA_6_5 * r_State_x_est_5) + (r_MatrixA_6_6 * r_State_x_est_6) + (r_MatrixA_6_7 * r_State_x_est_7) + (r_MatrixA_6_8 * r_State_x_est_8)) + ((r_MatrixB_6_1 * r_Input_u_cmd_1) + (r_MatrixB_6_2 * r_Input_u_cmd_2) + (r_MatrixB_6_3 * r_Input_u_cmd_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aState_x_next[6] := r_State_x_pred_6;
r_State_x_pred_7 := ((r_MatrixA_7_1 * r_State_x_est_1) + (r_MatrixA_7_2 * r_State_x_est_2) + (r_MatrixA_7_3 * r_State_x_est_3) + (r_MatrixA_7_4 * r_State_x_est_4) + (r_MatrixA_7_5 * r_State_x_est_5) + (r_MatrixA_7_6 * r_State_x_est_6) + (r_MatrixA_7_7 * r_State_x_est_7) + (r_MatrixA_7_8 * r_State_x_est_8)) + ((r_MatrixB_7_1 * r_Input_u_cmd_1) + (r_MatrixB_7_2 * r_Input_u_cmd_2) + (r_MatrixB_7_3 * r_Input_u_cmd_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aState_x_next[7] := r_State_x_pred_7;
r_State_x_pred_8 := ((r_MatrixA_8_1 * r_State_x_est_1) + (r_MatrixA_8_2 * r_State_x_est_2) + (r_MatrixA_8_3 * r_State_x_est_3) + (r_MatrixA_8_4 * r_State_x_est_4) + (r_MatrixA_8_5 * r_State_x_est_5) + (r_MatrixA_8_6 * r_State_x_est_6) + (r_MatrixA_8_7 * r_State_x_est_7) + (r_MatrixA_8_8 * r_State_x_est_8)) + ((r_MatrixB_8_1 * r_Input_u_cmd_1) + (r_MatrixB_8_2 * r_Input_u_cmd_2) + (r_MatrixB_8_3 * r_Input_u_cmd_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aState_x_next[8] := r_State_x_pred_8;

(* ---------------------------------------------------------------------------------------------------- *)
(* UNROLLED OUTPUT ESTIMATION (y_est = C*x_est + D*u)                                                   *)
(* ---------------------------------------------------------------------------------------------------- *)
r_Output_y_est_1 := ((r_MatrixC_1_1 * r_State_x_est_1) + (r_MatrixC_1_2 * r_State_x_est_2) + (r_MatrixC_1_3 * r_State_x_est_3) + (r_MatrixC_1_4 * r_State_x_est_4) + (r_MatrixC_1_5 * r_State_x_est_5) + (r_MatrixC_1_6 * r_State_x_est_6) + (r_MatrixC_1_7 * r_State_x_est_7) + (r_MatrixC_1_8 * r_State_x_est_8)) + ((r_MatrixD_1_1 * r_Input_u_cmd_1) + (r_MatrixD_1_2 * r_Input_u_cmd_2) + (r_MatrixD_1_3 * r_Input_u_cmd_3));
aOutput_y_model[1] := r_Output_y_est_1;
aState_x_err[1] := r_Output_y_meas_1 - r_Output_y_est_1;
r_Output_y_est_2 := ((r_MatrixC_2_1 * r_State_x_est_1) + (r_MatrixC_2_2 * r_State_x_est_2) + (r_MatrixC_2_3 * r_State_x_est_3) + (r_MatrixC_2_4 * r_State_x_est_4) + (r_MatrixC_2_5 * r_State_x_est_5) + (r_MatrixC_2_6 * r_State_x_est_6) + (r_MatrixC_2_7 * r_State_x_est_7) + (r_MatrixC_2_8 * r_State_x_est_8)) + ((r_MatrixD_2_1 * r_Input_u_cmd_1) + (r_MatrixD_2_2 * r_Input_u_cmd_2) + (r_MatrixD_2_3 * r_Input_u_cmd_3));
aOutput_y_model[2] := r_Output_y_est_2;
aState_x_err[2] := r_Output_y_meas_2 - r_Output_y_est_2;
r_Output_y_est_3 := ((r_MatrixC_3_1 * r_State_x_est_1) + (r_MatrixC_3_2 * r_State_x_est_2) + (r_MatrixC_3_3 * r_State_x_est_3) + (r_MatrixC_3_4 * r_State_x_est_4) + (r_MatrixC_3_5 * r_State_x_est_5) + (r_MatrixC_3_6 * r_State_x_est_6) + (r_MatrixC_3_7 * r_State_x_est_7) + (r_MatrixC_3_8 * r_State_x_est_8)) + ((r_MatrixD_3_1 * r_Input_u_cmd_1) + (r_MatrixD_3_2 * r_Input_u_cmd_2) + (r_MatrixD_3_3 * r_Input_u_cmd_3));
aOutput_y_model[3] := r_Output_y_est_3;
aState_x_err[3] := r_Output_y_meas_3 - r_Output_y_est_3;
r_Output_y_est_4 := ((r_MatrixC_4_1 * r_State_x_est_1) + (r_MatrixC_4_2 * r_State_x_est_2) + (r_MatrixC_4_3 * r_State_x_est_3) + (r_MatrixC_4_4 * r_State_x_est_4) + (r_MatrixC_4_5 * r_State_x_est_5) + (r_MatrixC_4_6 * r_State_x_est_6) + (r_MatrixC_4_7 * r_State_x_est_7) + (r_MatrixC_4_8 * r_State_x_est_8)) + ((r_MatrixD_4_1 * r_Input_u_cmd_1) + (r_MatrixD_4_2 * r_Input_u_cmd_2) + (r_MatrixD_4_3 * r_Input_u_cmd_3));
aOutput_y_model[4] := r_Output_y_est_4;
aState_x_err[4] := r_Output_y_meas_4 - r_Output_y_est_4;
r_Output_y_est_5 := ((r_MatrixC_5_1 * r_State_x_est_1) + (r_MatrixC_5_2 * r_State_x_est_2) + (r_MatrixC_5_3 * r_State_x_est_3) + (r_MatrixC_5_4 * r_State_x_est_4) + (r_MatrixC_5_5 * r_State_x_est_5) + (r_MatrixC_5_6 * r_State_x_est_6) + (r_MatrixC_5_7 * r_State_x_est_7) + (r_MatrixC_5_8 * r_State_x_est_8)) + ((r_MatrixD_5_1 * r_Input_u_cmd_1) + (r_MatrixD_5_2 * r_Input_u_cmd_2) + (r_MatrixD_5_3 * r_Input_u_cmd_3));
aOutput_y_model[5] := r_Output_y_est_5;
aState_x_err[5] := r_Output_y_meas_5 - r_Output_y_est_5;
r_Output_y_est_6 := ((r_MatrixC_6_1 * r_State_x_est_1) + (r_MatrixC_6_2 * r_State_x_est_2) + (r_MatrixC_6_3 * r_State_x_est_3) + (r_MatrixC_6_4 * r_State_x_est_4) + (r_MatrixC_6_5 * r_State_x_est_5) + (r_MatrixC_6_6 * r_State_x_est_6) + (r_MatrixC_6_7 * r_State_x_est_7) + (r_MatrixC_6_8 * r_State_x_est_8)) + ((r_MatrixD_6_1 * r_Input_u_cmd_1) + (r_MatrixD_6_2 * r_Input_u_cmd_2) + (r_MatrixD_6_3 * r_Input_u_cmd_3));
aOutput_y_model[6] := r_Output_y_est_6;
aState_x_err[6] := r_Output_y_meas_6 - r_Output_y_est_6;
r_Output_y_est_7 := ((r_MatrixC_7_1 * r_State_x_est_1) + (r_MatrixC_7_2 * r_State_x_est_2) + (r_MatrixC_7_3 * r_State_x_est_3) + (r_MatrixC_7_4 * r_State_x_est_4) + (r_MatrixC_7_5 * r_State_x_est_5) + (r_MatrixC_7_6 * r_State_x_est_6) + (r_MatrixC_7_7 * r_State_x_est_7) + (r_MatrixC_7_8 * r_State_x_est_8)) + ((r_MatrixD_7_1 * r_Input_u_cmd_1) + (r_MatrixD_7_2 * r_Input_u_cmd_2) + (r_MatrixD_7_3 * r_Input_u_cmd_3));
aOutput_y_model[7] := r_Output_y_est_7;
aState_x_err[7] := r_Output_y_meas_7 - r_Output_y_est_7;
r_Output_y_est_8 := ((r_MatrixC_8_1 * r_State_x_est_1) + (r_MatrixC_8_2 * r_State_x_est_2) + (r_MatrixC_8_3 * r_State_x_est_3) + (r_MatrixC_8_4 * r_State_x_est_4) + (r_MatrixC_8_5 * r_State_x_est_5) + (r_MatrixC_8_6 * r_State_x_est_6) + (r_MatrixC_8_7 * r_State_x_est_7) + (r_MatrixC_8_8 * r_State_x_est_8)) + ((r_MatrixD_8_1 * r_Input_u_cmd_1) + (r_MatrixD_8_2 * r_Input_u_cmd_2) + (r_MatrixD_8_3 * r_Input_u_cmd_3));
aOutput_y_model[8] := r_Output_y_est_8;
aState_x_err[8] := r_Output_y_meas_8 - r_Output_y_est_8;

(* ---------------------------------------------------------------------------------------------------- *)
(* UNROLLED KALMAN FILTER INNOVATION UPDATE (x_est = x_pred + L*(y_meas - y_est))                       *)
(* ---------------------------------------------------------------------------------------------------- *)
r_State_x_est_1 := r_State_x_pred_1 + ((r_MatrixL_1_1 * aState_x_err[1]) + (r_MatrixL_1_2 * aState_x_err[2]) + (r_MatrixL_1_3 * aState_x_err[3]) + (r_MatrixL_1_4 * aState_x_err[4]) + (r_MatrixL_1_5 * aState_x_err[5]) + (r_MatrixL_1_6 * aState_x_err[6]) + (r_MatrixL_1_7 * aState_x_err[7]) + (r_MatrixL_1_8 * aState_x_err[8]));
aState_x_est[1] := r_State_x_est_1;
r_State_x_est_2 := r_State_x_pred_2 + ((r_MatrixL_2_1 * aState_x_err[1]) + (r_MatrixL_2_2 * aState_x_err[2]) + (r_MatrixL_2_3 * aState_x_err[3]) + (r_MatrixL_2_4 * aState_x_err[4]) + (r_MatrixL_2_5 * aState_x_err[5]) + (r_MatrixL_2_6 * aState_x_err[6]) + (r_MatrixL_2_7 * aState_x_err[7]) + (r_MatrixL_2_8 * aState_x_err[8]));
aState_x_est[2] := r_State_x_est_2;
r_State_x_est_3 := r_State_x_pred_3 + ((r_MatrixL_3_1 * aState_x_err[1]) + (r_MatrixL_3_2 * aState_x_err[2]) + (r_MatrixL_3_3 * aState_x_err[3]) + (r_MatrixL_3_4 * aState_x_err[4]) + (r_MatrixL_3_5 * aState_x_err[5]) + (r_MatrixL_3_6 * aState_x_err[6]) + (r_MatrixL_3_7 * aState_x_err[7]) + (r_MatrixL_3_8 * aState_x_err[8]));
aState_x_est[3] := r_State_x_est_3;
r_State_x_est_4 := r_State_x_pred_4 + ((r_MatrixL_4_1 * aState_x_err[1]) + (r_MatrixL_4_2 * aState_x_err[2]) + (r_MatrixL_4_3 * aState_x_err[3]) + (r_MatrixL_4_4 * aState_x_err[4]) + (r_MatrixL_4_5 * aState_x_err[5]) + (r_MatrixL_4_6 * aState_x_err[6]) + (r_MatrixL_4_7 * aState_x_err[7]) + (r_MatrixL_4_8 * aState_x_err[8]));
aState_x_est[4] := r_State_x_est_4;
r_State_x_est_5 := r_State_x_pred_5 + ((r_MatrixL_5_1 * aState_x_err[1]) + (r_MatrixL_5_2 * aState_x_err[2]) + (r_MatrixL_5_3 * aState_x_err[3]) + (r_MatrixL_5_4 * aState_x_err[4]) + (r_MatrixL_5_5 * aState_x_err[5]) + (r_MatrixL_5_6 * aState_x_err[6]) + (r_MatrixL_5_7 * aState_x_err[7]) + (r_MatrixL_5_8 * aState_x_err[8]));
aState_x_est[5] := r_State_x_est_5;
r_State_x_est_6 := r_State_x_pred_6 + ((r_MatrixL_6_1 * aState_x_err[1]) + (r_MatrixL_6_2 * aState_x_err[2]) + (r_MatrixL_6_3 * aState_x_err[3]) + (r_MatrixL_6_4 * aState_x_err[4]) + (r_MatrixL_6_5 * aState_x_err[5]) + (r_MatrixL_6_6 * aState_x_err[6]) + (r_MatrixL_6_7 * aState_x_err[7]) + (r_MatrixL_6_8 * aState_x_err[8]));
aState_x_est[6] := r_State_x_est_6;
r_State_x_est_7 := r_State_x_pred_7 + ((r_MatrixL_7_1 * aState_x_err[1]) + (r_MatrixL_7_2 * aState_x_err[2]) + (r_MatrixL_7_3 * aState_x_err[3]) + (r_MatrixL_7_4 * aState_x_err[4]) + (r_MatrixL_7_5 * aState_x_err[5]) + (r_MatrixL_7_6 * aState_x_err[6]) + (r_MatrixL_7_7 * aState_x_err[7]) + (r_MatrixL_7_8 * aState_x_err[8]));
aState_x_est[7] := r_State_x_est_7;
r_State_x_est_8 := r_State_x_pred_8 + ((r_MatrixL_8_1 * aState_x_err[1]) + (r_MatrixL_8_2 * aState_x_err[2]) + (r_MatrixL_8_3 * aState_x_err[3]) + (r_MatrixL_8_4 * aState_x_err[4]) + (r_MatrixL_8_5 * aState_x_err[5]) + (r_MatrixL_8_6 * aState_x_err[6]) + (r_MatrixL_8_7 * aState_x_err[7]) + (r_MatrixL_8_8 * aState_x_err[8]));
aState_x_est[8] := r_State_x_est_8;

(* Physical clamping limits for secondary metallurgy states *)
IF r_State_x_est_1 < 0.5 THEN r_State_x_est_1 := 0.5; END_IF; IF r_State_x_est_1 > 20.0 THEN r_State_x_est_1 := 20.0; END_IF;
IF r_State_x_est_2 < 0.5 THEN r_State_x_est_2 := 0.5; END_IF; IF r_State_x_est_2 > 20.0 THEN r_State_x_est_2 := 20.0; END_IF;
IF r_State_x_est_3 < 0.5 THEN r_State_x_est_3 := 0.5; END_IF; IF r_State_x_est_3 > 20.0 THEN r_State_x_est_3 := 20.0; END_IF;
IF r_State_x_est_4 < 1500.0 THEN r_State_x_est_4 := 1500.0; END_IF; IF r_State_x_est_4 > 1750.0 THEN r_State_x_est_4 := 1750.0; END_IF;
IF r_State_x_est_5 < 0.5 THEN r_State_x_est_5 := 0.5; END_IF; IF r_State_x_est_5 > 80.0 THEN r_State_x_est_5 := 80.0; END_IF;
IF r_State_x_est_6 < 0.0005 THEN r_State_x_est_6 := 0.0005; END_IF; IF r_State_x_est_6 > 0.0500 THEN r_State_x_est_6 := 0.0500; END_IF;
IF r_State_x_est_7 < 0.2 THEN r_State_x_est_7 := 0.2; END_IF; IF r_State_x_est_7 > 8.0 THEN r_State_x_est_7 := 8.0; END_IF;
IF r_State_x_est_8 < 0.0 THEN r_State_x_est_8 := 0.0; END_IF; IF r_State_x_est_8 > 250.0 THEN r_State_x_est_8 := 250.0; END_IF;
FOR iIdx := 1 TO 8 DO
    CASE iIdx OF
        1: aState_x_est[1] := r_State_x_est_1;
        2: aState_x_est[2] := r_State_x_est_2;
        3: aState_x_est[3] := r_State_x_est_3;
        4: aState_x_est[4] := r_State_x_est_4;
        5: aState_x_est[5] := r_State_x_est_5;
        6: aState_x_est[6] := r_State_x_est_6;
        7: aState_x_est[7] := r_State_x_est_7;
        8: aState_x_est[8] := r_State_x_est_8;
    END_CASE;
END_FOR;
rEstimated_Bath_Sulfur_Pct := r_State_x_est_6;

(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD                           *)
(* FINITE PREDICTION HORIZON N = 8 STAGES (h = 0 .. 7):                                                 *)
(*   1. DYNAMIC METALLURGICAL REFERENCE TRAJECTORY GENERATION                                           *)
(*   2. UNROLLED FORWARD STATE TRAJECTORY PREDICTION (x_pred[h+1] = A*x[h] + B*u[h] + E*d)               *)
(*   3. QUADRATIC TRACKING COST PENALTY EVALUATION (STAGE COST Q, TERMINAL COST P, EFFORT R, SLEW S)   *)
(*   4. BACKWARD ADJOINT COSTATE RECURSION (lambda[h] = Q*e[h] + A^T * lambda[h+1])                     *)
(*   5. UNROLLED PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION (g = R*u + B^T * lambda)                 *)
(*   6. ACTUATOR VELOCITY SATURATION & SERVO VALVE OUTPUT DRIVER MAPPING                                *)
(* ==================================================================================================== *)

(* ==================== STEP 3.1: DYNAMIC REFERENCE TRAJECTORY GENERATION ==================== *)
(* Target states: [1]=Z_arc_A [mOhm], [2]=Z_arc_B [mOhm], [3]=Z_arc_C [mOhm], [4]=T_bath [deg C], *)
(*                [5]=a_O [ppm], [6]=[S] [%], [7]=(FeO+MnO) [%], [8]=epsilon_m [W/t]               *)

aMPC_Setpoint_x[1] := rPhaseA_Impedance_SP_mOhm;
aMPC_Setpoint_x[2] := rPhaseB_Impedance_SP_mOhm;
aMPC_Setpoint_x[3] := rPhaseC_Impedance_SP_mOhm;
aMPC_Setpoint_x[4] := rTarget_Steel_Temp_degC;
aMPC_Setpoint_x[5] := 15.0; (* Aim deoxidized active oxygen [ppm] *)
aMPC_Setpoint_x[6] := rTarget_Sulfur_Pct;
aMPC_Setpoint_x[7] := 1.00; (* Aim low FeO+MnO in synthetic slag [%] *)

IF bDesulfurization_Active THEN
    aMPC_Setpoint_x[8] := 115.0; (* High-intensity argon stirring during desulfurization [W/t] *)
ELSIF bSoftRinse_Active THEN
    aMPC_Setpoint_x[8] := 25.0;  (* Gentle soft rinse for inclusion flotation [W/t] *)
ELSE
    aMPC_Setpoint_x[8] := 65.0;  (* Standard thermal homogenization stirring [W/t] *)
END_IF;

(* ==================== STEP 3.2: UNROLLED FORWARD PREDICTION ROLL-OUT (N=8) ==================== *)
(* Horizon stage h = 0 initial state assignment from Kalman observer *)
r_MPC_x_h0_1 := r_State_x_est_1; aMPC_Traj_x[0, 1] := r_MPC_x_h0_1;
r_MPC_x_h0_2 := r_State_x_est_2; aMPC_Traj_x[0, 2] := r_MPC_x_h0_2;
r_MPC_x_h0_3 := r_State_x_est_3; aMPC_Traj_x[0, 3] := r_MPC_x_h0_3;
r_MPC_x_h0_4 := r_State_x_est_4; aMPC_Traj_x[0, 4] := r_MPC_x_h0_4;
r_MPC_x_h0_5 := r_State_x_est_5; aMPC_Traj_x[0, 5] := r_MPC_x_h0_5;
r_MPC_x_h0_6 := r_State_x_est_6; aMPC_Traj_x[0, 6] := r_MPC_x_h0_6;
r_MPC_x_h0_7 := r_State_x_est_7; aMPC_Traj_x[0, 7] := r_MPC_x_h0_7;
r_MPC_x_h0_8 := r_State_x_est_8; aMPC_Traj_x[0, 8] := r_MPC_x_h0_8;

(* Forward State Propagation from Stage h = 0 to Stage h = 1 *)
r_MPC_x_h1_1 := ((r_MatrixA_1_1 * r_MPC_x_h0_1) + (r_MatrixA_1_2 * r_MPC_x_h0_2) + (r_MatrixA_1_3 * r_MPC_x_h0_3) + (r_MatrixA_1_4 * r_MPC_x_h0_4) + (r_MatrixA_1_5 * r_MPC_x_h0_5) + (r_MatrixA_1_6 * r_MPC_x_h0_6) + (r_MatrixA_1_7 * r_MPC_x_h0_7) + (r_MatrixA_1_8 * r_MPC_x_h0_8)) + ((r_MatrixB_1_1 * r_MPC_u_h0_1) + (r_MatrixB_1_2 * r_MPC_u_h0_2) + (r_MatrixB_1_3 * r_MPC_u_h0_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aMPC_Traj_x[1, 1] := r_MPC_x_h1_1;
r_MPC_x_h1_2 := ((r_MatrixA_2_1 * r_MPC_x_h0_1) + (r_MatrixA_2_2 * r_MPC_x_h0_2) + (r_MatrixA_2_3 * r_MPC_x_h0_3) + (r_MatrixA_2_4 * r_MPC_x_h0_4) + (r_MatrixA_2_5 * r_MPC_x_h0_5) + (r_MatrixA_2_6 * r_MPC_x_h0_6) + (r_MatrixA_2_7 * r_MPC_x_h0_7) + (r_MatrixA_2_8 * r_MPC_x_h0_8)) + ((r_MatrixB_2_1 * r_MPC_u_h0_1) + (r_MatrixB_2_2 * r_MPC_u_h0_2) + (r_MatrixB_2_3 * r_MPC_u_h0_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aMPC_Traj_x[1, 2] := r_MPC_x_h1_2;
r_MPC_x_h1_3 := ((r_MatrixA_3_1 * r_MPC_x_h0_1) + (r_MatrixA_3_2 * r_MPC_x_h0_2) + (r_MatrixA_3_3 * r_MPC_x_h0_3) + (r_MatrixA_3_4 * r_MPC_x_h0_4) + (r_MatrixA_3_5 * r_MPC_x_h0_5) + (r_MatrixA_3_6 * r_MPC_x_h0_6) + (r_MatrixA_3_7 * r_MPC_x_h0_7) + (r_MatrixA_3_8 * r_MPC_x_h0_8)) + ((r_MatrixB_3_1 * r_MPC_u_h0_1) + (r_MatrixB_3_2 * r_MPC_u_h0_2) + (r_MatrixB_3_3 * r_MPC_u_h0_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aMPC_Traj_x[1, 3] := r_MPC_x_h1_3;
r_MPC_x_h1_4 := ((r_MatrixA_4_1 * r_MPC_x_h0_1) + (r_MatrixA_4_2 * r_MPC_x_h0_2) + (r_MatrixA_4_3 * r_MPC_x_h0_3) + (r_MatrixA_4_4 * r_MPC_x_h0_4) + (r_MatrixA_4_5 * r_MPC_x_h0_5) + (r_MatrixA_4_6 * r_MPC_x_h0_6) + (r_MatrixA_4_7 * r_MPC_x_h0_7) + (r_MatrixA_4_8 * r_MPC_x_h0_8)) + ((r_MatrixB_4_1 * r_MPC_u_h0_1) + (r_MatrixB_4_2 * r_MPC_u_h0_2) + (r_MatrixB_4_3 * r_MPC_u_h0_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aMPC_Traj_x[1, 4] := r_MPC_x_h1_4;
r_MPC_x_h1_5 := ((r_MatrixA_5_1 * r_MPC_x_h0_1) + (r_MatrixA_5_2 * r_MPC_x_h0_2) + (r_MatrixA_5_3 * r_MPC_x_h0_3) + (r_MatrixA_5_4 * r_MPC_x_h0_4) + (r_MatrixA_5_5 * r_MPC_x_h0_5) + (r_MatrixA_5_6 * r_MPC_x_h0_6) + (r_MatrixA_5_7 * r_MPC_x_h0_7) + (r_MatrixA_5_8 * r_MPC_x_h0_8)) + ((r_MatrixB_5_1 * r_MPC_u_h0_1) + (r_MatrixB_5_2 * r_MPC_u_h0_2) + (r_MatrixB_5_3 * r_MPC_u_h0_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aMPC_Traj_x[1, 5] := r_MPC_x_h1_5;
r_MPC_x_h1_6 := ((r_MatrixA_6_1 * r_MPC_x_h0_1) + (r_MatrixA_6_2 * r_MPC_x_h0_2) + (r_MatrixA_6_3 * r_MPC_x_h0_3) + (r_MatrixA_6_4 * r_MPC_x_h0_4) + (r_MatrixA_6_5 * r_MPC_x_h0_5) + (r_MatrixA_6_6 * r_MPC_x_h0_6) + (r_MatrixA_6_7 * r_MPC_x_h0_7) + (r_MatrixA_6_8 * r_MPC_x_h0_8)) + ((r_MatrixB_6_1 * r_MPC_u_h0_1) + (r_MatrixB_6_2 * r_MPC_u_h0_2) + (r_MatrixB_6_3 * r_MPC_u_h0_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aMPC_Traj_x[1, 6] := r_MPC_x_h1_6;
r_MPC_x_h1_7 := ((r_MatrixA_7_1 * r_MPC_x_h0_1) + (r_MatrixA_7_2 * r_MPC_x_h0_2) + (r_MatrixA_7_3 * r_MPC_x_h0_3) + (r_MatrixA_7_4 * r_MPC_x_h0_4) + (r_MatrixA_7_5 * r_MPC_x_h0_5) + (r_MatrixA_7_6 * r_MPC_x_h0_6) + (r_MatrixA_7_7 * r_MPC_x_h0_7) + (r_MatrixA_7_8 * r_MPC_x_h0_8)) + ((r_MatrixB_7_1 * r_MPC_u_h0_1) + (r_MatrixB_7_2 * r_MPC_u_h0_2) + (r_MatrixB_7_3 * r_MPC_u_h0_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aMPC_Traj_x[1, 7] := r_MPC_x_h1_7;
r_MPC_x_h1_8 := ((r_MatrixA_8_1 * r_MPC_x_h0_1) + (r_MatrixA_8_2 * r_MPC_x_h0_2) + (r_MatrixA_8_3 * r_MPC_x_h0_3) + (r_MatrixA_8_4 * r_MPC_x_h0_4) + (r_MatrixA_8_5 * r_MPC_x_h0_5) + (r_MatrixA_8_6 * r_MPC_x_h0_6) + (r_MatrixA_8_7 * r_MPC_x_h0_7) + (r_MatrixA_8_8 * r_MPC_x_h0_8)) + ((r_MatrixB_8_1 * r_MPC_u_h0_1) + (r_MatrixB_8_2 * r_MPC_u_h0_2) + (r_MatrixB_8_3 * r_MPC_u_h0_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aMPC_Traj_x[1, 8] := r_MPC_x_h1_8;

(* Forward State Propagation from Stage h = 1 to Stage h = 2 *)
r_MPC_x_h2_1 := ((r_MatrixA_1_1 * r_MPC_x_h1_1) + (r_MatrixA_1_2 * r_MPC_x_h1_2) + (r_MatrixA_1_3 * r_MPC_x_h1_3) + (r_MatrixA_1_4 * r_MPC_x_h1_4) + (r_MatrixA_1_5 * r_MPC_x_h1_5) + (r_MatrixA_1_6 * r_MPC_x_h1_6) + (r_MatrixA_1_7 * r_MPC_x_h1_7) + (r_MatrixA_1_8 * r_MPC_x_h1_8)) + ((r_MatrixB_1_1 * r_MPC_u_h1_1) + (r_MatrixB_1_2 * r_MPC_u_h1_2) + (r_MatrixB_1_3 * r_MPC_u_h1_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aMPC_Traj_x[2, 1] := r_MPC_x_h2_1;
r_MPC_x_h2_2 := ((r_MatrixA_2_1 * r_MPC_x_h1_1) + (r_MatrixA_2_2 * r_MPC_x_h1_2) + (r_MatrixA_2_3 * r_MPC_x_h1_3) + (r_MatrixA_2_4 * r_MPC_x_h1_4) + (r_MatrixA_2_5 * r_MPC_x_h1_5) + (r_MatrixA_2_6 * r_MPC_x_h1_6) + (r_MatrixA_2_7 * r_MPC_x_h1_7) + (r_MatrixA_2_8 * r_MPC_x_h1_8)) + ((r_MatrixB_2_1 * r_MPC_u_h1_1) + (r_MatrixB_2_2 * r_MPC_u_h1_2) + (r_MatrixB_2_3 * r_MPC_u_h1_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aMPC_Traj_x[2, 2] := r_MPC_x_h2_2;
r_MPC_x_h2_3 := ((r_MatrixA_3_1 * r_MPC_x_h1_1) + (r_MatrixA_3_2 * r_MPC_x_h1_2) + (r_MatrixA_3_3 * r_MPC_x_h1_3) + (r_MatrixA_3_4 * r_MPC_x_h1_4) + (r_MatrixA_3_5 * r_MPC_x_h1_5) + (r_MatrixA_3_6 * r_MPC_x_h1_6) + (r_MatrixA_3_7 * r_MPC_x_h1_7) + (r_MatrixA_3_8 * r_MPC_x_h1_8)) + ((r_MatrixB_3_1 * r_MPC_u_h1_1) + (r_MatrixB_3_2 * r_MPC_u_h1_2) + (r_MatrixB_3_3 * r_MPC_u_h1_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aMPC_Traj_x[2, 3] := r_MPC_x_h2_3;
r_MPC_x_h2_4 := ((r_MatrixA_4_1 * r_MPC_x_h1_1) + (r_MatrixA_4_2 * r_MPC_x_h1_2) + (r_MatrixA_4_3 * r_MPC_x_h1_3) + (r_MatrixA_4_4 * r_MPC_x_h1_4) + (r_MatrixA_4_5 * r_MPC_x_h1_5) + (r_MatrixA_4_6 * r_MPC_x_h1_6) + (r_MatrixA_4_7 * r_MPC_x_h1_7) + (r_MatrixA_4_8 * r_MPC_x_h1_8)) + ((r_MatrixB_4_1 * r_MPC_u_h1_1) + (r_MatrixB_4_2 * r_MPC_u_h1_2) + (r_MatrixB_4_3 * r_MPC_u_h1_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aMPC_Traj_x[2, 4] := r_MPC_x_h2_4;
r_MPC_x_h2_5 := ((r_MatrixA_5_1 * r_MPC_x_h1_1) + (r_MatrixA_5_2 * r_MPC_x_h1_2) + (r_MatrixA_5_3 * r_MPC_x_h1_3) + (r_MatrixA_5_4 * r_MPC_x_h1_4) + (r_MatrixA_5_5 * r_MPC_x_h1_5) + (r_MatrixA_5_6 * r_MPC_x_h1_6) + (r_MatrixA_5_7 * r_MPC_x_h1_7) + (r_MatrixA_5_8 * r_MPC_x_h1_8)) + ((r_MatrixB_5_1 * r_MPC_u_h1_1) + (r_MatrixB_5_2 * r_MPC_u_h1_2) + (r_MatrixB_5_3 * r_MPC_u_h1_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aMPC_Traj_x[2, 5] := r_MPC_x_h2_5;
r_MPC_x_h2_6 := ((r_MatrixA_6_1 * r_MPC_x_h1_1) + (r_MatrixA_6_2 * r_MPC_x_h1_2) + (r_MatrixA_6_3 * r_MPC_x_h1_3) + (r_MatrixA_6_4 * r_MPC_x_h1_4) + (r_MatrixA_6_5 * r_MPC_x_h1_5) + (r_MatrixA_6_6 * r_MPC_x_h1_6) + (r_MatrixA_6_7 * r_MPC_x_h1_7) + (r_MatrixA_6_8 * r_MPC_x_h1_8)) + ((r_MatrixB_6_1 * r_MPC_u_h1_1) + (r_MatrixB_6_2 * r_MPC_u_h1_2) + (r_MatrixB_6_3 * r_MPC_u_h1_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aMPC_Traj_x[2, 6] := r_MPC_x_h2_6;
r_MPC_x_h2_7 := ((r_MatrixA_7_1 * r_MPC_x_h1_1) + (r_MatrixA_7_2 * r_MPC_x_h1_2) + (r_MatrixA_7_3 * r_MPC_x_h1_3) + (r_MatrixA_7_4 * r_MPC_x_h1_4) + (r_MatrixA_7_5 * r_MPC_x_h1_5) + (r_MatrixA_7_6 * r_MPC_x_h1_6) + (r_MatrixA_7_7 * r_MPC_x_h1_7) + (r_MatrixA_7_8 * r_MPC_x_h1_8)) + ((r_MatrixB_7_1 * r_MPC_u_h1_1) + (r_MatrixB_7_2 * r_MPC_u_h1_2) + (r_MatrixB_7_3 * r_MPC_u_h1_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aMPC_Traj_x[2, 7] := r_MPC_x_h2_7;
r_MPC_x_h2_8 := ((r_MatrixA_8_1 * r_MPC_x_h1_1) + (r_MatrixA_8_2 * r_MPC_x_h1_2) + (r_MatrixA_8_3 * r_MPC_x_h1_3) + (r_MatrixA_8_4 * r_MPC_x_h1_4) + (r_MatrixA_8_5 * r_MPC_x_h1_5) + (r_MatrixA_8_6 * r_MPC_x_h1_6) + (r_MatrixA_8_7 * r_MPC_x_h1_7) + (r_MatrixA_8_8 * r_MPC_x_h1_8)) + ((r_MatrixB_8_1 * r_MPC_u_h1_1) + (r_MatrixB_8_2 * r_MPC_u_h1_2) + (r_MatrixB_8_3 * r_MPC_u_h1_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aMPC_Traj_x[2, 8] := r_MPC_x_h2_8;

(* Forward State Propagation from Stage h = 2 to Stage h = 3 *)
r_MPC_x_h3_1 := ((r_MatrixA_1_1 * r_MPC_x_h2_1) + (r_MatrixA_1_2 * r_MPC_x_h2_2) + (r_MatrixA_1_3 * r_MPC_x_h2_3) + (r_MatrixA_1_4 * r_MPC_x_h2_4) + (r_MatrixA_1_5 * r_MPC_x_h2_5) + (r_MatrixA_1_6 * r_MPC_x_h2_6) + (r_MatrixA_1_7 * r_MPC_x_h2_7) + (r_MatrixA_1_8 * r_MPC_x_h2_8)) + ((r_MatrixB_1_1 * r_MPC_u_h2_1) + (r_MatrixB_1_2 * r_MPC_u_h2_2) + (r_MatrixB_1_3 * r_MPC_u_h2_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aMPC_Traj_x[3, 1] := r_MPC_x_h3_1;
r_MPC_x_h3_2 := ((r_MatrixA_2_1 * r_MPC_x_h2_1) + (r_MatrixA_2_2 * r_MPC_x_h2_2) + (r_MatrixA_2_3 * r_MPC_x_h2_3) + (r_MatrixA_2_4 * r_MPC_x_h2_4) + (r_MatrixA_2_5 * r_MPC_x_h2_5) + (r_MatrixA_2_6 * r_MPC_x_h2_6) + (r_MatrixA_2_7 * r_MPC_x_h2_7) + (r_MatrixA_2_8 * r_MPC_x_h2_8)) + ((r_MatrixB_2_1 * r_MPC_u_h2_1) + (r_MatrixB_2_2 * r_MPC_u_h2_2) + (r_MatrixB_2_3 * r_MPC_u_h2_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aMPC_Traj_x[3, 2] := r_MPC_x_h3_2;
r_MPC_x_h3_3 := ((r_MatrixA_3_1 * r_MPC_x_h2_1) + (r_MatrixA_3_2 * r_MPC_x_h2_2) + (r_MatrixA_3_3 * r_MPC_x_h2_3) + (r_MatrixA_3_4 * r_MPC_x_h2_4) + (r_MatrixA_3_5 * r_MPC_x_h2_5) + (r_MatrixA_3_6 * r_MPC_x_h2_6) + (r_MatrixA_3_7 * r_MPC_x_h2_7) + (r_MatrixA_3_8 * r_MPC_x_h2_8)) + ((r_MatrixB_3_1 * r_MPC_u_h2_1) + (r_MatrixB_3_2 * r_MPC_u_h2_2) + (r_MatrixB_3_3 * r_MPC_u_h2_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aMPC_Traj_x[3, 3] := r_MPC_x_h3_3;
r_MPC_x_h3_4 := ((r_MatrixA_4_1 * r_MPC_x_h2_1) + (r_MatrixA_4_2 * r_MPC_x_h2_2) + (r_MatrixA_4_3 * r_MPC_x_h2_3) + (r_MatrixA_4_4 * r_MPC_x_h2_4) + (r_MatrixA_4_5 * r_MPC_x_h2_5) + (r_MatrixA_4_6 * r_MPC_x_h2_6) + (r_MatrixA_4_7 * r_MPC_x_h2_7) + (r_MatrixA_4_8 * r_MPC_x_h2_8)) + ((r_MatrixB_4_1 * r_MPC_u_h2_1) + (r_MatrixB_4_2 * r_MPC_u_h2_2) + (r_MatrixB_4_3 * r_MPC_u_h2_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aMPC_Traj_x[3, 4] := r_MPC_x_h3_4;
r_MPC_x_h3_5 := ((r_MatrixA_5_1 * r_MPC_x_h2_1) + (r_MatrixA_5_2 * r_MPC_x_h2_2) + (r_MatrixA_5_3 * r_MPC_x_h2_3) + (r_MatrixA_5_4 * r_MPC_x_h2_4) + (r_MatrixA_5_5 * r_MPC_x_h2_5) + (r_MatrixA_5_6 * r_MPC_x_h2_6) + (r_MatrixA_5_7 * r_MPC_x_h2_7) + (r_MatrixA_5_8 * r_MPC_x_h2_8)) + ((r_MatrixB_5_1 * r_MPC_u_h2_1) + (r_MatrixB_5_2 * r_MPC_u_h2_2) + (r_MatrixB_5_3 * r_MPC_u_h2_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aMPC_Traj_x[3, 5] := r_MPC_x_h3_5;
r_MPC_x_h3_6 := ((r_MatrixA_6_1 * r_MPC_x_h2_1) + (r_MatrixA_6_2 * r_MPC_x_h2_2) + (r_MatrixA_6_3 * r_MPC_x_h2_3) + (r_MatrixA_6_4 * r_MPC_x_h2_4) + (r_MatrixA_6_5 * r_MPC_x_h2_5) + (r_MatrixA_6_6 * r_MPC_x_h2_6) + (r_MatrixA_6_7 * r_MPC_x_h2_7) + (r_MatrixA_6_8 * r_MPC_x_h2_8)) + ((r_MatrixB_6_1 * r_MPC_u_h2_1) + (r_MatrixB_6_2 * r_MPC_u_h2_2) + (r_MatrixB_6_3 * r_MPC_u_h2_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aMPC_Traj_x[3, 6] := r_MPC_x_h3_6;
r_MPC_x_h3_7 := ((r_MatrixA_7_1 * r_MPC_x_h2_1) + (r_MatrixA_7_2 * r_MPC_x_h2_2) + (r_MatrixA_7_3 * r_MPC_x_h2_3) + (r_MatrixA_7_4 * r_MPC_x_h2_4) + (r_MatrixA_7_5 * r_MPC_x_h2_5) + (r_MatrixA_7_6 * r_MPC_x_h2_6) + (r_MatrixA_7_7 * r_MPC_x_h2_7) + (r_MatrixA_7_8 * r_MPC_x_h2_8)) + ((r_MatrixB_7_1 * r_MPC_u_h2_1) + (r_MatrixB_7_2 * r_MPC_u_h2_2) + (r_MatrixB_7_3 * r_MPC_u_h2_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aMPC_Traj_x[3, 7] := r_MPC_x_h3_7;
r_MPC_x_h3_8 := ((r_MatrixA_8_1 * r_MPC_x_h2_1) + (r_MatrixA_8_2 * r_MPC_x_h2_2) + (r_MatrixA_8_3 * r_MPC_x_h2_3) + (r_MatrixA_8_4 * r_MPC_x_h2_4) + (r_MatrixA_8_5 * r_MPC_x_h2_5) + (r_MatrixA_8_6 * r_MPC_x_h2_6) + (r_MatrixA_8_7 * r_MPC_x_h2_7) + (r_MatrixA_8_8 * r_MPC_x_h2_8)) + ((r_MatrixB_8_1 * r_MPC_u_h2_1) + (r_MatrixB_8_2 * r_MPC_u_h2_2) + (r_MatrixB_8_3 * r_MPC_u_h2_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aMPC_Traj_x[3, 8] := r_MPC_x_h3_8;

(* Forward State Propagation from Stage h = 3 to Stage h = 4 *)
r_MPC_x_h4_1 := ((r_MatrixA_1_1 * r_MPC_x_h3_1) + (r_MatrixA_1_2 * r_MPC_x_h3_2) + (r_MatrixA_1_3 * r_MPC_x_h3_3) + (r_MatrixA_1_4 * r_MPC_x_h3_4) + (r_MatrixA_1_5 * r_MPC_x_h3_5) + (r_MatrixA_1_6 * r_MPC_x_h3_6) + (r_MatrixA_1_7 * r_MPC_x_h3_7) + (r_MatrixA_1_8 * r_MPC_x_h3_8)) + ((r_MatrixB_1_1 * r_MPC_u_h3_1) + (r_MatrixB_1_2 * r_MPC_u_h3_2) + (r_MatrixB_1_3 * r_MPC_u_h3_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aMPC_Traj_x[4, 1] := r_MPC_x_h4_1;
r_MPC_x_h4_2 := ((r_MatrixA_2_1 * r_MPC_x_h3_1) + (r_MatrixA_2_2 * r_MPC_x_h3_2) + (r_MatrixA_2_3 * r_MPC_x_h3_3) + (r_MatrixA_2_4 * r_MPC_x_h3_4) + (r_MatrixA_2_5 * r_MPC_x_h3_5) + (r_MatrixA_2_6 * r_MPC_x_h3_6) + (r_MatrixA_2_7 * r_MPC_x_h3_7) + (r_MatrixA_2_8 * r_MPC_x_h3_8)) + ((r_MatrixB_2_1 * r_MPC_u_h3_1) + (r_MatrixB_2_2 * r_MPC_u_h3_2) + (r_MatrixB_2_3 * r_MPC_u_h3_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aMPC_Traj_x[4, 2] := r_MPC_x_h4_2;
r_MPC_x_h4_3 := ((r_MatrixA_3_1 * r_MPC_x_h3_1) + (r_MatrixA_3_2 * r_MPC_x_h3_2) + (r_MatrixA_3_3 * r_MPC_x_h3_3) + (r_MatrixA_3_4 * r_MPC_x_h3_4) + (r_MatrixA_3_5 * r_MPC_x_h3_5) + (r_MatrixA_3_6 * r_MPC_x_h3_6) + (r_MatrixA_3_7 * r_MPC_x_h3_7) + (r_MatrixA_3_8 * r_MPC_x_h3_8)) + ((r_MatrixB_3_1 * r_MPC_u_h3_1) + (r_MatrixB_3_2 * r_MPC_u_h3_2) + (r_MatrixB_3_3 * r_MPC_u_h3_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aMPC_Traj_x[4, 3] := r_MPC_x_h4_3;
r_MPC_x_h4_4 := ((r_MatrixA_4_1 * r_MPC_x_h3_1) + (r_MatrixA_4_2 * r_MPC_x_h3_2) + (r_MatrixA_4_3 * r_MPC_x_h3_3) + (r_MatrixA_4_4 * r_MPC_x_h3_4) + (r_MatrixA_4_5 * r_MPC_x_h3_5) + (r_MatrixA_4_6 * r_MPC_x_h3_6) + (r_MatrixA_4_7 * r_MPC_x_h3_7) + (r_MatrixA_4_8 * r_MPC_x_h3_8)) + ((r_MatrixB_4_1 * r_MPC_u_h3_1) + (r_MatrixB_4_2 * r_MPC_u_h3_2) + (r_MatrixB_4_3 * r_MPC_u_h3_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aMPC_Traj_x[4, 4] := r_MPC_x_h4_4;
r_MPC_x_h4_5 := ((r_MatrixA_5_1 * r_MPC_x_h3_1) + (r_MatrixA_5_2 * r_MPC_x_h3_2) + (r_MatrixA_5_3 * r_MPC_x_h3_3) + (r_MatrixA_5_4 * r_MPC_x_h3_4) + (r_MatrixA_5_5 * r_MPC_x_h3_5) + (r_MatrixA_5_6 * r_MPC_x_h3_6) + (r_MatrixA_5_7 * r_MPC_x_h3_7) + (r_MatrixA_5_8 * r_MPC_x_h3_8)) + ((r_MatrixB_5_1 * r_MPC_u_h3_1) + (r_MatrixB_5_2 * r_MPC_u_h3_2) + (r_MatrixB_5_3 * r_MPC_u_h3_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aMPC_Traj_x[4, 5] := r_MPC_x_h4_5;
r_MPC_x_h4_6 := ((r_MatrixA_6_1 * r_MPC_x_h3_1) + (r_MatrixA_6_2 * r_MPC_x_h3_2) + (r_MatrixA_6_3 * r_MPC_x_h3_3) + (r_MatrixA_6_4 * r_MPC_x_h3_4) + (r_MatrixA_6_5 * r_MPC_x_h3_5) + (r_MatrixA_6_6 * r_MPC_x_h3_6) + (r_MatrixA_6_7 * r_MPC_x_h3_7) + (r_MatrixA_6_8 * r_MPC_x_h3_8)) + ((r_MatrixB_6_1 * r_MPC_u_h3_1) + (r_MatrixB_6_2 * r_MPC_u_h3_2) + (r_MatrixB_6_3 * r_MPC_u_h3_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aMPC_Traj_x[4, 6] := r_MPC_x_h4_6;
r_MPC_x_h4_7 := ((r_MatrixA_7_1 * r_MPC_x_h3_1) + (r_MatrixA_7_2 * r_MPC_x_h3_2) + (r_MatrixA_7_3 * r_MPC_x_h3_3) + (r_MatrixA_7_4 * r_MPC_x_h3_4) + (r_MatrixA_7_5 * r_MPC_x_h3_5) + (r_MatrixA_7_6 * r_MPC_x_h3_6) + (r_MatrixA_7_7 * r_MPC_x_h3_7) + (r_MatrixA_7_8 * r_MPC_x_h3_8)) + ((r_MatrixB_7_1 * r_MPC_u_h3_1) + (r_MatrixB_7_2 * r_MPC_u_h3_2) + (r_MatrixB_7_3 * r_MPC_u_h3_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aMPC_Traj_x[4, 7] := r_MPC_x_h4_7;
r_MPC_x_h4_8 := ((r_MatrixA_8_1 * r_MPC_x_h3_1) + (r_MatrixA_8_2 * r_MPC_x_h3_2) + (r_MatrixA_8_3 * r_MPC_x_h3_3) + (r_MatrixA_8_4 * r_MPC_x_h3_4) + (r_MatrixA_8_5 * r_MPC_x_h3_5) + (r_MatrixA_8_6 * r_MPC_x_h3_6) + (r_MatrixA_8_7 * r_MPC_x_h3_7) + (r_MatrixA_8_8 * r_MPC_x_h3_8)) + ((r_MatrixB_8_1 * r_MPC_u_h3_1) + (r_MatrixB_8_2 * r_MPC_u_h3_2) + (r_MatrixB_8_3 * r_MPC_u_h3_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aMPC_Traj_x[4, 8] := r_MPC_x_h4_8;

(* Forward State Propagation from Stage h = 4 to Stage h = 5 *)
r_MPC_x_h5_1 := ((r_MatrixA_1_1 * r_MPC_x_h4_1) + (r_MatrixA_1_2 * r_MPC_x_h4_2) + (r_MatrixA_1_3 * r_MPC_x_h4_3) + (r_MatrixA_1_4 * r_MPC_x_h4_4) + (r_MatrixA_1_5 * r_MPC_x_h4_5) + (r_MatrixA_1_6 * r_MPC_x_h4_6) + (r_MatrixA_1_7 * r_MPC_x_h4_7) + (r_MatrixA_1_8 * r_MPC_x_h4_8)) + ((r_MatrixB_1_1 * r_MPC_u_h4_1) + (r_MatrixB_1_2 * r_MPC_u_h4_2) + (r_MatrixB_1_3 * r_MPC_u_h4_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aMPC_Traj_x[5, 1] := r_MPC_x_h5_1;
r_MPC_x_h5_2 := ((r_MatrixA_2_1 * r_MPC_x_h4_1) + (r_MatrixA_2_2 * r_MPC_x_h4_2) + (r_MatrixA_2_3 * r_MPC_x_h4_3) + (r_MatrixA_2_4 * r_MPC_x_h4_4) + (r_MatrixA_2_5 * r_MPC_x_h4_5) + (r_MatrixA_2_6 * r_MPC_x_h4_6) + (r_MatrixA_2_7 * r_MPC_x_h4_7) + (r_MatrixA_2_8 * r_MPC_x_h4_8)) + ((r_MatrixB_2_1 * r_MPC_u_h4_1) + (r_MatrixB_2_2 * r_MPC_u_h4_2) + (r_MatrixB_2_3 * r_MPC_u_h4_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aMPC_Traj_x[5, 2] := r_MPC_x_h5_2;
r_MPC_x_h5_3 := ((r_MatrixA_3_1 * r_MPC_x_h4_1) + (r_MatrixA_3_2 * r_MPC_x_h4_2) + (r_MatrixA_3_3 * r_MPC_x_h4_3) + (r_MatrixA_3_4 * r_MPC_x_h4_4) + (r_MatrixA_3_5 * r_MPC_x_h4_5) + (r_MatrixA_3_6 * r_MPC_x_h4_6) + (r_MatrixA_3_7 * r_MPC_x_h4_7) + (r_MatrixA_3_8 * r_MPC_x_h4_8)) + ((r_MatrixB_3_1 * r_MPC_u_h4_1) + (r_MatrixB_3_2 * r_MPC_u_h4_2) + (r_MatrixB_3_3 * r_MPC_u_h4_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aMPC_Traj_x[5, 3] := r_MPC_x_h5_3;
r_MPC_x_h5_4 := ((r_MatrixA_4_1 * r_MPC_x_h4_1) + (r_MatrixA_4_2 * r_MPC_x_h4_2) + (r_MatrixA_4_3 * r_MPC_x_h4_3) + (r_MatrixA_4_4 * r_MPC_x_h4_4) + (r_MatrixA_4_5 * r_MPC_x_h4_5) + (r_MatrixA_4_6 * r_MPC_x_h4_6) + (r_MatrixA_4_7 * r_MPC_x_h4_7) + (r_MatrixA_4_8 * r_MPC_x_h4_8)) + ((r_MatrixB_4_1 * r_MPC_u_h4_1) + (r_MatrixB_4_2 * r_MPC_u_h4_2) + (r_MatrixB_4_3 * r_MPC_u_h4_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aMPC_Traj_x[5, 4] := r_MPC_x_h5_4;
r_MPC_x_h5_5 := ((r_MatrixA_5_1 * r_MPC_x_h4_1) + (r_MatrixA_5_2 * r_MPC_x_h4_2) + (r_MatrixA_5_3 * r_MPC_x_h4_3) + (r_MatrixA_5_4 * r_MPC_x_h4_4) + (r_MatrixA_5_5 * r_MPC_x_h4_5) + (r_MatrixA_5_6 * r_MPC_x_h4_6) + (r_MatrixA_5_7 * r_MPC_x_h4_7) + (r_MatrixA_5_8 * r_MPC_x_h4_8)) + ((r_MatrixB_5_1 * r_MPC_u_h4_1) + (r_MatrixB_5_2 * r_MPC_u_h4_2) + (r_MatrixB_5_3 * r_MPC_u_h4_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aMPC_Traj_x[5, 5] := r_MPC_x_h5_5;
r_MPC_x_h5_6 := ((r_MatrixA_6_1 * r_MPC_x_h4_1) + (r_MatrixA_6_2 * r_MPC_x_h4_2) + (r_MatrixA_6_3 * r_MPC_x_h4_3) + (r_MatrixA_6_4 * r_MPC_x_h4_4) + (r_MatrixA_6_5 * r_MPC_x_h4_5) + (r_MatrixA_6_6 * r_MPC_x_h4_6) + (r_MatrixA_6_7 * r_MPC_x_h4_7) + (r_MatrixA_6_8 * r_MPC_x_h4_8)) + ((r_MatrixB_6_1 * r_MPC_u_h4_1) + (r_MatrixB_6_2 * r_MPC_u_h4_2) + (r_MatrixB_6_3 * r_MPC_u_h4_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aMPC_Traj_x[5, 6] := r_MPC_x_h5_6;
r_MPC_x_h5_7 := ((r_MatrixA_7_1 * r_MPC_x_h4_1) + (r_MatrixA_7_2 * r_MPC_x_h4_2) + (r_MatrixA_7_3 * r_MPC_x_h4_3) + (r_MatrixA_7_4 * r_MPC_x_h4_4) + (r_MatrixA_7_5 * r_MPC_x_h4_5) + (r_MatrixA_7_6 * r_MPC_x_h4_6) + (r_MatrixA_7_7 * r_MPC_x_h4_7) + (r_MatrixA_7_8 * r_MPC_x_h4_8)) + ((r_MatrixB_7_1 * r_MPC_u_h4_1) + (r_MatrixB_7_2 * r_MPC_u_h4_2) + (r_MatrixB_7_3 * r_MPC_u_h4_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aMPC_Traj_x[5, 7] := r_MPC_x_h5_7;
r_MPC_x_h5_8 := ((r_MatrixA_8_1 * r_MPC_x_h4_1) + (r_MatrixA_8_2 * r_MPC_x_h4_2) + (r_MatrixA_8_3 * r_MPC_x_h4_3) + (r_MatrixA_8_4 * r_MPC_x_h4_4) + (r_MatrixA_8_5 * r_MPC_x_h4_5) + (r_MatrixA_8_6 * r_MPC_x_h4_6) + (r_MatrixA_8_7 * r_MPC_x_h4_7) + (r_MatrixA_8_8 * r_MPC_x_h4_8)) + ((r_MatrixB_8_1 * r_MPC_u_h4_1) + (r_MatrixB_8_2 * r_MPC_u_h4_2) + (r_MatrixB_8_3 * r_MPC_u_h4_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aMPC_Traj_x[5, 8] := r_MPC_x_h5_8;

(* Forward State Propagation from Stage h = 5 to Stage h = 6 *)
r_MPC_x_h6_1 := ((r_MatrixA_1_1 * r_MPC_x_h5_1) + (r_MatrixA_1_2 * r_MPC_x_h5_2) + (r_MatrixA_1_3 * r_MPC_x_h5_3) + (r_MatrixA_1_4 * r_MPC_x_h5_4) + (r_MatrixA_1_5 * r_MPC_x_h5_5) + (r_MatrixA_1_6 * r_MPC_x_h5_6) + (r_MatrixA_1_7 * r_MPC_x_h5_7) + (r_MatrixA_1_8 * r_MPC_x_h5_8)) + ((r_MatrixB_1_1 * r_MPC_u_h5_1) + (r_MatrixB_1_2 * r_MPC_u_h5_2) + (r_MatrixB_1_3 * r_MPC_u_h5_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aMPC_Traj_x[6, 1] := r_MPC_x_h6_1;
r_MPC_x_h6_2 := ((r_MatrixA_2_1 * r_MPC_x_h5_1) + (r_MatrixA_2_2 * r_MPC_x_h5_2) + (r_MatrixA_2_3 * r_MPC_x_h5_3) + (r_MatrixA_2_4 * r_MPC_x_h5_4) + (r_MatrixA_2_5 * r_MPC_x_h5_5) + (r_MatrixA_2_6 * r_MPC_x_h5_6) + (r_MatrixA_2_7 * r_MPC_x_h5_7) + (r_MatrixA_2_8 * r_MPC_x_h5_8)) + ((r_MatrixB_2_1 * r_MPC_u_h5_1) + (r_MatrixB_2_2 * r_MPC_u_h5_2) + (r_MatrixB_2_3 * r_MPC_u_h5_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aMPC_Traj_x[6, 2] := r_MPC_x_h6_2;
r_MPC_x_h6_3 := ((r_MatrixA_3_1 * r_MPC_x_h5_1) + (r_MatrixA_3_2 * r_MPC_x_h5_2) + (r_MatrixA_3_3 * r_MPC_x_h5_3) + (r_MatrixA_3_4 * r_MPC_x_h5_4) + (r_MatrixA_3_5 * r_MPC_x_h5_5) + (r_MatrixA_3_6 * r_MPC_x_h5_6) + (r_MatrixA_3_7 * r_MPC_x_h5_7) + (r_MatrixA_3_8 * r_MPC_x_h5_8)) + ((r_MatrixB_3_1 * r_MPC_u_h5_1) + (r_MatrixB_3_2 * r_MPC_u_h5_2) + (r_MatrixB_3_3 * r_MPC_u_h5_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aMPC_Traj_x[6, 3] := r_MPC_x_h6_3;
r_MPC_x_h6_4 := ((r_MatrixA_4_1 * r_MPC_x_h5_1) + (r_MatrixA_4_2 * r_MPC_x_h5_2) + (r_MatrixA_4_3 * r_MPC_x_h5_3) + (r_MatrixA_4_4 * r_MPC_x_h5_4) + (r_MatrixA_4_5 * r_MPC_x_h5_5) + (r_MatrixA_4_6 * r_MPC_x_h5_6) + (r_MatrixA_4_7 * r_MPC_x_h5_7) + (r_MatrixA_4_8 * r_MPC_x_h5_8)) + ((r_MatrixB_4_1 * r_MPC_u_h5_1) + (r_MatrixB_4_2 * r_MPC_u_h5_2) + (r_MatrixB_4_3 * r_MPC_u_h5_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aMPC_Traj_x[6, 4] := r_MPC_x_h6_4;
r_MPC_x_h6_5 := ((r_MatrixA_5_1 * r_MPC_x_h5_1) + (r_MatrixA_5_2 * r_MPC_x_h5_2) + (r_MatrixA_5_3 * r_MPC_x_h5_3) + (r_MatrixA_5_4 * r_MPC_x_h5_4) + (r_MatrixA_5_5 * r_MPC_x_h5_5) + (r_MatrixA_5_6 * r_MPC_x_h5_6) + (r_MatrixA_5_7 * r_MPC_x_h5_7) + (r_MatrixA_5_8 * r_MPC_x_h5_8)) + ((r_MatrixB_5_1 * r_MPC_u_h5_1) + (r_MatrixB_5_2 * r_MPC_u_h5_2) + (r_MatrixB_5_3 * r_MPC_u_h5_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aMPC_Traj_x[6, 5] := r_MPC_x_h6_5;
r_MPC_x_h6_6 := ((r_MatrixA_6_1 * r_MPC_x_h5_1) + (r_MatrixA_6_2 * r_MPC_x_h5_2) + (r_MatrixA_6_3 * r_MPC_x_h5_3) + (r_MatrixA_6_4 * r_MPC_x_h5_4) + (r_MatrixA_6_5 * r_MPC_x_h5_5) + (r_MatrixA_6_6 * r_MPC_x_h5_6) + (r_MatrixA_6_7 * r_MPC_x_h5_7) + (r_MatrixA_6_8 * r_MPC_x_h5_8)) + ((r_MatrixB_6_1 * r_MPC_u_h5_1) + (r_MatrixB_6_2 * r_MPC_u_h5_2) + (r_MatrixB_6_3 * r_MPC_u_h5_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aMPC_Traj_x[6, 6] := r_MPC_x_h6_6;
r_MPC_x_h6_7 := ((r_MatrixA_7_1 * r_MPC_x_h5_1) + (r_MatrixA_7_2 * r_MPC_x_h5_2) + (r_MatrixA_7_3 * r_MPC_x_h5_3) + (r_MatrixA_7_4 * r_MPC_x_h5_4) + (r_MatrixA_7_5 * r_MPC_x_h5_5) + (r_MatrixA_7_6 * r_MPC_x_h5_6) + (r_MatrixA_7_7 * r_MPC_x_h5_7) + (r_MatrixA_7_8 * r_MPC_x_h5_8)) + ((r_MatrixB_7_1 * r_MPC_u_h5_1) + (r_MatrixB_7_2 * r_MPC_u_h5_2) + (r_MatrixB_7_3 * r_MPC_u_h5_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aMPC_Traj_x[6, 7] := r_MPC_x_h6_7;
r_MPC_x_h6_8 := ((r_MatrixA_8_1 * r_MPC_x_h5_1) + (r_MatrixA_8_2 * r_MPC_x_h5_2) + (r_MatrixA_8_3 * r_MPC_x_h5_3) + (r_MatrixA_8_4 * r_MPC_x_h5_4) + (r_MatrixA_8_5 * r_MPC_x_h5_5) + (r_MatrixA_8_6 * r_MPC_x_h5_6) + (r_MatrixA_8_7 * r_MPC_x_h5_7) + (r_MatrixA_8_8 * r_MPC_x_h5_8)) + ((r_MatrixB_8_1 * r_MPC_u_h5_1) + (r_MatrixB_8_2 * r_MPC_u_h5_2) + (r_MatrixB_8_3 * r_MPC_u_h5_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aMPC_Traj_x[6, 8] := r_MPC_x_h6_8;

(* Forward State Propagation from Stage h = 6 to Stage h = 7 *)
r_MPC_x_h7_1 := ((r_MatrixA_1_1 * r_MPC_x_h6_1) + (r_MatrixA_1_2 * r_MPC_x_h6_2) + (r_MatrixA_1_3 * r_MPC_x_h6_3) + (r_MatrixA_1_4 * r_MPC_x_h6_4) + (r_MatrixA_1_5 * r_MPC_x_h6_5) + (r_MatrixA_1_6 * r_MPC_x_h6_6) + (r_MatrixA_1_7 * r_MPC_x_h6_7) + (r_MatrixA_1_8 * r_MPC_x_h6_8)) + ((r_MatrixB_1_1 * r_MPC_u_h6_1) + (r_MatrixB_1_2 * r_MPC_u_h6_2) + (r_MatrixB_1_3 * r_MPC_u_h6_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aMPC_Traj_x[7, 1] := r_MPC_x_h7_1;
r_MPC_x_h7_2 := ((r_MatrixA_2_1 * r_MPC_x_h6_1) + (r_MatrixA_2_2 * r_MPC_x_h6_2) + (r_MatrixA_2_3 * r_MPC_x_h6_3) + (r_MatrixA_2_4 * r_MPC_x_h6_4) + (r_MatrixA_2_5 * r_MPC_x_h6_5) + (r_MatrixA_2_6 * r_MPC_x_h6_6) + (r_MatrixA_2_7 * r_MPC_x_h6_7) + (r_MatrixA_2_8 * r_MPC_x_h6_8)) + ((r_MatrixB_2_1 * r_MPC_u_h6_1) + (r_MatrixB_2_2 * r_MPC_u_h6_2) + (r_MatrixB_2_3 * r_MPC_u_h6_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aMPC_Traj_x[7, 2] := r_MPC_x_h7_2;
r_MPC_x_h7_3 := ((r_MatrixA_3_1 * r_MPC_x_h6_1) + (r_MatrixA_3_2 * r_MPC_x_h6_2) + (r_MatrixA_3_3 * r_MPC_x_h6_3) + (r_MatrixA_3_4 * r_MPC_x_h6_4) + (r_MatrixA_3_5 * r_MPC_x_h6_5) + (r_MatrixA_3_6 * r_MPC_x_h6_6) + (r_MatrixA_3_7 * r_MPC_x_h6_7) + (r_MatrixA_3_8 * r_MPC_x_h6_8)) + ((r_MatrixB_3_1 * r_MPC_u_h6_1) + (r_MatrixB_3_2 * r_MPC_u_h6_2) + (r_MatrixB_3_3 * r_MPC_u_h6_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aMPC_Traj_x[7, 3] := r_MPC_x_h7_3;
r_MPC_x_h7_4 := ((r_MatrixA_4_1 * r_MPC_x_h6_1) + (r_MatrixA_4_2 * r_MPC_x_h6_2) + (r_MatrixA_4_3 * r_MPC_x_h6_3) + (r_MatrixA_4_4 * r_MPC_x_h6_4) + (r_MatrixA_4_5 * r_MPC_x_h6_5) + (r_MatrixA_4_6 * r_MPC_x_h6_6) + (r_MatrixA_4_7 * r_MPC_x_h6_7) + (r_MatrixA_4_8 * r_MPC_x_h6_8)) + ((r_MatrixB_4_1 * r_MPC_u_h6_1) + (r_MatrixB_4_2 * r_MPC_u_h6_2) + (r_MatrixB_4_3 * r_MPC_u_h6_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aMPC_Traj_x[7, 4] := r_MPC_x_h7_4;
r_MPC_x_h7_5 := ((r_MatrixA_5_1 * r_MPC_x_h6_1) + (r_MatrixA_5_2 * r_MPC_x_h6_2) + (r_MatrixA_5_3 * r_MPC_x_h6_3) + (r_MatrixA_5_4 * r_MPC_x_h6_4) + (r_MatrixA_5_5 * r_MPC_x_h6_5) + (r_MatrixA_5_6 * r_MPC_x_h6_6) + (r_MatrixA_5_7 * r_MPC_x_h6_7) + (r_MatrixA_5_8 * r_MPC_x_h6_8)) + ((r_MatrixB_5_1 * r_MPC_u_h6_1) + (r_MatrixB_5_2 * r_MPC_u_h6_2) + (r_MatrixB_5_3 * r_MPC_u_h6_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aMPC_Traj_x[7, 5] := r_MPC_x_h7_5;
r_MPC_x_h7_6 := ((r_MatrixA_6_1 * r_MPC_x_h6_1) + (r_MatrixA_6_2 * r_MPC_x_h6_2) + (r_MatrixA_6_3 * r_MPC_x_h6_3) + (r_MatrixA_6_4 * r_MPC_x_h6_4) + (r_MatrixA_6_5 * r_MPC_x_h6_5) + (r_MatrixA_6_6 * r_MPC_x_h6_6) + (r_MatrixA_6_7 * r_MPC_x_h6_7) + (r_MatrixA_6_8 * r_MPC_x_h6_8)) + ((r_MatrixB_6_1 * r_MPC_u_h6_1) + (r_MatrixB_6_2 * r_MPC_u_h6_2) + (r_MatrixB_6_3 * r_MPC_u_h6_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aMPC_Traj_x[7, 6] := r_MPC_x_h7_6;
r_MPC_x_h7_7 := ((r_MatrixA_7_1 * r_MPC_x_h6_1) + (r_MatrixA_7_2 * r_MPC_x_h6_2) + (r_MatrixA_7_3 * r_MPC_x_h6_3) + (r_MatrixA_7_4 * r_MPC_x_h6_4) + (r_MatrixA_7_5 * r_MPC_x_h6_5) + (r_MatrixA_7_6 * r_MPC_x_h6_6) + (r_MatrixA_7_7 * r_MPC_x_h6_7) + (r_MatrixA_7_8 * r_MPC_x_h6_8)) + ((r_MatrixB_7_1 * r_MPC_u_h6_1) + (r_MatrixB_7_2 * r_MPC_u_h6_2) + (r_MatrixB_7_3 * r_MPC_u_h6_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aMPC_Traj_x[7, 7] := r_MPC_x_h7_7;
r_MPC_x_h7_8 := ((r_MatrixA_8_1 * r_MPC_x_h6_1) + (r_MatrixA_8_2 * r_MPC_x_h6_2) + (r_MatrixA_8_3 * r_MPC_x_h6_3) + (r_MatrixA_8_4 * r_MPC_x_h6_4) + (r_MatrixA_8_5 * r_MPC_x_h6_5) + (r_MatrixA_8_6 * r_MPC_x_h6_6) + (r_MatrixA_8_7 * r_MPC_x_h6_7) + (r_MatrixA_8_8 * r_MPC_x_h6_8)) + ((r_MatrixB_8_1 * r_MPC_u_h6_1) + (r_MatrixB_8_2 * r_MPC_u_h6_2) + (r_MatrixB_8_3 * r_MPC_u_h6_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aMPC_Traj_x[7, 8] := r_MPC_x_h7_8;

(* Forward State Propagation from Stage h = 7 to Stage h = 8 *)
r_MPC_x_h8_1 := ((r_MatrixA_1_1 * r_MPC_x_h7_1) + (r_MatrixA_1_2 * r_MPC_x_h7_2) + (r_MatrixA_1_3 * r_MPC_x_h7_3) + (r_MatrixA_1_4 * r_MPC_x_h7_4) + (r_MatrixA_1_5 * r_MPC_x_h7_5) + (r_MatrixA_1_6 * r_MPC_x_h7_6) + (r_MatrixA_1_7 * r_MPC_x_h7_7) + (r_MatrixA_1_8 * r_MPC_x_h7_8)) + ((r_MatrixB_1_1 * r_MPC_u_h7_1) + (r_MatrixB_1_2 * r_MPC_u_h7_2) + (r_MatrixB_1_3 * r_MPC_u_h7_3)) + ((r_MatrixE_1_1 * aDisturbance_d[1]) + (r_MatrixE_1_2 * aDisturbance_d[2]) + (r_MatrixE_1_3 * aDisturbance_d[3]) + (r_MatrixE_1_4 * aDisturbance_d[4]));
aMPC_Traj_x[8, 1] := r_MPC_x_h8_1;
r_MPC_x_h8_2 := ((r_MatrixA_2_1 * r_MPC_x_h7_1) + (r_MatrixA_2_2 * r_MPC_x_h7_2) + (r_MatrixA_2_3 * r_MPC_x_h7_3) + (r_MatrixA_2_4 * r_MPC_x_h7_4) + (r_MatrixA_2_5 * r_MPC_x_h7_5) + (r_MatrixA_2_6 * r_MPC_x_h7_6) + (r_MatrixA_2_7 * r_MPC_x_h7_7) + (r_MatrixA_2_8 * r_MPC_x_h7_8)) + ((r_MatrixB_2_1 * r_MPC_u_h7_1) + (r_MatrixB_2_2 * r_MPC_u_h7_2) + (r_MatrixB_2_3 * r_MPC_u_h7_3)) + ((r_MatrixE_2_1 * aDisturbance_d[1]) + (r_MatrixE_2_2 * aDisturbance_d[2]) + (r_MatrixE_2_3 * aDisturbance_d[3]) + (r_MatrixE_2_4 * aDisturbance_d[4]));
aMPC_Traj_x[8, 2] := r_MPC_x_h8_2;
r_MPC_x_h8_3 := ((r_MatrixA_3_1 * r_MPC_x_h7_1) + (r_MatrixA_3_2 * r_MPC_x_h7_2) + (r_MatrixA_3_3 * r_MPC_x_h7_3) + (r_MatrixA_3_4 * r_MPC_x_h7_4) + (r_MatrixA_3_5 * r_MPC_x_h7_5) + (r_MatrixA_3_6 * r_MPC_x_h7_6) + (r_MatrixA_3_7 * r_MPC_x_h7_7) + (r_MatrixA_3_8 * r_MPC_x_h7_8)) + ((r_MatrixB_3_1 * r_MPC_u_h7_1) + (r_MatrixB_3_2 * r_MPC_u_h7_2) + (r_MatrixB_3_3 * r_MPC_u_h7_3)) + ((r_MatrixE_3_1 * aDisturbance_d[1]) + (r_MatrixE_3_2 * aDisturbance_d[2]) + (r_MatrixE_3_3 * aDisturbance_d[3]) + (r_MatrixE_3_4 * aDisturbance_d[4]));
aMPC_Traj_x[8, 3] := r_MPC_x_h8_3;
r_MPC_x_h8_4 := ((r_MatrixA_4_1 * r_MPC_x_h7_1) + (r_MatrixA_4_2 * r_MPC_x_h7_2) + (r_MatrixA_4_3 * r_MPC_x_h7_3) + (r_MatrixA_4_4 * r_MPC_x_h7_4) + (r_MatrixA_4_5 * r_MPC_x_h7_5) + (r_MatrixA_4_6 * r_MPC_x_h7_6) + (r_MatrixA_4_7 * r_MPC_x_h7_7) + (r_MatrixA_4_8 * r_MPC_x_h7_8)) + ((r_MatrixB_4_1 * r_MPC_u_h7_1) + (r_MatrixB_4_2 * r_MPC_u_h7_2) + (r_MatrixB_4_3 * r_MPC_u_h7_3)) + ((r_MatrixE_4_1 * aDisturbance_d[1]) + (r_MatrixE_4_2 * aDisturbance_d[2]) + (r_MatrixE_4_3 * aDisturbance_d[3]) + (r_MatrixE_4_4 * aDisturbance_d[4]));
aMPC_Traj_x[8, 4] := r_MPC_x_h8_4;
r_MPC_x_h8_5 := ((r_MatrixA_5_1 * r_MPC_x_h7_1) + (r_MatrixA_5_2 * r_MPC_x_h7_2) + (r_MatrixA_5_3 * r_MPC_x_h7_3) + (r_MatrixA_5_4 * r_MPC_x_h7_4) + (r_MatrixA_5_5 * r_MPC_x_h7_5) + (r_MatrixA_5_6 * r_MPC_x_h7_6) + (r_MatrixA_5_7 * r_MPC_x_h7_7) + (r_MatrixA_5_8 * r_MPC_x_h7_8)) + ((r_MatrixB_5_1 * r_MPC_u_h7_1) + (r_MatrixB_5_2 * r_MPC_u_h7_2) + (r_MatrixB_5_3 * r_MPC_u_h7_3)) + ((r_MatrixE_5_1 * aDisturbance_d[1]) + (r_MatrixE_5_2 * aDisturbance_d[2]) + (r_MatrixE_5_3 * aDisturbance_d[3]) + (r_MatrixE_5_4 * aDisturbance_d[4]));
aMPC_Traj_x[8, 5] := r_MPC_x_h8_5;
r_MPC_x_h8_6 := ((r_MatrixA_6_1 * r_MPC_x_h7_1) + (r_MatrixA_6_2 * r_MPC_x_h7_2) + (r_MatrixA_6_3 * r_MPC_x_h7_3) + (r_MatrixA_6_4 * r_MPC_x_h7_4) + (r_MatrixA_6_5 * r_MPC_x_h7_5) + (r_MatrixA_6_6 * r_MPC_x_h7_6) + (r_MatrixA_6_7 * r_MPC_x_h7_7) + (r_MatrixA_6_8 * r_MPC_x_h7_8)) + ((r_MatrixB_6_1 * r_MPC_u_h7_1) + (r_MatrixB_6_2 * r_MPC_u_h7_2) + (r_MatrixB_6_3 * r_MPC_u_h7_3)) + ((r_MatrixE_6_1 * aDisturbance_d[1]) + (r_MatrixE_6_2 * aDisturbance_d[2]) + (r_MatrixE_6_3 * aDisturbance_d[3]) + (r_MatrixE_6_4 * aDisturbance_d[4]));
aMPC_Traj_x[8, 6] := r_MPC_x_h8_6;
r_MPC_x_h8_7 := ((r_MatrixA_7_1 * r_MPC_x_h7_1) + (r_MatrixA_7_2 * r_MPC_x_h7_2) + (r_MatrixA_7_3 * r_MPC_x_h7_3) + (r_MatrixA_7_4 * r_MPC_x_h7_4) + (r_MatrixA_7_5 * r_MPC_x_h7_5) + (r_MatrixA_7_6 * r_MPC_x_h7_6) + (r_MatrixA_7_7 * r_MPC_x_h7_7) + (r_MatrixA_7_8 * r_MPC_x_h7_8)) + ((r_MatrixB_7_1 * r_MPC_u_h7_1) + (r_MatrixB_7_2 * r_MPC_u_h7_2) + (r_MatrixB_7_3 * r_MPC_u_h7_3)) + ((r_MatrixE_7_1 * aDisturbance_d[1]) + (r_MatrixE_7_2 * aDisturbance_d[2]) + (r_MatrixE_7_3 * aDisturbance_d[3]) + (r_MatrixE_7_4 * aDisturbance_d[4]));
aMPC_Traj_x[8, 7] := r_MPC_x_h8_7;
r_MPC_x_h8_8 := ((r_MatrixA_8_1 * r_MPC_x_h7_1) + (r_MatrixA_8_2 * r_MPC_x_h7_2) + (r_MatrixA_8_3 * r_MPC_x_h7_3) + (r_MatrixA_8_4 * r_MPC_x_h7_4) + (r_MatrixA_8_5 * r_MPC_x_h7_5) + (r_MatrixA_8_6 * r_MPC_x_h7_6) + (r_MatrixA_8_7 * r_MPC_x_h7_7) + (r_MatrixA_8_8 * r_MPC_x_h7_8)) + ((r_MatrixB_8_1 * r_MPC_u_h7_1) + (r_MatrixB_8_2 * r_MPC_u_h7_2) + (r_MatrixB_8_3 * r_MPC_u_h7_3)) + ((r_MatrixE_8_1 * aDisturbance_d[1]) + (r_MatrixE_8_2 * aDisturbance_d[2]) + (r_MatrixE_8_3 * aDisturbance_d[3]) + (r_MatrixE_8_4 * aDisturbance_d[4]));
aMPC_Traj_x[8, 8] := r_MPC_x_h8_8;

(* ==================== STEP 3.3: QUADRATIC OBJECTIVE COST EVALUATION ==================== *)
rMPC_Cost_State := 0.0;
rMPC_Cost_Effort := 0.0;
rMPC_Cost_Slew := 0.0;

(* Stage h = 0 Tracking Error & Actuator Penalties *)
rTempCalc1 := r_MPC_x_h0_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h0_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h0_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h0_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h0_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h0_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h0_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h0_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_1 * r_MPC_u_h0_1 * r_MPC_u_h0_1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_2 * r_MPC_u_h0_2 * r_MPC_u_h0_2);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_3 * r_MPC_u_h0_3 * r_MPC_u_h0_3);

(* Stage h = 1 Tracking Error & Actuator Penalties *)
rTempCalc1 := r_MPC_x_h1_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h1_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h1_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h1_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h1_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h1_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h1_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h1_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_1 * r_MPC_u_h1_1 * r_MPC_u_h1_1);
rTempDiff1 := r_MPC_u_h1_1 - r_MPC_u_h0_1;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_1 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_2 * r_MPC_u_h1_2 * r_MPC_u_h1_2);
rTempDiff1 := r_MPC_u_h1_2 - r_MPC_u_h0_2;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_2 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_3 * r_MPC_u_h1_3 * r_MPC_u_h1_3);
rTempDiff1 := r_MPC_u_h1_3 - r_MPC_u_h0_3;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_3 * rTempDiff1 * rTempDiff1);

(* Stage h = 2 Tracking Error & Actuator Penalties *)
rTempCalc1 := r_MPC_x_h2_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h2_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h2_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h2_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h2_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h2_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h2_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h2_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_1 * r_MPC_u_h2_1 * r_MPC_u_h2_1);
rTempDiff1 := r_MPC_u_h2_1 - r_MPC_u_h1_1;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_1 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_2 * r_MPC_u_h2_2 * r_MPC_u_h2_2);
rTempDiff1 := r_MPC_u_h2_2 - r_MPC_u_h1_2;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_2 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_3 * r_MPC_u_h2_3 * r_MPC_u_h2_3);
rTempDiff1 := r_MPC_u_h2_3 - r_MPC_u_h1_3;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_3 * rTempDiff1 * rTempDiff1);

(* Stage h = 3 Tracking Error & Actuator Penalties *)
rTempCalc1 := r_MPC_x_h3_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h3_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h3_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h3_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h3_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h3_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h3_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h3_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_1 * r_MPC_u_h3_1 * r_MPC_u_h3_1);
rTempDiff1 := r_MPC_u_h3_1 - r_MPC_u_h2_1;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_1 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_2 * r_MPC_u_h3_2 * r_MPC_u_h3_2);
rTempDiff1 := r_MPC_u_h3_2 - r_MPC_u_h2_2;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_2 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_3 * r_MPC_u_h3_3 * r_MPC_u_h3_3);
rTempDiff1 := r_MPC_u_h3_3 - r_MPC_u_h2_3;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_3 * rTempDiff1 * rTempDiff1);

(* Stage h = 4 Tracking Error & Actuator Penalties *)
rTempCalc1 := r_MPC_x_h4_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h4_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h4_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h4_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h4_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h4_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h4_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h4_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_1 * r_MPC_u_h4_1 * r_MPC_u_h4_1);
rTempDiff1 := r_MPC_u_h4_1 - r_MPC_u_h3_1;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_1 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_2 * r_MPC_u_h4_2 * r_MPC_u_h4_2);
rTempDiff1 := r_MPC_u_h4_2 - r_MPC_u_h3_2;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_2 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_3 * r_MPC_u_h4_3 * r_MPC_u_h4_3);
rTempDiff1 := r_MPC_u_h4_3 - r_MPC_u_h3_3;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_3 * rTempDiff1 * rTempDiff1);

(* Stage h = 5 Tracking Error & Actuator Penalties *)
rTempCalc1 := r_MPC_x_h5_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h5_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h5_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h5_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h5_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h5_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h5_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h5_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_1 * r_MPC_u_h5_1 * r_MPC_u_h5_1);
rTempDiff1 := r_MPC_u_h5_1 - r_MPC_u_h4_1;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_1 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_2 * r_MPC_u_h5_2 * r_MPC_u_h5_2);
rTempDiff1 := r_MPC_u_h5_2 - r_MPC_u_h4_2;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_2 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_3 * r_MPC_u_h5_3 * r_MPC_u_h5_3);
rTempDiff1 := r_MPC_u_h5_3 - r_MPC_u_h4_3;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_3 * rTempDiff1 * rTempDiff1);

(* Stage h = 6 Tracking Error & Actuator Penalties *)
rTempCalc1 := r_MPC_x_h6_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h6_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h6_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h6_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h6_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h6_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h6_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h6_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_1 * r_MPC_u_h6_1 * r_MPC_u_h6_1);
rTempDiff1 := r_MPC_u_h6_1 - r_MPC_u_h5_1;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_1 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_2 * r_MPC_u_h6_2 * r_MPC_u_h6_2);
rTempDiff1 := r_MPC_u_h6_2 - r_MPC_u_h5_2;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_2 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_3 * r_MPC_u_h6_3 * r_MPC_u_h6_3);
rTempDiff1 := r_MPC_u_h6_3 - r_MPC_u_h5_3;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_3 * rTempDiff1 * rTempDiff1);

(* Stage h = 7 Tracking Error & Actuator Penalties *)
rTempCalc1 := r_MPC_x_h7_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h7_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h7_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h7_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h7_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h7_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h7_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h7_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagQ_StateCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_1 * r_MPC_u_h7_1 * r_MPC_u_h7_1);
rTempDiff1 := r_MPC_u_h7_1 - r_MPC_u_h6_1;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_1 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_2 * r_MPC_u_h7_2 * r_MPC_u_h7_2);
rTempDiff1 := r_MPC_u_h7_2 - r_MPC_u_h6_2;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_2 * rTempDiff1 * rTempDiff1);
rMPC_Cost_Effort := rMPC_Cost_Effort + (r_DiagR_ActuatorCost_3 * r_MPC_u_h7_3 * r_MPC_u_h7_3);
rTempDiff1 := r_MPC_u_h7_3 - r_MPC_u_h6_3;
rMPC_Cost_Slew := rMPC_Cost_Slew + (r_DiagS_SlewCost_3 * rTempDiff1 * rTempDiff1);

(* Terminal Stage h = 8 Quadratic Cost Penalty *)
rTempCalc1 := r_MPC_x_h8_1 - aMPC_Setpoint_x[1];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_1 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h8_2 - aMPC_Setpoint_x[2];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_2 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h8_3 - aMPC_Setpoint_x[3];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_3 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h8_4 - aMPC_Setpoint_x[4];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_4 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h8_5 - aMPC_Setpoint_x[5];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_5 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h8_6 - aMPC_Setpoint_x[6];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_6 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h8_7 - aMPC_Setpoint_x[7];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_7 * rTempCalc1 * rTempCalc1);
rTempCalc1 := r_MPC_x_h8_8 - aMPC_Setpoint_x[8];
rMPC_Cost_State := rMPC_Cost_State + (r_DiagP_TerminalCost_8 * rTempCalc1 * rTempCalc1);
rMPC_Cost_J := rMPC_Cost_State + rMPC_Cost_Effort + rMPC_Cost_Slew;

(* ==================== STEP 3.4: BACKWARD ADJOINT COSTATE RECURSION ==================== *)
(* Terminal Horizon Step h = 7 Costate Initialization: lambda_7 = P * (x_8 - x_ref) *)
r_MPC_lambda_h7_1 := r_DiagP_TerminalCost_1 * (r_MPC_x_h8_1 - aMPC_Setpoint_x[1]);
r_MPC_lambda_h7_2 := r_DiagP_TerminalCost_2 * (r_MPC_x_h8_2 - aMPC_Setpoint_x[2]);
r_MPC_lambda_h7_3 := r_DiagP_TerminalCost_3 * (r_MPC_x_h8_3 - aMPC_Setpoint_x[3]);
r_MPC_lambda_h7_4 := r_DiagP_TerminalCost_4 * (r_MPC_x_h8_4 - aMPC_Setpoint_x[4]);
r_MPC_lambda_h7_5 := r_DiagP_TerminalCost_5 * (r_MPC_x_h8_5 - aMPC_Setpoint_x[5]);
r_MPC_lambda_h7_6 := r_DiagP_TerminalCost_6 * (r_MPC_x_h8_6 - aMPC_Setpoint_x[6]);
r_MPC_lambda_h7_7 := r_DiagP_TerminalCost_7 * (r_MPC_x_h8_7 - aMPC_Setpoint_x[7]);
r_MPC_lambda_h7_8 := r_DiagP_TerminalCost_8 * (r_MPC_x_h8_8 - aMPC_Setpoint_x[8]);

(* Backward Adjoint Costate Propagation from Stage 7 to Stage 6 *)
r_MPC_lambda_h6_1 := (r_DiagQ_StateCost_1 * (r_MPC_x_h7_1 - aMPC_Setpoint_x[1])) + ((r_MatrixA_1_1 * r_MPC_lambda_h7_1) + (r_MatrixA_2_1 * r_MPC_lambda_h7_2) + (r_MatrixA_3_1 * r_MPC_lambda_h7_3) + (r_MatrixA_4_1 * r_MPC_lambda_h7_4) + (r_MatrixA_5_1 * r_MPC_lambda_h7_5) + (r_MatrixA_6_1 * r_MPC_lambda_h7_6) + (r_MatrixA_7_1 * r_MPC_lambda_h7_7) + (r_MatrixA_8_1 * r_MPC_lambda_h7_8));
r_MPC_lambda_h6_2 := (r_DiagQ_StateCost_2 * (r_MPC_x_h7_2 - aMPC_Setpoint_x[2])) + ((r_MatrixA_1_2 * r_MPC_lambda_h7_1) + (r_MatrixA_2_2 * r_MPC_lambda_h7_2) + (r_MatrixA_3_2 * r_MPC_lambda_h7_3) + (r_MatrixA_4_2 * r_MPC_lambda_h7_4) + (r_MatrixA_5_2 * r_MPC_lambda_h7_5) + (r_MatrixA_6_2 * r_MPC_lambda_h7_6) + (r_MatrixA_7_2 * r_MPC_lambda_h7_7) + (r_MatrixA_8_2 * r_MPC_lambda_h7_8));
r_MPC_lambda_h6_3 := (r_DiagQ_StateCost_3 * (r_MPC_x_h7_3 - aMPC_Setpoint_x[3])) + ((r_MatrixA_1_3 * r_MPC_lambda_h7_1) + (r_MatrixA_2_3 * r_MPC_lambda_h7_2) + (r_MatrixA_3_3 * r_MPC_lambda_h7_3) + (r_MatrixA_4_3 * r_MPC_lambda_h7_4) + (r_MatrixA_5_3 * r_MPC_lambda_h7_5) + (r_MatrixA_6_3 * r_MPC_lambda_h7_6) + (r_MatrixA_7_3 * r_MPC_lambda_h7_7) + (r_MatrixA_8_3 * r_MPC_lambda_h7_8));
r_MPC_lambda_h6_4 := (r_DiagQ_StateCost_4 * (r_MPC_x_h7_4 - aMPC_Setpoint_x[4])) + ((r_MatrixA_1_4 * r_MPC_lambda_h7_1) + (r_MatrixA_2_4 * r_MPC_lambda_h7_2) + (r_MatrixA_3_4 * r_MPC_lambda_h7_3) + (r_MatrixA_4_4 * r_MPC_lambda_h7_4) + (r_MatrixA_5_4 * r_MPC_lambda_h7_5) + (r_MatrixA_6_4 * r_MPC_lambda_h7_6) + (r_MatrixA_7_4 * r_MPC_lambda_h7_7) + (r_MatrixA_8_4 * r_MPC_lambda_h7_8));
r_MPC_lambda_h6_5 := (r_DiagQ_StateCost_5 * (r_MPC_x_h7_5 - aMPC_Setpoint_x[5])) + ((r_MatrixA_1_5 * r_MPC_lambda_h7_1) + (r_MatrixA_2_5 * r_MPC_lambda_h7_2) + (r_MatrixA_3_5 * r_MPC_lambda_h7_3) + (r_MatrixA_4_5 * r_MPC_lambda_h7_4) + (r_MatrixA_5_5 * r_MPC_lambda_h7_5) + (r_MatrixA_6_5 * r_MPC_lambda_h7_6) + (r_MatrixA_7_5 * r_MPC_lambda_h7_7) + (r_MatrixA_8_5 * r_MPC_lambda_h7_8));
r_MPC_lambda_h6_6 := (r_DiagQ_StateCost_6 * (r_MPC_x_h7_6 - aMPC_Setpoint_x[6])) + ((r_MatrixA_1_6 * r_MPC_lambda_h7_1) + (r_MatrixA_2_6 * r_MPC_lambda_h7_2) + (r_MatrixA_3_6 * r_MPC_lambda_h7_3) + (r_MatrixA_4_6 * r_MPC_lambda_h7_4) + (r_MatrixA_5_6 * r_MPC_lambda_h7_5) + (r_MatrixA_6_6 * r_MPC_lambda_h7_6) + (r_MatrixA_7_6 * r_MPC_lambda_h7_7) + (r_MatrixA_8_6 * r_MPC_lambda_h7_8));
r_MPC_lambda_h6_7 := (r_DiagQ_StateCost_7 * (r_MPC_x_h7_7 - aMPC_Setpoint_x[7])) + ((r_MatrixA_1_7 * r_MPC_lambda_h7_1) + (r_MatrixA_2_7 * r_MPC_lambda_h7_2) + (r_MatrixA_3_7 * r_MPC_lambda_h7_3) + (r_MatrixA_4_7 * r_MPC_lambda_h7_4) + (r_MatrixA_5_7 * r_MPC_lambda_h7_5) + (r_MatrixA_6_7 * r_MPC_lambda_h7_6) + (r_MatrixA_7_7 * r_MPC_lambda_h7_7) + (r_MatrixA_8_7 * r_MPC_lambda_h7_8));
r_MPC_lambda_h6_8 := (r_DiagQ_StateCost_8 * (r_MPC_x_h7_8 - aMPC_Setpoint_x[8])) + ((r_MatrixA_1_8 * r_MPC_lambda_h7_1) + (r_MatrixA_2_8 * r_MPC_lambda_h7_2) + (r_MatrixA_3_8 * r_MPC_lambda_h7_3) + (r_MatrixA_4_8 * r_MPC_lambda_h7_4) + (r_MatrixA_5_8 * r_MPC_lambda_h7_5) + (r_MatrixA_6_8 * r_MPC_lambda_h7_6) + (r_MatrixA_7_8 * r_MPC_lambda_h7_7) + (r_MatrixA_8_8 * r_MPC_lambda_h7_8));

(* Backward Adjoint Costate Propagation from Stage 6 to Stage 5 *)
r_MPC_lambda_h5_1 := (r_DiagQ_StateCost_1 * (r_MPC_x_h6_1 - aMPC_Setpoint_x[1])) + ((r_MatrixA_1_1 * r_MPC_lambda_h6_1) + (r_MatrixA_2_1 * r_MPC_lambda_h6_2) + (r_MatrixA_3_1 * r_MPC_lambda_h6_3) + (r_MatrixA_4_1 * r_MPC_lambda_h6_4) + (r_MatrixA_5_1 * r_MPC_lambda_h6_5) + (r_MatrixA_6_1 * r_MPC_lambda_h6_6) + (r_MatrixA_7_1 * r_MPC_lambda_h6_7) + (r_MatrixA_8_1 * r_MPC_lambda_h6_8));
r_MPC_lambda_h5_2 := (r_DiagQ_StateCost_2 * (r_MPC_x_h6_2 - aMPC_Setpoint_x[2])) + ((r_MatrixA_1_2 * r_MPC_lambda_h6_1) + (r_MatrixA_2_2 * r_MPC_lambda_h6_2) + (r_MatrixA_3_2 * r_MPC_lambda_h6_3) + (r_MatrixA_4_2 * r_MPC_lambda_h6_4) + (r_MatrixA_5_2 * r_MPC_lambda_h6_5) + (r_MatrixA_6_2 * r_MPC_lambda_h6_6) + (r_MatrixA_7_2 * r_MPC_lambda_h6_7) + (r_MatrixA_8_2 * r_MPC_lambda_h6_8));
r_MPC_lambda_h5_3 := (r_DiagQ_StateCost_3 * (r_MPC_x_h6_3 - aMPC_Setpoint_x[3])) + ((r_MatrixA_1_3 * r_MPC_lambda_h6_1) + (r_MatrixA_2_3 * r_MPC_lambda_h6_2) + (r_MatrixA_3_3 * r_MPC_lambda_h6_3) + (r_MatrixA_4_3 * r_MPC_lambda_h6_4) + (r_MatrixA_5_3 * r_MPC_lambda_h6_5) + (r_MatrixA_6_3 * r_MPC_lambda_h6_6) + (r_MatrixA_7_3 * r_MPC_lambda_h6_7) + (r_MatrixA_8_3 * r_MPC_lambda_h6_8));
r_MPC_lambda_h5_4 := (r_DiagQ_StateCost_4 * (r_MPC_x_h6_4 - aMPC_Setpoint_x[4])) + ((r_MatrixA_1_4 * r_MPC_lambda_h6_1) + (r_MatrixA_2_4 * r_MPC_lambda_h6_2) + (r_MatrixA_3_4 * r_MPC_lambda_h6_3) + (r_MatrixA_4_4 * r_MPC_lambda_h6_4) + (r_MatrixA_5_4 * r_MPC_lambda_h6_5) + (r_MatrixA_6_4 * r_MPC_lambda_h6_6) + (r_MatrixA_7_4 * r_MPC_lambda_h6_7) + (r_MatrixA_8_4 * r_MPC_lambda_h6_8));
r_MPC_lambda_h5_5 := (r_DiagQ_StateCost_5 * (r_MPC_x_h6_5 - aMPC_Setpoint_x[5])) + ((r_MatrixA_1_5 * r_MPC_lambda_h6_1) + (r_MatrixA_2_5 * r_MPC_lambda_h6_2) + (r_MatrixA_3_5 * r_MPC_lambda_h6_3) + (r_MatrixA_4_5 * r_MPC_lambda_h6_4) + (r_MatrixA_5_5 * r_MPC_lambda_h6_5) + (r_MatrixA_6_5 * r_MPC_lambda_h6_6) + (r_MatrixA_7_5 * r_MPC_lambda_h6_7) + (r_MatrixA_8_5 * r_MPC_lambda_h6_8));
r_MPC_lambda_h5_6 := (r_DiagQ_StateCost_6 * (r_MPC_x_h6_6 - aMPC_Setpoint_x[6])) + ((r_MatrixA_1_6 * r_MPC_lambda_h6_1) + (r_MatrixA_2_6 * r_MPC_lambda_h6_2) + (r_MatrixA_3_6 * r_MPC_lambda_h6_3) + (r_MatrixA_4_6 * r_MPC_lambda_h6_4) + (r_MatrixA_5_6 * r_MPC_lambda_h6_5) + (r_MatrixA_6_6 * r_MPC_lambda_h6_6) + (r_MatrixA_7_6 * r_MPC_lambda_h6_7) + (r_MatrixA_8_6 * r_MPC_lambda_h6_8));
r_MPC_lambda_h5_7 := (r_DiagQ_StateCost_7 * (r_MPC_x_h6_7 - aMPC_Setpoint_x[7])) + ((r_MatrixA_1_7 * r_MPC_lambda_h6_1) + (r_MatrixA_2_7 * r_MPC_lambda_h6_2) + (r_MatrixA_3_7 * r_MPC_lambda_h6_3) + (r_MatrixA_4_7 * r_MPC_lambda_h6_4) + (r_MatrixA_5_7 * r_MPC_lambda_h6_5) + (r_MatrixA_6_7 * r_MPC_lambda_h6_6) + (r_MatrixA_7_7 * r_MPC_lambda_h6_7) + (r_MatrixA_8_7 * r_MPC_lambda_h6_8));
r_MPC_lambda_h5_8 := (r_DiagQ_StateCost_8 * (r_MPC_x_h6_8 - aMPC_Setpoint_x[8])) + ((r_MatrixA_1_8 * r_MPC_lambda_h6_1) + (r_MatrixA_2_8 * r_MPC_lambda_h6_2) + (r_MatrixA_3_8 * r_MPC_lambda_h6_3) + (r_MatrixA_4_8 * r_MPC_lambda_h6_4) + (r_MatrixA_5_8 * r_MPC_lambda_h6_5) + (r_MatrixA_6_8 * r_MPC_lambda_h6_6) + (r_MatrixA_7_8 * r_MPC_lambda_h6_7) + (r_MatrixA_8_8 * r_MPC_lambda_h6_8));

(* Backward Adjoint Costate Propagation from Stage 5 to Stage 4 *)
r_MPC_lambda_h4_1 := (r_DiagQ_StateCost_1 * (r_MPC_x_h5_1 - aMPC_Setpoint_x[1])) + ((r_MatrixA_1_1 * r_MPC_lambda_h5_1) + (r_MatrixA_2_1 * r_MPC_lambda_h5_2) + (r_MatrixA_3_1 * r_MPC_lambda_h5_3) + (r_MatrixA_4_1 * r_MPC_lambda_h5_4) + (r_MatrixA_5_1 * r_MPC_lambda_h5_5) + (r_MatrixA_6_1 * r_MPC_lambda_h5_6) + (r_MatrixA_7_1 * r_MPC_lambda_h5_7) + (r_MatrixA_8_1 * r_MPC_lambda_h5_8));
r_MPC_lambda_h4_2 := (r_DiagQ_StateCost_2 * (r_MPC_x_h5_2 - aMPC_Setpoint_x[2])) + ((r_MatrixA_1_2 * r_MPC_lambda_h5_1) + (r_MatrixA_2_2 * r_MPC_lambda_h5_2) + (r_MatrixA_3_2 * r_MPC_lambda_h5_3) + (r_MatrixA_4_2 * r_MPC_lambda_h5_4) + (r_MatrixA_5_2 * r_MPC_lambda_h5_5) + (r_MatrixA_6_2 * r_MPC_lambda_h5_6) + (r_MatrixA_7_2 * r_MPC_lambda_h5_7) + (r_MatrixA_8_2 * r_MPC_lambda_h5_8));
r_MPC_lambda_h4_3 := (r_DiagQ_StateCost_3 * (r_MPC_x_h5_3 - aMPC_Setpoint_x[3])) + ((r_MatrixA_1_3 * r_MPC_lambda_h5_1) + (r_MatrixA_2_3 * r_MPC_lambda_h5_2) + (r_MatrixA_3_3 * r_MPC_lambda_h5_3) + (r_MatrixA_4_3 * r_MPC_lambda_h5_4) + (r_MatrixA_5_3 * r_MPC_lambda_h5_5) + (r_MatrixA_6_3 * r_MPC_lambda_h5_6) + (r_MatrixA_7_3 * r_MPC_lambda_h5_7) + (r_MatrixA_8_3 * r_MPC_lambda_h5_8));
r_MPC_lambda_h4_4 := (r_DiagQ_StateCost_4 * (r_MPC_x_h5_4 - aMPC_Setpoint_x[4])) + ((r_MatrixA_1_4 * r_MPC_lambda_h5_1) + (r_MatrixA_2_4 * r_MPC_lambda_h5_2) + (r_MatrixA_3_4 * r_MPC_lambda_h5_3) + (r_MatrixA_4_4 * r_MPC_lambda_h5_4) + (r_MatrixA_5_4 * r_MPC_lambda_h5_5) + (r_MatrixA_6_4 * r_MPC_lambda_h5_6) + (r_MatrixA_7_4 * r_MPC_lambda_h5_7) + (r_MatrixA_8_4 * r_MPC_lambda_h5_8));
r_MPC_lambda_h4_5 := (r_DiagQ_StateCost_5 * (r_MPC_x_h5_5 - aMPC_Setpoint_x[5])) + ((r_MatrixA_1_5 * r_MPC_lambda_h5_1) + (r_MatrixA_2_5 * r_MPC_lambda_h5_2) + (r_MatrixA_3_5 * r_MPC_lambda_h5_3) + (r_MatrixA_4_5 * r_MPC_lambda_h5_4) + (r_MatrixA_5_5 * r_MPC_lambda_h5_5) + (r_MatrixA_6_5 * r_MPC_lambda_h5_6) + (r_MatrixA_7_5 * r_MPC_lambda_h5_7) + (r_MatrixA_8_5 * r_MPC_lambda_h5_8));
r_MPC_lambda_h4_6 := (r_DiagQ_StateCost_6 * (r_MPC_x_h5_6 - aMPC_Setpoint_x[6])) + ((r_MatrixA_1_6 * r_MPC_lambda_h5_1) + (r_MatrixA_2_6 * r_MPC_lambda_h5_2) + (r_MatrixA_3_6 * r_MPC_lambda_h5_3) + (r_MatrixA_4_6 * r_MPC_lambda_h5_4) + (r_MatrixA_5_6 * r_MPC_lambda_h5_5) + (r_MatrixA_6_6 * r_MPC_lambda_h5_6) + (r_MatrixA_7_6 * r_MPC_lambda_h5_7) + (r_MatrixA_8_6 * r_MPC_lambda_h5_8));
r_MPC_lambda_h4_7 := (r_DiagQ_StateCost_7 * (r_MPC_x_h5_7 - aMPC_Setpoint_x[7])) + ((r_MatrixA_1_7 * r_MPC_lambda_h5_1) + (r_MatrixA_2_7 * r_MPC_lambda_h5_2) + (r_MatrixA_3_7 * r_MPC_lambda_h5_3) + (r_MatrixA_4_7 * r_MPC_lambda_h5_4) + (r_MatrixA_5_7 * r_MPC_lambda_h5_5) + (r_MatrixA_6_7 * r_MPC_lambda_h5_6) + (r_MatrixA_7_7 * r_MPC_lambda_h5_7) + (r_MatrixA_8_7 * r_MPC_lambda_h5_8));
r_MPC_lambda_h4_8 := (r_DiagQ_StateCost_8 * (r_MPC_x_h5_8 - aMPC_Setpoint_x[8])) + ((r_MatrixA_1_8 * r_MPC_lambda_h5_1) + (r_MatrixA_2_8 * r_MPC_lambda_h5_2) + (r_MatrixA_3_8 * r_MPC_lambda_h5_3) + (r_MatrixA_4_8 * r_MPC_lambda_h5_4) + (r_MatrixA_5_8 * r_MPC_lambda_h5_5) + (r_MatrixA_6_8 * r_MPC_lambda_h5_6) + (r_MatrixA_7_8 * r_MPC_lambda_h5_7) + (r_MatrixA_8_8 * r_MPC_lambda_h5_8));

(* Backward Adjoint Costate Propagation from Stage 4 to Stage 3 *)
r_MPC_lambda_h3_1 := (r_DiagQ_StateCost_1 * (r_MPC_x_h4_1 - aMPC_Setpoint_x[1])) + ((r_MatrixA_1_1 * r_MPC_lambda_h4_1) + (r_MatrixA_2_1 * r_MPC_lambda_h4_2) + (r_MatrixA_3_1 * r_MPC_lambda_h4_3) + (r_MatrixA_4_1 * r_MPC_lambda_h4_4) + (r_MatrixA_5_1 * r_MPC_lambda_h4_5) + (r_MatrixA_6_1 * r_MPC_lambda_h4_6) + (r_MatrixA_7_1 * r_MPC_lambda_h4_7) + (r_MatrixA_8_1 * r_MPC_lambda_h4_8));
r_MPC_lambda_h3_2 := (r_DiagQ_StateCost_2 * (r_MPC_x_h4_2 - aMPC_Setpoint_x[2])) + ((r_MatrixA_1_2 * r_MPC_lambda_h4_1) + (r_MatrixA_2_2 * r_MPC_lambda_h4_2) + (r_MatrixA_3_2 * r_MPC_lambda_h4_3) + (r_MatrixA_4_2 * r_MPC_lambda_h4_4) + (r_MatrixA_5_2 * r_MPC_lambda_h4_5) + (r_MatrixA_6_2 * r_MPC_lambda_h4_6) + (r_MatrixA_7_2 * r_MPC_lambda_h4_7) + (r_MatrixA_8_2 * r_MPC_lambda_h4_8));
r_MPC_lambda_h3_3 := (r_DiagQ_StateCost_3 * (r_MPC_x_h4_3 - aMPC_Setpoint_x[3])) + ((r_MatrixA_1_3 * r_MPC_lambda_h4_1) + (r_MatrixA_2_3 * r_MPC_lambda_h4_2) + (r_MatrixA_3_3 * r_MPC_lambda_h4_3) + (r_MatrixA_4_3 * r_MPC_lambda_h4_4) + (r_MatrixA_5_3 * r_MPC_lambda_h4_5) + (r_MatrixA_6_3 * r_MPC_lambda_h4_6) + (r_MatrixA_7_3 * r_MPC_lambda_h4_7) + (r_MatrixA_8_3 * r_MPC_lambda_h4_8));
r_MPC_lambda_h3_4 := (r_DiagQ_StateCost_4 * (r_MPC_x_h4_4 - aMPC_Setpoint_x[4])) + ((r_MatrixA_1_4 * r_MPC_lambda_h4_1) + (r_MatrixA_2_4 * r_MPC_lambda_h4_2) + (r_MatrixA_3_4 * r_MPC_lambda_h4_3) + (r_MatrixA_4_4 * r_MPC_lambda_h4_4) + (r_MatrixA_5_4 * r_MPC_lambda_h4_5) + (r_MatrixA_6_4 * r_MPC_lambda_h4_6) + (r_MatrixA_7_4 * r_MPC_lambda_h4_7) + (r_MatrixA_8_4 * r_MPC_lambda_h4_8));
r_MPC_lambda_h3_5 := (r_DiagQ_StateCost_5 * (r_MPC_x_h4_5 - aMPC_Setpoint_x[5])) + ((r_MatrixA_1_5 * r_MPC_lambda_h4_1) + (r_MatrixA_2_5 * r_MPC_lambda_h4_2) + (r_MatrixA_3_5 * r_MPC_lambda_h4_3) + (r_MatrixA_4_5 * r_MPC_lambda_h4_4) + (r_MatrixA_5_5 * r_MPC_lambda_h4_5) + (r_MatrixA_6_5 * r_MPC_lambda_h4_6) + (r_MatrixA_7_5 * r_MPC_lambda_h4_7) + (r_MatrixA_8_5 * r_MPC_lambda_h4_8));
r_MPC_lambda_h3_6 := (r_DiagQ_StateCost_6 * (r_MPC_x_h4_6 - aMPC_Setpoint_x[6])) + ((r_MatrixA_1_6 * r_MPC_lambda_h4_1) + (r_MatrixA_2_6 * r_MPC_lambda_h4_2) + (r_MatrixA_3_6 * r_MPC_lambda_h4_3) + (r_MatrixA_4_6 * r_MPC_lambda_h4_4) + (r_MatrixA_5_6 * r_MPC_lambda_h4_5) + (r_MatrixA_6_6 * r_MPC_lambda_h4_6) + (r_MatrixA_7_6 * r_MPC_lambda_h4_7) + (r_MatrixA_8_6 * r_MPC_lambda_h4_8));
r_MPC_lambda_h3_7 := (r_DiagQ_StateCost_7 * (r_MPC_x_h4_7 - aMPC_Setpoint_x[7])) + ((r_MatrixA_1_7 * r_MPC_lambda_h4_1) + (r_MatrixA_2_7 * r_MPC_lambda_h4_2) + (r_MatrixA_3_7 * r_MPC_lambda_h4_3) + (r_MatrixA_4_7 * r_MPC_lambda_h4_4) + (r_MatrixA_5_7 * r_MPC_lambda_h4_5) + (r_MatrixA_6_7 * r_MPC_lambda_h4_6) + (r_MatrixA_7_7 * r_MPC_lambda_h4_7) + (r_MatrixA_8_7 * r_MPC_lambda_h4_8));
r_MPC_lambda_h3_8 := (r_DiagQ_StateCost_8 * (r_MPC_x_h4_8 - aMPC_Setpoint_x[8])) + ((r_MatrixA_1_8 * r_MPC_lambda_h4_1) + (r_MatrixA_2_8 * r_MPC_lambda_h4_2) + (r_MatrixA_3_8 * r_MPC_lambda_h4_3) + (r_MatrixA_4_8 * r_MPC_lambda_h4_4) + (r_MatrixA_5_8 * r_MPC_lambda_h4_5) + (r_MatrixA_6_8 * r_MPC_lambda_h4_6) + (r_MatrixA_7_8 * r_MPC_lambda_h4_7) + (r_MatrixA_8_8 * r_MPC_lambda_h4_8));

(* Backward Adjoint Costate Propagation from Stage 3 to Stage 2 *)
r_MPC_lambda_h2_1 := (r_DiagQ_StateCost_1 * (r_MPC_x_h3_1 - aMPC_Setpoint_x[1])) + ((r_MatrixA_1_1 * r_MPC_lambda_h3_1) + (r_MatrixA_2_1 * r_MPC_lambda_h3_2) + (r_MatrixA_3_1 * r_MPC_lambda_h3_3) + (r_MatrixA_4_1 * r_MPC_lambda_h3_4) + (r_MatrixA_5_1 * r_MPC_lambda_h3_5) + (r_MatrixA_6_1 * r_MPC_lambda_h3_6) + (r_MatrixA_7_1 * r_MPC_lambda_h3_7) + (r_MatrixA_8_1 * r_MPC_lambda_h3_8));
r_MPC_lambda_h2_2 := (r_DiagQ_StateCost_2 * (r_MPC_x_h3_2 - aMPC_Setpoint_x[2])) + ((r_MatrixA_1_2 * r_MPC_lambda_h3_1) + (r_MatrixA_2_2 * r_MPC_lambda_h3_2) + (r_MatrixA_3_2 * r_MPC_lambda_h3_3) + (r_MatrixA_4_2 * r_MPC_lambda_h3_4) + (r_MatrixA_5_2 * r_MPC_lambda_h3_5) + (r_MatrixA_6_2 * r_MPC_lambda_h3_6) + (r_MatrixA_7_2 * r_MPC_lambda_h3_7) + (r_MatrixA_8_2 * r_MPC_lambda_h3_8));
r_MPC_lambda_h2_3 := (r_DiagQ_StateCost_3 * (r_MPC_x_h3_3 - aMPC_Setpoint_x[3])) + ((r_MatrixA_1_3 * r_MPC_lambda_h3_1) + (r_MatrixA_2_3 * r_MPC_lambda_h3_2) + (r_MatrixA_3_3 * r_MPC_lambda_h3_3) + (r_MatrixA_4_3 * r_MPC_lambda_h3_4) + (r_MatrixA_5_3 * r_MPC_lambda_h3_5) + (r_MatrixA_6_3 * r_MPC_lambda_h3_6) + (r_MatrixA_7_3 * r_MPC_lambda_h3_7) + (r_MatrixA_8_3 * r_MPC_lambda_h3_8));
r_MPC_lambda_h2_4 := (r_DiagQ_StateCost_4 * (r_MPC_x_h3_4 - aMPC_Setpoint_x[4])) + ((r_MatrixA_1_4 * r_MPC_lambda_h3_1) + (r_MatrixA_2_4 * r_MPC_lambda_h3_2) + (r_MatrixA_3_4 * r_MPC_lambda_h3_3) + (r_MatrixA_4_4 * r_MPC_lambda_h3_4) + (r_MatrixA_5_4 * r_MPC_lambda_h3_5) + (r_MatrixA_6_4 * r_MPC_lambda_h3_6) + (r_MatrixA_7_4 * r_MPC_lambda_h3_7) + (r_MatrixA_8_4 * r_MPC_lambda_h3_8));
r_MPC_lambda_h2_5 := (r_DiagQ_StateCost_5 * (r_MPC_x_h3_5 - aMPC_Setpoint_x[5])) + ((r_MatrixA_1_5 * r_MPC_lambda_h3_1) + (r_MatrixA_2_5 * r_MPC_lambda_h3_2) + (r_MatrixA_3_5 * r_MPC_lambda_h3_3) + (r_MatrixA_4_5 * r_MPC_lambda_h3_4) + (r_MatrixA_5_5 * r_MPC_lambda_h3_5) + (r_MatrixA_6_5 * r_MPC_lambda_h3_6) + (r_MatrixA_7_5 * r_MPC_lambda_h3_7) + (r_MatrixA_8_5 * r_MPC_lambda_h3_8));
r_MPC_lambda_h2_6 := (r_DiagQ_StateCost_6 * (r_MPC_x_h3_6 - aMPC_Setpoint_x[6])) + ((r_MatrixA_1_6 * r_MPC_lambda_h3_1) + (r_MatrixA_2_6 * r_MPC_lambda_h3_2) + (r_MatrixA_3_6 * r_MPC_lambda_h3_3) + (r_MatrixA_4_6 * r_MPC_lambda_h3_4) + (r_MatrixA_5_6 * r_MPC_lambda_h3_5) + (r_MatrixA_6_6 * r_MPC_lambda_h3_6) + (r_MatrixA_7_6 * r_MPC_lambda_h3_7) + (r_MatrixA_8_6 * r_MPC_lambda_h3_8));
r_MPC_lambda_h2_7 := (r_DiagQ_StateCost_7 * (r_MPC_x_h3_7 - aMPC_Setpoint_x[7])) + ((r_MatrixA_1_7 * r_MPC_lambda_h3_1) + (r_MatrixA_2_7 * r_MPC_lambda_h3_2) + (r_MatrixA_3_7 * r_MPC_lambda_h3_3) + (r_MatrixA_4_7 * r_MPC_lambda_h3_4) + (r_MatrixA_5_7 * r_MPC_lambda_h3_5) + (r_MatrixA_6_7 * r_MPC_lambda_h3_6) + (r_MatrixA_7_7 * r_MPC_lambda_h3_7) + (r_MatrixA_8_7 * r_MPC_lambda_h3_8));
r_MPC_lambda_h2_8 := (r_DiagQ_StateCost_8 * (r_MPC_x_h3_8 - aMPC_Setpoint_x[8])) + ((r_MatrixA_1_8 * r_MPC_lambda_h3_1) + (r_MatrixA_2_8 * r_MPC_lambda_h3_2) + (r_MatrixA_3_8 * r_MPC_lambda_h3_3) + (r_MatrixA_4_8 * r_MPC_lambda_h3_4) + (r_MatrixA_5_8 * r_MPC_lambda_h3_5) + (r_MatrixA_6_8 * r_MPC_lambda_h3_6) + (r_MatrixA_7_8 * r_MPC_lambda_h3_7) + (r_MatrixA_8_8 * r_MPC_lambda_h3_8));

(* Backward Adjoint Costate Propagation from Stage 2 to Stage 1 *)
r_MPC_lambda_h1_1 := (r_DiagQ_StateCost_1 * (r_MPC_x_h2_1 - aMPC_Setpoint_x[1])) + ((r_MatrixA_1_1 * r_MPC_lambda_h2_1) + (r_MatrixA_2_1 * r_MPC_lambda_h2_2) + (r_MatrixA_3_1 * r_MPC_lambda_h2_3) + (r_MatrixA_4_1 * r_MPC_lambda_h2_4) + (r_MatrixA_5_1 * r_MPC_lambda_h2_5) + (r_MatrixA_6_1 * r_MPC_lambda_h2_6) + (r_MatrixA_7_1 * r_MPC_lambda_h2_7) + (r_MatrixA_8_1 * r_MPC_lambda_h2_8));
r_MPC_lambda_h1_2 := (r_DiagQ_StateCost_2 * (r_MPC_x_h2_2 - aMPC_Setpoint_x[2])) + ((r_MatrixA_1_2 * r_MPC_lambda_h2_1) + (r_MatrixA_2_2 * r_MPC_lambda_h2_2) + (r_MatrixA_3_2 * r_MPC_lambda_h2_3) + (r_MatrixA_4_2 * r_MPC_lambda_h2_4) + (r_MatrixA_5_2 * r_MPC_lambda_h2_5) + (r_MatrixA_6_2 * r_MPC_lambda_h2_6) + (r_MatrixA_7_2 * r_MPC_lambda_h2_7) + (r_MatrixA_8_2 * r_MPC_lambda_h2_8));
r_MPC_lambda_h1_3 := (r_DiagQ_StateCost_3 * (r_MPC_x_h2_3 - aMPC_Setpoint_x[3])) + ((r_MatrixA_1_3 * r_MPC_lambda_h2_1) + (r_MatrixA_2_3 * r_MPC_lambda_h2_2) + (r_MatrixA_3_3 * r_MPC_lambda_h2_3) + (r_MatrixA_4_3 * r_MPC_lambda_h2_4) + (r_MatrixA_5_3 * r_MPC_lambda_h2_5) + (r_MatrixA_6_3 * r_MPC_lambda_h2_6) + (r_MatrixA_7_3 * r_MPC_lambda_h2_7) + (r_MatrixA_8_3 * r_MPC_lambda_h2_8));
r_MPC_lambda_h1_4 := (r_DiagQ_StateCost_4 * (r_MPC_x_h2_4 - aMPC_Setpoint_x[4])) + ((r_MatrixA_1_4 * r_MPC_lambda_h2_1) + (r_MatrixA_2_4 * r_MPC_lambda_h2_2) + (r_MatrixA_3_4 * r_MPC_lambda_h2_3) + (r_MatrixA_4_4 * r_MPC_lambda_h2_4) + (r_MatrixA_5_4 * r_MPC_lambda_h2_5) + (r_MatrixA_6_4 * r_MPC_lambda_h2_6) + (r_MatrixA_7_4 * r_MPC_lambda_h2_7) + (r_MatrixA_8_4 * r_MPC_lambda_h2_8));
r_MPC_lambda_h1_5 := (r_DiagQ_StateCost_5 * (r_MPC_x_h2_5 - aMPC_Setpoint_x[5])) + ((r_MatrixA_1_5 * r_MPC_lambda_h2_1) + (r_MatrixA_2_5 * r_MPC_lambda_h2_2) + (r_MatrixA_3_5 * r_MPC_lambda_h2_3) + (r_MatrixA_4_5 * r_MPC_lambda_h2_4) + (r_MatrixA_5_5 * r_MPC_lambda_h2_5) + (r_MatrixA_6_5 * r_MPC_lambda_h2_6) + (r_MatrixA_7_5 * r_MPC_lambda_h2_7) + (r_MatrixA_8_5 * r_MPC_lambda_h2_8));
r_MPC_lambda_h1_6 := (r_DiagQ_StateCost_6 * (r_MPC_x_h2_6 - aMPC_Setpoint_x[6])) + ((r_MatrixA_1_6 * r_MPC_lambda_h2_1) + (r_MatrixA_2_6 * r_MPC_lambda_h2_2) + (r_MatrixA_3_6 * r_MPC_lambda_h2_3) + (r_MatrixA_4_6 * r_MPC_lambda_h2_4) + (r_MatrixA_5_6 * r_MPC_lambda_h2_5) + (r_MatrixA_6_6 * r_MPC_lambda_h2_6) + (r_MatrixA_7_6 * r_MPC_lambda_h2_7) + (r_MatrixA_8_6 * r_MPC_lambda_h2_8));
r_MPC_lambda_h1_7 := (r_DiagQ_StateCost_7 * (r_MPC_x_h2_7 - aMPC_Setpoint_x[7])) + ((r_MatrixA_1_7 * r_MPC_lambda_h2_1) + (r_MatrixA_2_7 * r_MPC_lambda_h2_2) + (r_MatrixA_3_7 * r_MPC_lambda_h2_3) + (r_MatrixA_4_7 * r_MPC_lambda_h2_4) + (r_MatrixA_5_7 * r_MPC_lambda_h2_5) + (r_MatrixA_6_7 * r_MPC_lambda_h2_6) + (r_MatrixA_7_7 * r_MPC_lambda_h2_7) + (r_MatrixA_8_7 * r_MPC_lambda_h2_8));
r_MPC_lambda_h1_8 := (r_DiagQ_StateCost_8 * (r_MPC_x_h2_8 - aMPC_Setpoint_x[8])) + ((r_MatrixA_1_8 * r_MPC_lambda_h2_1) + (r_MatrixA_2_8 * r_MPC_lambda_h2_2) + (r_MatrixA_3_8 * r_MPC_lambda_h2_3) + (r_MatrixA_4_8 * r_MPC_lambda_h2_4) + (r_MatrixA_5_8 * r_MPC_lambda_h2_5) + (r_MatrixA_6_8 * r_MPC_lambda_h2_6) + (r_MatrixA_7_8 * r_MPC_lambda_h2_7) + (r_MatrixA_8_8 * r_MPC_lambda_h2_8));

(* Backward Adjoint Costate Propagation from Stage 1 to Stage 0 *)
r_MPC_lambda_h0_1 := (r_DiagQ_StateCost_1 * (r_MPC_x_h1_1 - aMPC_Setpoint_x[1])) + ((r_MatrixA_1_1 * r_MPC_lambda_h1_1) + (r_MatrixA_2_1 * r_MPC_lambda_h1_2) + (r_MatrixA_3_1 * r_MPC_lambda_h1_3) + (r_MatrixA_4_1 * r_MPC_lambda_h1_4) + (r_MatrixA_5_1 * r_MPC_lambda_h1_5) + (r_MatrixA_6_1 * r_MPC_lambda_h1_6) + (r_MatrixA_7_1 * r_MPC_lambda_h1_7) + (r_MatrixA_8_1 * r_MPC_lambda_h1_8));
r_MPC_lambda_h0_2 := (r_DiagQ_StateCost_2 * (r_MPC_x_h1_2 - aMPC_Setpoint_x[2])) + ((r_MatrixA_1_2 * r_MPC_lambda_h1_1) + (r_MatrixA_2_2 * r_MPC_lambda_h1_2) + (r_MatrixA_3_2 * r_MPC_lambda_h1_3) + (r_MatrixA_4_2 * r_MPC_lambda_h1_4) + (r_MatrixA_5_2 * r_MPC_lambda_h1_5) + (r_MatrixA_6_2 * r_MPC_lambda_h1_6) + (r_MatrixA_7_2 * r_MPC_lambda_h1_7) + (r_MatrixA_8_2 * r_MPC_lambda_h1_8));
r_MPC_lambda_h0_3 := (r_DiagQ_StateCost_3 * (r_MPC_x_h1_3 - aMPC_Setpoint_x[3])) + ((r_MatrixA_1_3 * r_MPC_lambda_h1_1) + (r_MatrixA_2_3 * r_MPC_lambda_h1_2) + (r_MatrixA_3_3 * r_MPC_lambda_h1_3) + (r_MatrixA_4_3 * r_MPC_lambda_h1_4) + (r_MatrixA_5_3 * r_MPC_lambda_h1_5) + (r_MatrixA_6_3 * r_MPC_lambda_h1_6) + (r_MatrixA_7_3 * r_MPC_lambda_h1_7) + (r_MatrixA_8_3 * r_MPC_lambda_h1_8));
r_MPC_lambda_h0_4 := (r_DiagQ_StateCost_4 * (r_MPC_x_h1_4 - aMPC_Setpoint_x[4])) + ((r_MatrixA_1_4 * r_MPC_lambda_h1_1) + (r_MatrixA_2_4 * r_MPC_lambda_h1_2) + (r_MatrixA_3_4 * r_MPC_lambda_h1_3) + (r_MatrixA_4_4 * r_MPC_lambda_h1_4) + (r_MatrixA_5_4 * r_MPC_lambda_h1_5) + (r_MatrixA_6_4 * r_MPC_lambda_h1_6) + (r_MatrixA_7_4 * r_MPC_lambda_h1_7) + (r_MatrixA_8_4 * r_MPC_lambda_h1_8));
r_MPC_lambda_h0_5 := (r_DiagQ_StateCost_5 * (r_MPC_x_h1_5 - aMPC_Setpoint_x[5])) + ((r_MatrixA_1_5 * r_MPC_lambda_h1_1) + (r_MatrixA_2_5 * r_MPC_lambda_h1_2) + (r_MatrixA_3_5 * r_MPC_lambda_h1_3) + (r_MatrixA_4_5 * r_MPC_lambda_h1_4) + (r_MatrixA_5_5 * r_MPC_lambda_h1_5) + (r_MatrixA_6_5 * r_MPC_lambda_h1_6) + (r_MatrixA_7_5 * r_MPC_lambda_h1_7) + (r_MatrixA_8_5 * r_MPC_lambda_h1_8));
r_MPC_lambda_h0_6 := (r_DiagQ_StateCost_6 * (r_MPC_x_h1_6 - aMPC_Setpoint_x[6])) + ((r_MatrixA_1_6 * r_MPC_lambda_h1_1) + (r_MatrixA_2_6 * r_MPC_lambda_h1_2) + (r_MatrixA_3_6 * r_MPC_lambda_h1_3) + (r_MatrixA_4_6 * r_MPC_lambda_h1_4) + (r_MatrixA_5_6 * r_MPC_lambda_h1_5) + (r_MatrixA_6_6 * r_MPC_lambda_h1_6) + (r_MatrixA_7_6 * r_MPC_lambda_h1_7) + (r_MatrixA_8_6 * r_MPC_lambda_h1_8));
r_MPC_lambda_h0_7 := (r_DiagQ_StateCost_7 * (r_MPC_x_h1_7 - aMPC_Setpoint_x[7])) + ((r_MatrixA_1_7 * r_MPC_lambda_h1_1) + (r_MatrixA_2_7 * r_MPC_lambda_h1_2) + (r_MatrixA_3_7 * r_MPC_lambda_h1_3) + (r_MatrixA_4_7 * r_MPC_lambda_h1_4) + (r_MatrixA_5_7 * r_MPC_lambda_h1_5) + (r_MatrixA_6_7 * r_MPC_lambda_h1_6) + (r_MatrixA_7_7 * r_MPC_lambda_h1_7) + (r_MatrixA_8_7 * r_MPC_lambda_h1_8));
r_MPC_lambda_h0_8 := (r_DiagQ_StateCost_8 * (r_MPC_x_h1_8 - aMPC_Setpoint_x[8])) + ((r_MatrixA_1_8 * r_MPC_lambda_h1_1) + (r_MatrixA_2_8 * r_MPC_lambda_h1_2) + (r_MatrixA_3_8 * r_MPC_lambda_h1_3) + (r_MatrixA_4_8 * r_MPC_lambda_h1_4) + (r_MatrixA_5_8 * r_MPC_lambda_h1_5) + (r_MatrixA_6_8 * r_MPC_lambda_h1_6) + (r_MatrixA_7_8 * r_MPC_lambda_h1_7) + (r_MatrixA_8_8 * r_MPC_lambda_h1_8));

(* ==================== STEP 3.5: UNROLLED PGD GRADIENT COMPUTATION & ACTUATOR PROJECTION ==================== *)
(* Horizon Stage h = 0 Actuator Gradient & Velocity Projection *)
r_MPC_grad_h0_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_h0_1) + ((r_MatrixB_1_1 * r_MPC_lambda_h0_1) + (r_MatrixB_2_1 * r_MPC_lambda_h0_2) + (r_MatrixB_3_1 * r_MPC_lambda_h0_3) + (r_MatrixB_4_1 * r_MPC_lambda_h0_4) + (r_MatrixB_5_1 * r_MPC_lambda_h0_5) + (r_MatrixB_6_1 * r_MPC_lambda_h0_6) + (r_MatrixB_7_1 * r_MPC_lambda_h0_7) + (r_MatrixB_8_1 * r_MPC_lambda_h0_8));
r_MPC_u_h0_1 := r_MPC_u_h0_1 - (rMPC_Step_Size * r_MPC_grad_h0_1);
IF r_MPC_u_h0_1 > rMPC_u_Max THEN r_MPC_u_h0_1 := rMPC_u_Max; END_IF;
IF r_MPC_u_h0_1 < rMPC_u_Min THEN r_MPC_u_h0_1 := rMPC_u_Min; END_IF;
r_MPC_grad_h0_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_h0_2) + ((r_MatrixB_1_2 * r_MPC_lambda_h0_1) + (r_MatrixB_2_2 * r_MPC_lambda_h0_2) + (r_MatrixB_3_2 * r_MPC_lambda_h0_3) + (r_MatrixB_4_2 * r_MPC_lambda_h0_4) + (r_MatrixB_5_2 * r_MPC_lambda_h0_5) + (r_MatrixB_6_2 * r_MPC_lambda_h0_6) + (r_MatrixB_7_2 * r_MPC_lambda_h0_7) + (r_MatrixB_8_2 * r_MPC_lambda_h0_8));
r_MPC_u_h0_2 := r_MPC_u_h0_2 - (rMPC_Step_Size * r_MPC_grad_h0_2);
IF r_MPC_u_h0_2 > rMPC_u_Max THEN r_MPC_u_h0_2 := rMPC_u_Max; END_IF;
IF r_MPC_u_h0_2 < rMPC_u_Min THEN r_MPC_u_h0_2 := rMPC_u_Min; END_IF;
r_MPC_grad_h0_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_h0_3) + ((r_MatrixB_1_3 * r_MPC_lambda_h0_1) + (r_MatrixB_2_3 * r_MPC_lambda_h0_2) + (r_MatrixB_3_3 * r_MPC_lambda_h0_3) + (r_MatrixB_4_3 * r_MPC_lambda_h0_4) + (r_MatrixB_5_3 * r_MPC_lambda_h0_5) + (r_MatrixB_6_3 * r_MPC_lambda_h0_6) + (r_MatrixB_7_3 * r_MPC_lambda_h0_7) + (r_MatrixB_8_3 * r_MPC_lambda_h0_8));
r_MPC_u_h0_3 := r_MPC_u_h0_3 - (rMPC_Step_Size * r_MPC_grad_h0_3);
IF r_MPC_u_h0_3 > rMPC_u_Max THEN r_MPC_u_h0_3 := rMPC_u_Max; END_IF;
IF r_MPC_u_h0_3 < rMPC_u_Min THEN r_MPC_u_h0_3 := rMPC_u_Min; END_IF;

(* Horizon Stage h = 1 Actuator Gradient & Velocity Projection *)
r_MPC_grad_h1_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_h1_1) + ((r_MatrixB_1_1 * r_MPC_lambda_h1_1) + (r_MatrixB_2_1 * r_MPC_lambda_h1_2) + (r_MatrixB_3_1 * r_MPC_lambda_h1_3) + (r_MatrixB_4_1 * r_MPC_lambda_h1_4) + (r_MatrixB_5_1 * r_MPC_lambda_h1_5) + (r_MatrixB_6_1 * r_MPC_lambda_h1_6) + (r_MatrixB_7_1 * r_MPC_lambda_h1_7) + (r_MatrixB_8_1 * r_MPC_lambda_h1_8));
r_MPC_u_h1_1 := r_MPC_u_h1_1 - (rMPC_Step_Size * r_MPC_grad_h1_1);
IF r_MPC_u_h1_1 > rMPC_u_Max THEN r_MPC_u_h1_1 := rMPC_u_Max; END_IF;
IF r_MPC_u_h1_1 < rMPC_u_Min THEN r_MPC_u_h1_1 := rMPC_u_Min; END_IF;
r_MPC_grad_h1_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_h1_2) + ((r_MatrixB_1_2 * r_MPC_lambda_h1_1) + (r_MatrixB_2_2 * r_MPC_lambda_h1_2) + (r_MatrixB_3_2 * r_MPC_lambda_h1_3) + (r_MatrixB_4_2 * r_MPC_lambda_h1_4) + (r_MatrixB_5_2 * r_MPC_lambda_h1_5) + (r_MatrixB_6_2 * r_MPC_lambda_h1_6) + (r_MatrixB_7_2 * r_MPC_lambda_h1_7) + (r_MatrixB_8_2 * r_MPC_lambda_h1_8));
r_MPC_u_h1_2 := r_MPC_u_h1_2 - (rMPC_Step_Size * r_MPC_grad_h1_2);
IF r_MPC_u_h1_2 > rMPC_u_Max THEN r_MPC_u_h1_2 := rMPC_u_Max; END_IF;
IF r_MPC_u_h1_2 < rMPC_u_Min THEN r_MPC_u_h1_2 := rMPC_u_Min; END_IF;
r_MPC_grad_h1_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_h1_3) + ((r_MatrixB_1_3 * r_MPC_lambda_h1_1) + (r_MatrixB_2_3 * r_MPC_lambda_h1_2) + (r_MatrixB_3_3 * r_MPC_lambda_h1_3) + (r_MatrixB_4_3 * r_MPC_lambda_h1_4) + (r_MatrixB_5_3 * r_MPC_lambda_h1_5) + (r_MatrixB_6_3 * r_MPC_lambda_h1_6) + (r_MatrixB_7_3 * r_MPC_lambda_h1_7) + (r_MatrixB_8_3 * r_MPC_lambda_h1_8));
r_MPC_u_h1_3 := r_MPC_u_h1_3 - (rMPC_Step_Size * r_MPC_grad_h1_3);
IF r_MPC_u_h1_3 > rMPC_u_Max THEN r_MPC_u_h1_3 := rMPC_u_Max; END_IF;
IF r_MPC_u_h1_3 < rMPC_u_Min THEN r_MPC_u_h1_3 := rMPC_u_Min; END_IF;

(* Horizon Stage h = 2 Actuator Gradient & Velocity Projection *)
r_MPC_grad_h2_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_h2_1) + ((r_MatrixB_1_1 * r_MPC_lambda_h2_1) + (r_MatrixB_2_1 * r_MPC_lambda_h2_2) + (r_MatrixB_3_1 * r_MPC_lambda_h2_3) + (r_MatrixB_4_1 * r_MPC_lambda_h2_4) + (r_MatrixB_5_1 * r_MPC_lambda_h2_5) + (r_MatrixB_6_1 * r_MPC_lambda_h2_6) + (r_MatrixB_7_1 * r_MPC_lambda_h2_7) + (r_MatrixB_8_1 * r_MPC_lambda_h2_8));
r_MPC_u_h2_1 := r_MPC_u_h2_1 - (rMPC_Step_Size * r_MPC_grad_h2_1);
IF r_MPC_u_h2_1 > rMPC_u_Max THEN r_MPC_u_h2_1 := rMPC_u_Max; END_IF;
IF r_MPC_u_h2_1 < rMPC_u_Min THEN r_MPC_u_h2_1 := rMPC_u_Min; END_IF;
r_MPC_grad_h2_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_h2_2) + ((r_MatrixB_1_2 * r_MPC_lambda_h2_1) + (r_MatrixB_2_2 * r_MPC_lambda_h2_2) + (r_MatrixB_3_2 * r_MPC_lambda_h2_3) + (r_MatrixB_4_2 * r_MPC_lambda_h2_4) + (r_MatrixB_5_2 * r_MPC_lambda_h2_5) + (r_MatrixB_6_2 * r_MPC_lambda_h2_6) + (r_MatrixB_7_2 * r_MPC_lambda_h2_7) + (r_MatrixB_8_2 * r_MPC_lambda_h2_8));
r_MPC_u_h2_2 := r_MPC_u_h2_2 - (rMPC_Step_Size * r_MPC_grad_h2_2);
IF r_MPC_u_h2_2 > rMPC_u_Max THEN r_MPC_u_h2_2 := rMPC_u_Max; END_IF;
IF r_MPC_u_h2_2 < rMPC_u_Min THEN r_MPC_u_h2_2 := rMPC_u_Min; END_IF;
r_MPC_grad_h2_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_h2_3) + ((r_MatrixB_1_3 * r_MPC_lambda_h2_1) + (r_MatrixB_2_3 * r_MPC_lambda_h2_2) + (r_MatrixB_3_3 * r_MPC_lambda_h2_3) + (r_MatrixB_4_3 * r_MPC_lambda_h2_4) + (r_MatrixB_5_3 * r_MPC_lambda_h2_5) + (r_MatrixB_6_3 * r_MPC_lambda_h2_6) + (r_MatrixB_7_3 * r_MPC_lambda_h2_7) + (r_MatrixB_8_3 * r_MPC_lambda_h2_8));
r_MPC_u_h2_3 := r_MPC_u_h2_3 - (rMPC_Step_Size * r_MPC_grad_h2_3);
IF r_MPC_u_h2_3 > rMPC_u_Max THEN r_MPC_u_h2_3 := rMPC_u_Max; END_IF;
IF r_MPC_u_h2_3 < rMPC_u_Min THEN r_MPC_u_h2_3 := rMPC_u_Min; END_IF;

(* Horizon Stage h = 3 Actuator Gradient & Velocity Projection *)
r_MPC_grad_h3_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_h3_1) + ((r_MatrixB_1_1 * r_MPC_lambda_h3_1) + (r_MatrixB_2_1 * r_MPC_lambda_h3_2) + (r_MatrixB_3_1 * r_MPC_lambda_h3_3) + (r_MatrixB_4_1 * r_MPC_lambda_h3_4) + (r_MatrixB_5_1 * r_MPC_lambda_h3_5) + (r_MatrixB_6_1 * r_MPC_lambda_h3_6) + (r_MatrixB_7_1 * r_MPC_lambda_h3_7) + (r_MatrixB_8_1 * r_MPC_lambda_h3_8));
r_MPC_u_h3_1 := r_MPC_u_h3_1 - (rMPC_Step_Size * r_MPC_grad_h3_1);
IF r_MPC_u_h3_1 > rMPC_u_Max THEN r_MPC_u_h3_1 := rMPC_u_Max; END_IF;
IF r_MPC_u_h3_1 < rMPC_u_Min THEN r_MPC_u_h3_1 := rMPC_u_Min; END_IF;
r_MPC_grad_h3_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_h3_2) + ((r_MatrixB_1_2 * r_MPC_lambda_h3_1) + (r_MatrixB_2_2 * r_MPC_lambda_h3_2) + (r_MatrixB_3_2 * r_MPC_lambda_h3_3) + (r_MatrixB_4_2 * r_MPC_lambda_h3_4) + (r_MatrixB_5_2 * r_MPC_lambda_h3_5) + (r_MatrixB_6_2 * r_MPC_lambda_h3_6) + (r_MatrixB_7_2 * r_MPC_lambda_h3_7) + (r_MatrixB_8_2 * r_MPC_lambda_h3_8));
r_MPC_u_h3_2 := r_MPC_u_h3_2 - (rMPC_Step_Size * r_MPC_grad_h3_2);
IF r_MPC_u_h3_2 > rMPC_u_Max THEN r_MPC_u_h3_2 := rMPC_u_Max; END_IF;
IF r_MPC_u_h3_2 < rMPC_u_Min THEN r_MPC_u_h3_2 := rMPC_u_Min; END_IF;
r_MPC_grad_h3_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_h3_3) + ((r_MatrixB_1_3 * r_MPC_lambda_h3_1) + (r_MatrixB_2_3 * r_MPC_lambda_h3_2) + (r_MatrixB_3_3 * r_MPC_lambda_h3_3) + (r_MatrixB_4_3 * r_MPC_lambda_h3_4) + (r_MatrixB_5_3 * r_MPC_lambda_h3_5) + (r_MatrixB_6_3 * r_MPC_lambda_h3_6) + (r_MatrixB_7_3 * r_MPC_lambda_h3_7) + (r_MatrixB_8_3 * r_MPC_lambda_h3_8));
r_MPC_u_h3_3 := r_MPC_u_h3_3 - (rMPC_Step_Size * r_MPC_grad_h3_3);
IF r_MPC_u_h3_3 > rMPC_u_Max THEN r_MPC_u_h3_3 := rMPC_u_Max; END_IF;
IF r_MPC_u_h3_3 < rMPC_u_Min THEN r_MPC_u_h3_3 := rMPC_u_Min; END_IF;

(* Horizon Stage h = 4 Actuator Gradient & Velocity Projection *)
r_MPC_grad_h4_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_h4_1) + ((r_MatrixB_1_1 * r_MPC_lambda_h4_1) + (r_MatrixB_2_1 * r_MPC_lambda_h4_2) + (r_MatrixB_3_1 * r_MPC_lambda_h4_3) + (r_MatrixB_4_1 * r_MPC_lambda_h4_4) + (r_MatrixB_5_1 * r_MPC_lambda_h4_5) + (r_MatrixB_6_1 * r_MPC_lambda_h4_6) + (r_MatrixB_7_1 * r_MPC_lambda_h4_7) + (r_MatrixB_8_1 * r_MPC_lambda_h4_8));
r_MPC_u_h4_1 := r_MPC_u_h4_1 - (rMPC_Step_Size * r_MPC_grad_h4_1);
IF r_MPC_u_h4_1 > rMPC_u_Max THEN r_MPC_u_h4_1 := rMPC_u_Max; END_IF;
IF r_MPC_u_h4_1 < rMPC_u_Min THEN r_MPC_u_h4_1 := rMPC_u_Min; END_IF;
r_MPC_grad_h4_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_h4_2) + ((r_MatrixB_1_2 * r_MPC_lambda_h4_1) + (r_MatrixB_2_2 * r_MPC_lambda_h4_2) + (r_MatrixB_3_2 * r_MPC_lambda_h4_3) + (r_MatrixB_4_2 * r_MPC_lambda_h4_4) + (r_MatrixB_5_2 * r_MPC_lambda_h4_5) + (r_MatrixB_6_2 * r_MPC_lambda_h4_6) + (r_MatrixB_7_2 * r_MPC_lambda_h4_7) + (r_MatrixB_8_2 * r_MPC_lambda_h4_8));
r_MPC_u_h4_2 := r_MPC_u_h4_2 - (rMPC_Step_Size * r_MPC_grad_h4_2);
IF r_MPC_u_h4_2 > rMPC_u_Max THEN r_MPC_u_h4_2 := rMPC_u_Max; END_IF;
IF r_MPC_u_h4_2 < rMPC_u_Min THEN r_MPC_u_h4_2 := rMPC_u_Min; END_IF;
r_MPC_grad_h4_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_h4_3) + ((r_MatrixB_1_3 * r_MPC_lambda_h4_1) + (r_MatrixB_2_3 * r_MPC_lambda_h4_2) + (r_MatrixB_3_3 * r_MPC_lambda_h4_3) + (r_MatrixB_4_3 * r_MPC_lambda_h4_4) + (r_MatrixB_5_3 * r_MPC_lambda_h4_5) + (r_MatrixB_6_3 * r_MPC_lambda_h4_6) + (r_MatrixB_7_3 * r_MPC_lambda_h4_7) + (r_MatrixB_8_3 * r_MPC_lambda_h4_8));
r_MPC_u_h4_3 := r_MPC_u_h4_3 - (rMPC_Step_Size * r_MPC_grad_h4_3);
IF r_MPC_u_h4_3 > rMPC_u_Max THEN r_MPC_u_h4_3 := rMPC_u_Max; END_IF;
IF r_MPC_u_h4_3 < rMPC_u_Min THEN r_MPC_u_h4_3 := rMPC_u_Min; END_IF;

(* Horizon Stage h = 5 Actuator Gradient & Velocity Projection *)
r_MPC_grad_h5_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_h5_1) + ((r_MatrixB_1_1 * r_MPC_lambda_h5_1) + (r_MatrixB_2_1 * r_MPC_lambda_h5_2) + (r_MatrixB_3_1 * r_MPC_lambda_h5_3) + (r_MatrixB_4_1 * r_MPC_lambda_h5_4) + (r_MatrixB_5_1 * r_MPC_lambda_h5_5) + (r_MatrixB_6_1 * r_MPC_lambda_h5_6) + (r_MatrixB_7_1 * r_MPC_lambda_h5_7) + (r_MatrixB_8_1 * r_MPC_lambda_h5_8));
r_MPC_u_h5_1 := r_MPC_u_h5_1 - (rMPC_Step_Size * r_MPC_grad_h5_1);
IF r_MPC_u_h5_1 > rMPC_u_Max THEN r_MPC_u_h5_1 := rMPC_u_Max; END_IF;
IF r_MPC_u_h5_1 < rMPC_u_Min THEN r_MPC_u_h5_1 := rMPC_u_Min; END_IF;
r_MPC_grad_h5_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_h5_2) + ((r_MatrixB_1_2 * r_MPC_lambda_h5_1) + (r_MatrixB_2_2 * r_MPC_lambda_h5_2) + (r_MatrixB_3_2 * r_MPC_lambda_h5_3) + (r_MatrixB_4_2 * r_MPC_lambda_h5_4) + (r_MatrixB_5_2 * r_MPC_lambda_h5_5) + (r_MatrixB_6_2 * r_MPC_lambda_h5_6) + (r_MatrixB_7_2 * r_MPC_lambda_h5_7) + (r_MatrixB_8_2 * r_MPC_lambda_h5_8));
r_MPC_u_h5_2 := r_MPC_u_h5_2 - (rMPC_Step_Size * r_MPC_grad_h5_2);
IF r_MPC_u_h5_2 > rMPC_u_Max THEN r_MPC_u_h5_2 := rMPC_u_Max; END_IF;
IF r_MPC_u_h5_2 < rMPC_u_Min THEN r_MPC_u_h5_2 := rMPC_u_Min; END_IF;
r_MPC_grad_h5_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_h5_3) + ((r_MatrixB_1_3 * r_MPC_lambda_h5_1) + (r_MatrixB_2_3 * r_MPC_lambda_h5_2) + (r_MatrixB_3_3 * r_MPC_lambda_h5_3) + (r_MatrixB_4_3 * r_MPC_lambda_h5_4) + (r_MatrixB_5_3 * r_MPC_lambda_h5_5) + (r_MatrixB_6_3 * r_MPC_lambda_h5_6) + (r_MatrixB_7_3 * r_MPC_lambda_h5_7) + (r_MatrixB_8_3 * r_MPC_lambda_h5_8));
r_MPC_u_h5_3 := r_MPC_u_h5_3 - (rMPC_Step_Size * r_MPC_grad_h5_3);
IF r_MPC_u_h5_3 > rMPC_u_Max THEN r_MPC_u_h5_3 := rMPC_u_Max; END_IF;
IF r_MPC_u_h5_3 < rMPC_u_Min THEN r_MPC_u_h5_3 := rMPC_u_Min; END_IF;

(* Horizon Stage h = 6 Actuator Gradient & Velocity Projection *)
r_MPC_grad_h6_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_h6_1) + ((r_MatrixB_1_1 * r_MPC_lambda_h6_1) + (r_MatrixB_2_1 * r_MPC_lambda_h6_2) + (r_MatrixB_3_1 * r_MPC_lambda_h6_3) + (r_MatrixB_4_1 * r_MPC_lambda_h6_4) + (r_MatrixB_5_1 * r_MPC_lambda_h6_5) + (r_MatrixB_6_1 * r_MPC_lambda_h6_6) + (r_MatrixB_7_1 * r_MPC_lambda_h6_7) + (r_MatrixB_8_1 * r_MPC_lambda_h6_8));
r_MPC_u_h6_1 := r_MPC_u_h6_1 - (rMPC_Step_Size * r_MPC_grad_h6_1);
IF r_MPC_u_h6_1 > rMPC_u_Max THEN r_MPC_u_h6_1 := rMPC_u_Max; END_IF;
IF r_MPC_u_h6_1 < rMPC_u_Min THEN r_MPC_u_h6_1 := rMPC_u_Min; END_IF;
r_MPC_grad_h6_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_h6_2) + ((r_MatrixB_1_2 * r_MPC_lambda_h6_1) + (r_MatrixB_2_2 * r_MPC_lambda_h6_2) + (r_MatrixB_3_2 * r_MPC_lambda_h6_3) + (r_MatrixB_4_2 * r_MPC_lambda_h6_4) + (r_MatrixB_5_2 * r_MPC_lambda_h6_5) + (r_MatrixB_6_2 * r_MPC_lambda_h6_6) + (r_MatrixB_7_2 * r_MPC_lambda_h6_7) + (r_MatrixB_8_2 * r_MPC_lambda_h6_8));
r_MPC_u_h6_2 := r_MPC_u_h6_2 - (rMPC_Step_Size * r_MPC_grad_h6_2);
IF r_MPC_u_h6_2 > rMPC_u_Max THEN r_MPC_u_h6_2 := rMPC_u_Max; END_IF;
IF r_MPC_u_h6_2 < rMPC_u_Min THEN r_MPC_u_h6_2 := rMPC_u_Min; END_IF;
r_MPC_grad_h6_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_h6_3) + ((r_MatrixB_1_3 * r_MPC_lambda_h6_1) + (r_MatrixB_2_3 * r_MPC_lambda_h6_2) + (r_MatrixB_3_3 * r_MPC_lambda_h6_3) + (r_MatrixB_4_3 * r_MPC_lambda_h6_4) + (r_MatrixB_5_3 * r_MPC_lambda_h6_5) + (r_MatrixB_6_3 * r_MPC_lambda_h6_6) + (r_MatrixB_7_3 * r_MPC_lambda_h6_7) + (r_MatrixB_8_3 * r_MPC_lambda_h6_8));
r_MPC_u_h6_3 := r_MPC_u_h6_3 - (rMPC_Step_Size * r_MPC_grad_h6_3);
IF r_MPC_u_h6_3 > rMPC_u_Max THEN r_MPC_u_h6_3 := rMPC_u_Max; END_IF;
IF r_MPC_u_h6_3 < rMPC_u_Min THEN r_MPC_u_h6_3 := rMPC_u_Min; END_IF;

(* Horizon Stage h = 7 Actuator Gradient & Velocity Projection *)
r_MPC_grad_h7_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_h7_1) + ((r_MatrixB_1_1 * r_MPC_lambda_h7_1) + (r_MatrixB_2_1 * r_MPC_lambda_h7_2) + (r_MatrixB_3_1 * r_MPC_lambda_h7_3) + (r_MatrixB_4_1 * r_MPC_lambda_h7_4) + (r_MatrixB_5_1 * r_MPC_lambda_h7_5) + (r_MatrixB_6_1 * r_MPC_lambda_h7_6) + (r_MatrixB_7_1 * r_MPC_lambda_h7_7) + (r_MatrixB_8_1 * r_MPC_lambda_h7_8));
r_MPC_u_h7_1 := r_MPC_u_h7_1 - (rMPC_Step_Size * r_MPC_grad_h7_1);
IF r_MPC_u_h7_1 > rMPC_u_Max THEN r_MPC_u_h7_1 := rMPC_u_Max; END_IF;
IF r_MPC_u_h7_1 < rMPC_u_Min THEN r_MPC_u_h7_1 := rMPC_u_Min; END_IF;
r_MPC_grad_h7_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_h7_2) + ((r_MatrixB_1_2 * r_MPC_lambda_h7_1) + (r_MatrixB_2_2 * r_MPC_lambda_h7_2) + (r_MatrixB_3_2 * r_MPC_lambda_h7_3) + (r_MatrixB_4_2 * r_MPC_lambda_h7_4) + (r_MatrixB_5_2 * r_MPC_lambda_h7_5) + (r_MatrixB_6_2 * r_MPC_lambda_h7_6) + (r_MatrixB_7_2 * r_MPC_lambda_h7_7) + (r_MatrixB_8_2 * r_MPC_lambda_h7_8));
r_MPC_u_h7_2 := r_MPC_u_h7_2 - (rMPC_Step_Size * r_MPC_grad_h7_2);
IF r_MPC_u_h7_2 > rMPC_u_Max THEN r_MPC_u_h7_2 := rMPC_u_Max; END_IF;
IF r_MPC_u_h7_2 < rMPC_u_Min THEN r_MPC_u_h7_2 := rMPC_u_Min; END_IF;
r_MPC_grad_h7_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_h7_3) + ((r_MatrixB_1_3 * r_MPC_lambda_h7_1) + (r_MatrixB_2_3 * r_MPC_lambda_h7_2) + (r_MatrixB_3_3 * r_MPC_lambda_h7_3) + (r_MatrixB_4_3 * r_MPC_lambda_h7_4) + (r_MatrixB_5_3 * r_MPC_lambda_h7_5) + (r_MatrixB_6_3 * r_MPC_lambda_h7_6) + (r_MatrixB_7_3 * r_MPC_lambda_h7_7) + (r_MatrixB_8_3 * r_MPC_lambda_h7_8));
r_MPC_u_h7_3 := r_MPC_u_h7_3 - (rMPC_Step_Size * r_MPC_grad_h7_3);
IF r_MPC_u_h7_3 > rMPC_u_Max THEN r_MPC_u_h7_3 := rMPC_u_Max; END_IF;
IF r_MPC_u_h7_3 < rMPC_u_Min THEN r_MPC_u_h7_3 := rMPC_u_Min; END_IF;

(* ==================== STEP 3.6: ACTUATOR OUTPUT COMMAND MAPPING ==================== *)
(* Extract Stage 0 optimal control velocity [mm/s] *)
rMast1_Velocity_Cmd_mms := r_MPC_u_h0_1;
rMast2_Velocity_Cmd_mms := r_MPC_u_h0_2;
rMast3_Velocity_Cmd_mms := r_MPC_u_h0_3;

(* Map vertical velocity [-120..+150 mm/s] to bipolar servo valve current [-40.0..+40.0 mA] *)
IF rMast1_Velocity_Cmd_mms >= 0.0 THEN
    rMast1_Servo_Valve_mA := (rMast1_Velocity_Cmd_mms / 150.0) * 40.0;
ELSE
    rMast1_Servo_Valve_mA := (rMast1_Velocity_Cmd_mms / 120.0) * 40.0;
END_IF;

IF rMast2_Velocity_Cmd_mms >= 0.0 THEN
    rMast2_Servo_Valve_mA := (rMast2_Velocity_Cmd_mms / 150.0) * 40.0;
ELSE
    rMast2_Servo_Valve_mA := (rMast2_Velocity_Cmd_mms / 120.0) * 40.0;
END_IF;

IF rMast3_Velocity_Cmd_mms >= 0.0 THEN
    rMast3_Servo_Valve_mA := (rMast3_Velocity_Cmd_mms / 150.0) * 40.0;
ELSE
    rMast3_Servo_Valve_mA := (rMast3_Velocity_Cmd_mms / 120.0) * 40.0;
END_IF;

(* Clamp servo valve currents to maximum permissible rating [-40.0..+40.0 mA] *)
IF rMast1_Servo_Valve_mA > 40.0 THEN rMast1_Servo_Valve_mA := 40.0; END_IF;
IF rMast1_Servo_Valve_mA < -40.0 THEN rMast1_Servo_Valve_mA := -40.0; END_IF;
IF rMast2_Servo_Valve_mA > 40.0 THEN rMast2_Servo_Valve_mA := 40.0; END_IF;
IF rMast2_Servo_Valve_mA < -40.0 THEN rMast2_Servo_Valve_mA := -40.0; END_IF;
IF rMast3_Servo_Valve_mA > 40.0 THEN rMast3_Servo_Valve_mA := 40.0; END_IF;
IF rMast3_Servo_Valve_mA < -40.0 THEN rMast3_Servo_Valve_mA := -40.0; END_IF;

(* Transformer On-Load Tap Changer (OLTC) Supervisory Recommendation *)
rTempCalc1 := (rTarget_Steel_Temp_degC - r_State_x_est_4); (* Thermal error [deg C] *)
IF rTempCalc1 > 35.0 THEN
    nTransformer_Tap_Recommended := 20; (* High heating power tap *)
ELSIF rTempCalc1 > 15.0 THEN
    nTransformer_Tap_Recommended := 16; (* Medium heating power tap *)
ELSIF rTempCalc1 > 5.0 THEN
    nTransformer_Tap_Recommended := 12; (* Holding/trimming tap *)
ELSE
    nTransformer_Tap_Recommended := 8;  (* Low thermal maintenance tap *)
END_IF;

IF nTransformer_Tap_Recommended > nTransformer_Tap_Actual THEN
    bTransformer_Tap_Raise := TRUE;
    bTransformer_Tap_Lower := FALSE;
ELSIF nTransformer_Tap_Recommended < nTransformer_Tap_Actual THEN
    bTransformer_Tap_Raise := FALSE;
    bTransformer_Tap_Lower := TRUE;
ELSE
    bTransformer_Tap_Raise := FALSE;
    bTransformer_Tap_Lower := FALSE;
END_IF;

(* Bottom Porous Plug Mass Flow Rate Regulators *)
IF bDesulfurization_Active THEN
    rPlug1_Argon_Valve_Pct := 75.0;
    rPlug2_Argon_Valve_Pct := 75.0;
ELSIF bSoftRinse_Active THEN
    rPlug1_Argon_Valve_Pct := 20.0;
    rPlug2_Argon_Valve_Pct := 20.0;
ELSE
    rPlug1_Argon_Valve_Pct := 45.0;
    rPlug2_Argon_Valve_Pct := 45.0;
END_IF;

(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                               *)
(* Standard: ANSI/ISA-TR88.00.02 PackML State Model for Automated Industrial Machinery                 *)
(* States: 1=Clearing, 2=Stopped, 3=Starting, 4=Idle, 5=Suspended, 6=Execute, 7=Stopping, 8=Aborting,    *)
(*         9=Aborted, 10=Holding, 11=Held, 12=Unholding, 13=Suspending, 14=Unsuspending, 15=Resetting,   *)
(*         16=Completing, 17=Complete                                                                   *)
(* ==================================================================================================== *)

(* State Dwell Timer Accumulation *)
IF bClock_Pulse_10ms THEN
    dintPackML_State_Timer_ms := dintPackML_State_Timer_ms + 10;
    IF nPackML_State = 6 THEN
        dintSubState_Timer_ms := dintSubState_Timer_ms + 10;
    ELSE
        dintSubState_Timer_ms := 0;
    END_IF;
END_IF;

(* Global Fast Abort Check *)
IF bCmd_PackML_Abort OR bSafety_Master_Tripped THEN
    nPackML_NextState := 8; (* ABORTING *)
END_IF;

(* Main PackML Finite State Machine Execution *)
CASE nPackML_State OF
    1: (* CLEARING *)
        sPackML_State_String := 'CLEARING';
        dwPackML_Current_State := 1;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := TRUE;
        bElectrode_BoreIn_Active := FALSE;
        bDesulfurization_Active := FALSE;
        bSoftRinse_Active := FALSE;
        IF dintPackML_State_Timer_ms >= 1000 THEN
            nPackML_NextState := 2; (* Transition to STOPPED *)
        END_IF;
        
    2: (* STOPPED *)
        sPackML_State_String := 'STOPPED';
        dwPackML_Current_State := 2;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF bCmd_PackML_Reset THEN
            nPackML_NextState := 15; (* Transition to RESETTING *)
        END_IF;
        
    3: (* STARTING *)
        sPackML_State_String := 'STARTING';
        dwPackML_Current_State := 3;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF (dintPackML_State_Timer_ms >= 1500) AND bRoof_Hydraulic_Locked_ChA AND bRoof_Hydraulic_Locked_ChB THEN
            nPackML_NextState := 6; (* Transition to EXECUTE *)
            nSubState_Step := 1;    (* Begin with sub-state 1 *)
        END_IF;
        
    4: (* IDLE *)
        sPackML_State_String := 'IDLE';
        dwPackML_Current_State := 4;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF bCmd_PackML_Start THEN
            nPackML_NextState := 3; (* Transition to STARTING *)
        END_IF;
        
    5: (* SUSPENDED *)
        sPackML_State_String := 'SUSPENDED';
        dwPackML_Current_State := 5;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF bCmd_PackML_Unhold THEN
            nPackML_NextState := 14; (* Transition to UNSUSPENDING *)
        END_IF;
        
    6: (* EXECUTE — METALLURGICAL REFINING SEQUENCE *)
        sPackML_State_String := 'EXECUTE';
        dwPackML_Current_State := 6;
        bPackML_Status_Executing := TRUE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        nPackML_Execute_SubState := nSubState_Step;
        
        IF bCmd_PackML_Hold THEN
            nPackML_NextState := 10; (* Transition to HOLDING *)
        ELSIF bCmd_PackML_Stop THEN
            nPackML_NextState := 7;  (* Transition to STOPPING *)
        END_IF;
        
        (* 11-Step Secondary Metallurgy Refining Progression *)
        CASE nSubState_Step OF
            1: (* Sub-step 1: Roof Lower & Mechanical Pin Lock *)
                IF bRoof_Hydraulic_Locked_ChA AND bRoof_Hydraulic_Locked_ChB THEN
                    nSubState_Step := 2;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            2: (* Sub-step 2: Porous Plug Argon Pre-purge & Backpressure Test *)
                IF (rTMR_Plug1_Press_Voted_bar >= 2.5) AND (rTMR_Plug2_Press_Voted_bar >= 2.5) AND (dintSubState_Timer_ms >= 5000) THEN
                    nSubState_Step := 3;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            3: (* Sub-step 3: Electrode Bore-In & Low-Power Arc Ignition *)
                bElectrode_BoreIn_Active := TRUE;
                IF (rTotal_Active_Power_MW >= 8.0) AND (dintSubState_Timer_ms >= 10000) THEN
                    bElectrode_BoreIn_Active := FALSE;
                    nSubState_Step := 4;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            4: (* Sub-step 4: Main Arc Heating & Dynamic Impedance Regulation *)
                IF (r_State_x_est_4 >= (rTarget_Steel_Temp_degC - 20.0)) OR (dintSubState_Timer_ms >= 900000) THEN
                    nSubState_Step := 5;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            5: (* Sub-step 5: Synthetic Slag Lime & Flux Additions *)
                IF (rDynamic_Basicity_B2 >= 2.8) AND (dintSubState_Timer_ms >= 60000) THEN
                    nSubState_Step := 6;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            6: (* Sub-step 6: Aluminum Deoxidation & Oxygen Activity Nulling *)
                IF (r_State_x_est_5 <= 15.0) AND (dintSubState_Timer_ms >= 90000) THEN
                    nSubState_Step := 7;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            7: (* Sub-step 7: High-Intensity Argon Stirring for Deep Desulfurization *)
                bDesulfurization_Active := TRUE;
                IF (r_State_x_est_6 <= rTarget_Sulfur_Pct) OR (dintSubState_Timer_ms >= 600000) THEN
                    bDesulfurization_Active := FALSE;
                    nSubState_Step := 8;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            8: (* Sub-step 8: Gentle Argon Soft-Rinse for Inclusion Flotation *)
                bSoftRinse_Active := TRUE;
                IF dintSubState_Timer_ms >= 180000 THEN
                    bSoftRinse_Active := FALSE;
                    nSubState_Step := 9;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            9: (* Sub-step 9: Final Bath Temperature & Celox Chemistry Trimming *)
                IF (ABS(r_State_x_est_4 - rTarget_Steel_Temp_degC) <= 3.0) AND (dintSubState_Timer_ms >= 60000) THEN
                    nSubState_Step := 10;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            10: (* Sub-step 10: CaSi Cored Wire Inclusion Morphology Treatment *)
                IF dintSubState_Timer_ms >= 90000 THEN
                    nSubState_Step := 11;
                    dintSubState_Timer_ms := 0;
                END_IF;
                
            11: (* Sub-step 11: Arc Extinction & Refining Completion *)
                nPackML_NextState := 16; (* Transition to COMPLETING *)
        END_CASE;
        
    7: (* STOPPING *)
        sPackML_State_String := 'STOPPING';
        dwPackML_Current_State := 7;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF dintPackML_State_Timer_ms >= 2000 THEN
            nPackML_NextState := 2; (* Transition to STOPPED *)
        END_IF;
        
    8: (* ABORTING *)
        sPackML_State_String := 'ABORTING';
        dwPackML_Current_State := 8;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := TRUE;
        IF dintPackML_State_Timer_ms >= 1000 THEN
            nPackML_NextState := 9; (* Transition to ABORTED *)
        END_IF;
        
    9: (* ABORTED *)
        sPackML_State_String := 'ABORTED';
        dwPackML_Current_State := 9;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := TRUE;
        IF bCmd_PackML_Clear THEN
            nPackML_NextState := 1; (* Transition to CLEARING *)
        END_IF;
        
    10: (* HOLDING *)
        sPackML_State_String := 'HOLDING';
        dwPackML_Current_State := 10;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := TRUE;
        bPackML_Status_Faulted := FALSE;
        IF dintPackML_State_Timer_ms >= 1000 THEN
            nPackML_NextState := 11; (* Transition to HELD *)
        END_IF;
        
    11: (* HELD *)
        sPackML_State_String := 'HELD';
        dwPackML_Current_State := 11;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := TRUE;
        bPackML_Status_Faulted := FALSE;
        IF bCmd_PackML_Unhold THEN
            nPackML_NextState := 12; (* Transition to UNHOLDING *)
        END_IF;
        
    12: (* UNHOLDING *)
        sPackML_State_String := 'UNHOLDING';
        dwPackML_Current_State := 12;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := TRUE;
        bPackML_Status_Faulted := FALSE;
        IF dintPackML_State_Timer_ms >= 1000 THEN
            nPackML_NextState := 6; (* Resume EXECUTE *)
        END_IF;
        
    13: (* SUSPENDING *)
        sPackML_State_String := 'SUSPENDING';
        dwPackML_Current_State := 13;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF dintPackML_State_Timer_ms >= 1000 THEN
            nPackML_NextState := 5; (* Transition to SUSPENDED *)
        END_IF;
        
    14: (* UNSUSPENDING *)
        sPackML_State_String := 'UNSUSPENDING';
        dwPackML_Current_State := 14;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF dintPackML_State_Timer_ms >= 1000 THEN
            nPackML_NextState := 6; (* Resume EXECUTE *)
        END_IF;
        
    15: (* RESETTING *)
        sPackML_State_String := 'RESETTING';
        dwPackML_Current_State := 15;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF dintPackML_State_Timer_ms >= 1500 THEN
            nPackML_NextState := 4; (* Transition to IDLE *)
        END_IF;
        
    16: (* COMPLETING *)
        sPackML_State_String := 'COMPLETING';
        dwPackML_Current_State := 16;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF dintPackML_State_Timer_ms >= 3000 THEN
            nPackML_NextState := 17; (* Transition to COMPLETE *)
        END_IF;
        
    17: (* COMPLETE *)
        sPackML_State_String := 'COMPLETE';
        dwPackML_Current_State := 17;
        bPackML_Status_Executing := FALSE;
        bPackML_Status_Holding := FALSE;
        bPackML_Status_Faulted := FALSE;
        IF bCmd_PackML_Reset THEN
            nPackML_NextState := 15; (* Transition to RESETTING *)
        END_IF;
END_CASE;

(* State Transition Execution *)
IF nPackML_NextState <> nPackML_State THEN
    nPackML_PrevState := nPackML_State;
    nPackML_State := nPackML_NextState;
    dintPackML_State_Timer_ms := 0;
END_IF;

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)
(* Standard: ANSI/ISA-18.2-2016 Management of Alarm Systems for the Process Industries                   *)
(* Tiers: Critical (HH), High (H), Medium (L), Low (LL) with Debounce, Hysteresis & Priority Escalation *)
(* ==================================================================================================== *)

(* --- ALARM CHANNEL 01: PhaseA_Impedance --- *)
r_Alm_PV_01 := rPhaseA_Impedance_Actual_mOhm;
r_Alm_HH_Lim_01 := 6.5; r_Alm_H_Lim_01 := 4.8; r_Alm_L_Lim_01 := 2.2; r_Alm_LL_Lim_01 := 1.2; r_Alm_DB_01 := 0.15;
IF r_Alm_PV_01 >= r_Alm_HH_Lim_01 THEN
    IF i_Alm_Debounce_01 < 5 THEN i_Alm_Debounce_01 := i_Alm_Debounce_01 + 1; END_IF;
    IF i_Alm_Debounce_01 >= 5 THEN b_Alm_Act_HH_01 := TRUE; END_IF;
ELSIF r_Alm_PV_01 <= (r_Alm_HH_Lim_01 - r_Alm_DB_01) THEN
    b_Alm_Act_HH_01 := FALSE; b_Alm_Ack_HH_01 := FALSE; i_Alm_Debounce_01 := 0;
END_IF;
IF (r_Alm_PV_01 >= r_Alm_H_Lim_01) AND (r_Alm_PV_01 < r_Alm_HH_Lim_01) THEN
    b_Alm_Act_H_01 := TRUE;
ELSIF r_Alm_PV_01 <= (r_Alm_H_Lim_01 - r_Alm_DB_01) THEN
    b_Alm_Act_H_01 := FALSE; b_Alm_Ack_H_01 := FALSE;
END_IF;
IF (r_Alm_PV_01 <= r_Alm_L_Lim_01) AND (r_Alm_PV_01 > r_Alm_LL_Lim_01) THEN
    b_Alm_Act_L_01 := TRUE;
ELSIF r_Alm_PV_01 >= (r_Alm_L_Lim_01 + r_Alm_DB_01) THEN
    b_Alm_Act_L_01 := FALSE; b_Alm_Ack_L_01 := FALSE;
END_IF;
IF r_Alm_PV_01 <= r_Alm_LL_Lim_01 THEN
    b_Alm_Act_LL_01 := TRUE;
ELSIF r_Alm_PV_01 >= (r_Alm_LL_Lim_01 + r_Alm_DB_01) THEN
    b_Alm_Act_LL_01 := FALSE; b_Alm_Ack_LL_01 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_01 THEN b_Alm_Ack_HH_01 := TRUE; END_IF;
    IF b_Alm_Act_H_01 THEN b_Alm_Ack_H_01 := TRUE; END_IF;
    IF b_Alm_Act_L_01 THEN b_Alm_Ack_L_01 := TRUE; END_IF;
    IF b_Alm_Act_LL_01 THEN b_Alm_Ack_LL_01 := TRUE; END_IF;
    dint_Alm_Escalate_01_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_01 OR b_Alm_Act_H_01) AND NOT (b_Alm_Ack_HH_01 AND b_Alm_Ack_H_01) THEN
    dint_Alm_Escalate_01_ms := dint_Alm_Escalate_01_ms + 100;
END_IF;

(* --- ALARM CHANNEL 02: PhaseB_Impedance --- *)
r_Alm_PV_02 := rPhaseB_Impedance_Actual_mOhm;
r_Alm_HH_Lim_02 := 6.5; r_Alm_H_Lim_02 := 4.8; r_Alm_L_Lim_02 := 2.2; r_Alm_LL_Lim_02 := 1.2; r_Alm_DB_02 := 0.15;
IF r_Alm_PV_02 >= r_Alm_HH_Lim_02 THEN
    IF i_Alm_Debounce_02 < 5 THEN i_Alm_Debounce_02 := i_Alm_Debounce_02 + 1; END_IF;
    IF i_Alm_Debounce_02 >= 5 THEN b_Alm_Act_HH_02 := TRUE; END_IF;
ELSIF r_Alm_PV_02 <= (r_Alm_HH_Lim_02 - r_Alm_DB_02) THEN
    b_Alm_Act_HH_02 := FALSE; b_Alm_Ack_HH_02 := FALSE; i_Alm_Debounce_02 := 0;
END_IF;
IF (r_Alm_PV_02 >= r_Alm_H_Lim_02) AND (r_Alm_PV_02 < r_Alm_HH_Lim_02) THEN
    b_Alm_Act_H_02 := TRUE;
ELSIF r_Alm_PV_02 <= (r_Alm_H_Lim_02 - r_Alm_DB_02) THEN
    b_Alm_Act_H_02 := FALSE; b_Alm_Ack_H_02 := FALSE;
END_IF;
IF (r_Alm_PV_02 <= r_Alm_L_Lim_02) AND (r_Alm_PV_02 > r_Alm_LL_Lim_02) THEN
    b_Alm_Act_L_02 := TRUE;
ELSIF r_Alm_PV_02 >= (r_Alm_L_Lim_02 + r_Alm_DB_02) THEN
    b_Alm_Act_L_02 := FALSE; b_Alm_Ack_L_02 := FALSE;
END_IF;
IF r_Alm_PV_02 <= r_Alm_LL_Lim_02 THEN
    b_Alm_Act_LL_02 := TRUE;
ELSIF r_Alm_PV_02 >= (r_Alm_LL_Lim_02 + r_Alm_DB_02) THEN
    b_Alm_Act_LL_02 := FALSE; b_Alm_Ack_LL_02 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_02 THEN b_Alm_Ack_HH_02 := TRUE; END_IF;
    IF b_Alm_Act_H_02 THEN b_Alm_Ack_H_02 := TRUE; END_IF;
    IF b_Alm_Act_L_02 THEN b_Alm_Ack_L_02 := TRUE; END_IF;
    IF b_Alm_Act_LL_02 THEN b_Alm_Ack_LL_02 := TRUE; END_IF;
    dint_Alm_Escalate_02_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_02 OR b_Alm_Act_H_02) AND NOT (b_Alm_Ack_HH_02 AND b_Alm_Ack_H_02) THEN
    dint_Alm_Escalate_02_ms := dint_Alm_Escalate_02_ms + 100;
END_IF;

(* --- ALARM CHANNEL 03: PhaseC_Impedance --- *)
r_Alm_PV_03 := rPhaseC_Impedance_Actual_mOhm;
r_Alm_HH_Lim_03 := 6.5; r_Alm_H_Lim_03 := 4.8; r_Alm_L_Lim_03 := 2.2; r_Alm_LL_Lim_03 := 1.2; r_Alm_DB_03 := 0.15;
IF r_Alm_PV_03 >= r_Alm_HH_Lim_03 THEN
    IF i_Alm_Debounce_03 < 5 THEN i_Alm_Debounce_03 := i_Alm_Debounce_03 + 1; END_IF;
    IF i_Alm_Debounce_03 >= 5 THEN b_Alm_Act_HH_03 := TRUE; END_IF;
ELSIF r_Alm_PV_03 <= (r_Alm_HH_Lim_03 - r_Alm_DB_03) THEN
    b_Alm_Act_HH_03 := FALSE; b_Alm_Ack_HH_03 := FALSE; i_Alm_Debounce_03 := 0;
END_IF;
IF (r_Alm_PV_03 >= r_Alm_H_Lim_03) AND (r_Alm_PV_03 < r_Alm_HH_Lim_03) THEN
    b_Alm_Act_H_03 := TRUE;
ELSIF r_Alm_PV_03 <= (r_Alm_H_Lim_03 - r_Alm_DB_03) THEN
    b_Alm_Act_H_03 := FALSE; b_Alm_Ack_H_03 := FALSE;
END_IF;
IF (r_Alm_PV_03 <= r_Alm_L_Lim_03) AND (r_Alm_PV_03 > r_Alm_LL_Lim_03) THEN
    b_Alm_Act_L_03 := TRUE;
ELSIF r_Alm_PV_03 >= (r_Alm_L_Lim_03 + r_Alm_DB_03) THEN
    b_Alm_Act_L_03 := FALSE; b_Alm_Ack_L_03 := FALSE;
END_IF;
IF r_Alm_PV_03 <= r_Alm_LL_Lim_03 THEN
    b_Alm_Act_LL_03 := TRUE;
ELSIF r_Alm_PV_03 >= (r_Alm_LL_Lim_03 + r_Alm_DB_03) THEN
    b_Alm_Act_LL_03 := FALSE; b_Alm_Ack_LL_03 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_03 THEN b_Alm_Ack_HH_03 := TRUE; END_IF;
    IF b_Alm_Act_H_03 THEN b_Alm_Ack_H_03 := TRUE; END_IF;
    IF b_Alm_Act_L_03 THEN b_Alm_Ack_L_03 := TRUE; END_IF;
    IF b_Alm_Act_LL_03 THEN b_Alm_Ack_LL_03 := TRUE; END_IF;
    dint_Alm_Escalate_03_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_03 OR b_Alm_Act_H_03) AND NOT (b_Alm_Ack_HH_03 AND b_Alm_Ack_H_03) THEN
    dint_Alm_Escalate_03_ms := dint_Alm_Escalate_03_ms + 100;
END_IF;

(* --- ALARM CHANNEL 04: PhaseA_Current --- *)
r_Alm_PV_04 := rTMR_Current_PhaseA_Voted_kA;
r_Alm_HH_Lim_04 := 55.0; r_Alm_H_Lim_04 := 48.0; r_Alm_L_Lim_04 := 15.0; r_Alm_LL_Lim_04 := 5.0; r_Alm_DB_04 := 1.0;
IF r_Alm_PV_04 >= r_Alm_HH_Lim_04 THEN
    IF i_Alm_Debounce_04 < 5 THEN i_Alm_Debounce_04 := i_Alm_Debounce_04 + 1; END_IF;
    IF i_Alm_Debounce_04 >= 5 THEN b_Alm_Act_HH_04 := TRUE; END_IF;
ELSIF r_Alm_PV_04 <= (r_Alm_HH_Lim_04 - r_Alm_DB_04) THEN
    b_Alm_Act_HH_04 := FALSE; b_Alm_Ack_HH_04 := FALSE; i_Alm_Debounce_04 := 0;
END_IF;
IF (r_Alm_PV_04 >= r_Alm_H_Lim_04) AND (r_Alm_PV_04 < r_Alm_HH_Lim_04) THEN
    b_Alm_Act_H_04 := TRUE;
ELSIF r_Alm_PV_04 <= (r_Alm_H_Lim_04 - r_Alm_DB_04) THEN
    b_Alm_Act_H_04 := FALSE; b_Alm_Ack_H_04 := FALSE;
END_IF;
IF (r_Alm_PV_04 <= r_Alm_L_Lim_04) AND (r_Alm_PV_04 > r_Alm_LL_Lim_04) THEN
    b_Alm_Act_L_04 := TRUE;
ELSIF r_Alm_PV_04 >= (r_Alm_L_Lim_04 + r_Alm_DB_04) THEN
    b_Alm_Act_L_04 := FALSE; b_Alm_Ack_L_04 := FALSE;
END_IF;
IF r_Alm_PV_04 <= r_Alm_LL_Lim_04 THEN
    b_Alm_Act_LL_04 := TRUE;
ELSIF r_Alm_PV_04 >= (r_Alm_LL_Lim_04 + r_Alm_DB_04) THEN
    b_Alm_Act_LL_04 := FALSE; b_Alm_Ack_LL_04 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_04 THEN b_Alm_Ack_HH_04 := TRUE; END_IF;
    IF b_Alm_Act_H_04 THEN b_Alm_Ack_H_04 := TRUE; END_IF;
    IF b_Alm_Act_L_04 THEN b_Alm_Ack_L_04 := TRUE; END_IF;
    IF b_Alm_Act_LL_04 THEN b_Alm_Ack_LL_04 := TRUE; END_IF;
    dint_Alm_Escalate_04_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_04 OR b_Alm_Act_H_04) AND NOT (b_Alm_Ack_HH_04 AND b_Alm_Ack_H_04) THEN
    dint_Alm_Escalate_04_ms := dint_Alm_Escalate_04_ms + 100;
END_IF;

(* --- ALARM CHANNEL 05: PhaseB_Current --- *)
r_Alm_PV_05 := rTMR_Current_PhaseB_Voted_kA;
r_Alm_HH_Lim_05 := 55.0; r_Alm_H_Lim_05 := 48.0; r_Alm_L_Lim_05 := 15.0; r_Alm_LL_Lim_05 := 5.0; r_Alm_DB_05 := 1.0;
IF r_Alm_PV_05 >= r_Alm_HH_Lim_05 THEN
    IF i_Alm_Debounce_05 < 5 THEN i_Alm_Debounce_05 := i_Alm_Debounce_05 + 1; END_IF;
    IF i_Alm_Debounce_05 >= 5 THEN b_Alm_Act_HH_05 := TRUE; END_IF;
ELSIF r_Alm_PV_05 <= (r_Alm_HH_Lim_05 - r_Alm_DB_05) THEN
    b_Alm_Act_HH_05 := FALSE; b_Alm_Ack_HH_05 := FALSE; i_Alm_Debounce_05 := 0;
END_IF;
IF (r_Alm_PV_05 >= r_Alm_H_Lim_05) AND (r_Alm_PV_05 < r_Alm_HH_Lim_05) THEN
    b_Alm_Act_H_05 := TRUE;
ELSIF r_Alm_PV_05 <= (r_Alm_H_Lim_05 - r_Alm_DB_05) THEN
    b_Alm_Act_H_05 := FALSE; b_Alm_Ack_H_05 := FALSE;
END_IF;
IF (r_Alm_PV_05 <= r_Alm_L_Lim_05) AND (r_Alm_PV_05 > r_Alm_LL_Lim_05) THEN
    b_Alm_Act_L_05 := TRUE;
ELSIF r_Alm_PV_05 >= (r_Alm_L_Lim_05 + r_Alm_DB_05) THEN
    b_Alm_Act_L_05 := FALSE; b_Alm_Ack_L_05 := FALSE;
END_IF;
IF r_Alm_PV_05 <= r_Alm_LL_Lim_05 THEN
    b_Alm_Act_LL_05 := TRUE;
ELSIF r_Alm_PV_05 >= (r_Alm_LL_Lim_05 + r_Alm_DB_05) THEN
    b_Alm_Act_LL_05 := FALSE; b_Alm_Ack_LL_05 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_05 THEN b_Alm_Ack_HH_05 := TRUE; END_IF;
    IF b_Alm_Act_H_05 THEN b_Alm_Ack_H_05 := TRUE; END_IF;
    IF b_Alm_Act_L_05 THEN b_Alm_Ack_L_05 := TRUE; END_IF;
    IF b_Alm_Act_LL_05 THEN b_Alm_Ack_LL_05 := TRUE; END_IF;
    dint_Alm_Escalate_05_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_05 OR b_Alm_Act_H_05) AND NOT (b_Alm_Ack_HH_05 AND b_Alm_Ack_H_05) THEN
    dint_Alm_Escalate_05_ms := dint_Alm_Escalate_05_ms + 100;
END_IF;

(* --- ALARM CHANNEL 06: PhaseC_Current --- *)
r_Alm_PV_06 := rTMR_Current_PhaseC_Voted_kA;
r_Alm_HH_Lim_06 := 55.0; r_Alm_H_Lim_06 := 48.0; r_Alm_L_Lim_06 := 15.0; r_Alm_LL_Lim_06 := 5.0; r_Alm_DB_06 := 1.0;
IF r_Alm_PV_06 >= r_Alm_HH_Lim_06 THEN
    IF i_Alm_Debounce_06 < 5 THEN i_Alm_Debounce_06 := i_Alm_Debounce_06 + 1; END_IF;
    IF i_Alm_Debounce_06 >= 5 THEN b_Alm_Act_HH_06 := TRUE; END_IF;
ELSIF r_Alm_PV_06 <= (r_Alm_HH_Lim_06 - r_Alm_DB_06) THEN
    b_Alm_Act_HH_06 := FALSE; b_Alm_Ack_HH_06 := FALSE; i_Alm_Debounce_06 := 0;
END_IF;
IF (r_Alm_PV_06 >= r_Alm_H_Lim_06) AND (r_Alm_PV_06 < r_Alm_HH_Lim_06) THEN
    b_Alm_Act_H_06 := TRUE;
ELSIF r_Alm_PV_06 <= (r_Alm_H_Lim_06 - r_Alm_DB_06) THEN
    b_Alm_Act_H_06 := FALSE; b_Alm_Ack_H_06 := FALSE;
END_IF;
IF (r_Alm_PV_06 <= r_Alm_L_Lim_06) AND (r_Alm_PV_06 > r_Alm_LL_Lim_06) THEN
    b_Alm_Act_L_06 := TRUE;
ELSIF r_Alm_PV_06 >= (r_Alm_L_Lim_06 + r_Alm_DB_06) THEN
    b_Alm_Act_L_06 := FALSE; b_Alm_Ack_L_06 := FALSE;
END_IF;
IF r_Alm_PV_06 <= r_Alm_LL_Lim_06 THEN
    b_Alm_Act_LL_06 := TRUE;
ELSIF r_Alm_PV_06 >= (r_Alm_LL_Lim_06 + r_Alm_DB_06) THEN
    b_Alm_Act_LL_06 := FALSE; b_Alm_Ack_LL_06 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_06 THEN b_Alm_Ack_HH_06 := TRUE; END_IF;
    IF b_Alm_Act_H_06 THEN b_Alm_Ack_H_06 := TRUE; END_IF;
    IF b_Alm_Act_L_06 THEN b_Alm_Ack_L_06 := TRUE; END_IF;
    IF b_Alm_Act_LL_06 THEN b_Alm_Ack_LL_06 := TRUE; END_IF;
    dint_Alm_Escalate_06_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_06 OR b_Alm_Act_H_06) AND NOT (b_Alm_Ack_HH_06 AND b_Alm_Ack_H_06) THEN
    dint_Alm_Escalate_06_ms := dint_Alm_Escalate_06_ms + 100;
END_IF;

(* --- ALARM CHANNEL 07: PhaseA_Voltage --- *)
r_Alm_PV_07 := rTMR_Voltage_PhaseA_Voted_V;
r_Alm_HH_Lim_07 := 320.0; r_Alm_H_Lim_07 := 280.0; r_Alm_L_Lim_07 := 90.0; r_Alm_LL_Lim_07 := 40.0; r_Alm_DB_07 := 5.0;
IF r_Alm_PV_07 >= r_Alm_HH_Lim_07 THEN
    IF i_Alm_Debounce_07 < 5 THEN i_Alm_Debounce_07 := i_Alm_Debounce_07 + 1; END_IF;
    IF i_Alm_Debounce_07 >= 5 THEN b_Alm_Act_HH_07 := TRUE; END_IF;
ELSIF r_Alm_PV_07 <= (r_Alm_HH_Lim_07 - r_Alm_DB_07) THEN
    b_Alm_Act_HH_07 := FALSE; b_Alm_Ack_HH_07 := FALSE; i_Alm_Debounce_07 := 0;
END_IF;
IF (r_Alm_PV_07 >= r_Alm_H_Lim_07) AND (r_Alm_PV_07 < r_Alm_HH_Lim_07) THEN
    b_Alm_Act_H_07 := TRUE;
ELSIF r_Alm_PV_07 <= (r_Alm_H_Lim_07 - r_Alm_DB_07) THEN
    b_Alm_Act_H_07 := FALSE; b_Alm_Ack_H_07 := FALSE;
END_IF;
IF (r_Alm_PV_07 <= r_Alm_L_Lim_07) AND (r_Alm_PV_07 > r_Alm_LL_Lim_07) THEN
    b_Alm_Act_L_07 := TRUE;
ELSIF r_Alm_PV_07 >= (r_Alm_L_Lim_07 + r_Alm_DB_07) THEN
    b_Alm_Act_L_07 := FALSE; b_Alm_Ack_L_07 := FALSE;
END_IF;
IF r_Alm_PV_07 <= r_Alm_LL_Lim_07 THEN
    b_Alm_Act_LL_07 := TRUE;
ELSIF r_Alm_PV_07 >= (r_Alm_LL_Lim_07 + r_Alm_DB_07) THEN
    b_Alm_Act_LL_07 := FALSE; b_Alm_Ack_LL_07 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_07 THEN b_Alm_Ack_HH_07 := TRUE; END_IF;
    IF b_Alm_Act_H_07 THEN b_Alm_Ack_H_07 := TRUE; END_IF;
    IF b_Alm_Act_L_07 THEN b_Alm_Ack_L_07 := TRUE; END_IF;
    IF b_Alm_Act_LL_07 THEN b_Alm_Ack_LL_07 := TRUE; END_IF;
    dint_Alm_Escalate_07_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_07 OR b_Alm_Act_H_07) AND NOT (b_Alm_Ack_HH_07 AND b_Alm_Ack_H_07) THEN
    dint_Alm_Escalate_07_ms := dint_Alm_Escalate_07_ms + 100;
END_IF;

(* --- ALARM CHANNEL 08: PhaseB_Voltage --- *)
r_Alm_PV_08 := rTMR_Voltage_PhaseB_Voted_V;
r_Alm_HH_Lim_08 := 320.0; r_Alm_H_Lim_08 := 280.0; r_Alm_L_Lim_08 := 90.0; r_Alm_LL_Lim_08 := 40.0; r_Alm_DB_08 := 5.0;
IF r_Alm_PV_08 >= r_Alm_HH_Lim_08 THEN
    IF i_Alm_Debounce_08 < 5 THEN i_Alm_Debounce_08 := i_Alm_Debounce_08 + 1; END_IF;
    IF i_Alm_Debounce_08 >= 5 THEN b_Alm_Act_HH_08 := TRUE; END_IF;
ELSIF r_Alm_PV_08 <= (r_Alm_HH_Lim_08 - r_Alm_DB_08) THEN
    b_Alm_Act_HH_08 := FALSE; b_Alm_Ack_HH_08 := FALSE; i_Alm_Debounce_08 := 0;
END_IF;
IF (r_Alm_PV_08 >= r_Alm_H_Lim_08) AND (r_Alm_PV_08 < r_Alm_HH_Lim_08) THEN
    b_Alm_Act_H_08 := TRUE;
ELSIF r_Alm_PV_08 <= (r_Alm_H_Lim_08 - r_Alm_DB_08) THEN
    b_Alm_Act_H_08 := FALSE; b_Alm_Ack_H_08 := FALSE;
END_IF;
IF (r_Alm_PV_08 <= r_Alm_L_Lim_08) AND (r_Alm_PV_08 > r_Alm_LL_Lim_08) THEN
    b_Alm_Act_L_08 := TRUE;
ELSIF r_Alm_PV_08 >= (r_Alm_L_Lim_08 + r_Alm_DB_08) THEN
    b_Alm_Act_L_08 := FALSE; b_Alm_Ack_L_08 := FALSE;
END_IF;
IF r_Alm_PV_08 <= r_Alm_LL_Lim_08 THEN
    b_Alm_Act_LL_08 := TRUE;
ELSIF r_Alm_PV_08 >= (r_Alm_LL_Lim_08 + r_Alm_DB_08) THEN
    b_Alm_Act_LL_08 := FALSE; b_Alm_Ack_LL_08 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_08 THEN b_Alm_Ack_HH_08 := TRUE; END_IF;
    IF b_Alm_Act_H_08 THEN b_Alm_Ack_H_08 := TRUE; END_IF;
    IF b_Alm_Act_L_08 THEN b_Alm_Ack_L_08 := TRUE; END_IF;
    IF b_Alm_Act_LL_08 THEN b_Alm_Ack_LL_08 := TRUE; END_IF;
    dint_Alm_Escalate_08_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_08 OR b_Alm_Act_H_08) AND NOT (b_Alm_Ack_HH_08 AND b_Alm_Ack_H_08) THEN
    dint_Alm_Escalate_08_ms := dint_Alm_Escalate_08_ms + 100;
END_IF;

(* --- ALARM CHANNEL 09: PhaseC_Voltage --- *)
r_Alm_PV_09 := rTMR_Voltage_PhaseC_Voted_V;
r_Alm_HH_Lim_09 := 320.0; r_Alm_H_Lim_09 := 280.0; r_Alm_L_Lim_09 := 90.0; r_Alm_LL_Lim_09 := 40.0; r_Alm_DB_09 := 5.0;
IF r_Alm_PV_09 >= r_Alm_HH_Lim_09 THEN
    IF i_Alm_Debounce_09 < 5 THEN i_Alm_Debounce_09 := i_Alm_Debounce_09 + 1; END_IF;
    IF i_Alm_Debounce_09 >= 5 THEN b_Alm_Act_HH_09 := TRUE; END_IF;
ELSIF r_Alm_PV_09 <= (r_Alm_HH_Lim_09 - r_Alm_DB_09) THEN
    b_Alm_Act_HH_09 := FALSE; b_Alm_Ack_HH_09 := FALSE; i_Alm_Debounce_09 := 0;
END_IF;
IF (r_Alm_PV_09 >= r_Alm_H_Lim_09) AND (r_Alm_PV_09 < r_Alm_HH_Lim_09) THEN
    b_Alm_Act_H_09 := TRUE;
ELSIF r_Alm_PV_09 <= (r_Alm_H_Lim_09 - r_Alm_DB_09) THEN
    b_Alm_Act_H_09 := FALSE; b_Alm_Ack_H_09 := FALSE;
END_IF;
IF (r_Alm_PV_09 <= r_Alm_L_Lim_09) AND (r_Alm_PV_09 > r_Alm_LL_Lim_09) THEN
    b_Alm_Act_L_09 := TRUE;
ELSIF r_Alm_PV_09 >= (r_Alm_L_Lim_09 + r_Alm_DB_09) THEN
    b_Alm_Act_L_09 := FALSE; b_Alm_Ack_L_09 := FALSE;
END_IF;
IF r_Alm_PV_09 <= r_Alm_LL_Lim_09 THEN
    b_Alm_Act_LL_09 := TRUE;
ELSIF r_Alm_PV_09 >= (r_Alm_LL_Lim_09 + r_Alm_DB_09) THEN
    b_Alm_Act_LL_09 := FALSE; b_Alm_Ack_LL_09 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_09 THEN b_Alm_Ack_HH_09 := TRUE; END_IF;
    IF b_Alm_Act_H_09 THEN b_Alm_Ack_H_09 := TRUE; END_IF;
    IF b_Alm_Act_L_09 THEN b_Alm_Ack_L_09 := TRUE; END_IF;
    IF b_Alm_Act_LL_09 THEN b_Alm_Ack_LL_09 := TRUE; END_IF;
    dint_Alm_Escalate_09_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_09 OR b_Alm_Act_H_09) AND NOT (b_Alm_Ack_HH_09 AND b_Alm_Ack_H_09) THEN
    dint_Alm_Escalate_09_ms := dint_Alm_Escalate_09_ms + 100;
END_IF;

(* --- ALARM CHANNEL 10: Mast1_Head_Press --- *)
r_Alm_PV_10 := rMast1_Head_Pressure_bar;
r_Alm_HH_Lim_10 := 210.0; r_Alm_H_Lim_10 := 185.0; r_Alm_L_Lim_10 := 30.0; r_Alm_LL_Lim_10 := 15.0; r_Alm_DB_10 := 4.0;
IF r_Alm_PV_10 >= r_Alm_HH_Lim_10 THEN
    IF i_Alm_Debounce_10 < 5 THEN i_Alm_Debounce_10 := i_Alm_Debounce_10 + 1; END_IF;
    IF i_Alm_Debounce_10 >= 5 THEN b_Alm_Act_HH_10 := TRUE; END_IF;
ELSIF r_Alm_PV_10 <= (r_Alm_HH_Lim_10 - r_Alm_DB_10) THEN
    b_Alm_Act_HH_10 := FALSE; b_Alm_Ack_HH_10 := FALSE; i_Alm_Debounce_10 := 0;
END_IF;
IF (r_Alm_PV_10 >= r_Alm_H_Lim_10) AND (r_Alm_PV_10 < r_Alm_HH_Lim_10) THEN
    b_Alm_Act_H_10 := TRUE;
ELSIF r_Alm_PV_10 <= (r_Alm_H_Lim_10 - r_Alm_DB_10) THEN
    b_Alm_Act_H_10 := FALSE; b_Alm_Ack_H_10 := FALSE;
END_IF;
IF (r_Alm_PV_10 <= r_Alm_L_Lim_10) AND (r_Alm_PV_10 > r_Alm_LL_Lim_10) THEN
    b_Alm_Act_L_10 := TRUE;
ELSIF r_Alm_PV_10 >= (r_Alm_L_Lim_10 + r_Alm_DB_10) THEN
    b_Alm_Act_L_10 := FALSE; b_Alm_Ack_L_10 := FALSE;
END_IF;
IF r_Alm_PV_10 <= r_Alm_LL_Lim_10 THEN
    b_Alm_Act_LL_10 := TRUE;
ELSIF r_Alm_PV_10 >= (r_Alm_LL_Lim_10 + r_Alm_DB_10) THEN
    b_Alm_Act_LL_10 := FALSE; b_Alm_Ack_LL_10 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_10 THEN b_Alm_Ack_HH_10 := TRUE; END_IF;
    IF b_Alm_Act_H_10 THEN b_Alm_Ack_H_10 := TRUE; END_IF;
    IF b_Alm_Act_L_10 THEN b_Alm_Ack_L_10 := TRUE; END_IF;
    IF b_Alm_Act_LL_10 THEN b_Alm_Ack_LL_10 := TRUE; END_IF;
    dint_Alm_Escalate_10_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_10 OR b_Alm_Act_H_10) AND NOT (b_Alm_Ack_HH_10 AND b_Alm_Ack_H_10) THEN
    dint_Alm_Escalate_10_ms := dint_Alm_Escalate_10_ms + 100;
END_IF;

(* --- ALARM CHANNEL 11: Mast2_Head_Press --- *)
r_Alm_PV_11 := rMast2_Head_Pressure_bar;
r_Alm_HH_Lim_11 := 210.0; r_Alm_H_Lim_11 := 185.0; r_Alm_L_Lim_11 := 30.0; r_Alm_LL_Lim_11 := 15.0; r_Alm_DB_11 := 4.0;
IF r_Alm_PV_11 >= r_Alm_HH_Lim_11 THEN
    IF i_Alm_Debounce_11 < 5 THEN i_Alm_Debounce_11 := i_Alm_Debounce_11 + 1; END_IF;
    IF i_Alm_Debounce_11 >= 5 THEN b_Alm_Act_HH_11 := TRUE; END_IF;
ELSIF r_Alm_PV_11 <= (r_Alm_HH_Lim_11 - r_Alm_DB_11) THEN
    b_Alm_Act_HH_11 := FALSE; b_Alm_Ack_HH_11 := FALSE; i_Alm_Debounce_11 := 0;
END_IF;
IF (r_Alm_PV_11 >= r_Alm_H_Lim_11) AND (r_Alm_PV_11 < r_Alm_HH_Lim_11) THEN
    b_Alm_Act_H_11 := TRUE;
ELSIF r_Alm_PV_11 <= (r_Alm_H_Lim_11 - r_Alm_DB_11) THEN
    b_Alm_Act_H_11 := FALSE; b_Alm_Ack_H_11 := FALSE;
END_IF;
IF (r_Alm_PV_11 <= r_Alm_L_Lim_11) AND (r_Alm_PV_11 > r_Alm_LL_Lim_11) THEN
    b_Alm_Act_L_11 := TRUE;
ELSIF r_Alm_PV_11 >= (r_Alm_L_Lim_11 + r_Alm_DB_11) THEN
    b_Alm_Act_L_11 := FALSE; b_Alm_Ack_L_11 := FALSE;
END_IF;
IF r_Alm_PV_11 <= r_Alm_LL_Lim_11 THEN
    b_Alm_Act_LL_11 := TRUE;
ELSIF r_Alm_PV_11 >= (r_Alm_LL_Lim_11 + r_Alm_DB_11) THEN
    b_Alm_Act_LL_11 := FALSE; b_Alm_Ack_LL_11 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_11 THEN b_Alm_Ack_HH_11 := TRUE; END_IF;
    IF b_Alm_Act_H_11 THEN b_Alm_Ack_H_11 := TRUE; END_IF;
    IF b_Alm_Act_L_11 THEN b_Alm_Ack_L_11 := TRUE; END_IF;
    IF b_Alm_Act_LL_11 THEN b_Alm_Ack_LL_11 := TRUE; END_IF;
    dint_Alm_Escalate_11_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_11 OR b_Alm_Act_H_11) AND NOT (b_Alm_Ack_HH_11 AND b_Alm_Ack_H_11) THEN
    dint_Alm_Escalate_11_ms := dint_Alm_Escalate_11_ms + 100;
END_IF;

(* --- ALARM CHANNEL 12: Mast3_Head_Press --- *)
r_Alm_PV_12 := rMast3_Head_Pressure_bar;
r_Alm_HH_Lim_12 := 210.0; r_Alm_H_Lim_12 := 185.0; r_Alm_L_Lim_12 := 30.0; r_Alm_LL_Lim_12 := 15.0; r_Alm_DB_12 := 4.0;
IF r_Alm_PV_12 >= r_Alm_HH_Lim_12 THEN
    IF i_Alm_Debounce_12 < 5 THEN i_Alm_Debounce_12 := i_Alm_Debounce_12 + 1; END_IF;
    IF i_Alm_Debounce_12 >= 5 THEN b_Alm_Act_HH_12 := TRUE; END_IF;
ELSIF r_Alm_PV_12 <= (r_Alm_HH_Lim_12 - r_Alm_DB_12) THEN
    b_Alm_Act_HH_12 := FALSE; b_Alm_Ack_HH_12 := FALSE; i_Alm_Debounce_12 := 0;
END_IF;
IF (r_Alm_PV_12 >= r_Alm_H_Lim_12) AND (r_Alm_PV_12 < r_Alm_HH_Lim_12) THEN
    b_Alm_Act_H_12 := TRUE;
ELSIF r_Alm_PV_12 <= (r_Alm_H_Lim_12 - r_Alm_DB_12) THEN
    b_Alm_Act_H_12 := FALSE; b_Alm_Ack_H_12 := FALSE;
END_IF;
IF (r_Alm_PV_12 <= r_Alm_L_Lim_12) AND (r_Alm_PV_12 > r_Alm_LL_Lim_12) THEN
    b_Alm_Act_L_12 := TRUE;
ELSIF r_Alm_PV_12 >= (r_Alm_L_Lim_12 + r_Alm_DB_12) THEN
    b_Alm_Act_L_12 := FALSE; b_Alm_Ack_L_12 := FALSE;
END_IF;
IF r_Alm_PV_12 <= r_Alm_LL_Lim_12 THEN
    b_Alm_Act_LL_12 := TRUE;
ELSIF r_Alm_PV_12 >= (r_Alm_LL_Lim_12 + r_Alm_DB_12) THEN
    b_Alm_Act_LL_12 := FALSE; b_Alm_Ack_LL_12 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_12 THEN b_Alm_Ack_HH_12 := TRUE; END_IF;
    IF b_Alm_Act_H_12 THEN b_Alm_Ack_H_12 := TRUE; END_IF;
    IF b_Alm_Act_L_12 THEN b_Alm_Ack_L_12 := TRUE; END_IF;
    IF b_Alm_Act_LL_12 THEN b_Alm_Ack_LL_12 := TRUE; END_IF;
    dint_Alm_Escalate_12_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_12 OR b_Alm_Act_H_12) AND NOT (b_Alm_Ack_HH_12 AND b_Alm_Ack_H_12) THEN
    dint_Alm_Escalate_12_ms := dint_Alm_Escalate_12_ms + 100;
END_IF;

(* --- ALARM CHANNEL 13: HPU_Supply_Press --- *)
r_Alm_PV_13 := rHydraulic_Supply_Press_bar;
r_Alm_HH_Lim_13 := 240.0; r_Alm_H_Lim_13 := 220.0; r_Alm_L_Lim_13 := 130.0; r_Alm_LL_Lim_13 := 100.0; r_Alm_DB_13 := 5.0;
IF r_Alm_PV_13 >= r_Alm_HH_Lim_13 THEN
    IF i_Alm_Debounce_13 < 5 THEN i_Alm_Debounce_13 := i_Alm_Debounce_13 + 1; END_IF;
    IF i_Alm_Debounce_13 >= 5 THEN b_Alm_Act_HH_13 := TRUE; END_IF;
ELSIF r_Alm_PV_13 <= (r_Alm_HH_Lim_13 - r_Alm_DB_13) THEN
    b_Alm_Act_HH_13 := FALSE; b_Alm_Ack_HH_13 := FALSE; i_Alm_Debounce_13 := 0;
END_IF;
IF (r_Alm_PV_13 >= r_Alm_H_Lim_13) AND (r_Alm_PV_13 < r_Alm_HH_Lim_13) THEN
    b_Alm_Act_H_13 := TRUE;
ELSIF r_Alm_PV_13 <= (r_Alm_H_Lim_13 - r_Alm_DB_13) THEN
    b_Alm_Act_H_13 := FALSE; b_Alm_Ack_H_13 := FALSE;
END_IF;
IF (r_Alm_PV_13 <= r_Alm_L_Lim_13) AND (r_Alm_PV_13 > r_Alm_LL_Lim_13) THEN
    b_Alm_Act_L_13 := TRUE;
ELSIF r_Alm_PV_13 >= (r_Alm_L_Lim_13 + r_Alm_DB_13) THEN
    b_Alm_Act_L_13 := FALSE; b_Alm_Ack_L_13 := FALSE;
END_IF;
IF r_Alm_PV_13 <= r_Alm_LL_Lim_13 THEN
    b_Alm_Act_LL_13 := TRUE;
ELSIF r_Alm_PV_13 >= (r_Alm_LL_Lim_13 + r_Alm_DB_13) THEN
    b_Alm_Act_LL_13 := FALSE; b_Alm_Ack_LL_13 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_13 THEN b_Alm_Ack_HH_13 := TRUE; END_IF;
    IF b_Alm_Act_H_13 THEN b_Alm_Ack_H_13 := TRUE; END_IF;
    IF b_Alm_Act_L_13 THEN b_Alm_Ack_L_13 := TRUE; END_IF;
    IF b_Alm_Act_LL_13 THEN b_Alm_Ack_LL_13 := TRUE; END_IF;
    dint_Alm_Escalate_13_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_13 OR b_Alm_Act_H_13) AND NOT (b_Alm_Ack_HH_13 AND b_Alm_Ack_H_13) THEN
    dint_Alm_Escalate_13_ms := dint_Alm_Escalate_13_ms + 100;
END_IF;

(* --- ALARM CHANNEL 14: Hydraulic_Oil_Temp --- *)
r_Alm_PV_14 := rHydraulic_Oil_Temp_degC;
r_Alm_HH_Lim_14 := 65.0; r_Alm_H_Lim_14 := 55.0; r_Alm_L_Lim_14 := 20.0; r_Alm_LL_Lim_14 := 10.0; r_Alm_DB_14 := 2.0;
IF r_Alm_PV_14 >= r_Alm_HH_Lim_14 THEN
    IF i_Alm_Debounce_14 < 5 THEN i_Alm_Debounce_14 := i_Alm_Debounce_14 + 1; END_IF;
    IF i_Alm_Debounce_14 >= 5 THEN b_Alm_Act_HH_14 := TRUE; END_IF;
ELSIF r_Alm_PV_14 <= (r_Alm_HH_Lim_14 - r_Alm_DB_14) THEN
    b_Alm_Act_HH_14 := FALSE; b_Alm_Ack_HH_14 := FALSE; i_Alm_Debounce_14 := 0;
END_IF;
IF (r_Alm_PV_14 >= r_Alm_H_Lim_14) AND (r_Alm_PV_14 < r_Alm_HH_Lim_14) THEN
    b_Alm_Act_H_14 := TRUE;
ELSIF r_Alm_PV_14 <= (r_Alm_H_Lim_14 - r_Alm_DB_14) THEN
    b_Alm_Act_H_14 := FALSE; b_Alm_Ack_H_14 := FALSE;
END_IF;
IF (r_Alm_PV_14 <= r_Alm_L_Lim_14) AND (r_Alm_PV_14 > r_Alm_LL_Lim_14) THEN
    b_Alm_Act_L_14 := TRUE;
ELSIF r_Alm_PV_14 >= (r_Alm_L_Lim_14 + r_Alm_DB_14) THEN
    b_Alm_Act_L_14 := FALSE; b_Alm_Ack_L_14 := FALSE;
END_IF;
IF r_Alm_PV_14 <= r_Alm_LL_Lim_14 THEN
    b_Alm_Act_LL_14 := TRUE;
ELSIF r_Alm_PV_14 >= (r_Alm_LL_Lim_14 + r_Alm_DB_14) THEN
    b_Alm_Act_LL_14 := FALSE; b_Alm_Ack_LL_14 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_14 THEN b_Alm_Ack_HH_14 := TRUE; END_IF;
    IF b_Alm_Act_H_14 THEN b_Alm_Ack_H_14 := TRUE; END_IF;
    IF b_Alm_Act_L_14 THEN b_Alm_Ack_L_14 := TRUE; END_IF;
    IF b_Alm_Act_LL_14 THEN b_Alm_Ack_LL_14 := TRUE; END_IF;
    dint_Alm_Escalate_14_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_14 OR b_Alm_Act_H_14) AND NOT (b_Alm_Ack_HH_14 AND b_Alm_Ack_H_14) THEN
    dint_Alm_Escalate_14_ms := dint_Alm_Escalate_14_ms + 100;
END_IF;

(* --- ALARM CHANNEL 15: PorousPlug1_Press --- *)
r_Alm_PV_15 := rTMR_Plug1_Press_Voted_bar;
r_Alm_HH_Lim_15 := 14.0; r_Alm_H_Lim_15 := 11.5; r_Alm_L_Lim_15 := 2.0; r_Alm_LL_Lim_15 := 1.0; r_Alm_DB_15 := 0.5;
IF r_Alm_PV_15 >= r_Alm_HH_Lim_15 THEN
    IF i_Alm_Debounce_15 < 5 THEN i_Alm_Debounce_15 := i_Alm_Debounce_15 + 1; END_IF;
    IF i_Alm_Debounce_15 >= 5 THEN b_Alm_Act_HH_15 := TRUE; END_IF;
ELSIF r_Alm_PV_15 <= (r_Alm_HH_Lim_15 - r_Alm_DB_15) THEN
    b_Alm_Act_HH_15 := FALSE; b_Alm_Ack_HH_15 := FALSE; i_Alm_Debounce_15 := 0;
END_IF;
IF (r_Alm_PV_15 >= r_Alm_H_Lim_15) AND (r_Alm_PV_15 < r_Alm_HH_Lim_15) THEN
    b_Alm_Act_H_15 := TRUE;
ELSIF r_Alm_PV_15 <= (r_Alm_H_Lim_15 - r_Alm_DB_15) THEN
    b_Alm_Act_H_15 := FALSE; b_Alm_Ack_H_15 := FALSE;
END_IF;
IF (r_Alm_PV_15 <= r_Alm_L_Lim_15) AND (r_Alm_PV_15 > r_Alm_LL_Lim_15) THEN
    b_Alm_Act_L_15 := TRUE;
ELSIF r_Alm_PV_15 >= (r_Alm_L_Lim_15 + r_Alm_DB_15) THEN
    b_Alm_Act_L_15 := FALSE; b_Alm_Ack_L_15 := FALSE;
END_IF;
IF r_Alm_PV_15 <= r_Alm_LL_Lim_15 THEN
    b_Alm_Act_LL_15 := TRUE;
ELSIF r_Alm_PV_15 >= (r_Alm_LL_Lim_15 + r_Alm_DB_15) THEN
    b_Alm_Act_LL_15 := FALSE; b_Alm_Ack_LL_15 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_15 THEN b_Alm_Ack_HH_15 := TRUE; END_IF;
    IF b_Alm_Act_H_15 THEN b_Alm_Ack_H_15 := TRUE; END_IF;
    IF b_Alm_Act_L_15 THEN b_Alm_Ack_L_15 := TRUE; END_IF;
    IF b_Alm_Act_LL_15 THEN b_Alm_Ack_LL_15 := TRUE; END_IF;
    dint_Alm_Escalate_15_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_15 OR b_Alm_Act_H_15) AND NOT (b_Alm_Ack_HH_15 AND b_Alm_Ack_H_15) THEN
    dint_Alm_Escalate_15_ms := dint_Alm_Escalate_15_ms + 100;
END_IF;

(* --- ALARM CHANNEL 16: PorousPlug2_Press --- *)
r_Alm_PV_16 := rTMR_Plug2_Press_Voted_bar;
r_Alm_HH_Lim_16 := 14.0; r_Alm_H_Lim_16 := 11.5; r_Alm_L_Lim_16 := 2.0; r_Alm_LL_Lim_16 := 1.0; r_Alm_DB_16 := 0.5;
IF r_Alm_PV_16 >= r_Alm_HH_Lim_16 THEN
    IF i_Alm_Debounce_16 < 5 THEN i_Alm_Debounce_16 := i_Alm_Debounce_16 + 1; END_IF;
    IF i_Alm_Debounce_16 >= 5 THEN b_Alm_Act_HH_16 := TRUE; END_IF;
ELSIF r_Alm_PV_16 <= (r_Alm_HH_Lim_16 - r_Alm_DB_16) THEN
    b_Alm_Act_HH_16 := FALSE; b_Alm_Ack_HH_16 := FALSE; i_Alm_Debounce_16 := 0;
END_IF;
IF (r_Alm_PV_16 >= r_Alm_H_Lim_16) AND (r_Alm_PV_16 < r_Alm_HH_Lim_16) THEN
    b_Alm_Act_H_16 := TRUE;
ELSIF r_Alm_PV_16 <= (r_Alm_H_Lim_16 - r_Alm_DB_16) THEN
    b_Alm_Act_H_16 := FALSE; b_Alm_Ack_H_16 := FALSE;
END_IF;
IF (r_Alm_PV_16 <= r_Alm_L_Lim_16) AND (r_Alm_PV_16 > r_Alm_LL_Lim_16) THEN
    b_Alm_Act_L_16 := TRUE;
ELSIF r_Alm_PV_16 >= (r_Alm_L_Lim_16 + r_Alm_DB_16) THEN
    b_Alm_Act_L_16 := FALSE; b_Alm_Ack_L_16 := FALSE;
END_IF;
IF r_Alm_PV_16 <= r_Alm_LL_Lim_16 THEN
    b_Alm_Act_LL_16 := TRUE;
ELSIF r_Alm_PV_16 >= (r_Alm_LL_Lim_16 + r_Alm_DB_16) THEN
    b_Alm_Act_LL_16 := FALSE; b_Alm_Ack_LL_16 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_16 THEN b_Alm_Ack_HH_16 := TRUE; END_IF;
    IF b_Alm_Act_H_16 THEN b_Alm_Ack_H_16 := TRUE; END_IF;
    IF b_Alm_Act_L_16 THEN b_Alm_Ack_L_16 := TRUE; END_IF;
    IF b_Alm_Act_LL_16 THEN b_Alm_Ack_LL_16 := TRUE; END_IF;
    dint_Alm_Escalate_16_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_16 OR b_Alm_Act_H_16) AND NOT (b_Alm_Ack_HH_16 AND b_Alm_Ack_H_16) THEN
    dint_Alm_Escalate_16_ms := dint_Alm_Escalate_16_ms + 100;
END_IF;

(* --- ALARM CHANNEL 17: Plug1_Argon_Flow --- *)
r_Alm_PV_17 := rPorousPlug1_Argon_Flow_Nm3h;
r_Alm_HH_Lim_17 := 65.0; r_Alm_H_Lim_17 := 55.0; r_Alm_L_Lim_17 := 5.0; r_Alm_LL_Lim_17 := 2.0; r_Alm_DB_17 := 1.5;
IF r_Alm_PV_17 >= r_Alm_HH_Lim_17 THEN
    IF i_Alm_Debounce_17 < 5 THEN i_Alm_Debounce_17 := i_Alm_Debounce_17 + 1; END_IF;
    IF i_Alm_Debounce_17 >= 5 THEN b_Alm_Act_HH_17 := TRUE; END_IF;
ELSIF r_Alm_PV_17 <= (r_Alm_HH_Lim_17 - r_Alm_DB_17) THEN
    b_Alm_Act_HH_17 := FALSE; b_Alm_Ack_HH_17 := FALSE; i_Alm_Debounce_17 := 0;
END_IF;
IF (r_Alm_PV_17 >= r_Alm_H_Lim_17) AND (r_Alm_PV_17 < r_Alm_HH_Lim_17) THEN
    b_Alm_Act_H_17 := TRUE;
ELSIF r_Alm_PV_17 <= (r_Alm_H_Lim_17 - r_Alm_DB_17) THEN
    b_Alm_Act_H_17 := FALSE; b_Alm_Ack_H_17 := FALSE;
END_IF;
IF (r_Alm_PV_17 <= r_Alm_L_Lim_17) AND (r_Alm_PV_17 > r_Alm_LL_Lim_17) THEN
    b_Alm_Act_L_17 := TRUE;
ELSIF r_Alm_PV_17 >= (r_Alm_L_Lim_17 + r_Alm_DB_17) THEN
    b_Alm_Act_L_17 := FALSE; b_Alm_Ack_L_17 := FALSE;
END_IF;
IF r_Alm_PV_17 <= r_Alm_LL_Lim_17 THEN
    b_Alm_Act_LL_17 := TRUE;
ELSIF r_Alm_PV_17 >= (r_Alm_LL_Lim_17 + r_Alm_DB_17) THEN
    b_Alm_Act_LL_17 := FALSE; b_Alm_Ack_LL_17 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_17 THEN b_Alm_Ack_HH_17 := TRUE; END_IF;
    IF b_Alm_Act_H_17 THEN b_Alm_Ack_H_17 := TRUE; END_IF;
    IF b_Alm_Act_L_17 THEN b_Alm_Ack_L_17 := TRUE; END_IF;
    IF b_Alm_Act_LL_17 THEN b_Alm_Ack_LL_17 := TRUE; END_IF;
    dint_Alm_Escalate_17_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_17 OR b_Alm_Act_H_17) AND NOT (b_Alm_Ack_HH_17 AND b_Alm_Ack_H_17) THEN
    dint_Alm_Escalate_17_ms := dint_Alm_Escalate_17_ms + 100;
END_IF;

(* --- ALARM CHANNEL 18: Plug2_Argon_Flow --- *)
r_Alm_PV_18 := rPorousPlug2_Argon_Flow_Nm3h;
r_Alm_HH_Lim_18 := 65.0; r_Alm_H_Lim_18 := 55.0; r_Alm_L_Lim_18 := 5.0; r_Alm_LL_Lim_18 := 2.0; r_Alm_DB_18 := 1.5;
IF r_Alm_PV_18 >= r_Alm_HH_Lim_18 THEN
    IF i_Alm_Debounce_18 < 5 THEN i_Alm_Debounce_18 := i_Alm_Debounce_18 + 1; END_IF;
    IF i_Alm_Debounce_18 >= 5 THEN b_Alm_Act_HH_18 := TRUE; END_IF;
ELSIF r_Alm_PV_18 <= (r_Alm_HH_Lim_18 - r_Alm_DB_18) THEN
    b_Alm_Act_HH_18 := FALSE; b_Alm_Ack_HH_18 := FALSE; i_Alm_Debounce_18 := 0;
END_IF;
IF (r_Alm_PV_18 >= r_Alm_H_Lim_18) AND (r_Alm_PV_18 < r_Alm_HH_Lim_18) THEN
    b_Alm_Act_H_18 := TRUE;
ELSIF r_Alm_PV_18 <= (r_Alm_H_Lim_18 - r_Alm_DB_18) THEN
    b_Alm_Act_H_18 := FALSE; b_Alm_Ack_H_18 := FALSE;
END_IF;
IF (r_Alm_PV_18 <= r_Alm_L_Lim_18) AND (r_Alm_PV_18 > r_Alm_LL_Lim_18) THEN
    b_Alm_Act_L_18 := TRUE;
ELSIF r_Alm_PV_18 >= (r_Alm_L_Lim_18 + r_Alm_DB_18) THEN
    b_Alm_Act_L_18 := FALSE; b_Alm_Ack_L_18 := FALSE;
END_IF;
IF r_Alm_PV_18 <= r_Alm_LL_Lim_18 THEN
    b_Alm_Act_LL_18 := TRUE;
ELSIF r_Alm_PV_18 >= (r_Alm_LL_Lim_18 + r_Alm_DB_18) THEN
    b_Alm_Act_LL_18 := FALSE; b_Alm_Ack_LL_18 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_18 THEN b_Alm_Ack_HH_18 := TRUE; END_IF;
    IF b_Alm_Act_H_18 THEN b_Alm_Ack_H_18 := TRUE; END_IF;
    IF b_Alm_Act_L_18 THEN b_Alm_Ack_L_18 := TRUE; END_IF;
    IF b_Alm_Act_LL_18 THEN b_Alm_Ack_LL_18 := TRUE; END_IF;
    dint_Alm_Escalate_18_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_18 OR b_Alm_Act_H_18) AND NOT (b_Alm_Ack_HH_18 AND b_Alm_Ack_H_18) THEN
    dint_Alm_Escalate_18_ms := dint_Alm_Escalate_18_ms + 100;
END_IF;

(* --- ALARM CHANNEL 19: Argon_Header_Press --- *)
r_Alm_PV_19 := rArgon_Header_Press_bar;
r_Alm_HH_Lim_19 := 25.0; r_Alm_H_Lim_19 := 22.0; r_Alm_L_Lim_19 := 8.0; r_Alm_LL_Lim_19 := 5.0; r_Alm_DB_19 := 0.8;
IF r_Alm_PV_19 >= r_Alm_HH_Lim_19 THEN
    IF i_Alm_Debounce_19 < 5 THEN i_Alm_Debounce_19 := i_Alm_Debounce_19 + 1; END_IF;
    IF i_Alm_Debounce_19 >= 5 THEN b_Alm_Act_HH_19 := TRUE; END_IF;
ELSIF r_Alm_PV_19 <= (r_Alm_HH_Lim_19 - r_Alm_DB_19) THEN
    b_Alm_Act_HH_19 := FALSE; b_Alm_Ack_HH_19 := FALSE; i_Alm_Debounce_19 := 0;
END_IF;
IF (r_Alm_PV_19 >= r_Alm_H_Lim_19) AND (r_Alm_PV_19 < r_Alm_HH_Lim_19) THEN
    b_Alm_Act_H_19 := TRUE;
ELSIF r_Alm_PV_19 <= (r_Alm_H_Lim_19 - r_Alm_DB_19) THEN
    b_Alm_Act_H_19 := FALSE; b_Alm_Ack_H_19 := FALSE;
END_IF;
IF (r_Alm_PV_19 <= r_Alm_L_Lim_19) AND (r_Alm_PV_19 > r_Alm_LL_Lim_19) THEN
    b_Alm_Act_L_19 := TRUE;
ELSIF r_Alm_PV_19 >= (r_Alm_L_Lim_19 + r_Alm_DB_19) THEN
    b_Alm_Act_L_19 := FALSE; b_Alm_Ack_L_19 := FALSE;
END_IF;
IF r_Alm_PV_19 <= r_Alm_LL_Lim_19 THEN
    b_Alm_Act_LL_19 := TRUE;
ELSIF r_Alm_PV_19 >= (r_Alm_LL_Lim_19 + r_Alm_DB_19) THEN
    b_Alm_Act_LL_19 := FALSE; b_Alm_Ack_LL_19 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_19 THEN b_Alm_Ack_HH_19 := TRUE; END_IF;
    IF b_Alm_Act_H_19 THEN b_Alm_Ack_H_19 := TRUE; END_IF;
    IF b_Alm_Act_L_19 THEN b_Alm_Ack_L_19 := TRUE; END_IF;
    IF b_Alm_Act_LL_19 THEN b_Alm_Ack_LL_19 := TRUE; END_IF;
    dint_Alm_Escalate_19_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_19 OR b_Alm_Act_H_19) AND NOT (b_Alm_Ack_HH_19 AND b_Alm_Ack_H_19) THEN
    dint_Alm_Escalate_19_ms := dint_Alm_Escalate_19_ms + 100;
END_IF;

(* --- ALARM CHANNEL 20: Roof_Panel1_DeltaT --- *)
r_Alm_PV_20 := aRoof_Panel_DeltaT_degC[1,1];
r_Alm_HH_Lim_20 := 28.0; r_Alm_H_Lim_20 := 22.0; r_Alm_L_Lim_20 := 2.0; r_Alm_LL_Lim_20 := 0.5; r_Alm_DB_20 := 1.0;
IF r_Alm_PV_20 >= r_Alm_HH_Lim_20 THEN
    IF i_Alm_Debounce_20 < 5 THEN i_Alm_Debounce_20 := i_Alm_Debounce_20 + 1; END_IF;
    IF i_Alm_Debounce_20 >= 5 THEN b_Alm_Act_HH_20 := TRUE; END_IF;
ELSIF r_Alm_PV_20 <= (r_Alm_HH_Lim_20 - r_Alm_DB_20) THEN
    b_Alm_Act_HH_20 := FALSE; b_Alm_Ack_HH_20 := FALSE; i_Alm_Debounce_20 := 0;
END_IF;
IF (r_Alm_PV_20 >= r_Alm_H_Lim_20) AND (r_Alm_PV_20 < r_Alm_HH_Lim_20) THEN
    b_Alm_Act_H_20 := TRUE;
ELSIF r_Alm_PV_20 <= (r_Alm_H_Lim_20 - r_Alm_DB_20) THEN
    b_Alm_Act_H_20 := FALSE; b_Alm_Ack_H_20 := FALSE;
END_IF;
IF (r_Alm_PV_20 <= r_Alm_L_Lim_20) AND (r_Alm_PV_20 > r_Alm_LL_Lim_20) THEN
    b_Alm_Act_L_20 := TRUE;
ELSIF r_Alm_PV_20 >= (r_Alm_L_Lim_20 + r_Alm_DB_20) THEN
    b_Alm_Act_L_20 := FALSE; b_Alm_Ack_L_20 := FALSE;
END_IF;
IF r_Alm_PV_20 <= r_Alm_LL_Lim_20 THEN
    b_Alm_Act_LL_20 := TRUE;
ELSIF r_Alm_PV_20 >= (r_Alm_LL_Lim_20 + r_Alm_DB_20) THEN
    b_Alm_Act_LL_20 := FALSE; b_Alm_Ack_LL_20 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_20 THEN b_Alm_Ack_HH_20 := TRUE; END_IF;
    IF b_Alm_Act_H_20 THEN b_Alm_Ack_H_20 := TRUE; END_IF;
    IF b_Alm_Act_L_20 THEN b_Alm_Ack_L_20 := TRUE; END_IF;
    IF b_Alm_Act_LL_20 THEN b_Alm_Ack_LL_20 := TRUE; END_IF;
    dint_Alm_Escalate_20_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_20 OR b_Alm_Act_H_20) AND NOT (b_Alm_Ack_HH_20 AND b_Alm_Ack_H_20) THEN
    dint_Alm_Escalate_20_ms := dint_Alm_Escalate_20_ms + 100;
END_IF;

(* --- ALARM CHANNEL 21: Roof_Panel2_DeltaT --- *)
r_Alm_PV_21 := aRoof_Panel_DeltaT_degC[2,1];
r_Alm_HH_Lim_21 := 28.0; r_Alm_H_Lim_21 := 22.0; r_Alm_L_Lim_21 := 2.0; r_Alm_LL_Lim_21 := 0.5; r_Alm_DB_21 := 1.0;
IF r_Alm_PV_21 >= r_Alm_HH_Lim_21 THEN
    IF i_Alm_Debounce_21 < 5 THEN i_Alm_Debounce_21 := i_Alm_Debounce_21 + 1; END_IF;
    IF i_Alm_Debounce_21 >= 5 THEN b_Alm_Act_HH_21 := TRUE; END_IF;
ELSIF r_Alm_PV_21 <= (r_Alm_HH_Lim_21 - r_Alm_DB_21) THEN
    b_Alm_Act_HH_21 := FALSE; b_Alm_Ack_HH_21 := FALSE; i_Alm_Debounce_21 := 0;
END_IF;
IF (r_Alm_PV_21 >= r_Alm_H_Lim_21) AND (r_Alm_PV_21 < r_Alm_HH_Lim_21) THEN
    b_Alm_Act_H_21 := TRUE;
ELSIF r_Alm_PV_21 <= (r_Alm_H_Lim_21 - r_Alm_DB_21) THEN
    b_Alm_Act_H_21 := FALSE; b_Alm_Ack_H_21 := FALSE;
END_IF;
IF (r_Alm_PV_21 <= r_Alm_L_Lim_21) AND (r_Alm_PV_21 > r_Alm_LL_Lim_21) THEN
    b_Alm_Act_L_21 := TRUE;
ELSIF r_Alm_PV_21 >= (r_Alm_L_Lim_21 + r_Alm_DB_21) THEN
    b_Alm_Act_L_21 := FALSE; b_Alm_Ack_L_21 := FALSE;
END_IF;
IF r_Alm_PV_21 <= r_Alm_LL_Lim_21 THEN
    b_Alm_Act_LL_21 := TRUE;
ELSIF r_Alm_PV_21 >= (r_Alm_LL_Lim_21 + r_Alm_DB_21) THEN
    b_Alm_Act_LL_21 := FALSE; b_Alm_Ack_LL_21 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_21 THEN b_Alm_Ack_HH_21 := TRUE; END_IF;
    IF b_Alm_Act_H_21 THEN b_Alm_Ack_H_21 := TRUE; END_IF;
    IF b_Alm_Act_L_21 THEN b_Alm_Ack_L_21 := TRUE; END_IF;
    IF b_Alm_Act_LL_21 THEN b_Alm_Ack_LL_21 := TRUE; END_IF;
    dint_Alm_Escalate_21_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_21 OR b_Alm_Act_H_21) AND NOT (b_Alm_Ack_HH_21 AND b_Alm_Ack_H_21) THEN
    dint_Alm_Escalate_21_ms := dint_Alm_Escalate_21_ms + 100;
END_IF;

(* --- ALARM CHANNEL 22: Roof_Panel3_DeltaT --- *)
r_Alm_PV_22 := aRoof_Panel_DeltaT_degC[3,1];
r_Alm_HH_Lim_22 := 28.0; r_Alm_H_Lim_22 := 22.0; r_Alm_L_Lim_22 := 2.0; r_Alm_LL_Lim_22 := 0.5; r_Alm_DB_22 := 1.0;
IF r_Alm_PV_22 >= r_Alm_HH_Lim_22 THEN
    IF i_Alm_Debounce_22 < 5 THEN i_Alm_Debounce_22 := i_Alm_Debounce_22 + 1; END_IF;
    IF i_Alm_Debounce_22 >= 5 THEN b_Alm_Act_HH_22 := TRUE; END_IF;
ELSIF r_Alm_PV_22 <= (r_Alm_HH_Lim_22 - r_Alm_DB_22) THEN
    b_Alm_Act_HH_22 := FALSE; b_Alm_Ack_HH_22 := FALSE; i_Alm_Debounce_22 := 0;
END_IF;
IF (r_Alm_PV_22 >= r_Alm_H_Lim_22) AND (r_Alm_PV_22 < r_Alm_HH_Lim_22) THEN
    b_Alm_Act_H_22 := TRUE;
ELSIF r_Alm_PV_22 <= (r_Alm_H_Lim_22 - r_Alm_DB_22) THEN
    b_Alm_Act_H_22 := FALSE; b_Alm_Ack_H_22 := FALSE;
END_IF;
IF (r_Alm_PV_22 <= r_Alm_L_Lim_22) AND (r_Alm_PV_22 > r_Alm_LL_Lim_22) THEN
    b_Alm_Act_L_22 := TRUE;
ELSIF r_Alm_PV_22 >= (r_Alm_L_Lim_22 + r_Alm_DB_22) THEN
    b_Alm_Act_L_22 := FALSE; b_Alm_Ack_L_22 := FALSE;
END_IF;
IF r_Alm_PV_22 <= r_Alm_LL_Lim_22 THEN
    b_Alm_Act_LL_22 := TRUE;
ELSIF r_Alm_PV_22 >= (r_Alm_LL_Lim_22 + r_Alm_DB_22) THEN
    b_Alm_Act_LL_22 := FALSE; b_Alm_Ack_LL_22 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_22 THEN b_Alm_Ack_HH_22 := TRUE; END_IF;
    IF b_Alm_Act_H_22 THEN b_Alm_Ack_H_22 := TRUE; END_IF;
    IF b_Alm_Act_L_22 THEN b_Alm_Ack_L_22 := TRUE; END_IF;
    IF b_Alm_Act_LL_22 THEN b_Alm_Ack_LL_22 := TRUE; END_IF;
    dint_Alm_Escalate_22_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_22 OR b_Alm_Act_H_22) AND NOT (b_Alm_Ack_HH_22 AND b_Alm_Ack_H_22) THEN
    dint_Alm_Escalate_22_ms := dint_Alm_Escalate_22_ms + 100;
END_IF;

(* --- ALARM CHANNEL 23: Roof_Panel4_DeltaT --- *)
r_Alm_PV_23 := aRoof_Panel_DeltaT_degC[4,1];
r_Alm_HH_Lim_23 := 28.0; r_Alm_H_Lim_23 := 22.0; r_Alm_L_Lim_23 := 2.0; r_Alm_LL_Lim_23 := 0.5; r_Alm_DB_23 := 1.0;
IF r_Alm_PV_23 >= r_Alm_HH_Lim_23 THEN
    IF i_Alm_Debounce_23 < 5 THEN i_Alm_Debounce_23 := i_Alm_Debounce_23 + 1; END_IF;
    IF i_Alm_Debounce_23 >= 5 THEN b_Alm_Act_HH_23 := TRUE; END_IF;
ELSIF r_Alm_PV_23 <= (r_Alm_HH_Lim_23 - r_Alm_DB_23) THEN
    b_Alm_Act_HH_23 := FALSE; b_Alm_Ack_HH_23 := FALSE; i_Alm_Debounce_23 := 0;
END_IF;
IF (r_Alm_PV_23 >= r_Alm_H_Lim_23) AND (r_Alm_PV_23 < r_Alm_HH_Lim_23) THEN
    b_Alm_Act_H_23 := TRUE;
ELSIF r_Alm_PV_23 <= (r_Alm_H_Lim_23 - r_Alm_DB_23) THEN
    b_Alm_Act_H_23 := FALSE; b_Alm_Ack_H_23 := FALSE;
END_IF;
IF (r_Alm_PV_23 <= r_Alm_L_Lim_23) AND (r_Alm_PV_23 > r_Alm_LL_Lim_23) THEN
    b_Alm_Act_L_23 := TRUE;
ELSIF r_Alm_PV_23 >= (r_Alm_L_Lim_23 + r_Alm_DB_23) THEN
    b_Alm_Act_L_23 := FALSE; b_Alm_Ack_L_23 := FALSE;
END_IF;
IF r_Alm_PV_23 <= r_Alm_LL_Lim_23 THEN
    b_Alm_Act_LL_23 := TRUE;
ELSIF r_Alm_PV_23 >= (r_Alm_LL_Lim_23 + r_Alm_DB_23) THEN
    b_Alm_Act_LL_23 := FALSE; b_Alm_Ack_LL_23 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_23 THEN b_Alm_Ack_HH_23 := TRUE; END_IF;
    IF b_Alm_Act_H_23 THEN b_Alm_Ack_H_23 := TRUE; END_IF;
    IF b_Alm_Act_L_23 THEN b_Alm_Ack_L_23 := TRUE; END_IF;
    IF b_Alm_Act_LL_23 THEN b_Alm_Ack_LL_23 := TRUE; END_IF;
    dint_Alm_Escalate_23_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_23 OR b_Alm_Act_H_23) AND NOT (b_Alm_Ack_HH_23 AND b_Alm_Ack_H_23) THEN
    dint_Alm_Escalate_23_ms := dint_Alm_Escalate_23_ms + 100;
END_IF;

(* --- ALARM CHANNEL 24: Roof_Panel5_DeltaT --- *)
r_Alm_PV_24 := aRoof_Panel_DeltaT_degC[5,1];
r_Alm_HH_Lim_24 := 28.0; r_Alm_H_Lim_24 := 22.0; r_Alm_L_Lim_24 := 2.0; r_Alm_LL_Lim_24 := 0.5; r_Alm_DB_24 := 1.0;
IF r_Alm_PV_24 >= r_Alm_HH_Lim_24 THEN
    IF i_Alm_Debounce_24 < 5 THEN i_Alm_Debounce_24 := i_Alm_Debounce_24 + 1; END_IF;
    IF i_Alm_Debounce_24 >= 5 THEN b_Alm_Act_HH_24 := TRUE; END_IF;
ELSIF r_Alm_PV_24 <= (r_Alm_HH_Lim_24 - r_Alm_DB_24) THEN
    b_Alm_Act_HH_24 := FALSE; b_Alm_Ack_HH_24 := FALSE; i_Alm_Debounce_24 := 0;
END_IF;
IF (r_Alm_PV_24 >= r_Alm_H_Lim_24) AND (r_Alm_PV_24 < r_Alm_HH_Lim_24) THEN
    b_Alm_Act_H_24 := TRUE;
ELSIF r_Alm_PV_24 <= (r_Alm_H_Lim_24 - r_Alm_DB_24) THEN
    b_Alm_Act_H_24 := FALSE; b_Alm_Ack_H_24 := FALSE;
END_IF;
IF (r_Alm_PV_24 <= r_Alm_L_Lim_24) AND (r_Alm_PV_24 > r_Alm_LL_Lim_24) THEN
    b_Alm_Act_L_24 := TRUE;
ELSIF r_Alm_PV_24 >= (r_Alm_L_Lim_24 + r_Alm_DB_24) THEN
    b_Alm_Act_L_24 := FALSE; b_Alm_Ack_L_24 := FALSE;
END_IF;
IF r_Alm_PV_24 <= r_Alm_LL_Lim_24 THEN
    b_Alm_Act_LL_24 := TRUE;
ELSIF r_Alm_PV_24 >= (r_Alm_LL_Lim_24 + r_Alm_DB_24) THEN
    b_Alm_Act_LL_24 := FALSE; b_Alm_Ack_LL_24 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_24 THEN b_Alm_Ack_HH_24 := TRUE; END_IF;
    IF b_Alm_Act_H_24 THEN b_Alm_Ack_H_24 := TRUE; END_IF;
    IF b_Alm_Act_L_24 THEN b_Alm_Ack_L_24 := TRUE; END_IF;
    IF b_Alm_Act_LL_24 THEN b_Alm_Ack_LL_24 := TRUE; END_IF;
    dint_Alm_Escalate_24_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_24 OR b_Alm_Act_H_24) AND NOT (b_Alm_Ack_HH_24 AND b_Alm_Ack_H_24) THEN
    dint_Alm_Escalate_24_ms := dint_Alm_Escalate_24_ms + 100;
END_IF;

(* --- ALARM CHANNEL 25: Roof_Panel6_DeltaT --- *)
r_Alm_PV_25 := aRoof_Panel_DeltaT_degC[6,1];
r_Alm_HH_Lim_25 := 28.0; r_Alm_H_Lim_25 := 22.0; r_Alm_L_Lim_25 := 2.0; r_Alm_LL_Lim_25 := 0.5; r_Alm_DB_25 := 1.0;
IF r_Alm_PV_25 >= r_Alm_HH_Lim_25 THEN
    IF i_Alm_Debounce_25 < 5 THEN i_Alm_Debounce_25 := i_Alm_Debounce_25 + 1; END_IF;
    IF i_Alm_Debounce_25 >= 5 THEN b_Alm_Act_HH_25 := TRUE; END_IF;
ELSIF r_Alm_PV_25 <= (r_Alm_HH_Lim_25 - r_Alm_DB_25) THEN
    b_Alm_Act_HH_25 := FALSE; b_Alm_Ack_HH_25 := FALSE; i_Alm_Debounce_25 := 0;
END_IF;
IF (r_Alm_PV_25 >= r_Alm_H_Lim_25) AND (r_Alm_PV_25 < r_Alm_HH_Lim_25) THEN
    b_Alm_Act_H_25 := TRUE;
ELSIF r_Alm_PV_25 <= (r_Alm_H_Lim_25 - r_Alm_DB_25) THEN
    b_Alm_Act_H_25 := FALSE; b_Alm_Ack_H_25 := FALSE;
END_IF;
IF (r_Alm_PV_25 <= r_Alm_L_Lim_25) AND (r_Alm_PV_25 > r_Alm_LL_Lim_25) THEN
    b_Alm_Act_L_25 := TRUE;
ELSIF r_Alm_PV_25 >= (r_Alm_L_Lim_25 + r_Alm_DB_25) THEN
    b_Alm_Act_L_25 := FALSE; b_Alm_Ack_L_25 := FALSE;
END_IF;
IF r_Alm_PV_25 <= r_Alm_LL_Lim_25 THEN
    b_Alm_Act_LL_25 := TRUE;
ELSIF r_Alm_PV_25 >= (r_Alm_LL_Lim_25 + r_Alm_DB_25) THEN
    b_Alm_Act_LL_25 := FALSE; b_Alm_Ack_LL_25 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_25 THEN b_Alm_Ack_HH_25 := TRUE; END_IF;
    IF b_Alm_Act_H_25 THEN b_Alm_Ack_H_25 := TRUE; END_IF;
    IF b_Alm_Act_L_25 THEN b_Alm_Ack_L_25 := TRUE; END_IF;
    IF b_Alm_Act_LL_25 THEN b_Alm_Ack_LL_25 := TRUE; END_IF;
    dint_Alm_Escalate_25_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_25 OR b_Alm_Act_H_25) AND NOT (b_Alm_Ack_HH_25 AND b_Alm_Ack_H_25) THEN
    dint_Alm_Escalate_25_ms := dint_Alm_Escalate_25_ms + 100;
END_IF;

(* --- ALARM CHANNEL 26: Roof_Total_Heat_Loss --- *)
r_Alm_PV_26 := rRoof_Total_Heat_Loss_MW;
r_Alm_HH_Lim_26 := 4.5; r_Alm_H_Lim_26 := 3.5; r_Alm_L_Lim_26 := 0.2; r_Alm_LL_Lim_26 := 0.05; r_Alm_DB_26 := 0.15;
IF r_Alm_PV_26 >= r_Alm_HH_Lim_26 THEN
    IF i_Alm_Debounce_26 < 5 THEN i_Alm_Debounce_26 := i_Alm_Debounce_26 + 1; END_IF;
    IF i_Alm_Debounce_26 >= 5 THEN b_Alm_Act_HH_26 := TRUE; END_IF;
ELSIF r_Alm_PV_26 <= (r_Alm_HH_Lim_26 - r_Alm_DB_26) THEN
    b_Alm_Act_HH_26 := FALSE; b_Alm_Ack_HH_26 := FALSE; i_Alm_Debounce_26 := 0;
END_IF;
IF (r_Alm_PV_26 >= r_Alm_H_Lim_26) AND (r_Alm_PV_26 < r_Alm_HH_Lim_26) THEN
    b_Alm_Act_H_26 := TRUE;
ELSIF r_Alm_PV_26 <= (r_Alm_H_Lim_26 - r_Alm_DB_26) THEN
    b_Alm_Act_H_26 := FALSE; b_Alm_Ack_H_26 := FALSE;
END_IF;
IF (r_Alm_PV_26 <= r_Alm_L_Lim_26) AND (r_Alm_PV_26 > r_Alm_LL_Lim_26) THEN
    b_Alm_Act_L_26 := TRUE;
ELSIF r_Alm_PV_26 >= (r_Alm_L_Lim_26 + r_Alm_DB_26) THEN
    b_Alm_Act_L_26 := FALSE; b_Alm_Ack_L_26 := FALSE;
END_IF;
IF r_Alm_PV_26 <= r_Alm_LL_Lim_26 THEN
    b_Alm_Act_LL_26 := TRUE;
ELSIF r_Alm_PV_26 >= (r_Alm_LL_Lim_26 + r_Alm_DB_26) THEN
    b_Alm_Act_LL_26 := FALSE; b_Alm_Ack_LL_26 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_26 THEN b_Alm_Ack_HH_26 := TRUE; END_IF;
    IF b_Alm_Act_H_26 THEN b_Alm_Ack_H_26 := TRUE; END_IF;
    IF b_Alm_Act_L_26 THEN b_Alm_Ack_L_26 := TRUE; END_IF;
    IF b_Alm_Act_LL_26 THEN b_Alm_Ack_LL_26 := TRUE; END_IF;
    dint_Alm_Escalate_26_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_26 OR b_Alm_Act_H_26) AND NOT (b_Alm_Ack_HH_26 AND b_Alm_Ack_H_26) THEN
    dint_Alm_Escalate_26_ms := dint_Alm_Escalate_26_ms + 100;
END_IF;

(* --- ALARM CHANNEL 27: Roof_Peak_Heat_Flux --- *)
r_Alm_PV_27 := rRoof_Peak_Heat_Flux_kW_m2;
r_Alm_HH_Lim_27 := 350.0; r_Alm_H_Lim_27 := 280.0; r_Alm_L_Lim_27 := 10.0; r_Alm_LL_Lim_27 := 2.0; r_Alm_DB_27 := 10.0;
IF r_Alm_PV_27 >= r_Alm_HH_Lim_27 THEN
    IF i_Alm_Debounce_27 < 5 THEN i_Alm_Debounce_27 := i_Alm_Debounce_27 + 1; END_IF;
    IF i_Alm_Debounce_27 >= 5 THEN b_Alm_Act_HH_27 := TRUE; END_IF;
ELSIF r_Alm_PV_27 <= (r_Alm_HH_Lim_27 - r_Alm_DB_27) THEN
    b_Alm_Act_HH_27 := FALSE; b_Alm_Ack_HH_27 := FALSE; i_Alm_Debounce_27 := 0;
END_IF;
IF (r_Alm_PV_27 >= r_Alm_H_Lim_27) AND (r_Alm_PV_27 < r_Alm_HH_Lim_27) THEN
    b_Alm_Act_H_27 := TRUE;
ELSIF r_Alm_PV_27 <= (r_Alm_H_Lim_27 - r_Alm_DB_27) THEN
    b_Alm_Act_H_27 := FALSE; b_Alm_Ack_H_27 := FALSE;
END_IF;
IF (r_Alm_PV_27 <= r_Alm_L_Lim_27) AND (r_Alm_PV_27 > r_Alm_LL_Lim_27) THEN
    b_Alm_Act_L_27 := TRUE;
ELSIF r_Alm_PV_27 >= (r_Alm_L_Lim_27 + r_Alm_DB_27) THEN
    b_Alm_Act_L_27 := FALSE; b_Alm_Ack_L_27 := FALSE;
END_IF;
IF r_Alm_PV_27 <= r_Alm_LL_Lim_27 THEN
    b_Alm_Act_LL_27 := TRUE;
ELSIF r_Alm_PV_27 >= (r_Alm_LL_Lim_27 + r_Alm_DB_27) THEN
    b_Alm_Act_LL_27 := FALSE; b_Alm_Ack_LL_27 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_27 THEN b_Alm_Ack_HH_27 := TRUE; END_IF;
    IF b_Alm_Act_H_27 THEN b_Alm_Ack_H_27 := TRUE; END_IF;
    IF b_Alm_Act_L_27 THEN b_Alm_Ack_L_27 := TRUE; END_IF;
    IF b_Alm_Act_LL_27 THEN b_Alm_Ack_LL_27 := TRUE; END_IF;
    dint_Alm_Escalate_27_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_27 OR b_Alm_Act_H_27) AND NOT (b_Alm_Ack_HH_27 AND b_Alm_Ack_H_27) THEN
    dint_Alm_Escalate_27_ms := dint_Alm_Escalate_27_ms + 100;
END_IF;

(* --- ALARM CHANNEL 28: Molten_Steel_Temp --- *)
r_Alm_PV_28 := r_State_x_est_4;
r_Alm_HH_Lim_28 := 1710.0; r_Alm_H_Lim_28 := 1680.0; r_Alm_L_Lim_28 := 1540.0; r_Alm_LL_Lim_28 := 1510.0; r_Alm_DB_28 := 5.0;
IF r_Alm_PV_28 >= r_Alm_HH_Lim_28 THEN
    IF i_Alm_Debounce_28 < 5 THEN i_Alm_Debounce_28 := i_Alm_Debounce_28 + 1; END_IF;
    IF i_Alm_Debounce_28 >= 5 THEN b_Alm_Act_HH_28 := TRUE; END_IF;
ELSIF r_Alm_PV_28 <= (r_Alm_HH_Lim_28 - r_Alm_DB_28) THEN
    b_Alm_Act_HH_28 := FALSE; b_Alm_Ack_HH_28 := FALSE; i_Alm_Debounce_28 := 0;
END_IF;
IF (r_Alm_PV_28 >= r_Alm_H_Lim_28) AND (r_Alm_PV_28 < r_Alm_HH_Lim_28) THEN
    b_Alm_Act_H_28 := TRUE;
ELSIF r_Alm_PV_28 <= (r_Alm_H_Lim_28 - r_Alm_DB_28) THEN
    b_Alm_Act_H_28 := FALSE; b_Alm_Ack_H_28 := FALSE;
END_IF;
IF (r_Alm_PV_28 <= r_Alm_L_Lim_28) AND (r_Alm_PV_28 > r_Alm_LL_Lim_28) THEN
    b_Alm_Act_L_28 := TRUE;
ELSIF r_Alm_PV_28 >= (r_Alm_L_Lim_28 + r_Alm_DB_28) THEN
    b_Alm_Act_L_28 := FALSE; b_Alm_Ack_L_28 := FALSE;
END_IF;
IF r_Alm_PV_28 <= r_Alm_LL_Lim_28 THEN
    b_Alm_Act_LL_28 := TRUE;
ELSIF r_Alm_PV_28 >= (r_Alm_LL_Lim_28 + r_Alm_DB_28) THEN
    b_Alm_Act_LL_28 := FALSE; b_Alm_Ack_LL_28 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_28 THEN b_Alm_Ack_HH_28 := TRUE; END_IF;
    IF b_Alm_Act_H_28 THEN b_Alm_Ack_H_28 := TRUE; END_IF;
    IF b_Alm_Act_L_28 THEN b_Alm_Ack_L_28 := TRUE; END_IF;
    IF b_Alm_Act_LL_28 THEN b_Alm_Ack_LL_28 := TRUE; END_IF;
    dint_Alm_Escalate_28_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_28 OR b_Alm_Act_H_28) AND NOT (b_Alm_Ack_HH_28 AND b_Alm_Ack_H_28) THEN
    dint_Alm_Escalate_28_ms := dint_Alm_Escalate_28_ms + 100;
END_IF;

(* --- ALARM CHANNEL 29: Dissolved_Oxygen_Act --- *)
r_Alm_PV_29 := r_State_x_est_5;
r_Alm_HH_Lim_29 := 60.0; r_Alm_H_Lim_29 := 40.0; r_Alm_L_Lim_29 := 2.0; r_Alm_LL_Lim_29 := 0.5; r_Alm_DB_29 := 1.0;
IF r_Alm_PV_29 >= r_Alm_HH_Lim_29 THEN
    IF i_Alm_Debounce_29 < 5 THEN i_Alm_Debounce_29 := i_Alm_Debounce_29 + 1; END_IF;
    IF i_Alm_Debounce_29 >= 5 THEN b_Alm_Act_HH_29 := TRUE; END_IF;
ELSIF r_Alm_PV_29 <= (r_Alm_HH_Lim_29 - r_Alm_DB_29) THEN
    b_Alm_Act_HH_29 := FALSE; b_Alm_Ack_HH_29 := FALSE; i_Alm_Debounce_29 := 0;
END_IF;
IF (r_Alm_PV_29 >= r_Alm_H_Lim_29) AND (r_Alm_PV_29 < r_Alm_HH_Lim_29) THEN
    b_Alm_Act_H_29 := TRUE;
ELSIF r_Alm_PV_29 <= (r_Alm_H_Lim_29 - r_Alm_DB_29) THEN
    b_Alm_Act_H_29 := FALSE; b_Alm_Ack_H_29 := FALSE;
END_IF;
IF (r_Alm_PV_29 <= r_Alm_L_Lim_29) AND (r_Alm_PV_29 > r_Alm_LL_Lim_29) THEN
    b_Alm_Act_L_29 := TRUE;
ELSIF r_Alm_PV_29 >= (r_Alm_L_Lim_29 + r_Alm_DB_29) THEN
    b_Alm_Act_L_29 := FALSE; b_Alm_Ack_L_29 := FALSE;
END_IF;
IF r_Alm_PV_29 <= r_Alm_LL_Lim_29 THEN
    b_Alm_Act_LL_29 := TRUE;
ELSIF r_Alm_PV_29 >= (r_Alm_LL_Lim_29 + r_Alm_DB_29) THEN
    b_Alm_Act_LL_29 := FALSE; b_Alm_Ack_LL_29 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_29 THEN b_Alm_Ack_HH_29 := TRUE; END_IF;
    IF b_Alm_Act_H_29 THEN b_Alm_Ack_H_29 := TRUE; END_IF;
    IF b_Alm_Act_L_29 THEN b_Alm_Ack_L_29 := TRUE; END_IF;
    IF b_Alm_Act_LL_29 THEN b_Alm_Ack_LL_29 := TRUE; END_IF;
    dint_Alm_Escalate_29_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_29 OR b_Alm_Act_H_29) AND NOT (b_Alm_Ack_HH_29 AND b_Alm_Ack_H_29) THEN
    dint_Alm_Escalate_29_ms := dint_Alm_Escalate_29_ms + 100;
END_IF;

(* --- ALARM CHANNEL 30: Bath_Sulfur_Content --- *)
r_Alm_PV_30 := r_State_x_est_6;
r_Alm_HH_Lim_30 := 0.035; r_Alm_H_Lim_30 := 0.022; r_Alm_L_Lim_30 := 0.001; r_Alm_LL_Lim_30 := 0.0002; r_Alm_DB_30 := 0.0005;
IF r_Alm_PV_30 >= r_Alm_HH_Lim_30 THEN
    IF i_Alm_Debounce_30 < 5 THEN i_Alm_Debounce_30 := i_Alm_Debounce_30 + 1; END_IF;
    IF i_Alm_Debounce_30 >= 5 THEN b_Alm_Act_HH_30 := TRUE; END_IF;
ELSIF r_Alm_PV_30 <= (r_Alm_HH_Lim_30 - r_Alm_DB_30) THEN
    b_Alm_Act_HH_30 := FALSE; b_Alm_Ack_HH_30 := FALSE; i_Alm_Debounce_30 := 0;
END_IF;
IF (r_Alm_PV_30 >= r_Alm_H_Lim_30) AND (r_Alm_PV_30 < r_Alm_HH_Lim_30) THEN
    b_Alm_Act_H_30 := TRUE;
ELSIF r_Alm_PV_30 <= (r_Alm_H_Lim_30 - r_Alm_DB_30) THEN
    b_Alm_Act_H_30 := FALSE; b_Alm_Ack_H_30 := FALSE;
END_IF;
IF (r_Alm_PV_30 <= r_Alm_L_Lim_30) AND (r_Alm_PV_30 > r_Alm_LL_Lim_30) THEN
    b_Alm_Act_L_30 := TRUE;
ELSIF r_Alm_PV_30 >= (r_Alm_L_Lim_30 + r_Alm_DB_30) THEN
    b_Alm_Act_L_30 := FALSE; b_Alm_Ack_L_30 := FALSE;
END_IF;
IF r_Alm_PV_30 <= r_Alm_LL_Lim_30 THEN
    b_Alm_Act_LL_30 := TRUE;
ELSIF r_Alm_PV_30 >= (r_Alm_LL_Lim_30 + r_Alm_DB_30) THEN
    b_Alm_Act_LL_30 := FALSE; b_Alm_Ack_LL_30 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_30 THEN b_Alm_Ack_HH_30 := TRUE; END_IF;
    IF b_Alm_Act_H_30 THEN b_Alm_Ack_H_30 := TRUE; END_IF;
    IF b_Alm_Act_L_30 THEN b_Alm_Ack_L_30 := TRUE; END_IF;
    IF b_Alm_Act_LL_30 THEN b_Alm_Ack_LL_30 := TRUE; END_IF;
    dint_Alm_Escalate_30_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_30 OR b_Alm_Act_H_30) AND NOT (b_Alm_Ack_HH_30 AND b_Alm_Ack_H_30) THEN
    dint_Alm_Escalate_30_ms := dint_Alm_Escalate_30_ms + 100;
END_IF;

(* --- ALARM CHANNEL 31: Slag_FeO_MnO_Act --- *)
r_Alm_PV_31 := r_State_x_est_7;
r_Alm_HH_Lim_31 := 5.0; r_Alm_H_Lim_31 := 3.5; r_Alm_L_Lim_31 := 0.4; r_Alm_LL_Lim_31 := 0.15; r_Alm_DB_31 := 0.1;
IF r_Alm_PV_31 >= r_Alm_HH_Lim_31 THEN
    IF i_Alm_Debounce_31 < 5 THEN i_Alm_Debounce_31 := i_Alm_Debounce_31 + 1; END_IF;
    IF i_Alm_Debounce_31 >= 5 THEN b_Alm_Act_HH_31 := TRUE; END_IF;
ELSIF r_Alm_PV_31 <= (r_Alm_HH_Lim_31 - r_Alm_DB_31) THEN
    b_Alm_Act_HH_31 := FALSE; b_Alm_Ack_HH_31 := FALSE; i_Alm_Debounce_31 := 0;
END_IF;
IF (r_Alm_PV_31 >= r_Alm_H_Lim_31) AND (r_Alm_PV_31 < r_Alm_HH_Lim_31) THEN
    b_Alm_Act_H_31 := TRUE;
ELSIF r_Alm_PV_31 <= (r_Alm_H_Lim_31 - r_Alm_DB_31) THEN
    b_Alm_Act_H_31 := FALSE; b_Alm_Ack_H_31 := FALSE;
END_IF;
IF (r_Alm_PV_31 <= r_Alm_L_Lim_31) AND (r_Alm_PV_31 > r_Alm_LL_Lim_31) THEN
    b_Alm_Act_L_31 := TRUE;
ELSIF r_Alm_PV_31 >= (r_Alm_L_Lim_31 + r_Alm_DB_31) THEN
    b_Alm_Act_L_31 := FALSE; b_Alm_Ack_L_31 := FALSE;
END_IF;
IF r_Alm_PV_31 <= r_Alm_LL_Lim_31 THEN
    b_Alm_Act_LL_31 := TRUE;
ELSIF r_Alm_PV_31 >= (r_Alm_LL_Lim_31 + r_Alm_DB_31) THEN
    b_Alm_Act_LL_31 := FALSE; b_Alm_Ack_LL_31 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_31 THEN b_Alm_Ack_HH_31 := TRUE; END_IF;
    IF b_Alm_Act_H_31 THEN b_Alm_Ack_H_31 := TRUE; END_IF;
    IF b_Alm_Act_L_31 THEN b_Alm_Ack_L_31 := TRUE; END_IF;
    IF b_Alm_Act_LL_31 THEN b_Alm_Ack_LL_31 := TRUE; END_IF;
    dint_Alm_Escalate_31_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_31 OR b_Alm_Act_H_31) AND NOT (b_Alm_Ack_HH_31 AND b_Alm_Ack_H_31) THEN
    dint_Alm_Escalate_31_ms := dint_Alm_Escalate_31_ms + 100;
END_IF;

(* --- ALARM CHANNEL 32: Slag_Foam_Thickness --- *)
r_Alm_PV_32 := rSlag_Estimated_Thickness_mm;
r_Alm_HH_Lim_32 := 420.0; r_Alm_H_Lim_32 := 360.0; r_Alm_L_Lim_32 := 60.0; r_Alm_LL_Lim_32 := 30.0; r_Alm_DB_32 := 10.0;
IF r_Alm_PV_32 >= r_Alm_HH_Lim_32 THEN
    IF i_Alm_Debounce_32 < 5 THEN i_Alm_Debounce_32 := i_Alm_Debounce_32 + 1; END_IF;
    IF i_Alm_Debounce_32 >= 5 THEN b_Alm_Act_HH_32 := TRUE; END_IF;
ELSIF r_Alm_PV_32 <= (r_Alm_HH_Lim_32 - r_Alm_DB_32) THEN
    b_Alm_Act_HH_32 := FALSE; b_Alm_Ack_HH_32 := FALSE; i_Alm_Debounce_32 := 0;
END_IF;
IF (r_Alm_PV_32 >= r_Alm_H_Lim_32) AND (r_Alm_PV_32 < r_Alm_HH_Lim_32) THEN
    b_Alm_Act_H_32 := TRUE;
ELSIF r_Alm_PV_32 <= (r_Alm_H_Lim_32 - r_Alm_DB_32) THEN
    b_Alm_Act_H_32 := FALSE; b_Alm_Ack_H_32 := FALSE;
END_IF;
IF (r_Alm_PV_32 <= r_Alm_L_Lim_32) AND (r_Alm_PV_32 > r_Alm_LL_Lim_32) THEN
    b_Alm_Act_L_32 := TRUE;
ELSIF r_Alm_PV_32 >= (r_Alm_L_Lim_32 + r_Alm_DB_32) THEN
    b_Alm_Act_L_32 := FALSE; b_Alm_Ack_L_32 := FALSE;
END_IF;
IF r_Alm_PV_32 <= r_Alm_LL_Lim_32 THEN
    b_Alm_Act_LL_32 := TRUE;
ELSIF r_Alm_PV_32 >= (r_Alm_LL_Lim_32 + r_Alm_DB_32) THEN
    b_Alm_Act_LL_32 := FALSE; b_Alm_Ack_LL_32 := FALSE;
END_IF;
IF bAcknowledge_Alarms THEN
    IF b_Alm_Act_HH_32 THEN b_Alm_Ack_HH_32 := TRUE; END_IF;
    IF b_Alm_Act_H_32 THEN b_Alm_Ack_H_32 := TRUE; END_IF;
    IF b_Alm_Act_L_32 THEN b_Alm_Ack_L_32 := TRUE; END_IF;
    IF b_Alm_Act_LL_32 THEN b_Alm_Ack_LL_32 := TRUE; END_IF;
    dint_Alm_Escalate_32_ms := 0;
END_IF;
IF bClock_Pulse_100ms AND (b_Alm_Act_HH_32 OR b_Alm_Act_H_32) AND NOT (b_Alm_Ack_HH_32 AND b_Alm_Ack_H_32) THEN
    dint_Alm_Escalate_32_ms := dint_Alm_Escalate_32_ms + 100;
END_IF;

(* ==================== BIT-PACKING INTO ISA-18.2 REGISTERS ==================== *)
dwISA182_Alarm_Word_01 := 0; dwISA182_Alarm_Word_02 := 0; dwISA182_Alarm_Word_03 := 0; dwISA182_Alarm_Word_04 := 0;

IF b_Alm_Act_HH_01 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x1; END_IF;
IF b_Alm_Act_H_01 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x1; END_IF;
IF b_Alm_Act_L_01 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x1; END_IF;
IF b_Alm_Act_LL_01 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x1; END_IF;
IF b_Alm_Act_HH_02 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x2; END_IF;
IF b_Alm_Act_H_02 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x2; END_IF;
IF b_Alm_Act_L_02 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x2; END_IF;
IF b_Alm_Act_LL_02 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x2; END_IF;
IF b_Alm_Act_HH_03 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x4; END_IF;
IF b_Alm_Act_H_03 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x4; END_IF;
IF b_Alm_Act_L_03 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x4; END_IF;
IF b_Alm_Act_LL_03 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x4; END_IF;
IF b_Alm_Act_HH_04 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x8; END_IF;
IF b_Alm_Act_H_04 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x8; END_IF;
IF b_Alm_Act_L_04 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x8; END_IF;
IF b_Alm_Act_LL_04 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x8; END_IF;
IF b_Alm_Act_HH_05 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x10; END_IF;
IF b_Alm_Act_H_05 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x10; END_IF;
IF b_Alm_Act_L_05 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x10; END_IF;
IF b_Alm_Act_LL_05 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x10; END_IF;
IF b_Alm_Act_HH_06 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x20; END_IF;
IF b_Alm_Act_H_06 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x20; END_IF;
IF b_Alm_Act_L_06 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x20; END_IF;
IF b_Alm_Act_LL_06 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x20; END_IF;
IF b_Alm_Act_HH_07 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x40; END_IF;
IF b_Alm_Act_H_07 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x40; END_IF;
IF b_Alm_Act_L_07 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x40; END_IF;
IF b_Alm_Act_LL_07 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x40; END_IF;
IF b_Alm_Act_HH_08 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x80; END_IF;
IF b_Alm_Act_H_08 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x80; END_IF;
IF b_Alm_Act_L_08 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x80; END_IF;
IF b_Alm_Act_LL_08 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x80; END_IF;
IF b_Alm_Act_HH_09 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x100; END_IF;
IF b_Alm_Act_H_09 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x100; END_IF;
IF b_Alm_Act_L_09 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x100; END_IF;
IF b_Alm_Act_LL_09 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x100; END_IF;
IF b_Alm_Act_HH_10 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x200; END_IF;
IF b_Alm_Act_H_10 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x200; END_IF;
IF b_Alm_Act_L_10 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x200; END_IF;
IF b_Alm_Act_LL_10 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x200; END_IF;
IF b_Alm_Act_HH_11 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x400; END_IF;
IF b_Alm_Act_H_11 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x400; END_IF;
IF b_Alm_Act_L_11 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x400; END_IF;
IF b_Alm_Act_LL_11 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x400; END_IF;
IF b_Alm_Act_HH_12 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x800; END_IF;
IF b_Alm_Act_H_12 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x800; END_IF;
IF b_Alm_Act_L_12 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x800; END_IF;
IF b_Alm_Act_LL_12 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x800; END_IF;
IF b_Alm_Act_HH_13 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x1000; END_IF;
IF b_Alm_Act_H_13 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x1000; END_IF;
IF b_Alm_Act_L_13 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x1000; END_IF;
IF b_Alm_Act_LL_13 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x1000; END_IF;
IF b_Alm_Act_HH_14 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x2000; END_IF;
IF b_Alm_Act_H_14 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x2000; END_IF;
IF b_Alm_Act_L_14 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x2000; END_IF;
IF b_Alm_Act_LL_14 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x2000; END_IF;
IF b_Alm_Act_HH_15 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x4000; END_IF;
IF b_Alm_Act_H_15 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x4000; END_IF;
IF b_Alm_Act_L_15 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x4000; END_IF;
IF b_Alm_Act_LL_15 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x4000; END_IF;
IF b_Alm_Act_HH_16 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x8000; END_IF;
IF b_Alm_Act_H_16 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x8000; END_IF;
IF b_Alm_Act_L_16 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x8000; END_IF;
IF b_Alm_Act_LL_16 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x8000; END_IF;
IF b_Alm_Act_HH_17 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x10000; END_IF;
IF b_Alm_Act_H_17 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x10000; END_IF;
IF b_Alm_Act_L_17 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x10000; END_IF;
IF b_Alm_Act_LL_17 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x10000; END_IF;
IF b_Alm_Act_HH_18 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x20000; END_IF;
IF b_Alm_Act_H_18 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x20000; END_IF;
IF b_Alm_Act_L_18 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x20000; END_IF;
IF b_Alm_Act_LL_18 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x20000; END_IF;
IF b_Alm_Act_HH_19 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x40000; END_IF;
IF b_Alm_Act_H_19 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x40000; END_IF;
IF b_Alm_Act_L_19 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x40000; END_IF;
IF b_Alm_Act_LL_19 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x40000; END_IF;
IF b_Alm_Act_HH_20 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x80000; END_IF;
IF b_Alm_Act_H_20 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x80000; END_IF;
IF b_Alm_Act_L_20 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x80000; END_IF;
IF b_Alm_Act_LL_20 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x80000; END_IF;
IF b_Alm_Act_HH_21 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x100000; END_IF;
IF b_Alm_Act_H_21 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x100000; END_IF;
IF b_Alm_Act_L_21 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x100000; END_IF;
IF b_Alm_Act_LL_21 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x100000; END_IF;
IF b_Alm_Act_HH_22 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x200000; END_IF;
IF b_Alm_Act_H_22 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x200000; END_IF;
IF b_Alm_Act_L_22 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x200000; END_IF;
IF b_Alm_Act_LL_22 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x200000; END_IF;
IF b_Alm_Act_HH_23 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x400000; END_IF;
IF b_Alm_Act_H_23 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x400000; END_IF;
IF b_Alm_Act_L_23 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x400000; END_IF;
IF b_Alm_Act_LL_23 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x400000; END_IF;
IF b_Alm_Act_HH_24 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x800000; END_IF;
IF b_Alm_Act_H_24 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x800000; END_IF;
IF b_Alm_Act_L_24 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x800000; END_IF;
IF b_Alm_Act_LL_24 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x800000; END_IF;
IF b_Alm_Act_HH_25 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x1000000; END_IF;
IF b_Alm_Act_H_25 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x1000000; END_IF;
IF b_Alm_Act_L_25 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x1000000; END_IF;
IF b_Alm_Act_LL_25 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x1000000; END_IF;
IF b_Alm_Act_HH_26 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x2000000; END_IF;
IF b_Alm_Act_H_26 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x2000000; END_IF;
IF b_Alm_Act_L_26 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x2000000; END_IF;
IF b_Alm_Act_LL_26 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x2000000; END_IF;
IF b_Alm_Act_HH_27 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x4000000; END_IF;
IF b_Alm_Act_H_27 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x4000000; END_IF;
IF b_Alm_Act_L_27 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x4000000; END_IF;
IF b_Alm_Act_LL_27 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x4000000; END_IF;
IF b_Alm_Act_HH_28 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x8000000; END_IF;
IF b_Alm_Act_H_28 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x8000000; END_IF;
IF b_Alm_Act_L_28 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x8000000; END_IF;
IF b_Alm_Act_LL_28 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x8000000; END_IF;
IF b_Alm_Act_HH_29 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x10000000; END_IF;
IF b_Alm_Act_H_29 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x10000000; END_IF;
IF b_Alm_Act_L_29 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x10000000; END_IF;
IF b_Alm_Act_LL_29 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x10000000; END_IF;
IF b_Alm_Act_HH_30 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x20000000; END_IF;
IF b_Alm_Act_H_30 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x20000000; END_IF;
IF b_Alm_Act_L_30 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x20000000; END_IF;
IF b_Alm_Act_LL_30 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x20000000; END_IF;
IF b_Alm_Act_HH_31 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x40000000; END_IF;
IF b_Alm_Act_H_31 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x40000000; END_IF;
IF b_Alm_Act_L_31 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x40000000; END_IF;
IF b_Alm_Act_LL_31 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x40000000; END_IF;
IF b_Alm_Act_HH_32 THEN dwISA182_Alarm_Word_01 := dwISA182_Alarm_Word_01 OR 0x80000000; END_IF;
IF b_Alm_Act_H_32 THEN dwISA182_Alarm_Word_02 := dwISA182_Alarm_Word_02 OR 0x80000000; END_IF;
IF b_Alm_Act_L_32 THEN dwISA182_Alarm_Word_03 := dwISA182_Alarm_Word_03 OR 0x80000000; END_IF;
IF b_Alm_Act_LL_32 THEN dwISA182_Alarm_Word_04 := dwISA182_Alarm_Word_04 OR 0x80000000; END_IF;

bAlarm_Summary_Critical := (dwISA182_Alarm_Word_01 <> 0);
bAlarm_Summary_High := (dwISA182_Alarm_Word_02 <> 0);

(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* Reference Standards: ISO 13849-1:2015 Category 4 PL e, IEC 62061 SIL 3, NFPA 86 Furnace Safety      *)
(* Dual-Channel Redundancy with Discrepancy Monitoring (dt <= 50 ms) & Fail-Safe Arc Fast-Trip       *)
(* ==================================================================================================== *)

bSafety_Discrepancy_Fault := FALSE;

(* --- SIF 01: DUAL-CHANNEL EMERGENCY STOP CIRCUIT CROSS-MONITORING --- *)
IF bSafety_EStop_ChA <> bSafety_EStop_ChB THEN
    IF bClock_Pulse_10ms THEN
        dintDiscrepancy_EStop_ms := dintDiscrepancy_EStop_ms + 10;
    END_IF;
    IF dintDiscrepancy_EStop_ms >= 50 THEN
        bSafety_Discrepancy_Fault := TRUE;
    END_IF;
ELSE
    dintDiscrepancy_EStop_ms := 0;
END_IF;

(* --- SIF 02: REFINING PIT & LADLE CAR PERIMETER SAFETY GATE INTERLOCK --- *)
IF bSafety_Gate_Interlock_ChA <> bSafety_Gate_Interlock_ChB THEN
    IF bClock_Pulse_10ms THEN
        dintDiscrepancy_Gate_ms := dintDiscrepancy_Gate_ms + 10;
    END_IF;
    IF dintDiscrepancy_Gate_ms >= 50 THEN
        bSafety_Discrepancy_Fault := TRUE;
    END_IF;
ELSE
    dintDiscrepancy_Gate_ms := 0;
END_IF;

(* --- SIF 03: LADLE ROOF HYDRAULIC HOIST MECHANICAL PIN LOCK STATUS --- *)
IF bRoof_Hydraulic_Locked_ChA <> bRoof_Hydraulic_Locked_ChB THEN
    IF bClock_Pulse_10ms THEN
        dintDiscrepancy_RoofLock_ms := dintDiscrepancy_RoofLock_ms + 10;
    END_IF;
    IF dintDiscrepancy_RoofLock_ms >= 50 THEN
        bSafety_Discrepancy_Fault := TRUE;
    END_IF;
ELSE
    dintDiscrepancy_RoofLock_ms := 0;
END_IF;

(* --- SIF 04: MAST HYDRAULIC ACCUMULATOR WORKING PRESSURE INTERLOCK --- *)
IF bHydraulic_Pressure_Safe_ChA <> bHydraulic_Pressure_Safe_ChB THEN
    IF bClock_Pulse_10ms THEN
        dintDiscrepancy_HydrPress_ms := dintDiscrepancy_HydrPress_ms + 10;
    END_IF;
    IF dintDiscrepancy_HydrPress_ms >= 50 THEN
        bSafety_Discrepancy_Fault := TRUE;
    END_IF;
ELSE
    dintDiscrepancy_HydrPress_ms := 0;
END_IF;

bSafety_ChannelA_Healthy := bSafety_EStop_ChA AND bSafety_Gate_Interlock_ChA AND bRoof_Hydraulic_Locked_ChA AND bHydraulic_Pressure_Safe_ChA;
bSafety_ChannelB_Healthy := bSafety_EStop_ChB AND bSafety_Gate_Interlock_ChB AND bRoof_Hydraulic_Locked_ChB AND bHydraulic_Pressure_Safe_ChB;

(* --- SIF 05 & 06: EQUIPMENT INTEGRITY & WATER-STEEL EXPLOSION TRIPS --- *)
bTempCondition := bTransformer_Oil_Level_Trip OR bTransformer_Pressure_Relief OR bRoof_Water_Leak_Hazard OR bAlarm_Summary_Critical;

(* Master Safety Trip Integration *)
IF (NOT bSafety_ChannelA_Healthy) OR (NOT bSafety_ChannelB_Healthy) OR bSafety_Discrepancy_Fault OR bTempCondition THEN
    bSafety_Master_Tripped := TRUE;
    bSafety_Fast_Trip_Latched := TRUE;
    bRoof_AntiDrop_Valve_Energized := FALSE; (* Drop mechanical locking pawls to lock mast *)
    rMast1_Servo_Valve_mA := 0.0;
    rMast2_Servo_Valve_mA := 0.0;
    rMast3_Servo_Valve_mA := 0.0;
ELSE
    IF bReset_Master THEN
        bSafety_Master_Tripped := FALSE;
        bSafety_Fast_Trip_Latched := FALSE;
    END_IF;
    bRoof_AntiDrop_Valve_Energized := TRUE;
END_IF;

(* 32-Bit Safety Status Word Packing *)
dwSafety_Status_Word := 0;
IF bSafety_EStop_ChA THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000001; END_IF;
IF bSafety_EStop_ChB THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000002; END_IF;
IF bSafety_Gate_Interlock_ChA THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000004; END_IF;
IF bSafety_Gate_Interlock_ChB THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000008; END_IF;
IF bRoof_Hydraulic_Locked_ChA THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000010; END_IF;
IF bRoof_Hydraulic_Locked_ChB THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000020; END_IF;
IF bHydraulic_Pressure_Safe_ChA THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000040; END_IF;
IF bHydraulic_Pressure_Safe_ChB THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000080; END_IF;
IF bTransformer_Oil_Level_Trip THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000100; END_IF;
IF bTransformer_Pressure_Relief THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000200; END_IF;
IF bRoof_Water_Leak_Hazard THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000400; END_IF;
IF bSafety_Discrepancy_Fault THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00000800; END_IF;
IF bSafety_Master_Tripped THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00001000; END_IF;
IF bRoof_AntiDrop_Valve_Energized THEN dwSafety_Status_Word := dwSafety_Status_Word OR 16#00002000; END_IF;

(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY, EVENT FIFO & 50-HEAT STATISTICAL PROCESS CONTROL (SPC)         *)
(* Standards: AIAG SPC-3 Statistical Process Control, OPC Unified Architecture Part 8 Data Access       *)
(* Computes Rolling Mean, Sample Variance, Newton-Raphson StdDev, Cp, and Cpk for 3 Critical Metrics    *)
(* ==================================================================================================== *)

(* ==================== 32-BIT INDUSTRIAL TELEMETRY BIT-PACKING ==================== *)
dwTelemetry_Status_01 := 0;
IF bTransformer_VCB_Closed THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000001; END_IF;
IF bTransformer_Tap_Raise THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000002; END_IF;
IF bTransformer_Tap_Lower THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000004; END_IF;
IF nHealth_Current_PhaseA = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000010; END_IF;
IF nHealth_Current_PhaseB = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000020; END_IF;
IF nHealth_Current_PhaseC = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000040; END_IF;
IF nHealth_Voltage_PhaseA = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000080; END_IF;
IF nHealth_Voltage_PhaseB = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000100; END_IF;
IF nHealth_Voltage_PhaseC = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000200; END_IF;
IF nHealth_Mast1_Pos = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000400; END_IF;
IF nHealth_Mast2_Pos = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000800; END_IF;
IF nHealth_Mast3_Pos = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00001000; END_IF;

dwTelemetry_Status_02 := 0;
IF rDynamic_Basicity_B2 >= 2.8 THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000001; END_IF;
IF rSlag_Arc_Shielding_Ratio >= 0.85 THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000002; END_IF;
IF bDesulfurization_Active THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000004; END_IF;
IF bSoftRinse_Active THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000008; END_IF;
IF bElectrode_BoreIn_Active THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000010; END_IF;
IF nHealth_Plug1_Press = 3 THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000020; END_IF;
IF nHealth_Plug2_Press = 3 THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000040; END_IF;
IF bPlug1_Clogged_Alarm THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000080; END_IF;
IF bPlug2_Clogged_Alarm THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000100; END_IF;

dwTelemetry_Status_03 := 0;
IF bRoof_Heat_Flux_Alert THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000001; END_IF;
IF bRoof_Water_Leak_Hazard THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000002; END_IF;
IF bRoof_AntiDrop_Valve_Energized THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000004; END_IF;
IF rHydraulic_Supply_Press_bar >= 180.0 THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000008; END_IF;
IF rHydraulic_Oil_Temp_degC <= 50.0 THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000010; END_IF;

dwTelemetry_Status_04 := 0;
IF bPackML_Status_Executing THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000001; END_IF;
IF bPackML_Status_Holding THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000002; END_IF;
IF bPackML_Status_Faulted THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000004; END_IF;
IF bSafety_Master_Tripped THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000008; END_IF;
IF bSPC_Buffer_Full THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000010; END_IF;

(* ==================== CIRCULAR FIFO EVENT RING BUFFER ==================== *)
IF (nPackML_NextState <> nPackML_State) OR bSafety_Master_Tripped OR bAlarm_Summary_Critical THEN
    CASE nEvent_FIFO_Head OF
        1:
            dint_FIFO_Time_01 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_01 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_01 := r_State_x_est_4;
            r_FIFO_Val2_01 := rTotal_Active_Power_MW;
        2:
            dint_FIFO_Time_02 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_02 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_02 := r_State_x_est_4;
            r_FIFO_Val2_02 := rTotal_Active_Power_MW;
        3:
            dint_FIFO_Time_03 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_03 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_03 := r_State_x_est_4;
            r_FIFO_Val2_03 := rTotal_Active_Power_MW;
        4:
            dint_FIFO_Time_04 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_04 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_04 := r_State_x_est_4;
            r_FIFO_Val2_04 := rTotal_Active_Power_MW;
        5:
            dint_FIFO_Time_05 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_05 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_05 := r_State_x_est_4;
            r_FIFO_Val2_05 := rTotal_Active_Power_MW;
        6:
            dint_FIFO_Time_06 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_06 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_06 := r_State_x_est_4;
            r_FIFO_Val2_06 := rTotal_Active_Power_MW;
        7:
            dint_FIFO_Time_07 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_07 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_07 := r_State_x_est_4;
            r_FIFO_Val2_07 := rTotal_Active_Power_MW;
        8:
            dint_FIFO_Time_08 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_08 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_08 := r_State_x_est_4;
            r_FIFO_Val2_08 := rTotal_Active_Power_MW;
        9:
            dint_FIFO_Time_09 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_09 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_09 := r_State_x_est_4;
            r_FIFO_Val2_09 := rTotal_Active_Power_MW;
        10:
            dint_FIFO_Time_10 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_10 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_10 := r_State_x_est_4;
            r_FIFO_Val2_10 := rTotal_Active_Power_MW;
        11:
            dint_FIFO_Time_11 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_11 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_11 := r_State_x_est_4;
            r_FIFO_Val2_11 := rTotal_Active_Power_MW;
        12:
            dint_FIFO_Time_12 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_12 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_12 := r_State_x_est_4;
            r_FIFO_Val2_12 := rTotal_Active_Power_MW;
        13:
            dint_FIFO_Time_13 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_13 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_13 := r_State_x_est_4;
            r_FIFO_Val2_13 := rTotal_Active_Power_MW;
        14:
            dint_FIFO_Time_14 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_14 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_14 := r_State_x_est_4;
            r_FIFO_Val2_14 := rTotal_Active_Power_MW;
        15:
            dint_FIFO_Time_15 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_15 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_15 := r_State_x_est_4;
            r_FIFO_Val2_15 := rTotal_Active_Power_MW;
        16:
            dint_FIFO_Time_16 := dintPackML_State_Timer_ms;
            dw_FIFO_Code_16 := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);
            r_FIFO_Val1_16 := r_State_x_est_4;
            r_FIFO_Val2_16 := rTotal_Active_Power_MW;
    END_CASE;
    nEvent_FIFO_Head := nEvent_FIFO_Head + 1;
    IF nEvent_FIFO_Head > 16 THEN nEvent_FIFO_Head := 1; END_IF;
    IF nEvent_FIFO_Count < 16 THEN nEvent_FIFO_Count := nEvent_FIFO_Count + 1; END_IF;
END_IF;

(* ==================== 50-HEAT STATISTICAL PROCESS CONTROL (SPC) ENGINE ==================== *)
(* Triggered on heat completion (PackML state 16 COMPLETING) *)
IF (nPackML_State = 16) AND (dintPackML_State_Timer_ms = 10) THEN
    CASE nSPC_Heat_Index OF
        1:
            r_SPC_Hist_Impedance_01 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_01 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_01 := r_State_x_est_6;
        2:
            r_SPC_Hist_Impedance_02 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_02 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_02 := r_State_x_est_6;
        3:
            r_SPC_Hist_Impedance_03 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_03 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_03 := r_State_x_est_6;
        4:
            r_SPC_Hist_Impedance_04 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_04 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_04 := r_State_x_est_6;
        5:
            r_SPC_Hist_Impedance_05 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_05 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_05 := r_State_x_est_6;
        6:
            r_SPC_Hist_Impedance_06 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_06 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_06 := r_State_x_est_6;
        7:
            r_SPC_Hist_Impedance_07 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_07 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_07 := r_State_x_est_6;
        8:
            r_SPC_Hist_Impedance_08 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_08 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_08 := r_State_x_est_6;
        9:
            r_SPC_Hist_Impedance_09 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_09 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_09 := r_State_x_est_6;
        10:
            r_SPC_Hist_Impedance_10 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_10 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_10 := r_State_x_est_6;
        11:
            r_SPC_Hist_Impedance_11 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_11 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_11 := r_State_x_est_6;
        12:
            r_SPC_Hist_Impedance_12 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_12 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_12 := r_State_x_est_6;
        13:
            r_SPC_Hist_Impedance_13 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_13 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_13 := r_State_x_est_6;
        14:
            r_SPC_Hist_Impedance_14 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_14 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_14 := r_State_x_est_6;
        15:
            r_SPC_Hist_Impedance_15 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_15 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_15 := r_State_x_est_6;
        16:
            r_SPC_Hist_Impedance_16 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_16 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_16 := r_State_x_est_6;
        17:
            r_SPC_Hist_Impedance_17 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_17 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_17 := r_State_x_est_6;
        18:
            r_SPC_Hist_Impedance_18 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_18 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_18 := r_State_x_est_6;
        19:
            r_SPC_Hist_Impedance_19 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_19 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_19 := r_State_x_est_6;
        20:
            r_SPC_Hist_Impedance_20 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_20 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_20 := r_State_x_est_6;
        21:
            r_SPC_Hist_Impedance_21 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_21 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_21 := r_State_x_est_6;
        22:
            r_SPC_Hist_Impedance_22 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_22 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_22 := r_State_x_est_6;
        23:
            r_SPC_Hist_Impedance_23 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_23 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_23 := r_State_x_est_6;
        24:
            r_SPC_Hist_Impedance_24 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_24 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_24 := r_State_x_est_6;
        25:
            r_SPC_Hist_Impedance_25 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_25 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_25 := r_State_x_est_6;
        26:
            r_SPC_Hist_Impedance_26 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_26 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_26 := r_State_x_est_6;
        27:
            r_SPC_Hist_Impedance_27 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_27 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_27 := r_State_x_est_6;
        28:
            r_SPC_Hist_Impedance_28 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_28 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_28 := r_State_x_est_6;
        29:
            r_SPC_Hist_Impedance_29 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_29 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_29 := r_State_x_est_6;
        30:
            r_SPC_Hist_Impedance_30 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_30 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_30 := r_State_x_est_6;
        31:
            r_SPC_Hist_Impedance_31 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_31 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_31 := r_State_x_est_6;
        32:
            r_SPC_Hist_Impedance_32 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_32 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_32 := r_State_x_est_6;
        33:
            r_SPC_Hist_Impedance_33 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_33 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_33 := r_State_x_est_6;
        34:
            r_SPC_Hist_Impedance_34 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_34 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_34 := r_State_x_est_6;
        35:
            r_SPC_Hist_Impedance_35 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_35 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_35 := r_State_x_est_6;
        36:
            r_SPC_Hist_Impedance_36 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_36 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_36 := r_State_x_est_6;
        37:
            r_SPC_Hist_Impedance_37 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_37 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_37 := r_State_x_est_6;
        38:
            r_SPC_Hist_Impedance_38 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_38 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_38 := r_State_x_est_6;
        39:
            r_SPC_Hist_Impedance_39 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_39 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_39 := r_State_x_est_6;
        40:
            r_SPC_Hist_Impedance_40 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_40 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_40 := r_State_x_est_6;
        41:
            r_SPC_Hist_Impedance_41 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_41 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_41 := r_State_x_est_6;
        42:
            r_SPC_Hist_Impedance_42 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_42 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_42 := r_State_x_est_6;
        43:
            r_SPC_Hist_Impedance_43 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_43 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_43 := r_State_x_est_6;
        44:
            r_SPC_Hist_Impedance_44 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_44 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_44 := r_State_x_est_6;
        45:
            r_SPC_Hist_Impedance_45 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_45 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_45 := r_State_x_est_6;
        46:
            r_SPC_Hist_Impedance_46 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_46 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_46 := r_State_x_est_6;
        47:
            r_SPC_Hist_Impedance_47 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_47 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_47 := r_State_x_est_6;
        48:
            r_SPC_Hist_Impedance_48 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_48 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_48 := r_State_x_est_6;
        49:
            r_SPC_Hist_Impedance_49 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_49 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_49 := r_State_x_est_6;
        50:
            r_SPC_Hist_Impedance_50 := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);
            r_SPC_Hist_Temp_50 := (r_State_x_est_4 - rTarget_Steel_Temp_degC);
            r_SPC_Hist_Sulfur_50 := r_State_x_est_6;
    END_CASE;
    nSPC_Heat_Index := nSPC_Heat_Index + 1;
    IF nSPC_Heat_Index > 50 THEN
        nSPC_Heat_Index := 1;
        bSPC_Buffer_Full := TRUE;
    END_IF;
    nSPC_Heat_Count_Total := nSPC_Heat_Count_Total + 1;
END_IF;

(* --- SPC METRIC 1: ARC IMPEDANCE REGULATION ACCURACY --- *)
rSPC_Sum_Impedance := 0.0;
rSPC_SumSq_Impedance := 0.0;
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_01;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_01 * r_SPC_Hist_Impedance_01);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_02;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_02 * r_SPC_Hist_Impedance_02);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_03;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_03 * r_SPC_Hist_Impedance_03);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_04;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_04 * r_SPC_Hist_Impedance_04);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_05;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_05 * r_SPC_Hist_Impedance_05);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_06;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_06 * r_SPC_Hist_Impedance_06);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_07;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_07 * r_SPC_Hist_Impedance_07);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_08;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_08 * r_SPC_Hist_Impedance_08);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_09;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_09 * r_SPC_Hist_Impedance_09);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_10;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_10 * r_SPC_Hist_Impedance_10);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_11;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_11 * r_SPC_Hist_Impedance_11);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_12;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_12 * r_SPC_Hist_Impedance_12);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_13;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_13 * r_SPC_Hist_Impedance_13);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_14;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_14 * r_SPC_Hist_Impedance_14);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_15;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_15 * r_SPC_Hist_Impedance_15);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_16;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_16 * r_SPC_Hist_Impedance_16);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_17;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_17 * r_SPC_Hist_Impedance_17);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_18;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_18 * r_SPC_Hist_Impedance_18);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_19;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_19 * r_SPC_Hist_Impedance_19);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_20;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_20 * r_SPC_Hist_Impedance_20);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_21;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_21 * r_SPC_Hist_Impedance_21);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_22;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_22 * r_SPC_Hist_Impedance_22);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_23;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_23 * r_SPC_Hist_Impedance_23);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_24;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_24 * r_SPC_Hist_Impedance_24);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_25;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_25 * r_SPC_Hist_Impedance_25);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_26;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_26 * r_SPC_Hist_Impedance_26);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_27;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_27 * r_SPC_Hist_Impedance_27);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_28;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_28 * r_SPC_Hist_Impedance_28);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_29;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_29 * r_SPC_Hist_Impedance_29);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_30;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_30 * r_SPC_Hist_Impedance_30);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_31;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_31 * r_SPC_Hist_Impedance_31);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_32;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_32 * r_SPC_Hist_Impedance_32);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_33;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_33 * r_SPC_Hist_Impedance_33);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_34;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_34 * r_SPC_Hist_Impedance_34);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_35;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_35 * r_SPC_Hist_Impedance_35);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_36;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_36 * r_SPC_Hist_Impedance_36);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_37;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_37 * r_SPC_Hist_Impedance_37);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_38;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_38 * r_SPC_Hist_Impedance_38);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_39;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_39 * r_SPC_Hist_Impedance_39);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_40;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_40 * r_SPC_Hist_Impedance_40);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_41;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_41 * r_SPC_Hist_Impedance_41);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_42;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_42 * r_SPC_Hist_Impedance_42);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_43;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_43 * r_SPC_Hist_Impedance_43);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_44;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_44 * r_SPC_Hist_Impedance_44);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_45;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_45 * r_SPC_Hist_Impedance_45);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_46;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_46 * r_SPC_Hist_Impedance_46);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_47;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_47 * r_SPC_Hist_Impedance_47);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_48;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_48 * r_SPC_Hist_Impedance_48);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_49;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_49 * r_SPC_Hist_Impedance_49);
rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_50;
rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_50 * r_SPC_Hist_Impedance_50);
rSPC_Mean_Impedance := rSPC_Sum_Impedance / 50.0;
rTempCalc1 := (rSPC_SumSq_Impedance - ((rSPC_Sum_Impedance * rSPC_Sum_Impedance) / 50.0)) / 49.0; (* Sample Variance *)
IF rTempCalc1 > 0.00001 THEN
    rSqrtGuess := 0.15;
    FOR iSqrtIter := 1 TO 6 DO
        rSqrtGuess := 0.5 * (rSqrtGuess + (rTempCalc1 / rSqrtGuess));
    END_FOR;
    rSPC_StdDev_Impedance := rSqrtGuess;
ELSE
    rSPC_StdDev_Impedance := 0.01;
END_IF;
IF rSPC_StdDev_Impedance > 0.001 THEN
    rSPC_Impedance_Cp := (rSPC_USL_Impedance - rSPC_LSL_Impedance) / (6.0 * rSPC_StdDev_Impedance);
    rTempCalc2 := (rSPC_USL_Impedance - rSPC_Mean_Impedance) / (3.0 * rSPC_StdDev_Impedance);
    rTempCalc3 := (rSPC_Mean_Impedance - rSPC_LSL_Impedance) / (3.0 * rSPC_StdDev_Impedance);
    IF rTempCalc2 < rTempCalc3 THEN rSPC_Impedance_Cpk := rTempCalc2; ELSE rSPC_Impedance_Cpk := rTempCalc3; END_IF;
ELSE
    rSPC_Impedance_Cp := 2.0; rSPC_Impedance_Cpk := 2.0;
END_IF;

(* --- SPC METRIC 2: BATH TAPPING TEMPERATURE ACCURACY --- *)
rSPC_Sum_Temp := 0.0;
rSPC_SumSq_Temp := 0.0;
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_01;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_01 * r_SPC_Hist_Temp_01);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_02;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_02 * r_SPC_Hist_Temp_02);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_03;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_03 * r_SPC_Hist_Temp_03);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_04;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_04 * r_SPC_Hist_Temp_04);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_05;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_05 * r_SPC_Hist_Temp_05);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_06;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_06 * r_SPC_Hist_Temp_06);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_07;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_07 * r_SPC_Hist_Temp_07);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_08;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_08 * r_SPC_Hist_Temp_08);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_09;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_09 * r_SPC_Hist_Temp_09);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_10;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_10 * r_SPC_Hist_Temp_10);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_11;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_11 * r_SPC_Hist_Temp_11);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_12;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_12 * r_SPC_Hist_Temp_12);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_13;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_13 * r_SPC_Hist_Temp_13);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_14;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_14 * r_SPC_Hist_Temp_14);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_15;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_15 * r_SPC_Hist_Temp_15);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_16;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_16 * r_SPC_Hist_Temp_16);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_17;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_17 * r_SPC_Hist_Temp_17);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_18;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_18 * r_SPC_Hist_Temp_18);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_19;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_19 * r_SPC_Hist_Temp_19);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_20;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_20 * r_SPC_Hist_Temp_20);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_21;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_21 * r_SPC_Hist_Temp_21);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_22;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_22 * r_SPC_Hist_Temp_22);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_23;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_23 * r_SPC_Hist_Temp_23);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_24;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_24 * r_SPC_Hist_Temp_24);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_25;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_25 * r_SPC_Hist_Temp_25);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_26;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_26 * r_SPC_Hist_Temp_26);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_27;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_27 * r_SPC_Hist_Temp_27);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_28;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_28 * r_SPC_Hist_Temp_28);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_29;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_29 * r_SPC_Hist_Temp_29);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_30;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_30 * r_SPC_Hist_Temp_30);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_31;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_31 * r_SPC_Hist_Temp_31);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_32;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_32 * r_SPC_Hist_Temp_32);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_33;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_33 * r_SPC_Hist_Temp_33);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_34;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_34 * r_SPC_Hist_Temp_34);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_35;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_35 * r_SPC_Hist_Temp_35);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_36;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_36 * r_SPC_Hist_Temp_36);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_37;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_37 * r_SPC_Hist_Temp_37);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_38;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_38 * r_SPC_Hist_Temp_38);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_39;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_39 * r_SPC_Hist_Temp_39);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_40;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_40 * r_SPC_Hist_Temp_40);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_41;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_41 * r_SPC_Hist_Temp_41);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_42;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_42 * r_SPC_Hist_Temp_42);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_43;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_43 * r_SPC_Hist_Temp_43);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_44;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_44 * r_SPC_Hist_Temp_44);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_45;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_45 * r_SPC_Hist_Temp_45);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_46;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_46 * r_SPC_Hist_Temp_46);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_47;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_47 * r_SPC_Hist_Temp_47);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_48;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_48 * r_SPC_Hist_Temp_48);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_49;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_49 * r_SPC_Hist_Temp_49);
rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_50;
rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_50 * r_SPC_Hist_Temp_50);
rSPC_Mean_Temp := rSPC_Sum_Temp / 50.0;
rTempCalc1 := (rSPC_SumSq_Temp - ((rSPC_Sum_Temp * rSPC_Sum_Temp) / 50.0)) / 49.0;
IF rTempCalc1 > 0.00001 THEN
    rSqrtGuess := 2.5;
    FOR iSqrtIter := 1 TO 6 DO
        rSqrtGuess := 0.5 * (rSqrtGuess + (rTempCalc1 / rSqrtGuess));
    END_FOR;
    rSPC_StdDev_Temp := rSqrtGuess;
ELSE
    rSPC_StdDev_Temp := 0.5;
END_IF;
IF rSPC_StdDev_Temp > 0.01 THEN
    rSPC_Temp_Cp := (rSPC_USL_Temp - rSPC_LSL_Temp) / (6.0 * rSPC_StdDev_Temp);
    rTempCalc2 := (rSPC_USL_Temp - rSPC_Mean_Temp) / (3.0 * rSPC_StdDev_Temp);
    rTempCalc3 := (rSPC_Mean_Temp - rSPC_LSL_Temp) / (3.0 * rSPC_StdDev_Temp);
    IF rTempCalc2 < rTempCalc3 THEN rSPC_Temp_Cpk := rTempCalc2; ELSE rSPC_Temp_Cpk := rTempCalc3; END_IF;
ELSE
    rSPC_Temp_Cp := 2.0; rSPC_Temp_Cpk := 2.0;
END_IF;

(* --- SPC METRIC 3: FINAL BATH DESULFURIZATION ACCURACY --- *)
rSPC_Sum_Sulfur := 0.0;
rSPC_SumSq_Sulfur := 0.0;
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_01;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_01 * r_SPC_Hist_Sulfur_01);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_02;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_02 * r_SPC_Hist_Sulfur_02);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_03;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_03 * r_SPC_Hist_Sulfur_03);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_04;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_04 * r_SPC_Hist_Sulfur_04);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_05;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_05 * r_SPC_Hist_Sulfur_05);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_06;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_06 * r_SPC_Hist_Sulfur_06);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_07;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_07 * r_SPC_Hist_Sulfur_07);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_08;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_08 * r_SPC_Hist_Sulfur_08);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_09;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_09 * r_SPC_Hist_Sulfur_09);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_10;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_10 * r_SPC_Hist_Sulfur_10);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_11;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_11 * r_SPC_Hist_Sulfur_11);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_12;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_12 * r_SPC_Hist_Sulfur_12);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_13;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_13 * r_SPC_Hist_Sulfur_13);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_14;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_14 * r_SPC_Hist_Sulfur_14);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_15;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_15 * r_SPC_Hist_Sulfur_15);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_16;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_16 * r_SPC_Hist_Sulfur_16);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_17;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_17 * r_SPC_Hist_Sulfur_17);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_18;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_18 * r_SPC_Hist_Sulfur_18);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_19;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_19 * r_SPC_Hist_Sulfur_19);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_20;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_20 * r_SPC_Hist_Sulfur_20);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_21;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_21 * r_SPC_Hist_Sulfur_21);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_22;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_22 * r_SPC_Hist_Sulfur_22);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_23;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_23 * r_SPC_Hist_Sulfur_23);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_24;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_24 * r_SPC_Hist_Sulfur_24);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_25;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_25 * r_SPC_Hist_Sulfur_25);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_26;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_26 * r_SPC_Hist_Sulfur_26);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_27;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_27 * r_SPC_Hist_Sulfur_27);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_28;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_28 * r_SPC_Hist_Sulfur_28);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_29;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_29 * r_SPC_Hist_Sulfur_29);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_30;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_30 * r_SPC_Hist_Sulfur_30);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_31;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_31 * r_SPC_Hist_Sulfur_31);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_32;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_32 * r_SPC_Hist_Sulfur_32);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_33;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_33 * r_SPC_Hist_Sulfur_33);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_34;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_34 * r_SPC_Hist_Sulfur_34);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_35;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_35 * r_SPC_Hist_Sulfur_35);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_36;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_36 * r_SPC_Hist_Sulfur_36);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_37;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_37 * r_SPC_Hist_Sulfur_37);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_38;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_38 * r_SPC_Hist_Sulfur_38);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_39;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_39 * r_SPC_Hist_Sulfur_39);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_40;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_40 * r_SPC_Hist_Sulfur_40);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_41;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_41 * r_SPC_Hist_Sulfur_41);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_42;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_42 * r_SPC_Hist_Sulfur_42);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_43;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_43 * r_SPC_Hist_Sulfur_43);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_44;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_44 * r_SPC_Hist_Sulfur_44);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_45;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_45 * r_SPC_Hist_Sulfur_45);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_46;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_46 * r_SPC_Hist_Sulfur_46);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_47;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_47 * r_SPC_Hist_Sulfur_47);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_48;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_48 * r_SPC_Hist_Sulfur_48);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_49;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_49 * r_SPC_Hist_Sulfur_49);
rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_50;
rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_50 * r_SPC_Hist_Sulfur_50);
rSPC_Mean_Sulfur := rSPC_Sum_Sulfur / 50.0;
rTempCalc1 := (rSPC_SumSq_Sulfur - ((rSPC_Sum_Sulfur * rSPC_Sum_Sulfur) / 50.0)) / 49.0;
IF rTempCalc1 > 0.00000001 THEN
    rSqrtGuess := 0.002;
    FOR iSqrtIter := 1 TO 6 DO
        rSqrtGuess := 0.5 * (rSqrtGuess + (rTempCalc1 / rSqrtGuess));
    END_FOR;
    rSPC_StdDev_Sulfur := rSqrtGuess;
ELSE
    rSPC_StdDev_Sulfur := 0.0002;
END_IF;
IF rSPC_StdDev_Sulfur > 0.00001 THEN
    rSPC_Sulfur_Cp := (rSPC_USL_Sulfur - rSPC_LSL_Sulfur) / (6.0 * rSPC_StdDev_Sulfur);
    rTempCalc2 := (rSPC_USL_Sulfur - rSPC_Mean_Sulfur) / (3.0 * rSPC_StdDev_Sulfur);
    rTempCalc3 := (rSPC_Mean_Sulfur - rSPC_LSL_Sulfur) / (3.0 * rSPC_StdDev_Sulfur);
    IF rTempCalc2 < rTempCalc3 THEN rSPC_Sulfur_Cpk := rTempCalc2; ELSE rSPC_Sulfur_Cpk := rTempCalc3; END_IF;
ELSE
    rSPC_Sulfur_Cp := 2.0; rSPC_Sulfur_Cpk := 2.0;
END_IF;

END_FUNCTION_BLOCK
