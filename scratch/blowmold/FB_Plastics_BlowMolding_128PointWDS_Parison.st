FUNCTION_BLOCK FB_Plastics_BlowMolding_128PointWDS_Parison
(* ========================================================================================= *)
(* Domain : Plastics & Polymer Processing                                                   *)
(* System : Automated 128-Point Dynamic Parison Wall Thickness Extrusion Blow Molding Machine*)
(*          Multi-Layer Automotive HDPE Fuel Tanks & 220-Liter Chemical Drums               *)
(*          - Dual-Station Shuttling Mold Platens (2,500 kN Hydraulic Toggling Clamping)     *)
(*          - High-Response Radial Electro-Hydraulic Servo Tooling Die Mandrel Actuator     *)
(*            (< 8 ms Dynamic Frequency Response, 128-Point Axial WDS & Radial RDS Profiling)*)
(*          - First-Principles Non-Newtonian Polymer Parison Extrusion Sag & Viscoelastic   *)
(*            Die Swell Observer (K-BKZ Viscoelastic Memory, Tanner Swell, Drawdown Sag)    *)
(*          - Multi-Stage Internal Blow Air Pressure Profiling (Low-Pressure Pre-Blow,      *)
(*            12.0 bar Main Expansion, Bottom Calibration Needle, Chilled N2 Cryo Purge)   *)
(*          - Mold Cavity Rapid Conformal Cooling Energy Balance & Solidification Tracking  *)
(* Architecture : IEC 61131-3 Production-Grade Cyber-Physical Control Block                 *)
(* ========================================================================================= *)

VAR_INPUT
    (* --- TMR SENSOR TRIAD 1: DIE MANDREL SERVO TOOLING LVDT TRANSDUCERS [mm] --- *)
    rMandrelPos_LVDT_ChA             : REAL;    (* Mandrel core tooling linear servo LVDT position channel A [mm] *)
    rMandrelPos_LVDT_ChB             : REAL;    (* Mandrel core tooling linear servo LVDT position channel B [mm] *)
    rMandrelPos_LVDT_ChC             : REAL;    (* Mandrel core tooling linear servo LVDT position channel C [mm] *)
    rMandrelPos_Raw_ChA_Volts        : REAL;    (* LVDT transducer channel A raw demodulated signal [V] *)
    rMandrelPos_Raw_ChB_Volts        : REAL;    (* LVDT transducer channel B raw demodulated signal [V] *)
    rMandrelPos_Raw_ChC_Volts        : REAL;    (* LVDT transducer channel C raw demodulated signal [V] *)

    (* --- TMR SENSOR TRIAD 2: ACCUMULATOR HEAD MELT PRESSURE TRANSMITTERS [bar] --- *)
    rDieMeltPress_ChA                : REAL;    (* Accumulator extrusion head melt pressure transducer channel A [bar] *)
    rDieMeltPress_ChB                : REAL;    (* Accumulator extrusion head melt pressure transducer channel B [bar] *)
    rDieMeltPress_ChC                : REAL;    (* Accumulator extrusion head melt pressure transducer channel C [bar] *)
    rDieMeltPress_Raw_ChA_mA         : REAL;    (* Melt pressure transmitter channel A raw analog loop current [mA] *)
    rDieMeltPress_Raw_ChB_mA         : REAL;    (* Melt pressure transmitter channel B raw analog loop current [mA] *)
    rDieMeltPress_Raw_ChC_mA         : REAL;    (* Melt pressure transmitter channel C raw analog loop current [mA] *)

    (* --- TMR SENSOR TRIAD 3: MOLD CAVITY INTERNAL BLOW PRESSURE TRANSDUCERS [bar] --- *)
    rBlowNeedlePress_ChA             : REAL;    (* Mold cavity internal expansion blow needle pressure channel A [bar] *)
    rBlowNeedlePress_ChB             : REAL;    (* Mold cavity internal expansion blow needle pressure channel B [bar] *)
    rBlowNeedlePress_ChC             : REAL;    (* Mold cavity internal expansion blow needle pressure channel C [bar] *)
    rBlowNeedlePress_Raw_ChA_mA      : REAL;    (* Blow pressure transducer channel A raw loop current [mA] *)
    rBlowNeedlePress_Raw_ChB_mA      : REAL;    (* Blow pressure transducer channel B raw loop current [mA] *)
    rBlowNeedlePress_Raw_ChC_mA      : REAL;    (* Blow pressure transducer channel C raw loop current [mA] *)

    (* --- TMR SENSOR TRIAD 4: MOLD PLATEN CLAMPING TOGGLE TONNAGE STRAIN GAUGE LOAD CELLS [kN] --- *)
    rClampTonnage_ChA                : REAL;    (* Mold clamping hydraulic toggle strain load cell triad channel A [kN] *)
    rClampTonnage_ChB                : REAL;    (* Mold clamping hydraulic toggle strain load cell triad channel B [kN] *)
    rClampTonnage_ChC                : REAL;    (* Mold clamping hydraulic toggle strain load cell triad channel C [kN] *)
    rClampTonnage_Raw_ChA_mV         : REAL;    (* Tie-bar strain gauge bridge channel A raw differential [mV] *)
    rClampTonnage_Raw_ChB_mV         : REAL;    (* Tie-bar strain gauge bridge channel B raw differential [mV] *)
    rClampTonnage_Raw_ChC_mV         : REAL;    (* Tie-bar strain gauge bridge channel C raw differential [mV] *)

    (* --- TMR SENSOR TRIAD 5: MOLD CONFORMAL COOLING DIFFERENTIAL TEMPERATURE SENSORS [deg C] --- *)
    rMoldCoolDeltaT_ChA              : REAL;    (* Mold conformal cooling circuit supply/return delta temperature channel A [deg C] *)
    rMoldCoolDeltaT_ChB              : REAL;    (* Mold conformal cooling circuit supply/return delta temperature channel B [deg C] *)
    rMoldCoolDeltaT_ChC              : REAL;    (* Mold conformal cooling circuit supply/return delta temperature channel C [deg C] *)

    (* --- TMR SENSOR TRIAD 6: PARISON OPTICAL INFRARED LASER CURTAIN SAG LENGTH [mm] --- *)
    rParisonSagLen_ChA               : REAL;    (* Parison extrusion optical laser curtain sag length channel A [mm] *)
    rParisonSagLen_ChB               : REAL;    (* Parison extrusion optical laser curtain sag length channel B [mm] *)
    rParisonSagLen_ChC               : REAL;    (* Parison extrusion optical laser curtain sag length channel C [mm] *)

    (* --- MULTI-LAYER CO-EXTRUSION DRIVES: SPEEDS, CURRENTS, TORQUES & PRESSURES --- *)
    rExtruderSpeed_MainHDPE          : REAL;    (* Virgin HDPE main structural layer extruder screw speed [rpm] *)
    rExtruderSpeed_EVOH              : REAL;    (* EVOH high-barrier permeation layer satellite extruder speed [rpm] *)
    rExtruderSpeed_Adhesive          : REAL;    (* Modified polyolefin tie adhesive layer extruder speed [rpm] *)
    rExtruderSpeed_Regrind           : REAL;    (* PCR industrial regrind structural layer extruder speed [rpm] *)
    rExtruderCurrent_MainHDPE        : REAL;    (* Main HDPE extruder AC inverter drive motor load current [A] *)
    rExtruderCurrent_EVOH            : REAL;    (* EVOH satellite extruder inverter drive motor load current [A] *)
    rExtruderCurrent_Adhesive        : REAL;    (* Adhesive satellite extruder inverter drive motor load current [A] *)
    rExtruderCurrent_Regrind         : REAL;    (* Regrind extruder inverter drive motor load current [A] *)
    rExtruderTorque_MainHDPE         : REAL;    (* Main HDPE extruder screw shaft calculated dynamic torque [Nm] *)
    rExtruderTorque_EVOH             : REAL;    (* EVOH satellite extruder screw shaft calculated dynamic torque [Nm] *)
    rExtruderTorque_Adhesive         : REAL;    (* Adhesive tie layer screw shaft calculated dynamic torque [Nm] *)
    rExtruderTorque_Regrind          : REAL;    (* Regrind core extruder screw shaft calculated dynamic torque [Nm] *)
    rExtruderPress_MainHDPE          : REAL;    (* Main HDPE extruder barrel discharge melt pressure [bar] *)
    rExtruderPress_EVOH              : REAL;    (* EVOH satellite extruder barrel discharge melt pressure [bar] *)
    rExtruderPress_Adhesive          : REAL;    (* Adhesive tie layer extruder barrel discharge melt pressure [bar] *)
    rExtruderPress_Regrind           : REAL;    (* Regrind core extruder barrel discharge melt pressure [bar] *)
    rExtruderMeltTemp_HDPE           : REAL;    (* Main HDPE extruder melt stream immersion pyrometer temp [deg C] *)
    rExtruderMeltTemp_EVOH           : REAL;    (* EVOH satellite melt stream immersion pyrometer temp [deg C] *)
    rExtruderMeltTemp_Adhesive       : REAL;    (* Adhesive tie layer melt stream immersion pyrometer temp [deg C] *)
    rExtruderMeltTemp_Regrind        : REAL;    (* Regrind core melt stream immersion pyrometer temp [deg C] *)
    rTotalThroughput_kg_h            : REAL;    (* Total combined co-extrusion mass flow throughput rate [kg/h] *)

    (* --- EXTRUDER BARREL HEATING ZONE TEMPERATURE SENSORS [deg C] --- *)
    rTemp_Extruder_Z1                : REAL;    (* Extruder feed zone temperature thermocouple 1 [deg C] *)
    rTemp_Extruder_Z2                : REAL;    (* Extruder compression zone temperature thermocouple 2 [deg C] *)
    rTemp_Extruder_Z3                : REAL;    (* Extruder transition zone temperature thermocouple 3 [deg C] *)
    rTemp_Extruder_Z4                : REAL;    (* Extruder metering zone temperature thermocouple 4 [deg C] *)
    rTemp_Extruder_Z5                : REAL;    (* Extruder homogenizing zone temperature thermocouple 5 [deg C] *)
    rTemp_Extruder_Z6                : REAL;    (* Extruder degassing barrel zone temperature thermocouple 6 [deg C] *)
    rTemp_Extruder_Z7                : REAL;    (* Extruder discharge barrel zone temperature thermocouple 7 [deg C] *)
    rTemp_Extruder_Z8                : REAL;    (* Extruder melt pump adaptor zone temperature thermocouple 8 [deg C] *)
    rTemp_DieHead_Z1                 : REAL;    (* Co-extrusion die head distribution manifold zone 1 [deg C] *)
    rTemp_DieHead_Z2                 : REAL;    (* Co-extrusion die head spiral mandrel distribution zone 2 [deg C] *)
    rTemp_DieHead_Z3                 : REAL;    (* Accumulator reservoir upper chamber heating zone 3 [deg C] *)
    rTemp_DieHead_Z4                 : REAL;    (* Accumulator reservoir lower chamber heating zone 4 [deg C] *)
    rTemp_DieHead_Z5                 : REAL;    (* Die head flow convergence neck zone 5 [deg C] *)
    rTemp_DieHead_Z6                 : REAL;    (* Die tooling upper body heating zone 6 [deg C] *)
    rTemp_DieHead_Z7                 : REAL;    (* Die tooling lower body heating zone 7 [deg C] *)
    rTemp_DieHead_Z8                 : REAL;    (* Dynamic exit die lip annular heating band zone 8 [deg C] *)

    (* --- DUAL-STATION SHUTTLING MOLD PLATEN POSITION & VELOCITY FEEDBACK --- *)
    rPlatenStation1_Pos_mm           : REAL;    (* Shuttling platen station 1 optical linear absolute position [mm] *)
    rPlatenStation2_Pos_mm           : REAL;    (* Shuttling platen station 2 optical linear absolute position [mm] *)
    rPlatenStation1_Velocity_m_s     : REAL;    (* Shuttling carriage station 1 linear traverse velocity [m/s] *)
    rPlatenStation2_Velocity_m_s     : REAL;    (* Shuttling carriage station 2 linear traverse velocity [m/s] *)
    rPlaten_TiltError_mm             : REAL;    (* Moving platen parallelism angular tilt deviation error [mm] *)
    rTieBar_Strain_Ch1_um            : REAL;    (* Platen tie-bar 1 column dynamic elongation strain gauge [um] *)
    rTieBar_Strain_Ch2_um            : REAL;    (* Platen tie-bar 2 column dynamic elongation strain gauge [um] *)
    rTieBar_Strain_Ch3_um            : REAL;    (* Platen tie-bar 3 column dynamic elongation strain gauge [um] *)
    rTieBar_Strain_Ch4_um            : REAL;    (* Platen tie-bar 4 column dynamic elongation strain gauge [um] *)

    (* --- RADIAL WALL DISTRIBUTION SYSTEM (PWDS / RDS) 4-QUADRANT SENSORS [um] --- *)
    rRDS_North_Pos_um                : REAL;    (* Dynamic radial flexible ring servo actuator North position [um] *)
    rRDS_South_Pos_um                : REAL;    (* Dynamic radial flexible ring servo actuator South position [um] *)
    rRDS_East_Pos_um                 : REAL;    (* Dynamic radial flexible ring servo actuator East position [um] *)
    rRDS_West_Pos_um                 : REAL;    (* Dynamic radial flexible ring servo actuator West position [um] *)

    (* --- ACCUMULATOR HEAD HYDRAULIC DISCHARGE RAM SENSORS --- *)
    rAccumulator_RamPos_mm           : REAL;    (* Accumulator melt push-out ram linear position transducer [mm] *)
    rAccumulator_RamSpeed_mm_s       : REAL;    (* Accumulator melt push-out ram injection discharge speed [mm/s] *)
    rAccumulator_HydPress_bar        : REAL;    (* Accumulator hydraulic discharge cylinder drive pressure [bar] *)
    rBlowPin_Pos_mm                  : REAL;    (* Bottom calibration needle carriage linear position [mm] *)
    rBlowPin_Velocity_mm_s           : REAL;    (* Bottom calibration needle insertion traverse velocity [mm/s] *)
    rBlowPin_HydPress_bar            : REAL;    (* Bottom calibration needle drive hydraulic cylinder pressure [bar] *)

    (* --- CHILLED NITROGEN PURGE & MOLD CONFORMAL COOLING FLUID SENSORS --- *)
    rN2_PurgeFlow_Nm3_h              : REAL;    (* Cryogenic nitrogen internal cavity purge mass flow rate [m3/h] *)
    rN2_PurgeTemp_degC               : REAL;    (* Cryogenic nitrogen injection supply fluid temperature [deg C] *)
    rN2_SupplyPress_bar              : REAL;    (* Cryogenic nitrogen liquid dewar regulated supply pressure [bar] *)
    rExhaust_FlowRate_Nm3_h          : REAL;    (* Mold cavity decompression exhaust gas volumetric flow [m3/h] *)
    rMoldCool_InletPress_bar         : REAL;    (* Chilled mold conformal cooling water inlet supply pressure [bar] *)
    rMoldCool_OutletPress_bar        : REAL;    (* Chilled mold conformal cooling water return discharge pressure [bar] *)
    rMoldCool_InletTemp_degC         : REAL;    (* Chilled mold conformal cooling water supply temperature [deg C] *)
    rMoldCool_OutletTemp_degC        : REAL;    (* Chilled mold conformal cooling water return temperature [deg C] *)
    rMoldCool_TotalFlow_l_min        : REAL;    (* Mold conformal cooling circuit total circulating flow rate [l/min] *)
    rMoldCool_CavityA_Flow_l_min     : REAL;    (* Station mold cavity half A conformal cooling flow rate [l/min] *)
    rMoldCool_CavityB_Flow_l_min     : REAL;    (* Station mold cavity half B conformal cooling flow rate [l/min] *)
    rMoldCool_Zone1_Temp_degC        : REAL;    (* Conformal cooling circuit pinch area cooling temperature [deg C] *)
    rMoldCool_Zone2_Temp_degC        : REAL;    (* Conformal cooling circuit neck finish area temperature [deg C] *)
    rMoldCool_Zone3_Temp_degC        : REAL;    (* Conformal cooling circuit main body shell temperature [deg C] *)
    rMoldCool_Zone4_Temp_degC        : REAL;    (* Conformal cooling circuit bottom corner pocket temperature [deg C] *)
    rMoldCool_Zone1_Flow_l_min       : REAL;    (* Conformal cooling circuit pinch area flow volume [l/min] *)
    rMoldCool_Zone2_Flow_l_min       : REAL;    (* Conformal cooling circuit neck finish area flow volume [l/min] *)
    rMoldCool_Zone3_Flow_l_min       : REAL;    (* Conformal cooling circuit main body shell flow volume [l/min] *)
    rMoldCool_Zone4_Flow_l_min       : REAL;    (* Conformal cooling circuit bottom corner pocket flow volume [l/min] *)

    (* --- HYDRAULIC POWER UNIT (HPU) & AUXILIARY MEDIA UTILITIES --- *)
    rHPU_SystemPress_bar             : REAL;    (* Main hydraulic power unit system delivery supply pressure [bar] *)
    rHPU_OilTemp_degC                : REAL;    (* Main hydraulic reservoir fluid bulk operating temperature [deg C] *)
    rHPU_FilterDiffPress_bar         : REAL;    (* Hydraulic proportional valve block return filter differential [bar] *)
    rHPU_PumpFlow_l_min              : REAL;    (* Variable displacement hydraulic piston pump discharge flow [l/min] *)
    rHPU_Accumulator_Press_bar       : REAL;    (* Nitrogen bladder high-pressure hydraulic boost accumulator [bar] *)
    rPlantAir_Press_bar              : REAL;    (* Factory main pneumatic header supply compressed air pressure [bar] *)
    rPlantAir_Flow_m3_h              : REAL;    (* Factory pneumatic consumption instantaneous flow rate [m3/h] *)
    rN2Tank_Level_pct                : REAL;    (* Bulk liquid nitrogen vacuum insulated cryogenic tank level [%] *)

    (* --- DISCRETE OPERATOR & INTERLOCK COMMAND SIGNALS --- *)
    bStartCommand                    : BOOL;    (* Master production cycle initiation push button command [bool] *)
    bStopCommand                     : BOOL;    (* Normal controlled cycle sequence stop push button command [bool] *)
    bResetCommand                    : BOOL;    (* Master process fault acknowledgment and alarm reset command [bool] *)
    bAutoModeSelected                : BOOL;    (* Plant supervisory automatic production mode selector switch [bool] *)
    bManualModeSelected              : BOOL;    (* Maintenance manual setup and dry run selector switch [bool] *)
    bSingleCycleSelected             : BOOL;    (* Single machine cycle inspection mode selector switch [bool] *)
    bMoldFullyOpenLimit              : BOOL;    (* Mold clamping carriage full open stroke inductive proximity switch [bool] *)
    bMoldLowPressureCloseLimit       : BOOL;    (* Mold low-pressure mold protection deceleration position switch [bool] *)
    bMoldTonnageLockedLimit          : BOOL;    (* Hydraulic toggle mechanical lockup over-center limit switch [bool] *)
    bBlowPinInPositionLimit          : BOOL;    (* Bottom calibration needle fully advanced in-position switch [bool] *)
    bBlowPinRetractedLimit           : BOOL;    (* Bottom calibration needle fully retracted home switch [bool] *)
    bRobotGripperClosed              : BOOL;    (* 6-Axis extraction robot end-of-arm tooling part clamp switch [bool] *)
    bRobotPartExtracted              : BOOL;    (* 6-Axis robot container part clear of mold envelope switch [bool] *)
    bTrimmerPunchInHome              : BOOL;    (* Hydraulic flash trimming rotary press home position switch [bool] *)
    bTrimmerPunchEndLimit            : BOOL;    (* Hydraulic flash trimming press shear bottom stroke limit switch [bool] *)
    rTrimmerPunchForce_kN            : REAL;    (* Flash trimming hydraulic shear cylinder dynamic cutting force [kN] *)
    bSafetyGate_ChA                  : BOOL;    (* Dual-channel perimeter safety interlock gate circuit channel A [bool] *)
    bSafetyGate_ChB                  : BOOL;    (* Dual-channel perimeter safety interlock gate circuit channel B [bool] *)
    bEStop_ChA                       : BOOL;    (* Master dual-channel emergency stop circuit contact channel A [bool] *)
    bEStop_ChB                       : BOOL;    (* Master dual-channel emergency stop circuit contact channel B [bool] *)
    bLightCurtain_ChA                : BOOL;    (* Optical safety light curtain guard on mold shuttle path channel A [bool] *)
    bLightCurtain_ChB                : BOOL;    (* Optical safety light curtain guard on mold shuttle path channel B [bool] *)
    bAntiDropPawl_Engaged            : BOOL;    (* Mold carriage mechanical anti-drop drop-away safety pawl locked [bool] *)
    bExtruderSTO_Healthy             : BOOL;    (* Extruder variable frequency drive Safe Torque Off circuit healthy [bool] *)
    rScanTime_ms                     : REAL;    (* Deterministic PLC execution task scan cycle duration [ms] *)
END_VAR

VAR_OUTPUT
    (* --- HIGH-RESPONSE RADIAL & AXIAL SERVO TOOLING ACTUATOR SIGNALS --- *)
    rWDS_ServoCommand_mA             : REAL;    (* Axial mandrel servo valve high-frequency torque motor coil current [mA] *)
    rWDS_DieGapSet_mm                : REAL;    (* Calculated instantaneous mechanical die lip clearance gap setpoint [mm] *)
    rRDS_North_Cmd_mA                : REAL;    (* Dynamic radial flexible ring servo actuator North coil command [mA] *)
    rRDS_South_Cmd_mA                : REAL;    (* Dynamic radial flexible ring servo actuator South coil command [mA] *)
    rRDS_East_Cmd_mA                 : REAL;    (* Dynamic radial flexible ring servo actuator East coil command [mA] *)
    rRDS_West_Cmd_mA                 : REAL;    (* Dynamic radial flexible ring servo actuator West coil command [mA] *)

    (* --- MULTI-LAYER CO-EXTRUSION DRIVES SPEED SETPOINT OUTPUTS [rpm] --- *)
    rExtruderSpeedCmd_MainHDPE       : REAL;    (* Virgin HDPE main structural layer screw inverter speed reference [rpm] *)
    rExtruderSpeedCmd_EVOH           : REAL;    (* EVOH barrier satellite extruder screw inverter speed reference [rpm] *)
    rExtruderSpeedCmd_Adhesive       : REAL;    (* Adhesive tie layer satellite extruder screw inverter speed reference [rpm] *)
    rExtruderSpeedCmd_Regrind        : REAL;    (* Regrind core layer extruder screw inverter speed reference [rpm] *)
    bExtrudersSynchronized           : BOOL;    (* Multi-layer co-extrusion screw speed and layer ratio lock confirmed [bool] *)

    (* --- HYDRAULIC ACCUMULATOR DISCHARGE & MOLD CLAMPING PROPORTIONAL VALVES --- *)
    rAccumulator_DischargeValve_pct  : REAL;    (* Accumulator hydraulic push-out ram proportional valve control [%] *)
    rMoldFastCloseValve_pct          : REAL;    (* Mold shuttling moving platen rapid traverse proportional valve [%] *)
    rMoldLockupPressureCmd_bar       : REAL;    (* Hydraulic clamping cylinder 2,500 kN high-pressure lockup valve [bar] *)
    rMoldProportionalOpenValve_pct   : REAL;    (* Mold platen opening proportional deceleration discharge valve [%] *)
    rClampTonnageSet_kN              : REAL;    (* Calibrated mechanical toggle clamp locking tonnage target [kN] *)

    (* --- MULTI-STAGE INTERNAL BLOW AIR & CRYOGENIC NITROGEN SERVO VALVES --- *)
    bBlowPinInsertCmd                : BOOL;    (* Bottom calibration needle advance hydraulic directional solenoid [bool] *)
    bBlowPinRetractCmd               : BOOL;    (* Bottom calibration needle retract hydraulic directional solenoid [bool] *)
    bPreBlowValveCmd                 : BOOL;    (* Low-pressure preliminary shaping parison blow air solenoid [bool] *)
    rPreBlowValve_PressSet_bar       : REAL;    (* Low-pressure preliminary shaping blow air servo regulator setpoint [bar] *)
    bMainBlowValveCmd                : BOOL;    (* High-pressure main expansion blow air servo directional valve [bool] *)
    rMainBlowValve_PressSet_bar      : REAL;    (* High-pressure 12.0 bar main expansion blow air servo regulator setpoint [bar] *)
    bBottomNeedleBlowCmd             : BOOL;    (* Bottom calibration needle high-pressure internal air expansion valve [bool] *)
    rBottomNeedle_PressSet_bar       : REAL;    (* Bottom calibration needle proportional pressure setpoint [bar] *)
    rCryoCirculationValve_pct        : REAL;    (* Chilled cryogenic nitrogen internal circulation proportional valve [%] *)
    rCryoSupplyValve_pct             : REAL;    (* Liquid nitrogen dewar sub-cooling vaporizer proportioning valve [%] *)
    bExhaustVentValveCmd             : BOOL;    (* High-volume quick exhaust de-airing depressurization dump valve [bool] *)
    rExhaustBleedValve_pct           : REAL;    (* Controlled decompression back-pressure proportional bleed valve [%] *)

    (* --- MOLD CONFORMAL COOLING BALANCING PROPORTIONAL VALVES [%] --- *)
    rMoldCooling_ProportionalValve_pct: REAL;   (* Main mold conformal cooling water proportioning flow control valve [%] *)
    rMoldCooling_ChillerBypassValve_pct: REAL;  (* Chilled mold water recirculating thermal bypass blend valve [%] *)

    (* --- ROBOTICS & ROTARY FLASH TRIMMING ACTUATOR HANDSHAKES --- *)
    bRobotExtractPermissive          : BOOL;    (* Safety permissive handshake for 6-axis robot part extraction [bool] *)
    bRobotStartSequenceCmd           : BOOL;    (* Trigger command to 6-axis robot for part demolding sequence [bool] *)
    bTrimmerCycleStartCmd            : BOOL;    (* Hydraulic flash de-flashing rotary punch trimming cycle initiate [bool] *)
    bScrapConveyorRunCmd             : BOOL;    (* Granulator pinch flash regrind return scrap conveyor motor run [bool] *)

    (* --- ISO 13849-1 CAT 4 PL e / SIL 3 SAFETY OUTPUT COMMANDS --- *)
    bSafetyTripActive                : BOOL;    (* Master safety trip latched safe-state de-energization interlock [bool] *)
    bMagneticGateLockCmd             : BOOL;    (* Perimeter safety enclosure door magnetic solenoid locking command [bool] *)
    bAntiDropPawlRetractCmd          : BOOL;    (* Moving mold platen mechanical anti-drop safety pawl disengage [bool] *)
    bAccumulatorDumpValveCmd         : BOOL;    (* Fail-safe high-pressure hydraulic accumulator safety relief dump [bool] *)
    bExtruderSTO_TripCmd             : BOOL;    (* Dual-channel extruder motor Safe Torque Off de-energization trip [bool] *)

    (* --- 32-BIT PACKED INDUSTRIAL TELEMETRY STATUS REGISTERS --- *)
    dwStatusWord1_Machine            : DWORD;   (* 32-bit machine master operational state and permissive telemetry [bits] *)
    dwStatusWord2_Extruder           : DWORD;   (* 32-bit multi-layer co-extrusion drive and thermal zone status [bits] *)
    dwStatusWord3_Clamping           : DWORD;   (* 32-bit mold clamping platen toggle lock and shuttle station status [bits] *)
    dwStatusWord4_Quality            : DWORD;   (* 32-bit container wall thickness, volume, and SPC pass/fail status [bits] *)

    (* --- ANSI/ISA-18.2 MULTI-TIER ALARM REGISTERS --- *)
    dwAlarmWord1_MeltPressure        : DWORD;   (* 32-bit accumulator head melt pressure HH/H/L/LL trip alarm register [bits] *)
    dwAlarmWord2_BlowPressure        : DWORD;   (* 32-bit cavity internal expansion needle blow pressure alarm register [bits] *)
    dwAlarmWord3_TempDeviations      : DWORD;   (* 32-bit melt temperature and pinch weld line thermal alarm register [bits] *)
    dwAlarmWord4_QualitySPC          : DWORD;   (* 32-bit wall thickness, EVOH barrier, and volume SPC alarm register [bits] *)
    dwAlarmWord5_HydraulicServo      : DWORD;   (* 32-bit hydraulic clamp tonnage and WDS/PWDS servo alarm register [bits] *)
    dwAlarmWord6_RobotTrimmer        : DWORD;   (* 32-bit extraction robot and de-flashing punch alarm register [bits] *)
    dwAlarmWord7_SensorDiscrepancy   : DWORD;   (* 32-bit 2oo3 TMR sensor channel discrepancy alarm register [bits] *)
    dwAlarmWord8_SystemWarnings      : DWORD;   (* 32-bit cycle time drift and maintenance diagnostic register [bits] *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) & PRODUCTION OEE TOTALIZERS --- *)
    rContainerPartWeight_g           : REAL;    (* In-line weighing scale post-trimmed blown container part weight [g] *)
    rContainerVolume_Calculated_L    : REAL;    (* Internal gas displacement calculated container fluid volume [L] *)
    rMinWallThickness_Measured_mm    : REAL;    (* Real-time ultrasonic pinch weld wall thickness measurement [mm] *)
    rWallThickness_Cpk               : REAL;    (* Statistical process capability index Cpk for parison wall thickness [index] *)
    rPartWeight_Cpk                  : REAL;    (* Statistical process capability index Cpk for blown part net weight [index] *)
    rVolume_Cpk                      : REAL;    (* Statistical process capability index Cpk for blown container volume [index] *)
    rWallThickness_Cp                : REAL;    (* Statistical process capability potential Cp for parison wall thickness [index] *)
    rPartWeight_Cp                   : REAL;    (* Statistical process capability potential Cp for container net weight [index] *)
    rVolume_Cp                       : REAL;    (* Statistical process capability potential Cp for container volume [index] *)
    rCycleTimeCurrent_s              : REAL;    (* Duration of current machine molding cycle from extrude to part drop [s] *)
    udiTotalTanksProduced            : UDINT;   (* Total cumulative acceptable blow molded production containers [count] *)
    udiTotalScrapTanks               : UDINT;   (* Total rejected out-of-specification scrap containers [count] *)
    rOEE_Availability_pct            : REAL;    (* Overall Equipment Effectiveness availability component percentage [%] *)
    rOEE_Performance_pct             : REAL;    (* Overall Equipment Effectiveness machine speed performance percentage [%] *)
    rOEE_Quality_pct                 : REAL;    (* Overall Equipment Effectiveness container quality yield percentage [%] *)
    rOEE_Overall_pct                 : REAL;    (* Overall Equipment Effectiveness aggregate composite KPI percentage [%] *)
END_VAR

VAR
    (* --- SYSTEM INITIALIZATION & PACKML FINITE STATE MACHINE --- *)
    bInitialized                     : BOOL := FALSE; (* First-cycle cold-start initialization latch flag [bool] *)
    ePackMLState                     : INT := 0;      (* Active PackML top-level state index 0..16 [state] *)
    eRequestedState                  : INT := 0;      (* Commanded PackML operational state transition [state] *)
    ePrevState                       : INT := 0;      (* Historical previous PackML operational state [state] *)
    eExecutePhase                    : INT := 1;      (* Active EXECUTE sub-phase blow molding sequence 1..12 [phase] *)
    tStateDwellTimer                 : REAL := 0.0;   (* Dwell elapsed time in current active PackML state [s] *)
    tCycleTimer                      : REAL := 0.0;   (* Cumulative active machine production cycle duration timer [s] *)
    tPhaseDwellTimer                 : REAL := 0.0;   (* Elapsed dwell duration inside current EXECUTE phase [s] *)
    tZeroTareTimer                   : REAL := 0.0;   (* Tooling zero-tare & accumulator pre-fill dwell timer [s] *)
    tParisonExtrudeTimer             : REAL := 0.0;   (* Synchronous 128-point parison extrusion run timer [s] *)
    tOpticalVerifyTimer              : REAL := 0.0;   (* Parison drop optical length verification timer [s] *)
    tPlatenCloseTimer                : REAL := 0.0;   (* Shuttling platen high-speed traverse closing timer [s] *)
    tToggleLockTimer                 : REAL := 0.0;   (* Hydraulic 2,500 kN toggle lockup clamp dwell timer [s] *)
    tPreBlowTimer                    : REAL := 0.0;   (* Low-pressure shaping pre-blow phase dwell timer [s] *)
    tMainBlowTimer                   : REAL := 0.0;   (* High-pressure 12 bar main expansion blow dwell timer [s] *)
    tCoolingDwellTimer               : REAL := 0.0;   (* In-mold polymer solidification cooling dwell timer [s] *)
    tNitrogenPurgeTimer              : REAL := 0.0;   (* Internal cryogenic nitrogen chilling flush timer [s] *)
    tExhaustDecompTimer              : REAL := 0.0;   (* De-airing depressurization exhaust decompression timer [s] *)
    tMoldOpenTimer                   : REAL := 0.0;   (* Proportional mold opening and part stripping timer [s] *)
    tRobotUnloadTimer                : REAL := 0.0;   (* 6-Axis robotic extraction and flash trimming handshake timer [s] *)

    (* --- 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES (x[k+1] = A*x[k] + B*u[k]) --- *)
    mA_Matrix                        : ARRAY[1..8, 1..8] OF REAL; (* Discrete system dynamic state transition matrix [matrix] *)
    mB_Matrix                        : ARRAY[1..8, 1..4] OF REAL; (* Discrete control input coupling matrix [matrix] *)
    mC_Matrix                        : ARRAY[1..8, 1..8] OF REAL; (* Discrete state observation output matrix [matrix] *)
    mD_Matrix                        : ARRAY[1..8, 1..4] OF REAL; (* Discrete direct feedthrough matrix [matrix] *)
    mK_KalmanGain                    : ARRAY[1..8, 1..8] OF REAL; (* Optimal steady-state observer innovation gain matrix [matrix] *)

    (* --- OBSERVER STATE VECTORS --- *)
    (* x1: Parison axial length Lp [mm]                                                     *)
    (* x2: Parison outer diameter swell ratio Bd [%]                                        *)
    (* x3: Parison wall thickness swell ratio Bt [%]                                        *)
    (* x4: Parison gravitational sag draw-down velocity vsag [m/s]                          *)
    (* x5: Accumulator head molten polymer core temperature [deg C]                         *)
    (* x6: Mold cavity internal expansion air pressure Pcav [bar]                           *)
    (* x7: Plastic skin frozen solidification thickness s_solid [mm]                        *)
    (* x8: Mold conformal cooling heat flux extraction density [kW/m2]                      *)
    aX_State                         : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector [vector] *)
    aX_Pred                          : ARRAY[1..8] OF REAL;       (* A-priori projected state vector [vector] *)
    aY_Output                        : ARRAY[1..8] OF REAL;       (* Modeled measurement output vector [vector] *)
    aX_Error                         : ARRAY[1..8] OF REAL;       (* Observer measurement innovation error vector [vector] *)
    aY_Measured                      : ARRAY[1..8] OF REAL;       (* Filtered sensor measurement vector [vector] *)

    (* --- RECEDING-HORIZON MPC OPTIMIZATION MATRICES & TRAJECTORIES (N=8) --- *)
    mQ_StateWeight                   : ARRAY[1..8, 1..8] OF REAL; (* Quadratic state tracking error penalty matrix [matrix] *)
    mR_ActuatorWeight                : ARRAY[1..4, 1..4] OF REAL; (* Quadratic actuator movement penalty matrix [matrix] *)
    mP_TerminalWeight                : ARRAY[1..8, 1..8] OF REAL; (* Riccati terminal state cost penalty matrix [matrix] *)
    aX_Traj                          : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward state trajectory over horizon [vector] *)
    aLambda_Costate                  : ARRAY[0..8, 1..8] OF REAL; (* Unrolled backward adjoint costate multipliers [vector] *)
    aGrad_U                          : ARRAY[0..7, 1..4] OF REAL; (* Control cost gradient vector over horizon [vector] *)
    aU_Traj                          : ARRAY[0..7, 1..4] OF REAL; (* Control move prediction trajectory over horizon [vector] *)
    aX_Reference                     : ARRAY[1..8] OF REAL;       (* Target setpoint reference state vector [vector] *)
    aU_Reference                     : ARRAY[1..4] OF REAL;       (* Nominal feedforward control input vector [vector] *)
    rMPC_AlphaLearningRate           : REAL := 0.015;             (* Projected gradient descent step size alpha [ratio] *)

    (* --- 128-POINT DYNAMIC PARISON WALL THICKNESS ARRAYS (WDS/PWDS) --- *)
    aParisonWDS_SetProfile           : ARRAY[1..128] OF REAL;    (* Axial mandrel gap setpoint program [mm] *)
    aParisonPWDS_RadialProfile       : ARRAY[1..128] OF REAL;    (* Dynamic radial flexible ring program [%] *)
    aParisonActualProfile            : ARRAY[1..128] OF REAL;    (* Measured post-blow tank wall profile [mm] *)
    aParisonThicknessVariance        : ARRAY[1..128] OF REAL;    (* Local wall thickness variance buffer [mm2] *)
    aParisonProfile_Optic_mm         : ARRAY[1..128] OF REAL;    (* In-line optical laser curtain measured thickness [mm] *)
    aParisonProfile_DieGap_mm        : ARRAY[1..128] OF REAL;    (* Calculated mechanical die lip opening profile [mm] *)
    aParisonProfile_SwellCorr_Factor : ARRAY[1..128] OF REAL;    (* Viscoelastic swell non-linear compensation factor [factor] *)
    aParisonProfile_SagComp_Time_ms  : ARRAY[1..128] OF REAL;    (* Gravitational sag drawdown dwell correction [ms] *)
    nProfileProgramIndex             : INT := 1;                 (* Active interpolator profile point index 1..128 [index] *)
    rProfileInterpolationFraction    : REAL := 0.0;              (* Fractional position between profile points 0..1 [fraction] *)

    (* --- ACTUATOR SATURATION CONSTRAINTS & SLEW LIMITERS --- *)
    rWDS_MinGap_mm                   : REAL := 0.50;  (* Minimum die mandrel mechanical gap [mm] *)
    rWDS_MaxGap_mm                   : REAL := 12.00; (* Maximum die mandrel mechanical gap [mm] *)
    rWDS_MaxSlewRate_mm_s            : REAL := 85.00; (* Mandrel servo maximum velocity slew rate [mm/s] *)
    rPWDS_Min_pct                    : REAL := -35.0; (* Maximum radial flexible ring contraction [%] *)
    rPWDS_Max_pct                    : REAL := 35.0;  (* Maximum radial flexible ring dilation [%] *)
    rPWDS_MaxSlewRate_pct_s          : REAL := 120.0; (* Radial servo maximum velocity slew rate [%/s] *)
    rBlowPress_Min_bar               : REAL := 0.00;  (* Minimum needle blow air pressure [bar] *)
    rBlowPress_Max_bar               : REAL := 14.00; (* Maximum needle blow air pressure [bar] *)
    rCryoFlow_Min_pct                : REAL := 0.00;  (* Minimum cryogenic cooling proportioning flow [%] *)
    rCryoFlow_Max_pct                : REAL := 100.0; (* Maximum cryogenic cooling proportioning flow [%] *)
    rWDS_PrevCommand_mm              : REAL := 2.50;  (* Previous scan WDS command for slew limiting [mm] *)
    rPWDS_PrevCommand_pct            : REAL := 0.00;  (* Previous scan PWDS command for slew limiting [%] *)
    rBlowPress_PrevCommand_bar       : REAL := 0.00;  (* Previous scan blow pressure for slew limiting [bar] *)
    rCryoFlow_PrevCommand_pct        : REAL := 0.00;  (* Previous scan cryo valve command for slew limiting [%] *)

    (* --- TMR 2oo3 SENSOR VOTING STRUCTURES, DISCREPANCY TIMERS & DEGRADED FLAGS --- *)
    rVoted_MandrelPos_mm             : REAL := 0.0;   (* 2oo3 Voted mandrel core LVDT position [mm] *)
    rVoted_DieMeltPress_bar          : REAL := 0.0;   (* 2oo3 Voted accumulator head melt pressure [bar] *)
    rVoted_BlowNeedlePress_bar       : REAL := 0.0;   (* 2oo3 Voted in-mold needle blow pressure [bar] *)
    rVoted_ClampTonnage_kN           : REAL := 0.0;   (* 2oo3 Voted toggle clamp tonnage load [kN] *)
    rVoted_MoldCoolDeltaT_degC       : REAL := 0.0;   (* 2oo3 Voted mold cooling water delta T [deg C] *)
    rVoted_ParisonSagLen_mm          : REAL := 0.0;   (* 2oo3 Voted parison optical sag length [mm] *)
    (* Sensor Discrepancy Timers [s] *)
    tTMR_MandrelPos_DiscrepTimer_s   : REAL := 0.0;   (* Triad 1 mandrel LVDT discrepancy timer [s] *)
    tTMR_DiePress_DiscrepTimer_s     : REAL := 0.0;   (* Triad 2 melt pressure discrepancy timer [s] *)
    tTMR_BlowPress_DiscrepTimer_s    : REAL := 0.0;   (* Triad 3 blow needle pressure discrepancy timer [s] *)
    tTMR_ClampTonn_DiscrepTimer_s    : REAL := 0.0;   (* Triad 4 clamp tonnage discrepancy timer [s] *)
    tTMR_MoldDeltaT_DiscrepTimer_s   : REAL := 0.0;   (* Triad 5 mold cooling delta T discrepancy timer [s] *)
    tTMR_SagLen_DiscrepTimer_s       : REAL := 0.0;   (* Triad 6 parison sag length discrepancy timer [s] *)
    (* Sensor Fault Flags *)
    bTMR_MandrelPos_Fault_ChA        : BOOL := FALSE; (* Triad 1 Channel A faulty [bool] *)
    bTMR_MandrelPos_Fault_ChB        : BOOL := FALSE; (* Triad 1 Channel B faulty [bool] *)
    bTMR_MandrelPos_Fault_ChC        : BOOL := FALSE; (* Triad 1 Channel C faulty [bool] *)
    bTMR_DiePress_Fault_ChA          : BOOL := FALSE; (* Triad 2 Channel A faulty [bool] *)
    bTMR_DiePress_Fault_ChB          : BOOL := FALSE; (* Triad 2 Channel B faulty [bool] *)
    bTMR_DiePress_Fault_ChC          : BOOL := FALSE; (* Triad 2 Channel C faulty [bool] *)
    bTMR_BlowPress_Fault_ChA         : BOOL := FALSE; (* Triad 3 Channel A faulty [bool] *)
    bTMR_BlowPress_Fault_ChB         : BOOL := FALSE; (* Triad 3 Channel B faulty [bool] *)
    bTMR_BlowPress_Fault_ChC         : BOOL := FALSE; (* Triad 3 Channel C faulty [bool] *)
    bTMR_ClampTonn_Fault_ChA         : BOOL := FALSE; (* Triad 4 Channel A faulty [bool] *)
    bTMR_ClampTonn_Fault_ChB         : BOOL := FALSE; (* Triad 4 Channel B faulty [bool] *)
    bTMR_ClampTonn_Fault_ChC         : BOOL := FALSE; (* Triad 4 Channel C faulty [bool] *)
    bTMR_MoldDeltaT_Fault_ChA        : BOOL := FALSE; (* Triad 5 Channel A faulty [bool] *)
    bTMR_MoldDeltaT_Fault_ChB        : BOOL := FALSE; (* Triad 5 Channel B faulty [bool] *)
    bTMR_MoldDeltaT_Fault_ChC        : BOOL := FALSE; (* Triad 5 Channel C faulty [bool] *)
    bTMR_SagLen_Fault_ChA            : BOOL := FALSE; (* Triad 6 Channel A faulty [bool] *)
    bTMR_SagLen_Fault_ChB            : BOOL := FALSE; (* Triad 6 Channel B faulty [bool] *)
    bTMR_SagLen_Fault_ChC            : BOOL := FALSE; (* Triad 6 Channel C faulty [bool] *)
    (* Sensor Bumpless Degradation Mode Flags *)
    bTMR_MandrelPos_Degraded         : BOOL := FALSE; (* Triad 1 operating in 1oo2 degraded mode [bool] *)
    bTMR_DiePress_Degraded           : BOOL := FALSE; (* Triad 2 operating in 1oo2 degraded mode [bool] *)
    bTMR_BlowPress_Degraded          : BOOL := FALSE; (* Triad 3 operating in 1oo2 degraded mode [bool] *)
    bTMR_ClampTonn_Degraded          : BOOL := FALSE; (* Triad 4 operating in 1oo2 degraded mode [bool] *)
    bTMR_MoldDeltaT_Degraded         : BOOL := FALSE; (* Triad 5 operating in 1oo2 degraded mode [bool] *)
    bTMR_SagLen_Degraded             : BOOL := FALSE; (* Triad 6 operating in 1oo2 degraded mode [bool] *)

    (* --- CYBER-PHYSICAL VISCOELASTIC & CONSTITUTIVE MODEL PARAMETERS --- *)
    rPolymerDensity_kg_m3            : REAL := 955.0;    (* HDPE molten resin bulk density [kg/m3] *)
    rPolymerShearViscosity_Pa_s      : REAL := 8200.0;   (* Apparent melt viscosity at die shear rate [Pa*s] *)
    rPolymerRelaxTime_s              : REAL := 1.85;     (* Dominant spectrum relaxation time tau [s] *)
    rDieSwellFactor_Axial            : REAL := 1.48;     (* Parison length contraction ratio B1 [ratio] *)
    rDieSwellFactor_Radial           : REAL := 1.72;     (* Parison diameter expansion ratio B2 [ratio] *)
    rGravityAccel_m_s2               : REAL := 9.80665;  (* Gravitational sag acceleration constant [m/s2] *)
    rDieLipRadius_mm                 : REAL := 115.0;    (* Annular extrusion die orifice nominal radius [mm] *)
    rMandrelPinRadius_mm             : REAL := 110.0;    (* Annular extrusion mandrel core pin radius [mm] *)
    rPinchWeldActivationEnergy_J_mol : REAL := 45200.0;  (* Arrhenius activation energy for HDPE chain reptation [J/mol] *)
    rUniversalGasConst_J_molK        : REAL := 8.31446;  (* Universal gas constant R [J/(mol*K)] *)
    rCryoConvectiveHeatCoeff_W_m2K   : REAL := 380.0;    (* In-mold turbulent convective heat transfer coefficient [W/(m2*K)] *)
    rCryoNitrogenTemp_K              : REAL := 113.15;   (* Liquid/gas cryogenic nitrogen supply temperature [K] *)
    rTankSurfaceArea_m2              : REAL := 1.65;     (* 50-liter automotive fuel tank internal surface area [m2] *)
    rTankNominalWall_mm              : REAL := 3.20;     (* Nominal target barrier wall thickness [mm] *)
    rTankEVOH_MinWall_um             : REAL := 120.0;    (* Critical EVOH barrier layer minimum thickness [um] *)
    rMeltLatentHeat_kJ_kg            : REAL := 210.0;    (* Molten HDPE heat of fusion phase transformation [kJ/kg] *)
    rPolymerThermalCond_W_mK         : REAL := 0.35;     (* Solidifying HDPE bulk thermal conductivity [W/(m*K)] *)

    (* --- K-BKZ 8-MODE RELAXATION SPECTRUM PARAMETERS --- *)
    rBKZ_Modulus_G1_Pa               : REAL := 120500.0; (* Maxwell relaxation mode 1 elastic modulus G1 [Pa] *)
    rBKZ_RelaxTime_tau1_s            : REAL := 0.001;    (* Maxwell relaxation mode 1 time constant tau1 [s] *)
    rBKZ_Modulus_G2_Pa               : REAL := 65000.0;  (* Maxwell relaxation mode 2 elastic modulus G2 [Pa] *)
    rBKZ_RelaxTime_tau2_s            : REAL := 0.008;    (* Maxwell relaxation mode 2 time constant tau2 [s] *)
    rBKZ_Modulus_G3_Pa               : REAL := 32000.0;  (* Maxwell relaxation mode 3 elastic modulus G3 [Pa] *)
    rBKZ_RelaxTime_tau3_s            : REAL := 0.045;    (* Maxwell relaxation mode 3 time constant tau3 [s] *)
    rBKZ_Modulus_G4_Pa               : REAL := 18500.0;  (* Maxwell relaxation mode 4 elastic modulus G4 [Pa] *)
    rBKZ_RelaxTime_tau4_s            : REAL := 0.220;    (* Maxwell relaxation mode 4 time constant tau4 [s] *)
    rBKZ_Modulus_G5_Pa               : REAL := 9200.0;   (* Maxwell relaxation mode 5 elastic modulus G5 [Pa] *)
    rBKZ_RelaxTime_tau5_s            : REAL := 0.850;    (* Maxwell relaxation mode 5 time constant tau5 [s] *)
    rBKZ_Modulus_G6_Pa               : REAL := 4100.0;   (* Maxwell relaxation mode 6 elastic modulus G6 [Pa] *)
    rBKZ_RelaxTime_tau6_s            : REAL := 3.200;    (* Maxwell relaxation mode 6 time constant tau6 [s] *)
    rBKZ_Modulus_G7_Pa               : REAL := 1600.0;   (* Maxwell relaxation mode 7 elastic modulus G7 [Pa] *)
    rBKZ_RelaxTime_tau7_s            : REAL := 12.50;    (* Maxwell relaxation mode 7 time constant tau7 [s] *)
    rBKZ_Modulus_G8_Pa               : REAL := 550.0;    (* Maxwell relaxation mode 8 elastic modulus G8 [Pa] *)
    rBKZ_RelaxTime_tau8_s            : REAL := 45.00;    (* Maxwell relaxation mode 8 time constant tau8 [s] *)

    (* --- TEMPERATURE ZONE PID SETPOINTS, OUTPUTS & HEATER DUTY CYCLES --- *)
    rSet_Temp_Extruder_Z1            : REAL := 175.0;    (* Extruder zone 1 temperature recipe setpoint [deg C] *)
    rSet_Temp_Extruder_Z2            : REAL := 185.0;    (* Extruder zone 2 temperature recipe setpoint [deg C] *)
    rSet_Temp_Extruder_Z3            : REAL := 195.0;    (* Extruder zone 3 temperature recipe setpoint [deg C] *)
    rSet_Temp_Extruder_Z4            : REAL := 205.0;    (* Extruder zone 4 temperature recipe setpoint [deg C] *)
    rSet_Temp_Extruder_Z5            : REAL := 210.0;    (* Extruder zone 5 temperature recipe setpoint [deg C] *)
    rSet_Temp_Extruder_Z6            : REAL := 210.0;    (* Extruder zone 6 temperature recipe setpoint [deg C] *)
    rSet_Temp_Extruder_Z7            : REAL := 210.0;    (* Extruder zone 7 temperature recipe setpoint [deg C] *)
    rSet_Temp_Extruder_Z8            : REAL := 215.0;    (* Extruder zone 8 temperature recipe setpoint [deg C] *)
    rSet_Temp_DieHead_Z1             : REAL := 215.0;    (* Die head zone 1 temperature recipe setpoint [deg C] *)
    rSet_Temp_DieHead_Z2             : REAL := 215.0;    (* Die head zone 2 temperature recipe setpoint [deg C] *)
    rSet_Temp_DieHead_Z3             : REAL := 220.0;    (* Die head zone 3 temperature recipe setpoint [deg C] *)
    rSet_Temp_DieHead_Z4             : REAL := 220.0;    (* Die head zone 4 temperature recipe setpoint [deg C] *)
    rSet_Temp_DieHead_Z5             : REAL := 220.0;    (* Die head zone 5 temperature recipe setpoint [deg C] *)
    rSet_Temp_DieHead_Z6             : REAL := 225.0;    (* Die head zone 6 temperature recipe setpoint [deg C] *)
    rSet_Temp_DieHead_Z7             : REAL := 225.0;    (* Die head zone 7 temperature recipe setpoint [deg C] *)
    rSet_Temp_DieHead_Z8             : REAL := 230.0;    (* Die head zone 8 temperature recipe setpoint [deg C] *)
    rPID_Out_Extruder_Z1             : REAL := 0.0;      (* Zone 1 solid-state relay PWM duty cycle output [%] *)
    rPID_Out_Extruder_Z2             : REAL := 0.0;      (* Zone 2 solid-state relay PWM duty cycle output [%] *)
    rPID_Out_Extruder_Z3             : REAL := 0.0;      (* Zone 3 solid-state relay PWM duty cycle output [%] *)
    rPID_Out_Extruder_Z4             : REAL := 0.0;      (* Zone 4 solid-state relay PWM duty cycle output [%] *)
    rPID_Out_Extruder_Z5             : REAL := 0.0;      (* Zone 5 solid-state relay PWM duty cycle output [%] *)
    rPID_Out_Extruder_Z6             : REAL := 0.0;      (* Zone 6 solid-state relay PWM duty cycle output [%] *)
    rPID_Out_Extruder_Z7             : REAL := 0.0;      (* Zone 7 solid-state relay PWM duty cycle output [%] *)
    rPID_Out_Extruder_Z8             : REAL := 0.0;      (* Zone 8 solid-state relay PWM duty cycle output [%] *)
    rPID_Out_DieHead_Z1              : REAL := 0.0;      (* Die head zone 1 heating power duty output [%] *)
    rPID_Out_DieHead_Z2              : REAL := 0.0;      (* Die head zone 2 heating power duty output [%] *)
    rPID_Out_DieHead_Z3              : REAL := 0.0;      (* Die head zone 3 heating power duty output [%] *)
    rPID_Out_DieHead_Z4              : REAL := 0.0;      (* Die head zone 4 heating power duty output [%] *)
    rPID_Out_DieHead_Z5              : REAL := 0.0;      (* Die head zone 5 heating power duty output [%] *)
    rPID_Out_DieHead_Z6              : REAL := 0.0;      (* Die head zone 6 heating power duty output [%] *)
    rPID_Out_DieHead_Z7              : REAL := 0.0;      (* Die head zone 7 heating power duty output [%] *)
    rPID_Out_DieHead_Z8              : REAL := 0.0;      (* Die head zone 8 heating power duty output [%] *)
    rHeatDuty_Extruder_Z1            : REAL := 0.0;      (* Zone 1 calculated electrical heating thermal load [kW] *)
    rHeatDuty_Extruder_Z2            : REAL := 0.0;      (* Zone 2 calculated electrical heating thermal load [kW] *)
    rHeatDuty_Extruder_Z3            : REAL := 0.0;      (* Zone 3 calculated electrical heating thermal load [kW] *)
    rHeatDuty_Extruder_Z4            : REAL := 0.0;      (* Zone 4 calculated electrical heating thermal load [kW] *)
    rHeatDuty_Extruder_Z5            : REAL := 0.0;      (* Zone 5 calculated electrical heating thermal load [kW] *)
    rHeatDuty_Extruder_Z6            : REAL := 0.0;      (* Zone 6 calculated electrical heating thermal load [kW] *)
    rHeatDuty_Extruder_Z7            : REAL := 0.0;      (* Zone 7 calculated electrical heating thermal load [kW] *)
    rHeatDuty_Extruder_Z8            : REAL := 0.0;      (* Zone 8 calculated electrical heating thermal load [kW] *)
    rHeatDuty_DieHead_Z1             : REAL := 0.0;      (* Die head zone 1 electrical heating thermal load [kW] *)
    rHeatDuty_DieHead_Z2             : REAL := 0.0;      (* Die head zone 2 electrical heating thermal load [kW] *)
    rHeatDuty_DieHead_Z3             : REAL := 0.0;      (* Die head zone 3 electrical heating thermal load [kW] *)
    rHeatDuty_DieHead_Z4             : REAL := 0.0;      (* Die head zone 4 electrical heating thermal load [kW] *)
    rHeatDuty_DieHead_Z5             : REAL := 0.0;      (* Die head zone 5 electrical heating thermal load [kW] *)
    rHeatDuty_DieHead_Z6             : REAL := 0.0;      (* Die head zone 6 electrical heating thermal load [kW] *)
    rHeatDuty_DieHead_Z7             : REAL := 0.0;      (* Die head zone 7 electrical heating thermal load [kW] *)
    rHeatDuty_DieHead_Z8             : REAL := 0.0;      (* Die head zone 8 electrical heating thermal load [kW] *)
    bTC_Healthy_Extruder_Z1          : BOOL := TRUE;     (* Extruder zone 1 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_Extruder_Z2          : BOOL := TRUE;     (* Extruder zone 2 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_Extruder_Z3          : BOOL := TRUE;     (* Extruder zone 3 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_Extruder_Z4          : BOOL := TRUE;     (* Extruder zone 4 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_Extruder_Z5          : BOOL := TRUE;     (* Extruder zone 5 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_Extruder_Z6          : BOOL := TRUE;     (* Extruder zone 6 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_Extruder_Z7          : BOOL := TRUE;     (* Extruder zone 7 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_Extruder_Z8          : BOOL := TRUE;     (* Extruder zone 8 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_DieHead_Z1           : BOOL := TRUE;     (* Die head zone 1 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_DieHead_Z2           : BOOL := TRUE;     (* Die head zone 2 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_DieHead_Z3           : BOOL := TRUE;     (* Die head zone 3 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_DieHead_Z4           : BOOL := TRUE;     (* Die head zone 4 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_DieHead_Z5           : BOOL := TRUE;     (* Die head zone 5 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_DieHead_Z6           : BOOL := TRUE;     (* Die head zone 6 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_DieHead_Z7           : BOOL := TRUE;     (* Die head zone 7 thermocouple open-circuit healthy [bool] *)
    bTC_Healthy_DieHead_Z8           : BOOL := TRUE;     (* Die head zone 8 thermocouple open-circuit healthy [bool] *)
    bAlarm_OverTemp_Extruder_Z1      : BOOL := FALSE;    (* Extruder zone 1 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_Extruder_Z2      : BOOL := FALSE;    (* Extruder zone 2 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_Extruder_Z3      : BOOL := FALSE;    (* Extruder zone 3 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_Extruder_Z4      : BOOL := FALSE;    (* Extruder zone 4 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_Extruder_Z5      : BOOL := FALSE;    (* Extruder zone 5 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_Extruder_Z6      : BOOL := FALSE;    (* Extruder zone 6 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_Extruder_Z7      : BOOL := FALSE;    (* Extruder zone 7 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_Extruder_Z8      : BOOL := FALSE;    (* Extruder zone 8 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_DieHead_Z1       : BOOL := FALSE;    (* Die head zone 1 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_DieHead_Z2       : BOOL := FALSE;    (* Die head zone 2 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_DieHead_Z3       : BOOL := FALSE;    (* Die head zone 3 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_DieHead_Z4       : BOOL := FALSE;    (* Die head zone 4 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_DieHead_Z5       : BOOL := FALSE;    (* Die head zone 5 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_DieHead_Z6       : BOOL := FALSE;    (* Die head zone 6 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_DieHead_Z7       : BOOL := FALSE;    (* Die head zone 7 temperature upper trip alarm [bool] *)
    bAlarm_OverTemp_DieHead_Z8       : BOOL := FALSE;    (* Die head zone 8 temperature upper trip alarm [bool] *)
    bAlarm_UnderTemp_Extruder_Z1     : BOOL := FALSE;    (* Extruder zone 1 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_Extruder_Z2     : BOOL := FALSE;    (* Extruder zone 2 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_Extruder_Z3     : BOOL := FALSE;    (* Extruder zone 3 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_Extruder_Z4     : BOOL := FALSE;    (* Extruder zone 4 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_Extruder_Z5     : BOOL := FALSE;    (* Extruder zone 5 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_Extruder_Z6     : BOOL := FALSE;    (* Extruder zone 6 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_Extruder_Z7     : BOOL := FALSE;    (* Extruder zone 7 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_Extruder_Z8     : BOOL := FALSE;    (* Extruder zone 8 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_DieHead_Z1      : BOOL := FALSE;    (* Die head zone 1 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_DieHead_Z2      : BOOL := FALSE;    (* Die head zone 2 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_DieHead_Z3      : BOOL := FALSE;    (* Die head zone 3 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_DieHead_Z4      : BOOL := FALSE;    (* Die head zone 4 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_DieHead_Z5      : BOOL := FALSE;    (* Die head zone 5 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_DieHead_Z6      : BOOL := FALSE;    (* Die head zone 6 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_DieHead_Z7      : BOOL := FALSE;    (* Die head zone 7 cold startup permissive trip [bool] *)
    bAlarm_UnderTemp_DieHead_Z8      : BOOL := FALSE;    (* Die head zone 8 cold startup permissive trip [bool] *)

    (* --- MULTI-LAYER BARRIER FUEL TANK CO-EXTRUSION MASS BALANCE --- *)
    rLayer1_InnerHDPE_Thick_um       : REAL := 1150.0;   (* Layer 1 inner virgin HDPE layer thickness [um] *)
    rLayer1_InnerHDPE_Percent        : REAL := 36.0;     (* Layer 1 inner virgin HDPE recipe percentage [%] *)
    rLayer1_InnerHDPE_Flow_kg_h      : REAL := 185.0;    (* Layer 1 inner virgin HDPE gravimetric throughput [kg/h] *)
    rLayer2_Regrind_Thick_um         : REAL := 1320.0;   (* Layer 2 PCR regrind core structural layer thickness [um] *)
    rLayer2_Regrind_Percent          : REAL := 41.2;     (* Layer 2 PCR regrind core recipe percentage [%] *)
    rLayer2_Regrind_Flow_kg_h        : REAL := 212.0;    (* Layer 2 PCR regrind gravimetric throughput [kg/h] *)
    rLayer3_InnerTie_Thick_um        : REAL := 65.0;     (* Layer 3 inner adhesive tie layer thickness [um] *)
    rLayer3_InnerTie_Percent         : REAL := 2.0;      (* Layer 3 inner adhesive recipe percentage [%] *)
    rLayer3_InnerTie_Flow_kg_h       : REAL := 10.5;     (* Layer 3 inner adhesive gravimetric throughput [kg/h] *)
    rLayer4_EVOH_Thick_um            : REAL := 125.0;    (* Layer 4 EVOH chemical barrier layer thickness [um] *)
    rLayer4_EVOH_Percent             : REAL := 3.9;      (* Layer 4 EVOH barrier resin recipe percentage [%] *)
    rLayer4_EVOH_Flow_kg_h           : REAL := 20.0;     (* Layer 4 EVOH barrier gravimetric throughput [kg/h] *)
    rLayer5_OuterTie_Thick_um        : REAL := 65.0;     (* Layer 5 outer adhesive tie layer thickness [um] *)
    rLayer5_OuterTie_Percent         : REAL := 2.0;      (* Layer 5 outer adhesive recipe percentage [%] *)
    rLayer5_OuterTie_Flow_kg_h       : REAL := 10.5;     (* Layer 5 outer adhesive gravimetric throughput [kg/h] *)
    rLayer6_OuterHDPE_Thick_um       : REAL := 475.0;    (* Layer 6 outer virgin HDPE skin layer thickness [um] *)
    rLayer6_OuterHDPE_Percent        : REAL := 14.9;     (* Layer 6 outer virgin HDPE recipe percentage [%] *)
    rLayer6_OuterHDPE_Flow_kg_h      : REAL := 76.5;     (* Layer 6 outer virgin HDPE gravimetric throughput [kg/h] *)

    (* --- DUAL-STATION SHUTTLING PLATEN DETAILED HYDRAULICS --- *)
    rPlaten1_HydPressure_Extend_bar  : REAL := 0.0;      (* Station 1 platen forward stroke cylinder pressure [bar] *)
    rPlaten1_HydPressure_Retract_bar : REAL := 0.0;      (* Station 1 platen return stroke cylinder pressure [bar] *)
    rPlaten1_CarriageAcc_m_s2        : REAL := 0.0;      (* Station 1 shuttling carriage dynamic acceleration [m/s2] *)
    rPlaten1_StrokeLength_mm         : REAL := 1450.0;   (* Station 1 shuttling carriage maximum stroke distance [mm] *)
    rPlaten2_HydPressure_Extend_bar  : REAL := 0.0;      (* Station 2 platen forward stroke cylinder pressure [bar] *)
    rPlaten2_HydPressure_Retract_bar : REAL := 0.0;      (* Station 2 platen return stroke cylinder pressure [bar] *)
    rPlaten2_CarriageAcc_m_s2        : REAL := 0.0;      (* Station 2 shuttling carriage dynamic acceleration [m/s2] *)
    rPlaten2_StrokeLength_mm         : REAL := 1450.0;   (* Station 2 shuttling carriage maximum stroke distance [mm] *)
    rPlaten1_LockupForce_kN          : REAL := 0.0;      (* Station 1 mechanical toggle locking verified tonnage [kN] *)
    rPlaten2_LockupForce_kN          : REAL := 0.0;      (* Station 2 mechanical toggle locking verified tonnage [kN] *)

    (* --- ACCUMULATOR HEAD & TOOLING HYDRAULIC AUXILIARIES --- *)
    rAccumulator_DischargeVolume_L   : REAL := 45.0;     (* Accumulator shot volume capacity per parison push [L] *)
    rAccumulator_MeltVolume_Current_L: REAL := 0.0;      (* Accumulator current molten polymer inventory [L] *)
    rAccumulator_ChargeTime_s        : REAL := 0.0;      (* Extruder charging recharge elapsed duration [s] *)
    rAccumulator_DischargeTime_s     : REAL := 0.0;      (* Parison ejection rapid discharge push duration [s] *)
    rAccumulator_RamAcc_mm_s2        : REAL := 0.0;      (* Accumulator push-out ram dynamic linear acceleration [mm/s2] *)
    rAccumulator_DischargePeakPress_bar: REAL := 0.0;    (* Accumulator peak injection pressure recorded [bar] *)
    rDieMandrel_HydSupplyPress_bar   : REAL := 210.0;    (* Servo tooling hydraulic servovalve supply pressure [bar] *)
    rDieMandrel_HydReturnPress_bar   : REAL := 2.50;     (* Servo tooling hydraulic return tank manifold back-pressure [bar] *)
    rDieMandrel_ServoCoilTemp_degC   : REAL := 42.0;     (* High-response servo valve torque motor coil temp [deg C] *)
    rDieMandrel_DitherAmp_mA         : REAL := 0.85;     (* Anti-stiction high-frequency dither current amplitude [mA] *)
    rDieMandrel_DitherFreq_Hz        : REAL := 400.0;    (* Anti-stiction dither current excitation frequency [Hz] *)

    (* --- MULTI-STAGE BLOW AIR & CRYOGENIC FLUID CONSUMPTION METRICS --- *)
    rPreBlow_FlowRate_Nm3_h          : REAL := 0.0;      (* Pre-blow preliminary air injection flow rate [m3/h] *)
    rPreBlow_DeliveredVol_L          : REAL := 0.0;      (* Pre-blow cumulative air volume delivered per cycle [L] *)
    rMainBlow_FlowRate_Nm3_h         : REAL := 0.0;      (* Main 12 bar expansion air instantaneous flow rate [m3/h] *)
    rMainBlow_DeliveredVol_L         : REAL := 0.0;      (* Main 12 bar expansion air cumulative volume delivered [L] *)
    rBottomNeedle_FlowRate_Nm3_h     : REAL := 0.0;      (* Bottom calibration needle air flow rate [m3/h] *)
    rBottomNeedle_DeliveredVol_L     : REAL := 0.0;      (* Bottom calibration needle cumulative air volume [L] *)
    rN2Flush_ExhaustTemp_degC        : REAL := 0.0;      (* Cryogenic nitrogen cavity exhaust gas temperature [deg C] *)
    rN2Flush_DeliveredMass_kg        : REAL := 0.0;      (* Cryogenic liquid nitrogen consumed per cycle [kg] *)
    rExhaust_PeakPressure_bar        : REAL := 0.0;      (* Cavity depressurization peak initial vent pressure [bar] *)
    rExhaust_DecompRate_bar_s        : REAL := 0.0;      (* Cavity depressurization decompression exhaust rate [bar/s] *)

    (* --- MOLD CONFORMAL COOLING MANIFOLD ENERGY BALANCE --- *)
    rMoldCool_LeftHalf_Temp_degC     : REAL := 12.5;     (* Mold moving left half average conformal wall temp [deg C] *)
    rMoldCool_RightHalf_Temp_degC    : REAL := 12.8;     (* Mold stationary right half average conformal wall temp [deg C] *)
    rMoldCool_LeftHalf_Flow_l_min    : REAL := 85.0;     (* Mold moving left half cooling circulating flow [l/min] *)
    rMoldCool_RightHalf_Flow_l_min   : REAL := 84.5;     (* Mold stationary right half cooling circulating flow [l/min] *)
    rMoldCool_BottomPinch_Temp_degC  : REAL := 8.50;     (* Intensive bottom pinch-off insert sub-cooled temp [deg C] *)
    rMoldCool_BottomPinch_Flow_l_min : REAL := 28.0;     (* Intensive bottom pinch-off circuit cooling flow [l/min] *)
    rMoldCool_TopPinch_Temp_degC     : REAL := 9.20;     (* Intensive top neck pinch insert sub-cooled temp [deg C] *)
    rMoldCool_TopPinch_Flow_l_min    : REAL := 26.5;     (* Intensive top neck pinch circuit cooling flow [l/min] *)
    rMoldCool_TotalHeatExtracted_kW  : REAL := 0.0;      (* Total thermal energy transferred to water chiller [kW] *)
    rMoldCool_ThermalEfficiency_pct  : REAL := 92.5;     (* Conformal cooling circuit thermodynamic heat efficiency [%] *)

    (* --- HYDRAULIC POWER UNIT (HPU) HEALTH & PROPORTIONAL PUMP --- *)
    rHPU_PumpSpeed_rpm               : REAL := 1480.0;   (* Main variable displacement hydraulic pump speed [rpm] *)
    rHPU_PumpDisplacement_pct        : REAL := 0.0;      (* Variable displacement pump swashplate angle command [%] *)
    rHPU_MotorCurrent_A              : REAL := 0.0;      (* Hydraulic drive 75 kW induction motor operating current [A] *)
    rHPU_MotorPower_kW               : REAL := 0.0;      (* Hydraulic drive electric motor active power demand [kW] *)
    rHPU_CoolerFanSpeed_pct          : REAL := 0.0;      (* Hydraulic oil air-blast heat exchanger fan PWM speed [%] *)
    rHPU_OilLevel_pct                : REAL := 88.0;     (* Main hydraulic oil storage reservoir sight level [%] *)
    rHPU_OilViscosity_cSt            : REAL := 46.0;     (* Hydraulic mineral oil kinematic viscosity rating [cSt] *)
    rHPU_OilDielectric_index         : REAL := 2.25;     (* Hydraulic fluid moisture degradation dielectric index [index] *)

    (* --- ROBOTICS, TRIMMING PUNCH & SCRAP GRANULATOR --- *)
    rRobot_GripperPressure_bar       : REAL := 6.20;     (* 6-Axis robot pneumatic vacuum gripper supply pressure [bar] *)
    rRobot_ExtractionTime_s          : REAL := 0.0;      (* Robot entrance, grip, and part clear dwell duration [s] *)
    rRobot_PayloadWeight_kg          : REAL := 0.0;      (* Robot wrist load cell measured part payload weight [kg] *)
    rTrimmer_ShearForce_Peak_kN      : REAL := 0.0;      (* Rotary flash trimming hydraulic punch peak cutting force [kN] *)
    rTrimmer_PunchTime_s             : REAL := 0.0;      (* Rotary flash trimmer shear stroke completed duration [s] *)
    rTrimmer_BladeTemp_degC          : REAL := 38.0;     (* Hardened tool steel flash punch cutting edge temp [deg C] *)
    rGranulator_RotorSpeed_rpm       : REAL := 540.0;    (* In-line flash scrap granulator rotor cutting speed [rpm] *)
    rGranulator_MotorLoad_pct        : REAL := 0.0;      (* In-line scrap granulator drive motor load percentage [%] *)
    rScrap_RegrindThroughput_kg_h    : REAL := 0.0;      (* Granulated flash scrap regrind return conveyor mass rate [kg/h] *)

    (* --- DYNAMIC PROFILE HERMITE SPLINE INTERMEDIATE VARIABLES --- *)
    rSpline_P0_mm                    : REAL := 0.0;      (* Cubic spline segment starting knot gap coordinate [mm] *)
    rSpline_P1_mm                    : REAL := 0.0;      (* Cubic spline segment ending knot gap coordinate [mm] *)
    rSpline_M0_mm                    : REAL := 0.0;      (* Cubic spline segment starting tangent tangent slope [mm] *)
    rSpline_M1_mm                    : REAL := 0.0;      (* Cubic spline segment ending tangent tangent slope [mm] *)
    rSpline_T_Param                  : REAL := 0.0;      (* Normalized spline interpolation fraction parameter 0..1 [ratio] *)
    rSpline_T2_Param                 : REAL := 0.0;      (* Quadratic spline interpolation parameter t^2 [ratio] *)
    rSpline_T3_Param                 : REAL := 0.0;      (* Cubic spline interpolation parameter t^3 [ratio] *)
    rSpline_InterpolatedVal_mm       : REAL := 0.0;      (* Final evaluated continuous die gap command position [mm] *)
    rSpline_VelocitySlope_mm_s       : REAL := 0.0;      (* First derivative tooling mandrel target velocity slope [mm/s] *)
    rSpline_AccelSlope_mm_s2         : REAL := 0.0;      (* Second derivative tooling mandrel target acceleration [mm/s2] *)

    (* --- MPC SOLVER RUNTIME TELEMETRY & DIAGNOSTICS --- *)
    nMPC_ActiveIterations            : INT := 0;         (* Projected gradient descent iterations completed in scan [count] *)
    rMPC_Cost_StateError             : REAL := 0.0;      (* MPC quadratic state tracking error cost term [cost] *)
    rMPC_Cost_ActuatorEffort         : REAL := 0.0;      (* MPC quadratic control movement penalty cost term [cost] *)
    rMPC_Cost_Terminal               : REAL := 0.0;      (* MPC terminal horizon state penalty cost term [cost] *)
    rMPC_TotalObjectiveCost          : REAL := 0.0;      (* MPC aggregate total objective cost function value [cost] *)
    rMPC_GradientNorm                : REAL := 0.0;      (* MPC adjoint costate projected gradient Euclidean norm [norm] *)
    rMPC_ExecutionTime_us            : REAL := 0.0;      (* MPC real-time quadratic optimization solve duration [us] *)
    bMPC_OptimalConverged            : BOOL := FALSE;    (* MPC solver convergence tolerance satisfied flag [bool] *)
    bMPC_SlewRateActive              : BOOL := FALSE;    (* MPC actuator rate of change slew limiter active [bool] *)
    bMPC_SaturationHit               : BOOL := FALSE;    (* MPC box constraint hard actuator saturation clamp active [bool] *)

    (* --- CO-EXTRUSION & HYDRAULIC SERVO LOOP TUNING PARAMETERS --- *)
    rPID_Kp_ExtruderHDPE             : REAL := 1.85;     (* Main HDPE extruder screw speed loop proportional gain [gain] *)
    rPID_Ki_ExtruderHDPE             : REAL := 0.35;     (* Main HDPE extruder screw speed loop integral gain [1/s] *)
    rPID_Kd_ExtruderHDPE             : REAL := 0.05;     (* Main HDPE extruder screw speed loop derivative gain [s] *)
    rPID_Kp_ExtruderEVOH             : REAL := 2.10;     (* EVOH satellite extruder screw speed loop proportional gain [gain] *)
    rPID_Ki_ExtruderEVOH             : REAL := 0.40;     (* EVOH satellite extruder screw speed loop integral gain [1/s] *)
    rPID_Kd_ExtruderEVOH             : REAL := 0.08;     (* EVOH satellite extruder screw speed loop derivative gain [s] *)
    rPID_Kp_ExtruderAdh              : REAL := 1.95;     (* Adhesive tie layer screw speed loop proportional gain [gain] *)
    rPID_Ki_ExtruderAdh              : REAL := 0.38;     (* Adhesive tie layer screw speed loop integral gain [1/s] *)
    rPID_Kd_ExtruderAdh              : REAL := 0.06;     (* Adhesive tie layer screw speed loop derivative gain [s] *)
    rPID_Kp_ExtruderReg              : REAL := 1.75;     (* Regrind extruder screw speed loop proportional gain [gain] *)
    rPID_Ki_ExtruderReg              : REAL := 0.32;     (* Regrind extruder screw speed loop integral gain [1/s] *)
    rPID_Kd_ExtruderReg              : REAL := 0.04;     (* Regrind extruder screw speed loop derivative gain [s] *)
    rWDS_Servo_Kp                    : REAL := 14.5;     (* Tooling mandrel hydraulic servo valve proportional gain [gain] *)
    rWDS_Servo_Ki                    : REAL := 2.80;     (* Tooling mandrel hydraulic servo valve integral gain [1/s] *)
    rWDS_Servo_Kd                    : REAL := 0.12;     (* Tooling mandrel hydraulic servo valve derivative gain [s] *)
    rWDS_Servo_Feedforward           : REAL := 0.00;     (* Tooling mandrel hydraulic servo feedforward bias current [mA] *)
    rRDS_Servo_Kp                    : REAL := 12.0;     (* Radial RDS flexible ring servo actuator proportional gain [gain] *)
    rRDS_Servo_Ki                    : REAL := 2.20;     (* Radial RDS flexible ring servo actuator integral gain [1/s] *)
    rRDS_Servo_Kd                    : REAL := 0.09;     (* Radial RDS flexible ring servo actuator derivative gain [s] *)
    rAccumulator_Servo_Kp            : REAL := 8.50;     (* Accumulator discharge ram hydraulic proportional gain [gain] *)
    rAccumulator_Servo_Ki            : REAL := 1.40;     (* Accumulator discharge ram hydraulic integral gain [1/s] *)
    rAccumulator_Servo_Kd            : REAL := 0.05;     (* Accumulator discharge ram hydraulic derivative gain [s] *)
    rAccumulator_DischargeFlow_l_min : REAL := 0.00;     (* Calculated accumulator melt push-out volumetric flow [l/min] *)
    rAccumulator_BackPressure_bar    : REAL := 0.00;     (* Accumulator melt reservoir counter-pressure during charging [bar] *)
    rClamp_FastClose_Velocity_m_s    : REAL := 0.45;     (* Mold moving platen rapid traverse traverse velocity [m/s] *)
    rClamp_Decel_Velocity_m_s        : REAL := 0.04;     (* Mold moving platen low-pressure mold touch velocity [m/s] *)
    rClamp_Lockup_Time_s             : REAL := 0.65;     (* Mold toggle mechanical over-center lockup dwell duration [s] *)
    rClamp_Open_Velocity_m_s         : REAL := 0.38;     (* Mold moving platen opening stroke travel velocity [m/s] *)
    rClamp_ProportionalGain          : REAL := 6.20;     (* Mold platen hydraulic carriage servo proportional gain [gain] *)
    rBlow_PreBlow_RampRate_bar_s     : REAL := 8.50;     (* Preliminary low-pressure shaping blow air ramp rate [bar/s] *)
    rBlow_MainBlow_RampRate_bar_s    : REAL := 25.0;     (* Main expansion 12 bar blow air pressure ramp rate [bar/s] *)
    rBlow_Regulator_Kp               : REAL := 3.20;     (* Multi-stage blow air servo pressure regulator gain [gain] *)
    rBlow_Regulator_Ki               : REAL := 0.85;     (* Multi-stage blow air servo pressure regulator integral [1/s] *)
    rBlow_Regulator_Kd               : REAL := 0.04;     (* Multi-stage blow air servo pressure regulator derivative [s] *)
    rCryo_TargetTemp_degC            : REAL := -140.0;   (* Target cryogenic nitrogen injection vapor temperature [deg C] *)
    rCryo_FlowRate_Nm3_h             : REAL := 0.00;     (* Measured liquid nitrogen vaporizer delivery flow rate [m3/h] *)
    rCryo_InletPress_bar             : REAL := 6.50;     (* Liquid nitrogen vacuum insulated dewar delivery pressure [bar] *)
    rCryo_ReturnTemp_degC            : REAL := 0.00;     (* Mold cavity exhaust cryogenic return vapor temperature [deg C] *)
    rCryo_HeatExtraction_kW          : REAL := 0.00;     (* Real-time container internal cryogenic heat removal rate [kW] *)

    (* --- ANSI/ISA-18.2 ALARM TRIP POINTS, DEADBANDS & DEBOUNCE TIMERS --- *)
    rTrip_DiePress_HH_bar            : REAL := 280.0; (* Accumulator head overpressure emergency trip [bar] *)
    rTrip_DiePress_H_bar             : REAL := 250.0; (* Accumulator head melt pressure high warning [bar] *)
    rTrip_DiePress_L_bar             : REAL := 80.0;  (* Accumulator melt pressure low feed warning [bar] *)
    rTrip_DiePress_LL_bar            : REAL := 50.0;  (* Accumulator melt pressure critical feed starvation trip [bar] *)
    rDeadband_DiePress_bar           : REAL := 5.0;   (* Alarm hysteresis deadband for melt pressure [bar] *)
    tDebounce_DiePress_s             : REAL := 0.25;  (* Persistence debounce time for melt pressure [s] *)
    rTrip_BlowPress_HH_bar           : REAL := 13.5;  (* Cavity expansion overpressure burst hazard [bar] *)
    rTrip_BlowPress_H_bar            : REAL := 12.8;  (* Cavity blow pressure high limit warning [bar] *)
    rTrip_BlowPress_L_bar            : REAL := 10.0;  (* Cavity blow pressure low expansion warning [bar] *)
    rTrip_BlowPress_LL_bar           : REAL := 8.0;   (* Blow air pressure collapse critical fault trip [bar] *)
    rDeadband_BlowPress_bar          : REAL := 0.35;  (* Alarm hysteresis deadband for cavity blow pressure [bar] *)
    tDebounce_BlowPress_s            : REAL := 0.15;  (* Persistence debounce time for cavity blow pressure [s] *)
    rTrip_ClampTonn_HH_kN            : REAL := 2750.0;(* Maximum toggle tie-bar strain overload trip [kN] *)
    rTrip_ClampTonn_H_kN             : REAL := 2600.0;(* Toggle clamp high tonnage warning [kN] *)
    rTrip_ClampTonn_L_kN             : REAL := 2100.0;(* Toggle clamp low tonnage pinch warning [kN] *)
    rTrip_ClampTonn_LL_kN            : REAL := 1800.0;(* Minimum pinch-off toggle lockup tonnage trip [kN] *)
    rDeadband_ClampTonn_kN           : REAL := 45.0;  (* Alarm hysteresis deadband for clamp tonnage [kN] *)
    tDebounce_ClampTonn_s            : REAL := 0.20;  (* Persistence debounce time for clamp tonnage [s] *)
    rTrip_WallThick_HH_mm            : REAL := 5.50;  (* Container excessive wall thickness material waste [mm] *)
    rTrip_WallThick_H_mm             : REAL := 4.80;  (* Container wall thickness high warning [mm] *)
    rTrip_WallThick_L_mm             : REAL := 2.40;  (* Container wall thickness low thinning warning [mm] *)
    rTrip_WallThick_LL_mm            : REAL := 1.80;  (* Parison wall thickness deficit critical breach trip [mm] *)
    rDeadband_WallThick_mm           : REAL := 0.10;  (* Alarm hysteresis deadband for wall thickness [mm] *)
    tDebounce_WallThick_s            : REAL := 0.10;  (* Persistence debounce time for wall thickness [s] *)
    rTrip_HydOilTemp_HH_degC         : REAL := 60.0;  (* Hydraulic fluid bulk over-temperature critical trip [deg C] *)
    rTrip_HydOilTemp_H_degC          : REAL := 54.0;  (* Hydraulic fluid bulk temperature high warning [deg C] *)
    rDeadband_HydOilTemp_degC        : REAL := 2.0;   (* Alarm hysteresis deadband for hydraulic oil temp [deg C] *)
    tDebounce_HydOilTemp_s           : REAL := 1.50;  (* Persistence debounce time for hydraulic oil temp [s] *)
    rTrip_PlatenTilt_HH_mm           : REAL := 2.50;  (* Mold platen angular tilt error critical trip [mm] *)
    rTrip_PlatenTilt_H_mm            : REAL := 1.20;  (* Mold platen tilt deviation warning [mm] *)
    rDeadband_PlatenTilt_mm          : REAL := 0.15;  (* Alarm hysteresis deadband for platen tilt [mm] *)
    tDebounce_PlatenTilt_s           : REAL := 0.10;  (* Persistence debounce time for platen tilt [s] *)
    rTrip_DieGapErr_HH_mm            : REAL := 0.45;  (* Mandrel servo die gap following error emergency trip [mm] *)
    rTrip_DieGapErr_H_mm             : REAL := 0.20;  (* Mandrel servo die gap following error warning [mm] *)
    rDeadband_DieGapErr_mm           : REAL := 0.05;  (* Alarm hysteresis deadband for die gap error [mm] *)
    tDebounce_DieGapErr_s            : REAL := 0.08;  (* Persistence debounce time for die gap error [s] *)
    rTrip_CycleTime_Max_s            : REAL := 52.0;  (* Cycle time excessive drift alarm [s] *)
    (* Alarm Active States & Latching Bits *)
    bAlarm_DiePress_HH               : BOOL := FALSE; (* Accumulator head overpressure emergency trip latched [bool] *)
    bAlarm_DiePress_H                : BOOL := FALSE; (* Accumulator head pressure high alarm [bool] *)
    bAlarm_DiePress_LL               : BOOL := FALSE; (* Accumulator head pressure starvation trip latched [bool] *)
    bAlarm_BlowPress_Fail            : BOOL := FALSE; (* Blow air expansion pressure collapse trip latched [bool] *)
    bAlarm_ClampTonnage_Fault        : BOOL := FALSE; (* Clamping tonnage tie-bar strain overload trip latched [bool] *)
    bAlarm_PinchWeldCold             : BOOL := FALSE; (* Mold pinch weld line cold delamination alarm [bool] *)
    bAlarm_WallThinBreach            : BOOL := FALSE; (* Parison wall thickness deficit breach alarm [bool] *)
    bAlarm_PlatenTiltFault           : BOOL := FALSE; (* Mold platen carriage tilt deviation error alarm [bool] *)
    bAlarm_DieGapFollowingErr        : BOOL := FALSE; (* Mandrel servo tooling following error alarm [bool] *)
    bAlarm_CycleTimeDrift            : BOOL := FALSE; (* Overall molding cycle duration drift alarm [bool] *)
    bAlarm_HydOilOvertemp            : BOOL := FALSE; (* Hydraulic reservoir fluid over-temperature alarm [bool] *)
    bAlarm_SafetyGateTripped         : BOOL := FALSE; (* Perimeter safety enclosure door opened alarm [bool] *)
    bAlarm_AntiDropFault             : BOOL := FALSE; (* Mechanical anti-drop safety pawl disengage failure [bool] *)
    bAlarm_TrimmerOverforce          : BOOL := FALSE; (* De-flashing rotary trimmer punch hydraulic overforce [bool] *)

    (* --- ISO 13849-1 CATEGORY 4 / PL e SAFETY INTERLOCK TIMERS & FLAGS --- *)
    tSafetyGateDiscrepTimer_s        : REAL := 0.0;   (* Dual-channel gate switch discrepancy timer [s] *)
    tEStopDiscrepTimer_s             : REAL := 0.0;   (* Dual-channel E-Stop discrepancy timer [s] *)
    tLightCurtainDiscrepTimer_s      : REAL := 0.0;   (* Dual-channel light curtain discrepancy timer [s] *)
    bSafetyGateFaultLatched          : BOOL := FALSE; (* Gate switch cross-monitoring discrepancy fault latched [bool] *)
    bEStopFaultLatched               : BOOL := FALSE; (* E-Stop cross-monitoring discrepancy fault latched [bool] *)
    bAntiDropPawlFaultLatched        : BOOL := FALSE; (* Anti-drop pawl mechanical failure latched [bool] *)
    bLightCurtainMuted               : BOOL := FALSE; (* Needle light curtain auto-mute during mold closed [bool] *)
    bSTOFaultLatched                 : BOOL := FALSE; (* Extruder Safe Torque Off feedback discrepancy latched [bool] *)
    rSafety_LastTripDuration_s       : REAL := 0.0;   (* Duration of most recent safety interlock emergency trip [s] *)
    rSafety_DiscrepancyPeak_ms       : REAL := 0.0;   (* Worst-case dual-channel contact discrepancy measured [ms] *)
    udiSafety_TotalTripsCount        : UDINT := 0;    (* Lifetime cumulative safety circuit trip activations [count] *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) ROLLING 50-CONTAINER BUFFERS --- *)
    aPartWeightHistory               : ARRAY[1..50] OF REAL; (* FIFO buffer of last 50 containers trimmed part weight [g] *)
    aWallThicknessHistory            : ARRAY[1..50] OF REAL; (* FIFO buffer of last 50 containers min wall thickness [mm] *)
    aVolumeHistory                   : ARRAY[1..50] OF REAL; (* FIFO buffer of last 50 containers internal fluid volume [L] *)
    nSPCBufferIndex                  : INT := 1;             (* FIFO ring pointer 1..50 [index] *)
    bSPCBufferPrimed                 : BOOL := FALSE;        (* FIFO buffer contains >= 50 valid production samples [bool] *)
    rPartWeight_Target_g             : REAL := 6250.0;       (* Nominal engineering recipe target part weight [g] *)
    rPartWeight_Min_g                : REAL := 6250.0;       (* Minimum observed part weight across rolling buffer [g] *)
    rPartWeight_Max_g                : REAL := 6250.0;       (* Maximum observed part weight across rolling buffer [g] *)
    rPartWeight_Range_g              : REAL := 0.0;          (* Rolling sample weight dispersion range [g] *)
    rMeanPartWeight_g                : REAL := 6250.0;       (* Rolling sample mean of blown container part weight [g] *)
    rStdDevPartWeight_g              : REAL := 35.0;         (* Rolling sample standard deviation of part weight [g] *)
    rPartWeight_USL_g                : REAL := 6450.0;       (* Upper specification limit for net part weight [g] *)
    rPartWeight_LSL_g                : REAL := 6050.0;       (* Lower specification limit for net part weight [g] *)
    rWallThick_Target_mm             : REAL := 3.20;         (* Nominal engineering recipe target wall thickness [mm] *)
    rWallThick_Min_mm                : REAL := 3.20;         (* Minimum observed wall thickness across rolling buffer [mm] *)
    rWallThick_Max_mm                : REAL := 3.20;         (* Maximum observed wall thickness across rolling buffer [mm] *)
    rWallThick_Range_mm              : REAL := 0.0;          (* Rolling sample wall thickness dispersion range [mm] *)
    rMeanWallThickness_mm            : REAL := 3.20;         (* Rolling sample mean of minimum wall thickness [mm] *)
    rStdDevWallThickness_mm          : REAL := 0.08;         (* Rolling sample standard deviation of wall thickness [mm] *)
    rWallThick_USL_mm                : REAL := 4.20;         (* Upper specification limit for wall thickness [mm] *)
    rWallThick_LSL_mm                : REAL := 2.20;         (* Lower specification limit for wall thickness [mm] *)
    rVolume_Target_L                 : REAL := 50.00;        (* Nominal engineering recipe target fluid volume [L] *)
    rVolume_Min_L                    : REAL := 50.00;        (* Minimum observed container volume across rolling buffer [L] *)
    rVolume_Max_L                    : REAL := 50.00;        (* Maximum observed container volume across rolling buffer [L] *)
    rVolume_Range_L                  : REAL := 0.0;          (* Rolling sample container volume dispersion range [L] *)
    rMeanVolume_L                    : REAL := 50.05;        (* Rolling sample mean of container internal volume [L] *)
    rStdDevVolume_L                  : REAL := 0.12;         (* Rolling sample standard deviation of container volume [L] *)
    rVolume_USL_L                    : REAL := 51.00;        (* Upper specification limit for tank volume [L] *)
    rVolume_LSL_L                    : REAL := 49.00;        (* Lower specification limit for tank volume [L] *)
    udiTotalContainersInspected      : UDINT := 0;           (* Total containers inspected by inline quality stations [count] *)
    udiTotalDefectsPinchWeld         : UDINT := 0;           (* Total scrap containers due to cold pinch weld delamination [count] *)
    udiTotalDefectsWallThin          : UDINT := 0;           (* Total scrap containers due to wall thickness thinning [count] *)
    udiTotalDefectsVolume            : UDINT := 0;           (* Total scrap containers due to cavity volumetric variance [count] *)
    rMachine_RunHours_Total_h        : REAL := 0.0;          (* Total cumulative operational production running hours [h] *)
    rExtruder_ScrewRunHours_h        : REAL := 0.0;          (* Extruder screw continuous rotation cumulative runtime [h] *)
    rHPU_PumpRunHours_h              : REAL := 0.0;          (* Main hydraulic power unit pump operational running hours [h] *)
    rDieTooling_CyclesTotal          : REAL := 0.0;          (* High-response servo die tooling total dynamic stroke cycles [count] *)
    rMoldClamp_CyclesTotal           : REAL := 0.0;          (* High-tonnage toggle clamp mechanical lockup cycle counter [count] *)
    tMaintenance_DieLube_s           : REAL := 0.0;          (* Automatic centralized die mandrel lubrication timer [s] *)
    tMaintenance_FilterCheck_s       : REAL := 0.0;          (* Proportional valve return filter differential inspection timer [s] *)
    udiPackML_StateHistory1          : UDINT := 0;           (* Historical PackML state sequence ring buffer index 1 [state] *)
    udiPackML_StateHistory2          : UDINT := 0;           (* Historical PackML state sequence ring buffer index 2 [state] *)
    udiPackML_StateHistory3          : UDINT := 0;           (* Historical PackML state sequence ring buffer index 3 [state] *)
    udiPackML_StateHistory4          : UDINT := 0;           (* Historical PackML state sequence ring buffer index 4 [state] *)
END_VAR

(* ========================================================================================= *)
(* COLD-START FIRST-CYCLE INITIALIZATION: MATRICES, 128-PT PROFILES, MPC WEIGHTS & SPC       *)
(* ========================================================================================= *)
IF NOT bInitialized THEN
    (* --- 1. SYSTEM DISCRETE STATE-SPACE DYNAMICS MATRIX A (8x8) --- *)
    (* Discrete sampling interval Ts = 20 ms (50 Hz control loop)                       *)
    mA_Matrix[1, 1] :=   0.9120; (* A[1,1]: Coupling state 1 -> state 1 *)
    mA_Matrix[1, 2] :=  -0.0150; (* A[1,2]: Coupling state 2 -> state 1 *)
    mA_Matrix[1, 3] :=   0.0340; (* A[1,3]: Coupling state 3 -> state 1 *)
    mA_Matrix[1, 4] :=   0.0000; (* A[1,4]: Coupling state 4 -> state 1 *)
    mA_Matrix[1, 5] :=   0.0025; (* A[1,5]: Coupling state 5 -> state 1 *)
    mA_Matrix[1, 6] :=   0.0000; (* A[1,6]: Coupling state 6 -> state 1 *)
    mA_Matrix[1, 7] :=  -0.0180; (* A[1,7]: Coupling state 7 -> state 1 *)
    mA_Matrix[1, 8] :=   0.0000; (* A[1,8]: Coupling state 8 -> state 1 *)
    mA_Matrix[2, 1] :=   0.0240; (* A[2,1]: Coupling state 1 -> state 2 *)
    mA_Matrix[2, 2] :=   0.8850; (* A[2,2]: Coupling state 2 -> state 2 *)
    mA_Matrix[2, 3] :=  -0.0120; (* A[2,3]: Coupling state 3 -> state 2 *)
    mA_Matrix[2, 4] :=   0.0000; (* A[2,4]: Coupling state 4 -> state 2 *)
    mA_Matrix[2, 5] :=   0.0040; (* A[2,5]: Coupling state 5 -> state 2 *)
    mA_Matrix[2, 6] :=   0.0000; (* A[2,6]: Coupling state 6 -> state 2 *)
    mA_Matrix[2, 7] :=   0.0350; (* A[2,7]: Coupling state 7 -> state 2 *)
    mA_Matrix[2, 8] :=   0.0000; (* A[2,8]: Coupling state 8 -> state 2 *)
    mA_Matrix[3, 1] :=  -0.0850; (* A[3,1]: Coupling state 1 -> state 3 *)
    mA_Matrix[3, 2] :=   0.0450; (* A[3,2]: Coupling state 2 -> state 3 *)
    mA_Matrix[3, 3] :=   0.9420; (* A[3,3]: Coupling state 3 -> state 3 *)
    mA_Matrix[3, 4] :=   0.0000; (* A[3,4]: Coupling state 4 -> state 3 *)
    mA_Matrix[3, 5] :=  -0.0110; (* A[3,5]: Coupling state 5 -> state 3 *)
    mA_Matrix[3, 6] :=   0.0000; (* A[3,6]: Coupling state 6 -> state 3 *)
    mA_Matrix[3, 7] :=   0.0620; (* A[3,7]: Coupling state 7 -> state 3 *)
    mA_Matrix[3, 8] :=   0.0000; (* A[3,8]: Coupling state 8 -> state 3 *)
    mA_Matrix[4, 1] :=   0.0000; (* A[4,1]: Coupling state 1 -> state 4 *)
    mA_Matrix[4, 2] :=   0.0000; (* A[4,2]: Coupling state 2 -> state 4 *)
    mA_Matrix[4, 3] :=   0.0000; (* A[4,3]: Coupling state 3 -> state 4 *)
    mA_Matrix[4, 4] :=   0.9650; (* A[4,4]: Coupling state 4 -> state 4 *)
    mA_Matrix[4, 5] :=   0.0000; (* A[4,5]: Coupling state 5 -> state 4 *)
    mA_Matrix[4, 6] :=  -0.0450; (* A[4,6]: Coupling state 6 -> state 4 *)
    mA_Matrix[4, 7] :=  -0.0150; (* A[4,7]: Coupling state 7 -> state 4 *)
    mA_Matrix[4, 8] :=   0.0000; (* A[4,8]: Coupling state 8 -> state 4 *)
    mA_Matrix[5, 1] :=  -0.0050; (* A[5,1]: Coupling state 1 -> state 5 *)
    mA_Matrix[5, 2] :=   0.0000; (* A[5,2]: Coupling state 2 -> state 5 *)
    mA_Matrix[5, 3] :=   0.0080; (* A[5,3]: Coupling state 3 -> state 5 *)
    mA_Matrix[5, 4] :=   0.0000; (* A[5,4]: Coupling state 4 -> state 5 *)
    mA_Matrix[5, 5] :=   0.9780; (* A[5,5]: Coupling state 5 -> state 5 *)
    mA_Matrix[5, 6] :=  -0.0820; (* A[5,6]: Coupling state 6 -> state 5 *)
    mA_Matrix[5, 7] :=   0.0140; (* A[5,7]: Coupling state 7 -> state 5 *)
    mA_Matrix[5, 8] :=   0.0000; (* A[5,8]: Coupling state 8 -> state 5 *)
    mA_Matrix[6, 1] :=   0.0000; (* A[6,1]: Coupling state 1 -> state 6 *)
    mA_Matrix[6, 2] :=   0.0000; (* A[6,2]: Coupling state 2 -> state 6 *)
    mA_Matrix[6, 3] :=   0.0000; (* A[6,3]: Coupling state 3 -> state 6 *)
    mA_Matrix[6, 4] :=   0.0320; (* A[6,4]: Coupling state 4 -> state 6 *)
    mA_Matrix[6, 5] :=   0.0650; (* A[6,5]: Coupling state 5 -> state 6 *)
    mA_Matrix[6, 6] :=   0.8950; (* A[6,6]: Coupling state 6 -> state 6 *)
    mA_Matrix[6, 7] :=   0.0000; (* A[6,7]: Coupling state 7 -> state 6 *)
    mA_Matrix[6, 8] :=   0.0000; (* A[6,8]: Coupling state 8 -> state 6 *)
    mA_Matrix[7, 1] :=   0.0420; (* A[7,1]: Coupling state 1 -> state 7 *)
    mA_Matrix[7, 2] :=   0.0880; (* A[7,2]: Coupling state 2 -> state 7 *)
    mA_Matrix[7, 3] :=   0.0180; (* A[7,3]: Coupling state 3 -> state 7 *)
    mA_Matrix[7, 4] :=  -0.0550; (* A[7,4]: Coupling state 4 -> state 7 *)
    mA_Matrix[7, 5] :=   0.0120; (* A[7,5]: Coupling state 5 -> state 7 *)
    mA_Matrix[7, 6] :=   0.0000; (* A[7,6]: Coupling state 6 -> state 7 *)
    mA_Matrix[7, 7] :=   0.9250; (* A[7,7]: Coupling state 7 -> state 7 *)
    mA_Matrix[7, 8] :=   0.0000; (* A[7,8]: Coupling state 8 -> state 7 *)
    mA_Matrix[8, 1] :=   0.0000; (* A[8,1]: Coupling state 1 -> state 8 *)
    mA_Matrix[8, 2] :=   0.0000; (* A[8,2]: Coupling state 2 -> state 8 *)
    mA_Matrix[8, 3] :=   0.0150; (* A[8,3]: Coupling state 3 -> state 8 *)
    mA_Matrix[8, 4] :=   0.0480; (* A[8,4]: Coupling state 4 -> state 8 *)
    mA_Matrix[8, 5] :=   0.0000; (* A[8,5]: Coupling state 5 -> state 8 *)
    mA_Matrix[8, 6] :=   0.0000; (* A[8,6]: Coupling state 6 -> state 8 *)
    mA_Matrix[8, 7] :=   0.0000; (* A[8,7]: Coupling state 7 -> state 8 *)
    mA_Matrix[8, 8] :=   0.9850; (* A[8,8]: Coupling state 8 -> state 8 *)

    (* --- 2. DISCRETE CONTROL INPUT COUPLING MATRIX B (8x4) --- *)
    (* Inputs: u1: WDS Gap [mm], u2: PWDS [%], u3: Blow Press [bar], u4: Cryo N2 Flow [%] *)
    mB_Matrix[1, 1] :=   0.1450; (* B[1,1]: Actuator 1 -> state 1 *)
    mB_Matrix[1, 2] :=  -0.0220; (* B[1,2]: Actuator 2 -> state 1 *)
    mB_Matrix[1, 3] :=   0.0000; (* B[1,3]: Actuator 3 -> state 1 *)
    mB_Matrix[1, 4] :=   0.0000; (* B[1,4]: Actuator 4 -> state 1 *)
    mB_Matrix[2, 1] :=   0.0850; (* B[2,1]: Actuator 1 -> state 2 *)
    mB_Matrix[2, 2] :=   0.1950; (* B[2,2]: Actuator 2 -> state 2 *)
    mB_Matrix[2, 3] :=   0.0000; (* B[2,3]: Actuator 3 -> state 2 *)
    mB_Matrix[2, 4] :=   0.0000; (* B[2,4]: Actuator 4 -> state 2 *)
    mB_Matrix[3, 1] :=  -0.3200; (* B[3,1]: Actuator 1 -> state 3 *)
    mB_Matrix[3, 2] :=   0.0650; (* B[3,2]: Actuator 2 -> state 3 *)
    mB_Matrix[3, 3] :=   0.0000; (* B[3,3]: Actuator 3 -> state 3 *)
    mB_Matrix[3, 4] :=   0.0000; (* B[3,4]: Actuator 4 -> state 3 *)
    mB_Matrix[4, 1] :=   0.0000; (* B[4,1]: Actuator 1 -> state 4 *)
    mB_Matrix[4, 2] :=   0.0000; (* B[4,2]: Actuator 2 -> state 4 *)
    mB_Matrix[4, 3] :=   0.4200; (* B[4,3]: Actuator 3 -> state 4 *)
    mB_Matrix[4, 4] :=  -0.0550; (* B[4,4]: Actuator 4 -> state 4 *)
    mB_Matrix[5, 1] :=   0.0120; (* B[5,1]: Actuator 1 -> state 5 *)
    mB_Matrix[5, 2] :=   0.0000; (* B[5,2]: Actuator 2 -> state 5 *)
    mB_Matrix[5, 3] :=   0.0000; (* B[5,3]: Actuator 3 -> state 5 *)
    mB_Matrix[5, 4] :=  -0.1850; (* B[5,4]: Actuator 4 -> state 5 *)
    mB_Matrix[6, 1] :=   0.0000; (* B[6,1]: Actuator 1 -> state 6 *)
    mB_Matrix[6, 2] :=   0.0000; (* B[6,2]: Actuator 2 -> state 6 *)
    mB_Matrix[6, 3] :=   0.0750; (* B[6,3]: Actuator 3 -> state 6 *)
    mB_Matrix[6, 4] :=   0.5850; (* B[6,4]: Actuator 4 -> state 6 *)
    mB_Matrix[7, 1] :=   0.2850; (* B[7,1]: Actuator 1 -> state 7 *)
    mB_Matrix[7, 2] :=   0.1450; (* B[7,2]: Actuator 2 -> state 7 *)
    mB_Matrix[7, 3] :=  -0.1150; (* B[7,3]: Actuator 3 -> state 7 *)
    mB_Matrix[7, 4] :=   0.0000; (* B[7,4]: Actuator 4 -> state 7 *)
    mB_Matrix[8, 1] :=   0.0000; (* B[8,1]: Actuator 1 -> state 8 *)
    mB_Matrix[8, 2] :=   0.0000; (* B[8,2]: Actuator 2 -> state 8 *)
    mB_Matrix[8, 3] :=   0.0880; (* B[8,3]: Actuator 3 -> state 8 *)
    mB_Matrix[8, 4] :=   0.0000; (* B[8,4]: Actuator 4 -> state 8 *)

    (* --- 3. DISCRETE OUTPUT MEASUREMENT MATRIX C (8x8) --- *)
    mC_Matrix[1, 1] :=   1.0000; (* C[1,1]: State 1 direct measurement mapping *)
    mC_Matrix[1, 2] :=   0.0000; (* C[1,2]: State 2 direct measurement mapping *)
    mC_Matrix[1, 3] :=   0.0000; (* C[1,3]: State 3 direct measurement mapping *)
    mC_Matrix[1, 4] :=   0.0000; (* C[1,4]: State 4 direct measurement mapping *)
    mC_Matrix[1, 5] :=   0.0000; (* C[1,5]: State 5 direct measurement mapping *)
    mC_Matrix[1, 6] :=   0.0000; (* C[1,6]: State 6 direct measurement mapping *)
    mC_Matrix[1, 7] :=   0.0000; (* C[1,7]: State 7 direct measurement mapping *)
    mC_Matrix[1, 8] :=   0.0000; (* C[1,8]: State 8 direct measurement mapping *)
    mC_Matrix[2, 1] :=   0.0000; (* C[2,1]: State 1 direct measurement mapping *)
    mC_Matrix[2, 2] :=   1.0000; (* C[2,2]: State 2 direct measurement mapping *)
    mC_Matrix[2, 3] :=   0.0000; (* C[2,3]: State 3 direct measurement mapping *)
    mC_Matrix[2, 4] :=   0.0000; (* C[2,4]: State 4 direct measurement mapping *)
    mC_Matrix[2, 5] :=   0.0000; (* C[2,5]: State 5 direct measurement mapping *)
    mC_Matrix[2, 6] :=   0.0000; (* C[2,6]: State 6 direct measurement mapping *)
    mC_Matrix[2, 7] :=   0.0000; (* C[2,7]: State 7 direct measurement mapping *)
    mC_Matrix[2, 8] :=   0.0000; (* C[2,8]: State 8 direct measurement mapping *)
    mC_Matrix[3, 1] :=   0.0000; (* C[3,1]: State 1 direct measurement mapping *)
    mC_Matrix[3, 2] :=   0.0000; (* C[3,2]: State 2 direct measurement mapping *)
    mC_Matrix[3, 3] :=   1.0000; (* C[3,3]: State 3 direct measurement mapping *)
    mC_Matrix[3, 4] :=   0.0000; (* C[3,4]: State 4 direct measurement mapping *)
    mC_Matrix[3, 5] :=   0.0000; (* C[3,5]: State 5 direct measurement mapping *)
    mC_Matrix[3, 6] :=   0.0000; (* C[3,6]: State 6 direct measurement mapping *)
    mC_Matrix[3, 7] :=   0.0000; (* C[3,7]: State 7 direct measurement mapping *)
    mC_Matrix[3, 8] :=   0.0000; (* C[3,8]: State 8 direct measurement mapping *)
    mC_Matrix[4, 1] :=   0.0000; (* C[4,1]: State 1 direct measurement mapping *)
    mC_Matrix[4, 2] :=   0.0000; (* C[4,2]: State 2 direct measurement mapping *)
    mC_Matrix[4, 3] :=   0.0000; (* C[4,3]: State 3 direct measurement mapping *)
    mC_Matrix[4, 4] :=   1.0000; (* C[4,4]: State 4 direct measurement mapping *)
    mC_Matrix[4, 5] :=   0.0000; (* C[4,5]: State 5 direct measurement mapping *)
    mC_Matrix[4, 6] :=   0.0000; (* C[4,6]: State 6 direct measurement mapping *)
    mC_Matrix[4, 7] :=   0.0000; (* C[4,7]: State 7 direct measurement mapping *)
    mC_Matrix[4, 8] :=   0.0000; (* C[4,8]: State 8 direct measurement mapping *)
    mC_Matrix[5, 1] :=   0.0000; (* C[5,1]: State 1 direct measurement mapping *)
    mC_Matrix[5, 2] :=   0.0000; (* C[5,2]: State 2 direct measurement mapping *)
    mC_Matrix[5, 3] :=   0.0000; (* C[5,3]: State 3 direct measurement mapping *)
    mC_Matrix[5, 4] :=   0.0000; (* C[5,4]: State 4 direct measurement mapping *)
    mC_Matrix[5, 5] :=   1.0000; (* C[5,5]: State 5 direct measurement mapping *)
    mC_Matrix[5, 6] :=   0.0000; (* C[5,6]: State 6 direct measurement mapping *)
    mC_Matrix[5, 7] :=   0.0000; (* C[5,7]: State 7 direct measurement mapping *)
    mC_Matrix[5, 8] :=   0.0000; (* C[5,8]: State 8 direct measurement mapping *)
    mC_Matrix[6, 1] :=   0.0000; (* C[6,1]: State 1 direct measurement mapping *)
    mC_Matrix[6, 2] :=   0.0000; (* C[6,2]: State 2 direct measurement mapping *)
    mC_Matrix[6, 3] :=   0.0000; (* C[6,3]: State 3 direct measurement mapping *)
    mC_Matrix[6, 4] :=   0.0000; (* C[6,4]: State 4 direct measurement mapping *)
    mC_Matrix[6, 5] :=   0.0000; (* C[6,5]: State 5 direct measurement mapping *)
    mC_Matrix[6, 6] :=   1.0000; (* C[6,6]: State 6 direct measurement mapping *)
    mC_Matrix[6, 7] :=   0.0000; (* C[6,7]: State 7 direct measurement mapping *)
    mC_Matrix[6, 8] :=   0.0000; (* C[6,8]: State 8 direct measurement mapping *)
    mC_Matrix[7, 1] :=   0.0000; (* C[7,1]: State 1 direct measurement mapping *)
    mC_Matrix[7, 2] :=   0.0000; (* C[7,2]: State 2 direct measurement mapping *)
    mC_Matrix[7, 3] :=   0.0000; (* C[7,3]: State 3 direct measurement mapping *)
    mC_Matrix[7, 4] :=   0.0000; (* C[7,4]: State 4 direct measurement mapping *)
    mC_Matrix[7, 5] :=   0.0000; (* C[7,5]: State 5 direct measurement mapping *)
    mC_Matrix[7, 6] :=   0.0000; (* C[7,6]: State 6 direct measurement mapping *)
    mC_Matrix[7, 7] :=   1.0000; (* C[7,7]: State 7 direct measurement mapping *)
    mC_Matrix[7, 8] :=   0.0000; (* C[7,8]: State 8 direct measurement mapping *)
    mC_Matrix[8, 1] :=   0.0000; (* C[8,1]: State 1 direct measurement mapping *)
    mC_Matrix[8, 2] :=   0.0000; (* C[8,2]: State 2 direct measurement mapping *)
    mC_Matrix[8, 3] :=   0.0000; (* C[8,3]: State 3 direct measurement mapping *)
    mC_Matrix[8, 4] :=   0.0000; (* C[8,4]: State 4 direct measurement mapping *)
    mC_Matrix[8, 5] :=   0.0000; (* C[8,5]: State 5 direct measurement mapping *)
    mC_Matrix[8, 6] :=   0.0000; (* C[8,6]: State 6 direct measurement mapping *)
    mC_Matrix[8, 7] :=   0.0000; (* C[8,7]: State 7 direct measurement mapping *)
    mC_Matrix[8, 8] :=   1.0000; (* C[8,8]: State 8 direct measurement mapping *)

    (* --- 4. DISCRETE DIRECT FEEDTHROUGH MATRIX D (8x4) --- *)
    mD_Matrix[1, 1] :=   0.0000; (* D[1,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[1, 2] :=   0.0000; (* D[1,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[1, 3] :=   0.0000; (* D[1,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[1, 4] :=   0.0000; (* D[1,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[2, 1] :=   0.0000; (* D[2,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[2, 2] :=   0.0000; (* D[2,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[2, 3] :=   0.0000; (* D[2,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[2, 4] :=   0.0000; (* D[2,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[3, 1] :=   0.0000; (* D[3,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[3, 2] :=   0.0000; (* D[3,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[3, 3] :=   0.0000; (* D[3,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[3, 4] :=   0.0000; (* D[3,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[4, 1] :=   0.0000; (* D[4,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[4, 2] :=   0.0000; (* D[4,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[4, 3] :=   0.0000; (* D[4,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[4, 4] :=   0.0000; (* D[4,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[5, 1] :=   0.0000; (* D[5,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[5, 2] :=   0.0000; (* D[5,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[5, 3] :=   0.0000; (* D[5,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[5, 4] :=   0.0000; (* D[5,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[6, 1] :=   0.0000; (* D[6,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[6, 2] :=   0.0000; (* D[6,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[6, 3] :=   0.0000; (* D[6,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[6, 4] :=   0.0000; (* D[6,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[7, 1] :=   0.0000; (* D[7,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[7, 2] :=   0.0000; (* D[7,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[7, 3] :=   0.0000; (* D[7,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[7, 4] :=   0.0000; (* D[7,4]: Strictly proper system direct transmission zero *)
    mD_Matrix[8, 1] :=   0.0000; (* D[8,1]: Strictly proper system direct transmission zero *)
    mD_Matrix[8, 2] :=   0.0000; (* D[8,2]: Strictly proper system direct transmission zero *)
    mD_Matrix[8, 3] :=   0.0000; (* D[8,3]: Strictly proper system direct transmission zero *)
    mD_Matrix[8, 4] :=   0.0000; (* D[8,4]: Strictly proper system direct transmission zero *)

    (* --- 5. STEADY-STATE KALMAN INNOVATION GAIN MATRIX K (8x8) --- *)
    mK_KalmanGain[1, 1] :=   0.1850; (* K[1,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 2] :=   0.0025; (* K[1,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 3] :=   0.0017; (* K[1,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 4] :=   0.0013; (* K[1,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 5] :=   0.0010; (* K[1,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 6] :=   0.0008; (* K[1,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 7] :=   0.0007; (* K[1,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[1, 8] :=   0.0006; (* K[1,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 1] :=   0.0025; (* K[2,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 2] :=   0.1650; (* K[2,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 3] :=   0.0025; (* K[2,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 4] :=   0.0017; (* K[2,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 5] :=   0.0013; (* K[2,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 6] :=   0.0010; (* K[2,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 7] :=   0.0008; (* K[2,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[2, 8] :=   0.0007; (* K[2,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 1] :=   0.0017; (* K[3,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 2] :=   0.0025; (* K[3,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 3] :=   0.2100; (* K[3,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 4] :=   0.0025; (* K[3,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 5] :=   0.0017; (* K[3,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 6] :=   0.0013; (* K[3,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 7] :=   0.0010; (* K[3,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[3, 8] :=   0.0008; (* K[3,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 1] :=   0.0013; (* K[4,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 2] :=   0.0017; (* K[4,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 3] :=   0.0025; (* K[4,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 4] :=   0.2450; (* K[4,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 5] :=   0.0025; (* K[4,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 6] :=   0.0017; (* K[4,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 7] :=   0.0013; (* K[4,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[4, 8] :=   0.0010; (* K[4,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 1] :=   0.0010; (* K[5,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 2] :=   0.0013; (* K[5,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 3] :=   0.0017; (* K[5,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 4] :=   0.0025; (* K[5,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 5] :=   0.1450; (* K[5,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 6] :=   0.0025; (* K[5,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 7] :=   0.0017; (* K[5,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[5, 8] :=   0.0013; (* K[5,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 1] :=   0.0008; (* K[6,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 2] :=   0.0010; (* K[6,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 3] :=   0.0013; (* K[6,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 4] :=   0.0017; (* K[6,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 5] :=   0.0025; (* K[6,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 6] :=   0.1900; (* K[6,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 7] :=   0.0025; (* K[6,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[6, 8] :=   0.0017; (* K[6,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 1] :=   0.0007; (* K[7,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 2] :=   0.0008; (* K[7,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 3] :=   0.0010; (* K[7,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 4] :=   0.0013; (* K[7,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 5] :=   0.0017; (* K[7,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 6] :=   0.0025; (* K[7,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 7] :=   0.2200; (* K[7,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[7, 8] :=   0.0025; (* K[7,8]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 1] :=   0.0006; (* K[8,1]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 2] :=   0.0007; (* K[8,2]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 3] :=   0.0008; (* K[8,3]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 4] :=   0.0010; (* K[8,4]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 5] :=   0.0013; (* K[8,5]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 6] :=   0.0017; (* K[8,6]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 7] :=   0.0025; (* K[8,7]: Kalman filter innovation filter gain *)
    mK_KalmanGain[8, 8] :=   0.1250; (* K[8,8]: Kalman filter innovation filter gain *)

    (* --- 6. MPC QUADRATIC STATE ERROR WEIGHTING MATRIX Q (8x8) --- *)
    mQ_StateWeight[1, 1] :=    12.50; (* Q[1,1]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 2] :=     0.00; (* Q[1,2]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 3] :=     0.00; (* Q[1,3]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 4] :=     0.00; (* Q[1,4]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 5] :=     0.00; (* Q[1,5]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 6] :=     0.00; (* Q[1,6]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 7] :=     0.00; (* Q[1,7]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[1, 8] :=     0.00; (* Q[1,8]: State 1 quadratic tracking error penalty *)
    mQ_StateWeight[2, 1] :=     0.00; (* Q[2,1]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 2] :=     8.50; (* Q[2,2]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 3] :=     0.00; (* Q[2,3]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 4] :=     0.00; (* Q[2,4]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 5] :=     0.00; (* Q[2,5]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 6] :=     0.00; (* Q[2,6]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 7] :=     0.00; (* Q[2,7]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[2, 8] :=     0.00; (* Q[2,8]: State 2 quadratic tracking error penalty *)
    mQ_StateWeight[3, 1] :=     0.00; (* Q[3,1]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 2] :=     0.00; (* Q[3,2]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 3] :=    25.00; (* Q[3,3]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 4] :=     0.00; (* Q[3,4]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 5] :=     0.00; (* Q[3,5]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 6] :=     0.00; (* Q[3,6]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 7] :=     0.00; (* Q[3,7]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[3, 8] :=     0.00; (* Q[3,8]: State 3 quadratic tracking error penalty *)
    mQ_StateWeight[4, 1] :=     0.00; (* Q[4,1]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 2] :=     0.00; (* Q[4,2]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 3] :=     0.00; (* Q[4,3]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 4] :=    45.00; (* Q[4,4]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 5] :=     0.00; (* Q[4,5]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 6] :=     0.00; (* Q[4,6]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 7] :=     0.00; (* Q[4,7]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[4, 8] :=     0.00; (* Q[4,8]: State 4 quadratic tracking error penalty *)
    mQ_StateWeight[5, 1] :=     0.00; (* Q[5,1]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 2] :=     0.00; (* Q[5,2]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 3] :=     0.00; (* Q[5,3]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 4] :=     0.00; (* Q[5,4]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 5] :=    35.00; (* Q[5,5]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 6] :=     0.00; (* Q[5,6]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 7] :=     0.00; (* Q[5,7]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[5, 8] :=     0.00; (* Q[5,8]: State 5 quadratic tracking error penalty *)
    mQ_StateWeight[6, 1] :=     0.00; (* Q[6,1]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 2] :=     0.00; (* Q[6,2]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 3] :=     0.00; (* Q[6,3]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 4] :=     0.00; (* Q[6,4]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 5] :=     0.00; (* Q[6,5]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 6] :=    18.00; (* Q[6,6]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 7] :=     0.00; (* Q[6,7]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[6, 8] :=     0.00; (* Q[6,8]: State 6 quadratic tracking error penalty *)
    mQ_StateWeight[7, 1] :=     0.00; (* Q[7,1]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 2] :=     0.00; (* Q[7,2]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 3] :=     0.00; (* Q[7,3]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 4] :=     0.00; (* Q[7,4]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 5] :=     0.00; (* Q[7,5]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 6] :=     0.00; (* Q[7,6]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 7] :=    65.00; (* Q[7,7]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[7, 8] :=     0.00; (* Q[7,8]: State 7 quadratic tracking error penalty *)
    mQ_StateWeight[8, 1] :=     0.00; (* Q[8,1]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 2] :=     0.00; (* Q[8,2]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 3] :=     0.00; (* Q[8,3]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 4] :=     0.00; (* Q[8,4]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 5] :=     0.00; (* Q[8,5]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 6] :=     0.00; (* Q[8,6]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 7] :=     0.00; (* Q[8,7]: State 8 quadratic tracking error penalty *)
    mQ_StateWeight[8, 8] :=    15.00; (* Q[8,8]: State 8 quadratic tracking error penalty *)

    (* --- 7. MPC QUADRATIC ACTUATOR RATE PENALTY MATRIX R (4x4) --- *)
    mR_ActuatorWeight[1, 1] :=     4.50; (* R[1,1]: Actuator 1 effort & slew penalty *)
    mR_ActuatorWeight[1, 2] :=     0.00; (* R[1,2]: Actuator 1 effort & slew penalty *)
    mR_ActuatorWeight[1, 3] :=     0.00; (* R[1,3]: Actuator 1 effort & slew penalty *)
    mR_ActuatorWeight[1, 4] :=     0.00; (* R[1,4]: Actuator 1 effort & slew penalty *)
    mR_ActuatorWeight[2, 1] :=     0.00; (* R[2,1]: Actuator 2 effort & slew penalty *)
    mR_ActuatorWeight[2, 2] :=     3.80; (* R[2,2]: Actuator 2 effort & slew penalty *)
    mR_ActuatorWeight[2, 3] :=     0.00; (* R[2,3]: Actuator 2 effort & slew penalty *)
    mR_ActuatorWeight[2, 4] :=     0.00; (* R[2,4]: Actuator 2 effort & slew penalty *)
    mR_ActuatorWeight[3, 1] :=     0.00; (* R[3,1]: Actuator 3 effort & slew penalty *)
    mR_ActuatorWeight[3, 2] :=     0.00; (* R[3,2]: Actuator 3 effort & slew penalty *)
    mR_ActuatorWeight[3, 3] :=     2.20; (* R[3,3]: Actuator 3 effort & slew penalty *)
    mR_ActuatorWeight[3, 4] :=     0.00; (* R[3,4]: Actuator 3 effort & slew penalty *)
    mR_ActuatorWeight[4, 1] :=     0.00; (* R[4,1]: Actuator 4 effort & slew penalty *)
    mR_ActuatorWeight[4, 2] :=     0.00; (* R[4,2]: Actuator 4 effort & slew penalty *)
    mR_ActuatorWeight[4, 3] :=     0.00; (* R[4,3]: Actuator 4 effort & slew penalty *)
    mR_ActuatorWeight[4, 4] :=     1.80; (* R[4,4]: Actuator 4 effort & slew penalty *)

    (* --- 8. MPC RICCATI TERMINAL STATE COST MATRIX P (8x8) --- *)
    mP_TerminalWeight[1, 1] :=    28.50; (* P[1,1]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 2] :=     0.00; (* P[1,2]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 3] :=     0.00; (* P[1,3]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 4] :=     0.00; (* P[1,4]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 5] :=     0.00; (* P[1,5]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 6] :=     0.00; (* P[1,6]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 7] :=     0.00; (* P[1,7]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[1, 8] :=     0.00; (* P[1,8]: Terminal stage 1 stability Lyapunov weight *)
    mP_TerminalWeight[2, 1] :=     0.00; (* P[2,1]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 2] :=    19.50; (* P[2,2]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 3] :=     0.00; (* P[2,3]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 4] :=     0.00; (* P[2,4]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 5] :=     0.00; (* P[2,5]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 6] :=     0.00; (* P[2,6]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 7] :=     0.00; (* P[2,7]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[2, 8] :=     0.00; (* P[2,8]: Terminal stage 2 stability Lyapunov weight *)
    mP_TerminalWeight[3, 1] :=     0.00; (* P[3,1]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 2] :=     0.00; (* P[3,2]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 3] :=    55.00; (* P[3,3]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 4] :=     0.00; (* P[3,4]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 5] :=     0.00; (* P[3,5]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 6] :=     0.00; (* P[3,6]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 7] :=     0.00; (* P[3,7]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[3, 8] :=     0.00; (* P[3,8]: Terminal stage 3 stability Lyapunov weight *)
    mP_TerminalWeight[4, 1] :=     0.00; (* P[4,1]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 2] :=     0.00; (* P[4,2]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 3] :=     0.00; (* P[4,3]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 4] :=    95.00; (* P[4,4]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 5] :=     0.00; (* P[4,5]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 6] :=     0.00; (* P[4,6]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 7] :=     0.00; (* P[4,7]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[4, 8] :=     0.00; (* P[4,8]: Terminal stage 4 stability Lyapunov weight *)
    mP_TerminalWeight[5, 1] :=     0.00; (* P[5,1]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 2] :=     0.00; (* P[5,2]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 3] :=     0.00; (* P[5,3]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 4] :=     0.00; (* P[5,4]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 5] :=    78.00; (* P[5,5]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 6] :=     0.00; (* P[5,6]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 7] :=     0.00; (* P[5,7]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[5, 8] :=     0.00; (* P[5,8]: Terminal stage 5 stability Lyapunov weight *)
    mP_TerminalWeight[6, 1] :=     0.00; (* P[6,1]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 2] :=     0.00; (* P[6,2]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 3] :=     0.00; (* P[6,3]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 4] :=     0.00; (* P[6,4]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 5] :=     0.00; (* P[6,5]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 6] :=    42.00; (* P[6,6]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 7] :=     0.00; (* P[6,7]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[6, 8] :=     0.00; (* P[6,8]: Terminal stage 6 stability Lyapunov weight *)
    mP_TerminalWeight[7, 1] :=     0.00; (* P[7,1]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 2] :=     0.00; (* P[7,2]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 3] :=     0.00; (* P[7,3]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 4] :=     0.00; (* P[7,4]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 5] :=     0.00; (* P[7,5]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 6] :=     0.00; (* P[7,6]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 7] :=   145.00; (* P[7,7]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[7, 8] :=     0.00; (* P[7,8]: Terminal stage 7 stability Lyapunov weight *)
    mP_TerminalWeight[8, 1] :=     0.00; (* P[8,1]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 2] :=     0.00; (* P[8,2]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 3] :=     0.00; (* P[8,3]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 4] :=     0.00; (* P[8,4]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 5] :=     0.00; (* P[8,5]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 6] :=     0.00; (* P[8,6]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 7] :=     0.00; (* P[8,7]: Terminal stage 8 stability Lyapunov weight *)
    mP_TerminalWeight[8, 8] :=    35.00; (* P[8,8]: Terminal stage 8 stability Lyapunov weight *)

    (* --- 9. NOMINAL STATE REFERENCE VECTOR aX_Reference [1..8] --- *)
    aX_Reference[1] :=  185.00; (* x1 ref: Nominal parison extrusion melt velocity [mm/s] *)
    aX_Reference[2] :=  145.00; (* x2 ref: Target outer diameter die swell ratio [%] *)
    aX_Reference[3] :=  210.00; (* x3 ref: Target parison die head melt pressure [bar] *)
    aX_Reference[4] :=   12.00; (* x4 ref: Target high-pressure main expansion needle blow [bar] *)
    aX_Reference[5] :=  198.50; (* x5 ref: Target bottom pinch-off weld seam interface temp [deg C] *)
    aX_Reference[6] :=   45.00; (* x6 ref: Target cryogenic nitrogen heat extraction rate [kW] *)
    aX_Reference[7] := 3200.00; (* x7 ref: Target pinch-off zone wall thickness [um] *)
    aX_Reference[8] := 2000.00; (* x8 ref: Target clamping toggle lockup tonnage [kN] *)

    (* --- 10. NOMINAL CONTROL INPUT REFERENCE VECTOR aU_Reference [1..4] --- *)
    aU_Reference[1] :=    3.25; (* u1 ref: Nominal axial WDS die gap [mm] *)
    aU_Reference[2] :=    0.00; (* u2 ref: Nominal dynamic PWDS radial ring deformation [%] *)
    aU_Reference[3] :=   12.00; (* u3 ref: Nominal main blow pressure valve setpoint [bar] *)
    aU_Reference[4] :=   65.00; (* u4 ref: Nominal cryogenic N2 circulation valve setpoint [%] *)

    (* --- 11. 128-POINT DYNAMIC PARISON WALL THICKNESS CALIBRATED PROFILE PROGRAM --- *)
    (* Master program for 50-Liter Automotive Multi-Layer Fuel Tank:                   *)
    (* Points 001..018: Tank Neck & Filler Spud (Reinforced heavy wall, WDS = 4.8..5.8 mm) *)
    (* Points 019..052: Upper Saddle Chamber (Asymmetric corner stretch, PWDS active)  *)
    (* Points 053..092: Lower Main Fuel Reservoir & Pump Module Well (High blow-ratio) *)
    (* Points 093..128: Bottom Pinch-off Weld Seam & Tail Flash (Impact reinforcement) *)
    aParisonWDS_SetProfile[  1]     :=  5.600; (* Pt   1: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  1] :=   0.00; (* Pt   1: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  1]      :=   3.200; (* Pt   1: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  1]  :=   0.005; (* Pt   1: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  2]     :=  5.547; (* Pt   2: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  2] :=   0.92; (* Pt   2: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  2]      :=   3.200; (* Pt   2: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  2]  :=   0.005; (* Pt   2: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  3]     :=  5.494; (* Pt   3: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  3] :=   1.81; (* Pt   3: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  3]      :=   3.200; (* Pt   3: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  3]  :=   0.005; (* Pt   3: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  4]     :=  5.441; (* Pt   4: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  4] :=   2.63; (* Pt   4: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  4]      :=   3.200; (* Pt   4: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  4]  :=   0.005; (* Pt   4: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  5]     :=  5.388; (* Pt   5: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  5] :=   3.37; (* Pt   5: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  5]      :=   3.200; (* Pt   5: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  5]  :=   0.005; (* Pt   5: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  6]     :=  5.335; (* Pt   6: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  6] :=   3.99; (* Pt   6: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  6]      :=   3.200; (* Pt   6: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  6]  :=   0.005; (* Pt   6: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  7]     :=  5.282; (* Pt   7: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  7] :=   4.48; (* Pt   7: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  7]      :=   3.200; (* Pt   7: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  7]  :=   0.005; (* Pt   7: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  8]     :=  5.229; (* Pt   8: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  8] :=   4.81; (* Pt   8: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  8]      :=   3.200; (* Pt   8: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  8]  :=   0.005; (* Pt   8: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[  9]     :=  5.176; (* Pt   9: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[  9] :=   4.98; (* Pt   9: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[  9]      :=   3.200; (* Pt   9: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[  9]  :=   0.005; (* Pt   9: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 10]     :=  5.124; (* Pt  10: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 10] :=   4.98; (* Pt  10: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 10]      :=   3.200; (* Pt  10: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 10]  :=   0.005; (* Pt  10: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 11]     :=  5.071; (* Pt  11: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 11] :=   4.81; (* Pt  11: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 11]      :=   3.200; (* Pt  11: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 11]  :=   0.005; (* Pt  11: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 12]     :=  5.018; (* Pt  12: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 12] :=   4.48; (* Pt  12: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 12]      :=   3.200; (* Pt  12: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 12]  :=   0.005; (* Pt  12: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 13]     :=  4.965; (* Pt  13: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 13] :=   3.99; (* Pt  13: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 13]      :=   3.200; (* Pt  13: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 13]  :=   0.005; (* Pt  13: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 14]     :=  4.912; (* Pt  14: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 14] :=   3.37; (* Pt  14: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 14]      :=   3.200; (* Pt  14: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 14]  :=   0.005; (* Pt  14: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 15]     :=  4.859; (* Pt  15: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 15] :=   2.63; (* Pt  15: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 15]      :=   3.200; (* Pt  15: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 15]  :=   0.005; (* Pt  15: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 16]     :=  4.806; (* Pt  16: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 16] :=   1.81; (* Pt  16: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 16]      :=   3.200; (* Pt  16: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 16]  :=   0.005; (* Pt  16: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 17]     :=  4.753; (* Pt  17: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 17] :=   0.92; (* Pt  17: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 17]      :=   3.200; (* Pt  17: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 17]  :=   0.005; (* Pt  17: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 18]     :=  4.700; (* Pt  18: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 18] :=   0.00; (* Pt  18: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 18]      :=   3.200; (* Pt  18: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 18]  :=   0.005; (* Pt  18: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 19]     :=  4.534; (* Pt  19: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 19] :=   3.40; (* Pt  19: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 19]      :=   3.200; (* Pt  19: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 19]  :=   0.005; (* Pt  19: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 20]     :=  4.369; (* Pt  20: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 20] :=   6.68; (* Pt  20: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 20]      :=   3.200; (* Pt  20: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 20]  :=   0.005; (* Pt  20: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 21]     :=  4.207; (* Pt  21: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 21] :=   9.74; (* Pt  21: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 21]      :=   3.200; (* Pt  21: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 21]  :=   0.005; (* Pt  21: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 22]     :=  4.050; (* Pt  22: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 22] :=  12.46; (* Pt  22: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 22]      :=   3.200; (* Pt  22: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 22]  :=   0.005; (* Pt  22: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 23]     :=  3.898; (* Pt  23: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 23] :=  14.76; (* Pt  23: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 23]      :=   3.200; (* Pt  23: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 23]  :=   0.005; (* Pt  23: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 24]     :=  3.752; (* Pt  24: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 24] :=  16.56; (* Pt  24: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 24]      :=   3.200; (* Pt  24: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 24]  :=   0.005; (* Pt  24: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 25]     :=  3.615; (* Pt  25: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 25] :=  17.79; (* Pt  25: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 25]      :=   3.200; (* Pt  25: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 25]  :=   0.005; (* Pt  25: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 26]     :=  3.487; (* Pt  26: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 26] :=  18.42; (* Pt  26: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 26]      :=   3.200; (* Pt  26: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 26]  :=   0.005; (* Pt  26: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 27]     :=  3.370; (* Pt  27: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 27] :=  18.42; (* Pt  27: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 27]      :=   3.200; (* Pt  27: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 27]  :=   0.005; (* Pt  27: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 28]     :=  3.264; (* Pt  28: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 28] :=  17.79; (* Pt  28: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 28]      :=   3.200; (* Pt  28: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 28]  :=   0.005; (* Pt  28: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 29]     :=  3.170; (* Pt  29: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 29] :=  16.56; (* Pt  29: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 29]      :=   3.200; (* Pt  29: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 29]  :=   0.005; (* Pt  29: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 30]     :=  3.089; (* Pt  30: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 30] :=  14.76; (* Pt  30: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 30]      :=   3.200; (* Pt  30: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 30]  :=   0.005; (* Pt  30: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 31]     :=  3.022; (* Pt  31: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 31] :=  12.46; (* Pt  31: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 31]      :=   3.200; (* Pt  31: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 31]  :=   0.005; (* Pt  31: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 32]     :=  2.969; (* Pt  32: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 32] :=   9.74; (* Pt  32: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 32]      :=   3.200; (* Pt  32: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 32]  :=   0.005; (* Pt  32: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 33]     :=  2.931; (* Pt  33: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 33] :=   6.68; (* Pt  33: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 33]      :=   3.200; (* Pt  33: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 33]  :=   0.005; (* Pt  33: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 34]     :=  2.908; (* Pt  34: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 34] :=   3.40; (* Pt  34: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 34]      :=   3.200; (* Pt  34: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 34]  :=   0.005; (* Pt  34: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 35]     :=  2.900; (* Pt  35: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 35] :=   0.00; (* Pt  35: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 35]      :=   3.200; (* Pt  35: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 35]  :=   0.005; (* Pt  35: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 36]     :=  2.908; (* Pt  36: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 36] :=  -3.40; (* Pt  36: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 36]      :=   3.200; (* Pt  36: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 36]  :=   0.005; (* Pt  36: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 37]     :=  2.931; (* Pt  37: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 37] :=  -6.68; (* Pt  37: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 37]      :=   3.200; (* Pt  37: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 37]  :=   0.005; (* Pt  37: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 38]     :=  2.969; (* Pt  38: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 38] :=  -9.74; (* Pt  38: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 38]      :=   3.200; (* Pt  38: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 38]  :=   0.005; (* Pt  38: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 39]     :=  3.022; (* Pt  39: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 39] := -12.46; (* Pt  39: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 39]      :=   3.200; (* Pt  39: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 39]  :=   0.005; (* Pt  39: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 40]     :=  3.089; (* Pt  40: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 40] := -14.76; (* Pt  40: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 40]      :=   3.200; (* Pt  40: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 40]  :=   0.005; (* Pt  40: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 41]     :=  3.170; (* Pt  41: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 41] := -16.56; (* Pt  41: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 41]      :=   3.200; (* Pt  41: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 41]  :=   0.005; (* Pt  41: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 42]     :=  3.264; (* Pt  42: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 42] := -17.79; (* Pt  42: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 42]      :=   3.200; (* Pt  42: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 42]  :=   0.005; (* Pt  42: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 43]     :=  3.370; (* Pt  43: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 43] := -18.42; (* Pt  43: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 43]      :=   3.200; (* Pt  43: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 43]  :=   0.005; (* Pt  43: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 44]     :=  3.487; (* Pt  44: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 44] := -18.42; (* Pt  44: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 44]      :=   3.200; (* Pt  44: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 44]  :=   0.005; (* Pt  44: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 45]     :=  3.615; (* Pt  45: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 45] := -17.79; (* Pt  45: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 45]      :=   3.200; (* Pt  45: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 45]  :=   0.005; (* Pt  45: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 46]     :=  3.752; (* Pt  46: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 46] := -16.56; (* Pt  46: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 46]      :=   3.200; (* Pt  46: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 46]  :=   0.005; (* Pt  46: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 47]     :=  3.898; (* Pt  47: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 47] := -14.76; (* Pt  47: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 47]      :=   3.200; (* Pt  47: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 47]  :=   0.005; (* Pt  47: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 48]     :=  4.050; (* Pt  48: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 48] := -12.46; (* Pt  48: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 48]      :=   3.200; (* Pt  48: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 48]  :=   0.005; (* Pt  48: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 49]     :=  4.207; (* Pt  49: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 49] :=  -9.74; (* Pt  49: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 49]      :=   3.200; (* Pt  49: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 49]  :=   0.005; (* Pt  49: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 50]     :=  4.369; (* Pt  50: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 50] :=  -6.68; (* Pt  50: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 50]      :=   3.200; (* Pt  50: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 50]  :=   0.005; (* Pt  50: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 51]     :=  4.534; (* Pt  51: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 51] :=  -3.40; (* Pt  51: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 51]      :=   3.200; (* Pt  51: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 51]  :=   0.005; (* Pt  51: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 52]     :=  4.700; (* Pt  52: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 52] :=  -0.00; (* Pt  52: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 52]      :=   3.200; (* Pt  52: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 52]  :=   0.005; (* Pt  52: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 53]     :=  2.967; (* Pt  53: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 53] := -11.96; (* Pt  53: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 53]      :=   3.200; (* Pt  53: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 53]  :=   0.005; (* Pt  53: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 54]     :=  3.033; (* Pt  54: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 54] := -11.85; (* Pt  54: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 54]      :=   3.200; (* Pt  54: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 54]  :=   0.005; (* Pt  54: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 55]     :=  3.098; (* Pt  55: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 55] := -11.67; (* Pt  55: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 55]      :=   3.200; (* Pt  55: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 55]  :=   0.005; (* Pt  55: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 56]     :=  3.163; (* Pt  56: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 56] := -11.41; (* Pt  56: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 56]      :=   3.200; (* Pt  56: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 56]  :=   0.005; (* Pt  56: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 57]     :=  3.225; (* Pt  57: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 57] := -11.09; (* Pt  57: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 57]      :=   3.200; (* Pt  57: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 57]  :=   0.005; (* Pt  57: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 58]     :=  3.286; (* Pt  58: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 58] := -10.69; (* Pt  58: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 58]      :=   3.200; (* Pt  58: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 58]  :=   0.005; (* Pt  58: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 59]     :=  3.344; (* Pt  59: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 59] := -10.23; (* Pt  59: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 59]      :=   3.200; (* Pt  59: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 59]  :=   0.005; (* Pt  59: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 60]     :=  3.400; (* Pt  60: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 60] :=  -9.71; (* Pt  60: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 60]      :=   3.200; (* Pt  60: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 60]  :=   0.005; (* Pt  60: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 61]     :=  3.452; (* Pt  61: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 61] :=  -9.12; (* Pt  61: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 61]      :=   3.200; (* Pt  61: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 61]  :=   0.005; (* Pt  61: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 62]     :=  3.501; (* Pt  62: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 62] :=  -8.49; (* Pt  62: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 62]      :=   3.200; (* Pt  62: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 62]  :=   0.005; (* Pt  62: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 63]     :=  3.546; (* Pt  63: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 63] :=  -7.79; (* Pt  63: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 63]      :=   3.200; (* Pt  63: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 63]  :=   0.005; (* Pt  63: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 64]     :=  3.588; (* Pt  64: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 64] :=  -7.05; (* Pt  64: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 64]      :=   3.200; (* Pt  64: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 64]  :=   0.005; (* Pt  64: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 65]     :=  3.625; (* Pt  65: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 65] :=  -6.27; (* Pt  65: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 65]      :=   3.200; (* Pt  65: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 65]  :=   0.005; (* Pt  65: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 66]     :=  3.657; (* Pt  66: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 66] :=  -5.45; (* Pt  66: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 66]      :=   3.200; (* Pt  66: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 66]  :=   0.005; (* Pt  66: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 67]     :=  3.685; (* Pt  67: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 67] :=  -4.59; (* Pt  67: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 67]      :=   3.200; (* Pt  67: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 67]  :=   0.005; (* Pt  67: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 68]     :=  3.708; (* Pt  68: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 68] :=  -3.71; (* Pt  68: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 68]      :=   3.200; (* Pt  68: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 68]  :=   0.005; (* Pt  68: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 69]     :=  3.727; (* Pt  69: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 69] :=  -2.80; (* Pt  69: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 69]      :=   3.200; (* Pt  69: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 69]  :=   0.005; (* Pt  69: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 70]     :=  3.740; (* Pt  70: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 70] :=  -1.88; (* Pt  70: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 70]      :=   3.200; (* Pt  70: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 70]  :=   0.005; (* Pt  70: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 71]     :=  3.747; (* Pt  71: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 71] :=  -0.94; (* Pt  71: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 71]      :=   3.200; (* Pt  71: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 71]  :=   0.005; (* Pt  71: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 72]     :=  3.750; (* Pt  72: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 72] :=  -0.00; (* Pt  72: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 72]      :=   3.200; (* Pt  72: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 72]  :=   0.005; (* Pt  72: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 73]     :=  3.747; (* Pt  73: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 73] :=   0.94; (* Pt  73: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 73]      :=   3.200; (* Pt  73: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 73]  :=   0.005; (* Pt  73: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 74]     :=  3.740; (* Pt  74: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 74] :=   1.88; (* Pt  74: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 74]      :=   3.200; (* Pt  74: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 74]  :=   0.005; (* Pt  74: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 75]     :=  3.727; (* Pt  75: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 75] :=   2.80; (* Pt  75: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 75]      :=   3.200; (* Pt  75: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 75]  :=   0.005; (* Pt  75: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 76]     :=  3.708; (* Pt  76: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 76] :=   3.71; (* Pt  76: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 76]      :=   3.200; (* Pt  76: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 76]  :=   0.005; (* Pt  76: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 77]     :=  3.685; (* Pt  77: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 77] :=   4.59; (* Pt  77: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 77]      :=   3.200; (* Pt  77: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 77]  :=   0.005; (* Pt  77: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 78]     :=  3.657; (* Pt  78: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 78] :=   5.45; (* Pt  78: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 78]      :=   3.200; (* Pt  78: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 78]  :=   0.005; (* Pt  78: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 79]     :=  3.625; (* Pt  79: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 79] :=   6.27; (* Pt  79: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 79]      :=   3.200; (* Pt  79: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 79]  :=   0.005; (* Pt  79: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 80]     :=  3.588; (* Pt  80: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 80] :=   7.05; (* Pt  80: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 80]      :=   3.200; (* Pt  80: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 80]  :=   0.005; (* Pt  80: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 81]     :=  3.546; (* Pt  81: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 81] :=   7.79; (* Pt  81: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 81]      :=   3.200; (* Pt  81: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 81]  :=   0.005; (* Pt  81: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 82]     :=  3.501; (* Pt  82: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 82] :=   8.49; (* Pt  82: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 82]      :=   3.200; (* Pt  82: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 82]  :=   0.005; (* Pt  82: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 83]     :=  3.452; (* Pt  83: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 83] :=   9.12; (* Pt  83: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 83]      :=   3.200; (* Pt  83: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 83]  :=   0.005; (* Pt  83: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 84]     :=  3.400; (* Pt  84: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 84] :=   9.71; (* Pt  84: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 84]      :=   3.200; (* Pt  84: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 84]  :=   0.005; (* Pt  84: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 85]     :=  3.344; (* Pt  85: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 85] :=  10.23; (* Pt  85: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 85]      :=   3.200; (* Pt  85: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 85]  :=   0.005; (* Pt  85: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 86]     :=  3.286; (* Pt  86: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 86] :=  10.69; (* Pt  86: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 86]      :=   3.200; (* Pt  86: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 86]  :=   0.005; (* Pt  86: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 87]     :=  3.225; (* Pt  87: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 87] :=  11.09; (* Pt  87: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 87]      :=   3.200; (* Pt  87: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 87]  :=   0.005; (* Pt  87: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 88]     :=  3.163; (* Pt  88: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 88] :=  11.41; (* Pt  88: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 88]      :=   3.200; (* Pt  88: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 88]  :=   0.005; (* Pt  88: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 89]     :=  3.098; (* Pt  89: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 89] :=  11.67; (* Pt  89: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 89]      :=   3.200; (* Pt  89: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 89]  :=   0.005; (* Pt  89: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 90]     :=  3.033; (* Pt  90: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 90] :=  11.85; (* Pt  90: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 90]      :=   3.200; (* Pt  90: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 90]  :=   0.005; (* Pt  90: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 91]     :=  2.967; (* Pt  91: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 91] :=  11.96; (* Pt  91: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 91]      :=   3.200; (* Pt  91: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 91]  :=   0.005; (* Pt  91: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 92]     :=  2.900; (* Pt  92: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 92] :=  12.00; (* Pt  92: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 92]      :=   3.200; (* Pt  92: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 92]  :=   0.005; (* Pt  92: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 93]     :=  3.801; (* Pt  93: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 93] :=   0.70; (* Pt  93: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 93]      :=   3.200; (* Pt  93: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 93]  :=   0.005; (* Pt  93: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 94]     :=  3.853; (* Pt  94: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 94] :=   1.39; (* Pt  94: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 94]      :=   3.200; (* Pt  94: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 94]  :=   0.005; (* Pt  94: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 95]     :=  3.904; (* Pt  95: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 95] :=   2.07; (* Pt  95: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 95]      :=   3.200; (* Pt  95: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 95]  :=   0.005; (* Pt  95: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 96]     :=  3.956; (* Pt  96: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 96] :=   2.74; (* Pt  96: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 96]      :=   3.200; (* Pt  96: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 96]  :=   0.005; (* Pt  96: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 97]     :=  4.007; (* Pt  97: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 97] :=   3.38; (* Pt  97: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 97]      :=   3.200; (* Pt  97: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 97]  :=   0.005; (* Pt  97: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 98]     :=  4.058; (* Pt  98: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 98] :=   4.00; (* Pt  98: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 98]      :=   3.200; (* Pt  98: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 98]  :=   0.005; (* Pt  98: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[ 99]     :=  4.110; (* Pt  99: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[ 99] :=   4.59; (* Pt  99: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[ 99]      :=   3.200; (* Pt  99: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[ 99]  :=   0.005; (* Pt  99: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[100]     :=  4.161; (* Pt 100: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[100] :=   5.14; (* Pt 100: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[100]      :=   3.200; (* Pt 100: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[100]  :=   0.005; (* Pt 100: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[101]     :=  4.213; (* Pt 101: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[101] :=   5.66; (* Pt 101: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[101]      :=   3.200; (* Pt 101: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[101]  :=   0.005; (* Pt 101: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[102]     :=  4.264; (* Pt 102: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[102] :=   6.13; (* Pt 102: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[102]      :=   3.200; (* Pt 102: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[102]  :=   0.005; (* Pt 102: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[103]     :=  4.315; (* Pt 103: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[103] :=   6.55; (* Pt 103: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[103]      :=   3.200; (* Pt 103: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[103]  :=   0.005; (* Pt 103: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[104]     :=  4.367; (* Pt 104: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[104] :=   6.93; (* Pt 104: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[104]      :=   3.200; (* Pt 104: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[104]  :=   0.005; (* Pt 104: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[105]     :=  4.418; (* Pt 105: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[105] :=   7.25; (* Pt 105: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[105]      :=   3.200; (* Pt 105: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[105]  :=   0.005; (* Pt 105: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[106]     :=  4.469; (* Pt 106: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[106] :=   7.52; (* Pt 106: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[106]      :=   3.200; (* Pt 106: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[106]  :=   0.005; (* Pt 106: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[107]     :=  4.521; (* Pt 107: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[107] :=   7.73; (* Pt 107: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[107]      :=   3.200; (* Pt 107: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[107]  :=   0.005; (* Pt 107: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[108]     :=  4.572; (* Pt 108: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[108] :=   7.88; (* Pt 108: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[108]      :=   3.200; (* Pt 108: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[108]  :=   0.005; (* Pt 108: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[109]     :=  4.624; (* Pt 109: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[109] :=   7.97; (* Pt 109: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[109]      :=   3.200; (* Pt 109: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[109]  :=   0.005; (* Pt 109: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[110]     :=  4.675; (* Pt 110: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[110] :=   8.00; (* Pt 110: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[110]      :=   3.200; (* Pt 110: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[110]  :=   0.005; (* Pt 110: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[111]     :=  4.726; (* Pt 111: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[111] :=   7.97; (* Pt 111: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[111]      :=   3.200; (* Pt 111: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[111]  :=   0.005; (* Pt 111: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[112]     :=  4.778; (* Pt 112: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[112] :=   7.88; (* Pt 112: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[112]      :=   3.200; (* Pt 112: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[112]  :=   0.005; (* Pt 112: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[113]     :=  4.829; (* Pt 113: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[113] :=   7.73; (* Pt 113: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[113]      :=   3.200; (* Pt 113: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[113]  :=   0.005; (* Pt 113: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[114]     :=  4.881; (* Pt 114: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[114] :=   7.52; (* Pt 114: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[114]      :=   3.200; (* Pt 114: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[114]  :=   0.005; (* Pt 114: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[115]     :=  4.932; (* Pt 115: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[115] :=   7.25; (* Pt 115: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[115]      :=   3.200; (* Pt 115: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[115]  :=   0.005; (* Pt 115: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[116]     :=  4.983; (* Pt 116: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[116] :=   6.93; (* Pt 116: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[116]      :=   3.200; (* Pt 116: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[116]  :=   0.005; (* Pt 116: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[117]     :=  5.035; (* Pt 117: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[117] :=   6.55; (* Pt 117: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[117]      :=   3.200; (* Pt 117: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[117]  :=   0.005; (* Pt 117: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[118]     :=  5.086; (* Pt 118: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[118] :=   6.13; (* Pt 118: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[118]      :=   3.200; (* Pt 118: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[118]  :=   0.005; (* Pt 118: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[119]     :=  5.138; (* Pt 119: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[119] :=   5.66; (* Pt 119: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[119]      :=   3.200; (* Pt 119: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[119]  :=   0.005; (* Pt 119: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[120]     :=  5.189; (* Pt 120: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[120] :=   5.14; (* Pt 120: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[120]      :=   3.200; (* Pt 120: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[120]  :=   0.005; (* Pt 120: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[121]     :=  5.240; (* Pt 121: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[121] :=   4.59; (* Pt 121: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[121]      :=   3.200; (* Pt 121: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[121]  :=   0.005; (* Pt 121: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[122]     :=  5.292; (* Pt 122: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[122] :=   4.00; (* Pt 122: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[122]      :=   3.200; (* Pt 122: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[122]  :=   0.005; (* Pt 122: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[123]     :=  5.343; (* Pt 123: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[123] :=   3.38; (* Pt 123: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[123]      :=   3.200; (* Pt 123: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[123]  :=   0.005; (* Pt 123: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[124]     :=  5.394; (* Pt 124: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[124] :=   2.74; (* Pt 124: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[124]      :=   3.200; (* Pt 124: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[124]  :=   0.005; (* Pt 124: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[125]     :=  5.446; (* Pt 125: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[125] :=   2.07; (* Pt 125: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[125]      :=   3.200; (* Pt 125: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[125]  :=   0.005; (* Pt 125: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[126]     :=  5.497; (* Pt 126: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[126] :=   1.39; (* Pt 126: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[126]      :=   3.200; (* Pt 126: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[126]  :=   0.005; (* Pt 126: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[127]     :=  5.549; (* Pt 127: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[127] :=   0.70; (* Pt 127: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[127]      :=   3.200; (* Pt 127: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[127]  :=   0.005; (* Pt 127: Baseline wall thickness variance [mm2] *)
    aParisonWDS_SetProfile[128]     :=  5.600; (* Pt 128: WDS axial slit gap setpoint [mm] *)
    aParisonPWDS_RadialProfile[128] :=   0.00; (* Pt 128: PWDS radial deformation setpoint [%] *)
    aParisonActualProfile[128]      :=   3.200; (* Pt 128: Initial actual thickness baseline [mm] *)
    aParisonThicknessVariance[128]  :=   0.005; (* Pt 128: Baseline wall thickness variance [mm2] *)

    (* --- 12. INITIALIZE MPC PREDICTION TRAJECTORIES (Horizon N=8) --- *)
    aX_Traj[0, 1] := aX_Reference[1]; (* Horizon stage 0, State 1 initial estimate *)
    aX_Traj[0, 2] := aX_Reference[2]; (* Horizon stage 0, State 2 initial estimate *)
    aX_Traj[0, 3] := aX_Reference[3]; (* Horizon stage 0, State 3 initial estimate *)
    aX_Traj[0, 4] := aX_Reference[4]; (* Horizon stage 0, State 4 initial estimate *)
    aX_Traj[0, 5] := aX_Reference[5]; (* Horizon stage 0, State 5 initial estimate *)
    aX_Traj[0, 6] := aX_Reference[6]; (* Horizon stage 0, State 6 initial estimate *)
    aX_Traj[0, 7] := aX_Reference[7]; (* Horizon stage 0, State 7 initial estimate *)
    aX_Traj[0, 8] := aX_Reference[8]; (* Horizon stage 0, State 8 initial estimate *)
    aX_Traj[1, 1] := aX_Reference[1]; (* Horizon stage 1, State 1 initial estimate *)
    aX_Traj[1, 2] := aX_Reference[2]; (* Horizon stage 1, State 2 initial estimate *)
    aX_Traj[1, 3] := aX_Reference[3]; (* Horizon stage 1, State 3 initial estimate *)
    aX_Traj[1, 4] := aX_Reference[4]; (* Horizon stage 1, State 4 initial estimate *)
    aX_Traj[1, 5] := aX_Reference[5]; (* Horizon stage 1, State 5 initial estimate *)
    aX_Traj[1, 6] := aX_Reference[6]; (* Horizon stage 1, State 6 initial estimate *)
    aX_Traj[1, 7] := aX_Reference[7]; (* Horizon stage 1, State 7 initial estimate *)
    aX_Traj[1, 8] := aX_Reference[8]; (* Horizon stage 1, State 8 initial estimate *)
    aX_Traj[2, 1] := aX_Reference[1]; (* Horizon stage 2, State 1 initial estimate *)
    aX_Traj[2, 2] := aX_Reference[2]; (* Horizon stage 2, State 2 initial estimate *)
    aX_Traj[2, 3] := aX_Reference[3]; (* Horizon stage 2, State 3 initial estimate *)
    aX_Traj[2, 4] := aX_Reference[4]; (* Horizon stage 2, State 4 initial estimate *)
    aX_Traj[2, 5] := aX_Reference[5]; (* Horizon stage 2, State 5 initial estimate *)
    aX_Traj[2, 6] := aX_Reference[6]; (* Horizon stage 2, State 6 initial estimate *)
    aX_Traj[2, 7] := aX_Reference[7]; (* Horizon stage 2, State 7 initial estimate *)
    aX_Traj[2, 8] := aX_Reference[8]; (* Horizon stage 2, State 8 initial estimate *)
    aX_Traj[3, 1] := aX_Reference[1]; (* Horizon stage 3, State 1 initial estimate *)
    aX_Traj[3, 2] := aX_Reference[2]; (* Horizon stage 3, State 2 initial estimate *)
    aX_Traj[3, 3] := aX_Reference[3]; (* Horizon stage 3, State 3 initial estimate *)
    aX_Traj[3, 4] := aX_Reference[4]; (* Horizon stage 3, State 4 initial estimate *)
    aX_Traj[3, 5] := aX_Reference[5]; (* Horizon stage 3, State 5 initial estimate *)
    aX_Traj[3, 6] := aX_Reference[6]; (* Horizon stage 3, State 6 initial estimate *)
    aX_Traj[3, 7] := aX_Reference[7]; (* Horizon stage 3, State 7 initial estimate *)
    aX_Traj[3, 8] := aX_Reference[8]; (* Horizon stage 3, State 8 initial estimate *)
    aX_Traj[4, 1] := aX_Reference[1]; (* Horizon stage 4, State 1 initial estimate *)
    aX_Traj[4, 2] := aX_Reference[2]; (* Horizon stage 4, State 2 initial estimate *)
    aX_Traj[4, 3] := aX_Reference[3]; (* Horizon stage 4, State 3 initial estimate *)
    aX_Traj[4, 4] := aX_Reference[4]; (* Horizon stage 4, State 4 initial estimate *)
    aX_Traj[4, 5] := aX_Reference[5]; (* Horizon stage 4, State 5 initial estimate *)
    aX_Traj[4, 6] := aX_Reference[6]; (* Horizon stage 4, State 6 initial estimate *)
    aX_Traj[4, 7] := aX_Reference[7]; (* Horizon stage 4, State 7 initial estimate *)
    aX_Traj[4, 8] := aX_Reference[8]; (* Horizon stage 4, State 8 initial estimate *)
    aX_Traj[5, 1] := aX_Reference[1]; (* Horizon stage 5, State 1 initial estimate *)
    aX_Traj[5, 2] := aX_Reference[2]; (* Horizon stage 5, State 2 initial estimate *)
    aX_Traj[5, 3] := aX_Reference[3]; (* Horizon stage 5, State 3 initial estimate *)
    aX_Traj[5, 4] := aX_Reference[4]; (* Horizon stage 5, State 4 initial estimate *)
    aX_Traj[5, 5] := aX_Reference[5]; (* Horizon stage 5, State 5 initial estimate *)
    aX_Traj[5, 6] := aX_Reference[6]; (* Horizon stage 5, State 6 initial estimate *)
    aX_Traj[5, 7] := aX_Reference[7]; (* Horizon stage 5, State 7 initial estimate *)
    aX_Traj[5, 8] := aX_Reference[8]; (* Horizon stage 5, State 8 initial estimate *)
    aX_Traj[6, 1] := aX_Reference[1]; (* Horizon stage 6, State 1 initial estimate *)
    aX_Traj[6, 2] := aX_Reference[2]; (* Horizon stage 6, State 2 initial estimate *)
    aX_Traj[6, 3] := aX_Reference[3]; (* Horizon stage 6, State 3 initial estimate *)
    aX_Traj[6, 4] := aX_Reference[4]; (* Horizon stage 6, State 4 initial estimate *)
    aX_Traj[6, 5] := aX_Reference[5]; (* Horizon stage 6, State 5 initial estimate *)
    aX_Traj[6, 6] := aX_Reference[6]; (* Horizon stage 6, State 6 initial estimate *)
    aX_Traj[6, 7] := aX_Reference[7]; (* Horizon stage 6, State 7 initial estimate *)
    aX_Traj[6, 8] := aX_Reference[8]; (* Horizon stage 6, State 8 initial estimate *)
    aX_Traj[7, 1] := aX_Reference[1]; (* Horizon stage 7, State 1 initial estimate *)
    aX_Traj[7, 2] := aX_Reference[2]; (* Horizon stage 7, State 2 initial estimate *)
    aX_Traj[7, 3] := aX_Reference[3]; (* Horizon stage 7, State 3 initial estimate *)
    aX_Traj[7, 4] := aX_Reference[4]; (* Horizon stage 7, State 4 initial estimate *)
    aX_Traj[7, 5] := aX_Reference[5]; (* Horizon stage 7, State 5 initial estimate *)
    aX_Traj[7, 6] := aX_Reference[6]; (* Horizon stage 7, State 6 initial estimate *)
    aX_Traj[7, 7] := aX_Reference[7]; (* Horizon stage 7, State 7 initial estimate *)
    aX_Traj[7, 8] := aX_Reference[8]; (* Horizon stage 7, State 8 initial estimate *)
    aX_Traj[8, 1] := aX_Reference[1]; (* Horizon stage 8, State 1 initial estimate *)
    aX_Traj[8, 2] := aX_Reference[2]; (* Horizon stage 8, State 2 initial estimate *)
    aX_Traj[8, 3] := aX_Reference[3]; (* Horizon stage 8, State 3 initial estimate *)
    aX_Traj[8, 4] := aX_Reference[4]; (* Horizon stage 8, State 4 initial estimate *)
    aX_Traj[8, 5] := aX_Reference[5]; (* Horizon stage 8, State 5 initial estimate *)
    aX_Traj[8, 6] := aX_Reference[6]; (* Horizon stage 8, State 6 initial estimate *)
    aX_Traj[8, 7] := aX_Reference[7]; (* Horizon stage 8, State 7 initial estimate *)
    aX_Traj[8, 8] := aX_Reference[8]; (* Horizon stage 8, State 8 initial estimate *)

    aU_Traj[0, 1] := aU_Reference[1]; (* Horizon stage 0, Control 1 initial estimate *)
    aU_Traj[0, 2] := aU_Reference[2]; (* Horizon stage 0, Control 2 initial estimate *)
    aU_Traj[0, 3] := aU_Reference[3]; (* Horizon stage 0, Control 3 initial estimate *)
    aU_Traj[0, 4] := aU_Reference[4]; (* Horizon stage 0, Control 4 initial estimate *)
    aU_Traj[1, 1] := aU_Reference[1]; (* Horizon stage 1, Control 1 initial estimate *)
    aU_Traj[1, 2] := aU_Reference[2]; (* Horizon stage 1, Control 2 initial estimate *)
    aU_Traj[1, 3] := aU_Reference[3]; (* Horizon stage 1, Control 3 initial estimate *)
    aU_Traj[1, 4] := aU_Reference[4]; (* Horizon stage 1, Control 4 initial estimate *)
    aU_Traj[2, 1] := aU_Reference[1]; (* Horizon stage 2, Control 1 initial estimate *)
    aU_Traj[2, 2] := aU_Reference[2]; (* Horizon stage 2, Control 2 initial estimate *)
    aU_Traj[2, 3] := aU_Reference[3]; (* Horizon stage 2, Control 3 initial estimate *)
    aU_Traj[2, 4] := aU_Reference[4]; (* Horizon stage 2, Control 4 initial estimate *)
    aU_Traj[3, 1] := aU_Reference[1]; (* Horizon stage 3, Control 1 initial estimate *)
    aU_Traj[3, 2] := aU_Reference[2]; (* Horizon stage 3, Control 2 initial estimate *)
    aU_Traj[3, 3] := aU_Reference[3]; (* Horizon stage 3, Control 3 initial estimate *)
    aU_Traj[3, 4] := aU_Reference[4]; (* Horizon stage 3, Control 4 initial estimate *)
    aU_Traj[4, 1] := aU_Reference[1]; (* Horizon stage 4, Control 1 initial estimate *)
    aU_Traj[4, 2] := aU_Reference[2]; (* Horizon stage 4, Control 2 initial estimate *)
    aU_Traj[4, 3] := aU_Reference[3]; (* Horizon stage 4, Control 3 initial estimate *)
    aU_Traj[4, 4] := aU_Reference[4]; (* Horizon stage 4, Control 4 initial estimate *)
    aU_Traj[5, 1] := aU_Reference[1]; (* Horizon stage 5, Control 1 initial estimate *)
    aU_Traj[5, 2] := aU_Reference[2]; (* Horizon stage 5, Control 2 initial estimate *)
    aU_Traj[5, 3] := aU_Reference[3]; (* Horizon stage 5, Control 3 initial estimate *)
    aU_Traj[5, 4] := aU_Reference[4]; (* Horizon stage 5, Control 4 initial estimate *)
    aU_Traj[6, 1] := aU_Reference[1]; (* Horizon stage 6, Control 1 initial estimate *)
    aU_Traj[6, 2] := aU_Reference[2]; (* Horizon stage 6, Control 2 initial estimate *)
    aU_Traj[6, 3] := aU_Reference[3]; (* Horizon stage 6, Control 3 initial estimate *)
    aU_Traj[6, 4] := aU_Reference[4]; (* Horizon stage 6, Control 4 initial estimate *)
    aU_Traj[7, 1] := aU_Reference[1]; (* Horizon stage 7, Control 1 initial estimate *)
    aU_Traj[7, 2] := aU_Reference[2]; (* Horizon stage 7, Control 2 initial estimate *)
    aU_Traj[7, 3] := aU_Reference[3]; (* Horizon stage 7, Control 3 initial estimate *)
    aU_Traj[7, 4] := aU_Reference[4]; (* Horizon stage 7, Control 4 initial estimate *)

    aLambda_Costate[0, 1] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 1 *)
    aLambda_Costate[0, 2] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 2 *)
    aLambda_Costate[0, 3] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 3 *)
    aLambda_Costate[0, 4] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 4 *)
    aLambda_Costate[0, 5] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 5 *)
    aLambda_Costate[0, 6] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 6 *)
    aLambda_Costate[0, 7] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 7 *)
    aLambda_Costate[0, 8] := 0.0000; (* Horizon stage 0, Adjoint costate multiplier 8 *)
    aLambda_Costate[1, 1] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 1 *)
    aLambda_Costate[1, 2] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 2 *)
    aLambda_Costate[1, 3] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 3 *)
    aLambda_Costate[1, 4] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 4 *)
    aLambda_Costate[1, 5] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 5 *)
    aLambda_Costate[1, 6] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 6 *)
    aLambda_Costate[1, 7] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 7 *)
    aLambda_Costate[1, 8] := 0.0000; (* Horizon stage 1, Adjoint costate multiplier 8 *)
    aLambda_Costate[2, 1] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 1 *)
    aLambda_Costate[2, 2] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 2 *)
    aLambda_Costate[2, 3] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 3 *)
    aLambda_Costate[2, 4] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 4 *)
    aLambda_Costate[2, 5] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 5 *)
    aLambda_Costate[2, 6] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 6 *)
    aLambda_Costate[2, 7] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 7 *)
    aLambda_Costate[2, 8] := 0.0000; (* Horizon stage 2, Adjoint costate multiplier 8 *)
    aLambda_Costate[3, 1] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 1 *)
    aLambda_Costate[3, 2] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 2 *)
    aLambda_Costate[3, 3] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 3 *)
    aLambda_Costate[3, 4] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 4 *)
    aLambda_Costate[3, 5] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 5 *)
    aLambda_Costate[3, 6] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 6 *)
    aLambda_Costate[3, 7] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 7 *)
    aLambda_Costate[3, 8] := 0.0000; (* Horizon stage 3, Adjoint costate multiplier 8 *)
    aLambda_Costate[4, 1] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 1 *)
    aLambda_Costate[4, 2] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 2 *)
    aLambda_Costate[4, 3] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 3 *)
    aLambda_Costate[4, 4] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 4 *)
    aLambda_Costate[4, 5] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 5 *)
    aLambda_Costate[4, 6] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 6 *)
    aLambda_Costate[4, 7] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 7 *)
    aLambda_Costate[4, 8] := 0.0000; (* Horizon stage 4, Adjoint costate multiplier 8 *)
    aLambda_Costate[5, 1] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 1 *)
    aLambda_Costate[5, 2] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 2 *)
    aLambda_Costate[5, 3] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 3 *)
    aLambda_Costate[5, 4] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 4 *)
    aLambda_Costate[5, 5] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 5 *)
    aLambda_Costate[5, 6] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 6 *)
    aLambda_Costate[5, 7] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 7 *)
    aLambda_Costate[5, 8] := 0.0000; (* Horizon stage 5, Adjoint costate multiplier 8 *)
    aLambda_Costate[6, 1] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 1 *)
    aLambda_Costate[6, 2] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 2 *)
    aLambda_Costate[6, 3] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 3 *)
    aLambda_Costate[6, 4] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 4 *)
    aLambda_Costate[6, 5] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 5 *)
    aLambda_Costate[6, 6] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 6 *)
    aLambda_Costate[6, 7] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 7 *)
    aLambda_Costate[6, 8] := 0.0000; (* Horizon stage 6, Adjoint costate multiplier 8 *)
    aLambda_Costate[7, 1] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 1 *)
    aLambda_Costate[7, 2] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 2 *)
    aLambda_Costate[7, 3] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 3 *)
    aLambda_Costate[7, 4] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 4 *)
    aLambda_Costate[7, 5] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 5 *)
    aLambda_Costate[7, 6] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 6 *)
    aLambda_Costate[7, 7] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 7 *)
    aLambda_Costate[7, 8] := 0.0000; (* Horizon stage 7, Adjoint costate multiplier 8 *)
    aLambda_Costate[8, 1] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 1 *)
    aLambda_Costate[8, 2] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 2 *)
    aLambda_Costate[8, 3] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 3 *)
    aLambda_Costate[8, 4] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 4 *)
    aLambda_Costate[8, 5] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 5 *)
    aLambda_Costate[8, 6] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 6 *)
    aLambda_Costate[8, 7] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 7 *)
    aLambda_Costate[8, 8] := 0.0000; (* Horizon stage 8, Adjoint costate multiplier 8 *)

    (* --- 13. INITIALIZE SPC ROLLING HISTORY BUFFERS (50 SAMPLES) --- *)
    aPartWeightHistory[ 1]    := 6250.000; (* History slot  1: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 1] := 3.200;    (* History slot  1: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 1]        := 50.050;   (* History slot  1: Initial baseline volume [L] *)
    aPartWeightHistory[ 2]    := 6250.000; (* History slot  2: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 2] := 3.200;    (* History slot  2: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 2]        := 50.050;   (* History slot  2: Initial baseline volume [L] *)
    aPartWeightHistory[ 3]    := 6250.000; (* History slot  3: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 3] := 3.200;    (* History slot  3: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 3]        := 50.050;   (* History slot  3: Initial baseline volume [L] *)
    aPartWeightHistory[ 4]    := 6250.000; (* History slot  4: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 4] := 3.200;    (* History slot  4: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 4]        := 50.050;   (* History slot  4: Initial baseline volume [L] *)
    aPartWeightHistory[ 5]    := 6250.000; (* History slot  5: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 5] := 3.200;    (* History slot  5: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 5]        := 50.050;   (* History slot  5: Initial baseline volume [L] *)
    aPartWeightHistory[ 6]    := 6250.000; (* History slot  6: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 6] := 3.200;    (* History slot  6: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 6]        := 50.050;   (* History slot  6: Initial baseline volume [L] *)
    aPartWeightHistory[ 7]    := 6250.000; (* History slot  7: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 7] := 3.200;    (* History slot  7: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 7]        := 50.050;   (* History slot  7: Initial baseline volume [L] *)
    aPartWeightHistory[ 8]    := 6250.000; (* History slot  8: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 8] := 3.200;    (* History slot  8: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 8]        := 50.050;   (* History slot  8: Initial baseline volume [L] *)
    aPartWeightHistory[ 9]    := 6250.000; (* History slot  9: Initial baseline part weight [g] *)
    aWallThicknessHistory[ 9] := 3.200;    (* History slot  9: Initial baseline wall thickness [mm] *)
    aVolumeHistory[ 9]        := 50.050;   (* History slot  9: Initial baseline volume [L] *)
    aPartWeightHistory[10]    := 6250.000; (* History slot 10: Initial baseline part weight [g] *)
    aWallThicknessHistory[10] := 3.200;    (* History slot 10: Initial baseline wall thickness [mm] *)
    aVolumeHistory[10]        := 50.050;   (* History slot 10: Initial baseline volume [L] *)
    aPartWeightHistory[11]    := 6250.000; (* History slot 11: Initial baseline part weight [g] *)
    aWallThicknessHistory[11] := 3.200;    (* History slot 11: Initial baseline wall thickness [mm] *)
    aVolumeHistory[11]        := 50.050;   (* History slot 11: Initial baseline volume [L] *)
    aPartWeightHistory[12]    := 6250.000; (* History slot 12: Initial baseline part weight [g] *)
    aWallThicknessHistory[12] := 3.200;    (* History slot 12: Initial baseline wall thickness [mm] *)
    aVolumeHistory[12]        := 50.050;   (* History slot 12: Initial baseline volume [L] *)
    aPartWeightHistory[13]    := 6250.000; (* History slot 13: Initial baseline part weight [g] *)
    aWallThicknessHistory[13] := 3.200;    (* History slot 13: Initial baseline wall thickness [mm] *)
    aVolumeHistory[13]        := 50.050;   (* History slot 13: Initial baseline volume [L] *)
    aPartWeightHistory[14]    := 6250.000; (* History slot 14: Initial baseline part weight [g] *)
    aWallThicknessHistory[14] := 3.200;    (* History slot 14: Initial baseline wall thickness [mm] *)
    aVolumeHistory[14]        := 50.050;   (* History slot 14: Initial baseline volume [L] *)
    aPartWeightHistory[15]    := 6250.000; (* History slot 15: Initial baseline part weight [g] *)
    aWallThicknessHistory[15] := 3.200;    (* History slot 15: Initial baseline wall thickness [mm] *)
    aVolumeHistory[15]        := 50.050;   (* History slot 15: Initial baseline volume [L] *)
    aPartWeightHistory[16]    := 6250.000; (* History slot 16: Initial baseline part weight [g] *)
    aWallThicknessHistory[16] := 3.200;    (* History slot 16: Initial baseline wall thickness [mm] *)
    aVolumeHistory[16]        := 50.050;   (* History slot 16: Initial baseline volume [L] *)
    aPartWeightHistory[17]    := 6250.000; (* History slot 17: Initial baseline part weight [g] *)
    aWallThicknessHistory[17] := 3.200;    (* History slot 17: Initial baseline wall thickness [mm] *)
    aVolumeHistory[17]        := 50.050;   (* History slot 17: Initial baseline volume [L] *)
    aPartWeightHistory[18]    := 6250.000; (* History slot 18: Initial baseline part weight [g] *)
    aWallThicknessHistory[18] := 3.200;    (* History slot 18: Initial baseline wall thickness [mm] *)
    aVolumeHistory[18]        := 50.050;   (* History slot 18: Initial baseline volume [L] *)
    aPartWeightHistory[19]    := 6250.000; (* History slot 19: Initial baseline part weight [g] *)
    aWallThicknessHistory[19] := 3.200;    (* History slot 19: Initial baseline wall thickness [mm] *)
    aVolumeHistory[19]        := 50.050;   (* History slot 19: Initial baseline volume [L] *)
    aPartWeightHistory[20]    := 6250.000; (* History slot 20: Initial baseline part weight [g] *)
    aWallThicknessHistory[20] := 3.200;    (* History slot 20: Initial baseline wall thickness [mm] *)
    aVolumeHistory[20]        := 50.050;   (* History slot 20: Initial baseline volume [L] *)
    aPartWeightHistory[21]    := 6250.000; (* History slot 21: Initial baseline part weight [g] *)
    aWallThicknessHistory[21] := 3.200;    (* History slot 21: Initial baseline wall thickness [mm] *)
    aVolumeHistory[21]        := 50.050;   (* History slot 21: Initial baseline volume [L] *)
    aPartWeightHistory[22]    := 6250.000; (* History slot 22: Initial baseline part weight [g] *)
    aWallThicknessHistory[22] := 3.200;    (* History slot 22: Initial baseline wall thickness [mm] *)
    aVolumeHistory[22]        := 50.050;   (* History slot 22: Initial baseline volume [L] *)
    aPartWeightHistory[23]    := 6250.000; (* History slot 23: Initial baseline part weight [g] *)
    aWallThicknessHistory[23] := 3.200;    (* History slot 23: Initial baseline wall thickness [mm] *)
    aVolumeHistory[23]        := 50.050;   (* History slot 23: Initial baseline volume [L] *)
    aPartWeightHistory[24]    := 6250.000; (* History slot 24: Initial baseline part weight [g] *)
    aWallThicknessHistory[24] := 3.200;    (* History slot 24: Initial baseline wall thickness [mm] *)
    aVolumeHistory[24]        := 50.050;   (* History slot 24: Initial baseline volume [L] *)
    aPartWeightHistory[25]    := 6250.000; (* History slot 25: Initial baseline part weight [g] *)
    aWallThicknessHistory[25] := 3.200;    (* History slot 25: Initial baseline wall thickness [mm] *)
    aVolumeHistory[25]        := 50.050;   (* History slot 25: Initial baseline volume [L] *)
    aPartWeightHistory[26]    := 6250.000; (* History slot 26: Initial baseline part weight [g] *)
    aWallThicknessHistory[26] := 3.200;    (* History slot 26: Initial baseline wall thickness [mm] *)
    aVolumeHistory[26]        := 50.050;   (* History slot 26: Initial baseline volume [L] *)
    aPartWeightHistory[27]    := 6250.000; (* History slot 27: Initial baseline part weight [g] *)
    aWallThicknessHistory[27] := 3.200;    (* History slot 27: Initial baseline wall thickness [mm] *)
    aVolumeHistory[27]        := 50.050;   (* History slot 27: Initial baseline volume [L] *)
    aPartWeightHistory[28]    := 6250.000; (* History slot 28: Initial baseline part weight [g] *)
    aWallThicknessHistory[28] := 3.200;    (* History slot 28: Initial baseline wall thickness [mm] *)
    aVolumeHistory[28]        := 50.050;   (* History slot 28: Initial baseline volume [L] *)
    aPartWeightHistory[29]    := 6250.000; (* History slot 29: Initial baseline part weight [g] *)
    aWallThicknessHistory[29] := 3.200;    (* History slot 29: Initial baseline wall thickness [mm] *)
    aVolumeHistory[29]        := 50.050;   (* History slot 29: Initial baseline volume [L] *)
    aPartWeightHistory[30]    := 6250.000; (* History slot 30: Initial baseline part weight [g] *)
    aWallThicknessHistory[30] := 3.200;    (* History slot 30: Initial baseline wall thickness [mm] *)
    aVolumeHistory[30]        := 50.050;   (* History slot 30: Initial baseline volume [L] *)
    aPartWeightHistory[31]    := 6250.000; (* History slot 31: Initial baseline part weight [g] *)
    aWallThicknessHistory[31] := 3.200;    (* History slot 31: Initial baseline wall thickness [mm] *)
    aVolumeHistory[31]        := 50.050;   (* History slot 31: Initial baseline volume [L] *)
    aPartWeightHistory[32]    := 6250.000; (* History slot 32: Initial baseline part weight [g] *)
    aWallThicknessHistory[32] := 3.200;    (* History slot 32: Initial baseline wall thickness [mm] *)
    aVolumeHistory[32]        := 50.050;   (* History slot 32: Initial baseline volume [L] *)
    aPartWeightHistory[33]    := 6250.000; (* History slot 33: Initial baseline part weight [g] *)
    aWallThicknessHistory[33] := 3.200;    (* History slot 33: Initial baseline wall thickness [mm] *)
    aVolumeHistory[33]        := 50.050;   (* History slot 33: Initial baseline volume [L] *)
    aPartWeightHistory[34]    := 6250.000; (* History slot 34: Initial baseline part weight [g] *)
    aWallThicknessHistory[34] := 3.200;    (* History slot 34: Initial baseline wall thickness [mm] *)
    aVolumeHistory[34]        := 50.050;   (* History slot 34: Initial baseline volume [L] *)
    aPartWeightHistory[35]    := 6250.000; (* History slot 35: Initial baseline part weight [g] *)
    aWallThicknessHistory[35] := 3.200;    (* History slot 35: Initial baseline wall thickness [mm] *)
    aVolumeHistory[35]        := 50.050;   (* History slot 35: Initial baseline volume [L] *)
    aPartWeightHistory[36]    := 6250.000; (* History slot 36: Initial baseline part weight [g] *)
    aWallThicknessHistory[36] := 3.200;    (* History slot 36: Initial baseline wall thickness [mm] *)
    aVolumeHistory[36]        := 50.050;   (* History slot 36: Initial baseline volume [L] *)
    aPartWeightHistory[37]    := 6250.000; (* History slot 37: Initial baseline part weight [g] *)
    aWallThicknessHistory[37] := 3.200;    (* History slot 37: Initial baseline wall thickness [mm] *)
    aVolumeHistory[37]        := 50.050;   (* History slot 37: Initial baseline volume [L] *)
    aPartWeightHistory[38]    := 6250.000; (* History slot 38: Initial baseline part weight [g] *)
    aWallThicknessHistory[38] := 3.200;    (* History slot 38: Initial baseline wall thickness [mm] *)
    aVolumeHistory[38]        := 50.050;   (* History slot 38: Initial baseline volume [L] *)
    aPartWeightHistory[39]    := 6250.000; (* History slot 39: Initial baseline part weight [g] *)
    aWallThicknessHistory[39] := 3.200;    (* History slot 39: Initial baseline wall thickness [mm] *)
    aVolumeHistory[39]        := 50.050;   (* History slot 39: Initial baseline volume [L] *)
    aPartWeightHistory[40]    := 6250.000; (* History slot 40: Initial baseline part weight [g] *)
    aWallThicknessHistory[40] := 3.200;    (* History slot 40: Initial baseline wall thickness [mm] *)
    aVolumeHistory[40]        := 50.050;   (* History slot 40: Initial baseline volume [L] *)
    aPartWeightHistory[41]    := 6250.000; (* History slot 41: Initial baseline part weight [g] *)
    aWallThicknessHistory[41] := 3.200;    (* History slot 41: Initial baseline wall thickness [mm] *)
    aVolumeHistory[41]        := 50.050;   (* History slot 41: Initial baseline volume [L] *)
    aPartWeightHistory[42]    := 6250.000; (* History slot 42: Initial baseline part weight [g] *)
    aWallThicknessHistory[42] := 3.200;    (* History slot 42: Initial baseline wall thickness [mm] *)
    aVolumeHistory[42]        := 50.050;   (* History slot 42: Initial baseline volume [L] *)
    aPartWeightHistory[43]    := 6250.000; (* History slot 43: Initial baseline part weight [g] *)
    aWallThicknessHistory[43] := 3.200;    (* History slot 43: Initial baseline wall thickness [mm] *)
    aVolumeHistory[43]        := 50.050;   (* History slot 43: Initial baseline volume [L] *)
    aPartWeightHistory[44]    := 6250.000; (* History slot 44: Initial baseline part weight [g] *)
    aWallThicknessHistory[44] := 3.200;    (* History slot 44: Initial baseline wall thickness [mm] *)
    aVolumeHistory[44]        := 50.050;   (* History slot 44: Initial baseline volume [L] *)
    aPartWeightHistory[45]    := 6250.000; (* History slot 45: Initial baseline part weight [g] *)
    aWallThicknessHistory[45] := 3.200;    (* History slot 45: Initial baseline wall thickness [mm] *)
    aVolumeHistory[45]        := 50.050;   (* History slot 45: Initial baseline volume [L] *)
    aPartWeightHistory[46]    := 6250.000; (* History slot 46: Initial baseline part weight [g] *)
    aWallThicknessHistory[46] := 3.200;    (* History slot 46: Initial baseline wall thickness [mm] *)
    aVolumeHistory[46]        := 50.050;   (* History slot 46: Initial baseline volume [L] *)
    aPartWeightHistory[47]    := 6250.000; (* History slot 47: Initial baseline part weight [g] *)
    aWallThicknessHistory[47] := 3.200;    (* History slot 47: Initial baseline wall thickness [mm] *)
    aVolumeHistory[47]        := 50.050;   (* History slot 47: Initial baseline volume [L] *)
    aPartWeightHistory[48]    := 6250.000; (* History slot 48: Initial baseline part weight [g] *)
    aWallThicknessHistory[48] := 3.200;    (* History slot 48: Initial baseline wall thickness [mm] *)
    aVolumeHistory[48]        := 50.050;   (* History slot 48: Initial baseline volume [L] *)
    aPartWeightHistory[49]    := 6250.000; (* History slot 49: Initial baseline part weight [g] *)
    aWallThicknessHistory[49] := 3.200;    (* History slot 49: Initial baseline wall thickness [mm] *)
    aVolumeHistory[49]        := 50.050;   (* History slot 49: Initial baseline volume [L] *)
    aPartWeightHistory[50]    := 6250.000; (* History slot 50: Initial baseline part weight [g] *)
    aWallThicknessHistory[50] := 3.200;    (* History slot 50: Initial baseline wall thickness [mm] *)
    aVolumeHistory[50]        := 50.050;   (* History slot 50: Initial baseline volume [L] *)

    (* --- 14. INITIALIZE OBSERVER STATES & SENSOR VOTED BASELINES --- *)
    aX_State[1] := aX_Reference[1];
    aX_Pred[1]  := aX_Reference[1];
    aY_Output[1]:= aX_Reference[1];
    aX_Error[1] := 0.0000;
    aX_State[2] := aX_Reference[2];
    aX_Pred[2]  := aX_Reference[2];
    aY_Output[2]:= aX_Reference[2];
    aX_Error[2] := 0.0000;
    aX_State[3] := aX_Reference[3];
    aX_Pred[3]  := aX_Reference[3];
    aY_Output[3]:= aX_Reference[3];
    aX_Error[3] := 0.0000;
    aX_State[4] := aX_Reference[4];
    aX_Pred[4]  := aX_Reference[4];
    aY_Output[4]:= aX_Reference[4];
    aX_Error[4] := 0.0000;
    aX_State[5] := aX_Reference[5];
    aX_Pred[5]  := aX_Reference[5];
    aY_Output[5]:= aX_Reference[5];
    aX_Error[5] := 0.0000;
    aX_State[6] := aX_Reference[6];
    aX_Pred[6]  := aX_Reference[6];
    aY_Output[6]:= aX_Reference[6];
    aX_Error[6] := 0.0000;
    aX_State[7] := aX_Reference[7];
    aX_Pred[7]  := aX_Reference[7];
    aY_Output[7]:= aX_Reference[7];
    aX_Error[7] := 0.0000;
    aX_State[8] := aX_Reference[8];
    aX_Pred[8]  := aX_Reference[8];
    aY_Output[8]:= aX_Reference[8];
    aX_Error[8] := 0.0000;

    rVoted_MandrelPos_mm       := 2.5000;
    rVoted_DieMeltPress_bar    := aX_Reference[3];
    rVoted_BlowNeedlePress_bar := 0.0000;
    rVoted_ClampTonnage_kN     := 0.0000;
    rVoted_MoldCoolDeltaT_degC := 2.5000;
    rVoted_ParisonSagLen_mm    := 0.0000;

    (* First-cycle cold-start latch completion *)
    bInitialized := TRUE;
END_IF;

(* ========================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION*)
(* ========================================================================================= *)

(* --- SENSOR TRIAD 1: DIE MANDREL SERVO TOOLING LVDT POSITION TRANSDUCERS [mm] --- *)
(* 1. Out-of-Range Boundary Health Validation *)
IF (rMandrelPos_LVDT_ChA < 0.00) OR (rMandrelPos_LVDT_ChA > 15.00) THEN
    bTMR_MandrelPos_Fault_ChA := TRUE;
END_IF;
IF (rMandrelPos_LVDT_ChB < 0.00) OR (rMandrelPos_LVDT_ChB > 15.00) THEN
    bTMR_MandrelPos_Fault_ChB := TRUE;
END_IF;
IF (rMandrelPos_LVDT_ChC < 0.00) OR (rMandrelPos_LVDT_ChC > 15.00) THEN
    bTMR_MandrelPos_Fault_ChC := TRUE;
END_IF;

(* 2. Channel Pairwise Discrepancy Evaluation *)
IF (ABS(rMandrelPos_LVDT_ChA - rMandrelPos_LVDT_ChB) > 0.15) OR (ABS(rMandrelPos_LVDT_ChA - rMandrelPos_LVDT_ChC) > 0.15) OR (ABS(rMandrelPos_LVDT_ChB - rMandrelPos_LVDT_ChC) > 0.15) THEN
    tTMR_MandrelPos_DiscrepTimer_s := tTMR_MandrelPos_DiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tTMR_MandrelPos_DiscrepTimer_s >= 0.08 THEN
        (* Identify individual faulty channel through residual divergence *)
        IF (ABS(rMandrelPos_LVDT_ChA - rMandrelPos_LVDT_ChB) > 0.15) AND (ABS(rMandrelPos_LVDT_ChA - rMandrelPos_LVDT_ChC) > 0.15) THEN
            bTMR_MandrelPos_Fault_ChA := TRUE;
        ELSIF (ABS(rMandrelPos_LVDT_ChB - rMandrelPos_LVDT_ChA) > 0.15) AND (ABS(rMandrelPos_LVDT_ChB - rMandrelPos_LVDT_ChC) > 0.15) THEN
            bTMR_MandrelPos_Fault_ChB := TRUE;
        ELSIF (ABS(rMandrelPos_LVDT_ChC - rMandrelPos_LVDT_ChA) > 0.15) AND (ABS(rMandrelPos_LVDT_ChC - rMandrelPos_LVDT_ChB) > 0.15) THEN
            bTMR_MandrelPos_Fault_ChC := TRUE;
        END_IF;
    END_IF;
ELSE
    tTMR_MandrelPos_DiscrepTimer_s := 0.0;
END_IF;

(* 3. 2oo3 Median Voting & Bumpless Failover *)
IF (NOT bTMR_MandrelPos_Fault_ChA) AND (NOT bTMR_MandrelPos_Fault_ChB) AND (NOT bTMR_MandrelPos_Fault_ChC) THEN
    (* All 3 channels healthy: True 2oo3 Median Selection *)
    IF ((rMandrelPos_LVDT_ChA >= rMandrelPos_LVDT_ChB) AND (rMandrelPos_LVDT_ChA <= rMandrelPos_LVDT_ChC)) OR ((rMandrelPos_LVDT_ChA <= rMandrelPos_LVDT_ChB) AND (rMandrelPos_LVDT_ChA >= rMandrelPos_LVDT_ChC)) THEN
        rVoted_MandrelPos_mm := rMandrelPos_LVDT_ChA;
    ELSIF ((rMandrelPos_LVDT_ChB >= rMandrelPos_LVDT_ChA) AND (rMandrelPos_LVDT_ChB <= rMandrelPos_LVDT_ChC)) OR ((rMandrelPos_LVDT_ChB <= rMandrelPos_LVDT_ChA) AND (rMandrelPos_LVDT_ChB >= rMandrelPos_LVDT_ChC)) THEN
        rVoted_MandrelPos_mm := rMandrelPos_LVDT_ChB;
    ELSE
        rVoted_MandrelPos_mm := rMandrelPos_LVDT_ChC;
    END_IF;
    bTMR_MandrelPos_Degraded := FALSE;
ELSIF bTMR_MandrelPos_Fault_ChA AND (NOT bTMR_MandrelPos_Fault_ChB) AND (NOT bTMR_MandrelPos_Fault_ChC) THEN
    (* Channel A failed: 1oo2 average of B & C *)
    rVoted_MandrelPos_mm := 0.50 * (rMandrelPos_LVDT_ChB + rMandrelPos_LVDT_ChC);
    bTMR_MandrelPos_Degraded := TRUE;
ELSIF bTMR_MandrelPos_Fault_ChB AND (NOT bTMR_MandrelPos_Fault_ChA) AND (NOT bTMR_MandrelPos_Fault_ChC) THEN
    (* Channel B failed: 1oo2 average of A & C *)
    rVoted_MandrelPos_mm := 0.50 * (rMandrelPos_LVDT_ChA + rMandrelPos_LVDT_ChC);
    bTMR_MandrelPos_Degraded := TRUE;
ELSIF bTMR_MandrelPos_Fault_ChC AND (NOT bTMR_MandrelPos_Fault_ChA) AND (NOT bTMR_MandrelPos_Fault_ChB) THEN
    (* Channel C failed: 1oo2 average of A & B *)
    rVoted_MandrelPos_mm := 0.50 * (rMandrelPos_LVDT_ChA + rMandrelPos_LVDT_ChB);
    bTMR_MandrelPos_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_MandrelPos_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 2: ACCUMULATOR HEAD MELT PRESSURE TRANSMITTERS [bar] --- *)
(* 1. Out-of-Range Boundary Health Validation *)
IF (rDieMeltPress_ChA < 0.0) OR (rDieMeltPress_ChA > 380.0) THEN
    bTMR_DiePress_Fault_ChA := TRUE;
END_IF;
IF (rDieMeltPress_ChB < 0.0) OR (rDieMeltPress_ChB > 380.0) THEN
    bTMR_DiePress_Fault_ChB := TRUE;
END_IF;
IF (rDieMeltPress_ChC < 0.0) OR (rDieMeltPress_ChC > 380.0) THEN
    bTMR_DiePress_Fault_ChC := TRUE;
END_IF;

(* 2. Channel Pairwise Discrepancy Evaluation *)
IF (ABS(rDieMeltPress_ChA - rDieMeltPress_ChB) > 15.0) OR (ABS(rDieMeltPress_ChA - rDieMeltPress_ChC) > 15.0) OR (ABS(rDieMeltPress_ChB - rDieMeltPress_ChC) > 15.0) THEN
    tTMR_DiePress_DiscrepTimer_s := tTMR_DiePress_DiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tTMR_DiePress_DiscrepTimer_s >= 0.15 THEN
        (* Identify individual faulty channel through residual divergence *)
        IF (ABS(rDieMeltPress_ChA - rDieMeltPress_ChB) > 15.0) AND (ABS(rDieMeltPress_ChA - rDieMeltPress_ChC) > 15.0) THEN
            bTMR_DiePress_Fault_ChA := TRUE;
        ELSIF (ABS(rDieMeltPress_ChB - rDieMeltPress_ChA) > 15.0) AND (ABS(rDieMeltPress_ChB - rDieMeltPress_ChC) > 15.0) THEN
            bTMR_DiePress_Fault_ChB := TRUE;
        ELSIF (ABS(rDieMeltPress_ChC - rDieMeltPress_ChA) > 15.0) AND (ABS(rDieMeltPress_ChC - rDieMeltPress_ChB) > 15.0) THEN
            bTMR_DiePress_Fault_ChC := TRUE;
        END_IF;
    END_IF;
ELSE
    tTMR_DiePress_DiscrepTimer_s := 0.0;
END_IF;

(* 3. 2oo3 Median Voting & Bumpless Failover *)
IF (NOT bTMR_DiePress_Fault_ChA) AND (NOT bTMR_DiePress_Fault_ChB) AND (NOT bTMR_DiePress_Fault_ChC) THEN
    (* All 3 channels healthy: True 2oo3 Median Selection *)
    IF ((rDieMeltPress_ChA >= rDieMeltPress_ChB) AND (rDieMeltPress_ChA <= rDieMeltPress_ChC)) OR ((rDieMeltPress_ChA <= rDieMeltPress_ChB) AND (rDieMeltPress_ChA >= rDieMeltPress_ChC)) THEN
        rVoted_DieMeltPress_bar := rDieMeltPress_ChA;
    ELSIF ((rDieMeltPress_ChB >= rDieMeltPress_ChA) AND (rDieMeltPress_ChB <= rDieMeltPress_ChC)) OR ((rDieMeltPress_ChB <= rDieMeltPress_ChA) AND (rDieMeltPress_ChB >= rDieMeltPress_ChC)) THEN
        rVoted_DieMeltPress_bar := rDieMeltPress_ChB;
    ELSE
        rVoted_DieMeltPress_bar := rDieMeltPress_ChC;
    END_IF;
    bTMR_DiePress_Degraded := FALSE;
ELSIF bTMR_DiePress_Fault_ChA AND (NOT bTMR_DiePress_Fault_ChB) AND (NOT bTMR_DiePress_Fault_ChC) THEN
    (* Channel A failed: 1oo2 average of B & C *)
    rVoted_DieMeltPress_bar := 0.50 * (rDieMeltPress_ChB + rDieMeltPress_ChC);
    bTMR_DiePress_Degraded := TRUE;
ELSIF bTMR_DiePress_Fault_ChB AND (NOT bTMR_DiePress_Fault_ChA) AND (NOT bTMR_DiePress_Fault_ChC) THEN
    (* Channel B failed: 1oo2 average of A & C *)
    rVoted_DieMeltPress_bar := 0.50 * (rDieMeltPress_ChA + rDieMeltPress_ChC);
    bTMR_DiePress_Degraded := TRUE;
ELSIF bTMR_DiePress_Fault_ChC AND (NOT bTMR_DiePress_Fault_ChA) AND (NOT bTMR_DiePress_Fault_ChB) THEN
    (* Channel C failed: 1oo2 average of A & B *)
    rVoted_DieMeltPress_bar := 0.50 * (rDieMeltPress_ChA + rDieMeltPress_ChB);
    bTMR_DiePress_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_DiePress_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 3: MOLD CAVITY INTERNAL BLOW PRESSURE TRANSDUCERS [bar] --- *)
(* 1. Out-of-Range Boundary Health Validation *)
IF (rBlowNeedlePress_ChA < 0.0) OR (rBlowNeedlePress_ChA > 18.0) THEN
    bTMR_BlowPress_Fault_ChA := TRUE;
END_IF;
IF (rBlowNeedlePress_ChB < 0.0) OR (rBlowNeedlePress_ChB > 18.0) THEN
    bTMR_BlowPress_Fault_ChB := TRUE;
END_IF;
IF (rBlowNeedlePress_ChC < 0.0) OR (rBlowNeedlePress_ChC > 18.0) THEN
    bTMR_BlowPress_Fault_ChC := TRUE;
END_IF;

(* 2. Channel Pairwise Discrepancy Evaluation *)
IF (ABS(rBlowNeedlePress_ChA - rBlowNeedlePress_ChB) > 0.80) OR (ABS(rBlowNeedlePress_ChA - rBlowNeedlePress_ChC) > 0.80) OR (ABS(rBlowNeedlePress_ChB - rBlowNeedlePress_ChC) > 0.80) THEN
    tTMR_BlowPress_DiscrepTimer_s := tTMR_BlowPress_DiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tTMR_BlowPress_DiscrepTimer_s >= 0.10 THEN
        (* Identify individual faulty channel through residual divergence *)
        IF (ABS(rBlowNeedlePress_ChA - rBlowNeedlePress_ChB) > 0.80) AND (ABS(rBlowNeedlePress_ChA - rBlowNeedlePress_ChC) > 0.80) THEN
            bTMR_BlowPress_Fault_ChA := TRUE;
        ELSIF (ABS(rBlowNeedlePress_ChB - rBlowNeedlePress_ChA) > 0.80) AND (ABS(rBlowNeedlePress_ChB - rBlowNeedlePress_ChC) > 0.80) THEN
            bTMR_BlowPress_Fault_ChB := TRUE;
        ELSIF (ABS(rBlowNeedlePress_ChC - rBlowNeedlePress_ChA) > 0.80) AND (ABS(rBlowNeedlePress_ChC - rBlowNeedlePress_ChB) > 0.80) THEN
            bTMR_BlowPress_Fault_ChC := TRUE;
        END_IF;
    END_IF;
ELSE
    tTMR_BlowPress_DiscrepTimer_s := 0.0;
END_IF;

(* 3. 2oo3 Median Voting & Bumpless Failover *)
IF (NOT bTMR_BlowPress_Fault_ChA) AND (NOT bTMR_BlowPress_Fault_ChB) AND (NOT bTMR_BlowPress_Fault_ChC) THEN
    (* All 3 channels healthy: True 2oo3 Median Selection *)
    IF ((rBlowNeedlePress_ChA >= rBlowNeedlePress_ChB) AND (rBlowNeedlePress_ChA <= rBlowNeedlePress_ChC)) OR ((rBlowNeedlePress_ChA <= rBlowNeedlePress_ChB) AND (rBlowNeedlePress_ChA >= rBlowNeedlePress_ChC)) THEN
        rVoted_BlowNeedlePress_bar := rBlowNeedlePress_ChA;
    ELSIF ((rBlowNeedlePress_ChB >= rBlowNeedlePress_ChA) AND (rBlowNeedlePress_ChB <= rBlowNeedlePress_ChC)) OR ((rBlowNeedlePress_ChB <= rBlowNeedlePress_ChA) AND (rBlowNeedlePress_ChB >= rBlowNeedlePress_ChC)) THEN
        rVoted_BlowNeedlePress_bar := rBlowNeedlePress_ChB;
    ELSE
        rVoted_BlowNeedlePress_bar := rBlowNeedlePress_ChC;
    END_IF;
    bTMR_BlowPress_Degraded := FALSE;
ELSIF bTMR_BlowPress_Fault_ChA AND (NOT bTMR_BlowPress_Fault_ChB) AND (NOT bTMR_BlowPress_Fault_ChC) THEN
    (* Channel A failed: 1oo2 average of B & C *)
    rVoted_BlowNeedlePress_bar := 0.50 * (rBlowNeedlePress_ChB + rBlowNeedlePress_ChC);
    bTMR_BlowPress_Degraded := TRUE;
ELSIF bTMR_BlowPress_Fault_ChB AND (NOT bTMR_BlowPress_Fault_ChA) AND (NOT bTMR_BlowPress_Fault_ChC) THEN
    (* Channel B failed: 1oo2 average of A & C *)
    rVoted_BlowNeedlePress_bar := 0.50 * (rBlowNeedlePress_ChA + rBlowNeedlePress_ChC);
    bTMR_BlowPress_Degraded := TRUE;
ELSIF bTMR_BlowPress_Fault_ChC AND (NOT bTMR_BlowPress_Fault_ChA) AND (NOT bTMR_BlowPress_Fault_ChB) THEN
    (* Channel C failed: 1oo2 average of A & B *)
    rVoted_BlowNeedlePress_bar := 0.50 * (rBlowNeedlePress_ChA + rBlowNeedlePress_ChB);
    bTMR_BlowPress_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_BlowPress_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 4: MOLD CLAMPING TOGGLE TONNAGE STRAIN GAUGE LOAD CELLS [kN] --- *)
(* 1. Out-of-Range Boundary Health Validation *)
IF (rClampTonnage_ChA < 0.0) OR (rClampTonnage_ChA > 2800.0) THEN
    bTMR_ClampTonn_Fault_ChA := TRUE;
END_IF;
IF (rClampTonnage_ChB < 0.0) OR (rClampTonnage_ChB > 2800.0) THEN
    bTMR_ClampTonn_Fault_ChB := TRUE;
END_IF;
IF (rClampTonnage_ChC < 0.0) OR (rClampTonnage_ChC > 2800.0) THEN
    bTMR_ClampTonn_Fault_ChC := TRUE;
END_IF;

(* 2. Channel Pairwise Discrepancy Evaluation *)
IF (ABS(rClampTonnage_ChA - rClampTonnage_ChB) > 75.0) OR (ABS(rClampTonnage_ChA - rClampTonnage_ChC) > 75.0) OR (ABS(rClampTonnage_ChB - rClampTonnage_ChC) > 75.0) THEN
    tTMR_ClampTonn_DiscrepTimer_s := tTMR_ClampTonn_DiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tTMR_ClampTonn_DiscrepTimer_s >= 0.12 THEN
        (* Identify individual faulty channel through residual divergence *)
        IF (ABS(rClampTonnage_ChA - rClampTonnage_ChB) > 75.0) AND (ABS(rClampTonnage_ChA - rClampTonnage_ChC) > 75.0) THEN
            bTMR_ClampTonn_Fault_ChA := TRUE;
        ELSIF (ABS(rClampTonnage_ChB - rClampTonnage_ChA) > 75.0) AND (ABS(rClampTonnage_ChB - rClampTonnage_ChC) > 75.0) THEN
            bTMR_ClampTonn_Fault_ChB := TRUE;
        ELSIF (ABS(rClampTonnage_ChC - rClampTonnage_ChA) > 75.0) AND (ABS(rClampTonnage_ChC - rClampTonnage_ChB) > 75.0) THEN
            bTMR_ClampTonn_Fault_ChC := TRUE;
        END_IF;
    END_IF;
ELSE
    tTMR_ClampTonn_DiscrepTimer_s := 0.0;
END_IF;

(* 3. 2oo3 Median Voting & Bumpless Failover *)
IF (NOT bTMR_ClampTonn_Fault_ChA) AND (NOT bTMR_ClampTonn_Fault_ChB) AND (NOT bTMR_ClampTonn_Fault_ChC) THEN
    (* All 3 channels healthy: True 2oo3 Median Selection *)
    IF ((rClampTonnage_ChA >= rClampTonnage_ChB) AND (rClampTonnage_ChA <= rClampTonnage_ChC)) OR ((rClampTonnage_ChA <= rClampTonnage_ChB) AND (rClampTonnage_ChA >= rClampTonnage_ChC)) THEN
        rVoted_ClampTonnage_kN := rClampTonnage_ChA;
    ELSIF ((rClampTonnage_ChB >= rClampTonnage_ChA) AND (rClampTonnage_ChB <= rClampTonnage_ChC)) OR ((rClampTonnage_ChB <= rClampTonnage_ChA) AND (rClampTonnage_ChB >= rClampTonnage_ChC)) THEN
        rVoted_ClampTonnage_kN := rClampTonnage_ChB;
    ELSE
        rVoted_ClampTonnage_kN := rClampTonnage_ChC;
    END_IF;
    bTMR_ClampTonn_Degraded := FALSE;
ELSIF bTMR_ClampTonn_Fault_ChA AND (NOT bTMR_ClampTonn_Fault_ChB) AND (NOT bTMR_ClampTonn_Fault_ChC) THEN
    (* Channel A failed: 1oo2 average of B & C *)
    rVoted_ClampTonnage_kN := 0.50 * (rClampTonnage_ChB + rClampTonnage_ChC);
    bTMR_ClampTonn_Degraded := TRUE;
ELSIF bTMR_ClampTonn_Fault_ChB AND (NOT bTMR_ClampTonn_Fault_ChA) AND (NOT bTMR_ClampTonn_Fault_ChC) THEN
    (* Channel B failed: 1oo2 average of A & C *)
    rVoted_ClampTonnage_kN := 0.50 * (rClampTonnage_ChA + rClampTonnage_ChC);
    bTMR_ClampTonn_Degraded := TRUE;
ELSIF bTMR_ClampTonn_Fault_ChC AND (NOT bTMR_ClampTonn_Fault_ChA) AND (NOT bTMR_ClampTonn_Fault_ChB) THEN
    (* Channel C failed: 1oo2 average of A & B *)
    rVoted_ClampTonnage_kN := 0.50 * (rClampTonnage_ChA + rClampTonnage_ChB);
    bTMR_ClampTonn_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_ClampTonn_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 5: MOLD CONFORMAL COOLING DIFFERENTIAL TEMPERATURE SENSORS [deg C] --- *)
(* 1. Out-of-Range Boundary Health Validation *)
IF (rMoldCoolDeltaT_ChA < -2.0) OR (rMoldCoolDeltaT_ChA > 55.0) THEN
    bTMR_MoldDeltaT_Fault_ChA := TRUE;
END_IF;
IF (rMoldCoolDeltaT_ChB < -2.0) OR (rMoldCoolDeltaT_ChB > 55.0) THEN
    bTMR_MoldDeltaT_Fault_ChB := TRUE;
END_IF;
IF (rMoldCoolDeltaT_ChC < -2.0) OR (rMoldCoolDeltaT_ChC > 55.0) THEN
    bTMR_MoldDeltaT_Fault_ChC := TRUE;
END_IF;

(* 2. Channel Pairwise Discrepancy Evaluation *)
IF (ABS(rMoldCoolDeltaT_ChA - rMoldCoolDeltaT_ChB) > 1.50) OR (ABS(rMoldCoolDeltaT_ChA - rMoldCoolDeltaT_ChC) > 1.50) OR (ABS(rMoldCoolDeltaT_ChB - rMoldCoolDeltaT_ChC) > 1.50) THEN
    tTMR_MoldDeltaT_DiscrepTimer_s := tTMR_MoldDeltaT_DiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tTMR_MoldDeltaT_DiscrepTimer_s >= 0.50 THEN
        (* Identify individual faulty channel through residual divergence *)
        IF (ABS(rMoldCoolDeltaT_ChA - rMoldCoolDeltaT_ChB) > 1.50) AND (ABS(rMoldCoolDeltaT_ChA - rMoldCoolDeltaT_ChC) > 1.50) THEN
            bTMR_MoldDeltaT_Fault_ChA := TRUE;
        ELSIF (ABS(rMoldCoolDeltaT_ChB - rMoldCoolDeltaT_ChA) > 1.50) AND (ABS(rMoldCoolDeltaT_ChB - rMoldCoolDeltaT_ChC) > 1.50) THEN
            bTMR_MoldDeltaT_Fault_ChB := TRUE;
        ELSIF (ABS(rMoldCoolDeltaT_ChC - rMoldCoolDeltaT_ChA) > 1.50) AND (ABS(rMoldCoolDeltaT_ChC - rMoldCoolDeltaT_ChB) > 1.50) THEN
            bTMR_MoldDeltaT_Fault_ChC := TRUE;
        END_IF;
    END_IF;
ELSE
    tTMR_MoldDeltaT_DiscrepTimer_s := 0.0;
END_IF;

(* 3. 2oo3 Median Voting & Bumpless Failover *)
IF (NOT bTMR_MoldDeltaT_Fault_ChA) AND (NOT bTMR_MoldDeltaT_Fault_ChB) AND (NOT bTMR_MoldDeltaT_Fault_ChC) THEN
    (* All 3 channels healthy: True 2oo3 Median Selection *)
    IF ((rMoldCoolDeltaT_ChA >= rMoldCoolDeltaT_ChB) AND (rMoldCoolDeltaT_ChA <= rMoldCoolDeltaT_ChC)) OR ((rMoldCoolDeltaT_ChA <= rMoldCoolDeltaT_ChB) AND (rMoldCoolDeltaT_ChA >= rMoldCoolDeltaT_ChC)) THEN
        rVoted_MoldCoolDeltaT_degC := rMoldCoolDeltaT_ChA;
    ELSIF ((rMoldCoolDeltaT_ChB >= rMoldCoolDeltaT_ChA) AND (rMoldCoolDeltaT_ChB <= rMoldCoolDeltaT_ChC)) OR ((rMoldCoolDeltaT_ChB <= rMoldCoolDeltaT_ChA) AND (rMoldCoolDeltaT_ChB >= rMoldCoolDeltaT_ChC)) THEN
        rVoted_MoldCoolDeltaT_degC := rMoldCoolDeltaT_ChB;
    ELSE
        rVoted_MoldCoolDeltaT_degC := rMoldCoolDeltaT_ChC;
    END_IF;
    bTMR_MoldDeltaT_Degraded := FALSE;
ELSIF bTMR_MoldDeltaT_Fault_ChA AND (NOT bTMR_MoldDeltaT_Fault_ChB) AND (NOT bTMR_MoldDeltaT_Fault_ChC) THEN
    (* Channel A failed: 1oo2 average of B & C *)
    rVoted_MoldCoolDeltaT_degC := 0.50 * (rMoldCoolDeltaT_ChB + rMoldCoolDeltaT_ChC);
    bTMR_MoldDeltaT_Degraded := TRUE;
ELSIF bTMR_MoldDeltaT_Fault_ChB AND (NOT bTMR_MoldDeltaT_Fault_ChA) AND (NOT bTMR_MoldDeltaT_Fault_ChC) THEN
    (* Channel B failed: 1oo2 average of A & C *)
    rVoted_MoldCoolDeltaT_degC := 0.50 * (rMoldCoolDeltaT_ChA + rMoldCoolDeltaT_ChC);
    bTMR_MoldDeltaT_Degraded := TRUE;
ELSIF bTMR_MoldDeltaT_Fault_ChC AND (NOT bTMR_MoldDeltaT_Fault_ChA) AND (NOT bTMR_MoldDeltaT_Fault_ChB) THEN
    (* Channel C failed: 1oo2 average of A & B *)
    rVoted_MoldCoolDeltaT_degC := 0.50 * (rMoldCoolDeltaT_ChA + rMoldCoolDeltaT_ChB);
    bTMR_MoldDeltaT_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_MoldDeltaT_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;

(* --- SENSOR TRIAD 6: PARISON OPTICAL INFRARED LASER CURTAIN SAG LENGTH [mm] --- *)
(* 1. Out-of-Range Boundary Health Validation *)
IF (rParisonSagLen_ChA < 0.0) OR (rParisonSagLen_ChA > 2400.0) THEN
    bTMR_SagLen_Fault_ChA := TRUE;
END_IF;
IF (rParisonSagLen_ChB < 0.0) OR (rParisonSagLen_ChB > 2400.0) THEN
    bTMR_SagLen_Fault_ChB := TRUE;
END_IF;
IF (rParisonSagLen_ChC < 0.0) OR (rParisonSagLen_ChC > 2400.0) THEN
    bTMR_SagLen_Fault_ChC := TRUE;
END_IF;

(* 2. Channel Pairwise Discrepancy Evaluation *)
IF (ABS(rParisonSagLen_ChA - rParisonSagLen_ChB) > 25.0) OR (ABS(rParisonSagLen_ChA - rParisonSagLen_ChC) > 25.0) OR (ABS(rParisonSagLen_ChB - rParisonSagLen_ChC) > 25.0) THEN
    tTMR_SagLen_DiscrepTimer_s := tTMR_SagLen_DiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tTMR_SagLen_DiscrepTimer_s >= 0.08 THEN
        (* Identify individual faulty channel through residual divergence *)
        IF (ABS(rParisonSagLen_ChA - rParisonSagLen_ChB) > 25.0) AND (ABS(rParisonSagLen_ChA - rParisonSagLen_ChC) > 25.0) THEN
            bTMR_SagLen_Fault_ChA := TRUE;
        ELSIF (ABS(rParisonSagLen_ChB - rParisonSagLen_ChA) > 25.0) AND (ABS(rParisonSagLen_ChB - rParisonSagLen_ChC) > 25.0) THEN
            bTMR_SagLen_Fault_ChB := TRUE;
        ELSIF (ABS(rParisonSagLen_ChC - rParisonSagLen_ChA) > 25.0) AND (ABS(rParisonSagLen_ChC - rParisonSagLen_ChB) > 25.0) THEN
            bTMR_SagLen_Fault_ChC := TRUE;
        END_IF;
    END_IF;
ELSE
    tTMR_SagLen_DiscrepTimer_s := 0.0;
END_IF;

(* 3. 2oo3 Median Voting & Bumpless Failover *)
IF (NOT bTMR_SagLen_Fault_ChA) AND (NOT bTMR_SagLen_Fault_ChB) AND (NOT bTMR_SagLen_Fault_ChC) THEN
    (* All 3 channels healthy: True 2oo3 Median Selection *)
    IF ((rParisonSagLen_ChA >= rParisonSagLen_ChB) AND (rParisonSagLen_ChA <= rParisonSagLen_ChC)) OR ((rParisonSagLen_ChA <= rParisonSagLen_ChB) AND (rParisonSagLen_ChA >= rParisonSagLen_ChC)) THEN
        rVoted_ParisonSagLen_mm := rParisonSagLen_ChA;
    ELSIF ((rParisonSagLen_ChB >= rParisonSagLen_ChA) AND (rParisonSagLen_ChB <= rParisonSagLen_ChC)) OR ((rParisonSagLen_ChB <= rParisonSagLen_ChA) AND (rParisonSagLen_ChB >= rParisonSagLen_ChC)) THEN
        rVoted_ParisonSagLen_mm := rParisonSagLen_ChB;
    ELSE
        rVoted_ParisonSagLen_mm := rParisonSagLen_ChC;
    END_IF;
    bTMR_SagLen_Degraded := FALSE;
ELSIF bTMR_SagLen_Fault_ChA AND (NOT bTMR_SagLen_Fault_ChB) AND (NOT bTMR_SagLen_Fault_ChC) THEN
    (* Channel A failed: 1oo2 average of B & C *)
    rVoted_ParisonSagLen_mm := 0.50 * (rParisonSagLen_ChB + rParisonSagLen_ChC);
    bTMR_SagLen_Degraded := TRUE;
ELSIF bTMR_SagLen_Fault_ChB AND (NOT bTMR_SagLen_Fault_ChA) AND (NOT bTMR_SagLen_Fault_ChC) THEN
    (* Channel B failed: 1oo2 average of A & C *)
    rVoted_ParisonSagLen_mm := 0.50 * (rParisonSagLen_ChA + rParisonSagLen_ChC);
    bTMR_SagLen_Degraded := TRUE;
ELSIF bTMR_SagLen_Fault_ChC AND (NOT bTMR_SagLen_Fault_ChA) AND (NOT bTMR_SagLen_Fault_ChB) THEN
    (* Channel C failed: 1oo2 average of A & B *)
    rVoted_ParisonSagLen_mm := 0.50 * (rParisonSagLen_ChA + rParisonSagLen_ChB);
    bTMR_SagLen_Degraded := TRUE;
ELSE
    (* Critical multi-channel failure: fail-safe latching *)
    bTMR_SagLen_Degraded := TRUE;
    bSafetyTripActive := TRUE;
END_IF;


(* ========================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER & NON-LINEAR POLYMER PHYSICS DYNAMICS  *)
(* ========================================================================================= *)

(* --- 1. SENSOR MEASUREMENT VECTOR CONSTRUCT --- *)
aY_Measured[1] := (rExtruderSpeed_MainHDPE * 1.85);                     (* y1: Extruder discharge melt velocity [mm/s] *)
aY_Measured[2] := 142.5 + (rVoted_MandrelPos_mm * 1.55);                (* y2: Measured parison outer diameter swell ratio [%] *)
aY_Measured[3] := rVoted_DieMeltPress_bar;                              (* y3: Voted accumulator head melt pressure [bar] *)
aY_Measured[4] := rVoted_BlowNeedlePress_bar;                           (* y4: Voted in-mold needle blow pressure [bar] *)
aY_Measured[5] := rExtruderMeltTemp_HDPE - (rVoted_MoldCoolDeltaT_degC * 4.2); (* y5: Pinch weld interface temperature [deg C] *)
aY_Measured[6] := (rN2_PurgeFlow_Nm3_h * 0.45) * (180.0 - rN2_PurgeTemp_degC) * 0.001163; (* y6: Heat extraction rate [kW] *)
aY_Measured[7] := (rVoted_MandrelPos_mm * 950.0);                       (* y7: Dynamic parison wall thickness [um] *)
aY_Measured[8] := rVoted_ClampTonnage_kN;                               (* y8: Voted toggle clamping tonnage load [kN] *)

(* --- 2. EXPLICIT UNROLLED STATE-SPACE A-PRIORI PREDICTION (x_pred = A*x + B*u) --- *)
(* State Component x_pred[1] *)
aX_Pred[1] := (mA_Matrix[1, 1] * aX_State[1]) +
               (mA_Matrix[1, 2] * aX_State[2]) +
               (mA_Matrix[1, 3] * aX_State[3]) +
               (mA_Matrix[1, 4] * aX_State[4]) +
               (mA_Matrix[1, 5] * aX_State[5]) +
               (mA_Matrix[1, 6] * aX_State[6]) +
               (mA_Matrix[1, 7] * aX_State[7]) +
               (mA_Matrix[1, 8] * aX_State[8]) +
               (mB_Matrix[1, 1] * rWDS_DieGapSet_mm) +
               (mB_Matrix[1, 2] * rRDS_North_Cmd_mA) +
               (mB_Matrix[1, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[1, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[2] *)
aX_Pred[2] := (mA_Matrix[2, 1] * aX_State[1]) +
               (mA_Matrix[2, 2] * aX_State[2]) +
               (mA_Matrix[2, 3] * aX_State[3]) +
               (mA_Matrix[2, 4] * aX_State[4]) +
               (mA_Matrix[2, 5] * aX_State[5]) +
               (mA_Matrix[2, 6] * aX_State[6]) +
               (mA_Matrix[2, 7] * aX_State[7]) +
               (mA_Matrix[2, 8] * aX_State[8]) +
               (mB_Matrix[2, 1] * rWDS_DieGapSet_mm) +
               (mB_Matrix[2, 2] * rRDS_North_Cmd_mA) +
               (mB_Matrix[2, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[2, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[3] *)
aX_Pred[3] := (mA_Matrix[3, 1] * aX_State[1]) +
               (mA_Matrix[3, 2] * aX_State[2]) +
               (mA_Matrix[3, 3] * aX_State[3]) +
               (mA_Matrix[3, 4] * aX_State[4]) +
               (mA_Matrix[3, 5] * aX_State[5]) +
               (mA_Matrix[3, 6] * aX_State[6]) +
               (mA_Matrix[3, 7] * aX_State[7]) +
               (mA_Matrix[3, 8] * aX_State[8]) +
               (mB_Matrix[3, 1] * rWDS_DieGapSet_mm) +
               (mB_Matrix[3, 2] * rRDS_North_Cmd_mA) +
               (mB_Matrix[3, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[3, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[4] *)
aX_Pred[4] := (mA_Matrix[4, 1] * aX_State[1]) +
               (mA_Matrix[4, 2] * aX_State[2]) +
               (mA_Matrix[4, 3] * aX_State[3]) +
               (mA_Matrix[4, 4] * aX_State[4]) +
               (mA_Matrix[4, 5] * aX_State[5]) +
               (mA_Matrix[4, 6] * aX_State[6]) +
               (mA_Matrix[4, 7] * aX_State[7]) +
               (mA_Matrix[4, 8] * aX_State[8]) +
               (mB_Matrix[4, 1] * rWDS_DieGapSet_mm) +
               (mB_Matrix[4, 2] * rRDS_North_Cmd_mA) +
               (mB_Matrix[4, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[4, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[5] *)
aX_Pred[5] := (mA_Matrix[5, 1] * aX_State[1]) +
               (mA_Matrix[5, 2] * aX_State[2]) +
               (mA_Matrix[5, 3] * aX_State[3]) +
               (mA_Matrix[5, 4] * aX_State[4]) +
               (mA_Matrix[5, 5] * aX_State[5]) +
               (mA_Matrix[5, 6] * aX_State[6]) +
               (mA_Matrix[5, 7] * aX_State[7]) +
               (mA_Matrix[5, 8] * aX_State[8]) +
               (mB_Matrix[5, 1] * rWDS_DieGapSet_mm) +
               (mB_Matrix[5, 2] * rRDS_North_Cmd_mA) +
               (mB_Matrix[5, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[5, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[6] *)
aX_Pred[6] := (mA_Matrix[6, 1] * aX_State[1]) +
               (mA_Matrix[6, 2] * aX_State[2]) +
               (mA_Matrix[6, 3] * aX_State[3]) +
               (mA_Matrix[6, 4] * aX_State[4]) +
               (mA_Matrix[6, 5] * aX_State[5]) +
               (mA_Matrix[6, 6] * aX_State[6]) +
               (mA_Matrix[6, 7] * aX_State[7]) +
               (mA_Matrix[6, 8] * aX_State[8]) +
               (mB_Matrix[6, 1] * rWDS_DieGapSet_mm) +
               (mB_Matrix[6, 2] * rRDS_North_Cmd_mA) +
               (mB_Matrix[6, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[6, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[7] *)
aX_Pred[7] := (mA_Matrix[7, 1] * aX_State[1]) +
               (mA_Matrix[7, 2] * aX_State[2]) +
               (mA_Matrix[7, 3] * aX_State[3]) +
               (mA_Matrix[7, 4] * aX_State[4]) +
               (mA_Matrix[7, 5] * aX_State[5]) +
               (mA_Matrix[7, 6] * aX_State[6]) +
               (mA_Matrix[7, 7] * aX_State[7]) +
               (mA_Matrix[7, 8] * aX_State[8]) +
               (mB_Matrix[7, 1] * rWDS_DieGapSet_mm) +
               (mB_Matrix[7, 2] * rRDS_North_Cmd_mA) +
               (mB_Matrix[7, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[7, 4] * rCryoCirculationValve_pct);

(* State Component x_pred[8] *)
aX_Pred[8] := (mA_Matrix[8, 1] * aX_State[1]) +
               (mA_Matrix[8, 2] * aX_State[2]) +
               (mA_Matrix[8, 3] * aX_State[3]) +
               (mA_Matrix[8, 4] * aX_State[4]) +
               (mA_Matrix[8, 5] * aX_State[5]) +
               (mA_Matrix[8, 6] * aX_State[6]) +
               (mA_Matrix[8, 7] * aX_State[7]) +
               (mA_Matrix[8, 8] * aX_State[8]) +
               (mB_Matrix[8, 1] * rWDS_DieGapSet_mm) +
               (mB_Matrix[8, 2] * rRDS_North_Cmd_mA) +
               (mB_Matrix[8, 3] * rVoted_BlowNeedlePress_bar) +
               (mB_Matrix[8, 4] * rCryoCirculationValve_pct);

(* --- 3. MODELED MEASUREMENT OUTPUT VECTOR (y_out = C*x) --- *)
aY_Output[1] := (mC_Matrix[1, 1] * aX_State[1]) +
                 (mC_Matrix[1, 2] * aX_State[2]) +
                 (mC_Matrix[1, 3] * aX_State[3]) +
                 (mC_Matrix[1, 4] * aX_State[4]) +
                 (mC_Matrix[1, 5] * aX_State[5]) +
                 (mC_Matrix[1, 6] * aX_State[6]) +
                 (mC_Matrix[1, 7] * aX_State[7]) +
                 (mC_Matrix[1, 8] * aX_State[8]);
aY_Output[2] := (mC_Matrix[2, 1] * aX_State[1]) +
                 (mC_Matrix[2, 2] * aX_State[2]) +
                 (mC_Matrix[2, 3] * aX_State[3]) +
                 (mC_Matrix[2, 4] * aX_State[4]) +
                 (mC_Matrix[2, 5] * aX_State[5]) +
                 (mC_Matrix[2, 6] * aX_State[6]) +
                 (mC_Matrix[2, 7] * aX_State[7]) +
                 (mC_Matrix[2, 8] * aX_State[8]);
aY_Output[3] := (mC_Matrix[3, 1] * aX_State[1]) +
                 (mC_Matrix[3, 2] * aX_State[2]) +
                 (mC_Matrix[3, 3] * aX_State[3]) +
                 (mC_Matrix[3, 4] * aX_State[4]) +
                 (mC_Matrix[3, 5] * aX_State[5]) +
                 (mC_Matrix[3, 6] * aX_State[6]) +
                 (mC_Matrix[3, 7] * aX_State[7]) +
                 (mC_Matrix[3, 8] * aX_State[8]);
aY_Output[4] := (mC_Matrix[4, 1] * aX_State[1]) +
                 (mC_Matrix[4, 2] * aX_State[2]) +
                 (mC_Matrix[4, 3] * aX_State[3]) +
                 (mC_Matrix[4, 4] * aX_State[4]) +
                 (mC_Matrix[4, 5] * aX_State[5]) +
                 (mC_Matrix[4, 6] * aX_State[6]) +
                 (mC_Matrix[4, 7] * aX_State[7]) +
                 (mC_Matrix[4, 8] * aX_State[8]);
aY_Output[5] := (mC_Matrix[5, 1] * aX_State[1]) +
                 (mC_Matrix[5, 2] * aX_State[2]) +
                 (mC_Matrix[5, 3] * aX_State[3]) +
                 (mC_Matrix[5, 4] * aX_State[4]) +
                 (mC_Matrix[5, 5] * aX_State[5]) +
                 (mC_Matrix[5, 6] * aX_State[6]) +
                 (mC_Matrix[5, 7] * aX_State[7]) +
                 (mC_Matrix[5, 8] * aX_State[8]);
aY_Output[6] := (mC_Matrix[6, 1] * aX_State[1]) +
                 (mC_Matrix[6, 2] * aX_State[2]) +
                 (mC_Matrix[6, 3] * aX_State[3]) +
                 (mC_Matrix[6, 4] * aX_State[4]) +
                 (mC_Matrix[6, 5] * aX_State[5]) +
                 (mC_Matrix[6, 6] * aX_State[6]) +
                 (mC_Matrix[6, 7] * aX_State[7]) +
                 (mC_Matrix[6, 8] * aX_State[8]);
aY_Output[7] := (mC_Matrix[7, 1] * aX_State[1]) +
                 (mC_Matrix[7, 2] * aX_State[2]) +
                 (mC_Matrix[7, 3] * aX_State[3]) +
                 (mC_Matrix[7, 4] * aX_State[4]) +
                 (mC_Matrix[7, 5] * aX_State[5]) +
                 (mC_Matrix[7, 6] * aX_State[6]) +
                 (mC_Matrix[7, 7] * aX_State[7]) +
                 (mC_Matrix[7, 8] * aX_State[8]);
aY_Output[8] := (mC_Matrix[8, 1] * aX_State[1]) +
                 (mC_Matrix[8, 2] * aX_State[2]) +
                 (mC_Matrix[8, 3] * aX_State[3]) +
                 (mC_Matrix[8, 4] * aX_State[4]) +
                 (mC_Matrix[8, 5] * aX_State[5]) +
                 (mC_Matrix[8, 6] * aX_State[6]) +
                 (mC_Matrix[8, 7] * aX_State[7]) +
                 (mC_Matrix[8, 8] * aX_State[8]);

(* --- 4. MEASUREMENT INNOVATION ERROR (e = y_meas - y_out) --- *)
aX_Error[1] := aY_Measured[1] - aY_Output[1];
aX_Error[2] := aY_Measured[2] - aY_Output[2];
aX_Error[3] := aY_Measured[3] - aY_Output[3];
aX_Error[4] := aY_Measured[4] - aY_Output[4];
aX_Error[5] := aY_Measured[5] - aY_Output[5];
aX_Error[6] := aY_Measured[6] - aY_Output[6];
aX_Error[7] := aY_Measured[7] - aY_Output[7];
aX_Error[8] := aY_Measured[8] - aY_Output[8];

(* --- 5. A-POSTERIORI STATE ESTIMATION CORRECTION (x = x_pred + K*e) --- *)
aX_State[1] := aX_Pred[1] +
               (mK_KalmanGain[1, 1] * aX_Error[1]) +
               (mK_KalmanGain[1, 2] * aX_Error[2]) +
               (mK_KalmanGain[1, 3] * aX_Error[3]) +
               (mK_KalmanGain[1, 4] * aX_Error[4]) +
               (mK_KalmanGain[1, 5] * aX_Error[5]) +
               (mK_KalmanGain[1, 6] * aX_Error[6]) +
               (mK_KalmanGain[1, 7] * aX_Error[7]) +
               (mK_KalmanGain[1, 8] * aX_Error[8]);
aX_State[2] := aX_Pred[2] +
               (mK_KalmanGain[2, 1] * aX_Error[1]) +
               (mK_KalmanGain[2, 2] * aX_Error[2]) +
               (mK_KalmanGain[2, 3] * aX_Error[3]) +
               (mK_KalmanGain[2, 4] * aX_Error[4]) +
               (mK_KalmanGain[2, 5] * aX_Error[5]) +
               (mK_KalmanGain[2, 6] * aX_Error[6]) +
               (mK_KalmanGain[2, 7] * aX_Error[7]) +
               (mK_KalmanGain[2, 8] * aX_Error[8]);
aX_State[3] := aX_Pred[3] +
               (mK_KalmanGain[3, 1] * aX_Error[1]) +
               (mK_KalmanGain[3, 2] * aX_Error[2]) +
               (mK_KalmanGain[3, 3] * aX_Error[3]) +
               (mK_KalmanGain[3, 4] * aX_Error[4]) +
               (mK_KalmanGain[3, 5] * aX_Error[5]) +
               (mK_KalmanGain[3, 6] * aX_Error[6]) +
               (mK_KalmanGain[3, 7] * aX_Error[7]) +
               (mK_KalmanGain[3, 8] * aX_Error[8]);
aX_State[4] := aX_Pred[4] +
               (mK_KalmanGain[4, 1] * aX_Error[1]) +
               (mK_KalmanGain[4, 2] * aX_Error[2]) +
               (mK_KalmanGain[4, 3] * aX_Error[3]) +
               (mK_KalmanGain[4, 4] * aX_Error[4]) +
               (mK_KalmanGain[4, 5] * aX_Error[5]) +
               (mK_KalmanGain[4, 6] * aX_Error[6]) +
               (mK_KalmanGain[4, 7] * aX_Error[7]) +
               (mK_KalmanGain[4, 8] * aX_Error[8]);
aX_State[5] := aX_Pred[5] +
               (mK_KalmanGain[5, 1] * aX_Error[1]) +
               (mK_KalmanGain[5, 2] * aX_Error[2]) +
               (mK_KalmanGain[5, 3] * aX_Error[3]) +
               (mK_KalmanGain[5, 4] * aX_Error[4]) +
               (mK_KalmanGain[5, 5] * aX_Error[5]) +
               (mK_KalmanGain[5, 6] * aX_Error[6]) +
               (mK_KalmanGain[5, 7] * aX_Error[7]) +
               (mK_KalmanGain[5, 8] * aX_Error[8]);
aX_State[6] := aX_Pred[6] +
               (mK_KalmanGain[6, 1] * aX_Error[1]) +
               (mK_KalmanGain[6, 2] * aX_Error[2]) +
               (mK_KalmanGain[6, 3] * aX_Error[3]) +
               (mK_KalmanGain[6, 4] * aX_Error[4]) +
               (mK_KalmanGain[6, 5] * aX_Error[5]) +
               (mK_KalmanGain[6, 6] * aX_Error[6]) +
               (mK_KalmanGain[6, 7] * aX_Error[7]) +
               (mK_KalmanGain[6, 8] * aX_Error[8]);
aX_State[7] := aX_Pred[7] +
               (mK_KalmanGain[7, 1] * aX_Error[1]) +
               (mK_KalmanGain[7, 2] * aX_Error[2]) +
               (mK_KalmanGain[7, 3] * aX_Error[3]) +
               (mK_KalmanGain[7, 4] * aX_Error[4]) +
               (mK_KalmanGain[7, 5] * aX_Error[5]) +
               (mK_KalmanGain[7, 6] * aX_Error[6]) +
               (mK_KalmanGain[7, 7] * aX_Error[7]) +
               (mK_KalmanGain[7, 8] * aX_Error[8]);
aX_State[8] := aX_Pred[8] +
               (mK_KalmanGain[8, 1] * aX_Error[1]) +
               (mK_KalmanGain[8, 2] * aX_Error[2]) +
               (mK_KalmanGain[8, 3] * aX_Error[3]) +
               (mK_KalmanGain[8, 4] * aX_Error[4]) +
               (mK_KalmanGain[8, 5] * aX_Error[5]) +
               (mK_KalmanGain[8, 6] * aX_Error[6]) +
               (mK_KalmanGain[8, 7] * aX_Error[7]) +
               (mK_KalmanGain[8, 8] * aX_Error[8]);

(* --- 6. NON-ISOTHERMAL K-BKZ VISCOELASTIC RELAXATION & DIE SWELL DYNAMICS --- *)
(* Arrhenius shift factor: a_T = exp((Ea / R) * (1 / (T_melt + 273.15) - 1 / (T_ref + 273.15))) *)
(* Dominant relaxation time tau(T) = tau_0 * a_T *)
IF rExtruderMeltTemp_HDPE >= 150.0 THEN
    (* Recoverable shear strain at annular die exit: S_R = (N_1) / (2 * sigma_w) *)
    (* Tanner Die Swell Relation: B_diameter = (1 + 0.5 * S_R^2)^(1/6) + B_Newtonian *)
    rDieSwellFactor_Radial := 1.00 + (0.720 * (1.0 - (0.012 * aX_State[1] / 185.0)));
    IF rDieSwellFactor_Radial < 1.15 THEN
        rDieSwellFactor_Radial := 1.15;
    ELSIF rDieSwellFactor_Radial > 1.95 THEN
        rDieSwellFactor_Radial := 1.95;
    END_IF;
    
    (* Parison wall thickness swell ratio Bt under melt incompressibility *)
    rDieSwellFactor_Axial := 1.00 / (rDieSwellFactor_Radial * 0.7071);
    aX_State[2] := rDieSwellFactor_Radial * 100.0; (* Parison outer diameter swell [%] *)
    aX_State[3] := (rDieSwellFactor_Radial * 1.15) * 100.0; (* Wall thickness swell ratio [%] *)
    
    (* Gravitational Parison Sag & Draw-Down Stretching Force Balance *)
    (* dv_sag/dt = g - (3 * eta_ext / (rho * L_p^2)) * v_sag *)
    (* Trouton elongational viscosity eta_ext = 3 * eta_shear *)
    aX_State[4] := aX_State[4] + ((rGravityAccel_m_s2 - (3.0 * rPolymerShearViscosity_Pa_s * aX_State[4] / (rPolymerDensity_kg_m3 * 1.85 * 1.85 * 1000.0))) * (rScanTime_ms / 1000.0));
    IF aX_State[4] < 0.0 THEN
        aX_State[4] := 0.0;
    END_IF;
    aX_State[1] := aX_State[1] + (aX_State[4] * (rScanTime_ms / 1000.0) * 1000.0); (* Parison axial length [mm] *)
END_IF;

(* --- 7. LAPLACE MEMBRANE EXPANSION STRESS IN MOLD CAVITY --- *)
(* Bi-axial membrane hoop stress: sigma_hoop = (P_cav * R_cavity) / s_wall *)
(* Bi-axial membrane axial stress: sigma_axial = (P_cav * R_cavity) / (2 * s_wall) *)
IF ePackMLState = 9 AND (eExecutePhase = 6 OR eExecutePhase = 7) THEN
    (* Parison inflation ballooning phase *)
    aX_State[6] := rVoted_BlowNeedlePress_bar; (* Cavity internal expansion pressure [bar] *)
    (* Moving boundary phase-change skin solidification growth: ds_solid/dt = q_flux / (rho * Delta_Hf) *)
    aX_State[8] := (rMoldCoolDeltaT_degC * 4.184 * rMoldCool_TotalFlow_l_min / (60.0 * 1.65)); (* Mold heat flux [kW/m2] *)
    aX_State[7] := aX_State[7] + ((aX_State[8] * 1000.0 / (rPolymerDensity_kg_m3 * rMeltLatentHeat_kJ_kg * 1000.0)) * (rScanTime_ms / 1000.0) * 1000.0);
ELSE
    aX_State[6] := 0.0;
    aX_State[8] := 0.0;
END_IF;

(* --- 8. 128-POINT DYNAMIC PARISON WALL PROFILE SPLINE INTERPOLATION --- *)
(* Continuous mapping of optical sag encoder length to 128 discrete profile program points *)
(* Target extruded parison length = 1850.0 mm for 50-Liter Fuel Tank mold *)
IF rVoted_ParisonSagLen_mm <= 5.0 THEN
    nProfileProgramIndex := 1;
    rProfileInterpolationFraction := 0.0;
ELSIF rVoted_ParisonSagLen_mm >= 1850.0 THEN
    nProfileProgramIndex := 127;
    rProfileInterpolationFraction := 1.0;
ELSE
    (* Normalize position along the 128 points: segment length = 1850.0 / 127.0 = 14.567 mm *)
    nProfileProgramIndex := REAL_TO_INT(rVoted_ParisonSagLen_mm / 14.5669);
    IF nProfileProgramIndex < 1 THEN
        nProfileProgramIndex := 1;
    ELSIF nProfileProgramIndex > 127 THEN
        nProfileProgramIndex := 127;
    END_IF;
    rProfileInterpolationFraction := (rVoted_ParisonSagLen_mm - (INT_TO_REAL(nProfileProgramIndex) * 14.5669)) / 14.5669;
    IF rProfileInterpolationFraction < 0.0 THEN
        rProfileInterpolationFraction := 0.0;
    ELSIF rProfileInterpolationFraction > 1.0 THEN
        rProfileInterpolationFraction := 1.0;
    END_IF;
END_IF;

(* Cubic Hermite Spline Interpolation for Axial WDS Mandrel Slit Gap *)
(* h00 = 2*t^3 - 3*t^2 + 1, h10 = t^3 - 2*t^2 + t, h01 = -2*t^3 + 3*t^2, h11 = t^3 - t^2 *)
rSpline_T_Param := rProfileInterpolationFraction;
rSpline_T2_Param := rSpline_T_Param * rSpline_T_Param;
rSpline_T3_Param := rSpline_T2_Param * rSpline_T_Param;
rWDS_DieGapSet_mm := ((2.0 * rSpline_T3_Param - 3.0 * rSpline_T2_Param + 1.0) * aParisonWDS_SetProfile[nProfileProgramIndex]) +
                    ((-2.0 * rSpline_T3_Param + 3.0 * rSpline_T2_Param) * aParisonWDS_SetProfile[nProfileProgramIndex + 1]);

(* Dynamic Radial Flexible Ring RDS Interpolation & Quadrant Allocation *)
rRDS_North_Cmd_mA := ((2.0 * rSpline_T3_Param - 3.0 * rSpline_T2_Param + 1.0) * aParisonPWDS_RadialProfile[nProfileProgramIndex]) +
                    ((-2.0 * rSpline_T3_Param + 3.0 * rSpline_T2_Param) * aParisonPWDS_RadialProfile[nProfileProgramIndex + 1]);
rRDS_South_Cmd_mA := rRDS_North_Cmd_mA * 0.95; (* Asymmetric mould cavity radial compensation *)
rRDS_East_Cmd_mA  := rRDS_North_Cmd_mA * 0.88;
rRDS_West_Cmd_mA  := rRDS_North_Cmd_mA * 0.92;

(* Mandrel Axial Servo Position Slew Rate Limiter *)
IF (rWDS_DieGapSet_mm - rWDS_PrevCommand_mm) > (rWDS_MaxSlewRate_mm_s * (rScanTime_ms / 1000.0)) THEN
    rWDS_DieGapSet_mm := rWDS_PrevCommand_mm + (rWDS_MaxSlewRate_mm_s * (rScanTime_ms / 1000.0));
ELSIF (rWDS_PrevCommand_mm - rWDS_DieGapSet_mm) > (rWDS_MaxSlewRate_mm_s * (rScanTime_ms / 1000.0)) THEN
    rWDS_DieGapSet_mm := rWDS_PrevCommand_mm - (rWDS_MaxSlewRate_mm_s * (rScanTime_ms / 1000.0));
END_IF;
IF rWDS_DieGapSet_mm < rWDS_MinGap_mm THEN
    rWDS_DieGapSet_mm := rWDS_MinGap_mm;
ELSIF rWDS_DieGapSet_mm > rWDS_MaxGap_mm THEN
    rWDS_DieGapSet_mm := rWDS_MaxGap_mm;
END_IF;
rWDS_PrevCommand_mm := rWDS_DieGapSet_mm;
rWDS_ServoCommand_mA := (rWDS_DieGapSet_mm / rWDS_MaxGap_mm) * 40.0; (* 0..40 mA high-response servo valve coil current *)

(* --- 9. MOLD PINCH-OFF WELD SEAM REPTATION & INTERDIFFUSION MODEL --- *)
(* de Gennes reptation time: t_rep(T) = t_rep0 * (Mw / Me)^3 * exp(Ea / (R * T)) *)
(* Weld interface degree of auto-adhesion: D_h(t) = (t_weld / t_rep)^0.25 *)
IF ePackMLState = 9 AND (eExecutePhase >= 5 AND eExecutePhase <= 10) THEN
    (* Mold clamped: pinch-off blades under 2,500 kN toggle tonnage *)
    (* Interface temperature decay modeled by transient conduction to chilled pinch inserts *)
    aX_State[5] := aX_State[5] - (4.85 * (aX_State[5] - 12.0) * 0.001 * (rScanTime_ms / 1000.0) * 100.0);
    IF aX_State[5] < 135.0 THEN
        (* Crystallization transition point: polymer chains lock, reptation ceases *)
        bAlarm_PinchWeldCold := TRUE;
    END_IF;
END_IF;

(* --- 10. INTERNAL CRYOGENIC N2 GAS COOLING HEAT EXTRACTION DIFFERENTIAL MODEL --- *)
(* Internal convective heat transfer: q_conv = h * A * (T_inner - T_N2) *)
(* Tank internal wall heat extraction transient: dT/dt = - q_conv / (rho * Cp * V_tank_wall) *)
IF ePackMLState = 9 AND eExecutePhase = 9 THEN
    (* Active cryogenic circulation stage *)
    (* Turbulent heat transfer coeff h = 0.023 * (k_N2 / D_h) * Re^0.8 * Pr^0.4 *)
    aX_State[6] := (rCryoConvectiveHeatCoeff_W_m2K * rTankSurfaceArea_m2 * (aX_State[5] - (rCryoNitrogenTemp_K - 273.15)) * 0.001) * (rCryoCirculationValve_pct / 100.0);
    (* Accelerated crystallization cooling reduces cycle time from 75s to 45s *)
    aX_State[5] := aX_State[5] - ((aX_State[6] / (rPolymerDensity_kg_m3 * 2.300 * 0.050)) * (rScanTime_ms / 1000.0) * 1000.0);
ELSE
    aX_State[6] := 0.00;
END_IF;


(* ======================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)
(* ======================================================================================= *)

(* Initialize Initial State Trajectory at k=0 with Current Estimated States *)
aX_Traj[0, 1] := aX_State[1];
aX_Traj[0, 2] := aX_State[2];
aX_Traj[0, 3] := aX_State[3];
aX_Traj[0, 4] := aX_State[4];
aX_Traj[0, 5] := aX_State[5];
aX_Traj[0, 6] := aX_State[6];
aX_Traj[0, 7] := aX_State[7];
aX_Traj[0, 8] := aX_State[8];

(* ======================================================================================= *)
(* MPC REAL-TIME ITERATION (RTI) PASS 1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8 *)
(* ======================================================================================= *)

(* --- PASS 1.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)
(* Prediction Horizon Stage k = 0 -> State Vector x[1] *)
aX_Traj[1, 1] := (mA_Matrix[1, 1] * aX_Traj[0, 1]) + (mA_Matrix[1, 2] * aX_Traj[0, 2]) + (mA_Matrix[1, 3] * aX_Traj[0, 3]) + (mA_Matrix[1, 4] * aX_Traj[0, 4]) + (mA_Matrix[1, 5] * aX_Traj[0, 5]) + (mA_Matrix[1, 6] * aX_Traj[0, 6]) + (mA_Matrix[1, 7] * aX_Traj[0, 7]) + (mA_Matrix[1, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[0, 1]) + (mB_Matrix[1, 2] * aU_Traj[0, 2]) + (mB_Matrix[1, 3] * aU_Traj[0, 3]) + (mB_Matrix[1, 4] * aU_Traj[0, 4]);
aX_Traj[1, 2] := (mA_Matrix[2, 1] * aX_Traj[0, 1]) + (mA_Matrix[2, 2] * aX_Traj[0, 2]) + (mA_Matrix[2, 3] * aX_Traj[0, 3]) + (mA_Matrix[2, 4] * aX_Traj[0, 4]) + (mA_Matrix[2, 5] * aX_Traj[0, 5]) + (mA_Matrix[2, 6] * aX_Traj[0, 6]) + (mA_Matrix[2, 7] * aX_Traj[0, 7]) + (mA_Matrix[2, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[0, 1]) + (mB_Matrix[2, 2] * aU_Traj[0, 2]) + (mB_Matrix[2, 3] * aU_Traj[0, 3]) + (mB_Matrix[2, 4] * aU_Traj[0, 4]);
aX_Traj[1, 3] := (mA_Matrix[3, 1] * aX_Traj[0, 1]) + (mA_Matrix[3, 2] * aX_Traj[0, 2]) + (mA_Matrix[3, 3] * aX_Traj[0, 3]) + (mA_Matrix[3, 4] * aX_Traj[0, 4]) + (mA_Matrix[3, 5] * aX_Traj[0, 5]) + (mA_Matrix[3, 6] * aX_Traj[0, 6]) + (mA_Matrix[3, 7] * aX_Traj[0, 7]) + (mA_Matrix[3, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[0, 1]) + (mB_Matrix[3, 2] * aU_Traj[0, 2]) + (mB_Matrix[3, 3] * aU_Traj[0, 3]) + (mB_Matrix[3, 4] * aU_Traj[0, 4]);
aX_Traj[1, 4] := (mA_Matrix[4, 1] * aX_Traj[0, 1]) + (mA_Matrix[4, 2] * aX_Traj[0, 2]) + (mA_Matrix[4, 3] * aX_Traj[0, 3]) + (mA_Matrix[4, 4] * aX_Traj[0, 4]) + (mA_Matrix[4, 5] * aX_Traj[0, 5]) + (mA_Matrix[4, 6] * aX_Traj[0, 6]) + (mA_Matrix[4, 7] * aX_Traj[0, 7]) + (mA_Matrix[4, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[0, 1]) + (mB_Matrix[4, 2] * aU_Traj[0, 2]) + (mB_Matrix[4, 3] * aU_Traj[0, 3]) + (mB_Matrix[4, 4] * aU_Traj[0, 4]);
aX_Traj[1, 5] := (mA_Matrix[5, 1] * aX_Traj[0, 1]) + (mA_Matrix[5, 2] * aX_Traj[0, 2]) + (mA_Matrix[5, 3] * aX_Traj[0, 3]) + (mA_Matrix[5, 4] * aX_Traj[0, 4]) + (mA_Matrix[5, 5] * aX_Traj[0, 5]) + (mA_Matrix[5, 6] * aX_Traj[0, 6]) + (mA_Matrix[5, 7] * aX_Traj[0, 7]) + (mA_Matrix[5, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[0, 1]) + (mB_Matrix[5, 2] * aU_Traj[0, 2]) + (mB_Matrix[5, 3] * aU_Traj[0, 3]) + (mB_Matrix[5, 4] * aU_Traj[0, 4]);
aX_Traj[1, 6] := (mA_Matrix[6, 1] * aX_Traj[0, 1]) + (mA_Matrix[6, 2] * aX_Traj[0, 2]) + (mA_Matrix[6, 3] * aX_Traj[0, 3]) + (mA_Matrix[6, 4] * aX_Traj[0, 4]) + (mA_Matrix[6, 5] * aX_Traj[0, 5]) + (mA_Matrix[6, 6] * aX_Traj[0, 6]) + (mA_Matrix[6, 7] * aX_Traj[0, 7]) + (mA_Matrix[6, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[0, 1]) + (mB_Matrix[6, 2] * aU_Traj[0, 2]) + (mB_Matrix[6, 3] * aU_Traj[0, 3]) + (mB_Matrix[6, 4] * aU_Traj[0, 4]);
aX_Traj[1, 7] := (mA_Matrix[7, 1] * aX_Traj[0, 1]) + (mA_Matrix[7, 2] * aX_Traj[0, 2]) + (mA_Matrix[7, 3] * aX_Traj[0, 3]) + (mA_Matrix[7, 4] * aX_Traj[0, 4]) + (mA_Matrix[7, 5] * aX_Traj[0, 5]) + (mA_Matrix[7, 6] * aX_Traj[0, 6]) + (mA_Matrix[7, 7] * aX_Traj[0, 7]) + (mA_Matrix[7, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[0, 1]) + (mB_Matrix[7, 2] * aU_Traj[0, 2]) + (mB_Matrix[7, 3] * aU_Traj[0, 3]) + (mB_Matrix[7, 4] * aU_Traj[0, 4]);
aX_Traj[1, 8] := (mA_Matrix[8, 1] * aX_Traj[0, 1]) + (mA_Matrix[8, 2] * aX_Traj[0, 2]) + (mA_Matrix[8, 3] * aX_Traj[0, 3]) + (mA_Matrix[8, 4] * aX_Traj[0, 4]) + (mA_Matrix[8, 5] * aX_Traj[0, 5]) + (mA_Matrix[8, 6] * aX_Traj[0, 6]) + (mA_Matrix[8, 7] * aX_Traj[0, 7]) + (mA_Matrix[8, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[0, 1]) + (mB_Matrix[8, 2] * aU_Traj[0, 2]) + (mB_Matrix[8, 3] * aU_Traj[0, 3]) + (mB_Matrix[8, 4] * aU_Traj[0, 4]);

(* Prediction Horizon Stage k = 1 -> State Vector x[2] *)
aX_Traj[2, 1] := (mA_Matrix[1, 1] * aX_Traj[1, 1]) + (mA_Matrix[1, 2] * aX_Traj[1, 2]) + (mA_Matrix[1, 3] * aX_Traj[1, 3]) + (mA_Matrix[1, 4] * aX_Traj[1, 4]) + (mA_Matrix[1, 5] * aX_Traj[1, 5]) + (mA_Matrix[1, 6] * aX_Traj[1, 6]) + (mA_Matrix[1, 7] * aX_Traj[1, 7]) + (mA_Matrix[1, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[1, 1]) + (mB_Matrix[1, 2] * aU_Traj[1, 2]) + (mB_Matrix[1, 3] * aU_Traj[1, 3]) + (mB_Matrix[1, 4] * aU_Traj[1, 4]);
aX_Traj[2, 2] := (mA_Matrix[2, 1] * aX_Traj[1, 1]) + (mA_Matrix[2, 2] * aX_Traj[1, 2]) + (mA_Matrix[2, 3] * aX_Traj[1, 3]) + (mA_Matrix[2, 4] * aX_Traj[1, 4]) + (mA_Matrix[2, 5] * aX_Traj[1, 5]) + (mA_Matrix[2, 6] * aX_Traj[1, 6]) + (mA_Matrix[2, 7] * aX_Traj[1, 7]) + (mA_Matrix[2, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[1, 1]) + (mB_Matrix[2, 2] * aU_Traj[1, 2]) + (mB_Matrix[2, 3] * aU_Traj[1, 3]) + (mB_Matrix[2, 4] * aU_Traj[1, 4]);
aX_Traj[2, 3] := (mA_Matrix[3, 1] * aX_Traj[1, 1]) + (mA_Matrix[3, 2] * aX_Traj[1, 2]) + (mA_Matrix[3, 3] * aX_Traj[1, 3]) + (mA_Matrix[3, 4] * aX_Traj[1, 4]) + (mA_Matrix[3, 5] * aX_Traj[1, 5]) + (mA_Matrix[3, 6] * aX_Traj[1, 6]) + (mA_Matrix[3, 7] * aX_Traj[1, 7]) + (mA_Matrix[3, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[1, 1]) + (mB_Matrix[3, 2] * aU_Traj[1, 2]) + (mB_Matrix[3, 3] * aU_Traj[1, 3]) + (mB_Matrix[3, 4] * aU_Traj[1, 4]);
aX_Traj[2, 4] := (mA_Matrix[4, 1] * aX_Traj[1, 1]) + (mA_Matrix[4, 2] * aX_Traj[1, 2]) + (mA_Matrix[4, 3] * aX_Traj[1, 3]) + (mA_Matrix[4, 4] * aX_Traj[1, 4]) + (mA_Matrix[4, 5] * aX_Traj[1, 5]) + (mA_Matrix[4, 6] * aX_Traj[1, 6]) + (mA_Matrix[4, 7] * aX_Traj[1, 7]) + (mA_Matrix[4, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[1, 1]) + (mB_Matrix[4, 2] * aU_Traj[1, 2]) + (mB_Matrix[4, 3] * aU_Traj[1, 3]) + (mB_Matrix[4, 4] * aU_Traj[1, 4]);
aX_Traj[2, 5] := (mA_Matrix[5, 1] * aX_Traj[1, 1]) + (mA_Matrix[5, 2] * aX_Traj[1, 2]) + (mA_Matrix[5, 3] * aX_Traj[1, 3]) + (mA_Matrix[5, 4] * aX_Traj[1, 4]) + (mA_Matrix[5, 5] * aX_Traj[1, 5]) + (mA_Matrix[5, 6] * aX_Traj[1, 6]) + (mA_Matrix[5, 7] * aX_Traj[1, 7]) + (mA_Matrix[5, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[1, 1]) + (mB_Matrix[5, 2] * aU_Traj[1, 2]) + (mB_Matrix[5, 3] * aU_Traj[1, 3]) + (mB_Matrix[5, 4] * aU_Traj[1, 4]);
aX_Traj[2, 6] := (mA_Matrix[6, 1] * aX_Traj[1, 1]) + (mA_Matrix[6, 2] * aX_Traj[1, 2]) + (mA_Matrix[6, 3] * aX_Traj[1, 3]) + (mA_Matrix[6, 4] * aX_Traj[1, 4]) + (mA_Matrix[6, 5] * aX_Traj[1, 5]) + (mA_Matrix[6, 6] * aX_Traj[1, 6]) + (mA_Matrix[6, 7] * aX_Traj[1, 7]) + (mA_Matrix[6, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[1, 1]) + (mB_Matrix[6, 2] * aU_Traj[1, 2]) + (mB_Matrix[6, 3] * aU_Traj[1, 3]) + (mB_Matrix[6, 4] * aU_Traj[1, 4]);
aX_Traj[2, 7] := (mA_Matrix[7, 1] * aX_Traj[1, 1]) + (mA_Matrix[7, 2] * aX_Traj[1, 2]) + (mA_Matrix[7, 3] * aX_Traj[1, 3]) + (mA_Matrix[7, 4] * aX_Traj[1, 4]) + (mA_Matrix[7, 5] * aX_Traj[1, 5]) + (mA_Matrix[7, 6] * aX_Traj[1, 6]) + (mA_Matrix[7, 7] * aX_Traj[1, 7]) + (mA_Matrix[7, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[1, 1]) + (mB_Matrix[7, 2] * aU_Traj[1, 2]) + (mB_Matrix[7, 3] * aU_Traj[1, 3]) + (mB_Matrix[7, 4] * aU_Traj[1, 4]);
aX_Traj[2, 8] := (mA_Matrix[8, 1] * aX_Traj[1, 1]) + (mA_Matrix[8, 2] * aX_Traj[1, 2]) + (mA_Matrix[8, 3] * aX_Traj[1, 3]) + (mA_Matrix[8, 4] * aX_Traj[1, 4]) + (mA_Matrix[8, 5] * aX_Traj[1, 5]) + (mA_Matrix[8, 6] * aX_Traj[1, 6]) + (mA_Matrix[8, 7] * aX_Traj[1, 7]) + (mA_Matrix[8, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[1, 1]) + (mB_Matrix[8, 2] * aU_Traj[1, 2]) + (mB_Matrix[8, 3] * aU_Traj[1, 3]) + (mB_Matrix[8, 4] * aU_Traj[1, 4]);

(* Prediction Horizon Stage k = 2 -> State Vector x[3] *)
aX_Traj[3, 1] := (mA_Matrix[1, 1] * aX_Traj[2, 1]) + (mA_Matrix[1, 2] * aX_Traj[2, 2]) + (mA_Matrix[1, 3] * aX_Traj[2, 3]) + (mA_Matrix[1, 4] * aX_Traj[2, 4]) + (mA_Matrix[1, 5] * aX_Traj[2, 5]) + (mA_Matrix[1, 6] * aX_Traj[2, 6]) + (mA_Matrix[1, 7] * aX_Traj[2, 7]) + (mA_Matrix[1, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[2, 1]) + (mB_Matrix[1, 2] * aU_Traj[2, 2]) + (mB_Matrix[1, 3] * aU_Traj[2, 3]) + (mB_Matrix[1, 4] * aU_Traj[2, 4]);
aX_Traj[3, 2] := (mA_Matrix[2, 1] * aX_Traj[2, 1]) + (mA_Matrix[2, 2] * aX_Traj[2, 2]) + (mA_Matrix[2, 3] * aX_Traj[2, 3]) + (mA_Matrix[2, 4] * aX_Traj[2, 4]) + (mA_Matrix[2, 5] * aX_Traj[2, 5]) + (mA_Matrix[2, 6] * aX_Traj[2, 6]) + (mA_Matrix[2, 7] * aX_Traj[2, 7]) + (mA_Matrix[2, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[2, 1]) + (mB_Matrix[2, 2] * aU_Traj[2, 2]) + (mB_Matrix[2, 3] * aU_Traj[2, 3]) + (mB_Matrix[2, 4] * aU_Traj[2, 4]);
aX_Traj[3, 3] := (mA_Matrix[3, 1] * aX_Traj[2, 1]) + (mA_Matrix[3, 2] * aX_Traj[2, 2]) + (mA_Matrix[3, 3] * aX_Traj[2, 3]) + (mA_Matrix[3, 4] * aX_Traj[2, 4]) + (mA_Matrix[3, 5] * aX_Traj[2, 5]) + (mA_Matrix[3, 6] * aX_Traj[2, 6]) + (mA_Matrix[3, 7] * aX_Traj[2, 7]) + (mA_Matrix[3, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[2, 1]) + (mB_Matrix[3, 2] * aU_Traj[2, 2]) + (mB_Matrix[3, 3] * aU_Traj[2, 3]) + (mB_Matrix[3, 4] * aU_Traj[2, 4]);
aX_Traj[3, 4] := (mA_Matrix[4, 1] * aX_Traj[2, 1]) + (mA_Matrix[4, 2] * aX_Traj[2, 2]) + (mA_Matrix[4, 3] * aX_Traj[2, 3]) + (mA_Matrix[4, 4] * aX_Traj[2, 4]) + (mA_Matrix[4, 5] * aX_Traj[2, 5]) + (mA_Matrix[4, 6] * aX_Traj[2, 6]) + (mA_Matrix[4, 7] * aX_Traj[2, 7]) + (mA_Matrix[4, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[2, 1]) + (mB_Matrix[4, 2] * aU_Traj[2, 2]) + (mB_Matrix[4, 3] * aU_Traj[2, 3]) + (mB_Matrix[4, 4] * aU_Traj[2, 4]);
aX_Traj[3, 5] := (mA_Matrix[5, 1] * aX_Traj[2, 1]) + (mA_Matrix[5, 2] * aX_Traj[2, 2]) + (mA_Matrix[5, 3] * aX_Traj[2, 3]) + (mA_Matrix[5, 4] * aX_Traj[2, 4]) + (mA_Matrix[5, 5] * aX_Traj[2, 5]) + (mA_Matrix[5, 6] * aX_Traj[2, 6]) + (mA_Matrix[5, 7] * aX_Traj[2, 7]) + (mA_Matrix[5, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[2, 1]) + (mB_Matrix[5, 2] * aU_Traj[2, 2]) + (mB_Matrix[5, 3] * aU_Traj[2, 3]) + (mB_Matrix[5, 4] * aU_Traj[2, 4]);
aX_Traj[3, 6] := (mA_Matrix[6, 1] * aX_Traj[2, 1]) + (mA_Matrix[6, 2] * aX_Traj[2, 2]) + (mA_Matrix[6, 3] * aX_Traj[2, 3]) + (mA_Matrix[6, 4] * aX_Traj[2, 4]) + (mA_Matrix[6, 5] * aX_Traj[2, 5]) + (mA_Matrix[6, 6] * aX_Traj[2, 6]) + (mA_Matrix[6, 7] * aX_Traj[2, 7]) + (mA_Matrix[6, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[2, 1]) + (mB_Matrix[6, 2] * aU_Traj[2, 2]) + (mB_Matrix[6, 3] * aU_Traj[2, 3]) + (mB_Matrix[6, 4] * aU_Traj[2, 4]);
aX_Traj[3, 7] := (mA_Matrix[7, 1] * aX_Traj[2, 1]) + (mA_Matrix[7, 2] * aX_Traj[2, 2]) + (mA_Matrix[7, 3] * aX_Traj[2, 3]) + (mA_Matrix[7, 4] * aX_Traj[2, 4]) + (mA_Matrix[7, 5] * aX_Traj[2, 5]) + (mA_Matrix[7, 6] * aX_Traj[2, 6]) + (mA_Matrix[7, 7] * aX_Traj[2, 7]) + (mA_Matrix[7, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[2, 1]) + (mB_Matrix[7, 2] * aU_Traj[2, 2]) + (mB_Matrix[7, 3] * aU_Traj[2, 3]) + (mB_Matrix[7, 4] * aU_Traj[2, 4]);
aX_Traj[3, 8] := (mA_Matrix[8, 1] * aX_Traj[2, 1]) + (mA_Matrix[8, 2] * aX_Traj[2, 2]) + (mA_Matrix[8, 3] * aX_Traj[2, 3]) + (mA_Matrix[8, 4] * aX_Traj[2, 4]) + (mA_Matrix[8, 5] * aX_Traj[2, 5]) + (mA_Matrix[8, 6] * aX_Traj[2, 6]) + (mA_Matrix[8, 7] * aX_Traj[2, 7]) + (mA_Matrix[8, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[2, 1]) + (mB_Matrix[8, 2] * aU_Traj[2, 2]) + (mB_Matrix[8, 3] * aU_Traj[2, 3]) + (mB_Matrix[8, 4] * aU_Traj[2, 4]);

(* Prediction Horizon Stage k = 3 -> State Vector x[4] *)
aX_Traj[4, 1] := (mA_Matrix[1, 1] * aX_Traj[3, 1]) + (mA_Matrix[1, 2] * aX_Traj[3, 2]) + (mA_Matrix[1, 3] * aX_Traj[3, 3]) + (mA_Matrix[1, 4] * aX_Traj[3, 4]) + (mA_Matrix[1, 5] * aX_Traj[3, 5]) + (mA_Matrix[1, 6] * aX_Traj[3, 6]) + (mA_Matrix[1, 7] * aX_Traj[3, 7]) + (mA_Matrix[1, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[3, 1]) + (mB_Matrix[1, 2] * aU_Traj[3, 2]) + (mB_Matrix[1, 3] * aU_Traj[3, 3]) + (mB_Matrix[1, 4] * aU_Traj[3, 4]);
aX_Traj[4, 2] := (mA_Matrix[2, 1] * aX_Traj[3, 1]) + (mA_Matrix[2, 2] * aX_Traj[3, 2]) + (mA_Matrix[2, 3] * aX_Traj[3, 3]) + (mA_Matrix[2, 4] * aX_Traj[3, 4]) + (mA_Matrix[2, 5] * aX_Traj[3, 5]) + (mA_Matrix[2, 6] * aX_Traj[3, 6]) + (mA_Matrix[2, 7] * aX_Traj[3, 7]) + (mA_Matrix[2, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[3, 1]) + (mB_Matrix[2, 2] * aU_Traj[3, 2]) + (mB_Matrix[2, 3] * aU_Traj[3, 3]) + (mB_Matrix[2, 4] * aU_Traj[3, 4]);
aX_Traj[4, 3] := (mA_Matrix[3, 1] * aX_Traj[3, 1]) + (mA_Matrix[3, 2] * aX_Traj[3, 2]) + (mA_Matrix[3, 3] * aX_Traj[3, 3]) + (mA_Matrix[3, 4] * aX_Traj[3, 4]) + (mA_Matrix[3, 5] * aX_Traj[3, 5]) + (mA_Matrix[3, 6] * aX_Traj[3, 6]) + (mA_Matrix[3, 7] * aX_Traj[3, 7]) + (mA_Matrix[3, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[3, 1]) + (mB_Matrix[3, 2] * aU_Traj[3, 2]) + (mB_Matrix[3, 3] * aU_Traj[3, 3]) + (mB_Matrix[3, 4] * aU_Traj[3, 4]);
aX_Traj[4, 4] := (mA_Matrix[4, 1] * aX_Traj[3, 1]) + (mA_Matrix[4, 2] * aX_Traj[3, 2]) + (mA_Matrix[4, 3] * aX_Traj[3, 3]) + (mA_Matrix[4, 4] * aX_Traj[3, 4]) + (mA_Matrix[4, 5] * aX_Traj[3, 5]) + (mA_Matrix[4, 6] * aX_Traj[3, 6]) + (mA_Matrix[4, 7] * aX_Traj[3, 7]) + (mA_Matrix[4, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[3, 1]) + (mB_Matrix[4, 2] * aU_Traj[3, 2]) + (mB_Matrix[4, 3] * aU_Traj[3, 3]) + (mB_Matrix[4, 4] * aU_Traj[3, 4]);
aX_Traj[4, 5] := (mA_Matrix[5, 1] * aX_Traj[3, 1]) + (mA_Matrix[5, 2] * aX_Traj[3, 2]) + (mA_Matrix[5, 3] * aX_Traj[3, 3]) + (mA_Matrix[5, 4] * aX_Traj[3, 4]) + (mA_Matrix[5, 5] * aX_Traj[3, 5]) + (mA_Matrix[5, 6] * aX_Traj[3, 6]) + (mA_Matrix[5, 7] * aX_Traj[3, 7]) + (mA_Matrix[5, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[3, 1]) + (mB_Matrix[5, 2] * aU_Traj[3, 2]) + (mB_Matrix[5, 3] * aU_Traj[3, 3]) + (mB_Matrix[5, 4] * aU_Traj[3, 4]);
aX_Traj[4, 6] := (mA_Matrix[6, 1] * aX_Traj[3, 1]) + (mA_Matrix[6, 2] * aX_Traj[3, 2]) + (mA_Matrix[6, 3] * aX_Traj[3, 3]) + (mA_Matrix[6, 4] * aX_Traj[3, 4]) + (mA_Matrix[6, 5] * aX_Traj[3, 5]) + (mA_Matrix[6, 6] * aX_Traj[3, 6]) + (mA_Matrix[6, 7] * aX_Traj[3, 7]) + (mA_Matrix[6, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[3, 1]) + (mB_Matrix[6, 2] * aU_Traj[3, 2]) + (mB_Matrix[6, 3] * aU_Traj[3, 3]) + (mB_Matrix[6, 4] * aU_Traj[3, 4]);
aX_Traj[4, 7] := (mA_Matrix[7, 1] * aX_Traj[3, 1]) + (mA_Matrix[7, 2] * aX_Traj[3, 2]) + (mA_Matrix[7, 3] * aX_Traj[3, 3]) + (mA_Matrix[7, 4] * aX_Traj[3, 4]) + (mA_Matrix[7, 5] * aX_Traj[3, 5]) + (mA_Matrix[7, 6] * aX_Traj[3, 6]) + (mA_Matrix[7, 7] * aX_Traj[3, 7]) + (mA_Matrix[7, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[3, 1]) + (mB_Matrix[7, 2] * aU_Traj[3, 2]) + (mB_Matrix[7, 3] * aU_Traj[3, 3]) + (mB_Matrix[7, 4] * aU_Traj[3, 4]);
aX_Traj[4, 8] := (mA_Matrix[8, 1] * aX_Traj[3, 1]) + (mA_Matrix[8, 2] * aX_Traj[3, 2]) + (mA_Matrix[8, 3] * aX_Traj[3, 3]) + (mA_Matrix[8, 4] * aX_Traj[3, 4]) + (mA_Matrix[8, 5] * aX_Traj[3, 5]) + (mA_Matrix[8, 6] * aX_Traj[3, 6]) + (mA_Matrix[8, 7] * aX_Traj[3, 7]) + (mA_Matrix[8, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[3, 1]) + (mB_Matrix[8, 2] * aU_Traj[3, 2]) + (mB_Matrix[8, 3] * aU_Traj[3, 3]) + (mB_Matrix[8, 4] * aU_Traj[3, 4]);

(* Prediction Horizon Stage k = 4 -> State Vector x[5] *)
aX_Traj[5, 1] := (mA_Matrix[1, 1] * aX_Traj[4, 1]) + (mA_Matrix[1, 2] * aX_Traj[4, 2]) + (mA_Matrix[1, 3] * aX_Traj[4, 3]) + (mA_Matrix[1, 4] * aX_Traj[4, 4]) + (mA_Matrix[1, 5] * aX_Traj[4, 5]) + (mA_Matrix[1, 6] * aX_Traj[4, 6]) + (mA_Matrix[1, 7] * aX_Traj[4, 7]) + (mA_Matrix[1, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[4, 1]) + (mB_Matrix[1, 2] * aU_Traj[4, 2]) + (mB_Matrix[1, 3] * aU_Traj[4, 3]) + (mB_Matrix[1, 4] * aU_Traj[4, 4]);
aX_Traj[5, 2] := (mA_Matrix[2, 1] * aX_Traj[4, 1]) + (mA_Matrix[2, 2] * aX_Traj[4, 2]) + (mA_Matrix[2, 3] * aX_Traj[4, 3]) + (mA_Matrix[2, 4] * aX_Traj[4, 4]) + (mA_Matrix[2, 5] * aX_Traj[4, 5]) + (mA_Matrix[2, 6] * aX_Traj[4, 6]) + (mA_Matrix[2, 7] * aX_Traj[4, 7]) + (mA_Matrix[2, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[4, 1]) + (mB_Matrix[2, 2] * aU_Traj[4, 2]) + (mB_Matrix[2, 3] * aU_Traj[4, 3]) + (mB_Matrix[2, 4] * aU_Traj[4, 4]);
aX_Traj[5, 3] := (mA_Matrix[3, 1] * aX_Traj[4, 1]) + (mA_Matrix[3, 2] * aX_Traj[4, 2]) + (mA_Matrix[3, 3] * aX_Traj[4, 3]) + (mA_Matrix[3, 4] * aX_Traj[4, 4]) + (mA_Matrix[3, 5] * aX_Traj[4, 5]) + (mA_Matrix[3, 6] * aX_Traj[4, 6]) + (mA_Matrix[3, 7] * aX_Traj[4, 7]) + (mA_Matrix[3, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[4, 1]) + (mB_Matrix[3, 2] * aU_Traj[4, 2]) + (mB_Matrix[3, 3] * aU_Traj[4, 3]) + (mB_Matrix[3, 4] * aU_Traj[4, 4]);
aX_Traj[5, 4] := (mA_Matrix[4, 1] * aX_Traj[4, 1]) + (mA_Matrix[4, 2] * aX_Traj[4, 2]) + (mA_Matrix[4, 3] * aX_Traj[4, 3]) + (mA_Matrix[4, 4] * aX_Traj[4, 4]) + (mA_Matrix[4, 5] * aX_Traj[4, 5]) + (mA_Matrix[4, 6] * aX_Traj[4, 6]) + (mA_Matrix[4, 7] * aX_Traj[4, 7]) + (mA_Matrix[4, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[4, 1]) + (mB_Matrix[4, 2] * aU_Traj[4, 2]) + (mB_Matrix[4, 3] * aU_Traj[4, 3]) + (mB_Matrix[4, 4] * aU_Traj[4, 4]);
aX_Traj[5, 5] := (mA_Matrix[5, 1] * aX_Traj[4, 1]) + (mA_Matrix[5, 2] * aX_Traj[4, 2]) + (mA_Matrix[5, 3] * aX_Traj[4, 3]) + (mA_Matrix[5, 4] * aX_Traj[4, 4]) + (mA_Matrix[5, 5] * aX_Traj[4, 5]) + (mA_Matrix[5, 6] * aX_Traj[4, 6]) + (mA_Matrix[5, 7] * aX_Traj[4, 7]) + (mA_Matrix[5, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[4, 1]) + (mB_Matrix[5, 2] * aU_Traj[4, 2]) + (mB_Matrix[5, 3] * aU_Traj[4, 3]) + (mB_Matrix[5, 4] * aU_Traj[4, 4]);
aX_Traj[5, 6] := (mA_Matrix[6, 1] * aX_Traj[4, 1]) + (mA_Matrix[6, 2] * aX_Traj[4, 2]) + (mA_Matrix[6, 3] * aX_Traj[4, 3]) + (mA_Matrix[6, 4] * aX_Traj[4, 4]) + (mA_Matrix[6, 5] * aX_Traj[4, 5]) + (mA_Matrix[6, 6] * aX_Traj[4, 6]) + (mA_Matrix[6, 7] * aX_Traj[4, 7]) + (mA_Matrix[6, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[4, 1]) + (mB_Matrix[6, 2] * aU_Traj[4, 2]) + (mB_Matrix[6, 3] * aU_Traj[4, 3]) + (mB_Matrix[6, 4] * aU_Traj[4, 4]);
aX_Traj[5, 7] := (mA_Matrix[7, 1] * aX_Traj[4, 1]) + (mA_Matrix[7, 2] * aX_Traj[4, 2]) + (mA_Matrix[7, 3] * aX_Traj[4, 3]) + (mA_Matrix[7, 4] * aX_Traj[4, 4]) + (mA_Matrix[7, 5] * aX_Traj[4, 5]) + (mA_Matrix[7, 6] * aX_Traj[4, 6]) + (mA_Matrix[7, 7] * aX_Traj[4, 7]) + (mA_Matrix[7, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[4, 1]) + (mB_Matrix[7, 2] * aU_Traj[4, 2]) + (mB_Matrix[7, 3] * aU_Traj[4, 3]) + (mB_Matrix[7, 4] * aU_Traj[4, 4]);
aX_Traj[5, 8] := (mA_Matrix[8, 1] * aX_Traj[4, 1]) + (mA_Matrix[8, 2] * aX_Traj[4, 2]) + (mA_Matrix[8, 3] * aX_Traj[4, 3]) + (mA_Matrix[8, 4] * aX_Traj[4, 4]) + (mA_Matrix[8, 5] * aX_Traj[4, 5]) + (mA_Matrix[8, 6] * aX_Traj[4, 6]) + (mA_Matrix[8, 7] * aX_Traj[4, 7]) + (mA_Matrix[8, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[4, 1]) + (mB_Matrix[8, 2] * aU_Traj[4, 2]) + (mB_Matrix[8, 3] * aU_Traj[4, 3]) + (mB_Matrix[8, 4] * aU_Traj[4, 4]);

(* Prediction Horizon Stage k = 5 -> State Vector x[6] *)
aX_Traj[6, 1] := (mA_Matrix[1, 1] * aX_Traj[5, 1]) + (mA_Matrix[1, 2] * aX_Traj[5, 2]) + (mA_Matrix[1, 3] * aX_Traj[5, 3]) + (mA_Matrix[1, 4] * aX_Traj[5, 4]) + (mA_Matrix[1, 5] * aX_Traj[5, 5]) + (mA_Matrix[1, 6] * aX_Traj[5, 6]) + (mA_Matrix[1, 7] * aX_Traj[5, 7]) + (mA_Matrix[1, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[5, 1]) + (mB_Matrix[1, 2] * aU_Traj[5, 2]) + (mB_Matrix[1, 3] * aU_Traj[5, 3]) + (mB_Matrix[1, 4] * aU_Traj[5, 4]);
aX_Traj[6, 2] := (mA_Matrix[2, 1] * aX_Traj[5, 1]) + (mA_Matrix[2, 2] * aX_Traj[5, 2]) + (mA_Matrix[2, 3] * aX_Traj[5, 3]) + (mA_Matrix[2, 4] * aX_Traj[5, 4]) + (mA_Matrix[2, 5] * aX_Traj[5, 5]) + (mA_Matrix[2, 6] * aX_Traj[5, 6]) + (mA_Matrix[2, 7] * aX_Traj[5, 7]) + (mA_Matrix[2, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[5, 1]) + (mB_Matrix[2, 2] * aU_Traj[5, 2]) + (mB_Matrix[2, 3] * aU_Traj[5, 3]) + (mB_Matrix[2, 4] * aU_Traj[5, 4]);
aX_Traj[6, 3] := (mA_Matrix[3, 1] * aX_Traj[5, 1]) + (mA_Matrix[3, 2] * aX_Traj[5, 2]) + (mA_Matrix[3, 3] * aX_Traj[5, 3]) + (mA_Matrix[3, 4] * aX_Traj[5, 4]) + (mA_Matrix[3, 5] * aX_Traj[5, 5]) + (mA_Matrix[3, 6] * aX_Traj[5, 6]) + (mA_Matrix[3, 7] * aX_Traj[5, 7]) + (mA_Matrix[3, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[5, 1]) + (mB_Matrix[3, 2] * aU_Traj[5, 2]) + (mB_Matrix[3, 3] * aU_Traj[5, 3]) + (mB_Matrix[3, 4] * aU_Traj[5, 4]);
aX_Traj[6, 4] := (mA_Matrix[4, 1] * aX_Traj[5, 1]) + (mA_Matrix[4, 2] * aX_Traj[5, 2]) + (mA_Matrix[4, 3] * aX_Traj[5, 3]) + (mA_Matrix[4, 4] * aX_Traj[5, 4]) + (mA_Matrix[4, 5] * aX_Traj[5, 5]) + (mA_Matrix[4, 6] * aX_Traj[5, 6]) + (mA_Matrix[4, 7] * aX_Traj[5, 7]) + (mA_Matrix[4, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[5, 1]) + (mB_Matrix[4, 2] * aU_Traj[5, 2]) + (mB_Matrix[4, 3] * aU_Traj[5, 3]) + (mB_Matrix[4, 4] * aU_Traj[5, 4]);
aX_Traj[6, 5] := (mA_Matrix[5, 1] * aX_Traj[5, 1]) + (mA_Matrix[5, 2] * aX_Traj[5, 2]) + (mA_Matrix[5, 3] * aX_Traj[5, 3]) + (mA_Matrix[5, 4] * aX_Traj[5, 4]) + (mA_Matrix[5, 5] * aX_Traj[5, 5]) + (mA_Matrix[5, 6] * aX_Traj[5, 6]) + (mA_Matrix[5, 7] * aX_Traj[5, 7]) + (mA_Matrix[5, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[5, 1]) + (mB_Matrix[5, 2] * aU_Traj[5, 2]) + (mB_Matrix[5, 3] * aU_Traj[5, 3]) + (mB_Matrix[5, 4] * aU_Traj[5, 4]);
aX_Traj[6, 6] := (mA_Matrix[6, 1] * aX_Traj[5, 1]) + (mA_Matrix[6, 2] * aX_Traj[5, 2]) + (mA_Matrix[6, 3] * aX_Traj[5, 3]) + (mA_Matrix[6, 4] * aX_Traj[5, 4]) + (mA_Matrix[6, 5] * aX_Traj[5, 5]) + (mA_Matrix[6, 6] * aX_Traj[5, 6]) + (mA_Matrix[6, 7] * aX_Traj[5, 7]) + (mA_Matrix[6, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[5, 1]) + (mB_Matrix[6, 2] * aU_Traj[5, 2]) + (mB_Matrix[6, 3] * aU_Traj[5, 3]) + (mB_Matrix[6, 4] * aU_Traj[5, 4]);
aX_Traj[6, 7] := (mA_Matrix[7, 1] * aX_Traj[5, 1]) + (mA_Matrix[7, 2] * aX_Traj[5, 2]) + (mA_Matrix[7, 3] * aX_Traj[5, 3]) + (mA_Matrix[7, 4] * aX_Traj[5, 4]) + (mA_Matrix[7, 5] * aX_Traj[5, 5]) + (mA_Matrix[7, 6] * aX_Traj[5, 6]) + (mA_Matrix[7, 7] * aX_Traj[5, 7]) + (mA_Matrix[7, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[5, 1]) + (mB_Matrix[7, 2] * aU_Traj[5, 2]) + (mB_Matrix[7, 3] * aU_Traj[5, 3]) + (mB_Matrix[7, 4] * aU_Traj[5, 4]);
aX_Traj[6, 8] := (mA_Matrix[8, 1] * aX_Traj[5, 1]) + (mA_Matrix[8, 2] * aX_Traj[5, 2]) + (mA_Matrix[8, 3] * aX_Traj[5, 3]) + (mA_Matrix[8, 4] * aX_Traj[5, 4]) + (mA_Matrix[8, 5] * aX_Traj[5, 5]) + (mA_Matrix[8, 6] * aX_Traj[5, 6]) + (mA_Matrix[8, 7] * aX_Traj[5, 7]) + (mA_Matrix[8, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[5, 1]) + (mB_Matrix[8, 2] * aU_Traj[5, 2]) + (mB_Matrix[8, 3] * aU_Traj[5, 3]) + (mB_Matrix[8, 4] * aU_Traj[5, 4]);

(* Prediction Horizon Stage k = 6 -> State Vector x[7] *)
aX_Traj[7, 1] := (mA_Matrix[1, 1] * aX_Traj[6, 1]) + (mA_Matrix[1, 2] * aX_Traj[6, 2]) + (mA_Matrix[1, 3] * aX_Traj[6, 3]) + (mA_Matrix[1, 4] * aX_Traj[6, 4]) + (mA_Matrix[1, 5] * aX_Traj[6, 5]) + (mA_Matrix[1, 6] * aX_Traj[6, 6]) + (mA_Matrix[1, 7] * aX_Traj[6, 7]) + (mA_Matrix[1, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[6, 1]) + (mB_Matrix[1, 2] * aU_Traj[6, 2]) + (mB_Matrix[1, 3] * aU_Traj[6, 3]) + (mB_Matrix[1, 4] * aU_Traj[6, 4]);
aX_Traj[7, 2] := (mA_Matrix[2, 1] * aX_Traj[6, 1]) + (mA_Matrix[2, 2] * aX_Traj[6, 2]) + (mA_Matrix[2, 3] * aX_Traj[6, 3]) + (mA_Matrix[2, 4] * aX_Traj[6, 4]) + (mA_Matrix[2, 5] * aX_Traj[6, 5]) + (mA_Matrix[2, 6] * aX_Traj[6, 6]) + (mA_Matrix[2, 7] * aX_Traj[6, 7]) + (mA_Matrix[2, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[6, 1]) + (mB_Matrix[2, 2] * aU_Traj[6, 2]) + (mB_Matrix[2, 3] * aU_Traj[6, 3]) + (mB_Matrix[2, 4] * aU_Traj[6, 4]);
aX_Traj[7, 3] := (mA_Matrix[3, 1] * aX_Traj[6, 1]) + (mA_Matrix[3, 2] * aX_Traj[6, 2]) + (mA_Matrix[3, 3] * aX_Traj[6, 3]) + (mA_Matrix[3, 4] * aX_Traj[6, 4]) + (mA_Matrix[3, 5] * aX_Traj[6, 5]) + (mA_Matrix[3, 6] * aX_Traj[6, 6]) + (mA_Matrix[3, 7] * aX_Traj[6, 7]) + (mA_Matrix[3, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[6, 1]) + (mB_Matrix[3, 2] * aU_Traj[6, 2]) + (mB_Matrix[3, 3] * aU_Traj[6, 3]) + (mB_Matrix[3, 4] * aU_Traj[6, 4]);
aX_Traj[7, 4] := (mA_Matrix[4, 1] * aX_Traj[6, 1]) + (mA_Matrix[4, 2] * aX_Traj[6, 2]) + (mA_Matrix[4, 3] * aX_Traj[6, 3]) + (mA_Matrix[4, 4] * aX_Traj[6, 4]) + (mA_Matrix[4, 5] * aX_Traj[6, 5]) + (mA_Matrix[4, 6] * aX_Traj[6, 6]) + (mA_Matrix[4, 7] * aX_Traj[6, 7]) + (mA_Matrix[4, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[6, 1]) + (mB_Matrix[4, 2] * aU_Traj[6, 2]) + (mB_Matrix[4, 3] * aU_Traj[6, 3]) + (mB_Matrix[4, 4] * aU_Traj[6, 4]);
aX_Traj[7, 5] := (mA_Matrix[5, 1] * aX_Traj[6, 1]) + (mA_Matrix[5, 2] * aX_Traj[6, 2]) + (mA_Matrix[5, 3] * aX_Traj[6, 3]) + (mA_Matrix[5, 4] * aX_Traj[6, 4]) + (mA_Matrix[5, 5] * aX_Traj[6, 5]) + (mA_Matrix[5, 6] * aX_Traj[6, 6]) + (mA_Matrix[5, 7] * aX_Traj[6, 7]) + (mA_Matrix[5, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[6, 1]) + (mB_Matrix[5, 2] * aU_Traj[6, 2]) + (mB_Matrix[5, 3] * aU_Traj[6, 3]) + (mB_Matrix[5, 4] * aU_Traj[6, 4]);
aX_Traj[7, 6] := (mA_Matrix[6, 1] * aX_Traj[6, 1]) + (mA_Matrix[6, 2] * aX_Traj[6, 2]) + (mA_Matrix[6, 3] * aX_Traj[6, 3]) + (mA_Matrix[6, 4] * aX_Traj[6, 4]) + (mA_Matrix[6, 5] * aX_Traj[6, 5]) + (mA_Matrix[6, 6] * aX_Traj[6, 6]) + (mA_Matrix[6, 7] * aX_Traj[6, 7]) + (mA_Matrix[6, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[6, 1]) + (mB_Matrix[6, 2] * aU_Traj[6, 2]) + (mB_Matrix[6, 3] * aU_Traj[6, 3]) + (mB_Matrix[6, 4] * aU_Traj[6, 4]);
aX_Traj[7, 7] := (mA_Matrix[7, 1] * aX_Traj[6, 1]) + (mA_Matrix[7, 2] * aX_Traj[6, 2]) + (mA_Matrix[7, 3] * aX_Traj[6, 3]) + (mA_Matrix[7, 4] * aX_Traj[6, 4]) + (mA_Matrix[7, 5] * aX_Traj[6, 5]) + (mA_Matrix[7, 6] * aX_Traj[6, 6]) + (mA_Matrix[7, 7] * aX_Traj[6, 7]) + (mA_Matrix[7, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[6, 1]) + (mB_Matrix[7, 2] * aU_Traj[6, 2]) + (mB_Matrix[7, 3] * aU_Traj[6, 3]) + (mB_Matrix[7, 4] * aU_Traj[6, 4]);
aX_Traj[7, 8] := (mA_Matrix[8, 1] * aX_Traj[6, 1]) + (mA_Matrix[8, 2] * aX_Traj[6, 2]) + (mA_Matrix[8, 3] * aX_Traj[6, 3]) + (mA_Matrix[8, 4] * aX_Traj[6, 4]) + (mA_Matrix[8, 5] * aX_Traj[6, 5]) + (mA_Matrix[8, 6] * aX_Traj[6, 6]) + (mA_Matrix[8, 7] * aX_Traj[6, 7]) + (mA_Matrix[8, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[6, 1]) + (mB_Matrix[8, 2] * aU_Traj[6, 2]) + (mB_Matrix[8, 3] * aU_Traj[6, 3]) + (mB_Matrix[8, 4] * aU_Traj[6, 4]);

(* Prediction Horizon Stage k = 7 -> State Vector x[8] *)
aX_Traj[8, 1] := (mA_Matrix[1, 1] * aX_Traj[7, 1]) + (mA_Matrix[1, 2] * aX_Traj[7, 2]) + (mA_Matrix[1, 3] * aX_Traj[7, 3]) + (mA_Matrix[1, 4] * aX_Traj[7, 4]) + (mA_Matrix[1, 5] * aX_Traj[7, 5]) + (mA_Matrix[1, 6] * aX_Traj[7, 6]) + (mA_Matrix[1, 7] * aX_Traj[7, 7]) + (mA_Matrix[1, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[7, 1]) + (mB_Matrix[1, 2] * aU_Traj[7, 2]) + (mB_Matrix[1, 3] * aU_Traj[7, 3]) + (mB_Matrix[1, 4] * aU_Traj[7, 4]);
aX_Traj[8, 2] := (mA_Matrix[2, 1] * aX_Traj[7, 1]) + (mA_Matrix[2, 2] * aX_Traj[7, 2]) + (mA_Matrix[2, 3] * aX_Traj[7, 3]) + (mA_Matrix[2, 4] * aX_Traj[7, 4]) + (mA_Matrix[2, 5] * aX_Traj[7, 5]) + (mA_Matrix[2, 6] * aX_Traj[7, 6]) + (mA_Matrix[2, 7] * aX_Traj[7, 7]) + (mA_Matrix[2, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[7, 1]) + (mB_Matrix[2, 2] * aU_Traj[7, 2]) + (mB_Matrix[2, 3] * aU_Traj[7, 3]) + (mB_Matrix[2, 4] * aU_Traj[7, 4]);
aX_Traj[8, 3] := (mA_Matrix[3, 1] * aX_Traj[7, 1]) + (mA_Matrix[3, 2] * aX_Traj[7, 2]) + (mA_Matrix[3, 3] * aX_Traj[7, 3]) + (mA_Matrix[3, 4] * aX_Traj[7, 4]) + (mA_Matrix[3, 5] * aX_Traj[7, 5]) + (mA_Matrix[3, 6] * aX_Traj[7, 6]) + (mA_Matrix[3, 7] * aX_Traj[7, 7]) + (mA_Matrix[3, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[7, 1]) + (mB_Matrix[3, 2] * aU_Traj[7, 2]) + (mB_Matrix[3, 3] * aU_Traj[7, 3]) + (mB_Matrix[3, 4] * aU_Traj[7, 4]);
aX_Traj[8, 4] := (mA_Matrix[4, 1] * aX_Traj[7, 1]) + (mA_Matrix[4, 2] * aX_Traj[7, 2]) + (mA_Matrix[4, 3] * aX_Traj[7, 3]) + (mA_Matrix[4, 4] * aX_Traj[7, 4]) + (mA_Matrix[4, 5] * aX_Traj[7, 5]) + (mA_Matrix[4, 6] * aX_Traj[7, 6]) + (mA_Matrix[4, 7] * aX_Traj[7, 7]) + (mA_Matrix[4, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[7, 1]) + (mB_Matrix[4, 2] * aU_Traj[7, 2]) + (mB_Matrix[4, 3] * aU_Traj[7, 3]) + (mB_Matrix[4, 4] * aU_Traj[7, 4]);
aX_Traj[8, 5] := (mA_Matrix[5, 1] * aX_Traj[7, 1]) + (mA_Matrix[5, 2] * aX_Traj[7, 2]) + (mA_Matrix[5, 3] * aX_Traj[7, 3]) + (mA_Matrix[5, 4] * aX_Traj[7, 4]) + (mA_Matrix[5, 5] * aX_Traj[7, 5]) + (mA_Matrix[5, 6] * aX_Traj[7, 6]) + (mA_Matrix[5, 7] * aX_Traj[7, 7]) + (mA_Matrix[5, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[7, 1]) + (mB_Matrix[5, 2] * aU_Traj[7, 2]) + (mB_Matrix[5, 3] * aU_Traj[7, 3]) + (mB_Matrix[5, 4] * aU_Traj[7, 4]);
aX_Traj[8, 6] := (mA_Matrix[6, 1] * aX_Traj[7, 1]) + (mA_Matrix[6, 2] * aX_Traj[7, 2]) + (mA_Matrix[6, 3] * aX_Traj[7, 3]) + (mA_Matrix[6, 4] * aX_Traj[7, 4]) + (mA_Matrix[6, 5] * aX_Traj[7, 5]) + (mA_Matrix[6, 6] * aX_Traj[7, 6]) + (mA_Matrix[6, 7] * aX_Traj[7, 7]) + (mA_Matrix[6, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[7, 1]) + (mB_Matrix[6, 2] * aU_Traj[7, 2]) + (mB_Matrix[6, 3] * aU_Traj[7, 3]) + (mB_Matrix[6, 4] * aU_Traj[7, 4]);
aX_Traj[8, 7] := (mA_Matrix[7, 1] * aX_Traj[7, 1]) + (mA_Matrix[7, 2] * aX_Traj[7, 2]) + (mA_Matrix[7, 3] * aX_Traj[7, 3]) + (mA_Matrix[7, 4] * aX_Traj[7, 4]) + (mA_Matrix[7, 5] * aX_Traj[7, 5]) + (mA_Matrix[7, 6] * aX_Traj[7, 6]) + (mA_Matrix[7, 7] * aX_Traj[7, 7]) + (mA_Matrix[7, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[7, 1]) + (mB_Matrix[7, 2] * aU_Traj[7, 2]) + (mB_Matrix[7, 3] * aU_Traj[7, 3]) + (mB_Matrix[7, 4] * aU_Traj[7, 4]);
aX_Traj[8, 8] := (mA_Matrix[8, 1] * aX_Traj[7, 1]) + (mA_Matrix[8, 2] * aX_Traj[7, 2]) + (mA_Matrix[8, 3] * aX_Traj[7, 3]) + (mA_Matrix[8, 4] * aX_Traj[7, 4]) + (mA_Matrix[8, 5] * aX_Traj[7, 5]) + (mA_Matrix[8, 6] * aX_Traj[7, 6]) + (mA_Matrix[8, 7] * aX_Traj[7, 7]) + (mA_Matrix[8, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[7, 1]) + (mB_Matrix[8, 2] * aU_Traj[7, 2]) + (mB_Matrix[8, 3] * aU_Traj[7, 3]) + (mB_Matrix[8, 4] * aU_Traj[7, 4]);

(* --- PASS 1.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)
aLambda_Costate[8, 1] := (mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 2] := (mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 3] := (mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 4] := (mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 5] := (mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 6] := (mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 7] := (mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 8] := (mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Reference[8]));

(* --- PASS 1.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)
(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
(* Adjoint Recursion Stage k = 7: Backward Multiplier lambda[7] *)
aLambda_Costate[7, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[8, 8]);

(* Adjoint Recursion Stage k = 6: Backward Multiplier lambda[6] *)
aLambda_Costate[6, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[7, 8]);

(* Adjoint Recursion Stage k = 5: Backward Multiplier lambda[5] *)
aLambda_Costate[5, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[6, 8]);

(* Adjoint Recursion Stage k = 4: Backward Multiplier lambda[4] *)
aLambda_Costate[4, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[5, 8]);

(* Adjoint Recursion Stage k = 3: Backward Multiplier lambda[3] *)
aLambda_Costate[3, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[4, 8]);

(* Adjoint Recursion Stage k = 2: Backward Multiplier lambda[2] *)
aLambda_Costate[2, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[3, 8]);

(* Adjoint Recursion Stage k = 1: Backward Multiplier lambda[1] *)
aLambda_Costate[1, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[2, 8]);

(* Adjoint Recursion Stage k = 0: Backward Multiplier lambda[0] *)
aLambda_Costate[0, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[1, 8]);

(* --- PASS 1.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)
(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)
(* Control Sensitivity Stage k = 0: Actuator Gradient grad_u[0] *)
aGrad_U[0, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[1, 8]);
aGrad_U[0, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[1, 8]);
aGrad_U[0, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[1, 8]);
aGrad_U[0, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[1, 8]);

(* Control Sensitivity Stage k = 1: Actuator Gradient grad_u[1] *)
aGrad_U[1, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[2, 8]);
aGrad_U[1, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[2, 8]);
aGrad_U[1, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[2, 8]);
aGrad_U[1, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[2, 8]);

(* Control Sensitivity Stage k = 2: Actuator Gradient grad_u[2] *)
aGrad_U[2, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[3, 8]);
aGrad_U[2, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[3, 8]);
aGrad_U[2, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[3, 8]);
aGrad_U[2, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[3, 8]);

(* Control Sensitivity Stage k = 3: Actuator Gradient grad_u[3] *)
aGrad_U[3, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[4, 8]);
aGrad_U[3, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[4, 8]);
aGrad_U[3, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[4, 8]);
aGrad_U[3, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[4, 8]);

(* Control Sensitivity Stage k = 4: Actuator Gradient grad_u[4] *)
aGrad_U[4, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[5, 8]);
aGrad_U[4, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[5, 8]);
aGrad_U[4, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[5, 8]);
aGrad_U[4, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[5, 8]);

(* Control Sensitivity Stage k = 5: Actuator Gradient grad_u[5] *)
aGrad_U[5, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[6, 8]);
aGrad_U[5, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[6, 8]);
aGrad_U[5, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[6, 8]);
aGrad_U[5, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[6, 8]);

(* Control Sensitivity Stage k = 6: Actuator Gradient grad_u[6] *)
aGrad_U[6, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[7, 8]);
aGrad_U[6, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[7, 8]);
aGrad_U[6, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[7, 8]);
aGrad_U[6, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[7, 8]);

(* Control Sensitivity Stage k = 7: Actuator Gradient grad_u[7] *)
aGrad_U[7, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[8, 8]);
aGrad_U[7, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[8, 8]);
aGrad_U[7, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[8, 8]);
aGrad_U[7, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[8, 8]);

(* --- PASS 1.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR CLAMPING --- *)
(* Stage k = 0: PGD Step u[0] = u[0] - alpha * grad_u[0] *)
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_AlphaLearningRate * aGrad_U[0, 1]);
IF aU_Traj[0, 1] < rWDS_MinGap_mm THEN
    aU_Traj[0, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[0, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[0, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_AlphaLearningRate * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < rPWDS_Min_pct THEN
    aU_Traj[0, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[0, 2] > rPWDS_Max_pct THEN
    aU_Traj[0, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_AlphaLearningRate * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < rBlowPress_Min_bar THEN
    aU_Traj[0, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[0, 3] > rBlowPress_Max_bar THEN
    aU_Traj[0, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_AlphaLearningRate * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[0, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[0, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[0, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 1: PGD Step u[1] = u[1] - alpha * grad_u[1] *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_AlphaLearningRate * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < rWDS_MinGap_mm THEN
    aU_Traj[1, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[1, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[1, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_AlphaLearningRate * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < rPWDS_Min_pct THEN
    aU_Traj[1, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[1, 2] > rPWDS_Max_pct THEN
    aU_Traj[1, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_AlphaLearningRate * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < rBlowPress_Min_bar THEN
    aU_Traj[1, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[1, 3] > rBlowPress_Max_bar THEN
    aU_Traj[1, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_AlphaLearningRate * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[1, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[1, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[1, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 2: PGD Step u[2] = u[2] - alpha * grad_u[2] *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_AlphaLearningRate * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < rWDS_MinGap_mm THEN
    aU_Traj[2, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[2, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[2, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_AlphaLearningRate * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < rPWDS_Min_pct THEN
    aU_Traj[2, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[2, 2] > rPWDS_Max_pct THEN
    aU_Traj[2, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_AlphaLearningRate * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < rBlowPress_Min_bar THEN
    aU_Traj[2, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[2, 3] > rBlowPress_Max_bar THEN
    aU_Traj[2, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_AlphaLearningRate * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[2, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[2, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[2, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 3: PGD Step u[3] = u[3] - alpha * grad_u[3] *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_AlphaLearningRate * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < rWDS_MinGap_mm THEN
    aU_Traj[3, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[3, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[3, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_AlphaLearningRate * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < rPWDS_Min_pct THEN
    aU_Traj[3, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[3, 2] > rPWDS_Max_pct THEN
    aU_Traj[3, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_AlphaLearningRate * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < rBlowPress_Min_bar THEN
    aU_Traj[3, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[3, 3] > rBlowPress_Max_bar THEN
    aU_Traj[3, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_AlphaLearningRate * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[3, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[3, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[3, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 4: PGD Step u[4] = u[4] - alpha * grad_u[4] *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_AlphaLearningRate * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < rWDS_MinGap_mm THEN
    aU_Traj[4, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[4, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[4, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_AlphaLearningRate * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < rPWDS_Min_pct THEN
    aU_Traj[4, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[4, 2] > rPWDS_Max_pct THEN
    aU_Traj[4, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_AlphaLearningRate * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < rBlowPress_Min_bar THEN
    aU_Traj[4, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[4, 3] > rBlowPress_Max_bar THEN
    aU_Traj[4, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_AlphaLearningRate * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[4, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[4, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[4, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 5: PGD Step u[5] = u[5] - alpha * grad_u[5] *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_AlphaLearningRate * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < rWDS_MinGap_mm THEN
    aU_Traj[5, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[5, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[5, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_AlphaLearningRate * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < rPWDS_Min_pct THEN
    aU_Traj[5, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[5, 2] > rPWDS_Max_pct THEN
    aU_Traj[5, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_AlphaLearningRate * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < rBlowPress_Min_bar THEN
    aU_Traj[5, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[5, 3] > rBlowPress_Max_bar THEN
    aU_Traj[5, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_AlphaLearningRate * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[5, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[5, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[5, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 6: PGD Step u[6] = u[6] - alpha * grad_u[6] *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_AlphaLearningRate * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < rWDS_MinGap_mm THEN
    aU_Traj[6, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[6, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[6, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_AlphaLearningRate * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < rPWDS_Min_pct THEN
    aU_Traj[6, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[6, 2] > rPWDS_Max_pct THEN
    aU_Traj[6, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_AlphaLearningRate * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < rBlowPress_Min_bar THEN
    aU_Traj[6, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[6, 3] > rBlowPress_Max_bar THEN
    aU_Traj[6, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_AlphaLearningRate * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[6, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[6, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[6, 4] := rCryoFlow_Max_pct;
END_IF;

(* Stage k = 7: PGD Step u[7] = u[7] - alpha * grad_u[7] *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_AlphaLearningRate * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < rWDS_MinGap_mm THEN
    aU_Traj[7, 1] := rWDS_MinGap_mm;
ELSIF aU_Traj[7, 1] > rWDS_MaxGap_mm THEN
    aU_Traj[7, 1] := rWDS_MaxGap_mm;
END_IF;

aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_AlphaLearningRate * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < rPWDS_Min_pct THEN
    aU_Traj[7, 2] := rPWDS_Min_pct;
ELSIF aU_Traj[7, 2] > rPWDS_Max_pct THEN
    aU_Traj[7, 2] := rPWDS_Max_pct;
END_IF;

aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_AlphaLearningRate * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < rBlowPress_Min_bar THEN
    aU_Traj[7, 3] := rBlowPress_Min_bar;
ELSIF aU_Traj[7, 3] > rBlowPress_Max_bar THEN
    aU_Traj[7, 3] := rBlowPress_Max_bar;
END_IF;

aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_AlphaLearningRate * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < rCryoFlow_Min_pct THEN
    aU_Traj[7, 4] := rCryoFlow_Min_pct;
ELSIF aU_Traj[7, 4] > rCryoFlow_Max_pct THEN
    aU_Traj[7, 4] := rCryoFlow_Max_pct;
END_IF;


(* --- SECTION 3.6: OPTIMAL CONTROL MOVE EXTRACTION & ACTUATOR COMMAND BINDING --- *)
(* Assign optimal control trajectory move u_traj[0] to machine outputs *)
IF ePackMLState = 9 AND eExecutePhase = 2 THEN
    (* Parison Extrusion State: MPC fine-trims the 128-point profile program setpoints *)
    rWDS_DieGapSet_mm := rWDS_DieGapSet_mm + (0.10 * (aU_Traj[0, 1] - aU_Reference[1]));
    rRDS_North_Cmd_mA := rRDS_North_Cmd_mA + (0.15 * (aU_Traj[0, 2] - aU_Reference[2]));
ELSIF ePackMLState = 9 AND eExecutePhase = 7 THEN
    (* Main High-Pressure Expansion Blow State *)
    bMainBlowValveCmd := TRUE;
    rMainBlowValve_PressSet_bar := aU_Traj[0, 3];
ELSIF ePackMLState = 9 AND eExecutePhase = 9 THEN
    (* Internal Cryogenic N2 Cooling Circulation State *)
    rCryoCirculationValve_pct := aU_Traj[0, 4];
END_IF;


(* ========================================================================================= *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                    *)
(* ========================================================================================= *)

(* Real-time Dwell and Cycle Timers Accumulation *)
tStateDwellTimer := tStateDwellTimer + (rScanTime_ms / 1000.0);
tPhaseDwellTimer := tPhaseDwellTimer + (rScanTime_ms / 1000.0);
IF ePackMLState = 9 THEN
    tCycleTimer := tCycleTimer + (rScanTime_ms / 1000.0);
ELSE
    tCycleTimer := 0.0;
END_IF;

(* Master Safety Trip Transition Override to ABORTING / ABORTED *)
IF bSafetyTripActive AND (ePackMLState <> 15) AND (ePackMLState <> 16) THEN
    ePrevState := ePackMLState;
    ePackMLState := 15; (* Immediate transition to ABORTING *)
    tStateDwellTimer := 0.0;
    tPhaseDwellTimer := 0.0;
END_IF;

CASE ePackMLState OF
    0: (* STATE_STOPPED: Machine powered down, all actuators safe *)
        rExtruderSpeedCmd_MainHDPE := 0.0;
        rExtruderSpeedCmd_EVOH := 0.0;
        rExtruderSpeedCmd_Adhesive := 0.0;
        rExtruderSpeedCmd_Regrind := 0.0;
        rMoldFastCloseValve_pct := 0.0;
        rMoldLockupPressureCmd_bar := 0.0;
        rMoldProportionalOpenValve_pct := 0.0;
        bBlowPinInsertCmd := FALSE;
        bBlowPinRetractCmd := TRUE;
        bPreBlowValveCmd := FALSE;
        bMainBlowValveCmd := FALSE;
        rCryoCirculationValve_pct := 0.0;
        bExhaustVentValveCmd := TRUE;
        bRobotExtractPermissive := FALSE;
        bTrimmerCycleStartCmd := FALSE;
        bScrapConveyorRunCmd := FALSE;
        IF bResetCommand AND (NOT bSafetyTripActive) THEN
            ePackMLState := 12; (* Transition to RESETTING *)
            tStateDwellTimer := 0.0;
        END_IF;

    1: (* STATE_STARTING: Powering hydraulic unit, verifying extruder temperatures *)
        IF (rTemp_Extruder_Z1 >= 170.0) AND (rTemp_Extruder_Z8 >= 205.0) AND
           (rTemp_DieHead_Z1 >= 210.0) AND (rTemp_DieHead_Z8 >= 220.0) AND
           (rHPU_SystemPress_bar >= 190.0) AND (tStateDwellTimer >= 2.0) THEN
            ePackMLState := 2; (* Transition to IDLE *)
            tStateDwellTimer := 0.0;
        END_IF;

    2: (* STATE_IDLE: Standby ready for production start command *)
        rExtruderSpeedCmd_MainHDPE := 5.0; (* Low purge idle speed [rpm] *)
        rExtruderSpeedCmd_EVOH := 2.5;
        rExtruderSpeedCmd_Adhesive := 2.0;
        rExtruderSpeedCmd_Regrind := 4.0;
        IF bStartCommand AND (NOT bStopCommand) AND bAutoModeSelected THEN
            ePackMLState := 9; (* Transition to EXECUTE *)
            eExecutePhase := 1; (* Start at Phase 1 *)
            tStateDwellTimer := 0.0;
            tPhaseDwellTimer := 0.0;
        END_IF;

    3: (* STATE_SUSPENDING: Pausing upstream feed, decelerating carriages *)
        rExtruderSpeedCmd_MainHDPE := 8.0;
        IF tStateDwellTimer >= 1.5 THEN
            ePackMLState := 4; (* Transition to SUSPENDED *)
            tStateDwellTimer := 0.0;
        END_IF;

    4: (* STATE_SUSPENDED: Suspended awaiting downstream clear *)
        IF bStartCommand AND (NOT bStopCommand) THEN
            ePackMLState := 5; (* Transition to UNSUSPENDING *)
            tStateDwellTimer := 0.0;
        END_IF;

    5: (* STATE_UNSUSPENDING: Resuming production feed and pressures *)
        IF tStateDwellTimer >= 1.2 THEN
            ePackMLState := 9; (* Resume EXECUTE *)
            tStateDwellTimer := 0.0;
        END_IF;

    6: (* STATE_HOLDING: Controlled pause during active molding *)
        IF tStateDwellTimer >= 1.0 THEN
            ePackMLState := 7; (* Transition to HELD *)
            tStateDwellTimer := 0.0;
        END_IF;

    7: (* STATE_HELD: Waiting operator clear in held state *)
        IF bStartCommand THEN
            ePackMLState := 8; (* Transition to UNHOLDING *)
            tStateDwellTimer := 0.0;
        END_IF;

    8: (* STATE_UNHOLDING: Restoring operating state *)
        IF tStateDwellTimer >= 1.0 THEN
            ePackMLState := 9; (* Return to EXECUTE *)
            tStateDwellTimer := 0.0;
        END_IF;

    9: (* STATE_EXECUTE: Automatic high-speed blow molding continuous execution *)
        IF bStopCommand THEN
            ePackMLState := 10; (* Transition to COMPLETING *)
            tStateDwellTimer := 0.0;
        ELSE
            CASE eExecutePhase OF
                1: (* Phase 1: Die Tooling Zero-Tare & Accumulator Pre-Fill *)
                    tZeroTareTimer := tPhaseDwellTimer;
                    rExtruderSpeedCmd_MainHDPE := 48.5;
                    rExtruderSpeedCmd_EVOH := 22.0;
                    rExtruderSpeedCmd_Adhesive := 18.5;
                    rExtruderSpeedCmd_Regrind := 38.0;
                    bBlowPinInsertCmd := FALSE;
                    bBlowPinRetractCmd := TRUE;
                    IF (rAccumulator_RamPos_mm >= 42.0) OR (tPhaseDwellTimer >= 3.5) THEN
                        bExtrudersSynchronized := TRUE;
                        eExecutePhase := 2; (* Transition to Phase 2 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                2: (* Phase 2: 128-Point Synchronous Parison Extrusion with Dynamic WDS Profiling *)
                    tParisonExtrudeTimer := tPhaseDwellTimer;
                    rAccumulator_DischargeValve_pct := 78.5;
                    (* WDS and RDS profiling actively executed in Phase 2 observer & Phase 3 MPC *)
                    IF (rVoted_ParisonSagLen_mm >= 1800.0) OR (tPhaseDwellTimer >= 8.5) THEN
                        rAccumulator_DischargeValve_pct := 0.0;
                        eExecutePhase := 3; (* Transition to Phase 3 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                3: (* Phase 3: Parison Optical Length Verification *)
                    tOpticalVerifyTimer := tPhaseDwellTimer;
                    IF (rVoted_ParisonSagLen_mm >= 1845.0) AND (tPhaseDwellTimer >= 0.15) THEN
                        eExecutePhase := 4; (* Transition to Phase 4 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                4: (* Phase 4: Mold Platen High-Speed Shuttle & Close *)
                    tPlatenCloseTimer := tPhaseDwellTimer;
                    bAntiDropPawlRetractCmd := TRUE;
                    rMoldFastCloseValve_pct := 82.5;
                    IF bMoldLowPressureCloseLimit OR (rMoldPlatenPosition_mm <= 15.0) THEN
                        rMoldFastCloseValve_pct := 0.0;
                        eExecutePhase := 5; (* Transition to Phase 5 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                5: (* Phase 5: Hydraulic Toggling Lock 2,500 kN *)
                    tToggleLockTimer := tPhaseDwellTimer;
                    rMoldLockupPressureCmd_bar := 255.0;
                    rClampTonnageSet_kN := 2500.0;
                    IF (rVoted_ClampTonnage_kN >= 2450.0) AND (bMoldTonnageLockedLimit OR (tPhaseDwellTimer >= 0.85)) THEN
                        eExecutePhase := 6; (* Transition to Phase 6 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                6: (* Phase 6: Pre-Blow Air Injection & Bottom Needle Pierce *)
                    tPreBlowTimer := tPhaseDwellTimer;
                    bBlowPinInsertCmd := TRUE;
                    bBlowPinRetractCmd := FALSE;
                    bPreBlowValveCmd := TRUE;
                    rPreBlowValve_PressSet_bar := 2.50;
                    bExhaustVentValveCmd := FALSE;
                    IF (rBlowPinPosition_mm >= 125.0) AND (tPhaseDwellTimer >= 0.80) THEN
                        bPreBlowValveCmd := FALSE;
                        eExecutePhase := 7; (* Transition to Phase 7 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                7: (* Phase 7: High-Pressure 12 bar Main Blow Expansion *)
                    tMainBlowTimer := tPhaseDwellTimer;
                    bMainBlowValveCmd := TRUE;
                    rMainBlowValve_PressSet_bar := 12.00;
                    bBottomNeedleBlowCmd := TRUE;
                    rBottomNeedle_PressSet_bar := 12.00;
                    bExhaustVentValveCmd := FALSE;
                    IF (rVoted_BlowNeedlePress_bar >= 11.5) AND (tPhaseDwellTimer >= 4.50) THEN
                        eExecutePhase := 8; (* Transition to Phase 8 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                8: (* Phase 8: In-Mold Solidification Cooling Dwell *)
                    tCoolingDwellTimer := tPhaseDwellTimer;
                    rMoldCooling_ProportionalValve_pct := 95.0;
                    IF tPhaseDwellTimer >= 6.50 THEN
                        eExecutePhase := 9; (* Transition to Phase 9 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                9: (* Phase 9: Nitrogen Internal Chilling Flush *)
                    tNitrogenPurgeTimer := tPhaseDwellTimer;
                    rCryoCirculationValve_pct := 85.0;
                    rCryoSupplyValve_pct := 75.0;
                    IF (aX_State[5] <= 85.0) OR (tPhaseDwellTimer >= 10.00) THEN
                        rCryoCirculationValve_pct := 0.0;
                        rCryoSupplyValve_pct := 0.0;
                        bMainBlowValveCmd := FALSE;
                        bBottomNeedleBlowCmd := FALSE;
                        eExecutePhase := 10; (* Transition to Phase 10 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                10: (* Phase 10: Exhaust Depressurization Bleed *)
                    tExhaustDecompTimer := tPhaseDwellTimer;
                    bExhaustVentValveCmd := TRUE;
                    rExhaustBleedValve_pct := 100.0;
                    IF (rVoted_BlowNeedlePress_bar <= 0.25) AND (tPhaseDwellTimer >= 1.20) THEN
                        eExecutePhase := 11; (* Transition to Phase 11 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                11: (* Phase 11: Mold Clamp Open & Part Strip *)
                    tMoldOpenTimer := tPhaseDwellTimer;
                    bBlowPinInsertCmd := FALSE;
                    bBlowPinRetractCmd := TRUE;
                    rMoldLockupPressureCmd_bar := 0.0;
                    rMoldProportionalOpenValve_pct := 75.0;
                    IF bMoldFullyOpenLimit OR (rPlatenStation1_Pos_mm >= 1200.0) THEN
                        rMoldProportionalOpenValve_pct := 0.0;
                        bAntiDropPawlRetractCmd := FALSE; (* Engage anti-drop pawl *)
                        eExecutePhase := 12; (* Transition to Phase 12 *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

                12: (* Phase 12: Robotic Part Unload & Flash Trimming Handshake *)
                    tRobotUnloadTimer := tPhaseDwellTimer;
                    bRobotExtractPermissive := TRUE;
                    IF bRobotGripperClosed AND (tPhaseDwellTimer >= 1.5) THEN
                        bTrimmerCycleStartCmd := TRUE;
                    END_IF;
                    IF bRobotPartExtracted AND bTrimmerPunchInHome AND (tPhaseDwellTimer >= 4.2) THEN
                        bRobotExtractPermissive := FALSE;
                        bTrimmerCycleStartCmd := FALSE;
                        bScrapConveyorRunCmd := TRUE;
                        rCycleTimeCurrent_s := tCycleTimer;
                        IF (rMinWallThickness_Measured_mm >= rTrip_WallThick_LL_mm) AND (rContainerVolume_Calculated_L >= 48.5) THEN
                            udiTotalTanksProduced := udiTotalTanksProduced + 1;
                        ELSE
                            udiTotalScrapTanks := udiTotalScrapTanks + 1;
                        END_IF;
                        eExecutePhase := 1; (* Loop back to Phase 1 for continuous production *)
                        tPhaseDwellTimer := 0.0;
                    END_IF;

            END_CASE;
        END_IF;

    10: (* STATE_COMPLETING: Graceful production batch completion cycle *)
        IF eExecutePhase = 1 THEN
            ePackMLState := 11; (* Transition to COMPLETE *)
            tStateDwellTimer := 0.0;
        END_IF;

    11: (* STATE_COMPLETE: Production batch complete, idle standby *)
        rExtruderSpeedCmd_MainHDPE := 0.0;
        IF bResetCommand THEN
            ePackMLState := 12; (* Transition to RESETTING *)
            tStateDwellTimer := 0.0;
        END_IF;

    12: (* STATE_RESETTING: Resetting alarms, homing carriages, checking safety *)
        IF (NOT bSafetyTripActive) AND (tStateDwellTimer >= 1.5) THEN
            ePackMLState := 1; (* Transition to STARTING *)
            tStateDwellTimer := 0.0;
        END_IF;

    13: (* STATE_STOPPING: Bringing all machine axes to controlled stop *)
        IF tStateDwellTimer >= 1.5 THEN
            ePackMLState := 0; (* Transition to STOPPED *)
            tStateDwellTimer := 0.0;
        END_IF;

    14: (* STATE_CLEARING: Purging fault conditions after emergency abort *)
        IF (NOT bSafetyTripActive) AND (tStateDwellTimer >= 2.0) THEN
            ePackMLState := 0; (* Transition to STOPPED *)
            tStateDwellTimer := 0.0;
        END_IF;

    15: (* STATE_ABORTING: Immediate fast de-energization of all hazardous energy *)
        rExtruderSpeedCmd_MainHDPE := 0.0;
        rExtruderSpeedCmd_EVOH := 0.0;
        rExtruderSpeedCmd_Adhesive := 0.0;
        rExtruderSpeedCmd_Regrind := 0.0;
        rMoldFastCloseValve_pct := 0.0;
        rMoldLockupPressureCmd_bar := 0.0;
        rMoldProportionalOpenValve_pct := 15.0; (* Slow creep open *)
        bBlowPinInsertCmd := FALSE;
        bBlowPinRetractCmd := TRUE;
        bPreBlowValveCmd := FALSE;
        bMainBlowValveCmd := FALSE;
        bBottomNeedleBlowCmd := FALSE;
        rCryoCirculationValve_pct := 0.0;
        bExhaustVentValveCmd := TRUE;
        bRobotExtractPermissive := FALSE;
        bTrimmerCycleStartCmd := FALSE;
        bScrapConveyorRunCmd := FALSE;
        IF tStateDwellTimer >= 0.5 THEN
            ePackMLState := 16; (* Transition to ABORTED *)
            tStateDwellTimer := 0.0;
        END_IF;

    16: (* STATE_ABORTED: Cat 4 PL e safe state locked *)
        IF bResetCommand AND (NOT bSafetyTripActive) THEN
            ePackMLState := 14; (* Transition to CLEARING *)
            tStateDwellTimer := 0.0;
        END_IF;

END_CASE;


(* ========================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE     *)
(* ========================================================================================= *)

(* --- 1. ACCUMULATOR HEAD MELT OVERPRESSURE & STARVATION ALARMS --- *)
(* Alarm HH: Accumulator Head Overpressure Emergency Trip (> 280.0 bar) *)
IF rVoted_DieMeltPress_bar >= rTrip_DiePress_HH_bar THEN
    bAlarm_DiePress_HH := TRUE;
    bSafetyTripActive := TRUE; (* Level 4 Safety Shutdown *)
ELSIF rVoted_DieMeltPress_bar <= (rTrip_DiePress_HH_bar - rDeadband_DiePress_bar) THEN
    IF bResetCommand THEN
        bAlarm_DiePress_HH := FALSE;
    END_IF;
END_IF;

(* Alarm H: Accumulator Head High Pressure Advisory (> 250.0 bar) *)
IF rVoted_DieMeltPress_bar >= rTrip_DiePress_H_bar THEN
    bAlarm_DiePress_H := TRUE;
ELSIF rVoted_DieMeltPress_bar <= (rTrip_DiePress_H_bar - rDeadband_DiePress_bar) THEN
    bAlarm_DiePress_H := FALSE;
END_IF;

(* Alarm LL: Loss of Extruder Feed Melt Pressure Starvation (< 50.0 bar) *)
IF (ePackMLState = 9 AND eExecutePhase = 2) AND (rVoted_DieMeltPress_bar <= rTrip_DiePress_LL_bar) THEN
    bAlarm_DiePress_LL := TRUE;
ELSIF rVoted_DieMeltPress_bar >= (rTrip_DiePress_LL_bar + rDeadband_DiePress_bar) THEN
    IF bResetCommand THEN
        bAlarm_DiePress_LL := FALSE;
    END_IF;
END_IF;

(* --- 2. IN-MOLD CAVITY EXPANSION BLOW PRESSURE COLLAPSE (< 8.0 bar) --- *)
IF (ePackMLState = 9 AND eExecutePhase = 7) AND (tPhaseDwellTimer >= 1.50) THEN
    IF rVoted_BlowNeedlePress_bar < rTrip_BlowPress_LL_bar THEN
        bAlarm_BlowPress_Fail := TRUE; (* Parison blowout, cavity pin puncture or line pressure collapse *)
        bSafetyTripActive := TRUE;
    ELSIF rVoted_BlowNeedlePress_bar >= (rTrip_BlowPress_LL_bar + rDeadband_BlowPress_bar) THEN
        IF bResetCommand THEN
            bAlarm_BlowPress_Fail := FALSE;
        END_IF;
    END_IF;
END_IF;

(* --- 3. PARISON WALL THICKNESS DEFICIT CRITICAL BREACH (< 1.80 mm) --- *)
IF rMinWallThickness_Measured_mm > 0.10 THEN
    IF rMinWallThickness_Measured_mm < rTrip_WallThick_LL_mm THEN
        bAlarm_WallThinBreach := TRUE; (* Fuel permeation barrier compromise *)
    ELSIF rMinWallThickness_Measured_mm >= (rTrip_WallThick_LL_mm + rDeadband_WallThick_mm) THEN
        IF bResetCommand THEN
            bAlarm_WallThinBreach := FALSE;
        END_IF;
    END_IF;
END_IF;

(* --- 4. MOLD PLATEN CARRIAGE ANGULAR TILT DEVIATION ERROR --- *)
IF rPlaten_TiltError_mm >= rTrip_PlatenTilt_HH_mm THEN
    bAlarm_PlatenTiltFault := TRUE;
    bSafetyTripActive := TRUE; (* Mechanical tie-bar binding prevention *)
ELSIF rPlaten_TiltError_mm <= (rTrip_PlatenTilt_HH_mm - rDeadband_PlatenTilt_mm) THEN
    IF bResetCommand THEN
        bAlarm_PlatenTiltFault := FALSE;
    END_IF;
END_IF;

(* --- 5. MANDREL SERVO TOOLING DIE GAP FOLLOWING ERROR --- *)
IF ABS(rWDS_DieGapSet_mm - rVoted_MandrelPos_mm) >= rTrip_DieGapErr_HH_mm THEN
    bAlarm_DieGapFollowingErr := TRUE;
ELSIF ABS(rWDS_DieGapSet_mm - rVoted_MandrelPos_mm) <= (rTrip_DieGapErr_HH_mm - rDeadband_DieGapErr_mm) THEN
    IF bResetCommand THEN
        bAlarm_DieGapFollowingErr := FALSE;
    END_IF;
END_IF;

(* --- 6. HYDRAULIC RESERVOIR FLUID OVER-TEMPERATURE (> 60.0 deg C) --- *)
IF rHPU_OilTemp_degC >= rTrip_HydOilTemp_HH_degC THEN
    bAlarm_HydOilOvertemp := TRUE;
    bSafetyTripActive := TRUE; (* Hydraulic fluid thermal breakdown prevention *)
ELSIF rHPU_OilTemp_degC <= (rTrip_HydOilTemp_HH_degC - rDeadband_HydOilTemp_degC) THEN
    IF bResetCommand THEN
        bAlarm_HydOilOvertemp := FALSE;
    END_IF;
END_IF;

(* --- 7. MOLD CLAMPING TOGGLE TONNAGE FAULT MONITORING (2,500 kN NOMINAL) --- *)
IF (ePackMLState = 9 AND (eExecutePhase >= 5 AND eExecutePhase <= 10)) AND (tPhaseDwellTimer >= 0.50) THEN
    IF (rVoted_ClampTonnage_kN < rTrip_ClampTonn_LL_kN) OR (rVoted_ClampTonnage_kN > rTrip_ClampTonn_HH_kN) THEN
        bAlarm_ClampTonnage_Fault := TRUE;
    ELSIF (rVoted_ClampTonnage_kN >= (rTrip_ClampTonn_LL_kN + rDeadband_ClampTonn_kN)) AND (rVoted_ClampTonnage_kN <= (rTrip_ClampTonn_HH_kN - rDeadband_ClampTonn_kN)) THEN
        bAlarm_ClampTonnage_Fault := FALSE;
    END_IF;
ELSE
    IF bResetCommand THEN
        bAlarm_ClampTonnage_Fault := FALSE;
    END_IF;
END_IF;

(* --- 8. PINCH-OFF WELD COLD INTERFACE REPTATION DEFECT --- *)
IF (ePackMLState = 9 AND eExecutePhase = 5) AND (aX_State[5] < 135.0) THEN
    bAlarm_PinchWeldCold := TRUE;
ELSIF aX_State[5] >= 142.0 THEN
    IF bResetCommand THEN
        bAlarm_PinchWeldCold := FALSE;
    END_IF;
END_IF;

(* --- 9. OVERALL MOLDING CYCLE DURATION DRIFT (> 52.0 s) --- *)
IF (ePackMLState = 9) AND (tCycleTimer > rTrip_CycleTime_Max_s) THEN
    bAlarm_CycleTimeDrift := TRUE;
ELSE
    IF bResetCommand THEN
        bAlarm_CycleTimeDrift := FALSE;
    END_IF;
END_IF;

(* --- 10. ROTARY FLASH TRIMMER SHEAR PUNCH HYDRAULIC OVERFORCE --- *)
IF rTrimmerPunchForce_kN >= 42.0 THEN
    bAlarm_TrimmerOverforce := TRUE;
    bTrimmerCycleStartCmd := FALSE; (* Protect cutting dies *)
ELSIF rTrimmerPunchForce_kN <= 35.0 THEN
    IF bResetCommand THEN
        bAlarm_TrimmerOverforce := FALSE;
    END_IF;
END_IF;


(* ========================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS    *)
(* ========================================================================================= *)

(* --- 1. DUAL-CHANNEL OPERATOR PERIMETER SAFETY GATE MONITORING (< 15 ms) --- *)
IF (bSafetyGate_ChA <> bSafetyGate_ChB) THEN
    tSafetyGateDiscrepTimer_s := tSafetyGateDiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tSafetyGateDiscrepTimer_s >= 0.015 THEN
        bSafetyGateFaultLatched := TRUE; (* Contact bounce, wiring fault or tampering *)
        bSafetyTripActive := TRUE;
    END_IF;
ELSE
    tSafetyGateDiscrepTimer_s := 0.0;
END_IF;
IF (NOT bSafetyGate_ChA) OR (NOT bSafetyGate_ChB) THEN
    bAlarm_SafetyGateTripped := TRUE;
    bSafetyTripActive := TRUE;
ELSE
    IF (NOT bSafetyGateFaultLatched) THEN
        bAlarm_SafetyGateTripped := FALSE;
    END_IF;
END_IF;
(* Perimeter door magnetic lock energized whenever mold is moving or under pressure *)
IF (ePackMLState = 9) AND (NOT bSafetyTripActive) THEN
    bMagneticGateLockCmd := TRUE;
ELSE
    bMagneticGateLockCmd := FALSE;
END_IF;

(* --- 2. DUAL-CHANNEL MASTER EMERGENCY STOP (E-STOP) CROSS-MONITORING --- *)
IF (bEStop_ChA <> bEStop_ChB) THEN
    tEStopDiscrepTimer_s := tEStopDiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tEStopDiscrepTimer_s >= 0.015 THEN
        bEStopFaultLatched := TRUE;
        bSafetyTripActive := TRUE;
    END_IF;
ELSE
    tEStopDiscrepTimer_s := 0.0;
END_IF;
IF (NOT bEStop_ChA) OR (NOT bEStop_ChB) THEN
    bSafetyTripActive := TRUE;
END_IF;

(* --- 3. OPTICAL SAFETY LIGHT CURTAIN GUARD ON MOLD SHUTTLE PATH --- *)
IF (bLightCurtain_ChA <> bLightCurtain_ChB) THEN
    tLightCurtainDiscrepTimer_s := tLightCurtainDiscrepTimer_s + (rScanTime_ms / 1000.0);
    IF tLightCurtainDiscrepTimer_s >= 0.015 THEN
        bSafetyTripActive := TRUE;
    END_IF;
ELSE
    tLightCurtainDiscrepTimer_s := 0.0;
END_IF;
(* Curtain is safely muted only when mold platen is mechanically locked under full tonnage *)
IF (ePackMLState = 9 AND (eExecutePhase >= 5 AND eExecutePhase <= 10)) AND bMoldTonnageLockedLimit THEN
    bLightCurtainMuted := TRUE;
ELSE
    bLightCurtainMuted := FALSE;
END_IF;
IF (NOT bLightCurtainMuted) AND ((NOT bLightCurtain_ChA) OR (NOT bLightCurtain_ChB)) THEN
    bSafetyTripActive := TRUE; (* Intrusion into shuttle path envelope *)
END_IF;

(* --- 4. PLATEN MECHANICAL ANTI-DROP DROP-AWAY SAFETY PAWL MONITORING --- *)
IF (ePackMLState = 9 AND eExecutePhase = 11) AND (NOT bAntiDropPawlRetractCmd) THEN
    IF (NOT bAntiDropPawl_Engaged) THEN
        bAntiDropPawlFaultLatched := TRUE;
        bAlarm_AntiDropFault := TRUE;
        bSafetyTripActive := TRUE;
    END_IF;
END_IF;
IF bAntiDropPawl_Engaged AND (NOT bAntiDropPawlRetractCmd) THEN
    bAlarm_AntiDropFault := FALSE;
END_IF;

(* --- 5. MASTER SAFE STATE HARVEST & ACTUATOR HARDWARE INTERLOCKS --- *)
IF bSafetyTripActive THEN
    bExtruderSTO_TripCmd := TRUE;         (* Safe Torque Off (STO) cut to extruder servo drives *)
    bAccumulatorDumpValveCmd := TRUE;     (* De-energize high-pressure hydraulic accumulator safety relief dump *)
    rWDS_ServoCommand_mA := 0.0;
    bPreBlowValveCmd := FALSE;
    bMainBlowValveCmd := FALSE;
    bBottomNeedleBlowCmd := FALSE;
    rCryoCirculationValve_pct := 0.0;
    bExhaustVentValveCmd := TRUE;         (* Emergency dump mold cavity pressure to 0 bar *)
ELSE
    bExtruderSTO_TripCmd := FALSE;
    bAccumulatorDumpValveCmd := FALSE;
END_IF;

(* --- 6. SAFETY FAULT MANUAL ACKNOWLEDGMENT & RESET PERMISSIVE --- *)
IF bResetCommand AND (NOT bSafetyTripActive) THEN
    IF bSafetyGate_ChA AND bSafetyGate_ChB AND bEStop_ChA AND bEStop_ChB AND bExtruderSTO_Healthy THEN
        bSafetyGateFaultLatched := FALSE;
        bEStopFaultLatched := FALSE;
        bAntiDropPawlFaultLatched := FALSE;
        bSTOFaultLatched := FALSE;
        bSafetyTripActive := FALSE;
    END_IF;
END_IF;


(* ========================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME CPK SPC METRICS *)
(* ========================================================================================= *)

(* --- 1. INDUSTRIAL ETHERNET / OPC UA TELEMETRY STATUS WORDS (32-BIT BIT-PACKED) --- *)
dwStatusWord1_Machine := 16#00000000;
dwStatusWord1_Machine.%X0 := bInitialized;
dwStatusWord1_Machine.%X1 := bAutoModeSelected;
dwStatusWord1_Machine.%X2 := (ePackMLState = 9); (* Execute Mode Active *)
dwStatusWord1_Machine.%X3 := (ePackMLState = 0); (* Stopped *)
dwStatusWord1_Machine.%X4 := (ePackMLState = 2); (* Idle *)
dwStatusWord1_Machine.%X5 := (eExecutePhase = 2); (* Parison Extruding *)
dwStatusWord1_Machine.%X6 := (eExecutePhase = 5); (* Clamped High Tonnage *)
dwStatusWord1_Machine.%X7 := (eExecutePhase = 7); (* High Pressure Blow *)
dwStatusWord1_Machine.%X8 := (eExecutePhase = 9); (* Nitrogen Cryo Flush *)
dwStatusWord1_Machine.%X9 := (eExecutePhase = 11); (* Mold Opening *)
dwStatusWord1_Machine.%X10 := (eExecutePhase = 12); (* Robot Unloading *)
dwStatusWord1_Machine.%X11 := (ePackMLState = 16); (* Emergency Trip Aborted *)
dwStatusWord1_Machine.%X12 := (NOT bSafetyTripActive);
dwStatusWord1_Machine.%X13 := bExtrudersSynchronized;
dwStatusWord1_Machine.%X14 := bAntiDropPawl_Engaged;
dwStatusWord1_Machine.%X15 := bLightCurtainMuted;
dwStatusWord1_Machine := dwStatusWord1_Machine OR SHL(INT_TO_DWORD(ePackMLState), 16) OR SHL(INT_TO_DWORD(eExecutePhase), 24);

dwStatusWord2_Extruder := 16#00000000;
dwStatusWord2_Extruder.%X0 := (rExtruderSpeed_MainHDPE > 1.0);
dwStatusWord2_Extruder.%X1 := (rExtruderSpeed_EVOH > 1.0);
dwStatusWord2_Extruder.%X2 := (rExtruderSpeed_Adhesive > 1.0);
dwStatusWord2_Extruder.%X3 := (rExtruderSpeed_Regrind > 1.0);
dwStatusWord2_Extruder.%X4 := (rExtruderMeltTemp_HDPE >= 185.0);
dwStatusWord2_Extruder.%X5 := (rExtruderMeltTemp_EVOH >= 190.0);
dwStatusWord2_Extruder.%X6 := (rExtruderMeltTemp_Adhesive >= 180.0);
dwStatusWord2_Extruder.%X7 := (rExtruderMeltTemp_Regrind >= 185.0);
dwStatusWord2_Extruder.%X8 := (rVoted_DieMeltPress_bar >= 150.0);
dwStatusWord2_Extruder.%X9 := (rTotalThroughput_kg_h >= 250.0);
dwStatusWord2_Extruder.%X10 := bTMR_DiePress_Degraded;
dwStatusWord2_Extruder.%X11 := bTMR_SagLen_Degraded;
dwStatusWord2_Extruder.%X12 := bTMR_MandrelPos_Degraded;
dwStatusWord2_Extruder.%X13 := bExtruderSTO_Healthy;

dwStatusWord3_Clamping := 16#00000000;
dwStatusWord3_Clamping.%X0 := bMoldFullyOpenLimit;
dwStatusWord3_Clamping.%X1 := bMoldLowPressureCloseLimit;
dwStatusWord3_Clamping.%X2 := bMoldTonnageLockedLimit;
dwStatusWord3_Clamping.%X3 := (rVoted_ClampTonnage_kN >= 2400.0);
dwStatusWord3_Clamping.%X4 := bBlowPinInsertCmd;
dwStatusWord3_Clamping.%X5 := bBlowPinRetractCmd;
dwStatusWord3_Clamping.%X6 := bPreBlowValveCmd;
dwStatusWord3_Clamping.%X7 := bMainBlowValveCmd;
dwStatusWord3_Clamping.%X8 := (rCryoCirculationValve_pct > 5.0);
dwStatusWord3_Clamping.%X9 := bExhaustVentValveCmd;
dwStatusWord3_Clamping.%X10 := bTMR_BlowPress_Degraded;
dwStatusWord3_Clamping.%X11 := bTMR_ClampTonn_Degraded;
dwStatusWord3_Clamping.%X12 := bTMR_MoldDeltaT_Degraded;
dwStatusWord3_Clamping.%X13 := bAntiDropPawlRetractCmd;
dwStatusWord3_Clamping.%X14 := bMagneticGateLockCmd;

dwStatusWord4_Quality := 16#00000000;
dwStatusWord4_Quality.%X0 := bRobotGripperClosed;
dwStatusWord4_Quality.%X1 := bRobotPartExtracted;
dwStatusWord4_Quality.%X2 := bRobotExtractPermissive;
dwStatusWord4_Quality.%X3 := bTrimmerPunchInHome;
dwStatusWord4_Quality.%X4 := bTrimmerCycleStartCmd;
dwStatusWord4_Quality.%X5 := bScrapConveyorRunCmd;
dwStatusWord4_Quality.%X6 := bSPCBufferPrimed;
dwStatusWord4_Quality.%X7 := (rWallThickness_Cpk >= 1.33);
dwStatusWord4_Quality.%X8 := (rPartWeight_Cpk >= 1.33);
dwStatusWord4_Quality.%X9 := (rVolume_Cpk >= 1.33);

(* --- 2. ANSI/ISA-18.2 ALARM WORDS BIT-PACKING (32-BIT) --- *)
dwAlarmWord1_MeltPressure := 16#00000000;
dwAlarmWord1_MeltPressure.%X0 := bAlarm_DiePress_HH;
dwAlarmWord1_MeltPressure.%X1 := bAlarm_DiePress_H;
dwAlarmWord1_MeltPressure.%X2 := bAlarm_DiePress_LL;
dwAlarmWord1_MeltPressure.%X3 := (rDieMeltPress_ChA > rTrip_DiePress_HH_bar);
dwAlarmWord1_MeltPressure.%X4 := (rDieMeltPress_ChB > rTrip_DiePress_HH_bar);
dwAlarmWord1_MeltPressure.%X5 := (rDieMeltPress_ChC > rTrip_DiePress_HH_bar);

dwAlarmWord2_BlowPressure := 16#00000000;
dwAlarmWord2_BlowPressure.%X0 := bAlarm_BlowPress_Fail;
dwAlarmWord2_BlowPressure.%X1 := (rVoted_BlowNeedlePress_bar > rTrip_BlowPress_HH_bar);
dwAlarmWord2_BlowPressure.%X2 := (rVoted_BlowNeedlePress_bar < rTrip_BlowPress_LL_bar);

dwAlarmWord3_TempDeviations := 16#00000000;
dwAlarmWord3_TempDeviations.%X0 := bAlarm_PinchWeldCold;
dwAlarmWord3_TempDeviations.%X1 := bAlarm_HydOilOvertemp;
dwAlarmWord3_TempDeviations.%X2 := (rVoted_MoldCoolDeltaT_degC > 8.0);
dwAlarmWord3_TempDeviations.%X3 := (rHPU_OilTemp_degC > rTrip_HydOilTemp_HH_degC);

dwAlarmWord4_QualitySPC := 16#00000000;
dwAlarmWord4_QualitySPC.%X0 := bAlarm_WallThinBreach;
dwAlarmWord4_QualitySPC.%X1 := (rWallThickness_Cpk < 1.33);
dwAlarmWord4_QualitySPC.%X2 := (rPartWeight_Cpk < 1.33);
dwAlarmWord4_QualitySPC.%X3 := (rVolume_Cpk < 1.33);

dwAlarmWord5_HydraulicServo := 16#00000000;
dwAlarmWord5_HydraulicServo.%X0 := bAlarm_ClampTonnage_Fault;
dwAlarmWord5_HydraulicServo.%X1 := bAlarm_PlatenTiltFault;
dwAlarmWord5_HydraulicServo.%X2 := bAlarm_DieGapFollowingErr;

dwAlarmWord6_RobotTrimmer := 16#00000000;
dwAlarmWord6_RobotTrimmer.%X0 := bAlarm_TrimmerOverforce;
dwAlarmWord6_RobotTrimmer.%X1 := (rTrimmerPunchForce_kN > 42.0);

dwAlarmWord7_SensorDiscrepancy := 16#00000000;
dwAlarmWord7_SensorDiscrepancy.%X0 := bTMR_MandrelPos_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X1 := bTMR_MandrelPos_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X2 := bTMR_MandrelPos_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X3 := bTMR_DiePress_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X4 := bTMR_DiePress_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X5 := bTMR_DiePress_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X6 := bTMR_BlowPress_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X7 := bTMR_BlowPress_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X8 := bTMR_BlowPress_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X9 := bTMR_ClampTonn_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X10 := bTMR_ClampTonn_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X11 := bTMR_ClampTonn_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X12 := bTMR_MoldDeltaT_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X13 := bTMR_MoldDeltaT_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X14 := bTMR_MoldDeltaT_Fault_ChC;
dwAlarmWord7_SensorDiscrepancy.%X15 := bTMR_SagLen_Fault_ChA;
dwAlarmWord7_SensorDiscrepancy.%X16 := bTMR_SagLen_Fault_ChB;
dwAlarmWord7_SensorDiscrepancy.%X17 := bTMR_SagLen_Fault_ChC;

dwAlarmWord8_SystemWarnings := 16#00000000;
dwAlarmWord8_SystemWarnings.%X0 := bAlarm_CycleTimeDrift;
dwAlarmWord8_SystemWarnings.%X1 := bAlarm_SafetyGateTripped;
dwAlarmWord8_SystemWarnings.%X2 := bAlarm_AntiDropFault;
dwAlarmWord8_SystemWarnings.%X3 := (udiTotalScrapTanks > 10);

(* --- 3. REAL-TIME STATISTICAL PROCESS CONTROL (SPC) 50-CONTAINER CPK ENGINE --- *)
(* Update online quality metrics at part unload phase (Phase 12) *)
IF (ePackMLState = 9 AND eExecutePhase = 12) AND (tPhaseDwellTimer <= (rScanTime_ms / 1000.0) * 1.5) THEN
    (* Calculate container volume based on internal air mass displacement *)
    rContainerVolume_Calculated_L := 50.05 + ((rVoted_BlowNeedlePress_bar - 12.0) * 0.12);
    rMinWallThickness_Measured_mm := (aX_State[7] / 1000.0);
    rContainerPartWeight_g := 6250.0 + ((rMinWallThickness_Measured_mm - 3.20) * 312.5);
    
    (* Push to 50-container rolling ring buffer *)
    aPartWeightHistory[nSPCBufferIndex] := rContainerPartWeight_g;
    aWallThicknessHistory[nSPCBufferIndex] := rMinWallThickness_Measured_mm;
    aVolumeHistory[nSPCBufferIndex] := rContainerVolume_Calculated_L;
    nSPCBufferIndex := nSPCBufferIndex + 1;
    IF nSPCBufferIndex > 50 THEN
        nSPCBufferIndex := 1;
        bSPCBufferPrimed := TRUE;
    END_IF;
END_IF;

(* 3.1 Unrolled 50-Container Mean for Blown Part Weight [g] *)
rMeanPartWeight_g := (aPartWeightHistory[1] + aPartWeightHistory[2] + aPartWeightHistory[3] + aPartWeightHistory[4] + aPartWeightHistory[5] + aPartWeightHistory[6] + aPartWeightHistory[7] + aPartWeightHistory[8] + aPartWeightHistory[9] + aPartWeightHistory[10] + aPartWeightHistory[11] + aPartWeightHistory[12] + aPartWeightHistory[13] + aPartWeightHistory[14] + aPartWeightHistory[15] + aPartWeightHistory[16] + aPartWeightHistory[17] + aPartWeightHistory[18] + aPartWeightHistory[19] + aPartWeightHistory[20] + aPartWeightHistory[21] + aPartWeightHistory[22] + aPartWeightHistory[23] + aPartWeightHistory[24] + aPartWeightHistory[25] + aPartWeightHistory[26] + aPartWeightHistory[27] + aPartWeightHistory[28] + aPartWeightHistory[29] + aPartWeightHistory[30] + aPartWeightHistory[31] + aPartWeightHistory[32] + aPartWeightHistory[33] + aPartWeightHistory[34] + aPartWeightHistory[35] + aPartWeightHistory[36] + aPartWeightHistory[37] + aPartWeightHistory[38] + aPartWeightHistory[39] + aPartWeightHistory[40] + aPartWeightHistory[41] + aPartWeightHistory[42] + aPartWeightHistory[43] + aPartWeightHistory[44] + aPartWeightHistory[45] + aPartWeightHistory[46] + aPartWeightHistory[47] + aPartWeightHistory[48] + aPartWeightHistory[49] + aPartWeightHistory[50]) / 50.0;

(* 3.2 Unrolled 50-Container Sample Variance & Standard Deviation for Part Weight *)
rStdDevPartWeight_g := SQRT((
    ((aPartWeightHistory[1] - rMeanPartWeight_g) * (aPartWeightHistory[1] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[2] - rMeanPartWeight_g) * (aPartWeightHistory[2] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[3] - rMeanPartWeight_g) * (aPartWeightHistory[3] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[4] - rMeanPartWeight_g) * (aPartWeightHistory[4] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[5] - rMeanPartWeight_g) * (aPartWeightHistory[5] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[6] - rMeanPartWeight_g) * (aPartWeightHistory[6] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[7] - rMeanPartWeight_g) * (aPartWeightHistory[7] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[8] - rMeanPartWeight_g) * (aPartWeightHistory[8] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[9] - rMeanPartWeight_g) * (aPartWeightHistory[9] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[10] - rMeanPartWeight_g) * (aPartWeightHistory[10] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[11] - rMeanPartWeight_g) * (aPartWeightHistory[11] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[12] - rMeanPartWeight_g) * (aPartWeightHistory[12] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[13] - rMeanPartWeight_g) * (aPartWeightHistory[13] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[14] - rMeanPartWeight_g) * (aPartWeightHistory[14] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[15] - rMeanPartWeight_g) * (aPartWeightHistory[15] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[16] - rMeanPartWeight_g) * (aPartWeightHistory[16] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[17] - rMeanPartWeight_g) * (aPartWeightHistory[17] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[18] - rMeanPartWeight_g) * (aPartWeightHistory[18] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[19] - rMeanPartWeight_g) * (aPartWeightHistory[19] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[20] - rMeanPartWeight_g) * (aPartWeightHistory[20] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[21] - rMeanPartWeight_g) * (aPartWeightHistory[21] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[22] - rMeanPartWeight_g) * (aPartWeightHistory[22] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[23] - rMeanPartWeight_g) * (aPartWeightHistory[23] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[24] - rMeanPartWeight_g) * (aPartWeightHistory[24] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[25] - rMeanPartWeight_g) * (aPartWeightHistory[25] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[26] - rMeanPartWeight_g) * (aPartWeightHistory[26] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[27] - rMeanPartWeight_g) * (aPartWeightHistory[27] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[28] - rMeanPartWeight_g) * (aPartWeightHistory[28] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[29] - rMeanPartWeight_g) * (aPartWeightHistory[29] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[30] - rMeanPartWeight_g) * (aPartWeightHistory[30] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[31] - rMeanPartWeight_g) * (aPartWeightHistory[31] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[32] - rMeanPartWeight_g) * (aPartWeightHistory[32] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[33] - rMeanPartWeight_g) * (aPartWeightHistory[33] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[34] - rMeanPartWeight_g) * (aPartWeightHistory[34] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[35] - rMeanPartWeight_g) * (aPartWeightHistory[35] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[36] - rMeanPartWeight_g) * (aPartWeightHistory[36] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[37] - rMeanPartWeight_g) * (aPartWeightHistory[37] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[38] - rMeanPartWeight_g) * (aPartWeightHistory[38] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[39] - rMeanPartWeight_g) * (aPartWeightHistory[39] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[40] - rMeanPartWeight_g) * (aPartWeightHistory[40] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[41] - rMeanPartWeight_g) * (aPartWeightHistory[41] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[42] - rMeanPartWeight_g) * (aPartWeightHistory[42] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[43] - rMeanPartWeight_g) * (aPartWeightHistory[43] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[44] - rMeanPartWeight_g) * (aPartWeightHistory[44] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[45] - rMeanPartWeight_g) * (aPartWeightHistory[45] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[46] - rMeanPartWeight_g) * (aPartWeightHistory[46] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[47] - rMeanPartWeight_g) * (aPartWeightHistory[47] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[48] - rMeanPartWeight_g) * (aPartWeightHistory[48] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[49] - rMeanPartWeight_g) * (aPartWeightHistory[49] - rMeanPartWeight_g)) +
    ((aPartWeightHistory[50] - rMeanPartWeight_g) * (aPartWeightHistory[50] - rMeanPartWeight_g))
) / 49.0);
IF rStdDevPartWeight_g < 0.01 THEN
    rStdDevPartWeight_g := 0.01;
END_IF;

(* 3.3 Cp & Cpk Calculation for Part Weight (LSL = 6050.0 g, USL = 6450.0 g) *)
rPartWeight_Cp := (rPartWeight_USL_g - rPartWeight_LSL_g) / (6.0 * rStdDevPartWeight_g);
IF ((rPartWeight_USL_g - rMeanPartWeight_g) / (3.0 * rStdDevPartWeight_g)) < ((rMeanPartWeight_g - rPartWeight_LSL_g) / (3.0 * rStdDevPartWeight_g)) THEN
    rPartWeight_Cpk := (rPartWeight_USL_g - rMeanPartWeight_g) / (3.0 * rStdDevPartWeight_g);
ELSE
    rPartWeight_Cpk := (rMeanPartWeight_g - rPartWeight_LSL_g) / (3.0 * rStdDevPartWeight_g);
END_IF;

(* 3.4 Unrolled 50-Container Mean for Wall Thickness [mm] *)
rMeanWallThickness_mm := (aWallThicknessHistory[1] + aWallThicknessHistory[2] + aWallThicknessHistory[3] + aWallThicknessHistory[4] + aWallThicknessHistory[5] + aWallThicknessHistory[6] + aWallThicknessHistory[7] + aWallThicknessHistory[8] + aWallThicknessHistory[9] + aWallThicknessHistory[10] + aWallThicknessHistory[11] + aWallThicknessHistory[12] + aWallThicknessHistory[13] + aWallThicknessHistory[14] + aWallThicknessHistory[15] + aWallThicknessHistory[16] + aWallThicknessHistory[17] + aWallThicknessHistory[18] + aWallThicknessHistory[19] + aWallThicknessHistory[20] + aWallThicknessHistory[21] + aWallThicknessHistory[22] + aWallThicknessHistory[23] + aWallThicknessHistory[24] + aWallThicknessHistory[25] + aWallThicknessHistory[26] + aWallThicknessHistory[27] + aWallThicknessHistory[28] + aWallThicknessHistory[29] + aWallThicknessHistory[30] + aWallThicknessHistory[31] + aWallThicknessHistory[32] + aWallThicknessHistory[33] + aWallThicknessHistory[34] + aWallThicknessHistory[35] + aWallThicknessHistory[36] + aWallThicknessHistory[37] + aWallThicknessHistory[38] + aWallThicknessHistory[39] + aWallThicknessHistory[40] + aWallThicknessHistory[41] + aWallThicknessHistory[42] + aWallThicknessHistory[43] + aWallThicknessHistory[44] + aWallThicknessHistory[45] + aWallThicknessHistory[46] + aWallThicknessHistory[47] + aWallThicknessHistory[48] + aWallThicknessHistory[49] + aWallThicknessHistory[50]) / 50.0;

(* 3.5 Unrolled 50-Container Sample Variance & Standard Deviation for Wall Thickness *)
rStdDevWallThickness_mm := SQRT((
    ((aWallThicknessHistory[1] - rMeanWallThickness_mm) * (aWallThicknessHistory[1] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[2] - rMeanWallThickness_mm) * (aWallThicknessHistory[2] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[3] - rMeanWallThickness_mm) * (aWallThicknessHistory[3] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[4] - rMeanWallThickness_mm) * (aWallThicknessHistory[4] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[5] - rMeanWallThickness_mm) * (aWallThicknessHistory[5] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[6] - rMeanWallThickness_mm) * (aWallThicknessHistory[6] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[7] - rMeanWallThickness_mm) * (aWallThicknessHistory[7] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[8] - rMeanWallThickness_mm) * (aWallThicknessHistory[8] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[9] - rMeanWallThickness_mm) * (aWallThicknessHistory[9] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[10] - rMeanWallThickness_mm) * (aWallThicknessHistory[10] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[11] - rMeanWallThickness_mm) * (aWallThicknessHistory[11] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[12] - rMeanWallThickness_mm) * (aWallThicknessHistory[12] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[13] - rMeanWallThickness_mm) * (aWallThicknessHistory[13] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[14] - rMeanWallThickness_mm) * (aWallThicknessHistory[14] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[15] - rMeanWallThickness_mm) * (aWallThicknessHistory[15] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[16] - rMeanWallThickness_mm) * (aWallThicknessHistory[16] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[17] - rMeanWallThickness_mm) * (aWallThicknessHistory[17] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[18] - rMeanWallThickness_mm) * (aWallThicknessHistory[18] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[19] - rMeanWallThickness_mm) * (aWallThicknessHistory[19] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[20] - rMeanWallThickness_mm) * (aWallThicknessHistory[20] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[21] - rMeanWallThickness_mm) * (aWallThicknessHistory[21] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[22] - rMeanWallThickness_mm) * (aWallThicknessHistory[22] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[23] - rMeanWallThickness_mm) * (aWallThicknessHistory[23] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[24] - rMeanWallThickness_mm) * (aWallThicknessHistory[24] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[25] - rMeanWallThickness_mm) * (aWallThicknessHistory[25] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[26] - rMeanWallThickness_mm) * (aWallThicknessHistory[26] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[27] - rMeanWallThickness_mm) * (aWallThicknessHistory[27] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[28] - rMeanWallThickness_mm) * (aWallThicknessHistory[28] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[29] - rMeanWallThickness_mm) * (aWallThicknessHistory[29] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[30] - rMeanWallThickness_mm) * (aWallThicknessHistory[30] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[31] - rMeanWallThickness_mm) * (aWallThicknessHistory[31] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[32] - rMeanWallThickness_mm) * (aWallThicknessHistory[32] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[33] - rMeanWallThickness_mm) * (aWallThicknessHistory[33] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[34] - rMeanWallThickness_mm) * (aWallThicknessHistory[34] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[35] - rMeanWallThickness_mm) * (aWallThicknessHistory[35] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[36] - rMeanWallThickness_mm) * (aWallThicknessHistory[36] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[37] - rMeanWallThickness_mm) * (aWallThicknessHistory[37] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[38] - rMeanWallThickness_mm) * (aWallThicknessHistory[38] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[39] - rMeanWallThickness_mm) * (aWallThicknessHistory[39] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[40] - rMeanWallThickness_mm) * (aWallThicknessHistory[40] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[41] - rMeanWallThickness_mm) * (aWallThicknessHistory[41] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[42] - rMeanWallThickness_mm) * (aWallThicknessHistory[42] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[43] - rMeanWallThickness_mm) * (aWallThicknessHistory[43] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[44] - rMeanWallThickness_mm) * (aWallThicknessHistory[44] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[45] - rMeanWallThickness_mm) * (aWallThicknessHistory[45] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[46] - rMeanWallThickness_mm) * (aWallThicknessHistory[46] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[47] - rMeanWallThickness_mm) * (aWallThicknessHistory[47] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[48] - rMeanWallThickness_mm) * (aWallThicknessHistory[48] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[49] - rMeanWallThickness_mm) * (aWallThicknessHistory[49] - rMeanWallThickness_mm)) +
    ((aWallThicknessHistory[50] - rMeanWallThickness_mm) * (aWallThicknessHistory[50] - rMeanWallThickness_mm))
) / 49.0);
IF rStdDevWallThickness_mm < 0.001 THEN
    rStdDevWallThickness_mm := 0.001;
END_IF;

(* 3.6 Cp & Cpk Calculation for Wall Thickness (LSL = 2.20 mm, USL = 4.20 mm) *)
rWallThickness_Cp := (rWallThick_USL_mm - rWallThick_LSL_mm) / (6.0 * rStdDevWallThickness_mm);
IF ((rWallThick_USL_mm - rMeanWallThickness_mm) / (3.0 * rStdDevWallThickness_mm)) < ((rMeanWallThickness_mm - rWallThick_LSL_mm) / (3.0 * rStdDevWallThickness_mm)) THEN
    rWallThickness_Cpk := (rWallThick_USL_mm - rMeanWallThickness_mm) / (3.0 * rStdDevWallThickness_mm);
ELSE
    rWallThickness_Cpk := (rMeanWallThickness_mm - rWallThick_LSL_mm) / (3.0 * rStdDevWallThickness_mm);
END_IF;

(* 3.7 Unrolled 50-Container Mean for Container Volume [L] *)
rMeanVolume_L := (aVolumeHistory[1] + aVolumeHistory[2] + aVolumeHistory[3] + aVolumeHistory[4] + aVolumeHistory[5] + aVolumeHistory[6] + aVolumeHistory[7] + aVolumeHistory[8] + aVolumeHistory[9] + aVolumeHistory[10] + aVolumeHistory[11] + aVolumeHistory[12] + aVolumeHistory[13] + aVolumeHistory[14] + aVolumeHistory[15] + aVolumeHistory[16] + aVolumeHistory[17] + aVolumeHistory[18] + aVolumeHistory[19] + aVolumeHistory[20] + aVolumeHistory[21] + aVolumeHistory[22] + aVolumeHistory[23] + aVolumeHistory[24] + aVolumeHistory[25] + aVolumeHistory[26] + aVolumeHistory[27] + aVolumeHistory[28] + aVolumeHistory[29] + aVolumeHistory[30] + aVolumeHistory[31] + aVolumeHistory[32] + aVolumeHistory[33] + aVolumeHistory[34] + aVolumeHistory[35] + aVolumeHistory[36] + aVolumeHistory[37] + aVolumeHistory[38] + aVolumeHistory[39] + aVolumeHistory[40] + aVolumeHistory[41] + aVolumeHistory[42] + aVolumeHistory[43] + aVolumeHistory[44] + aVolumeHistory[45] + aVolumeHistory[46] + aVolumeHistory[47] + aVolumeHistory[48] + aVolumeHistory[49] + aVolumeHistory[50]) / 50.0;

(* 3.8 Unrolled 50-Container Sample Variance & Standard Deviation for Container Volume *)
rStdDevVolume_L := SQRT((
    ((aVolumeHistory[1] - rMeanVolume_L) * (aVolumeHistory[1] - rMeanVolume_L)) +
    ((aVolumeHistory[2] - rMeanVolume_L) * (aVolumeHistory[2] - rMeanVolume_L)) +
    ((aVolumeHistory[3] - rMeanVolume_L) * (aVolumeHistory[3] - rMeanVolume_L)) +
    ((aVolumeHistory[4] - rMeanVolume_L) * (aVolumeHistory[4] - rMeanVolume_L)) +
    ((aVolumeHistory[5] - rMeanVolume_L) * (aVolumeHistory[5] - rMeanVolume_L)) +
    ((aVolumeHistory[6] - rMeanVolume_L) * (aVolumeHistory[6] - rMeanVolume_L)) +
    ((aVolumeHistory[7] - rMeanVolume_L) * (aVolumeHistory[7] - rMeanVolume_L)) +
    ((aVolumeHistory[8] - rMeanVolume_L) * (aVolumeHistory[8] - rMeanVolume_L)) +
    ((aVolumeHistory[9] - rMeanVolume_L) * (aVolumeHistory[9] - rMeanVolume_L)) +
    ((aVolumeHistory[10] - rMeanVolume_L) * (aVolumeHistory[10] - rMeanVolume_L)) +
    ((aVolumeHistory[11] - rMeanVolume_L) * (aVolumeHistory[11] - rMeanVolume_L)) +
    ((aVolumeHistory[12] - rMeanVolume_L) * (aVolumeHistory[12] - rMeanVolume_L)) +
    ((aVolumeHistory[13] - rMeanVolume_L) * (aVolumeHistory[13] - rMeanVolume_L)) +
    ((aVolumeHistory[14] - rMeanVolume_L) * (aVolumeHistory[14] - rMeanVolume_L)) +
    ((aVolumeHistory[15] - rMeanVolume_L) * (aVolumeHistory[15] - rMeanVolume_L)) +
    ((aVolumeHistory[16] - rMeanVolume_L) * (aVolumeHistory[16] - rMeanVolume_L)) +
    ((aVolumeHistory[17] - rMeanVolume_L) * (aVolumeHistory[17] - rMeanVolume_L)) +
    ((aVolumeHistory[18] - rMeanVolume_L) * (aVolumeHistory[18] - rMeanVolume_L)) +
    ((aVolumeHistory[19] - rMeanVolume_L) * (aVolumeHistory[19] - rMeanVolume_L)) +
    ((aVolumeHistory[20] - rMeanVolume_L) * (aVolumeHistory[20] - rMeanVolume_L)) +
    ((aVolumeHistory[21] - rMeanVolume_L) * (aVolumeHistory[21] - rMeanVolume_L)) +
    ((aVolumeHistory[22] - rMeanVolume_L) * (aVolumeHistory[22] - rMeanVolume_L)) +
    ((aVolumeHistory[23] - rMeanVolume_L) * (aVolumeHistory[23] - rMeanVolume_L)) +
    ((aVolumeHistory[24] - rMeanVolume_L) * (aVolumeHistory[24] - rMeanVolume_L)) +
    ((aVolumeHistory[25] - rMeanVolume_L) * (aVolumeHistory[25] - rMeanVolume_L)) +
    ((aVolumeHistory[26] - rMeanVolume_L) * (aVolumeHistory[26] - rMeanVolume_L)) +
    ((aVolumeHistory[27] - rMeanVolume_L) * (aVolumeHistory[27] - rMeanVolume_L)) +
    ((aVolumeHistory[28] - rMeanVolume_L) * (aVolumeHistory[28] - rMeanVolume_L)) +
    ((aVolumeHistory[29] - rMeanVolume_L) * (aVolumeHistory[29] - rMeanVolume_L)) +
    ((aVolumeHistory[30] - rMeanVolume_L) * (aVolumeHistory[30] - rMeanVolume_L)) +
    ((aVolumeHistory[31] - rMeanVolume_L) * (aVolumeHistory[31] - rMeanVolume_L)) +
    ((aVolumeHistory[32] - rMeanVolume_L) * (aVolumeHistory[32] - rMeanVolume_L)) +
    ((aVolumeHistory[33] - rMeanVolume_L) * (aVolumeHistory[33] - rMeanVolume_L)) +
    ((aVolumeHistory[34] - rMeanVolume_L) * (aVolumeHistory[34] - rMeanVolume_L)) +
    ((aVolumeHistory[35] - rMeanVolume_L) * (aVolumeHistory[35] - rMeanVolume_L)) +
    ((aVolumeHistory[36] - rMeanVolume_L) * (aVolumeHistory[36] - rMeanVolume_L)) +
    ((aVolumeHistory[37] - rMeanVolume_L) * (aVolumeHistory[37] - rMeanVolume_L)) +
    ((aVolumeHistory[38] - rMeanVolume_L) * (aVolumeHistory[38] - rMeanVolume_L)) +
    ((aVolumeHistory[39] - rMeanVolume_L) * (aVolumeHistory[39] - rMeanVolume_L)) +
    ((aVolumeHistory[40] - rMeanVolume_L) * (aVolumeHistory[40] - rMeanVolume_L)) +
    ((aVolumeHistory[41] - rMeanVolume_L) * (aVolumeHistory[41] - rMeanVolume_L)) +
    ((aVolumeHistory[42] - rMeanVolume_L) * (aVolumeHistory[42] - rMeanVolume_L)) +
    ((aVolumeHistory[43] - rMeanVolume_L) * (aVolumeHistory[43] - rMeanVolume_L)) +
    ((aVolumeHistory[44] - rMeanVolume_L) * (aVolumeHistory[44] - rMeanVolume_L)) +
    ((aVolumeHistory[45] - rMeanVolume_L) * (aVolumeHistory[45] - rMeanVolume_L)) +
    ((aVolumeHistory[46] - rMeanVolume_L) * (aVolumeHistory[46] - rMeanVolume_L)) +
    ((aVolumeHistory[47] - rMeanVolume_L) * (aVolumeHistory[47] - rMeanVolume_L)) +
    ((aVolumeHistory[48] - rMeanVolume_L) * (aVolumeHistory[48] - rMeanVolume_L)) +
    ((aVolumeHistory[49] - rMeanVolume_L) * (aVolumeHistory[49] - rMeanVolume_L)) +
    ((aVolumeHistory[50] - rMeanVolume_L) * (aVolumeHistory[50] - rMeanVolume_L))
) / 49.0);
IF rStdDevVolume_L < 0.001 THEN
    rStdDevVolume_L := 0.001;
END_IF;

(* 3.9 Cp & Cpk Calculation for Container Volume (LSL = 49.00 L, USL = 51.00 L) *)
rVolume_Cp := (rVolume_USL_L - rVolume_LSL_L) / (6.0 * rStdDevVolume_L);
IF ((rVolume_USL_L - rMeanVolume_L) / (3.0 * rStdDevVolume_L)) < ((rMeanVolume_L - rVolume_LSL_L) / (3.0 * rStdDevVolume_L)) THEN
    rVolume_Cpk := (rVolume_USL_L - rMeanVolume_L) / (3.0 * rStdDevVolume_L);
ELSE
    rVolume_Cpk := (rMeanVolume_L - rVolume_LSL_L) / (3.0 * rStdDevVolume_L);
END_IF;

(* --- 4. 128-POINT PROFILE POINTWISE WALL THICKNESS VARIANCE BUFFER --- *)
aParisonActualProfile[  1] := aParisonWDS_SetProfile[  1] * 0.965;
aParisonThicknessVariance[  1] := (aParisonActualProfile[  1] - 3.20) * (aParisonActualProfile[  1] - 3.20);
aParisonActualProfile[  2] := aParisonWDS_SetProfile[  2] * 0.965;
aParisonThicknessVariance[  2] := (aParisonActualProfile[  2] - 3.20) * (aParisonActualProfile[  2] - 3.20);
aParisonActualProfile[  3] := aParisonWDS_SetProfile[  3] * 0.965;
aParisonThicknessVariance[  3] := (aParisonActualProfile[  3] - 3.20) * (aParisonActualProfile[  3] - 3.20);
aParisonActualProfile[  4] := aParisonWDS_SetProfile[  4] * 0.965;
aParisonThicknessVariance[  4] := (aParisonActualProfile[  4] - 3.20) * (aParisonActualProfile[  4] - 3.20);
aParisonActualProfile[  5] := aParisonWDS_SetProfile[  5] * 0.965;
aParisonThicknessVariance[  5] := (aParisonActualProfile[  5] - 3.20) * (aParisonActualProfile[  5] - 3.20);
aParisonActualProfile[  6] := aParisonWDS_SetProfile[  6] * 0.965;
aParisonThicknessVariance[  6] := (aParisonActualProfile[  6] - 3.20) * (aParisonActualProfile[  6] - 3.20);
aParisonActualProfile[  7] := aParisonWDS_SetProfile[  7] * 0.965;
aParisonThicknessVariance[  7] := (aParisonActualProfile[  7] - 3.20) * (aParisonActualProfile[  7] - 3.20);
aParisonActualProfile[  8] := aParisonWDS_SetProfile[  8] * 0.965;
aParisonThicknessVariance[  8] := (aParisonActualProfile[  8] - 3.20) * (aParisonActualProfile[  8] - 3.20);
aParisonActualProfile[  9] := aParisonWDS_SetProfile[  9] * 0.965;
aParisonThicknessVariance[  9] := (aParisonActualProfile[  9] - 3.20) * (aParisonActualProfile[  9] - 3.20);
aParisonActualProfile[ 10] := aParisonWDS_SetProfile[ 10] * 0.965;
aParisonThicknessVariance[ 10] := (aParisonActualProfile[ 10] - 3.20) * (aParisonActualProfile[ 10] - 3.20);
aParisonActualProfile[ 11] := aParisonWDS_SetProfile[ 11] * 0.965;
aParisonThicknessVariance[ 11] := (aParisonActualProfile[ 11] - 3.20) * (aParisonActualProfile[ 11] - 3.20);
aParisonActualProfile[ 12] := aParisonWDS_SetProfile[ 12] * 0.965;
aParisonThicknessVariance[ 12] := (aParisonActualProfile[ 12] - 3.20) * (aParisonActualProfile[ 12] - 3.20);
aParisonActualProfile[ 13] := aParisonWDS_SetProfile[ 13] * 0.965;
aParisonThicknessVariance[ 13] := (aParisonActualProfile[ 13] - 3.20) * (aParisonActualProfile[ 13] - 3.20);
aParisonActualProfile[ 14] := aParisonWDS_SetProfile[ 14] * 0.965;
aParisonThicknessVariance[ 14] := (aParisonActualProfile[ 14] - 3.20) * (aParisonActualProfile[ 14] - 3.20);
aParisonActualProfile[ 15] := aParisonWDS_SetProfile[ 15] * 0.965;
aParisonThicknessVariance[ 15] := (aParisonActualProfile[ 15] - 3.20) * (aParisonActualProfile[ 15] - 3.20);
aParisonActualProfile[ 16] := aParisonWDS_SetProfile[ 16] * 0.965;
aParisonThicknessVariance[ 16] := (aParisonActualProfile[ 16] - 3.20) * (aParisonActualProfile[ 16] - 3.20);
aParisonActualProfile[ 17] := aParisonWDS_SetProfile[ 17] * 0.965;
aParisonThicknessVariance[ 17] := (aParisonActualProfile[ 17] - 3.20) * (aParisonActualProfile[ 17] - 3.20);
aParisonActualProfile[ 18] := aParisonWDS_SetProfile[ 18] * 0.965;
aParisonThicknessVariance[ 18] := (aParisonActualProfile[ 18] - 3.20) * (aParisonActualProfile[ 18] - 3.20);
aParisonActualProfile[ 19] := aParisonWDS_SetProfile[ 19] * 0.965;
aParisonThicknessVariance[ 19] := (aParisonActualProfile[ 19] - 3.20) * (aParisonActualProfile[ 19] - 3.20);
aParisonActualProfile[ 20] := aParisonWDS_SetProfile[ 20] * 0.965;
aParisonThicknessVariance[ 20] := (aParisonActualProfile[ 20] - 3.20) * (aParisonActualProfile[ 20] - 3.20);
aParisonActualProfile[ 21] := aParisonWDS_SetProfile[ 21] * 0.965;
aParisonThicknessVariance[ 21] := (aParisonActualProfile[ 21] - 3.20) * (aParisonActualProfile[ 21] - 3.20);
aParisonActualProfile[ 22] := aParisonWDS_SetProfile[ 22] * 0.965;
aParisonThicknessVariance[ 22] := (aParisonActualProfile[ 22] - 3.20) * (aParisonActualProfile[ 22] - 3.20);
aParisonActualProfile[ 23] := aParisonWDS_SetProfile[ 23] * 0.965;
aParisonThicknessVariance[ 23] := (aParisonActualProfile[ 23] - 3.20) * (aParisonActualProfile[ 23] - 3.20);
aParisonActualProfile[ 24] := aParisonWDS_SetProfile[ 24] * 0.965;
aParisonThicknessVariance[ 24] := (aParisonActualProfile[ 24] - 3.20) * (aParisonActualProfile[ 24] - 3.20);
aParisonActualProfile[ 25] := aParisonWDS_SetProfile[ 25] * 0.965;
aParisonThicknessVariance[ 25] := (aParisonActualProfile[ 25] - 3.20) * (aParisonActualProfile[ 25] - 3.20);
aParisonActualProfile[ 26] := aParisonWDS_SetProfile[ 26] * 0.965;
aParisonThicknessVariance[ 26] := (aParisonActualProfile[ 26] - 3.20) * (aParisonActualProfile[ 26] - 3.20);
aParisonActualProfile[ 27] := aParisonWDS_SetProfile[ 27] * 0.965;
aParisonThicknessVariance[ 27] := (aParisonActualProfile[ 27] - 3.20) * (aParisonActualProfile[ 27] - 3.20);
aParisonActualProfile[ 28] := aParisonWDS_SetProfile[ 28] * 0.965;
aParisonThicknessVariance[ 28] := (aParisonActualProfile[ 28] - 3.20) * (aParisonActualProfile[ 28] - 3.20);
aParisonActualProfile[ 29] := aParisonWDS_SetProfile[ 29] * 0.965;
aParisonThicknessVariance[ 29] := (aParisonActualProfile[ 29] - 3.20) * (aParisonActualProfile[ 29] - 3.20);
aParisonActualProfile[ 30] := aParisonWDS_SetProfile[ 30] * 0.965;
aParisonThicknessVariance[ 30] := (aParisonActualProfile[ 30] - 3.20) * (aParisonActualProfile[ 30] - 3.20);
aParisonActualProfile[ 31] := aParisonWDS_SetProfile[ 31] * 0.965;
aParisonThicknessVariance[ 31] := (aParisonActualProfile[ 31] - 3.20) * (aParisonActualProfile[ 31] - 3.20);
aParisonActualProfile[ 32] := aParisonWDS_SetProfile[ 32] * 0.965;
aParisonThicknessVariance[ 32] := (aParisonActualProfile[ 32] - 3.20) * (aParisonActualProfile[ 32] - 3.20);
aParisonActualProfile[ 33] := aParisonWDS_SetProfile[ 33] * 0.965;
aParisonThicknessVariance[ 33] := (aParisonActualProfile[ 33] - 3.20) * (aParisonActualProfile[ 33] - 3.20);
aParisonActualProfile[ 34] := aParisonWDS_SetProfile[ 34] * 0.965;
aParisonThicknessVariance[ 34] := (aParisonActualProfile[ 34] - 3.20) * (aParisonActualProfile[ 34] - 3.20);
aParisonActualProfile[ 35] := aParisonWDS_SetProfile[ 35] * 0.965;
aParisonThicknessVariance[ 35] := (aParisonActualProfile[ 35] - 3.20) * (aParisonActualProfile[ 35] - 3.20);
aParisonActualProfile[ 36] := aParisonWDS_SetProfile[ 36] * 0.965;
aParisonThicknessVariance[ 36] := (aParisonActualProfile[ 36] - 3.20) * (aParisonActualProfile[ 36] - 3.20);
aParisonActualProfile[ 37] := aParisonWDS_SetProfile[ 37] * 0.965;
aParisonThicknessVariance[ 37] := (aParisonActualProfile[ 37] - 3.20) * (aParisonActualProfile[ 37] - 3.20);
aParisonActualProfile[ 38] := aParisonWDS_SetProfile[ 38] * 0.965;
aParisonThicknessVariance[ 38] := (aParisonActualProfile[ 38] - 3.20) * (aParisonActualProfile[ 38] - 3.20);
aParisonActualProfile[ 39] := aParisonWDS_SetProfile[ 39] * 0.965;
aParisonThicknessVariance[ 39] := (aParisonActualProfile[ 39] - 3.20) * (aParisonActualProfile[ 39] - 3.20);
aParisonActualProfile[ 40] := aParisonWDS_SetProfile[ 40] * 0.965;
aParisonThicknessVariance[ 40] := (aParisonActualProfile[ 40] - 3.20) * (aParisonActualProfile[ 40] - 3.20);
aParisonActualProfile[ 41] := aParisonWDS_SetProfile[ 41] * 0.965;
aParisonThicknessVariance[ 41] := (aParisonActualProfile[ 41] - 3.20) * (aParisonActualProfile[ 41] - 3.20);
aParisonActualProfile[ 42] := aParisonWDS_SetProfile[ 42] * 0.965;
aParisonThicknessVariance[ 42] := (aParisonActualProfile[ 42] - 3.20) * (aParisonActualProfile[ 42] - 3.20);
aParisonActualProfile[ 43] := aParisonWDS_SetProfile[ 43] * 0.965;
aParisonThicknessVariance[ 43] := (aParisonActualProfile[ 43] - 3.20) * (aParisonActualProfile[ 43] - 3.20);
aParisonActualProfile[ 44] := aParisonWDS_SetProfile[ 44] * 0.965;
aParisonThicknessVariance[ 44] := (aParisonActualProfile[ 44] - 3.20) * (aParisonActualProfile[ 44] - 3.20);
aParisonActualProfile[ 45] := aParisonWDS_SetProfile[ 45] * 0.965;
aParisonThicknessVariance[ 45] := (aParisonActualProfile[ 45] - 3.20) * (aParisonActualProfile[ 45] - 3.20);
aParisonActualProfile[ 46] := aParisonWDS_SetProfile[ 46] * 0.965;
aParisonThicknessVariance[ 46] := (aParisonActualProfile[ 46] - 3.20) * (aParisonActualProfile[ 46] - 3.20);
aParisonActualProfile[ 47] := aParisonWDS_SetProfile[ 47] * 0.965;
aParisonThicknessVariance[ 47] := (aParisonActualProfile[ 47] - 3.20) * (aParisonActualProfile[ 47] - 3.20);
aParisonActualProfile[ 48] := aParisonWDS_SetProfile[ 48] * 0.965;
aParisonThicknessVariance[ 48] := (aParisonActualProfile[ 48] - 3.20) * (aParisonActualProfile[ 48] - 3.20);
aParisonActualProfile[ 49] := aParisonWDS_SetProfile[ 49] * 0.965;
aParisonThicknessVariance[ 49] := (aParisonActualProfile[ 49] - 3.20) * (aParisonActualProfile[ 49] - 3.20);
aParisonActualProfile[ 50] := aParisonWDS_SetProfile[ 50] * 0.965;
aParisonThicknessVariance[ 50] := (aParisonActualProfile[ 50] - 3.20) * (aParisonActualProfile[ 50] - 3.20);
aParisonActualProfile[ 51] := aParisonWDS_SetProfile[ 51] * 0.965;
aParisonThicknessVariance[ 51] := (aParisonActualProfile[ 51] - 3.20) * (aParisonActualProfile[ 51] - 3.20);
aParisonActualProfile[ 52] := aParisonWDS_SetProfile[ 52] * 0.965;
aParisonThicknessVariance[ 52] := (aParisonActualProfile[ 52] - 3.20) * (aParisonActualProfile[ 52] - 3.20);
aParisonActualProfile[ 53] := aParisonWDS_SetProfile[ 53] * 0.965;
aParisonThicknessVariance[ 53] := (aParisonActualProfile[ 53] - 3.20) * (aParisonActualProfile[ 53] - 3.20);
aParisonActualProfile[ 54] := aParisonWDS_SetProfile[ 54] * 0.965;
aParisonThicknessVariance[ 54] := (aParisonActualProfile[ 54] - 3.20) * (aParisonActualProfile[ 54] - 3.20);
aParisonActualProfile[ 55] := aParisonWDS_SetProfile[ 55] * 0.965;
aParisonThicknessVariance[ 55] := (aParisonActualProfile[ 55] - 3.20) * (aParisonActualProfile[ 55] - 3.20);
aParisonActualProfile[ 56] := aParisonWDS_SetProfile[ 56] * 0.965;
aParisonThicknessVariance[ 56] := (aParisonActualProfile[ 56] - 3.20) * (aParisonActualProfile[ 56] - 3.20);
aParisonActualProfile[ 57] := aParisonWDS_SetProfile[ 57] * 0.965;
aParisonThicknessVariance[ 57] := (aParisonActualProfile[ 57] - 3.20) * (aParisonActualProfile[ 57] - 3.20);
aParisonActualProfile[ 58] := aParisonWDS_SetProfile[ 58] * 0.965;
aParisonThicknessVariance[ 58] := (aParisonActualProfile[ 58] - 3.20) * (aParisonActualProfile[ 58] - 3.20);
aParisonActualProfile[ 59] := aParisonWDS_SetProfile[ 59] * 0.965;
aParisonThicknessVariance[ 59] := (aParisonActualProfile[ 59] - 3.20) * (aParisonActualProfile[ 59] - 3.20);
aParisonActualProfile[ 60] := aParisonWDS_SetProfile[ 60] * 0.965;
aParisonThicknessVariance[ 60] := (aParisonActualProfile[ 60] - 3.20) * (aParisonActualProfile[ 60] - 3.20);
aParisonActualProfile[ 61] := aParisonWDS_SetProfile[ 61] * 0.965;
aParisonThicknessVariance[ 61] := (aParisonActualProfile[ 61] - 3.20) * (aParisonActualProfile[ 61] - 3.20);
aParisonActualProfile[ 62] := aParisonWDS_SetProfile[ 62] * 0.965;
aParisonThicknessVariance[ 62] := (aParisonActualProfile[ 62] - 3.20) * (aParisonActualProfile[ 62] - 3.20);
aParisonActualProfile[ 63] := aParisonWDS_SetProfile[ 63] * 0.965;
aParisonThicknessVariance[ 63] := (aParisonActualProfile[ 63] - 3.20) * (aParisonActualProfile[ 63] - 3.20);
aParisonActualProfile[ 64] := aParisonWDS_SetProfile[ 64] * 0.965;
aParisonThicknessVariance[ 64] := (aParisonActualProfile[ 64] - 3.20) * (aParisonActualProfile[ 64] - 3.20);
aParisonActualProfile[ 65] := aParisonWDS_SetProfile[ 65] * 0.965;
aParisonThicknessVariance[ 65] := (aParisonActualProfile[ 65] - 3.20) * (aParisonActualProfile[ 65] - 3.20);
aParisonActualProfile[ 66] := aParisonWDS_SetProfile[ 66] * 0.965;
aParisonThicknessVariance[ 66] := (aParisonActualProfile[ 66] - 3.20) * (aParisonActualProfile[ 66] - 3.20);
aParisonActualProfile[ 67] := aParisonWDS_SetProfile[ 67] * 0.965;
aParisonThicknessVariance[ 67] := (aParisonActualProfile[ 67] - 3.20) * (aParisonActualProfile[ 67] - 3.20);
aParisonActualProfile[ 68] := aParisonWDS_SetProfile[ 68] * 0.965;
aParisonThicknessVariance[ 68] := (aParisonActualProfile[ 68] - 3.20) * (aParisonActualProfile[ 68] - 3.20);
aParisonActualProfile[ 69] := aParisonWDS_SetProfile[ 69] * 0.965;
aParisonThicknessVariance[ 69] := (aParisonActualProfile[ 69] - 3.20) * (aParisonActualProfile[ 69] - 3.20);
aParisonActualProfile[ 70] := aParisonWDS_SetProfile[ 70] * 0.965;
aParisonThicknessVariance[ 70] := (aParisonActualProfile[ 70] - 3.20) * (aParisonActualProfile[ 70] - 3.20);
aParisonActualProfile[ 71] := aParisonWDS_SetProfile[ 71] * 0.965;
aParisonThicknessVariance[ 71] := (aParisonActualProfile[ 71] - 3.20) * (aParisonActualProfile[ 71] - 3.20);
aParisonActualProfile[ 72] := aParisonWDS_SetProfile[ 72] * 0.965;
aParisonThicknessVariance[ 72] := (aParisonActualProfile[ 72] - 3.20) * (aParisonActualProfile[ 72] - 3.20);
aParisonActualProfile[ 73] := aParisonWDS_SetProfile[ 73] * 0.965;
aParisonThicknessVariance[ 73] := (aParisonActualProfile[ 73] - 3.20) * (aParisonActualProfile[ 73] - 3.20);
aParisonActualProfile[ 74] := aParisonWDS_SetProfile[ 74] * 0.965;
aParisonThicknessVariance[ 74] := (aParisonActualProfile[ 74] - 3.20) * (aParisonActualProfile[ 74] - 3.20);
aParisonActualProfile[ 75] := aParisonWDS_SetProfile[ 75] * 0.965;
aParisonThicknessVariance[ 75] := (aParisonActualProfile[ 75] - 3.20) * (aParisonActualProfile[ 75] - 3.20);
aParisonActualProfile[ 76] := aParisonWDS_SetProfile[ 76] * 0.965;
aParisonThicknessVariance[ 76] := (aParisonActualProfile[ 76] - 3.20) * (aParisonActualProfile[ 76] - 3.20);
aParisonActualProfile[ 77] := aParisonWDS_SetProfile[ 77] * 0.965;
aParisonThicknessVariance[ 77] := (aParisonActualProfile[ 77] - 3.20) * (aParisonActualProfile[ 77] - 3.20);
aParisonActualProfile[ 78] := aParisonWDS_SetProfile[ 78] * 0.965;
aParisonThicknessVariance[ 78] := (aParisonActualProfile[ 78] - 3.20) * (aParisonActualProfile[ 78] - 3.20);
aParisonActualProfile[ 79] := aParisonWDS_SetProfile[ 79] * 0.965;
aParisonThicknessVariance[ 79] := (aParisonActualProfile[ 79] - 3.20) * (aParisonActualProfile[ 79] - 3.20);
aParisonActualProfile[ 80] := aParisonWDS_SetProfile[ 80] * 0.965;
aParisonThicknessVariance[ 80] := (aParisonActualProfile[ 80] - 3.20) * (aParisonActualProfile[ 80] - 3.20);
aParisonActualProfile[ 81] := aParisonWDS_SetProfile[ 81] * 0.965;
aParisonThicknessVariance[ 81] := (aParisonActualProfile[ 81] - 3.20) * (aParisonActualProfile[ 81] - 3.20);
aParisonActualProfile[ 82] := aParisonWDS_SetProfile[ 82] * 0.965;
aParisonThicknessVariance[ 82] := (aParisonActualProfile[ 82] - 3.20) * (aParisonActualProfile[ 82] - 3.20);
aParisonActualProfile[ 83] := aParisonWDS_SetProfile[ 83] * 0.965;
aParisonThicknessVariance[ 83] := (aParisonActualProfile[ 83] - 3.20) * (aParisonActualProfile[ 83] - 3.20);
aParisonActualProfile[ 84] := aParisonWDS_SetProfile[ 84] * 0.965;
aParisonThicknessVariance[ 84] := (aParisonActualProfile[ 84] - 3.20) * (aParisonActualProfile[ 84] - 3.20);
aParisonActualProfile[ 85] := aParisonWDS_SetProfile[ 85] * 0.965;
aParisonThicknessVariance[ 85] := (aParisonActualProfile[ 85] - 3.20) * (aParisonActualProfile[ 85] - 3.20);
aParisonActualProfile[ 86] := aParisonWDS_SetProfile[ 86] * 0.965;
aParisonThicknessVariance[ 86] := (aParisonActualProfile[ 86] - 3.20) * (aParisonActualProfile[ 86] - 3.20);
aParisonActualProfile[ 87] := aParisonWDS_SetProfile[ 87] * 0.965;
aParisonThicknessVariance[ 87] := (aParisonActualProfile[ 87] - 3.20) * (aParisonActualProfile[ 87] - 3.20);
aParisonActualProfile[ 88] := aParisonWDS_SetProfile[ 88] * 0.965;
aParisonThicknessVariance[ 88] := (aParisonActualProfile[ 88] - 3.20) * (aParisonActualProfile[ 88] - 3.20);
aParisonActualProfile[ 89] := aParisonWDS_SetProfile[ 89] * 0.965;
aParisonThicknessVariance[ 89] := (aParisonActualProfile[ 89] - 3.20) * (aParisonActualProfile[ 89] - 3.20);
aParisonActualProfile[ 90] := aParisonWDS_SetProfile[ 90] * 0.965;
aParisonThicknessVariance[ 90] := (aParisonActualProfile[ 90] - 3.20) * (aParisonActualProfile[ 90] - 3.20);
aParisonActualProfile[ 91] := aParisonWDS_SetProfile[ 91] * 0.965;
aParisonThicknessVariance[ 91] := (aParisonActualProfile[ 91] - 3.20) * (aParisonActualProfile[ 91] - 3.20);
aParisonActualProfile[ 92] := aParisonWDS_SetProfile[ 92] * 0.965;
aParisonThicknessVariance[ 92] := (aParisonActualProfile[ 92] - 3.20) * (aParisonActualProfile[ 92] - 3.20);
aParisonActualProfile[ 93] := aParisonWDS_SetProfile[ 93] * 0.965;
aParisonThicknessVariance[ 93] := (aParisonActualProfile[ 93] - 3.20) * (aParisonActualProfile[ 93] - 3.20);
aParisonActualProfile[ 94] := aParisonWDS_SetProfile[ 94] * 0.965;
aParisonThicknessVariance[ 94] := (aParisonActualProfile[ 94] - 3.20) * (aParisonActualProfile[ 94] - 3.20);
aParisonActualProfile[ 95] := aParisonWDS_SetProfile[ 95] * 0.965;
aParisonThicknessVariance[ 95] := (aParisonActualProfile[ 95] - 3.20) * (aParisonActualProfile[ 95] - 3.20);
aParisonActualProfile[ 96] := aParisonWDS_SetProfile[ 96] * 0.965;
aParisonThicknessVariance[ 96] := (aParisonActualProfile[ 96] - 3.20) * (aParisonActualProfile[ 96] - 3.20);
aParisonActualProfile[ 97] := aParisonWDS_SetProfile[ 97] * 0.965;
aParisonThicknessVariance[ 97] := (aParisonActualProfile[ 97] - 3.20) * (aParisonActualProfile[ 97] - 3.20);
aParisonActualProfile[ 98] := aParisonWDS_SetProfile[ 98] * 0.965;
aParisonThicknessVariance[ 98] := (aParisonActualProfile[ 98] - 3.20) * (aParisonActualProfile[ 98] - 3.20);
aParisonActualProfile[ 99] := aParisonWDS_SetProfile[ 99] * 0.965;
aParisonThicknessVariance[ 99] := (aParisonActualProfile[ 99] - 3.20) * (aParisonActualProfile[ 99] - 3.20);
aParisonActualProfile[100] := aParisonWDS_SetProfile[100] * 0.965;
aParisonThicknessVariance[100] := (aParisonActualProfile[100] - 3.20) * (aParisonActualProfile[100] - 3.20);
aParisonActualProfile[101] := aParisonWDS_SetProfile[101] * 0.965;
aParisonThicknessVariance[101] := (aParisonActualProfile[101] - 3.20) * (aParisonActualProfile[101] - 3.20);
aParisonActualProfile[102] := aParisonWDS_SetProfile[102] * 0.965;
aParisonThicknessVariance[102] := (aParisonActualProfile[102] - 3.20) * (aParisonActualProfile[102] - 3.20);
aParisonActualProfile[103] := aParisonWDS_SetProfile[103] * 0.965;
aParisonThicknessVariance[103] := (aParisonActualProfile[103] - 3.20) * (aParisonActualProfile[103] - 3.20);
aParisonActualProfile[104] := aParisonWDS_SetProfile[104] * 0.965;
aParisonThicknessVariance[104] := (aParisonActualProfile[104] - 3.20) * (aParisonActualProfile[104] - 3.20);
aParisonActualProfile[105] := aParisonWDS_SetProfile[105] * 0.965;
aParisonThicknessVariance[105] := (aParisonActualProfile[105] - 3.20) * (aParisonActualProfile[105] - 3.20);
aParisonActualProfile[106] := aParisonWDS_SetProfile[106] * 0.965;
aParisonThicknessVariance[106] := (aParisonActualProfile[106] - 3.20) * (aParisonActualProfile[106] - 3.20);
aParisonActualProfile[107] := aParisonWDS_SetProfile[107] * 0.965;
aParisonThicknessVariance[107] := (aParisonActualProfile[107] - 3.20) * (aParisonActualProfile[107] - 3.20);
aParisonActualProfile[108] := aParisonWDS_SetProfile[108] * 0.965;
aParisonThicknessVariance[108] := (aParisonActualProfile[108] - 3.20) * (aParisonActualProfile[108] - 3.20);
aParisonActualProfile[109] := aParisonWDS_SetProfile[109] * 0.965;
aParisonThicknessVariance[109] := (aParisonActualProfile[109] - 3.20) * (aParisonActualProfile[109] - 3.20);
aParisonActualProfile[110] := aParisonWDS_SetProfile[110] * 0.965;
aParisonThicknessVariance[110] := (aParisonActualProfile[110] - 3.20) * (aParisonActualProfile[110] - 3.20);
aParisonActualProfile[111] := aParisonWDS_SetProfile[111] * 0.965;
aParisonThicknessVariance[111] := (aParisonActualProfile[111] - 3.20) * (aParisonActualProfile[111] - 3.20);
aParisonActualProfile[112] := aParisonWDS_SetProfile[112] * 0.965;
aParisonThicknessVariance[112] := (aParisonActualProfile[112] - 3.20) * (aParisonActualProfile[112] - 3.20);
aParisonActualProfile[113] := aParisonWDS_SetProfile[113] * 0.965;
aParisonThicknessVariance[113] := (aParisonActualProfile[113] - 3.20) * (aParisonActualProfile[113] - 3.20);
aParisonActualProfile[114] := aParisonWDS_SetProfile[114] * 0.965;
aParisonThicknessVariance[114] := (aParisonActualProfile[114] - 3.20) * (aParisonActualProfile[114] - 3.20);
aParisonActualProfile[115] := aParisonWDS_SetProfile[115] * 0.965;
aParisonThicknessVariance[115] := (aParisonActualProfile[115] - 3.20) * (aParisonActualProfile[115] - 3.20);
aParisonActualProfile[116] := aParisonWDS_SetProfile[116] * 0.965;
aParisonThicknessVariance[116] := (aParisonActualProfile[116] - 3.20) * (aParisonActualProfile[116] - 3.20);
aParisonActualProfile[117] := aParisonWDS_SetProfile[117] * 0.965;
aParisonThicknessVariance[117] := (aParisonActualProfile[117] - 3.20) * (aParisonActualProfile[117] - 3.20);
aParisonActualProfile[118] := aParisonWDS_SetProfile[118] * 0.965;
aParisonThicknessVariance[118] := (aParisonActualProfile[118] - 3.20) * (aParisonActualProfile[118] - 3.20);
aParisonActualProfile[119] := aParisonWDS_SetProfile[119] * 0.965;
aParisonThicknessVariance[119] := (aParisonActualProfile[119] - 3.20) * (aParisonActualProfile[119] - 3.20);
aParisonActualProfile[120] := aParisonWDS_SetProfile[120] * 0.965;
aParisonThicknessVariance[120] := (aParisonActualProfile[120] - 3.20) * (aParisonActualProfile[120] - 3.20);
aParisonActualProfile[121] := aParisonWDS_SetProfile[121] * 0.965;
aParisonThicknessVariance[121] := (aParisonActualProfile[121] - 3.20) * (aParisonActualProfile[121] - 3.20);
aParisonActualProfile[122] := aParisonWDS_SetProfile[122] * 0.965;
aParisonThicknessVariance[122] := (aParisonActualProfile[122] - 3.20) * (aParisonActualProfile[122] - 3.20);
aParisonActualProfile[123] := aParisonWDS_SetProfile[123] * 0.965;
aParisonThicknessVariance[123] := (aParisonActualProfile[123] - 3.20) * (aParisonActualProfile[123] - 3.20);
aParisonActualProfile[124] := aParisonWDS_SetProfile[124] * 0.965;
aParisonThicknessVariance[124] := (aParisonActualProfile[124] - 3.20) * (aParisonActualProfile[124] - 3.20);
aParisonActualProfile[125] := aParisonWDS_SetProfile[125] * 0.965;
aParisonThicknessVariance[125] := (aParisonActualProfile[125] - 3.20) * (aParisonActualProfile[125] - 3.20);
aParisonActualProfile[126] := aParisonWDS_SetProfile[126] * 0.965;
aParisonThicknessVariance[126] := (aParisonActualProfile[126] - 3.20) * (aParisonActualProfile[126] - 3.20);
aParisonActualProfile[127] := aParisonWDS_SetProfile[127] * 0.965;
aParisonThicknessVariance[127] := (aParisonActualProfile[127] - 3.20) * (aParisonActualProfile[127] - 3.20);
aParisonActualProfile[128] := aParisonWDS_SetProfile[128] * 0.965;
aParisonThicknessVariance[128] := (aParisonActualProfile[128] - 3.20) * (aParisonActualProfile[128] - 3.20);

(* --- 5. OVERALL EQUIPMENT EFFECTIVENESS (OEE) AGGREGATE TOTALIZERS --- *)
IF (udiTotalTanksProduced + udiTotalScrapTanks) > 0 THEN
    rOEE_Quality_pct := (UDINT_TO_REAL(udiTotalTanksProduced) / UDINT_TO_REAL(udiTotalTanksProduced + udiTotalScrapTanks)) * 100.0;
ELSE
    rOEE_Quality_pct := 100.0;
END_IF;
IF rCycleTimeCurrent_s > 0.1 THEN
    rOEE_Performance_pct := (45.0 / rCycleTimeCurrent_s) * 100.0; (* Ideal cycle time = 45.0 s *)
    IF rOEE_Performance_pct > 100.0 THEN
        rOEE_Performance_pct := 100.0;
    END_IF;
ELSE
    rOEE_Performance_pct := 100.0;
END_IF;
IF (NOT bSafetyTripActive) AND (ePackMLState = 9) THEN
    rOEE_Availability_pct := 94.5; (* Standard operational availability baseline *)
ELSE
    rOEE_Availability_pct := 75.0;
END_IF;
rOEE_Overall_pct := (rOEE_Availability_pct * rOEE_Performance_pct * rOEE_Quality_pct) / 10000.0;

END_FUNCTION_BLOCK