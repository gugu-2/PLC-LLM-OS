FUNCTION_BLOCK FB_Plastics_BlownFilm_DualLipAirRingGauge
(*
====================================================================================================
 LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — IEC 61131-3 SYNTHETIC DATASET
 CLASSIFICATION: PLASTICS & POLYMER PROCESSING — HIGH-BARRIER 9-LAYER BLOWN FILM EXTRUSION
 TARGET ASSET: 9-LAYER BARRIER BLOWN FILM LINE WITH 360-SECTOR DUAL-LIP AIR RING THERMAL GAUGE,
               ULTRASONIC FROST-LINE TRACKING, INTERNAL BUBBLE COOLING (IBC) AERODYNAMIC BALANCE,
               CONTINUOUS ROTATING CAPACITIVE PROFILER, AND OSCILLATING HAUL-OFF RANDOMIZER.
 RATED THROUGHPUT: 1,200 kg/h | WEB WIDTH: 2,600 mm | FILM THICKNESS: 20.0 .. 250.0 [um] (< +/-1.5%)
====================================================================================================
*)

VAR_INPUT
    (* --- System Execution & Supervisory Controls --- *)
    bExecute                        : BOOL := FALSE;               (* Master system execution enable trigger [-] *)
    bReset                          : BOOL := FALSE;               (* Master alarm and trip manual reset [-] *)
    bAutoMode                       : BOOL := FALSE;               (* Automatic production loop mode selector [-] *)
    bManualMode                     : BOOL := FALSE;               (* Manual engineering test mode selector [-] *)
    bEmergencyStopOk                : BOOL := TRUE;                (* Dual-channel hardware E-Stop circuit healthy [-] *)
    bSafetyGatesClosed              : BOOL := TRUE;                (* Enclosure safety interlock gates closed [status] *)
    tTaskCycleTime                  : TIME := T#10MS;              (* PLC synchronous execution task periodic interval [ms] *)
    rTaskCycleSec                   : REAL := 0.010;               (* Task periodic scan time converted to seconds [s] *)

    (* --- Recipe & Operational Target Setpoints --- *)
    rNominalFilmThickness_SP        : REAL := 50.0;                (* Nominal target film average thickness setpoint [um] *)
    rThicknessTolerance_SP          : REAL := 0.75;                (* Permissible film thickness deviation tolerance (+/-) [um] *)
    rBubbleDiameter_SP              : REAL := 1200.0;              (* Target blown film bubble nominal diameter setpoint [mm] *)
    rFrostLineHeight_SP             : REAL := 650.0;               (* Target crystallization frost-line axial height setpoint [mm] *)
    rHaulOffSpeed_SP                : REAL := 75.0;                (* Primary haul-off nip roller web linear speed setpoint [m/min] *)
    rWebTension_SP                  : REAL := 320.0;               (* Collapsing frame web dynamic tension setpoint [N] *)
    rTotalThroughput_SP             : REAL := 1200.0;              (* Combined 9-extruder total polymer mass flow setpoint [kg/h] *)
    rBlowUpRatio_SP                 : REAL := 2.85;                (* Blown film bubble blow-up ratio (BUR = D_bubble / D_die) [-] *)
    rDrawDownRatio_SP               : REAL := 18.5;                (* Melt draw-down ratio (DDR = V_hauloff / V_die_exit) [-] *)
    rAirRingSupplyTemp_SP           : REAL := 14.5;                (* Dual-lip chilled air supply plenum temperature setpoint [deg C] *)
    rAirRingUpperLipAirFlow_SP      : REAL := 4200.0;              (* Segmented upper lip variable volumetric airflow setpoint [m3/h] *)
    rAirRingLowerLipAirFlow_SP      : REAL := 2800.0;              (* Stabilizing lower lip base volumetric airflow setpoint [m3/h] *)
    rIBC_SupplyAirFlow_SP           : REAL := 3600.0;              (* Internal bubble cooling (IBC) supply blower airflow setpoint [m3/h] *)
    rIBC_ExhaustAirFlow_SP          : REAL := 3600.0;              (* Internal bubble cooling (IBC) exhaust vacuum airflow setpoint [m3/h] *)
    rIBC_ChamberPressure_SP         : REAL := 85.0;                (* Internal bubble differential aerodynamic static pressure [Pa] *)

    (* --- 9-Extruder Recipe Layer Weight Distribution Ratios --- *)
    rLayerRatioA_SP_Pct             : REAL := 15.0;                (* Layer A (Outer Skin mLLDPE) target ratio [%] *)
    rLayerRatioB_SP_Pct             : REAL := 8.0;                 (* Layer B (Outer Tie Resin) target ratio [%] *)
    rLayerRatioC_SP_Pct             : REAL := 12.0;                (* Layer C (Outer Barrier Polyamide-6) target ratio [%] *)
    rLayerRatioD_SP_Pct             : REAL := 10.0;                (* Layer D (Core Barrier EVOH 38-mol%) target ratio [%] *)
    rLayerRatioE_SP_Pct             : REAL := 12.0;                (* Layer E (Inner Barrier Polyamide-6) target ratio [%] *)
    rLayerRatioF_SP_Pct             : REAL := 8.0;                 (* Layer F (Inner Tie Resin) target ratio [%] *)
    rLayerRatioG_SP_Pct             : REAL := 15.0;                (* Layer G (Core Blend mLLDPE/LDPE) target ratio [%] *)
    rLayerRatioH_SP_Pct             : REAL := 10.0;                (* Layer H (Sub-Skin Blend LDPE) target ratio [%] *)
    rLayerRatioI_SP_Pct             : REAL := 10.0;                (* Layer I (Inner Sealant mLLDPE) target ratio [%] *)

    (* --- 9-Extruder Actual Mass Flow Feedbacks (Loss-in-Weight Gravimetric) --- *)
    rExtruderA_Flow_kg_h            : REAL := 180.0;               (* Extruder A gravimetric actual throughput [kg/h] *)
    rExtruderB_Flow_kg_h            : REAL := 96.0;                (* Extruder B gravimetric actual throughput [kg/h] *)
    rExtruderC_Flow_kg_h            : REAL := 144.0;               (* Extruder C gravimetric actual throughput [kg/h] *)
    rExtruderD_Flow_kg_h            : REAL := 120.0;               (* Extruder D gravimetric actual throughput [kg/h] *)
    rExtruderE_Flow_kg_h            : REAL := 144.0;               (* Extruder E gravimetric actual throughput [kg/h] *)
    rExtruderF_Flow_kg_h            : REAL := 96.0;                (* Extruder F gravimetric actual throughput [kg/h] *)
    rExtruderG_Flow_kg_h            : REAL := 180.0;               (* Extruder G gravimetric actual throughput [kg/h] *)
    rExtruderH_Flow_kg_h            : REAL := 120.0;               (* Extruder H gravimetric actual throughput [kg/h] *)
    rExtruderI_Flow_kg_h            : REAL := 120.0;               (* Extruder I gravimetric actual throughput [kg/h] *)

    (* --- 9-Extruder Melt Pressures and Temperatures --- *)
    rMeltPressure_ExtA              : REAL := 275.0;               (* Extruder A discharge melt pressure [bar] *)
    rMeltPressure_ExtB              : REAL := 260.0;               (* Extruder B discharge melt pressure [bar] *)
    rMeltPressure_ExtC              : REAL := 295.0;               (* Extruder C discharge melt pressure [bar] *)
    rMeltPressure_ExtD              : REAL := 285.0;               (* Extruder D discharge melt pressure [bar] *)
    rMeltPressure_ExtE              : REAL := 290.0;               (* Extruder E discharge melt pressure [bar] *)
    rMeltPressure_ExtF              : REAL := 255.0;               (* Extruder F discharge melt pressure [bar] *)
    rMeltPressure_ExtG              : REAL := 270.0;               (* Extruder G discharge melt pressure [bar] *)
    rMeltPressure_ExtH              : REAL := 250.0;               (* Extruder H discharge melt pressure [bar] *)
    rMeltPressure_ExtI              : REAL := 265.0;               (* Extruder I discharge melt pressure [bar] *)
    rMeltTemp_ExtA                  : REAL := 215.0;               (* Extruder A melt actual temperature [deg C] *)
    rMeltTemp_ExtB                  : REAL := 210.0;               (* Extruder B melt actual temperature [deg C] *)
    rMeltTemp_ExtC                  : REAL := 240.0;               (* Extruder C melt actual temperature [deg C] *)
    rMeltTemp_ExtD                  : REAL := 225.0;               (* Extruder D melt actual temperature [deg C] *)
    rMeltTemp_ExtE                  : REAL := 240.0;               (* Extruder E melt actual temperature [deg C] *)
    rMeltTemp_ExtF                  : REAL := 210.0;               (* Extruder F melt actual temperature [deg C] *)
    rMeltTemp_ExtG                  : REAL := 218.0;               (* Extruder G melt actual temperature [deg C] *)
    rMeltTemp_ExtH                  : REAL := 205.0;               (* Extruder H melt actual temperature [deg C] *)
    rMeltTemp_ExtI                  : REAL := 212.0;               (* Extruder I melt actual temperature [deg C] *)

    (* --- Triad 1: Capacitive Rotating Thickness Gauge (2oo3 TMR) --- *)
    rThicknessGauge_Raw_ChA         : REAL := 50.0;                (* Capacitive thickness profiler sensor head A raw reading [um] *)
    rThicknessGauge_Raw_ChB         : REAL := 50.0;                (* Capacitive thickness profiler sensor head B raw reading [um] *)
    rThicknessGauge_Raw_ChC         : REAL := 50.0;                (* Capacitive thickness profiler sensor head C raw reading [um] *)
    bThicknessGauge_Valid_ChA       : BOOL := TRUE;                (* Thickness gauge sensor head A electrical health flag [-] *)
    bThicknessGauge_Valid_ChB       : BOOL := TRUE;                (* Thickness gauge sensor head B electrical health flag [-] *)
    bThicknessGauge_Valid_ChC       : BOOL := TRUE;                (* Thickness gauge sensor head C electrical health flag [-] *)
    rGaugeScannerAngle_Deg          : REAL := 0.0;                 (* Rotating profiler track angular position [deg] *)
    rGaugeScannerSpeed_RPM          : REAL := 1.25;                (* Rotating profiler track rotational speed [rpm] *)
    bGaugeScannerHomePulse          : BOOL := FALSE;               (* Gauge rotary reference 0-degree optical marker pulse [-] *)

    (* --- Triad 2: IBC Ultrasonic Bubble Diameter Transducers (2oo3 TMR, 120 deg) --- *)
    rIBC_Diameter_Raw_ChA           : REAL := 1200.0;              (* Ultrasonic transducer 0-deg bubble diameter raw reading [mm] *)
    rIBC_Diameter_Raw_ChB           : REAL := 1200.0;              (* Ultrasonic transducer 120-deg bubble diameter raw reading [mm] *)
    rIBC_Diameter_Raw_ChC           : REAL := 1200.0;              (* Ultrasonic transducer 240-deg bubble diameter raw reading [mm] *)
    bIBC_Transducer_Valid_ChA       : BOOL := TRUE;                (* Ultrasonic transducer ChA signal echo valid flag [-] *)
    bIBC_Transducer_Valid_ChB       : BOOL := TRUE;                (* Ultrasonic transducer ChB signal echo valid flag [-] *)
    bIBC_Transducer_Valid_ChC       : BOOL := TRUE;                (* Ultrasonic transducer ChC signal echo valid flag [-] *)

    (* --- Triad 3: Frost-Line Optical/Infrared Pyrometers (2oo3 TMR) --- *)
    rFLH_Sensor_Raw_ChA             : REAL := 650.0;               (* Infrared axial frost-line height optical pyrometer ChA [mm] *)
    rFLH_Sensor_Raw_ChB             : REAL := 650.0;               (* Infrared axial frost-line height optical pyrometer ChB [mm] *)
    rFLH_Sensor_Raw_ChC             : REAL := 650.0;               (* Infrared axial frost-line height optical pyrometer ChC [mm] *)
    bFLH_Sensor_Valid_ChA           : BOOL := TRUE;                (* Optical FLH pyrometer ChA optical transmission valid [-] *)
    bFLH_Sensor_Valid_ChB           : BOOL := TRUE;                (* Optical FLH pyrometer ChB optical transmission valid [-] *)
    bFLH_Sensor_Valid_ChC           : BOOL := TRUE;                (* Optical FLH pyrometer ChC optical transmission valid [-] *)

    (* --- Triad 4: Circular Die Melt Pressure Transmitters (2oo3 TMR) --- *)
    rDieMeltPressure_Raw_ChA        : REAL := 285.0;               (* Co-extrusion spiral die head melt pressure ChA [bar] *)
    rDieMeltPressure_Raw_ChB        : REAL := 285.0;               (* Co-extrusion spiral die head melt pressure ChB [bar] *)
    rDieMeltPressure_Raw_ChC        : REAL := 285.0;               (* Co-extrusion spiral die head melt pressure ChC [bar] *)
    bDiePressure_Valid_ChA          : BOOL := TRUE;                (* Melt pressure transducer ChA diaphragm integrity [-] *)
    bDiePressure_Valid_ChB          : BOOL := TRUE;                (* Melt pressure transducer ChB diaphragm integrity [-] *)
    bDiePressure_Valid_ChC          : BOOL := TRUE;                (* Melt pressure transducer ChC diaphragm integrity [-] *)

    (* --- Triad 5: Dual-Lip Blower Header Static Pressure (2oo3 TMR) --- *)
    rBlowerHeaderPress_Raw_ChA      : REAL := 4250.0;              (* Air ring plenum static differential pressure ChA [Pa] *)
    rBlowerHeaderPress_Raw_ChB      : REAL := 4250.0;              (* Air ring plenum static differential pressure ChB [Pa] *)
    rBlowerHeaderPress_Raw_ChC      : REAL := 4250.0;              (* Air ring plenum static differential pressure ChC [Pa] *)
    bBlowerPress_Valid_ChA          : BOOL := TRUE;                (* Plenum static pressure ChA sensor loop healthy [-] *)
    bBlowerPress_Valid_ChB          : BOOL := TRUE;                (* Plenum static pressure ChB sensor loop healthy [-] *)
    bBlowerPress_Valid_ChC          : BOOL := TRUE;                (* Plenum static pressure ChB sensor loop healthy [-] *)

    (* --- Extruder Line Auxiliary Measurements --- *)
    rDieMeltTemp_Actual             : REAL := 228.5;               (* Die lip polymer melt discharge bulk temperature [deg C] *)
    rAirRingSupplyTemp_Actual       : REAL := 14.8;                (* Air ring main cooling duct actual air temperature [deg C] *)
    rIBC_SupplyTemp_Actual          : REAL := 12.5;                (* Internal bubble cooling supply chiller actual air temp [deg C] *)
    rIBC_ExhaustTemp_Actual         : REAL := 48.2;                (* Internal bubble cooling exhaust air actual temperature [deg C] *)
    rIBC_InternalPressure_Actual    : REAL := 84.5;                (* Internal bubble net aerodynamic over-pressure [Pa] *)
    rHaulOffActualSpeed             : REAL := 74.9;                (* Primary haul-off driven nip roller actual linear speed [m/min] *)
    rHaulOffActualTension           : REAL := 321.4;               (* Web tension load cell actual feedback signal [N] *)
    rOscillatingAngle_Deg           : REAL := 45.0;                (* Oscillating top haul-off platform angular rotation [deg] *)
    rOscillatingSpeed_RPM           : REAL := 0.20;                (* Oscillating top haul-off rotational speed [rpm] *)
    bOscillatorCwLimit              : BOOL := FALSE;               (* Oscillating haul-off clockwise rotation limit switch [-] *)
    bOscillatorCcwLimit             : BOOL := FALSE;               (* Oscillating haul-off counter-clockwise limit switch [-] *)
    rWinderTensionActual            : REAL := 185.0;               (* Surface contact dual-turret winder web tension [N] *)
    rCoronaPowerActual_kW           : REAL := 18.5;                (* Corona surface film treater actual discharge power [kW] *)
    rCoronaExhaustFlow_m3h          : REAL := 850.0;               (* Corona treater ozone decomposition exhaust airflow [m3/h] *)
END_VAR

VAR_OUTPUT
    (* --- System State & Supervisory Status Words --- *)
    bSystemReady                    : BOOL := FALSE;               (* Automation system ready for automatic operation [status] *)
    bSystemActive                   : BOOL := FALSE;               (* Automation system actively executing profile control [status] *)
    bSystemError                    : BOOL := FALSE;               (* Latched critical fault requiring operator reset [status] *)
    bSafetyTripped                  : BOOL := FALSE;               (* Safety interlock open or STO condition active [status] *)
    dwStatusWord1                   : DWORD := 16#00000000;        (* PackML state machine & mode packed status word [bitfield] *)
    dwStatusWord2                   : DWORD := 16#00000000;        (* TMR sensor voting and degradation status word [bitfield] *)
    dwStatusWord3                   : DWORD := 16#00000000;        (* MPC profile optimizer and actuator health word [bitfield] *)
    dwStatusWord4                   : DWORD := 16#00000000;        (* Auxiliary equipment & line synchronizer status [bitfield] *)
    dwAlarmWord1                    : DWORD := 16#00000000;        (* ISA-18.2 Critical High-High process trip alarms [bitfield] *)
    dwAlarmWord2                    : DWORD := 16#00000000;        (* ISA-18.2 Warning High process alarms [bitfield] *)
    dwAlarmWord3                    : DWORD := 16#00000000;        (* ISA-18.2 Warning Low process alarms [bitfield] *)
    dwAlarmWord4                    : DWORD := 16#00000000;        (* ISA-18.2 Critical Low-Low process trip alarms [bitfield] *)
    dwAlarmWord5                    : DWORD := 16#00000000;        (* Hardware sensor discrepancy & degradation trips [bitfield] *)
    dwAlarmWord6                    : DWORD := 16#00000000;        (* Actuator rate limit & saturation warning trips [bitfield] *)
    dwAlarmWord7                    : DWORD := 16#00000000;        (* Safety instrumented function SIF trip registers [bitfield] *)
    dwAlarmWord8                    : DWORD := 16#00000000;        (* Quality out-of-spec & SPC Cpk violation alarms [bitfield] *)
    nPackMLState                    : INT := 1;                    (* Current active PackML deterministic state ID [-] *)
    nProductionSubPhase             : INT := 0;                    (* Active production execution sub-phase ID (1..12) [-] *)

    (* --- Voted Process Variables (2oo3 TMR Synthesized) --- *)
    rThickness_Voted                : REAL := 50.0;                (* 2oo3 voted capacitive film thickness value [um] *)
    rIBC_Diameter_Voted             : REAL := 1200.0;              (* 2oo3 voted bubble diameter measured value [mm] *)
    rFLH_Voted                      : REAL := 650.0;               (* 2oo3 voted crystallization frost-line axial height [mm] *)
    rDiePressure_Voted              : REAL := 285.0;               (* 2oo3 voted die head polymer melt pressure [bar] *)
    rBlowerPress_Voted              : REAL := 4250.0;              (* 2oo3 voted air ring header static pressure [Pa] *)

    (* --- Cyber-Physical Estimated States (8x8 Observer) --- *)
    rState_AvgThickness_Est         : REAL := 50.0;                (* Estimated average membrane film thickness x1 [um] *)
    rState_ThicknessVariance_Est    : REAL := 0.25;                (* Estimated spatial thickness variance x2 [um2] *)
    rState_BubbleVolume_Est         : REAL := 4.85;                (* Estimated trapped bubble internal air volume x3 [m3] *)
    rState_FrostLineHeight_Est      : REAL := 650.0;               (* Estimated crystallization freeze line height x4 [mm] *)
    rState_AirRingSupplyTemp_Est    : REAL := 14.6;                (* Estimated air ring supply plenum temp x5 [deg C] *)
    rState_CircumferentialAirVel_Est: REAL := 22.4;                (* Estimated average lip discharge velocity x6 [m/s] *)
    rState_ExtensionalViscosity_Est : REAL := 14200.0;             (* Estimated melt extensional viscosity x7 [Pa*s] *)
    rState_WebTension_Est           : REAL := 320.5;               (* Estimated collapsing nip web tension x8 [N] *)

    (* --- Primary Actuator Output Commands --- *)
    rAirRingSupplyBlower_Cmd_Pct    : REAL := 0.0;                 (* Main air ring chiller blower VFD frequency command [%] *)
    rAirRingLowerLipDamper_Cmd_Pct  : REAL := 0.0;                 (* Stabilizing lower lip throttle damper command [%] *)
    rIBC_SupplyBlower_Cmd_Pct       : REAL := 0.0;                 (* IBC intake cooling blower VFD drive command [%] *)
    rIBC_ExhaustBlower_Cmd_Pct      : REAL := 0.0;                 (* IBC vacuum exhaust blower VFD drive command [%] *)
    rIBC_ThrottleValve_Cmd_Pct      : REAL := 0.0;                 (* IBC fine differential pressure balance valve [%] *)
    rHaulOffSpeed_Cmd_m_min         : REAL := 0.0;                 (* Haul-off nip roll variable speed drive command [m/min] *)
    rHaulOffOscillator_Cmd_RPM      : REAL := 0.0;                 (* Oscillating haul-off platform rotary drive command [rpm] *)
    rCollapsingFrameNipPneumatic_bar: REAL := 4.5;                 (* Collapsing frame nip clamping pneumatic pressure [bar] *)
    bNipPneumaticQuickExhaust_Cmd   : BOOL := FALSE;               (* Emergency rapid nip roller separation dump valve [-] *)
    bDieHeaterQuenchContactors_Cmd  : BOOL := FALSE;               (* Emergency main die heating power contactor isolate [-] *)
    bCoronaTreaterEStopTrip_Cmd     : BOOL := FALSE;               (* Corona treater high-voltage discharge power kill [-] *)
    bSafeTorqueOff_HaulOff_Cmd      : BOOL := FALSE;               (* STO drive safety circuit haul-off de-energize [-] *)

    (* --- Statistical Process Control (SPC) Quality Outputs --- *)
    rProfile_2Sigma_Pct             : REAL := 0.0;                 (* Film cross-direction 2-sigma profile variation [%] *)
    rProfile_Mean_um                : REAL := 0.0;                 (* Current completed scan cross-direction mean [um] *)
    rProfile_Min_um                 : REAL := 0.0;                 (* Minimum thickness recorded in 360-sector scan [um] *)
    rProfile_Max_um                 : REAL := 0.0;                 (* Maximum thickness recorded in 360-sector scan [um] *)
    rProfile_Range_um               : REAL := 0.0;                 (* Peak-to-peak thickness spread (Max - Min) [um] *)
    rProcessCapability_Cp           : REAL := 0.0;                 (* Process potential capability index (Cp) [-] *)
    rProcessCapability_Cpk          : REAL := 0.0;                 (* Process actual capability index (Cpk) [-] *)
    rTotalResinConsumed_kg          : REAL := 0.0;                 (* Total integrated resin consumption totalizer [kg] *)
    rHarmonic1_Ovality_um           : REAL := 0.0;                 (* 1st harmonic profile ovality runout amplitude [um] *)
    rHarmonic2_DieEccentricity_um   : REAL := 0.0;                 (* 2nd harmonic spiral mandrel eccentricity [um] *)
    rHarmonic3_BlowerVane_um        : REAL := 0.0;                 (* 3rd harmonic air ring supply port aerodynamic mark [um] *)
    rHarmonic4_IBC_Port_um          : REAL := 0.0;                 (* 4th harmonic IBC diffuser cage air mark [um] *)
    rOEE_Availability_Pct           : REAL := 98.5;                (* Overall Equipment Effectiveness Availability [%] *)
    rOEE_Performance_Pct            : REAL := 96.2;                (* Overall Equipment Effectiveness Performance [%] *)
    rOEE_Quality_Pct                : REAL := 99.1;                (* Overall Equipment Effectiveness Quality yield [%] *)
    rOEE_Composite_Pct              : REAL := 93.9;                (* Total composite OEE index [%] *)
END_VAR

VAR_IN_OUT
    (* --- 360-Sector Actuator Thermal Heating Array --- *)
    aAirRingThermalSectors_Cmd_Pct  : ARRAY[1..360] OF REAL;       (* 360 individual cartridge heater duty cycle commands [%] *)
    aAirRingThermalSectors_Feedback : ARRAY[1..360] OF REAL;       (* 360 individual cartridge heater actual feedback currents [A] *)
    (* --- 360-Sector Circular Gauge Scan Thickness Buffer --- *)
    aFilmThickness_CD_Profile_um    : ARRAY[1..360] OF REAL;       (* Synchronized 360-point cross-directional thickness profile [um] *)
END_VAR

VAR
    (* --- Loop Iterators & Index Registers --- *)
    i                               : INT := 1;                    (* Primary loop counter index [-] *)
    j                               : INT := 1;                    (* Secondary nested loop counter index [-] *)
    k                               : INT := 1;                    (* MPC prediction step horizon counter [-] *)
    m                               : INT := 1;                    (* Spatial convolution kernel index [-] *)
    kStep                           : INT := 1;                    (* MPC trajectory step index [-] *)
    nIterPGD                        : INT := 1;                    (* PGD solver iteration counter [-] *)
    nSectorIdx                      : INT := 1;                    (* 360-sector active indexing register [-] *)
    nSpcSampleIdx                   : INT := 1;                    (* Statistical circular buffer write pointer [-] *)
    nKernelIdx                      : INT := 0;                    (* Spatial filter kernel index [-] *)
    nSourceSector                   : INT := 1;                    (* Cross-directional source sector pointer [-] *)
    nCircHistoryPointer             : INT := 1;                    (* 360-point rolling history pointer [-] *)

    (* --- State-Space Matrices (8x8 System A, 8x5 Input B, 5x8 Output C, 5x5 Direct D) --- *)
    mA                              : ARRAY[1..8, 1..8] OF REAL;   (* Discrete state transition matrix A (8x8) [-] *)
    mB                              : ARRAY[1..8, 1..5] OF REAL;   (* Discrete input gain matrix B (8x5) [-] *)
    mC                              : ARRAY[1..5, 1..8] OF REAL;   (* Discrete output measurement matrix C (5x8) [-] *)
    mD                              : ARRAY[1..5, 1..5] OF REAL;   (* Discrete direct transmission matrix D (5x5) [-] *)
    mL_ObserverGain                 : ARRAY[1..8, 1..5] OF REAL;   (* Steady-state Luenberger observer innovation gain matrix [-] *)
    aStateVector_x                  : ARRAY[1..8] OF REAL;         (* Cyber-physical internal state vector x[k] [mixed] *)
    aStateVector_xNext              : ARRAY[1..8] OF REAL;         (* Predicted next state vector x[k+1] [mixed] *)
    aOutputVector_yEst              : ARRAY[1..5] OF REAL;         (* Estimated output vector y_hat[k] [mixed] *)
    aOutputVector_yMeas             : ARRAY[1..5] OF REAL;         (* Measured voted output vector y[k] [mixed] *)
    aInnovationVector_e             : ARRAY[1..5] OF REAL;         (* Innovation measurement residual (y - y_hat) [mixed] *)
    aControlInputVector_u           : ARRAY[1..5] OF REAL;         (* Primary physical control input vector u[k] [mixed] *)
    aDesiredState_x_SP              : ARRAY[1..8] OF REAL;         (* Target operating setpoint state vector x_sp [mixed] *)

    (* --- Cyber-Physical Rheology & Thermodynamics Intermediate Registers --- *)
    rTempMeltKelvin                 : REAL := 501.65;              (* Polymer melt absolute temperature [K] *)
    rTempRefKelvin                  : REAL := 503.15;              (* Reference melt temperature [K] *)
    rArrheniusShiftFactor_aT        : REAL := 1.0;                 (* Dimensionless WLF / Arrhenius shift factor [-] *)
    rEffectiveMeltViscosity         : REAL := 18500.0;             (* Shifted zero-shear polymer melt viscosity [Pa*s] *)
    rHenckyStrainRate_Axial         : REAL := 0.25;                (* Axial extensional membrane strain rate [1/s] *)
    rHenckyStrainRate_Circum        : REAL := 0.12;                (* Circumferential (hoop) membrane strain rate [1/s] *)
    rTroutonRatio_Tr                : REAL := 3.0;                 (* Trouton extensional-to-shear viscosity ratio [-] *)
    rPttStressTraceFactor           : REAL := 1.0;                 (* PTT exponential stress relaxation coefficient [-] *)
    rTransientExtensionalVisc       : REAL := 14200.0;             (* Dynamic extensional viscosity eta_ext [Pa*s] *)
    rFilmBulkEnthalpy               : REAL := 350000.0;            (* Membrane sensible + latent heat [J/kg] *)
    rAirCoolingHeatFlux_Outer       : REAL := 35000.0;             (* External dual-lip convective heat extraction [W/m2] *)
    rAirCoolingHeatFlux_Inner       : REAL := 22000.0;             (* Internal IBC chilled convective heat extraction [W/m2] *)
    rTotalHeatTransferRate          : REAL := 57000.0;             (* Combined heat transfer rate per unit area [W/m2] *)
    rCrystallizationRate_dAlpha_dt  : REAL := 0.05;                (* Polymer crystallization rate d_alpha/dt [1/s] *)
    rRelativeCrystallinity          : REAL := 0.50;                (* Fractional degree of polymer crystallization (0..1) [-] *)
    rFrostLineEquilibriumShift      : REAL := 650.0;               (* Predicted delta FLH from thermal balance [mm] *)
    rCrystTempDelta                 : REAL := 0.0;                 (* Temperature offset from peak crystallization [deg C] *)
    rKineticRateConstant_K          : REAL := 0.50;                (* Temperature-dependent crystallization rate constant [1/s] *)
    rAirDensityPlenum               : REAL := 1.225;               (* Moist chilled air density at 14 deg C [kg/m3] *)
    rLipExitAirVelocity             : REAL := 22.4;                (* Upper lip discharge jet velocity [m/s] *)
    rLowerLipStabilizingSuction     : REAL := 12.4;                (* Bernoulli venturi aerodynamic suction pressure [Pa] *)
    rIBC_MassFlowSupply             : REAL := 1.25;                (* IBC supply blower mass airflow [kg/s] *)
    rIBC_MassFlowExhaust            : REAL := 1.25;                (* IBC vacuum exhaust mass airflow [kg/s] *)
    rIBC_NetMassBalanceDelta        : REAL := 0.0;                 (* Net mass accumulation rate in bubble [kg/s] *)

    (* --- 9-Layer Co-Extrusion Interfacial Shear & Layer Distribution Registers --- *)
    rTotalThroughputActual_kg_h     : REAL := 1200.0;              (* Sum of actual 9 extruder flows [kg/h] *)
    rLayerThicknessActual_A_um      : REAL := 7.5;                 (* Calculated actual micro-layer A thickness [um] *)
    rLayerThicknessActual_B_um      : REAL := 4.0;                 (* Calculated actual micro-layer B thickness [um] *)
    rLayerThicknessActual_C_um      : REAL := 6.0;                 (* Calculated actual micro-layer C thickness [um] *)
    rLayerThicknessActual_D_um      : REAL := 5.0;                 (* Calculated actual micro-layer D thickness [um] *)
    rLayerThicknessActual_E_um      : REAL := 6.0;                 (* Calculated actual micro-layer E thickness [um] *)
    rLayerThicknessActual_F_um      : REAL := 4.0;                 (* Calculated actual micro-layer F thickness [um] *)
    rLayerThicknessActual_G_um      : REAL := 7.5;                 (* Calculated actual micro-layer G thickness [um] *)
    rLayerThicknessActual_H_um      : REAL := 5.0;                 (* Calculated actual micro-layer H thickness [um] *)
    rLayerThicknessActual_I_um      : REAL := 5.0;                 (* Calculated actual micro-layer I thickness [um] *)
    rLayerRatioActual_A_Pct         : REAL := 15.0;                (* Actual mass ratio Extruder A [%] *)
    rLayerRatioActual_B_Pct         : REAL := 8.0;                 (* Actual mass ratio Extruder B [%] *)
    rLayerRatioActual_C_Pct         : REAL := 12.0;                (* Actual mass ratio Extruder C [%] *)
    rLayerRatioActual_D_Pct         : REAL := 10.0;                (* Actual mass ratio Extruder D [%] *)
    rLayerRatioActual_E_Pct         : REAL := 12.0;                (* Actual mass ratio Extruder E [%] *)
    rLayerRatioActual_F_Pct         : REAL := 8.0;                 (* Actual mass ratio Extruder F [%] *)
    rLayerRatioActual_G_Pct         : REAL := 15.0;                (* Actual mass ratio Extruder G [%] *)
    rLayerRatioActual_H_Pct         : REAL := 10.0;                (* Actual mass ratio Extruder H [%] *)
    rLayerRatioActual_I_Pct         : REAL := 10.0;                (* Actual mass ratio Extruder I [%] *)
    rInterfacialShearStress_CD_Pa   : REAL := 12500.0;             (* PA/EVOH layer interface shear stress [Pa] *)
    rInterfacialShearStress_DE_Pa   : REAL := 12200.0;             (* EVOH/PA layer interface shear stress [Pa] *)

    (* --- MPC Horizon N=8 Optimization Trajectories & Weights --- *)
    mQ_StateWeight                  : ARRAY[1..8, 1..8] OF REAL;   (* Quadratic state deviation penalty matrix Q (8x8) [-] *)
    mR_ActuatorWeight               : ARRAY[1..5, 1..5] OF REAL;   (* Quadratic control effort rate penalty matrix R (5x5) [-] *)
    mP_TerminalWeight               : ARRAY[1..8, 1..8] OF REAL;   (* Quadratic terminal state penalty matrix P (8x8) [-] *)
    aStatePredTrajectory            : ARRAY[0..8, 1..8] OF REAL;   (* Unrolled state prediction trajectory x[k+p|k] [mixed] *)
    aControlPredTrajectory          : ARRAY[0..7, 1..5] OF REAL;   (* Unrolled optimal control trajectory u[k+p|k] [mixed] *)
    aAdjointLambdaTraj              : ARRAY[0..8, 1..8] OF REAL;   (* Backward adjoint costate vectors lambda[k+p] [mixed] *)
    aControlGradientTraj            : ARRAY[0..7, 1..5] OF REAL;   (* Projected gradient vectors g[k+p] [mixed] *)
    rMpcStepSizeAlpha               : REAL := 0.045;               (* PGD gradient descent constant step size [-] *)
    rCostFunction_J                 : REAL := 0.0;                 (* Total quadratic cost evaluation functional [-] *)
    rCostTracking                   : REAL := 0.0;                 (* State error tracking quadratic penalty cost [-] *)
    rCostEffort                     : REAL := 0.0;                 (* Actuator rate-of-change quadratic penalty cost [-] *)
    rCostTerminal                   : REAL := 0.0;                 (* Horizon terminal state penalty cost [-] *)
    rGradNorm                       : REAL := 0.0;                 (* Euclidean norm of projected gradient [-] *)
    rSlewLimitBlower                : REAL := 2.0;                 (* Blower VFD max slew rate [%/cycle] *)
    rSlewLimitHaulOff               : REAL := 0.5;                 (* Haul-off max linear speed slew rate [m/min/cycle] *)
    rSlewLimitNip                   : REAL := 0.1;                 (* Nip pneumatic pressure max slew rate [bar/cycle] *)
    rSlewLimitIBC_In                : REAL := 2.5;                 (* IBC intake blower max slew rate [%/cycle] *)
    rSlewLimitIBC_Ex                : REAL := 2.5;                 (* IBC exhaust blower max slew rate [%/cycle] *)

    (* --- 360-Sector Cross-Directional (CD) Spatial Transformation & PID Array --- *)
    aSpatialKernel                  : ARRAY[-5..5] OF REAL;        (* Gaussian thermal influence convolution kernel [-] *)
    aThermalSectors_Target_Pct      : ARRAY[1..360] OF REAL;       (* Raw desired heater power from profile inverted error [%] *)
    aThermalSectors_Smoothed_Pct    : ARRAY[1..360] OF REAL;       (* Convolved spatially smoothed heater power command [%] *)
    aThermalSector_Delta_Pct        : ARRAY[1..360] OF REAL;       (* Incremental thermal adjustment per sector [%] *)
    aThermalSector_RawP_Pct         : ARRAY[1..360] OF REAL;       (* Proportional action per thermal sector [%] *)
    aThermalSector_RawI_Pct         : ARRAY[1..360] OF REAL;       (* Integral action per thermal sector [%] *)
    aThermalSector_RawD_Pct         : ARRAY[1..360] OF REAL;       (* Derivative action per thermal sector [%] *)
    aThermalSector_PrevErr_um       : ARRAY[1..360] OF REAL;       (* Previous cycle thickness error per sector [um] *)
    aThermalSector_IntegErr_um      : ARRAY[1..360] OF REAL;       (* Accumulated integral thickness error per sector [um*s] *)
    aThicknessError_Profile_um      : ARRAY[1..360] OF REAL;       (* Mapped thickness error profile around bubble [um] *)
    rSectorGain_Kp                  : REAL := 12.5;                (* Thermal sector proportional gain [%/um] *)
    rSectorGain_Ki                  : REAL := 0.15;                (* Thermal sector integral gain [%/(um*s)] *)
    rSectorGain_Kd                  : REAL := 2.50;                (* Thermal sector derivative gain [%*s/um] *)
    rRotaryTwistSpiralAngle_Deg     : REAL := 0.0;                 (* Dynamic spiral twist angle from die to rotating haul-off [deg] *)
    nSpatialShiftSectors            : INT := 0;                    (* Computed integer sector rotational phase alignment [-] *)
    rSpatialAlignmentRemainder      : REAL := 0.0;                 (* Fractional sector phase interpolation factor [-] *)
    rKernelSum                      : REAL := 0.0;                 (* Spatial kernel normalization accumulator [-] *)
    rWeightedPower                  : REAL := 0.0;                 (* Kernel-weighted power convolution sum [%] *)
    rDynamicHaulOffTwist_Deg        : REAL := 0.0;                 (* Total kinematic twist angle of film bubble [deg] *)
    rSensorAngularOffset_Deg        : REAL := 0.0;                 (* Effective angular alignment offset [deg] *)

    (* --- 2oo3 TMR Discrepancy Timers (Standard TON instances) --- *)
    tonDiscrepancy_Gauge_AB         : TON;                         (* Thickness gauge ChA vs ChB discrepancy debounce timer *)
    tonDiscrepancy_Gauge_BC         : TON;                         (* Thickness gauge ChB vs ChC discrepancy debounce timer *)
    tonDiscrepancy_Gauge_CA         : TON;                         (* Thickness gauge ChC vs ChA discrepancy debounce timer *)
    tonDiscrepancy_IBC_AB           : TON;                         (* IBC diameter ChA vs ChB discrepancy debounce timer *)
    tonDiscrepancy_IBC_BC           : TON;                         (* IBC diameter ChB vs ChC discrepancy debounce timer *)
    tonDiscrepancy_IBC_CA           : TON;                         (* IBC diameter ChC vs ChA discrepancy debounce timer *)
    tonDiscrepancy_FLH_AB           : TON;                         (* Frost-line ChA vs ChB discrepancy debounce timer *)
    tonDiscrepancy_FLH_BC           : TON;                         (* Frost-line ChB vs ChC discrepancy debounce timer *)
    tonDiscrepancy_FLH_CA           : TON;                         (* Frost-line ChC vs ChA discrepancy debounce timer *)
    tonDiscrepancy_DieP_AB          : TON;                         (* Die pressure ChA vs ChB discrepancy debounce timer *)
    tonDiscrepancy_DieP_BC          : TON;                         (* Die pressure ChB vs ChC discrepancy debounce timer *)
    tonDiscrepancy_DieP_CA          : TON;                         (* Die pressure ChC vs ChA discrepancy debounce timer *)
    tonDiscrepancy_BlowerP_AB       : TON;                         (* Blower pressure ChA vs ChB discrepancy debounce timer *)
    tonDiscrepancy_BlowerP_BC       : TON;                         (* Blower pressure ChB vs ChC discrepancy debounce timer *)
    tonDiscrepancy_BlowerP_CA       : TON;                         (* Blower pressure ChC vs ChA discrepancy debounce timer *)
    tDiscrepancyTimeThreshold       : TIME := T#500MS;             (* Permissible sensor divergence window before latch [ms] *)

    (* --- 2oo3 TMR Triad Tolerance Thresholds --- *)
    rGaugeMaxDeltaThreshold         : REAL := 4.5;                 (* Maximum permissible capacitive gauge delta [um] *)
    rIbcMaxDeltaThreshold           : REAL := 18.0;                (* Maximum permissible ultrasonic diameter delta [mm] *)
    rFlhMaxDeltaThreshold           : REAL := 35.0;                (* Maximum permissible frost-line optical delta [mm] *)
    rDiePMaxDeltaThreshold          : REAL := 25.0;                (* Maximum permissible die melt pressure delta [bar] *)
    rBlowerPMaxDeltaThreshold       : REAL := 250.0;               (* Maximum permissible blower static pressure delta [Pa] *)

    (* --- 2oo3 Triad Fault Latch Flags --- *)
    bGauge_Degraded_ChA             : BOOL := FALSE;               (* Gauge channel A marked degraded or isolated [-] *)
    bGauge_Degraded_ChB             : BOOL := FALSE;               (* Gauge channel B marked degraded or isolated [-] *)
    bGauge_Degraded_ChC             : BOOL := FALSE;               (* Gauge channel C marked degraded or isolated [-] *)
    bIBC_Degraded_ChA               : BOOL := FALSE;               (* IBC ultrasonic ChA marked degraded or isolated [-] *)
    bIBC_Degraded_ChB               : BOOL := FALSE;               (* IBC ultrasonic ChB marked degraded or isolated [-] *)
    bIBC_Degraded_ChC               : BOOL := FALSE;               (* IBC ultrasonic ChC marked degraded or isolated [-] *)
    bFLH_Degraded_ChA               : BOOL := FALSE;               (* FLH pyrometer ChA marked degraded or isolated [-] *)
    bFLH_Degraded_ChB               : BOOL := FALSE;               (* FLH pyrometer ChB marked degraded or isolated [-] *)
    bFLH_Degraded_ChC               : BOOL := FALSE;               (* FLH pyrometer ChC marked degraded or isolated [-] *)
    bDieP_Degraded_ChA              : BOOL := FALSE;               (* Die pressure ChA marked degraded or isolated [-] *)
    bDieP_Degraded_ChB              : BOOL := FALSE;               (* Die pressure ChB marked degraded or isolated [-] *)
    bDieP_Degraded_ChC              : BOOL := FALSE;               (* Die pressure ChC marked degraded or isolated [-] *)
    bBlowerP_Degraded_ChA           : BOOL := FALSE;               (* Blower pressure ChA marked degraded or isolated [-] *)
    bBlowerP_Degraded_ChB           : BOOL := FALSE;               (* Blower pressure ChB marked degraded or isolated [-] *)
    bBlowerP_Degraded_ChC           : BOOL := FALSE;               (* Blower pressure ChC marked degraded or isolated [-] *)

    (* --- Non-Isothermal Viscoelastic Polymer Physics Constants --- *)
    rRelaxationTimeLambda_s         : REAL := 1.45;                (* UCM polymer melt characteristic relaxation time [s] *)
    rZeroShearViscosityEta0         : REAL := 18500.0;             (* Zero-shear plateau dynamic viscosity [Pa*s] *)
    rPttExtensionalEpsilon          : REAL := 0.22;                (* Phan-Thien-Tanner extensional parameter [-] *)
    rPolymerActivationEnergy_Ea     : REAL := 42500.0;             (* Arrhenius temperature shift activation energy [J/mol] *)
    rUniversalGasConst_R            : REAL := 8.314;               (* Universal gas constant [J/(mol*K)] *)
    rPolymerMeltDensity_kg_m3       : REAL := 765.0;               (* Molten semi-crystalline polymer density at die [kg/m3] *)
    rSolidPolymerDensity_kg_m3      : REAL := 922.0;               (* Solid film density at ambient temperature [kg/m3] *)
    rPolymerSpecificHeat_Cp         : REAL := 2350.0;              (* Specific heat capacity of polymer melt [J/(kg*K)] *)
    rPolymerLatentHeatFusion_Hf     : REAL := 145000.0;            (* Enthalpy of crystallization phase change [J/kg] *)
    rHeatTransferCoeff_UpperLip     : REAL := 165.0;               (* Forced convection Nusselt boundary film coeff [W/(m2*K)] *)
    rHeatTransferCoeff_LowerLip     : REAL := 95.0;                (* Lower lip boundary layer convection coeff [W/(m2*K)] *)
    rAirThermalConductivity         : REAL := 0.0255;              (* Chilled cooling air thermal conductivity [W/(m*K)] *)
    rAirKinematicViscosity          : REAL := 1.48E-5;             (* Air kinematic viscosity at plenum temp [m2/s] *)
    rBernoulliSuctionDeltaP         : REAL := 12.4;                (* Bernoulli hydrodynamic aerodynamic lower lip suction [Pa] *)

    (* --- Deterministic PackML FSM Control & Dwell Timers --- *)
    ePackMLState                    : INT := 1;                    (* PackML Enumerated State code (1..17) [-] *)
    ePackMLNextState                : INT := 1;                    (* PackML requested next state register [-] *)
    tonPackMLDwellTimer             : TON;                         (* Universal state soak and dwell transition timer *)
    tCurrentStateDwell              : TIME := T#0S;                (* Elapsed dwell time inside current PackML state [ms] *)
    bStateCompletePulse             : BOOL := FALSE;               (* SC (State Complete) transition strobe flag [-] *)
    bSubPhaseTransitionReq          : BOOL := FALSE;               (* Sub-phase progression command flag [-] *)
    rSubPhaseRampProfileRate        : REAL := 1.0;                 (* Dynamic ramp rate multiplier for order sizing [%/s] *)
    bPackML_InitDone                : BOOL := FALSE;               (* PackML machine initialized flag [-] *)
    rRampSlope                      : REAL := 0.0;                 (* Dynamic ramp acceleration factor [-] *)
    rTargetSpeed                    : REAL := 0.0;                 (* Ramp target haul-off speed [m/min] *)
    rTargetThroughput               : REAL := 0.0;                 (* Ramp target polymer throughput [kg/h] *)
    rTargetAirRingFlow              : REAL := 0.0;                 (* Ramp target cooling airflow [m3/h] *)
    bSpliceDetected                 : BOOL := FALSE;               (* Flying splice turret strobe signal [-] *)
    rSpliceSpeedDrop                : REAL := 0.0;                 (* Transient speed dip during flying splice [m/min] *)
    rSpliceGaugeBump                : REAL := 0.0;                 (* Transient gauge disturbance offset [um] *)
    tonExtruderSoakTimer            : TON;                         (* 9-Extruder die melt soak thermal equilibrium timer *)
    tonBubbleInflationTimer         : TON;                         (* Initial bubble inflation pneumatic dwell timer *)
    tonProfilometerHomeTimer        : TON;                         (* Rotating gauge zero-point indexing debounce timer *)
    tonSpliceCompensationTimer      : TON;                         (* Web roll flying splice transient filter timer *)

    (* --- ANSI/ISA-18.2 Process Alarm Trip Points & Debounce Timers --- *)
    tonAlarmHH_ThicknessDev         : TON;                         (* High-High film thickness deviation debounce timer *)
    tonAlarmH_ThicknessDev          : TON;                         (* High film thickness deviation debounce timer *)
    tonAlarmH_Thickness2Sigma       : TON;                         (* High 2-Sigma thickness variance debounce timer *)
    tonAlarmHH_BubbleDiameter       : TON;                         (* High-High bubble diameter excursion debounce timer *)
    tonAlarmLL_BubbleDiameter       : TON;                         (* Low-Low bubble diameter collapse debounce timer *)
    tonAlarmHH_FrostLine            : TON;                         (* High-High frost-line optical height debounce timer *)
    tonAlarmLL_FrostLine            : TON;                         (* Low-Low frost-line optical height debounce timer *)
    tonAlarmHH_DiePressure          : TON;                         (* High-High melt overpressure critical trip timer *)
    tonAlarmH_DiePressure           : TON;                         (* High melt pressure warning debounce timer *)
    tonAlarmHH_DieTemp              : TON;                         (* High-High polymer melt thermal trip debounce timer *)
    tonAlarmHH_IbcPressure          : TON;                         (* High-High internal bubble aerodynamic pressure timer *)
    tonAlarmLL_IbcPressure          : TON;                         (* Low-Low internal bubble vacuum collapse timer *)
    tonAlarmH_BlowerOverload        : TON;                         (* Blower motor current overload debounce timer *)
    tonAlarmH_TensionDev            : TON;                         (* Web haul-off tension out-of-tolerance timer *)
    tonAlarmH_OscillatorOvertravel  : TON;                         (* Haul-off rotary platform overtravel trip timer *)
    tAlarmDebounceTime              : TIME := T#250MS;             (* Standard process alarm debounce duration [ms] *)
    tAlarmCriticalTripTime          : TIME := T#50MS;              (* Critical high-high safety trip debounce duration [ms] *)
    rAlarmDeadbandHysteresis        : REAL := 1.25;                (* Process measurement deadband return hysteresis [mixed] *)
    bAlarmHH_ThicknessDev_Active    : BOOL := FALSE;               (* Latched status of HH thickness deviation [-] *)
    bAlarmH_ThicknessDev_Active     : BOOL := FALSE;               (* Latched status of H thickness deviation [-] *)
    bAlarmH_Thickness2Sigma_Active  : BOOL := FALSE;               (* Latched status of H 2-sigma profile variation [-] *)
    bAlarmHH_BubbleDiameter_Active  : BOOL := FALSE;               (* Latched status of HH bubble diameter excursion [-] *)
    bAlarmLL_BubbleDiameter_Active  : BOOL := FALSE;               (* Latched status of LL bubble collapse excursion [-] *)
    bAlarmHH_FrostLine_Active       : BOOL := FALSE;               (* Latched status of HH frost-line height [-] *)
    bAlarmLL_FrostLine_Active       : BOOL := FALSE;               (* Latched status of LL frost-line height [-] *)
    bAlarmHH_DiePressure_Active     : BOOL := FALSE;               (* Latched status of HH die melt pressure [-] *)
    bAlarmH_DiePressure_Active      : BOOL := FALSE;               (* Latched status of H die melt pressure [-] *)
    bAlarmHH_DieTemp_Active         : BOOL := FALSE;               (* Latched status of HH die melt temperature [-] *)
    bAlarmHH_IbcPressure_Active     : BOOL := FALSE;               (* Latched status of HH IBC internal overpressure [-] *)
    bAlarmLL_IbcPressure_Active     : BOOL := FALSE;               (* Latched status of LL IBC vacuum collapse [-] *)
    bAlarmH_BlowerOverload_Active   : BOOL := FALSE;               (* Latched status of blower electrical overload [-] *)
    bAlarmH_TensionDev_Active       : BOOL := FALSE;               (* Latched status of web tension deviation [-] *)
    bAlarmH_OscillatorOvertravel_Active: BOOL := FALSE;            (* Latched status of oscillating haul-off overtravel [-] *)

    (* --- Safety Instrumented System (SIS / SIF) Dual-Channel Registers --- *)
    bSif1_SafetyGateChA             : BOOL := TRUE;                (* SIF 1 enclosure interlock contact channel A [-] *)
    bSif1_SafetyGateChB             : BOOL := TRUE;                (* SIF 1 enclosure interlock contact channel B [-] *)
    bSif1_FaultLatched              : BOOL := FALSE;               (* SIF 1 latched safety trip register [-] *)
    tonSif1_Discrepancy             : TON;                         (* SIF 1 dual-channel cross-monitoring discrepancy timer *)
    bSif2_NipEmergencyStopChA       : BOOL := TRUE;                (* SIF 2 nip quick kick-open bar contact channel A [-] *)
    bSif2_NipEmergencyStopChB       : BOOL := TRUE;                (* SIF 2 nip quick kick-open bar contact channel B [-] *)
    bSif2_FaultLatched              : BOOL := FALSE;               (* SIF 2 latched safety trip register [-] *)
    tonSif2_Discrepancy             : TON;                         (* SIF 2 dual-channel cross-monitoring discrepancy timer *)
    bSif3_ThermalRunawayChA         : BOOL := TRUE;                (* SIF 3 die melt redundant high-temp cutout ChA [-] *)
    bSif3_ThermalRunawayChB         : BOOL := TRUE;                (* SIF 3 die melt redundant high-temp cutout ChB [-] *)
    bSif3_FaultLatched              : BOOL := FALSE;               (* SIF 3 latched safety trip register [-] *)
    tonSif3_Discrepancy             : TON;                         (* SIF 3 dual-channel cross-monitoring discrepancy timer *)
    bSif4_OscillatorTravelChA       : BOOL := TRUE;                (* SIF 4 oscillating platform safety limit switch ChA [-] *)
    bSif4_OscillatorTravelChB       : BOOL := TRUE;                (* SIF 4 oscillating platform safety limit switch ChB [-] *)
    bSif4_FaultLatched              : BOOL := FALSE;               (* SIF 4 latched safety trip register [-] *)
    tonSif4_Discrepancy             : TON;                         (* SIF 4 dual-channel cross-monitoring discrepancy timer *)
    bSif5_OzoneExhaustFlowChA       : BOOL := TRUE;                (* SIF 5 corona treater ozone ventilation airflow switch ChA [-] *)
    bSif5_OzoneExhaustFlowChB       : BOOL := TRUE;                (* SIF 5 corona treater ozone ventilation airflow switch ChB [-] *)
    bSif5_FaultLatched              : BOOL := FALSE;               (* SIF 5 latched safety trip register [-] *)
    tonSif5_Discrepancy             : TON;                         (* SIF 5 dual-channel cross-monitoring discrepancy timer *)
    tSafetyDiscrepancyTime          : TIME := T#100MS;             (* ISO 13849 Cat 4 allowable inter-channel discrepancy [ms] *)
    bSif_MasterSafetyTripped        : BOOL := FALSE;               (* Consolidated Safety Instrumented System master trip flag [-] *)

    (* --- Statistical Process Control (SPC) Running Accumulators --- *)
    rSpcSumThickness                : REAL := 0.0;                 (* 360-sector thickness accumulation register [um] *)
    rSpcSumThicknessSq              : REAL := 0.0;                 (* 360-sector square thickness accumulation [um2] *)
    rSpcMean                        : REAL := 0.0;                 (* Computed current scan arithmetic mean [um] *)
    rSpcVariance                    : REAL := 0.0;                 (* Computed current scan sample variance [um2] *)
    rSpcStdDev                      : REAL := 0.0;                 (* Computed sample standard deviation sigma [um] *)
    rSpcMin                         : REAL := 999.0;               (* Scan minimum thickness tracking register [um] *)
    rSpcMax                         : REAL := 0.0;                 (* Scan maximum thickness tracking register [um] *)
    rSpcRange                       : REAL := 0.0;                 (* Peak-to-peak thickness spread [um] *)
    rSpcUpperDelta                  : REAL := 0.0;                 (* Upper specification distance (USL - Mean) [um] *)
    rSpcLowerDelta                  : REAL := 0.0;                 (* Lower specification distance (Mean - LSL) [um] *)
    rMinDeltaSpec                   : REAL := 0.0;                 (* Minimum specification distance for Cpk calculation [um] *)
    rUpperSpecLimit_USL             : REAL := 51.5;                (* Thickness upper specification limit [um] *)
    rLowerSpecLimit_LSL             : REAL := 48.5;                (* Thickness lower specification limit [um] *)
    rResinTotalizer_MassInc_kg      : REAL := 0.0;                 (* Per-scan integrated polymer mass increment [kg] *)
    aCircularThicknessHistory       : ARRAY[1..360] OF REAL;       (* Historical rolling buffer for 360 thickness points [um] *)
    rTotalRuntimeSeconds            : REAL := 0.0;                 (* Total calendar powered hours converted to seconds [s] *)
    rOperatingSeconds               : REAL := 0.0;                 (* Total production active run seconds [s] *)
    rGoodProductionSeconds          : REAL := 0.0;                 (* In-spec quality production uptime seconds [s] *)
    rHarmonicReal1                  : REAL := 0.0;                 (* 1st harmonic cosine Fourier coefficient [-] *)
    rHarmonicImag1                  : REAL := 0.0;                 (* 1st harmonic sine Fourier coefficient [-] *)
    rHarmonicReal2                  : REAL := 0.0;                 (* 2nd harmonic cosine Fourier coefficient [-] *)
    rHarmonicImag2                  : REAL := 0.0;                 (* 2nd harmonic sine Fourier coefficient [-] *)
    rHarmonicReal3                  : REAL := 0.0;                 (* 3rd harmonic cosine Fourier coefficient [-] *)
    rHarmonicImag3                  : REAL := 0.0;                 (* 3rd harmonic sine Fourier coefficient [-] *)
    rHarmonicReal4                  : REAL := 0.0;                 (* 4th harmonic cosine Fourier coefficient [-] *)
    rHarmonicImag4                  : REAL := 0.0;                 (* 4th harmonic sine Fourier coefficient [-] *)
    rThetaSectorRad                 : REAL := 0.0;                 (* Sector angular coordinate in radians [rad] *)
    dwDiagnosticWord1               : DWORD := 16#00000000;        (* High-resolution cycle diagnostic telemetry 1 [bitfield] *)
    dwDiagnosticWord2               : DWORD := 16#00000000;        (* High-resolution cycle diagnostic telemetry 2 [bitfield] *)
    dwDiagnosticWord3               : DWORD := 16#00000000;        (* High-resolution cycle diagnostic telemetry 3 [bitfield] *)
    dwDiagnosticWord4               : DWORD := 16#00000000;        (* High-resolution cycle diagnostic telemetry 4 [bitfield] *)
    bFirstScanInitialized           : BOOL := FALSE;               (* Cold-start initialization completion flag [-] *)
END_VAR


(*
====================================================================================================
 PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
 ISO 13849 / IEC 61508 HIGH-INTEGRITY SENSOR ARBITRATION ACROSS 5 CRITICAL MEASUREMENT TRIADS
====================================================================================================
*)

(* --- Cold-Start Initialization of Discrete State Matrices & MPC Parameters --- *)
IF NOT bFirstScanInitialized THEN
    (* Reset Status and Alarm Registers *)
    dwStatusWord1 := 16#00000001; (* Cold start active *)
    dwStatusWord2 := 16#00000000;
    dwStatusWord3 := 16#00000000;
    dwStatusWord4 := 16#00000000;
    dwAlarmWord1 := 16#00000000;
    dwAlarmWord2 := 16#00000000;
    dwAlarmWord3 := 16#00000000;
    dwAlarmWord4 := 16#00000000;
    dwAlarmWord5 := 16#00000000;
    dwAlarmWord6 := 16#00000000;
    dwAlarmWord7 := 16#00000000;
    dwAlarmWord8 := 16#00000000;

    (* Initialize Discrete State Transition Matrix A (8x8) *)
    FOR i := 1 TO 8 DO
        FOR j := 1 TO 8 DO
            mA[i, j] := 0.0;
            mQ_StateWeight[i, j] := 0.0;
            mP_TerminalWeight[i, j] := 0.0;
        END_FOR;
    END_FOR;

    (* Nominal Diagonal State Transition Constants (Sample Time Ts = 10 ms) *)
    mA[1, 1] := 0.9850; (* Average film thickness x1 decay/persistence *)
    mA[1, 6] := -0.0125; (* Coupling: air velocity increases thinning *)
    mA[1, 8] := -0.0085; (* Coupling: haul-off tension draw down *)
    mA[2, 2] := 0.9720; (* Profile variance x2 persistence *)
    mA[2, 5] := 0.0042; (* Coupling: air temp variations distort profile *)
    mA[3, 3] := 0.9910; (* Bubble trapped air volume x3 conservation *)
    mA[3, 7] := -0.0035; (* Coupling: melt viscosity restricts expansion *)
    mA[4, 4] := 0.9650; (* Frost-line height x4 thermal equilibrium *)
    mA[4, 5] := 0.0180; (* Coupling: warm air shifts frost-line upward *)
    mA[4, 6] := -0.0240; (* Coupling: high cooling velocity lowers frost-line *)
    mA[5, 5] := 0.9400; (* Air ring supply temp x5 plenum response *)
    mA[6, 6] := 0.9350; (* Air ring lip discharge velocity x6 inertia *)
    mA[7, 7] := 0.9800; (* Viscoelastic melt extensional viscosity x7 *)
    mA[8, 8] := 0.9550; (* Web tension x8 viscoelastic relax *)

    (* Initialize Discrete Input Gain Matrix B (8x5) *)
    FOR i := 1 TO 8 DO
        FOR j := 1 TO 5 DO
            mB[i, j] := 0.0;
        END_FOR;
    END_FOR;
    mB[1, 1] := -0.0045; (* u1: Air Ring Blower -> Thickness *)
    mB[1, 4] := -0.0380; (* u4: Haul-Off Speed -> Thickness *)
    mB[2, 1] := 0.0018;  (* u1: Air Ring Blower -> Variance *)
    mB[3, 2] := 0.0150;  (* u2: IBC Supply Blower -> Bubble Vol *)
    mB[3, 3] := -0.0145; (* u3: IBC Exhaust Blower -> Bubble Vol *)
    mB[4, 1] := -0.0820; (* u1: Air Ring Blower -> Frost-Line *)
    mB[4, 2] := -0.0450; (* u2: IBC Supply Blower -> Frost-Line *)
    mB[5, 1] := 0.0250;  (* u1: Air Ring Blower -> Plenum Temp *)
    mB[6, 1] := 0.1850;  (* u1: Air Ring Blower -> Lip Velocity *)
    mB[7, 1] := 12.500;  (* u1: Air Ring Cooling -> Melt Viscosity *)
    mB[8, 4] := 4.2500;  (* u4: Haul-Off Speed -> Web Tension *)
    mB[8, 5] := 1.8500;  (* u5: Nip Pneumatic -> Web Tension *)

    (* Initialize Output Measurement Matrix C (5x8) *)
    FOR i := 1 TO 5 DO
        FOR j := 1 TO 8 DO
            mC[i, j] := 0.0;
            mL_ObserverGain[j, i] := 0.0;
        END_FOR;
        FOR j := 1 TO 5 DO
            mD[i, j] := 0.0;
            mR_ActuatorWeight[i, j] := 0.0;
        END_FOR;
    END_FOR;
    mC[1, 1] := 1.0; (* y1: Film thickness = x1 *)
    mC[2, 3] := 247.4; (* y2: Bubble diameter = 247.4 * x3^(1/3) linear approx *)
    mC[3, 4] := 1.0; (* y3: Frost line height = x4 *)
    mC[4, 7] := 0.020; (* y4: Die pressure correlated to extensional viscosity *)
    mC[5, 6] := 189.7; (* y5: Blower static pressure correlated to velocity squared *)

    (* Luenberger Observer Innovation Gains mL (8x5) *)
    mL_ObserverGain[1, 1] := 0.285; (* Thickness innovation *)
    mL_ObserverGain[2, 1] := 0.045;
    mL_ObserverGain[3, 2] := 0.0018; (* Bubble diameter innovation *)
    mL_ObserverGain[4, 3] := 0.310; (* Frost line height innovation *)
    mL_ObserverGain[5, 1] := 0.015;
    mL_ObserverGain[6, 5] := 0.0022; (* Blower static pressure innovation *)
    mL_ObserverGain[7, 4] := 15.40; (* Die pressure innovation *)
    mL_ObserverGain[8, 1] := 0.085;

    (* MPC Penalty Matrices Q, R, P *)
    mQ_StateWeight[1, 1] := 25.0; (* Critical thickness tracking weight *)
    mQ_StateWeight[2, 2] := 45.0; (* Profile variance minimization weight *)
    mQ_StateWeight[3, 3] := 12.0; (* Bubble diameter stability weight *)
    mQ_StateWeight[4, 4] := 8.5;  (* Frost line height stability weight *)
    mQ_StateWeight[5, 5] := 1.5;  (* Air ring temp weight *)
    mQ_StateWeight[6, 6] := 2.0;  (* Lip velocity weight *)
    mQ_StateWeight[7, 7] := 0.001; (* Melt viscosity weight *)
    mQ_StateWeight[8, 8] := 0.5;  (* Web tension weight *)

    mR_ActuatorWeight[1, 1] := 0.85; (* Air ring blower effort *)
    mR_ActuatorWeight[2, 2] := 1.20; (* IBC supply blower effort *)
    mR_ActuatorWeight[3, 3] := 1.20; (* IBC exhaust blower effort *)
    mR_ActuatorWeight[4, 4] := 4.50; (* Haul-off speed adjustment effort *)
    mR_ActuatorWeight[5, 5] := 0.65; (* Nip pneumatic adjustment effort *)

    mP_TerminalWeight[1, 1] := 55.0; (* Terminal thickness penalty *)
    mP_TerminalWeight[2, 2] := 85.0; (* Terminal variance penalty *)
    mP_TerminalWeight[3, 3] := 25.0;
    mP_TerminalWeight[4, 4] := 18.0;
    mP_TerminalWeight[5, 5] := 3.0;
    mP_TerminalWeight[6, 6] := 4.0;
    mP_TerminalWeight[7, 7] := 0.002;
    mP_TerminalWeight[8, 8] := 1.0;

    (* Spatial Convolution Kernel: 11-Tap Discrete Gaussian Kernel (Sum = 1.0) *)
    aSpatialKernel[-5] := 0.0125;
    aSpatialKernel[-4] := 0.0350;
    aSpatialKernel[-3] := 0.0820;
    aSpatialKernel[-2] := 0.1450;
    aSpatialKernel[-1] := 0.2255;
    aSpatialKernel[0]  := 0.2800; (* Peak center thermal influence *)
    aSpatialKernel[1]  := 0.2255;
    aSpatialKernel[2]  := 0.1450;
    aSpatialKernel[3]  := 0.0820;
    aSpatialKernel[4]  := 0.0350;
    aSpatialKernel[5]  := 0.0125;

    (* Pre-initialize 360-Sector Actuator Array to Baseline 50.0% *)
    FOR nSectorIdx := 1 TO 360 DO
        aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 50.0;
        aThermalSectors_Target_Pct[nSectorIdx] := 50.0;
        aThermalSectors_Smoothed_Pct[nSectorIdx] := 50.0;
        aFilmThickness_CD_Profile_um[nSectorIdx] := rNominalFilmThickness_SP;
        aThicknessError_Profile_um[nSectorIdx] := 0.0;
    END_FOR;

    (* Seed State Vector x[0] with Nominal Values *)
    aStateVector_x[1] := rNominalFilmThickness_SP; (* 50.0 um *)
    aStateVector_x[2] := 0.25;                    (* 0.25 um2 *)
    aStateVector_x[3] := 4.85;                    (* 4.85 m3 *)
    aStateVector_x[4] := rFrostLineHeight_SP;     (* 650.0 mm *)
    aStateVector_x[5] := rAirRingSupplyTemp_SP;   (* 14.5 deg C *)
    aStateVector_x[6] := 22.4;                    (* 22.4 m/s *)
    aStateVector_x[7] := 14200.0;                 (* 14200.0 Pa*s *)
    aStateVector_x[8] := rWebTension_SP;          (* 320.0 N *)

    bFirstScanInitialized := TRUE;
END_IF;

(* ==================================================================================== *)
(* TRIAD 1: CAPACITIVE ROTATING THICKNESS GAUGE (3x SENSOR HEADS) 2oo3 TMR ARBITRATION *)
(* ==================================================================================== *)
(* Compute Pairwise Channel Discrepancies *)
tonDiscrepancy_Gauge_AB(
    IN := (ABS(rThicknessGauge_Raw_ChA - rThicknessGauge_Raw_ChB) > rGaugeMaxDeltaThreshold)
          AND bThicknessGauge_Valid_ChA AND bThicknessGauge_Valid_ChB,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_Gauge_BC(
    IN := (ABS(rThicknessGauge_Raw_ChB - rThicknessGauge_Raw_ChC) > rGaugeMaxDeltaThreshold)
          AND bThicknessGauge_Valid_ChB AND bThicknessGauge_Valid_ChC,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_Gauge_CA(
    IN := (ABS(rThicknessGauge_Raw_ChC - rThicknessGauge_Raw_ChA) > rGaugeMaxDeltaThreshold)
          AND bThicknessGauge_Valid_ChC AND bThicknessGauge_Valid_ChA,
    PT := tDiscrepancyTimeThreshold);

(* Channel Degradation Isolation Logic *)
IF tonDiscrepancy_Gauge_AB.Q AND tonDiscrepancy_Gauge_CA.Q THEN
    bGauge_Degraded_ChA := TRUE; (* ChA isolated as divergent outlier *)
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; (* Bit 0: Thickness Gauge ChA Fault *)
ELSIF tonDiscrepancy_Gauge_AB.Q AND tonDiscrepancy_Gauge_BC.Q THEN
    bGauge_Degraded_ChB := TRUE; (* ChB isolated as divergent outlier *)
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; (* Bit 1: Thickness Gauge ChB Fault *)
ELSIF tonDiscrepancy_Gauge_BC.Q AND tonDiscrepancy_Gauge_CA.Q THEN
    bGauge_Degraded_ChC := TRUE; (* ChC isolated as divergent outlier *)
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; (* Bit 2: Thickness Gauge ChC Fault *)
END_IF;

(* Physical Hardware Health Invalidation *)
IF NOT bThicknessGauge_Valid_ChA THEN bGauge_Degraded_ChA := TRUE; END_IF;
IF NOT bThicknessGauge_Valid_ChB THEN bGauge_Degraded_ChB := TRUE; END_IF;
IF NOT bThicknessGauge_Valid_ChC THEN bGauge_Degraded_ChC := TRUE; END_IF;

(* 2oo3 Median Voting Algorithm with Graceful 1oo2 Bumpless Degradation *)
IF NOT bGauge_Degraded_ChA AND NOT bGauge_Degraded_ChB AND NOT bGauge_Degraded_ChC THEN
    (* Pure 3-Channel Healthy: Exact Median Selection *)
    IF (rThicknessGauge_Raw_ChA >= rThicknessGauge_Raw_ChB AND rThicknessGauge_Raw_ChA <= rThicknessGauge_Raw_ChC)
       OR (rThicknessGauge_Raw_ChA >= rThicknessGauge_Raw_ChC AND rThicknessGauge_Raw_ChA <= rThicknessGauge_Raw_ChB) THEN
        rThickness_Voted := rThicknessGauge_Raw_ChA;
    ELSIF (rThicknessGauge_Raw_ChB >= rThicknessGauge_Raw_ChA AND rThicknessGauge_Raw_ChB <= rThicknessGauge_Raw_ChC)
       OR (rThicknessGauge_Raw_ChB >= rThicknessGauge_Raw_ChC AND rThicknessGauge_Raw_ChB <= rThicknessGauge_Raw_ChA) THEN
        rThickness_Voted := rThicknessGauge_Raw_ChB;
    ELSE
        rThickness_Voted := rThicknessGauge_Raw_ChC;
    END_IF;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFFF0) OR 16#00000003; (* Full 2oo3 TMR healthy *)
ELSIF bGauge_Degraded_ChA AND NOT bGauge_Degraded_ChB AND NOT bGauge_Degraded_ChC THEN
    (* Degraded 1oo2 Mode: Average of B and C *)
    rThickness_Voted := (rThicknessGauge_Raw_ChB + rThicknessGauge_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFFF0) OR 16#00000002; (* Degraded 1oo2 Mode BC *)
ELSIF bGauge_Degraded_ChB AND NOT bGauge_Degraded_ChA AND NOT bGauge_Degraded_ChC THEN
    (* Degraded 1oo2 Mode: Average of A and C *)
    rThickness_Voted := (rThicknessGauge_Raw_ChA + rThicknessGauge_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFFF0) OR 16#00000002; (* Degraded 1oo2 Mode AC *)
ELSIF bGauge_Degraded_ChC AND NOT bGauge_Degraded_ChA AND NOT bGauge_Degraded_ChB THEN
    (* Degraded 1oo2 Mode: Average of A and B *)
    rThickness_Voted := (rThicknessGauge_Raw_ChA + rThicknessGauge_Raw_ChB) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFFF0) OR 16#00000002; (* Degraded 1oo2 Mode AB *)
ELSIF NOT bGauge_Degraded_ChA THEN
    (* Single Channel Fallback: ChA only *)
    rThickness_Voted := rThicknessGauge_Raw_ChA;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFFF0) OR 16#00000001; (* Degraded 1oo1 Mode A *)
ELSIF NOT bGauge_Degraded_ChB THEN
    (* Single Channel Fallback: ChB only *)
    rThickness_Voted := rThicknessGauge_Raw_ChB;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFFF0) OR 16#00000001; (* Degraded 1oo1 Mode B *)
ELSIF NOT bGauge_Degraded_ChC THEN
    (* Single Channel Fallback: ChC only *)
    rThickness_Voted := rThicknessGauge_Raw_ChC;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFFF0) OR 16#00000001; (* Degraded 1oo1 Mode C *)
ELSE
    (* Total Gauge Triad Failure: Hold Last Valid Recipe Setpoint *)
    rThickness_Voted := rNominalFilmThickness_SP;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFFF0) OR 16#00000000; (* Complete Failure *)
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; (* Bit 3: All Thickness Gauges Failed *)
END_IF;

(* ==================================================================================== *)
(* TRIAD 2: IBC ULTRASONIC BUBBLE DIAMETER TRANSDUCERS (3x 120-DEG) 2oo3 TMR ARBITRATION *)
(* ==================================================================================== *)
tonDiscrepancy_IBC_AB(
    IN := (ABS(rIBC_Diameter_Raw_ChA - rIBC_Diameter_Raw_ChB) > rIbcMaxDeltaThreshold)
          AND bIBC_Transducer_Valid_ChA AND bIBC_Transducer_Valid_ChB,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_IBC_BC(
    IN := (ABS(rIBC_Diameter_Raw_ChB - rIBC_Diameter_Raw_ChC) > rIbcMaxDeltaThreshold)
          AND bIBC_Transducer_Valid_ChB AND bIBC_Transducer_Valid_ChC,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_IBC_CA(
    IN := (ABS(rIBC_Diameter_Raw_ChC - rIBC_Diameter_Raw_ChA) > rIbcMaxDeltaThreshold)
          AND bIBC_Transducer_Valid_ChC AND bIBC_Transducer_Valid_ChA,
    PT := tDiscrepancyTimeThreshold);

IF tonDiscrepancy_IBC_AB.Q AND tonDiscrepancy_IBC_CA.Q THEN
    bIBC_Degraded_ChA := TRUE; (* ChA isolated *)
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; (* Bit 4: IBC Sensor ChA Fault *)
ELSIF tonDiscrepancy_IBC_AB.Q AND tonDiscrepancy_IBC_BC.Q THEN
    bIBC_Degraded_ChB := TRUE; (* ChB isolated *)
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; (* Bit 5: IBC Sensor ChB Fault *)
ELSIF tonDiscrepancy_IBC_BC.Q AND tonDiscrepancy_IBC_CA.Q THEN
    bIBC_Degraded_ChC := TRUE; (* ChC isolated *)
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; (* Bit 6: IBC Sensor ChC Fault *)
END_IF;

IF NOT bIBC_Transducer_Valid_ChA THEN bIBC_Degraded_ChA := TRUE; END_IF;
IF NOT bIBC_Transducer_Valid_ChB THEN bIBC_Degraded_ChB := TRUE; END_IF;
IF NOT bIBC_Transducer_Valid_ChC THEN bIBC_Degraded_ChC := TRUE; END_IF;

IF NOT bIBC_Degraded_ChA AND NOT bIBC_Degraded_ChB AND NOT bIBC_Degraded_ChC THEN
    (* Median Selection across 3 120-degree Ultrasonic Heads *)
    IF (rIBC_Diameter_Raw_ChA >= rIBC_Diameter_Raw_ChB AND rIBC_Diameter_Raw_ChA <= rIBC_Diameter_Raw_ChC)
       OR (rIBC_Diameter_Raw_ChA >= rIBC_Diameter_Raw_ChC AND rIBC_Diameter_Raw_ChA <= rIBC_Diameter_Raw_ChB) THEN
        rIBC_Diameter_Voted := rIBC_Diameter_Raw_ChA;
    ELSIF (rIBC_Diameter_Raw_ChB >= rIBC_Diameter_Raw_ChA AND rIBC_Diameter_Raw_ChB <= rIBC_Diameter_Raw_ChC)
       OR (rIBC_Diameter_Raw_ChB >= rIBC_Diameter_Raw_ChC AND rIBC_Diameter_Raw_ChB <= rIBC_Diameter_Raw_ChA) THEN
        rIBC_Diameter_Voted := rIBC_Diameter_Raw_ChB;
    ELSE
        rIBC_Diameter_Voted := rIBC_Diameter_Raw_ChC;
    END_IF;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFF0F) OR 16#00000030; (* IBC 2oo3 healthy *)
ELSIF bIBC_Degraded_ChA AND NOT bIBC_Degraded_ChB AND NOT bIBC_Degraded_ChC THEN
    rIBC_Diameter_Voted := (rIBC_Diameter_Raw_ChB + rIBC_Diameter_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFF0F) OR 16#00000020;
ELSIF bIBC_Degraded_ChB AND NOT bIBC_Degraded_ChA AND NOT bIBC_Degraded_ChC THEN
    rIBC_Diameter_Voted := (rIBC_Diameter_Raw_ChA + rIBC_Diameter_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFF0F) OR 16#00000020;
ELSIF bIBC_Degraded_ChC AND NOT bIBC_Degraded_ChA AND NOT bIBC_Degraded_ChB THEN
    rIBC_Diameter_Voted := (rIBC_Diameter_Raw_ChA + rIBC_Diameter_Raw_ChB) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFF0F) OR 16#00000020;
ELSIF NOT bIBC_Degraded_ChA THEN
    rIBC_Diameter_Voted := rIBC_Diameter_Raw_ChA;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFF0F) OR 16#00000010;
ELSIF NOT bIBC_Degraded_ChB THEN
    rIBC_Diameter_Voted := rIBC_Diameter_Raw_ChB;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFF0F) OR 16#00000010;
ELSIF NOT bIBC_Degraded_ChC THEN
    rIBC_Diameter_Voted := rIBC_Diameter_Raw_ChC;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFF0F) OR 16#00000010;
ELSE
    rIBC_Diameter_Voted := rBubbleDiameter_SP;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFFFF0F) OR 16#00000000;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; (* Bit 7: All IBC Transducers Failed *)
END_IF;

(* ==================================================================================== *)
(* TRIAD 3: FROST-LINE OPTICAL/INFRARED PYROMETERS (3x OPTICAL HEADS) 2oo3 ARBITRATION *)
(* ==================================================================================== *)
tonDiscrepancy_FLH_AB(
    IN := (ABS(rFLH_Sensor_Raw_ChA - rFLH_Sensor_Raw_ChB) > rFlhMaxDeltaThreshold)
          AND bFLH_Sensor_Valid_ChA AND bFLH_Sensor_Valid_ChB,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_FLH_BC(
    IN := (ABS(rFLH_Sensor_Raw_ChB - rFLH_Sensor_Raw_ChC) > rFlhMaxDeltaThreshold)
          AND bFLH_Sensor_Valid_ChB AND bFLH_Sensor_Valid_ChC,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_FLH_CA(
    IN := (ABS(rFLH_Sensor_Raw_ChC - rFLH_Sensor_Raw_ChA) > rFlhMaxDeltaThreshold)
          AND bFLH_Sensor_Valid_ChC AND bFLH_Sensor_Valid_ChA,
    PT := tDiscrepancyTimeThreshold);

IF tonDiscrepancy_FLH_AB.Q AND tonDiscrepancy_FLH_CA.Q THEN
    bFLH_Degraded_ChA := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000100; (* Bit 8: FLH Optical ChA Fault *)
ELSIF tonDiscrepancy_FLH_AB.Q AND tonDiscrepancy_FLH_BC.Q THEN
    bFLH_Degraded_ChB := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000200; (* Bit 9: FLH Optical ChB Fault *)
ELSIF tonDiscrepancy_FLH_BC.Q AND tonDiscrepancy_FLH_CA.Q THEN
    bFLH_Degraded_ChC := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000400; (* Bit 10: FLH Optical ChC Fault *)
END_IF;

IF NOT bFLH_Sensor_Valid_ChA THEN bFLH_Degraded_ChA := TRUE; END_IF;
IF NOT bFLH_Sensor_Valid_ChB THEN bFLH_Degraded_ChB := TRUE; END_IF;
IF NOT bFLH_Sensor_Valid_ChC THEN bFLH_Degraded_ChC := TRUE; END_IF;

IF NOT bFLH_Degraded_ChA AND NOT bFLH_Degraded_ChB AND NOT bFLH_Degraded_ChC THEN
    IF (rFLH_Sensor_Raw_ChA >= rFLH_Sensor_Raw_ChB AND rFLH_Sensor_Raw_ChA <= rFLH_Sensor_Raw_ChC)
       OR (rFLH_Sensor_Raw_ChA >= rFLH_Sensor_Raw_ChC AND rFLH_Sensor_Raw_ChA <= rFLH_Sensor_Raw_ChB) THEN
        rFLH_Voted := rFLH_Sensor_Raw_ChA;
    ELSIF (rFLH_Sensor_Raw_ChB >= rFLH_Sensor_Raw_ChA AND rFLH_Sensor_Raw_ChB <= rFLH_Sensor_Raw_ChC)
       OR (rFLH_Sensor_Raw_ChB >= rFLH_Sensor_Raw_ChC AND rFLH_Sensor_Raw_ChB <= rFLH_Sensor_Raw_ChA) THEN
        rFLH_Voted := rFLH_Sensor_Raw_ChB;
    ELSE
        rFLH_Voted := rFLH_Sensor_Raw_ChC;
    END_IF;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFF0FFF) OR 16#00000300; (* FLH 2oo3 healthy *)
ELSIF bFLH_Degraded_ChA AND NOT bFLH_Degraded_ChB AND NOT bFLH_Degraded_ChC THEN
    rFLH_Voted := (rFLH_Sensor_Raw_ChB + rFLH_Sensor_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFF0FFF) OR 16#00000200;
ELSIF bFLH_Degraded_ChB AND NOT bFLH_Degraded_ChA AND NOT bFLH_Degraded_ChC THEN
    rFLH_Voted := (rFLH_Sensor_Raw_ChA + rFLH_Sensor_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFF0FFF) OR 16#00000200;
ELSIF bFLH_Degraded_ChC AND NOT bFLH_Degraded_ChA AND NOT bFLH_Degraded_ChB THEN
    rFLH_Voted := (rFLH_Sensor_Raw_ChA + rFLH_Sensor_Raw_ChB) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFF0FFF) OR 16#00000200;
ELSIF NOT bFLH_Degraded_ChA THEN
    rFLH_Voted := rFLH_Sensor_Raw_ChA;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFF0FFF) OR 16#00000100;
ELSIF NOT bFLH_Degraded_ChB THEN
    rFLH_Voted := rFLH_Sensor_Raw_ChB;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFF0FFF) OR 16#00000100;
ELSIF NOT bFLH_Degraded_ChC THEN
    rFLH_Voted := rFLH_Sensor_Raw_ChC;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFF0FFF) OR 16#00000100;
ELSE
    rFLH_Voted := rFrostLineHeight_SP;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFFF0FFF) OR 16#00000000;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00000800; (* Bit 11: All FLH Sensors Failed *)
END_IF;

(* ==================================================================================== *)
(* TRIAD 4: CIRCULAR DIE MELT PRESSURE TRANSMITTERS (3x PIEZO HEADS) 2oo3 ARBITRATION *)
(* ==================================================================================== *)
tonDiscrepancy_DieP_AB(
    IN := (ABS(rDieMeltPressure_Raw_ChA - rDieMeltPressure_Raw_ChB) > rDiePMaxDeltaThreshold)
          AND bDiePressure_Valid_ChA AND bDiePressure_Valid_ChB,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_DieP_BC(
    IN := (ABS(rDieMeltPressure_Raw_ChB - rDieMeltPressure_Raw_ChC) > rDiePMaxDeltaThreshold)
          AND bDiePressure_Valid_ChB AND bDiePressure_Valid_ChC,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_DieP_CA(
    IN := (ABS(rDieMeltPressure_Raw_ChC - rDieMeltPressure_Raw_ChA) > rDiePMaxDeltaThreshold)
          AND bDiePressure_Valid_ChC AND bDiePressure_Valid_ChA,
    PT := tDiscrepancyTimeThreshold);

IF tonDiscrepancy_DieP_AB.Q AND tonDiscrepancy_DieP_CA.Q THEN
    bDieP_Degraded_ChA := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00001000; (* Bit 12: Die Pressure ChA Fault *)
ELSIF tonDiscrepancy_DieP_AB.Q AND tonDiscrepancy_DieP_BC.Q THEN
    bDieP_Degraded_ChB := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00002000; (* Bit 13: Die Pressure ChB Fault *)
ELSIF tonDiscrepancy_DieP_BC.Q AND tonDiscrepancy_DieP_CA.Q THEN
    bDieP_Degraded_ChC := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00004000; (* Bit 14: Die Pressure ChC Fault *)
END_IF;

IF NOT bDiePressure_Valid_ChA THEN bDieP_Degraded_ChA := TRUE; END_IF;
IF NOT bDiePressure_Valid_ChB THEN bDieP_Degraded_ChB := TRUE; END_IF;
IF NOT bDiePressure_Valid_ChC THEN bDieP_Degraded_ChC := TRUE; END_IF;

IF NOT bDieP_Degraded_ChA AND NOT bDieP_Degraded_ChB AND NOT bDieP_Degraded_ChC THEN
    IF (rDieMeltPressure_Raw_ChA >= rDieMeltPressure_Raw_ChB AND rDieMeltPressure_Raw_ChA <= rDieMeltPressure_Raw_ChC)
       OR (rDieMeltPressure_Raw_ChA >= rDieMeltPressure_Raw_ChC AND rDieMeltPressure_Raw_ChA <= rDieMeltPressure_Raw_ChB) THEN
        rDiePressure_Voted := rDieMeltPressure_Raw_ChA;
    ELSIF (rDieMeltPressure_Raw_ChB >= rDieMeltPressure_Raw_ChA AND rDieMeltPressure_Raw_ChB <= rDieMeltPressure_Raw_ChC)
       OR (rDieMeltPressure_Raw_ChB >= rDieMeltPressure_Raw_ChC AND rDieMeltPressure_Raw_ChB <= rDieMeltPressure_Raw_ChA) THEN
        rDiePressure_Voted := rDieMeltPressure_Raw_ChB;
    ELSE
        rDiePressure_Voted := rDieMeltPressure_Raw_ChC;
    END_IF;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFF0FFFF) OR 16#00030000; (* Die P 2oo3 healthy *)
ELSIF bDieP_Degraded_ChA AND NOT bDieP_Degraded_ChB AND NOT bDieP_Degraded_ChC THEN
    rDiePressure_Voted := (rDieMeltPressure_Raw_ChB + rDieMeltPressure_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFF0FFFF) OR 16#00020000;
ELSIF bDieP_Degraded_ChB AND NOT bDieP_Degraded_ChA AND NOT bDieP_Degraded_ChC THEN
    rDiePressure_Voted := (rDieMeltPressure_Raw_ChA + rDieMeltPressure_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFF0FFFF) OR 16#00020000;
ELSIF bDieP_Degraded_ChC AND NOT bDieP_Degraded_ChA AND NOT bDieP_Degraded_ChB THEN
    rDiePressure_Voted := (rDieMeltPressure_Raw_ChA + rDieMeltPressure_Raw_ChB) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFF0FFFF) OR 16#00020000;
ELSIF NOT bDieP_Degraded_ChA THEN
    rDiePressure_Voted := rDieMeltPressure_Raw_ChA;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFF0FFFF) OR 16#00010000;
ELSIF NOT bDieP_Degraded_ChB THEN
    rDiePressure_Voted := rDieMeltPressure_Raw_ChB;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFF0FFFF) OR 16#00010000;
ELSIF NOT bDieP_Degraded_ChC THEN
    rDiePressure_Voted := rDieMeltPressure_Raw_ChC;
    dwStatusWord2 := (dwStatusWord2 AND 16#FFF0FFFF) OR 16#00010000;
ELSE
    rDiePressure_Voted := 285.0; (* Failsafe die pressure estimate *)
    dwStatusWord2 := (dwStatusWord2 AND 16#FFF0FFFF) OR 16#00000000;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00008000; (* Bit 15: All Die Pressure Sensors Failed *)
END_IF;

(* ==================================================================================== *)
(* TRIAD 5: DUAL-LIP BLOWER HEADER STATIC PRESSURE (3x TRANSMITTERS) 2oo3 ARBITRATION *)
(* ==================================================================================== *)
tonDiscrepancy_BlowerP_AB(
    IN := (ABS(rBlowerHeaderPress_Raw_ChA - rBlowerHeaderPress_Raw_ChB) > rBlowerPMaxDeltaThreshold)
          AND bBlowerPress_Valid_ChA AND bBlowerPress_Valid_ChB,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_BlowerP_BC(
    IN := (ABS(rBlowerHeaderPress_Raw_ChB - rBlowerHeaderPress_Raw_ChC) > rBlowerPMaxDeltaThreshold)
          AND bBlowerPress_Valid_ChB AND bBlowerPress_Valid_ChC,
    PT := tDiscrepancyTimeThreshold);

tonDiscrepancy_BlowerP_CA(
    IN := (ABS(rBlowerHeaderPress_Raw_ChC - rBlowerHeaderPress_Raw_ChA) > rBlowerPMaxDeltaThreshold)
          AND bBlowerPress_Valid_ChC AND bBlowerPress_Valid_ChA,
    PT := tDiscrepancyTimeThreshold);

IF tonDiscrepancy_BlowerP_AB.Q AND tonDiscrepancy_BlowerP_CA.Q THEN
    bBlowerP_Degraded_ChA := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00010000; (* Bit 16: Blower Header Press ChA Fault *)
ELSIF tonDiscrepancy_BlowerP_AB.Q AND tonDiscrepancy_BlowerP_BC.Q THEN
    bBlowerP_Degraded_ChB := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00020000; (* Bit 17: Blower Header Press ChB Fault *)
ELSIF tonDiscrepancy_BlowerP_BC.Q AND tonDiscrepancy_BlowerP_CA.Q THEN
    bBlowerP_Degraded_ChC := TRUE;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00040000; (* Bit 18: Blower Header Press ChC Fault *)
END_IF;

IF NOT bBlowerPress_Valid_ChA THEN bBlowerP_Degraded_ChA := TRUE; END_IF;
IF NOT bBlowerPress_Valid_ChB THEN bBlowerP_Degraded_ChB := TRUE; END_IF;
IF NOT bBlowerPress_Valid_ChC THEN bBlowerP_Degraded_ChC := TRUE; END_IF;

IF NOT bBlowerP_Degraded_ChA AND NOT bBlowerP_Degraded_ChB AND NOT bBlowerP_Degraded_ChC THEN
    IF (rBlowerHeaderPress_Raw_ChA >= rBlowerHeaderPress_Raw_ChB AND rBlowerHeaderPress_Raw_ChA <= rBlowerHeaderPress_Raw_ChC)
       OR (rBlowerHeaderPress_Raw_ChA >= rBlowerHeaderPress_Raw_ChC AND rBlowerHeaderPress_Raw_ChA <= rBlowerHeaderPress_Raw_ChB) THEN
        rBlowerPress_Voted := rBlowerHeaderPress_Raw_ChA;
    ELSIF (rBlowerHeaderPress_Raw_ChB >= rBlowerHeaderPress_Raw_ChA AND rBlowerHeaderPress_Raw_ChB <= rBlowerHeaderPress_Raw_ChC)
       OR (rBlowerHeaderPress_Raw_ChB >= rBlowerHeaderPress_Raw_ChC AND rBlowerHeaderPress_Raw_ChB <= rBlowerHeaderPress_Raw_ChA) THEN
        rBlowerPress_Voted := rBlowerHeaderPress_Raw_ChB;
    ELSE
        rBlowerPress_Voted := rBlowerHeaderPress_Raw_ChC;
    END_IF;
    dwStatusWord2 := (dwStatusWord2 AND 16#FF0FFFFF) OR 16#00300000; (* Blower P 2oo3 healthy *)
ELSIF bBlowerP_Degraded_ChA AND NOT bBlowerP_Degraded_ChB AND NOT bBlowerP_Degraded_ChC THEN
    rBlowerPress_Voted := (rBlowerHeaderPress_Raw_ChB + rBlowerHeaderPress_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FF0FFFFF) OR 16#00200000;
ELSIF bBlowerP_Degraded_ChB AND NOT bBlowerP_Degraded_ChA AND NOT bBlowerP_Degraded_ChC THEN
    rBlowerPress_Voted := (rBlowerHeaderPress_Raw_ChA + rBlowerHeaderPress_Raw_ChC) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FF0FFFFF) OR 16#00200000;
ELSIF bBlowerP_Degraded_ChC AND NOT bBlowerP_Degraded_ChA AND NOT bBlowerP_Degraded_ChB THEN
    rBlowerPress_Voted := (rBlowerHeaderPress_Raw_ChA + rBlowerHeaderPress_Raw_ChB) * 0.5;
    dwStatusWord2 := (dwStatusWord2 AND 16#FF0FFFFF) OR 16#00200000;
ELSIF NOT bBlowerP_Degraded_ChA THEN
    rBlowerPress_Voted := rBlowerHeaderPress_Raw_ChA;
    dwStatusWord2 := (dwStatusWord2 AND 16#FF0FFFFF) OR 16#00100000;
ELSIF NOT bBlowerP_Degraded_ChB THEN
    rBlowerPress_Voted := rBlowerHeaderPress_Raw_ChB;
    dwStatusWord2 := (dwStatusWord2 AND 16#FF0FFFFF) OR 16#00100000;
ELSIF NOT bBlowerP_Degraded_ChC THEN
    rBlowerPress_Voted := rBlowerHeaderPress_Raw_ChC;
    dwStatusWord2 := (dwStatusWord2 AND 16#FF0FFFFF) OR 16#00100000;
ELSE
    rBlowerPress_Voted := 4250.0; (* Failsafe static differential pressure *)
    dwStatusWord2 := (dwStatusWord2 AND 16#FF0FFFFF) OR 16#00000000;
    dwAlarmWord5 := dwAlarmWord5 OR 16#00080000; (* Bit 19: All Blower Header Sensors Failed *)
END_IF;


(*
====================================================================================================
 PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & VISCOELASTIC RHEOLOGY
 UPPER-CONVECTED MAXWELL / PHAN-THIEN-TANNER (PTT) RHEOLOGY & PEARSON CRYSTALLIZATION KINETICS
====================================================================================================
*)

(* --- Assemble Primary Physical Control Input Vector u[k] (5-Element Array) --- *)
aControlInputVector_u[1] := rAirRingSupplyBlower_Cmd_Pct;      (* u1: Air ring blower command [0..100 %] *)
aControlInputVector_u[2] := rIBC_SupplyBlower_Cmd_Pct;         (* u2: IBC supply blower command [0..100 %] *)
aControlInputVector_u[3] := rIBC_ExhaustBlower_Cmd_Pct;        (* u3: IBC exhaust blower command [0..100 %] *)
aControlInputVector_u[4] := rHaulOffSpeed_Cmd_m_min;           (* u4: Haul-off linear speed [m/min] *)
aControlInputVector_u[5] := rCollapsingFrameNipPneumatic_bar;  (* u5: Nip clamping pressure [bar] *)

(* ==================================================================================== *)
(* 1. 9-LAYER CO-EXTRUSION MASS BALANCE & INTERFACIAL RHEOLOGY OBSERVER                 *)
(* ==================================================================================== *)
(* Sum total actual polymer throughput across 9 independent extruders *)
rTotalThroughputActual_kg_h := rExtruderA_Flow_kg_h + rExtruderB_Flow_kg_h + rExtruderC_Flow_kg_h
                             + rExtruderD_Flow_kg_h + rExtruderE_Flow_kg_h + rExtruderF_Flow_kg_h
                             + rExtruderG_Flow_kg_h + rExtruderH_Flow_kg_h + rExtruderI_Flow_kg_h;
IF rTotalThroughputActual_kg_h < 100.0 THEN rTotalThroughputActual_kg_h := 100.0; END_IF; (* Clamping *)

(* Calculate actual dynamic mass fraction percentage per individual polymer layer *)
rLayerRatioActual_A_Pct := (rExtruderA_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;
rLayerRatioActual_B_Pct := (rExtruderB_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;
rLayerRatioActual_C_Pct := (rExtruderC_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;
rLayerRatioActual_D_Pct := (rExtruderD_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;
rLayerRatioActual_E_Pct := (rExtruderE_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;
rLayerRatioActual_F_Pct := (rExtruderF_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;
rLayerRatioActual_G_Pct := (rExtruderG_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;
rLayerRatioActual_H_Pct := (rExtruderH_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;
rLayerRatioActual_I_Pct := (rExtruderI_Flow_kg_h / rTotalThroughputActual_kg_h) * 100.0;

(* Compute individual microscopic layer thicknesses from voted capacitive total thickness *)
rLayerThicknessActual_A_um := rThickness_Voted * (rLayerRatioActual_A_Pct / 100.0) * (922.0 / 918.0); (* Layer A: mLLDPE skin *)
rLayerThicknessActual_B_um := rThickness_Voted * (rLayerRatioActual_B_Pct / 100.0) * (922.0 / 920.0); (* Layer B: Tie outer *)
rLayerThicknessActual_C_um := rThickness_Voted * (rLayerRatioActual_C_Pct / 100.0) * (922.0 / 1140.0); (* Layer C: PA-6 barrier *)
rLayerThicknessActual_D_um := rThickness_Voted * (rLayerRatioActual_D_Pct / 100.0) * (922.0 / 1190.0); (* Layer D: EVOH barrier *)
rLayerThicknessActual_E_um := rThickness_Voted * (rLayerRatioActual_E_Pct / 100.0) * (922.0 / 1140.0); (* Layer E: PA-6 barrier *)
rLayerThicknessActual_F_um := rThickness_Voted * (rLayerRatioActual_F_Pct / 100.0) * (922.0 / 920.0); (* Layer F: Tie inner *)
rLayerThicknessActual_G_um := rThickness_Voted * (rLayerRatioActual_G_Pct / 100.0) * (922.0 / 922.0); (* Layer G: mLLDPE core *)
rLayerThicknessActual_H_um := rThickness_Voted * (rLayerRatioActual_H_Pct / 100.0) * (922.0 / 923.0); (* Layer H: LDPE sub-skin *)
rLayerThicknessActual_I_um := rThickness_Voted * (rLayerRatioActual_I_Pct / 100.0) * (922.0 / 918.0); (* Layer I: mLLDPE sealant *)

(* Interfacial Shear Stress at PA/EVOH and EVOH/PA critical barrier boundaries *)
(* tau_interface = (Delta_P_die / 2*L_die) * (y_interface - y_neutral) *)
rInterfacialShearStress_CD_Pa := (rDiePressure_Voted * 1.0E5 / 0.35) * (0.00035 * ABS(rMeltPressure_ExtC - rMeltPressure_ExtD) / 285.0);
rInterfacialShearStress_DE_Pa := (rDiePressure_Voted * 1.0E5 / 0.35) * (0.00035 * ABS(rMeltPressure_ExtD - rMeltPressure_ExtE) / 285.0);

(* ==================================================================================== *)
(* 2. NON-ISOTHERMAL VISCOELASTIC EXTENSIONAL RHEOLOGY (PHAN-THIEN-TANNER CONSTITUTIVE) *)
(* ==================================================================================== *)
rTempMeltKelvin := rDieMeltTemp_Actual + 273.15;
rTempRefKelvin := 230.0 + 273.15; (* Reference temperature 230.0 deg C *)
IF rTempMeltKelvin < 373.15 THEN rTempMeltKelvin := 373.15; END_IF; (* Clamping against zero div *)

rArrheniusShiftFactor_aT := EXP((rPolymerActivationEnergy_Ea / rUniversalGasConst_R) * ((1.0 / rTempMeltKelvin) - (1.0 / rTempRefKelvin)));
rEffectiveMeltViscosity := rZeroShearViscosityEta0 * rArrheniusShiftFactor_aT;

(* Compute membrane axial and circumferential Hencky strain rates between die lip and frost line *)
IF rFLH_Voted > 100.0 THEN
    rHenckyStrainRate_Axial := ((rHaulOffActualSpeed / 60.0) - (rTotalThroughput_SP / (rPolymerMeltDensity_kg_m3 * 3600.0 * 0.0035))) / (rFLH_Voted * 0.001);
ELSE
    rHenckyStrainRate_Axial := 0.25; (* Clamping during start-up *)
END_IF;

rHenckyStrainRate_Circum := ((rIBC_Diameter_Voted - 400.0) / 400.0) * (rHenckyStrainRate_Axial * 0.5);

(* Phan-Thien-Tanner Extensional Hardening / Thinning Approximation *)
rPttStressTraceFactor := 1.0 + (2.0 * rPttExtensionalEpsilon * rRelaxationTimeLambda_s * rHenckyStrainRate_Axial);
rTroutonRatio_Tr := 3.0 * (rPttStressTraceFactor / (1.0 + (rRelaxationTimeLambda_s * rHenckyStrainRate_Axial * 0.65)));
rTransientExtensionalVisc := rEffectiveMeltViscosity * rTroutonRatio_Tr;
IF rTransientExtensionalVisc < 1000.0 THEN rTransientExtensionalVisc := 1000.0; END_IF;
IF rTransientExtensionalVisc > 50000.0 THEN rTransientExtensionalVisc := 50000.0; END_IF;

(* ==================================================================================== *)
(* 3. PEARSON CRYSTALLIZATION PHASE-CHANGE KINETICS & FROST-LINE THERMODYNAMICS        *)
(* ==================================================================================== *)
rAirCoolingHeatFlux_Outer := (rHeatTransferCoeff_UpperLip * (rDieMeltTemp_Actual - rAirRingSupplyTemp_Actual))
                           + (rHeatTransferCoeff_LowerLip * (rDieMeltTemp_Actual - (rAirRingSupplyTemp_Actual + 2.5)));

rAirCoolingHeatFlux_Inner := 115.0 * (rDieMeltTemp_Actual - rIBC_SupplyTemp_Actual);
rTotalHeatTransferRate := rAirCoolingHeatFlux_Outer + rAirCoolingHeatFlux_Inner;

rCrystTempDelta := rDieMeltTemp_Actual - 118.0;
rKineticRateConstant_K := 0.85 * EXP(-2.772588 * (rCrystTempDelta * rCrystTempDelta) / 324.0);
rCrystallizationRate_dAlpha_dt := rKineticRateConstant_K * (1.0 - 0.45); (* Mid-crystallization zone *)

rFrostLineEquilibriumShift := (rTotalThroughput_SP * (rPolymerSpecificHeat_Cp * (rDieMeltTemp_Actual - 118.0) + rPolymerLatentHeatFusion_Hf))
                            / (3.14159 * (rIBC_Diameter_Voted * 0.001) * rTotalHeatTransferRate * 3.6);
IF rFrostLineEquilibriumShift < 250.0 THEN rFrostLineEquilibriumShift := 250.0; END_IF;
IF rFrostLineEquilibriumShift > 1500.0 THEN rFrostLineEquilibriumShift := 1500.0; END_IF;

(* ==================================================================================== *)
(* 4. AERODYNAMIC DUAL-LIP BERNOULLI SUCTION & IBC MASS FLOW BALANCE                    *)
(* ==================================================================================== *)
rAirDensityPlenum := 1.225 * (293.15 / (rAirRingSupplyTemp_Actual + 273.15));
rLipExitAirVelocity := SQRT(2.0 * ABS(rBlowerPress_Voted) / rAirDensityPlenum);
IF rLipExitAirVelocity < 5.0 THEN rLipExitAirVelocity := 5.0; END_IF;
IF rLipExitAirVelocity > 60.0 THEN rLipExitAirVelocity := 60.0; END_IF;

rLowerLipStabilizingSuction := 0.5 * rAirDensityPlenum * (rLipExitAirVelocity * rLipExitAirVelocity * 0.08);
rBernoulliSuctionDeltaP := rLowerLipStabilizingSuction;

rIBC_MassFlowSupply := (rIBC_SupplyAirFlow_SP / 3600.0) * (rAirDensityPlenum * (rIBC_SupplyBlower_Cmd_Pct / 100.0));
rIBC_MassFlowExhaust := (rIBC_ExhaustAirFlow_SP / 3600.0) * (rAirDensityPlenum * (rIBC_ExhaustBlower_Cmd_Pct / 100.0));
rIBC_NetMassBalanceDelta := rIBC_MassFlowSupply - rIBC_MassFlowExhaust;

(* ==================================================================================== *)
(* 5. 8x8 DISCRETE STATE-SPACE MATRIX PROPAGATION & LUENBERGER OBSERVER UPDATE          *)
(* ==================================================================================== *)
(* Fully unrolled state propagation equations: x_pred = A * x + B * u *)
aStateVector_xNext[1] := (mA[1, 1] * aStateVector_x[1]) + (mA[1, 2] * aStateVector_x[2]) + (mA[1, 3] * aStateVector_x[3]) + (mA[1, 4] * aStateVector_x[4]) + (mA[1, 5] * aStateVector_x[5]) + (mA[1, 6] * aStateVector_x[6]) + (mA[1, 7] * aStateVector_x[7]) + (mA[1, 8] * aStateVector_x[8])
                       + (mB[1, 1] * aControlInputVector_u[1]) + (mB[1, 2] * aControlInputVector_u[2]) + (mB[1, 3] * aControlInputVector_u[3]) + (mB[1, 4] * aControlInputVector_u[4]) + (mB[1, 5] * aControlInputVector_u[5]);

aStateVector_xNext[2] := (mA[2, 1] * aStateVector_x[1]) + (mA[2, 2] * aStateVector_x[2]) + (mA[2, 3] * aStateVector_x[3]) + (mA[2, 4] * aStateVector_x[4]) + (mA[2, 5] * aStateVector_x[5]) + (mA[2, 6] * aStateVector_x[6]) + (mA[2, 7] * aStateVector_x[7]) + (mA[2, 8] * aStateVector_x[8])
                       + (mB[2, 1] * aControlInputVector_u[1]) + (mB[2, 2] * aControlInputVector_u[2]) + (mB[2, 3] * aControlInputVector_u[3]) + (mB[2, 4] * aControlInputVector_u[4]) + (mB[2, 5] * aControlInputVector_u[5]);

aStateVector_xNext[3] := (mA[3, 1] * aStateVector_x[1]) + (mA[3, 2] * aStateVector_x[2]) + (mA[3, 3] * aStateVector_x[3]) + (mA[3, 4] * aStateVector_x[4]) + (mA[3, 5] * aStateVector_x[5]) + (mA[3, 6] * aStateVector_x[6]) + (mA[3, 7] * aStateVector_x[7]) + (mA[3, 8] * aStateVector_x[8])
                       + (mB[3, 1] * aControlInputVector_u[1]) + (mB[3, 2] * aControlInputVector_u[2]) + (mB[3, 3] * aControlInputVector_u[3]) + (mB[3, 4] * aControlInputVector_u[4]) + (mB[3, 5] * aControlInputVector_u[5]);

aStateVector_xNext[4] := (mA[4, 1] * aStateVector_x[1]) + (mA[4, 2] * aStateVector_x[2]) + (mA[4, 3] * aStateVector_x[3]) + (mA[4, 4] * aStateVector_x[4]) + (mA[4, 5] * aStateVector_x[5]) + (mA[4, 6] * aStateVector_x[6]) + (mA[4, 7] * aStateVector_x[7]) + (mA[4, 8] * aStateVector_x[8])
                       + (mB[4, 1] * aControlInputVector_u[1]) + (mB[4, 2] * aControlInputVector_u[2]) + (mB[4, 3] * aControlInputVector_u[3]) + (mB[4, 4] * aControlInputVector_u[4]) + (mB[4, 5] * aControlInputVector_u[5]);

aStateVector_xNext[5] := (mA[5, 1] * aStateVector_x[1]) + (mA[5, 2] * aStateVector_x[2]) + (mA[5, 3] * aStateVector_x[3]) + (mA[5, 4] * aStateVector_x[4]) + (mA[5, 5] * aStateVector_x[5]) + (mA[5, 6] * aStateVector_x[6]) + (mA[5, 7] * aStateVector_x[7]) + (mA[5, 8] * aStateVector_x[8])
                       + (mB[5, 1] * aControlInputVector_u[1]) + (mB[5, 2] * aControlInputVector_u[2]) + (mB[5, 3] * aControlInputVector_u[3]) + (mB[5, 4] * aControlInputVector_u[4]) + (mB[5, 5] * aControlInputVector_u[5]);

aStateVector_xNext[6] := (mA[6, 1] * aStateVector_x[1]) + (mA[6, 2] * aStateVector_x[2]) + (mA[6, 3] * aStateVector_x[3]) + (mA[6, 4] * aStateVector_x[4]) + (mA[6, 5] * aStateVector_x[5]) + (mA[6, 6] * aStateVector_x[6]) + (mA[6, 7] * aStateVector_x[7]) + (mA[6, 8] * aStateVector_x[8])
                       + (mB[6, 1] * aControlInputVector_u[1]) + (mB[6, 2] * aControlInputVector_u[2]) + (mB[6, 3] * aControlInputVector_u[3]) + (mB[6, 4] * aControlInputVector_u[4]) + (mB[6, 5] * aControlInputVector_u[5]);

aStateVector_xNext[7] := (mA[7, 1] * aStateVector_x[1]) + (mA[7, 2] * aStateVector_x[2]) + (mA[7, 3] * aStateVector_x[3]) + (mA[7, 4] * aStateVector_x[4]) + (mA[7, 5] * aStateVector_x[5]) + (mA[7, 6] * aStateVector_x[6]) + (mA[7, 7] * aStateVector_x[7]) + (mA[7, 8] * aStateVector_x[8])
                       + (mB[7, 1] * aControlInputVector_u[1]) + (mB[7, 2] * aControlInputVector_u[2]) + (mB[7, 3] * aControlInputVector_u[3]) + (mB[7, 4] * aControlInputVector_u[4]) + (mB[7, 5] * aControlInputVector_u[5]);

aStateVector_xNext[8] := (mA[8, 1] * aStateVector_x[1]) + (mA[8, 2] * aStateVector_x[2]) + (mA[8, 3] * aStateVector_x[3]) + (mA[8, 4] * aStateVector_x[4]) + (mA[8, 5] * aStateVector_x[5]) + (mA[8, 6] * aStateVector_x[6]) + (mA[8, 7] * aStateVector_x[7]) + (mA[8, 8] * aStateVector_x[8])
                       + (mB[8, 1] * aControlInputVector_u[1]) + (mB[8, 2] * aControlInputVector_u[2]) + (mB[8, 3] * aControlInputVector_u[3]) + (mB[8, 4] * aControlInputVector_u[4]) + (mB[8, 5] * aControlInputVector_u[5]);

(* Physical coupling adjustments *)
aStateVector_xNext[7] := (0.90 * aStateVector_xNext[7]) + (0.10 * rTransientExtensionalVisc);
aStateVector_xNext[4] := (0.92 * aStateVector_xNext[4]) + (0.08 * rFrostLineEquilibriumShift);
aStateVector_xNext[6] := (0.90 * aStateVector_xNext[6]) + (0.10 * rLipExitAirVelocity);

(* Output measurement assignment *)
aOutputVector_yMeas[1] := rThickness_Voted;
aOutputVector_yMeas[2] := rIBC_Diameter_Voted;
aOutputVector_yMeas[3] := rFLH_Voted;
aOutputVector_yMeas[4] := rDiePressure_Voted;
aOutputVector_yMeas[5] := rBlowerPress_Voted;

(* Unrolled estimated outputs y_est = C * x_pred + D * u *)
aOutputVector_yEst[1] := (mC[1, 1] * aStateVector_xNext[1]) + (mC[1, 2] * aStateVector_xNext[2]) + (mC[1, 3] * aStateVector_xNext[3]) + (mC[1, 4] * aStateVector_xNext[4]) + (mC[1, 5] * aStateVector_xNext[5]) + (mC[1, 6] * aStateVector_xNext[6]) + (mC[1, 7] * aStateVector_xNext[7]) + (mC[1, 8] * aStateVector_xNext[8]);
aOutputVector_yEst[2] := (mC[2, 1] * aStateVector_xNext[1]) + (mC[2, 2] * aStateVector_xNext[2]) + (mC[2, 3] * aStateVector_xNext[3]) + (mC[2, 4] * aStateVector_xNext[4]) + (mC[2, 5] * aStateVector_xNext[5]) + (mC[2, 6] * aStateVector_xNext[6]) + (mC[2, 7] * aStateVector_xNext[7]) + (mC[2, 8] * aStateVector_xNext[8]);
aOutputVector_yEst[3] := (mC[3, 1] * aStateVector_xNext[1]) + (mC[3, 2] * aStateVector_xNext[2]) + (mC[3, 3] * aStateVector_xNext[3]) + (mC[3, 4] * aStateVector_xNext[4]) + (mC[3, 5] * aStateVector_xNext[5]) + (mC[3, 6] * aStateVector_xNext[6]) + (mC[3, 7] * aStateVector_xNext[7]) + (mC[3, 8] * aStateVector_xNext[8]);
aOutputVector_yEst[4] := (mC[4, 1] * aStateVector_xNext[1]) + (mC[4, 2] * aStateVector_xNext[2]) + (mC[4, 3] * aStateVector_xNext[3]) + (mC[4, 4] * aStateVector_xNext[4]) + (mC[4, 5] * aStateVector_xNext[5]) + (mC[4, 6] * aStateVector_xNext[6]) + (mC[4, 7] * aStateVector_xNext[7]) + (mC[4, 8] * aStateVector_xNext[8]);
aOutputVector_yEst[5] := (mC[5, 1] * aStateVector_xNext[1]) + (mC[5, 2] * aStateVector_xNext[2]) + (mC[5, 3] * aStateVector_xNext[3]) + (mC[5, 4] * aStateVector_xNext[4]) + (mC[5, 5] * aStateVector_xNext[5]) + (mC[5, 6] * aStateVector_xNext[6]) + (mC[5, 7] * aStateVector_xNext[7]) + (mC[5, 8] * aStateVector_xNext[8]);

(* Innovation residuals *)
aInnovationVector_e[1] := aOutputVector_yMeas[1] - aOutputVector_yEst[1];
aInnovationVector_e[2] := aOutputVector_yMeas[2] - aOutputVector_yEst[2];
aInnovationVector_e[3] := aOutputVector_yMeas[3] - aOutputVector_yEst[3];
aInnovationVector_e[4] := aOutputVector_yMeas[4] - aOutputVector_yEst[4];
aInnovationVector_e[5] := aOutputVector_yMeas[5] - aOutputVector_yEst[5];

(* Unrolled observer innovation correction: x = x_pred + L * e *)
aStateVector_xNext[1] := aStateVector_xNext[1] + (mL_ObserverGain[1, 1] * aInnovationVector_e[1]) + (mL_ObserverGain[1, 2] * aInnovationVector_e[2]) + (mL_ObserverGain[1, 3] * aInnovationVector_e[3]) + (mL_ObserverGain[1, 4] * aInnovationVector_e[4]) + (mL_ObserverGain[1, 5] * aInnovationVector_e[5]);
aStateVector_xNext[2] := aStateVector_xNext[2] + (mL_ObserverGain[2, 1] * aInnovationVector_e[1]) + (mL_ObserverGain[2, 2] * aInnovationVector_e[2]) + (mL_ObserverGain[2, 3] * aInnovationVector_e[3]) + (mL_ObserverGain[2, 4] * aInnovationVector_e[4]) + (mL_ObserverGain[2, 5] * aInnovationVector_e[5]);
aStateVector_xNext[3] := aStateVector_xNext[3] + (mL_ObserverGain[3, 1] * aInnovationVector_e[1]) + (mL_ObserverGain[3, 2] * aInnovationVector_e[2]) + (mL_ObserverGain[3, 3] * aInnovationVector_e[3]) + (mL_ObserverGain[3, 4] * aInnovationVector_e[4]) + (mL_ObserverGain[3, 5] * aInnovationVector_e[5]);
aStateVector_xNext[4] := aStateVector_xNext[4] + (mL_ObserverGain[4, 1] * aInnovationVector_e[1]) + (mL_ObserverGain[4, 2] * aInnovationVector_e[2]) + (mL_ObserverGain[4, 3] * aInnovationVector_e[3]) + (mL_ObserverGain[4, 4] * aInnovationVector_e[4]) + (mL_ObserverGain[4, 5] * aInnovationVector_e[5]);
aStateVector_xNext[5] := aStateVector_xNext[5] + (mL_ObserverGain[5, 1] * aInnovationVector_e[1]) + (mL_ObserverGain[5, 2] * aInnovationVector_e[2]) + (mL_ObserverGain[5, 3] * aInnovationVector_e[3]) + (mL_ObserverGain[5, 4] * aInnovationVector_e[4]) + (mL_ObserverGain[5, 5] * aInnovationVector_e[5]);
aStateVector_xNext[6] := aStateVector_xNext[6] + (mL_ObserverGain[6, 1] * aInnovationVector_e[1]) + (mL_ObserverGain[6, 2] * aInnovationVector_e[2]) + (mL_ObserverGain[6, 3] * aInnovationVector_e[3]) + (mL_ObserverGain[6, 4] * aInnovationVector_e[4]) + (mL_ObserverGain[6, 5] * aInnovationVector_e[5]);
aStateVector_xNext[7] := aStateVector_xNext[7] + (mL_ObserverGain[7, 1] * aInnovationVector_e[1]) + (mL_ObserverGain[7, 2] * aInnovationVector_e[2]) + (mL_ObserverGain[7, 3] * aInnovationVector_e[3]) + (mL_ObserverGain[7, 4] * aInnovationVector_e[4]) + (mL_ObserverGain[7, 5] * aInnovationVector_e[5]);
aStateVector_xNext[8] := aStateVector_xNext[8] + (mL_ObserverGain[8, 1] * aInnovationVector_e[1]) + (mL_ObserverGain[8, 2] * aInnovationVector_e[2]) + (mL_ObserverGain[8, 3] * aInnovationVector_e[3]) + (mL_ObserverGain[8, 4] * aInnovationVector_e[4]) + (mL_ObserverGain[8, 5] * aInnovationVector_e[5]);

(* Physical State Value Clamping & Filtering *)
IF aStateVector_xNext[1] < 10.0 THEN aStateVector_xNext[1] := 10.0; END_IF;   (* Min film thickness 10 um *)
IF aStateVector_xNext[1] > 300.0 THEN aStateVector_xNext[1] := 300.0; END_IF; (* Max film thickness 300 um *)
IF aStateVector_xNext[2] < 0.001 THEN aStateVector_xNext[2] := 0.001; END_IF; (* Min variance *)
IF aStateVector_xNext[3] < 1.0 THEN aStateVector_xNext[3] := 1.0; END_IF;     (* Min bubble volume *)
IF aStateVector_xNext[4] < 200.0 THEN aStateVector_xNext[4] := 200.0; END_IF; (* Min frost line *)
IF aStateVector_xNext[4] > 1800.0 THEN aStateVector_xNext[4] := 1800.0; END_IF; (* Max frost line *)
IF aStateVector_xNext[5] < 5.0 THEN aStateVector_xNext[5] := 5.0; END_IF;     (* Min air temp *)
IF aStateVector_xNext[5] > 35.0 THEN aStateVector_xNext[5] := 35.0; END_IF;   (* Max air temp *)
IF aStateVector_xNext[6] < 2.0 THEN aStateVector_xNext[6] := 2.0; END_IF;     (* Min air velocity *)
IF aStateVector_xNext[7] < 500.0 THEN aStateVector_xNext[7] := 500.0; END_IF; (* Min melt viscosity *)
IF aStateVector_xNext[8] < 50.0 THEN aStateVector_xNext[8] := 50.0; END_IF;   (* Min web tension *)

(* Update Internal State Vector x[k] = x_corrected *)
aStateVector_x[1] := aStateVector_xNext[1];
aStateVector_x[2] := aStateVector_xNext[2];
aStateVector_x[3] := aStateVector_xNext[3];
aStateVector_x[4] := aStateVector_xNext[4];
aStateVector_x[5] := aStateVector_xNext[5];
aStateVector_x[6] := aStateVector_xNext[6];
aStateVector_x[7] := aStateVector_xNext[7];
aStateVector_x[8] := aStateVector_xNext[8];

(* Export Estimated State Outputs to Public Block Interface *)
rState_AvgThickness_Est          := aStateVector_x[1];
rState_ThicknessVariance_Est     := aStateVector_x[2];
rState_BubbleVolume_Est          := aStateVector_x[3];
rState_FrostLineHeight_Est       := aStateVector_x[4];
rState_AirRingSupplyTemp_Est     := aStateVector_x[5];
rState_CircumferentialAirVel_Est := aStateVector_x[6];
rState_ExtensionalViscosity_Est  := aStateVector_x[7];
rState_WebTension_Est            := aStateVector_x[8];


(*
====================================================================================================
 PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) & 360-SECTOR THERMAL PROFILER
 UNROLLED HORIZON N=8 ADJOINT COSTATE RECURSION, PROJECTED GRADIENT DESCENT & CD CONVOLUTION
====================================================================================================
*)

(* --- Define MPC Target Setpoint Vector x_sp --- *)
aDesiredState_x_SP[1] := rNominalFilmThickness_SP;      (* x1 target: Nominal thickness [um] *)
aDesiredState_x_SP[2] := 0.0;                           (* x2 target: Minimum profile variance [um2] *)
aDesiredState_x_SP[3] := 4.85 * (rBubbleDiameter_SP / 1200.0); (* x3 target: Scaled bubble volume [m3] *)
aDesiredState_x_SP[4] := rFrostLineHeight_SP;            (* x4 target: Frost line height [mm] *)
aDesiredState_x_SP[5] := rAirRingSupplyTemp_SP;          (* x5 target: Supply air temp [deg C] *)
aDesiredState_x_SP[6] := 22.4;                           (* x6 target: Baseline lip velocity [m/s] *)
aDesiredState_x_SP[7] := 14200.0;                        (* x7 target: Melt extensional viscosity [Pa*s] *)
aDesiredState_x_SP[8] := rWebTension_SP;                 (* x8 target: Web tension [N] *)

(* Seed Horizon Initial State x[0|k] from Current Observer State x[k] *)
FOR i := 1 TO 8 DO
    aStatePredTrajectory[0, i] := aStateVector_x[i];
END_FOR;

(* Seed Initial Control Guess Across Horizon from Current Commands *)
FOR kStep := 0 TO 7 DO
    aControlPredTrajectory[kStep, 1] := aControlInputVector_u[1];
    aControlPredTrajectory[kStep, 2] := aControlInputVector_u[2];
    aControlPredTrajectory[kStep, 3] := aControlInputVector_u[3];
    aControlPredTrajectory[kStep, 4] := aControlInputVector_u[4];
    aControlPredTrajectory[kStep, 5] := aControlInputVector_u[5];
END_FOR;

(* ==================================================================================== *)
(* 1. UNROLLED FORWARD STATE TRAJECTORY PROPAGATION (k = 0 TO 7 -> x[k+1])             *)
(* x[k+1] = A * x[k] + B * u[k]                                                        *)
(* ==================================================================================== *)
(* --- Prediction Horizon Step k = 0 -> x[1] --- *)
aStatePredTrajectory[1, 1] := (mA[1, 1] * aStatePredTrajectory[0, 1]) + (mA[1, 2] * aStatePredTrajectory[0, 2]) + (mA[1, 3] * aStatePredTrajectory[0, 3]) + (mA[1, 4] * aStatePredTrajectory[0, 4]) + (mA[1, 5] * aStatePredTrajectory[0, 5]) + (mA[1, 6] * aStatePredTrajectory[0, 6]) + (mA[1, 7] * aStatePredTrajectory[0, 7]) + (mA[1, 8] * aStatePredTrajectory[0, 8]) + (mB[1, 1] * aControlPredTrajectory[0, 1]) + (mB[1, 2] * aControlPredTrajectory[0, 2]) + (mB[1, 3] * aControlPredTrajectory[0, 3]) + (mB[1, 4] * aControlPredTrajectory[0, 4]) + (mB[1, 5] * aControlPredTrajectory[0, 5]);
aStatePredTrajectory[1, 2] := (mA[2, 1] * aStatePredTrajectory[0, 1]) + (mA[2, 2] * aStatePredTrajectory[0, 2]) + (mA[2, 3] * aStatePredTrajectory[0, 3]) + (mA[2, 4] * aStatePredTrajectory[0, 4]) + (mA[2, 5] * aStatePredTrajectory[0, 5]) + (mA[2, 6] * aStatePredTrajectory[0, 6]) + (mA[2, 7] * aStatePredTrajectory[0, 7]) + (mA[2, 8] * aStatePredTrajectory[0, 8]) + (mB[2, 1] * aControlPredTrajectory[0, 1]) + (mB[2, 2] * aControlPredTrajectory[0, 2]) + (mB[2, 3] * aControlPredTrajectory[0, 3]) + (mB[2, 4] * aControlPredTrajectory[0, 4]) + (mB[2, 5] * aControlPredTrajectory[0, 5]);
aStatePredTrajectory[1, 3] := (mA[3, 1] * aStatePredTrajectory[0, 1]) + (mA[3, 2] * aStatePredTrajectory[0, 2]) + (mA[3, 3] * aStatePredTrajectory[0, 3]) + (mA[3, 4] * aStatePredTrajectory[0, 4]) + (mA[3, 5] * aStatePredTrajectory[0, 5]) + (mA[3, 6] * aStatePredTrajectory[0, 6]) + (mA[3, 7] * aStatePredTrajectory[0, 7]) + (mA[3, 8] * aStatePredTrajectory[0, 8]) + (mB[3, 1] * aControlPredTrajectory[0, 1]) + (mB[3, 2] * aControlPredTrajectory[0, 2]) + (mB[3, 3] * aControlPredTrajectory[0, 3]) + (mB[3, 4] * aControlPredTrajectory[0, 4]) + (mB[3, 5] * aControlPredTrajectory[0, 5]);
aStatePredTrajectory[1, 4] := (mA[4, 1] * aStatePredTrajectory[0, 1]) + (mA[4, 2] * aStatePredTrajectory[0, 2]) + (mA[4, 3] * aStatePredTrajectory[0, 3]) + (mA[4, 4] * aStatePredTrajectory[0, 4]) + (mA[4, 5] * aStatePredTrajectory[0, 5]) + (mA[4, 6] * aStatePredTrajectory[0, 6]) + (mA[4, 7] * aStatePredTrajectory[0, 7]) + (mA[4, 8] * aStatePredTrajectory[0, 8]) + (mB[4, 1] * aControlPredTrajectory[0, 1]) + (mB[4, 2] * aControlPredTrajectory[0, 2]) + (mB[4, 3] * aControlPredTrajectory[0, 3]) + (mB[4, 4] * aControlPredTrajectory[0, 4]) + (mB[4, 5] * aControlPredTrajectory[0, 5]);
aStatePredTrajectory[1, 5] := (mA[5, 1] * aStatePredTrajectory[0, 1]) + (mA[5, 2] * aStatePredTrajectory[0, 2]) + (mA[5, 3] * aStatePredTrajectory[0, 3]) + (mA[5, 4] * aStatePredTrajectory[0, 4]) + (mA[5, 5] * aStatePredTrajectory[0, 5]) + (mA[5, 6] * aStatePredTrajectory[0, 6]) + (mA[5, 7] * aStatePredTrajectory[0, 7]) + (mA[5, 8] * aStatePredTrajectory[0, 8]) + (mB[5, 1] * aControlPredTrajectory[0, 1]) + (mB[5, 2] * aControlPredTrajectory[0, 2]) + (mB[5, 3] * aControlPredTrajectory[0, 3]) + (mB[5, 4] * aControlPredTrajectory[0, 4]) + (mB[5, 5] * aControlPredTrajectory[0, 5]);
aStatePredTrajectory[1, 6] := (mA[6, 1] * aStatePredTrajectory[0, 1]) + (mA[6, 2] * aStatePredTrajectory[0, 2]) + (mA[6, 3] * aStatePredTrajectory[0, 3]) + (mA[6, 4] * aStatePredTrajectory[0, 4]) + (mA[6, 5] * aStatePredTrajectory[0, 5]) + (mA[6, 6] * aStatePredTrajectory[0, 6]) + (mA[6, 7] * aStatePredTrajectory[0, 7]) + (mA[6, 8] * aStatePredTrajectory[0, 8]) + (mB[6, 1] * aControlPredTrajectory[0, 1]) + (mB[6, 2] * aControlPredTrajectory[0, 2]) + (mB[6, 3] * aControlPredTrajectory[0, 3]) + (mB[6, 4] * aControlPredTrajectory[0, 4]) + (mB[6, 5] * aControlPredTrajectory[0, 5]);
aStatePredTrajectory[1, 7] := (mA[7, 1] * aStatePredTrajectory[0, 1]) + (mA[7, 2] * aStatePredTrajectory[0, 2]) + (mA[7, 3] * aStatePredTrajectory[0, 3]) + (mA[7, 4] * aStatePredTrajectory[0, 4]) + (mA[7, 5] * aStatePredTrajectory[0, 5]) + (mA[7, 6] * aStatePredTrajectory[0, 6]) + (mA[7, 7] * aStatePredTrajectory[0, 7]) + (mA[7, 8] * aStatePredTrajectory[0, 8]) + (mB[7, 1] * aControlPredTrajectory[0, 1]) + (mB[7, 2] * aControlPredTrajectory[0, 2]) + (mB[7, 3] * aControlPredTrajectory[0, 3]) + (mB[7, 4] * aControlPredTrajectory[0, 4]) + (mB[7, 5] * aControlPredTrajectory[0, 5]);
aStatePredTrajectory[1, 8] := (mA[8, 1] * aStatePredTrajectory[0, 1]) + (mA[8, 2] * aStatePredTrajectory[0, 2]) + (mA[8, 3] * aStatePredTrajectory[0, 3]) + (mA[8, 4] * aStatePredTrajectory[0, 4]) + (mA[8, 5] * aStatePredTrajectory[0, 5]) + (mA[8, 6] * aStatePredTrajectory[0, 6]) + (mA[8, 7] * aStatePredTrajectory[0, 7]) + (mA[8, 8] * aStatePredTrajectory[0, 8]) + (mB[8, 1] * aControlPredTrajectory[0, 1]) + (mB[8, 2] * aControlPredTrajectory[0, 2]) + (mB[8, 3] * aControlPredTrajectory[0, 3]) + (mB[8, 4] * aControlPredTrajectory[0, 4]) + (mB[8, 5] * aControlPredTrajectory[0, 5]);

(* --- Prediction Horizon Step k = 1 -> x[2] --- *)
aStatePredTrajectory[2, 1] := (mA[1, 1] * aStatePredTrajectory[1, 1]) + (mA[1, 2] * aStatePredTrajectory[1, 2]) + (mA[1, 3] * aStatePredTrajectory[1, 3]) + (mA[1, 4] * aStatePredTrajectory[1, 4]) + (mA[1, 5] * aStatePredTrajectory[1, 5]) + (mA[1, 6] * aStatePredTrajectory[1, 6]) + (mA[1, 7] * aStatePredTrajectory[1, 7]) + (mA[1, 8] * aStatePredTrajectory[1, 8]) + (mB[1, 1] * aControlPredTrajectory[1, 1]) + (mB[1, 2] * aControlPredTrajectory[1, 2]) + (mB[1, 3] * aControlPredTrajectory[1, 3]) + (mB[1, 4] * aControlPredTrajectory[1, 4]) + (mB[1, 5] * aControlPredTrajectory[1, 5]);
aStatePredTrajectory[2, 2] := (mA[2, 1] * aStatePredTrajectory[1, 1]) + (mA[2, 2] * aStatePredTrajectory[1, 2]) + (mA[2, 3] * aStatePredTrajectory[1, 3]) + (mA[2, 4] * aStatePredTrajectory[1, 4]) + (mA[2, 5] * aStatePredTrajectory[1, 5]) + (mA[2, 6] * aStatePredTrajectory[1, 6]) + (mA[2, 7] * aStatePredTrajectory[1, 7]) + (mA[2, 8] * aStatePredTrajectory[1, 8]) + (mB[2, 1] * aControlPredTrajectory[1, 1]) + (mB[2, 2] * aControlPredTrajectory[1, 2]) + (mB[2, 3] * aControlPredTrajectory[1, 3]) + (mB[2, 4] * aControlPredTrajectory[1, 4]) + (mB[2, 5] * aControlPredTrajectory[1, 5]);
aStatePredTrajectory[2, 3] := (mA[3, 1] * aStatePredTrajectory[1, 1]) + (mA[3, 2] * aStatePredTrajectory[1, 2]) + (mA[3, 3] * aStatePredTrajectory[1, 3]) + (mA[3, 4] * aStatePredTrajectory[1, 4]) + (mA[3, 5] * aStatePredTrajectory[1, 5]) + (mA[3, 6] * aStatePredTrajectory[1, 6]) + (mA[3, 7] * aStatePredTrajectory[1, 7]) + (mA[3, 8] * aStatePredTrajectory[1, 8]) + (mB[3, 1] * aControlPredTrajectory[1, 1]) + (mB[3, 2] * aControlPredTrajectory[1, 2]) + (mB[3, 3] * aControlPredTrajectory[1, 3]) + (mB[3, 4] * aControlPredTrajectory[1, 4]) + (mB[3, 5] * aControlPredTrajectory[1, 5]);
aStatePredTrajectory[2, 4] := (mA[4, 1] * aStatePredTrajectory[1, 1]) + (mA[4, 2] * aStatePredTrajectory[1, 2]) + (mA[4, 3] * aStatePredTrajectory[1, 3]) + (mA[4, 4] * aStatePredTrajectory[1, 4]) + (mA[4, 5] * aStatePredTrajectory[1, 5]) + (mA[4, 6] * aStatePredTrajectory[1, 6]) + (mA[4, 7] * aStatePredTrajectory[1, 7]) + (mA[4, 8] * aStatePredTrajectory[1, 8]) + (mB[4, 1] * aControlPredTrajectory[1, 1]) + (mB[4, 2] * aControlPredTrajectory[1, 2]) + (mB[4, 3] * aControlPredTrajectory[1, 3]) + (mB[4, 4] * aControlPredTrajectory[1, 4]) + (mB[4, 5] * aControlPredTrajectory[1, 5]);
aStatePredTrajectory[2, 5] := (mA[5, 1] * aStatePredTrajectory[1, 1]) + (mA[5, 2] * aStatePredTrajectory[1, 2]) + (mA[5, 3] * aStatePredTrajectory[1, 3]) + (mA[5, 4] * aStatePredTrajectory[1, 4]) + (mA[5, 5] * aStatePredTrajectory[1, 5]) + (mA[5, 6] * aStatePredTrajectory[1, 6]) + (mA[5, 7] * aStatePredTrajectory[1, 7]) + (mA[5, 8] * aStatePredTrajectory[1, 8]) + (mB[5, 1] * aControlPredTrajectory[1, 1]) + (mB[5, 2] * aControlPredTrajectory[1, 2]) + (mB[5, 3] * aControlPredTrajectory[1, 3]) + (mB[5, 4] * aControlPredTrajectory[1, 4]) + (mB[5, 5] * aControlPredTrajectory[1, 5]);
aStatePredTrajectory[2, 6] := (mA[6, 1] * aStatePredTrajectory[1, 1]) + (mA[6, 2] * aStatePredTrajectory[1, 2]) + (mA[6, 3] * aStatePredTrajectory[1, 3]) + (mA[6, 4] * aStatePredTrajectory[1, 4]) + (mA[6, 5] * aStatePredTrajectory[1, 5]) + (mA[6, 6] * aStatePredTrajectory[1, 6]) + (mA[6, 7] * aStatePredTrajectory[1, 7]) + (mA[6, 8] * aStatePredTrajectory[1, 8]) + (mB[6, 1] * aControlPredTrajectory[1, 1]) + (mB[6, 2] * aControlPredTrajectory[1, 2]) + (mB[6, 3] * aControlPredTrajectory[1, 3]) + (mB[6, 4] * aControlPredTrajectory[1, 4]) + (mB[6, 5] * aControlPredTrajectory[1, 5]);
aStatePredTrajectory[2, 7] := (mA[7, 1] * aStatePredTrajectory[1, 1]) + (mA[7, 2] * aStatePredTrajectory[1, 2]) + (mA[7, 3] * aStatePredTrajectory[1, 3]) + (mA[7, 4] * aStatePredTrajectory[1, 4]) + (mA[7, 5] * aStatePredTrajectory[1, 5]) + (mA[7, 6] * aStatePredTrajectory[1, 6]) + (mA[7, 7] * aStatePredTrajectory[1, 7]) + (mA[7, 8] * aStatePredTrajectory[1, 8]) + (mB[7, 1] * aControlPredTrajectory[1, 1]) + (mB[7, 2] * aControlPredTrajectory[1, 2]) + (mB[7, 3] * aControlPredTrajectory[1, 3]) + (mB[7, 4] * aControlPredTrajectory[1, 4]) + (mB[7, 5] * aControlPredTrajectory[1, 5]);
aStatePredTrajectory[2, 8] := (mA[8, 1] * aStatePredTrajectory[1, 1]) + (mA[8, 2] * aStatePredTrajectory[1, 2]) + (mA[8, 3] * aStatePredTrajectory[1, 3]) + (mA[8, 4] * aStatePredTrajectory[1, 4]) + (mA[8, 5] * aStatePredTrajectory[1, 5]) + (mA[8, 6] * aStatePredTrajectory[1, 6]) + (mA[8, 7] * aStatePredTrajectory[1, 7]) + (mA[8, 8] * aStatePredTrajectory[1, 8]) + (mB[8, 1] * aControlPredTrajectory[1, 1]) + (mB[8, 2] * aControlPredTrajectory[1, 2]) + (mB[8, 3] * aControlPredTrajectory[1, 3]) + (mB[8, 4] * aControlPredTrajectory[1, 4]) + (mB[8, 5] * aControlPredTrajectory[1, 5]);

(* --- Prediction Horizon Step k = 2 -> x[3] --- *)
aStatePredTrajectory[3, 1] := (mA[1, 1] * aStatePredTrajectory[2, 1]) + (mA[1, 2] * aStatePredTrajectory[2, 2]) + (mA[1, 3] * aStatePredTrajectory[2, 3]) + (mA[1, 4] * aStatePredTrajectory[2, 4]) + (mA[1, 5] * aStatePredTrajectory[2, 5]) + (mA[1, 6] * aStatePredTrajectory[2, 6]) + (mA[1, 7] * aStatePredTrajectory[2, 7]) + (mA[1, 8] * aStatePredTrajectory[2, 8]) + (mB[1, 1] * aControlPredTrajectory[2, 1]) + (mB[1, 2] * aControlPredTrajectory[2, 2]) + (mB[1, 3] * aControlPredTrajectory[2, 3]) + (mB[1, 4] * aControlPredTrajectory[2, 4]) + (mB[1, 5] * aControlPredTrajectory[2, 5]);
aStatePredTrajectory[3, 2] := (mA[2, 1] * aStatePredTrajectory[2, 1]) + (mA[2, 2] * aStatePredTrajectory[2, 2]) + (mA[2, 3] * aStatePredTrajectory[2, 3]) + (mA[2, 4] * aStatePredTrajectory[2, 4]) + (mA[2, 5] * aStatePredTrajectory[2, 5]) + (mA[2, 6] * aStatePredTrajectory[2, 6]) + (mA[2, 7] * aStatePredTrajectory[2, 7]) + (mA[2, 8] * aStatePredTrajectory[2, 8]) + (mB[2, 1] * aControlPredTrajectory[2, 1]) + (mB[2, 2] * aControlPredTrajectory[2, 2]) + (mB[2, 3] * aControlPredTrajectory[2, 3]) + (mB[2, 4] * aControlPredTrajectory[2, 4]) + (mB[2, 5] * aControlPredTrajectory[2, 5]);
aStatePredTrajectory[3, 3] := (mA[3, 1] * aStatePredTrajectory[2, 1]) + (mA[3, 2] * aStatePredTrajectory[2, 2]) + (mA[3, 3] * aStatePredTrajectory[2, 3]) + (mA[3, 4] * aStatePredTrajectory[2, 4]) + (mA[3, 5] * aStatePredTrajectory[2, 5]) + (mA[3, 6] * aStatePredTrajectory[2, 6]) + (mA[3, 7] * aStatePredTrajectory[2, 7]) + (mA[3, 8] * aStatePredTrajectory[2, 8]) + (mB[3, 1] * aControlPredTrajectory[2, 1]) + (mB[3, 2] * aControlPredTrajectory[2, 2]) + (mB[3, 3] * aControlPredTrajectory[2, 3]) + (mB[3, 4] * aControlPredTrajectory[2, 4]) + (mB[3, 5] * aControlPredTrajectory[2, 5]);
aStatePredTrajectory[3, 4] := (mA[4, 1] * aStatePredTrajectory[2, 1]) + (mA[4, 2] * aStatePredTrajectory[2, 2]) + (mA[4, 3] * aStatePredTrajectory[2, 3]) + (mA[4, 4] * aStatePredTrajectory[2, 4]) + (mA[4, 5] * aStatePredTrajectory[2, 5]) + (mA[4, 6] * aStatePredTrajectory[2, 6]) + (mA[4, 7] * aStatePredTrajectory[2, 7]) + (mA[4, 8] * aStatePredTrajectory[2, 8]) + (mB[4, 1] * aControlPredTrajectory[2, 1]) + (mB[4, 2] * aControlPredTrajectory[2, 2]) + (mB[4, 3] * aControlPredTrajectory[2, 3]) + (mB[4, 4] * aControlPredTrajectory[2, 4]) + (mB[4, 5] * aControlPredTrajectory[2, 5]);
aStatePredTrajectory[3, 5] := (mA[5, 1] * aStatePredTrajectory[2, 1]) + (mA[5, 2] * aStatePredTrajectory[2, 2]) + (mA[5, 3] * aStatePredTrajectory[2, 3]) + (mA[5, 4] * aStatePredTrajectory[2, 4]) + (mA[5, 5] * aStatePredTrajectory[2, 5]) + (mA[5, 6] * aStatePredTrajectory[2, 6]) + (mA[5, 7] * aStatePredTrajectory[2, 7]) + (mA[5, 8] * aStatePredTrajectory[2, 8]) + (mB[5, 1] * aControlPredTrajectory[2, 1]) + (mB[5, 2] * aControlPredTrajectory[2, 2]) + (mB[5, 3] * aControlPredTrajectory[2, 3]) + (mB[5, 4] * aControlPredTrajectory[2, 4]) + (mB[5, 5] * aControlPredTrajectory[2, 5]);
aStatePredTrajectory[3, 6] := (mA[6, 1] * aStatePredTrajectory[2, 1]) + (mA[6, 2] * aStatePredTrajectory[2, 2]) + (mA[6, 3] * aStatePredTrajectory[2, 3]) + (mA[6, 4] * aStatePredTrajectory[2, 4]) + (mA[6, 5] * aStatePredTrajectory[2, 5]) + (mA[6, 6] * aStatePredTrajectory[2, 6]) + (mA[6, 7] * aStatePredTrajectory[2, 7]) + (mA[6, 8] * aStatePredTrajectory[2, 8]) + (mB[6, 1] * aControlPredTrajectory[2, 1]) + (mB[6, 2] * aControlPredTrajectory[2, 2]) + (mB[6, 3] * aControlPredTrajectory[2, 3]) + (mB[6, 4] * aControlPredTrajectory[2, 4]) + (mB[6, 5] * aControlPredTrajectory[2, 5]);
aStatePredTrajectory[3, 7] := (mA[7, 1] * aStatePredTrajectory[2, 1]) + (mA[7, 2] * aStatePredTrajectory[2, 2]) + (mA[7, 3] * aStatePredTrajectory[2, 3]) + (mA[7, 4] * aStatePredTrajectory[2, 4]) + (mA[7, 5] * aStatePredTrajectory[2, 5]) + (mA[7, 6] * aStatePredTrajectory[2, 6]) + (mA[7, 7] * aStatePredTrajectory[2, 7]) + (mA[7, 8] * aStatePredTrajectory[2, 8]) + (mB[7, 1] * aControlPredTrajectory[2, 1]) + (mB[7, 2] * aControlPredTrajectory[2, 2]) + (mB[7, 3] * aControlPredTrajectory[2, 3]) + (mB[7, 4] * aControlPredTrajectory[2, 4]) + (mB[7, 5] * aControlPredTrajectory[2, 5]);
aStatePredTrajectory[3, 8] := (mA[8, 1] * aStatePredTrajectory[2, 1]) + (mA[8, 2] * aStatePredTrajectory[2, 2]) + (mA[8, 3] * aStatePredTrajectory[2, 3]) + (mA[8, 4] * aStatePredTrajectory[2, 4]) + (mA[8, 5] * aStatePredTrajectory[2, 5]) + (mA[8, 6] * aStatePredTrajectory[2, 6]) + (mA[8, 7] * aStatePredTrajectory[2, 7]) + (mA[8, 8] * aStatePredTrajectory[2, 8]) + (mB[8, 1] * aControlPredTrajectory[2, 1]) + (mB[8, 2] * aControlPredTrajectory[2, 2]) + (mB[8, 3] * aControlPredTrajectory[2, 3]) + (mB[8, 4] * aControlPredTrajectory[2, 4]) + (mB[8, 5] * aControlPredTrajectory[2, 5]);

(* --- Prediction Horizon Step k = 3 -> x[4] --- *)
aStatePredTrajectory[4, 1] := (mA[1, 1] * aStatePredTrajectory[3, 1]) + (mA[1, 2] * aStatePredTrajectory[3, 2]) + (mA[1, 3] * aStatePredTrajectory[3, 3]) + (mA[1, 4] * aStatePredTrajectory[3, 4]) + (mA[1, 5] * aStatePredTrajectory[3, 5]) + (mA[1, 6] * aStatePredTrajectory[3, 6]) + (mA[1, 7] * aStatePredTrajectory[3, 7]) + (mA[1, 8] * aStatePredTrajectory[3, 8]) + (mB[1, 1] * aControlPredTrajectory[3, 1]) + (mB[1, 2] * aControlPredTrajectory[3, 2]) + (mB[1, 3] * aControlPredTrajectory[3, 3]) + (mB[1, 4] * aControlPredTrajectory[3, 4]) + (mB[1, 5] * aControlPredTrajectory[3, 5]);
aStatePredTrajectory[4, 2] := (mA[2, 1] * aStatePredTrajectory[3, 1]) + (mA[2, 2] * aStatePredTrajectory[3, 2]) + (mA[2, 3] * aStatePredTrajectory[3, 3]) + (mA[2, 4] * aStatePredTrajectory[3, 4]) + (mA[2, 5] * aStatePredTrajectory[3, 5]) + (mA[2, 6] * aStatePredTrajectory[3, 6]) + (mA[2, 7] * aStatePredTrajectory[3, 7]) + (mA[2, 8] * aStatePredTrajectory[3, 8]) + (mB[2, 1] * aControlPredTrajectory[3, 1]) + (mB[2, 2] * aControlPredTrajectory[3, 2]) + (mB[2, 3] * aControlPredTrajectory[3, 3]) + (mB[2, 4] * aControlPredTrajectory[3, 4]) + (mB[2, 5] * aControlPredTrajectory[3, 5]);
aStatePredTrajectory[4, 3] := (mA[3, 1] * aStatePredTrajectory[3, 1]) + (mA[3, 2] * aStatePredTrajectory[3, 2]) + (mA[3, 3] * aStatePredTrajectory[3, 3]) + (mA[3, 4] * aStatePredTrajectory[3, 4]) + (mA[3, 5] * aStatePredTrajectory[3, 5]) + (mA[3, 6] * aStatePredTrajectory[3, 6]) + (mA[3, 7] * aStatePredTrajectory[3, 7]) + (mA[3, 8] * aStatePredTrajectory[3, 8]) + (mB[3, 1] * aControlPredTrajectory[3, 1]) + (mB[3, 2] * aControlPredTrajectory[3, 2]) + (mB[3, 3] * aControlPredTrajectory[3, 3]) + (mB[3, 4] * aControlPredTrajectory[3, 4]) + (mB[3, 5] * aControlPredTrajectory[3, 5]);
aStatePredTrajectory[4, 4] := (mA[4, 1] * aStatePredTrajectory[3, 1]) + (mA[4, 2] * aStatePredTrajectory[3, 2]) + (mA[4, 3] * aStatePredTrajectory[3, 3]) + (mA[4, 4] * aStatePredTrajectory[3, 4]) + (mA[4, 5] * aStatePredTrajectory[3, 5]) + (mA[4, 6] * aStatePredTrajectory[3, 6]) + (mA[4, 7] * aStatePredTrajectory[3, 7]) + (mA[4, 8] * aStatePredTrajectory[3, 8]) + (mB[4, 1] * aControlPredTrajectory[3, 1]) + (mB[4, 2] * aControlPredTrajectory[3, 2]) + (mB[4, 3] * aControlPredTrajectory[3, 3]) + (mB[4, 4] * aControlPredTrajectory[3, 4]) + (mB[4, 5] * aControlPredTrajectory[3, 5]);
aStatePredTrajectory[4, 5] := (mA[5, 1] * aStatePredTrajectory[3, 1]) + (mA[5, 2] * aStatePredTrajectory[3, 2]) + (mA[5, 3] * aStatePredTrajectory[3, 3]) + (mA[5, 4] * aStatePredTrajectory[3, 4]) + (mA[5, 5] * aStatePredTrajectory[3, 5]) + (mA[5, 6] * aStatePredTrajectory[3, 6]) + (mA[5, 7] * aStatePredTrajectory[3, 7]) + (mA[5, 8] * aStatePredTrajectory[3, 8]) + (mB[5, 1] * aControlPredTrajectory[3, 1]) + (mB[5, 2] * aControlPredTrajectory[3, 2]) + (mB[5, 3] * aControlPredTrajectory[3, 3]) + (mB[5, 4] * aControlPredTrajectory[3, 4]) + (mB[5, 5] * aControlPredTrajectory[3, 5]);
aStatePredTrajectory[4, 6] := (mA[6, 1] * aStatePredTrajectory[3, 1]) + (mA[6, 2] * aStatePredTrajectory[3, 2]) + (mA[6, 3] * aStatePredTrajectory[3, 3]) + (mA[6, 4] * aStatePredTrajectory[3, 4]) + (mA[6, 5] * aStatePredTrajectory[3, 5]) + (mA[6, 6] * aStatePredTrajectory[3, 6]) + (mA[6, 7] * aStatePredTrajectory[3, 7]) + (mA[6, 8] * aStatePredTrajectory[3, 8]) + (mB[6, 1] * aControlPredTrajectory[3, 1]) + (mB[6, 2] * aControlPredTrajectory[3, 2]) + (mB[6, 3] * aControlPredTrajectory[3, 3]) + (mB[6, 4] * aControlPredTrajectory[3, 4]) + (mB[6, 5] * aControlPredTrajectory[3, 5]);
aStatePredTrajectory[4, 7] := (mA[7, 1] * aStatePredTrajectory[3, 1]) + (mA[7, 2] * aStatePredTrajectory[3, 2]) + (mA[7, 3] * aStatePredTrajectory[3, 3]) + (mA[7, 4] * aStatePredTrajectory[3, 4]) + (mA[7, 5] * aStatePredTrajectory[3, 5]) + (mA[7, 6] * aStatePredTrajectory[3, 6]) + (mA[7, 7] * aStatePredTrajectory[3, 7]) + (mA[7, 8] * aStatePredTrajectory[3, 8]) + (mB[7, 1] * aControlPredTrajectory[3, 1]) + (mB[7, 2] * aControlPredTrajectory[3, 2]) + (mB[7, 3] * aControlPredTrajectory[3, 3]) + (mB[7, 4] * aControlPredTrajectory[3, 4]) + (mB[7, 5] * aControlPredTrajectory[3, 5]);
aStatePredTrajectory[4, 8] := (mA[8, 1] * aStatePredTrajectory[3, 1]) + (mA[8, 2] * aStatePredTrajectory[3, 2]) + (mA[8, 3] * aStatePredTrajectory[3, 3]) + (mA[8, 4] * aStatePredTrajectory[3, 4]) + (mA[8, 5] * aStatePredTrajectory[3, 5]) + (mA[8, 6] * aStatePredTrajectory[3, 6]) + (mA[8, 7] * aStatePredTrajectory[3, 7]) + (mA[8, 8] * aStatePredTrajectory[3, 8]) + (mB[8, 1] * aControlPredTrajectory[3, 1]) + (mB[8, 2] * aControlPredTrajectory[3, 2]) + (mB[8, 3] * aControlPredTrajectory[3, 3]) + (mB[8, 4] * aControlPredTrajectory[3, 4]) + (mB[8, 5] * aControlPredTrajectory[3, 5]);

(* --- Prediction Horizon Step k = 4 -> x[5] --- *)
aStatePredTrajectory[5, 1] := (mA[1, 1] * aStatePredTrajectory[4, 1]) + (mA[1, 2] * aStatePredTrajectory[4, 2]) + (mA[1, 3] * aStatePredTrajectory[4, 3]) + (mA[1, 4] * aStatePredTrajectory[4, 4]) + (mA[1, 5] * aStatePredTrajectory[4, 5]) + (mA[1, 6] * aStatePredTrajectory[4, 6]) + (mA[1, 7] * aStatePredTrajectory[4, 7]) + (mA[1, 8] * aStatePredTrajectory[4, 8]) + (mB[1, 1] * aControlPredTrajectory[4, 1]) + (mB[1, 2] * aControlPredTrajectory[4, 2]) + (mB[1, 3] * aControlPredTrajectory[4, 3]) + (mB[1, 4] * aControlPredTrajectory[4, 4]) + (mB[1, 5] * aControlPredTrajectory[4, 5]);
aStatePredTrajectory[5, 2] := (mA[2, 1] * aStatePredTrajectory[4, 1]) + (mA[2, 2] * aStatePredTrajectory[4, 2]) + (mA[2, 3] * aStatePredTrajectory[4, 3]) + (mA[2, 4] * aStatePredTrajectory[4, 4]) + (mA[2, 5] * aStatePredTrajectory[4, 5]) + (mA[2, 6] * aStatePredTrajectory[4, 6]) + (mA[2, 7] * aStatePredTrajectory[4, 7]) + (mA[2, 8] * aStatePredTrajectory[4, 8]) + (mB[2, 1] * aControlPredTrajectory[4, 1]) + (mB[2, 2] * aControlPredTrajectory[4, 2]) + (mB[2, 3] * aControlPredTrajectory[4, 3]) + (mB[2, 4] * aControlPredTrajectory[4, 4]) + (mB[2, 5] * aControlPredTrajectory[4, 5]);
aStatePredTrajectory[5, 3] := (mA[3, 1] * aStatePredTrajectory[4, 1]) + (mA[3, 2] * aStatePredTrajectory[4, 2]) + (mA[3, 3] * aStatePredTrajectory[4, 3]) + (mA[3, 4] * aStatePredTrajectory[4, 4]) + (mA[3, 5] * aStatePredTrajectory[4, 5]) + (mA[3, 6] * aStatePredTrajectory[4, 6]) + (mA[3, 7] * aStatePredTrajectory[4, 7]) + (mA[3, 8] * aStatePredTrajectory[4, 8]) + (mB[3, 1] * aControlPredTrajectory[4, 1]) + (mB[3, 2] * aControlPredTrajectory[4, 2]) + (mB[3, 3] * aControlPredTrajectory[4, 3]) + (mB[3, 4] * aControlPredTrajectory[4, 4]) + (mB[3, 5] * aControlPredTrajectory[4, 5]);
aStatePredTrajectory[5, 4] := (mA[4, 1] * aStatePredTrajectory[4, 1]) + (mA[4, 2] * aStatePredTrajectory[4, 2]) + (mA[4, 3] * aStatePredTrajectory[4, 3]) + (mA[4, 4] * aStatePredTrajectory[4, 4]) + (mA[4, 5] * aStatePredTrajectory[4, 5]) + (mA[4, 6] * aStatePredTrajectory[4, 6]) + (mA[4, 7] * aStatePredTrajectory[4, 7]) + (mA[4, 8] * aStatePredTrajectory[4, 8]) + (mB[4, 1] * aControlPredTrajectory[4, 1]) + (mB[4, 2] * aControlPredTrajectory[4, 2]) + (mB[4, 3] * aControlPredTrajectory[4, 3]) + (mB[4, 4] * aControlPredTrajectory[4, 4]) + (mB[4, 5] * aControlPredTrajectory[4, 5]);
aStatePredTrajectory[5, 5] := (mA[5, 1] * aStatePredTrajectory[4, 1]) + (mA[5, 2] * aStatePredTrajectory[4, 2]) + (mA[5, 3] * aStatePredTrajectory[4, 3]) + (mA[5, 4] * aStatePredTrajectory[4, 4]) + (mA[5, 5] * aStatePredTrajectory[4, 5]) + (mA[5, 6] * aStatePredTrajectory[4, 6]) + (mA[5, 7] * aStatePredTrajectory[4, 7]) + (mA[5, 8] * aStatePredTrajectory[4, 8]) + (mB[5, 1] * aControlPredTrajectory[4, 1]) + (mB[5, 2] * aControlPredTrajectory[4, 2]) + (mB[5, 3] * aControlPredTrajectory[4, 3]) + (mB[5, 4] * aControlPredTrajectory[4, 4]) + (mB[5, 5] * aControlPredTrajectory[4, 5]);
aStatePredTrajectory[5, 6] := (mA[6, 1] * aStatePredTrajectory[4, 1]) + (mA[6, 2] * aStatePredTrajectory[4, 2]) + (mA[6, 3] * aStatePredTrajectory[4, 3]) + (mA[6, 4] * aStatePredTrajectory[4, 4]) + (mA[6, 5] * aStatePredTrajectory[4, 5]) + (mA[6, 6] * aStatePredTrajectory[4, 6]) + (mA[6, 7] * aStatePredTrajectory[4, 7]) + (mA[6, 8] * aStatePredTrajectory[4, 8]) + (mB[6, 1] * aControlPredTrajectory[4, 1]) + (mB[6, 2] * aControlPredTrajectory[4, 2]) + (mB[6, 3] * aControlPredTrajectory[4, 3]) + (mB[6, 4] * aControlPredTrajectory[4, 4]) + (mB[6, 5] * aControlPredTrajectory[4, 5]);
aStatePredTrajectory[5, 7] := (mA[7, 1] * aStatePredTrajectory[4, 1]) + (mA[7, 2] * aStatePredTrajectory[4, 2]) + (mA[7, 3] * aStatePredTrajectory[4, 3]) + (mA[7, 4] * aStatePredTrajectory[4, 4]) + (mA[7, 5] * aStatePredTrajectory[4, 5]) + (mA[7, 6] * aStatePredTrajectory[4, 6]) + (mA[7, 7] * aStatePredTrajectory[4, 7]) + (mA[7, 8] * aStatePredTrajectory[4, 8]) + (mB[7, 1] * aControlPredTrajectory[4, 1]) + (mB[7, 2] * aControlPredTrajectory[4, 2]) + (mB[7, 3] * aControlPredTrajectory[4, 3]) + (mB[7, 4] * aControlPredTrajectory[4, 4]) + (mB[7, 5] * aControlPredTrajectory[4, 5]);
aStatePredTrajectory[5, 8] := (mA[8, 1] * aStatePredTrajectory[4, 1]) + (mA[8, 2] * aStatePredTrajectory[4, 2]) + (mA[8, 3] * aStatePredTrajectory[4, 3]) + (mA[8, 4] * aStatePredTrajectory[4, 4]) + (mA[8, 5] * aStatePredTrajectory[4, 5]) + (mA[8, 6] * aStatePredTrajectory[4, 6]) + (mA[8, 7] * aStatePredTrajectory[4, 7]) + (mA[8, 8] * aStatePredTrajectory[4, 8]) + (mB[8, 1] * aControlPredTrajectory[4, 1]) + (mB[8, 2] * aControlPredTrajectory[4, 2]) + (mB[8, 3] * aControlPredTrajectory[4, 3]) + (mB[8, 4] * aControlPredTrajectory[4, 4]) + (mB[8, 5] * aControlPredTrajectory[4, 5]);

(* --- Prediction Horizon Step k = 5 -> x[6] --- *)
aStatePredTrajectory[6, 1] := (mA[1, 1] * aStatePredTrajectory[5, 1]) + (mA[1, 2] * aStatePredTrajectory[5, 2]) + (mA[1, 3] * aStatePredTrajectory[5, 3]) + (mA[1, 4] * aStatePredTrajectory[5, 4]) + (mA[1, 5] * aStatePredTrajectory[5, 5]) + (mA[1, 6] * aStatePredTrajectory[5, 6]) + (mA[1, 7] * aStatePredTrajectory[5, 7]) + (mA[1, 8] * aStatePredTrajectory[5, 8]) + (mB[1, 1] * aControlPredTrajectory[5, 1]) + (mB[1, 2] * aControlPredTrajectory[5, 2]) + (mB[1, 3] * aControlPredTrajectory[5, 3]) + (mB[1, 4] * aControlPredTrajectory[5, 4]) + (mB[1, 5] * aControlPredTrajectory[5, 5]);
aStatePredTrajectory[6, 2] := (mA[2, 1] * aStatePredTrajectory[5, 1]) + (mA[2, 2] * aStatePredTrajectory[5, 2]) + (mA[2, 3] * aStatePredTrajectory[5, 3]) + (mA[2, 4] * aStatePredTrajectory[5, 4]) + (mA[2, 5] * aStatePredTrajectory[5, 5]) + (mA[2, 6] * aStatePredTrajectory[5, 6]) + (mA[2, 7] * aStatePredTrajectory[5, 7]) + (mA[2, 8] * aStatePredTrajectory[5, 8]) + (mB[2, 1] * aControlPredTrajectory[5, 1]) + (mB[2, 2] * aControlPredTrajectory[5, 2]) + (mB[2, 3] * aControlPredTrajectory[5, 3]) + (mB[2, 4] * aControlPredTrajectory[5, 4]) + (mB[2, 5] * aControlPredTrajectory[5, 5]);
aStatePredTrajectory[6, 3] := (mA[3, 1] * aStatePredTrajectory[5, 1]) + (mA[3, 2] * aStatePredTrajectory[5, 2]) + (mA[3, 3] * aStatePredTrajectory[5, 3]) + (mA[3, 4] * aStatePredTrajectory[5, 4]) + (mA[3, 5] * aStatePredTrajectory[5, 5]) + (mA[3, 6] * aStatePredTrajectory[5, 6]) + (mA[3, 7] * aStatePredTrajectory[5, 7]) + (mA[3, 8] * aStatePredTrajectory[5, 8]) + (mB[3, 1] * aControlPredTrajectory[5, 1]) + (mB[3, 2] * aControlPredTrajectory[5, 2]) + (mB[3, 3] * aControlPredTrajectory[5, 3]) + (mB[3, 4] * aControlPredTrajectory[5, 4]) + (mB[3, 5] * aControlPredTrajectory[5, 5]);
aStatePredTrajectory[6, 4] := (mA[4, 1] * aStatePredTrajectory[5, 1]) + (mA[4, 2] * aStatePredTrajectory[5, 2]) + (mA[4, 3] * aStatePredTrajectory[5, 3]) + (mA[4, 4] * aStatePredTrajectory[5, 4]) + (mA[4, 5] * aStatePredTrajectory[5, 5]) + (mA[4, 6] * aStatePredTrajectory[5, 6]) + (mA[4, 7] * aStatePredTrajectory[5, 7]) + (mA[4, 8] * aStatePredTrajectory[5, 8]) + (mB[4, 1] * aControlPredTrajectory[5, 1]) + (mB[4, 2] * aControlPredTrajectory[5, 2]) + (mB[4, 3] * aControlPredTrajectory[5, 3]) + (mB[4, 4] * aControlPredTrajectory[5, 4]) + (mB[4, 5] * aControlPredTrajectory[5, 5]);
aStatePredTrajectory[6, 5] := (mA[5, 1] * aStatePredTrajectory[5, 1]) + (mA[5, 2] * aStatePredTrajectory[5, 2]) + (mA[5, 3] * aStatePredTrajectory[5, 3]) + (mA[5, 4] * aStatePredTrajectory[5, 4]) + (mA[5, 5] * aStatePredTrajectory[5, 5]) + (mA[5, 6] * aStatePredTrajectory[5, 6]) + (mA[5, 7] * aStatePredTrajectory[5, 7]) + (mA[5, 8] * aStatePredTrajectory[5, 8]) + (mB[5, 1] * aControlPredTrajectory[5, 1]) + (mB[5, 2] * aControlPredTrajectory[5, 2]) + (mB[5, 3] * aControlPredTrajectory[5, 3]) + (mB[5, 4] * aControlPredTrajectory[5, 4]) + (mB[5, 5] * aControlPredTrajectory[5, 5]);
aStatePredTrajectory[6, 6] := (mA[6, 1] * aStatePredTrajectory[5, 1]) + (mA[6, 2] * aStatePredTrajectory[5, 2]) + (mA[6, 3] * aStatePredTrajectory[5, 3]) + (mA[6, 4] * aStatePredTrajectory[5, 4]) + (mA[6, 5] * aStatePredTrajectory[5, 5]) + (mA[6, 6] * aStatePredTrajectory[5, 6]) + (mA[6, 7] * aStatePredTrajectory[5, 7]) + (mA[6, 8] * aStatePredTrajectory[5, 8]) + (mB[6, 1] * aControlPredTrajectory[5, 1]) + (mB[6, 2] * aControlPredTrajectory[5, 2]) + (mB[6, 3] * aControlPredTrajectory[5, 3]) + (mB[6, 4] * aControlPredTrajectory[5, 4]) + (mB[6, 5] * aControlPredTrajectory[5, 5]);
aStatePredTrajectory[6, 7] := (mA[7, 1] * aStatePredTrajectory[5, 1]) + (mA[7, 2] * aStatePredTrajectory[5, 2]) + (mA[7, 3] * aStatePredTrajectory[5, 3]) + (mA[7, 4] * aStatePredTrajectory[5, 4]) + (mA[7, 5] * aStatePredTrajectory[5, 5]) + (mA[7, 6] * aStatePredTrajectory[5, 6]) + (mA[7, 7] * aStatePredTrajectory[5, 7]) + (mA[7, 8] * aStatePredTrajectory[5, 8]) + (mB[7, 1] * aControlPredTrajectory[5, 1]) + (mB[7, 2] * aControlPredTrajectory[5, 2]) + (mB[7, 3] * aControlPredTrajectory[5, 3]) + (mB[7, 4] * aControlPredTrajectory[5, 4]) + (mB[7, 5] * aControlPredTrajectory[5, 5]);
aStatePredTrajectory[6, 8] := (mA[8, 1] * aStatePredTrajectory[5, 1]) + (mA[8, 2] * aStatePredTrajectory[5, 2]) + (mA[8, 3] * aStatePredTrajectory[5, 3]) + (mA[8, 4] * aStatePredTrajectory[5, 4]) + (mA[8, 5] * aStatePredTrajectory[5, 5]) + (mA[8, 6] * aStatePredTrajectory[5, 6]) + (mA[8, 7] * aStatePredTrajectory[5, 7]) + (mA[8, 8] * aStatePredTrajectory[5, 8]) + (mB[8, 1] * aControlPredTrajectory[5, 1]) + (mB[8, 2] * aControlPredTrajectory[5, 2]) + (mB[8, 3] * aControlPredTrajectory[5, 3]) + (mB[8, 4] * aControlPredTrajectory[5, 4]) + (mB[8, 5] * aControlPredTrajectory[5, 5]);

(* --- Prediction Horizon Step k = 6 -> x[7] --- *)
aStatePredTrajectory[7, 1] := (mA[1, 1] * aStatePredTrajectory[6, 1]) + (mA[1, 2] * aStatePredTrajectory[6, 2]) + (mA[1, 3] * aStatePredTrajectory[6, 3]) + (mA[1, 4] * aStatePredTrajectory[6, 4]) + (mA[1, 5] * aStatePredTrajectory[6, 5]) + (mA[1, 6] * aStatePredTrajectory[6, 6]) + (mA[1, 7] * aStatePredTrajectory[6, 7]) + (mA[1, 8] * aStatePredTrajectory[6, 8]) + (mB[1, 1] * aControlPredTrajectory[6, 1]) + (mB[1, 2] * aControlPredTrajectory[6, 2]) + (mB[1, 3] * aControlPredTrajectory[6, 3]) + (mB[1, 4] * aControlPredTrajectory[6, 4]) + (mB[1, 5] * aControlPredTrajectory[6, 5]);
aStatePredTrajectory[7, 2] := (mA[2, 1] * aStatePredTrajectory[6, 1]) + (mA[2, 2] * aStatePredTrajectory[6, 2]) + (mA[2, 3] * aStatePredTrajectory[6, 3]) + (mA[2, 4] * aStatePredTrajectory[6, 4]) + (mA[2, 5] * aStatePredTrajectory[6, 5]) + (mA[2, 6] * aStatePredTrajectory[6, 6]) + (mA[2, 7] * aStatePredTrajectory[6, 7]) + (mA[2, 8] * aStatePredTrajectory[6, 8]) + (mB[2, 1] * aControlPredTrajectory[6, 1]) + (mB[2, 2] * aControlPredTrajectory[6, 2]) + (mB[2, 3] * aControlPredTrajectory[6, 3]) + (mB[2, 4] * aControlPredTrajectory[6, 4]) + (mB[2, 5] * aControlPredTrajectory[6, 5]);
aStatePredTrajectory[7, 3] := (mA[3, 1] * aStatePredTrajectory[6, 1]) + (mA[3, 2] * aStatePredTrajectory[6, 2]) + (mA[3, 3] * aStatePredTrajectory[6, 3]) + (mA[3, 4] * aStatePredTrajectory[6, 4]) + (mA[3, 5] * aStatePredTrajectory[6, 5]) + (mA[3, 6] * aStatePredTrajectory[6, 6]) + (mA[3, 7] * aStatePredTrajectory[6, 7]) + (mA[3, 8] * aStatePredTrajectory[6, 8]) + (mB[3, 1] * aControlPredTrajectory[6, 1]) + (mB[3, 2] * aControlPredTrajectory[6, 2]) + (mB[3, 3] * aControlPredTrajectory[6, 3]) + (mB[3, 4] * aControlPredTrajectory[6, 4]) + (mB[3, 5] * aControlPredTrajectory[6, 5]);
aStatePredTrajectory[7, 4] := (mA[4, 1] * aStatePredTrajectory[6, 1]) + (mA[4, 2] * aStatePredTrajectory[6, 2]) + (mA[4, 3] * aStatePredTrajectory[6, 3]) + (mA[4, 4] * aStatePredTrajectory[6, 4]) + (mA[4, 5] * aStatePredTrajectory[6, 5]) + (mA[4, 6] * aStatePredTrajectory[6, 6]) + (mA[4, 7] * aStatePredTrajectory[6, 7]) + (mA[4, 8] * aStatePredTrajectory[6, 8]) + (mB[4, 1] * aControlPredTrajectory[6, 1]) + (mB[4, 2] * aControlPredTrajectory[6, 2]) + (mB[4, 3] * aControlPredTrajectory[6, 3]) + (mB[4, 4] * aControlPredTrajectory[6, 4]) + (mB[4, 5] * aControlPredTrajectory[6, 5]);
aStatePredTrajectory[7, 5] := (mA[5, 1] * aStatePredTrajectory[6, 1]) + (mA[5, 2] * aStatePredTrajectory[6, 2]) + (mA[5, 3] * aStatePredTrajectory[6, 3]) + (mA[5, 4] * aStatePredTrajectory[6, 4]) + (mA[5, 5] * aStatePredTrajectory[6, 5]) + (mA[5, 6] * aStatePredTrajectory[6, 6]) + (mA[5, 7] * aStatePredTrajectory[6, 7]) + (mA[5, 8] * aStatePredTrajectory[6, 8]) + (mB[5, 1] * aControlPredTrajectory[6, 1]) + (mB[5, 2] * aControlPredTrajectory[6, 2]) + (mB[5, 3] * aControlPredTrajectory[6, 3]) + (mB[5, 4] * aControlPredTrajectory[6, 4]) + (mB[5, 5] * aControlPredTrajectory[6, 5]);
aStatePredTrajectory[7, 6] := (mA[6, 1] * aStatePredTrajectory[6, 1]) + (mA[6, 2] * aStatePredTrajectory[6, 2]) + (mA[6, 3] * aStatePredTrajectory[6, 3]) + (mA[6, 4] * aStatePredTrajectory[6, 4]) + (mA[6, 5] * aStatePredTrajectory[6, 5]) + (mA[6, 6] * aStatePredTrajectory[6, 6]) + (mA[6, 7] * aStatePredTrajectory[6, 7]) + (mA[6, 8] * aStatePredTrajectory[6, 8]) + (mB[6, 1] * aControlPredTrajectory[6, 1]) + (mB[6, 2] * aControlPredTrajectory[6, 2]) + (mB[6, 3] * aControlPredTrajectory[6, 3]) + (mB[6, 4] * aControlPredTrajectory[6, 4]) + (mB[6, 5] * aControlPredTrajectory[6, 5]);
aStatePredTrajectory[7, 7] := (mA[7, 1] * aStatePredTrajectory[6, 1]) + (mA[7, 2] * aStatePredTrajectory[6, 2]) + (mA[7, 3] * aStatePredTrajectory[6, 3]) + (mA[7, 4] * aStatePredTrajectory[6, 4]) + (mA[7, 5] * aStatePredTrajectory[6, 5]) + (mA[7, 6] * aStatePredTrajectory[6, 6]) + (mA[7, 7] * aStatePredTrajectory[6, 7]) + (mA[7, 8] * aStatePredTrajectory[6, 8]) + (mB[7, 1] * aControlPredTrajectory[6, 1]) + (mB[7, 2] * aControlPredTrajectory[6, 2]) + (mB[7, 3] * aControlPredTrajectory[6, 3]) + (mB[7, 4] * aControlPredTrajectory[6, 4]) + (mB[7, 5] * aControlPredTrajectory[6, 5]);
aStatePredTrajectory[7, 8] := (mA[8, 1] * aStatePredTrajectory[6, 1]) + (mA[8, 2] * aStatePredTrajectory[6, 2]) + (mA[8, 3] * aStatePredTrajectory[6, 3]) + (mA[8, 4] * aStatePredTrajectory[6, 4]) + (mA[8, 5] * aStatePredTrajectory[6, 5]) + (mA[8, 6] * aStatePredTrajectory[6, 6]) + (mA[8, 7] * aStatePredTrajectory[6, 7]) + (mA[8, 8] * aStatePredTrajectory[6, 8]) + (mB[8, 1] * aControlPredTrajectory[6, 1]) + (mB[8, 2] * aControlPredTrajectory[6, 2]) + (mB[8, 3] * aControlPredTrajectory[6, 3]) + (mB[8, 4] * aControlPredTrajectory[6, 4]) + (mB[8, 5] * aControlPredTrajectory[6, 5]);

(* --- Prediction Horizon Step k = 7 -> x[8] --- *)
aStatePredTrajectory[8, 1] := (mA[1, 1] * aStatePredTrajectory[7, 1]) + (mA[1, 2] * aStatePredTrajectory[7, 2]) + (mA[1, 3] * aStatePredTrajectory[7, 3]) + (mA[1, 4] * aStatePredTrajectory[7, 4]) + (mA[1, 5] * aStatePredTrajectory[7, 5]) + (mA[1, 6] * aStatePredTrajectory[7, 6]) + (mA[1, 7] * aStatePredTrajectory[7, 7]) + (mA[1, 8] * aStatePredTrajectory[7, 8]) + (mB[1, 1] * aControlPredTrajectory[7, 1]) + (mB[1, 2] * aControlPredTrajectory[7, 2]) + (mB[1, 3] * aControlPredTrajectory[7, 3]) + (mB[1, 4] * aControlPredTrajectory[7, 4]) + (mB[1, 5] * aControlPredTrajectory[7, 5]);
aStatePredTrajectory[8, 2] := (mA[2, 1] * aStatePredTrajectory[7, 1]) + (mA[2, 2] * aStatePredTrajectory[7, 2]) + (mA[2, 3] * aStatePredTrajectory[7, 3]) + (mA[2, 4] * aStatePredTrajectory[7, 4]) + (mA[2, 5] * aStatePredTrajectory[7, 5]) + (mA[2, 6] * aStatePredTrajectory[7, 6]) + (mA[2, 7] * aStatePredTrajectory[7, 7]) + (mA[2, 8] * aStatePredTrajectory[7, 8]) + (mB[2, 1] * aControlPredTrajectory[7, 1]) + (mB[2, 2] * aControlPredTrajectory[7, 2]) + (mB[2, 3] * aControlPredTrajectory[7, 3]) + (mB[2, 4] * aControlPredTrajectory[7, 4]) + (mB[2, 5] * aControlPredTrajectory[7, 5]);
aStatePredTrajectory[8, 3] := (mA[3, 1] * aStatePredTrajectory[7, 1]) + (mA[3, 2] * aStatePredTrajectory[7, 2]) + (mA[3, 3] * aStatePredTrajectory[7, 3]) + (mA[3, 4] * aStatePredTrajectory[7, 4]) + (mA[3, 5] * aStatePredTrajectory[7, 5]) + (mA[3, 6] * aStatePredTrajectory[7, 6]) + (mA[3, 7] * aStatePredTrajectory[7, 7]) + (mA[3, 8] * aStatePredTrajectory[7, 8]) + (mB[3, 1] * aControlPredTrajectory[7, 1]) + (mB[3, 2] * aControlPredTrajectory[7, 2]) + (mB[3, 3] * aControlPredTrajectory[7, 3]) + (mB[3, 4] * aControlPredTrajectory[7, 4]) + (mB[3, 5] * aControlPredTrajectory[7, 5]);
aStatePredTrajectory[8, 4] := (mA[4, 1] * aStatePredTrajectory[7, 1]) + (mA[4, 2] * aStatePredTrajectory[7, 2]) + (mA[4, 3] * aStatePredTrajectory[7, 3]) + (mA[4, 4] * aStatePredTrajectory[7, 4]) + (mA[4, 5] * aStatePredTrajectory[7, 5]) + (mA[4, 6] * aStatePredTrajectory[7, 6]) + (mA[4, 7] * aStatePredTrajectory[7, 7]) + (mA[4, 8] * aStatePredTrajectory[7, 8]) + (mB[4, 1] * aControlPredTrajectory[7, 1]) + (mB[4, 2] * aControlPredTrajectory[7, 2]) + (mB[4, 3] * aControlPredTrajectory[7, 3]) + (mB[4, 4] * aControlPredTrajectory[7, 4]) + (mB[4, 5] * aControlPredTrajectory[7, 5]);
aStatePredTrajectory[8, 5] := (mA[5, 1] * aStatePredTrajectory[7, 1]) + (mA[5, 2] * aStatePredTrajectory[7, 2]) + (mA[5, 3] * aStatePredTrajectory[7, 3]) + (mA[5, 4] * aStatePredTrajectory[7, 4]) + (mA[5, 5] * aStatePredTrajectory[7, 5]) + (mA[5, 6] * aStatePredTrajectory[7, 6]) + (mA[5, 7] * aStatePredTrajectory[7, 7]) + (mA[5, 8] * aStatePredTrajectory[7, 8]) + (mB[5, 1] * aControlPredTrajectory[7, 1]) + (mB[5, 2] * aControlPredTrajectory[7, 2]) + (mB[5, 3] * aControlPredTrajectory[7, 3]) + (mB[5, 4] * aControlPredTrajectory[7, 4]) + (mB[5, 5] * aControlPredTrajectory[7, 5]);
aStatePredTrajectory[8, 6] := (mA[6, 1] * aStatePredTrajectory[7, 1]) + (mA[6, 2] * aStatePredTrajectory[7, 2]) + (mA[6, 3] * aStatePredTrajectory[7, 3]) + (mA[6, 4] * aStatePredTrajectory[7, 4]) + (mA[6, 5] * aStatePredTrajectory[7, 5]) + (mA[6, 6] * aStatePredTrajectory[7, 6]) + (mA[6, 7] * aStatePredTrajectory[7, 7]) + (mA[6, 8] * aStatePredTrajectory[7, 8]) + (mB[6, 1] * aControlPredTrajectory[7, 1]) + (mB[6, 2] * aControlPredTrajectory[7, 2]) + (mB[6, 3] * aControlPredTrajectory[7, 3]) + (mB[6, 4] * aControlPredTrajectory[7, 4]) + (mB[6, 5] * aControlPredTrajectory[7, 5]);
aStatePredTrajectory[8, 7] := (mA[7, 1] * aStatePredTrajectory[7, 1]) + (mA[7, 2] * aStatePredTrajectory[7, 2]) + (mA[7, 3] * aStatePredTrajectory[7, 3]) + (mA[7, 4] * aStatePredTrajectory[7, 4]) + (mA[7, 5] * aStatePredTrajectory[7, 5]) + (mA[7, 6] * aStatePredTrajectory[7, 6]) + (mA[7, 7] * aStatePredTrajectory[7, 7]) + (mA[7, 8] * aStatePredTrajectory[7, 8]) + (mB[7, 1] * aControlPredTrajectory[7, 1]) + (mB[7, 2] * aControlPredTrajectory[7, 2]) + (mB[7, 3] * aControlPredTrajectory[7, 3]) + (mB[7, 4] * aControlPredTrajectory[7, 4]) + (mB[7, 5] * aControlPredTrajectory[7, 5]);
aStatePredTrajectory[8, 8] := (mA[8, 1] * aStatePredTrajectory[7, 1]) + (mA[8, 2] * aStatePredTrajectory[7, 2]) + (mA[8, 3] * aStatePredTrajectory[7, 3]) + (mA[8, 4] * aStatePredTrajectory[7, 4]) + (mA[8, 5] * aStatePredTrajectory[7, 5]) + (mA[8, 6] * aStatePredTrajectory[7, 6]) + (mA[8, 7] * aStatePredTrajectory[7, 7]) + (mA[8, 8] * aStatePredTrajectory[7, 8]) + (mB[8, 1] * aControlPredTrajectory[7, 1]) + (mB[8, 2] * aControlPredTrajectory[7, 2]) + (mB[8, 3] * aControlPredTrajectory[7, 3]) + (mB[8, 4] * aControlPredTrajectory[7, 4]) + (mB[8, 5] * aControlPredTrajectory[7, 5]);

(* ==================================================================================== *)
(* 2. QUADRATIC COST FUNCTIONAL EVALUATION (STAGE COSTS + TERMINAL COST)               *)
(* J = SUM_{k=0..7} [ (x[k]-x_sp)^T * Q * (x[k]-x_sp) + du[k]^T * R * du[k] ]        *)
(*     + (x[8]-x_sp)^T * P * (x[8]-x_sp)                                                *)
(* ==================================================================================== *)
rCostTracking := 0.0;
rCostEffort := 0.0;
rCostTerminal := 0.0;

(* Stage Cost k = 0 *)
rCostTracking := rCostTracking + (mQ_StateWeight[1, 1] * (aStatePredTrajectory[0, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[0, 1] - aDesiredState_x_SP[1]));
rCostTracking := rCostTracking + (mQ_StateWeight[2, 2] * (aStatePredTrajectory[0, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[0, 2] - aDesiredState_x_SP[2]));
rCostTracking := rCostTracking + (mQ_StateWeight[3, 3] * (aStatePredTrajectory[0, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[0, 3] - aDesiredState_x_SP[3]));
rCostTracking := rCostTracking + (mQ_StateWeight[4, 4] * (aStatePredTrajectory[0, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[0, 4] - aDesiredState_x_SP[4]));
rCostTracking := rCostTracking + (mQ_StateWeight[5, 5] * (aStatePredTrajectory[0, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[0, 5] - aDesiredState_x_SP[5]));
rCostTracking := rCostTracking + (mQ_StateWeight[6, 6] * (aStatePredTrajectory[0, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[0, 6] - aDesiredState_x_SP[6]));
rCostTracking := rCostTracking + (mQ_StateWeight[7, 7] * (aStatePredTrajectory[0, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[0, 7] - aDesiredState_x_SP[7]));
rCostTracking := rCostTracking + (mQ_StateWeight[8, 8] * (aStatePredTrajectory[0, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[0, 8] - aDesiredState_x_SP[8]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[0, 1] - aControlInputVector_u[1]) * (aControlPredTrajectory[0, 1] - aControlInputVector_u[1]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[0, 2] - aControlInputVector_u[2]) * (aControlPredTrajectory[0, 2] - aControlInputVector_u[2]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[0, 3] - aControlInputVector_u[3]) * (aControlPredTrajectory[0, 3] - aControlInputVector_u[3]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[0, 4] - aControlInputVector_u[4]) * (aControlPredTrajectory[0, 4] - aControlInputVector_u[4]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[0, 5] - aControlInputVector_u[5]) * (aControlPredTrajectory[0, 5] - aControlInputVector_u[5]));

(* Stage Cost k = 1 *)
rCostTracking := rCostTracking + (mQ_StateWeight[1, 1] * (aStatePredTrajectory[1, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[1, 1] - aDesiredState_x_SP[1]));
rCostTracking := rCostTracking + (mQ_StateWeight[2, 2] * (aStatePredTrajectory[1, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[1, 2] - aDesiredState_x_SP[2]));
rCostTracking := rCostTracking + (mQ_StateWeight[3, 3] * (aStatePredTrajectory[1, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[1, 3] - aDesiredState_x_SP[3]));
rCostTracking := rCostTracking + (mQ_StateWeight[4, 4] * (aStatePredTrajectory[1, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[1, 4] - aDesiredState_x_SP[4]));
rCostTracking := rCostTracking + (mQ_StateWeight[5, 5] * (aStatePredTrajectory[1, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[1, 5] - aDesiredState_x_SP[5]));
rCostTracking := rCostTracking + (mQ_StateWeight[6, 6] * (aStatePredTrajectory[1, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[1, 6] - aDesiredState_x_SP[6]));
rCostTracking := rCostTracking + (mQ_StateWeight[7, 7] * (aStatePredTrajectory[1, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[1, 7] - aDesiredState_x_SP[7]));
rCostTracking := rCostTracking + (mQ_StateWeight[8, 8] * (aStatePredTrajectory[1, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[1, 8] - aDesiredState_x_SP[8]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[1, 1] - aControlPredTrajectory[0, 1]) * (aControlPredTrajectory[1, 1] - aControlPredTrajectory[0, 1]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[1, 2] - aControlPredTrajectory[0, 2]) * (aControlPredTrajectory[1, 2] - aControlPredTrajectory[0, 2]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[1, 3] - aControlPredTrajectory[0, 3]) * (aControlPredTrajectory[1, 3] - aControlPredTrajectory[0, 3]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[1, 4] - aControlPredTrajectory[0, 4]) * (aControlPredTrajectory[1, 4] - aControlPredTrajectory[0, 4]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[1, 5] - aControlPredTrajectory[0, 5]) * (aControlPredTrajectory[1, 5] - aControlPredTrajectory[0, 5]));

(* Stage Cost k = 2 *)
rCostTracking := rCostTracking + (mQ_StateWeight[1, 1] * (aStatePredTrajectory[2, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[2, 1] - aDesiredState_x_SP[1]));
rCostTracking := rCostTracking + (mQ_StateWeight[2, 2] * (aStatePredTrajectory[2, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[2, 2] - aDesiredState_x_SP[2]));
rCostTracking := rCostTracking + (mQ_StateWeight[3, 3] * (aStatePredTrajectory[2, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[2, 3] - aDesiredState_x_SP[3]));
rCostTracking := rCostTracking + (mQ_StateWeight[4, 4] * (aStatePredTrajectory[2, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[2, 4] - aDesiredState_x_SP[4]));
rCostTracking := rCostTracking + (mQ_StateWeight[5, 5] * (aStatePredTrajectory[2, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[2, 5] - aDesiredState_x_SP[5]));
rCostTracking := rCostTracking + (mQ_StateWeight[6, 6] * (aStatePredTrajectory[2, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[2, 6] - aDesiredState_x_SP[6]));
rCostTracking := rCostTracking + (mQ_StateWeight[7, 7] * (aStatePredTrajectory[2, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[2, 7] - aDesiredState_x_SP[7]));
rCostTracking := rCostTracking + (mQ_StateWeight[8, 8] * (aStatePredTrajectory[2, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[2, 8] - aDesiredState_x_SP[8]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[2, 1] - aControlPredTrajectory[1, 1]) * (aControlPredTrajectory[2, 1] - aControlPredTrajectory[1, 1]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[2, 2] - aControlPredTrajectory[1, 2]) * (aControlPredTrajectory[2, 2] - aControlPredTrajectory[1, 2]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[2, 3] - aControlPredTrajectory[1, 3]) * (aControlPredTrajectory[2, 3] - aControlPredTrajectory[1, 3]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[2, 4] - aControlPredTrajectory[1, 4]) * (aControlPredTrajectory[2, 4] - aControlPredTrajectory[1, 4]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[2, 5] - aControlPredTrajectory[1, 5]) * (aControlPredTrajectory[2, 5] - aControlPredTrajectory[1, 5]));

(* Stage Cost k = 3 *)
rCostTracking := rCostTracking + (mQ_StateWeight[1, 1] * (aStatePredTrajectory[3, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[3, 1] - aDesiredState_x_SP[1]));
rCostTracking := rCostTracking + (mQ_StateWeight[2, 2] * (aStatePredTrajectory[3, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[3, 2] - aDesiredState_x_SP[2]));
rCostTracking := rCostTracking + (mQ_StateWeight[3, 3] * (aStatePredTrajectory[3, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[3, 3] - aDesiredState_x_SP[3]));
rCostTracking := rCostTracking + (mQ_StateWeight[4, 4] * (aStatePredTrajectory[3, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[3, 4] - aDesiredState_x_SP[4]));
rCostTracking := rCostTracking + (mQ_StateWeight[5, 5] * (aStatePredTrajectory[3, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[3, 5] - aDesiredState_x_SP[5]));
rCostTracking := rCostTracking + (mQ_StateWeight[6, 6] * (aStatePredTrajectory[3, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[3, 6] - aDesiredState_x_SP[6]));
rCostTracking := rCostTracking + (mQ_StateWeight[7, 7] * (aStatePredTrajectory[3, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[3, 7] - aDesiredState_x_SP[7]));
rCostTracking := rCostTracking + (mQ_StateWeight[8, 8] * (aStatePredTrajectory[3, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[3, 8] - aDesiredState_x_SP[8]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[3, 1] - aControlPredTrajectory[2, 1]) * (aControlPredTrajectory[3, 1] - aControlPredTrajectory[2, 1]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[3, 2] - aControlPredTrajectory[2, 2]) * (aControlPredTrajectory[3, 2] - aControlPredTrajectory[2, 2]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[3, 3] - aControlPredTrajectory[2, 3]) * (aControlPredTrajectory[3, 3] - aControlPredTrajectory[2, 3]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[3, 4] - aControlPredTrajectory[2, 4]) * (aControlPredTrajectory[3, 4] - aControlPredTrajectory[2, 4]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[3, 5] - aControlPredTrajectory[2, 5]) * (aControlPredTrajectory[3, 5] - aControlPredTrajectory[2, 5]));

(* Stage Cost k = 4 *)
rCostTracking := rCostTracking + (mQ_StateWeight[1, 1] * (aStatePredTrajectory[4, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[4, 1] - aDesiredState_x_SP[1]));
rCostTracking := rCostTracking + (mQ_StateWeight[2, 2] * (aStatePredTrajectory[4, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[4, 2] - aDesiredState_x_SP[2]));
rCostTracking := rCostTracking + (mQ_StateWeight[3, 3] * (aStatePredTrajectory[4, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[4, 3] - aDesiredState_x_SP[3]));
rCostTracking := rCostTracking + (mQ_StateWeight[4, 4] * (aStatePredTrajectory[4, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[4, 4] - aDesiredState_x_SP[4]));
rCostTracking := rCostTracking + (mQ_StateWeight[5, 5] * (aStatePredTrajectory[4, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[4, 5] - aDesiredState_x_SP[5]));
rCostTracking := rCostTracking + (mQ_StateWeight[6, 6] * (aStatePredTrajectory[4, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[4, 6] - aDesiredState_x_SP[6]));
rCostTracking := rCostTracking + (mQ_StateWeight[7, 7] * (aStatePredTrajectory[4, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[4, 7] - aDesiredState_x_SP[7]));
rCostTracking := rCostTracking + (mQ_StateWeight[8, 8] * (aStatePredTrajectory[4, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[4, 8] - aDesiredState_x_SP[8]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[4, 1] - aControlPredTrajectory[3, 1]) * (aControlPredTrajectory[4, 1] - aControlPredTrajectory[3, 1]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[4, 2] - aControlPredTrajectory[3, 2]) * (aControlPredTrajectory[4, 2] - aControlPredTrajectory[3, 2]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[4, 3] - aControlPredTrajectory[3, 3]) * (aControlPredTrajectory[4, 3] - aControlPredTrajectory[3, 3]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[4, 4] - aControlPredTrajectory[3, 4]) * (aControlPredTrajectory[4, 4] - aControlPredTrajectory[3, 4]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[4, 5] - aControlPredTrajectory[3, 5]) * (aControlPredTrajectory[4, 5] - aControlPredTrajectory[3, 5]));

(* Stage Cost k = 5 *)
rCostTracking := rCostTracking + (mQ_StateWeight[1, 1] * (aStatePredTrajectory[5, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[5, 1] - aDesiredState_x_SP[1]));
rCostTracking := rCostTracking + (mQ_StateWeight[2, 2] * (aStatePredTrajectory[5, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[5, 2] - aDesiredState_x_SP[2]));
rCostTracking := rCostTracking + (mQ_StateWeight[3, 3] * (aStatePredTrajectory[5, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[5, 3] - aDesiredState_x_SP[3]));
rCostTracking := rCostTracking + (mQ_StateWeight[4, 4] * (aStatePredTrajectory[5, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[5, 4] - aDesiredState_x_SP[4]));
rCostTracking := rCostTracking + (mQ_StateWeight[5, 5] * (aStatePredTrajectory[5, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[5, 5] - aDesiredState_x_SP[5]));
rCostTracking := rCostTracking + (mQ_StateWeight[6, 6] * (aStatePredTrajectory[5, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[5, 6] - aDesiredState_x_SP[6]));
rCostTracking := rCostTracking + (mQ_StateWeight[7, 7] * (aStatePredTrajectory[5, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[5, 7] - aDesiredState_x_SP[7]));
rCostTracking := rCostTracking + (mQ_StateWeight[8, 8] * (aStatePredTrajectory[5, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[5, 8] - aDesiredState_x_SP[8]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[5, 1] - aControlPredTrajectory[4, 1]) * (aControlPredTrajectory[5, 1] - aControlPredTrajectory[4, 1]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[5, 2] - aControlPredTrajectory[4, 2]) * (aControlPredTrajectory[5, 2] - aControlPredTrajectory[4, 2]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[5, 3] - aControlPredTrajectory[4, 3]) * (aControlPredTrajectory[5, 3] - aControlPredTrajectory[4, 3]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[5, 4] - aControlPredTrajectory[4, 4]) * (aControlPredTrajectory[5, 4] - aControlPredTrajectory[4, 4]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[5, 5] - aControlPredTrajectory[4, 5]) * (aControlPredTrajectory[5, 5] - aControlPredTrajectory[4, 5]));

(* Stage Cost k = 6 *)
rCostTracking := rCostTracking + (mQ_StateWeight[1, 1] * (aStatePredTrajectory[6, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[6, 1] - aDesiredState_x_SP[1]));
rCostTracking := rCostTracking + (mQ_StateWeight[2, 2] * (aStatePredTrajectory[6, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[6, 2] - aDesiredState_x_SP[2]));
rCostTracking := rCostTracking + (mQ_StateWeight[3, 3] * (aStatePredTrajectory[6, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[6, 3] - aDesiredState_x_SP[3]));
rCostTracking := rCostTracking + (mQ_StateWeight[4, 4] * (aStatePredTrajectory[6, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[6, 4] - aDesiredState_x_SP[4]));
rCostTracking := rCostTracking + (mQ_StateWeight[5, 5] * (aStatePredTrajectory[6, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[6, 5] - aDesiredState_x_SP[5]));
rCostTracking := rCostTracking + (mQ_StateWeight[6, 6] * (aStatePredTrajectory[6, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[6, 6] - aDesiredState_x_SP[6]));
rCostTracking := rCostTracking + (mQ_StateWeight[7, 7] * (aStatePredTrajectory[6, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[6, 7] - aDesiredState_x_SP[7]));
rCostTracking := rCostTracking + (mQ_StateWeight[8, 8] * (aStatePredTrajectory[6, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[6, 8] - aDesiredState_x_SP[8]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[6, 1] - aControlPredTrajectory[5, 1]) * (aControlPredTrajectory[6, 1] - aControlPredTrajectory[5, 1]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[6, 2] - aControlPredTrajectory[5, 2]) * (aControlPredTrajectory[6, 2] - aControlPredTrajectory[5, 2]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[6, 3] - aControlPredTrajectory[5, 3]) * (aControlPredTrajectory[6, 3] - aControlPredTrajectory[5, 3]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[6, 4] - aControlPredTrajectory[5, 4]) * (aControlPredTrajectory[6, 4] - aControlPredTrajectory[5, 4]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[6, 5] - aControlPredTrajectory[5, 5]) * (aControlPredTrajectory[6, 5] - aControlPredTrajectory[5, 5]));

(* Stage Cost k = 7 *)
rCostTracking := rCostTracking + (mQ_StateWeight[1, 1] * (aStatePredTrajectory[7, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[7, 1] - aDesiredState_x_SP[1]));
rCostTracking := rCostTracking + (mQ_StateWeight[2, 2] * (aStatePredTrajectory[7, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[7, 2] - aDesiredState_x_SP[2]));
rCostTracking := rCostTracking + (mQ_StateWeight[3, 3] * (aStatePredTrajectory[7, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[7, 3] - aDesiredState_x_SP[3]));
rCostTracking := rCostTracking + (mQ_StateWeight[4, 4] * (aStatePredTrajectory[7, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[7, 4] - aDesiredState_x_SP[4]));
rCostTracking := rCostTracking + (mQ_StateWeight[5, 5] * (aStatePredTrajectory[7, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[7, 5] - aDesiredState_x_SP[5]));
rCostTracking := rCostTracking + (mQ_StateWeight[6, 6] * (aStatePredTrajectory[7, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[7, 6] - aDesiredState_x_SP[6]));
rCostTracking := rCostTracking + (mQ_StateWeight[7, 7] * (aStatePredTrajectory[7, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[7, 7] - aDesiredState_x_SP[7]));
rCostTracking := rCostTracking + (mQ_StateWeight[8, 8] * (aStatePredTrajectory[7, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[7, 8] - aDesiredState_x_SP[8]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[7, 1] - aControlPredTrajectory[6, 1]) * (aControlPredTrajectory[7, 1] - aControlPredTrajectory[6, 1]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[7, 2] - aControlPredTrajectory[6, 2]) * (aControlPredTrajectory[7, 2] - aControlPredTrajectory[6, 2]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[7, 3] - aControlPredTrajectory[6, 3]) * (aControlPredTrajectory[7, 3] - aControlPredTrajectory[6, 3]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[7, 4] - aControlPredTrajectory[6, 4]) * (aControlPredTrajectory[7, 4] - aControlPredTrajectory[6, 4]));
rCostEffort := rCostEffort + (mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[7, 5] - aControlPredTrajectory[6, 5]) * (aControlPredTrajectory[7, 5] - aControlPredTrajectory[6, 5]));

(* Terminal Cost at k = 8 *)
rCostTerminal := rCostTerminal + (mP_TerminalWeight[1, 1] * (aStatePredTrajectory[8, 1] - aDesiredState_x_SP[1]) * (aStatePredTrajectory[8, 1] - aDesiredState_x_SP[1]));
rCostTerminal := rCostTerminal + (mP_TerminalWeight[2, 2] * (aStatePredTrajectory[8, 2] - aDesiredState_x_SP[2]) * (aStatePredTrajectory[8, 2] - aDesiredState_x_SP[2]));
rCostTerminal := rCostTerminal + (mP_TerminalWeight[3, 3] * (aStatePredTrajectory[8, 3] - aDesiredState_x_SP[3]) * (aStatePredTrajectory[8, 3] - aDesiredState_x_SP[3]));
rCostTerminal := rCostTerminal + (mP_TerminalWeight[4, 4] * (aStatePredTrajectory[8, 4] - aDesiredState_x_SP[4]) * (aStatePredTrajectory[8, 4] - aDesiredState_x_SP[4]));
rCostTerminal := rCostTerminal + (mP_TerminalWeight[5, 5] * (aStatePredTrajectory[8, 5] - aDesiredState_x_SP[5]) * (aStatePredTrajectory[8, 5] - aDesiredState_x_SP[5]));
rCostTerminal := rCostTerminal + (mP_TerminalWeight[6, 6] * (aStatePredTrajectory[8, 6] - aDesiredState_x_SP[6]) * (aStatePredTrajectory[8, 6] - aDesiredState_x_SP[6]));
rCostTerminal := rCostTerminal + (mP_TerminalWeight[7, 7] * (aStatePredTrajectory[8, 7] - aDesiredState_x_SP[7]) * (aStatePredTrajectory[8, 7] - aDesiredState_x_SP[7]));
rCostTerminal := rCostTerminal + (mP_TerminalWeight[8, 8] * (aStatePredTrajectory[8, 8] - aDesiredState_x_SP[8]) * (aStatePredTrajectory[8, 8] - aDesiredState_x_SP[8]));

rCostFunction_J := rCostTracking + rCostEffort + rCostTerminal;

(* ==================================================================================== *)
(* 3. BACKWARD ADJOINT COSTATE RECURSION (PONTRYAGIN MAXIMUM PRINCIPLE)                *)
(* lambda[8] = 2 * P * (x[8] - x_sp)                                                  *)
(* lambda[k] = 2 * Q * (x[k] - x_sp) + A^T * lambda[k+1]                              *)
(* ==================================================================================== *)
(* Terminal Adjoint Vector lambda[8] *)
aAdjointLambdaTraj[8, 1] := 2.0 * mP_TerminalWeight[1, 1] * (aStatePredTrajectory[8, 1] - aDesiredState_x_SP[1]);
aAdjointLambdaTraj[8, 2] := 2.0 * mP_TerminalWeight[2, 2] * (aStatePredTrajectory[8, 2] - aDesiredState_x_SP[2]);
aAdjointLambdaTraj[8, 3] := 2.0 * mP_TerminalWeight[3, 3] * (aStatePredTrajectory[8, 3] - aDesiredState_x_SP[3]);
aAdjointLambdaTraj[8, 4] := 2.0 * mP_TerminalWeight[4, 4] * (aStatePredTrajectory[8, 4] - aDesiredState_x_SP[4]);
aAdjointLambdaTraj[8, 5] := 2.0 * mP_TerminalWeight[5, 5] * (aStatePredTrajectory[8, 5] - aDesiredState_x_SP[5]);
aAdjointLambdaTraj[8, 6] := 2.0 * mP_TerminalWeight[6, 6] * (aStatePredTrajectory[8, 6] - aDesiredState_x_SP[6]);
aAdjointLambdaTraj[8, 7] := 2.0 * mP_TerminalWeight[7, 7] * (aStatePredTrajectory[8, 7] - aDesiredState_x_SP[7]);
aAdjointLambdaTraj[8, 8] := 2.0 * mP_TerminalWeight[8, 8] * (aStatePredTrajectory[8, 8] - aDesiredState_x_SP[8]);

(* Adjoint Vector lambda[7] *)
aAdjointLambdaTraj[7, 1] := (2.0 * mQ_StateWeight[1, 1] * (aStatePredTrajectory[7, 1] - aDesiredState_x_SP[1])) + ((mA[1, 1] * aAdjointLambdaTraj[8, 1]) + (mA[2, 1] * aAdjointLambdaTraj[8, 2]) + (mA[3, 1] * aAdjointLambdaTraj[8, 3]) + (mA[4, 1] * aAdjointLambdaTraj[8, 4]) + (mA[5, 1] * aAdjointLambdaTraj[8, 5]) + (mA[6, 1] * aAdjointLambdaTraj[8, 6]) + (mA[7, 1] * aAdjointLambdaTraj[8, 7]) + (mA[8, 1] * aAdjointLambdaTraj[8, 8]));
aAdjointLambdaTraj[7, 2] := (2.0 * mQ_StateWeight[2, 2] * (aStatePredTrajectory[7, 2] - aDesiredState_x_SP[2])) + ((mA[1, 2] * aAdjointLambdaTraj[8, 1]) + (mA[2, 2] * aAdjointLambdaTraj[8, 2]) + (mA[3, 2] * aAdjointLambdaTraj[8, 3]) + (mA[4, 2] * aAdjointLambdaTraj[8, 4]) + (mA[5, 2] * aAdjointLambdaTraj[8, 5]) + (mA[6, 2] * aAdjointLambdaTraj[8, 6]) + (mA[7, 2] * aAdjointLambdaTraj[8, 7]) + (mA[8, 2] * aAdjointLambdaTraj[8, 8]));
aAdjointLambdaTraj[7, 3] := (2.0 * mQ_StateWeight[3, 3] * (aStatePredTrajectory[7, 3] - aDesiredState_x_SP[3])) + ((mA[1, 3] * aAdjointLambdaTraj[8, 1]) + (mA[2, 3] * aAdjointLambdaTraj[8, 2]) + (mA[3, 3] * aAdjointLambdaTraj[8, 3]) + (mA[4, 3] * aAdjointLambdaTraj[8, 4]) + (mA[5, 3] * aAdjointLambdaTraj[8, 5]) + (mA[6, 3] * aAdjointLambdaTraj[8, 6]) + (mA[7, 3] * aAdjointLambdaTraj[8, 7]) + (mA[8, 3] * aAdjointLambdaTraj[8, 8]));
aAdjointLambdaTraj[7, 4] := (2.0 * mQ_StateWeight[4, 4] * (aStatePredTrajectory[7, 4] - aDesiredState_x_SP[4])) + ((mA[1, 4] * aAdjointLambdaTraj[8, 1]) + (mA[2, 4] * aAdjointLambdaTraj[8, 2]) + (mA[3, 4] * aAdjointLambdaTraj[8, 3]) + (mA[4, 4] * aAdjointLambdaTraj[8, 4]) + (mA[5, 4] * aAdjointLambdaTraj[8, 5]) + (mA[6, 4] * aAdjointLambdaTraj[8, 6]) + (mA[7, 4] * aAdjointLambdaTraj[8, 7]) + (mA[8, 4] * aAdjointLambdaTraj[8, 8]));
aAdjointLambdaTraj[7, 5] := (2.0 * mQ_StateWeight[5, 5] * (aStatePredTrajectory[7, 5] - aDesiredState_x_SP[5])) + ((mA[1, 5] * aAdjointLambdaTraj[8, 1]) + (mA[2, 5] * aAdjointLambdaTraj[8, 2]) + (mA[3, 5] * aAdjointLambdaTraj[8, 3]) + (mA[4, 5] * aAdjointLambdaTraj[8, 4]) + (mA[5, 5] * aAdjointLambdaTraj[8, 5]) + (mA[6, 5] * aAdjointLambdaTraj[8, 6]) + (mA[7, 5] * aAdjointLambdaTraj[8, 7]) + (mA[8, 5] * aAdjointLambdaTraj[8, 8]));
aAdjointLambdaTraj[7, 6] := (2.0 * mQ_StateWeight[6, 6] * (aStatePredTrajectory[7, 6] - aDesiredState_x_SP[6])) + ((mA[1, 6] * aAdjointLambdaTraj[8, 1]) + (mA[2, 6] * aAdjointLambdaTraj[8, 2]) + (mA[3, 6] * aAdjointLambdaTraj[8, 3]) + (mA[4, 6] * aAdjointLambdaTraj[8, 4]) + (mA[5, 6] * aAdjointLambdaTraj[8, 5]) + (mA[6, 6] * aAdjointLambdaTraj[8, 6]) + (mA[7, 6] * aAdjointLambdaTraj[8, 7]) + (mA[8, 6] * aAdjointLambdaTraj[8, 8]));
aAdjointLambdaTraj[7, 7] := (2.0 * mQ_StateWeight[7, 7] * (aStatePredTrajectory[7, 7] - aDesiredState_x_SP[7])) + ((mA[1, 7] * aAdjointLambdaTraj[8, 1]) + (mA[2, 7] * aAdjointLambdaTraj[8, 2]) + (mA[3, 7] * aAdjointLambdaTraj[8, 3]) + (mA[4, 7] * aAdjointLambdaTraj[8, 4]) + (mA[5, 7] * aAdjointLambdaTraj[8, 5]) + (mA[6, 7] * aAdjointLambdaTraj[8, 6]) + (mA[7, 7] * aAdjointLambdaTraj[8, 7]) + (mA[8, 7] * aAdjointLambdaTraj[8, 8]));
aAdjointLambdaTraj[7, 8] := (2.0 * mQ_StateWeight[8, 8] * (aStatePredTrajectory[7, 8] - aDesiredState_x_SP[8])) + ((mA[1, 8] * aAdjointLambdaTraj[8, 1]) + (mA[2, 8] * aAdjointLambdaTraj[8, 2]) + (mA[3, 8] * aAdjointLambdaTraj[8, 3]) + (mA[4, 8] * aAdjointLambdaTraj[8, 4]) + (mA[5, 8] * aAdjointLambdaTraj[8, 5]) + (mA[6, 8] * aAdjointLambdaTraj[8, 6]) + (mA[7, 8] * aAdjointLambdaTraj[8, 7]) + (mA[8, 8] * aAdjointLambdaTraj[8, 8]));

(* Adjoint Vector lambda[6] *)
aAdjointLambdaTraj[6, 1] := (2.0 * mQ_StateWeight[1, 1] * (aStatePredTrajectory[6, 1] - aDesiredState_x_SP[1])) + ((mA[1, 1] * aAdjointLambdaTraj[7, 1]) + (mA[2, 1] * aAdjointLambdaTraj[7, 2]) + (mA[3, 1] * aAdjointLambdaTraj[7, 3]) + (mA[4, 1] * aAdjointLambdaTraj[7, 4]) + (mA[5, 1] * aAdjointLambdaTraj[7, 5]) + (mA[6, 1] * aAdjointLambdaTraj[7, 6]) + (mA[7, 1] * aAdjointLambdaTraj[7, 7]) + (mA[8, 1] * aAdjointLambdaTraj[7, 8]));
aAdjointLambdaTraj[6, 2] := (2.0 * mQ_StateWeight[2, 2] * (aStatePredTrajectory[6, 2] - aDesiredState_x_SP[2])) + ((mA[1, 2] * aAdjointLambdaTraj[7, 1]) + (mA[2, 2] * aAdjointLambdaTraj[7, 2]) + (mA[3, 2] * aAdjointLambdaTraj[7, 3]) + (mA[4, 2] * aAdjointLambdaTraj[7, 4]) + (mA[5, 2] * aAdjointLambdaTraj[7, 5]) + (mA[6, 2] * aAdjointLambdaTraj[7, 6]) + (mA[7, 2] * aAdjointLambdaTraj[7, 7]) + (mA[8, 2] * aAdjointLambdaTraj[7, 8]));
aAdjointLambdaTraj[6, 3] := (2.0 * mQ_StateWeight[3, 3] * (aStatePredTrajectory[6, 3] - aDesiredState_x_SP[3])) + ((mA[1, 3] * aAdjointLambdaTraj[7, 1]) + (mA[2, 3] * aAdjointLambdaTraj[7, 2]) + (mA[3, 3] * aAdjointLambdaTraj[7, 3]) + (mA[4, 3] * aAdjointLambdaTraj[7, 4]) + (mA[5, 3] * aAdjointLambdaTraj[7, 5]) + (mA[6, 3] * aAdjointLambdaTraj[7, 6]) + (mA[7, 3] * aAdjointLambdaTraj[7, 7]) + (mA[8, 3] * aAdjointLambdaTraj[7, 8]));
aAdjointLambdaTraj[6, 4] := (2.0 * mQ_StateWeight[4, 4] * (aStatePredTrajectory[6, 4] - aDesiredState_x_SP[4])) + ((mA[1, 4] * aAdjointLambdaTraj[7, 1]) + (mA[2, 4] * aAdjointLambdaTraj[7, 2]) + (mA[3, 4] * aAdjointLambdaTraj[7, 3]) + (mA[4, 4] * aAdjointLambdaTraj[7, 4]) + (mA[5, 4] * aAdjointLambdaTraj[7, 5]) + (mA[6, 4] * aAdjointLambdaTraj[7, 6]) + (mA[7, 4] * aAdjointLambdaTraj[7, 7]) + (mA[8, 4] * aAdjointLambdaTraj[7, 8]));
aAdjointLambdaTraj[6, 5] := (2.0 * mQ_StateWeight[5, 5] * (aStatePredTrajectory[6, 5] - aDesiredState_x_SP[5])) + ((mA[1, 5] * aAdjointLambdaTraj[7, 1]) + (mA[2, 5] * aAdjointLambdaTraj[7, 2]) + (mA[3, 5] * aAdjointLambdaTraj[7, 3]) + (mA[4, 5] * aAdjointLambdaTraj[7, 4]) + (mA[5, 5] * aAdjointLambdaTraj[7, 5]) + (mA[6, 5] * aAdjointLambdaTraj[7, 6]) + (mA[7, 5] * aAdjointLambdaTraj[7, 7]) + (mA[8, 5] * aAdjointLambdaTraj[7, 8]));
aAdjointLambdaTraj[6, 6] := (2.0 * mQ_StateWeight[6, 6] * (aStatePredTrajectory[6, 6] - aDesiredState_x_SP[6])) + ((mA[1, 6] * aAdjointLambdaTraj[7, 1]) + (mA[2, 6] * aAdjointLambdaTraj[7, 2]) + (mA[3, 6] * aAdjointLambdaTraj[7, 3]) + (mA[4, 6] * aAdjointLambdaTraj[7, 4]) + (mA[5, 6] * aAdjointLambdaTraj[7, 5]) + (mA[6, 6] * aAdjointLambdaTraj[7, 6]) + (mA[7, 6] * aAdjointLambdaTraj[7, 7]) + (mA[8, 6] * aAdjointLambdaTraj[7, 8]));
aAdjointLambdaTraj[6, 7] := (2.0 * mQ_StateWeight[7, 7] * (aStatePredTrajectory[6, 7] - aDesiredState_x_SP[7])) + ((mA[1, 7] * aAdjointLambdaTraj[7, 1]) + (mA[2, 7] * aAdjointLambdaTraj[7, 2]) + (mA[3, 7] * aAdjointLambdaTraj[7, 3]) + (mA[4, 7] * aAdjointLambdaTraj[7, 4]) + (mA[5, 7] * aAdjointLambdaTraj[7, 5]) + (mA[6, 7] * aAdjointLambdaTraj[7, 6]) + (mA[7, 7] * aAdjointLambdaTraj[7, 7]) + (mA[8, 7] * aAdjointLambdaTraj[7, 8]));
aAdjointLambdaTraj[6, 8] := (2.0 * mQ_StateWeight[8, 8] * (aStatePredTrajectory[6, 8] - aDesiredState_x_SP[8])) + ((mA[1, 8] * aAdjointLambdaTraj[7, 1]) + (mA[2, 8] * aAdjointLambdaTraj[7, 2]) + (mA[3, 8] * aAdjointLambdaTraj[7, 3]) + (mA[4, 8] * aAdjointLambdaTraj[7, 4]) + (mA[5, 8] * aAdjointLambdaTraj[7, 5]) + (mA[6, 8] * aAdjointLambdaTraj[7, 6]) + (mA[7, 8] * aAdjointLambdaTraj[7, 7]) + (mA[8, 8] * aAdjointLambdaTraj[7, 8]));

(* Adjoint Vector lambda[5] *)
aAdjointLambdaTraj[5, 1] := (2.0 * mQ_StateWeight[1, 1] * (aStatePredTrajectory[5, 1] - aDesiredState_x_SP[1])) + ((mA[1, 1] * aAdjointLambdaTraj[6, 1]) + (mA[2, 1] * aAdjointLambdaTraj[6, 2]) + (mA[3, 1] * aAdjointLambdaTraj[6, 3]) + (mA[4, 1] * aAdjointLambdaTraj[6, 4]) + (mA[5, 1] * aAdjointLambdaTraj[6, 5]) + (mA[6, 1] * aAdjointLambdaTraj[6, 6]) + (mA[7, 1] * aAdjointLambdaTraj[6, 7]) + (mA[8, 1] * aAdjointLambdaTraj[6, 8]));
aAdjointLambdaTraj[5, 2] := (2.0 * mQ_StateWeight[2, 2] * (aStatePredTrajectory[5, 2] - aDesiredState_x_SP[2])) + ((mA[1, 2] * aAdjointLambdaTraj[6, 1]) + (mA[2, 2] * aAdjointLambdaTraj[6, 2]) + (mA[3, 2] * aAdjointLambdaTraj[6, 3]) + (mA[4, 2] * aAdjointLambdaTraj[6, 4]) + (mA[5, 2] * aAdjointLambdaTraj[6, 5]) + (mA[6, 2] * aAdjointLambdaTraj[6, 6]) + (mA[7, 2] * aAdjointLambdaTraj[6, 7]) + (mA[8, 2] * aAdjointLambdaTraj[6, 8]));
aAdjointLambdaTraj[5, 3] := (2.0 * mQ_StateWeight[3, 3] * (aStatePredTrajectory[5, 3] - aDesiredState_x_SP[3])) + ((mA[1, 3] * aAdjointLambdaTraj[6, 1]) + (mA[2, 3] * aAdjointLambdaTraj[6, 2]) + (mA[3, 3] * aAdjointLambdaTraj[6, 3]) + (mA[4, 3] * aAdjointLambdaTraj[6, 4]) + (mA[5, 3] * aAdjointLambdaTraj[6, 5]) + (mA[6, 3] * aAdjointLambdaTraj[6, 6]) + (mA[7, 3] * aAdjointLambdaTraj[6, 7]) + (mA[8, 3] * aAdjointLambdaTraj[6, 8]));
aAdjointLambdaTraj[5, 4] := (2.0 * mQ_StateWeight[4, 4] * (aStatePredTrajectory[5, 4] - aDesiredState_x_SP[4])) + ((mA[1, 4] * aAdjointLambdaTraj[6, 1]) + (mA[2, 4] * aAdjointLambdaTraj[6, 2]) + (mA[3, 4] * aAdjointLambdaTraj[6, 3]) + (mA[4, 4] * aAdjointLambdaTraj[6, 4]) + (mA[5, 4] * aAdjointLambdaTraj[6, 5]) + (mA[6, 4] * aAdjointLambdaTraj[6, 6]) + (mA[7, 4] * aAdjointLambdaTraj[6, 7]) + (mA[8, 4] * aAdjointLambdaTraj[6, 8]));
aAdjointLambdaTraj[5, 5] := (2.0 * mQ_StateWeight[5, 5] * (aStatePredTrajectory[5, 5] - aDesiredState_x_SP[5])) + ((mA[1, 5] * aAdjointLambdaTraj[6, 1]) + (mA[2, 5] * aAdjointLambdaTraj[6, 2]) + (mA[3, 5] * aAdjointLambdaTraj[6, 3]) + (mA[4, 5] * aAdjointLambdaTraj[6, 4]) + (mA[5, 5] * aAdjointLambdaTraj[6, 5]) + (mA[6, 5] * aAdjointLambdaTraj[6, 6]) + (mA[7, 5] * aAdjointLambdaTraj[6, 7]) + (mA[8, 5] * aAdjointLambdaTraj[6, 8]));
aAdjointLambdaTraj[5, 6] := (2.0 * mQ_StateWeight[6, 6] * (aStatePredTrajectory[5, 6] - aDesiredState_x_SP[6])) + ((mA[1, 6] * aAdjointLambdaTraj[6, 1]) + (mA[2, 6] * aAdjointLambdaTraj[6, 2]) + (mA[3, 6] * aAdjointLambdaTraj[6, 3]) + (mA[4, 6] * aAdjointLambdaTraj[6, 4]) + (mA[5, 6] * aAdjointLambdaTraj[6, 5]) + (mA[6, 6] * aAdjointLambdaTraj[6, 6]) + (mA[7, 6] * aAdjointLambdaTraj[6, 7]) + (mA[8, 6] * aAdjointLambdaTraj[6, 8]));
aAdjointLambdaTraj[5, 7] := (2.0 * mQ_StateWeight[7, 7] * (aStatePredTrajectory[5, 7] - aDesiredState_x_SP[7])) + ((mA[1, 7] * aAdjointLambdaTraj[6, 1]) + (mA[2, 7] * aAdjointLambdaTraj[6, 2]) + (mA[3, 7] * aAdjointLambdaTraj[6, 3]) + (mA[4, 7] * aAdjointLambdaTraj[6, 4]) + (mA[5, 7] * aAdjointLambdaTraj[6, 5]) + (mA[6, 7] * aAdjointLambdaTraj[6, 6]) + (mA[7, 7] * aAdjointLambdaTraj[6, 7]) + (mA[8, 7] * aAdjointLambdaTraj[6, 8]));
aAdjointLambdaTraj[5, 8] := (2.0 * mQ_StateWeight[8, 8] * (aStatePredTrajectory[5, 8] - aDesiredState_x_SP[8])) + ((mA[1, 8] * aAdjointLambdaTraj[6, 1]) + (mA[2, 8] * aAdjointLambdaTraj[6, 2]) + (mA[3, 8] * aAdjointLambdaTraj[6, 3]) + (mA[4, 8] * aAdjointLambdaTraj[6, 4]) + (mA[5, 8] * aAdjointLambdaTraj[6, 5]) + (mA[6, 8] * aAdjointLambdaTraj[6, 6]) + (mA[7, 8] * aAdjointLambdaTraj[6, 7]) + (mA[8, 8] * aAdjointLambdaTraj[6, 8]));

(* Adjoint Vector lambda[4] *)
aAdjointLambdaTraj[4, 1] := (2.0 * mQ_StateWeight[1, 1] * (aStatePredTrajectory[4, 1] - aDesiredState_x_SP[1])) + ((mA[1, 1] * aAdjointLambdaTraj[5, 1]) + (mA[2, 1] * aAdjointLambdaTraj[5, 2]) + (mA[3, 1] * aAdjointLambdaTraj[5, 3]) + (mA[4, 1] * aAdjointLambdaTraj[5, 4]) + (mA[5, 1] * aAdjointLambdaTraj[5, 5]) + (mA[6, 1] * aAdjointLambdaTraj[5, 6]) + (mA[7, 1] * aAdjointLambdaTraj[5, 7]) + (mA[8, 1] * aAdjointLambdaTraj[5, 8]));
aAdjointLambdaTraj[4, 2] := (2.0 * mQ_StateWeight[2, 2] * (aStatePredTrajectory[4, 2] - aDesiredState_x_SP[2])) + ((mA[1, 2] * aAdjointLambdaTraj[5, 1]) + (mA[2, 2] * aAdjointLambdaTraj[5, 2]) + (mA[3, 2] * aAdjointLambdaTraj[5, 3]) + (mA[4, 2] * aAdjointLambdaTraj[5, 4]) + (mA[5, 2] * aAdjointLambdaTraj[5, 5]) + (mA[6, 2] * aAdjointLambdaTraj[5, 6]) + (mA[7, 2] * aAdjointLambdaTraj[5, 7]) + (mA[8, 2] * aAdjointLambdaTraj[5, 8]));
aAdjointLambdaTraj[4, 3] := (2.0 * mQ_StateWeight[3, 3] * (aStatePredTrajectory[4, 3] - aDesiredState_x_SP[3])) + ((mA[1, 3] * aAdjointLambdaTraj[5, 1]) + (mA[2, 3] * aAdjointLambdaTraj[5, 2]) + (mA[3, 3] * aAdjointLambdaTraj[5, 3]) + (mA[4, 3] * aAdjointLambdaTraj[5, 4]) + (mA[5, 3] * aAdjointLambdaTraj[5, 5]) + (mA[6, 3] * aAdjointLambdaTraj[5, 6]) + (mA[7, 3] * aAdjointLambdaTraj[5, 7]) + (mA[8, 3] * aAdjointLambdaTraj[5, 8]));
aAdjointLambdaTraj[4, 4] := (2.0 * mQ_StateWeight[4, 4] * (aStatePredTrajectory[4, 4] - aDesiredState_x_SP[4])) + ((mA[1, 4] * aAdjointLambdaTraj[5, 1]) + (mA[2, 4] * aAdjointLambdaTraj[5, 2]) + (mA[3, 4] * aAdjointLambdaTraj[5, 3]) + (mA[4, 4] * aAdjointLambdaTraj[5, 4]) + (mA[5, 4] * aAdjointLambdaTraj[5, 5]) + (mA[6, 4] * aAdjointLambdaTraj[5, 6]) + (mA[7, 4] * aAdjointLambdaTraj[5, 7]) + (mA[8, 4] * aAdjointLambdaTraj[5, 8]));
aAdjointLambdaTraj[4, 5] := (2.0 * mQ_StateWeight[5, 5] * (aStatePredTrajectory[4, 5] - aDesiredState_x_SP[5])) + ((mA[1, 5] * aAdjointLambdaTraj[5, 1]) + (mA[2, 5] * aAdjointLambdaTraj[5, 2]) + (mA[3, 5] * aAdjointLambdaTraj[5, 3]) + (mA[4, 5] * aAdjointLambdaTraj[5, 4]) + (mA[5, 5] * aAdjointLambdaTraj[5, 5]) + (mA[6, 5] * aAdjointLambdaTraj[5, 6]) + (mA[7, 5] * aAdjointLambdaTraj[5, 7]) + (mA[8, 5] * aAdjointLambdaTraj[5, 8]));
aAdjointLambdaTraj[4, 6] := (2.0 * mQ_StateWeight[6, 6] * (aStatePredTrajectory[4, 6] - aDesiredState_x_SP[6])) + ((mA[1, 6] * aAdjointLambdaTraj[5, 1]) + (mA[2, 6] * aAdjointLambdaTraj[5, 2]) + (mA[3, 6] * aAdjointLambdaTraj[5, 3]) + (mA[4, 6] * aAdjointLambdaTraj[5, 4]) + (mA[5, 6] * aAdjointLambdaTraj[5, 5]) + (mA[6, 6] * aAdjointLambdaTraj[5, 6]) + (mA[7, 6] * aAdjointLambdaTraj[5, 7]) + (mA[8, 6] * aAdjointLambdaTraj[5, 8]));
aAdjointLambdaTraj[4, 7] := (2.0 * mQ_StateWeight[7, 7] * (aStatePredTrajectory[4, 7] - aDesiredState_x_SP[7])) + ((mA[1, 7] * aAdjointLambdaTraj[5, 1]) + (mA[2, 7] * aAdjointLambdaTraj[5, 2]) + (mA[3, 7] * aAdjointLambdaTraj[5, 3]) + (mA[4, 7] * aAdjointLambdaTraj[5, 4]) + (mA[5, 7] * aAdjointLambdaTraj[5, 5]) + (mA[6, 7] * aAdjointLambdaTraj[5, 6]) + (mA[7, 7] * aAdjointLambdaTraj[5, 7]) + (mA[8, 7] * aAdjointLambdaTraj[5, 8]));
aAdjointLambdaTraj[4, 8] := (2.0 * mQ_StateWeight[8, 8] * (aStatePredTrajectory[4, 8] - aDesiredState_x_SP[8])) + ((mA[1, 8] * aAdjointLambdaTraj[5, 1]) + (mA[2, 8] * aAdjointLambdaTraj[5, 2]) + (mA[3, 8] * aAdjointLambdaTraj[5, 3]) + (mA[4, 8] * aAdjointLambdaTraj[5, 4]) + (mA[5, 8] * aAdjointLambdaTraj[5, 5]) + (mA[6, 8] * aAdjointLambdaTraj[5, 6]) + (mA[7, 8] * aAdjointLambdaTraj[5, 7]) + (mA[8, 8] * aAdjointLambdaTraj[5, 8]));

(* Adjoint Vector lambda[3] *)
aAdjointLambdaTraj[3, 1] := (2.0 * mQ_StateWeight[1, 1] * (aStatePredTrajectory[3, 1] - aDesiredState_x_SP[1])) + ((mA[1, 1] * aAdjointLambdaTraj[4, 1]) + (mA[2, 1] * aAdjointLambdaTraj[4, 2]) + (mA[3, 1] * aAdjointLambdaTraj[4, 3]) + (mA[4, 1] * aAdjointLambdaTraj[4, 4]) + (mA[5, 1] * aAdjointLambdaTraj[4, 5]) + (mA[6, 1] * aAdjointLambdaTraj[4, 6]) + (mA[7, 1] * aAdjointLambdaTraj[4, 7]) + (mA[8, 1] * aAdjointLambdaTraj[4, 8]));
aAdjointLambdaTraj[3, 2] := (2.0 * mQ_StateWeight[2, 2] * (aStatePredTrajectory[3, 2] - aDesiredState_x_SP[2])) + ((mA[1, 2] * aAdjointLambdaTraj[4, 1]) + (mA[2, 2] * aAdjointLambdaTraj[4, 2]) + (mA[3, 2] * aAdjointLambdaTraj[4, 3]) + (mA[4, 2] * aAdjointLambdaTraj[4, 4]) + (mA[5, 2] * aAdjointLambdaTraj[4, 5]) + (mA[6, 2] * aAdjointLambdaTraj[4, 6]) + (mA[7, 2] * aAdjointLambdaTraj[4, 7]) + (mA[8, 2] * aAdjointLambdaTraj[4, 8]));
aAdjointLambdaTraj[3, 3] := (2.0 * mQ_StateWeight[3, 3] * (aStatePredTrajectory[3, 3] - aDesiredState_x_SP[3])) + ((mA[1, 3] * aAdjointLambdaTraj[4, 1]) + (mA[2, 3] * aAdjointLambdaTraj[4, 2]) + (mA[3, 3] * aAdjointLambdaTraj[4, 3]) + (mA[4, 3] * aAdjointLambdaTraj[4, 4]) + (mA[5, 3] * aAdjointLambdaTraj[4, 5]) + (mA[6, 3] * aAdjointLambdaTraj[4, 6]) + (mA[7, 3] * aAdjointLambdaTraj[4, 7]) + (mA[8, 3] * aAdjointLambdaTraj[4, 8]));
aAdjointLambdaTraj[3, 4] := (2.0 * mQ_StateWeight[4, 4] * (aStatePredTrajectory[3, 4] - aDesiredState_x_SP[4])) + ((mA[1, 4] * aAdjointLambdaTraj[4, 1]) + (mA[2, 4] * aAdjointLambdaTraj[4, 2]) + (mA[3, 4] * aAdjointLambdaTraj[4, 3]) + (mA[4, 4] * aAdjointLambdaTraj[4, 4]) + (mA[5, 4] * aAdjointLambdaTraj[4, 5]) + (mA[6, 4] * aAdjointLambdaTraj[4, 6]) + (mA[7, 4] * aAdjointLambdaTraj[4, 7]) + (mA[8, 4] * aAdjointLambdaTraj[4, 8]));
aAdjointLambdaTraj[3, 5] := (2.0 * mQ_StateWeight[5, 5] * (aStatePredTrajectory[3, 5] - aDesiredState_x_SP[5])) + ((mA[1, 5] * aAdjointLambdaTraj[4, 1]) + (mA[2, 5] * aAdjointLambdaTraj[4, 2]) + (mA[3, 5] * aAdjointLambdaTraj[4, 3]) + (mA[4, 5] * aAdjointLambdaTraj[4, 4]) + (mA[5, 5] * aAdjointLambdaTraj[4, 5]) + (mA[6, 5] * aAdjointLambdaTraj[4, 6]) + (mA[7, 5] * aAdjointLambdaTraj[4, 7]) + (mA[8, 5] * aAdjointLambdaTraj[4, 8]));
aAdjointLambdaTraj[3, 6] := (2.0 * mQ_StateWeight[6, 6] * (aStatePredTrajectory[3, 6] - aDesiredState_x_SP[6])) + ((mA[1, 6] * aAdjointLambdaTraj[4, 1]) + (mA[2, 6] * aAdjointLambdaTraj[4, 2]) + (mA[3, 6] * aAdjointLambdaTraj[4, 3]) + (mA[4, 6] * aAdjointLambdaTraj[4, 4]) + (mA[5, 6] * aAdjointLambdaTraj[4, 5]) + (mA[6, 6] * aAdjointLambdaTraj[4, 6]) + (mA[7, 6] * aAdjointLambdaTraj[4, 7]) + (mA[8, 6] * aAdjointLambdaTraj[4, 8]));
aAdjointLambdaTraj[3, 7] := (2.0 * mQ_StateWeight[7, 7] * (aStatePredTrajectory[3, 7] - aDesiredState_x_SP[7])) + ((mA[1, 7] * aAdjointLambdaTraj[4, 1]) + (mA[2, 7] * aAdjointLambdaTraj[4, 2]) + (mA[3, 7] * aAdjointLambdaTraj[4, 3]) + (mA[4, 7] * aAdjointLambdaTraj[4, 4]) + (mA[5, 7] * aAdjointLambdaTraj[4, 5]) + (mA[6, 7] * aAdjointLambdaTraj[4, 6]) + (mA[7, 7] * aAdjointLambdaTraj[4, 7]) + (mA[8, 7] * aAdjointLambdaTraj[4, 8]));
aAdjointLambdaTraj[3, 8] := (2.0 * mQ_StateWeight[8, 8] * (aStatePredTrajectory[3, 8] - aDesiredState_x_SP[8])) + ((mA[1, 8] * aAdjointLambdaTraj[4, 1]) + (mA[2, 8] * aAdjointLambdaTraj[4, 2]) + (mA[3, 8] * aAdjointLambdaTraj[4, 3]) + (mA[4, 8] * aAdjointLambdaTraj[4, 4]) + (mA[5, 8] * aAdjointLambdaTraj[4, 5]) + (mA[6, 8] * aAdjointLambdaTraj[4, 6]) + (mA[7, 8] * aAdjointLambdaTraj[4, 7]) + (mA[8, 8] * aAdjointLambdaTraj[4, 8]));

(* Adjoint Vector lambda[2] *)
aAdjointLambdaTraj[2, 1] := (2.0 * mQ_StateWeight[1, 1] * (aStatePredTrajectory[2, 1] - aDesiredState_x_SP[1])) + ((mA[1, 1] * aAdjointLambdaTraj[3, 1]) + (mA[2, 1] * aAdjointLambdaTraj[3, 2]) + (mA[3, 1] * aAdjointLambdaTraj[3, 3]) + (mA[4, 1] * aAdjointLambdaTraj[3, 4]) + (mA[5, 1] * aAdjointLambdaTraj[3, 5]) + (mA[6, 1] * aAdjointLambdaTraj[3, 6]) + (mA[7, 1] * aAdjointLambdaTraj[3, 7]) + (mA[8, 1] * aAdjointLambdaTraj[3, 8]));
aAdjointLambdaTraj[2, 2] := (2.0 * mQ_StateWeight[2, 2] * (aStatePredTrajectory[2, 2] - aDesiredState_x_SP[2])) + ((mA[1, 2] * aAdjointLambdaTraj[3, 1]) + (mA[2, 2] * aAdjointLambdaTraj[3, 2]) + (mA[3, 2] * aAdjointLambdaTraj[3, 3]) + (mA[4, 2] * aAdjointLambdaTraj[3, 4]) + (mA[5, 2] * aAdjointLambdaTraj[3, 5]) + (mA[6, 2] * aAdjointLambdaTraj[3, 6]) + (mA[7, 2] * aAdjointLambdaTraj[3, 7]) + (mA[8, 2] * aAdjointLambdaTraj[3, 8]));
aAdjointLambdaTraj[2, 3] := (2.0 * mQ_StateWeight[3, 3] * (aStatePredTrajectory[2, 3] - aDesiredState_x_SP[3])) + ((mA[1, 3] * aAdjointLambdaTraj[3, 1]) + (mA[2, 3] * aAdjointLambdaTraj[3, 2]) + (mA[3, 3] * aAdjointLambdaTraj[3, 3]) + (mA[4, 3] * aAdjointLambdaTraj[3, 4]) + (mA[5, 3] * aAdjointLambdaTraj[3, 5]) + (mA[6, 3] * aAdjointLambdaTraj[3, 6]) + (mA[7, 3] * aAdjointLambdaTraj[3, 7]) + (mA[8, 3] * aAdjointLambdaTraj[3, 8]));
aAdjointLambdaTraj[2, 4] := (2.0 * mQ_StateWeight[4, 4] * (aStatePredTrajectory[2, 4] - aDesiredState_x_SP[4])) + ((mA[1, 4] * aAdjointLambdaTraj[3, 1]) + (mA[2, 4] * aAdjointLambdaTraj[3, 2]) + (mA[3, 4] * aAdjointLambdaTraj[3, 3]) + (mA[4, 4] * aAdjointLambdaTraj[3, 4]) + (mA[5, 4] * aAdjointLambdaTraj[3, 5]) + (mA[6, 4] * aAdjointLambdaTraj[3, 6]) + (mA[7, 4] * aAdjointLambdaTraj[3, 7]) + (mA[8, 4] * aAdjointLambdaTraj[3, 8]));
aAdjointLambdaTraj[2, 5] := (2.0 * mQ_StateWeight[5, 5] * (aStatePredTrajectory[2, 5] - aDesiredState_x_SP[5])) + ((mA[1, 5] * aAdjointLambdaTraj[3, 1]) + (mA[2, 5] * aAdjointLambdaTraj[3, 2]) + (mA[3, 5] * aAdjointLambdaTraj[3, 3]) + (mA[4, 5] * aAdjointLambdaTraj[3, 4]) + (mA[5, 5] * aAdjointLambdaTraj[3, 5]) + (mA[6, 5] * aAdjointLambdaTraj[3, 6]) + (mA[7, 5] * aAdjointLambdaTraj[3, 7]) + (mA[8, 5] * aAdjointLambdaTraj[3, 8]));
aAdjointLambdaTraj[2, 6] := (2.0 * mQ_StateWeight[6, 6] * (aStatePredTrajectory[2, 6] - aDesiredState_x_SP[6])) + ((mA[1, 6] * aAdjointLambdaTraj[3, 1]) + (mA[2, 6] * aAdjointLambdaTraj[3, 2]) + (mA[3, 6] * aAdjointLambdaTraj[3, 3]) + (mA[4, 6] * aAdjointLambdaTraj[3, 4]) + (mA[5, 6] * aAdjointLambdaTraj[3, 5]) + (mA[6, 6] * aAdjointLambdaTraj[3, 6]) + (mA[7, 6] * aAdjointLambdaTraj[3, 7]) + (mA[8, 6] * aAdjointLambdaTraj[3, 8]));
aAdjointLambdaTraj[2, 7] := (2.0 * mQ_StateWeight[7, 7] * (aStatePredTrajectory[2, 7] - aDesiredState_x_SP[7])) + ((mA[1, 7] * aAdjointLambdaTraj[3, 1]) + (mA[2, 7] * aAdjointLambdaTraj[3, 2]) + (mA[3, 7] * aAdjointLambdaTraj[3, 3]) + (mA[4, 7] * aAdjointLambdaTraj[3, 4]) + (mA[5, 7] * aAdjointLambdaTraj[3, 5]) + (mA[6, 7] * aAdjointLambdaTraj[3, 6]) + (mA[7, 7] * aAdjointLambdaTraj[3, 7]) + (mA[8, 7] * aAdjointLambdaTraj[3, 8]));
aAdjointLambdaTraj[2, 8] := (2.0 * mQ_StateWeight[8, 8] * (aStatePredTrajectory[2, 8] - aDesiredState_x_SP[8])) + ((mA[1, 8] * aAdjointLambdaTraj[3, 1]) + (mA[2, 8] * aAdjointLambdaTraj[3, 2]) + (mA[3, 8] * aAdjointLambdaTraj[3, 3]) + (mA[4, 8] * aAdjointLambdaTraj[3, 4]) + (mA[5, 8] * aAdjointLambdaTraj[3, 5]) + (mA[6, 8] * aAdjointLambdaTraj[3, 6]) + (mA[7, 8] * aAdjointLambdaTraj[3, 7]) + (mA[8, 8] * aAdjointLambdaTraj[3, 8]));

(* Adjoint Vector lambda[1] *)
aAdjointLambdaTraj[1, 1] := (2.0 * mQ_StateWeight[1, 1] * (aStatePredTrajectory[1, 1] - aDesiredState_x_SP[1])) + ((mA[1, 1] * aAdjointLambdaTraj[2, 1]) + (mA[2, 1] * aAdjointLambdaTraj[2, 2]) + (mA[3, 1] * aAdjointLambdaTraj[2, 3]) + (mA[4, 1] * aAdjointLambdaTraj[2, 4]) + (mA[5, 1] * aAdjointLambdaTraj[2, 5]) + (mA[6, 1] * aAdjointLambdaTraj[2, 6]) + (mA[7, 1] * aAdjointLambdaTraj[2, 7]) + (mA[8, 1] * aAdjointLambdaTraj[2, 8]));
aAdjointLambdaTraj[1, 2] := (2.0 * mQ_StateWeight[2, 2] * (aStatePredTrajectory[1, 2] - aDesiredState_x_SP[2])) + ((mA[1, 2] * aAdjointLambdaTraj[2, 1]) + (mA[2, 2] * aAdjointLambdaTraj[2, 2]) + (mA[3, 2] * aAdjointLambdaTraj[2, 3]) + (mA[4, 2] * aAdjointLambdaTraj[2, 4]) + (mA[5, 2] * aAdjointLambdaTraj[2, 5]) + (mA[6, 2] * aAdjointLambdaTraj[2, 6]) + (mA[7, 2] * aAdjointLambdaTraj[2, 7]) + (mA[8, 2] * aAdjointLambdaTraj[2, 8]));
aAdjointLambdaTraj[1, 3] := (2.0 * mQ_StateWeight[3, 3] * (aStatePredTrajectory[1, 3] - aDesiredState_x_SP[3])) + ((mA[1, 3] * aAdjointLambdaTraj[2, 1]) + (mA[2, 3] * aAdjointLambdaTraj[2, 2]) + (mA[3, 3] * aAdjointLambdaTraj[2, 3]) + (mA[4, 3] * aAdjointLambdaTraj[2, 4]) + (mA[5, 3] * aAdjointLambdaTraj[2, 5]) + (mA[6, 3] * aAdjointLambdaTraj[2, 6]) + (mA[7, 3] * aAdjointLambdaTraj[2, 7]) + (mA[8, 3] * aAdjointLambdaTraj[2, 8]));
aAdjointLambdaTraj[1, 4] := (2.0 * mQ_StateWeight[4, 4] * (aStatePredTrajectory[1, 4] - aDesiredState_x_SP[4])) + ((mA[1, 4] * aAdjointLambdaTraj[2, 1]) + (mA[2, 4] * aAdjointLambdaTraj[2, 2]) + (mA[3, 4] * aAdjointLambdaTraj[2, 3]) + (mA[4, 4] * aAdjointLambdaTraj[2, 4]) + (mA[5, 4] * aAdjointLambdaTraj[2, 5]) + (mA[6, 4] * aAdjointLambdaTraj[2, 6]) + (mA[7, 4] * aAdjointLambdaTraj[2, 7]) + (mA[8, 4] * aAdjointLambdaTraj[2, 8]));
aAdjointLambdaTraj[1, 5] := (2.0 * mQ_StateWeight[5, 5] * (aStatePredTrajectory[1, 5] - aDesiredState_x_SP[5])) + ((mA[1, 5] * aAdjointLambdaTraj[2, 1]) + (mA[2, 5] * aAdjointLambdaTraj[2, 2]) + (mA[3, 5] * aAdjointLambdaTraj[2, 3]) + (mA[4, 5] * aAdjointLambdaTraj[2, 4]) + (mA[5, 5] * aAdjointLambdaTraj[2, 5]) + (mA[6, 5] * aAdjointLambdaTraj[2, 6]) + (mA[7, 5] * aAdjointLambdaTraj[2, 7]) + (mA[8, 5] * aAdjointLambdaTraj[2, 8]));
aAdjointLambdaTraj[1, 6] := (2.0 * mQ_StateWeight[6, 6] * (aStatePredTrajectory[1, 6] - aDesiredState_x_SP[6])) + ((mA[1, 6] * aAdjointLambdaTraj[2, 1]) + (mA[2, 6] * aAdjointLambdaTraj[2, 2]) + (mA[3, 6] * aAdjointLambdaTraj[2, 3]) + (mA[4, 6] * aAdjointLambdaTraj[2, 4]) + (mA[5, 6] * aAdjointLambdaTraj[2, 5]) + (mA[6, 6] * aAdjointLambdaTraj[2, 6]) + (mA[7, 6] * aAdjointLambdaTraj[2, 7]) + (mA[8, 6] * aAdjointLambdaTraj[2, 8]));
aAdjointLambdaTraj[1, 7] := (2.0 * mQ_StateWeight[7, 7] * (aStatePredTrajectory[1, 7] - aDesiredState_x_SP[7])) + ((mA[1, 7] * aAdjointLambdaTraj[2, 1]) + (mA[2, 7] * aAdjointLambdaTraj[2, 2]) + (mA[3, 7] * aAdjointLambdaTraj[2, 3]) + (mA[4, 7] * aAdjointLambdaTraj[2, 4]) + (mA[5, 7] * aAdjointLambdaTraj[2, 5]) + (mA[6, 7] * aAdjointLambdaTraj[2, 6]) + (mA[7, 7] * aAdjointLambdaTraj[2, 7]) + (mA[8, 7] * aAdjointLambdaTraj[2, 8]));
aAdjointLambdaTraj[1, 8] := (2.0 * mQ_StateWeight[8, 8] * (aStatePredTrajectory[1, 8] - aDesiredState_x_SP[8])) + ((mA[1, 8] * aAdjointLambdaTraj[2, 1]) + (mA[2, 8] * aAdjointLambdaTraj[2, 2]) + (mA[3, 8] * aAdjointLambdaTraj[2, 3]) + (mA[4, 8] * aAdjointLambdaTraj[2, 4]) + (mA[5, 8] * aAdjointLambdaTraj[2, 5]) + (mA[6, 8] * aAdjointLambdaTraj[2, 6]) + (mA[7, 8] * aAdjointLambdaTraj[2, 7]) + (mA[8, 8] * aAdjointLambdaTraj[2, 8]));

(* Adjoint Vector lambda[0] *)
aAdjointLambdaTraj[0, 1] := (2.0 * mQ_StateWeight[1, 1] * (aStatePredTrajectory[0, 1] - aDesiredState_x_SP[1])) + ((mA[1, 1] * aAdjointLambdaTraj[1, 1]) + (mA[2, 1] * aAdjointLambdaTraj[1, 2]) + (mA[3, 1] * aAdjointLambdaTraj[1, 3]) + (mA[4, 1] * aAdjointLambdaTraj[1, 4]) + (mA[5, 1] * aAdjointLambdaTraj[1, 5]) + (mA[6, 1] * aAdjointLambdaTraj[1, 6]) + (mA[7, 1] * aAdjointLambdaTraj[1, 7]) + (mA[8, 1] * aAdjointLambdaTraj[1, 8]));
aAdjointLambdaTraj[0, 2] := (2.0 * mQ_StateWeight[2, 2] * (aStatePredTrajectory[0, 2] - aDesiredState_x_SP[2])) + ((mA[1, 2] * aAdjointLambdaTraj[1, 1]) + (mA[2, 2] * aAdjointLambdaTraj[1, 2]) + (mA[3, 2] * aAdjointLambdaTraj[1, 3]) + (mA[4, 2] * aAdjointLambdaTraj[1, 4]) + (mA[5, 2] * aAdjointLambdaTraj[1, 5]) + (mA[6, 2] * aAdjointLambdaTraj[1, 6]) + (mA[7, 2] * aAdjointLambdaTraj[1, 7]) + (mA[8, 2] * aAdjointLambdaTraj[1, 8]));
aAdjointLambdaTraj[0, 3] := (2.0 * mQ_StateWeight[3, 3] * (aStatePredTrajectory[0, 3] - aDesiredState_x_SP[3])) + ((mA[1, 3] * aAdjointLambdaTraj[1, 1]) + (mA[2, 3] * aAdjointLambdaTraj[1, 2]) + (mA[3, 3] * aAdjointLambdaTraj[1, 3]) + (mA[4, 3] * aAdjointLambdaTraj[1, 4]) + (mA[5, 3] * aAdjointLambdaTraj[1, 5]) + (mA[6, 3] * aAdjointLambdaTraj[1, 6]) + (mA[7, 3] * aAdjointLambdaTraj[1, 7]) + (mA[8, 3] * aAdjointLambdaTraj[1, 8]));
aAdjointLambdaTraj[0, 4] := (2.0 * mQ_StateWeight[4, 4] * (aStatePredTrajectory[0, 4] - aDesiredState_x_SP[4])) + ((mA[1, 4] * aAdjointLambdaTraj[1, 1]) + (mA[2, 4] * aAdjointLambdaTraj[1, 2]) + (mA[3, 4] * aAdjointLambdaTraj[1, 3]) + (mA[4, 4] * aAdjointLambdaTraj[1, 4]) + (mA[5, 4] * aAdjointLambdaTraj[1, 5]) + (mA[6, 4] * aAdjointLambdaTraj[1, 6]) + (mA[7, 4] * aAdjointLambdaTraj[1, 7]) + (mA[8, 4] * aAdjointLambdaTraj[1, 8]));
aAdjointLambdaTraj[0, 5] := (2.0 * mQ_StateWeight[5, 5] * (aStatePredTrajectory[0, 5] - aDesiredState_x_SP[5])) + ((mA[1, 5] * aAdjointLambdaTraj[1, 1]) + (mA[2, 5] * aAdjointLambdaTraj[1, 2]) + (mA[3, 5] * aAdjointLambdaTraj[1, 3]) + (mA[4, 5] * aAdjointLambdaTraj[1, 4]) + (mA[5, 5] * aAdjointLambdaTraj[1, 5]) + (mA[6, 5] * aAdjointLambdaTraj[1, 6]) + (mA[7, 5] * aAdjointLambdaTraj[1, 7]) + (mA[8, 5] * aAdjointLambdaTraj[1, 8]));
aAdjointLambdaTraj[0, 6] := (2.0 * mQ_StateWeight[6, 6] * (aStatePredTrajectory[0, 6] - aDesiredState_x_SP[6])) + ((mA[1, 6] * aAdjointLambdaTraj[1, 1]) + (mA[2, 6] * aAdjointLambdaTraj[1, 2]) + (mA[3, 6] * aAdjointLambdaTraj[1, 3]) + (mA[4, 6] * aAdjointLambdaTraj[1, 4]) + (mA[5, 6] * aAdjointLambdaTraj[1, 5]) + (mA[6, 6] * aAdjointLambdaTraj[1, 6]) + (mA[7, 6] * aAdjointLambdaTraj[1, 7]) + (mA[8, 6] * aAdjointLambdaTraj[1, 8]));
aAdjointLambdaTraj[0, 7] := (2.0 * mQ_StateWeight[7, 7] * (aStatePredTrajectory[0, 7] - aDesiredState_x_SP[7])) + ((mA[1, 7] * aAdjointLambdaTraj[1, 1]) + (mA[2, 7] * aAdjointLambdaTraj[1, 2]) + (mA[3, 7] * aAdjointLambdaTraj[1, 3]) + (mA[4, 7] * aAdjointLambdaTraj[1, 4]) + (mA[5, 7] * aAdjointLambdaTraj[1, 5]) + (mA[6, 7] * aAdjointLambdaTraj[1, 6]) + (mA[7, 7] * aAdjointLambdaTraj[1, 7]) + (mA[8, 7] * aAdjointLambdaTraj[1, 8]));
aAdjointLambdaTraj[0, 8] := (2.0 * mQ_StateWeight[8, 8] * (aStatePredTrajectory[0, 8] - aDesiredState_x_SP[8])) + ((mA[1, 8] * aAdjointLambdaTraj[1, 1]) + (mA[2, 8] * aAdjointLambdaTraj[1, 2]) + (mA[3, 8] * aAdjointLambdaTraj[1, 3]) + (mA[4, 8] * aAdjointLambdaTraj[1, 4]) + (mA[5, 8] * aAdjointLambdaTraj[1, 5]) + (mA[6, 8] * aAdjointLambdaTraj[1, 6]) + (mA[7, 8] * aAdjointLambdaTraj[1, 7]) + (mA[8, 8] * aAdjointLambdaTraj[1, 8]));

(* ==================================================================================== *)
(* 4. PROJECTED GRADIENT COMPUTATION & ACTUATOR SLEW RATE CONSTRAINTS                   *)
(* g[k] = 2 * R * du[k] + B^T * lambda[k+1]                                            *)
(* u_new[k] = Clamp(u[k] - alpha * g[k], u_min, u_max)                                 *)
(* ==================================================================================== *)
(* Control Gradient g[0] & PGD Update *)
aControlGradientTraj[0, 1] := (2.0 * mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[0, 1] - aControlInputVector_u[1])) + ((mB[1, 1] * aAdjointLambdaTraj[1, 1]) + (mB[2, 1] * aAdjointLambdaTraj[1, 2]) + (mB[3, 1] * aAdjointLambdaTraj[1, 3]) + (mB[4, 1] * aAdjointLambdaTraj[1, 4]) + (mB[5, 1] * aAdjointLambdaTraj[1, 5]) + (mB[6, 1] * aAdjointLambdaTraj[1, 6]) + (mB[7, 1] * aAdjointLambdaTraj[1, 7]) + (mB[8, 1] * aAdjointLambdaTraj[1, 8]));
aControlPredTrajectory[0, 1] := aControlPredTrajectory[0, 1] - (rMpcStepSizeAlpha * aControlGradientTraj[0, 1]);
aControlGradientTraj[0, 2] := (2.0 * mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[0, 2] - aControlInputVector_u[2])) + ((mB[1, 2] * aAdjointLambdaTraj[1, 1]) + (mB[2, 2] * aAdjointLambdaTraj[1, 2]) + (mB[3, 2] * aAdjointLambdaTraj[1, 3]) + (mB[4, 2] * aAdjointLambdaTraj[1, 4]) + (mB[5, 2] * aAdjointLambdaTraj[1, 5]) + (mB[6, 2] * aAdjointLambdaTraj[1, 6]) + (mB[7, 2] * aAdjointLambdaTraj[1, 7]) + (mB[8, 2] * aAdjointLambdaTraj[1, 8]));
aControlPredTrajectory[0, 2] := aControlPredTrajectory[0, 2] - (rMpcStepSizeAlpha * aControlGradientTraj[0, 2]);
aControlGradientTraj[0, 3] := (2.0 * mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[0, 3] - aControlInputVector_u[3])) + ((mB[1, 3] * aAdjointLambdaTraj[1, 1]) + (mB[2, 3] * aAdjointLambdaTraj[1, 2]) + (mB[3, 3] * aAdjointLambdaTraj[1, 3]) + (mB[4, 3] * aAdjointLambdaTraj[1, 4]) + (mB[5, 3] * aAdjointLambdaTraj[1, 5]) + (mB[6, 3] * aAdjointLambdaTraj[1, 6]) + (mB[7, 3] * aAdjointLambdaTraj[1, 7]) + (mB[8, 3] * aAdjointLambdaTraj[1, 8]));
aControlPredTrajectory[0, 3] := aControlPredTrajectory[0, 3] - (rMpcStepSizeAlpha * aControlGradientTraj[0, 3]);
aControlGradientTraj[0, 4] := (2.0 * mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[0, 4] - aControlInputVector_u[4])) + ((mB[1, 4] * aAdjointLambdaTraj[1, 1]) + (mB[2, 4] * aAdjointLambdaTraj[1, 2]) + (mB[3, 4] * aAdjointLambdaTraj[1, 3]) + (mB[4, 4] * aAdjointLambdaTraj[1, 4]) + (mB[5, 4] * aAdjointLambdaTraj[1, 5]) + (mB[6, 4] * aAdjointLambdaTraj[1, 6]) + (mB[7, 4] * aAdjointLambdaTraj[1, 7]) + (mB[8, 4] * aAdjointLambdaTraj[1, 8]));
aControlPredTrajectory[0, 4] := aControlPredTrajectory[0, 4] - (rMpcStepSizeAlpha * aControlGradientTraj[0, 4]);
aControlGradientTraj[0, 5] := (2.0 * mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[0, 5] - aControlInputVector_u[5])) + ((mB[1, 5] * aAdjointLambdaTraj[1, 1]) + (mB[2, 5] * aAdjointLambdaTraj[1, 2]) + (mB[3, 5] * aAdjointLambdaTraj[1, 3]) + (mB[4, 5] * aAdjointLambdaTraj[1, 4]) + (mB[5, 5] * aAdjointLambdaTraj[1, 5]) + (mB[6, 5] * aAdjointLambdaTraj[1, 6]) + (mB[7, 5] * aAdjointLambdaTraj[1, 7]) + (mB[8, 5] * aAdjointLambdaTraj[1, 8]));
aControlPredTrajectory[0, 5] := aControlPredTrajectory[0, 5] - (rMpcStepSizeAlpha * aControlGradientTraj[0, 5]);

(* Control Gradient g[1] & PGD Update *)
aControlGradientTraj[1, 1] := (2.0 * mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[1, 1] - aControlPredTrajectory[0, 1])) + ((mB[1, 1] * aAdjointLambdaTraj[2, 1]) + (mB[2, 1] * aAdjointLambdaTraj[2, 2]) + (mB[3, 1] * aAdjointLambdaTraj[2, 3]) + (mB[4, 1] * aAdjointLambdaTraj[2, 4]) + (mB[5, 1] * aAdjointLambdaTraj[2, 5]) + (mB[6, 1] * aAdjointLambdaTraj[2, 6]) + (mB[7, 1] * aAdjointLambdaTraj[2, 7]) + (mB[8, 1] * aAdjointLambdaTraj[2, 8]));
aControlPredTrajectory[1, 1] := aControlPredTrajectory[1, 1] - (rMpcStepSizeAlpha * aControlGradientTraj[1, 1]);
aControlGradientTraj[1, 2] := (2.0 * mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[1, 2] - aControlPredTrajectory[0, 2])) + ((mB[1, 2] * aAdjointLambdaTraj[2, 1]) + (mB[2, 2] * aAdjointLambdaTraj[2, 2]) + (mB[3, 2] * aAdjointLambdaTraj[2, 3]) + (mB[4, 2] * aAdjointLambdaTraj[2, 4]) + (mB[5, 2] * aAdjointLambdaTraj[2, 5]) + (mB[6, 2] * aAdjointLambdaTraj[2, 6]) + (mB[7, 2] * aAdjointLambdaTraj[2, 7]) + (mB[8, 2] * aAdjointLambdaTraj[2, 8]));
aControlPredTrajectory[1, 2] := aControlPredTrajectory[1, 2] - (rMpcStepSizeAlpha * aControlGradientTraj[1, 2]);
aControlGradientTraj[1, 3] := (2.0 * mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[1, 3] - aControlPredTrajectory[0, 3])) + ((mB[1, 3] * aAdjointLambdaTraj[2, 1]) + (mB[2, 3] * aAdjointLambdaTraj[2, 2]) + (mB[3, 3] * aAdjointLambdaTraj[2, 3]) + (mB[4, 3] * aAdjointLambdaTraj[2, 4]) + (mB[5, 3] * aAdjointLambdaTraj[2, 5]) + (mB[6, 3] * aAdjointLambdaTraj[2, 6]) + (mB[7, 3] * aAdjointLambdaTraj[2, 7]) + (mB[8, 3] * aAdjointLambdaTraj[2, 8]));
aControlPredTrajectory[1, 3] := aControlPredTrajectory[1, 3] - (rMpcStepSizeAlpha * aControlGradientTraj[1, 3]);
aControlGradientTraj[1, 4] := (2.0 * mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[1, 4] - aControlPredTrajectory[0, 4])) + ((mB[1, 4] * aAdjointLambdaTraj[2, 1]) + (mB[2, 4] * aAdjointLambdaTraj[2, 2]) + (mB[3, 4] * aAdjointLambdaTraj[2, 3]) + (mB[4, 4] * aAdjointLambdaTraj[2, 4]) + (mB[5, 4] * aAdjointLambdaTraj[2, 5]) + (mB[6, 4] * aAdjointLambdaTraj[2, 6]) + (mB[7, 4] * aAdjointLambdaTraj[2, 7]) + (mB[8, 4] * aAdjointLambdaTraj[2, 8]));
aControlPredTrajectory[1, 4] := aControlPredTrajectory[1, 4] - (rMpcStepSizeAlpha * aControlGradientTraj[1, 4]);
aControlGradientTraj[1, 5] := (2.0 * mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[1, 5] - aControlPredTrajectory[0, 5])) + ((mB[1, 5] * aAdjointLambdaTraj[2, 1]) + (mB[2, 5] * aAdjointLambdaTraj[2, 2]) + (mB[3, 5] * aAdjointLambdaTraj[2, 3]) + (mB[4, 5] * aAdjointLambdaTraj[2, 4]) + (mB[5, 5] * aAdjointLambdaTraj[2, 5]) + (mB[6, 5] * aAdjointLambdaTraj[2, 6]) + (mB[7, 5] * aAdjointLambdaTraj[2, 7]) + (mB[8, 5] * aAdjointLambdaTraj[2, 8]));
aControlPredTrajectory[1, 5] := aControlPredTrajectory[1, 5] - (rMpcStepSizeAlpha * aControlGradientTraj[1, 5]);

(* Control Gradient g[2] & PGD Update *)
aControlGradientTraj[2, 1] := (2.0 * mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[2, 1] - aControlPredTrajectory[1, 1])) + ((mB[1, 1] * aAdjointLambdaTraj[3, 1]) + (mB[2, 1] * aAdjointLambdaTraj[3, 2]) + (mB[3, 1] * aAdjointLambdaTraj[3, 3]) + (mB[4, 1] * aAdjointLambdaTraj[3, 4]) + (mB[5, 1] * aAdjointLambdaTraj[3, 5]) + (mB[6, 1] * aAdjointLambdaTraj[3, 6]) + (mB[7, 1] * aAdjointLambdaTraj[3, 7]) + (mB[8, 1] * aAdjointLambdaTraj[3, 8]));
aControlPredTrajectory[2, 1] := aControlPredTrajectory[2, 1] - (rMpcStepSizeAlpha * aControlGradientTraj[2, 1]);
aControlGradientTraj[2, 2] := (2.0 * mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[2, 2] - aControlPredTrajectory[1, 2])) + ((mB[1, 2] * aAdjointLambdaTraj[3, 1]) + (mB[2, 2] * aAdjointLambdaTraj[3, 2]) + (mB[3, 2] * aAdjointLambdaTraj[3, 3]) + (mB[4, 2] * aAdjointLambdaTraj[3, 4]) + (mB[5, 2] * aAdjointLambdaTraj[3, 5]) + (mB[6, 2] * aAdjointLambdaTraj[3, 6]) + (mB[7, 2] * aAdjointLambdaTraj[3, 7]) + (mB[8, 2] * aAdjointLambdaTraj[3, 8]));
aControlPredTrajectory[2, 2] := aControlPredTrajectory[2, 2] - (rMpcStepSizeAlpha * aControlGradientTraj[2, 2]);
aControlGradientTraj[2, 3] := (2.0 * mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[2, 3] - aControlPredTrajectory[1, 3])) + ((mB[1, 3] * aAdjointLambdaTraj[3, 1]) + (mB[2, 3] * aAdjointLambdaTraj[3, 2]) + (mB[3, 3] * aAdjointLambdaTraj[3, 3]) + (mB[4, 3] * aAdjointLambdaTraj[3, 4]) + (mB[5, 3] * aAdjointLambdaTraj[3, 5]) + (mB[6, 3] * aAdjointLambdaTraj[3, 6]) + (mB[7, 3] * aAdjointLambdaTraj[3, 7]) + (mB[8, 3] * aAdjointLambdaTraj[3, 8]));
aControlPredTrajectory[2, 3] := aControlPredTrajectory[2, 3] - (rMpcStepSizeAlpha * aControlGradientTraj[2, 3]);
aControlGradientTraj[2, 4] := (2.0 * mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[2, 4] - aControlPredTrajectory[1, 4])) + ((mB[1, 4] * aAdjointLambdaTraj[3, 1]) + (mB[2, 4] * aAdjointLambdaTraj[3, 2]) + (mB[3, 4] * aAdjointLambdaTraj[3, 3]) + (mB[4, 4] * aAdjointLambdaTraj[3, 4]) + (mB[5, 4] * aAdjointLambdaTraj[3, 5]) + (mB[6, 4] * aAdjointLambdaTraj[3, 6]) + (mB[7, 4] * aAdjointLambdaTraj[3, 7]) + (mB[8, 4] * aAdjointLambdaTraj[3, 8]));
aControlPredTrajectory[2, 4] := aControlPredTrajectory[2, 4] - (rMpcStepSizeAlpha * aControlGradientTraj[2, 4]);
aControlGradientTraj[2, 5] := (2.0 * mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[2, 5] - aControlPredTrajectory[1, 5])) + ((mB[1, 5] * aAdjointLambdaTraj[3, 1]) + (mB[2, 5] * aAdjointLambdaTraj[3, 2]) + (mB[3, 5] * aAdjointLambdaTraj[3, 3]) + (mB[4, 5] * aAdjointLambdaTraj[3, 4]) + (mB[5, 5] * aAdjointLambdaTraj[3, 5]) + (mB[6, 5] * aAdjointLambdaTraj[3, 6]) + (mB[7, 5] * aAdjointLambdaTraj[3, 7]) + (mB[8, 5] * aAdjointLambdaTraj[3, 8]));
aControlPredTrajectory[2, 5] := aControlPredTrajectory[2, 5] - (rMpcStepSizeAlpha * aControlGradientTraj[2, 5]);

(* Control Gradient g[3] & PGD Update *)
aControlGradientTraj[3, 1] := (2.0 * mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[3, 1] - aControlPredTrajectory[2, 1])) + ((mB[1, 1] * aAdjointLambdaTraj[4, 1]) + (mB[2, 1] * aAdjointLambdaTraj[4, 2]) + (mB[3, 1] * aAdjointLambdaTraj[4, 3]) + (mB[4, 1] * aAdjointLambdaTraj[4, 4]) + (mB[5, 1] * aAdjointLambdaTraj[4, 5]) + (mB[6, 1] * aAdjointLambdaTraj[4, 6]) + (mB[7, 1] * aAdjointLambdaTraj[4, 7]) + (mB[8, 1] * aAdjointLambdaTraj[4, 8]));
aControlPredTrajectory[3, 1] := aControlPredTrajectory[3, 1] - (rMpcStepSizeAlpha * aControlGradientTraj[3, 1]);
aControlGradientTraj[3, 2] := (2.0 * mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[3, 2] - aControlPredTrajectory[2, 2])) + ((mB[1, 2] * aAdjointLambdaTraj[4, 1]) + (mB[2, 2] * aAdjointLambdaTraj[4, 2]) + (mB[3, 2] * aAdjointLambdaTraj[4, 3]) + (mB[4, 2] * aAdjointLambdaTraj[4, 4]) + (mB[5, 2] * aAdjointLambdaTraj[4, 5]) + (mB[6, 2] * aAdjointLambdaTraj[4, 6]) + (mB[7, 2] * aAdjointLambdaTraj[4, 7]) + (mB[8, 2] * aAdjointLambdaTraj[4, 8]));
aControlPredTrajectory[3, 2] := aControlPredTrajectory[3, 2] - (rMpcStepSizeAlpha * aControlGradientTraj[3, 2]);
aControlGradientTraj[3, 3] := (2.0 * mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[3, 3] - aControlPredTrajectory[2, 3])) + ((mB[1, 3] * aAdjointLambdaTraj[4, 1]) + (mB[2, 3] * aAdjointLambdaTraj[4, 2]) + (mB[3, 3] * aAdjointLambdaTraj[4, 3]) + (mB[4, 3] * aAdjointLambdaTraj[4, 4]) + (mB[5, 3] * aAdjointLambdaTraj[4, 5]) + (mB[6, 3] * aAdjointLambdaTraj[4, 6]) + (mB[7, 3] * aAdjointLambdaTraj[4, 7]) + (mB[8, 3] * aAdjointLambdaTraj[4, 8]));
aControlPredTrajectory[3, 3] := aControlPredTrajectory[3, 3] - (rMpcStepSizeAlpha * aControlGradientTraj[3, 3]);
aControlGradientTraj[3, 4] := (2.0 * mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[3, 4] - aControlPredTrajectory[2, 4])) + ((mB[1, 4] * aAdjointLambdaTraj[4, 1]) + (mB[2, 4] * aAdjointLambdaTraj[4, 2]) + (mB[3, 4] * aAdjointLambdaTraj[4, 3]) + (mB[4, 4] * aAdjointLambdaTraj[4, 4]) + (mB[5, 4] * aAdjointLambdaTraj[4, 5]) + (mB[6, 4] * aAdjointLambdaTraj[4, 6]) + (mB[7, 4] * aAdjointLambdaTraj[4, 7]) + (mB[8, 4] * aAdjointLambdaTraj[4, 8]));
aControlPredTrajectory[3, 4] := aControlPredTrajectory[3, 4] - (rMpcStepSizeAlpha * aControlGradientTraj[3, 4]);
aControlGradientTraj[3, 5] := (2.0 * mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[3, 5] - aControlPredTrajectory[2, 5])) + ((mB[1, 5] * aAdjointLambdaTraj[4, 1]) + (mB[2, 5] * aAdjointLambdaTraj[4, 2]) + (mB[3, 5] * aAdjointLambdaTraj[4, 3]) + (mB[4, 5] * aAdjointLambdaTraj[4, 4]) + (mB[5, 5] * aAdjointLambdaTraj[4, 5]) + (mB[6, 5] * aAdjointLambdaTraj[4, 6]) + (mB[7, 5] * aAdjointLambdaTraj[4, 7]) + (mB[8, 5] * aAdjointLambdaTraj[4, 8]));
aControlPredTrajectory[3, 5] := aControlPredTrajectory[3, 5] - (rMpcStepSizeAlpha * aControlGradientTraj[3, 5]);

(* Control Gradient g[4] & PGD Update *)
aControlGradientTraj[4, 1] := (2.0 * mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[4, 1] - aControlPredTrajectory[3, 1])) + ((mB[1, 1] * aAdjointLambdaTraj[5, 1]) + (mB[2, 1] * aAdjointLambdaTraj[5, 2]) + (mB[3, 1] * aAdjointLambdaTraj[5, 3]) + (mB[4, 1] * aAdjointLambdaTraj[5, 4]) + (mB[5, 1] * aAdjointLambdaTraj[5, 5]) + (mB[6, 1] * aAdjointLambdaTraj[5, 6]) + (mB[7, 1] * aAdjointLambdaTraj[5, 7]) + (mB[8, 1] * aAdjointLambdaTraj[5, 8]));
aControlPredTrajectory[4, 1] := aControlPredTrajectory[4, 1] - (rMpcStepSizeAlpha * aControlGradientTraj[4, 1]);
aControlGradientTraj[4, 2] := (2.0 * mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[4, 2] - aControlPredTrajectory[3, 2])) + ((mB[1, 2] * aAdjointLambdaTraj[5, 1]) + (mB[2, 2] * aAdjointLambdaTraj[5, 2]) + (mB[3, 2] * aAdjointLambdaTraj[5, 3]) + (mB[4, 2] * aAdjointLambdaTraj[5, 4]) + (mB[5, 2] * aAdjointLambdaTraj[5, 5]) + (mB[6, 2] * aAdjointLambdaTraj[5, 6]) + (mB[7, 2] * aAdjointLambdaTraj[5, 7]) + (mB[8, 2] * aAdjointLambdaTraj[5, 8]));
aControlPredTrajectory[4, 2] := aControlPredTrajectory[4, 2] - (rMpcStepSizeAlpha * aControlGradientTraj[4, 2]);
aControlGradientTraj[4, 3] := (2.0 * mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[4, 3] - aControlPredTrajectory[3, 3])) + ((mB[1, 3] * aAdjointLambdaTraj[5, 1]) + (mB[2, 3] * aAdjointLambdaTraj[5, 2]) + (mB[3, 3] * aAdjointLambdaTraj[5, 3]) + (mB[4, 3] * aAdjointLambdaTraj[5, 4]) + (mB[5, 3] * aAdjointLambdaTraj[5, 5]) + (mB[6, 3] * aAdjointLambdaTraj[5, 6]) + (mB[7, 3] * aAdjointLambdaTraj[5, 7]) + (mB[8, 3] * aAdjointLambdaTraj[5, 8]));
aControlPredTrajectory[4, 3] := aControlPredTrajectory[4, 3] - (rMpcStepSizeAlpha * aControlGradientTraj[4, 3]);
aControlGradientTraj[4, 4] := (2.0 * mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[4, 4] - aControlPredTrajectory[3, 4])) + ((mB[1, 4] * aAdjointLambdaTraj[5, 1]) + (mB[2, 4] * aAdjointLambdaTraj[5, 2]) + (mB[3, 4] * aAdjointLambdaTraj[5, 3]) + (mB[4, 4] * aAdjointLambdaTraj[5, 4]) + (mB[5, 4] * aAdjointLambdaTraj[5, 5]) + (mB[6, 4] * aAdjointLambdaTraj[5, 6]) + (mB[7, 4] * aAdjointLambdaTraj[5, 7]) + (mB[8, 4] * aAdjointLambdaTraj[5, 8]));
aControlPredTrajectory[4, 4] := aControlPredTrajectory[4, 4] - (rMpcStepSizeAlpha * aControlGradientTraj[4, 4]);
aControlGradientTraj[4, 5] := (2.0 * mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[4, 5] - aControlPredTrajectory[3, 5])) + ((mB[1, 5] * aAdjointLambdaTraj[5, 1]) + (mB[2, 5] * aAdjointLambdaTraj[5, 2]) + (mB[3, 5] * aAdjointLambdaTraj[5, 3]) + (mB[4, 5] * aAdjointLambdaTraj[5, 4]) + (mB[5, 5] * aAdjointLambdaTraj[5, 5]) + (mB[6, 5] * aAdjointLambdaTraj[5, 6]) + (mB[7, 5] * aAdjointLambdaTraj[5, 7]) + (mB[8, 5] * aAdjointLambdaTraj[5, 8]));
aControlPredTrajectory[4, 5] := aControlPredTrajectory[4, 5] - (rMpcStepSizeAlpha * aControlGradientTraj[4, 5]);

(* Control Gradient g[5] & PGD Update *)
aControlGradientTraj[5, 1] := (2.0 * mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[5, 1] - aControlPredTrajectory[4, 1])) + ((mB[1, 1] * aAdjointLambdaTraj[6, 1]) + (mB[2, 1] * aAdjointLambdaTraj[6, 2]) + (mB[3, 1] * aAdjointLambdaTraj[6, 3]) + (mB[4, 1] * aAdjointLambdaTraj[6, 4]) + (mB[5, 1] * aAdjointLambdaTraj[6, 5]) + (mB[6, 1] * aAdjointLambdaTraj[6, 6]) + (mB[7, 1] * aAdjointLambdaTraj[6, 7]) + (mB[8, 1] * aAdjointLambdaTraj[6, 8]));
aControlPredTrajectory[5, 1] := aControlPredTrajectory[5, 1] - (rMpcStepSizeAlpha * aControlGradientTraj[5, 1]);
aControlGradientTraj[5, 2] := (2.0 * mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[5, 2] - aControlPredTrajectory[4, 2])) + ((mB[1, 2] * aAdjointLambdaTraj[6, 1]) + (mB[2, 2] * aAdjointLambdaTraj[6, 2]) + (mB[3, 2] * aAdjointLambdaTraj[6, 3]) + (mB[4, 2] * aAdjointLambdaTraj[6, 4]) + (mB[5, 2] * aAdjointLambdaTraj[6, 5]) + (mB[6, 2] * aAdjointLambdaTraj[6, 6]) + (mB[7, 2] * aAdjointLambdaTraj[6, 7]) + (mB[8, 2] * aAdjointLambdaTraj[6, 8]));
aControlPredTrajectory[5, 2] := aControlPredTrajectory[5, 2] - (rMpcStepSizeAlpha * aControlGradientTraj[5, 2]);
aControlGradientTraj[5, 3] := (2.0 * mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[5, 3] - aControlPredTrajectory[4, 3])) + ((mB[1, 3] * aAdjointLambdaTraj[6, 1]) + (mB[2, 3] * aAdjointLambdaTraj[6, 2]) + (mB[3, 3] * aAdjointLambdaTraj[6, 3]) + (mB[4, 3] * aAdjointLambdaTraj[6, 4]) + (mB[5, 3] * aAdjointLambdaTraj[6, 5]) + (mB[6, 3] * aAdjointLambdaTraj[6, 6]) + (mB[7, 3] * aAdjointLambdaTraj[6, 7]) + (mB[8, 3] * aAdjointLambdaTraj[6, 8]));
aControlPredTrajectory[5, 3] := aControlPredTrajectory[5, 3] - (rMpcStepSizeAlpha * aControlGradientTraj[5, 3]);
aControlGradientTraj[5, 4] := (2.0 * mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[5, 4] - aControlPredTrajectory[4, 4])) + ((mB[1, 4] * aAdjointLambdaTraj[6, 1]) + (mB[2, 4] * aAdjointLambdaTraj[6, 2]) + (mB[3, 4] * aAdjointLambdaTraj[6, 3]) + (mB[4, 4] * aAdjointLambdaTraj[6, 4]) + (mB[5, 4] * aAdjointLambdaTraj[6, 5]) + (mB[6, 4] * aAdjointLambdaTraj[6, 6]) + (mB[7, 4] * aAdjointLambdaTraj[6, 7]) + (mB[8, 4] * aAdjointLambdaTraj[6, 8]));
aControlPredTrajectory[5, 4] := aControlPredTrajectory[5, 4] - (rMpcStepSizeAlpha * aControlGradientTraj[5, 4]);
aControlGradientTraj[5, 5] := (2.0 * mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[5, 5] - aControlPredTrajectory[4, 5])) + ((mB[1, 5] * aAdjointLambdaTraj[6, 1]) + (mB[2, 5] * aAdjointLambdaTraj[6, 2]) + (mB[3, 5] * aAdjointLambdaTraj[6, 3]) + (mB[4, 5] * aAdjointLambdaTraj[6, 4]) + (mB[5, 5] * aAdjointLambdaTraj[6, 5]) + (mB[6, 5] * aAdjointLambdaTraj[6, 6]) + (mB[7, 5] * aAdjointLambdaTraj[6, 7]) + (mB[8, 5] * aAdjointLambdaTraj[6, 8]));
aControlPredTrajectory[5, 5] := aControlPredTrajectory[5, 5] - (rMpcStepSizeAlpha * aControlGradientTraj[5, 5]);

(* Control Gradient g[6] & PGD Update *)
aControlGradientTraj[6, 1] := (2.0 * mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[6, 1] - aControlPredTrajectory[5, 1])) + ((mB[1, 1] * aAdjointLambdaTraj[7, 1]) + (mB[2, 1] * aAdjointLambdaTraj[7, 2]) + (mB[3, 1] * aAdjointLambdaTraj[7, 3]) + (mB[4, 1] * aAdjointLambdaTraj[7, 4]) + (mB[5, 1] * aAdjointLambdaTraj[7, 5]) + (mB[6, 1] * aAdjointLambdaTraj[7, 6]) + (mB[7, 1] * aAdjointLambdaTraj[7, 7]) + (mB[8, 1] * aAdjointLambdaTraj[7, 8]));
aControlPredTrajectory[6, 1] := aControlPredTrajectory[6, 1] - (rMpcStepSizeAlpha * aControlGradientTraj[6, 1]);
aControlGradientTraj[6, 2] := (2.0 * mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[6, 2] - aControlPredTrajectory[5, 2])) + ((mB[1, 2] * aAdjointLambdaTraj[7, 1]) + (mB[2, 2] * aAdjointLambdaTraj[7, 2]) + (mB[3, 2] * aAdjointLambdaTraj[7, 3]) + (mB[4, 2] * aAdjointLambdaTraj[7, 4]) + (mB[5, 2] * aAdjointLambdaTraj[7, 5]) + (mB[6, 2] * aAdjointLambdaTraj[7, 6]) + (mB[7, 2] * aAdjointLambdaTraj[7, 7]) + (mB[8, 2] * aAdjointLambdaTraj[7, 8]));
aControlPredTrajectory[6, 2] := aControlPredTrajectory[6, 2] - (rMpcStepSizeAlpha * aControlGradientTraj[6, 2]);
aControlGradientTraj[6, 3] := (2.0 * mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[6, 3] - aControlPredTrajectory[5, 3])) + ((mB[1, 3] * aAdjointLambdaTraj[7, 1]) + (mB[2, 3] * aAdjointLambdaTraj[7, 2]) + (mB[3, 3] * aAdjointLambdaTraj[7, 3]) + (mB[4, 3] * aAdjointLambdaTraj[7, 4]) + (mB[5, 3] * aAdjointLambdaTraj[7, 5]) + (mB[6, 3] * aAdjointLambdaTraj[7, 6]) + (mB[7, 3] * aAdjointLambdaTraj[7, 7]) + (mB[8, 3] * aAdjointLambdaTraj[7, 8]));
aControlPredTrajectory[6, 3] := aControlPredTrajectory[6, 3] - (rMpcStepSizeAlpha * aControlGradientTraj[6, 3]);
aControlGradientTraj[6, 4] := (2.0 * mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[6, 4] - aControlPredTrajectory[5, 4])) + ((mB[1, 4] * aAdjointLambdaTraj[7, 1]) + (mB[2, 4] * aAdjointLambdaTraj[7, 2]) + (mB[3, 4] * aAdjointLambdaTraj[7, 3]) + (mB[4, 4] * aAdjointLambdaTraj[7, 4]) + (mB[5, 4] * aAdjointLambdaTraj[7, 5]) + (mB[6, 4] * aAdjointLambdaTraj[7, 6]) + (mB[7, 4] * aAdjointLambdaTraj[7, 7]) + (mB[8, 4] * aAdjointLambdaTraj[7, 8]));
aControlPredTrajectory[6, 4] := aControlPredTrajectory[6, 4] - (rMpcStepSizeAlpha * aControlGradientTraj[6, 4]);
aControlGradientTraj[6, 5] := (2.0 * mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[6, 5] - aControlPredTrajectory[5, 5])) + ((mB[1, 5] * aAdjointLambdaTraj[7, 1]) + (mB[2, 5] * aAdjointLambdaTraj[7, 2]) + (mB[3, 5] * aAdjointLambdaTraj[7, 3]) + (mB[4, 5] * aAdjointLambdaTraj[7, 4]) + (mB[5, 5] * aAdjointLambdaTraj[7, 5]) + (mB[6, 5] * aAdjointLambdaTraj[7, 6]) + (mB[7, 5] * aAdjointLambdaTraj[7, 7]) + (mB[8, 5] * aAdjointLambdaTraj[7, 8]));
aControlPredTrajectory[6, 5] := aControlPredTrajectory[6, 5] - (rMpcStepSizeAlpha * aControlGradientTraj[6, 5]);

(* Control Gradient g[7] & PGD Update *)
aControlGradientTraj[7, 1] := (2.0 * mR_ActuatorWeight[1, 1] * (aControlPredTrajectory[7, 1] - aControlPredTrajectory[6, 1])) + ((mB[1, 1] * aAdjointLambdaTraj[8, 1]) + (mB[2, 1] * aAdjointLambdaTraj[8, 2]) + (mB[3, 1] * aAdjointLambdaTraj[8, 3]) + (mB[4, 1] * aAdjointLambdaTraj[8, 4]) + (mB[5, 1] * aAdjointLambdaTraj[8, 5]) + (mB[6, 1] * aAdjointLambdaTraj[8, 6]) + (mB[7, 1] * aAdjointLambdaTraj[8, 7]) + (mB[8, 1] * aAdjointLambdaTraj[8, 8]));
aControlPredTrajectory[7, 1] := aControlPredTrajectory[7, 1] - (rMpcStepSizeAlpha * aControlGradientTraj[7, 1]);
aControlGradientTraj[7, 2] := (2.0 * mR_ActuatorWeight[2, 2] * (aControlPredTrajectory[7, 2] - aControlPredTrajectory[6, 2])) + ((mB[1, 2] * aAdjointLambdaTraj[8, 1]) + (mB[2, 2] * aAdjointLambdaTraj[8, 2]) + (mB[3, 2] * aAdjointLambdaTraj[8, 3]) + (mB[4, 2] * aAdjointLambdaTraj[8, 4]) + (mB[5, 2] * aAdjointLambdaTraj[8, 5]) + (mB[6, 2] * aAdjointLambdaTraj[8, 6]) + (mB[7, 2] * aAdjointLambdaTraj[8, 7]) + (mB[8, 2] * aAdjointLambdaTraj[8, 8]));
aControlPredTrajectory[7, 2] := aControlPredTrajectory[7, 2] - (rMpcStepSizeAlpha * aControlGradientTraj[7, 2]);
aControlGradientTraj[7, 3] := (2.0 * mR_ActuatorWeight[3, 3] * (aControlPredTrajectory[7, 3] - aControlPredTrajectory[6, 3])) + ((mB[1, 3] * aAdjointLambdaTraj[8, 1]) + (mB[2, 3] * aAdjointLambdaTraj[8, 2]) + (mB[3, 3] * aAdjointLambdaTraj[8, 3]) + (mB[4, 3] * aAdjointLambdaTraj[8, 4]) + (mB[5, 3] * aAdjointLambdaTraj[8, 5]) + (mB[6, 3] * aAdjointLambdaTraj[8, 6]) + (mB[7, 3] * aAdjointLambdaTraj[8, 7]) + (mB[8, 3] * aAdjointLambdaTraj[8, 8]));
aControlPredTrajectory[7, 3] := aControlPredTrajectory[7, 3] - (rMpcStepSizeAlpha * aControlGradientTraj[7, 3]);
aControlGradientTraj[7, 4] := (2.0 * mR_ActuatorWeight[4, 4] * (aControlPredTrajectory[7, 4] - aControlPredTrajectory[6, 4])) + ((mB[1, 4] * aAdjointLambdaTraj[8, 1]) + (mB[2, 4] * aAdjointLambdaTraj[8, 2]) + (mB[3, 4] * aAdjointLambdaTraj[8, 3]) + (mB[4, 4] * aAdjointLambdaTraj[8, 4]) + (mB[5, 4] * aAdjointLambdaTraj[8, 5]) + (mB[6, 4] * aAdjointLambdaTraj[8, 6]) + (mB[7, 4] * aAdjointLambdaTraj[8, 7]) + (mB[8, 4] * aAdjointLambdaTraj[8, 8]));
aControlPredTrajectory[7, 4] := aControlPredTrajectory[7, 4] - (rMpcStepSizeAlpha * aControlGradientTraj[7, 4]);
aControlGradientTraj[7, 5] := (2.0 * mR_ActuatorWeight[5, 5] * (aControlPredTrajectory[7, 5] - aControlPredTrajectory[6, 5])) + ((mB[1, 5] * aAdjointLambdaTraj[8, 1]) + (mB[2, 5] * aAdjointLambdaTraj[8, 2]) + (mB[3, 5] * aAdjointLambdaTraj[8, 3]) + (mB[4, 5] * aAdjointLambdaTraj[8, 4]) + (mB[5, 5] * aAdjointLambdaTraj[8, 5]) + (mB[6, 5] * aAdjointLambdaTraj[8, 6]) + (mB[7, 5] * aAdjointLambdaTraj[8, 7]) + (mB[8, 5] * aAdjointLambdaTraj[8, 8]));
aControlPredTrajectory[7, 5] := aControlPredTrajectory[7, 5] - (rMpcStepSizeAlpha * aControlGradientTraj[7, 5]);

(* Enforce Hard Operational Clamps and Slew Limits on Target Actuator Vector u[0] *)
(* Actuator 1: Air Ring Supply Blower VFD [%] *)
IF aControlPredTrajectory[0, 1] > aControlInputVector_u[1] + rSlewLimitBlower THEN
    aControlPredTrajectory[0, 1] := aControlInputVector_u[1] + rSlewLimitBlower;
ELSIF aControlPredTrajectory[0, 1] < aControlInputVector_u[1] - rSlewLimitBlower THEN
    aControlPredTrajectory[0, 1] := aControlInputVector_u[1] - rSlewLimitBlower;
END_IF;
IF aControlPredTrajectory[0, 1] < 15.0 THEN aControlPredTrajectory[0, 1] := 15.0; END_IF;
IF aControlPredTrajectory[0, 1] > 100.0 THEN aControlPredTrajectory[0, 1] := 100.0; END_IF;
rAirRingSupplyBlower_Cmd_Pct := aControlPredTrajectory[0, 1];

(* Actuator 2: IBC Supply Blower VFD [%] *)
IF aControlPredTrajectory[0, 2] > aControlInputVector_u[2] + rSlewLimitIBC_In THEN
    aControlPredTrajectory[0, 2] := aControlInputVector_u[2] + rSlewLimitIBC_In;
ELSIF aControlPredTrajectory[0, 2] < aControlInputVector_u[2] - rSlewLimitIBC_In THEN
    aControlPredTrajectory[0, 2] := aControlInputVector_u[2] - rSlewLimitIBC_In;
END_IF;
IF aControlPredTrajectory[0, 2] < 10.0 THEN aControlPredTrajectory[0, 2] := 10.0; END_IF;
IF aControlPredTrajectory[0, 2] > 100.0 THEN aControlPredTrajectory[0, 2] := 100.0; END_IF;
rIBC_SupplyBlower_Cmd_Pct := aControlPredTrajectory[0, 2];

(* Actuator 3: IBC Exhaust Blower VFD [%] *)
IF aControlPredTrajectory[0, 3] > aControlInputVector_u[3] + rSlewLimitIBC_Ex THEN
    aControlPredTrajectory[0, 3] := aControlInputVector_u[3] + rSlewLimitIBC_Ex;
ELSIF aControlPredTrajectory[0, 3] < aControlInputVector_u[3] - rSlewLimitIBC_Ex THEN
    aControlPredTrajectory[0, 3] := aControlInputVector_u[3] - rSlewLimitIBC_Ex;
END_IF;
IF aControlPredTrajectory[0, 3] < 10.0 THEN aControlPredTrajectory[0, 3] := 10.0; END_IF;
IF aControlPredTrajectory[0, 3] > 100.0 THEN aControlPredTrajectory[0, 3] := 100.0; END_IF;
rIBC_ExhaustBlower_Cmd_Pct := aControlPredTrajectory[0, 3];

(* Actuator 4: Haul-Off Linear Line Speed [m/min] *)
IF aControlPredTrajectory[0, 4] > aControlInputVector_u[4] + rSlewLimitHaulOff THEN
    aControlPredTrajectory[0, 4] := aControlInputVector_u[4] + rSlewLimitHaulOff;
ELSIF aControlPredTrajectory[0, 4] < aControlInputVector_u[4] - rSlewLimitHaulOff THEN
    aControlPredTrajectory[0, 4] := aControlInputVector_u[4] - rSlewLimitHaulOff;
END_IF;
IF aControlPredTrajectory[0, 4] < 5.0 THEN aControlPredTrajectory[0, 4] := 5.0; END_IF;
IF aControlPredTrajectory[0, 4] > 160.0 THEN aControlPredTrajectory[0, 4] := 160.0; END_IF;
rHaulOffSpeed_Cmd_m_min := aControlPredTrajectory[0, 4];

(* Actuator 5: Collapsing Nip Clamping Pressure [bar] *)
IF aControlPredTrajectory[0, 5] > aControlInputVector_u[5] + rSlewLimitNip THEN
    aControlPredTrajectory[0, 5] := aControlInputVector_u[5] + rSlewLimitNip;
ELSIF aControlPredTrajectory[0, 5] < aControlInputVector_u[5] - rSlewLimitNip THEN
    aControlPredTrajectory[0, 5] := aControlInputVector_u[5] - rSlewLimitNip;
END_IF;
IF aControlPredTrajectory[0, 5] < 1.0 THEN aControlPredTrajectory[0, 5] := 1.0; END_IF;
IF aControlPredTrajectory[0, 5] > 6.0 THEN aControlPredTrajectory[0, 5] := 6.0; END_IF;
rCollapsingFrameNipPneumatic_bar := aControlPredTrajectory[0, 5];

(* ==================================================================================== *)
(* 5. DYNAMIC HAUL-OFF SPATIAL SPIRAL TWIST TRANSFORMATION & CD MAPPING                *)
(* ==================================================================================== *)
(* The oscillating haul-off platform rotates between -360 and +360 degrees to randomize *)
(* gauge bands across the winder roll. The bubble twists proportionally along its height *)
(* theta_twist(z) = theta_osc * (z_gauge / H_collapsing_tower)                          *)
rDynamicHaulOffTwist_Deg := rOscillatingAngle_Deg * (2.8 / 14.5); (* Height ratio gauge to tower *)
rSensorAngularOffset_Deg := rGaugeScannerAngle_Deg - rDynamicHaulOffTwist_Deg;

(* Wrap effective angular offset into [0.0 .. 360.0) range *)
WHILE rSensorAngularOffset_Deg < 0.0 DO
    rSensorAngularOffset_Deg := rSensorAngularOffset_Deg + 360.0;
END_WHILE;
WHILE rSensorAngularOffset_Deg >= 360.0 DO
    rSensorAngularOffset_Deg := rSensorAngularOffset_Deg - 360.0;
END_WHILE;

nSpatialShiftSectors := REAL_TO_INT(rSensorAngularOffset_Deg);
IF nSpatialShiftSectors < 0 THEN nSpatialShiftSectors := 0; END_IF;
IF nSpatialShiftSectors > 359 THEN nSpatialShiftSectors := 359; END_IF;
rSpatialAlignmentRemainder := rSensorAngularOffset_Deg - INT_TO_REAL(nSpatialShiftSectors);

(* ==================================================================================== *)
(* 6. 360-SECTOR THERMAL CARTRIDGE HEATER PID PROFILE REGULATION                       *)
(* ==================================================================================== *)
FOR nSectorIdx := 1 TO 360 DO
    (* Determine source thickness index from mapped rotating scanner *)
    nSourceSector := nSectorIdx + nSpatialShiftSectors;
    IF nSourceSector > 360 THEN
        nSourceSector := nSourceSector - 360;
    END_IF;

    (* Compute local thickness error: Positive error = film too thick *)
    aThicknessError_Profile_um[nSectorIdx] := aFilmThickness_CD_Profile_um[nSourceSector] - rNominalFilmThickness_SP;

    (* PID Feedback Regulation per Sector *)
    (* Proportional term: Heating increases -> local draw ratio increases -> thickness decreases *)
    aThermalSector_RawP_Pct[nSectorIdx] := rSectorGain_Kp * aThicknessError_Profile_um[nSectorIdx];

    (* Integral term with anti-windup clamping [-25.0 .. +25.0 %] *)
    aThermalSector_IntegErr_um[nSectorIdx] := aThermalSector_IntegErr_um[nSectorIdx] + (aThicknessError_Profile_um[nSectorIdx] * rTaskCycleSec);
    IF aThermalSector_IntegErr_um[nSectorIdx] > 150.0 THEN aThermalSector_IntegErr_um[nSectorIdx] := 150.0; END_IF;
    IF aThermalSector_IntegErr_um[nSectorIdx] < -150.0 THEN aThermalSector_IntegErr_um[nSectorIdx] := -150.0; END_IF;
    aThermalSector_RawI_Pct[nSectorIdx] := rSectorGain_Ki * aThermalSector_IntegErr_um[nSectorIdx];

    (* Derivative term *)
    aThermalSector_RawD_Pct[nSectorIdx] := rSectorGain_Kd * (aThicknessError_Profile_um[nSectorIdx] - aThermalSector_PrevErr_um[nSectorIdx]) / rTaskCycleSec;
    aThermalSector_PrevErr_um[nSectorIdx] := aThicknessError_Profile_um[nSectorIdx];

    (* Target unconstrained cartridge power: nominal 50.0% + PID *)
    aThermalSectors_Target_Pct[nSectorIdx] := 50.0 + aThermalSector_RawP_Pct[nSectorIdx] + aThermalSector_RawI_Pct[nSectorIdx] + aThermalSector_RawD_Pct[nSectorIdx];
    IF aThermalSectors_Target_Pct[nSectorIdx] < 0.0 THEN aThermalSectors_Target_Pct[nSectorIdx] := 0.0; END_IF;
    IF aThermalSectors_Target_Pct[nSectorIdx] > 100.0 THEN aThermalSectors_Target_Pct[nSectorIdx] := 100.0; END_IF;
END_FOR;

(* ==================================================================================== *)
(* 7. SPATIAL GAUSSIAN 11-TAP CIRCULAR CONVOLUTION SMOOTHING                           *)
(* u_smooth[s] = SUM_{m=-5..5} [ w[m] * u_target[Wrap(s + m)] ]                        *)
(* ==================================================================================== *)
FOR nSectorIdx := 1 TO 360 DO
    rWeightedPower := 0.0;
    FOR nKernelIdx := -5 TO 5 DO
        nSourceSector := nSectorIdx + nKernelIdx;
        IF nSourceSector < 1 THEN
            nSourceSector := nSourceSector + 360;
        ELSIF nSourceSector > 360 THEN
            nSourceSector := nSourceSector - 360;
        END_IF;
        rWeightedPower := rWeightedPower + (aSpatialKernel[nKernelIdx] * aThermalSectors_Target_Pct[nSourceSector]);
    END_FOR;
    aThermalSectors_Smoothed_Pct[nSectorIdx] := rWeightedPower;

    (* Enforce Cartridge Heater Thermal Slew Limits (+/- 1.5 %/s) & Final Clamp *)
    IF aThermalSectors_Smoothed_Pct[nSectorIdx] > aAirRingThermalSectors_Cmd_Pct[nSectorIdx] + (1.5 * rTaskCycleSec) THEN
        aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := aAirRingThermalSectors_Cmd_Pct[nSectorIdx] + (1.5 * rTaskCycleSec);
    ELSIF aThermalSectors_Smoothed_Pct[nSectorIdx] < aAirRingThermalSectors_Cmd_Pct[nSectorIdx] - (1.5 * rTaskCycleSec) THEN
        aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := aAirRingThermalSectors_Cmd_Pct[nSectorIdx] - (1.5 * rTaskCycleSec);
    ELSE
        aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := aThermalSectors_Smoothed_Pct[nSectorIdx];
    END_IF;
    IF aAirRingThermalSectors_Cmd_Pct[nSectorIdx] < 0.0 THEN aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 0.0; END_IF;
    IF aAirRingThermalSectors_Cmd_Pct[nSectorIdx] > 100.0 THEN aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 100.0; END_IF;
END_FOR;

dwStatusWord3 := 16#00000001; (* MPC profile optimizer active *)


(*
====================================================================================================
 PHASE 4: DETERMINISTIC 17-STATE PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02)
 INCLUDES 12 UNROLLED PRODUCTION PHASES: DIE SOAK, INFLATION, IBC CAL, GAUGE HOME, PROFILE REG
====================================================================================================
*)

(* Track state dwell timer *)
tonPackMLDwellTimer(IN := (ePackMLState = ePackMLNextState), PT := T#24H);
tCurrentStateDwell := tonPackMLDwellTimer.ET;

(* Supervisory Emergency / Abort Overrides *)
IF NOT bEmergencyStopOk OR NOT bSafetyGatesClosed OR bSif_MasterSafetyTripped THEN
    IF ePackMLState <> 13 AND ePackMLState <> 14 THEN (* Not already ABORTING or ABORTED *)
        ePackMLState := 13; (* Force to ABORTING *)
    END_IF;
END_IF;

CASE ePackMLState OF
    (* ----------------------------------------------------------------------------- *)
    (* STATE 1: STOPPED — All drives inhibited, air rings off, heaters idling       *)
    (* ----------------------------------------------------------------------------- *)
    1: (* STOPPED *)
        nPackMLState := 1;
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000001;
        
        (* De-energize all primary extrusion actuators *)
        rAirRingSupplyBlower_Cmd_Pct   := 0.0;
        rAirRingLowerLipDamper_Cmd_Pct := 0.0;
        rIBC_SupplyBlower_Cmd_Pct      := 0.0;
        rIBC_ExhaustBlower_Cmd_Pct     := 0.0;
        rIBC_ThrottleValve_Cmd_Pct     := 0.0;
        rHaulOffSpeed_Cmd_m_min        := 0.0;
        rHaulOffOscillator_Cmd_RPM     := 0.0;
        
        (* Set heaters to safe preheat maintenance level 10.0% *)
        FOR nSectorIdx := 1 TO 360 DO
            aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 10.0;
        END_FOR;
        
        IF bReset AND bEmergencyStopOk AND bSafetyGatesClosed THEN
            ePackMLState := 15; (* Transition to CLEARING *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 15: CLEARING — Fault clearance, interlock verification, hardware homing *)
    (* ----------------------------------------------------------------------------- *)
    15: (* CLEARING *)
        nPackMLState := 15;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#0000000F;
        bSystemError := FALSE;
        
        (* Reset latched discrepancy and alarm words *)
        dwAlarmWord1 := 16#00000000;
        dwAlarmWord2 := 16#00000000;
        dwAlarmWord3 := 16#00000000;
        dwAlarmWord4 := 16#00000000;
        dwAlarmWord5 := 16#00000000;
        dwAlarmWord6 := 16#00000000;
        dwAlarmWord7 := 16#00000000;
        dwAlarmWord8 := 16#00000000;
        
        bGauge_Degraded_ChA := FALSE;
        bGauge_Degraded_ChB := FALSE;
        bGauge_Degraded_ChC := FALSE;
        bIBC_Degraded_ChA   := FALSE;
        bIBC_Degraded_ChB   := FALSE;
        bIBC_Degraded_ChC   := FALSE;
        bFLH_Degraded_ChA   := FALSE;
        bFLH_Degraded_ChB   := FALSE;
        bFLH_Degraded_ChC   := FALSE;
        bDieP_Degraded_ChA  := FALSE;
        bDieP_Degraded_ChB  := FALSE;
        bDieP_Degraded_ChC  := FALSE;
        bBlowerP_Degraded_ChA := FALSE;
        bBlowerP_Degraded_ChB := FALSE;
        bBlowerP_Degraded_ChC := FALSE;
        
        IF tCurrentStateDwell >= T#1S THEN
            ePackMLState := 1; (* Transition to STOPPED complete *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 2: STARTING — Auxiliary blower spin-up, chiller loop verification      *)
    (* ----------------------------------------------------------------------------- *)
    2: (* STARTING *)
        nPackMLState := 2;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000002;
        
        (* Spin up chilled air blowers to idle circulation 20.0% *)
        rAirRingSupplyBlower_Cmd_Pct   := 20.0;
        rAirRingLowerLipDamper_Cmd_Pct := 15.0;
        rIBC_SupplyBlower_Cmd_Pct      := 15.0;
        rIBC_ExhaustBlower_Cmd_Pct     := 15.0;
        
        IF tCurrentStateDwell >= T#3S THEN
            ePackMLState := 3; (* Transition to IDLE *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 3: IDLE — Line primed, waiting for operator start command              *)
    (* ----------------------------------------------------------------------------- *)
    3: (* IDLE *)
        nPackMLState := 3;
        bSystemReady := TRUE;
        bSystemActive := FALSE;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000003;
        
        IF bExecute AND bAutoMode THEN
            nProductionSubPhase := 1; (* Begin with Sub-Phase 1 *)
            ePackMLState := 10; (* Transition to EXECUTE *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 10: EXECUTE — Autonomous multi-phase production extrusion profile loop *)
    (* ----------------------------------------------------------------------------- *)
    10: (* EXECUTE *)
        nPackMLState := 10;
        bSystemReady := TRUE;
        bSystemActive := TRUE;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#0000000A;
        
        CASE nProductionSubPhase OF
            (* Sub-Phase 1: 9-Extruder Die Barrel Heating & Melt Soak *)
            1: 
                tonExtruderSoakTimer(IN := TRUE, PT := T#10S);
                rAirRingSupplyBlower_Cmd_Pct := 15.0;
                rHaulOffSpeed_Cmd_m_min := 0.0;
                FOR nSectorIdx := 1 TO 360 DO
                    aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 30.0;
                END_FOR;
                IF tonExtruderSoakTimer.Q AND (rDieMeltTemp_Actual >= 200.0) THEN
                    tonExtruderSoakTimer(IN := FALSE);
                    nProductionSubPhase := 2;
                END_IF;

            (* Sub-Phase 2: Initial Bubble Inflation & String-Up *)
            2: 
                tonBubbleInflationTimer(IN := TRUE, PT := T#5S);
                rHaulOffSpeed_Cmd_m_min := 10.0; (* Crawl speed *)
                rIBC_SupplyBlower_Cmd_Pct := 25.0;
                rIBC_ExhaustBlower_Cmd_Pct := 20.0;
                rAirRingSupplyBlower_Cmd_Pct := 35.0;
                IF tonBubbleInflationTimer.Q AND (rIBC_Diameter_Voted > 600.0) THEN
                    tonBubbleInflationTimer(IN := FALSE);
                    nProductionSubPhase := 3;
                END_IF;

            (* Sub-Phase 3: IBC Optical Calibration & Ultrasonic Transducer Alignment *)
            3: 
                rHaulOffSpeed_Cmd_m_min := 20.0;
                rIBC_SupplyBlower_Cmd_Pct := 35.0;
                rIBC_ExhaustBlower_Cmd_Pct := 34.5;
                rAirRingSupplyBlower_Cmd_Pct := 45.0;
                IF (rIBC_Diameter_Voted >= (rBubbleDiameter_SP * 0.90)) AND (rIBC_Diameter_Voted <= (rBubbleDiameter_SP * 1.10)) THEN
                    nProductionSubPhase := 4;
                END_IF;

            (* Sub-Phase 4: Gauge Sensor Homing & Zero-Point Capacitive Calibration *)
            4: 
                tonProfilometerHomeTimer(IN := TRUE, PT := T#3S);
                rHaulOffSpeed_Cmd_m_min := 35.0;
                IF tonProfilometerHomeTimer.Q OR bGaugeScannerHomePulse THEN
                    tonProfilometerHomeTimer(IN := FALSE);
                    nProductionSubPhase := 5;
                END_IF;

            (* Sub-Phase 5: Open-Loop Thermal Mapping & Base Profile Calibration *)
            5: 
                rHaulOffSpeed_Cmd_m_min := 50.0;
                FOR nSectorIdx := 1 TO 360 DO
                    aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 50.0;
                END_FOR;
                IF tCurrentStateDwell >= T#5S THEN
                    nProductionSubPhase := 6; (* Advance to closed loop *)
                END_IF;

            (* Sub-Phase 6: Closed-Loop 360-Sector Profile Regulation (Active Thermal Die Lip) *)
            6: 
                rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_SP;
                rAirRingSupplyBlower_Cmd_Pct := aControlPredTrajectory[0, 1];
                rIBC_SupplyBlower_Cmd_Pct := aControlPredTrajectory[0, 2];
                rIBC_ExhaustBlower_Cmd_Pct := aControlPredTrajectory[0, 3];
                IF rProfile_2Sigma_Pct < 3.0 THEN
                    nProductionSubPhase := 7;
                END_IF;

            (* Sub-Phase 7: Bubble Stability & Frost-Line Height Auto-Lock *)
            7: 
                rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_SP;
                IF ABS(rFLH_Voted - rFrostLineHeight_SP) < 25.0 THEN
                    nProductionSubPhase := 8; (* Advance to High Speed Ramp *)
                END_IF;

            (* Sub-Phase 8: High-Speed Extrusion Ramp (Up to 1,200 kg/h Throughput) *)
            8: 
                rTargetSpeed := rHaulOffSpeed_SP;
                IF rHaulOffActualSpeed < rTargetSpeed THEN
                    rHaulOffSpeed_Cmd_m_min := rHaulOffActualSpeed + (0.5 * rTaskCycleSec);
                ELSE
                    rHaulOffSpeed_Cmd_m_min := rTargetSpeed;
                    nProductionSubPhase := 9; (* Steady production order mode *)
                END_IF;

            (* Sub-Phase 9: Steady-State Production & Order Transition Sizing *)
            9: 
                rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_SP;
                IF bSpliceDetected THEN
                    nProductionSubPhase := 10; (* Transfer to splice compensation *)
                END_IF;

            (* Sub-Phase 10: Turret Winder Flying Splice Transient Disturbance Compensation *)
            10: 
                tonSpliceCompensationTimer(IN := TRUE, PT := T#4S);
                (* Dampen thermal profile gain during splice speed dip *)
                IF tonSpliceCompensationTimer.Q THEN
                    tonSpliceCompensationTimer(IN := FALSE);
                    bSpliceDetected := FALSE;
                    nProductionSubPhase := 9; (* Return to steady order execution *)
                END_IF;

            (* Sub-Phase 11: Die Purge Sweep & Thermal Soak Flush *)
            11: 
                rHaulOffSpeed_Cmd_m_min := 25.0;
                FOR nSectorIdx := 1 TO 360 DO
                    aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 65.0;
                END_FOR;
                IF NOT bExecute THEN
                    nProductionSubPhase := 12;
                END_IF;

            (* Sub-Phase 12: Controlled Bubble Deflation & Ramp-Down *)
            12: 
                rHaulOffSpeed_Cmd_m_min := 10.0;
                rIBC_SupplyBlower_Cmd_Pct := 0.0;
                rIBC_ExhaustBlower_Cmd_Pct := 30.0; (* Vacuum bubble deflate *)
                IF rIBC_Diameter_Voted < 300.0 THEN
                    ePackMLState := 11; (* Transition to COMPLETING *)
                END_IF;
        ELSE
            nProductionSubPhase := 1;
        END_CASE;
        
        IF NOT bExecute THEN
            ePackMLState := 16; (* Transition to STOPPING *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 4: SUSPENDING — Downstream winder full, pausing film pull              *)
    (* ----------------------------------------------------------------------------- *)
    4: (* SUSPENDING *)
        nPackMLState := 4;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000004;
        rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_Cmd_m_min * 0.95;
        IF rHaulOffSpeed_Cmd_m_min < 5.0 THEN
            ePackMLState := 5; (* SUSPENDED *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 5: SUSPENDED — Holding at crawl line speed                             *)
    (* ----------------------------------------------------------------------------- *)
    5: (* SUSPENDED *)
        nPackMLState := 5;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000005;
        rHaulOffSpeed_Cmd_m_min := 5.0; (* Safe dwell crawl *)
        IF bExecute THEN
            ePackMLState := 6; (* UNSUSPENDING *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 6: UNSUSPENDING — Ramping back to operating speed                      *)
    (* ----------------------------------------------------------------------------- *)
    6: (* UNSUSPENDING *)
        nPackMLState := 6;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000006;
        rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_Cmd_m_min + 1.0;
        IF rHaulOffSpeed_Cmd_m_min >= rHaulOffSpeed_SP THEN
            rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_SP;
            ePackMLState := 10; (* Back to EXECUTE *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 7: HOLDING — Operator temporary pause                                  *)
    (* ----------------------------------------------------------------------------- *)
    7: (* HOLDING *)
        nPackMLState := 7;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000007;
        rHaulOffSpeed_Cmd_m_min := 8.0;
        IF tCurrentStateDwell >= T#2S THEN
            ePackMLState := 8; (* HELD *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 8: HELD — Line held at creep                                           *)
    (* ----------------------------------------------------------------------------- *)
    8: (* HELD *)
        nPackMLState := 8;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000008;
        rHaulOffSpeed_Cmd_m_min := 8.0;
        IF bExecute THEN
            ePackMLState := 9; (* UNHOLDING *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 9: UNHOLDING — Recovery ramp to execute                                *)
    (* ----------------------------------------------------------------------------- *)
    9: (* UNHOLDING *)
        nPackMLState := 9;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000009;
        rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_Cmd_m_min + 1.5;
        IF rHaulOffSpeed_Cmd_m_min >= rHaulOffSpeed_SP THEN
            rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_SP;
            ePackMLState := 10; (* EXECUTE *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 11: COMPLETING — Order run batch finishing                             *)
    (* ----------------------------------------------------------------------------- *)
    11: (* COMPLETING *)
        nPackMLState := 11;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#0000000B;
        rHaulOffSpeed_Cmd_m_min := 5.0;
        IF tCurrentStateDwell >= T#3S THEN
            ePackMLState := 12; (* COMPLETE *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 12: COMPLETE — Order batch completed                                  *)
    (* ----------------------------------------------------------------------------- *)
    12: (* COMPLETE *)
        nPackMLState := 12;
        bSystemActive := FALSE;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#0000000C;
        rHaulOffSpeed_Cmd_m_min := 0.0;
        IF bReset THEN
            ePackMLState := 1; (* Reset to STOPPED *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 13: ABORTING — Fast emergency shutdown and safety dump                 *)
    (* ----------------------------------------------------------------------------- *)
    13: (* ABORTING *)
        nPackMLState := 13;
        bSystemError := TRUE;
        bSystemActive := FALSE;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#0000000D;
        
        (* Kill drive speeds instantly *)
        rHaulOffSpeed_Cmd_m_min := 0.0;
        rHaulOffOscillator_Cmd_RPM := 0.0;
        rAirRingSupplyBlower_Cmd_Pct := 0.0;
        rIBC_SupplyBlower_Cmd_Pct := 0.0;
        rIBC_ExhaustBlower_Cmd_Pct := 0.0;
        
        (* Open collapsing frame nip rollers *)
        bNipPneumaticQuickExhaust_Cmd := TRUE;
        bSafeTorqueOff_HaulOff_Cmd := TRUE;
        
        (* Shut off all cartridge heaters *)
        FOR nSectorIdx := 1 TO 360 DO
            aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 0.0;
        END_FOR;
        
        IF tCurrentStateDwell >= T#1S THEN
            ePackMLState := 14; (* Transition to ABORTED *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 14: ABORTED — Safe locked state awaiting safety reset                  *)
    (* ----------------------------------------------------------------------------- *)
    14: (* ABORTED *)
        nPackMLState := 14;
        bSystemError := TRUE;
        bSystemActive := FALSE;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#0000000E;
        IF bReset AND bEmergencyStopOk AND bSafetyGatesClosed AND NOT bSif_MasterSafetyTripped THEN
            bNipPneumaticQuickExhaust_Cmd := FALSE;
            bSafeTorqueOff_HaulOff_Cmd := FALSE;
            ePackMLState := 15; (* Transition to CLEARING *)
        END_IF;

    (* ----------------------------------------------------------------------------- *)
    (* STATE 16: STOPPING — Controlled deceleration ramp-down                       *)
    (* ----------------------------------------------------------------------------- *)
    16: (* STOPPING *)
        nPackMLState := 16;
        dwStatusWord1 := (dwStatusWord1 AND 16#FFFF0000) OR 16#00000010;
        rHaulOffSpeed_Cmd_m_min := rHaulOffSpeed_Cmd_m_min * 0.85;
        rAirRingSupplyBlower_Cmd_Pct := rAirRingSupplyBlower_Cmd_Pct * 0.90;
        IF rHaulOffSpeed_Cmd_m_min < 1.0 THEN
            rHaulOffSpeed_Cmd_m_min := 0.0;
            rAirRingSupplyBlower_Cmd_Pct := 0.0;
            ePackMLState := 1; (* STOPPED *)
        END_IF;
ELSE
    ePackMLState := 1; (* Failsafe to STOPPED *)
END_CASE;


(*
====================================================================================================
 PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE
 FOUR-TIER TRIP MATRIX (HH, H, L, LL) COVERING THICKNESS, BUBBLE DIAMETER, DIE MELT P/T, IBC & BLOWERS
====================================================================================================
*)

(* --- 1. Film Thickness Deviation Multi-Tier Alarm (SP = rNominalFilmThickness_SP) --- *)
tonAlarmHH_ThicknessDev(
    IN := (rThickness_Voted > (rNominalFilmThickness_SP + 5.0)),
    PT := tAlarmCriticalTripTime);

IF tonAlarmHH_ThicknessDev.Q THEN
    bAlarmHH_ThicknessDev_Active := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: Thickness HH Trip *)
ELSIF rThickness_Voted < (rNominalFilmThickness_SP + 5.0 - rAlarmDeadbandHysteresis) THEN
    bAlarmHH_ThicknessDev_Active := FALSE;
    dwAlarmWord1 := dwAlarmWord1 AND 16#FFFFFFFE;
END_IF;

tonAlarmH_ThicknessDev(
    IN := (rThickness_Voted > (rNominalFilmThickness_SP + 2.5)),
    PT := tAlarmDebounceTime);

IF tonAlarmH_ThicknessDev.Q THEN
    bAlarmH_ThicknessDev_Active := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Bit 0: Thickness High Warning *)
ELSIF rThickness_Voted < (rNominalFilmThickness_SP + 2.5 - rAlarmDeadbandHysteresis) THEN
    bAlarmH_ThicknessDev_Active := FALSE;
    dwAlarmWord2 := dwAlarmWord2 AND 16#FFFFFFFE;
END_IF;

IF (rThickness_Voted < (rNominalFilmThickness_SP - 2.5)) THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Bit 0: Thickness Low Warning *)
ELSIF rThickness_Voted > (rNominalFilmThickness_SP - 2.5 + rAlarmDeadbandHysteresis) THEN
    dwAlarmWord3 := dwAlarmWord3 AND 16#FFFFFFFE;
END_IF;

IF (rThickness_Voted < (rNominalFilmThickness_SP - 5.0)) THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Bit 0: Thickness LL Critical Trip *)
ELSIF rThickness_Voted > (rNominalFilmThickness_SP - 5.0 + rAlarmDeadbandHysteresis) THEN
    dwAlarmWord4 := dwAlarmWord4 AND 16#FFFFFFFE;
END_IF;

(* --- 2. Film Thickness Profile 2-Sigma Variance Alarm --- *)
tonAlarmH_Thickness2Sigma(
    IN := (rProfile_2Sigma_Pct > 3.5),
    PT := tAlarmDebounceTime);

IF tonAlarmH_Thickness2Sigma.Q THEN
    bAlarmH_Thickness2Sigma_Active := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Bit 1: Profile 2-Sigma High *)
ELSIF rProfile_2Sigma_Pct < (3.5 - 0.5) THEN
    bAlarmH_Thickness2Sigma_Active := FALSE;
    dwAlarmWord2 := dwAlarmWord2 AND 16#FFFFFFFD;
END_IF;

IF rProfile_2Sigma_Pct > 5.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: Profile 2-Sigma Critical HH *)
ELSIF rProfile_2Sigma_Pct < 4.2 THEN
    dwAlarmWord1 := dwAlarmWord1 AND 16#FFFFFFFD;
END_IF;

(* --- 3. IBC Bubble Diameter Wander & Collapse Multi-Tier Alarm --- *)
tonAlarmHH_BubbleDiameter(
    IN := (rIBC_Diameter_Voted > (rBubbleDiameter_SP + 35.0)),
    PT := tAlarmCriticalTripTime);

IF tonAlarmHH_BubbleDiameter.Q THEN
    bAlarmHH_BubbleDiameter_Active := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Bubble Diameter HH Wander *)
ELSIF rIBC_Diameter_Voted < (rBubbleDiameter_SP + 35.0 - 5.0) THEN
    bAlarmHH_BubbleDiameter_Active := FALSE;
    dwAlarmWord1 := dwAlarmWord1 AND 16#FFFFFFFB;
END_IF;

tonAlarmLL_BubbleDiameter(
    IN := (rIBC_Diameter_Voted < (rBubbleDiameter_SP - 35.0)),
    PT := tAlarmCriticalTripTime);

IF tonAlarmLL_BubbleDiameter.Q THEN
    bAlarmLL_BubbleDiameter_Active := TRUE;
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; (* Bit 2: Bubble Collapse LL *)
ELSIF rIBC_Diameter_Voted > (rBubbleDiameter_SP - 35.0 + 5.0) THEN
    bAlarmLL_BubbleDiameter_Active := FALSE;
    dwAlarmWord4 := dwAlarmWord4 AND 16#FFFFFFFB;
END_IF;

IF (rIBC_Diameter_Voted > (rBubbleDiameter_SP + 18.0)) THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; (* Bit 2: Bubble Diameter Warning High *)
ELSIF rIBC_Diameter_Voted < (rBubbleDiameter_SP + 14.0) THEN
    dwAlarmWord2 := dwAlarmWord2 AND 16#FFFFFFFB;
END_IF;

IF (rIBC_Diameter_Voted < (rBubbleDiameter_SP - 18.0)) THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; (* Bit 2: Bubble Diameter Warning Low *)
ELSIF rIBC_Diameter_Voted > (rBubbleDiameter_SP - 14.0) THEN
    dwAlarmWord3 := dwAlarmWord3 AND 16#FFFFFFFB;
END_IF;

(* --- 4. Frost-Line Optical Height Excursion Alarm --- *)
tonAlarmHH_FrostLine(
    IN := (rFLH_Voted > 1200.0),
    PT := tAlarmDebounceTime);

IF tonAlarmHH_FrostLine.Q THEN
    bAlarmHH_FrostLine_Active := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; (* Bit 3: Frost Line HH Runaway *)
ELSIF rFLH_Voted < (1200.0 - 25.0) THEN
    bAlarmHH_FrostLine_Active := FALSE;
    dwAlarmWord1 := dwAlarmWord1 AND 16#FFFFFFF7;
END_IF;

tonAlarmLL_FrostLine(
    IN := (rFLH_Voted < 350.0),
    PT := tAlarmDebounceTime);

IF tonAlarmLL_FrostLine.Q THEN
    bAlarmLL_FrostLine_Active := TRUE;
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; (* Bit 3: Frost Line LL Freezing *)
ELSIF rFLH_Voted > (350.0 + 25.0) THEN
    bAlarmLL_FrostLine_Active := FALSE;
    dwAlarmWord4 := dwAlarmWord4 AND 16#FFFFFFF7;
END_IF;

(* --- 5. Die Head Polymer Melt Overpressure Critical Alarm --- *)
tonAlarmHH_DiePressure(
    IN := (rDiePressure_Voted > 450.0),
    PT := tAlarmCriticalTripTime);

IF tonAlarmHH_DiePressure.Q THEN
    bAlarmHH_DiePressure_Active := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; (* Bit 4: Die Overpressure HH Rupture Disk Hazard *)
ELSIF rDiePressure_Voted < (450.0 - 15.0) THEN
    bAlarmHH_DiePressure_Active := FALSE;
    dwAlarmWord1 := dwAlarmWord1 AND 16#FFFFFFEF;
END_IF;

tonAlarmH_DiePressure(
    IN := (rDiePressure_Voted > 380.0),
    PT := tAlarmDebounceTime);

IF tonAlarmH_DiePressure.Q THEN
    bAlarmH_DiePressure_Active := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; (* Bit 4: Die Pressure High Warning *)
ELSIF rDiePressure_Voted < (380.0 - 10.0) THEN
    bAlarmH_DiePressure_Active := FALSE;
    dwAlarmWord2 := dwAlarmWord2 AND 16#FFFFFFEF;
END_IF;

(* --- 6. Die Lip Polymer Melt Temperature Multi-Tier Alarm --- *)
tonAlarmHH_DieTemp(
    IN := (rDieMeltTemp_Actual > 260.0),
    PT := tAlarmCriticalTripTime);

IF tonAlarmHH_DieTemp.Q THEN
    bAlarmHH_DieTemp_Active := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; (* Bit 5: Die Melt High-High Degradation *)
ELSIF rDieMeltTemp_Actual < (260.0 - 4.0) THEN
    bAlarmHH_DieTemp_Active := FALSE;
    dwAlarmWord1 := dwAlarmWord1 AND 16#FFFFFFDF;
END_IF;

IF rDieMeltTemp_Actual > 245.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; (* Bit 5: Die Melt High Warning *)
ELSIF rDieMeltTemp_Actual < 241.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND 16#FFFFFFDF;
END_IF;

IF rDieMeltTemp_Actual < 190.0 THEN
    dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; (* Bit 5: Die Melt Cold Warning *)
ELSIF rDieMeltTemp_Actual > 195.0 THEN
    dwAlarmWord3 := dwAlarmWord3 AND 16#FFFFFFDF;
END_IF;

(* --- 7. IBC Differential Static Aerodynamic Pressure Alarm --- *)
tonAlarmHH_IbcPressure(
    IN := (rIBC_InternalPressure_Actual > 180.0),
    PT := tAlarmDebounceTime);

IF tonAlarmHH_IbcPressure.Q THEN
    bAlarmHH_IbcPressure_Active := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; (* Bit 6: IBC Overpressure Bubble Rupture Risk *)
ELSIF rIBC_InternalPressure_Actual < (180.0 - 15.0) THEN
    bAlarmHH_IbcPressure_Active := FALSE;
    dwAlarmWord1 := dwAlarmWord1 AND 16#FFFFFFBF;
END_IF;

tonAlarmLL_IbcPressure(
    IN := (rIBC_InternalPressure_Actual < 20.0),
    PT := tAlarmDebounceTime);

IF tonAlarmLL_IbcPressure.Q THEN
    bAlarmLL_IbcPressure_Active := TRUE;
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000040; (* Bit 6: IBC Underpressure Collapse Risk *)
ELSIF rIBC_InternalPressure_Actual > (20.0 + 10.0) THEN
    bAlarmLL_IbcPressure_Active := FALSE;
    dwAlarmWord4 := dwAlarmWord4 AND 16#FFFFFFBF;
END_IF;

(* --- 8. 9-Extruder Individual Melt Pressure Alarm Evaluations --- *)
(* Extruder A Overpressure Check *)
IF rMeltPressure_ExtA > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; (* Extruder A Melt Pressure HH *)
ELSIF rMeltPressure_ExtA < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000100;
END_IF;
IF rMeltPressure_ExtA > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; (* Extruder A Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtA < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00000100;
END_IF;

(* Extruder B Overpressure Check *)
IF rMeltPressure_ExtB > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; (* Extruder B Melt Pressure HH *)
ELSIF rMeltPressure_ExtB < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000200;
END_IF;
IF rMeltPressure_ExtB > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; (* Extruder B Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtB < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00000200;
END_IF;

(* Extruder C Overpressure Check *)
IF rMeltPressure_ExtC > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; (* Extruder C Melt Pressure HH *)
ELSIF rMeltPressure_ExtC < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000400;
END_IF;
IF rMeltPressure_ExtC > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; (* Extruder C Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtC < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00000400;
END_IF;

(* Extruder D Overpressure Check *)
IF rMeltPressure_ExtD > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; (* Extruder D Melt Pressure HH *)
ELSIF rMeltPressure_ExtD < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000800;
END_IF;
IF rMeltPressure_ExtD > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; (* Extruder D Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtD < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00000800;
END_IF;

(* Extruder E Overpressure Check *)
IF rMeltPressure_ExtE > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; (* Extruder E Melt Pressure HH *)
ELSIF rMeltPressure_ExtE < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00001000;
END_IF;
IF rMeltPressure_ExtE > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; (* Extruder E Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtE < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00001000;
END_IF;

(* Extruder F Overpressure Check *)
IF rMeltPressure_ExtF > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; (* Extruder F Melt Pressure HH *)
ELSIF rMeltPressure_ExtF < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00002000;
END_IF;
IF rMeltPressure_ExtF > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00002000; (* Extruder F Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtF < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00002000;
END_IF;

(* Extruder G Overpressure Check *)
IF rMeltPressure_ExtG > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; (* Extruder G Melt Pressure HH *)
ELSIF rMeltPressure_ExtG < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00004000;
END_IF;
IF rMeltPressure_ExtG > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00004000; (* Extruder G Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtG < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00004000;
END_IF;

(* Extruder H Overpressure Check *)
IF rMeltPressure_ExtH > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; (* Extruder H Melt Pressure HH *)
ELSIF rMeltPressure_ExtH < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00008000;
END_IF;
IF rMeltPressure_ExtH > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00008000; (* Extruder H Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtH < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00008000;
END_IF;

(* Extruder I Overpressure Check *)
IF rMeltPressure_ExtI > 360.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00010000; (* Extruder I Melt Pressure HH *)
ELSIF rMeltPressure_ExtI < 345.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00010000;
END_IF;
IF rMeltPressure_ExtI > 320.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00010000; (* Extruder I Melt Pressure Warning H *)
ELSIF rMeltPressure_ExtI < 310.0 THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#00010000;
END_IF;

(* --- 9. 9-Extruder Individual Melt Temperature Alarm Evaluations --- *)
(* Extruder A Melt Temp Limit Checks *)
IF rMeltTemp_ExtA > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; (* Extruder A Melt Temp HH *)
ELSIF rMeltTemp_ExtA < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000100;
END_IF;
IF rMeltTemp_ExtA < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000100; (* Extruder A Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtA > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00000100;
END_IF;

(* Extruder B Melt Temp Limit Checks *)
IF rMeltTemp_ExtB > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; (* Extruder B Melt Temp HH *)
ELSIF rMeltTemp_ExtB < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000200;
END_IF;
IF rMeltTemp_ExtB < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000200; (* Extruder B Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtB > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00000200;
END_IF;

(* Extruder C Melt Temp Limit Checks *)
IF rMeltTemp_ExtC > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; (* Extruder C Melt Temp HH *)
ELSIF rMeltTemp_ExtC < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000400;
END_IF;
IF rMeltTemp_ExtC < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000400; (* Extruder C Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtC > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00000400;
END_IF;

(* Extruder D Melt Temp Limit Checks *)
IF rMeltTemp_ExtD > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; (* Extruder D Melt Temp HH *)
ELSIF rMeltTemp_ExtD < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000800;
END_IF;
IF rMeltTemp_ExtD < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00000800; (* Extruder D Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtD > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00000800;
END_IF;

(* Extruder E Melt Temp Limit Checks *)
IF rMeltTemp_ExtE > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; (* Extruder E Melt Temp HH *)
ELSIF rMeltTemp_ExtE < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00001000;
END_IF;
IF rMeltTemp_ExtE < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00001000; (* Extruder E Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtE > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00001000;
END_IF;

(* Extruder F Melt Temp Limit Checks *)
IF rMeltTemp_ExtF > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; (* Extruder F Melt Temp HH *)
ELSIF rMeltTemp_ExtF < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00002000;
END_IF;
IF rMeltTemp_ExtF < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00002000; (* Extruder F Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtF > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00002000;
END_IF;

(* Extruder G Melt Temp Limit Checks *)
IF rMeltTemp_ExtG > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; (* Extruder G Melt Temp HH *)
ELSIF rMeltTemp_ExtG < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00004000;
END_IF;
IF rMeltTemp_ExtG < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00004000; (* Extruder G Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtG > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00004000;
END_IF;

(* Extruder H Melt Temp Limit Checks *)
IF rMeltTemp_ExtH > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; (* Extruder H Melt Temp HH *)
ELSIF rMeltTemp_ExtH < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00008000;
END_IF;
IF rMeltTemp_ExtH < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00008000; (* Extruder H Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtH > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00008000;
END_IF;

(* Extruder I Melt Temp Limit Checks *)
IF rMeltTemp_ExtI > 265.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00010000; (* Extruder I Melt Temp HH *)
ELSIF rMeltTemp_ExtI < 258.0 THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00010000;
END_IF;
IF rMeltTemp_ExtI < 185.0 THEN
    dwAlarmWord4 := dwAlarmWord4 OR 16#00010000; (* Extruder I Cold Melt LL Interlock *)
ELSIF rMeltTemp_ExtI > 192.0 THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT 16#00010000;
END_IF;

(* --- 10. Web Haul-Off Tension & Oscillator Platform Overtravel Alarms --- *)
tonAlarmH_TensionDev(
    IN := (ABS(rHaulOffActualTension - rWebTension_SP) > 65.0),
    PT := tAlarmDebounceTime);

IF tonAlarmH_TensionDev.Q THEN
    bAlarmH_TensionDev_Active := TRUE;
    dwAlarmWord2 := dwAlarmWord2 OR 16#00020000; (* Bit 17: Web Tension Out of Spec *)
ELSIF ABS(rHaulOffActualTension - rWebTension_SP) < (65.0 - 10.0) THEN
    bAlarmH_TensionDev_Active := FALSE;
    dwAlarmWord2 := dwAlarmWord2 AND 16#FFFDFFFF;
END_IF;

tonAlarmH_OscillatorOvertravel(
    IN := (bOscillatorCwLimit OR bOscillatorCcwLimit),
    PT := T#50MS);

IF tonAlarmH_OscillatorOvertravel.Q THEN
    bAlarmH_OscillatorOvertravel_Active := TRUE;
    dwAlarmWord1 := dwAlarmWord1 OR 16#00020000; (* Bit 17: Haul-Off Oscillator Limit Reached *)
ELSIF NOT bOscillatorCwLimit AND NOT bOscillatorCcwLimit THEN
    bAlarmH_OscillatorOvertravel_Active := FALSE;
    dwAlarmWord1 := dwAlarmWord1 AND 16#FFFDFFFF;
END_IF;

(* --- 11. Actuator Clamping & Rate Saturation Diagnostics (dwAlarmWord6) --- *)
IF rAirRingSupplyBlower_Cmd_Pct >= 99.5 THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; (* Bit 0: Air Ring Blower at 100% Saturation *)
ELSE
    dwAlarmWord6 := dwAlarmWord6 AND 16#FFFFFFFE;
END_IF;

IF rIBC_SupplyBlower_Cmd_Pct >= 99.5 THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; (* Bit 1: IBC Supply Blower at 100% Saturation *)
ELSE
    dwAlarmWord6 := dwAlarmWord6 AND 16#FFFFFFFD;
END_IF;

IF rIBC_ExhaustBlower_Cmd_Pct >= 99.5 THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; (* Bit 2: IBC Exhaust Blower at 100% Saturation *)
ELSE
    dwAlarmWord6 := dwAlarmWord6 AND 16#FFFFFFFB;
END_IF;

IF rHaulOffSpeed_Cmd_m_min >= 150.0 THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; (* Bit 3: Haul-off speed clamped at max line limit *)
ELSE
    dwAlarmWord6 := dwAlarmWord6 AND 16#FFFFFFF7;
END_IF;

(* Critical Alarm Priority Escalation: Trigger PackML State Transitions *)
IF (dwAlarmWord1 <> 16#00000000) OR (dwAlarmWord4 <> 16#00000000) THEN
    bSystemError := TRUE;
    IF (ePackMLState = 10) THEN (* If currently in EXECUTE, drop to HOLDING *)
        ePackMLState := 7; (* HOLDING *)
    END_IF;
END_IF;


(*
====================================================================================================
 PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS
 DUAL-CHANNEL REDUNDANCY, CROSS-MONITORING DISCREPANCY TIMERS, AND DIRECT HARDWARE TRIP COILS
====================================================================================================
*)

(* --- SIF 1: Extruder Tower & Die Enclosure Interlock Gates (Cat 4 / PL e) --- *)
tonSif1_Discrepancy(
    IN := (bSif1_SafetyGateChA XOR bSif1_SafetyGateChB),
    PT := tSafetyDiscrepancyTime);

IF tonSif1_Discrepancy.Q THEN
    bSif1_FaultLatched := TRUE;
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; (* Bit 0: Safety Gate Inter-Channel Discrepancy *)
END_IF;

IF NOT bSif1_SafetyGateChA OR NOT bSif1_SafetyGateChB OR bSif1_FaultLatched THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; (* Bit 1: Safety Gate Open / Tripped *)
END_IF;

(* --- SIF 2: Collapsing Frame Nip Roller Quick-Exhaust Separation (< 50 ms) --- *)
tonSif2_Discrepancy(
    IN := (bSif2_NipEmergencyStopChA XOR bSif2_NipEmergencyStopChB),
    PT := tSafetyDiscrepancyTime);

IF tonSif2_Discrepancy.Q THEN
    bSif2_FaultLatched := TRUE;
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; (* Bit 2: Nip E-Stop Inter-Channel Discrepancy *)
END_IF;

IF NOT bSif2_NipEmergencyStopChA OR NOT bSif2_NipEmergencyStopChB OR bSif2_FaultLatched THEN
    bNipPneumaticQuickExhaust_Cmd := TRUE; (* Dump clamping air in < 50 ms *)
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000008; (* Bit 3: Nip Emergency Separation Active *)
END_IF;

(* --- SIF 3: Die Melt Thermal Runaway Emergency Contactor Quench --- *)
tonSif3_Discrepancy(
    IN := (bSif3_ThermalRunawayChA XOR bSif3_ThermalRunawayChB),
    PT := tSafetyDiscrepancyTime);

IF tonSif3_Discrepancy.Q THEN
    bSif3_FaultLatched := TRUE;
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000010; (* Bit 4: Thermal Cutout Discrepancy *)
END_IF;

IF NOT bSif3_ThermalRunawayChA OR NOT bSif3_ThermalRunawayChB OR bSif3_FaultLatched THEN
    bDieHeaterQuenchContactors_Cmd := TRUE; (* Drop primary die 400V heating contactors *)
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000020; (* Bit 5: Die Heaters Quenched *)
END_IF;

(* --- SIF 4: Oscillating Platform Over-Travel Dual Redundant Limit Switches --- *)
tonSif4_Discrepancy(
    IN := (bSif4_OscillatorTravelChA XOR bSif4_OscillatorTravelChB),
    PT := tSafetyDiscrepancyTime);

IF tonSif4_Discrepancy.Q THEN
    bSif4_FaultLatched := TRUE;
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000040; (* Bit 6: Oscillator Limit Discrepancy *)
END_IF;

IF NOT bSif4_OscillatorTravelChA OR NOT bSif4_OscillatorTravelChB OR bSif4_FaultLatched THEN
    rHaulOffOscillator_Cmd_RPM := 0.0; (* Inhibit rotary platform drive *)
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000080; (* Bit 7: Oscillator Safety Limit Open *)
END_IF;

(* --- SIF 5: Corona Surface Treater Ozone Ventilation Airflow Interlock --- *)
tonSif5_Discrepancy(
    IN := (bSif5_OzoneExhaustFlowChA XOR bSif5_OzoneExhaustFlowChB),
    PT := tSafetyDiscrepancyTime);

IF tonSif5_Discrepancy.Q THEN
    bSif5_FaultLatched := TRUE;
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000100; (* Bit 8: Ozone Exhaust Switch Discrepancy *)
END_IF;

IF NOT bSif5_OzoneExhaustFlowChA OR NOT bSif5_OzoneExhaustFlowChB OR bSif5_FaultLatched THEN
    bCoronaTreaterEStopTrip_Cmd := TRUE; (* Instantly cut HV plasma transformer power *)
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000200; (* Bit 9: Corona Ozone Exhaust Tripped *)
ELSE
    bCoronaTreaterEStopTrip_Cmd := FALSE;
END_IF;

(* Consolidated Master Safety Status Evaluation *)
IF (dwAlarmWord7 <> 16#00000000) OR NOT bEmergencyStopOk OR NOT bSafetyGatesClosed THEN
    bSif_MasterSafetyTripped := TRUE;
    bSafetyTripped := TRUE;
    bSafeTorqueOff_HaulOff_Cmd := TRUE;
ELSE
    bSif_MasterSafetyTripped := FALSE;
    bSafetyTripped := FALSE;
END_IF;

(* Manual Safety Handshake Reset *)
IF bReset AND bSif1_SafetyGateChA AND bSif1_SafetyGateChB
   AND bSif2_NipEmergencyStopChA AND bSif2_NipEmergencyStopChB
   AND bSif3_ThermalRunawayChA AND bSif3_ThermalRunawayChB
   AND bSif4_OscillatorTravelChA AND bSif4_OscillatorTravelChB
   AND bSif5_OzoneExhaustFlowChA AND bSif5_OzoneExhaustFlowChB THEN
    bSif1_FaultLatched := FALSE;
    bSif2_FaultLatched := FALSE;
    bSif3_FaultLatched := FALSE;
    bSif4_FaultLatched := FALSE;
    bSif5_FaultLatched := FALSE;
    bNipPneumaticQuickExhaust_Cmd := FALSE;
    bDieHeaterQuenchContactors_Cmd := FALSE;
    bSafeTorqueOff_HaulOff_Cmd := FALSE;
    dwAlarmWord7 := 16#00000000;
END_IF;


(*
====================================================================================================
 PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, SPC & CIRCULAR QUALITY BUFFERING
 FOURIER PROFILE HARMONICS (OVALITY & ECCENTRICITY), Cp/Cpk CAPABILITY & OEE ENGINE
====================================================================================================
*)

(* --- 1. Circular Buffer Write & Thickness Profile Statistics --- *)
rSpcSumThickness := 0.0;
rSpcSumThicknessSq := 0.0;
rSpcMin := 999.0;
rSpcMax := 0.0;

FOR nSectorIdx := 1 TO 360 DO
    (* Accumulate sample into rolling circular buffer *)
    aCircularThicknessHistory[nSectorIdx] := aFilmThickness_CD_Profile_um[nSectorIdx];
    rSpcSumThickness := rSpcSumThickness + aCircularThicknessHistory[nSectorIdx];
    rSpcSumThicknessSq := rSpcSumThicknessSq + (aCircularThicknessHistory[nSectorIdx] * aCircularThicknessHistory[nSectorIdx]);
    
    IF aCircularThicknessHistory[nSectorIdx] < rSpcMin THEN
        rSpcMin := aCircularThicknessHistory[nSectorIdx];
    END_IF;
    IF aCircularThicknessHistory[nSectorIdx] > rSpcMax THEN
        rSpcMax := aCircularThicknessHistory[nSectorIdx];
    END_IF;
END_FOR;

(* Compute Arithmetic Mean and Extrema *)
rSpcMean := rSpcSumThickness / 360.0;
rProfile_Mean_um := rSpcMean;
rProfile_Min_um := rSpcMin;
rProfile_Max_um := rSpcMax;
rSpcRange := rSpcMax - rSpcMin;
rProfile_Range_um := rSpcRange;

(* Compute Sample Variance & Standard Deviation Sigma *)
rSpcVariance := (rSpcSumThicknessSq / 360.0) - (rSpcMean * rSpcMean);
IF rSpcVariance < 0.0001 THEN
    rSpcVariance := 0.0001;
END_IF;
rSpcStdDev := SQRT(rSpcVariance);

(* 2-Sigma Variation Percentage Relative to Mean *)
IF rSpcMean > 1.0 THEN
    rProfile_2Sigma_Pct := (2.0 * rSpcStdDev / rSpcMean) * 100.0;
ELSE
    rProfile_2Sigma_Pct := 0.0;
END_IF;

(* --- 2. Process Capability Indices Cp & Cpk Evaluations --- *)
(* Cp = (USL - LSL) / (6 * sigma) *)
IF rSpcStdDev > 0.005 THEN
    rProcessCapability_Cp := (rUpperSpecLimit_USL - rLowerSpecLimit_LSL) / (6.0 * rSpcStdDev);
    
    (* Cpk = Min( (USL - Mean) / (3*sigma), (Mean - LSL) / (3*sigma) ) *)
    rSpcUpperDelta := (rUpperSpecLimit_USL - rSpcMean) / (3.0 * rSpcStdDev);
    rSpcLowerDelta := (rSpcMean - rLowerSpecLimit_LSL) / (3.0 * rSpcStdDev);
    IF rSpcUpperDelta < rSpcLowerDelta THEN
        rProcessCapability_Cpk := rSpcUpperDelta;
    ELSE
        rProcessCapability_Cpk := rSpcLowerDelta;
    END_IF;
ELSE
    rProcessCapability_Cp := 2.50; (* Perfect capability default *)
    rProcessCapability_Cpk := 2.50;
END_IF;

(* --- 3. Discrete Fourier Transform (DFT) Harmonic Decomposition --- *)
(* Decomposes 360-sector profile into fundamental mechanical harmonic modes:       *)
(* H1: 1st Harmonic = Bubble ovality / non-circular haul-off collapsing roll angle  *)
(* H2: 2nd Harmonic = Die spiral mandrel gap eccentricity / die tilt               *)
(* H3: 3rd Harmonic = Air ring cooling inlet ports aerodynamic impingement          *)
(* H4: 4th Harmonic = IBC internal cage diffuser support post aeromarks            *)
rHarmonicReal1 := 0.0;
rHarmonicImag1 := 0.0;
rHarmonicReal2 := 0.0;
rHarmonicImag2 := 0.0;
rHarmonicReal3 := 0.0;
rHarmonicImag3 := 0.0;
rHarmonicReal4 := 0.0;
rHarmonicImag4 := 0.0;

FOR nSectorIdx := 1 TO 360 DO
    rThetaSectorRad := INT_TO_REAL(nSectorIdx) * (6.2831853 / 360.0); (* 2 * PI * s / 360 *)
    
    (* 1st Harmonic Projection *)
    rHarmonicReal1 := rHarmonicReal1 + ((aCircularThicknessHistory[nSectorIdx] - rSpcMean) * COS(rThetaSectorRad));
    rHarmonicImag1 := rHarmonicImag1 + ((aCircularThicknessHistory[nSectorIdx] - rSpcMean) * SIN(rThetaSectorRad));
    
    (* 2nd Harmonic Projection *)
    rHarmonicReal2 := rHarmonicReal2 + ((aCircularThicknessHistory[nSectorIdx] - rSpcMean) * COS(2.0 * rThetaSectorRad));
    rHarmonicImag2 := rHarmonicImag2 + ((aCircularThicknessHistory[nSectorIdx] - rSpcMean) * SIN(2.0 * rThetaSectorRad));
    
    (* 3rd Harmonic Projection *)
    rHarmonicReal3 := rHarmonicReal3 + ((aCircularThicknessHistory[nSectorIdx] - rSpcMean) * COS(3.0 * rThetaSectorRad));
    rHarmonicImag3 := rHarmonicImag3 + ((aCircularThicknessHistory[nSectorIdx] - rSpcMean) * SIN(3.0 * rThetaSectorRad));
    
    (* 4th Harmonic Projection *)
    rHarmonicReal4 := rHarmonicReal4 + ((aCircularThicknessHistory[nSectorIdx] - rSpcMean) * COS(4.0 * rThetaSectorRad));
    rHarmonicImag4 := rHarmonicImag4 + ((aCircularThicknessHistory[nSectorIdx] - rSpcMean) * SIN(4.0 * rThetaSectorRad));
END_FOR;

(* Normalize DFT Amplitudes *)
rHarmonic1_Ovality_um := (2.0 / 360.0) * SQRT((rHarmonicReal1 * rHarmonicReal1) + (rHarmonicImag1 * rHarmonicImag1));
rHarmonic2_DieEccentricity_um := (2.0 / 360.0) * SQRT((rHarmonicReal2 * rHarmonicReal2) + (rHarmonicImag2 * rHarmonicImag2));
rHarmonic3_BlowerVane_um := (2.0 / 360.0) * SQRT((rHarmonicReal3 * rHarmonicReal3) + (rHarmonicImag3 * rHarmonicImag3));
rHarmonic4_IBC_Port_um := (2.0 / 360.0) * SQRT((rHarmonicReal4 * rHarmonicReal4) + (rHarmonicImag4 * rHarmonicImag4));

(* --- 4. Resin Mass Totalizer & Continuous OEE Calculation Engine --- *)
rResinTotalizer_MassInc_kg := (rTotalThroughputActual_kg_h / 3600.0) * rTaskCycleSec;
rTotalResinConsumed_kg := rTotalResinConsumed_kg + rResinTotalizer_MassInc_kg;

rTotalRuntimeSeconds := rTotalRuntimeSeconds + rTaskCycleSec;
IF bSystemActive THEN
    rOperatingSeconds := rOperatingSeconds + rTaskCycleSec;
END_IF;
IF bSystemActive AND (dwAlarmWord1 = 16#00000000) AND (dwAlarmWord4 = 16#00000000) AND (rProcessCapability_Cpk >= 1.33) THEN
    rGoodProductionSeconds := rGoodProductionSeconds + rTaskCycleSec;
END_IF;

IF rTotalRuntimeSeconds > 1.0 THEN
    rOEE_Availability_Pct := (rOperatingSeconds / rTotalRuntimeSeconds) * 100.0;
ELSE
    rOEE_Availability_Pct := 100.0;
END_IF;

IF rTotalThroughput_SP > 1.0 THEN
    rOEE_Performance_Pct := (rTotalThroughputActual_kg_h / rTotalThroughput_SP) * 100.0;
ELSE
    rOEE_Performance_Pct := 100.0;
END_IF;

IF rOperatingSeconds > 1.0 THEN
    rOEE_Quality_Pct := (rGoodProductionSeconds / rOperatingSeconds) * 100.0;
ELSE
    rOEE_Quality_Pct := 100.0;
END_IF;

rOEE_Composite_Pct := (rOEE_Availability_Pct * rOEE_Performance_Pct * rOEE_Quality_Pct) / 10000.0;

(* --- 5. Telemetry Packing & Quality Out-of-Spec Latches (dwAlarmWord8) --- *)
IF rProcessCapability_Cpk < 1.33 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Bit 0: Process Cpk Sub-optimal (< 1.33) *)
ELSE
    dwAlarmWord8 := dwAlarmWord8 AND 16#FFFFFFFE;
END_IF;

IF rProfile_2Sigma_Pct > 3.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Bit 1: Profile 2-Sigma Out of Spec (> 3.0%) *)
ELSE
    dwAlarmWord8 := dwAlarmWord8 AND 16#FFFFFFFD;
END_IF;

IF rProfile_Range_um > 3.5 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Bit 2: Peak-to-Peak Thickness Range High *)
ELSE
    dwAlarmWord8 := dwAlarmWord8 AND 16#FFFFFFFB;
END_IF;

IF rHarmonic1_Ovality_um > 1.5 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; (* Bit 3: Excessive 1st Harmonic Bubble Ovality *)
ELSE
    dwAlarmWord8 := dwAlarmWord8 AND 16#FFFFFFF7;
END_IF;

IF rHarmonic2_DieEccentricity_um > 1.0 THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; (* Bit 4: Excessive 2nd Harmonic Die Eccentricity *)
ELSE
    dwAlarmWord8 := dwAlarmWord8 AND 16#FFFFFFEF;
END_IF;

(* Update Status Word 4 with Auxiliary Line Health *)
dwStatusWord4 := 16#00000000;
IF bEmergencyStopOk THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bSafetyGatesClosed THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bSystemReady THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bSystemActive THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF rProfile_2Sigma_Pct < 1.5 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Ultra-tight tolerance *)
IF rProcessCapability_Cpk >= 1.67 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF; (* Six Sigma Quality *)

(* Update High-Resolution Diagnostics dwDiagnosticWord1..4 *)
dwDiagnosticWord1 := REAL_TO_DWORD(rProfile_2Sigma_Pct * 1000.0);
dwDiagnosticWord2 := REAL_TO_DWORD(rProcessCapability_Cpk * 1000.0);
dwDiagnosticWord3 := REAL_TO_DWORD(rOEE_Composite_Pct * 100.0);
dwDiagnosticWord4 := REAL_TO_DWORD(rTotalResinConsumed_kg);

END_FUNCTION_BLOCK