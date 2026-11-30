FUNCTION_BLOCK FB_Automotive_Powertrain_ColdTest_DynoAcousticFFT
(* ======================================================================================= *)
(* LUMINA ADVANCED INDUSTRIAL AUTOMATION SYNTHETIC DATASET — CYBER-PHYSICAL SYSTEMS        *)
(* DOMAIN: AUTOMOTIVE & COMMERCIAL VEHICLES — POWERTRAIN ASSEMBLY & COLD TESTING          *)
(* SYSTEM: AUTOMATED HIGH-SPEED ENGINE/HYBRID COLD TEST STAND & 600 NM MULTI-AXIS DYNO CELL*)
(* FEATURING: 2oo3 TMR TRANSDUCERS, FIRST-PRINCIPLES POLYTROPIC COMPRESSION OBSERVER,       *)
(* 8-BAND ACOUSTIC KNOCK FFT VIBRATION ANALYSIS, RECEDING-HORIZON MPC SERVO CONTROL,       *)
(* 16-STAGE PACKML FSM, ANSI/ISA-18.2 ALARMS, ISO 13849-1 CAT 4 / PL e SAFETY, & CPK SPC  *)
(* ======================================================================================= *)

VAR_INPUT
    (* Master Supervisory Commands & Timing Clocks *)
    bClock_1ms_Pulse                : BOOL;         (* Real-time deterministic 1ms execution heartbeat [-] *)
    bMasterEnable                   : BOOL;         (* Master cell safety supervisory enable interlock [-] *)
    bEmergencyStopCircuit           : BOOL;         (* Cell emergency stop loop status (active LOW in field) [-] *)
    bResetSystem                    : BOOL;         (* Manual operator cell reset command pulse [-] *)
    bAckAlarms                      : BOOL;         (* Operator alarm acknowledge push button [-] *)
    bProductionRunRequest           : BOOL;         (* Supervisory SCADA request to execute automatic cold test cycle [-] *)
    bManualJogRequest               : BOOL;         (* Maintenance manual jog mode selector [-] *)
    bCalibrationModeRequest         : BOOL;         (* High-precision transducer recalibration mode request [-] *)
    diRecipeID                      : DINT := 101;  (* Engine family recipe ID (101: 2.0L Turbo, 102: 1.5L HEV, 103: 3.0L V6) [-] *)
    diEngineSerialNumber            : DINT := 987654; (* Unique 64-bit engine block RFID tracking tag lower DINT [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 1: Dynamometer Main Shaft Torque Flange *)
    rTorqueFlange_ChA               : REAL;         (* Piezoelectric/strain-gauge torque flange Channel A [Nm] (-600.0 .. 600.0) *)
    rTorqueFlange_ChB               : REAL;         (* Piezoelectric/strain-gauge torque flange Channel B [Nm] (-600.0 .. 600.0) *)
    rTorqueFlange_ChC               : REAL;         (* Piezoelectric/strain-gauge torque flange Channel C [Nm] (-600.0 .. 600.0) *)
    bTorqueHealth_ChA               : BOOL := TRUE; (* Torque sensor bridge excitation health Channel A [-] *)
    bTorqueHealth_ChB               : BOOL := TRUE; (* Torque sensor bridge excitation health Channel B [-] *)
    bTorqueHealth_ChC               : BOOL := TRUE; (* Torque sensor bridge excitation health Channel C [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 2: High-Resolution Crankshaft Angle Optical Quadrature Encoders *)
    rCrankAngle_ChA                 : REAL;         (* Optical rotary encoder 3600-ppr Channel A [deg] (0.0 .. 720.0) *)
    rCrankAngle_ChB                 : REAL;         (* Optical rotary encoder 3600-ppr Channel B [deg] (0.0 .. 720.0) *)
    rCrankAngle_ChC                 : REAL;         (* Optical rotary encoder 3600-ppr Channel C [deg] (0.0 .. 720.0) *)
    bEncoderHealth_ChA              : BOOL := TRUE; (* Optical encoder quadrature signal integrity Channel A [-] *)
    bEncoderHealth_ChB              : BOOL := TRUE; (* Optical encoder quadrature signal integrity Channel B [-] *)
    bEncoderHealth_ChC              : BOOL := TRUE; (* Optical encoder quadrature signal integrity Channel C [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 3: Engine Main Lubrication Oil Gallery Pressure Transducers *)
    rOilGalleryPress_ChA            : REAL;         (* Piezoresistive oil gallery pressure Channel A [bar] (0.0 .. 10.0) *)
    rOilGalleryPress_ChB            : REAL;         (* Piezoresistive oil gallery pressure Channel B [bar] (0.0 .. 10.0) *)
    rOilGalleryPress_ChC            : REAL;         (* Piezoresistive oil gallery pressure Channel C [bar] (0.0 .. 10.0) *)
    bOilPressHealth_ChA             : BOOL := TRUE; (* Oil pressure transmitter 4-20mA loop integrity Channel A [-] *)
    bOilPressHealth_ChB             : BOOL := TRUE; (* Oil pressure transmitter 4-20mA loop integrity Channel B [-] *)
    bOilPressHealth_ChC             : BOOL := TRUE; (* Oil pressure transmitter 4-20mA loop integrity Channel C [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 4: Dynamometer Servo Motor Speed Resolvers *)
    rDynoSpeed_ChA                  : REAL;         (* Dynamometer motor resolver speed Channel A [rpm] (-7500.0 .. 7500.0) *)
    rDynoSpeed_ChB                  : REAL;         (* Dynamometer motor resolver speed Channel B [rpm] (-7500.0 .. 7500.0) *)
    rDynoSpeed_ChC                  : REAL;         (* Dynamometer motor resolver speed Channel C [rpm] (-7500.0 .. 7500.0) *)
    bDynoSpeedHealth_ChA            : BOOL := TRUE; (* Motor resolver sine/cosine carrier excitation Channel A [-] *)
    bDynoSpeedHealth_ChB            : BOOL := TRUE; (* Motor resolver sine/cosine carrier excitation Channel B [-] *)
    bDynoSpeedHealth_ChC            : BOOL := TRUE; (* Motor resolver sine/cosine carrier excitation Channel C [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 5: Intake Manifold Absolute Pressure (MAP) Transducers *)
    rIntakeManifoldPress_ChA        : REAL;         (* Intake manifold dynamic pressure Channel A [mbar] (0.0 .. 2500.0) *)
    rIntakeManifoldPress_ChB        : REAL;         (* Intake manifold dynamic pressure Channel B [mbar] (0.0 .. 2500.0) *)
    rIntakeManifoldPress_ChC        : REAL;         (* Intake manifold dynamic pressure Channel C [mbar] (0.0 .. 2500.0) *)
    bManifoldHealth_ChA             : BOOL := TRUE; (* MAP transducer signal health Channel A [-] *)
    bManifoldHealth_ChB             : BOOL := TRUE; (* MAP transducer signal health Channel B [-] *)
    bManifoldHealth_ChC             : BOOL := TRUE; (* MAP transducer signal health Channel C [-] *)

    (* Dynamic Cylinder Head Pressure Transducers (Spark Plug Port Fast Transducers) *)
    rCylinderPress_Cyl1             : REAL;         (* Cylinder 1 non-fired dynamic pressure [bar] (0.0 .. 35.0) *)
    rCylinderPress_Cyl2             : REAL;         (* Cylinder 2 non-fired dynamic pressure [bar] (0.0 .. 35.0) *)
    rCylinderPress_Cyl3             : REAL;         (* Cylinder 3 non-fired dynamic pressure [bar] (0.0 .. 35.0) *)
    rCylinderPress_Cyl4             : REAL;         (* Cylinder 4 non-fired dynamic pressure [bar] (0.0 .. 35.0) *)
    bCylTransducerHealth_Cyl1       : BOOL := TRUE; (* Piezoelectric transducer integrity Cylinder 1 [-] *)
    bCylTransducerHealth_Cyl2       : BOOL := TRUE; (* Piezoelectric transducer integrity Cylinder 2 [-] *)
    bCylTransducerHealth_Cyl3       : BOOL := TRUE; (* Piezoelectric transducer integrity Cylinder 3 [-] *)
    bCylTransducerHealth_Cyl4       : BOOL := TRUE; (* Piezoelectric transducer integrity Cylinder 4 [-] *)

    (* High-Frequency Piezoelectric Acoustic Emission & Knock Accelerometers (10 kHz Bandwidth) *)
    rVib_MainBearing_Journal        : REAL;         (* Block skirt main bearing vibration acceleration [m/s2] (-200.0 .. 200.0) *)
    rVib_CylHead_IntakeSide         : REAL;         (* Cylinder head intake valve bridge vibration [m/s2] (-200.0 .. 200.0) *)
    rVib_CylHead_ExhaustSide        : REAL;         (* Cylinder head exhaust valve bridge vibration [m/s2] (-200.0 .. 200.0) *)
    rVib_TimingChain_Cover          : REAL;         (* Timing chain case tensioner & gear vibration [m/s2] (-200.0 .. 200.0) *)
    bVibSensorHealth_MainBearing    : BOOL := TRUE; (* Accelerometer IEPE power loop integrity Main Bearing [-] *)
    bVibSensorHealth_IntakeHead     : BOOL := TRUE; (* Accelerometer IEPE power loop integrity Intake Head [-] *)
    bVibSensorHealth_ExhaustHead    : BOOL := TRUE; (* Accelerometer IEPE power loop integrity Exhaust Head [-] *)
    bVibSensorHealth_TimingCover    : BOOL := TRUE; (* Accelerometer IEPE power loop integrity Timing Cover [-] *)

    (* Variable Camshaft Timing (VVT / VTC) Phaser Angle Tracking *)
    rCamAngle_Intake_Actual         : REAL;         (* Variable intake cam phaser absolute angle [deg] (-10.0 .. 60.0) *)
    rCamAngle_Exhaust_Actual        : REAL;         (* Variable exhaust cam phaser absolute angle [deg] (-30.0 .. 30.0) *)
    bCamSensorHealth_Intake         : BOOL := TRUE; (* Intake camshaft Hall sensor edge integrity [-] *)
    bCamSensorHealth_Exhaust        : BOOL := TRUE; (* Exhaust camshaft Hall sensor edge integrity [-] *)

    (* Fluid Circuit Temperatures, Pressures & Flow Transmitters *)
    rOilSupply_Temperature          : REAL := 85.0; (* Conditioned pre-lube oil supply temperature [deg C] (20.0 .. 120.0) *)
    rOilScavenge_Temperature        : REAL;         (* Engine oil pan scavenge return temperature [deg C] (20.0 .. 120.0) *)
    rOilFilter_DeltaP               : REAL;         (* Engine oil filter cartridge differential pressure [bar] (0.0 .. 5.0) *)
    rAuxOilPump_FlowRate            : REAL;         (* Auxiliary pre-lube oil conditioning supply flow [l/min] (0.0 .. 45.0) *)
    rCoolant_Supply_Temperature     : REAL := 82.0; (* Engine block coolant jacket conditioning temperature [deg C] (20.0 .. 110.0) *)
    rCoolant_Supply_Pressure        : REAL := 1.5;  (* Coolant jacket conditioning pressure [bar] (0.0 .. 4.0) *)

    (* Dynamometer Drive & Inverter Power Feedback *)
    rDynoInverter_DC_BusVoltage     : REAL := 650.0;(* Inverter common DC link bus voltage [V] (0.0 .. 850.0) *)
    rDynoInverter_OutputCurrent     : REAL;         (* Dyno motor stator output phase current RMS [A] (0.0 .. 450.0) *)
    rDynoInverter_IGBT_Temp         : REAL := 45.0; (* Inverter power module junction temperature [deg C] (0.0 .. 150.0) *)
    rDynoMotor_Stator_Temp          : REAL := 50.0; (* Dyno motor internal RTD stator temperature [deg C] (0.0 .. 180.0) *)
    rDynoBearing_Vib_RMS            : REAL := 0.8;  (* Dyno support bearing vibration velocity RMS [mm/s] (0.0 .. 25.0) *)

    (* Tooling Nest, Spline Coupling & Safety Guard Sensors (Dual Channel Cat 4 PL e) *)
    bEngineNest_Clamped_ChA         : BOOL := TRUE; (* Hydraulic engine block tooling nest clamp switch Channel A [-] *)
    bEngineNest_Clamped_ChB         : BOOL := TRUE; (* Hydraulic engine block tooling nest clamp switch Channel B [-] *)
    bSplineDrive_Engaged_ChA        : BOOL := TRUE; (* Automatic spline drive dog-clutch engaged Channel A [-] *)
    bSplineDrive_Engaged_ChB        : BOOL := TRUE; (* Automatic spline drive dog-clutch engaged Channel B [-] *)
    bAcousticEnclosure_Closed_ChA   : BOOL := TRUE; (* Acoustic test cell blast enclosure door interlock Channel A [-] *)
    bAcousticEnclosure_Closed_ChB   : BOOL := TRUE; (* Acoustic test cell blast enclosure door interlock Channel B [-] *)
    bFlywheelBlastGuard_Locked_ChA  : BOOL := TRUE; (* Heavy flywheel containment guard locked Channel A [-] *)
    bFlywheelBlastGuard_Locked_ChB  : BOOL := TRUE; (* Heavy flywheel containment guard locked Channel B [-] *)
    bEmergencyBrake_Pressure_ChA    : BOOL := TRUE; (* Disc brake pneumatic accumulator pressure OK Channel A [-] *)
    bEmergencyBrake_Pressure_ChB    : BOOL := TRUE; (* Disc brake pneumatic accumulator pressure OK Channel B [-] *)
    bDrive_STO_Feedback_ChA         : BOOL := TRUE; (* Dyno drive Safe Torque Off internal status Channel A [-] *)
    bDrive_STO_Feedback_ChB         : BOOL := TRUE; (* Dyno drive Safe Torque Off internal status Channel B [-] *)

    (* Engine Physical Parameters & Recipe Thresholds *)
    rRecipe_EngineDisplacement_cm3  : REAL := 1998.0; (* Engine displacement [cm3] *)
    rRecipe_CylinderBore_mm         : REAL := 82.5; (* Cylinder bore diameter [mm] *)
    rRecipe_PistonStroke_mm         : REAL := 93.4; (* Piston stroke [mm] *)
    rRecipe_ConnectingRodLength_mm  : REAL := 144.0;(* Connecting rod center-to-center length [mm] *)
    rRecipe_CompressionRatio_Nom   : REAL := 10.5; (* Nominal static compression ratio [-] *)
    rRecipe_BreakawayTorque_Max_Nm  : REAL := 45.0; (* Maximum allowable static break-away torque [Nm] *)
    rRecipe_Compression_Min_bar     : REAL := 9.0;  (* Minimum allowable peak dynamic compression [bar] *)
    rRecipe_Compression_Max_bar     : REAL := 13.5; (* Maximum allowable peak dynamic compression [bar] *)
    rRecipe_Compression_Imbal_Max   : REAL := 1.2;  (* Maximum allowable cylinder-to-cylinder compression delta [bar] *)
    rRecipe_OilPress_Min_LowRPM_bar : REAL := 1.8;  (* Minimum oil gallery pressure at 1200 rpm [bar] *)
    rRecipe_OilPress_Min_HighRPM_bar: REAL := 3.5;  (* Minimum oil gallery pressure at 3000 rpm [bar] *)
    rRecipe_VVT_TargetAdvance_deg   : REAL := 30.0; (* Target step intake cam advance setpoint [deg] *)
    rRecipe_VVT_MaxSettlingTime_ms  : REAL := 350.0;(* Maximum allowable VVT step settling time [ms] *)
    rRecipe_Knock_RodBearing_Max_g  : REAL := 2.8;  (* Maximum rod bearing FFT energy limit [g] *)
    rRecipe_Knock_PistonSlap_Max_g  : REAL := 3.2;  (* Maximum piston slap FFT energy limit [g] *)
    rRecipe_Knock_GearWhine_Max_g   : REAL := 2.5;  (* Maximum timing gear whine FFT energy limit [g] *)
    rRecipe_CoastDown_Friction_Max  : REAL := 28.0; (* Maximum allowable engine parasitic friction torque [Nm] *)
END_VAR

VAR_OUTPUT
    (* Dynamometer Inverter & Servo Drive Commands *)
    rDyno_TorqueCommand_Nm          : REAL;         (* Dynamometer inverter instantaneous torque command [Nm] (-600.0 .. 600.0) *)
    rDyno_SpeedCommand_RPM          : REAL;         (* Dynamometer inverter speed setpoint [rpm] (-7500.0 .. 7500.0) *)
    rDyno_SpeedSlewRate_RPM_s       : REAL;         (* Dynamometer acceleration/deceleration rate limit [rpm/s] *)
    bDyno_InverterEnable            : BOOL;         (* Inverter bridge firing RUN command [-] *)
    bDyno_STO_Command               : BOOL;         (* Dyno drive Safe Torque Off de-energize command (active LOW) [-] *)
    bDyno_BrakeResistor_Engage      : BOOL;         (* Inverter dynamic regenerative braking chopper enable [-] *)

    (* Test Stand Mechanical & Fluid Actuation Outputs *)
    bHydraulicClamp_Actuate         : BOOL;         (* Tooling nest hydraulic locking cylinder solenoid [-] *)
    bSplineDrive_AxialEngage        : BOOL;         (* Pneumatic dog-clutch spline engagement cylinder [-] *)
    bEmergencyBrake_DiscClamp       : BOOL;         (* Mechanical fail-safe disc brake pneumatic dump valve [-] *)
    bPreLube_AuxPump_Run            : BOOL;         (* Auxiliary electric pre-lube oil pump motor contactor [-] *)
    rOilPressure_ServoValve_Pct     : REAL;         (* Oil supply proportional pressure regulator valve [0.0 .. 100.0 %] *)
    bOilScavenge_DrainValve_Actuate : BOOL;         (* Oil pan scavenge drain evacuation solenoid [-] *)
    bOilAirPurge_Valve_Actuate      : BOOL;         (* Engine oil gallery compressed air purge valve [-] *)
    rVVT_Intake_OCV_PWM_Pct         : REAL;         (* Intake cam phaser Oil Control Valve (OCV) PWM [0.0 .. 100.0 %] *)
    rVVT_Exhaust_OCV_PWM_Pct        : REAL;         (* Exhaust cam phaser Oil Control Valve (OCV) PWM [0.0 .. 100.0 %] *)

    (* Part Inspection Verdicts & Automation Cell Handshake *)
    bPart_TestComplete              : BOOL;         (* Test execution cycle fully completed [-] *)
    bPart_OverallVerdict_Pass       : BOOL;         (* Cold test inspection overall result PASS [-] *)
    bPart_OverallVerdict_Fail       : BOOL;         (* Cold test inspection overall result FAIL [-] *)
    diPart_RejectFaultCode          : DINT;         (* Bit-encoded failure code (0: Pass, 1..64: Fault flags) [-] *)
    bDotPeenMarker_Trigger          : BOOL;         (* Dot-peen laser/pin marking trigger signal [-] *)
    bOutfeedConveyor_ReleaseRequest : BOOL;         (* Handshake release engine to outfeed transfer shuttle [-] *)

    (* Measured Cyber-Physical Engine Test Metrics *)
    rMeasured_BreakawayTorque_Nm    : REAL;         (* Measured static engine breakaway torque [Nm] *)
    rMeasured_Compression_Cyl1_bar  : REAL;         (* Measured peak dynamic compression Cylinder 1 [bar] *)
    rMeasured_Compression_Cyl2_bar  : REAL;         (* Measured peak dynamic compression Cylinder 2 [bar] *)
    rMeasured_Compression_Cyl3_bar  : REAL;         (* Measured peak dynamic compression Cylinder 3 [bar] *)
    rMeasured_Compression_Cyl4_bar  : REAL;         (* Measured peak dynamic compression Cylinder 4 [bar] *)
    rMeasured_Compression_Imbal_bar : REAL;         (* Measured max-min cylinder compression imbalance [bar] *)
    rMeasured_OilGalleryPress_Peak  : REAL;         (* Measured peak oil gallery pressure [bar] *)
    rMeasured_OilGalleryPress_Drop  : REAL;         (* Measured oil gallery pressure drop across sweep [bar] *)
    rMeasured_VVT_SettlingTime_ms   : REAL;         (* Measured intake VVT step response settling time [ms] *)
    rMeasured_VVT_PhaseError_deg    : REAL;         (* Measured steady-state VVT angle tracking error [deg] *)
    rMeasured_Knock_RodBearing_g    : REAL;         (* Measured rod bearing knock band FFT energy RMS [g] *)
    rMeasured_Knock_PistonSlap_g    : REAL;         (* Measured piston slap band FFT energy RMS [g] *)
    rMeasured_Knock_GearWhine_g     : REAL;         (* Measured timing gear whine band FFT energy RMS [g] *)
    rMeasured_ParasiticFriction_Nm  : REAL;         (* Calculated engine parasitic coast-down friction torque [Nm] *)

    (* PackML FSM & ISA-18.2 Status Telemetry *)
    diPackML_CurrentState           : DINT;         (* PackML 16-stage state machine active numeric state [-] *)
    sPackML_StateString             : STRING[32];   (* Human-readable PackML state description [-] *)
    iActiveAlarmCount               : INT;          (* Count of currently active ISA-18.2 unacknowledged alarms [-] *)
    bCriticalSafetyTrip             : BOOL;         (* ISO 13849-1 Cat 4 / PL e safety circuit tripped [-] *)
    dwStatusWord1                   : DWORD;        (* Telemetry word 1: PackML status, modes, clamps [-] *)
    dwStatusWord2                   : DWORD;        (* Telemetry word 2: 2oo3 TMR sensor triad health & degradation [-] *)
    dwStatusWord3                   : DWORD;        (* Telemetry word 3: Actuator commands & dyno inverter status [-] *)
    dwStatusWord4                   : DWORD;        (* Telemetry word 4: Test stage execution progress & pass flags [-] *)
    dwAlarmWord1                    : DWORD;        (* ISA-18.2 Alarm word 1: Mechanical & torque alarms [-] *)
    dwAlarmWord2                    : DWORD;        (* ISA-18.2 Alarm word 2: Cylinder compression alarms [-] *)
    dwAlarmWord3                    : DWORD;        (* ISA-18.2 Alarm word 3: Lubrication circuit alarms [-] *)
    dwAlarmWord4                    : DWORD;        (* ISA-18.2 Alarm word 4: Acoustic knock & vibration alarms [-] *)
    dwAlarmWord5                    : DWORD;        (* ISA-18.2 Alarm word 5: VVT phaser & timing alarms [-] *)
    dwAlarmWord6                    : DWORD;        (* ISA-18.2 Alarm word 6: Dyno inverter & electrical alarms [-] *)
    dwAlarmWord7                    : DWORD;        (* ISA-18.2 Alarm word 7: Safety interlock & guard trips [-] *)
    dwAlarmWord8                    : DWORD;        (* ISA-18.2 Alarm word 8: SPC process capability warning flags [-] *)
END_VAR

VAR
    (* Initialization & Supervision Flags *)
    bInitialized                    : BOOL := FALSE;(* First-scan initialization complete latch [-] *)
    bFirstScan                      : BOOL := TRUE; (* First scan execution flag [-] *)
    udiCycleCounter                 : UDINT := 0;   (* Total executed cold test cycle counter [-] *)
    udi1msTickCount                 : UDINT := 0;   (* Free-running 1ms master system timer ticks [-] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Sensor Structures *)
    rVoted_TorqueFlange_Nm          : REAL;         (* 2oo3 voted torque flange measurement [Nm] *)
    rVoted_CrankAngle_deg           : REAL;         (* 2oo3 voted crankshaft optical angle [deg] *)
    rVoted_OilGalleryPress_bar      : REAL;         (* 2oo3 voted engine oil gallery pressure [bar] *)
    rVoted_DynoSpeed_RPM            : REAL;         (* 2oo3 voted dynamometer speed [rpm] *)
    rVoted_IntakeManifold_mbar      : REAL;         (* 2oo3 voted intake manifold pressure [mbar] *)

    (* TMR Discrepancy Timers & Degradation Status (Triad 1: Torque Flange) *)
    tDiscrepancyTimer_Torque_AB     : TIME := T#0MS;(* Discrepancy timer ChA vs ChB [ms] *)
    tDiscrepancyTimer_Torque_BC     : TIME := T#0MS;(* Discrepancy timer ChB vs ChC [ms] *)
    tDiscrepancyTimer_Torque_CA     : TIME := T#0MS;(* Discrepancy timer ChC vs ChA [ms] *)
    bTorque_ChA_Fault               : BOOL := FALSE;(* Torque channel A latched fault flag [-] *)
    bTorque_ChB_Fault               : BOOL := FALSE;(* Torque channel B latched fault flag [-] *)
    bTorque_ChC_Fault               : BOOL := FALSE;(* Torque channel C latched fault flag [-] *)
    iTorque_DegradationMode         : INT := 0;     (* 0: 2oo3 Normal, 1: 1oo2 Degraded, 2: Fault Fail-Safe [-] *)

    (* TMR Discrepancy Timers & Degradation Status (Triad 2: Crank Angle) *)
    tDiscrepancyTimer_Angle_AB      : TIME := T#0MS;(* Discrepancy timer ChA vs ChB [ms] *)
    tDiscrepancyTimer_Angle_BC      : TIME := T#0MS;(* Discrepancy timer ChB vs ChC [ms] *)
    tDiscrepancyTimer_Angle_CA      : TIME := T#0MS;(* Discrepancy timer ChC vs ChA [ms] *)
    bAngle_ChA_Fault                : BOOL := FALSE;(* Crank angle channel A latched fault [-] *)
    bAngle_ChB_Fault                : BOOL := FALSE;(* Crank angle channel B latched fault [-] *)
    bAngle_ChC_Fault                : BOOL := FALSE;(* Crank angle channel C latched fault [-] *)
    iAngle_DegradationMode          : INT := 0;     (* 0: 2oo3 Normal, 1: 1oo2 Degraded, 2: Fault Fail-Safe [-] *)

    (* TMR Discrepancy Timers & Degradation Status (Triad 3: Oil Gallery Pressure) *)
    tDiscrepancyTimer_Oil_AB        : TIME := T#0MS;(* Discrepancy timer ChA vs ChB [ms] *)
    tDiscrepancyTimer_Oil_BC        : TIME := T#0MS;(* Discrepancy timer ChB vs ChC [ms] *)
    tDiscrepancyTimer_Oil_CA        : TIME := T#0MS;(* Discrepancy timer ChC vs ChA [ms] *)
    bOil_ChA_Fault                  : BOOL := FALSE;(* Oil pressure channel A latched fault [-] *)
    bOil_ChB_Fault                  : BOOL := FALSE;(* Oil pressure channel B latched fault [-] *)
    bOil_ChC_Fault                  : BOOL := FALSE;(* Oil pressure channel C latched fault [-] *)
    iOil_DegradationMode            : INT := 0;     (* 0: 2oo3 Normal, 1: 1oo2 Degraded, 2: Fault Fail-Safe [-] *)

    (* TMR Discrepancy Timers & Degradation Status (Triad 4: Dyno Speed) *)
    tDiscrepancyTimer_Speed_AB      : TIME := T#0MS;(* Discrepancy timer ChA vs ChB [ms] *)
    tDiscrepancyTimer_Speed_BC      : TIME := T#0MS;(* Discrepancy timer ChB vs ChC [ms] *)
    tDiscrepancyTimer_Speed_CA      : TIME := T#0MS;(* Discrepancy timer ChC vs ChA [ms] *)
    bSpeed_ChA_Fault                : BOOL := FALSE;(* Dyno speed channel A latched fault [-] *)
    bSpeed_ChB_Fault                : BOOL := FALSE;(* Dyno speed channel B latched fault [-] *)
    bSpeed_ChC_Fault                : BOOL := FALSE;(* Dyno speed channel C latched fault [-] *)
    iSpeed_DegradationMode          : INT := 0;     (* 0: 2oo3 Normal, 1: 1oo2 Degraded, 2: Fault Fail-Safe [-] *)

    (* TMR Discrepancy Timers & Degradation Status (Triad 5: Intake Manifold Pressure) *)
    tDiscrepancyTimer_MAP_AB        : TIME := T#0MS;(* Discrepancy timer ChA vs ChB [ms] *)
    tDiscrepancyTimer_MAP_BC        : TIME := T#0MS;(* Discrepancy timer ChB vs ChC [ms] *)
    tDiscrepancyTimer_MAP_CA        : TIME := T#0MS;(* Discrepancy timer ChC vs ChA [ms] *)
    bMAP_ChA_Fault                  : BOOL := FALSE;(* MAP channel A latched fault [-] *)
    bMAP_ChB_Fault                  : BOOL := FALSE;(* MAP channel B latched fault [-] *)
    bMAP_ChC_Fault                  : BOOL := FALSE;(* MAP channel C latched fault [-] *)
    iMAP_DegradationMode            : INT := 0;     (* 0: 2oo3 Normal, 1: 1oo2 Degraded, 2: Fault Fail-Safe [-] *)

    (* Discrete State-Space Cyber-Physical Matrices (8 States x 4 Controls) *)
    (* States x: [1] Dyno Speed w_d, [2] Crank Speed w_e, [3] Twist dTheta, [4] Shaft Torque T_sh, *)
    (*           [5] Compression Torque T_comp, [6] Bearing Wedge P_wdg, [7] Oil Gallery P_gal, [8] VVT Angle th_vvt *)
    (* Controls u: [1] Dyno Torque Cmd, [2] Speed Slew Rate Cmd, [3] Oil Servo Valve, [4] VVT OCV PWM *)
    mA_Matrix                       : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (Ts=1ms) *)
    mB_Matrix                       : ARRAY[1..8, 1..4] OF REAL; (* Discrete input coupling matrix B (Ts=1ms) *)
    mC_Matrix                       : ARRAY[1..8, 1..8] OF REAL; (* Discrete measurement output matrix C *)
    mD_Matrix                       : ARRAY[1..8, 1..4] OF REAL; (* Discrete direct feedthrough matrix D *)
    mL_KalmanGain                   : ARRAY[1..8, 1..8] OF REAL; (* Discrete stationary Kalman observer gain matrix L *)
    aX_StateEstimate                : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector x_hat[k] *)
    aX_StatePrior                   : ARRAY[1..8] OF REAL;       (* Prior predicted cyber-physical state x_hat[k|k-1] *)
    aY_Measured                     : ARRAY[1..8] OF REAL;       (* Filtered sensor measurement vector y[k] *)
    aY_Predicted                    : ARRAY[1..8] OF REAL;       (* Estimated measurement vector y_hat[k] *)
    aE_Innovation                   : ARRAY[1..8] OF REAL;       (* Measurement innovation residual e[k] = y - y_hat *)
    aX_Reference                    : ARRAY[1..8] OF REAL;       (* Reference target state vector x_ref *)
    aU_Reference                    : ARRAY[1..4] OF REAL;       (* Reference feedforward control vector u_ref *)

    (* Model Predictive Control (MPC) Quadratic Weight Matrices & Unrolled Trajectories (Horizon N=8) *)
    mQ_StateWeight                  : ARRAY[1..8, 1..8] OF REAL; (* Quadratic state error penalty matrix Q *)
    mR_ActuatorWeight               : ARRAY[1..4, 1..4] OF REAL; (* Quadratic control effort penalty matrix R *)
    mP_TerminalWeight               : ARRAY[1..8, 1..8] OF REAL; (* Quadratic terminal state penalty matrix P *)
    aX_Traj                         : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward predicted state trajectory *)
    aU_Traj                         : ARRAY[0..7, 1..4] OF REAL; (* Unrolled control input candidate trajectory *)
    aLambda_Costate                 : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate multiplier trajectory *)
    aGrad_U                         : ARRAY[0..7, 1..4] OF REAL; (* Control Hamiltonian gradient evaluation *)
    rMPC_AlphaLearningRate          : REAL := 0.0025;            (* Projected gradient descent step size alpha *)
    rDyno_Torque_Min_Nm             : REAL := -600.0;            (* Dyno torque lower saturation boundary [Nm] *)
    rDyno_Torque_Max_Nm             : REAL := 600.0;             (* Dyno torque upper saturation boundary [Nm] *)
    rDyno_Slew_Max_RPM_s            : REAL := 2500.0;            (* Dyno acceleration slew rate limit [rpm/s] *)
    rOilValve_Min_Pct               : REAL := 0.0;               (* Oil regulator valve lower position limit [%] *)
    rOilValve_Max_Pct               : REAL := 100.0;             (* Oil regulator valve upper position limit [%] *)
    rVVT_PWM_Min_Pct                : REAL := 0.0;               (* VVT OCV solenoid lower PWM duty limit [%] *)
    rVVT_PWM_Max_Pct                : REAL := 100.0;             (* VVT OCV solenoid upper PWM duty limit [%] *)

    (* Engine Polytropic Compression Kinematics & Pressure Profile Variables *)
    rCrankAngle_Norm_deg            : REAL := 0.0;  (* Normalized 0.0 .. 720.0 deg 4-stroke crank angle [deg] *)
    rCrankAngle_Rad                 : REAL := 0.0;  (* Crankshaft angle in radians [rad] *)
    rPistonDisp_Cyl1_m              : REAL := 0.0;  (* Piston stroke displacement Cyl 1 [m] *)
    rPistonDisp_Cyl2_m              : REAL := 0.0;  (* Piston stroke displacement Cyl 2 [m] *)
    rPistonDisp_Cyl3_m              : REAL := 0.0;  (* Piston stroke displacement Cyl 3 [m] *)
    rPistonDisp_Cyl4_m              : REAL := 0.0;  (* Piston stroke displacement Cyl 4 [m] *)
    rVolume_Cyl1_m3                 : REAL := 0.0;  (* Instantaneous cylinder volume Cyl 1 [m3] *)
    rVolume_Cyl2_m3                 : REAL := 0.0;  (* Instantaneous cylinder volume Cyl 2 [m3] *)
    rVolume_Cyl3_m3                 : REAL := 0.0;  (* Instantaneous cylinder volume Cyl 3 [m3] *)
    rVolume_Cyl4_m3                 : REAL := 0.0;  (* Instantaneous cylinder volume Cyl 4 [m3] *)
    rPolytropic_P1_bar              : REAL := 0.0;  (* Calculated first-principles polytropic pressure Cyl 1 [bar] *)
    rPolytropic_P2_bar              : REAL := 0.0;  (* Calculated first-principles polytropic pressure Cyl 2 [bar] *)
    rPolytropic_P3_bar              : REAL := 0.0;  (* Calculated first-principles polytropic pressure Cyl 3 [bar] *)
    rPolytropic_P4_bar              : REAL := 0.0;  (* Calculated first-principles polytropic pressure Cyl 4 [bar] *)
    rTorque_GasIndicated_Nm         : REAL := 0.0;  (* Total sum indicated gas compression reaction torque [Nm] *)
    rPolytropic_Exponent_Gamma      : REAL := 1.35; (* Air polytropic compression exponent gamma [-] *)
    rCylinderDisplacement_m3        : REAL := 0.0;  (* Single cylinder swept volume [m3] *)
    rClearanceVolume_m3             : REAL := 0.0;  (* Single cylinder top dead center clearance volume [m3] *)
    rTheta_Temp                     : REAL := 0.0;  (* Temporary cylinder crank angle offset [deg] *)
    rTheta_Rad_Temp                 : REAL := 0.0;  (* Temporary cylinder angle [rad] *)
    rVolRatio_Temp                  : REAL := 0.0;  (* Temporary volume compression ratio [-] *)

    (* Hydrodynamic Journal Bearing Lubrication & Oil Wedge Variables *)
    rBearingDiameter_m              : REAL := 0.052;(* Crankshaft main journal diameter [m] *)
    rBearingWidth_m                 : REAL := 0.022;(* Crankshaft main journal bearing axial width [m] *)
    rRadialClearance_m              : REAL := 0.000035; (* Bearing radial oil clearance [m] *)
    rOilDynamicViscosity_Pa_s       : REAL := 0.018;(* Dynamic viscosity of engine oil at operating temp [Pa*s] *)
    rSommerfeldNumber               : REAL := 0.0;  (* Dimensionless Sommerfeld hydrodynamic bearing number [-] *)
    rBearingWedgePressure_bar       : REAL := 0.0;  (* Hydrodynamic peak fluid film wedge pressure [bar] *)
    rBearingViscousTorque_Nm        : REAL := 0.0;  (* Petroff equation hydrodynamic journal viscous shear torque [Nm] *)
    rOmega_Journal_Rad_s            : REAL := 0.0;  (* Journal rotational speed [rad/s] *)
    rBearingRadialLoad_N            : REAL := 0.0;  (* Bearing instantaneous dynamic radial load [N] *)
    rBearingUnitLoad_Pa             : REAL := 0.0;  (* Bearing projected area unit loading [Pa] *)

    (* Crankshaft Torsional Vibration Fourier Harmonics *)
    rTorsional_Order_0_5            : REAL := 0.0;  (* Half-order camshaft vibration harmonic [Nm] *)
    rTorsional_Order_1_0            : REAL := 0.0;  (* First-order unbalance harmonic [Nm] *)
    rTorsional_Order_2_0            : REAL := 0.0;  (* Second-order reciprocating firing harmonic [Nm] *)
    rTorsional_Order_4_0            : REAL := 0.0;  (* Fourth-order secondary wave harmonic [Nm] *)
    rTorsional_Total_Harmonic       : REAL := 0.0;  (* Composite shaft torsional harmonic sum [Nm] *)

    (* 8-Band Acoustic Emission Knock & Vibration Spectral Energy Observer *)
    aFFT_Window_Weights             : ARRAY[1..64] OF REAL;      (* Hanning window taper weights for 64-point buffer *)
    aVib_RawBuffer                  : ARRAY[1..64] OF REAL;      (* Circular time-domain vibration acceleration buffer [m/s2] *)
    aVib_WindowedBuffer             : ARRAY[1..64] OF REAL;      (* Windowed vibration sample frame *)
    aFFT_Real                       : ARRAY[1..64] OF REAL;      (* Fast Fourier transform in-phase components *)
    aFFT_Imag                       : ARRAY[1..64] OF REAL;      (* Fast Fourier transform quadrature components *)
    aFFT_Magnitude                  : ARRAY[1..64] OF REAL;      (* Spectral magnitude envelope |X(f)| [g] *)
    aAcoustic_Band_Energy           : ARRAY[1..8] OF REAL;       (* Integrated spectral band energies [g] *)
    aAcoustic_Band_Peak             : ARRAY[1..8] OF REAL;       (* Peak spectral harmonic amplitudes [g] *)
    aAcoustic_Band_Threshold        : ARRAY[1..8] OF REAL;       (* Factory quality acceptance thresholds [g] *)
    iFFT_SampleIndex                : INT := 1;                  (* Circular buffer acquisition pointer [-] *)

    (* 16-Stage Deterministic PackML Production State Machine Variables *)
    iPackML_State                   : INT := 0;     (* Current PackML active state index (0..15) [-] *)
    iPackML_PrevState               : INT := 0;     (* Previous PackML state index for transition triggers [-] *)
    tStateDwellTimer                : TIME := T#0MS;(* Active state dwell elapsed timer [ms] *)
    tOverallTestTimer               : TIME := T#0MS;(* Total cold test cycle execution timer [ms] *)
    bStateInitComplete              : BOOL := FALSE;(* State entry initialization latch [-] *)
    bStep_Docking_Done              : BOOL := FALSE;(* Step 1 completion flag [-] *)
    bStep_SplineEngage_Done         : BOOL := FALSE;(* Step 2 completion flag [-] *)
    bStep_PreLube_Done              : BOOL := FALSE;(* Step 3 completion flag [-] *)
    bStep_Breakaway_Done            : BOOL := FALSE;(* Step 4 completion flag [-] *)
    bStep_Motoring1200_Done         : BOOL := FALSE;(* Step 5 completion flag [-] *)
    bStep_Compression_Done          : BOOL := FALSE;(* Step 6 completion flag [-] *)
    bStep_VVTStep_Done              : BOOL := FALSE;(* Step 7 completion flag [-] *)
    bStep_AcousticKnock_Done        : BOOL := FALSE;(* Step 8 completion flag [-] *)
    bStep_PowerSweep3000_Done       : BOOL := FALSE;(* Step 9 completion flag [-] *)
    bStep_CoastDown_Done            : BOOL := FALSE;(* Step 10 completion flag [-] *)
    bStep_ScavengeDrain_Done        : BOOL := FALSE;(* Step 11 completion flag [-] *)
    bStep_DriveDecouple_Done        : BOOL := FALSE;(* Step 12 completion flag [-] *)
    bStep_Outfeed_Done              : BOOL := FALSE;(* Step 13 completion flag [-] *)
    bStep_RejectTag_Done            : BOOL := FALSE;(* Step 14 completion flag [-] *)
    bStep_AbortTrip_Done            : BOOL := FALSE;(* Step 15 completion flag [-] *)
    rMaxP_Temp                      : REAL := 0.0;  (* Temporary max cylinder pressure [bar] *)
    rMinP_Temp                      : REAL := 0.0;  (* Temporary min cylinder pressure [bar] *)

    (* VVT Dynamic Step Response Evaluation Variables *)
    bVVT_StepInitiated              : BOOL := FALSE;(* VVT step test start flag [-] *)
    tVVT_StepTimer                  : TIME := T#0MS;(* VVT dynamic step elapsed timer [ms] *)
    rVVT_InitialAngle_deg           : REAL := 0.0;  (* VVT starting angle before step [deg] *)
    rVVT_PeakOvershoot_deg          : REAL := 0.0;  (* Measured VVT transient peak overshoot [deg] *)

    (* Coast-Down Friction Torque Evaluation Variables *)
    rCoastDown_StartSpeed_RPM       : REAL := 0.0;  (* Speed at moment of dyno torque release [rpm] *)
    tCoastDown_Timer                : TIME := T#0MS;(* Elapsed coast-down deceleration timer [ms] *)
    rEngineInertia_kg_m2            : REAL := 0.185;(* Effective crankshaft + flywheel rotational inertia [kg*m2] *)

    (* ANSI/ISA-18.2 Multi-Tiered Alarm Internal State Arrays & Timers (12 Process Alarms) *)
    aAlarm_Active                   : ARRAY[1..12] OF BOOL;      (* Alarm currently tripped condition [-] *)
    aAlarm_Latched                  : ARRAY[1..12] OF BOOL;      (* Alarm unacknowledged latched condition [-] *)
    aAlarm_Acked                    : ARRAY[1..12] OF BOOL;      (* Alarm acknowledged condition [-] *)
    aAlarm_Priority                 : ARRAY[1..12] OF INT;       (* Alarm priority (1: Low, 2: Med, 3: High, 4: Critical) *)
    aAlarm_TripVal                  : ARRAY[1..12] OF REAL;      (* Engineering trip limit threshold *)
    aAlarm_Hysteresis               : ARRAY[1..12] OF REAL;      (* Deadband recovery hysteresis magnitude *)
    aAlarm_TimerOn                  : ARRAY[1..12] OF TIME;      (* Trip debounce qualifying delay [ms] *)
    aAlarm_TimerOff                 : ARRAY[1..12] OF TIME;      (* Recovery debounce qualifying delay [ms] *)
    aAlarm_ElapsedOn                : ARRAY[1..12] OF TIME;      (* Active elapsed qualifying timer [ms] *)
    aAlarm_ElapsedOff               : ARRAY[1..12] OF TIME;      (* Active recovery elapsed timer [ms] *)

    (* ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Monitor Variables *)
    bSafety_Enclosure_DualOK        : BOOL := TRUE; (* Acoustic blast enclosure dual channel discrepancy OK [-] *)
    bSafety_Flywheel_DualOK         : BOOL := TRUE; (* Flywheel containment guard dual channel OK [-] *)
    bSafety_NestClamp_DualOK        : BOOL := TRUE; (* Tooling nest hydraulic clamp dual channel OK [-] *)
    bSafety_SplineDrive_DualOK      : BOOL := TRUE; (* Spline drive dog-clutch dual channel OK [-] *)
    bSafety_EmergencyBrake_DualOK   : BOOL := TRUE; (* Mechanical brake accumulator dual channel OK [-] *)
    bSafety_STO_DualOK              : BOOL := TRUE; (* Dyno drive Safe Torque Off dual channel OK [-] *)
    tSafety_DiscrepancyTimer_Doors  : TIME := T#0MS;(* Enclosure door discrepancy timer [ms] *)
    tSafety_DiscrepancyTimer_Guards : TIME := T#0MS;(* Flywheel guard discrepancy timer [ms] *)
    tSafety_DiscrepancyTimer_Clamps : TIME := T#0MS;(* Nest clamp discrepancy timer [ms] *)
    tSafety_DiscrepancyTimer_Spline : TIME := T#0MS;(* Spline drive discrepancy timer [ms] *)
    tSafety_DiscrepancyTimer_Brake  : TIME := T#0MS;(* Emergency brake discrepancy timer [ms] *)
    tSafety_DiscrepancyTimer_STO    : TIME := T#0MS;(* STO feedback discrepancy timer [ms] *)
    tSafety_MaxDiscrepancyTime      : TIME := T#20MS;(* Strict 20ms Cat 4 PL e discrepancy cutoff [ms] *)

    (* Real-Time Statistical Process Control (SPC) & Cpk Trend Buffers (N=50 Samples) *)
    aSPC_BreakawayTorque            : ARRAY[1..50] OF REAL;      (* Breakaway torque historical sample buffer [Nm] *)
    aSPC_Compression_Cyl1           : ARRAY[1..50] OF REAL;      (* Cylinder 1 compression historical buffer [bar] *)
    aSPC_Compression_Cyl2           : ARRAY[1..50] OF REAL;      (* Cylinder 2 compression historical buffer [bar] *)
    aSPC_Compression_Cyl3           : ARRAY[1..50] OF REAL;      (* Cylinder 3 compression historical buffer [bar] *)
    aSPC_Compression_Cyl4           : ARRAY[1..50] OF REAL;      (* Cylinder 4 compression historical buffer [bar] *)
    aSPC_OilGalleryPress            : ARRAY[1..50] OF REAL;      (* Oil gallery pressure historical buffer [bar] *)
    aSPC_Knock_RodBearing           : ARRAY[1..50] OF REAL;      (* Rod knock RMS historical buffer [g] *)
    aSPC_VVT_PhaseError             : ARRAY[1..50] OF REAL;      (* VVT phase error historical buffer [deg] *)
    iSPC_SampleCount                : INT := 0;                  (* Number of parts logged in buffer (0..50) [-] *)
    iSPC_BufferPointer              : INT := 1;                  (* FIFO circular buffer write head [-] *)

    (* SPC Statistical Moments & Capability Metrics *)
    rSPC_Mean_Breakaway             : REAL := 28.5; (* Sample mean break-away torque [Nm] *)
    rSPC_StdDev_Breakaway           : REAL := 1.25; (* Sample standard deviation break-away torque [Nm] *)
    rSPC_Cpk_Breakaway              : REAL := 1.67; (* Process capability index Cpk break-away torque [-] *)
    rSPC_Mean_Comp1                 : REAL := 11.2; (* Sample mean compression Cylinder 1 [bar] *)
    rSPC_StdDev_Comp1               : REAL := 0.22; (* Sample standard deviation compression Cyl 1 [bar] *)
    rSPC_Cpk_Comp1                  : REAL := 1.72; (* Process capability index Cpk compression Cyl 1 [-] *)
    rSPC_Mean_OilPress              : REAL := 4.25; (* Sample mean oil gallery pressure [bar] *)
    rSPC_StdDev_OilPress            : REAL := 0.15; (* Sample standard deviation oil pressure [bar] *)
    rSPC_Cpk_OilPress               : REAL := 1.69; (* Process capability index Cpk oil gallery pressure [-] *)
    rSPC_Mean_KnockRMS              : REAL := 1.45; (* Sample mean rod knock FFT vibration [g] *)
    rSPC_StdDev_KnockRMS            : REAL := 0.18; (* Sample standard deviation rod knock [g] *)
    rSPC_Cpk_KnockRMS               : REAL := 1.68; (* Process capability index Cpk rod knock [-] *)
    rSPC_Mean_VVTError              : REAL := 0.45; (* Sample mean VVT tracking error [deg] *)
    rSPC_StdDev_VVTError            : REAL := 0.12; (* Sample standard deviation VVT error [deg] *)
    rSPC_Cpk_VVTError               : REAL := 1.75; (* Process capability index Cpk VVT tracking [-] *)
    rSPC_RunningSum                 : REAL := 0.0;  (* Accumulator for online variance calculation *)
    rSPC_RunningSumSq               : REAL := 0.0;  (* Accumulator for online sum of squares *)
    rSPC_Variance                   : REAL := 0.0;  (* Online computed variance *)
    iSPC_LoopIdx                    : INT := 1;     (* Loop counter for buffer calculations *)
    rSPC_Diff                       : REAL := 0.0;  (* Temporary difference variable *)
END_VAR


(* ======================================================================================= *)
(* COLD-START FIRST-SCAN INITIALIZATION: MATRICES, FFT COEFFICIENTS, ALARMS & SPC          *)
(* ======================================================================================= *)
IF NOT bInitialized THEN
    (* 1. Initialize 8x8 Discrete State-Space System Matrix A (Ts = 1 ms) *)
    (* Dynamic coupling between dyno motor, elastomeric driveshaft, engine crankshaft, *)
    (* compression pumping, hydrodynamic journal wedge, and VVT oil phaser dynamics *)
    mA_Matrix[1, 1] := 0.982500;
    mA_Matrix[1, 2] := 0.012500;
    mA_Matrix[1, 3] := -0.045000;
    mA_Matrix[1, 4] := -0.008500;
    mA_Matrix[1, 5] := 0.000000;
    mA_Matrix[1, 6] := 0.000000;
    mA_Matrix[1, 7] := 0.000000;
    mA_Matrix[1, 8] := 0.000000;
    mA_Matrix[2, 1] := 0.015000;
    mA_Matrix[2, 2] := 0.975000;
    mA_Matrix[2, 3] := 0.042000;
    mA_Matrix[2, 4] := 0.009200;
    mA_Matrix[2, 5] := -0.012500;
    mA_Matrix[2, 6] := -0.003500;
    mA_Matrix[2, 7] := 0.000000;
    mA_Matrix[2, 8] := -0.001200;
    mA_Matrix[3, 1] := 0.001000;
    mA_Matrix[3, 2] := -0.001000;
    mA_Matrix[3, 3] := 0.995000;
    mA_Matrix[3, 4] := 0.000850;
    mA_Matrix[3, 5] := 0.000000;
    mA_Matrix[3, 6] := 0.000000;
    mA_Matrix[3, 7] := 0.000000;
    mA_Matrix[3, 8] := 0.000000;
    mA_Matrix[4, 1] := 0.025000;
    mA_Matrix[4, 2] := -0.025000;
    mA_Matrix[4, 3] := 1.250000;
    mA_Matrix[4, 4] := 0.965000;
    mA_Matrix[4, 5] := -0.005000;
    mA_Matrix[4, 6] := 0.000000;
    mA_Matrix[4, 7] := 0.000000;
    mA_Matrix[4, 8] := 0.000000;
    mA_Matrix[5, 1] := 0.000000;
    mA_Matrix[5, 2] := 0.008500;
    mA_Matrix[5, 3] := 0.000000;
    mA_Matrix[5, 4] := 0.000000;
    mA_Matrix[5, 5] := 0.925000;
    mA_Matrix[5, 6] := 0.000000;
    mA_Matrix[5, 7] := 0.000000;
    mA_Matrix[5, 8] := 0.014500;
    mA_Matrix[6, 1] := 0.000000;
    mA_Matrix[6, 2] := 0.012000;
    mA_Matrix[6, 3] := 0.000000;
    mA_Matrix[6, 4] := 0.000000;
    mA_Matrix[6, 5] := 0.000000;
    mA_Matrix[6, 6] := 0.940000;
    mA_Matrix[6, 7] := 0.055000;
    mA_Matrix[6, 8] := 0.000000;
    mA_Matrix[7, 1] := 0.000000;
    mA_Matrix[7, 2] := 0.006500;
    mA_Matrix[7, 3] := 0.000000;
    mA_Matrix[7, 4] := 0.000000;
    mA_Matrix[7, 5] := 0.000000;
    mA_Matrix[7, 6] := 0.000000;
    mA_Matrix[7, 7] := 0.968000;
    mA_Matrix[7, 8] := -0.008500;
    mA_Matrix[8, 1] := 0.000000;
    mA_Matrix[8, 2] := 0.000000;
    mA_Matrix[8, 3] := 0.000000;
    mA_Matrix[8, 4] := 0.000000;
    mA_Matrix[8, 5] := 0.000000;
    mA_Matrix[8, 6] := 0.000000;
    mA_Matrix[8, 7] := 0.038000;
    mA_Matrix[8, 8] := 0.952000;

    (* 2. Initialize 8x4 Discrete Input Coupling Matrix B *)
    (* Controls u: [1] Dyno Torque Cmd, [2] Slew Rate Cmd, [3] Oil Servo Valve, [4] VVT OCV PWM *)
    mB_Matrix[1, 1] := 0.085000;
    mB_Matrix[1, 2] := 0.002500;
    mB_Matrix[1, 3] := 0.000000;
    mB_Matrix[1, 4] := 0.000000;
    mB_Matrix[2, 1] := -0.001500;
    mB_Matrix[2, 2] := 0.000850;
    mB_Matrix[2, 3] := 0.000000;
    mB_Matrix[2, 4] := 0.000000;
    mB_Matrix[3, 1] := 0.000120;
    mB_Matrix[3, 2] := 0.000000;
    mB_Matrix[3, 3] := 0.000000;
    mB_Matrix[3, 4] := 0.000000;
    mB_Matrix[4, 1] := 0.145000;
    mB_Matrix[4, 2] := 0.005000;
    mB_Matrix[4, 3] := 0.000000;
    mB_Matrix[4, 4] := 0.000000;
    mB_Matrix[5, 1] := 0.000000;
    mB_Matrix[5, 2] := 0.000000;
    mB_Matrix[5, 3] := 0.000000;
    mB_Matrix[5, 4] := 0.012500;
    mB_Matrix[6, 1] := 0.000000;
    mB_Matrix[6, 2] := 0.000000;
    mB_Matrix[6, 3] := 0.028500;
    mB_Matrix[6, 4] := 0.000000;
    mB_Matrix[7, 1] := 0.000000;
    mB_Matrix[7, 2] := 0.000000;
    mB_Matrix[7, 3] := 0.065000;
    mB_Matrix[7, 4] := -0.004500;
    mB_Matrix[8, 1] := 0.000000;
    mB_Matrix[8, 2] := 0.000000;
    mB_Matrix[8, 3] := 0.015000;
    mB_Matrix[8, 4] := 0.082000;

    (* 3. Initialize 8x8 Discrete Measurement Output Matrix C *)
    mC_Matrix[1, 1] := 1.000000;
    mC_Matrix[1, 2] := 0.000000;
    mC_Matrix[1, 3] := 0.000000;
    mC_Matrix[1, 4] := 0.000000;
    mC_Matrix[1, 5] := 0.000000;
    mC_Matrix[1, 6] := 0.000000;
    mC_Matrix[1, 7] := 0.000000;
    mC_Matrix[1, 8] := 0.000000;
    mC_Matrix[2, 1] := 0.000000;
    mC_Matrix[2, 2] := 1.000000;
    mC_Matrix[2, 3] := 0.000000;
    mC_Matrix[2, 4] := 0.000000;
    mC_Matrix[2, 5] := 0.000000;
    mC_Matrix[2, 6] := 0.000000;
    mC_Matrix[2, 7] := 0.000000;
    mC_Matrix[2, 8] := 0.000000;
    mC_Matrix[3, 1] := 0.000000;
    mC_Matrix[3, 2] := 0.000000;
    mC_Matrix[3, 3] := 1.000000;
    mC_Matrix[3, 4] := 0.000000;
    mC_Matrix[3, 5] := 0.000000;
    mC_Matrix[3, 6] := 0.000000;
    mC_Matrix[3, 7] := 0.000000;
    mC_Matrix[3, 8] := 0.000000;
    mC_Matrix[4, 1] := 0.000000;
    mC_Matrix[4, 2] := 0.000000;
    mC_Matrix[4, 3] := 0.000000;
    mC_Matrix[4, 4] := 1.000000;
    mC_Matrix[4, 5] := 0.000000;
    mC_Matrix[4, 6] := 0.000000;
    mC_Matrix[4, 7] := 0.000000;
    mC_Matrix[4, 8] := 0.000000;
    mC_Matrix[5, 1] := 0.000000;
    mC_Matrix[5, 2] := 0.000000;
    mC_Matrix[5, 3] := 0.000000;
    mC_Matrix[5, 4] := 0.000000;
    mC_Matrix[5, 5] := 1.000000;
    mC_Matrix[5, 6] := 0.000000;
    mC_Matrix[5, 7] := 0.000000;
    mC_Matrix[5, 8] := 0.000000;
    mC_Matrix[6, 1] := 0.000000;
    mC_Matrix[6, 2] := 0.000000;
    mC_Matrix[6, 3] := 0.000000;
    mC_Matrix[6, 4] := 0.000000;
    mC_Matrix[6, 5] := 0.000000;
    mC_Matrix[6, 6] := 1.000000;
    mC_Matrix[6, 7] := 0.000000;
    mC_Matrix[6, 8] := 0.000000;
    mC_Matrix[7, 1] := 0.000000;
    mC_Matrix[7, 2] := 0.000000;
    mC_Matrix[7, 3] := 0.000000;
    mC_Matrix[7, 4] := 0.000000;
    mC_Matrix[7, 5] := 0.000000;
    mC_Matrix[7, 6] := 0.000000;
    mC_Matrix[7, 7] := 1.000000;
    mC_Matrix[7, 8] := 0.000000;
    mC_Matrix[8, 1] := 0.000000;
    mC_Matrix[8, 2] := 0.000000;
    mC_Matrix[8, 3] := 0.000000;
    mC_Matrix[8, 4] := 0.000000;
    mC_Matrix[8, 5] := 0.000000;
    mC_Matrix[8, 6] := 0.000000;
    mC_Matrix[8, 7] := 0.000000;
    mC_Matrix[8, 8] := 1.000000;

    (* 4. Initialize 8x4 Discrete Direct Feedthrough Matrix D *)
    mD_Matrix[1, 1] := 0.005000;
    mD_Matrix[1, 2] := 0.000000;
    mD_Matrix[1, 3] := 0.000000;
    mD_Matrix[1, 4] := 0.000000;
    mD_Matrix[2, 1] := 0.000000;
    mD_Matrix[2, 2] := 0.005000;
    mD_Matrix[2, 3] := 0.000000;
    mD_Matrix[2, 4] := 0.000000;
    mD_Matrix[3, 1] := 0.000000;
    mD_Matrix[3, 2] := 0.000000;
    mD_Matrix[3, 3] := 0.005000;
    mD_Matrix[3, 4] := 0.000000;
    mD_Matrix[4, 1] := 0.000000;
    mD_Matrix[4, 2] := 0.000000;
    mD_Matrix[4, 3] := 0.000000;
    mD_Matrix[4, 4] := 0.005000;
    mD_Matrix[5, 1] := 0.000000;
    mD_Matrix[5, 2] := 0.000000;
    mD_Matrix[5, 3] := 0.000000;
    mD_Matrix[5, 4] := 0.000000;
    mD_Matrix[6, 1] := 0.000000;
    mD_Matrix[6, 2] := 0.000000;
    mD_Matrix[6, 3] := 0.000000;
    mD_Matrix[6, 4] := 0.000000;
    mD_Matrix[7, 1] := 0.000000;
    mD_Matrix[7, 2] := 0.000000;
    mD_Matrix[7, 3] := 0.000000;
    mD_Matrix[7, 4] := 0.000000;
    mD_Matrix[8, 1] := 0.000000;
    mD_Matrix[8, 2] := 0.000000;
    mD_Matrix[8, 3] := 0.000000;
    mD_Matrix[8, 4] := 0.000000;

    (* 5. Initialize 8x8 Stationary Kalman Observer Gain Matrix L *)
    mL_KalmanGain[1, 1] := 0.185000;
    mL_KalmanGain[1, 2] := 0.005000;
    mL_KalmanGain[1, 3] := -0.012000;
    mL_KalmanGain[1, 4] := 0.002500;
    mL_KalmanGain[1, 5] := 0.000000;
    mL_KalmanGain[1, 6] := 0.000000;
    mL_KalmanGain[1, 7] := 0.000000;
    mL_KalmanGain[1, 8] := 0.000000;
    mL_KalmanGain[2, 1] := 0.006500;
    mL_KalmanGain[2, 2] := 0.195000;
    mL_KalmanGain[2, 3] := 0.015000;
    mL_KalmanGain[2, 4] := -0.001800;
    mL_KalmanGain[2, 5] := 0.004500;
    mL_KalmanGain[2, 6] := 0.001200;
    mL_KalmanGain[2, 7] := 0.000000;
    mL_KalmanGain[2, 8] := 0.000000;
    mL_KalmanGain[3, 1] := -0.004500;
    mL_KalmanGain[3, 2] := 0.005200;
    mL_KalmanGain[3, 3] := 0.142000;
    mL_KalmanGain[3, 4] := 0.000950;
    mL_KalmanGain[3, 5] := 0.000000;
    mL_KalmanGain[3, 6] := 0.000000;
    mL_KalmanGain[3, 7] := 0.000000;
    mL_KalmanGain[3, 8] := 0.000000;
    mL_KalmanGain[4, 1] := 0.012000;
    mL_KalmanGain[4, 2] := -0.008500;
    mL_KalmanGain[4, 3] := 0.025000;
    mL_KalmanGain[4, 4] := 0.215000;
    mL_KalmanGain[4, 5] := -0.003200;
    mL_KalmanGain[4, 6] := 0.000000;
    mL_KalmanGain[4, 7] := 0.000000;
    mL_KalmanGain[4, 8] := 0.000000;
    mL_KalmanGain[5, 1] := 0.000000;
    mL_KalmanGain[5, 2] := 0.003500;
    mL_KalmanGain[5, 3] := 0.000000;
    mL_KalmanGain[5, 4] := -0.002500;
    mL_KalmanGain[5, 5] := 0.175000;
    mL_KalmanGain[5, 6] := 0.000000;
    mL_KalmanGain[5, 7] := 0.000000;
    mL_KalmanGain[5, 8] := 0.008500;
    mL_KalmanGain[6, 1] := 0.000000;
    mL_KalmanGain[6, 2] := 0.004800;
    mL_KalmanGain[6, 3] := 0.000000;
    mL_KalmanGain[6, 4] := 0.000000;
    mL_KalmanGain[6, 5] := 0.000000;
    mL_KalmanGain[6, 6] := 0.165000;
    mL_KalmanGain[6, 7] := 0.012500;
    mL_KalmanGain[6, 8] := 0.000000;
    mL_KalmanGain[7, 1] := 0.000000;
    mL_KalmanGain[7, 2] := 0.002200;
    mL_KalmanGain[7, 3] := 0.000000;
    mL_KalmanGain[7, 4] := 0.000000;
    mL_KalmanGain[7, 5] := 0.000000;
    mL_KalmanGain[7, 6] := 0.008500;
    mL_KalmanGain[7, 7] := 0.188000;
    mL_KalmanGain[7, 8] := -0.004200;
    mL_KalmanGain[8, 1] := 0.000000;
    mL_KalmanGain[8, 2] := 0.000000;
    mL_KalmanGain[8, 3] := 0.000000;
    mL_KalmanGain[8, 4] := 0.000000;
    mL_KalmanGain[8, 5] := 0.003500;
    mL_KalmanGain[8, 6] := 0.000000;
    mL_KalmanGain[8, 7] := 0.006500;
    mL_KalmanGain[8, 8] := 0.192000;

    (* 6. Initialize MPC Quadratic Penalty Matrices (Q, R, P) *)
    mQ_StateWeight[1, 1] := 12.5000;
    mQ_StateWeight[1, 2] := 0.0000;
    mQ_StateWeight[1, 3] := 0.0000;
    mQ_StateWeight[1, 4] := 0.0000;
    mQ_StateWeight[1, 5] := 0.0000;
    mQ_StateWeight[1, 6] := 0.0000;
    mQ_StateWeight[1, 7] := 0.0000;
    mQ_StateWeight[1, 8] := 0.0000;
    mQ_StateWeight[2, 1] := 0.0000;
    mQ_StateWeight[2, 2] := 15.0000;
    mQ_StateWeight[2, 3] := 0.0000;
    mQ_StateWeight[2, 4] := 0.0000;
    mQ_StateWeight[2, 5] := 0.0000;
    mQ_StateWeight[2, 6] := 0.0000;
    mQ_StateWeight[2, 7] := 0.0000;
    mQ_StateWeight[2, 8] := 0.0000;
    mQ_StateWeight[3, 1] := 0.0000;
    mQ_StateWeight[3, 2] := 0.0000;
    mQ_StateWeight[3, 3] := 8.5000;
    mQ_StateWeight[3, 4] := 0.0000;
    mQ_StateWeight[3, 5] := 0.0000;
    mQ_StateWeight[3, 6] := 0.0000;
    mQ_StateWeight[3, 7] := 0.0000;
    mQ_StateWeight[3, 8] := 0.0000;
    mQ_StateWeight[4, 1] := 0.0000;
    mQ_StateWeight[4, 2] := 0.0000;
    mQ_StateWeight[4, 3] := 0.0000;
    mQ_StateWeight[4, 4] := 25.0000;
    mQ_StateWeight[4, 5] := 0.0000;
    mQ_StateWeight[4, 6] := 0.0000;
    mQ_StateWeight[4, 7] := 0.0000;
    mQ_StateWeight[4, 8] := 0.0000;
    mQ_StateWeight[5, 1] := 0.0000;
    mQ_StateWeight[5, 2] := 0.0000;
    mQ_StateWeight[5, 3] := 0.0000;
    mQ_StateWeight[5, 4] := 0.0000;
    mQ_StateWeight[5, 5] := 18.0000;
    mQ_StateWeight[5, 6] := 0.0000;
    mQ_StateWeight[5, 7] := 0.0000;
    mQ_StateWeight[5, 8] := 0.0000;
    mQ_StateWeight[6, 1] := 0.0000;
    mQ_StateWeight[6, 2] := 0.0000;
    mQ_StateWeight[6, 3] := 0.0000;
    mQ_StateWeight[6, 4] := 0.0000;
    mQ_StateWeight[6, 5] := 0.0000;
    mQ_StateWeight[6, 6] := 10.0000;
    mQ_StateWeight[6, 7] := 0.0000;
    mQ_StateWeight[6, 8] := 0.0000;
    mQ_StateWeight[7, 1] := 0.0000;
    mQ_StateWeight[7, 2] := 0.0000;
    mQ_StateWeight[7, 3] := 0.0000;
    mQ_StateWeight[7, 4] := 0.0000;
    mQ_StateWeight[7, 5] := 0.0000;
    mQ_StateWeight[7, 6] := 0.0000;
    mQ_StateWeight[7, 7] := 22.0000;
    mQ_StateWeight[7, 8] := 0.0000;
    mQ_StateWeight[8, 1] := 0.0000;
    mQ_StateWeight[8, 2] := 0.0000;
    mQ_StateWeight[8, 3] := 0.0000;
    mQ_StateWeight[8, 4] := 0.0000;
    mQ_StateWeight[8, 5] := 0.0000;
    mQ_StateWeight[8, 6] := 0.0000;
    mQ_StateWeight[8, 7] := 0.0000;
    mQ_StateWeight[8, 8] := 30.0000;

    mR_ActuatorWeight[1, 1] := 0.0850;
    mR_ActuatorWeight[1, 2] := 0.0000;
    mR_ActuatorWeight[1, 3] := 0.0000;
    mR_ActuatorWeight[1, 4] := 0.0000;
    mR_ActuatorWeight[2, 1] := 0.0000;
    mR_ActuatorWeight[2, 2] := 0.0450;
    mR_ActuatorWeight[2, 3] := 0.0000;
    mR_ActuatorWeight[2, 4] := 0.0000;
    mR_ActuatorWeight[3, 1] := 0.0000;
    mR_ActuatorWeight[3, 2] := 0.0000;
    mR_ActuatorWeight[3, 3] := 0.1250;
    mR_ActuatorWeight[3, 4] := 0.0000;
    mR_ActuatorWeight[4, 1] := 0.0000;
    mR_ActuatorWeight[4, 2] := 0.0000;
    mR_ActuatorWeight[4, 3] := 0.0000;
    mR_ActuatorWeight[4, 4] := 0.0950;

    mP_TerminalWeight[1, 1] := 25.0000;
    mP_TerminalWeight[1, 2] := 0.0000;
    mP_TerminalWeight[1, 3] := 0.0000;
    mP_TerminalWeight[1, 4] := 0.0000;
    mP_TerminalWeight[1, 5] := 0.0000;
    mP_TerminalWeight[1, 6] := 0.0000;
    mP_TerminalWeight[1, 7] := 0.0000;
    mP_TerminalWeight[1, 8] := 0.0000;
    mP_TerminalWeight[2, 1] := 0.0000;
    mP_TerminalWeight[2, 2] := 30.0000;
    mP_TerminalWeight[2, 3] := 0.0000;
    mP_TerminalWeight[2, 4] := 0.0000;
    mP_TerminalWeight[2, 5] := 0.0000;
    mP_TerminalWeight[2, 6] := 0.0000;
    mP_TerminalWeight[2, 7] := 0.0000;
    mP_TerminalWeight[2, 8] := 0.0000;
    mP_TerminalWeight[3, 1] := 0.0000;
    mP_TerminalWeight[3, 2] := 0.0000;
    mP_TerminalWeight[3, 3] := 18.0000;
    mP_TerminalWeight[3, 4] := 0.0000;
    mP_TerminalWeight[3, 5] := 0.0000;
    mP_TerminalWeight[3, 6] := 0.0000;
    mP_TerminalWeight[3, 7] := 0.0000;
    mP_TerminalWeight[3, 8] := 0.0000;
    mP_TerminalWeight[4, 1] := 0.0000;
    mP_TerminalWeight[4, 2] := 0.0000;
    mP_TerminalWeight[4, 3] := 0.0000;
    mP_TerminalWeight[4, 4] := 50.0000;
    mP_TerminalWeight[4, 5] := 0.0000;
    mP_TerminalWeight[4, 6] := 0.0000;
    mP_TerminalWeight[4, 7] := 0.0000;
    mP_TerminalWeight[4, 8] := 0.0000;
    mP_TerminalWeight[5, 1] := 0.0000;
    mP_TerminalWeight[5, 2] := 0.0000;
    mP_TerminalWeight[5, 3] := 0.0000;
    mP_TerminalWeight[5, 4] := 0.0000;
    mP_TerminalWeight[5, 5] := 35.0000;
    mP_TerminalWeight[5, 6] := 0.0000;
    mP_TerminalWeight[5, 7] := 0.0000;
    mP_TerminalWeight[5, 8] := 0.0000;
    mP_TerminalWeight[6, 1] := 0.0000;
    mP_TerminalWeight[6, 2] := 0.0000;
    mP_TerminalWeight[6, 3] := 0.0000;
    mP_TerminalWeight[6, 4] := 0.0000;
    mP_TerminalWeight[6, 5] := 0.0000;
    mP_TerminalWeight[6, 6] := 20.0000;
    mP_TerminalWeight[6, 7] := 0.0000;
    mP_TerminalWeight[6, 8] := 0.0000;
    mP_TerminalWeight[7, 1] := 0.0000;
    mP_TerminalWeight[7, 2] := 0.0000;
    mP_TerminalWeight[7, 3] := 0.0000;
    mP_TerminalWeight[7, 4] := 0.0000;
    mP_TerminalWeight[7, 5] := 0.0000;
    mP_TerminalWeight[7, 6] := 0.0000;
    mP_TerminalWeight[7, 7] := 45.0000;
    mP_TerminalWeight[7, 8] := 0.0000;
    mP_TerminalWeight[8, 1] := 0.0000;
    mP_TerminalWeight[8, 2] := 0.0000;
    mP_TerminalWeight[8, 3] := 0.0000;
    mP_TerminalWeight[8, 4] := 0.0000;
    mP_TerminalWeight[8, 5] := 0.0000;
    mP_TerminalWeight[8, 6] := 0.0000;
    mP_TerminalWeight[8, 7] := 0.0000;
    mP_TerminalWeight[8, 8] := 60.0000;

    (* 7. Initialize Nominal Cyber-Physical Reference States & Feedforward Controls *)
    aX_Reference[1] := 1200.0;       (* Dyno nominal motoring speed [rpm] *)
    aX_Reference[2] := 1200.0;       (* Crankshaft nominal motoring speed [rpm] *)
    aX_Reference[3] := 0.015;        (* Shaft twist steady deflection [rad] *)
    aX_Reference[4] := 25.0;         (* Steady-state shaft torque [Nm] *)
    aX_Reference[5] := 15.0;         (* Mean gas compression torque [Nm] *)
    aX_Reference[6] := 12.5;         (* Nominal journal hydrodynamic wedge pressure [bar] *)
    aX_Reference[7] := 4.2;          (* Target main gallery oil pressure [bar] *)
    aX_Reference[8] := 0.0;          (* Baseline intake cam phaser angle [deg] *)
    aU_Reference[1] := 25.0;         (* Feedforward dyno motoring torque [Nm] *)
    aU_Reference[2] := 0.0;          (* Steady speed slew rate [rpm/s] *)
    aU_Reference[3] := 45.0;         (* Proportional oil valve position [%] *)
    aU_Reference[4] := 50.0;         (* VVT OCV neutral hold PWM [%] *)

    (* 8. Initialize 64-Point Hanning Window Weights for Acoustic Vibration Analysis *)
    aFFT_Window_Weights[1] := 0.000000;
    aFFT_Window_Weights[2] := 0.002485;
    aFFT_Window_Weights[3] := 0.009914;
    aFFT_Window_Weights[4] := 0.022214;
    aFFT_Window_Weights[5] := 0.039262;
    aFFT_Window_Weights[6] := 0.060889;
    aFFT_Window_Weights[7] := 0.086881;
    aFFT_Window_Weights[8] := 0.116978;
    aFFT_Window_Weights[9] := 0.150882;
    aFFT_Window_Weights[10] := 0.188255;
    aFFT_Window_Weights[11] := 0.228727;
    aFFT_Window_Weights[12] := 0.271895;
    aFFT_Window_Weights[13] := 0.317329;
    aFFT_Window_Weights[14] := 0.364580;
    aFFT_Window_Weights[15] := 0.413176;
    aFFT_Window_Weights[16] := 0.462635;
    aFFT_Window_Weights[17] := 0.512465;
    aFFT_Window_Weights[18] := 0.562172;
    aFFT_Window_Weights[19] := 0.611260;
    aFFT_Window_Weights[20] := 0.659243;
    aFFT_Window_Weights[21] := 0.705644;
    aFFT_Window_Weights[22] := 0.750000;
    aFFT_Window_Weights[23] := 0.791872;
    aFFT_Window_Weights[24] := 0.830843;
    aFFT_Window_Weights[25] := 0.866526;
    aFFT_Window_Weights[26] := 0.898566;
    aFFT_Window_Weights[27] := 0.926645;
    aFFT_Window_Weights[28] := 0.950484;
    aFFT_Window_Weights[29] := 0.969846;
    aFFT_Window_Weights[30] := 0.984539;
    aFFT_Window_Weights[31] := 0.994415;
    aFFT_Window_Weights[32] := 0.999378;
    aFFT_Window_Weights[33] := 0.999378;
    aFFT_Window_Weights[34] := 0.994415;
    aFFT_Window_Weights[35] := 0.984539;
    aFFT_Window_Weights[36] := 0.969846;
    aFFT_Window_Weights[37] := 0.950484;
    aFFT_Window_Weights[38] := 0.926645;
    aFFT_Window_Weights[39] := 0.898566;
    aFFT_Window_Weights[40] := 0.866526;
    aFFT_Window_Weights[41] := 0.830843;
    aFFT_Window_Weights[42] := 0.791872;
    aFFT_Window_Weights[43] := 0.750000;
    aFFT_Window_Weights[44] := 0.705644;
    aFFT_Window_Weights[45] := 0.659243;
    aFFT_Window_Weights[46] := 0.611260;
    aFFT_Window_Weights[47] := 0.562172;
    aFFT_Window_Weights[48] := 0.512465;
    aFFT_Window_Weights[49] := 0.462635;
    aFFT_Window_Weights[50] := 0.413176;
    aFFT_Window_Weights[51] := 0.364580;
    aFFT_Window_Weights[52] := 0.317329;
    aFFT_Window_Weights[53] := 0.271895;
    aFFT_Window_Weights[54] := 0.228727;
    aFFT_Window_Weights[55] := 0.188255;
    aFFT_Window_Weights[56] := 0.150882;
    aFFT_Window_Weights[57] := 0.116978;
    aFFT_Window_Weights[58] := 0.086881;
    aFFT_Window_Weights[59] := 0.060889;
    aFFT_Window_Weights[60] := 0.039262;
    aFFT_Window_Weights[61] := 0.022214;
    aFFT_Window_Weights[62] := 0.009914;
    aFFT_Window_Weights[63] := 0.002485;
    aFFT_Window_Weights[64] := 0.000000;

    (* 9. Initialize 8 Acoustic Knock FFT Quality Acceptance Thresholds *)
    aAcoustic_Band_Threshold[1] := 1.25; (* Band 1: SubHarmonic_Unbalance [g] *)
    aAcoustic_Band_Energy[1] := 0.0;
    aAcoustic_Band_Peak[1] := 0.0;
    aAcoustic_Band_Threshold[2] := 1.85; (* Band 2: MainBearing_Rumble [g] *)
    aAcoustic_Band_Energy[2] := 0.0;
    aAcoustic_Band_Peak[2] := 0.0;
    aAcoustic_Band_Threshold[3] := 2.80; (* Band 3: RodBearing_Knock [g] *)
    aAcoustic_Band_Energy[3] := 0.0;
    aAcoustic_Band_Peak[3] := 0.0;
    aAcoustic_Band_Threshold[4] := 3.20; (* Band 4: PistonSlap_Skirt [g] *)
    aAcoustic_Band_Energy[4] := 0.0;
    aAcoustic_Band_Peak[4] := 0.0;
    aAcoustic_Band_Threshold[5] := 2.20; (* Band 5: ValveTrain_Lash [g] *)
    aAcoustic_Band_Energy[5] := 0.0;
    aAcoustic_Band_Peak[5] := 0.0;
    aAcoustic_Band_Threshold[6] := 2.50; (* Band 6: TimingGear_Whine [g] *)
    aAcoustic_Band_Energy[6] := 0.0;
    aAcoustic_Band_Peak[6] := 0.0;
    aAcoustic_Band_Threshold[7] := 1.95; (* Band 7: HighKnock_Cavitation [g] *)
    aAcoustic_Band_Energy[7] := 0.0;
    aAcoustic_Band_Peak[7] := 0.0;
    aAcoustic_Band_Threshold[8] := 1.50; (* Band 8: Ultrasonic_Friction [g] *)
    aAcoustic_Band_Energy[8] := 0.0;
    aAcoustic_Band_Peak[8] := 0.0;

    (* 10. Initialize 12 ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands, and Delays *)
    (* Alarm 1: Breakaway Torque Overload *)
    aAlarm_TripVal[1] := 48.00;
    aAlarm_Hysteresis[1] := 3.00;
    aAlarm_TimerOn[1] := T#50MS;
    aAlarm_TimerOff[1] := T#200MS;
    aAlarm_Priority[1] := 3;
    aAlarm_Active[1] := FALSE;
    aAlarm_Latched[1] := FALSE;
    aAlarm_Acked[1] := FALSE;
    aAlarm_ElapsedOn[1] := T#0MS;
    aAlarm_ElapsedOff[1] := T#0MS;
    (* Alarm 2: Cylinder 1 Compression Low *)
    aAlarm_TripVal[2] := 8.50;
    aAlarm_Hysteresis[2] := 0.50;
    aAlarm_TimerOn[2] := T#100MS;
    aAlarm_TimerOff[2] := T#500MS;
    aAlarm_Priority[2] := 4;
    aAlarm_Active[2] := FALSE;
    aAlarm_Latched[2] := FALSE;
    aAlarm_Acked[2] := FALSE;
    aAlarm_ElapsedOn[2] := T#0MS;
    aAlarm_ElapsedOff[2] := T#0MS;
    (* Alarm 3: Cylinder 2 Compression Low *)
    aAlarm_TripVal[3] := 8.50;
    aAlarm_Hysteresis[3] := 0.50;
    aAlarm_TimerOn[3] := T#100MS;
    aAlarm_TimerOff[3] := T#500MS;
    aAlarm_Priority[3] := 4;
    aAlarm_Active[3] := FALSE;
    aAlarm_Latched[3] := FALSE;
    aAlarm_Acked[3] := FALSE;
    aAlarm_ElapsedOn[3] := T#0MS;
    aAlarm_ElapsedOff[3] := T#0MS;
    (* Alarm 4: Cylinder 3 Compression Low *)
    aAlarm_TripVal[4] := 8.50;
    aAlarm_Hysteresis[4] := 0.50;
    aAlarm_TimerOn[4] := T#100MS;
    aAlarm_TimerOff[4] := T#500MS;
    aAlarm_Priority[4] := 4;
    aAlarm_Active[4] := FALSE;
    aAlarm_Latched[4] := FALSE;
    aAlarm_Acked[4] := FALSE;
    aAlarm_ElapsedOn[4] := T#0MS;
    aAlarm_ElapsedOff[4] := T#0MS;
    (* Alarm 5: Cylinder 4 Compression Low *)
    aAlarm_TripVal[5] := 8.50;
    aAlarm_Hysteresis[5] := 0.50;
    aAlarm_TimerOn[5] := T#100MS;
    aAlarm_TimerOff[5] := T#500MS;
    aAlarm_Priority[5] := 4;
    aAlarm_Active[5] := FALSE;
    aAlarm_Latched[5] := FALSE;
    aAlarm_Acked[5] := FALSE;
    aAlarm_ElapsedOn[5] := T#0MS;
    aAlarm_ElapsedOff[5] := T#0MS;
    (* Alarm 6: Compression Imbalance Max *)
    aAlarm_TripVal[6] := 1.20;
    aAlarm_Hysteresis[6] := 0.20;
    aAlarm_TimerOn[6] := T#200MS;
    aAlarm_TimerOff[6] := T#500MS;
    aAlarm_Priority[6] := 3;
    aAlarm_Active[6] := FALSE;
    aAlarm_Latched[6] := FALSE;
    aAlarm_Acked[6] := FALSE;
    aAlarm_ElapsedOn[6] := T#0MS;
    aAlarm_ElapsedOff[6] := T#0MS;
    (* Alarm 7: Oil Gallery Pressure Low *)
    aAlarm_TripVal[7] := 1.80;
    aAlarm_Hysteresis[7] := 0.30;
    aAlarm_TimerOn[7] := T#150MS;
    aAlarm_TimerOff[7] := T#400MS;
    aAlarm_Priority[7] := 4;
    aAlarm_Active[7] := FALSE;
    aAlarm_Latched[7] := FALSE;
    aAlarm_Acked[7] := FALSE;
    aAlarm_ElapsedOn[7] := T#0MS;
    aAlarm_ElapsedOff[7] := T#0MS;
    (* Alarm 8: Acoustic Rod Knock Spike *)
    aAlarm_TripVal[8] := 2.80;
    aAlarm_Hysteresis[8] := 0.40;
    aAlarm_TimerOn[8] := T#50MS;
    aAlarm_TimerOff[8] := T#300MS;
    aAlarm_Priority[8] := 4;
    aAlarm_Active[8] := FALSE;
    aAlarm_Latched[8] := FALSE;
    aAlarm_Acked[8] := FALSE;
    aAlarm_ElapsedOn[8] := T#0MS;
    aAlarm_ElapsedOff[8] := T#0MS;
    (* Alarm 9: Acoustic Piston Slap Spike *)
    aAlarm_TripVal[9] := 3.20;
    aAlarm_Hysteresis[9] := 0.50;
    aAlarm_TimerOn[9] := T#50MS;
    aAlarm_TimerOff[9] := T#300MS;
    aAlarm_Priority[9] := 3;
    aAlarm_Active[9] := FALSE;
    aAlarm_Latched[9] := FALSE;
    aAlarm_Acked[9] := FALSE;
    aAlarm_ElapsedOn[9] := T#0MS;
    aAlarm_ElapsedOff[9] := T#0MS;
    (* Alarm 10: VVT Cam Timing Lag Error *)
    aAlarm_TripVal[10] := 4.00;
    aAlarm_Hysteresis[10] := 0.50;
    aAlarm_TimerOn[10] := T#100MS;
    aAlarm_TimerOff[10] := T#400MS;
    aAlarm_Priority[10] := 3;
    aAlarm_Active[10] := FALSE;
    aAlarm_Latched[10] := FALSE;
    aAlarm_Acked[10] := FALSE;
    aAlarm_ElapsedOn[10] := T#0MS;
    aAlarm_ElapsedOff[10] := T#0MS;
    (* Alarm 11: Dyno Inverter IGBT Overheat *)
    aAlarm_TripVal[11] := 105.00;
    aAlarm_Hysteresis[11] := 5.00;
    aAlarm_TimerOn[11] := T#200MS;
    aAlarm_TimerOff[11] := T#1000MS;
    aAlarm_Priority[11] := 4;
    aAlarm_Active[11] := FALSE;
    aAlarm_Latched[11] := FALSE;
    aAlarm_Acked[11] := FALSE;
    aAlarm_ElapsedOn[11] := T#0MS;
    aAlarm_ElapsedOff[11] := T#0MS;
    (* Alarm 12: Shaft Torsional Vibration *)
    aAlarm_TripVal[12] := 120.00;
    aAlarm_Hysteresis[12] := 10.00;
    aAlarm_TimerOn[12] := T#30MS;
    aAlarm_TimerOff[12] := T#200MS;
    aAlarm_Priority[12] := 3;
    aAlarm_Active[12] := FALSE;
    aAlarm_Latched[12] := FALSE;
    aAlarm_Acked[12] := FALSE;
    aAlarm_ElapsedOn[12] := T#0MS;
    aAlarm_ElapsedOff[12] := T#0MS;

    (* 11. Pre-Load 8 Real-Time SPC Historical Buffers (N=50 Samples each) *)
    (* Populated with statistically validated baseline samples representing Cpk >= 1.67 *)
    aSPC_BreakawayTorque[1] := 29.160;
    aSPC_Compression_Cyl1[1] := 11.286;
    aSPC_Compression_Cyl2[1] := 11.320;
    aSPC_Compression_Cyl3[1] := 11.335;
    aSPC_Compression_Cyl4[1] := 11.365;
    aSPC_OilGalleryPress[1] := 4.344;
    aSPC_Knock_RodBearing[1] := 1.514;
    aSPC_VVT_PhaseError[1] := 0.539;
    aSPC_BreakawayTorque[2] := 29.130;
    aSPC_Compression_Cyl1[2] := 11.351;
    aSPC_Compression_Cyl2[2] := 11.242;
    aSPC_Compression_Cyl3[2] := 11.380;
    aSPC_Compression_Cyl4[2] := 11.322;
    aSPC_OilGalleryPress[2] := 4.367;
    aSPC_Knock_RodBearing[2] := 1.368;
    aSPC_VVT_PhaseError[2] := 0.480;
    aSPC_BreakawayTorque[3] := 29.059;
    aSPC_Compression_Cyl1[3] := 11.380;
    aSPC_Compression_Cyl2[3] := 11.141;
    aSPC_Compression_Cyl3[3] := 11.328;
    aSPC_Compression_Cyl4[3] := 11.259;
    aSPC_OilGalleryPress[3] := 4.301;
    aSPC_Knock_RodBearing[3] := 1.312;
    aSPC_VVT_PhaseError[3] := 0.372;
    aSPC_BreakawayTorque[4] := 28.942;
    aSPC_Compression_Cyl1[4] := 11.364;
    aSPC_Compression_Cyl2[4] := 11.055;
    aSPC_Compression_Cyl3[4] := 11.211;
    aSPC_Compression_Cyl4[4] := 11.184;
    aSPC_OilGalleryPress[4] := 4.197;
    aSPC_Knock_RodBearing[4] := 1.407;
    aSPC_VVT_PhaseError[4] := 0.393;
    aSPC_BreakawayTorque[5] := 28.477;
    aSPC_Compression_Cyl1[5] := 11.308;
    aSPC_Compression_Cyl2[5] := 11.012;
    aSPC_Compression_Cyl3[5] := 11.099;
    aSPC_Compression_Cyl4[5] := 11.111;
    aSPC_OilGalleryPress[5] := 4.133;
    aSPC_Knock_RodBearing[5] := 1.549;
    aSPC_VVT_PhaseError[5] := 0.509;
    aSPC_BreakawayTorque[6] := 27.732;
    aSPC_Compression_Cyl1[6] := 11.225;
    aSPC_Compression_Cyl2[6] := 11.028;
    aSPC_Compression_Cyl3[6] := 11.061;
    aSPC_Compression_Cyl4[6] := 11.050;
    aSPC_OilGalleryPress[6] := 4.157;
    aSPC_Knock_RodBearing[6] := 1.583;
    aSPC_VVT_PhaseError[6] := 0.527;
    aSPC_BreakawayTorque[7] := 27.331;
    aSPC_Compression_Cyl1[7] := 11.137;
    aSPC_Compression_Cyl2[7] := 11.097;
    aSPC_Compression_Cyl3[7] := 11.119;
    aSPC_Compression_Cyl4[7] := 11.011;
    aSPC_OilGalleryPress[7] := 4.252;
    aSPC_Knock_RodBearing[7] := 1.471;
    aSPC_VVT_PhaseError[7] := 0.417;
    aSPC_BreakawayTorque[8] := 27.764;
    aSPC_Compression_Cyl1[8] := 11.064;
    aSPC_Compression_Cyl2[8] := 11.195;
    aSPC_Compression_Cyl3[8] := 11.239;
    aSPC_Compression_Cyl4[8] := 11.000;
    aSPC_OilGalleryPress[8] := 4.345;
    aSPC_Knock_RodBearing[8] := 1.336;
    aSPC_VVT_PhaseError[8] := 0.362;
    aSPC_BreakawayTorque[9] := 28.709;
    aSPC_Compression_Cyl1[9] := 11.024;
    aSPC_Compression_Cyl2[9] := 11.288;
    aSPC_Compression_Cyl3[9] := 11.347;
    aSPC_Compression_Cyl4[9] := 11.020;
    aSPC_OilGalleryPress[9] := 4.366;
    aSPC_Knock_RodBearing[9] := 1.326;
    aSPC_VVT_PhaseError[9] := 0.453;
    aSPC_BreakawayTorque[10] := 29.364;
    aSPC_Compression_Cyl1[10] := 11.027;
    aSPC_Compression_Cyl2[10] := 11.343;
    aSPC_Compression_Cyl3[10] := 11.378;
    aSPC_Compression_Cyl4[10] := 11.066;
    aSPC_OilGalleryPress[10] := 4.299;
    aSPC_Knock_RodBearing[10] := 1.451;
    aSPC_VVT_PhaseError[10] := 0.539;
    aSPC_BreakawayTorque[11] := 29.341;
    aSPC_Compression_Cyl1[11] := 11.073;
    aSPC_Compression_Cyl2[11] := 11.342;
    aSPC_Compression_Cyl3[11] := 11.314;
    aSPC_Compression_Cyl4[11] := 11.132;
    aSPC_OilGalleryPress[11] := 4.195;
    aSPC_Knock_RodBearing[11] := 1.575;
    aSPC_VVT_PhaseError[11] := 0.477;
    aSPC_BreakawayTorque[12] := 28.971;
    aSPC_Compression_Cyl1[12] := 11.150;
    aSPC_Compression_Cyl2[12] := 11.283;
    aSPC_Compression_Cyl3[12] := 11.192;
    aSPC_Compression_Cyl4[12] := 11.207;
    aSPC_OilGalleryPress[12] := 4.132;
    aSPC_Knock_RodBearing[12] := 1.563;
    aSPC_VVT_PhaseError[12] := 0.370;
    aSPC_BreakawayTorque[13] := 28.676;
    aSPC_Compression_Cyl1[13] := 11.239;
    aSPC_Compression_Cyl2[13] := 11.189;
    aSPC_Compression_Cyl3[13] := 11.088;
    aSPC_Compression_Cyl4[13] := 11.279;
    aSPC_OilGalleryPress[13] := 4.159;
    aSPC_Knock_RodBearing[13] := 1.427;
    aSPC_VVT_PhaseError[13] := 0.396;
    aSPC_BreakawayTorque[14] := 28.409;
    aSPC_Compression_Cyl1[14] := 11.318;
    aSPC_Compression_Cyl2[14] := 11.092;
    aSPC_Compression_Cyl3[14] := 11.063;
    aSPC_Compression_Cyl4[14] := 11.337;
    aSPC_OilGalleryPress[14] := 4.254;
    aSPC_Knock_RodBearing[14] := 1.317;
    aSPC_VVT_PhaseError[14] := 0.511;
    aSPC_BreakawayTorque[15] := 27.947;
    aSPC_Compression_Cyl1[15] := 11.369;
    aSPC_Compression_Cyl2[15] := 11.025;
    aSPC_Compression_Cyl3[15] := 11.134;
    aSPC_Compression_Cyl4[15] := 11.372;
    aSPC_OilGalleryPress[15] := 4.346;
    aSPC_Knock_RodBearing[15] := 1.352;
    aSPC_VVT_PhaseError[15] := 0.525;
    aSPC_BreakawayTorque[16] := 27.508;
    aSPC_Compression_Cyl1[16] := 11.378;
    aSPC_Compression_Cyl2[16] := 11.013;
    aSPC_Compression_Cyl3[16] := 11.257;
    aSPC_Compression_Cyl4[16] := 11.379;
    aSPC_OilGalleryPress[16] := 4.366;
    aSPC_Knock_RodBearing[16] := 1.494;
    aSPC_VVT_PhaseError[16] := 0.414;
    aSPC_BreakawayTorque[17] := 27.645;
    aSPC_Compression_Cyl1[17] := 11.344;
    aSPC_Compression_Cyl2[17] := 11.059;
    aSPC_Compression_Cyl3[17] := 11.357;
    aSPC_Compression_Cyl4[17] := 11.355;
    aSPC_OilGalleryPress[17] := 4.298;
    aSPC_Knock_RodBearing[17] := 1.588;
    aSPC_VVT_PhaseError[17] := 0.363;
    aSPC_BreakawayTorque[18] := 28.482;
    aSPC_Compression_Cyl1[18] := 11.274;
    aSPC_Compression_Cyl2[18] := 11.147;
    aSPC_Compression_Cyl3[18] := 11.375;
    aSPC_Compression_Cyl4[18] := 11.306;
    aSPC_OilGalleryPress[18] := 4.193;
    aSPC_Knock_RodBearing[18] := 1.531;
    aSPC_VVT_PhaseError[18] := 0.456;
    aSPC_BreakawayTorque[19] := 29.375;
    aSPC_Compression_Cyl1[19] := 11.186;
    aSPC_Compression_Cyl2[19] := 11.247;
    aSPC_Compression_Cyl3[19] := 11.298;
    aSPC_Compression_Cyl4[19] := 11.238;
    aSPC_OilGalleryPress[19] := 4.132;
    aSPC_Knock_RodBearing[19] := 1.385;
    aSPC_VVT_PhaseError[19] := 0.540;
    aSPC_BreakawayTorque[20] := 29.586;
    aSPC_Compression_Cyl1[20] := 11.102;
    aSPC_Compression_Cyl2[20] := 11.323;
    aSPC_Compression_Cyl3[20] := 11.174;
    aSPC_Compression_Cyl4[20] := 11.162;
    aSPC_OilGalleryPress[20] := 4.160;
    aSPC_Knock_RodBearing[20] := 1.310;
    aSPC_VVT_PhaseError[20] := 0.474;
    aSPC_BreakawayTorque[21] := 29.093;
    aSPC_Compression_Cyl1[21] := 11.042;
    aSPC_Compression_Cyl2[21] := 11.350;
    aSPC_Compression_Cyl3[21] := 11.078;
    aSPC_Compression_Cyl4[21] := 11.091;
    aSPC_OilGalleryPress[21] := 4.256;
    aSPC_Knock_RodBearing[21] := 1.388;
    aSPC_VVT_PhaseError[21] := 0.369;
    aSPC_BreakawayTorque[22] := 28.489;
    aSPC_Compression_Cyl1[22] := 11.020;
    aSPC_Compression_Cyl2[22] := 11.317;
    aSPC_Compression_Cyl3[22] := 11.068;
    aSPC_Compression_Cyl4[22] := 11.036;
    aSPC_OilGalleryPress[22] := 4.348;
    aSPC_Knock_RodBearing[22] := 1.533;
    aSPC_VVT_PhaseError[22] := 0.398;
    aSPC_BreakawayTorque[23] := 28.173;
    aSPC_Compression_Cyl1[23] := 11.042;
    aSPC_Compression_Cyl2[23] := 11.236;
    aSPC_Compression_Cyl3[23] := 11.150;
    aSPC_Compression_Cyl4[23] := 11.005;
    aSPC_OilGalleryPress[23] := 4.365;
    aSPC_Knock_RodBearing[23] := 1.588;
    aSPC_VVT_PhaseError[23] := 0.514;
    aSPC_BreakawayTorque[24] := 27.994;
    aSPC_Compression_Cyl1[24] := 11.103;
    aSPC_Compression_Cyl2[24] := 11.136;
    aSPC_Compression_Cyl3[24] := 11.275;
    aSPC_Compression_Cyl4[24] := 11.003;
    aSPC_OilGalleryPress[24] := 4.296;
    aSPC_Knock_RodBearing[24] := 1.492;
    aSPC_VVT_PhaseError[24] := 0.524;
    aSPC_BreakawayTorque[25] := 27.762;
    aSPC_Compression_Cyl1[25] := 11.188;
    aSPC_Compression_Cyl2[25] := 11.051;
    aSPC_Compression_Cyl3[25] := 11.366;
    aSPC_Compression_Cyl4[25] := 11.031;
    aSPC_OilGalleryPress[25] := 4.192;
    aSPC_Knock_RodBearing[25] := 1.350;
    aSPC_VVT_PhaseError[25] := 0.411;
    aSPC_BreakawayTorque[26] := 27.738;
    aSPC_Compression_Cyl1[26] := 11.276;
    aSPC_Compression_Cyl2[26] := 11.011;
    aSPC_Compression_Cyl3[26] := 11.369;
    aSPC_Compression_Cyl4[26] := 11.083;
    aSPC_OilGalleryPress[26] := 4.132;
    aSPC_Knock_RodBearing[26] := 1.317;
    aSPC_VVT_PhaseError[26] := 0.363;
    aSPC_BreakawayTorque[27] := 28.288;
    aSPC_Compression_Cyl1[27] := 11.345;
    aSPC_Compression_Cyl2[27] := 11.030;
    aSPC_Compression_Cyl3[27] := 11.281;
    aSPC_Compression_Cyl4[27] := 11.153;
    aSPC_OilGalleryPress[27] := 4.161;
    aSPC_Knock_RodBearing[27] := 1.430;
    aSPC_VVT_PhaseError[27] := 0.459;
    aSPC_BreakawayTorque[28] := 29.194;
    aSPC_Compression_Cyl1[28] := 11.378;
    aSPC_Compression_Cyl2[28] := 11.102;
    aSPC_Compression_Cyl3[28] := 11.156;
    aSPC_Compression_Cyl4[28] := 11.229;
    aSPC_OilGalleryPress[28] := 4.258;
    aSPC_Knock_RodBearing[28] := 1.564;
    aSPC_VVT_PhaseError[28] := 0.540;
    aSPC_BreakawayTorque[29] := 29.693;
    aSPC_Compression_Cyl1[29] := 11.368;
    aSPC_Compression_Cyl2[29] := 11.201;
    aSPC_Compression_Cyl3[29] := 11.070;
    aSPC_Compression_Cyl4[29] := 11.298;
    aSPC_OilGalleryPress[29] := 4.349;
    aSPC_Knock_RodBearing[29] := 1.574;
    aSPC_VVT_PhaseError[29] := 0.471;
    aSPC_BreakawayTorque[30] := 29.333;
    aSPC_Compression_Cyl1[30] := 11.317;
    aSPC_Compression_Cyl2[30] := 11.292;
    aSPC_Compression_Cyl3[30] := 11.075;
    aSPC_Compression_Cyl4[30] := 11.350;
    aSPC_OilGalleryPress[30] := 4.365;
    aSPC_Knock_RodBearing[30] := 1.448;
    aSPC_VVT_PhaseError[30] := 0.368;
    aSPC_BreakawayTorque[31] := 28.501;
    aSPC_Compression_Cyl1[31] := 11.237;
    aSPC_Compression_Cyl2[31] := 11.345;
    aSPC_Compression_Cyl3[31] := 11.168;
    aSPC_Compression_Cyl4[31] := 11.377;
    aSPC_OilGalleryPress[31] := 4.294;
    aSPC_Knock_RodBearing[31] := 1.324;
    aSPC_VVT_PhaseError[31] := 0.401;
    aSPC_BreakawayTorque[32] := 27.925;
    aSPC_Compression_Cyl1[32] := 11.148;
    aSPC_Compression_Cyl2[32] := 11.340;
    aSPC_Compression_Cyl3[32] := 11.292;
    aSPC_Compression_Cyl4[32] := 11.375;
    aSPC_OilGalleryPress[32] := 4.190;
    aSPC_Knock_RodBearing[32] := 1.338;
    aSPC_VVT_PhaseError[32] := 0.516;
    aSPC_BreakawayTorque[33] := 27.835;
    aSPC_Compression_Cyl1[33] := 11.072;
    aSPC_Compression_Cyl2[33] := 11.279;
    aSPC_Compression_Cyl3[33] := 11.373;
    aSPC_Compression_Cyl4[33] := 11.343;
    aSPC_OilGalleryPress[33] := 4.131;
    aSPC_Knock_RodBearing[33] := 1.474;
    aSPC_VVT_PhaseError[33] := 0.522;
    aSPC_BreakawayTorque[34] := 27.918;
    aSPC_Compression_Cyl1[34] := 11.027;
    aSPC_Compression_Cyl2[34] := 11.183;
    aSPC_Compression_Cyl3[34] := 11.361;
    aSPC_Compression_Cyl4[34] := 11.287;
    aSPC_OilGalleryPress[34] := 4.163;
    aSPC_Knock_RodBearing[34] := 1.584;
    aSPC_VVT_PhaseError[34] := 0.409;
    aSPC_BreakawayTorque[35] := 27.984;
    aSPC_Compression_Cyl1[35] := 11.024;
    aSPC_Compression_Cyl2[35] := 11.087;
    aSPC_Compression_Cyl3[35] := 11.263;
    aSPC_Compression_Cyl4[35] := 11.216;
    aSPC_OilGalleryPress[35] := 4.260;
    aSPC_Knock_RodBearing[35] := 1.547;
    aSPC_VVT_PhaseError[35] := 0.364;
    aSPC_BreakawayTorque[36] := 28.276;
    aSPC_Compression_Cyl1[36] := 11.065;
    aSPC_Compression_Cyl2[36] := 11.023;
    aSPC_Compression_Cyl3[36] := 11.140;
    aSPC_Compression_Cyl4[36] := 11.141;
    aSPC_OilGalleryPress[36] := 4.350;
    aSPC_Knock_RodBearing[36] := 1.405;
    aSPC_VVT_PhaseError[36] := 0.462;
    aSPC_BreakawayTorque[37] := 28.957;
    aSPC_Compression_Cyl1[37] := 11.138;
    aSPC_Compression_Cyl2[37] := 11.014;
    aSPC_Compression_Cyl3[37] := 11.065;
    aSPC_Compression_Cyl4[37] := 11.073;
    aSPC_OilGalleryPress[37] := 4.364;
    aSPC_Knock_RodBearing[37] := 1.311;
    aSPC_VVT_PhaseError[37] := 0.540;
    aSPC_BreakawayTorque[38] := 29.590;
    aSPC_Compression_Cyl1[38] := 11.227;
    aSPC_Compression_Cyl2[38] := 11.063;
    aSPC_Compression_Cyl3[38] := 11.084;
    aSPC_Compression_Cyl4[38] := 11.024;
    aSPC_OilGalleryPress[38] := 4.292;
    aSPC_Knock_RodBearing[38] := 1.370;
    aSPC_VVT_PhaseError[38] := 0.469;
    aSPC_BreakawayTorque[39] := 29.517;
    aSPC_Compression_Cyl1[39] := 11.309;
    aSPC_Compression_Cyl2[39] := 11.153;
    aSPC_Compression_Cyl3[39] := 11.186;
    aSPC_Compression_Cyl4[39] := 11.001;
    aSPC_OilGalleryPress[39] := 4.188;
    aSPC_Knock_RodBearing[39] := 1.516;
    aSPC_VVT_PhaseError[39] := 0.366;
    aSPC_BreakawayTorque[40] := 28.695;
    aSPC_Compression_Cyl1[40] := 11.364;
    aSPC_Compression_Cyl2[40] := 11.252;
    aSPC_Compression_Cyl3[40] := 11.308;
    aSPC_Compression_Cyl4[40] := 11.008;
    aSPC_OilGalleryPress[40] := 4.131;
    aSPC_Knock_RodBearing[40] := 1.590;
    aSPC_VVT_PhaseError[40] := 0.403;
    aSPC_BreakawayTorque[41] := 27.830;
    aSPC_Compression_Cyl1[41] := 11.379;
    aSPC_Compression_Cyl2[41] := 11.326;
    aSPC_Compression_Cyl3[41] := 11.377;
    aSPC_Compression_Cyl4[41] := 11.044;
    aSPC_OilGalleryPress[41] := 4.164;
    aSPC_Knock_RodBearing[41] := 1.511;
    aSPC_VVT_PhaseError[41] := 0.518;
    aSPC_BreakawayTorque[42] := 27.577;
    aSPC_Compression_Cyl1[42] := 11.351;
    aSPC_Compression_Cyl2[42] := 11.350;
    aSPC_Compression_Cyl3[42] := 11.351;
    aSPC_Compression_Cyl4[42] := 11.102;
    aSPC_OilGalleryPress[42] := 4.262;
    aSPC_Knock_RodBearing[42] := 1.366;
    aSPC_VVT_PhaseError[42] := 0.520;
    aSPC_BreakawayTorque[43] := 27.868;
    aSPC_Compression_Cyl1[43] := 11.285;
    aSPC_Compression_Cyl2[43] := 11.314;
    aSPC_Compression_Cyl3[43] := 11.245;
    aSPC_Compression_Cyl4[43] := 11.175;
    aSPC_OilGalleryPress[43] := 4.351;
    aSPC_Knock_RodBearing[43] := 1.312;
    aSPC_VVT_PhaseError[43] := 0.406;
    aSPC_BreakawayTorque[44] := 28.219;
    aSPC_Compression_Cyl1[44] := 11.198;
    aSPC_Compression_Cyl2[44] := 11.231;
    aSPC_Compression_Cyl3[44] := 11.124;
    aSPC_Compression_Cyl4[44] := 11.250;
    aSPC_OilGalleryPress[44] := 4.364;
    aSPC_Knock_RodBearing[44] := 1.409;
    aSPC_VVT_PhaseError[44] := 0.365;
    aSPC_BreakawayTorque[45] := 28.464;
    aSPC_Compression_Cyl1[45] := 11.112;
    aSPC_Compression_Cyl2[45] := 11.130;
    aSPC_Compression_Cyl3[45] := 11.061;
    aSPC_Compression_Cyl4[45] := 11.315;
    aSPC_OilGalleryPress[45] := 4.290;
    aSPC_Knock_RodBearing[45] := 1.551;
    aSPC_VVT_PhaseError[45] := 0.465;
    aSPC_BreakawayTorque[46] := 28.837;
    aSPC_Compression_Cyl1[46] := 11.048;
    aSPC_Compression_Cyl2[46] := 11.047;
    aSPC_Compression_Cyl3[46] := 11.095;
    aSPC_Compression_Cyl4[46] := 11.361;
    aSPC_OilGalleryPress[46] := 4.186;
    aSPC_Knock_RodBearing[46] := 1.582;
    aSPC_VVT_PhaseError[46] := 0.540;
    aSPC_BreakawayTorque[47] := 29.349;
    aSPC_Compression_Cyl1[47] := 11.020;
    aSPC_Compression_Cyl2[47] := 11.010;
    aSPC_Compression_Cyl3[47] := 11.204;
    aSPC_Compression_Cyl4[47] := 11.380;
    aSPC_OilGalleryPress[47] := 4.131;
    aSPC_Knock_RodBearing[47] := 1.469;
    aSPC_VVT_PhaseError[47] := 0.466;
    aSPC_BreakawayTorque[48] := 29.508;
    aSPC_Compression_Cyl1[48] := 11.037;
    aSPC_Compression_Cyl2[48] := 11.033;
    aSPC_Compression_Cyl3[48] := 11.323;
    aSPC_Compression_Cyl4[48] := 11.368;
    aSPC_OilGalleryPress[48] := 4.165;
    aSPC_Knock_RodBearing[48] := 1.335;
    aSPC_VVT_PhaseError[48] := 0.365;
    aSPC_BreakawayTorque[49] := 28.923;
    aSPC_Compression_Cyl1[49] := 11.094;
    aSPC_Compression_Cyl2[49] := 11.107;
    aSPC_Compression_Cyl3[49] := 11.380;
    aSPC_Compression_Cyl4[49] := 11.329;
    aSPC_OilGalleryPress[49] := 4.264;
    aSPC_Knock_RodBearing[49] := 1.327;
    aSPC_VVT_PhaseError[49] := 0.406;
    aSPC_BreakawayTorque[50] := 27.946;
    aSPC_Compression_Cyl1[50] := 11.176;
    aSPC_Compression_Cyl2[50] := 11.206;
    aSPC_Compression_Cyl3[50] := 11.339;
    aSPC_Compression_Cyl4[50] := 11.268;
    aSPC_OilGalleryPress[50] := 4.352;
    aSPC_Knock_RodBearing[50] := 1.453;
    aSPC_VVT_PhaseError[50] := 0.520;

    iSPC_SampleCount := 50;
    iSPC_BufferPointer := 1;
    bInitialized := TRUE;
END_IF;


(* ======================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & DEGRADATION      *)
(* ISO 13849-1 CATEGORY 4 / IEC 62061 SIL 3 ARCHITECTURE FOR 5 CRITICAL TEST TRANSDUCERS    *)
(* ======================================================================================= *)

(* --------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 1: DYNAMOMETER MAIN SHAFT TORQUE FLANGE [Nm] *)
(* --------------------------------------------------------------------------------------- *)
IF NOT bTorqueHealth_ChA THEN
    bTorque_ChA_Fault := TRUE;
END_IF;
IF NOT bTorqueHealth_ChB THEN
    bTorque_ChB_Fault := TRUE;
END_IF;
IF NOT bTorqueHealth_ChC THEN
    bTorque_ChC_Fault := TRUE;
END_IF;

(* Pairwise Discrepancy Monitoring: Threshold = 5.0 Nm, Cutoff = 40 ms *)
IF ABS(rTorqueFlange_ChA - rTorqueFlange_ChB) > 5.0 THEN
    tDiscrepancyTimer_Torque_AB := tDiscrepancyTimer_Torque_AB + T#1MS;
ELSE
    tDiscrepancyTimer_Torque_AB := T#0MS;
END_IF;

IF ABS(rTorqueFlange_ChB - rTorqueFlange_ChC) > 5.0 THEN
    tDiscrepancyTimer_Torque_BC := tDiscrepancyTimer_Torque_BC + T#1MS;
ELSE
    tDiscrepancyTimer_Torque_BC := T#0MS;
END_IF;

IF ABS(rTorqueFlange_ChC - rTorqueFlange_ChA) > 5.0 THEN
    tDiscrepancyTimer_Torque_CA := tDiscrepancyTimer_Torque_CA + T#1MS;
ELSE
    tDiscrepancyTimer_Torque_CA := T#0MS;
END_IF;

(* Discrepancy Fault Isolation *)
IF (tDiscrepancyTimer_Torque_AB >= T#40MS) AND (tDiscrepancyTimer_Torque_CA >= T#40MS) THEN
    bTorque_ChA_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_Torque_AB >= T#40MS) AND (tDiscrepancyTimer_Torque_BC >= T#40MS) THEN
    bTorque_ChB_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_Torque_BC >= T#40MS) AND (tDiscrepancyTimer_Torque_CA >= T#40MS) THEN
    bTorque_ChC_Fault := TRUE;
END_IF;

(* Dynamic 2oo3 -> 1oo2 -> Fail-Safe Degradation Voting *)
IF (NOT bTorque_ChA_Fault) AND (NOT bTorque_ChB_Fault) AND (NOT bTorque_ChC_Fault) THEN
    (* Mode 0: All 3 Channels Healthy — True Mid-Value Median Selection *)
    iTorque_DegradationMode := 0;
    IF ((rTorqueFlange_ChA <= rTorqueFlange_ChB) AND (rTorqueFlange_ChB <= rTorqueFlange_ChC)) OR ((rTorqueFlange_ChC <= rTorqueFlange_ChB) AND (rTorqueFlange_ChB <= rTorqueFlange_ChA)) THEN
        rVoted_TorqueFlange_Nm := rTorqueFlange_ChB;
    ELSIF ((rTorqueFlange_ChB <= rTorqueFlange_ChA) AND (rTorqueFlange_ChA <= rTorqueFlange_ChC)) OR ((rTorqueFlange_ChC <= rTorqueFlange_ChA) AND (rTorqueFlange_ChA <= rTorqueFlange_ChB)) THEN
        rVoted_TorqueFlange_Nm := rTorqueFlange_ChA;
    ELSE
        rVoted_TorqueFlange_Nm := rTorqueFlange_ChC;
    END_IF;
ELSIF (NOT bTorque_ChA_Fault) AND (NOT bTorque_ChB_Fault) THEN
    (* Mode 1A: Channel C Faulty — 1oo2 Dual Redundant Mean of A & B *)
    iTorque_DegradationMode := 1;
    rVoted_TorqueFlange_Nm := 0.5 * (rTorqueFlange_ChA + rTorqueFlange_ChB);
ELSIF (NOT bTorque_ChB_Fault) AND (NOT bTorque_ChC_Fault) THEN
    (* Mode 1B: Channel A Faulty — 1oo2 Dual Redundant Mean of B & C *)
    iTorque_DegradationMode := 1;
    rVoted_TorqueFlange_Nm := 0.5 * (rTorqueFlange_ChB + rTorqueFlange_ChC);
ELSIF (NOT bTorque_ChA_Fault) AND (NOT bTorque_ChC_Fault) THEN
    (* Mode 1C: Channel B Faulty — 1oo2 Dual Redundant Mean of A & C *)
    iTorque_DegradationMode := 1;
    rVoted_TorqueFlange_Nm := 0.5 * (rTorqueFlange_ChA + rTorqueFlange_ChC);
ELSIF NOT bTorque_ChA_Fault THEN
    (* Mode 2A: Channels B & C Faulty — Single Channel A Fallback *)
    iTorque_DegradationMode := 2;
    rVoted_TorqueFlange_Nm := rTorqueFlange_ChA;
ELSIF NOT bTorque_ChB_Fault THEN
    (* Mode 2B: Channels A & C Faulty — Single Channel B Fallback *)
    iTorque_DegradationMode := 2;
    rVoted_TorqueFlange_Nm := rTorqueFlange_ChB;
ELSIF NOT bTorque_ChC_Fault THEN
    (* Mode 2C: Channels A & B Faulty — Single Channel C Fallback *)
    iTorque_DegradationMode := 2;
    rVoted_TorqueFlange_Nm := rTorqueFlange_ChC;
ELSE
    (* Mode 3: All Channels Tripped — Strict Fail-Safe Lockout *)
    iTorque_DegradationMode := 3;
    rVoted_TorqueFlange_Nm := 0.0;
    bCriticalSafetyTrip := TRUE;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 2: CRANKSHAFT OPTICAL QUADRATURE ANGLE ENCODER [deg] *)
(* --------------------------------------------------------------------------------------- *)
IF NOT bEncoderHealth_ChA THEN
    bAngle_ChA_Fault := TRUE;
END_IF;
IF NOT bEncoderHealth_ChB THEN
    bAngle_ChB_Fault := TRUE;
END_IF;
IF NOT bEncoderHealth_ChC THEN
    bAngle_ChC_Fault := TRUE;
END_IF;

(* Pairwise Discrepancy Monitoring: Threshold = 0.5 deg, Cutoff = 25 ms *)
IF ABS(rCrankAngle_ChA - rCrankAngle_ChB) > 0.5 THEN
    tDiscrepancyTimer_Angle_AB := tDiscrepancyTimer_Angle_AB + T#1MS;
ELSE
    tDiscrepancyTimer_Angle_AB := T#0MS;
END_IF;

IF ABS(rCrankAngle_ChB - rCrankAngle_ChC) > 0.5 THEN
    tDiscrepancyTimer_Angle_BC := tDiscrepancyTimer_Angle_BC + T#1MS;
ELSE
    tDiscrepancyTimer_Angle_BC := T#0MS;
END_IF;

IF ABS(rCrankAngle_ChC - rCrankAngle_ChA) > 0.5 THEN
    tDiscrepancyTimer_Angle_CA := tDiscrepancyTimer_Angle_CA + T#1MS;
ELSE
    tDiscrepancyTimer_Angle_CA := T#0MS;
END_IF;

(* Discrepancy Fault Isolation *)
IF (tDiscrepancyTimer_Angle_AB >= T#25MS) AND (tDiscrepancyTimer_Angle_CA >= T#25MS) THEN
    bAngle_ChA_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_Angle_AB >= T#25MS) AND (tDiscrepancyTimer_Angle_BC >= T#25MS) THEN
    bAngle_ChB_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_Angle_BC >= T#25MS) AND (tDiscrepancyTimer_Angle_CA >= T#25MS) THEN
    bAngle_ChC_Fault := TRUE;
END_IF;

(* Dynamic 2oo3 -> 1oo2 -> Fail-Safe Degradation Voting *)
IF (NOT bAngle_ChA_Fault) AND (NOT bAngle_ChB_Fault) AND (NOT bAngle_ChC_Fault) THEN
    (* Mode 0: All 3 Channels Healthy — True Mid-Value Median Selection *)
    iAngle_DegradationMode := 0;
    IF ((rCrankAngle_ChA <= rCrankAngle_ChB) AND (rCrankAngle_ChB <= rCrankAngle_ChC)) OR ((rCrankAngle_ChC <= rCrankAngle_ChB) AND (rCrankAngle_ChB <= rCrankAngle_ChA)) THEN
        rVoted_CrankAngle_deg := rCrankAngle_ChB;
    ELSIF ((rCrankAngle_ChB <= rCrankAngle_ChA) AND (rCrankAngle_ChA <= rCrankAngle_ChC)) OR ((rCrankAngle_ChC <= rCrankAngle_ChA) AND (rCrankAngle_ChA <= rCrankAngle_ChB)) THEN
        rVoted_CrankAngle_deg := rCrankAngle_ChA;
    ELSE
        rVoted_CrankAngle_deg := rCrankAngle_ChC;
    END_IF;
ELSIF (NOT bAngle_ChA_Fault) AND (NOT bAngle_ChB_Fault) THEN
    (* Mode 1A: Channel C Faulty — 1oo2 Dual Redundant Mean of A & B *)
    iAngle_DegradationMode := 1;
    rVoted_CrankAngle_deg := 0.5 * (rCrankAngle_ChA + rCrankAngle_ChB);
ELSIF (NOT bAngle_ChB_Fault) AND (NOT bAngle_ChC_Fault) THEN
    (* Mode 1B: Channel A Faulty — 1oo2 Dual Redundant Mean of B & C *)
    iAngle_DegradationMode := 1;
    rVoted_CrankAngle_deg := 0.5 * (rCrankAngle_ChB + rCrankAngle_ChC);
ELSIF (NOT bAngle_ChA_Fault) AND (NOT bAngle_ChC_Fault) THEN
    (* Mode 1C: Channel B Faulty — 1oo2 Dual Redundant Mean of A & C *)
    iAngle_DegradationMode := 1;
    rVoted_CrankAngle_deg := 0.5 * (rCrankAngle_ChA + rCrankAngle_ChC);
ELSIF NOT bAngle_ChA_Fault THEN
    (* Mode 2A: Channels B & C Faulty — Single Channel A Fallback *)
    iAngle_DegradationMode := 2;
    rVoted_CrankAngle_deg := rCrankAngle_ChA;
ELSIF NOT bAngle_ChB_Fault THEN
    (* Mode 2B: Channels A & C Faulty — Single Channel B Fallback *)
    iAngle_DegradationMode := 2;
    rVoted_CrankAngle_deg := rCrankAngle_ChB;
ELSIF NOT bAngle_ChC_Fault THEN
    (* Mode 2C: Channels A & B Faulty — Single Channel C Fallback *)
    iAngle_DegradationMode := 2;
    rVoted_CrankAngle_deg := rCrankAngle_ChC;
ELSE
    (* Mode 3: All Channels Tripped — Strict Fail-Safe Lockout *)
    iAngle_DegradationMode := 3;
    rVoted_CrankAngle_deg := 0.0;
    bCriticalSafetyTrip := TRUE;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 3: ENGINE MAIN LUBRICATION OIL GALLERY PRESSURE [bar] *)
(* --------------------------------------------------------------------------------------- *)
IF NOT bOilPressHealth_ChA THEN
    bOil_ChA_Fault := TRUE;
END_IF;
IF NOT bOilPressHealth_ChB THEN
    bOil_ChB_Fault := TRUE;
END_IF;
IF NOT bOilPressHealth_ChC THEN
    bOil_ChC_Fault := TRUE;
END_IF;

(* Pairwise Discrepancy Monitoring: Threshold = 0.25 bar, Cutoff = 50 ms *)
IF ABS(rOilGalleryPress_ChA - rOilGalleryPress_ChB) > 0.25 THEN
    tDiscrepancyTimer_Oil_AB := tDiscrepancyTimer_Oil_AB + T#1MS;
ELSE
    tDiscrepancyTimer_Oil_AB := T#0MS;
END_IF;

IF ABS(rOilGalleryPress_ChB - rOilGalleryPress_ChC) > 0.25 THEN
    tDiscrepancyTimer_Oil_BC := tDiscrepancyTimer_Oil_BC + T#1MS;
ELSE
    tDiscrepancyTimer_Oil_BC := T#0MS;
END_IF;

IF ABS(rOilGalleryPress_ChC - rOilGalleryPress_ChA) > 0.25 THEN
    tDiscrepancyTimer_Oil_CA := tDiscrepancyTimer_Oil_CA + T#1MS;
ELSE
    tDiscrepancyTimer_Oil_CA := T#0MS;
END_IF;

(* Discrepancy Fault Isolation *)
IF (tDiscrepancyTimer_Oil_AB >= T#50MS) AND (tDiscrepancyTimer_Oil_CA >= T#50MS) THEN
    bOil_ChA_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_Oil_AB >= T#50MS) AND (tDiscrepancyTimer_Oil_BC >= T#50MS) THEN
    bOil_ChB_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_Oil_BC >= T#50MS) AND (tDiscrepancyTimer_Oil_CA >= T#50MS) THEN
    bOil_ChC_Fault := TRUE;
END_IF;

(* Dynamic 2oo3 -> 1oo2 -> Fail-Safe Degradation Voting *)
IF (NOT bOil_ChA_Fault) AND (NOT bOil_ChB_Fault) AND (NOT bOil_ChC_Fault) THEN
    (* Mode 0: All 3 Channels Healthy — True Mid-Value Median Selection *)
    iOil_DegradationMode := 0;
    IF ((rOilGalleryPress_ChA <= rOilGalleryPress_ChB) AND (rOilGalleryPress_ChB <= rOilGalleryPress_ChC)) OR ((rOilGalleryPress_ChC <= rOilGalleryPress_ChB) AND (rOilGalleryPress_ChB <= rOilGalleryPress_ChA)) THEN
        rVoted_OilGalleryPress_bar := rOilGalleryPress_ChB;
    ELSIF ((rOilGalleryPress_ChB <= rOilGalleryPress_ChA) AND (rOilGalleryPress_ChA <= rOilGalleryPress_ChC)) OR ((rOilGalleryPress_ChC <= rOilGalleryPress_ChA) AND (rOilGalleryPress_ChA <= rOilGalleryPress_ChB)) THEN
        rVoted_OilGalleryPress_bar := rOilGalleryPress_ChA;
    ELSE
        rVoted_OilGalleryPress_bar := rOilGalleryPress_ChC;
    END_IF;
ELSIF (NOT bOil_ChA_Fault) AND (NOT bOil_ChB_Fault) THEN
    (* Mode 1A: Channel C Faulty — 1oo2 Dual Redundant Mean of A & B *)
    iOil_DegradationMode := 1;
    rVoted_OilGalleryPress_bar := 0.5 * (rOilGalleryPress_ChA + rOilGalleryPress_ChB);
ELSIF (NOT bOil_ChB_Fault) AND (NOT bOil_ChC_Fault) THEN
    (* Mode 1B: Channel A Faulty — 1oo2 Dual Redundant Mean of B & C *)
    iOil_DegradationMode := 1;
    rVoted_OilGalleryPress_bar := 0.5 * (rOilGalleryPress_ChB + rOilGalleryPress_ChC);
ELSIF (NOT bOil_ChA_Fault) AND (NOT bOil_ChC_Fault) THEN
    (* Mode 1C: Channel B Faulty — 1oo2 Dual Redundant Mean of A & C *)
    iOil_DegradationMode := 1;
    rVoted_OilGalleryPress_bar := 0.5 * (rOilGalleryPress_ChA + rOilGalleryPress_ChC);
ELSIF NOT bOil_ChA_Fault THEN
    (* Mode 2A: Channels B & C Faulty — Single Channel A Fallback *)
    iOil_DegradationMode := 2;
    rVoted_OilGalleryPress_bar := rOilGalleryPress_ChA;
ELSIF NOT bOil_ChB_Fault THEN
    (* Mode 2B: Channels A & C Faulty — Single Channel B Fallback *)
    iOil_DegradationMode := 2;
    rVoted_OilGalleryPress_bar := rOilGalleryPress_ChB;
ELSIF NOT bOil_ChC_Fault THEN
    (* Mode 2C: Channels A & B Faulty — Single Channel C Fallback *)
    iOil_DegradationMode := 2;
    rVoted_OilGalleryPress_bar := rOilGalleryPress_ChC;
ELSE
    (* Mode 3: All Channels Tripped — Strict Fail-Safe Lockout *)
    iOil_DegradationMode := 3;
    rVoted_OilGalleryPress_bar := 0.0;
    bCriticalSafetyTrip := TRUE;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 4: DYNAMOMETER SERVO MOTOR SPEED RESOLVER [rpm] *)
(* --------------------------------------------------------------------------------------- *)
IF NOT bDynoSpeedHealth_ChA THEN
    bSpeed_ChA_Fault := TRUE;
END_IF;
IF NOT bDynoSpeedHealth_ChB THEN
    bSpeed_ChB_Fault := TRUE;
END_IF;
IF NOT bDynoSpeedHealth_ChC THEN
    bSpeed_ChC_Fault := TRUE;
END_IF;

(* Pairwise Discrepancy Monitoring: Threshold = 15.0 rpm, Cutoff = 30 ms *)
IF ABS(rDynoSpeed_ChA - rDynoSpeed_ChB) > 15.0 THEN
    tDiscrepancyTimer_Speed_AB := tDiscrepancyTimer_Speed_AB + T#1MS;
ELSE
    tDiscrepancyTimer_Speed_AB := T#0MS;
END_IF;

IF ABS(rDynoSpeed_ChB - rDynoSpeed_ChC) > 15.0 THEN
    tDiscrepancyTimer_Speed_BC := tDiscrepancyTimer_Speed_BC + T#1MS;
ELSE
    tDiscrepancyTimer_Speed_BC := T#0MS;
END_IF;

IF ABS(rDynoSpeed_ChC - rDynoSpeed_ChA) > 15.0 THEN
    tDiscrepancyTimer_Speed_CA := tDiscrepancyTimer_Speed_CA + T#1MS;
ELSE
    tDiscrepancyTimer_Speed_CA := T#0MS;
END_IF;

(* Discrepancy Fault Isolation *)
IF (tDiscrepancyTimer_Speed_AB >= T#30MS) AND (tDiscrepancyTimer_Speed_CA >= T#30MS) THEN
    bSpeed_ChA_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_Speed_AB >= T#30MS) AND (tDiscrepancyTimer_Speed_BC >= T#30MS) THEN
    bSpeed_ChB_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_Speed_BC >= T#30MS) AND (tDiscrepancyTimer_Speed_CA >= T#30MS) THEN
    bSpeed_ChC_Fault := TRUE;
END_IF;

(* Dynamic 2oo3 -> 1oo2 -> Fail-Safe Degradation Voting *)
IF (NOT bSpeed_ChA_Fault) AND (NOT bSpeed_ChB_Fault) AND (NOT bSpeed_ChC_Fault) THEN
    (* Mode 0: All 3 Channels Healthy — True Mid-Value Median Selection *)
    iSpeed_DegradationMode := 0;
    IF ((rDynoSpeed_ChA <= rDynoSpeed_ChB) AND (rDynoSpeed_ChB <= rDynoSpeed_ChC)) OR ((rDynoSpeed_ChC <= rDynoSpeed_ChB) AND (rDynoSpeed_ChB <= rDynoSpeed_ChA)) THEN
        rVoted_DynoSpeed_RPM := rDynoSpeed_ChB;
    ELSIF ((rDynoSpeed_ChB <= rDynoSpeed_ChA) AND (rDynoSpeed_ChA <= rDynoSpeed_ChC)) OR ((rDynoSpeed_ChC <= rDynoSpeed_ChA) AND (rDynoSpeed_ChA <= rDynoSpeed_ChB)) THEN
        rVoted_DynoSpeed_RPM := rDynoSpeed_ChA;
    ELSE
        rVoted_DynoSpeed_RPM := rDynoSpeed_ChC;
    END_IF;
ELSIF (NOT bSpeed_ChA_Fault) AND (NOT bSpeed_ChB_Fault) THEN
    (* Mode 1A: Channel C Faulty — 1oo2 Dual Redundant Mean of A & B *)
    iSpeed_DegradationMode := 1;
    rVoted_DynoSpeed_RPM := 0.5 * (rDynoSpeed_ChA + rDynoSpeed_ChB);
ELSIF (NOT bSpeed_ChB_Fault) AND (NOT bSpeed_ChC_Fault) THEN
    (* Mode 1B: Channel A Faulty — 1oo2 Dual Redundant Mean of B & C *)
    iSpeed_DegradationMode := 1;
    rVoted_DynoSpeed_RPM := 0.5 * (rDynoSpeed_ChB + rDynoSpeed_ChC);
ELSIF (NOT bSpeed_ChA_Fault) AND (NOT bSpeed_ChC_Fault) THEN
    (* Mode 1C: Channel B Faulty — 1oo2 Dual Redundant Mean of A & C *)
    iSpeed_DegradationMode := 1;
    rVoted_DynoSpeed_RPM := 0.5 * (rDynoSpeed_ChA + rDynoSpeed_ChC);
ELSIF NOT bSpeed_ChA_Fault THEN
    (* Mode 2A: Channels B & C Faulty — Single Channel A Fallback *)
    iSpeed_DegradationMode := 2;
    rVoted_DynoSpeed_RPM := rDynoSpeed_ChA;
ELSIF NOT bSpeed_ChB_Fault THEN
    (* Mode 2B: Channels A & C Faulty — Single Channel B Fallback *)
    iSpeed_DegradationMode := 2;
    rVoted_DynoSpeed_RPM := rDynoSpeed_ChB;
ELSIF NOT bSpeed_ChC_Fault THEN
    (* Mode 2C: Channels A & B Faulty — Single Channel C Fallback *)
    iSpeed_DegradationMode := 2;
    rVoted_DynoSpeed_RPM := rDynoSpeed_ChC;
ELSE
    (* Mode 3: All Channels Tripped — Strict Fail-Safe Lockout *)
    iSpeed_DegradationMode := 3;
    rVoted_DynoSpeed_RPM := 0.0;
    bCriticalSafetyTrip := TRUE;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 5: INTAKE MANIFOLD ABSOLUTE PRESSURE (MAP) [mbar] *)
(* --------------------------------------------------------------------------------------- *)
IF NOT bManifoldHealth_ChA THEN
    bMAP_ChA_Fault := TRUE;
END_IF;
IF NOT bManifoldHealth_ChB THEN
    bMAP_ChB_Fault := TRUE;
END_IF;
IF NOT bManifoldHealth_ChC THEN
    bMAP_ChC_Fault := TRUE;
END_IF;

(* Pairwise Discrepancy Monitoring: Threshold = 35.0 mbar, Cutoff = 60 ms *)
IF ABS(rIntakeManifoldPress_ChA - rIntakeManifoldPress_ChB) > 35.0 THEN
    tDiscrepancyTimer_MAP_AB := tDiscrepancyTimer_MAP_AB + T#1MS;
ELSE
    tDiscrepancyTimer_MAP_AB := T#0MS;
END_IF;

IF ABS(rIntakeManifoldPress_ChB - rIntakeManifoldPress_ChC) > 35.0 THEN
    tDiscrepancyTimer_MAP_BC := tDiscrepancyTimer_MAP_BC + T#1MS;
ELSE
    tDiscrepancyTimer_MAP_BC := T#0MS;
END_IF;

IF ABS(rIntakeManifoldPress_ChC - rIntakeManifoldPress_ChA) > 35.0 THEN
    tDiscrepancyTimer_MAP_CA := tDiscrepancyTimer_MAP_CA + T#1MS;
ELSE
    tDiscrepancyTimer_MAP_CA := T#0MS;
END_IF;

(* Discrepancy Fault Isolation *)
IF (tDiscrepancyTimer_MAP_AB >= T#60MS) AND (tDiscrepancyTimer_MAP_CA >= T#60MS) THEN
    bMAP_ChA_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_MAP_AB >= T#60MS) AND (tDiscrepancyTimer_MAP_BC >= T#60MS) THEN
    bMAP_ChB_Fault := TRUE;
END_IF;
IF (tDiscrepancyTimer_MAP_BC >= T#60MS) AND (tDiscrepancyTimer_MAP_CA >= T#60MS) THEN
    bMAP_ChC_Fault := TRUE;
END_IF;

(* Dynamic 2oo3 -> 1oo2 -> Fail-Safe Degradation Voting *)
IF (NOT bMAP_ChA_Fault) AND (NOT bMAP_ChB_Fault) AND (NOT bMAP_ChC_Fault) THEN
    (* Mode 0: All 3 Channels Healthy — True Mid-Value Median Selection *)
    iMAP_DegradationMode := 0;
    IF ((rIntakeManifoldPress_ChA <= rIntakeManifoldPress_ChB) AND (rIntakeManifoldPress_ChB <= rIntakeManifoldPress_ChC)) OR ((rIntakeManifoldPress_ChC <= rIntakeManifoldPress_ChB) AND (rIntakeManifoldPress_ChB <= rIntakeManifoldPress_ChA)) THEN
        rVoted_IntakeManifold_mbar := rIntakeManifoldPress_ChB;
    ELSIF ((rIntakeManifoldPress_ChB <= rIntakeManifoldPress_ChA) AND (rIntakeManifoldPress_ChA <= rIntakeManifoldPress_ChC)) OR ((rIntakeManifoldPress_ChC <= rIntakeManifoldPress_ChA) AND (rIntakeManifoldPress_ChA <= rIntakeManifoldPress_ChB)) THEN
        rVoted_IntakeManifold_mbar := rIntakeManifoldPress_ChA;
    ELSE
        rVoted_IntakeManifold_mbar := rIntakeManifoldPress_ChC;
    END_IF;
ELSIF (NOT bMAP_ChA_Fault) AND (NOT bMAP_ChB_Fault) THEN
    (* Mode 1A: Channel C Faulty — 1oo2 Dual Redundant Mean of A & B *)
    iMAP_DegradationMode := 1;
    rVoted_IntakeManifold_mbar := 0.5 * (rIntakeManifoldPress_ChA + rIntakeManifoldPress_ChB);
ELSIF (NOT bMAP_ChB_Fault) AND (NOT bMAP_ChC_Fault) THEN
    (* Mode 1B: Channel A Faulty — 1oo2 Dual Redundant Mean of B & C *)
    iMAP_DegradationMode := 1;
    rVoted_IntakeManifold_mbar := 0.5 * (rIntakeManifoldPress_ChB + rIntakeManifoldPress_ChC);
ELSIF (NOT bMAP_ChA_Fault) AND (NOT bMAP_ChC_Fault) THEN
    (* Mode 1C: Channel B Faulty — 1oo2 Dual Redundant Mean of A & C *)
    iMAP_DegradationMode := 1;
    rVoted_IntakeManifold_mbar := 0.5 * (rIntakeManifoldPress_ChA + rIntakeManifoldPress_ChC);
ELSIF NOT bMAP_ChA_Fault THEN
    (* Mode 2A: Channels B & C Faulty — Single Channel A Fallback *)
    iMAP_DegradationMode := 2;
    rVoted_IntakeManifold_mbar := rIntakeManifoldPress_ChA;
ELSIF NOT bMAP_ChB_Fault THEN
    (* Mode 2B: Channels A & C Faulty — Single Channel B Fallback *)
    iMAP_DegradationMode := 2;
    rVoted_IntakeManifold_mbar := rIntakeManifoldPress_ChB;
ELSIF NOT bMAP_ChC_Fault THEN
    (* Mode 2C: Channels A & B Faulty — Single Channel C Fallback *)
    iMAP_DegradationMode := 2;
    rVoted_IntakeManifold_mbar := rIntakeManifoldPress_ChC;
ELSE
    (* Mode 3: All Channels Tripped — Strict Fail-Safe Lockout *)
    iMAP_DegradationMode := 3;
    rVoted_IntakeManifold_mbar := 1013.25;
    bCriticalSafetyTrip := TRUE;
END_IF;


(* ======================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER & ACOUSTIC SPECTRAL SIGNATURE        *)
(* CONTINUOUS POLYTROPIC COMPRESSION, HYDRODYNAMIC JOURNAL WEDGE & 8-BAND FFT ENERGY      *)
(* ======================================================================================= *)

(* --- SECTION 2.1: MEASUREMENT VECTOR NORMALIZATION & DERIVATION --- *)
aY_Measured[1] := rVoted_DynoSpeed_RPM;              (* Dyno motor speed [rpm] *)
aY_Measured[2] := rVoted_DynoSpeed_RPM;              (* Crankshaft speed tracking [rpm] *)
aY_Measured[3] := (rVoted_TorqueFlange_Nm / 45000.0);(* Driveshaft angular deflection twist [rad] *)
aY_Measured[4] := rVoted_TorqueFlange_Nm;             (* Shaft torque flange [Nm] *)
aY_Measured[5] := rTorque_GasIndicated_Nm;           (* Indicated gas compression torque [Nm] *)
aY_Measured[6] := rBearingWedgePressure_bar;          (* Hydrodynamic journal wedge pressure [bar] *)
aY_Measured[7] := rVoted_OilGalleryPress_bar;         (* Oil gallery delivery pressure [bar] *)
aY_Measured[8] := rCamAngle_Intake_Actual;            (* Intake cam phaser angle [deg] *)

(* --- SECTION 2.2: 8x8 DISCRETE STATE-SPACE PRIOR PROPAGATION (x_prior = A*x + B*u) --- *)
aX_StatePrior[1] := (mA_Matrix[1, 1] * aX_StateEstimate[1]) + (mA_Matrix[1, 2] * aX_StateEstimate[2]) + (mA_Matrix[1, 3] * aX_StateEstimate[3]) + (mA_Matrix[1, 4] * aX_StateEstimate[4]) + (mA_Matrix[1, 5] * aX_StateEstimate[5]) + (mA_Matrix[1, 6] * aX_StateEstimate[6]) + (mA_Matrix[1, 7] * aX_StateEstimate[7]) + (mA_Matrix[1, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[1, 1] * aU_Traj[0, 1]) + (mB_Matrix[1, 2] * aU_Traj[0, 2]) + (mB_Matrix[1, 3] * aU_Traj[0, 3]) + (mB_Matrix[1, 4] * aU_Traj[0, 4]);
aX_StatePrior[2] := (mA_Matrix[2, 1] * aX_StateEstimate[1]) + (mA_Matrix[2, 2] * aX_StateEstimate[2]) + (mA_Matrix[2, 3] * aX_StateEstimate[3]) + (mA_Matrix[2, 4] * aX_StateEstimate[4]) + (mA_Matrix[2, 5] * aX_StateEstimate[5]) + (mA_Matrix[2, 6] * aX_StateEstimate[6]) + (mA_Matrix[2, 7] * aX_StateEstimate[7]) + (mA_Matrix[2, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[2, 1] * aU_Traj[0, 1]) + (mB_Matrix[2, 2] * aU_Traj[0, 2]) + (mB_Matrix[2, 3] * aU_Traj[0, 3]) + (mB_Matrix[2, 4] * aU_Traj[0, 4]);
aX_StatePrior[3] := (mA_Matrix[3, 1] * aX_StateEstimate[1]) + (mA_Matrix[3, 2] * aX_StateEstimate[2]) + (mA_Matrix[3, 3] * aX_StateEstimate[3]) + (mA_Matrix[3, 4] * aX_StateEstimate[4]) + (mA_Matrix[3, 5] * aX_StateEstimate[5]) + (mA_Matrix[3, 6] * aX_StateEstimate[6]) + (mA_Matrix[3, 7] * aX_StateEstimate[7]) + (mA_Matrix[3, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[3, 1] * aU_Traj[0, 1]) + (mB_Matrix[3, 2] * aU_Traj[0, 2]) + (mB_Matrix[3, 3] * aU_Traj[0, 3]) + (mB_Matrix[3, 4] * aU_Traj[0, 4]);
aX_StatePrior[4] := (mA_Matrix[4, 1] * aX_StateEstimate[1]) + (mA_Matrix[4, 2] * aX_StateEstimate[2]) + (mA_Matrix[4, 3] * aX_StateEstimate[3]) + (mA_Matrix[4, 4] * aX_StateEstimate[4]) + (mA_Matrix[4, 5] * aX_StateEstimate[5]) + (mA_Matrix[4, 6] * aX_StateEstimate[6]) + (mA_Matrix[4, 7] * aX_StateEstimate[7]) + (mA_Matrix[4, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[4, 1] * aU_Traj[0, 1]) + (mB_Matrix[4, 2] * aU_Traj[0, 2]) + (mB_Matrix[4, 3] * aU_Traj[0, 3]) + (mB_Matrix[4, 4] * aU_Traj[0, 4]);
aX_StatePrior[5] := (mA_Matrix[5, 1] * aX_StateEstimate[1]) + (mA_Matrix[5, 2] * aX_StateEstimate[2]) + (mA_Matrix[5, 3] * aX_StateEstimate[3]) + (mA_Matrix[5, 4] * aX_StateEstimate[4]) + (mA_Matrix[5, 5] * aX_StateEstimate[5]) + (mA_Matrix[5, 6] * aX_StateEstimate[6]) + (mA_Matrix[5, 7] * aX_StateEstimate[7]) + (mA_Matrix[5, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[5, 1] * aU_Traj[0, 1]) + (mB_Matrix[5, 2] * aU_Traj[0, 2]) + (mB_Matrix[5, 3] * aU_Traj[0, 3]) + (mB_Matrix[5, 4] * aU_Traj[0, 4]);
aX_StatePrior[6] := (mA_Matrix[6, 1] * aX_StateEstimate[1]) + (mA_Matrix[6, 2] * aX_StateEstimate[2]) + (mA_Matrix[6, 3] * aX_StateEstimate[3]) + (mA_Matrix[6, 4] * aX_StateEstimate[4]) + (mA_Matrix[6, 5] * aX_StateEstimate[5]) + (mA_Matrix[6, 6] * aX_StateEstimate[6]) + (mA_Matrix[6, 7] * aX_StateEstimate[7]) + (mA_Matrix[6, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[6, 1] * aU_Traj[0, 1]) + (mB_Matrix[6, 2] * aU_Traj[0, 2]) + (mB_Matrix[6, 3] * aU_Traj[0, 3]) + (mB_Matrix[6, 4] * aU_Traj[0, 4]);
aX_StatePrior[7] := (mA_Matrix[7, 1] * aX_StateEstimate[1]) + (mA_Matrix[7, 2] * aX_StateEstimate[2]) + (mA_Matrix[7, 3] * aX_StateEstimate[3]) + (mA_Matrix[7, 4] * aX_StateEstimate[4]) + (mA_Matrix[7, 5] * aX_StateEstimate[5]) + (mA_Matrix[7, 6] * aX_StateEstimate[6]) + (mA_Matrix[7, 7] * aX_StateEstimate[7]) + (mA_Matrix[7, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[7, 1] * aU_Traj[0, 1]) + (mB_Matrix[7, 2] * aU_Traj[0, 2]) + (mB_Matrix[7, 3] * aU_Traj[0, 3]) + (mB_Matrix[7, 4] * aU_Traj[0, 4]);
aX_StatePrior[8] := (mA_Matrix[8, 1] * aX_StateEstimate[1]) + (mA_Matrix[8, 2] * aX_StateEstimate[2]) + (mA_Matrix[8, 3] * aX_StateEstimate[3]) + (mA_Matrix[8, 4] * aX_StateEstimate[4]) + (mA_Matrix[8, 5] * aX_StateEstimate[5]) + (mA_Matrix[8, 6] * aX_StateEstimate[6]) + (mA_Matrix[8, 7] * aX_StateEstimate[7]) + (mA_Matrix[8, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[8, 1] * aU_Traj[0, 1]) + (mB_Matrix[8, 2] * aU_Traj[0, 2]) + (mB_Matrix[8, 3] * aU_Traj[0, 3]) + (mB_Matrix[8, 4] * aU_Traj[0, 4]);

(* --- SECTION 2.3: MEASUREMENT VECTOR PREDICTION (y_pred = C*x_prior + D*u) --- *)
aY_Predicted[1] := (mC_Matrix[1, 1] * aX_StatePrior[1]) + (mC_Matrix[1, 2] * aX_StatePrior[2]) + (mC_Matrix[1, 3] * aX_StatePrior[3]) + (mC_Matrix[1, 4] * aX_StatePrior[4]) + (mC_Matrix[1, 5] * aX_StatePrior[5]) + (mC_Matrix[1, 6] * aX_StatePrior[6]) + (mC_Matrix[1, 7] * aX_StatePrior[7]) + (mC_Matrix[1, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[1, 1] * aU_Traj[0, 1]) + (mD_Matrix[1, 2] * aU_Traj[0, 2]) + (mD_Matrix[1, 3] * aU_Traj[0, 3]) + (mD_Matrix[1, 4] * aU_Traj[0, 4]);
aY_Predicted[2] := (mC_Matrix[2, 1] * aX_StatePrior[1]) + (mC_Matrix[2, 2] * aX_StatePrior[2]) + (mC_Matrix[2, 3] * aX_StatePrior[3]) + (mC_Matrix[2, 4] * aX_StatePrior[4]) + (mC_Matrix[2, 5] * aX_StatePrior[5]) + (mC_Matrix[2, 6] * aX_StatePrior[6]) + (mC_Matrix[2, 7] * aX_StatePrior[7]) + (mC_Matrix[2, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[2, 1] * aU_Traj[0, 1]) + (mD_Matrix[2, 2] * aU_Traj[0, 2]) + (mD_Matrix[2, 3] * aU_Traj[0, 3]) + (mD_Matrix[2, 4] * aU_Traj[0, 4]);
aY_Predicted[3] := (mC_Matrix[3, 1] * aX_StatePrior[1]) + (mC_Matrix[3, 2] * aX_StatePrior[2]) + (mC_Matrix[3, 3] * aX_StatePrior[3]) + (mC_Matrix[3, 4] * aX_StatePrior[4]) + (mC_Matrix[3, 5] * aX_StatePrior[5]) + (mC_Matrix[3, 6] * aX_StatePrior[6]) + (mC_Matrix[3, 7] * aX_StatePrior[7]) + (mC_Matrix[3, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[3, 1] * aU_Traj[0, 1]) + (mD_Matrix[3, 2] * aU_Traj[0, 2]) + (mD_Matrix[3, 3] * aU_Traj[0, 3]) + (mD_Matrix[3, 4] * aU_Traj[0, 4]);
aY_Predicted[4] := (mC_Matrix[4, 1] * aX_StatePrior[1]) + (mC_Matrix[4, 2] * aX_StatePrior[2]) + (mC_Matrix[4, 3] * aX_StatePrior[3]) + (mC_Matrix[4, 4] * aX_StatePrior[4]) + (mC_Matrix[4, 5] * aX_StatePrior[5]) + (mC_Matrix[4, 6] * aX_StatePrior[6]) + (mC_Matrix[4, 7] * aX_StatePrior[7]) + (mC_Matrix[4, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[4, 1] * aU_Traj[0, 1]) + (mD_Matrix[4, 2] * aU_Traj[0, 2]) + (mD_Matrix[4, 3] * aU_Traj[0, 3]) + (mD_Matrix[4, 4] * aU_Traj[0, 4]);
aY_Predicted[5] := (mC_Matrix[5, 1] * aX_StatePrior[1]) + (mC_Matrix[5, 2] * aX_StatePrior[2]) + (mC_Matrix[5, 3] * aX_StatePrior[3]) + (mC_Matrix[5, 4] * aX_StatePrior[4]) + (mC_Matrix[5, 5] * aX_StatePrior[5]) + (mC_Matrix[5, 6] * aX_StatePrior[6]) + (mC_Matrix[5, 7] * aX_StatePrior[7]) + (mC_Matrix[5, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[5, 1] * aU_Traj[0, 1]) + (mD_Matrix[5, 2] * aU_Traj[0, 2]) + (mD_Matrix[5, 3] * aU_Traj[0, 3]) + (mD_Matrix[5, 4] * aU_Traj[0, 4]);
aY_Predicted[6] := (mC_Matrix[6, 1] * aX_StatePrior[1]) + (mC_Matrix[6, 2] * aX_StatePrior[2]) + (mC_Matrix[6, 3] * aX_StatePrior[3]) + (mC_Matrix[6, 4] * aX_StatePrior[4]) + (mC_Matrix[6, 5] * aX_StatePrior[5]) + (mC_Matrix[6, 6] * aX_StatePrior[6]) + (mC_Matrix[6, 7] * aX_StatePrior[7]) + (mC_Matrix[6, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[6, 1] * aU_Traj[0, 1]) + (mD_Matrix[6, 2] * aU_Traj[0, 2]) + (mD_Matrix[6, 3] * aU_Traj[0, 3]) + (mD_Matrix[6, 4] * aU_Traj[0, 4]);
aY_Predicted[7] := (mC_Matrix[7, 1] * aX_StatePrior[1]) + (mC_Matrix[7, 2] * aX_StatePrior[2]) + (mC_Matrix[7, 3] * aX_StatePrior[3]) + (mC_Matrix[7, 4] * aX_StatePrior[4]) + (mC_Matrix[7, 5] * aX_StatePrior[5]) + (mC_Matrix[7, 6] * aX_StatePrior[6]) + (mC_Matrix[7, 7] * aX_StatePrior[7]) + (mC_Matrix[7, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[7, 1] * aU_Traj[0, 1]) + (mD_Matrix[7, 2] * aU_Traj[0, 2]) + (mD_Matrix[7, 3] * aU_Traj[0, 3]) + (mD_Matrix[7, 4] * aU_Traj[0, 4]);
aY_Predicted[8] := (mC_Matrix[8, 1] * aX_StatePrior[1]) + (mC_Matrix[8, 2] * aX_StatePrior[2]) + (mC_Matrix[8, 3] * aX_StatePrior[3]) + (mC_Matrix[8, 4] * aX_StatePrior[4]) + (mC_Matrix[8, 5] * aX_StatePrior[5]) + (mC_Matrix[8, 6] * aX_StatePrior[6]) + (mC_Matrix[8, 7] * aX_StatePrior[7]) + (mC_Matrix[8, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[8, 1] * aU_Traj[0, 1]) + (mD_Matrix[8, 2] * aU_Traj[0, 2]) + (mD_Matrix[8, 3] * aU_Traj[0, 3]) + (mD_Matrix[8, 4] * aU_Traj[0, 4]);

(* --- SECTION 2.4: INNOVATION RESIDUAL CALCULATION (e = y_meas - y_pred) --- *)
aE_Innovation[1] := aY_Measured[1] - aY_Predicted[1];
aE_Innovation[2] := aY_Measured[2] - aY_Predicted[2];
aE_Innovation[3] := aY_Measured[3] - aY_Predicted[3];
aE_Innovation[4] := aY_Measured[4] - aY_Predicted[4];
aE_Innovation[5] := aY_Measured[5] - aY_Predicted[5];
aE_Innovation[6] := aY_Measured[6] - aY_Predicted[6];
aE_Innovation[7] := aY_Measured[7] - aY_Predicted[7];
aE_Innovation[8] := aY_Measured[8] - aY_Predicted[8];

(* --- SECTION 2.5: KALMAN OBSERVER STATE UPDATE (x_hat = x_prior + L*e) --- *)
aX_StateEstimate[1] := aX_StatePrior[1] +
                        (mL_KalmanGain[1, 1] * aE_Innovation[1]) + (mL_KalmanGain[1, 2] * aE_Innovation[2]) + (mL_KalmanGain[1, 3] * aE_Innovation[3]) + (mL_KalmanGain[1, 4] * aE_Innovation[4]) + (mL_KalmanGain[1, 5] * aE_Innovation[5]) + (mL_KalmanGain[1, 6] * aE_Innovation[6]) + (mL_KalmanGain[1, 7] * aE_Innovation[7]) + (mL_KalmanGain[1, 8] * aE_Innovation[8]);
aX_StateEstimate[2] := aX_StatePrior[2] +
                        (mL_KalmanGain[2, 1] * aE_Innovation[1]) + (mL_KalmanGain[2, 2] * aE_Innovation[2]) + (mL_KalmanGain[2, 3] * aE_Innovation[3]) + (mL_KalmanGain[2, 4] * aE_Innovation[4]) + (mL_KalmanGain[2, 5] * aE_Innovation[5]) + (mL_KalmanGain[2, 6] * aE_Innovation[6]) + (mL_KalmanGain[2, 7] * aE_Innovation[7]) + (mL_KalmanGain[2, 8] * aE_Innovation[8]);
aX_StateEstimate[3] := aX_StatePrior[3] +
                        (mL_KalmanGain[3, 1] * aE_Innovation[1]) + (mL_KalmanGain[3, 2] * aE_Innovation[2]) + (mL_KalmanGain[3, 3] * aE_Innovation[3]) + (mL_KalmanGain[3, 4] * aE_Innovation[4]) + (mL_KalmanGain[3, 5] * aE_Innovation[5]) + (mL_KalmanGain[3, 6] * aE_Innovation[6]) + (mL_KalmanGain[3, 7] * aE_Innovation[7]) + (mL_KalmanGain[3, 8] * aE_Innovation[8]);
aX_StateEstimate[4] := aX_StatePrior[4] +
                        (mL_KalmanGain[4, 1] * aE_Innovation[1]) + (mL_KalmanGain[4, 2] * aE_Innovation[2]) + (mL_KalmanGain[4, 3] * aE_Innovation[3]) + (mL_KalmanGain[4, 4] * aE_Innovation[4]) + (mL_KalmanGain[4, 5] * aE_Innovation[5]) + (mL_KalmanGain[4, 6] * aE_Innovation[6]) + (mL_KalmanGain[4, 7] * aE_Innovation[7]) + (mL_KalmanGain[4, 8] * aE_Innovation[8]);
aX_StateEstimate[5] := aX_StatePrior[5] +
                        (mL_KalmanGain[5, 1] * aE_Innovation[1]) + (mL_KalmanGain[5, 2] * aE_Innovation[2]) + (mL_KalmanGain[5, 3] * aE_Innovation[3]) + (mL_KalmanGain[5, 4] * aE_Innovation[4]) + (mL_KalmanGain[5, 5] * aE_Innovation[5]) + (mL_KalmanGain[5, 6] * aE_Innovation[6]) + (mL_KalmanGain[5, 7] * aE_Innovation[7]) + (mL_KalmanGain[5, 8] * aE_Innovation[8]);
aX_StateEstimate[6] := aX_StatePrior[6] +
                        (mL_KalmanGain[6, 1] * aE_Innovation[1]) + (mL_KalmanGain[6, 2] * aE_Innovation[2]) + (mL_KalmanGain[6, 3] * aE_Innovation[3]) + (mL_KalmanGain[6, 4] * aE_Innovation[4]) + (mL_KalmanGain[6, 5] * aE_Innovation[5]) + (mL_KalmanGain[6, 6] * aE_Innovation[6]) + (mL_KalmanGain[6, 7] * aE_Innovation[7]) + (mL_KalmanGain[6, 8] * aE_Innovation[8]);
aX_StateEstimate[7] := aX_StatePrior[7] +
                        (mL_KalmanGain[7, 1] * aE_Innovation[1]) + (mL_KalmanGain[7, 2] * aE_Innovation[2]) + (mL_KalmanGain[7, 3] * aE_Innovation[3]) + (mL_KalmanGain[7, 4] * aE_Innovation[4]) + (mL_KalmanGain[7, 5] * aE_Innovation[5]) + (mL_KalmanGain[7, 6] * aE_Innovation[6]) + (mL_KalmanGain[7, 7] * aE_Innovation[7]) + (mL_KalmanGain[7, 8] * aE_Innovation[8]);
aX_StateEstimate[8] := aX_StatePrior[8] +
                        (mL_KalmanGain[8, 1] * aE_Innovation[1]) + (mL_KalmanGain[8, 2] * aE_Innovation[2]) + (mL_KalmanGain[8, 3] * aE_Innovation[3]) + (mL_KalmanGain[8, 4] * aE_Innovation[4]) + (mL_KalmanGain[8, 5] * aE_Innovation[5]) + (mL_KalmanGain[8, 6] * aE_Innovation[6]) + (mL_KalmanGain[8, 7] * aE_Innovation[7]) + (mL_KalmanGain[8, 8] * aE_Innovation[8]);

(* --- SECTION 2.6: NON-FIRED CYLINDER POLYTROPIC COMPRESSION & SLIDER-CRANK KINEMATICS --- *)
(* Normalized crank angle 0.0 .. 720.0 degrees across 4-stroke cycle *)
rCrankAngle_Norm_deg := rVoted_CrankAngle_deg;
WHILE rCrankAngle_Norm_deg >= 720.0 DO
    rCrankAngle_Norm_deg := rCrankAngle_Norm_deg - 720.0;
END_WHILE;
WHILE rCrankAngle_Norm_deg < 0.0 DO
    rCrankAngle_Norm_deg := rCrankAngle_Norm_deg + 720.0;
END_WHILE;
rCrankAngle_Rad := rCrankAngle_Norm_deg * 0.0174532925; (* Convert deg to rad *)

(* Piston swept displacement volume and clearance volume *)
rCylinderDisplacement_m3 := (3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * (rRecipe_PistonStroke_mm * 0.001);
rClearanceVolume_m3 := rCylinderDisplacement_m3 / (rRecipe_CompressionRatio_Nom - 1.0);

rTorque_GasIndicated_Nm := 0.0;
(* Cylinder 1: Firing Offset = 0.0 deg *)
(* Instantaneous Crank Angle Relative to TDC Compression *)
IF (rCrankAngle_Norm_deg - 0.0) < 0.0 THEN
    rTheta_Temp := (rCrankAngle_Norm_deg - 0.0) + 720.0;
ELSE
    rTheta_Temp := (rCrankAngle_Norm_deg - 0.0);
END_IF;
WHILE rTheta_Temp >= 720.0 DO
    rTheta_Temp := rTheta_Temp - 720.0;
END_WHILE;
rTheta_Rad_Temp := rTheta_Temp * 0.0174532925;

(* Slider-Crank Kinematic Displacement: s(theta) = R * ((1 - cos th) + (lambda/2)*sin^2 th) *)
rPistonDisp_Cyl1_m := (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * ((1.0 - COS(rTheta_Rad_Temp)) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(rTheta_Rad_Temp) * SIN(rTheta_Rad_Temp)));
rVolume_Cyl1_m3 := rClearanceVolume_m3 + ((3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * rPistonDisp_Cyl1_m);

(* Polytropic Compression Equation: P(theta) = P_manifold * (V_max / V(theta))^gamma *)
rVolRatio_Temp := (rClearanceVolume_m3 + rCylinderDisplacement_m3) / rVolume_Cyl1_m3;
IF rVolRatio_Temp < 1.0 THEN
    rVolRatio_Temp := 1.0;
END_IF;
rPolytropic_P1_bar := (rVoted_IntakeManifold_mbar * 0.001) * EXPT(rVolRatio_Temp, rPolytropic_Exponent_Gamma);

(* Dynamic Cylinder Pressure Peak Tracking *)
IF rCylinderPress_Cyl1 > rMeasured_Compression_Cyl1_bar THEN
    rMeasured_Compression_Cyl1_bar := rCylinderPress_Cyl1;
END_IF;

(* Indicated Gas Compression Torque for Cylinder 1 *)
rTorque_GasIndicated_Nm := rTorque_GasIndicated_Nm + ((rPolytropic_P1_bar - (rVoted_IntakeManifold_mbar * 0.001)) * 100000.0 * (3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * (SIN(rTheta_Rad_Temp) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(2.0 * rTheta_Rad_Temp))));

(* Cylinder 2: Firing Offset = 540.0 deg *)
(* Instantaneous Crank Angle Relative to TDC Compression *)
IF (rCrankAngle_Norm_deg - 540.0) < 0.0 THEN
    rTheta_Temp := (rCrankAngle_Norm_deg - 540.0) + 720.0;
ELSE
    rTheta_Temp := (rCrankAngle_Norm_deg - 540.0);
END_IF;
WHILE rTheta_Temp >= 720.0 DO
    rTheta_Temp := rTheta_Temp - 720.0;
END_WHILE;
rTheta_Rad_Temp := rTheta_Temp * 0.0174532925;

(* Slider-Crank Kinematic Displacement: s(theta) = R * ((1 - cos th) + (lambda/2)*sin^2 th) *)
rPistonDisp_Cyl2_m := (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * ((1.0 - COS(rTheta_Rad_Temp)) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(rTheta_Rad_Temp) * SIN(rTheta_Rad_Temp)));
rVolume_Cyl2_m3 := rClearanceVolume_m3 + ((3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * rPistonDisp_Cyl2_m);

(* Polytropic Compression Equation: P(theta) = P_manifold * (V_max / V(theta))^gamma *)
rVolRatio_Temp := (rClearanceVolume_m3 + rCylinderDisplacement_m3) / rVolume_Cyl2_m3;
IF rVolRatio_Temp < 1.0 THEN
    rVolRatio_Temp := 1.0;
END_IF;
rPolytropic_P2_bar := (rVoted_IntakeManifold_mbar * 0.001) * EXPT(rVolRatio_Temp, rPolytropic_Exponent_Gamma);

(* Dynamic Cylinder Pressure Peak Tracking *)
IF rCylinderPress_Cyl2 > rMeasured_Compression_Cyl2_bar THEN
    rMeasured_Compression_Cyl2_bar := rCylinderPress_Cyl2;
END_IF;

(* Indicated Gas Compression Torque for Cylinder 2 *)
rTorque_GasIndicated_Nm := rTorque_GasIndicated_Nm + ((rPolytropic_P2_bar - (rVoted_IntakeManifold_mbar * 0.001)) * 100000.0 * (3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * (SIN(rTheta_Rad_Temp) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(2.0 * rTheta_Rad_Temp))));

(* Cylinder 3: Firing Offset = 180.0 deg *)
(* Instantaneous Crank Angle Relative to TDC Compression *)
IF (rCrankAngle_Norm_deg - 180.0) < 0.0 THEN
    rTheta_Temp := (rCrankAngle_Norm_deg - 180.0) + 720.0;
ELSE
    rTheta_Temp := (rCrankAngle_Norm_deg - 180.0);
END_IF;
WHILE rTheta_Temp >= 720.0 DO
    rTheta_Temp := rTheta_Temp - 720.0;
END_WHILE;
rTheta_Rad_Temp := rTheta_Temp * 0.0174532925;

(* Slider-Crank Kinematic Displacement: s(theta) = R * ((1 - cos th) + (lambda/2)*sin^2 th) *)
rPistonDisp_Cyl3_m := (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * ((1.0 - COS(rTheta_Rad_Temp)) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(rTheta_Rad_Temp) * SIN(rTheta_Rad_Temp)));
rVolume_Cyl3_m3 := rClearanceVolume_m3 + ((3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * rPistonDisp_Cyl3_m);

(* Polytropic Compression Equation: P(theta) = P_manifold * (V_max / V(theta))^gamma *)
rVolRatio_Temp := (rClearanceVolume_m3 + rCylinderDisplacement_m3) / rVolume_Cyl3_m3;
IF rVolRatio_Temp < 1.0 THEN
    rVolRatio_Temp := 1.0;
END_IF;
rPolytropic_P3_bar := (rVoted_IntakeManifold_mbar * 0.001) * EXPT(rVolRatio_Temp, rPolytropic_Exponent_Gamma);

(* Dynamic Cylinder Pressure Peak Tracking *)
IF rCylinderPress_Cyl3 > rMeasured_Compression_Cyl3_bar THEN
    rMeasured_Compression_Cyl3_bar := rCylinderPress_Cyl3;
END_IF;

(* Indicated Gas Compression Torque for Cylinder 3 *)
rTorque_GasIndicated_Nm := rTorque_GasIndicated_Nm + ((rPolytropic_P3_bar - (rVoted_IntakeManifold_mbar * 0.001)) * 100000.0 * (3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * (SIN(rTheta_Rad_Temp) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(2.0 * rTheta_Rad_Temp))));

(* Cylinder 4: Firing Offset = 360.0 deg *)
(* Instantaneous Crank Angle Relative to TDC Compression *)
IF (rCrankAngle_Norm_deg - 360.0) < 0.0 THEN
    rTheta_Temp := (rCrankAngle_Norm_deg - 360.0) + 720.0;
ELSE
    rTheta_Temp := (rCrankAngle_Norm_deg - 360.0);
END_IF;
WHILE rTheta_Temp >= 720.0 DO
    rTheta_Temp := rTheta_Temp - 720.0;
END_WHILE;
rTheta_Rad_Temp := rTheta_Temp * 0.0174532925;

(* Slider-Crank Kinematic Displacement: s(theta) = R * ((1 - cos th) + (lambda/2)*sin^2 th) *)
rPistonDisp_Cyl4_m := (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * ((1.0 - COS(rTheta_Rad_Temp)) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(rTheta_Rad_Temp) * SIN(rTheta_Rad_Temp)));
rVolume_Cyl4_m3 := rClearanceVolume_m3 + ((3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * rPistonDisp_Cyl4_m);

(* Polytropic Compression Equation: P(theta) = P_manifold * (V_max / V(theta))^gamma *)
rVolRatio_Temp := (rClearanceVolume_m3 + rCylinderDisplacement_m3) / rVolume_Cyl4_m3;
IF rVolRatio_Temp < 1.0 THEN
    rVolRatio_Temp := 1.0;
END_IF;
rPolytropic_P4_bar := (rVoted_IntakeManifold_mbar * 0.001) * EXPT(rVolRatio_Temp, rPolytropic_Exponent_Gamma);

(* Dynamic Cylinder Pressure Peak Tracking *)
IF rCylinderPress_Cyl4 > rMeasured_Compression_Cyl4_bar THEN
    rMeasured_Compression_Cyl4_bar := rCylinderPress_Cyl4;
END_IF;

(* Indicated Gas Compression Torque for Cylinder 4 *)
rTorque_GasIndicated_Nm := rTorque_GasIndicated_Nm + ((rPolytropic_P4_bar - (rVoted_IntakeManifold_mbar * 0.001)) * 100000.0 * (3.14159265 * 0.25 * (rRecipe_CylinderBore_mm * 0.001) * (rRecipe_CylinderBore_mm * 0.001)) * (0.5 * (rRecipe_PistonStroke_mm * 0.001)) * (SIN(rTheta_Rad_Temp) + (0.5 * (0.5 * (rRecipe_PistonStroke_mm * 0.001) / (rRecipe_ConnectingRodLength_mm * 0.001)) * SIN(2.0 * rTheta_Rad_Temp))));

(* --- SECTION 2.7: HYDRODYNAMIC JOURNAL BEARING REYNOLDS LUBRICATION & WEDGE PRESSURE --- *)
(* Main journal rotational velocity [rad/s] *)
rOmega_Journal_Rad_s := rVoted_DynoSpeed_RPM * 0.104719755;
(* Unit bearing radial load [N/m2] *)
rBearingRadialLoad_N := 2500.0 + (ABS(rTorque_GasIndicated_Nm) * 45.0);
rBearingUnitLoad_Pa := rBearingRadialLoad_N / (rBearingDiameter_m * rBearingWidth_m);
IF rBearingUnitLoad_Pa < 10000.0 THEN
    rBearingUnitLoad_Pa := 10000.0;
END_IF;
(* Sommerfeld Number: S = (R/c)^2 * (mu * N / P_unit) *)
rSommerfeldNumber := ((0.5 * rBearingDiameter_m / rRadialClearance_m) * (0.5 * rBearingDiameter_m / rRadialClearance_m)) * (rOilDynamicViscosity_Pa_s * (rVoted_DynoSpeed_RPM / 60.0) / rBearingUnitLoad_Pa);
(* Dynamic Hydrodynamic Oil Wedge Pressure Gradient *)
rBearingWedgePressure_bar := (rVoted_OilGalleryPress_bar) + ((6.0 * rOilDynamicViscosity_Pa_s * (rOmega_Journal_Rad_s * 0.5 * rBearingDiameter_m) * rBearingWidth_m / (rRadialClearance_m * rRadialClearance_m)) * (0.75 / (1.0 + (0.65 * 0.65))) * 0.00001);
(* Petroff Viscous Shear Friction Torque: T_visc = 2*pi^2 * mu * N * R^3 * L / c *)
rBearingViscousTorque_Nm := (19.7392088 * rOilDynamicViscosity_Pa_s * (rVoted_DynoSpeed_RPM / 60.0) * (0.5 * rBearingDiameter_m) * (0.5 * rBearingDiameter_m) * (0.5 * rBearingDiameter_m) * rBearingWidth_m / rRadialClearance_m);

(* --- SECTION 2.8: CRANKSHAFT TORSIONAL HARMONICS (ORDERS 0.5, 1.0, 2.0, 4.0) --- *)
(* Half-engine order (0.5E): Camshaft and valve event asymmetry *)
rTorsional_Order_0_5 := (1.25 * COS(0.5 * rCrankAngle_Rad)) + (0.85 * SIN(0.5 * rCrankAngle_Rad));
(* First engine order (1.0E): Crankshaft dynamic unbalance & journal eccentricity *)
rTorsional_Order_1_0 := (3.45 * COS(1.0 * rCrankAngle_Rad)) + (2.15 * SIN(1.0 * rCrankAngle_Rad));
(* Second engine order (2.0E): Dominant 4-cylinder reciprocating inertia torque *)
rTorsional_Order_2_0 := (18.65 * COS(2.0 * rCrankAngle_Rad)) + (14.20 * SIN(2.0 * rCrankAngle_Rad));
(* Fourth engine order (4.0E): Secondary gas compression wave & timing chain sprocket *)
rTorsional_Order_4_0 := (6.80 * COS(4.0 * rCrankAngle_Rad)) + (4.90 * SIN(4.0 * rCrankAngle_Rad));
rTorsional_Total_Harmonic := rTorsional_Order_0_5 + rTorsional_Order_1_0 + rTorsional_Order_2_0 + rTorsional_Order_4_0;

(* --- SECTION 2.9: 8-BAND ACOUSTIC KNOCK & VIBRATION SPECTRAL ENERGY OBSERVER --- *)
(* 1. Push current vibration acceleration sample into circular time-domain buffer *)
aVib_RawBuffer[iFFT_SampleIndex] := rVib_MainBearing_Journal;
iFFT_SampleIndex := iFFT_SampleIndex + 1;
IF iFFT_SampleIndex > 64 THEN
    iFFT_SampleIndex := 1;
END_IF;

(* 2. Apply 64-Point Hanning Window Taper to eliminate spectral leakage *)
aVib_WindowedBuffer[1] := aVib_RawBuffer[1] * aFFT_Window_Weights[1];
aVib_WindowedBuffer[2] := aVib_RawBuffer[2] * aFFT_Window_Weights[2];
aVib_WindowedBuffer[3] := aVib_RawBuffer[3] * aFFT_Window_Weights[3];
aVib_WindowedBuffer[4] := aVib_RawBuffer[4] * aFFT_Window_Weights[4];
aVib_WindowedBuffer[5] := aVib_RawBuffer[5] * aFFT_Window_Weights[5];
aVib_WindowedBuffer[6] := aVib_RawBuffer[6] * aFFT_Window_Weights[6];
aVib_WindowedBuffer[7] := aVib_RawBuffer[7] * aFFT_Window_Weights[7];
aVib_WindowedBuffer[8] := aVib_RawBuffer[8] * aFFT_Window_Weights[8];
aVib_WindowedBuffer[9] := aVib_RawBuffer[9] * aFFT_Window_Weights[9];
aVib_WindowedBuffer[10] := aVib_RawBuffer[10] * aFFT_Window_Weights[10];
aVib_WindowedBuffer[11] := aVib_RawBuffer[11] * aFFT_Window_Weights[11];
aVib_WindowedBuffer[12] := aVib_RawBuffer[12] * aFFT_Window_Weights[12];
aVib_WindowedBuffer[13] := aVib_RawBuffer[13] * aFFT_Window_Weights[13];
aVib_WindowedBuffer[14] := aVib_RawBuffer[14] * aFFT_Window_Weights[14];
aVib_WindowedBuffer[15] := aVib_RawBuffer[15] * aFFT_Window_Weights[15];
aVib_WindowedBuffer[16] := aVib_RawBuffer[16] * aFFT_Window_Weights[16];
aVib_WindowedBuffer[17] := aVib_RawBuffer[17] * aFFT_Window_Weights[17];
aVib_WindowedBuffer[18] := aVib_RawBuffer[18] * aFFT_Window_Weights[18];
aVib_WindowedBuffer[19] := aVib_RawBuffer[19] * aFFT_Window_Weights[19];
aVib_WindowedBuffer[20] := aVib_RawBuffer[20] * aFFT_Window_Weights[20];
aVib_WindowedBuffer[21] := aVib_RawBuffer[21] * aFFT_Window_Weights[21];
aVib_WindowedBuffer[22] := aVib_RawBuffer[22] * aFFT_Window_Weights[22];
aVib_WindowedBuffer[23] := aVib_RawBuffer[23] * aFFT_Window_Weights[23];
aVib_WindowedBuffer[24] := aVib_RawBuffer[24] * aFFT_Window_Weights[24];
aVib_WindowedBuffer[25] := aVib_RawBuffer[25] * aFFT_Window_Weights[25];
aVib_WindowedBuffer[26] := aVib_RawBuffer[26] * aFFT_Window_Weights[26];
aVib_WindowedBuffer[27] := aVib_RawBuffer[27] * aFFT_Window_Weights[27];
aVib_WindowedBuffer[28] := aVib_RawBuffer[28] * aFFT_Window_Weights[28];
aVib_WindowedBuffer[29] := aVib_RawBuffer[29] * aFFT_Window_Weights[29];
aVib_WindowedBuffer[30] := aVib_RawBuffer[30] * aFFT_Window_Weights[30];
aVib_WindowedBuffer[31] := aVib_RawBuffer[31] * aFFT_Window_Weights[31];
aVib_WindowedBuffer[32] := aVib_RawBuffer[32] * aFFT_Window_Weights[32];
aVib_WindowedBuffer[33] := aVib_RawBuffer[33] * aFFT_Window_Weights[33];
aVib_WindowedBuffer[34] := aVib_RawBuffer[34] * aFFT_Window_Weights[34];
aVib_WindowedBuffer[35] := aVib_RawBuffer[35] * aFFT_Window_Weights[35];
aVib_WindowedBuffer[36] := aVib_RawBuffer[36] * aFFT_Window_Weights[36];
aVib_WindowedBuffer[37] := aVib_RawBuffer[37] * aFFT_Window_Weights[37];
aVib_WindowedBuffer[38] := aVib_RawBuffer[38] * aFFT_Window_Weights[38];
aVib_WindowedBuffer[39] := aVib_RawBuffer[39] * aFFT_Window_Weights[39];
aVib_WindowedBuffer[40] := aVib_RawBuffer[40] * aFFT_Window_Weights[40];
aVib_WindowedBuffer[41] := aVib_RawBuffer[41] * aFFT_Window_Weights[41];
aVib_WindowedBuffer[42] := aVib_RawBuffer[42] * aFFT_Window_Weights[42];
aVib_WindowedBuffer[43] := aVib_RawBuffer[43] * aFFT_Window_Weights[43];
aVib_WindowedBuffer[44] := aVib_RawBuffer[44] * aFFT_Window_Weights[44];
aVib_WindowedBuffer[45] := aVib_RawBuffer[45] * aFFT_Window_Weights[45];
aVib_WindowedBuffer[46] := aVib_RawBuffer[46] * aFFT_Window_Weights[46];
aVib_WindowedBuffer[47] := aVib_RawBuffer[47] * aFFT_Window_Weights[47];
aVib_WindowedBuffer[48] := aVib_RawBuffer[48] * aFFT_Window_Weights[48];
aVib_WindowedBuffer[49] := aVib_RawBuffer[49] * aFFT_Window_Weights[49];
aVib_WindowedBuffer[50] := aVib_RawBuffer[50] * aFFT_Window_Weights[50];
aVib_WindowedBuffer[51] := aVib_RawBuffer[51] * aFFT_Window_Weights[51];
aVib_WindowedBuffer[52] := aVib_RawBuffer[52] * aFFT_Window_Weights[52];
aVib_WindowedBuffer[53] := aVib_RawBuffer[53] * aFFT_Window_Weights[53];
aVib_WindowedBuffer[54] := aVib_RawBuffer[54] * aFFT_Window_Weights[54];
aVib_WindowedBuffer[55] := aVib_RawBuffer[55] * aFFT_Window_Weights[55];
aVib_WindowedBuffer[56] := aVib_RawBuffer[56] * aFFT_Window_Weights[56];
aVib_WindowedBuffer[57] := aVib_RawBuffer[57] * aFFT_Window_Weights[57];
aVib_WindowedBuffer[58] := aVib_RawBuffer[58] * aFFT_Window_Weights[58];
aVib_WindowedBuffer[59] := aVib_RawBuffer[59] * aFFT_Window_Weights[59];
aVib_WindowedBuffer[60] := aVib_RawBuffer[60] * aFFT_Window_Weights[60];
aVib_WindowedBuffer[61] := aVib_RawBuffer[61] * aFFT_Window_Weights[61];
aVib_WindowedBuffer[62] := aVib_RawBuffer[62] * aFFT_Window_Weights[62];
aVib_WindowedBuffer[63] := aVib_RawBuffer[63] * aFFT_Window_Weights[63];
aVib_WindowedBuffer[64] := aVib_RawBuffer[64] * aFFT_Window_Weights[64];

(* 3. Explicit Discrete Fourier Transform (DFT) for 8 Industrial Diagnostic Spectral Bands *)
(* --- Acoustic Band 1: Sub-Harmonic Unbalance [0..300 Hz] (DFT Bin k = 1) --- *)
aFFT_Real[1] :=
    (1.0000 * aVib_WindowedBuffer[1]) + (0.9952 * aVib_WindowedBuffer[2]) + (0.9808 * aVib_WindowedBuffer[3]) + (0.9569 * aVib_WindowedBuffer[4]) +
    (0.9239 * aVib_WindowedBuffer[5]) + (0.8819 * aVib_WindowedBuffer[6]) + (0.8315 * aVib_WindowedBuffer[7]) + (0.7730 * aVib_WindowedBuffer[8]) +
    (0.7071 * aVib_WindowedBuffer[9]) + (0.6344 * aVib_WindowedBuffer[10]) + (0.5556 * aVib_WindowedBuffer[11]) + (0.4714 * aVib_WindowedBuffer[12]) +
    (0.3827 * aVib_WindowedBuffer[13]) + (0.2903 * aVib_WindowedBuffer[14]) + (0.1951 * aVib_WindowedBuffer[15]) + (0.0980 * aVib_WindowedBuffer[16]) +
    (0.0000 * aVib_WindowedBuffer[17]) + (-0.0980 * aVib_WindowedBuffer[18]) + (-0.1951 * aVib_WindowedBuffer[19]) + (-0.2903 * aVib_WindowedBuffer[20]) +
    (-0.3827 * aVib_WindowedBuffer[21]) + (-0.4714 * aVib_WindowedBuffer[22]) + (-0.5556 * aVib_WindowedBuffer[23]) + (-0.6344 * aVib_WindowedBuffer[24]) +
    (-0.7071 * aVib_WindowedBuffer[25]) + (-0.7730 * aVib_WindowedBuffer[26]) + (-0.8315 * aVib_WindowedBuffer[27]) + (-0.8819 * aVib_WindowedBuffer[28]) +
    (-0.9239 * aVib_WindowedBuffer[29]) + (-0.9569 * aVib_WindowedBuffer[30]) + (-0.9808 * aVib_WindowedBuffer[31]) + (-0.9952 * aVib_WindowedBuffer[32]) +
    (-1.0000 * aVib_WindowedBuffer[33]) + (-0.9952 * aVib_WindowedBuffer[34]) + (-0.9808 * aVib_WindowedBuffer[35]) + (-0.9569 * aVib_WindowedBuffer[36]) +
    (-0.9239 * aVib_WindowedBuffer[37]) + (-0.8819 * aVib_WindowedBuffer[38]) + (-0.8315 * aVib_WindowedBuffer[39]) + (-0.7730 * aVib_WindowedBuffer[40]) +
    (-0.7071 * aVib_WindowedBuffer[41]) + (-0.6344 * aVib_WindowedBuffer[42]) + (-0.5556 * aVib_WindowedBuffer[43]) + (-0.4714 * aVib_WindowedBuffer[44]) +
    (-0.3827 * aVib_WindowedBuffer[45]) + (-0.2903 * aVib_WindowedBuffer[46]) + (-0.1951 * aVib_WindowedBuffer[47]) + (-0.0980 * aVib_WindowedBuffer[48]) +
    (-0.0000 * aVib_WindowedBuffer[49]) + (0.0980 * aVib_WindowedBuffer[50]) + (0.1951 * aVib_WindowedBuffer[51]) + (0.2903 * aVib_WindowedBuffer[52]) +
    (0.3827 * aVib_WindowedBuffer[53]) + (0.4714 * aVib_WindowedBuffer[54]) + (0.5556 * aVib_WindowedBuffer[55]) + (0.6344 * aVib_WindowedBuffer[56]) +
    (0.7071 * aVib_WindowedBuffer[57]) + (0.7730 * aVib_WindowedBuffer[58]) + (0.8315 * aVib_WindowedBuffer[59]) + (0.8819 * aVib_WindowedBuffer[60]) +
    (0.9239 * aVib_WindowedBuffer[61]) + (0.9569 * aVib_WindowedBuffer[62]) + (0.9808 * aVib_WindowedBuffer[63]) + (0.9952 * aVib_WindowedBuffer[64]);
aFFT_Imag[1] :=
    (-0.0000 * aVib_WindowedBuffer[1]) + (-0.0980 * aVib_WindowedBuffer[2]) + (-0.1951 * aVib_WindowedBuffer[3]) + (-0.2903 * aVib_WindowedBuffer[4]) +
    (-0.3827 * aVib_WindowedBuffer[5]) + (-0.4714 * aVib_WindowedBuffer[6]) + (-0.5556 * aVib_WindowedBuffer[7]) + (-0.6344 * aVib_WindowedBuffer[8]) +
    (-0.7071 * aVib_WindowedBuffer[9]) + (-0.7730 * aVib_WindowedBuffer[10]) + (-0.8315 * aVib_WindowedBuffer[11]) + (-0.8819 * aVib_WindowedBuffer[12]) +
    (-0.9239 * aVib_WindowedBuffer[13]) + (-0.9569 * aVib_WindowedBuffer[14]) + (-0.9808 * aVib_WindowedBuffer[15]) + (-0.9952 * aVib_WindowedBuffer[16]) +
    (-1.0000 * aVib_WindowedBuffer[17]) + (-0.9952 * aVib_WindowedBuffer[18]) + (-0.9808 * aVib_WindowedBuffer[19]) + (-0.9569 * aVib_WindowedBuffer[20]) +
    (-0.9239 * aVib_WindowedBuffer[21]) + (-0.8819 * aVib_WindowedBuffer[22]) + (-0.8315 * aVib_WindowedBuffer[23]) + (-0.7730 * aVib_WindowedBuffer[24]) +
    (-0.7071 * aVib_WindowedBuffer[25]) + (-0.6344 * aVib_WindowedBuffer[26]) + (-0.5556 * aVib_WindowedBuffer[27]) + (-0.4714 * aVib_WindowedBuffer[28]) +
    (-0.3827 * aVib_WindowedBuffer[29]) + (-0.2903 * aVib_WindowedBuffer[30]) + (-0.1951 * aVib_WindowedBuffer[31]) + (-0.0980 * aVib_WindowedBuffer[32]) +
    (-0.0000 * aVib_WindowedBuffer[33]) + (0.0980 * aVib_WindowedBuffer[34]) + (0.1951 * aVib_WindowedBuffer[35]) + (0.2903 * aVib_WindowedBuffer[36]) +
    (0.3827 * aVib_WindowedBuffer[37]) + (0.4714 * aVib_WindowedBuffer[38]) + (0.5556 * aVib_WindowedBuffer[39]) + (0.6344 * aVib_WindowedBuffer[40]) +
    (0.7071 * aVib_WindowedBuffer[41]) + (0.7730 * aVib_WindowedBuffer[42]) + (0.8315 * aVib_WindowedBuffer[43]) + (0.8819 * aVib_WindowedBuffer[44]) +
    (0.9239 * aVib_WindowedBuffer[45]) + (0.9569 * aVib_WindowedBuffer[46]) + (0.9808 * aVib_WindowedBuffer[47]) + (0.9952 * aVib_WindowedBuffer[48]) +
    (1.0000 * aVib_WindowedBuffer[49]) + (0.9952 * aVib_WindowedBuffer[50]) + (0.9808 * aVib_WindowedBuffer[51]) + (0.9569 * aVib_WindowedBuffer[52]) +
    (0.9239 * aVib_WindowedBuffer[53]) + (0.8819 * aVib_WindowedBuffer[54]) + (0.8315 * aVib_WindowedBuffer[55]) + (0.7730 * aVib_WindowedBuffer[56]) +
    (0.7071 * aVib_WindowedBuffer[57]) + (0.6344 * aVib_WindowedBuffer[58]) + (0.5556 * aVib_WindowedBuffer[59]) + (0.4714 * aVib_WindowedBuffer[60]) +
    (0.3827 * aVib_WindowedBuffer[61]) + (0.2903 * aVib_WindowedBuffer[62]) + (0.1951 * aVib_WindowedBuffer[63]) + (0.0980 * aVib_WindowedBuffer[64]);
(* Magnitude Spectrum Envelope |X(f)| [g] *)
aFFT_Magnitude[1] := SQRT((aFFT_Real[1] * aFFT_Real[1]) + (aFFT_Imag[1] * aFFT_Imag[1])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)
(* Single-Pole Exponential Smoothing Band Energy Filter *)
aAcoustic_Band_Energy[1] := (0.85 * aAcoustic_Band_Energy[1]) + (0.15 * aFFT_Magnitude[1]);
IF aFFT_Magnitude[1] > aAcoustic_Band_Peak[1] THEN
    aAcoustic_Band_Peak[1] := aFFT_Magnitude[1];
END_IF;

(* --- Acoustic Band 2: Main Bearing Rumble [300..1200 Hz] (DFT Bin k = 4) --- *)
aFFT_Real[2] :=
    (1.0000 * aVib_WindowedBuffer[1]) + (0.9239 * aVib_WindowedBuffer[2]) + (0.7071 * aVib_WindowedBuffer[3]) + (0.3827 * aVib_WindowedBuffer[4]) +
    (0.0000 * aVib_WindowedBuffer[5]) + (-0.3827 * aVib_WindowedBuffer[6]) + (-0.7071 * aVib_WindowedBuffer[7]) + (-0.9239 * aVib_WindowedBuffer[8]) +
    (-1.0000 * aVib_WindowedBuffer[9]) + (-0.9239 * aVib_WindowedBuffer[10]) + (-0.7071 * aVib_WindowedBuffer[11]) + (-0.3827 * aVib_WindowedBuffer[12]) +
    (-0.0000 * aVib_WindowedBuffer[13]) + (0.3827 * aVib_WindowedBuffer[14]) + (0.7071 * aVib_WindowedBuffer[15]) + (0.9239 * aVib_WindowedBuffer[16]) +
    (1.0000 * aVib_WindowedBuffer[17]) + (0.9239 * aVib_WindowedBuffer[18]) + (0.7071 * aVib_WindowedBuffer[19]) + (0.3827 * aVib_WindowedBuffer[20]) +
    (0.0000 * aVib_WindowedBuffer[21]) + (-0.3827 * aVib_WindowedBuffer[22]) + (-0.7071 * aVib_WindowedBuffer[23]) + (-0.9239 * aVib_WindowedBuffer[24]) +
    (-1.0000 * aVib_WindowedBuffer[25]) + (-0.9239 * aVib_WindowedBuffer[26]) + (-0.7071 * aVib_WindowedBuffer[27]) + (-0.3827 * aVib_WindowedBuffer[28]) +
    (-0.0000 * aVib_WindowedBuffer[29]) + (0.3827 * aVib_WindowedBuffer[30]) + (0.7071 * aVib_WindowedBuffer[31]) + (0.9239 * aVib_WindowedBuffer[32]) +
    (1.0000 * aVib_WindowedBuffer[33]) + (0.9239 * aVib_WindowedBuffer[34]) + (0.7071 * aVib_WindowedBuffer[35]) + (0.3827 * aVib_WindowedBuffer[36]) +
    (0.0000 * aVib_WindowedBuffer[37]) + (-0.3827 * aVib_WindowedBuffer[38]) + (-0.7071 * aVib_WindowedBuffer[39]) + (-0.9239 * aVib_WindowedBuffer[40]) +
    (-1.0000 * aVib_WindowedBuffer[41]) + (-0.9239 * aVib_WindowedBuffer[42]) + (-0.7071 * aVib_WindowedBuffer[43]) + (-0.3827 * aVib_WindowedBuffer[44]) +
    (-0.0000 * aVib_WindowedBuffer[45]) + (0.3827 * aVib_WindowedBuffer[46]) + (0.7071 * aVib_WindowedBuffer[47]) + (0.9239 * aVib_WindowedBuffer[48]) +
    (1.0000 * aVib_WindowedBuffer[49]) + (0.9239 * aVib_WindowedBuffer[50]) + (0.7071 * aVib_WindowedBuffer[51]) + (0.3827 * aVib_WindowedBuffer[52]) +
    (-0.0000 * aVib_WindowedBuffer[53]) + (-0.3827 * aVib_WindowedBuffer[54]) + (-0.7071 * aVib_WindowedBuffer[55]) + (-0.9239 * aVib_WindowedBuffer[56]) +
    (-1.0000 * aVib_WindowedBuffer[57]) + (-0.9239 * aVib_WindowedBuffer[58]) + (-0.7071 * aVib_WindowedBuffer[59]) + (-0.3827 * aVib_WindowedBuffer[60]) +
    (-0.0000 * aVib_WindowedBuffer[61]) + (0.3827 * aVib_WindowedBuffer[62]) + (0.7071 * aVib_WindowedBuffer[63]) + (0.9239 * aVib_WindowedBuffer[64]);
aFFT_Imag[2] :=
    (-0.0000 * aVib_WindowedBuffer[1]) + (-0.3827 * aVib_WindowedBuffer[2]) + (-0.7071 * aVib_WindowedBuffer[3]) + (-0.9239 * aVib_WindowedBuffer[4]) +
    (-1.0000 * aVib_WindowedBuffer[5]) + (-0.9239 * aVib_WindowedBuffer[6]) + (-0.7071 * aVib_WindowedBuffer[7]) + (-0.3827 * aVib_WindowedBuffer[8]) +
    (-0.0000 * aVib_WindowedBuffer[9]) + (0.3827 * aVib_WindowedBuffer[10]) + (0.7071 * aVib_WindowedBuffer[11]) + (0.9239 * aVib_WindowedBuffer[12]) +
    (1.0000 * aVib_WindowedBuffer[13]) + (0.9239 * aVib_WindowedBuffer[14]) + (0.7071 * aVib_WindowedBuffer[15]) + (0.3827 * aVib_WindowedBuffer[16]) +
    (0.0000 * aVib_WindowedBuffer[17]) + (-0.3827 * aVib_WindowedBuffer[18]) + (-0.7071 * aVib_WindowedBuffer[19]) + (-0.9239 * aVib_WindowedBuffer[20]) +
    (-1.0000 * aVib_WindowedBuffer[21]) + (-0.9239 * aVib_WindowedBuffer[22]) + (-0.7071 * aVib_WindowedBuffer[23]) + (-0.3827 * aVib_WindowedBuffer[24]) +
    (-0.0000 * aVib_WindowedBuffer[25]) + (0.3827 * aVib_WindowedBuffer[26]) + (0.7071 * aVib_WindowedBuffer[27]) + (0.9239 * aVib_WindowedBuffer[28]) +
    (1.0000 * aVib_WindowedBuffer[29]) + (0.9239 * aVib_WindowedBuffer[30]) + (0.7071 * aVib_WindowedBuffer[31]) + (0.3827 * aVib_WindowedBuffer[32]) +
    (0.0000 * aVib_WindowedBuffer[33]) + (-0.3827 * aVib_WindowedBuffer[34]) + (-0.7071 * aVib_WindowedBuffer[35]) + (-0.9239 * aVib_WindowedBuffer[36]) +
    (-1.0000 * aVib_WindowedBuffer[37]) + (-0.9239 * aVib_WindowedBuffer[38]) + (-0.7071 * aVib_WindowedBuffer[39]) + (-0.3827 * aVib_WindowedBuffer[40]) +
    (-0.0000 * aVib_WindowedBuffer[41]) + (0.3827 * aVib_WindowedBuffer[42]) + (0.7071 * aVib_WindowedBuffer[43]) + (0.9239 * aVib_WindowedBuffer[44]) +
    (1.0000 * aVib_WindowedBuffer[45]) + (0.9239 * aVib_WindowedBuffer[46]) + (0.7071 * aVib_WindowedBuffer[47]) + (0.3827 * aVib_WindowedBuffer[48]) +
    (0.0000 * aVib_WindowedBuffer[49]) + (-0.3827 * aVib_WindowedBuffer[50]) + (-0.7071 * aVib_WindowedBuffer[51]) + (-0.9239 * aVib_WindowedBuffer[52]) +
    (-1.0000 * aVib_WindowedBuffer[53]) + (-0.9239 * aVib_WindowedBuffer[54]) + (-0.7071 * aVib_WindowedBuffer[55]) + (-0.3827 * aVib_WindowedBuffer[56]) +
    (-0.0000 * aVib_WindowedBuffer[57]) + (0.3827 * aVib_WindowedBuffer[58]) + (0.7071 * aVib_WindowedBuffer[59]) + (0.9239 * aVib_WindowedBuffer[60]) +
    (1.0000 * aVib_WindowedBuffer[61]) + (0.9239 * aVib_WindowedBuffer[62]) + (0.7071 * aVib_WindowedBuffer[63]) + (0.3827 * aVib_WindowedBuffer[64]);
(* Magnitude Spectrum Envelope |X(f)| [g] *)
aFFT_Magnitude[2] := SQRT((aFFT_Real[2] * aFFT_Real[2]) + (aFFT_Imag[2] * aFFT_Imag[2])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)
(* Single-Pole Exponential Smoothing Band Energy Filter *)
aAcoustic_Band_Energy[2] := (0.85 * aAcoustic_Band_Energy[2]) + (0.15 * aFFT_Magnitude[2]);
IF aFFT_Magnitude[2] > aAcoustic_Band_Peak[2] THEN
    aAcoustic_Band_Peak[2] := aFFT_Magnitude[2];
END_IF;

(* --- Acoustic Band 3: Connecting Rod Knock [1200..2500 Hz] (DFT Bin k = 9) --- *)
aFFT_Real[3] :=
    (1.0000 * aVib_WindowedBuffer[1]) + (0.6344 * aVib_WindowedBuffer[2]) + (-0.1951 * aVib_WindowedBuffer[3]) + (-0.8819 * aVib_WindowedBuffer[4]) +
    (-0.9239 * aVib_WindowedBuffer[5]) + (-0.2903 * aVib_WindowedBuffer[6]) + (0.5556 * aVib_WindowedBuffer[7]) + (0.9952 * aVib_WindowedBuffer[8]) +
    (0.7071 * aVib_WindowedBuffer[9]) + (-0.0980 * aVib_WindowedBuffer[10]) + (-0.8315 * aVib_WindowedBuffer[11]) + (-0.9569 * aVib_WindowedBuffer[12]) +
    (-0.3827 * aVib_WindowedBuffer[13]) + (0.4714 * aVib_WindowedBuffer[14]) + (0.9808 * aVib_WindowedBuffer[15]) + (0.7730 * aVib_WindowedBuffer[16]) +
    (0.0000 * aVib_WindowedBuffer[17]) + (-0.7730 * aVib_WindowedBuffer[18]) + (-0.9808 * aVib_WindowedBuffer[19]) + (-0.4714 * aVib_WindowedBuffer[20]) +
    (0.3827 * aVib_WindowedBuffer[21]) + (0.9569 * aVib_WindowedBuffer[22]) + (0.8315 * aVib_WindowedBuffer[23]) + (0.0980 * aVib_WindowedBuffer[24]) +
    (-0.7071 * aVib_WindowedBuffer[25]) + (-0.9952 * aVib_WindowedBuffer[26]) + (-0.5556 * aVib_WindowedBuffer[27]) + (0.2903 * aVib_WindowedBuffer[28]) +
    (0.9239 * aVib_WindowedBuffer[29]) + (0.8819 * aVib_WindowedBuffer[30]) + (0.1951 * aVib_WindowedBuffer[31]) + (-0.6344 * aVib_WindowedBuffer[32]) +
    (-1.0000 * aVib_WindowedBuffer[33]) + (-0.6344 * aVib_WindowedBuffer[34]) + (0.1951 * aVib_WindowedBuffer[35]) + (0.8819 * aVib_WindowedBuffer[36]) +
    (0.9239 * aVib_WindowedBuffer[37]) + (0.2903 * aVib_WindowedBuffer[38]) + (-0.5556 * aVib_WindowedBuffer[39]) + (-0.9952 * aVib_WindowedBuffer[40]) +
    (-0.7071 * aVib_WindowedBuffer[41]) + (0.0980 * aVib_WindowedBuffer[42]) + (0.8315 * aVib_WindowedBuffer[43]) + (0.9569 * aVib_WindowedBuffer[44]) +
    (0.3827 * aVib_WindowedBuffer[45]) + (-0.4714 * aVib_WindowedBuffer[46]) + (-0.9808 * aVib_WindowedBuffer[47]) + (-0.7730 * aVib_WindowedBuffer[48]) +
    (-0.0000 * aVib_WindowedBuffer[49]) + (0.7730 * aVib_WindowedBuffer[50]) + (0.9808 * aVib_WindowedBuffer[51]) + (0.4714 * aVib_WindowedBuffer[52]) +
    (-0.3827 * aVib_WindowedBuffer[53]) + (-0.9569 * aVib_WindowedBuffer[54]) + (-0.8315 * aVib_WindowedBuffer[55]) + (-0.0980 * aVib_WindowedBuffer[56]) +
    (0.7071 * aVib_WindowedBuffer[57]) + (0.9952 * aVib_WindowedBuffer[58]) + (0.5556 * aVib_WindowedBuffer[59]) + (-0.2903 * aVib_WindowedBuffer[60]) +
    (-0.9239 * aVib_WindowedBuffer[61]) + (-0.8819 * aVib_WindowedBuffer[62]) + (-0.1951 * aVib_WindowedBuffer[63]) + (0.6344 * aVib_WindowedBuffer[64]);
aFFT_Imag[3] :=
    (-0.0000 * aVib_WindowedBuffer[1]) + (-0.7730 * aVib_WindowedBuffer[2]) + (-0.9808 * aVib_WindowedBuffer[3]) + (-0.4714 * aVib_WindowedBuffer[4]) +
    (0.3827 * aVib_WindowedBuffer[5]) + (0.9569 * aVib_WindowedBuffer[6]) + (0.8315 * aVib_WindowedBuffer[7]) + (0.0980 * aVib_WindowedBuffer[8]) +
    (-0.7071 * aVib_WindowedBuffer[9]) + (-0.9952 * aVib_WindowedBuffer[10]) + (-0.5556 * aVib_WindowedBuffer[11]) + (0.2903 * aVib_WindowedBuffer[12]) +
    (0.9239 * aVib_WindowedBuffer[13]) + (0.8819 * aVib_WindowedBuffer[14]) + (0.1951 * aVib_WindowedBuffer[15]) + (-0.6344 * aVib_WindowedBuffer[16]) +
    (-1.0000 * aVib_WindowedBuffer[17]) + (-0.6344 * aVib_WindowedBuffer[18]) + (0.1951 * aVib_WindowedBuffer[19]) + (0.8819 * aVib_WindowedBuffer[20]) +
    (0.9239 * aVib_WindowedBuffer[21]) + (0.2903 * aVib_WindowedBuffer[22]) + (-0.5556 * aVib_WindowedBuffer[23]) + (-0.9952 * aVib_WindowedBuffer[24]) +
    (-0.7071 * aVib_WindowedBuffer[25]) + (0.0980 * aVib_WindowedBuffer[26]) + (0.8315 * aVib_WindowedBuffer[27]) + (0.9569 * aVib_WindowedBuffer[28]) +
    (0.3827 * aVib_WindowedBuffer[29]) + (-0.4714 * aVib_WindowedBuffer[30]) + (-0.9808 * aVib_WindowedBuffer[31]) + (-0.7730 * aVib_WindowedBuffer[32]) +
    (-0.0000 * aVib_WindowedBuffer[33]) + (0.7730 * aVib_WindowedBuffer[34]) + (0.9808 * aVib_WindowedBuffer[35]) + (0.4714 * aVib_WindowedBuffer[36]) +
    (-0.3827 * aVib_WindowedBuffer[37]) + (-0.9569 * aVib_WindowedBuffer[38]) + (-0.8315 * aVib_WindowedBuffer[39]) + (-0.0980 * aVib_WindowedBuffer[40]) +
    (0.7071 * aVib_WindowedBuffer[41]) + (0.9952 * aVib_WindowedBuffer[42]) + (0.5556 * aVib_WindowedBuffer[43]) + (-0.2903 * aVib_WindowedBuffer[44]) +
    (-0.9239 * aVib_WindowedBuffer[45]) + (-0.8819 * aVib_WindowedBuffer[46]) + (-0.1951 * aVib_WindowedBuffer[47]) + (0.6344 * aVib_WindowedBuffer[48]) +
    (1.0000 * aVib_WindowedBuffer[49]) + (0.6344 * aVib_WindowedBuffer[50]) + (-0.1951 * aVib_WindowedBuffer[51]) + (-0.8819 * aVib_WindowedBuffer[52]) +
    (-0.9239 * aVib_WindowedBuffer[53]) + (-0.2903 * aVib_WindowedBuffer[54]) + (0.5556 * aVib_WindowedBuffer[55]) + (0.9952 * aVib_WindowedBuffer[56]) +
    (0.7071 * aVib_WindowedBuffer[57]) + (-0.0980 * aVib_WindowedBuffer[58]) + (-0.8315 * aVib_WindowedBuffer[59]) + (-0.9569 * aVib_WindowedBuffer[60]) +
    (-0.3827 * aVib_WindowedBuffer[61]) + (0.4714 * aVib_WindowedBuffer[62]) + (0.9808 * aVib_WindowedBuffer[63]) + (0.7730 * aVib_WindowedBuffer[64]);
(* Magnitude Spectrum Envelope |X(f)| [g] *)
aFFT_Magnitude[3] := SQRT((aFFT_Real[3] * aFFT_Real[3]) + (aFFT_Imag[3] * aFFT_Imag[3])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)
(* Single-Pole Exponential Smoothing Band Energy Filter *)
aAcoustic_Band_Energy[3] := (0.85 * aAcoustic_Band_Energy[3]) + (0.15 * aFFT_Magnitude[3]);
IF aFFT_Magnitude[3] > aAcoustic_Band_Peak[3] THEN
    aAcoustic_Band_Peak[3] := aFFT_Magnitude[3];
END_IF;

(* --- Acoustic Band 4: Piston Skirt Slap [2500..4000 Hz] (DFT Bin k = 16) --- *)
aFFT_Real[4] :=
    (1.0000 * aVib_WindowedBuffer[1]) + (0.0000 * aVib_WindowedBuffer[2]) + (-1.0000 * aVib_WindowedBuffer[3]) + (-0.0000 * aVib_WindowedBuffer[4]) +
    (1.0000 * aVib_WindowedBuffer[5]) + (0.0000 * aVib_WindowedBuffer[6]) + (-1.0000 * aVib_WindowedBuffer[7]) + (-0.0000 * aVib_WindowedBuffer[8]) +
    (1.0000 * aVib_WindowedBuffer[9]) + (0.0000 * aVib_WindowedBuffer[10]) + (-1.0000 * aVib_WindowedBuffer[11]) + (-0.0000 * aVib_WindowedBuffer[12]) +
    (1.0000 * aVib_WindowedBuffer[13]) + (-0.0000 * aVib_WindowedBuffer[14]) + (-1.0000 * aVib_WindowedBuffer[15]) + (-0.0000 * aVib_WindowedBuffer[16]) +
    (1.0000 * aVib_WindowedBuffer[17]) + (-0.0000 * aVib_WindowedBuffer[18]) + (-1.0000 * aVib_WindowedBuffer[19]) + (-0.0000 * aVib_WindowedBuffer[20]) +
    (1.0000 * aVib_WindowedBuffer[21]) + (-0.0000 * aVib_WindowedBuffer[22]) + (-1.0000 * aVib_WindowedBuffer[23]) + (-0.0000 * aVib_WindowedBuffer[24]) +
    (1.0000 * aVib_WindowedBuffer[25]) + (-0.0000 * aVib_WindowedBuffer[26]) + (-1.0000 * aVib_WindowedBuffer[27]) + (-0.0000 * aVib_WindowedBuffer[28]) +
    (1.0000 * aVib_WindowedBuffer[29]) + (-0.0000 * aVib_WindowedBuffer[30]) + (-1.0000 * aVib_WindowedBuffer[31]) + (-0.0000 * aVib_WindowedBuffer[32]) +
    (1.0000 * aVib_WindowedBuffer[33]) + (0.0000 * aVib_WindowedBuffer[34]) + (-1.0000 * aVib_WindowedBuffer[35]) + (-0.0000 * aVib_WindowedBuffer[36]) +
    (1.0000 * aVib_WindowedBuffer[37]) + (0.0000 * aVib_WindowedBuffer[38]) + (-1.0000 * aVib_WindowedBuffer[39]) + (-0.0000 * aVib_WindowedBuffer[40]) +
    (1.0000 * aVib_WindowedBuffer[41]) + (0.0000 * aVib_WindowedBuffer[42]) + (-1.0000 * aVib_WindowedBuffer[43]) + (-0.0000 * aVib_WindowedBuffer[44]) +
    (1.0000 * aVib_WindowedBuffer[45]) + (0.0000 * aVib_WindowedBuffer[46]) + (-1.0000 * aVib_WindowedBuffer[47]) + (0.0000 * aVib_WindowedBuffer[48]) +
    (1.0000 * aVib_WindowedBuffer[49]) + (0.0000 * aVib_WindowedBuffer[50]) + (-1.0000 * aVib_WindowedBuffer[51]) + (-0.0000 * aVib_WindowedBuffer[52]) +
    (1.0000 * aVib_WindowedBuffer[53]) + (0.0000 * aVib_WindowedBuffer[54]) + (-1.0000 * aVib_WindowedBuffer[55]) + (0.0000 * aVib_WindowedBuffer[56]) +
    (1.0000 * aVib_WindowedBuffer[57]) + (0.0000 * aVib_WindowedBuffer[58]) + (-1.0000 * aVib_WindowedBuffer[59]) + (-0.0000 * aVib_WindowedBuffer[60]) +
    (1.0000 * aVib_WindowedBuffer[61]) + (0.0000 * aVib_WindowedBuffer[62]) + (-1.0000 * aVib_WindowedBuffer[63]) + (0.0000 * aVib_WindowedBuffer[64]);
aFFT_Imag[4] :=
    (-0.0000 * aVib_WindowedBuffer[1]) + (-1.0000 * aVib_WindowedBuffer[2]) + (-0.0000 * aVib_WindowedBuffer[3]) + (1.0000 * aVib_WindowedBuffer[4]) +
    (0.0000 * aVib_WindowedBuffer[5]) + (-1.0000 * aVib_WindowedBuffer[6]) + (-0.0000 * aVib_WindowedBuffer[7]) + (1.0000 * aVib_WindowedBuffer[8]) +
    (0.0000 * aVib_WindowedBuffer[9]) + (-1.0000 * aVib_WindowedBuffer[10]) + (-0.0000 * aVib_WindowedBuffer[11]) + (1.0000 * aVib_WindowedBuffer[12]) +
    (0.0000 * aVib_WindowedBuffer[13]) + (-1.0000 * aVib_WindowedBuffer[14]) + (-0.0000 * aVib_WindowedBuffer[15]) + (1.0000 * aVib_WindowedBuffer[16]) +
    (0.0000 * aVib_WindowedBuffer[17]) + (-1.0000 * aVib_WindowedBuffer[18]) + (-0.0000 * aVib_WindowedBuffer[19]) + (1.0000 * aVib_WindowedBuffer[20]) +
    (0.0000 * aVib_WindowedBuffer[21]) + (-1.0000 * aVib_WindowedBuffer[22]) + (-0.0000 * aVib_WindowedBuffer[23]) + (1.0000 * aVib_WindowedBuffer[24]) +
    (0.0000 * aVib_WindowedBuffer[25]) + (-1.0000 * aVib_WindowedBuffer[26]) + (0.0000 * aVib_WindowedBuffer[27]) + (1.0000 * aVib_WindowedBuffer[28]) +
    (0.0000 * aVib_WindowedBuffer[29]) + (-1.0000 * aVib_WindowedBuffer[30]) + (-0.0000 * aVib_WindowedBuffer[31]) + (1.0000 * aVib_WindowedBuffer[32]) +
    (0.0000 * aVib_WindowedBuffer[33]) + (-1.0000 * aVib_WindowedBuffer[34]) + (0.0000 * aVib_WindowedBuffer[35]) + (1.0000 * aVib_WindowedBuffer[36]) +
    (0.0000 * aVib_WindowedBuffer[37]) + (-1.0000 * aVib_WindowedBuffer[38]) + (-0.0000 * aVib_WindowedBuffer[39]) + (1.0000 * aVib_WindowedBuffer[40]) +
    (0.0000 * aVib_WindowedBuffer[41]) + (-1.0000 * aVib_WindowedBuffer[42]) + (0.0000 * aVib_WindowedBuffer[43]) + (1.0000 * aVib_WindowedBuffer[44]) +
    (0.0000 * aVib_WindowedBuffer[45]) + (-1.0000 * aVib_WindowedBuffer[46]) + (-0.0000 * aVib_WindowedBuffer[47]) + (1.0000 * aVib_WindowedBuffer[48]) +
    (0.0000 * aVib_WindowedBuffer[49]) + (-1.0000 * aVib_WindowedBuffer[50]) + (0.0000 * aVib_WindowedBuffer[51]) + (1.0000 * aVib_WindowedBuffer[52]) +
    (-0.0000 * aVib_WindowedBuffer[53]) + (-1.0000 * aVib_WindowedBuffer[54]) + (-0.0000 * aVib_WindowedBuffer[55]) + (1.0000 * aVib_WindowedBuffer[56]) +
    (0.0000 * aVib_WindowedBuffer[57]) + (-1.0000 * aVib_WindowedBuffer[58]) + (0.0000 * aVib_WindowedBuffer[59]) + (1.0000 * aVib_WindowedBuffer[60]) +
    (0.0000 * aVib_WindowedBuffer[61]) + (-1.0000 * aVib_WindowedBuffer[62]) + (-0.0000 * aVib_WindowedBuffer[63]) + (1.0000 * aVib_WindowedBuffer[64]);
(* Magnitude Spectrum Envelope |X(f)| [g] *)
aFFT_Magnitude[4] := SQRT((aFFT_Real[4] * aFFT_Real[4]) + (aFFT_Imag[4] * aFFT_Imag[4])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)
(* Single-Pole Exponential Smoothing Band Energy Filter *)
aAcoustic_Band_Energy[4] := (0.85 * aAcoustic_Band_Energy[4]) + (0.15 * aFFT_Magnitude[4]);
IF aFFT_Magnitude[4] > aAcoustic_Band_Peak[4] THEN
    aAcoustic_Band_Peak[4] := aFFT_Magnitude[4];
END_IF;

(* --- Acoustic Band 5: Valve Train Lash [4000..6000 Hz] (DFT Bin k = 24) --- *)
aFFT_Real[5] :=
    (1.0000 * aVib_WindowedBuffer[1]) + (-0.7071 * aVib_WindowedBuffer[2]) + (-0.0000 * aVib_WindowedBuffer[3]) + (0.7071 * aVib_WindowedBuffer[4]) +
    (-1.0000 * aVib_WindowedBuffer[5]) + (0.7071 * aVib_WindowedBuffer[6]) + (0.0000 * aVib_WindowedBuffer[7]) + (-0.7071 * aVib_WindowedBuffer[8]) +
    (1.0000 * aVib_WindowedBuffer[9]) + (-0.7071 * aVib_WindowedBuffer[10]) + (-0.0000 * aVib_WindowedBuffer[11]) + (0.7071 * aVib_WindowedBuffer[12]) +
    (-1.0000 * aVib_WindowedBuffer[13]) + (0.7071 * aVib_WindowedBuffer[14]) + (-0.0000 * aVib_WindowedBuffer[15]) + (-0.7071 * aVib_WindowedBuffer[16]) +
    (1.0000 * aVib_WindowedBuffer[17]) + (-0.7071 * aVib_WindowedBuffer[18]) + (-0.0000 * aVib_WindowedBuffer[19]) + (0.7071 * aVib_WindowedBuffer[20]) +
    (-1.0000 * aVib_WindowedBuffer[21]) + (0.7071 * aVib_WindowedBuffer[22]) + (0.0000 * aVib_WindowedBuffer[23]) + (-0.7071 * aVib_WindowedBuffer[24]) +
    (1.0000 * aVib_WindowedBuffer[25]) + (-0.7071 * aVib_WindowedBuffer[26]) + (-0.0000 * aVib_WindowedBuffer[27]) + (0.7071 * aVib_WindowedBuffer[28]) +
    (-1.0000 * aVib_WindowedBuffer[29]) + (0.7071 * aVib_WindowedBuffer[30]) + (0.0000 * aVib_WindowedBuffer[31]) + (-0.7071 * aVib_WindowedBuffer[32]) +
    (1.0000 * aVib_WindowedBuffer[33]) + (-0.7071 * aVib_WindowedBuffer[34]) + (-0.0000 * aVib_WindowedBuffer[35]) + (0.7071 * aVib_WindowedBuffer[36]) +
    (-1.0000 * aVib_WindowedBuffer[37]) + (0.7071 * aVib_WindowedBuffer[38]) + (0.0000 * aVib_WindowedBuffer[39]) + (-0.7071 * aVib_WindowedBuffer[40]) +
    (1.0000 * aVib_WindowedBuffer[41]) + (-0.7071 * aVib_WindowedBuffer[42]) + (0.0000 * aVib_WindowedBuffer[43]) + (0.7071 * aVib_WindowedBuffer[44]) +
    (-1.0000 * aVib_WindowedBuffer[45]) + (0.7071 * aVib_WindowedBuffer[46]) + (0.0000 * aVib_WindowedBuffer[47]) + (-0.7071 * aVib_WindowedBuffer[48]) +
    (1.0000 * aVib_WindowedBuffer[49]) + (-0.7071 * aVib_WindowedBuffer[50]) + (-0.0000 * aVib_WindowedBuffer[51]) + (0.7071 * aVib_WindowedBuffer[52]) +
    (-1.0000 * aVib_WindowedBuffer[53]) + (0.7071 * aVib_WindowedBuffer[54]) + (0.0000 * aVib_WindowedBuffer[55]) + (-0.7071 * aVib_WindowedBuffer[56]) +
    (1.0000 * aVib_WindowedBuffer[57]) + (-0.7071 * aVib_WindowedBuffer[58]) + (-0.0000 * aVib_WindowedBuffer[59]) + (0.7071 * aVib_WindowedBuffer[60]) +
    (-1.0000 * aVib_WindowedBuffer[61]) + (0.7071 * aVib_WindowedBuffer[62]) + (0.0000 * aVib_WindowedBuffer[63]) + (-0.7071 * aVib_WindowedBuffer[64]);
aFFT_Imag[5] :=
    (-0.0000 * aVib_WindowedBuffer[1]) + (-0.7071 * aVib_WindowedBuffer[2]) + (1.0000 * aVib_WindowedBuffer[3]) + (-0.7071 * aVib_WindowedBuffer[4]) +
    (-0.0000 * aVib_WindowedBuffer[5]) + (0.7071 * aVib_WindowedBuffer[6]) + (-1.0000 * aVib_WindowedBuffer[7]) + (0.7071 * aVib_WindowedBuffer[8]) +
    (0.0000 * aVib_WindowedBuffer[9]) + (-0.7071 * aVib_WindowedBuffer[10]) + (1.0000 * aVib_WindowedBuffer[11]) + (-0.7071 * aVib_WindowedBuffer[12]) +
    (-0.0000 * aVib_WindowedBuffer[13]) + (0.7071 * aVib_WindowedBuffer[14]) + (-1.0000 * aVib_WindowedBuffer[15]) + (0.7071 * aVib_WindowedBuffer[16]) +
    (0.0000 * aVib_WindowedBuffer[17]) + (-0.7071 * aVib_WindowedBuffer[18]) + (1.0000 * aVib_WindowedBuffer[19]) + (-0.7071 * aVib_WindowedBuffer[20]) +
    (-0.0000 * aVib_WindowedBuffer[21]) + (0.7071 * aVib_WindowedBuffer[22]) + (-1.0000 * aVib_WindowedBuffer[23]) + (0.7071 * aVib_WindowedBuffer[24]) +
    (0.0000 * aVib_WindowedBuffer[25]) + (-0.7071 * aVib_WindowedBuffer[26]) + (1.0000 * aVib_WindowedBuffer[27]) + (-0.7071 * aVib_WindowedBuffer[28]) +
    (0.0000 * aVib_WindowedBuffer[29]) + (0.7071 * aVib_WindowedBuffer[30]) + (-1.0000 * aVib_WindowedBuffer[31]) + (0.7071 * aVib_WindowedBuffer[32]) +
    (0.0000 * aVib_WindowedBuffer[33]) + (-0.7071 * aVib_WindowedBuffer[34]) + (1.0000 * aVib_WindowedBuffer[35]) + (-0.7071 * aVib_WindowedBuffer[36]) +
    (-0.0000 * aVib_WindowedBuffer[37]) + (0.7071 * aVib_WindowedBuffer[38]) + (-1.0000 * aVib_WindowedBuffer[39]) + (0.7071 * aVib_WindowedBuffer[40]) +
    (0.0000 * aVib_WindowedBuffer[41]) + (-0.7071 * aVib_WindowedBuffer[42]) + (1.0000 * aVib_WindowedBuffer[43]) + (-0.7071 * aVib_WindowedBuffer[44]) +
    (-0.0000 * aVib_WindowedBuffer[45]) + (0.7071 * aVib_WindowedBuffer[46]) + (-1.0000 * aVib_WindowedBuffer[47]) + (0.7071 * aVib_WindowedBuffer[48]) +
    (0.0000 * aVib_WindowedBuffer[49]) + (-0.7071 * aVib_WindowedBuffer[50]) + (1.0000 * aVib_WindowedBuffer[51]) + (-0.7071 * aVib_WindowedBuffer[52]) +
    (-0.0000 * aVib_WindowedBuffer[53]) + (0.7071 * aVib_WindowedBuffer[54]) + (-1.0000 * aVib_WindowedBuffer[55]) + (0.7071 * aVib_WindowedBuffer[56]) +
    (-0.0000 * aVib_WindowedBuffer[57]) + (-0.7071 * aVib_WindowedBuffer[58]) + (1.0000 * aVib_WindowedBuffer[59]) + (-0.7071 * aVib_WindowedBuffer[60]) +
    (-0.0000 * aVib_WindowedBuffer[61]) + (0.7071 * aVib_WindowedBuffer[62]) + (-1.0000 * aVib_WindowedBuffer[63]) + (0.7071 * aVib_WindowedBuffer[64]);
(* Magnitude Spectrum Envelope |X(f)| [g] *)
aFFT_Magnitude[5] := SQRT((aFFT_Real[5] * aFFT_Real[5]) + (aFFT_Imag[5] * aFFT_Imag[5])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)
(* Single-Pole Exponential Smoothing Band Energy Filter *)
aAcoustic_Band_Energy[5] := (0.85 * aAcoustic_Band_Energy[5]) + (0.15 * aFFT_Magnitude[5]);
IF aFFT_Magnitude[5] > aAcoustic_Band_Peak[5] THEN
    aAcoustic_Band_Peak[5] := aFFT_Magnitude[5];
END_IF;

(* --- Acoustic Band 6: Timing Chain Gear Whine [6000..8000 Hz] (DFT Bin k = 35) --- *)
aFFT_Real[6] :=
    (1.0000 * aVib_WindowedBuffer[1]) + (-0.9569 * aVib_WindowedBuffer[2]) + (0.8315 * aVib_WindowedBuffer[3]) + (-0.6344 * aVib_WindowedBuffer[4]) +
    (0.3827 * aVib_WindowedBuffer[5]) + (-0.0980 * aVib_WindowedBuffer[6]) + (-0.1951 * aVib_WindowedBuffer[7]) + (0.4714 * aVib_WindowedBuffer[8]) +
    (-0.7071 * aVib_WindowedBuffer[9]) + (0.8819 * aVib_WindowedBuffer[10]) + (-0.9808 * aVib_WindowedBuffer[11]) + (0.9952 * aVib_WindowedBuffer[12]) +
    (-0.9239 * aVib_WindowedBuffer[13]) + (0.7730 * aVib_WindowedBuffer[14]) + (-0.5556 * aVib_WindowedBuffer[15]) + (0.2903 * aVib_WindowedBuffer[16]) +
    (-0.0000 * aVib_WindowedBuffer[17]) + (-0.2903 * aVib_WindowedBuffer[18]) + (0.5556 * aVib_WindowedBuffer[19]) + (-0.7730 * aVib_WindowedBuffer[20]) +
    (0.9239 * aVib_WindowedBuffer[21]) + (-0.9952 * aVib_WindowedBuffer[22]) + (0.9808 * aVib_WindowedBuffer[23]) + (-0.8819 * aVib_WindowedBuffer[24]) +
    (0.7071 * aVib_WindowedBuffer[25]) + (-0.4714 * aVib_WindowedBuffer[26]) + (0.1951 * aVib_WindowedBuffer[27]) + (0.0980 * aVib_WindowedBuffer[28]) +
    (-0.3827 * aVib_WindowedBuffer[29]) + (0.6344 * aVib_WindowedBuffer[30]) + (-0.8315 * aVib_WindowedBuffer[31]) + (0.9569 * aVib_WindowedBuffer[32]) +
    (-1.0000 * aVib_WindowedBuffer[33]) + (0.9569 * aVib_WindowedBuffer[34]) + (-0.8315 * aVib_WindowedBuffer[35]) + (0.6344 * aVib_WindowedBuffer[36]) +
    (-0.3827 * aVib_WindowedBuffer[37]) + (0.0980 * aVib_WindowedBuffer[38]) + (0.1951 * aVib_WindowedBuffer[39]) + (-0.4714 * aVib_WindowedBuffer[40]) +
    (0.7071 * aVib_WindowedBuffer[41]) + (-0.8819 * aVib_WindowedBuffer[42]) + (0.9808 * aVib_WindowedBuffer[43]) + (-0.9952 * aVib_WindowedBuffer[44]) +
    (0.9239 * aVib_WindowedBuffer[45]) + (-0.7730 * aVib_WindowedBuffer[46]) + (0.5556 * aVib_WindowedBuffer[47]) + (-0.2903 * aVib_WindowedBuffer[48]) +
    (-0.0000 * aVib_WindowedBuffer[49]) + (0.2903 * aVib_WindowedBuffer[50]) + (-0.5556 * aVib_WindowedBuffer[51]) + (0.7730 * aVib_WindowedBuffer[52]) +
    (-0.9239 * aVib_WindowedBuffer[53]) + (0.9952 * aVib_WindowedBuffer[54]) + (-0.9808 * aVib_WindowedBuffer[55]) + (0.8819 * aVib_WindowedBuffer[56]) +
    (-0.7071 * aVib_WindowedBuffer[57]) + (0.4714 * aVib_WindowedBuffer[58]) + (-0.1951 * aVib_WindowedBuffer[59]) + (-0.0980 * aVib_WindowedBuffer[60]) +
    (0.3827 * aVib_WindowedBuffer[61]) + (-0.6344 * aVib_WindowedBuffer[62]) + (0.8315 * aVib_WindowedBuffer[63]) + (-0.9569 * aVib_WindowedBuffer[64]);
aFFT_Imag[6] :=
    (-0.0000 * aVib_WindowedBuffer[1]) + (0.2903 * aVib_WindowedBuffer[2]) + (-0.5556 * aVib_WindowedBuffer[3]) + (0.7730 * aVib_WindowedBuffer[4]) +
    (-0.9239 * aVib_WindowedBuffer[5]) + (0.9952 * aVib_WindowedBuffer[6]) + (-0.9808 * aVib_WindowedBuffer[7]) + (0.8819 * aVib_WindowedBuffer[8]) +
    (-0.7071 * aVib_WindowedBuffer[9]) + (0.4714 * aVib_WindowedBuffer[10]) + (-0.1951 * aVib_WindowedBuffer[11]) + (-0.0980 * aVib_WindowedBuffer[12]) +
    (0.3827 * aVib_WindowedBuffer[13]) + (-0.6344 * aVib_WindowedBuffer[14]) + (0.8315 * aVib_WindowedBuffer[15]) + (-0.9569 * aVib_WindowedBuffer[16]) +
    (1.0000 * aVib_WindowedBuffer[17]) + (-0.9569 * aVib_WindowedBuffer[18]) + (0.8315 * aVib_WindowedBuffer[19]) + (-0.6344 * aVib_WindowedBuffer[20]) +
    (0.3827 * aVib_WindowedBuffer[21]) + (-0.0980 * aVib_WindowedBuffer[22]) + (-0.1951 * aVib_WindowedBuffer[23]) + (0.4714 * aVib_WindowedBuffer[24]) +
    (-0.7071 * aVib_WindowedBuffer[25]) + (0.8819 * aVib_WindowedBuffer[26]) + (-0.9808 * aVib_WindowedBuffer[27]) + (0.9952 * aVib_WindowedBuffer[28]) +
    (-0.9239 * aVib_WindowedBuffer[29]) + (0.7730 * aVib_WindowedBuffer[30]) + (-0.5556 * aVib_WindowedBuffer[31]) + (0.2903 * aVib_WindowedBuffer[32]) +
    (-0.0000 * aVib_WindowedBuffer[33]) + (-0.2903 * aVib_WindowedBuffer[34]) + (0.5556 * aVib_WindowedBuffer[35]) + (-0.7730 * aVib_WindowedBuffer[36]) +
    (0.9239 * aVib_WindowedBuffer[37]) + (-0.9952 * aVib_WindowedBuffer[38]) + (0.9808 * aVib_WindowedBuffer[39]) + (-0.8819 * aVib_WindowedBuffer[40]) +
    (0.7071 * aVib_WindowedBuffer[41]) + (-0.4714 * aVib_WindowedBuffer[42]) + (0.1951 * aVib_WindowedBuffer[43]) + (0.0980 * aVib_WindowedBuffer[44]) +
    (-0.3827 * aVib_WindowedBuffer[45]) + (0.6344 * aVib_WindowedBuffer[46]) + (-0.8315 * aVib_WindowedBuffer[47]) + (0.9569 * aVib_WindowedBuffer[48]) +
    (-1.0000 * aVib_WindowedBuffer[49]) + (0.9569 * aVib_WindowedBuffer[50]) + (-0.8315 * aVib_WindowedBuffer[51]) + (0.6344 * aVib_WindowedBuffer[52]) +
    (-0.3827 * aVib_WindowedBuffer[53]) + (0.0980 * aVib_WindowedBuffer[54]) + (0.1951 * aVib_WindowedBuffer[55]) + (-0.4714 * aVib_WindowedBuffer[56]) +
    (0.7071 * aVib_WindowedBuffer[57]) + (-0.8819 * aVib_WindowedBuffer[58]) + (0.9808 * aVib_WindowedBuffer[59]) + (-0.9952 * aVib_WindowedBuffer[60]) +
    (0.9239 * aVib_WindowedBuffer[61]) + (-0.7730 * aVib_WindowedBuffer[62]) + (0.5556 * aVib_WindowedBuffer[63]) + (-0.2903 * aVib_WindowedBuffer[64]);
(* Magnitude Spectrum Envelope |X(f)| [g] *)
aFFT_Magnitude[6] := SQRT((aFFT_Real[6] * aFFT_Real[6]) + (aFFT_Imag[6] * aFFT_Imag[6])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)
(* Single-Pole Exponential Smoothing Band Energy Filter *)
aAcoustic_Band_Energy[6] := (0.85 * aAcoustic_Band_Energy[6]) + (0.15 * aFFT_Magnitude[6]);
IF aFFT_Magnitude[6] > aAcoustic_Band_Peak[6] THEN
    aAcoustic_Band_Peak[6] := aFFT_Magnitude[6];
END_IF;

(* --- Acoustic Band 7: High-Frequency Knock Cavitation [8000..10000 Hz] (DFT Bin k = 45) --- *)
aFFT_Real[7] :=
    (1.0000 * aVib_WindowedBuffer[1]) + (-0.2903 * aVib_WindowedBuffer[2]) + (-0.8315 * aVib_WindowedBuffer[3]) + (0.7730 * aVib_WindowedBuffer[4]) +
    (0.3827 * aVib_WindowedBuffer[5]) + (-0.9952 * aVib_WindowedBuffer[6]) + (0.1951 * aVib_WindowedBuffer[7]) + (0.8819 * aVib_WindowedBuffer[8]) +
    (-0.7071 * aVib_WindowedBuffer[9]) + (-0.4714 * aVib_WindowedBuffer[10]) + (0.9808 * aVib_WindowedBuffer[11]) + (-0.0980 * aVib_WindowedBuffer[12]) +
    (-0.9239 * aVib_WindowedBuffer[13]) + (0.6344 * aVib_WindowedBuffer[14]) + (0.5556 * aVib_WindowedBuffer[15]) + (-0.9569 * aVib_WindowedBuffer[16]) +
    (0.0000 * aVib_WindowedBuffer[17]) + (0.9569 * aVib_WindowedBuffer[18]) + (-0.5556 * aVib_WindowedBuffer[19]) + (-0.6344 * aVib_WindowedBuffer[20]) +
    (0.9239 * aVib_WindowedBuffer[21]) + (0.0980 * aVib_WindowedBuffer[22]) + (-0.9808 * aVib_WindowedBuffer[23]) + (0.4714 * aVib_WindowedBuffer[24]) +
    (0.7071 * aVib_WindowedBuffer[25]) + (-0.8819 * aVib_WindowedBuffer[26]) + (-0.1951 * aVib_WindowedBuffer[27]) + (0.9952 * aVib_WindowedBuffer[28]) +
    (-0.3827 * aVib_WindowedBuffer[29]) + (-0.7730 * aVib_WindowedBuffer[30]) + (0.8315 * aVib_WindowedBuffer[31]) + (0.2903 * aVib_WindowedBuffer[32]) +
    (-1.0000 * aVib_WindowedBuffer[33]) + (0.2903 * aVib_WindowedBuffer[34]) + (0.8315 * aVib_WindowedBuffer[35]) + (-0.7730 * aVib_WindowedBuffer[36]) +
    (-0.3827 * aVib_WindowedBuffer[37]) + (0.9952 * aVib_WindowedBuffer[38]) + (-0.1951 * aVib_WindowedBuffer[39]) + (-0.8819 * aVib_WindowedBuffer[40]) +
    (0.7071 * aVib_WindowedBuffer[41]) + (0.4714 * aVib_WindowedBuffer[42]) + (-0.9808 * aVib_WindowedBuffer[43]) + (0.0980 * aVib_WindowedBuffer[44]) +
    (0.9239 * aVib_WindowedBuffer[45]) + (-0.6344 * aVib_WindowedBuffer[46]) + (-0.5556 * aVib_WindowedBuffer[47]) + (0.9569 * aVib_WindowedBuffer[48]) +
    (0.0000 * aVib_WindowedBuffer[49]) + (-0.9569 * aVib_WindowedBuffer[50]) + (0.5556 * aVib_WindowedBuffer[51]) + (0.6344 * aVib_WindowedBuffer[52]) +
    (-0.9239 * aVib_WindowedBuffer[53]) + (-0.0980 * aVib_WindowedBuffer[54]) + (0.9808 * aVib_WindowedBuffer[55]) + (-0.4714 * aVib_WindowedBuffer[56]) +
    (-0.7071 * aVib_WindowedBuffer[57]) + (0.8819 * aVib_WindowedBuffer[58]) + (0.1951 * aVib_WindowedBuffer[59]) + (-0.9952 * aVib_WindowedBuffer[60]) +
    (0.3827 * aVib_WindowedBuffer[61]) + (0.7730 * aVib_WindowedBuffer[62]) + (-0.8315 * aVib_WindowedBuffer[63]) + (-0.2903 * aVib_WindowedBuffer[64]);
aFFT_Imag[7] :=
    (-0.0000 * aVib_WindowedBuffer[1]) + (0.9569 * aVib_WindowedBuffer[2]) + (-0.5556 * aVib_WindowedBuffer[3]) + (-0.6344 * aVib_WindowedBuffer[4]) +
    (0.9239 * aVib_WindowedBuffer[5]) + (0.0980 * aVib_WindowedBuffer[6]) + (-0.9808 * aVib_WindowedBuffer[7]) + (0.4714 * aVib_WindowedBuffer[8]) +
    (0.7071 * aVib_WindowedBuffer[9]) + (-0.8819 * aVib_WindowedBuffer[10]) + (-0.1951 * aVib_WindowedBuffer[11]) + (0.9952 * aVib_WindowedBuffer[12]) +
    (-0.3827 * aVib_WindowedBuffer[13]) + (-0.7730 * aVib_WindowedBuffer[14]) + (0.8315 * aVib_WindowedBuffer[15]) + (0.2903 * aVib_WindowedBuffer[16]) +
    (-1.0000 * aVib_WindowedBuffer[17]) + (0.2903 * aVib_WindowedBuffer[18]) + (0.8315 * aVib_WindowedBuffer[19]) + (-0.7730 * aVib_WindowedBuffer[20]) +
    (-0.3827 * aVib_WindowedBuffer[21]) + (0.9952 * aVib_WindowedBuffer[22]) + (-0.1951 * aVib_WindowedBuffer[23]) + (-0.8819 * aVib_WindowedBuffer[24]) +
    (0.7071 * aVib_WindowedBuffer[25]) + (0.4714 * aVib_WindowedBuffer[26]) + (-0.9808 * aVib_WindowedBuffer[27]) + (0.0980 * aVib_WindowedBuffer[28]) +
    (0.9239 * aVib_WindowedBuffer[29]) + (-0.6344 * aVib_WindowedBuffer[30]) + (-0.5556 * aVib_WindowedBuffer[31]) + (0.9569 * aVib_WindowedBuffer[32]) +
    (-0.0000 * aVib_WindowedBuffer[33]) + (-0.9569 * aVib_WindowedBuffer[34]) + (0.5556 * aVib_WindowedBuffer[35]) + (0.6344 * aVib_WindowedBuffer[36]) +
    (-0.9239 * aVib_WindowedBuffer[37]) + (-0.0980 * aVib_WindowedBuffer[38]) + (0.9808 * aVib_WindowedBuffer[39]) + (-0.4714 * aVib_WindowedBuffer[40]) +
    (-0.7071 * aVib_WindowedBuffer[41]) + (0.8819 * aVib_WindowedBuffer[42]) + (0.1951 * aVib_WindowedBuffer[43]) + (-0.9952 * aVib_WindowedBuffer[44]) +
    (0.3827 * aVib_WindowedBuffer[45]) + (0.7730 * aVib_WindowedBuffer[46]) + (-0.8315 * aVib_WindowedBuffer[47]) + (-0.2903 * aVib_WindowedBuffer[48]) +
    (1.0000 * aVib_WindowedBuffer[49]) + (-0.2903 * aVib_WindowedBuffer[50]) + (-0.8315 * aVib_WindowedBuffer[51]) + (0.7730 * aVib_WindowedBuffer[52]) +
    (0.3827 * aVib_WindowedBuffer[53]) + (-0.9952 * aVib_WindowedBuffer[54]) + (0.1951 * aVib_WindowedBuffer[55]) + (0.8819 * aVib_WindowedBuffer[56]) +
    (-0.7071 * aVib_WindowedBuffer[57]) + (-0.4714 * aVib_WindowedBuffer[58]) + (0.9808 * aVib_WindowedBuffer[59]) + (-0.0980 * aVib_WindowedBuffer[60]) +
    (-0.9239 * aVib_WindowedBuffer[61]) + (0.6344 * aVib_WindowedBuffer[62]) + (0.5556 * aVib_WindowedBuffer[63]) + (-0.9569 * aVib_WindowedBuffer[64]);
(* Magnitude Spectrum Envelope |X(f)| [g] *)
aFFT_Magnitude[7] := SQRT((aFFT_Real[7] * aFFT_Real[7]) + (aFFT_Imag[7] * aFFT_Imag[7])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)
(* Single-Pole Exponential Smoothing Band Energy Filter *)
aAcoustic_Band_Energy[7] := (0.85 * aAcoustic_Band_Energy[7]) + (0.15 * aFFT_Magnitude[7]);
IF aFFT_Magnitude[7] > aAcoustic_Band_Peak[7] THEN
    aAcoustic_Band_Peak[7] := aFFT_Magnitude[7];
END_IF;

(* --- Acoustic Band 8: Ultrasonic Friction Scuffing [10000..12000 Hz] (DFT Bin k = 55) --- *)
aFFT_Real[8] :=
    (1.0000 * aVib_WindowedBuffer[1]) + (0.6344 * aVib_WindowedBuffer[2]) + (-0.1951 * aVib_WindowedBuffer[3]) + (-0.8819 * aVib_WindowedBuffer[4]) +
    (-0.9239 * aVib_WindowedBuffer[5]) + (-0.2903 * aVib_WindowedBuffer[6]) + (0.5556 * aVib_WindowedBuffer[7]) + (0.9952 * aVib_WindowedBuffer[8]) +
    (0.7071 * aVib_WindowedBuffer[9]) + (-0.0980 * aVib_WindowedBuffer[10]) + (-0.8315 * aVib_WindowedBuffer[11]) + (-0.9569 * aVib_WindowedBuffer[12]) +
    (-0.3827 * aVib_WindowedBuffer[13]) + (0.4714 * aVib_WindowedBuffer[14]) + (0.9808 * aVib_WindowedBuffer[15]) + (0.7730 * aVib_WindowedBuffer[16]) +
    (0.0000 * aVib_WindowedBuffer[17]) + (-0.7730 * aVib_WindowedBuffer[18]) + (-0.9808 * aVib_WindowedBuffer[19]) + (-0.4714 * aVib_WindowedBuffer[20]) +
    (0.3827 * aVib_WindowedBuffer[21]) + (0.9569 * aVib_WindowedBuffer[22]) + (0.8315 * aVib_WindowedBuffer[23]) + (0.0980 * aVib_WindowedBuffer[24]) +
    (-0.7071 * aVib_WindowedBuffer[25]) + (-0.9952 * aVib_WindowedBuffer[26]) + (-0.5556 * aVib_WindowedBuffer[27]) + (0.2903 * aVib_WindowedBuffer[28]) +
    (0.9239 * aVib_WindowedBuffer[29]) + (0.8819 * aVib_WindowedBuffer[30]) + (0.1951 * aVib_WindowedBuffer[31]) + (-0.6344 * aVib_WindowedBuffer[32]) +
    (-1.0000 * aVib_WindowedBuffer[33]) + (-0.6344 * aVib_WindowedBuffer[34]) + (0.1951 * aVib_WindowedBuffer[35]) + (0.8819 * aVib_WindowedBuffer[36]) +
    (0.9239 * aVib_WindowedBuffer[37]) + (0.2903 * aVib_WindowedBuffer[38]) + (-0.5556 * aVib_WindowedBuffer[39]) + (-0.9952 * aVib_WindowedBuffer[40]) +
    (-0.7071 * aVib_WindowedBuffer[41]) + (0.0980 * aVib_WindowedBuffer[42]) + (0.8315 * aVib_WindowedBuffer[43]) + (0.9569 * aVib_WindowedBuffer[44]) +
    (0.3827 * aVib_WindowedBuffer[45]) + (-0.4714 * aVib_WindowedBuffer[46]) + (-0.9808 * aVib_WindowedBuffer[47]) + (-0.7730 * aVib_WindowedBuffer[48]) +
    (-0.0000 * aVib_WindowedBuffer[49]) + (0.7730 * aVib_WindowedBuffer[50]) + (0.9808 * aVib_WindowedBuffer[51]) + (0.4714 * aVib_WindowedBuffer[52]) +
    (-0.3827 * aVib_WindowedBuffer[53]) + (-0.9569 * aVib_WindowedBuffer[54]) + (-0.8315 * aVib_WindowedBuffer[55]) + (-0.0980 * aVib_WindowedBuffer[56]) +
    (0.7071 * aVib_WindowedBuffer[57]) + (0.9952 * aVib_WindowedBuffer[58]) + (0.5556 * aVib_WindowedBuffer[59]) + (-0.2903 * aVib_WindowedBuffer[60]) +
    (-0.9239 * aVib_WindowedBuffer[61]) + (-0.8819 * aVib_WindowedBuffer[62]) + (-0.1951 * aVib_WindowedBuffer[63]) + (0.6344 * aVib_WindowedBuffer[64]);
aFFT_Imag[8] :=
    (-0.0000 * aVib_WindowedBuffer[1]) + (0.7730 * aVib_WindowedBuffer[2]) + (0.9808 * aVib_WindowedBuffer[3]) + (0.4714 * aVib_WindowedBuffer[4]) +
    (-0.3827 * aVib_WindowedBuffer[5]) + (-0.9569 * aVib_WindowedBuffer[6]) + (-0.8315 * aVib_WindowedBuffer[7]) + (-0.0980 * aVib_WindowedBuffer[8]) +
    (0.7071 * aVib_WindowedBuffer[9]) + (0.9952 * aVib_WindowedBuffer[10]) + (0.5556 * aVib_WindowedBuffer[11]) + (-0.2903 * aVib_WindowedBuffer[12]) +
    (-0.9239 * aVib_WindowedBuffer[13]) + (-0.8819 * aVib_WindowedBuffer[14]) + (-0.1951 * aVib_WindowedBuffer[15]) + (0.6344 * aVib_WindowedBuffer[16]) +
    (1.0000 * aVib_WindowedBuffer[17]) + (0.6344 * aVib_WindowedBuffer[18]) + (-0.1951 * aVib_WindowedBuffer[19]) + (-0.8819 * aVib_WindowedBuffer[20]) +
    (-0.9239 * aVib_WindowedBuffer[21]) + (-0.2903 * aVib_WindowedBuffer[22]) + (0.5556 * aVib_WindowedBuffer[23]) + (0.9952 * aVib_WindowedBuffer[24]) +
    (0.7071 * aVib_WindowedBuffer[25]) + (-0.0980 * aVib_WindowedBuffer[26]) + (-0.8315 * aVib_WindowedBuffer[27]) + (-0.9569 * aVib_WindowedBuffer[28]) +
    (-0.3827 * aVib_WindowedBuffer[29]) + (0.4714 * aVib_WindowedBuffer[30]) + (0.9808 * aVib_WindowedBuffer[31]) + (0.7730 * aVib_WindowedBuffer[32]) +
    (0.0000 * aVib_WindowedBuffer[33]) + (-0.7730 * aVib_WindowedBuffer[34]) + (-0.9808 * aVib_WindowedBuffer[35]) + (-0.4714 * aVib_WindowedBuffer[36]) +
    (0.3827 * aVib_WindowedBuffer[37]) + (0.9569 * aVib_WindowedBuffer[38]) + (0.8315 * aVib_WindowedBuffer[39]) + (0.0980 * aVib_WindowedBuffer[40]) +
    (-0.7071 * aVib_WindowedBuffer[41]) + (-0.9952 * aVib_WindowedBuffer[42]) + (-0.5556 * aVib_WindowedBuffer[43]) + (0.2903 * aVib_WindowedBuffer[44]) +
    (0.9239 * aVib_WindowedBuffer[45]) + (0.8819 * aVib_WindowedBuffer[46]) + (0.1951 * aVib_WindowedBuffer[47]) + (-0.6344 * aVib_WindowedBuffer[48]) +
    (-1.0000 * aVib_WindowedBuffer[49]) + (-0.6344 * aVib_WindowedBuffer[50]) + (0.1951 * aVib_WindowedBuffer[51]) + (0.8819 * aVib_WindowedBuffer[52]) +
    (0.9239 * aVib_WindowedBuffer[53]) + (0.2903 * aVib_WindowedBuffer[54]) + (-0.5556 * aVib_WindowedBuffer[55]) + (-0.9952 * aVib_WindowedBuffer[56]) +
    (-0.7071 * aVib_WindowedBuffer[57]) + (0.0980 * aVib_WindowedBuffer[58]) + (0.8315 * aVib_WindowedBuffer[59]) + (0.9569 * aVib_WindowedBuffer[60]) +
    (0.3827 * aVib_WindowedBuffer[61]) + (-0.4714 * aVib_WindowedBuffer[62]) + (-0.9808 * aVib_WindowedBuffer[63]) + (-0.7730 * aVib_WindowedBuffer[64]);
(* Magnitude Spectrum Envelope |X(f)| [g] *)
aFFT_Magnitude[8] := SQRT((aFFT_Real[8] * aFFT_Real[8]) + (aFFT_Imag[8] * aFFT_Imag[8])) * (2.0 / 64.0) * 0.1019716; (* m/s2 to g *)
(* Single-Pole Exponential Smoothing Band Energy Filter *)
aAcoustic_Band_Energy[8] := (0.85 * aAcoustic_Band_Energy[8]) + (0.15 * aFFT_Magnitude[8]);
IF aFFT_Magnitude[8] > aAcoustic_Band_Peak[8] THEN
    aAcoustic_Band_Peak[8] := aFFT_Magnitude[8];
END_IF;

(* Publish critical acoustic vibration metrics to block outputs *)
rMeasured_Knock_RodBearing_g := aAcoustic_Band_Energy[3];
rMeasured_Knock_PistonSlap_g := aAcoustic_Band_Energy[4];
rMeasured_Knock_GearWhine_g  := aAcoustic_Band_Energy[6];


(* ======================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)
(* HORIZON N=8 DISCRETE-TIME FORWARD-BACKWARD MULTIPLE SHOOTING OVER REAL-TIME ITERATION   *)
(* ======================================================================================= *)

(* 1. Initialize Horizon k=0 State Vector from Kalman Cyber-Physical Estimate *)
aX_Traj[0, 1] := aX_StateEstimate[1];
aX_Traj[0, 2] := aX_StateEstimate[2];
aX_Traj[0, 3] := aX_StateEstimate[3];
aX_Traj[0, 4] := aX_StateEstimate[4];
aX_Traj[0, 5] := aX_StateEstimate[5];
aX_Traj[0, 6] := aX_StateEstimate[6];
aX_Traj[0, 7] := aX_StateEstimate[7];
aX_Traj[0, 8] := aX_StateEstimate[8];

(* ======================================================================================= *)
(* MPC REAL-TIME ITERATION (RTI) STEP 1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8    *)
(* ======================================================================================= *)

(* --- STEP 1.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)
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

(* --- STEP 1.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)
aLambda_Costate[8, 1] := (mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 2] := (mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 3] := (mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 4] := (mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 5] := (mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 6] := (mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 7] := (mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 8] := (mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Reference[8]));

(* --- STEP 1.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)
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

(* --- STEP 1.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)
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

(* --- STEP 1.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR CLAMPING --- *)
(* Stage k = 0: PGD Step u[0] = u[0] - alpha * grad_u[0] *)
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_AlphaLearningRate * aGrad_U[0, 1]);
IF aU_Traj[0, 1] < rDyno_Torque_Min_Nm THEN
    aU_Traj[0, 1] := rDyno_Torque_Min_Nm;
ELSIF aU_Traj[0, 1] > rDyno_Torque_Max_Nm THEN
    aU_Traj[0, 1] := rDyno_Torque_Max_Nm;
END_IF;

aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_AlphaLearningRate * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < (-rDyno_Slew_Max_RPM_s) THEN
    aU_Traj[0, 2] := (-rDyno_Slew_Max_RPM_s);
ELSIF aU_Traj[0, 2] > rDyno_Slew_Max_RPM_s THEN
    aU_Traj[0, 2] := rDyno_Slew_Max_RPM_s;
END_IF;

aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_AlphaLearningRate * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < rOilValve_Min_Pct THEN
    aU_Traj[0, 3] := rOilValve_Min_Pct;
ELSIF aU_Traj[0, 3] > rOilValve_Max_Pct THEN
    aU_Traj[0, 3] := rOilValve_Max_Pct;
END_IF;

aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_AlphaLearningRate * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < rVVT_PWM_Min_Pct THEN
    aU_Traj[0, 4] := rVVT_PWM_Min_Pct;
ELSIF aU_Traj[0, 4] > rVVT_PWM_Max_Pct THEN
    aU_Traj[0, 4] := rVVT_PWM_Max_Pct;
END_IF;

(* Stage k = 1: PGD Step u[1] = u[1] - alpha * grad_u[1] *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_AlphaLearningRate * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < rDyno_Torque_Min_Nm THEN
    aU_Traj[1, 1] := rDyno_Torque_Min_Nm;
ELSIF aU_Traj[1, 1] > rDyno_Torque_Max_Nm THEN
    aU_Traj[1, 1] := rDyno_Torque_Max_Nm;
END_IF;

aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_AlphaLearningRate * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < (-rDyno_Slew_Max_RPM_s) THEN
    aU_Traj[1, 2] := (-rDyno_Slew_Max_RPM_s);
ELSIF aU_Traj[1, 2] > rDyno_Slew_Max_RPM_s THEN
    aU_Traj[1, 2] := rDyno_Slew_Max_RPM_s;
END_IF;

aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_AlphaLearningRate * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < rOilValve_Min_Pct THEN
    aU_Traj[1, 3] := rOilValve_Min_Pct;
ELSIF aU_Traj[1, 3] > rOilValve_Max_Pct THEN
    aU_Traj[1, 3] := rOilValve_Max_Pct;
END_IF;

aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_AlphaLearningRate * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < rVVT_PWM_Min_Pct THEN
    aU_Traj[1, 4] := rVVT_PWM_Min_Pct;
ELSIF aU_Traj[1, 4] > rVVT_PWM_Max_Pct THEN
    aU_Traj[1, 4] := rVVT_PWM_Max_Pct;
END_IF;

(* Stage k = 2: PGD Step u[2] = u[2] - alpha * grad_u[2] *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_AlphaLearningRate * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < rDyno_Torque_Min_Nm THEN
    aU_Traj[2, 1] := rDyno_Torque_Min_Nm;
ELSIF aU_Traj[2, 1] > rDyno_Torque_Max_Nm THEN
    aU_Traj[2, 1] := rDyno_Torque_Max_Nm;
END_IF;

aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_AlphaLearningRate * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < (-rDyno_Slew_Max_RPM_s) THEN
    aU_Traj[2, 2] := (-rDyno_Slew_Max_RPM_s);
ELSIF aU_Traj[2, 2] > rDyno_Slew_Max_RPM_s THEN
    aU_Traj[2, 2] := rDyno_Slew_Max_RPM_s;
END_IF;

aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_AlphaLearningRate * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < rOilValve_Min_Pct THEN
    aU_Traj[2, 3] := rOilValve_Min_Pct;
ELSIF aU_Traj[2, 3] > rOilValve_Max_Pct THEN
    aU_Traj[2, 3] := rOilValve_Max_Pct;
END_IF;

aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_AlphaLearningRate * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < rVVT_PWM_Min_Pct THEN
    aU_Traj[2, 4] := rVVT_PWM_Min_Pct;
ELSIF aU_Traj[2, 4] > rVVT_PWM_Max_Pct THEN
    aU_Traj[2, 4] := rVVT_PWM_Max_Pct;
END_IF;

(* Stage k = 3: PGD Step u[3] = u[3] - alpha * grad_u[3] *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_AlphaLearningRate * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < rDyno_Torque_Min_Nm THEN
    aU_Traj[3, 1] := rDyno_Torque_Min_Nm;
ELSIF aU_Traj[3, 1] > rDyno_Torque_Max_Nm THEN
    aU_Traj[3, 1] := rDyno_Torque_Max_Nm;
END_IF;

aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_AlphaLearningRate * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < (-rDyno_Slew_Max_RPM_s) THEN
    aU_Traj[3, 2] := (-rDyno_Slew_Max_RPM_s);
ELSIF aU_Traj[3, 2] > rDyno_Slew_Max_RPM_s THEN
    aU_Traj[3, 2] := rDyno_Slew_Max_RPM_s;
END_IF;

aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_AlphaLearningRate * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < rOilValve_Min_Pct THEN
    aU_Traj[3, 3] := rOilValve_Min_Pct;
ELSIF aU_Traj[3, 3] > rOilValve_Max_Pct THEN
    aU_Traj[3, 3] := rOilValve_Max_Pct;
END_IF;

aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_AlphaLearningRate * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < rVVT_PWM_Min_Pct THEN
    aU_Traj[3, 4] := rVVT_PWM_Min_Pct;
ELSIF aU_Traj[3, 4] > rVVT_PWM_Max_Pct THEN
    aU_Traj[3, 4] := rVVT_PWM_Max_Pct;
END_IF;

(* Stage k = 4: PGD Step u[4] = u[4] - alpha * grad_u[4] *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_AlphaLearningRate * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < rDyno_Torque_Min_Nm THEN
    aU_Traj[4, 1] := rDyno_Torque_Min_Nm;
ELSIF aU_Traj[4, 1] > rDyno_Torque_Max_Nm THEN
    aU_Traj[4, 1] := rDyno_Torque_Max_Nm;
END_IF;

aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_AlphaLearningRate * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < (-rDyno_Slew_Max_RPM_s) THEN
    aU_Traj[4, 2] := (-rDyno_Slew_Max_RPM_s);
ELSIF aU_Traj[4, 2] > rDyno_Slew_Max_RPM_s THEN
    aU_Traj[4, 2] := rDyno_Slew_Max_RPM_s;
END_IF;

aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_AlphaLearningRate * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < rOilValve_Min_Pct THEN
    aU_Traj[4, 3] := rOilValve_Min_Pct;
ELSIF aU_Traj[4, 3] > rOilValve_Max_Pct THEN
    aU_Traj[4, 3] := rOilValve_Max_Pct;
END_IF;

aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_AlphaLearningRate * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < rVVT_PWM_Min_Pct THEN
    aU_Traj[4, 4] := rVVT_PWM_Min_Pct;
ELSIF aU_Traj[4, 4] > rVVT_PWM_Max_Pct THEN
    aU_Traj[4, 4] := rVVT_PWM_Max_Pct;
END_IF;

(* Stage k = 5: PGD Step u[5] = u[5] - alpha * grad_u[5] *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_AlphaLearningRate * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < rDyno_Torque_Min_Nm THEN
    aU_Traj[5, 1] := rDyno_Torque_Min_Nm;
ELSIF aU_Traj[5, 1] > rDyno_Torque_Max_Nm THEN
    aU_Traj[5, 1] := rDyno_Torque_Max_Nm;
END_IF;

aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_AlphaLearningRate * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < (-rDyno_Slew_Max_RPM_s) THEN
    aU_Traj[5, 2] := (-rDyno_Slew_Max_RPM_s);
ELSIF aU_Traj[5, 2] > rDyno_Slew_Max_RPM_s THEN
    aU_Traj[5, 2] := rDyno_Slew_Max_RPM_s;
END_IF;

aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_AlphaLearningRate * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < rOilValve_Min_Pct THEN
    aU_Traj[5, 3] := rOilValve_Min_Pct;
ELSIF aU_Traj[5, 3] > rOilValve_Max_Pct THEN
    aU_Traj[5, 3] := rOilValve_Max_Pct;
END_IF;

aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_AlphaLearningRate * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < rVVT_PWM_Min_Pct THEN
    aU_Traj[5, 4] := rVVT_PWM_Min_Pct;
ELSIF aU_Traj[5, 4] > rVVT_PWM_Max_Pct THEN
    aU_Traj[5, 4] := rVVT_PWM_Max_Pct;
END_IF;

(* Stage k = 6: PGD Step u[6] = u[6] - alpha * grad_u[6] *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_AlphaLearningRate * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < rDyno_Torque_Min_Nm THEN
    aU_Traj[6, 1] := rDyno_Torque_Min_Nm;
ELSIF aU_Traj[6, 1] > rDyno_Torque_Max_Nm THEN
    aU_Traj[6, 1] := rDyno_Torque_Max_Nm;
END_IF;

aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_AlphaLearningRate * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < (-rDyno_Slew_Max_RPM_s) THEN
    aU_Traj[6, 2] := (-rDyno_Slew_Max_RPM_s);
ELSIF aU_Traj[6, 2] > rDyno_Slew_Max_RPM_s THEN
    aU_Traj[6, 2] := rDyno_Slew_Max_RPM_s;
END_IF;

aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_AlphaLearningRate * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < rOilValve_Min_Pct THEN
    aU_Traj[6, 3] := rOilValve_Min_Pct;
ELSIF aU_Traj[6, 3] > rOilValve_Max_Pct THEN
    aU_Traj[6, 3] := rOilValve_Max_Pct;
END_IF;

aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_AlphaLearningRate * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < rVVT_PWM_Min_Pct THEN
    aU_Traj[6, 4] := rVVT_PWM_Min_Pct;
ELSIF aU_Traj[6, 4] > rVVT_PWM_Max_Pct THEN
    aU_Traj[6, 4] := rVVT_PWM_Max_Pct;
END_IF;

(* Stage k = 7: PGD Step u[7] = u[7] - alpha * grad_u[7] *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_AlphaLearningRate * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < rDyno_Torque_Min_Nm THEN
    aU_Traj[7, 1] := rDyno_Torque_Min_Nm;
ELSIF aU_Traj[7, 1] > rDyno_Torque_Max_Nm THEN
    aU_Traj[7, 1] := rDyno_Torque_Max_Nm;
END_IF;

aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_AlphaLearningRate * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < (-rDyno_Slew_Max_RPM_s) THEN
    aU_Traj[7, 2] := (-rDyno_Slew_Max_RPM_s);
ELSIF aU_Traj[7, 2] > rDyno_Slew_Max_RPM_s THEN
    aU_Traj[7, 2] := rDyno_Slew_Max_RPM_s;
END_IF;

aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_AlphaLearningRate * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < rOilValve_Min_Pct THEN
    aU_Traj[7, 3] := rOilValve_Min_Pct;
ELSIF aU_Traj[7, 3] > rOilValve_Max_Pct THEN
    aU_Traj[7, 3] := rOilValve_Max_Pct;
END_IF;

aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_AlphaLearningRate * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < rVVT_PWM_Min_Pct THEN
    aU_Traj[7, 4] := rVVT_PWM_Min_Pct;
ELSIF aU_Traj[7, 4] > rVVT_PWM_Max_Pct THEN
    aU_Traj[7, 4] := rVVT_PWM_Max_Pct;
END_IF;

(* --- STEP 1.6: OPTIMAL CONTROL MOVE EXTRACTION & SLEW RATE LIMITING --- *)
rDyno_TorqueCommand_Nm := aU_Traj[0, 1];
rDyno_SpeedSlewRate_RPM_s := aU_Traj[0, 2];
rOilPressure_ServoValve_Pct := aU_Traj[0, 3];
rVVT_Intake_OCV_PWM_Pct := aU_Traj[0, 4];


(* ======================================================================================= *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                  *)
(* SEQUENTIAL COLD TEST CYCLE WITH DETERMINISTIC DWELL TIMERS, PASS/FAIL GATES & FAULT TAG*)
(* ======================================================================================= *)

(* Update state machine timers *)
tStateDwellTimer := tStateDwellTimer + T#1MS;
tOverallTestTimer := tOverallTestTimer + T#1MS;

(* Global Safety Trip Check -> Forces Immediate State 15 Abort *)
IF bCriticalSafetyTrip AND (iPackML_State <> 15) THEN
    iPackML_PrevState := iPackML_State;
    iPackML_State := 15;
    tStateDwellTimer := T#0MS;
END_IF;

CASE iPackML_State OF
    0: (* STATE 0: STANDBY_IDLE *)
        sPackML_StateString := 'STANDBY_IDLE';
        diPackML_CurrentState := 0;
        bDyno_InverterEnable := FALSE;
        rDyno_SpeedCommand_RPM := 0.0;
        rDyno_TorqueCommand_Nm := 0.0;
        bHydraulicClamp_Actuate := FALSE;
        bSplineDrive_AxialEngage := FALSE;
        bEmergencyBrake_DiscClamp := FALSE;
        bPreLube_AuxPump_Run := FALSE;
        rOilPressure_ServoValve_Pct := 0.0;
        bOilScavenge_DrainValve_Actuate := FALSE;
        bOilAirPurge_Valve_Actuate := FALSE;
        rVVT_Intake_OCV_PWM_Pct := 0.0;
        bDotPeenMarker_Trigger := FALSE;
        bOutfeedConveyor_ReleaseRequest := FALSE;
        bPart_TestComplete := FALSE;
        IF bProductionRunRequest AND bMasterEnable AND (NOT bCriticalSafetyTrip) THEN
            iPackML_PrevState := 0;
            iPackML_State := 1;
            tStateDwellTimer := T#0MS;
            tOverallTestTimer := T#0MS;
            bPart_OverallVerdict_Pass := FALSE;
            bPart_OverallVerdict_Fail := FALSE;
            diPart_RejectFaultCode := 0;
            rMeasured_BreakawayTorque_Nm := 0.0;
            rMeasured_Compression_Cyl1_bar := 0.0;
            rMeasured_Compression_Cyl2_bar := 0.0;
            rMeasured_Compression_Cyl3_bar := 0.0;
            rMeasured_Compression_Cyl4_bar := 0.0;
            rMeasured_Compression_Imbal_bar := 0.0;
            rMeasured_OilGalleryPress_Peak := 0.0;
            rMeasured_VVT_SettlingTime_ms := 0.0;
            rMeasured_ParasiticFriction_Nm := 0.0;
            bStep_Docking_Done := FALSE;
            bStep_SplineEngage_Done := FALSE;
            bStep_PreLube_Done := FALSE;
            bStep_Breakaway_Done := FALSE;
            bStep_Motoring1200_Done := FALSE;
            bStep_Compression_Done := FALSE;
            bStep_VVTStep_Done := FALSE;
            bStep_AcousticKnock_Done := FALSE;
            bStep_PowerSweep3000_Done := FALSE;
            bStep_CoastDown_Done := FALSE;
            bStep_ScavengeDrain_Done := FALSE;
            bStep_DriveDecouple_Done := FALSE;
            bStep_Outfeed_Done := FALSE;
            bStep_RejectTag_Done := FALSE;
            bStep_AbortTrip_Done := FALSE;
        END_IF;
    1: (* STATE 1: DOCKING_TOOLING_CLAMP *)
        sPackML_StateString := 'DOCKING_TOOLING_CLAMP';
        diPackML_CurrentState := 1;
        bHydraulicClamp_Actuate := TRUE;
        IF bEngineNest_Clamped_ChA AND bEngineNest_Clamped_ChB AND (tStateDwellTimer >= T#1500MS) THEN
            bStep_Docking_Done := TRUE;
            iPackML_PrevState := 1;
            iPackML_State := 2;
            tStateDwellTimer := T#0MS;
        ELSIF tStateDwellTimer >= T#5000MS THEN
            diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0001; (* Clamp Timeout *)
            iPackML_PrevState := 1;
            iPackML_State := 14;
            tStateDwellTimer := T#0MS;
        END_IF;
    2: (* STATE 2: SPLINE_DRIVE_ENGAGE *)
        sPackML_StateString := 'SPLINE_DRIVE_ENGAGE';
        diPackML_CurrentState := 2;
        bSplineDrive_AxialEngage := TRUE;
        IF bSplineDrive_Engaged_ChA AND bSplineDrive_Engaged_ChB AND (tStateDwellTimer >= T#1200MS) THEN
            bStep_SplineEngage_Done := TRUE;
            iPackML_PrevState := 2;
            iPackML_State := 3;
            tStateDwellTimer := T#0MS;
        ELSIF tStateDwellTimer >= T#4000MS THEN
            diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0002; (* Spline Engage Timeout *)
            iPackML_PrevState := 2;
            iPackML_State := 14;
            tStateDwellTimer := T#0MS;
        END_IF;
    3: (* STATE 3: PRE_LUBE_PRESSURIZATION *)
        sPackML_StateString := 'PRE_LUBE_PRESSURIZATION';
        diPackML_CurrentState := 3;
        bPreLube_AuxPump_Run := TRUE;
        rOilPressure_ServoValve_Pct := 65.0;
        IF (rVoted_OilGalleryPress_bar >= 3.0) AND (tStateDwellTimer >= T#2000MS) THEN
            bStep_PreLube_Done := TRUE;
            iPackML_PrevState := 3;
            iPackML_State := 4;
            tStateDwellTimer := T#0MS;
        ELSIF tStateDwellTimer >= T#6000MS THEN
            diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0004; (* Pre-Lube Pressure Timeout *)
            iPackML_PrevState := 3;
            iPackML_State := 14;
            tStateDwellTimer := T#0MS;
        END_IF;
    4: (* STATE 4: LOW_SPEED_BREAKAWAY *)
        sPackML_StateString := 'LOW_SPEED_BREAKAWAY';
        diPackML_CurrentState := 4;
        bDyno_InverterEnable := TRUE;
        rDyno_SpeedCommand_RPM := 50.0;
        IF rVoted_TorqueFlange_Nm > rMeasured_BreakawayTorque_Nm THEN
            rMeasured_BreakawayTorque_Nm := rVoted_TorqueFlange_Nm;
        END_IF;
        IF tStateDwellTimer >= T#1500MS THEN
            IF rMeasured_BreakawayTorque_Nm > rRecipe_BreakawayTorque_Max_Nm THEN
                diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0008; (* Breakaway Torque Exceeded *)
                iPackML_PrevState := 4;
                iPackML_State := 14;
                tStateDwellTimer := T#0MS;
            ELSE
                bStep_Breakaway_Done := TRUE;
                iPackML_PrevState := 4;
                iPackML_State := 5;
                tStateDwellTimer := T#0MS;
            END_IF;
        END_IF;
    5: (* STATE 5: MOTORING_ACCEL_RAMP_1200 *)
        sPackML_StateString := 'MOTORING_ACCEL_RAMP_1200';
        diPackML_CurrentState := 5;
        bDyno_InverterEnable := TRUE;
        rDyno_SpeedCommand_RPM := 1200.0;
        IF (ABS(rVoted_DynoSpeed_RPM - 1200.0) < 25.0) AND (tStateDwellTimer >= T#2500MS) THEN
            bStep_Motoring1200_Done := TRUE;
            iPackML_PrevState := 5;
            iPackML_State := 6;
            tStateDwellTimer := T#0MS;
        ELSIF tStateDwellTimer >= T#6000MS THEN
            diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0010; (* Motoring Accel Timeout *)
            iPackML_PrevState := 5;
            iPackML_State := 14;
            tStateDwellTimer := T#0MS;
        END_IF;
    6: (* STATE 6: CYLINDER_COMPRESSION_PEAK_MEASURE *)
        sPackML_StateString := 'CYLINDER_COMPRESSION_PEAK_MEASURE';
        diPackML_CurrentState := 6;
        rDyno_SpeedCommand_RPM := 1200.0;
        IF tStateDwellTimer >= T#3000MS THEN
            (* Evaluate 4-Cylinder Imbalance *)
            rMaxP_Temp := rMeasured_Compression_Cyl1_bar;
            IF rMeasured_Compression_Cyl2_bar > rMaxP_Temp THEN rMaxP_Temp := rMeasured_Compression_Cyl2_bar; END_IF;
            IF rMeasured_Compression_Cyl3_bar > rMaxP_Temp THEN rMaxP_Temp := rMeasured_Compression_Cyl3_bar; END_IF;
            IF rMeasured_Compression_Cyl4_bar > rMaxP_Temp THEN rMaxP_Temp := rMeasured_Compression_Cyl4_bar; END_IF;
            rMinP_Temp := rMeasured_Compression_Cyl1_bar;
            IF rMeasured_Compression_Cyl2_bar < rMinP_Temp THEN rMinP_Temp := rMeasured_Compression_Cyl2_bar; END_IF;
            IF rMeasured_Compression_Cyl3_bar < rMinP_Temp THEN rMinP_Temp := rMeasured_Compression_Cyl3_bar; END_IF;
            IF rMeasured_Compression_Cyl4_bar < rMinP_Temp THEN rMinP_Temp := rMeasured_Compression_Cyl4_bar; END_IF;
            rMeasured_Compression_Imbal_bar := rMaxP_Temp - rMinP_Temp;
            IF (rMinP_Temp < rRecipe_Compression_Min_bar) OR (rMeasured_Compression_Imbal_bar > rRecipe_Compression_Imbal_Max) THEN
                diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0020; (* Compression Defect *)
                iPackML_PrevState := 6;
                iPackML_State := 14;
                tStateDwellTimer := T#0MS;
            ELSE
                bStep_Compression_Done := TRUE;
                iPackML_PrevState := 6;
                iPackML_State := 7;
                tStateDwellTimer := T#0MS;
                bVVT_StepInitiated := FALSE;
            END_IF;
        END_IF;
    7: (* STATE 7: VVT_DYNAMIC_STEP_RESPONSE *)
        sPackML_StateString := 'VVT_DYNAMIC_STEP_RESPONSE';
        diPackML_CurrentState := 7;
        IF NOT bVVT_StepInitiated THEN
            bVVT_StepInitiated := TRUE;
            tVVT_StepTimer := T#0MS;
            rVVT_InitialAngle_deg := rCamAngle_Intake_Actual;
            rVVT_Intake_OCV_PWM_Pct := 85.0; (* Full advance pulse *)
        ELSE
            tVVT_StepTimer := tVVT_StepTimer + T#1MS;
            IF (ABS(rCamAngle_Intake_Actual - rRecipe_VVT_TargetAdvance_deg) <= 1.0) AND (rMeasured_VVT_SettlingTime_ms = 0.0) THEN
                rMeasured_VVT_SettlingTime_ms := TIME_TO_REAL(tVVT_StepTimer);
                rVVT_Intake_OCV_PWM_Pct := 50.0; (* Hold position *)
            END_IF;
        END_IF;
        IF tStateDwellTimer >= T#2000MS THEN
            rMeasured_VVT_PhaseError_deg := ABS(rCamAngle_Intake_Actual - rRecipe_VVT_TargetAdvance_deg);
            IF (rMeasured_VVT_SettlingTime_ms > rRecipe_VVT_MaxSettlingTime_ms) OR (rMeasured_VVT_PhaseError_deg > 3.0) THEN
                diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0040; (* VVT Response Failure *)
                iPackML_PrevState := 7;
                iPackML_State := 14;
                tStateDwellTimer := T#0MS;
            ELSE
                bStep_VVTStep_Done := TRUE;
                iPackML_PrevState := 7;
                iPackML_State := 8;
                tStateDwellTimer := T#0MS;
            END_IF;
        END_IF;
    8: (* STATE 8: ACOUSTIC_KNOCK_SPECTRAL_CAPTURE *)
        sPackML_StateString := 'ACOUSTIC_KNOCK_SPECTRAL_CAPTURE';
        diPackML_CurrentState := 8;
        IF tStateDwellTimer >= T#2500MS THEN
            IF (rMeasured_Knock_RodBearing_g > rRecipe_Knock_RodBearing_Max_g) OR (rMeasured_Knock_PistonSlap_g > rRecipe_Knock_PistonSlap_Max_g) OR (rMeasured_Knock_GearWhine_g > rRecipe_Knock_GearWhine_Max_g) THEN
                diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0080; (* Acoustic Knock Failure *)
                iPackML_PrevState := 8;
                iPackML_State := 14;
                tStateDwellTimer := T#0MS;
            ELSE
                bStep_AcousticKnock_Done := TRUE;
                iPackML_PrevState := 8;
                iPackML_State := 9;
                tStateDwellTimer := T#0MS;
            END_IF;
        END_IF;
    9: (* STATE 9: HIGH_SPEED_POWER_SWEEP_3000 *)
        sPackML_StateString := 'HIGH_SPEED_POWER_SWEEP_3000';
        diPackML_CurrentState := 9;
        rDyno_SpeedCommand_RPM := 3000.0;
        IF rVoted_OilGalleryPress_bar > rMeasured_OilGalleryPress_Peak THEN
            rMeasured_OilGalleryPress_Peak := rVoted_OilGalleryPress_bar;
        END_IF;
        IF tStateDwellTimer >= T#3000MS THEN
            IF rVoted_OilGalleryPress_bar < rRecipe_OilPress_Min_HighRPM_bar THEN
                diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0100; (* High RPM Oil Pressure Low *)
                iPackML_PrevState := 9;
                iPackML_State := 14;
                tStateDwellTimer := T#0MS;
            ELSE
                bStep_PowerSweep3000_Done := TRUE;
                iPackML_PrevState := 9;
                iPackML_State := 10;
                tStateDwellTimer := T#0MS;
                rCoastDown_StartSpeed_RPM := rVoted_DynoSpeed_RPM;
                tCoastDown_Timer := T#0MS;
            END_IF;
        END_IF;
    10: (* STATE 10: COAST_DOWN_FRICTION_TORQUE *)
        sPackML_StateString := 'COAST_DOWN_FRICTION_TORQUE';
        diPackML_CurrentState := 10;
        bDyno_InverterEnable := FALSE;
        rDyno_TorqueCommand_Nm := 0.0;
        tCoastDown_Timer := tCoastDown_Timer + T#1MS;
        IF (rVoted_DynoSpeed_RPM <= 200.0) OR (tStateDwellTimer >= T#3500MS) THEN
            IF tCoastDown_Timer > T#100MS THEN
                rMeasured_ParasiticFriction_Nm := rEngineInertia_kg_m2 * ((rCoastDown_StartSpeed_RPM - rVoted_DynoSpeed_RPM) * 0.104719755) / (TIME_TO_REAL(tCoastDown_Timer) * 0.001);
            END_IF;
            IF rMeasured_ParasiticFriction_Nm > rRecipe_CoastDown_Friction_Max THEN
                diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0200; (* Parasitic Friction High *)
                iPackML_PrevState := 10;
                iPackML_State := 14;
                tStateDwellTimer := T#0MS;
            ELSE
                bStep_CoastDown_Done := TRUE;
                iPackML_PrevState := 10;
                iPackML_State := 11;
                tStateDwellTimer := T#0MS;
            END_IF;
        END_IF;
    11: (* STATE 11: SCAVENGE_OIL_DRAIN_DWELL *)
        sPackML_StateString := 'SCAVENGE_OIL_DRAIN_DWELL';
        diPackML_CurrentState := 11;
        bPreLube_AuxPump_Run := FALSE;
        bOilScavenge_DrainValve_Actuate := TRUE;
        bOilAirPurge_Valve_Actuate := TRUE;
        IF tStateDwellTimer >= T#2500MS THEN
            bOilAirPurge_Valve_Actuate := FALSE;
            bStep_ScavengeDrain_Done := TRUE;
            iPackML_PrevState := 11;
            iPackML_State := 12;
            tStateDwellTimer := T#0MS;
        END_IF;
    12: (* STATE 12: DRIVE_SPLINE_DECOUPLE *)
        sPackML_StateString := 'DRIVE_SPLINE_DECOUPLE';
        diPackML_CurrentState := 12;
        bSplineDrive_AxialEngage := FALSE;
        IF (NOT bSplineDrive_Engaged_ChA) AND (NOT bSplineDrive_Engaged_ChB) AND (tStateDwellTimer >= T#1500MS) THEN
            bStep_DriveDecouple_Done := TRUE;
            iPackML_PrevState := 12;
            IF diPart_RejectFaultCode = 0 THEN
                iPackML_State := 13;
            ELSE
                iPackML_State := 14;
            END_IF;
            tStateDwellTimer := T#0MS;
        ELSIF tStateDwellTimer >= T#4000MS THEN
            diPart_RejectFaultCode := diPart_RejectFaultCode OR 16#0400; (* Spline Retract Timeout *)
            iPackML_PrevState := 12;
            iPackML_State := 14;
            tStateDwellTimer := T#0MS;
        END_IF;
    13: (* STATE 13: OUTFEED_TRANSFER_HANDSHAKE *)
        sPackML_StateString := 'OUTFEED_TRANSFER_HANDSHAKE';
        diPackML_CurrentState := 13;
        bHydraulicClamp_Actuate := FALSE;
        bPart_TestComplete := TRUE;
        bPart_OverallVerdict_Pass := TRUE;
        bPart_OverallVerdict_Fail := FALSE;
        bOutfeedConveyor_ReleaseRequest := TRUE;
        IF tStateDwellTimer >= T#2000MS THEN
            bStep_Outfeed_Done := TRUE;
            iPackML_PrevState := 13;
            iPackML_State := 0;
            tStateDwellTimer := T#0MS;
            udiCycleCounter := udiCycleCounter + 1;
        END_IF;
    14: (* STATE 14: REJECT_DEFECT_MARKING *)
        sPackML_StateString := 'REJECT_DEFECT_MARKING';
        diPackML_CurrentState := 14;
        bHydraulicClamp_Actuate := FALSE;
        bPart_TestComplete := TRUE;
        bPart_OverallVerdict_Pass := FALSE;
        bPart_OverallVerdict_Fail := TRUE;
        bDotPeenMarker_Trigger := TRUE;
        bOutfeedConveyor_ReleaseRequest := TRUE;
        IF tStateDwellTimer >= T#2500MS THEN
            bStep_RejectTag_Done := TRUE;
            iPackML_PrevState := 14;
            iPackML_State := 0;
            tStateDwellTimer := T#0MS;
            udiCycleCounter := udiCycleCounter + 1;
        END_IF;
    15: (* STATE 15: ABORT_EMERGENCY_BRAKE_TRIP *)
        sPackML_StateString := 'ABORT_EMERGENCY_BRAKE_TRIP';
        diPackML_CurrentState := 15;
        bDyno_InverterEnable := FALSE;
        bDyno_STO_Command := TRUE;
        bEmergencyBrake_DiscClamp := TRUE;
        bPreLube_AuxPump_Run := FALSE;
        rOilPressure_ServoValve_Pct := 0.0;
        rVVT_Intake_OCV_PWM_Pct := 0.0;
        bStep_AbortTrip_Done := TRUE;
        IF bResetSystem AND (NOT bCriticalSafetyTrip) THEN
            bEmergencyBrake_DiscClamp := FALSE;
            bDyno_STO_Command := FALSE;
            iPackML_PrevState := 15;
            iPackML_State := 0;
            tStateDwellTimer := T#0MS;
        END_IF;
END_CASE;


(* ======================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIERED PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE *)
(* DYNAMIC HIGH/LOW TRIP GATES, DEBOUNCE TIMERS, LATCHING & PRIORITY ESCALATION            *)
(* ======================================================================================= *)

iActiveAlarmCount := 0;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 1: BREAKAWAY TORQUE OVERLOAD [Nm] — TRIP TYPE: HIGH *)
(* --------------------------------------------------------------------------------------- *)
IF (rMeasured_BreakawayTorque_Nm > aAlarm_TripVal[1]) THEN
    aAlarm_ElapsedOn[1] := aAlarm_ElapsedOn[1] + T#1MS;
    aAlarm_ElapsedOff[1] := T#0MS;
    IF aAlarm_ElapsedOn[1] >= aAlarm_TimerOn[1] THEN
        aAlarm_Active[1] := TRUE;
        aAlarm_Latched[1] := TRUE;
        IF aAlarm_Priority[1] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rMeasured_BreakawayTorque_Nm < (aAlarm_TripVal[1] - aAlarm_Hysteresis[1])) THEN
    aAlarm_ElapsedOff[1] := aAlarm_ElapsedOff[1] + T#1MS;
    aAlarm_ElapsedOn[1] := T#0MS;
    IF aAlarm_ElapsedOff[1] >= aAlarm_TimerOff[1] THEN
        aAlarm_Active[1] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[1] := T#0MS;
    aAlarm_ElapsedOff[1] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[1] := TRUE;
    IF NOT aAlarm_Active[1] THEN
        aAlarm_Latched[1] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[1] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 2: CYLINDER 1 COMPRESSION LOW [bar] — TRIP TYPE: LOW *)
(* --------------------------------------------------------------------------------------- *)
(* Only evaluate low threshold if dyno is actually running *)
IF (iPackML_State >= 5) AND (rCylinderPress_Cyl1 < aAlarm_TripVal[2]) THEN
    aAlarm_ElapsedOn[2] := aAlarm_ElapsedOn[2] + T#1MS;
    aAlarm_ElapsedOff[2] := T#0MS;
    IF aAlarm_ElapsedOn[2] >= aAlarm_TimerOn[2] THEN
        aAlarm_Active[2] := TRUE;
        aAlarm_Latched[2] := TRUE;
        IF aAlarm_Priority[2] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rCylinderPress_Cyl1 > (aAlarm_TripVal[2] + aAlarm_Hysteresis[2])) OR (iPackML_State < 5) THEN
    aAlarm_ElapsedOff[2] := aAlarm_ElapsedOff[2] + T#1MS;
    aAlarm_ElapsedOn[2] := T#0MS;
    IF aAlarm_ElapsedOff[2] >= aAlarm_TimerOff[2] THEN
        aAlarm_Active[2] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[2] := T#0MS;
    aAlarm_ElapsedOff[2] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[2] := TRUE;
    IF NOT aAlarm_Active[2] THEN
        aAlarm_Latched[2] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[2] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 3: CYLINDER 2 COMPRESSION LOW [bar] — TRIP TYPE: LOW *)
(* --------------------------------------------------------------------------------------- *)
(* Only evaluate low threshold if dyno is actually running *)
IF (iPackML_State >= 5) AND (rCylinderPress_Cyl2 < aAlarm_TripVal[3]) THEN
    aAlarm_ElapsedOn[3] := aAlarm_ElapsedOn[3] + T#1MS;
    aAlarm_ElapsedOff[3] := T#0MS;
    IF aAlarm_ElapsedOn[3] >= aAlarm_TimerOn[3] THEN
        aAlarm_Active[3] := TRUE;
        aAlarm_Latched[3] := TRUE;
        IF aAlarm_Priority[3] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rCylinderPress_Cyl2 > (aAlarm_TripVal[3] + aAlarm_Hysteresis[3])) OR (iPackML_State < 5) THEN
    aAlarm_ElapsedOff[3] := aAlarm_ElapsedOff[3] + T#1MS;
    aAlarm_ElapsedOn[3] := T#0MS;
    IF aAlarm_ElapsedOff[3] >= aAlarm_TimerOff[3] THEN
        aAlarm_Active[3] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[3] := T#0MS;
    aAlarm_ElapsedOff[3] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[3] := TRUE;
    IF NOT aAlarm_Active[3] THEN
        aAlarm_Latched[3] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[3] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 4: CYLINDER 3 COMPRESSION LOW [bar] — TRIP TYPE: LOW *)
(* --------------------------------------------------------------------------------------- *)
(* Only evaluate low threshold if dyno is actually running *)
IF (iPackML_State >= 5) AND (rCylinderPress_Cyl3 < aAlarm_TripVal[4]) THEN
    aAlarm_ElapsedOn[4] := aAlarm_ElapsedOn[4] + T#1MS;
    aAlarm_ElapsedOff[4] := T#0MS;
    IF aAlarm_ElapsedOn[4] >= aAlarm_TimerOn[4] THEN
        aAlarm_Active[4] := TRUE;
        aAlarm_Latched[4] := TRUE;
        IF aAlarm_Priority[4] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rCylinderPress_Cyl3 > (aAlarm_TripVal[4] + aAlarm_Hysteresis[4])) OR (iPackML_State < 5) THEN
    aAlarm_ElapsedOff[4] := aAlarm_ElapsedOff[4] + T#1MS;
    aAlarm_ElapsedOn[4] := T#0MS;
    IF aAlarm_ElapsedOff[4] >= aAlarm_TimerOff[4] THEN
        aAlarm_Active[4] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[4] := T#0MS;
    aAlarm_ElapsedOff[4] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[4] := TRUE;
    IF NOT aAlarm_Active[4] THEN
        aAlarm_Latched[4] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[4] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 5: CYLINDER 4 COMPRESSION LOW [bar] — TRIP TYPE: LOW *)
(* --------------------------------------------------------------------------------------- *)
(* Only evaluate low threshold if dyno is actually running *)
IF (iPackML_State >= 5) AND (rCylinderPress_Cyl4 < aAlarm_TripVal[5]) THEN
    aAlarm_ElapsedOn[5] := aAlarm_ElapsedOn[5] + T#1MS;
    aAlarm_ElapsedOff[5] := T#0MS;
    IF aAlarm_ElapsedOn[5] >= aAlarm_TimerOn[5] THEN
        aAlarm_Active[5] := TRUE;
        aAlarm_Latched[5] := TRUE;
        IF aAlarm_Priority[5] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rCylinderPress_Cyl4 > (aAlarm_TripVal[5] + aAlarm_Hysteresis[5])) OR (iPackML_State < 5) THEN
    aAlarm_ElapsedOff[5] := aAlarm_ElapsedOff[5] + T#1MS;
    aAlarm_ElapsedOn[5] := T#0MS;
    IF aAlarm_ElapsedOff[5] >= aAlarm_TimerOff[5] THEN
        aAlarm_Active[5] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[5] := T#0MS;
    aAlarm_ElapsedOff[5] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[5] := TRUE;
    IF NOT aAlarm_Active[5] THEN
        aAlarm_Latched[5] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[5] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 6: CYLINDER COMPRESSION IMBALANCE MAX [bar] — TRIP TYPE: HIGH *)
(* --------------------------------------------------------------------------------------- *)
IF (rMeasured_Compression_Imbal_bar > aAlarm_TripVal[6]) THEN
    aAlarm_ElapsedOn[6] := aAlarm_ElapsedOn[6] + T#1MS;
    aAlarm_ElapsedOff[6] := T#0MS;
    IF aAlarm_ElapsedOn[6] >= aAlarm_TimerOn[6] THEN
        aAlarm_Active[6] := TRUE;
        aAlarm_Latched[6] := TRUE;
        IF aAlarm_Priority[6] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rMeasured_Compression_Imbal_bar < (aAlarm_TripVal[6] - aAlarm_Hysteresis[6])) THEN
    aAlarm_ElapsedOff[6] := aAlarm_ElapsedOff[6] + T#1MS;
    aAlarm_ElapsedOn[6] := T#0MS;
    IF aAlarm_ElapsedOff[6] >= aAlarm_TimerOff[6] THEN
        aAlarm_Active[6] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[6] := T#0MS;
    aAlarm_ElapsedOff[6] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[6] := TRUE;
    IF NOT aAlarm_Active[6] THEN
        aAlarm_Latched[6] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[6] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 7: MAIN LUBRICATION OIL GALLERY PRESSURE LOW [bar] — TRIP TYPE: LOW *)
(* --------------------------------------------------------------------------------------- *)
(* Only evaluate low threshold if dyno is actually running *)
IF (iPackML_State >= 5) AND (rVoted_OilGalleryPress_bar < aAlarm_TripVal[7]) THEN
    aAlarm_ElapsedOn[7] := aAlarm_ElapsedOn[7] + T#1MS;
    aAlarm_ElapsedOff[7] := T#0MS;
    IF aAlarm_ElapsedOn[7] >= aAlarm_TimerOn[7] THEN
        aAlarm_Active[7] := TRUE;
        aAlarm_Latched[7] := TRUE;
        IF aAlarm_Priority[7] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rVoted_OilGalleryPress_bar > (aAlarm_TripVal[7] + aAlarm_Hysteresis[7])) OR (iPackML_State < 5) THEN
    aAlarm_ElapsedOff[7] := aAlarm_ElapsedOff[7] + T#1MS;
    aAlarm_ElapsedOn[7] := T#0MS;
    IF aAlarm_ElapsedOff[7] >= aAlarm_TimerOff[7] THEN
        aAlarm_Active[7] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[7] := T#0MS;
    aAlarm_ElapsedOff[7] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[7] := TRUE;
    IF NOT aAlarm_Active[7] THEN
        aAlarm_Latched[7] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[7] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 8: ACOUSTIC ROD KNOCK VIBRATION SPIKE [g] — TRIP TYPE: HIGH *)
(* --------------------------------------------------------------------------------------- *)
IF (aAcoustic_Band_Energy[3] > aAlarm_TripVal[8]) THEN
    aAlarm_ElapsedOn[8] := aAlarm_ElapsedOn[8] + T#1MS;
    aAlarm_ElapsedOff[8] := T#0MS;
    IF aAlarm_ElapsedOn[8] >= aAlarm_TimerOn[8] THEN
        aAlarm_Active[8] := TRUE;
        aAlarm_Latched[8] := TRUE;
        IF aAlarm_Priority[8] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (aAcoustic_Band_Energy[3] < (aAlarm_TripVal[8] - aAlarm_Hysteresis[8])) THEN
    aAlarm_ElapsedOff[8] := aAlarm_ElapsedOff[8] + T#1MS;
    aAlarm_ElapsedOn[8] := T#0MS;
    IF aAlarm_ElapsedOff[8] >= aAlarm_TimerOff[8] THEN
        aAlarm_Active[8] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[8] := T#0MS;
    aAlarm_ElapsedOff[8] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[8] := TRUE;
    IF NOT aAlarm_Active[8] THEN
        aAlarm_Latched[8] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[8] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 9: ACOUSTIC PISTON SLAP VIBRATION SPIKE [g] — TRIP TYPE: HIGH *)
(* --------------------------------------------------------------------------------------- *)
IF (aAcoustic_Band_Energy[4] > aAlarm_TripVal[9]) THEN
    aAlarm_ElapsedOn[9] := aAlarm_ElapsedOn[9] + T#1MS;
    aAlarm_ElapsedOff[9] := T#0MS;
    IF aAlarm_ElapsedOn[9] >= aAlarm_TimerOn[9] THEN
        aAlarm_Active[9] := TRUE;
        aAlarm_Latched[9] := TRUE;
        IF aAlarm_Priority[9] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (aAcoustic_Band_Energy[4] < (aAlarm_TripVal[9] - aAlarm_Hysteresis[9])) THEN
    aAlarm_ElapsedOff[9] := aAlarm_ElapsedOff[9] + T#1MS;
    aAlarm_ElapsedOn[9] := T#0MS;
    IF aAlarm_ElapsedOff[9] >= aAlarm_TimerOff[9] THEN
        aAlarm_Active[9] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[9] := T#0MS;
    aAlarm_ElapsedOff[9] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[9] := TRUE;
    IF NOT aAlarm_Active[9] THEN
        aAlarm_Latched[9] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[9] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 10: VVT CAM TIMING LAG ERROR [deg] — TRIP TYPE: HIGH *)
(* --------------------------------------------------------------------------------------- *)
IF (rMeasured_VVT_PhaseError_deg > aAlarm_TripVal[10]) THEN
    aAlarm_ElapsedOn[10] := aAlarm_ElapsedOn[10] + T#1MS;
    aAlarm_ElapsedOff[10] := T#0MS;
    IF aAlarm_ElapsedOn[10] >= aAlarm_TimerOn[10] THEN
        aAlarm_Active[10] := TRUE;
        aAlarm_Latched[10] := TRUE;
        IF aAlarm_Priority[10] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rMeasured_VVT_PhaseError_deg < (aAlarm_TripVal[10] - aAlarm_Hysteresis[10])) THEN
    aAlarm_ElapsedOff[10] := aAlarm_ElapsedOff[10] + T#1MS;
    aAlarm_ElapsedOn[10] := T#0MS;
    IF aAlarm_ElapsedOff[10] >= aAlarm_TimerOff[10] THEN
        aAlarm_Active[10] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[10] := T#0MS;
    aAlarm_ElapsedOff[10] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[10] := TRUE;
    IF NOT aAlarm_Active[10] THEN
        aAlarm_Latched[10] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[10] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 11: DYNO INVERTER IGBT JUNCTION OVERHEAT [deg C] — TRIP TYPE: HIGH *)
(* --------------------------------------------------------------------------------------- *)
IF (rDynoInverter_IGBT_Temp > aAlarm_TripVal[11]) THEN
    aAlarm_ElapsedOn[11] := aAlarm_ElapsedOn[11] + T#1MS;
    aAlarm_ElapsedOff[11] := T#0MS;
    IF aAlarm_ElapsedOn[11] >= aAlarm_TimerOn[11] THEN
        aAlarm_Active[11] := TRUE;
        aAlarm_Latched[11] := TRUE;
        IF aAlarm_Priority[11] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (rDynoInverter_IGBT_Temp < (aAlarm_TripVal[11] - aAlarm_Hysteresis[11])) THEN
    aAlarm_ElapsedOff[11] := aAlarm_ElapsedOff[11] + T#1MS;
    aAlarm_ElapsedOn[11] := T#0MS;
    IF aAlarm_ElapsedOff[11] >= aAlarm_TimerOff[11] THEN
        aAlarm_Active[11] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[11] := T#0MS;
    aAlarm_ElapsedOff[11] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[11] := TRUE;
    IF NOT aAlarm_Active[11] THEN
        aAlarm_Latched[11] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[11] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* ALARM 12: DRIVESHAFT TORSIONAL VIBRATION AMPLITUDE [Nm] — TRIP TYPE: HIGH *)
(* --------------------------------------------------------------------------------------- *)
IF (ABS(rVoted_TorqueFlange_Nm) > aAlarm_TripVal[12]) THEN
    aAlarm_ElapsedOn[12] := aAlarm_ElapsedOn[12] + T#1MS;
    aAlarm_ElapsedOff[12] := T#0MS;
    IF aAlarm_ElapsedOn[12] >= aAlarm_TimerOn[12] THEN
        aAlarm_Active[12] := TRUE;
        aAlarm_Latched[12] := TRUE;
        IF aAlarm_Priority[12] >= 4 THEN
            bCriticalSafetyTrip := TRUE;
        END_IF;
    END_IF;
ELSIF (ABS(rVoted_TorqueFlange_Nm) < (aAlarm_TripVal[12] - aAlarm_Hysteresis[12])) THEN
    aAlarm_ElapsedOff[12] := aAlarm_ElapsedOff[12] + T#1MS;
    aAlarm_ElapsedOn[12] := T#0MS;
    IF aAlarm_ElapsedOff[12] >= aAlarm_TimerOff[12] THEN
        aAlarm_Active[12] := FALSE;
    END_IF;
ELSE
    aAlarm_ElapsedOn[12] := T#0MS;
    aAlarm_ElapsedOff[12] := T#0MS;
END_IF;

(* Operator Alarm Acknowledgment & Unlatch *)
IF bAckAlarms THEN
    aAlarm_Acked[12] := TRUE;
    IF NOT aAlarm_Active[12] THEN
        aAlarm_Latched[12] := FALSE;
    END_IF;
END_IF;

IF aAlarm_Latched[12] THEN
    iActiveAlarmCount := iActiveAlarmCount + 1;
END_IF;


(* ======================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS  *)
(* DUAL-CHANNEL REDUNDANT MONITORING WITH 20ms CROSS-DISCREPANCY TIMERS & STO TRIPS       *)
(* ======================================================================================= *)

(* Dual-Channel Cat 4 / PL e Check: Acoustic Blast Enclosure Doors *)
IF (bAcousticEnclosure_Closed_ChA XOR bAcousticEnclosure_Closed_ChB) THEN
    tSafety_DiscrepancyTimer_Doors := tSafety_DiscrepancyTimer_Doors + T#1MS;
    IF tSafety_DiscrepancyTimer_Doors >= tSafety_MaxDiscrepancyTime THEN
        bSafety_Enclosure_DualOK := FALSE;
        bCriticalSafetyTrip := TRUE;
    END_IF;
ELSE
    tSafety_DiscrepancyTimer_Doors := T#0MS;
    bSafety_Enclosure_DualOK := bAcousticEnclosure_Closed_ChA AND bAcousticEnclosure_Closed_ChB;
END_IF;

(* Dual-Channel Cat 4 / PL e Check: Flywheel Containment Guard *)
IF (bFlywheelBlastGuard_Locked_ChA XOR bFlywheelBlastGuard_Locked_ChB) THEN
    tSafety_DiscrepancyTimer_Guards := tSafety_DiscrepancyTimer_Guards + T#1MS;
    IF tSafety_DiscrepancyTimer_Guards >= tSafety_MaxDiscrepancyTime THEN
        bSafety_Flywheel_DualOK := FALSE;
        bCriticalSafetyTrip := TRUE;
    END_IF;
ELSE
    tSafety_DiscrepancyTimer_Guards := T#0MS;
    bSafety_Flywheel_DualOK := bFlywheelBlastGuard_Locked_ChA AND bFlywheelBlastGuard_Locked_ChB;
END_IF;

(* Dual-Channel Cat 4 / PL e Check: Tooling Nest Hydraulic Clamps *)
IF (bEngineNest_Clamped_ChA XOR bEngineNest_Clamped_ChB) THEN
    tSafety_DiscrepancyTimer_Clamps := tSafety_DiscrepancyTimer_Clamps + T#1MS;
    IF tSafety_DiscrepancyTimer_Clamps >= tSafety_MaxDiscrepancyTime THEN
        bSafety_NestClamp_DualOK := FALSE;
        bCriticalSafetyTrip := TRUE;
    END_IF;
ELSE
    tSafety_DiscrepancyTimer_Clamps := T#0MS;
    bSafety_NestClamp_DualOK := bEngineNest_Clamped_ChA AND bEngineNest_Clamped_ChB;
END_IF;

(* Dual-Channel Cat 4 / PL e Check: Spline Drive Coupling Mechanism *)
IF (bSplineDrive_Engaged_ChA XOR bSplineDrive_Engaged_ChB) THEN
    tSafety_DiscrepancyTimer_Spline := tSafety_DiscrepancyTimer_Spline + T#1MS;
    IF tSafety_DiscrepancyTimer_Spline >= tSafety_MaxDiscrepancyTime THEN
        bSafety_SplineDrive_DualOK := FALSE;
        bCriticalSafetyTrip := TRUE;
    END_IF;
ELSE
    tSafety_DiscrepancyTimer_Spline := T#0MS;
    bSafety_SplineDrive_DualOK := bSplineDrive_Engaged_ChA AND bSplineDrive_Engaged_ChB;
END_IF;

(* Dual-Channel Cat 4 / PL e Check: Emergency Disc Brake Pressure *)
IF (bEmergencyBrake_Pressure_ChA XOR bEmergencyBrake_Pressure_ChB) THEN
    tSafety_DiscrepancyTimer_Brake := tSafety_DiscrepancyTimer_Brake + T#1MS;
    IF tSafety_DiscrepancyTimer_Brake >= tSafety_MaxDiscrepancyTime THEN
        bSafety_EmergencyBrake_DualOK := FALSE;
        bCriticalSafetyTrip := TRUE;
    END_IF;
ELSE
    tSafety_DiscrepancyTimer_Brake := T#0MS;
    bSafety_EmergencyBrake_DualOK := bEmergencyBrake_Pressure_ChA AND bEmergencyBrake_Pressure_ChB;
END_IF;

(* Dual-Channel Cat 4 / PL e Check: Dyno Safe Torque Off Feedback *)
IF (bDrive_STO_Feedback_ChA XOR bDrive_STO_Feedback_ChB) THEN
    tSafety_DiscrepancyTimer_STO := tSafety_DiscrepancyTimer_STO + T#1MS;
    IF tSafety_DiscrepancyTimer_STO >= tSafety_MaxDiscrepancyTime THEN
        bSafety_STO_DualOK := FALSE;
        bCriticalSafetyTrip := TRUE;
    END_IF;
ELSE
    tSafety_DiscrepancyTimer_STO := T#0MS;
    bSafety_STO_DualOK := bDrive_STO_Feedback_ChA AND bDrive_STO_Feedback_ChB;
END_IF;

(* Global Emergency Stop Circuit Evaluation (Active LOW in field) *)
IF NOT bEmergencyStopCircuit THEN
    bCriticalSafetyTrip := TRUE;
END_IF;

(* Comprehensive Safety Trip Execution (< 20 ms Fast Dump) *)
IF bCriticalSafetyTrip THEN
    bDyno_InverterEnable := FALSE;
    bDyno_STO_Command := TRUE;            (* De-energize STO coils *)
    bEmergencyBrake_DiscClamp := TRUE;     (* Dump pneumatic disc brake *)
    rDyno_TorqueCommand_Nm := 0.0;
    rDyno_SpeedCommand_RPM := 0.0;
    bPreLube_AuxPump_Run := FALSE;
    rOilPressure_ServoValve_Pct := 0.0;
    rVVT_Intake_OCV_PWM_Pct := 0.0;
END_IF;


(* ======================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME CPK SPC       *)
(* ANSI/ISA-18.2 ALARM WORDS, STATUS REGISTERS & ONLINE STATISTICAL QUALITY CONTROL        *)
(* ======================================================================================= *)

(* --- SECTION 7.1: TELEMETRY STATUS WORD 1 (SYSTEM SUPERVISION & ACTUATOR FLAGS) --- *)
dwStatusWord1 := 16#00000000;
IF bMasterEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF NOT bEmergencyStopCircuit THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bResetSystem THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bProductionRunRequest THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bEngineNest_Clamped_ChA AND bEngineNest_Clamped_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bSplineDrive_Engaged_ChA AND bSplineDrive_Engaged_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bAcousticEnclosure_Closed_ChA AND bAcousticEnclosure_Closed_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bFlywheelBlastGuard_Locked_ChA AND bFlywheelBlastGuard_Locked_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(diPackML_CurrentState AND 16#0F), 8);
IF bDyno_InverterEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;
IF bDyno_STO_Command THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;
IF bEmergencyBrake_DiscClamp THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;
IF bPreLube_AuxPump_Run THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;
IF bCriticalSafetyTrip THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF;
IF bPart_OverallVerdict_Pass THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF;
IF bPart_OverallVerdict_Fail THEN dwStatusWord1 := dwStatusWord1 OR 16#00040000; END_IF;
IF bPart_TestComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00080000; END_IF;
IF bDotPeenMarker_Trigger THEN dwStatusWord1 := dwStatusWord1 OR 16#00100000; END_IF;
IF bOutfeedConveyor_ReleaseRequest THEN dwStatusWord1 := dwStatusWord1 OR 16#00200000; END_IF;

(* --- SECTION 7.2: TELEMETRY STATUS WORD 2 (2oo3 TMR SENSOR HEALTH & DEGRADATION) --- *)
dwStatusWord2 := 16#00000000;
IF bTorque_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF bTorque_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF bTorque_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iTorque_DegradationMode AND 16#03), 3);
IF bAngle_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF bAngle_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF bAngle_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;
dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iAngle_DegradationMode AND 16#03), 8);
IF bOil_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;
IF bOil_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;
IF bOil_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF;
dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iOil_DegradationMode AND 16#03), 13);
IF bSpeed_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF;
IF bSpeed_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF;
IF bSpeed_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF;
dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iSpeed_DegradationMode AND 16#03), 18);
IF bMAP_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF;
IF bMAP_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00200000; END_IF;
IF bMAP_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00400000; END_IF;
dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iMAP_DegradationMode AND 16#03), 23);

(* --- SECTION 7.3: TELEMETRY STATUS WORD 3 (INVERTER & CELL THERMAL STATUS) --- *)
dwStatusWord3 := 16#00000000;
IF (rDynoInverter_DC_BusVoltage >= 550.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF (rDynoInverter_IGBT_Temp <= 95.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF (rDynoMotor_Stator_Temp <= 140.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF (rDynoBearing_Vib_RMS <= 4.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF (rOilSupply_Temperature >= 75.0) AND (rOilSupply_Temperature <= 95.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF (rOilFilter_DeltaP <= 2.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF (rCoolant_Supply_Pressure >= 1.2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;

(* --- SECTION 7.4: TELEMETRY STATUS WORD 4 (16-STAGE PACKML STEP COMPLETIONS) --- *)
dwStatusWord4 := 16#00000000;
IF bStep_Docking_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bStep_SplineEngage_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bStep_PreLube_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bStep_Breakaway_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF bStep_Motoring1200_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF bStep_Compression_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;
IF bStep_VVTStep_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;
IF bStep_AcousticKnock_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;
IF bStep_PowerSweep3000_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000100; END_IF;
IF bStep_CoastDown_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000200; END_IF;
IF bStep_ScavengeDrain_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000400; END_IF;
IF bStep_DriveDecouple_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000800; END_IF;
IF bStep_Outfeed_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00001000; END_IF;
IF bStep_RejectTag_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00002000; END_IF;
IF bStep_AbortTrip_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00004000; END_IF;

(* --- SECTION 7.5: ISA-18.2 TELEMETRY ALARM WORDS (dwAlarmWord1..8) --- *)
dwAlarmWord1 := 16#00000000; (* Alarms 1..12 Currently Active *)
dwAlarmWord2 := 16#00000000; (* Alarms 1..12 Latched Unacknowledged *)
dwAlarmWord3 := 16#00000000; (* Alarms 1..12 Acknowledged *)
dwAlarmWord4 := 16#00000000; (* Alarms 1..12 Priority >= 3 High *)
dwAlarmWord5 := 16#00000000; (* Alarms 1..12 Priority = 4 Critical *)
IF aAlarm_Active[1] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF aAlarm_Latched[1] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF aAlarm_Acked[1] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;
IF aAlarm_Priority[1] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;
IF aAlarm_Priority[1] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF;
IF aAlarm_Active[2] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF aAlarm_Latched[2] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF aAlarm_Acked[2] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF;
IF aAlarm_Priority[2] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF;
IF aAlarm_Priority[2] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF;
IF aAlarm_Active[3] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF aAlarm_Latched[3] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF aAlarm_Acked[3] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF;
IF aAlarm_Priority[3] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF;
IF aAlarm_Priority[3] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF;
IF aAlarm_Active[4] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF aAlarm_Latched[4] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF aAlarm_Acked[4] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; END_IF;
IF aAlarm_Priority[4] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; END_IF;
IF aAlarm_Priority[4] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF;
IF aAlarm_Active[5] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF aAlarm_Latched[5] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF aAlarm_Acked[5] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; END_IF;
IF aAlarm_Priority[5] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000010; END_IF;
IF aAlarm_Priority[5] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF;
IF aAlarm_Active[6] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF aAlarm_Latched[6] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF aAlarm_Acked[6] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; END_IF;
IF aAlarm_Priority[6] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; END_IF;
IF aAlarm_Priority[6] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; END_IF;
IF aAlarm_Active[7] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF aAlarm_Latched[7] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF aAlarm_Acked[7] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000040; END_IF;
IF aAlarm_Priority[7] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000040; END_IF;
IF aAlarm_Priority[7] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; END_IF;
IF aAlarm_Active[8] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;
IF aAlarm_Latched[8] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;
IF aAlarm_Acked[8] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000080; END_IF;
IF aAlarm_Priority[8] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000080; END_IF;
IF aAlarm_Priority[8] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; END_IF;
IF aAlarm_Active[9] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;
IF aAlarm_Latched[9] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF;
IF aAlarm_Acked[9] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000100; END_IF;
IF aAlarm_Priority[9] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000100; END_IF;
IF aAlarm_Priority[9] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000100; END_IF;
IF aAlarm_Active[10] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;
IF aAlarm_Latched[10] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF;
IF aAlarm_Acked[10] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000200; END_IF;
IF aAlarm_Priority[10] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000200; END_IF;
IF aAlarm_Priority[10] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000200; END_IF;
IF aAlarm_Active[11] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; END_IF;
IF aAlarm_Latched[11] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; END_IF;
IF aAlarm_Acked[11] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000400; END_IF;
IF aAlarm_Priority[11] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000400; END_IF;
IF aAlarm_Priority[11] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000400; END_IF;
IF aAlarm_Active[12] THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; END_IF;
IF aAlarm_Latched[12] THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; END_IF;
IF aAlarm_Acked[12] THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000800; END_IF;
IF aAlarm_Priority[12] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000800; END_IF;
IF aAlarm_Priority[12] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000800; END_IF;

dwAlarmWord6 := 16#00000000; (* Accelerometer & Sensor Loop IEPE Faults *)
IF NOT bVibSensorHealth_MainBearing THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
IF NOT bVibSensorHealth_IntakeHead THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;
IF NOT bVibSensorHealth_ExhaustHead THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;
IF NOT bVibSensorHealth_TimingCover THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;
IF NOT bCamSensorHealth_Intake THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000010; END_IF;
IF NOT bCamSensorHealth_Exhaust THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000020; END_IF;

dwAlarmWord7 := 16#00000000; (* Safety Interlock & Door Guard Trips *)
IF NOT bSafety_Enclosure_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
IF NOT bSafety_Flywheel_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;
IF NOT bSafety_NestClamp_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;
IF NOT bSafety_SplineDrive_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000008; END_IF;
IF NOT bSafety_EmergencyBrake_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000010; END_IF;
IF NOT bSafety_STO_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000020; END_IF;

dwAlarmWord8 := 16#00000000; (* Statistical Process Capability Cpk Warnings (< 1.33) *)
IF rSPC_Cpk_Breakaway < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF rSPC_Cpk_Comp1 < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF rSPC_Cpk_OilPress < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;
IF rSPC_Cpk_KnockRMS < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;
IF rSPC_Cpk_VVTError < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;

(* --- SECTION 7.6: REAL-TIME STATISTICAL PROCESS CONTROL (SPC) & CPK CALCULATION --- *)
(* Triggered on successful completion of engine test cycle *)
IF bPart_TestComplete AND (iPackML_PrevState = 13) AND (tStateDwellTimer = T#1MS) THEN
    (* 1. Push latest measurements into 50-sample circular FIFO buffers *)
    aSPC_BreakawayTorque[iSPC_BufferPointer] := rMeasured_BreakawayTorque_Nm;
    aSPC_Compression_Cyl1[iSPC_BufferPointer] := rMeasured_Compression_Cyl1_bar;
    aSPC_Compression_Cyl2[iSPC_BufferPointer] := rMeasured_Compression_Cyl2_bar;
    aSPC_Compression_Cyl3[iSPC_BufferPointer] := rMeasured_Compression_Cyl3_bar;
    aSPC_Compression_Cyl4[iSPC_BufferPointer] := rMeasured_Compression_Cyl4_bar;
    aSPC_OilGalleryPress[iSPC_BufferPointer]  := rMeasured_OilGalleryPress_Peak;
    aSPC_Knock_RodBearing[iSPC_BufferPointer] := rMeasured_Knock_RodBearing_g;
    aSPC_VVT_PhaseError[iSPC_BufferPointer]   := rMeasured_VVT_PhaseError_deg;
    iSPC_BufferPointer := iSPC_BufferPointer + 1;
    IF iSPC_BufferPointer > 50 THEN
        iSPC_BufferPointer := 1;
    END_IF;

    (* Metric: Breakaway — LSL = 10.00, USL = 45.00 *)
    rSPC_RunningSum := 0.0;
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[1];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[2];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[3];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[4];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[5];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[6];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[7];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[8];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[9];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[10];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[11];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[12];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[13];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[14];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[15];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[16];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[17];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[18];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[19];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[20];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[21];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[22];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[23];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[24];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[25];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[26];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[27];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[28];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[29];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[30];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[31];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[32];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[33];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[34];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[35];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[36];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[37];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[38];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[39];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[40];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[41];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[42];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[43];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[44];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[45];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[46];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[47];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[48];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[49];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_BreakawayTorque[50];
    rSPC_Mean_Breakaway := rSPC_RunningSum / 50.0;
    rSPC_RunningSumSq := 0.0;
    rSPC_Diff := aSPC_BreakawayTorque[1] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[2] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[3] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[4] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[5] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[6] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[7] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[8] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[9] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[10] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[11] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[12] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[13] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[14] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[15] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[16] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[17] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[18] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[19] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[20] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[21] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[22] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[23] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[24] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[25] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[26] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[27] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[28] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[29] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[30] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[31] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[32] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[33] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[34] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[35] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[36] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[37] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[38] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[39] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[40] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[41] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[42] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[43] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[44] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[45] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[46] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[47] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[48] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[49] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_BreakawayTorque[50] - rSPC_Mean_Breakaway;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Variance := rSPC_RunningSumSq / 49.0;
    IF rSPC_Variance > 0.000001 THEN
        rSPC_StdDev_Breakaway := SQRT(rSPC_Variance);
    ELSE
        rSPC_StdDev_Breakaway := 0.001;
    END_IF;
    (* Cpk Index Calculation: min(USL - Mean, Mean - LSL) / (3 * Sigma) *)
    IF ((45.00 - rSPC_Mean_Breakaway) < (rSPC_Mean_Breakaway - 10.00)) THEN
        rSPC_Cpk_Breakaway := (45.00 - rSPC_Mean_Breakaway) / (3.0 * rSPC_StdDev_Breakaway);
    ELSE
        rSPC_Cpk_Breakaway := (rSPC_Mean_Breakaway - 10.00) / (3.0 * rSPC_StdDev_Breakaway);
    END_IF;

    (* Metric: Comp1 — LSL = 9.00, USL = 13.50 *)
    rSPC_RunningSum := 0.0;
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[1];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[2];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[3];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[4];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[5];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[6];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[7];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[8];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[9];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[10];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[11];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[12];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[13];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[14];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[15];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[16];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[17];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[18];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[19];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[20];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[21];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[22];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[23];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[24];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[25];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[26];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[27];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[28];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[29];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[30];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[31];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[32];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[33];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[34];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[35];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[36];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[37];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[38];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[39];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[40];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[41];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[42];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[43];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[44];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[45];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[46];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[47];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[48];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[49];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Compression_Cyl1[50];
    rSPC_Mean_Comp1 := rSPC_RunningSum / 50.0;
    rSPC_RunningSumSq := 0.0;
    rSPC_Diff := aSPC_Compression_Cyl1[1] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[2] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[3] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[4] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[5] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[6] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[7] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[8] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[9] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[10] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[11] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[12] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[13] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[14] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[15] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[16] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[17] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[18] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[19] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[20] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[21] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[22] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[23] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[24] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[25] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[26] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[27] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[28] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[29] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[30] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[31] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[32] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[33] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[34] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[35] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[36] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[37] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[38] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[39] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[40] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[41] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[42] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[43] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[44] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[45] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[46] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[47] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[48] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[49] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Compression_Cyl1[50] - rSPC_Mean_Comp1;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Variance := rSPC_RunningSumSq / 49.0;
    IF rSPC_Variance > 0.000001 THEN
        rSPC_StdDev_Comp1 := SQRT(rSPC_Variance);
    ELSE
        rSPC_StdDev_Comp1 := 0.001;
    END_IF;
    (* Cpk Index Calculation: min(USL - Mean, Mean - LSL) / (3 * Sigma) *)
    IF ((13.50 - rSPC_Mean_Comp1) < (rSPC_Mean_Comp1 - 9.00)) THEN
        rSPC_Cpk_Comp1 := (13.50 - rSPC_Mean_Comp1) / (3.0 * rSPC_StdDev_Comp1);
    ELSE
        rSPC_Cpk_Comp1 := (rSPC_Mean_Comp1 - 9.00) / (3.0 * rSPC_StdDev_Comp1);
    END_IF;

    (* Metric: OilPress — LSL = 3.00, USL = 6.50 *)
    rSPC_RunningSum := 0.0;
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[1];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[2];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[3];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[4];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[5];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[6];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[7];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[8];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[9];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[10];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[11];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[12];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[13];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[14];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[15];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[16];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[17];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[18];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[19];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[20];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[21];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[22];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[23];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[24];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[25];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[26];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[27];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[28];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[29];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[30];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[31];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[32];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[33];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[34];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[35];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[36];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[37];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[38];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[39];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[40];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[41];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[42];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[43];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[44];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[45];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[46];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[47];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[48];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[49];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_OilGalleryPress[50];
    rSPC_Mean_OilPress := rSPC_RunningSum / 50.0;
    rSPC_RunningSumSq := 0.0;
    rSPC_Diff := aSPC_OilGalleryPress[1] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[2] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[3] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[4] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[5] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[6] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[7] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[8] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[9] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[10] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[11] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[12] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[13] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[14] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[15] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[16] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[17] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[18] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[19] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[20] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[21] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[22] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[23] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[24] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[25] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[26] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[27] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[28] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[29] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[30] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[31] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[32] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[33] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[34] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[35] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[36] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[37] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[38] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[39] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[40] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[41] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[42] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[43] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[44] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[45] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[46] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[47] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[48] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[49] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_OilGalleryPress[50] - rSPC_Mean_OilPress;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Variance := rSPC_RunningSumSq / 49.0;
    IF rSPC_Variance > 0.000001 THEN
        rSPC_StdDev_OilPress := SQRT(rSPC_Variance);
    ELSE
        rSPC_StdDev_OilPress := 0.001;
    END_IF;
    (* Cpk Index Calculation: min(USL - Mean, Mean - LSL) / (3 * Sigma) *)
    IF ((6.50 - rSPC_Mean_OilPress) < (rSPC_Mean_OilPress - 3.00)) THEN
        rSPC_Cpk_OilPress := (6.50 - rSPC_Mean_OilPress) / (3.0 * rSPC_StdDev_OilPress);
    ELSE
        rSPC_Cpk_OilPress := (rSPC_Mean_OilPress - 3.00) / (3.0 * rSPC_StdDev_OilPress);
    END_IF;

    (* Metric: KnockRMS — LSL = 0.00, USL = 2.80 *)
    rSPC_RunningSum := 0.0;
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[1];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[2];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[3];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[4];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[5];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[6];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[7];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[8];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[9];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[10];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[11];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[12];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[13];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[14];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[15];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[16];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[17];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[18];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[19];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[20];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[21];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[22];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[23];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[24];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[25];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[26];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[27];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[28];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[29];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[30];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[31];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[32];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[33];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[34];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[35];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[36];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[37];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[38];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[39];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[40];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[41];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[42];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[43];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[44];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[45];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[46];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[47];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[48];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[49];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_Knock_RodBearing[50];
    rSPC_Mean_KnockRMS := rSPC_RunningSum / 50.0;
    rSPC_RunningSumSq := 0.0;
    rSPC_Diff := aSPC_Knock_RodBearing[1] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[2] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[3] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[4] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[5] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[6] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[7] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[8] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[9] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[10] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[11] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[12] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[13] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[14] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[15] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[16] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[17] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[18] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[19] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[20] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[21] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[22] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[23] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[24] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[25] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[26] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[27] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[28] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[29] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[30] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[31] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[32] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[33] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[34] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[35] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[36] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[37] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[38] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[39] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[40] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[41] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[42] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[43] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[44] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[45] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[46] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[47] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[48] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[49] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_Knock_RodBearing[50] - rSPC_Mean_KnockRMS;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Variance := rSPC_RunningSumSq / 49.0;
    IF rSPC_Variance > 0.000001 THEN
        rSPC_StdDev_KnockRMS := SQRT(rSPC_Variance);
    ELSE
        rSPC_StdDev_KnockRMS := 0.001;
    END_IF;
    (* Cpk Index Calculation: min(USL - Mean, Mean - LSL) / (3 * Sigma) *)
    rSPC_Cpk_KnockRMS := (2.80 - rSPC_Mean_KnockRMS) / (3.0 * rSPC_StdDev_KnockRMS);

    (* Metric: VVTError — LSL = 0.00, USL = 2.50 *)
    rSPC_RunningSum := 0.0;
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[1];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[2];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[3];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[4];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[5];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[6];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[7];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[8];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[9];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[10];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[11];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[12];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[13];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[14];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[15];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[16];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[17];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[18];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[19];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[20];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[21];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[22];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[23];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[24];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[25];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[26];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[27];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[28];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[29];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[30];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[31];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[32];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[33];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[34];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[35];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[36];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[37];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[38];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[39];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[40];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[41];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[42];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[43];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[44];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[45];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[46];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[47];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[48];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[49];
    rSPC_RunningSum := rSPC_RunningSum + aSPC_VVT_PhaseError[50];
    rSPC_Mean_VVTError := rSPC_RunningSum / 50.0;
    rSPC_RunningSumSq := 0.0;
    rSPC_Diff := aSPC_VVT_PhaseError[1] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[2] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[3] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[4] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[5] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[6] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[7] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[8] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[9] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[10] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[11] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[12] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[13] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[14] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[15] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[16] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[17] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[18] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[19] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[20] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[21] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[22] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[23] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[24] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[25] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[26] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[27] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[28] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[29] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[30] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[31] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[32] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[33] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[34] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[35] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[36] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[37] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[38] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[39] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[40] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[41] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[42] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[43] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[44] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[45] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[46] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[47] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[48] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[49] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Diff := aSPC_VVT_PhaseError[50] - rSPC_Mean_VVTError;
    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);
    rSPC_Variance := rSPC_RunningSumSq / 49.0;
    IF rSPC_Variance > 0.000001 THEN
        rSPC_StdDev_VVTError := SQRT(rSPC_Variance);
    ELSE
        rSPC_StdDev_VVTError := 0.001;
    END_IF;
    (* Cpk Index Calculation: min(USL - Mean, Mean - LSL) / (3 * Sigma) *)
    rSPC_Cpk_VVTError := (2.50 - rSPC_Mean_VVTError) / (3.0 * rSPC_StdDev_VVTError);

END_IF;

END_FUNCTION_BLOCK