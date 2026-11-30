FUNCTION_BLOCK FB_Automotive_Powertrain_TransmissionEOL_SpinTest15kRPM
(* ======================================================================================= *)
(* LUMINA ADVANCED INDUSTRIAL AUTOMATION SYNTHETIC DATASET — CYBER-PHYSICAL SYSTEMS        *)
(* DOMAIN: AUTOMOTIVE & COMMERCIAL VEHICLES — POWERTRAIN & TRANSMISSION END-OF-LINE TESTING*)
(* SYSTEM: AUTOMATED HIGH-SPEED DUAL-CLUTCH TRANSMISSION (DCT) & EV E-AXLE SPIN TEST STAND  *)
(*         15,000 RPM INPUT / DUAL 250 kW REGENERATIVE LOAD DYNAMOMETERS                    *)
(* FEATURING: 2oo3 TMR TRANSDUCERS (SPEED, TORQUE, OIL TEMP, HYD PRESSURE, VIBRATION),     *)
(*            DYNAMIC SHIFT FORK SYNCHRONIZER FRICTION OBSERVER (F_sync = mu * F_act / sin),*)
(*            REAL-TIME 8-ORDER GEAR MESH TOOTH ACOUSTIC VIBRATION TRACKING,                *)
(*            CLOSED-LOOP OIL TEMPERATURE CONDITIONING (+/- 0.5 C STABILITY),               *)
(*            DYNAMIC PARK LOCK RATCHET ENGAGEMENT & 1,500 NM STATIC HOLDING TEST,          *)
(*            RECEDING-HORIZON MPC OPTIMIZER WITH UNROLLED HORIZON N=8 & PGD,              *)
(*            16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE,                *)
(*            ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS,             *)
(*            ISO 13849-1 CATEGORY 4 PL e / SIL 3 HIGH-SPEED BLAST CONTAINMENT SAFETY SIF,  *)
(*            32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS & ONLINE CPK SPC METRICS    *)
(* ======================================================================================= *)

VAR_INPUT
    (* Master Supervisory Commands & Timing Clocks *)
    bClock_1ms_Pulse                : BOOL;         (* Real-time deterministic 1ms execution heartbeat [-] *)
    bMasterEnable                   : BOOL;         (* Master test stand safety supervisory enable interlock [-] *)
    bEmergencyStopCircuit           : BOOL;         (* Cell emergency stop safety circuit loop status (active LOW in field) [-] *)
    bResetSystem                    : BOOL;         (* Manual operator cell reset command pulse [-] *)
    bAckAlarms                      : BOOL;         (* Operator alarm acknowledge push button [-] *)
    bProductionRunRequest           : BOOL;         (* Supervisory SCADA request to execute automatic spin test cycle [-] *)
    bManualJogRequest               : BOOL;         (* Maintenance manual jog mode selector switch [-] *)
    bCalibrationModeRequest         : BOOL;         (* High-precision transducer recalibration mode request [-] *)
    diRecipeID                      : DINT := 201;  (* Transmission family recipe ID (201: 7-Spd Wet DCT, 202: 8-Spd Dry DCT, 203: EV 2-Spd E-Axle) [-] *)
    diTransmissionSerialNumber      : DINT := 87654321; (* Unique 64-bit transmission RFID tracking serial number [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 1: Input Shaft High-Speed Optical Resolvers *)
    rInputShaftSpeed_ChA            : REAL;         (* High-speed optical rotary encoder Channel A [rpm] (-16000.0 .. 16000.0) *)
    rInputShaftSpeed_ChB            : REAL;         (* High-speed optical rotary encoder Channel B [rpm] (-16000.0 .. 16000.0) *)
    rInputShaftSpeed_ChC            : REAL;         (* High-speed optical rotary encoder Channel C [rpm] (-16000.0 .. 16000.0) *)
    bInputSpeedHealth_ChA           : BOOL := TRUE; (* Speed resolver sine/cosine carrier excitation health Channel A [-] *)
    bInputSpeedHealth_ChB           : BOOL := TRUE; (* Speed resolver sine/cosine carrier excitation health Channel B [-] *)
    bInputSpeedHealth_ChC           : BOOL := TRUE; (* Speed resolver sine/cosine carrier excitation health Channel C [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 2: Dyno 1 Left Axle Output Torque Flanges *)
    rDyno1_LeftTorque_ChA           : REAL;         (* Dynamic telemetry torque flange Left Axle Channel A [Nm] (-2500.0 .. 2500.0) *)
    rDyno1_LeftTorque_ChB           : REAL;         (* Dynamic telemetry torque flange Left Axle Channel B [Nm] (-2500.0 .. 2500.0) *)
    rDyno1_LeftTorque_ChC           : REAL;         (* Dynamic telemetry torque flange Left Axle Channel C [Nm] (-2500.0 .. 2500.0) *)
    bDyno1TorqueHealth_ChA          : BOOL := TRUE; (* Left torque flange strain gauge bridge excitation Channel A [-] *)
    bDyno1TorqueHealth_ChB          : BOOL := TRUE; (* Left torque flange strain gauge bridge excitation Channel B [-] *)
    bDyno1TorqueHealth_ChC          : BOOL := TRUE; (* Left torque flange strain gauge bridge excitation Channel C [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 3: Dyno 2 Right Axle Output Torque Flanges *)
    rDyno2_RightTorque_ChA          : REAL;         (* Dynamic telemetry torque flange Right Axle Channel A [Nm] (-2500.0 .. 2500.0) *)
    rDyno2_RightTorque_ChB          : REAL;         (* Dynamic telemetry torque flange Right Axle Channel B [Nm] (-2500.0 .. 2500.0) *)
    rDyno2_RightTorque_ChC          : REAL;         (* Dynamic telemetry torque flange Right Axle Channel C [Nm] (-2500.0 .. 2500.0) *)
    bDyno2TorqueHealth_ChA          : BOOL := TRUE; (* Right torque flange strain gauge bridge excitation Channel A [-] *)
    bDyno2TorqueHealth_ChB          : BOOL := TRUE; (* Right torque flange strain gauge bridge excitation Channel B [-] *)
    bDyno2TorqueHealth_ChC          : BOOL := TRUE; (* Right torque flange strain gauge bridge excitation Channel C [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 4: Transmission Sump Oil Temperature RTDs *)
    rOilTemp_Sump_ChA               : REAL;         (* 4-wire Pt100 RTD sump oil temperature Channel A [deg C] (-20.0 .. 150.0) *)
    rOilTemp_Sump_ChB               : REAL;         (* 4-wire Pt100 RTD sump oil temperature Channel B [deg C] (-20.0 .. 150.0) *)
    rOilTemp_Sump_ChC               : REAL;         (* 4-wire Pt100 RTD sump oil temperature Channel C [deg C] (-20.0 .. 150.0) *)
    bOilTempHealth_ChA              : BOOL := TRUE; (* RTD lead resistance & open circuit monitoring Channel A [-] *)
    bOilTempHealth_ChB              : BOOL := TRUE; (* RTD lead resistance & open circuit monitoring Channel B [-] *)
    bOilTempHealth_ChC              : BOOL := TRUE; (* RTD lead resistance & open circuit monitoring Channel C [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 5: Main Line Hydraulic Pressure Transducers *)
    rMainLinePress_ChA              : REAL;         (* Piezoresistive pressure transmitter Channel A [bar] (0.0 .. 40.0) *)
    rMainLinePress_ChB              : REAL;         (* Piezoresistive pressure transmitter Channel B [bar] (0.0 .. 40.0) *)
    rMainLinePress_ChC              : REAL;         (* Piezoresistive pressure transmitter Channel C [bar] (0.0 .. 40.0) *)
    bMainLinePressHealth_ChA        : BOOL := TRUE; (* Pressure transducer 4-20mA loop integrity Channel A [-] *)
    bMainLinePressHealth_ChB        : BOOL := TRUE; (* Pressure transducer 4-20mA loop integrity Channel B [-] *)
    bMainLinePressHealth_ChC        : BOOL := TRUE; (* Pressure transducer 4-20mA loop integrity Channel C [-] *)

    (* High-Frequency Piezoelectric Casing Accelerometers (IEPE 10 kHz Bandwidth) *)
    rVib_InputShaft_Front_g         : REAL;         (* Input shaft front bearing radial vibration [g] (-100.0 .. 100.0) *)
    rVib_InputShaft_Rear_g          : REAL;         (* Input shaft rear bearing radial vibration [g] (-100.0 .. 100.0) *)
    rVib_Countershaft_Odd_g         : REAL;         (* Odd gear countershaft casing vibration [g] (-100.0 .. 100.0) *)
    rVib_Countershaft_Even_g        : REAL;         (* Even gear countershaft casing vibration [g] (-100.0 .. 100.0) *)
    rVib_Differential_Left_g        : REAL;         (* Differential side bearing left vibration [g] (-100.0 .. 100.0) *)
    rVib_Differential_Right_g       : REAL;         (* Differential side bearing right vibration [g] (-100.0 .. 100.0) *)
    bVibHealth_InFront              : BOOL := TRUE; (* Accelerometer constant current power health Input Front [-] *)
    bVibHealth_InRear               : BOOL := TRUE; (* Accelerometer constant current power health Input Rear [-] *)
    bVibHealth_CountOdd             : BOOL := TRUE; (* Accelerometer constant current power health Counter Odd [-] *)
    bVibHealth_CountEven            : BOOL := TRUE; (* Accelerometer constant current power health Counter Even [-] *)
    bVibHealth_DiffLeft             : BOOL := TRUE; (* Accelerometer constant current power health Diff Left [-] *)
    bVibHealth_DiffRight            : BOOL := TRUE; (* Accelerometer constant current power health Diff Right [-] *)

    (* Synchronizer Shift Fork Position LVDT Sensors (Linear Displacements) *)
    rForkPos_LVDT_Fork1_mm          : REAL;         (* LVDT displacement sensor Fork 1 (Gears 1/3) [mm] (-15.0 .. 15.0) *)
    rForkPos_LVDT_Fork2_mm          : REAL;         (* LVDT displacement sensor Fork 2 (Gears 2/4) [mm] (-15.0 .. 15.0) *)
    rForkPos_LVDT_Fork3_mm          : REAL;         (* LVDT displacement sensor Fork 3 (Gears 5/7) [mm] (-15.0 .. 15.0) *)
    rForkPos_LVDT_Fork4_mm          : REAL;         (* LVDT displacement sensor Fork 4 (Gears 6/R) [mm] (-15.0 .. 15.0) *)
    bForkPosHealth_Fork1            : BOOL := TRUE; (* LVDT primary excitation loop integrity Fork 1 [-] *)
    bForkPosHealth_Fork2            : BOOL := TRUE; (* LVDT primary excitation loop integrity Fork 2 [-] *)
    bForkPosHealth_Fork3            : BOOL := TRUE; (* LVDT primary excitation loop integrity Fork 3 [-] *)
    bForkPosHealth_Fork4            : BOOL := TRUE; (* LVDT primary excitation loop integrity Fork 4 [-] *)

    (* Synchronizer Shift Fork Load Cells (Dynamic Engagement Force) *)
    rForkForce_LoadCell_Fork1_kN    : REAL;         (* Dynamic load cell actuator rod Fork 1 [kN] (-2.5 .. 2.5) *)
    rForkForce_LoadCell_Fork2_kN    : REAL;         (* Dynamic load cell actuator rod Fork 2 [kN] (-2.5 .. 2.5) *)
    rForkForce_LoadCell_Fork3_kN    : REAL;         (* Dynamic load cell actuator rod Fork 3 [kN] (-2.5 .. 2.5) *)
    rForkForce_LoadCell_Fork4_kN    : REAL;         (* Dynamic load cell actuator rod Fork 4 [kN] (-2.5 .. 2.5) *)
    bForkForceHealth_Fork1          : BOOL := TRUE; (* Load cell bridge excitation health Fork 1 [-] *)
    bForkForceHealth_Fork2          : BOOL := TRUE; (* Load cell bridge excitation health Fork 2 [-] *)
    bForkForceHealth_Fork3          : BOOL := TRUE; (* Load cell bridge excitation health Fork 3 [-] *)
    bForkForceHealth_Fork4          : BOOL := TRUE; (* Load cell bridge excitation health Fork 4 [-] *)

    (* Dynamic Park Lock Pawl Ratchet & Holding Torque Transducers *)
    bParkPawl_Engaged_Prox          : BOOL;         (* Inductive proximity sensor Park Pawl engaged target [-] *)
    bParkPawl_Disengaged_Prox       : BOOL;         (* Inductive proximity sensor Park Pawl disengaged target [-] *)
    rParkLock_HoldingTorque_Nm      : REAL;         (* Static lock reaction torque measured at axle flange [Nm] (-2500.0 .. 2500.0) *)
    rParkLock_AngleDeflection_deg   : REAL;         (* Output axle angular backlash rotation under locked pawl [deg] (-10.0 .. 10.0) *)
    bParkLockHealth_Sensors         : BOOL := TRUE; (* Park lock diagnostic sensor loop health [-] *)

    (* Oil Conditioning Loop Auxiliary Transducers *)
    rOilCond_SupplyTemp_degC        : REAL;         (* Oil conditioning supply fluid delivery temperature [deg C] (0.0 .. 120.0) *)
    rOilCond_ReturnTemp_degC        : REAL;         (* Oil conditioning return fluid scavenge temperature [deg C] (0.0 .. 120.0) *)
    rOilCond_FlowRate_lpm           : REAL;         (* Positive displacement conditioning supply flow rate [l/min] (0.0 .. 60.0) *)
    rOilCond_FilterDiffPress_bar    : REAL;         (* Duplex inline 5-micron oil filter differential pressure [bar] (0.0 .. 6.0) *)
    rOilCond_ReservoirLevel_pct     : REAL;         (* Conditioning reservoir tank fluid level percentage [%] (0.0 .. 100.0) *)

    (* High-Speed Shroud Containment & Safety Interlocks (ISO 13849-1 Cat 4 / PL e) *)
    bBlastShroud_Closed_ChA         : BOOL;         (* Heavy steel containment blast shroud closed switch Ch A [-] *)
    bBlastShroud_Closed_ChB         : BOOL;         (* Heavy steel containment blast shroud closed switch Ch B [-] *)
    bBlastShroud_ShotPin_Locked_ChA : BOOL;         (* Pneumatic/hydraulic safety shot-pin locked proximity switch Ch A [-] *)
    bBlastShroud_ShotPin_Locked_ChB : BOOL;         (* Pneumatic/hydraulic safety shot-pin locked proximity switch Ch B [-] *)
    bDynoDrive_STO_Feedback_ChA     : BOOL;         (* Dyno regenerative inverter Safe Torque Off feedback Ch A [-] *)
    bDynoDrive_STO_Feedback_ChB     : BOOL;         (* Dyno regenerative inverter Safe Torque Off feedback Ch B [-] *)

    (* Tooling Docking, Automatic Spline Drive & Hydraulic Clamping *)
    bTooling_PalletClamp_Locked     : BOOL;         (* Transmission pallet hydraulic clamp down confirmation [-] *)
    bTooling_InputSpline_Docked     : BOOL;         (* High-speed input drive shaft female spline engagement proximity [-] *)
    bTooling_LeftAxleSpline_Docked  : BOOL;         (* Dyno 1 Left axle drive spline engagement proximity [-] *)
    bTooling_RightAxleSpline_Docked : BOOL;         (* Dyno 2 Right axle drive spline engagement proximity [-] *)
    rTooling_HydraulicCouplerPress_bar : REAL;      (* Quick-disconnect multi-coupler docking clamping pressure [bar] (0.0 .. 60.0) *)

    (* Recipe Parameters & Quality Gates *)
    rRecipe_MaxInputSpeed_RPM       : REAL := 15000.0; (* Recipe maximum dynamic input spin speed limit [rpm] *)
    rRecipe_MaxAxleTorque_Nm        : REAL := 2200.0;  (* Recipe maximum dynamic axle torque limit [Nm] *)
    rRecipe_TargetOilTemp_degC      : REAL := 80.0;    (* Recipe closed-loop oil temperature target setpoint [deg C] *)
    rRecipe_OilTempTolerance_degC   : REAL := 0.5;     (* Recipe oil temperature allowable stabilization tolerance [deg C] *)
    rRecipe_MaxVibRMS_g             : REAL := 4.5;     (* Recipe maximum allowable casing vibration limit [g] *)
    rRecipe_MaxShiftForce_kN        : REAL := 1.20;    (* Recipe maximum allowable synchronizer shift force [kN] *)
    rRecipe_MinParkHoldTorque_Nm    : REAL := 1500.0;  (* Recipe minimum static park lock holding torque [Nm] *)
    rRecipe_MaxParkSlipAngle_deg    : REAL := 0.50;    (* Recipe maximum allowable angular pawl slip under load [deg] *)
    rRecipe_GearRatio_G1            : REAL := 3.917;   (* 1st Gear overall gear ratio [-] *)
    rRecipe_GearRatio_G2            : REAL := 2.429;   (* 2nd Gear overall gear ratio [-] *)
    rRecipe_GearRatio_G3            : REAL := 1.436;   (* 3rd Gear overall gear ratio [-] *)
    rRecipe_GearRatio_G4            : REAL := 1.021;   (* 4th Gear overall gear ratio [-] *)
    rRecipe_GearRatio_G5            : REAL := 0.867;   (* 5th Gear overall gear ratio [-] *)
    rRecipe_GearRatio_G6            : REAL := 0.816;   (* 6th Gear overall gear ratio [-] *)
    rRecipe_GearRatio_G7            : REAL := 0.673;   (* 7th Gear overall gear ratio [-] *)
    rRecipe_GearRatio_GR            : REAL := 3.750;   (* Reverse Gear overall gear ratio [-] *)
    rRecipe_FinalDriveRatio         : REAL := 4.105;   (* Differential final drive ratio [-] *)
    diRecipe_PinionTeeth_G1         : DINT := 23;      (* Pinion tooth count 1st Gear [-] *)
    diRecipe_PinionTeeth_G2         : DINT := 28;      (* Pinion tooth count 2nd Gear [-] *)
    diRecipe_PinionTeeth_G3         : DINT := 39;      (* Pinion tooth count 3rd Gear [-] *)
    diRecipe_PinionTeeth_G4         : DINT := 47;      (* Pinion tooth count 4th Gear [-] *)
    diRecipe_PinionTeeth_G5         : DINT := 53;      (* Pinion tooth count 5th Gear [-] *)
    diRecipe_PinionTeeth_G6         : DINT := 55;      (* Pinion tooth count 6th Gear [-] *)
    diRecipe_PinionTeeth_G7         : DINT := 62;      (* Pinion tooth count 7th Gear [-] *)
    diRecipe_PinionTeeth_GR         : DINT := 24;      (* Pinion tooth count Reverse Gear [-] *)
    diRecipe_FinalDriveTeeth        : DINT := 78;      (* Ring gear tooth count Final Drive [-] *)
END_VAR

VAR_OUTPUT
    (* Master Cell Operational Status & PackML Indicators *)
    bSystemRunning                  : BOOL;         (* Test stand currently executing automatic test cycle [-] *)
    bSystemReady                    : BOOL;         (* All interlocks clear, stand ready to receive unit [-] *)
    bCycleComplete_PASS             : BOOL;         (* End-of-line test complete, 100% specifications MET [-] *)
    bCycleComplete_FAIL             : BOOL;         (* End-of-line test rejected, specification limit breached [-] *)
    bSafetyInterlockTripped         : BOOL;         (* Category 4 PL e safety SIF active trip latch [-] *)
    diCurrentPackMLState            : DINT;         (* Numeric index of active PackML FSM state (0..16) [-] *)
    sPackMLStateName                : STRING[32];   (* Human-readable ASCII designation of active state [-] *)
    rCycleProgress_pct              : REAL;         (* Total test sequence estimated completion progress [%] (0.0 .. 100.0) *)
    rCycleElapsedTime_sec           : REAL;         (* Test execution elapsed wall-clock timer [s] (0.0 .. 3600.0) *)

    (* Actuator Commands: High-Speed Dynamometer Drives *)
    rCmd_InputDyno_Speed_RPM        : REAL;         (* Input shaft motoring/absorbing dyno speed setpoint [rpm] (-16000.0 .. 16000.0) *)
    rCmd_InputDyno_TorqueLimit_Nm   : REAL;         (* Input shaft dyno four-quadrant torque limit [Nm] (-600.0 .. 600.0) *)
    bCmd_InputDyno_Enable           : BOOL;         (* Input shaft dyno regenerative inverter run permit [-] *)
    rCmd_LeftAxleDyno_Speed_RPM     : REAL;         (* Left axle absorption dyno speed setpoint [rpm] (-4000.0 .. 4000.0) *)
    rCmd_LeftAxleDyno_Torque_Nm     : REAL;         (* Left axle absorption dyno load torque command [Nm] (-2500.0 .. 2500.0) *)
    bCmd_LeftAxleDyno_Enable        : BOOL;         (* Left axle dyno inverter run permit [-] *)
    rCmd_RightAxleDyno_Speed_RPM    : REAL;         (* Right axle absorption dyno speed setpoint [rpm] (-4000.0 .. 4000.0) *)
    rCmd_RightAxleDyno_Torque_Nm    : REAL;         (* Right axle absorption dyno load torque command [Nm] (-2500.0 .. 2500.0) *)
    bCmd_RightAxleDyno_Enable       : BOOL;         (* Right axle dyno inverter run permit [-] *)
    bCmd_RegenBrake_ChopperDump     : BOOL;         (* Crowbar dynamic braking resistor chopper contactor command [-] *)

    (* Actuator Commands: Electro-Hydraulic Shift Fork Actuators & Clutches *)
    rCmd_MainLinePressure_bar       : REAL;         (* Electro-proportional pressure regulating valve command [bar] (0.0 .. 35.0) *)
    rCmd_MainPressureValve_PWM_pct  : REAL;         (* Main pressure solenoid driver PWM duty ratio [%] (0.0 .. 100.0) *)
    rCmd_ShiftFork1_PWM_pct         : REAL;         (* Solenoid proportional current Fork 1 (Gears 1/3) [%] (0.0 .. 100.0) *)
    rCmd_ShiftFork2_PWM_pct         : REAL;         (* Solenoid proportional current Fork 2 (Gears 2/4) [%] (0.0 .. 100.0) *)
    rCmd_ShiftFork3_PWM_pct         : REAL;         (* Solenoid proportional current Fork 3 (Gears 5/7) [%] (0.0 .. 100.0) *)
    rCmd_ShiftFork4_PWM_pct         : REAL;         (* Solenoid proportional current Fork 4 (Gears 6/R) [%] (0.0 .. 100.0) *)
    bCmd_ShiftFork1_DirForward      : BOOL;         (* Directional solenoid pilot valve Fork 1 Forward (Gear 1) [-] *)
    bCmd_ShiftFork1_DirReverse      : BOOL;         (* Directional solenoid pilot valve Fork 1 Reverse (Gear 3) [-] *)
    bCmd_ShiftFork2_DirForward      : BOOL;         (* Directional solenoid pilot valve Fork 2 Forward (Gear 2) [-] *)
    bCmd_ShiftFork2_DirReverse      : BOOL;         (* Directional solenoid pilot valve Fork 2 Reverse (Gear 4) [-] *)
    bCmd_ShiftFork3_DirForward      : BOOL;         (* Directional solenoid pilot valve Fork 3 Forward (Gear 5) [-] *)
    bCmd_ShiftFork3_DirReverse      : BOOL;         (* Directional solenoid pilot valve Fork 3 Reverse (Gear 7) [-] *)
    bCmd_ShiftFork4_DirForward      : BOOL;         (* Directional solenoid pilot valve Fork 4 Forward (Gear 6) [-] *)
    bCmd_ShiftFork4_DirReverse      : BOOL;         (* Directional solenoid pilot valve Fork 4 Reverse (Gear R) [-] *)
    bCmd_Clutch1_Engage_Solenoid    : BOOL;         (* Dual-clutch C1 (Odd gears) proportional solenoid permit [-] *)
    bCmd_Clutch2_Engage_Solenoid    : BOOL;         (* Dual-clutch C2 (Even gears) proportional solenoid permit [-] *)
    rCmd_Clutch1_Pressure_bar       : REAL;         (* Clutch C1 commanded hydraulic clamping pressure [bar] (0.0 .. 25.0) *)
    rCmd_Clutch2_Pressure_bar       : REAL;         (* Clutch C2 commanded hydraulic clamping pressure [bar] (0.0 .. 25.0) *)

    (* Actuator Commands: Auxiliary Subsystems, Park Lock & Tooling *)
    bCmd_ParkLock_Actuate_Solenoid  : BOOL;         (* Park lock pawl engagement actuator solenoid [-] *)
    bCmd_OilHeater_Contactor        : BOOL;         (* Sump oil conditioning electric heater master contactor [-] *)
    rCmd_OilHeater_PWM_pct          : REAL;         (* Sump oil conditioning SCR heater pulse power duty [%] (0.0 .. 100.0) *)
    rCmd_OilChiller_Valve_pct       : REAL;         (* Sump oil conditioning proportional cooling valve position [%] (0.0 .. 100.0) *)
    bCmd_OilScavengePump_Motor      : BOOL;         (* Sump oil evacuation positive displacement scavenge pump motor [-] *)
    bCmd_BlastShroud_ShotPin_Lock   : BOOL;         (* High-speed steel blast containment shroud locking shot-pin solenoid [-] *)
    bCmd_Tooling_PalletClamp_Engage : BOOL;         (* Hydraulic tooling fixture pallet clamping cylinder solenoid [-] *)
    bCmd_Tooling_Splines_Dock       : BOOL;         (* Pneumatic advance actuator for input/axle drive splines [-] *)
    bCmd_Tooling_HydraulicCoupler_Dock : BOOL;      (* Quick-disconnect multi-coupler hydraulic docking cylinder [-] *)

    (* Real-Time Cyber-Physical Observers & Test Diagnostics *)
    rObs_SynchronizerFrictionCoeff  : REAL;         (* Observed dynamic cone friction coefficient mu [-] (0.0 .. 0.25) *)
    rObs_SynchronizerConeTemp_degC  : REAL;         (* Estimated synchronizer friction cone thermal interface temperature [deg C] *)
    rObs_ShiftFork_PeakForce_kN     : REAL;         (* Peak dynamic engagement force observed during synchronizer index [kN] *)
    rObs_ShiftDuration_ms           : REAL;         (* Total synchronization elapsed time from neutral to engaged [ms] *)
    rObs_Differential_SpeedSplitRatio : REAL;       (* Planetary differential real-time kinematic speed split ratio [-] *)
    rObs_Differential_TorqueBiasRatio : REAL;       (* Planetary differential dynamic torque bias ratio (TBR) [-] *)
    rObs_TransmissionDragTorque_Nm  : REAL;         (* High-speed spin coast-down parasitic churn/bearing drag torque [Nm] *)
    rObs_ParkLock_HoldingTorque_Nm  : REAL;         (* Static locked pawl reaction torque withstand capacity [Nm] *)
    rObs_ParkLock_DeflectionAngle_deg : REAL;       (* Axle shaft angular twist slip under 1,500 Nm locked torque [deg] *)
    rObs_GearMesh_Order1_Energy_gRMS : REAL;        (* Fundamental 1H gear tooth meshing acoustic energy [g] *)
    rObs_GearMesh_Order2_Energy_gRMS : REAL;        (* 2nd Harmonic 2H gear tooth meshing acoustic energy [g] *)
    rObs_GearMesh_Order3_Energy_gRMS : REAL;        (* 3rd Harmonic 3H gear tooth meshing acoustic energy [g] *)
    rObs_GearMesh_Order4_Energy_gRMS : REAL;        (* 4th Harmonic 4H gear tooth meshing acoustic energy [g] *)
    rObs_GearMesh_Order5_Energy_gRMS : REAL;        (* 5th Harmonic 5H gear tooth meshing acoustic energy [g] *)
    rObs_GearMesh_Order6_Energy_gRMS : REAL;        (* 6th Harmonic 6H gear tooth meshing acoustic energy [g] *)
    rObs_GearMesh_Order7_Energy_gRMS : REAL;        (* 7th Harmonic 7H gear tooth meshing acoustic energy [g] *)
    rObs_GearMesh_Order8_Energy_gRMS : REAL;        (* 8th Harmonic 8H gear tooth meshing acoustic energy [g] *)
    rObs_GearboxCasing_OverallVibRMS_g : REAL;      (* Wideband casing vibration total acceleration energy [g] *)
    rObs_CasingVib_Kurtosis          : REAL;         (* Casing vibration probability density statistical 4th moment kurtosis [-] *)
    rObs_CasingVib_CrestFactor       : REAL;         (* Ratio of peak acceleration to RMS energy (crest factor) [-] *)

    (* 32-Bit Bit-Packed Industrial Telemetry & Status Registers *)
    dwStatusWord1                   : DWORD;        (* Stand lifecycle, PackML mode, interlock status bitmask [-] *)
    dwStatusWord2                   : DWORD;        (* Subsystem actuator enable, valve position, and clutch states [-] *)
    dwStatusWord3                   : DWORD;        (* 2oo3 TMR voting health and degradation mode bit flags [-] *)
    dwStatusWord4                   : DWORD;        (* Shift fork engagement, synchronizer completion bitmask [-] *)
    dwAlarmWord1                    : DWORD;        (* Category 4 Safety SIF trip and critical interlock alarms [-] *)
    dwAlarmWord2                    : DWORD;        (* Dynamometer drive overspeed, overtorque, inverter faults [-] *)
    dwAlarmWord3                    : DWORD;        (* Transmission hydraulic line pressure & solenoid faults [-] *)
    dwAlarmWord4                    : DWORD;        (* Sump oil conditioning overtemp, low flow, filter clog [-] *)
    dwAlarmWord5                    : DWORD;        (* Synchronizer shift fork excessive force & position lag [-] *)
    dwAlarmWord6                    : DWORD;        (* Casing vibration HH trip, gear whine harmonic spike [-] *)
    dwAlarmWord7                    : DWORD;        (* Park lock pawl slip, ratchet fault, holding failure [-] *)
    dwAlarmWord8                    : DWORD;        (* Tooling dock, spline alignment, clamp pressure loss [-] *)

    (* Real-Time Statistical Process Control (SPC Cpk) Metrics *)
    rSPC_ShiftForce_Mean_kN         : REAL;         (* Moving sample mean synchronizer shift force [kN] *)
    rSPC_ShiftForce_Sigma_kN        : REAL;         (* Moving standard deviation synchronizer shift force [kN] *)
    rSPC_ShiftForce_Cpk             : REAL;         (* Real-time Cpk process capability index shift force [-] *)
    rSPC_AcousticVib_Mean_g         : REAL;         (* Moving sample mean gear mesh 3H vibration [g] *)
    rSPC_AcousticVib_Sigma_g        : REAL;         (* Moving standard deviation gear mesh 3H vibration [g] *)
    rSPC_AcousticVib_Cpk            : REAL;         (* Real-time Cpk process capability index acoustic whine [-] *)
    rSPC_ParkLockTorque_Mean_Nm     : REAL;         (* Moving sample mean park lock holding torque [Nm] *)
    rSPC_ParkLockTorque_Sigma_Nm    : REAL;         (* Moving standard deviation park lock holding torque [Nm] *)
    rSPC_ParkLockTorque_Cpk         : REAL;         (* Real-time Cpk process capability index park lock torque [-] *)
END_VAR

VAR
    (* Cold-Start Initialization & Heartbeat Execution Flags *)
    bFirstScanDone                  : BOOL := FALSE;(* Master cold-start one-time initialization latch [-] *)
    udiExecutionScanCount           : UDINT := 0;   (* Rolling count of deterministic scan cycles executed [-] *)
    rDeltaTime_sec                  : REAL := 0.001;(* Execution cycle fixed sample period dt [s] *)

    (* 2oo3 TMR Triad 1 Internal Variables: Input Shaft Speed Resolvers *)
    rVoted_InputShaftSpeed_RPM      : REAL;         (* Voted median speed Channel A/B/C [rpm] *)
    rDev_Speed_AB                   : REAL;         (* Deviation |ChA - ChB| [rpm] *)
    rDev_Speed_BC                   : REAL;         (* Deviation |ChB - ChC| [rpm] *)
    rDev_Speed_CA                   : REAL;         (* Deviation |ChC - ChA| [rpm] *)
    tTimer_SpeedDiscrepancy_AB      : TIME := T#0ms;(* Discrepancy accumulation timer AB [ms] *)
    tTimer_SpeedDiscrepancy_BC      : TIME := T#0ms;(* Discrepancy accumulation timer BC [ms] *)
    tTimer_SpeedDiscrepancy_CA      : TIME := T#0ms;(* Discrepancy accumulation timer CA [ms] *)
    bFault_Speed_ChA                : BOOL := FALSE;(* Channel A confirmed discrepancy fault [-] *)
    bFault_Speed_ChB                : BOOL := FALSE;(* Channel B confirmed discrepancy fault [-] *)
    bFault_Speed_ChC                : BOOL := FALSE;(* Channel C confirmed discrepancy fault [-] *)
    diDegradationMode_Speed         : DINT := 3;    (* TMR mode: 3=3oo3 Voted, 2=2oo2 Average, 1=1oo1 Fallback, 0=Tripped [-] *)

    (* 2oo3 TMR Triad 2 Internal Variables: Dyno 1 Left Axle Torque Flanges *)
    rVoted_Dyno1_LeftTorque_Nm      : REAL;         (* Voted median torque Left Axle [Nm] *)
    rDev_LeftTorque_AB              : REAL;         (* Deviation |ChA - ChB| [Nm] *)
    rDev_LeftTorque_BC              : REAL;         (* Deviation |ChB - ChC| [Nm] *)
    rDev_LeftTorque_CA              : REAL;         (* Deviation |ChC - ChA| [Nm] *)
    tTimer_LeftTorqueDiscrepancy_AB : TIME := T#0ms;(* Discrepancy timer AB [ms] *)
    tTimer_LeftTorqueDiscrepancy_BC : TIME := T#0ms;(* Discrepancy timer BC [ms] *)
    tTimer_LeftTorqueDiscrepancy_CA : TIME := T#0ms;(* Discrepancy timer CA [ms] *)
    bFault_LeftTorque_ChA           : BOOL := FALSE;(* Left Torque ChA fault [-] *)
    bFault_LeftTorque_ChB           : BOOL := FALSE;(* Left Torque ChB fault [-] *)
    bFault_LeftTorque_ChC           : BOOL := FALSE;(* Left Torque ChC fault [-] *)
    diDegradationMode_LeftTorque    : DINT := 3;    (* TMR mode: 3=3oo3, 2=2oo2, 1=1oo1, 0=Trip [-] *)

    (* 2oo3 TMR Triad 3 Internal Variables: Dyno 2 Right Axle Torque Flanges *)
    rVoted_Dyno2_RightTorque_Nm     : REAL;         (* Voted median torque Right Axle [Nm] *)
    rDev_RightTorque_AB             : REAL;         (* Deviation |ChA - ChB| [Nm] *)
    rDev_RightTorque_BC             : REAL;         (* Deviation |ChB - ChC| [Nm] *)
    rDev_RightTorque_CA             : REAL;         (* Deviation |ChC - ChA| [Nm] *)
    tTimer_RightTorqueDiscrepancy_AB: TIME := T#0ms;(* Discrepancy timer AB [ms] *)
    tTimer_RightTorqueDiscrepancy_BC: TIME := T#0ms;(* Discrepancy timer BC [ms] *)
    tTimer_RightTorqueDiscrepancy_CA: TIME := T#0ms;(* Discrepancy timer CA [ms] *)
    bFault_RightTorque_ChA          : BOOL := FALSE;(* Right Torque ChA fault [-] *)
    bFault_RightTorque_ChB          : BOOL := FALSE;(* Right Torque ChB fault [-] *)
    bFault_RightTorque_ChC          : BOOL := FALSE;(* Right Torque ChC fault [-] *)
    diDegradationMode_RightTorque   : DINT := 3;    (* TMR mode: 3=3oo3, 2=2oo2, 1=1oo1, 0=Trip [-] *)

    (* 2oo3 TMR Triad 4 Internal Variables: Transmission Sump Oil Temperature RTDs *)
    rVoted_OilTemp_Sump_degC        : REAL;         (* Voted median sump oil temp [deg C] *)
    rDev_OilTemp_AB                 : REAL;         (* Deviation |ChA - ChB| [deg C] *)
    rDev_OilTemp_BC                 : REAL;         (* Deviation |ChB - ChC| [deg C] *)
    rDev_OilTemp_CA                 : REAL;         (* Deviation |ChC - ChA| [deg C] *)
    tTimer_OilTempDiscrepancy_AB    : TIME := T#0ms;(* Discrepancy timer AB [ms] *)
    tTimer_OilTempDiscrepancy_BC    : TIME := T#0ms;(* Discrepancy timer BC [ms] *)
    tTimer_OilTempDiscrepancy_CA    : TIME := T#0ms;(* Discrepancy timer CA [ms] *)
    bFault_OilTemp_ChA              : BOOL := FALSE;(* Oil Temp ChA fault [-] *)
    bFault_OilTemp_ChB              : BOOL := FALSE;(* Oil Temp ChB fault [-] *)
    bFault_OilTemp_ChC              : BOOL := FALSE;(* Oil Temp ChC fault [-] *)
    diDegradationMode_OilTemp       : DINT := 3;    (* TMR mode: 3=3oo3, 2=2oo2, 1=1oo1, 0=Trip [-] *)

    (* 2oo3 TMR Triad 5 Internal Variables: Main Line Hydraulic Pressure Transducers *)
    rVoted_MainLinePress_bar        : REAL;         (* Voted median hydraulic line pressure [bar] *)
    rDev_MainLinePress_AB           : REAL;         (* Deviation |ChA - ChB| [bar] *)
    rDev_MainLinePress_BC           : REAL;         (* Deviation |ChB - ChC| [bar] *)
    rDev_MainLinePress_CA           : REAL;         (* Deviation |ChC - ChA| [bar] *)
    tTimer_MainLineDiscrepancy_AB   : TIME := T#0ms;(* Discrepancy timer AB [ms] *)
    tTimer_MainLineDiscrepancy_BC   : TIME := T#0ms;(* Discrepancy timer BC [ms] *)
    tTimer_MainLineDiscrepancy_CA   : TIME := T#0ms;(* Discrepancy timer CA [ms] *)
    bFault_MainLinePress_ChA        : BOOL := FALSE;(* Line Pressure ChA fault [-] *)
    bFault_MainLinePress_ChB        : BOOL := FALSE;(* Line Pressure ChB fault [-] *)
    bFault_MainLinePress_ChC        : BOOL := FALSE;(* Line Pressure ChC fault [-] *)
    diDegradationMode_MainLine      : DINT := 3;    (* TMR mode: 3=3oo3, 2=2oo2, 1=1oo1, 0=Trip [-] *)

    (* Cyber-Physical Observer: Discrete State-Space Matrices (8 States, 4 Inputs, 6 Outputs) *)
    (* States: x[1]=omega_in, x[2]=omega_c1, x[3]=omega_c2, x[4]=omega_counter, *)
    (*         x[5]=omega_diff, x[6]=theta_twist, x[7]=F_shift_act, x[8]=P_hyd_line *)
    mA_Matrix                       : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix 8x8 [-] *)
    mB_Matrix                       : ARRAY[1..8, 1..4] OF REAL; (* Discrete control input matrix 8x4 [-] *)
    mC_Matrix                       : ARRAY[1..6, 1..8] OF REAL; (* Discrete observation matrix 6x8 [-] *)
    mD_Matrix                       : ARRAY[1..6, 1..4] OF REAL; (* Discrete direct feedthrough matrix 6x4 [-] *)
    mL_KalmanGain                   : ARRAY[1..8, 1..6] OF REAL; (* Steady-state Kalman observer gain matrix 8x6 [-] *)
    aX_StateEstimate                : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector [-] *)
    aX_StatePrior                   : ARRAY[1..8] OF REAL;       (* A priori state propagation vector [-] *)
    aY_Predicted                    : ARRAY[1..6] OF REAL;       (* Output prediction vector [-] *)
    aY_Measured                     : ARRAY[1..6] OF REAL;       (* Normalized plant sensor measurements vector [-] *)
    aE_Innovation                   : ARRAY[1..6] OF REAL;       (* Innovation error residual vector [-] *)

    (* Synchronizer Cone Friction & Mechanical Dynamics Observer *)
    rSync_ConeHalfAngle_rad         : REAL := 0.1309; (* Synchronizer friction cone half angle alpha (7.5 deg) [rad] *)
    rSync_MeanConeRadius_m          : REAL := 0.0520; (* Synchronizer friction ring mean friction radius Rc [m] *)
    rSync_RelativeSpeed_rads        : REAL;           (* Relative angular velocity sleeve vs gear cone [rad/s] *)
    rSync_SlidingVelocity_mps       : REAL;           (* Surface sliding velocity v_rel = omega_rel * Rc [m/s] *)
    rSync_ContactPressure_bar       : REAL;           (* Synchronizer cone normal contact pressure [bar] *)
    rSync_Stribeck_MuBoundary       : REAL := 0.135;  (* Boundary lubrication coefficient of friction [-] *)
    rSync_Stribeck_MuHydrodynamic   : REAL := 0.045;  (* Full fluid film hydrodynamic friction coefficient [-] *)
    rSync_Stribeck_StribeckVel_mps  : REAL := 0.850;  (* Stribeck transition characteristic velocity [m/s] *)
    rSync_Stribeck_Exponent         : REAL := 1.750;  (* Stribeck curve decay exponent [-] *)
    rSync_CalculatedFrictionMu      : REAL;           (* Instantaneous dynamic friction coefficient mu [-] *)
    rSync_TheoreticalSyncForce_kN   : REAL;           (* First-principles required synchro force F_sync [kN] *)
    rSync_ForceDiscrepancy_kN       : REAL;           (* Discrepancy between observed & theoretical force [kN] *)
    diActiveTestingGear             : DINT := 0;      (* Active shift fork test gear index (1..7, 8=Reverse) [-] *)
    rActiveGearRatio                : REAL := 1.0;    (* Numerical ratio of currently engaged gear pair [-] *)
    diActivePinionTeeth             : DINT := 23;     (* Tooth count of active driving pinion [-] *)

    (* High-Frequency Real-Time 8-Order Gear Tooth Meshing Vibration FFT Filter *)
    rFundamentalMeshFreq_Hz         : REAL;           (* Fundamental gear meshing frequency f_mesh = (N/60)*Z [Hz] *)
    aMeshHarmonicFreq_Hz            : ARRAY[1..8] OF REAL; (* Frequencies of harmonics 1H through 8H [Hz] *)
    aMeshHarmonicEnergy_Raw         : ARRAY[1..8] OF REAL; (* Instantaneous energy extracted at each harmonic [g] *)
    aMeshHarmonicEnergy_Filt        : ARRAY[1..8] OF REAL; (* Exponentially smoothed RMS energy 1H..8H [g] *)
    rWidebandVib_RawSumSquare       : REAL;           (* Accumulator for overall casing acceleration variance [g2] *)
    rWidebandVib_RawSum4th          : REAL;           (* Accumulator for overall casing 4th moment acceleration [g4] *)
    diVibSampleCount                : DINT := 0;      (* Block sample counter for acoustic window [-] *)
    rWidebandVib_Peak_g             : REAL;           (* Peak absolute casing vibration acceleration [g] *)

    (* Planetary Differential Kinematics & Dynamic Torque Split *)
    rDiff_LeftWheelSpeed_RPM        : REAL;           (* Calculated left axle rotational speed [rpm] *)
    rDiff_RightWheelSpeed_RPM       : REAL;           (* Calculated right axle rotational speed [rpm] *)
    rDiff_DeltaSpeed_RPM            : REAL;           (* Differential speed delta N_left - N_right [rpm] *)
    rDiff_CrownWheelSpeed_RPM       : REAL;           (* Differential carrier speed (N_left + N_right)/2 [rpm] *)
    rDiff_TorqueBiasRatio_Observed  : REAL;           (* Observed dynamic torque bias ratio (TBR) [-] *)

    (* Electro-Hydraulic Spool Dynamics & Proportional Solenoid Model *)
    rSpool_Mass_kg                  : REAL := 0.045;  (* Solenoid pilot valve spool mass [kg] *)
    rSpool_SpringRate_Npm           : REAL := 12500.0;(* Return spring stiffness [N/m] *)
    rSpool_Damping_Nspm             : REAL := 18.5;   (* Viscous fluid damping coefficient [N*s/m] *)
    rSpool_Displacement_m           : REAL := 0.0;    (* Proportional valve spool travel [m] *)
    rSpool_Velocity_mps             : REAL := 0.0;    (* Proportional valve spool velocity [m/s] *)
    rSpool_HydraulicForce_N         : REAL;           (* Solenoid electromagnetic force acting on spool [N] *)

    (* Model Predictive Control (MPC) Horizon N=8 State & Adjoint Recursion *)
    mQ_StateWeight                  : ARRAY[1..8, 1..8] OF REAL; (* State tracking error penalty matrix 8x8 [-] *)
    mR_ActuatorWeight               : ARRAY[1..4, 1..4] OF REAL; (* Actuator control effort penalty matrix 4x4 [-] *)
    mP_TerminalWeight               : ARRAY[1..8, 1..8] OF REAL; (* Terminal cost matrix 8x8 [-] *)
    aX_Traj                         : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward predicted state trajectory [-] *)
    aU_Traj                         : ARRAY[0..7, 1..4] OF REAL; (* Unrolled forward control sequence trajectory [-] *)
    aLambda_Traj                    : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate trajectory [-] *)
    aX_Ref_Traj                     : ARRAY[0..8, 1..8] OF REAL; (* Dynamic reference trajectory across horizon [-] *)
    aU_Grad                         : ARRAY[0..7, 1..4] OF REAL; (* Projected gradient descent step gradients [-] *)
    rMPC_StepSize                   : REAL := 0.0018; (* Gradient descent learning rate parameter [-] *)
    rMaxDynoAcceleration_RPMps     : REAL := 4500.0; (* Inverter maximum allowable acceleration slew [rpm/s] *)
    rMaxHydPressureRamp_barps       : REAL := 80.0;   (* Proportional valve pressure ramp slew rate [bar/s] *)

    (* Closed-Loop Sump Oil Temperature Conditioning PID Controller *)
    rOilCond_PID_Error              : REAL;           (* Temperature setpoint error SP - PV [deg C] *)
    rOilCond_PID_Integral           : REAL := 0.0;    (* Anti-windup integrated error accumulator [deg C*s] *)
    rOilCond_PID_Derivative         : REAL;           (* Filtered rate of temperature change [deg C/s] *)
    rOilCond_PID_PrevError          : REAL := 0.0;    (* Error from previous 1ms control step [deg C] *)
    rOilCond_PID_Kp                 : REAL := 8.50;   (* Proportional gain [% / deg C] *)
    rOilCond_PID_Ki                 : REAL := 0.12;   (* Integral reset gain [% / (deg C * s)] *)
    rOilCond_PID_Kd                 : REAL := 4.20;   (* Derivative rate gain [% * s / deg C] *)
    rOilCond_PID_Output             : REAL;           (* Split-range PID control output [%] (-100.0 .. 100.0) *)

    (* Dynamic Park Lock Testing State Variables *)
    bParkLock_RatchetActive         : BOOL := FALSE;  (* Dynamic spin ratchet test underway [-] *)
    bParkLock_HoldingActive         : BOOL := FALSE;  (* Static bi-directional torque hold test underway [-] *)
    rParkLock_PeakToothSlipTorque_Nm: REAL := 0.0;    (* Maximum ratchet resistance torque recorded [Nm] *)
    diParkLock_RatchetClickCount    : DINT := 0;      (* Count of tooth index clicks detected [-] *)
    tParkLock_EngagementTimer       : TIME := T#0ms;  (* Pawl stroke engagement duration timer [ms] *)
    tParkLock_DisengagementTimer    : TIME := T#0ms;  (* Pawl spring retraction duration timer [ms] *)

    (* 16-Stage Deterministic Production PackML Finite State Machine Variables *)
    ePackML_CurrentState            : DINT := 0;      (* Active state index (0..16) [-] *)
    ePackML_NextState               : DINT := 0;      (* State transition target index [-] *)
    tStateDwellTimer                : TIME := T#0ms;  (* High-resolution state elapsed dwell timer [ms] *)
    tStateTimeoutTimer              : TIME := T#0ms;  (* Watchdog state abort timeout monitor [ms] *)
    diShiftSequenceIndex            : DINT := 0;      (* Active step in synchronizer shift test sequence [-] *)
    rRampTargetSpeed_RPM            : REAL := 0.0;    (* Current speed ramp generator target [rpm] *)
    rRampCurrentSpeed_RPM           : REAL := 0.0;    (* Current speed ramp generator instantaneous value [rpm] *)
    rCoastDownStartSpeed_RPM        : REAL := 0.0;    (* Spin speed at initiation of coastdown test [rpm] *)
    tCoastDownStartTime             : TIME := T#0ms;  (* Timestamp at start of drag torque coastdown [ms] *)

    (* ANSI/ISA-18.2 Multi-Tier Process Alarm Internal Latches & Trip Points *)
    bTrip_HH_CasingVibration        : BOOL := FALSE;  (* HH Trip: Casing vibration acceleration > 5.5 g RMS [-] *)
    bWarn_H_CasingVibration         : BOOL := FALSE;  (* H Alarm: Casing vibration acceleration > 4.5 g RMS [-] *)
    bTrip_HH_ShiftForce             : BOOL := FALSE;  (* HH Trip: Synchronizer shift force > 1.50 kN [-] *)
    bWarn_H_ShiftForce              : BOOL := FALSE;  (* H Alarm: Synchronizer shift force > 1.20 kN [-] *)
    bTrip_HH_OilOverheat            : BOOL := FALSE;  (* HH Trip: Sump oil temperature > 105.0 deg C [-] *)
    bWarn_H_OilOverheat             : BOOL := FALSE;  (* H Alarm: Sump oil temperature > 95.0 deg C [-] *)
    bTrip_LL_OilUnderTemp           : BOOL := FALSE;  (* LL Trip: Sump oil temperature < 40.0 deg C [-] *)
    bWarn_L_OilUnderTemp            : BOOL := FALSE;  (* L Alarm: Sump oil temperature < 70.0 deg C [-] *)
    bTrip_LL_LinePressure           : BOOL := FALSE;  (* LL Trip: Main hydraulic line pressure < 8.0 bar [-] *)
    bWarn_L_LinePressure            : BOOL := FALSE;  (* L Alarm: Main hydraulic line pressure < 12.0 bar [-] *)
    bTrip_HH_LinePressure           : BOOL := FALSE;  (* HH Trip: Main hydraulic line pressure > 34.0 bar [-] *)
    bWarn_H_LinePressure            : BOOL := FALSE;  (* H Alarm: Main hydraulic line pressure > 28.0 bar [-] *)
    bTrip_ParkLockSlip              : BOOL := FALSE;  (* Critical Trip: Park lock slip angle > 0.5 deg under hold [-] *)
    bTrip_TorqueDiscrepancy         : BOOL := FALSE;  (* Critical Trip: Dyno torque tracking discrepancy > 50 Nm [-] *)
    bTrip_HighSpeedShroudBreach     : BOOL := FALSE;  (* Safety Trip: Blast containment shroud breached during spin [-] *)

    (* Alarm Debounce Timers *)
    tTimer_Debounce_Vib_HH          : TIME := T#0ms;  (* Debounce timer Vib HH [ms] *)
    tTimer_Debounce_Vib_H           : TIME := T#0ms;  (* Debounce timer Vib H [ms] *)
    tTimer_Debounce_Shift_HH        : TIME := T#0ms;  (* Debounce timer Shift HH [ms] *)
    tTimer_Debounce_Shift_H         : TIME := T#0ms;  (* Debounce timer Shift H [ms] *)
    tTimer_Debounce_Oil_HH          : TIME := T#0ms;  (* Debounce timer Oil HH [ms] *)
    tTimer_Debounce_Oil_H           : TIME := T#0ms;  (* Debounce timer Oil H [ms] *)
    tTimer_Debounce_Press_LL        : TIME := T#0ms;  (* Debounce timer Press LL [ms] *)
    tTimer_Debounce_Press_L         : TIME := T#0ms;  (* Debounce timer Press L [ms] *)

    (* ISO 13849-1 Category 4 PL e Safety SIF Internal Interlocks *)
    bSIF_DualChannelShroud_OK       : BOOL := FALSE;  (* Monitored dual-channel blast shroud switch integrity [-] *)
    bSIF_DualChannelShotPin_OK      : BOOL := FALSE;  (* Monitored dual-channel locking shot-pin confirmation [-] *)
    bSIF_DualChannelSTO_OK          : BOOL := FALSE;  (* Dyno drives Safe Torque Off hardware feedback permit [-] *)
    tTimer_ShroudDiscrepancy        : TIME := T#0ms;  (* Dual-channel cross-monitoring discrepancy timer [ms] *)
    tTimer_ShotPinDiscrepancy       : TIME := T#0ms;  (* Shot-pin cross-monitoring discrepancy timer [ms] *)
    bSIF_EmergencyDump_Latched      : BOOL := FALSE;  (* Emergency dynamic brake & hydraulic dump latch [-] *)

    (* Real-Time Statistical Process Control (SPC Cpk) Online Accumulators *)
    diSPC_ShiftForce_SampleCount    : DINT := 0;      (* Synchronizer force sample count [-] *)
    rSPC_ShiftForce_M1              : REAL := 0.0;    (* Welford running 1st moment accumulator shift force [kN] *)
    rSPC_ShiftForce_M2              : REAL := 0.0;    (* Welford running 2nd moment accumulator shift force [kN2] *)
    diSPC_Acoustic_SampleCount      : DINT := 0;      (* Acoustic whine sample count [-] *)
    rSPC_Acoustic_M1                : REAL := 0.0;    (* Welford running 1st moment acoustic energy [g] *)
    rSPC_Acoustic_M2                : REAL := 0.0;    (* Welford running 2nd moment acoustic energy [g2] *)
    diSPC_ParkLock_SampleCount      : DINT := 0;      (* Park lock holding torque sample count [-] *)
    rSPC_ParkLock_M1                : REAL := 0.0;    (* Welford running 1st moment park lock torque [Nm] *)
    rSPC_ParkLock_M2                : REAL := 0.0;    (* Welford running 2nd moment park lock torque [Nm2] *)
END_VAR

(* ======================================================================================= *)
(* INITIALIZATION PHASE: DETERMINISTIC ONE-TIME COLD-START CALIBRATION                     *)
(* CONFIGURATION OF DISCRETE STATE-SPACE MATRICES, MPC WEIGHTS, KALMAN GAINS, & PARAMETERS*)
(* ======================================================================================= *)

IF NOT bFirstScanDone THEN
    (* --- SECTION 0.1: DISCRETE STATE-SPACE MATRIX A (8x8) --- *)
    (* x[k+1] = A * x[k] + B * u[k] with sample time dt = 1.0 ms *)
    mA_Matrix[1, 1] := 0.985000;
    mA_Matrix[1, 2] := 0.012000;
    mA_Matrix[1, 3] := 0.000000;
    mA_Matrix[1, 4] := -0.005000;
    mA_Matrix[1, 5] := 0.000000;
    mA_Matrix[1, 6] := -0.082000;
    mA_Matrix[1, 7] := 0.000000;
    mA_Matrix[1, 8] := 0.000000;
    mA_Matrix[2, 1] := 0.015000;
    mA_Matrix[2, 2] := 0.972000;
    mA_Matrix[2, 3] := 0.000000;
    mA_Matrix[2, 4] := -0.018000;
    mA_Matrix[2, 5] := -0.004000;
    mA_Matrix[2, 6] := 0.045000;
    mA_Matrix[2, 7] := 0.001200;
    mA_Matrix[2, 8] := 0.000000;
    mA_Matrix[3, 1] := 0.000000;
    mA_Matrix[3, 2] := 0.000000;
    mA_Matrix[3, 3] := 0.975000;
    mA_Matrix[3, 4] := -0.015000;
    mA_Matrix[3, 5] := -0.003500;
    mA_Matrix[3, 6] := 0.038000;
    mA_Matrix[3, 7] := 0.001000;
    mA_Matrix[3, 8] := 0.000000;
    mA_Matrix[4, 1] := -0.004000;
    mA_Matrix[4, 2] := -0.012000;
    mA_Matrix[4, 3] := -0.011000;
    mA_Matrix[4, 4] := 0.968000;
    mA_Matrix[4, 5] := 0.032000;
    mA_Matrix[4, 6] := 0.000000;
    mA_Matrix[4, 7] := -0.002500;
    mA_Matrix[4, 8] := 0.000000;
    mA_Matrix[5, 1] := 0.000000;
    mA_Matrix[5, 2] := -0.003000;
    mA_Matrix[5, 3] := -0.002500;
    mA_Matrix[5, 4] := 0.028000;
    mA_Matrix[5, 5] := 0.971000;
    mA_Matrix[5, 6] := 0.000000;
    mA_Matrix[5, 7] := 0.000000;
    mA_Matrix[5, 8] := 0.000000;
    mA_Matrix[6, 1] := 0.001000;
    mA_Matrix[6, 2] := -0.000500;
    mA_Matrix[6, 3] := -0.000500;
    mA_Matrix[6, 4] := 0.000000;
    mA_Matrix[6, 5] := 0.000000;
    mA_Matrix[6, 6] := 0.992000;
    mA_Matrix[6, 7] := 0.000000;
    mA_Matrix[6, 8] := 0.000000;
    mA_Matrix[7, 1] := 0.000000;
    mA_Matrix[7, 2] := 0.000000;
    mA_Matrix[7, 3] := 0.000000;
    mA_Matrix[7, 4] := 0.000000;
    mA_Matrix[7, 5] := 0.000000;
    mA_Matrix[7, 6] := 0.000000;
    mA_Matrix[7, 7] := 0.925000;
    mA_Matrix[7, 8] := 0.045000;
    mA_Matrix[8, 1] := 0.000000;
    mA_Matrix[8, 2] := 0.000000;
    mA_Matrix[8, 3] := 0.000000;
    mA_Matrix[8, 4] := 0.000000;
    mA_Matrix[8, 5] := 0.000000;
    mA_Matrix[8, 6] := 0.000000;
    mA_Matrix[8, 7] := 0.000000;
    mA_Matrix[8, 8] := 0.952000;

    (* --- SECTION 0.2: DISCRETE INPUT MATRIX B (8x4) --- *)
    mB_Matrix[1, 1] := 0.008500;
    mB_Matrix[1, 2] := 0.000000;
    mB_Matrix[1, 3] := 0.000000;
    mB_Matrix[1, 4] := 0.000000;
    mB_Matrix[2, 1] := 0.001200;
    mB_Matrix[2, 2] := -0.000450;
    mB_Matrix[2, 3] := 0.000000;
    mB_Matrix[2, 4] := 0.000000;
    mB_Matrix[3, 1] := 0.001100;
    mB_Matrix[3, 2] := 0.000000;
    mB_Matrix[3, 3] := -0.000420;
    mB_Matrix[3, 4] := 0.000000;
    mB_Matrix[4, 1] := 0.000000;
    mB_Matrix[4, 2] := -0.002800;
    mB_Matrix[4, 3] := -0.002800;
    mB_Matrix[4, 4] := 0.000000;
    mB_Matrix[5, 1] := 0.000000;
    mB_Matrix[5, 2] := -0.006500;
    mB_Matrix[5, 3] := -0.006500;
    mB_Matrix[5, 4] := 0.000000;
    mB_Matrix[6, 1] := 0.000045;
    mB_Matrix[6, 2] := 0.000000;
    mB_Matrix[6, 3] := 0.000000;
    mB_Matrix[6, 4] := 0.000000;
    mB_Matrix[7, 1] := 0.000000;
    mB_Matrix[7, 2] := 0.000000;
    mB_Matrix[7, 3] := 0.000000;
    mB_Matrix[7, 4] := 0.015000;
    mB_Matrix[8, 1] := 0.000000;
    mB_Matrix[8, 2] := 0.000000;
    mB_Matrix[8, 3] := 0.000000;
    mB_Matrix[8, 4] := 0.048000;

    (* --- SECTION 0.3: DISCRETE OBSERVATION MATRIX C (6x8) --- *)
    mC_Matrix[1, 1] := 1.000000;
    mC_Matrix[1, 2] := 0.000000;
    mC_Matrix[1, 3] := 0.000000;
    mC_Matrix[1, 4] := 0.000000;
    mC_Matrix[1, 5] := 0.000000;
    mC_Matrix[1, 6] := 0.000000;
    mC_Matrix[1, 7] := 0.000000;
    mC_Matrix[1, 8] := 0.000000;
    mC_Matrix[2, 1] := 0.000000;
    mC_Matrix[2, 2] := 0.000000;
    mC_Matrix[2, 3] := 0.000000;
    mC_Matrix[2, 4] := 0.000000;
    mC_Matrix[2, 5] := 0.243605;
    mC_Matrix[2, 6] := 0.000000;
    mC_Matrix[2, 7] := 0.000000;
    mC_Matrix[2, 8] := 0.000000;
    mC_Matrix[3, 1] := 0.000000;
    mC_Matrix[3, 2] := 0.000000;
    mC_Matrix[3, 3] := 0.000000;
    mC_Matrix[3, 4] := 0.000000;
    mC_Matrix[3, 5] := 0.243605;
    mC_Matrix[3, 6] := 0.000000;
    mC_Matrix[3, 7] := 0.000000;
    mC_Matrix[3, 8] := 0.000000;
    mC_Matrix[4, 1] := 0.000000;
    mC_Matrix[4, 2] := 0.000000;
    mC_Matrix[4, 3] := 0.000000;
    mC_Matrix[4, 4] := 0.000000;
    mC_Matrix[4, 5] := 0.000000;
    mC_Matrix[4, 6] := 1850.000000;
    mC_Matrix[4, 7] := 0.000000;
    mC_Matrix[4, 8] := 0.000000;
    mC_Matrix[5, 1] := 0.000000;
    mC_Matrix[5, 2] := 0.000000;
    mC_Matrix[5, 3] := 0.000000;
    mC_Matrix[5, 4] := 0.000000;
    mC_Matrix[5, 5] := 0.000000;
    mC_Matrix[5, 6] := 1850.000000;
    mC_Matrix[5, 7] := 0.000000;
    mC_Matrix[5, 8] := 0.000000;
    mC_Matrix[6, 1] := 0.000000;
    mC_Matrix[6, 2] := 0.000000;
    mC_Matrix[6, 3] := 0.000000;
    mC_Matrix[6, 4] := 0.000000;
    mC_Matrix[6, 5] := 0.000000;
    mC_Matrix[6, 6] := 0.000000;
    mC_Matrix[6, 7] := 0.000000;
    mC_Matrix[6, 8] := 1.000000;

    (* --- SECTION 0.4: DISCRETE FEEDTHROUGH MATRIX D (6x4) --- *)
    mD_Matrix[1, 1] := 0.000000;
    mD_Matrix[1, 2] := 0.000000;
    mD_Matrix[1, 3] := 0.000000;
    mD_Matrix[1, 4] := 0.000000;
    mD_Matrix[2, 1] := 0.000000;
    mD_Matrix[2, 2] := 0.000000;
    mD_Matrix[2, 3] := 0.000000;
    mD_Matrix[2, 4] := 0.000000;
    mD_Matrix[3, 1] := 0.000000;
    mD_Matrix[3, 2] := 0.000000;
    mD_Matrix[3, 3] := 0.000000;
    mD_Matrix[3, 4] := 0.000000;
    mD_Matrix[4, 1] := 0.000000;
    mD_Matrix[4, 2] := 0.000000;
    mD_Matrix[4, 3] := 0.000000;
    mD_Matrix[4, 4] := 0.000000;
    mD_Matrix[5, 1] := 0.000000;
    mD_Matrix[5, 2] := 0.000000;
    mD_Matrix[5, 3] := 0.000000;
    mD_Matrix[5, 4] := 0.000000;
    mD_Matrix[6, 1] := 0.000000;
    mD_Matrix[6, 2] := 0.000000;
    mD_Matrix[6, 3] := 0.000000;
    mD_Matrix[6, 4] := 0.000000;

    (* --- SECTION 0.5: STEADY-STATE KALMAN OBSERVER GAIN L (8x6) --- *)
    mL_KalmanGain[1, 1] := 0.185000;
    mL_KalmanGain[1, 2] := 0.002000;
    mL_KalmanGain[1, 3] := 0.002000;
    mL_KalmanGain[1, 4] := 0.000500;
    mL_KalmanGain[1, 5] := 0.000500;
    mL_KalmanGain[1, 6] := 0.000000;
    mL_KalmanGain[2, 1] := 0.045000;
    mL_KalmanGain[2, 2] := 0.015000;
    mL_KalmanGain[2, 3] := 0.012000;
    mL_KalmanGain[2, 4] := 0.000800;
    mL_KalmanGain[2, 5] := 0.000800;
    mL_KalmanGain[2, 6] := 0.000000;
    mL_KalmanGain[3, 1] := 0.042000;
    mL_KalmanGain[3, 2] := 0.012000;
    mL_KalmanGain[3, 3] := 0.015000;
    mL_KalmanGain[3, 4] := 0.000700;
    mL_KalmanGain[3, 5] := 0.000700;
    mL_KalmanGain[3, 6] := 0.000000;
    mL_KalmanGain[4, 1] := 0.012000;
    mL_KalmanGain[4, 2] := 0.035000;
    mL_KalmanGain[4, 3] := 0.035000;
    mL_KalmanGain[4, 4] := 0.001500;
    mL_KalmanGain[4, 5] := 0.001500;
    mL_KalmanGain[4, 6] := 0.000000;
    mL_KalmanGain[5, 1] := 0.005000;
    mL_KalmanGain[5, 2] := 0.095000;
    mL_KalmanGain[5, 3] := 0.095000;
    mL_KalmanGain[5, 4] := 0.002200;
    mL_KalmanGain[5, 5] := 0.002200;
    mL_KalmanGain[5, 6] := 0.000000;
    mL_KalmanGain[6, 1] := 0.008000;
    mL_KalmanGain[6, 2] := 0.001500;
    mL_KalmanGain[6, 3] := 0.001500;
    mL_KalmanGain[6, 4] := 0.012000;
    mL_KalmanGain[6, 5] := 0.012000;
    mL_KalmanGain[6, 6] := 0.000000;
    mL_KalmanGain[7, 1] := 0.000000;
    mL_KalmanGain[7, 2] := 0.000000;
    mL_KalmanGain[7, 3] := 0.000000;
    mL_KalmanGain[7, 4] := 0.000000;
    mL_KalmanGain[7, 5] := 0.000000;
    mL_KalmanGain[7, 6] := 0.045000;
    mL_KalmanGain[8, 1] := 0.000000;
    mL_KalmanGain[8, 2] := 0.000000;
    mL_KalmanGain[8, 3] := 0.000000;
    mL_KalmanGain[8, 4] := 0.000000;
    mL_KalmanGain[8, 5] := 0.000000;
    mL_KalmanGain[8, 6] := 0.125000;

    (* --- SECTION 0.6: MPC STATE ERROR PENALTY MATRIX Q (8x8 DIAGONAL) --- *)
    mQ_StateWeight[1, 1] := 12.5000;
    mQ_StateWeight[1, 2] := 0.0000;
    mQ_StateWeight[1, 3] := 0.0000;
    mQ_StateWeight[1, 4] := 0.0000;
    mQ_StateWeight[1, 5] := 0.0000;
    mQ_StateWeight[1, 6] := 0.0000;
    mQ_StateWeight[1, 7] := 0.0000;
    mQ_StateWeight[1, 8] := 0.0000;
    mQ_StateWeight[2, 1] := 0.0000;
    mQ_StateWeight[2, 2] := 8.0000;
    mQ_StateWeight[2, 3] := 0.0000;
    mQ_StateWeight[2, 4] := 0.0000;
    mQ_StateWeight[2, 5] := 0.0000;
    mQ_StateWeight[2, 6] := 0.0000;
    mQ_StateWeight[2, 7] := 0.0000;
    mQ_StateWeight[2, 8] := 0.0000;
    mQ_StateWeight[3, 1] := 0.0000;
    mQ_StateWeight[3, 2] := 0.0000;
    mQ_StateWeight[3, 3] := 8.0000;
    mQ_StateWeight[3, 4] := 0.0000;
    mQ_StateWeight[3, 5] := 0.0000;
    mQ_StateWeight[3, 6] := 0.0000;
    mQ_StateWeight[3, 7] := 0.0000;
    mQ_StateWeight[3, 8] := 0.0000;
    mQ_StateWeight[4, 1] := 0.0000;
    mQ_StateWeight[4, 2] := 0.0000;
    mQ_StateWeight[4, 3] := 0.0000;
    mQ_StateWeight[4, 4] := 4.5000;
    mQ_StateWeight[4, 5] := 0.0000;
    mQ_StateWeight[4, 6] := 0.0000;
    mQ_StateWeight[4, 7] := 0.0000;
    mQ_StateWeight[4, 8] := 0.0000;
    mQ_StateWeight[5, 1] := 0.0000;
    mQ_StateWeight[5, 2] := 0.0000;
    mQ_StateWeight[5, 3] := 0.0000;
    mQ_StateWeight[5, 4] := 0.0000;
    mQ_StateWeight[5, 5] := 15.0000;
    mQ_StateWeight[5, 6] := 0.0000;
    mQ_StateWeight[5, 7] := 0.0000;
    mQ_StateWeight[5, 8] := 0.0000;
    mQ_StateWeight[6, 1] := 0.0000;
    mQ_StateWeight[6, 2] := 0.0000;
    mQ_StateWeight[6, 3] := 0.0000;
    mQ_StateWeight[6, 4] := 0.0000;
    mQ_StateWeight[6, 5] := 0.0000;
    mQ_StateWeight[6, 6] := 25.0000;
    mQ_StateWeight[6, 7] := 0.0000;
    mQ_StateWeight[6, 8] := 0.0000;
    mQ_StateWeight[7, 1] := 0.0000;
    mQ_StateWeight[7, 2] := 0.0000;
    mQ_StateWeight[7, 3] := 0.0000;
    mQ_StateWeight[7, 4] := 0.0000;
    mQ_StateWeight[7, 5] := 0.0000;
    mQ_StateWeight[7, 6] := 0.0000;
    mQ_StateWeight[7, 7] := 5.0000;
    mQ_StateWeight[7, 8] := 0.0000;
    mQ_StateWeight[8, 1] := 0.0000;
    mQ_StateWeight[8, 2] := 0.0000;
    mQ_StateWeight[8, 3] := 0.0000;
    mQ_StateWeight[8, 4] := 0.0000;
    mQ_StateWeight[8, 5] := 0.0000;
    mQ_StateWeight[8, 6] := 0.0000;
    mQ_StateWeight[8, 7] := 0.0000;
    mQ_StateWeight[8, 8] := 2.0000;

    (* --- SECTION 0.7: MPC ACTUATOR EFFORT PENALTY MATRIX R (4x4 DIAGONAL) --- *)
    mR_ActuatorWeight[1, 1] := 0.0500;
    mR_ActuatorWeight[1, 2] := 0.0000;
    mR_ActuatorWeight[1, 3] := 0.0000;
    mR_ActuatorWeight[1, 4] := 0.0000;
    mR_ActuatorWeight[2, 1] := 0.0000;
    mR_ActuatorWeight[2, 2] := 0.0800;
    mR_ActuatorWeight[2, 3] := 0.0000;
    mR_ActuatorWeight[2, 4] := 0.0000;
    mR_ActuatorWeight[3, 1] := 0.0000;
    mR_ActuatorWeight[3, 2] := 0.0000;
    mR_ActuatorWeight[3, 3] := 0.0800;
    mR_ActuatorWeight[3, 4] := 0.0000;
    mR_ActuatorWeight[4, 1] := 0.0000;
    mR_ActuatorWeight[4, 2] := 0.0000;
    mR_ActuatorWeight[4, 3] := 0.0000;
    mR_ActuatorWeight[4, 4] := 0.1200;

    (* --- SECTION 0.8: MPC TERMINAL COST MATRIX P (8x8 DIAGONAL) --- *)
    mP_TerminalWeight[1, 1] := 25.0000;
    mP_TerminalWeight[1, 2] := 0.0000;
    mP_TerminalWeight[1, 3] := 0.0000;
    mP_TerminalWeight[1, 4] := 0.0000;
    mP_TerminalWeight[1, 5] := 0.0000;
    mP_TerminalWeight[1, 6] := 0.0000;
    mP_TerminalWeight[1, 7] := 0.0000;
    mP_TerminalWeight[1, 8] := 0.0000;
    mP_TerminalWeight[2, 1] := 0.0000;
    mP_TerminalWeight[2, 2] := 16.0000;
    mP_TerminalWeight[2, 3] := 0.0000;
    mP_TerminalWeight[2, 4] := 0.0000;
    mP_TerminalWeight[2, 5] := 0.0000;
    mP_TerminalWeight[2, 6] := 0.0000;
    mP_TerminalWeight[2, 7] := 0.0000;
    mP_TerminalWeight[2, 8] := 0.0000;
    mP_TerminalWeight[3, 1] := 0.0000;
    mP_TerminalWeight[3, 2] := 0.0000;
    mP_TerminalWeight[3, 3] := 16.0000;
    mP_TerminalWeight[3, 4] := 0.0000;
    mP_TerminalWeight[3, 5] := 0.0000;
    mP_TerminalWeight[3, 6] := 0.0000;
    mP_TerminalWeight[3, 7] := 0.0000;
    mP_TerminalWeight[3, 8] := 0.0000;
    mP_TerminalWeight[4, 1] := 0.0000;
    mP_TerminalWeight[4, 2] := 0.0000;
    mP_TerminalWeight[4, 3] := 0.0000;
    mP_TerminalWeight[4, 4] := 9.0000;
    mP_TerminalWeight[4, 5] := 0.0000;
    mP_TerminalWeight[4, 6] := 0.0000;
    mP_TerminalWeight[4, 7] := 0.0000;
    mP_TerminalWeight[4, 8] := 0.0000;
    mP_TerminalWeight[5, 1] := 0.0000;
    mP_TerminalWeight[5, 2] := 0.0000;
    mP_TerminalWeight[5, 3] := 0.0000;
    mP_TerminalWeight[5, 4] := 0.0000;
    mP_TerminalWeight[5, 5] := 30.0000;
    mP_TerminalWeight[5, 6] := 0.0000;
    mP_TerminalWeight[5, 7] := 0.0000;
    mP_TerminalWeight[5, 8] := 0.0000;
    mP_TerminalWeight[6, 1] := 0.0000;
    mP_TerminalWeight[6, 2] := 0.0000;
    mP_TerminalWeight[6, 3] := 0.0000;
    mP_TerminalWeight[6, 4] := 0.0000;
    mP_TerminalWeight[6, 5] := 0.0000;
    mP_TerminalWeight[6, 6] := 50.0000;
    mP_TerminalWeight[6, 7] := 0.0000;
    mP_TerminalWeight[6, 8] := 0.0000;
    mP_TerminalWeight[7, 1] := 0.0000;
    mP_TerminalWeight[7, 2] := 0.0000;
    mP_TerminalWeight[7, 3] := 0.0000;
    mP_TerminalWeight[7, 4] := 0.0000;
    mP_TerminalWeight[7, 5] := 0.0000;
    mP_TerminalWeight[7, 6] := 0.0000;
    mP_TerminalWeight[7, 7] := 10.0000;
    mP_TerminalWeight[7, 8] := 0.0000;
    mP_TerminalWeight[8, 1] := 0.0000;
    mP_TerminalWeight[8, 2] := 0.0000;
    mP_TerminalWeight[8, 3] := 0.0000;
    mP_TerminalWeight[8, 4] := 0.0000;
    mP_TerminalWeight[8, 5] := 0.0000;
    mP_TerminalWeight[8, 6] := 0.0000;
    mP_TerminalWeight[8, 7] := 0.0000;
    mP_TerminalWeight[8, 8] := 4.0000;

    (* --- SECTION 0.9: INITIALIZE TRAJECTORY BUFFERS OVER HORIZON N=8 --- *)
    aX_Traj[0, 1] := 0.0;
    aX_Ref_Traj[0, 1] := 0.0;
    aLambda_Traj[0, 1] := 0.0;
    aX_Traj[0, 2] := 0.0;
    aX_Ref_Traj[0, 2] := 0.0;
    aLambda_Traj[0, 2] := 0.0;
    aX_Traj[0, 3] := 0.0;
    aX_Ref_Traj[0, 3] := 0.0;
    aLambda_Traj[0, 3] := 0.0;
    aX_Traj[0, 4] := 0.0;
    aX_Ref_Traj[0, 4] := 0.0;
    aLambda_Traj[0, 4] := 0.0;
    aX_Traj[0, 5] := 0.0;
    aX_Ref_Traj[0, 5] := 0.0;
    aLambda_Traj[0, 5] := 0.0;
    aX_Traj[0, 6] := 0.0;
    aX_Ref_Traj[0, 6] := 0.0;
    aLambda_Traj[0, 6] := 0.0;
    aX_Traj[0, 7] := 0.0;
    aX_Ref_Traj[0, 7] := 0.0;
    aLambda_Traj[0, 7] := 0.0;
    aX_Traj[0, 8] := 0.0;
    aX_Ref_Traj[0, 8] := 0.0;
    aLambda_Traj[0, 8] := 0.0;
    aX_Traj[1, 1] := 0.0;
    aX_Ref_Traj[1, 1] := 0.0;
    aLambda_Traj[1, 1] := 0.0;
    aX_Traj[1, 2] := 0.0;
    aX_Ref_Traj[1, 2] := 0.0;
    aLambda_Traj[1, 2] := 0.0;
    aX_Traj[1, 3] := 0.0;
    aX_Ref_Traj[1, 3] := 0.0;
    aLambda_Traj[1, 3] := 0.0;
    aX_Traj[1, 4] := 0.0;
    aX_Ref_Traj[1, 4] := 0.0;
    aLambda_Traj[1, 4] := 0.0;
    aX_Traj[1, 5] := 0.0;
    aX_Ref_Traj[1, 5] := 0.0;
    aLambda_Traj[1, 5] := 0.0;
    aX_Traj[1, 6] := 0.0;
    aX_Ref_Traj[1, 6] := 0.0;
    aLambda_Traj[1, 6] := 0.0;
    aX_Traj[1, 7] := 0.0;
    aX_Ref_Traj[1, 7] := 0.0;
    aLambda_Traj[1, 7] := 0.0;
    aX_Traj[1, 8] := 0.0;
    aX_Ref_Traj[1, 8] := 0.0;
    aLambda_Traj[1, 8] := 0.0;
    aX_Traj[2, 1] := 0.0;
    aX_Ref_Traj[2, 1] := 0.0;
    aLambda_Traj[2, 1] := 0.0;
    aX_Traj[2, 2] := 0.0;
    aX_Ref_Traj[2, 2] := 0.0;
    aLambda_Traj[2, 2] := 0.0;
    aX_Traj[2, 3] := 0.0;
    aX_Ref_Traj[2, 3] := 0.0;
    aLambda_Traj[2, 3] := 0.0;
    aX_Traj[2, 4] := 0.0;
    aX_Ref_Traj[2, 4] := 0.0;
    aLambda_Traj[2, 4] := 0.0;
    aX_Traj[2, 5] := 0.0;
    aX_Ref_Traj[2, 5] := 0.0;
    aLambda_Traj[2, 5] := 0.0;
    aX_Traj[2, 6] := 0.0;
    aX_Ref_Traj[2, 6] := 0.0;
    aLambda_Traj[2, 6] := 0.0;
    aX_Traj[2, 7] := 0.0;
    aX_Ref_Traj[2, 7] := 0.0;
    aLambda_Traj[2, 7] := 0.0;
    aX_Traj[2, 8] := 0.0;
    aX_Ref_Traj[2, 8] := 0.0;
    aLambda_Traj[2, 8] := 0.0;
    aX_Traj[3, 1] := 0.0;
    aX_Ref_Traj[3, 1] := 0.0;
    aLambda_Traj[3, 1] := 0.0;
    aX_Traj[3, 2] := 0.0;
    aX_Ref_Traj[3, 2] := 0.0;
    aLambda_Traj[3, 2] := 0.0;
    aX_Traj[3, 3] := 0.0;
    aX_Ref_Traj[3, 3] := 0.0;
    aLambda_Traj[3, 3] := 0.0;
    aX_Traj[3, 4] := 0.0;
    aX_Ref_Traj[3, 4] := 0.0;
    aLambda_Traj[3, 4] := 0.0;
    aX_Traj[3, 5] := 0.0;
    aX_Ref_Traj[3, 5] := 0.0;
    aLambda_Traj[3, 5] := 0.0;
    aX_Traj[3, 6] := 0.0;
    aX_Ref_Traj[3, 6] := 0.0;
    aLambda_Traj[3, 6] := 0.0;
    aX_Traj[3, 7] := 0.0;
    aX_Ref_Traj[3, 7] := 0.0;
    aLambda_Traj[3, 7] := 0.0;
    aX_Traj[3, 8] := 0.0;
    aX_Ref_Traj[3, 8] := 0.0;
    aLambda_Traj[3, 8] := 0.0;
    aX_Traj[4, 1] := 0.0;
    aX_Ref_Traj[4, 1] := 0.0;
    aLambda_Traj[4, 1] := 0.0;
    aX_Traj[4, 2] := 0.0;
    aX_Ref_Traj[4, 2] := 0.0;
    aLambda_Traj[4, 2] := 0.0;
    aX_Traj[4, 3] := 0.0;
    aX_Ref_Traj[4, 3] := 0.0;
    aLambda_Traj[4, 3] := 0.0;
    aX_Traj[4, 4] := 0.0;
    aX_Ref_Traj[4, 4] := 0.0;
    aLambda_Traj[4, 4] := 0.0;
    aX_Traj[4, 5] := 0.0;
    aX_Ref_Traj[4, 5] := 0.0;
    aLambda_Traj[4, 5] := 0.0;
    aX_Traj[4, 6] := 0.0;
    aX_Ref_Traj[4, 6] := 0.0;
    aLambda_Traj[4, 6] := 0.0;
    aX_Traj[4, 7] := 0.0;
    aX_Ref_Traj[4, 7] := 0.0;
    aLambda_Traj[4, 7] := 0.0;
    aX_Traj[4, 8] := 0.0;
    aX_Ref_Traj[4, 8] := 0.0;
    aLambda_Traj[4, 8] := 0.0;
    aX_Traj[5, 1] := 0.0;
    aX_Ref_Traj[5, 1] := 0.0;
    aLambda_Traj[5, 1] := 0.0;
    aX_Traj[5, 2] := 0.0;
    aX_Ref_Traj[5, 2] := 0.0;
    aLambda_Traj[5, 2] := 0.0;
    aX_Traj[5, 3] := 0.0;
    aX_Ref_Traj[5, 3] := 0.0;
    aLambda_Traj[5, 3] := 0.0;
    aX_Traj[5, 4] := 0.0;
    aX_Ref_Traj[5, 4] := 0.0;
    aLambda_Traj[5, 4] := 0.0;
    aX_Traj[5, 5] := 0.0;
    aX_Ref_Traj[5, 5] := 0.0;
    aLambda_Traj[5, 5] := 0.0;
    aX_Traj[5, 6] := 0.0;
    aX_Ref_Traj[5, 6] := 0.0;
    aLambda_Traj[5, 6] := 0.0;
    aX_Traj[5, 7] := 0.0;
    aX_Ref_Traj[5, 7] := 0.0;
    aLambda_Traj[5, 7] := 0.0;
    aX_Traj[5, 8] := 0.0;
    aX_Ref_Traj[5, 8] := 0.0;
    aLambda_Traj[5, 8] := 0.0;
    aX_Traj[6, 1] := 0.0;
    aX_Ref_Traj[6, 1] := 0.0;
    aLambda_Traj[6, 1] := 0.0;
    aX_Traj[6, 2] := 0.0;
    aX_Ref_Traj[6, 2] := 0.0;
    aLambda_Traj[6, 2] := 0.0;
    aX_Traj[6, 3] := 0.0;
    aX_Ref_Traj[6, 3] := 0.0;
    aLambda_Traj[6, 3] := 0.0;
    aX_Traj[6, 4] := 0.0;
    aX_Ref_Traj[6, 4] := 0.0;
    aLambda_Traj[6, 4] := 0.0;
    aX_Traj[6, 5] := 0.0;
    aX_Ref_Traj[6, 5] := 0.0;
    aLambda_Traj[6, 5] := 0.0;
    aX_Traj[6, 6] := 0.0;
    aX_Ref_Traj[6, 6] := 0.0;
    aLambda_Traj[6, 6] := 0.0;
    aX_Traj[6, 7] := 0.0;
    aX_Ref_Traj[6, 7] := 0.0;
    aLambda_Traj[6, 7] := 0.0;
    aX_Traj[6, 8] := 0.0;
    aX_Ref_Traj[6, 8] := 0.0;
    aLambda_Traj[6, 8] := 0.0;
    aX_Traj[7, 1] := 0.0;
    aX_Ref_Traj[7, 1] := 0.0;
    aLambda_Traj[7, 1] := 0.0;
    aX_Traj[7, 2] := 0.0;
    aX_Ref_Traj[7, 2] := 0.0;
    aLambda_Traj[7, 2] := 0.0;
    aX_Traj[7, 3] := 0.0;
    aX_Ref_Traj[7, 3] := 0.0;
    aLambda_Traj[7, 3] := 0.0;
    aX_Traj[7, 4] := 0.0;
    aX_Ref_Traj[7, 4] := 0.0;
    aLambda_Traj[7, 4] := 0.0;
    aX_Traj[7, 5] := 0.0;
    aX_Ref_Traj[7, 5] := 0.0;
    aLambda_Traj[7, 5] := 0.0;
    aX_Traj[7, 6] := 0.0;
    aX_Ref_Traj[7, 6] := 0.0;
    aLambda_Traj[7, 6] := 0.0;
    aX_Traj[7, 7] := 0.0;
    aX_Ref_Traj[7, 7] := 0.0;
    aLambda_Traj[7, 7] := 0.0;
    aX_Traj[7, 8] := 0.0;
    aX_Ref_Traj[7, 8] := 0.0;
    aLambda_Traj[7, 8] := 0.0;
    aX_Traj[8, 1] := 0.0;
    aX_Ref_Traj[8, 1] := 0.0;
    aLambda_Traj[8, 1] := 0.0;
    aX_Traj[8, 2] := 0.0;
    aX_Ref_Traj[8, 2] := 0.0;
    aLambda_Traj[8, 2] := 0.0;
    aX_Traj[8, 3] := 0.0;
    aX_Ref_Traj[8, 3] := 0.0;
    aLambda_Traj[8, 3] := 0.0;
    aX_Traj[8, 4] := 0.0;
    aX_Ref_Traj[8, 4] := 0.0;
    aLambda_Traj[8, 4] := 0.0;
    aX_Traj[8, 5] := 0.0;
    aX_Ref_Traj[8, 5] := 0.0;
    aLambda_Traj[8, 5] := 0.0;
    aX_Traj[8, 6] := 0.0;
    aX_Ref_Traj[8, 6] := 0.0;
    aLambda_Traj[8, 6] := 0.0;
    aX_Traj[8, 7] := 0.0;
    aX_Ref_Traj[8, 7] := 0.0;
    aLambda_Traj[8, 7] := 0.0;
    aX_Traj[8, 8] := 0.0;
    aX_Ref_Traj[8, 8] := 0.0;
    aLambda_Traj[8, 8] := 0.0;
    aU_Traj[0, 1] := 0.0;
    aU_Grad[0, 1] := 0.0;
    aU_Traj[0, 2] := 0.0;
    aU_Grad[0, 2] := 0.0;
    aU_Traj[0, 3] := 0.0;
    aU_Grad[0, 3] := 0.0;
    aU_Traj[0, 4] := 0.0;
    aU_Grad[0, 4] := 0.0;
    aU_Traj[1, 1] := 0.0;
    aU_Grad[1, 1] := 0.0;
    aU_Traj[1, 2] := 0.0;
    aU_Grad[1, 2] := 0.0;
    aU_Traj[1, 3] := 0.0;
    aU_Grad[1, 3] := 0.0;
    aU_Traj[1, 4] := 0.0;
    aU_Grad[1, 4] := 0.0;
    aU_Traj[2, 1] := 0.0;
    aU_Grad[2, 1] := 0.0;
    aU_Traj[2, 2] := 0.0;
    aU_Grad[2, 2] := 0.0;
    aU_Traj[2, 3] := 0.0;
    aU_Grad[2, 3] := 0.0;
    aU_Traj[2, 4] := 0.0;
    aU_Grad[2, 4] := 0.0;
    aU_Traj[3, 1] := 0.0;
    aU_Grad[3, 1] := 0.0;
    aU_Traj[3, 2] := 0.0;
    aU_Grad[3, 2] := 0.0;
    aU_Traj[3, 3] := 0.0;
    aU_Grad[3, 3] := 0.0;
    aU_Traj[3, 4] := 0.0;
    aU_Grad[3, 4] := 0.0;
    aU_Traj[4, 1] := 0.0;
    aU_Grad[4, 1] := 0.0;
    aU_Traj[4, 2] := 0.0;
    aU_Grad[4, 2] := 0.0;
    aU_Traj[4, 3] := 0.0;
    aU_Grad[4, 3] := 0.0;
    aU_Traj[4, 4] := 0.0;
    aU_Grad[4, 4] := 0.0;
    aU_Traj[5, 1] := 0.0;
    aU_Grad[5, 1] := 0.0;
    aU_Traj[5, 2] := 0.0;
    aU_Grad[5, 2] := 0.0;
    aU_Traj[5, 3] := 0.0;
    aU_Grad[5, 3] := 0.0;
    aU_Traj[5, 4] := 0.0;
    aU_Grad[5, 4] := 0.0;
    aU_Traj[6, 1] := 0.0;
    aU_Grad[6, 1] := 0.0;
    aU_Traj[6, 2] := 0.0;
    aU_Grad[6, 2] := 0.0;
    aU_Traj[6, 3] := 0.0;
    aU_Grad[6, 3] := 0.0;
    aU_Traj[6, 4] := 0.0;
    aU_Grad[6, 4] := 0.0;
    aU_Traj[7, 1] := 0.0;
    aU_Grad[7, 1] := 0.0;
    aU_Traj[7, 2] := 0.0;
    aU_Grad[7, 2] := 0.0;
    aU_Traj[7, 3] := 0.0;
    aU_Grad[7, 3] := 0.0;
    aU_Traj[7, 4] := 0.0;
    aU_Grad[7, 4] := 0.0;

    (* --- SECTION 0.10: INITIALIZE CYBER-PHYSICAL STATE ESTIMATE VECTOR --- *)
    aX_StateEstimate[1] := 0.0;
    aX_StatePrior[1] := 0.0;
    aX_StateEstimate[2] := 0.0;
    aX_StatePrior[2] := 0.0;
    aX_StateEstimate[3] := 0.0;
    aX_StatePrior[3] := 0.0;
    aX_StateEstimate[4] := 0.0;
    aX_StatePrior[4] := 0.0;
    aX_StateEstimate[5] := 0.0;
    aX_StatePrior[5] := 0.0;
    aX_StateEstimate[6] := 0.0;
    aX_StatePrior[6] := 0.0;
    aX_StateEstimate[7] := 0.0;
    aX_StatePrior[7] := 0.0;
    aX_StateEstimate[8] := 0.0;
    aX_StatePrior[8] := 0.0;
    aY_Predicted[1] := 0.0;
    aY_Measured[1] := 0.0;
    aE_Innovation[1] := 0.0;
    aY_Predicted[2] := 0.0;
    aY_Measured[2] := 0.0;
    aE_Innovation[2] := 0.0;
    aY_Predicted[3] := 0.0;
    aY_Measured[3] := 0.0;
    aE_Innovation[3] := 0.0;
    aY_Predicted[4] := 0.0;
    aY_Measured[4] := 0.0;
    aE_Innovation[4] := 0.0;
    aY_Predicted[5] := 0.0;
    aY_Measured[5] := 0.0;
    aE_Innovation[5] := 0.0;
    aY_Predicted[6] := 0.0;
    aY_Measured[6] := 0.0;
    aE_Innovation[6] := 0.0;

    (* --- SECTION 0.11: INITIALIZE GEAR MESH HARMONIC ENERGY ARRAYS --- *)
    aMeshHarmonicFreq_Hz[1] := 0.0;
    aMeshHarmonicEnergy_Raw[1] := 0.0;
    aMeshHarmonicEnergy_Filt[1] := 0.0;
    aMeshHarmonicFreq_Hz[2] := 0.0;
    aMeshHarmonicEnergy_Raw[2] := 0.0;
    aMeshHarmonicEnergy_Filt[2] := 0.0;
    aMeshHarmonicFreq_Hz[3] := 0.0;
    aMeshHarmonicEnergy_Raw[3] := 0.0;
    aMeshHarmonicEnergy_Filt[3] := 0.0;
    aMeshHarmonicFreq_Hz[4] := 0.0;
    aMeshHarmonicEnergy_Raw[4] := 0.0;
    aMeshHarmonicEnergy_Filt[4] := 0.0;
    aMeshHarmonicFreq_Hz[5] := 0.0;
    aMeshHarmonicEnergy_Raw[5] := 0.0;
    aMeshHarmonicEnergy_Filt[5] := 0.0;
    aMeshHarmonicFreq_Hz[6] := 0.0;
    aMeshHarmonicEnergy_Raw[6] := 0.0;
    aMeshHarmonicEnergy_Filt[6] := 0.0;
    aMeshHarmonicFreq_Hz[7] := 0.0;
    aMeshHarmonicEnergy_Raw[7] := 0.0;
    aMeshHarmonicEnergy_Filt[7] := 0.0;
    aMeshHarmonicFreq_Hz[8] := 0.0;
    aMeshHarmonicEnergy_Raw[8] := 0.0;
    aMeshHarmonicEnergy_Filt[8] := 0.0;

    (* --- SECTION 0.12: INITIALIZE STRIBECK FRICTION & PARK LOCK CONSTANTS --- *)
    rSync_ConeHalfAngle_rad := 0.1309;       (* 7.5 degrees cone angle [rad] *)
    rSync_MeanConeRadius_m := 0.0520;        (* 52 mm synchro ring mean radius [m] *)
    rSync_Stribeck_MuBoundary := 0.1350;     (* Boundary friction coefficient [-] *)
    rSync_Stribeck_MuHydrodynamic := 0.0450; (* Fluid film friction coefficient [-] *)
    rSync_Stribeck_StribeckVel_mps := 0.850; (* Transition velocity [m/s] *)
    rSync_Stribeck_Exponent := 1.750;        (* Stribeck power exponent [-] *)
    rSpool_Mass_kg := 0.045;                 (* Hydraulic solenoid spool mass [kg] *)
    rSpool_SpringRate_Npm := 12500.0;        (* Solenoid return spring stiffness [N/m] *)
    rSpool_Damping_Nspm := 18.5;             (* Viscous damping coefficient [N*s/m] *)
    rOilCond_PID_Kp := 8.50;                 (* Sump oil PID proportional gain [%/C] *)
    rOilCond_PID_Ki := 0.12;                 (* Sump oil PID integral gain [%/(C*s)] *)
    rOilCond_PID_Kd := 4.20;                 (* Sump oil PID derivative gain [%*s/C] *)
    rMPC_StepSize := 0.0018;                 (* Projected gradient descent step size [-] *)
    rMaxDynoAcceleration_RPMps := 4500.0;   (* Max dyno ramp rate [rpm/s] *)
    rMaxHydPressureRamp_barps := 80.0;       (* Max hydraulic pressure slew [bar/s] *)

    (* Cold-start initialization sequence finalized *)
    bFirstScanDone := TRUE;
END_IF;

(* ======================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & DEGRADATION      *)
(* ISO 13849-1 CATEGORY 4 / IEC 62061 SIL 3 ARCHITECTURE ACROSS 5 MISSION-CRITICAL TRIADS    *)
(* ======================================================================================= *)

(* --------------------------------------------------------------------------------------- *)
(* SECTION 1.1: TRIAD 1: INPUT SHAFT HIGH-SPEED OPTICAL RESOLVERS *)
(* Input Shaft Motoring/Regenerative Speed Sensing Triad [rpm] *)
(* --------------------------------------------------------------------------------------- *)
(* Step 1.1.1: Calculate Pairwise Absolute Channel Discrepancies [rpm] *)
rDev_Speed_AB := ABS(rInputShaftSpeed_ChA - rInputShaftSpeed_ChB);
rDev_Speed_BC := ABS(rInputShaftSpeed_ChB - rInputShaftSpeed_ChC);
rDev_Speed_CA := ABS(rInputShaftSpeed_ChC - rInputShaftSpeed_ChA);

(* Step 1.1.2: Cross-Channel Persistent Discrepancy Debounce Timers *)
IF (rDev_Speed_AB > 18.0) THEN
    tTimer_SpeedDiscrepancy_AB := tTimer_SpeedDiscrepancy_AB + T#1ms;
ELSE
    tTimer_SpeedDiscrepancy_AB := T#0ms;
END_IF;

IF (rDev_Speed_BC > 18.0) THEN
    tTimer_SpeedDiscrepancy_BC := tTimer_SpeedDiscrepancy_BC + T#1ms;
ELSE
    tTimer_SpeedDiscrepancy_BC := T#0ms;
END_IF;

IF (rDev_Speed_CA > 18.0) THEN
    tTimer_SpeedDiscrepancy_CA := tTimer_SpeedDiscrepancy_CA + T#1ms;
ELSE
    tTimer_SpeedDiscrepancy_CA := T#0ms;
END_IF;

(* Step 1.1.3: Individual Channel Discrepancy Fault Detection & Hardware Health *)
IF (NOT bInputSpeedHealth_ChA) OR ((tTimer_SpeedDiscrepancy_AB >= T#50ms) AND (tTimer_SpeedDiscrepancy_CA >= T#50ms)) THEN
    bFault_Speed_ChA := TRUE;
END_IF;

IF (NOT bInputSpeedHealth_ChB) OR ((tTimer_SpeedDiscrepancy_AB >= T#50ms) AND (tTimer_SpeedDiscrepancy_BC >= T#50ms)) THEN
    bFault_Speed_ChB := TRUE;
END_IF;

IF (NOT bInputSpeedHealth_ChC) OR ((tTimer_SpeedDiscrepancy_BC >= T#50ms) AND (tTimer_SpeedDiscrepancy_CA >= T#50ms)) THEN
    bFault_Speed_ChC := TRUE;
END_IF;

(* Step 1.1.4: Bumpless Degradation Logic & Median 2oo3 Voting Structure *)
IF (NOT bFault_Speed_ChA) AND (NOT bFault_Speed_ChB) AND (NOT bFault_Speed_ChC) THEN
    (* Mode 3: 3oo3 Healthy — Deterministic Mid-Value Selection *)
    diDegradationMode_Speed := 3;
    IF ((rInputShaftSpeed_ChA >= rInputShaftSpeed_ChB) AND (rInputShaftSpeed_ChA <= rInputShaftSpeed_ChC)) OR ((rInputShaftSpeed_ChA >= rInputShaftSpeed_ChC) AND (rInputShaftSpeed_ChA <= rInputShaftSpeed_ChB)) THEN
        rVoted_InputShaftSpeed_RPM := rInputShaftSpeed_ChA;
    ELSIF ((rInputShaftSpeed_ChB >= rInputShaftSpeed_ChA) AND (rInputShaftSpeed_ChB <= rInputShaftSpeed_ChC)) OR ((rInputShaftSpeed_ChB >= rInputShaftSpeed_ChC) AND (rInputShaftSpeed_ChB <= rInputShaftSpeed_ChA)) THEN
        rVoted_InputShaftSpeed_RPM := rInputShaftSpeed_ChB;
    ELSE
        rVoted_InputShaftSpeed_RPM := rInputShaftSpeed_ChC;
    END_IF;
ELSIF (NOT bFault_Speed_ChA) AND (NOT bFault_Speed_ChB) THEN
    (* Mode 2A: Channel C Discrepant — Bumpless 1oo2 Dual Redundant Average of A & B *)
    diDegradationMode_Speed := 2;
    rVoted_InputShaftSpeed_RPM := 0.5 * (rInputShaftSpeed_ChA + rInputShaftSpeed_ChB);
ELSIF (NOT bFault_Speed_ChB) AND (NOT bFault_Speed_ChC) THEN
    (* Mode 2B: Channel A Discrepant — Bumpless 1oo2 Dual Redundant Average of B & C *)
    diDegradationMode_Speed := 2;
    rVoted_InputShaftSpeed_RPM := 0.5 * (rInputShaftSpeed_ChB + rInputShaftSpeed_ChC);
ELSIF (NOT bFault_Speed_ChA) AND (NOT bFault_Speed_ChC) THEN
    (* Mode 2C: Channel B Discrepant — Bumpless 1oo2 Dual Redundant Average of A & C *)
    diDegradationMode_Speed := 2;
    rVoted_InputShaftSpeed_RPM := 0.5 * (rInputShaftSpeed_ChA + rInputShaftSpeed_ChC);
ELSIF NOT bFault_Speed_ChA THEN
    (* Mode 1A: Channels B & C Tripped — Degraded Single Channel A Fallback *)
    diDegradationMode_Speed := 1;
    rVoted_InputShaftSpeed_RPM := rInputShaftSpeed_ChA;
ELSIF NOT bFault_Speed_ChB THEN
    (* Mode 1B: Channels A & C Tripped — Degraded Single Channel B Fallback *)
    diDegradationMode_Speed := 1;
    rVoted_InputShaftSpeed_RPM := rInputShaftSpeed_ChB;
ELSIF NOT bFault_Speed_ChC THEN
    (* Mode 1C: Channels A & B Tripped — Degraded Single Channel C Fallback *)
    diDegradationMode_Speed := 1;
    rVoted_InputShaftSpeed_RPM := rInputShaftSpeed_ChC;
ELSE
    (* Mode 0: All Channels Tripped — Strict Fail-Safe Lockout *)
    diDegradationMode_Speed := 0;
    rVoted_InputShaftSpeed_RPM := 0.0;
    bSafetyInterlockTripped := TRUE;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* SECTION 1.2: TRIAD 2: DYNO 1 LEFT AXLE OUTPUT TORQUE FLANGES *)
(* Left Axle High-Precision Dynamic Telemetry Torque Flange Triad [Nm] *)
(* --------------------------------------------------------------------------------------- *)
(* Step 1.2.1: Calculate Pairwise Absolute Channel Discrepancies [Nm] *)
rDev_LeftTorque_AB := ABS(rDyno1_LeftTorque_ChA - rDyno1_LeftTorque_ChB);
rDev_LeftTorque_BC := ABS(rDyno1_LeftTorque_ChB - rDyno1_LeftTorque_ChC);
rDev_LeftTorque_CA := ABS(rDyno1_LeftTorque_ChC - rDyno1_LeftTorque_ChA);

(* Step 1.2.2: Cross-Channel Persistent Discrepancy Debounce Timers *)
IF (rDev_LeftTorque_AB > 12.5) THEN
    tTimer_LeftTorqueDiscrepancy_AB := tTimer_LeftTorqueDiscrepancy_AB + T#1ms;
ELSE
    tTimer_LeftTorqueDiscrepancy_AB := T#0ms;
END_IF;

IF (rDev_LeftTorque_BC > 12.5) THEN
    tTimer_LeftTorqueDiscrepancy_BC := tTimer_LeftTorqueDiscrepancy_BC + T#1ms;
ELSE
    tTimer_LeftTorqueDiscrepancy_BC := T#0ms;
END_IF;

IF (rDev_LeftTorque_CA > 12.5) THEN
    tTimer_LeftTorqueDiscrepancy_CA := tTimer_LeftTorqueDiscrepancy_CA + T#1ms;
ELSE
    tTimer_LeftTorqueDiscrepancy_CA := T#0ms;
END_IF;

(* Step 1.2.3: Individual Channel Discrepancy Fault Detection & Hardware Health *)
IF (NOT bDyno1TorqueHealth_ChA) OR ((tTimer_LeftTorqueDiscrepancy_AB >= T#40ms) AND (tTimer_LeftTorqueDiscrepancy_CA >= T#40ms)) THEN
    bFault_LeftTorque_ChA := TRUE;
END_IF;

IF (NOT bDyno1TorqueHealth_ChB) OR ((tTimer_LeftTorqueDiscrepancy_AB >= T#40ms) AND (tTimer_LeftTorqueDiscrepancy_BC >= T#40ms)) THEN
    bFault_LeftTorque_ChB := TRUE;
END_IF;

IF (NOT bDyno1TorqueHealth_ChC) OR ((tTimer_LeftTorqueDiscrepancy_BC >= T#40ms) AND (tTimer_LeftTorqueDiscrepancy_CA >= T#40ms)) THEN
    bFault_LeftTorque_ChC := TRUE;
END_IF;

(* Step 1.2.4: Bumpless Degradation Logic & Median 2oo3 Voting Structure *)
IF (NOT bFault_LeftTorque_ChA) AND (NOT bFault_LeftTorque_ChB) AND (NOT bFault_LeftTorque_ChC) THEN
    (* Mode 3: 3oo3 Healthy — Deterministic Mid-Value Selection *)
    diDegradationMode_LeftTorque := 3;
    IF ((rDyno1_LeftTorque_ChA >= rDyno1_LeftTorque_ChB) AND (rDyno1_LeftTorque_ChA <= rDyno1_LeftTorque_ChC)) OR ((rDyno1_LeftTorque_ChA >= rDyno1_LeftTorque_ChC) AND (rDyno1_LeftTorque_ChA <= rDyno1_LeftTorque_ChB)) THEN
        rVoted_Dyno1_LeftTorque_Nm := rDyno1_LeftTorque_ChA;
    ELSIF ((rDyno1_LeftTorque_ChB >= rDyno1_LeftTorque_ChA) AND (rDyno1_LeftTorque_ChB <= rDyno1_LeftTorque_ChC)) OR ((rDyno1_LeftTorque_ChB >= rDyno1_LeftTorque_ChC) AND (rDyno1_LeftTorque_ChB <= rDyno1_LeftTorque_ChA)) THEN
        rVoted_Dyno1_LeftTorque_Nm := rDyno1_LeftTorque_ChB;
    ELSE
        rVoted_Dyno1_LeftTorque_Nm := rDyno1_LeftTorque_ChC;
    END_IF;
ELSIF (NOT bFault_LeftTorque_ChA) AND (NOT bFault_LeftTorque_ChB) THEN
    (* Mode 2A: Channel C Discrepant — Bumpless 1oo2 Dual Redundant Average of A & B *)
    diDegradationMode_LeftTorque := 2;
    rVoted_Dyno1_LeftTorque_Nm := 0.5 * (rDyno1_LeftTorque_ChA + rDyno1_LeftTorque_ChB);
ELSIF (NOT bFault_LeftTorque_ChB) AND (NOT bFault_LeftTorque_ChC) THEN
    (* Mode 2B: Channel A Discrepant — Bumpless 1oo2 Dual Redundant Average of B & C *)
    diDegradationMode_LeftTorque := 2;
    rVoted_Dyno1_LeftTorque_Nm := 0.5 * (rDyno1_LeftTorque_ChB + rDyno1_LeftTorque_ChC);
ELSIF (NOT bFault_LeftTorque_ChA) AND (NOT bFault_LeftTorque_ChC) THEN
    (* Mode 2C: Channel B Discrepant — Bumpless 1oo2 Dual Redundant Average of A & C *)
    diDegradationMode_LeftTorque := 2;
    rVoted_Dyno1_LeftTorque_Nm := 0.5 * (rDyno1_LeftTorque_ChA + rDyno1_LeftTorque_ChC);
ELSIF NOT bFault_LeftTorque_ChA THEN
    (* Mode 1A: Channels B & C Tripped — Degraded Single Channel A Fallback *)
    diDegradationMode_LeftTorque := 1;
    rVoted_Dyno1_LeftTorque_Nm := rDyno1_LeftTorque_ChA;
ELSIF NOT bFault_LeftTorque_ChB THEN
    (* Mode 1B: Channels A & C Tripped — Degraded Single Channel B Fallback *)
    diDegradationMode_LeftTorque := 1;
    rVoted_Dyno1_LeftTorque_Nm := rDyno1_LeftTorque_ChB;
ELSIF NOT bFault_LeftTorque_ChC THEN
    (* Mode 1C: Channels A & B Tripped — Degraded Single Channel C Fallback *)
    diDegradationMode_LeftTorque := 1;
    rVoted_Dyno1_LeftTorque_Nm := rDyno1_LeftTorque_ChC;
ELSE
    (* Mode 0: All Channels Tripped — Strict Fail-Safe Lockout *)
    diDegradationMode_LeftTorque := 0;
    rVoted_Dyno1_LeftTorque_Nm := 0.0;
    bSafetyInterlockTripped := TRUE;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* SECTION 1.3: TRIAD 3: DYNO 2 RIGHT AXLE OUTPUT TORQUE FLANGES *)
(* Right Axle High-Precision Dynamic Telemetry Torque Flange Triad [Nm] *)
(* --------------------------------------------------------------------------------------- *)
(* Step 1.3.1: Calculate Pairwise Absolute Channel Discrepancies [Nm] *)
rDev_RightTorque_AB := ABS(rDyno2_RightTorque_ChA - rDyno2_RightTorque_ChB);
rDev_RightTorque_BC := ABS(rDyno2_RightTorque_ChB - rDyno2_RightTorque_ChC);
rDev_RightTorque_CA := ABS(rDyno2_RightTorque_ChC - rDyno2_RightTorque_ChA);

(* Step 1.3.2: Cross-Channel Persistent Discrepancy Debounce Timers *)
IF (rDev_RightTorque_AB > 12.5) THEN
    tTimer_RightTorqueDiscrepancy_AB := tTimer_RightTorqueDiscrepancy_AB + T#1ms;
ELSE
    tTimer_RightTorqueDiscrepancy_AB := T#0ms;
END_IF;

IF (rDev_RightTorque_BC > 12.5) THEN
    tTimer_RightTorqueDiscrepancy_BC := tTimer_RightTorqueDiscrepancy_BC + T#1ms;
ELSE
    tTimer_RightTorqueDiscrepancy_BC := T#0ms;
END_IF;

IF (rDev_RightTorque_CA > 12.5) THEN
    tTimer_RightTorqueDiscrepancy_CA := tTimer_RightTorqueDiscrepancy_CA + T#1ms;
ELSE
    tTimer_RightTorqueDiscrepancy_CA := T#0ms;
END_IF;

(* Step 1.3.3: Individual Channel Discrepancy Fault Detection & Hardware Health *)
IF (NOT bDyno2TorqueHealth_ChA) OR ((tTimer_RightTorqueDiscrepancy_AB >= T#40ms) AND (tTimer_RightTorqueDiscrepancy_CA >= T#40ms)) THEN
    bFault_RightTorque_ChA := TRUE;
END_IF;

IF (NOT bDyno2TorqueHealth_ChB) OR ((tTimer_RightTorqueDiscrepancy_AB >= T#40ms) AND (tTimer_RightTorqueDiscrepancy_BC >= T#40ms)) THEN
    bFault_RightTorque_ChB := TRUE;
END_IF;

IF (NOT bDyno2TorqueHealth_ChC) OR ((tTimer_RightTorqueDiscrepancy_BC >= T#40ms) AND (tTimer_RightTorqueDiscrepancy_CA >= T#40ms)) THEN
    bFault_RightTorque_ChC := TRUE;
END_IF;

(* Step 1.3.4: Bumpless Degradation Logic & Median 2oo3 Voting Structure *)
IF (NOT bFault_RightTorque_ChA) AND (NOT bFault_RightTorque_ChB) AND (NOT bFault_RightTorque_ChC) THEN
    (* Mode 3: 3oo3 Healthy — Deterministic Mid-Value Selection *)
    diDegradationMode_RightTorque := 3;
    IF ((rDyno2_RightTorque_ChA >= rDyno2_RightTorque_ChB) AND (rDyno2_RightTorque_ChA <= rDyno2_RightTorque_ChC)) OR ((rDyno2_RightTorque_ChA >= rDyno2_RightTorque_ChC) AND (rDyno2_RightTorque_ChA <= rDyno2_RightTorque_ChB)) THEN
        rVoted_Dyno2_RightTorque_Nm := rDyno2_RightTorque_ChA;
    ELSIF ((rDyno2_RightTorque_ChB >= rDyno2_RightTorque_ChA) AND (rDyno2_RightTorque_ChB <= rDyno2_RightTorque_ChC)) OR ((rDyno2_RightTorque_ChB >= rDyno2_RightTorque_ChC) AND (rDyno2_RightTorque_ChB <= rDyno2_RightTorque_ChA)) THEN
        rVoted_Dyno2_RightTorque_Nm := rDyno2_RightTorque_ChB;
    ELSE
        rVoted_Dyno2_RightTorque_Nm := rDyno2_RightTorque_ChC;
    END_IF;
ELSIF (NOT bFault_RightTorque_ChA) AND (NOT bFault_RightTorque_ChB) THEN
    (* Mode 2A: Channel C Discrepant — Bumpless 1oo2 Dual Redundant Average of A & B *)
    diDegradationMode_RightTorque := 2;
    rVoted_Dyno2_RightTorque_Nm := 0.5 * (rDyno2_RightTorque_ChA + rDyno2_RightTorque_ChB);
ELSIF (NOT bFault_RightTorque_ChB) AND (NOT bFault_RightTorque_ChC) THEN
    (* Mode 2B: Channel A Discrepant — Bumpless 1oo2 Dual Redundant Average of B & C *)
    diDegradationMode_RightTorque := 2;
    rVoted_Dyno2_RightTorque_Nm := 0.5 * (rDyno2_RightTorque_ChB + rDyno2_RightTorque_ChC);
ELSIF (NOT bFault_RightTorque_ChA) AND (NOT bFault_RightTorque_ChC) THEN
    (* Mode 2C: Channel B Discrepant — Bumpless 1oo2 Dual Redundant Average of A & C *)
    diDegradationMode_RightTorque := 2;
    rVoted_Dyno2_RightTorque_Nm := 0.5 * (rDyno2_RightTorque_ChA + rDyno2_RightTorque_ChC);
ELSIF NOT bFault_RightTorque_ChA THEN
    (* Mode 1A: Channels B & C Tripped — Degraded Single Channel A Fallback *)
    diDegradationMode_RightTorque := 1;
    rVoted_Dyno2_RightTorque_Nm := rDyno2_RightTorque_ChA;
ELSIF NOT bFault_RightTorque_ChB THEN
    (* Mode 1B: Channels A & C Tripped — Degraded Single Channel B Fallback *)
    diDegradationMode_RightTorque := 1;
    rVoted_Dyno2_RightTorque_Nm := rDyno2_RightTorque_ChB;
ELSIF NOT bFault_RightTorque_ChC THEN
    (* Mode 1C: Channels A & B Tripped — Degraded Single Channel C Fallback *)
    diDegradationMode_RightTorque := 1;
    rVoted_Dyno2_RightTorque_Nm := rDyno2_RightTorque_ChC;
ELSE
    (* Mode 0: All Channels Tripped — Strict Fail-Safe Lockout *)
    diDegradationMode_RightTorque := 0;
    rVoted_Dyno2_RightTorque_Nm := 0.0;
    bSafetyInterlockTripped := TRUE;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* SECTION 1.4: TRIAD 4: TRANSMISSION SUMP OIL TEMPERATURE RTDS *)
(* 4-Wire Pt100 RTD Conditioning Sump Temperature Triad [deg C] *)
(* --------------------------------------------------------------------------------------- *)
(* Step 1.4.1: Calculate Pairwise Absolute Channel Discrepancies [deg C] *)
rDev_OilTemp_AB := ABS(rOilTemp_Sump_ChA - rOilTemp_Sump_ChB);
rDev_OilTemp_BC := ABS(rOilTemp_Sump_ChB - rOilTemp_Sump_ChC);
rDev_OilTemp_CA := ABS(rOilTemp_Sump_ChC - rOilTemp_Sump_ChA);

(* Step 1.4.2: Cross-Channel Persistent Discrepancy Debounce Timers *)
IF (rDev_OilTemp_AB > 1.25) THEN
    tTimer_OilTempDiscrepancy_AB := tTimer_OilTempDiscrepancy_AB + T#1ms;
ELSE
    tTimer_OilTempDiscrepancy_AB := T#0ms;
END_IF;

IF (rDev_OilTemp_BC > 1.25) THEN
    tTimer_OilTempDiscrepancy_BC := tTimer_OilTempDiscrepancy_BC + T#1ms;
ELSE
    tTimer_OilTempDiscrepancy_BC := T#0ms;
END_IF;

IF (rDev_OilTemp_CA > 1.25) THEN
    tTimer_OilTempDiscrepancy_CA := tTimer_OilTempDiscrepancy_CA + T#1ms;
ELSE
    tTimer_OilTempDiscrepancy_CA := T#0ms;
END_IF;

(* Step 1.4.3: Individual Channel Discrepancy Fault Detection & Hardware Health *)
IF (NOT bOilTempHealth_ChA) OR ((tTimer_OilTempDiscrepancy_AB >= T#250ms) AND (tTimer_OilTempDiscrepancy_CA >= T#250ms)) THEN
    bFault_OilTemp_ChA := TRUE;
END_IF;

IF (NOT bOilTempHealth_ChB) OR ((tTimer_OilTempDiscrepancy_AB >= T#250ms) AND (tTimer_OilTempDiscrepancy_BC >= T#250ms)) THEN
    bFault_OilTemp_ChB := TRUE;
END_IF;

IF (NOT bOilTempHealth_ChC) OR ((tTimer_OilTempDiscrepancy_BC >= T#250ms) AND (tTimer_OilTempDiscrepancy_CA >= T#250ms)) THEN
    bFault_OilTemp_ChC := TRUE;
END_IF;

(* Step 1.4.4: Bumpless Degradation Logic & Median 2oo3 Voting Structure *)
IF (NOT bFault_OilTemp_ChA) AND (NOT bFault_OilTemp_ChB) AND (NOT bFault_OilTemp_ChC) THEN
    (* Mode 3: 3oo3 Healthy — Deterministic Mid-Value Selection *)
    diDegradationMode_OilTemp := 3;
    IF ((rOilTemp_Sump_ChA >= rOilTemp_Sump_ChB) AND (rOilTemp_Sump_ChA <= rOilTemp_Sump_ChC)) OR ((rOilTemp_Sump_ChA >= rOilTemp_Sump_ChC) AND (rOilTemp_Sump_ChA <= rOilTemp_Sump_ChB)) THEN
        rVoted_OilTemp_Sump_degC := rOilTemp_Sump_ChA;
    ELSIF ((rOilTemp_Sump_ChB >= rOilTemp_Sump_ChA) AND (rOilTemp_Sump_ChB <= rOilTemp_Sump_ChC)) OR ((rOilTemp_Sump_ChB >= rOilTemp_Sump_ChC) AND (rOilTemp_Sump_ChB <= rOilTemp_Sump_ChA)) THEN
        rVoted_OilTemp_Sump_degC := rOilTemp_Sump_ChB;
    ELSE
        rVoted_OilTemp_Sump_degC := rOilTemp_Sump_ChC;
    END_IF;
ELSIF (NOT bFault_OilTemp_ChA) AND (NOT bFault_OilTemp_ChB) THEN
    (* Mode 2A: Channel C Discrepant — Bumpless 1oo2 Dual Redundant Average of A & B *)
    diDegradationMode_OilTemp := 2;
    rVoted_OilTemp_Sump_degC := 0.5 * (rOilTemp_Sump_ChA + rOilTemp_Sump_ChB);
ELSIF (NOT bFault_OilTemp_ChB) AND (NOT bFault_OilTemp_ChC) THEN
    (* Mode 2B: Channel A Discrepant — Bumpless 1oo2 Dual Redundant Average of B & C *)
    diDegradationMode_OilTemp := 2;
    rVoted_OilTemp_Sump_degC := 0.5 * (rOilTemp_Sump_ChB + rOilTemp_Sump_ChC);
ELSIF (NOT bFault_OilTemp_ChA) AND (NOT bFault_OilTemp_ChC) THEN
    (* Mode 2C: Channel B Discrepant — Bumpless 1oo2 Dual Redundant Average of A & C *)
    diDegradationMode_OilTemp := 2;
    rVoted_OilTemp_Sump_degC := 0.5 * (rOilTemp_Sump_ChA + rOilTemp_Sump_ChC);
ELSIF NOT bFault_OilTemp_ChA THEN
    (* Mode 1A: Channels B & C Tripped — Degraded Single Channel A Fallback *)
    diDegradationMode_OilTemp := 1;
    rVoted_OilTemp_Sump_degC := rOilTemp_Sump_ChA;
ELSIF NOT bFault_OilTemp_ChB THEN
    (* Mode 1B: Channels A & C Tripped — Degraded Single Channel B Fallback *)
    diDegradationMode_OilTemp := 1;
    rVoted_OilTemp_Sump_degC := rOilTemp_Sump_ChB;
ELSIF NOT bFault_OilTemp_ChC THEN
    (* Mode 1C: Channels A & B Tripped — Degraded Single Channel C Fallback *)
    diDegradationMode_OilTemp := 1;
    rVoted_OilTemp_Sump_degC := rOilTemp_Sump_ChC;
ELSE
    (* Mode 0: All Channels Tripped — Strict Fail-Safe Lockout *)
    diDegradationMode_OilTemp := 0;
    rVoted_OilTemp_Sump_degC := 80.0;
    bSafetyInterlockTripped := TRUE;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* SECTION 1.5: TRIAD 5: MAIN LINE HYDRAULIC PRESSURE TRANSDUCERS *)
(* Electro-Proportional Main Circuit Hydraulic Line Pressure Triad [bar] *)
(* --------------------------------------------------------------------------------------- *)
(* Step 1.5.1: Calculate Pairwise Absolute Channel Discrepancies [bar] *)
rDev_MainLinePress_AB := ABS(rMainLinePress_ChA - rMainLinePress_ChB);
rDev_MainLinePress_BC := ABS(rMainLinePress_ChB - rMainLinePress_ChC);
rDev_MainLinePress_CA := ABS(rMainLinePress_ChC - rMainLinePress_ChA);

(* Step 1.5.2: Cross-Channel Persistent Discrepancy Debounce Timers *)
IF (rDev_MainLinePress_AB > 0.95) THEN
    tTimer_MainLineDiscrepancy_AB := tTimer_MainLineDiscrepancy_AB + T#1ms;
ELSE
    tTimer_MainLineDiscrepancy_AB := T#0ms;
END_IF;

IF (rDev_MainLinePress_BC > 0.95) THEN
    tTimer_MainLineDiscrepancy_BC := tTimer_MainLineDiscrepancy_BC + T#1ms;
ELSE
    tTimer_MainLineDiscrepancy_BC := T#0ms;
END_IF;

IF (rDev_MainLinePress_CA > 0.95) THEN
    tTimer_MainLineDiscrepancy_CA := tTimer_MainLineDiscrepancy_CA + T#1ms;
ELSE
    tTimer_MainLineDiscrepancy_CA := T#0ms;
END_IF;

(* Step 1.5.3: Individual Channel Discrepancy Fault Detection & Hardware Health *)
IF (NOT bMainLinePressHealth_ChA) OR ((tTimer_MainLineDiscrepancy_AB >= T#50ms) AND (tTimer_MainLineDiscrepancy_CA >= T#50ms)) THEN
    bFault_MainLinePress_ChA := TRUE;
END_IF;

IF (NOT bMainLinePressHealth_ChB) OR ((tTimer_MainLineDiscrepancy_AB >= T#50ms) AND (tTimer_MainLineDiscrepancy_BC >= T#50ms)) THEN
    bFault_MainLinePress_ChB := TRUE;
END_IF;

IF (NOT bMainLinePressHealth_ChC) OR ((tTimer_MainLineDiscrepancy_BC >= T#50ms) AND (tTimer_MainLineDiscrepancy_CA >= T#50ms)) THEN
    bFault_MainLinePress_ChC := TRUE;
END_IF;

(* Step 1.5.4: Bumpless Degradation Logic & Median 2oo3 Voting Structure *)
IF (NOT bFault_MainLinePress_ChA) AND (NOT bFault_MainLinePress_ChB) AND (NOT bFault_MainLinePress_ChC) THEN
    (* Mode 3: 3oo3 Healthy — Deterministic Mid-Value Selection *)
    diDegradationMode_MainLine := 3;
    IF ((rMainLinePress_ChA >= rMainLinePress_ChB) AND (rMainLinePress_ChA <= rMainLinePress_ChC)) OR ((rMainLinePress_ChA >= rMainLinePress_ChC) AND (rMainLinePress_ChA <= rMainLinePress_ChB)) THEN
        rVoted_MainLinePress_bar := rMainLinePress_ChA;
    ELSIF ((rMainLinePress_ChB >= rMainLinePress_ChA) AND (rMainLinePress_ChB <= rMainLinePress_ChC)) OR ((rMainLinePress_ChB >= rMainLinePress_ChC) AND (rMainLinePress_ChB <= rMainLinePress_ChA)) THEN
        rVoted_MainLinePress_bar := rMainLinePress_ChB;
    ELSE
        rVoted_MainLinePress_bar := rMainLinePress_ChC;
    END_IF;
ELSIF (NOT bFault_MainLinePress_ChA) AND (NOT bFault_MainLinePress_ChB) THEN
    (* Mode 2A: Channel C Discrepant — Bumpless 1oo2 Dual Redundant Average of A & B *)
    diDegradationMode_MainLine := 2;
    rVoted_MainLinePress_bar := 0.5 * (rMainLinePress_ChA + rMainLinePress_ChB);
ELSIF (NOT bFault_MainLinePress_ChB) AND (NOT bFault_MainLinePress_ChC) THEN
    (* Mode 2B: Channel A Discrepant — Bumpless 1oo2 Dual Redundant Average of B & C *)
    diDegradationMode_MainLine := 2;
    rVoted_MainLinePress_bar := 0.5 * (rMainLinePress_ChB + rMainLinePress_ChC);
ELSIF (NOT bFault_MainLinePress_ChA) AND (NOT bFault_MainLinePress_ChC) THEN
    (* Mode 2C: Channel B Discrepant — Bumpless 1oo2 Dual Redundant Average of A & C *)
    diDegradationMode_MainLine := 2;
    rVoted_MainLinePress_bar := 0.5 * (rMainLinePress_ChA + rMainLinePress_ChC);
ELSIF NOT bFault_MainLinePress_ChA THEN
    (* Mode 1A: Channels B & C Tripped — Degraded Single Channel A Fallback *)
    diDegradationMode_MainLine := 1;
    rVoted_MainLinePress_bar := rMainLinePress_ChA;
ELSIF NOT bFault_MainLinePress_ChB THEN
    (* Mode 1B: Channels A & C Tripped — Degraded Single Channel B Fallback *)
    diDegradationMode_MainLine := 1;
    rVoted_MainLinePress_bar := rMainLinePress_ChB;
ELSIF NOT bFault_MainLinePress_ChC THEN
    (* Mode 1C: Channels A & B Tripped — Degraded Single Channel C Fallback *)
    diDegradationMode_MainLine := 1;
    rVoted_MainLinePress_bar := rMainLinePress_ChC;
ELSE
    (* Mode 0: All Channels Tripped — Strict Fail-Safe Lockout *)
    diDegradationMode_MainLine := 0;
    rVoted_MainLinePress_bar := 0.0;
    bSafetyInterlockTripped := TRUE;
END_IF;

(* ======================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE ESTIMATION & MULTI-ORDER SPECTRAL OBSERVER*)
(* 8x8 STATE-SPACE, KALMAN UPDATE, SYNCHRO FRICTION, 8-ORDER FFT, DIFFERENTIAL, & SPOOL ODE*)
(* ======================================================================================= *)

(* --- SECTION 2.1: MEASUREMENT VECTOR NORMALIZATION & DERIVATION --- *)
(* aY_Measured[1..6]: 1=N_in [rpm], 2=N_left [rpm], 3=N_right [rpm], *)
(*                    4=T_left [Nm], 5=T_right [Nm], 6=P_line [bar] *)
aY_Measured[1] := rVoted_InputShaftSpeed_RPM;
aY_Measured[2] := rDiff_LeftWheelSpeed_RPM;
aY_Measured[3] := rDiff_RightWheelSpeed_RPM;
aY_Measured[4] := rVoted_Dyno1_LeftTorque_Nm;
aY_Measured[5] := rVoted_Dyno2_RightTorque_Nm;
aY_Measured[6] := rVoted_MainLinePress_bar;

(* --- SECTION 2.2: 8x8 DISCRETE STATE-SPACE PRIOR PROPAGATION (x_prior = A*x + B*u) --- *)
(* Sample Period dt = 1.0 ms deterministic cycle *)
(* State Component x_prior[1] *)
aX_StatePrior[1] := (mA_Matrix[1, 1] * aX_StateEstimate[1]) + (mA_Matrix[1, 2] * aX_StateEstimate[2]) + (mA_Matrix[1, 3] * aX_StateEstimate[3]) + (mA_Matrix[1, 4] * aX_StateEstimate[4]) + (mA_Matrix[1, 5] * aX_StateEstimate[5]) + (mA_Matrix[1, 6] * aX_StateEstimate[6]) + (mA_Matrix[1, 7] * aX_StateEstimate[7]) + (mA_Matrix[1, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[1, 1] * aU_Traj[0, 1]) + (mB_Matrix[1, 2] * aU_Traj[0, 2]) + (mB_Matrix[1, 3] * aU_Traj[0, 3]) + (mB_Matrix[1, 4] * aU_Traj[0, 4]);

(* State Component x_prior[2] *)
aX_StatePrior[2] := (mA_Matrix[2, 1] * aX_StateEstimate[1]) + (mA_Matrix[2, 2] * aX_StateEstimate[2]) + (mA_Matrix[2, 3] * aX_StateEstimate[3]) + (mA_Matrix[2, 4] * aX_StateEstimate[4]) + (mA_Matrix[2, 5] * aX_StateEstimate[5]) + (mA_Matrix[2, 6] * aX_StateEstimate[6]) + (mA_Matrix[2, 7] * aX_StateEstimate[7]) + (mA_Matrix[2, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[2, 1] * aU_Traj[0, 1]) + (mB_Matrix[2, 2] * aU_Traj[0, 2]) + (mB_Matrix[2, 3] * aU_Traj[0, 3]) + (mB_Matrix[2, 4] * aU_Traj[0, 4]);

(* State Component x_prior[3] *)
aX_StatePrior[3] := (mA_Matrix[3, 1] * aX_StateEstimate[1]) + (mA_Matrix[3, 2] * aX_StateEstimate[2]) + (mA_Matrix[3, 3] * aX_StateEstimate[3]) + (mA_Matrix[3, 4] * aX_StateEstimate[4]) + (mA_Matrix[3, 5] * aX_StateEstimate[5]) + (mA_Matrix[3, 6] * aX_StateEstimate[6]) + (mA_Matrix[3, 7] * aX_StateEstimate[7]) + (mA_Matrix[3, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[3, 1] * aU_Traj[0, 1]) + (mB_Matrix[3, 2] * aU_Traj[0, 2]) + (mB_Matrix[3, 3] * aU_Traj[0, 3]) + (mB_Matrix[3, 4] * aU_Traj[0, 4]);

(* State Component x_prior[4] *)
aX_StatePrior[4] := (mA_Matrix[4, 1] * aX_StateEstimate[1]) + (mA_Matrix[4, 2] * aX_StateEstimate[2]) + (mA_Matrix[4, 3] * aX_StateEstimate[3]) + (mA_Matrix[4, 4] * aX_StateEstimate[4]) + (mA_Matrix[4, 5] * aX_StateEstimate[5]) + (mA_Matrix[4, 6] * aX_StateEstimate[6]) + (mA_Matrix[4, 7] * aX_StateEstimate[7]) + (mA_Matrix[4, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[4, 1] * aU_Traj[0, 1]) + (mB_Matrix[4, 2] * aU_Traj[0, 2]) + (mB_Matrix[4, 3] * aU_Traj[0, 3]) + (mB_Matrix[4, 4] * aU_Traj[0, 4]);

(* State Component x_prior[5] *)
aX_StatePrior[5] := (mA_Matrix[5, 1] * aX_StateEstimate[1]) + (mA_Matrix[5, 2] * aX_StateEstimate[2]) + (mA_Matrix[5, 3] * aX_StateEstimate[3]) + (mA_Matrix[5, 4] * aX_StateEstimate[4]) + (mA_Matrix[5, 5] * aX_StateEstimate[5]) + (mA_Matrix[5, 6] * aX_StateEstimate[6]) + (mA_Matrix[5, 7] * aX_StateEstimate[7]) + (mA_Matrix[5, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[5, 1] * aU_Traj[0, 1]) + (mB_Matrix[5, 2] * aU_Traj[0, 2]) + (mB_Matrix[5, 3] * aU_Traj[0, 3]) + (mB_Matrix[5, 4] * aU_Traj[0, 4]);

(* State Component x_prior[6] *)
aX_StatePrior[6] := (mA_Matrix[6, 1] * aX_StateEstimate[1]) + (mA_Matrix[6, 2] * aX_StateEstimate[2]) + (mA_Matrix[6, 3] * aX_StateEstimate[3]) + (mA_Matrix[6, 4] * aX_StateEstimate[4]) + (mA_Matrix[6, 5] * aX_StateEstimate[5]) + (mA_Matrix[6, 6] * aX_StateEstimate[6]) + (mA_Matrix[6, 7] * aX_StateEstimate[7]) + (mA_Matrix[6, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[6, 1] * aU_Traj[0, 1]) + (mB_Matrix[6, 2] * aU_Traj[0, 2]) + (mB_Matrix[6, 3] * aU_Traj[0, 3]) + (mB_Matrix[6, 4] * aU_Traj[0, 4]);

(* State Component x_prior[7] *)
aX_StatePrior[7] := (mA_Matrix[7, 1] * aX_StateEstimate[1]) + (mA_Matrix[7, 2] * aX_StateEstimate[2]) + (mA_Matrix[7, 3] * aX_StateEstimate[3]) + (mA_Matrix[7, 4] * aX_StateEstimate[4]) + (mA_Matrix[7, 5] * aX_StateEstimate[5]) + (mA_Matrix[7, 6] * aX_StateEstimate[6]) + (mA_Matrix[7, 7] * aX_StateEstimate[7]) + (mA_Matrix[7, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[7, 1] * aU_Traj[0, 1]) + (mB_Matrix[7, 2] * aU_Traj[0, 2]) + (mB_Matrix[7, 3] * aU_Traj[0, 3]) + (mB_Matrix[7, 4] * aU_Traj[0, 4]);

(* State Component x_prior[8] *)
aX_StatePrior[8] := (mA_Matrix[8, 1] * aX_StateEstimate[1]) + (mA_Matrix[8, 2] * aX_StateEstimate[2]) + (mA_Matrix[8, 3] * aX_StateEstimate[3]) + (mA_Matrix[8, 4] * aX_StateEstimate[4]) + (mA_Matrix[8, 5] * aX_StateEstimate[5]) + (mA_Matrix[8, 6] * aX_StateEstimate[6]) + (mA_Matrix[8, 7] * aX_StateEstimate[7]) + (mA_Matrix[8, 8] * aX_StateEstimate[8]) +
                     (mB_Matrix[8, 1] * aU_Traj[0, 1]) + (mB_Matrix[8, 2] * aU_Traj[0, 2]) + (mB_Matrix[8, 3] * aU_Traj[0, 3]) + (mB_Matrix[8, 4] * aU_Traj[0, 4]);

(* --- SECTION 2.3: 6x8 OUTPUT PREDICTION (y_pred = C*x_prior + D*u) --- *)
(* Output Component y_pred[1] *)
aY_Predicted[1] := (mC_Matrix[1, 1] * aX_StatePrior[1]) + (mC_Matrix[1, 2] * aX_StatePrior[2]) + (mC_Matrix[1, 3] * aX_StatePrior[3]) + (mC_Matrix[1, 4] * aX_StatePrior[4]) + (mC_Matrix[1, 5] * aX_StatePrior[5]) + (mC_Matrix[1, 6] * aX_StatePrior[6]) + (mC_Matrix[1, 7] * aX_StatePrior[7]) + (mC_Matrix[1, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[1, 1] * aU_Traj[0, 1]) + (mD_Matrix[1, 2] * aU_Traj[0, 2]) + (mD_Matrix[1, 3] * aU_Traj[0, 3]) + (mD_Matrix[1, 4] * aU_Traj[0, 4]);

(* Output Component y_pred[2] *)
aY_Predicted[2] := (mC_Matrix[2, 1] * aX_StatePrior[1]) + (mC_Matrix[2, 2] * aX_StatePrior[2]) + (mC_Matrix[2, 3] * aX_StatePrior[3]) + (mC_Matrix[2, 4] * aX_StatePrior[4]) + (mC_Matrix[2, 5] * aX_StatePrior[5]) + (mC_Matrix[2, 6] * aX_StatePrior[6]) + (mC_Matrix[2, 7] * aX_StatePrior[7]) + (mC_Matrix[2, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[2, 1] * aU_Traj[0, 1]) + (mD_Matrix[2, 2] * aU_Traj[0, 2]) + (mD_Matrix[2, 3] * aU_Traj[0, 3]) + (mD_Matrix[2, 4] * aU_Traj[0, 4]);

(* Output Component y_pred[3] *)
aY_Predicted[3] := (mC_Matrix[3, 1] * aX_StatePrior[1]) + (mC_Matrix[3, 2] * aX_StatePrior[2]) + (mC_Matrix[3, 3] * aX_StatePrior[3]) + (mC_Matrix[3, 4] * aX_StatePrior[4]) + (mC_Matrix[3, 5] * aX_StatePrior[5]) + (mC_Matrix[3, 6] * aX_StatePrior[6]) + (mC_Matrix[3, 7] * aX_StatePrior[7]) + (mC_Matrix[3, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[3, 1] * aU_Traj[0, 1]) + (mD_Matrix[3, 2] * aU_Traj[0, 2]) + (mD_Matrix[3, 3] * aU_Traj[0, 3]) + (mD_Matrix[3, 4] * aU_Traj[0, 4]);

(* Output Component y_pred[4] *)
aY_Predicted[4] := (mC_Matrix[4, 1] * aX_StatePrior[1]) + (mC_Matrix[4, 2] * aX_StatePrior[2]) + (mC_Matrix[4, 3] * aX_StatePrior[3]) + (mC_Matrix[4, 4] * aX_StatePrior[4]) + (mC_Matrix[4, 5] * aX_StatePrior[5]) + (mC_Matrix[4, 6] * aX_StatePrior[6]) + (mC_Matrix[4, 7] * aX_StatePrior[7]) + (mC_Matrix[4, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[4, 1] * aU_Traj[0, 1]) + (mD_Matrix[4, 2] * aU_Traj[0, 2]) + (mD_Matrix[4, 3] * aU_Traj[0, 3]) + (mD_Matrix[4, 4] * aU_Traj[0, 4]);

(* Output Component y_pred[5] *)
aY_Predicted[5] := (mC_Matrix[5, 1] * aX_StatePrior[1]) + (mC_Matrix[5, 2] * aX_StatePrior[2]) + (mC_Matrix[5, 3] * aX_StatePrior[3]) + (mC_Matrix[5, 4] * aX_StatePrior[4]) + (mC_Matrix[5, 5] * aX_StatePrior[5]) + (mC_Matrix[5, 6] * aX_StatePrior[6]) + (mC_Matrix[5, 7] * aX_StatePrior[7]) + (mC_Matrix[5, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[5, 1] * aU_Traj[0, 1]) + (mD_Matrix[5, 2] * aU_Traj[0, 2]) + (mD_Matrix[5, 3] * aU_Traj[0, 3]) + (mD_Matrix[5, 4] * aU_Traj[0, 4]);

(* Output Component y_pred[6] *)
aY_Predicted[6] := (mC_Matrix[6, 1] * aX_StatePrior[1]) + (mC_Matrix[6, 2] * aX_StatePrior[2]) + (mC_Matrix[6, 3] * aX_StatePrior[3]) + (mC_Matrix[6, 4] * aX_StatePrior[4]) + (mC_Matrix[6, 5] * aX_StatePrior[5]) + (mC_Matrix[6, 6] * aX_StatePrior[6]) + (mC_Matrix[6, 7] * aX_StatePrior[7]) + (mC_Matrix[6, 8] * aX_StatePrior[8]) +
                      (mD_Matrix[6, 1] * aU_Traj[0, 1]) + (mD_Matrix[6, 2] * aU_Traj[0, 2]) + (mD_Matrix[6, 3] * aU_Traj[0, 3]) + (mD_Matrix[6, 4] * aU_Traj[0, 4]);

(* --- SECTION 2.4: INNOVATION RESIDUAL CALCULATION (e = y_meas - y_pred) --- *)
aE_Innovation[1] := aY_Measured[1] - aY_Predicted[1];
aE_Innovation[2] := aY_Measured[2] - aY_Predicted[2];
aE_Innovation[3] := aY_Measured[3] - aY_Predicted[3];
aE_Innovation[4] := aY_Measured[4] - aY_Predicted[4];
aE_Innovation[5] := aY_Measured[5] - aY_Predicted[5];
aE_Innovation[6] := aY_Measured[6] - aY_Predicted[6];

(* --- SECTION 2.5: 8x6 STEADY-STATE KALMAN FILTER INNOVATION UPDATE --- *)
(* x_post = x_prior + L * e *)
aX_StateEstimate[1] := aX_StatePrior[1] + ((mL_KalmanGain[1, 1] * aE_Innovation[1]) + (mL_KalmanGain[1, 2] * aE_Innovation[2]) + (mL_KalmanGain[1, 3] * aE_Innovation[3]) + (mL_KalmanGain[1, 4] * aE_Innovation[4]) + (mL_KalmanGain[1, 5] * aE_Innovation[5]) + (mL_KalmanGain[1, 6] * aE_Innovation[6]));
aX_StateEstimate[2] := aX_StatePrior[2] + ((mL_KalmanGain[2, 1] * aE_Innovation[1]) + (mL_KalmanGain[2, 2] * aE_Innovation[2]) + (mL_KalmanGain[2, 3] * aE_Innovation[3]) + (mL_KalmanGain[2, 4] * aE_Innovation[4]) + (mL_KalmanGain[2, 5] * aE_Innovation[5]) + (mL_KalmanGain[2, 6] * aE_Innovation[6]));
aX_StateEstimate[3] := aX_StatePrior[3] + ((mL_KalmanGain[3, 1] * aE_Innovation[1]) + (mL_KalmanGain[3, 2] * aE_Innovation[2]) + (mL_KalmanGain[3, 3] * aE_Innovation[3]) + (mL_KalmanGain[3, 4] * aE_Innovation[4]) + (mL_KalmanGain[3, 5] * aE_Innovation[5]) + (mL_KalmanGain[3, 6] * aE_Innovation[6]));
aX_StateEstimate[4] := aX_StatePrior[4] + ((mL_KalmanGain[4, 1] * aE_Innovation[1]) + (mL_KalmanGain[4, 2] * aE_Innovation[2]) + (mL_KalmanGain[4, 3] * aE_Innovation[3]) + (mL_KalmanGain[4, 4] * aE_Innovation[4]) + (mL_KalmanGain[4, 5] * aE_Innovation[5]) + (mL_KalmanGain[4, 6] * aE_Innovation[6]));
aX_StateEstimate[5] := aX_StatePrior[5] + ((mL_KalmanGain[5, 1] * aE_Innovation[1]) + (mL_KalmanGain[5, 2] * aE_Innovation[2]) + (mL_KalmanGain[5, 3] * aE_Innovation[3]) + (mL_KalmanGain[5, 4] * aE_Innovation[4]) + (mL_KalmanGain[5, 5] * aE_Innovation[5]) + (mL_KalmanGain[5, 6] * aE_Innovation[6]));
aX_StateEstimate[6] := aX_StatePrior[6] + ((mL_KalmanGain[6, 1] * aE_Innovation[1]) + (mL_KalmanGain[6, 2] * aE_Innovation[2]) + (mL_KalmanGain[6, 3] * aE_Innovation[3]) + (mL_KalmanGain[6, 4] * aE_Innovation[4]) + (mL_KalmanGain[6, 5] * aE_Innovation[5]) + (mL_KalmanGain[6, 6] * aE_Innovation[6]));
aX_StateEstimate[7] := aX_StatePrior[7] + ((mL_KalmanGain[7, 1] * aE_Innovation[1]) + (mL_KalmanGain[7, 2] * aE_Innovation[2]) + (mL_KalmanGain[7, 3] * aE_Innovation[3]) + (mL_KalmanGain[7, 4] * aE_Innovation[4]) + (mL_KalmanGain[7, 5] * aE_Innovation[5]) + (mL_KalmanGain[7, 6] * aE_Innovation[6]));
aX_StateEstimate[8] := aX_StatePrior[8] + ((mL_KalmanGain[8, 1] * aE_Innovation[1]) + (mL_KalmanGain[8, 2] * aE_Innovation[2]) + (mL_KalmanGain[8, 3] * aE_Innovation[3]) + (mL_KalmanGain[8, 4] * aE_Innovation[4]) + (mL_KalmanGain[8, 5] * aE_Innovation[5]) + (mL_KalmanGain[8, 6] * aE_Innovation[6]));

(* --- SECTION 2.6: SYNCHRONIZER DYNAMIC CONE FRICTION & REACTION FORCE OBSERVER --- *)
(* Active Gear Ratio & Pinion Teeth Lookup *)
CASE diActiveTestingGear OF
    1:  rActiveGearRatio := rRecipe_GearRatio_G1; diActivePinionTeeth := diRecipe_PinionTeeth_G1;
    2:  rActiveGearRatio := rRecipe_GearRatio_G2; diActivePinionTeeth := diRecipe_PinionTeeth_G2;
    3:  rActiveGearRatio := rRecipe_GearRatio_G3; diActivePinionTeeth := diRecipe_PinionTeeth_G3;
    4:  rActiveGearRatio := rRecipe_GearRatio_G4; diActivePinionTeeth := diRecipe_PinionTeeth_G4;
    5:  rActiveGearRatio := rRecipe_GearRatio_G5; diActivePinionTeeth := diRecipe_PinionTeeth_G5;
    6:  rActiveGearRatio := rRecipe_GearRatio_G6; diActivePinionTeeth := diRecipe_PinionTeeth_G6;
    7:  rActiveGearRatio := rRecipe_GearRatio_G7; diActivePinionTeeth := diRecipe_PinionTeeth_G7;
    8:  rActiveGearRatio := rRecipe_GearRatio_GR; diActivePinionTeeth := diRecipe_PinionTeeth_GR;
ELSE
    rActiveGearRatio := 1.0; diActivePinionTeeth := 23;
END_CASE;

(* Relative Rotational Velocity Between Sleeve and Cone [rad/s] *)
rSync_RelativeSpeed_rads := ABS(aX_StateEstimate[1] - (rActiveGearRatio * aX_StateEstimate[5])) * 0.104719755; (* 2*pi/60 *)
rSync_SlidingVelocity_mps := rSync_RelativeSpeed_rads * rSync_MeanConeRadius_m;

(* Stribeck Lubrication Curve: mu(v) = mu_hydro + (mu_bound - mu_hydro) / (1 + (v/v_s)^delta) *)
IF (rSync_SlidingVelocity_mps < 0.001) THEN
    rSync_CalculatedFrictionMu := rSync_Stribeck_MuBoundary;
ELSE
    rSync_CalculatedFrictionMu := rSync_Stribeck_MuHydrodynamic +
        ((rSync_Stribeck_MuBoundary - rSync_Stribeck_MuHydrodynamic) /
         (1.0 + 2.5 * (rSync_SlidingVelocity_mps / rSync_Stribeck_StribeckVel_mps) +
                1.2 * (rSync_SlidingVelocity_mps / rSync_Stribeck_StribeckVel_mps) * (rSync_SlidingVelocity_mps / rSync_Stribeck_StribeckVel_mps)));
END_IF;

(* First-Principles Normal Contact Pressure & Theoretical Synchronizing Force *)
(* F_sync = mu * F_act / sin(alpha) *)
rSync_ContactPressure_bar := (aX_StateEstimate[7] * 1000.0) / (3.14159265 * 0.0028 * 0.1305 * 100000.0); (* bar *)
IF (rSync_CalculatedFrictionMu > 0.01) THEN
    rSync_TheoreticalSyncForce_kN := (aX_StateEstimate[7] * rSync_CalculatedFrictionMu) / 0.1305; (* sin(7.5 deg) ~= 0.1305 *)
ELSE
    rSync_TheoreticalSyncForce_kN := 0.0;
END_IF;
rSync_ForceDiscrepancy_kN := ABS(aX_StateEstimate[7] - rSync_TheoreticalSyncForce_kN);
rObs_SynchronizerFrictionCoeff := rSync_CalculatedFrictionMu;
rObs_ShiftFork_PeakForce_kN := MAX(rObs_ShiftFork_PeakForce_kN, aX_StateEstimate[7]);

(* Dynamic Thermal Interface Estimation on Synchronizer Cone [deg C] *)
(* dT/dt = (P_fric - h*A*(T - T_oil)) / (m*cp) with dt = 1ms *)
rObs_SynchronizerConeTemp_degC := rObs_SynchronizerConeTemp_degC +
    0.001 * (((rSync_TheoreticalSyncForce_kN * 1000.0 * rSync_SlidingVelocity_mps) -
             (350.0 * 0.0042 * (rObs_SynchronizerConeTemp_degC - rVoted_OilTemp_Sump_degC))) /
            (0.185 * 460.0));

(* --- SECTION 2.7: REAL-TIME 8-ORDER GEAR MESH TOOTH ACOUSTIC ORDER TRACKING --- *)
(* Fundamental Tooth Meshing Frequency: f_mesh = (N_in / 60.0) * Z_pinion [Hz] *)
IF (rVoted_InputShaftSpeed_RPM > 10.0) THEN
    rFundamentalMeshFreq_Hz := (rVoted_InputShaftSpeed_RPM / 60.0) * DINT_TO_REAL(diActivePinionTeeth);
ELSE
    rFundamentalMeshFreq_Hz := 1.0;
END_IF;

(* Wideband Casing Accelerometers Acceleration Energy Integration [g RMS] *)
rWidebandVib_RawSumSquare := (rVib_InputShaft_Front_g * rVib_InputShaft_Front_g) +
                             (rVib_InputShaft_Rear_g * rVib_InputShaft_Rear_g) +
                             (rVib_Countershaft_Odd_g * rVib_Countershaft_Odd_g) +
                             (rVib_Countershaft_Even_g * rVib_Countershaft_Even_g) +
                             (rVib_Differential_Left_g * rVib_Differential_Left_g) +
                             (rVib_Differential_Right_g * rVib_Differential_Right_g);
rObs_GearboxCasing_OverallVibRMS_g := SQRT(rWidebandVib_RawSumSquare / 6.0);
rWidebandVib_Peak_g := MAX(ABS(rVib_InputShaft_Front_g),
                       MAX(ABS(rVib_InputShaft_Rear_g),
                       MAX(ABS(rVib_Countershaft_Odd_g),
                       MAX(ABS(rVib_Countershaft_Even_g),
                       MAX(ABS(rVib_Differential_Left_g), ABS(rVib_Differential_Right_g))))));

(* Statistical Moments: Crest Factor & Kurtosis *)
IF (rObs_GearboxCasing_OverallVibRMS_g > 0.05) THEN
    rObs_CasingVib_CrestFactor := rWidebandVib_Peak_g / rObs_GearboxCasing_OverallVibRMS_g;
    rWidebandVib_RawSum4th := (rVib_InputShaft_Front_g * rVib_InputShaft_Front_g * rVib_InputShaft_Front_g * rVib_InputShaft_Front_g) +
                              (rVib_Countershaft_Odd_g * rVib_Countershaft_Odd_g * rVib_Countershaft_Odd_g * rVib_Countershaft_Odd_g) +
                              (rVib_Differential_Left_g * rVib_Differential_Left_g * rVib_Differential_Left_g * rVib_Differential_Left_g);
    rObs_CasingVib_Kurtosis := (rWidebandVib_RawSum4th / 3.0) /
                               ((rObs_GearboxCasing_OverallVibRMS_g * rObs_GearboxCasing_OverallVibRMS_g) *
                                (rObs_GearboxCasing_OverallVibRMS_g * rObs_GearboxCasing_OverallVibRMS_g) + 0.0001);
ELSE
    rObs_CasingVib_CrestFactor := 1.414;
    rObs_CasingVib_Kurtosis := 3.000;
END_IF;

(* Order Tracking Fourier Harmonic Filtering across Harmonics 1H through 8H *)
(* --- Harmonic Order 1H: f_1H = 1 * f_mesh --- *)
aMeshHarmonicFreq_Hz[1] := 1.0 * rFundamentalMeshFreq_Hz;
aMeshHarmonicEnergy_Raw[1] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *
                               (1.0000);
aMeshHarmonicEnergy_Filt[1] := (0.940 * aMeshHarmonicEnergy_Filt[1]) + (0.060 * aMeshHarmonicEnergy_Raw[1]);
rObs_GearMesh_Order1_Energy_gRMS := aMeshHarmonicEnergy_Filt[1];

(* --- Harmonic Order 2H: f_2H = 2 * f_mesh --- *)
aMeshHarmonicFreq_Hz[2] := 2.0 * rFundamentalMeshFreq_Hz;
aMeshHarmonicEnergy_Raw[2] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *
                               (0.7071);
aMeshHarmonicEnergy_Filt[2] := (0.940 * aMeshHarmonicEnergy_Filt[2]) + (0.060 * aMeshHarmonicEnergy_Raw[2]);
rObs_GearMesh_Order2_Energy_gRMS := aMeshHarmonicEnergy_Filt[2];

(* --- Harmonic Order 3H: f_3H = 3 * f_mesh --- *)
aMeshHarmonicFreq_Hz[3] := 3.0 * rFundamentalMeshFreq_Hz;
aMeshHarmonicEnergy_Raw[3] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *
                               (0.5774);
aMeshHarmonicEnergy_Filt[3] := (0.940 * aMeshHarmonicEnergy_Filt[3]) + (0.060 * aMeshHarmonicEnergy_Raw[3]);
rObs_GearMesh_Order3_Energy_gRMS := aMeshHarmonicEnergy_Filt[3];

(* --- Harmonic Order 4H: f_4H = 4 * f_mesh --- *)
aMeshHarmonicFreq_Hz[4] := 4.0 * rFundamentalMeshFreq_Hz;
aMeshHarmonicEnergy_Raw[4] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *
                               (0.5000);
aMeshHarmonicEnergy_Filt[4] := (0.940 * aMeshHarmonicEnergy_Filt[4]) + (0.060 * aMeshHarmonicEnergy_Raw[4]);
rObs_GearMesh_Order4_Energy_gRMS := aMeshHarmonicEnergy_Filt[4];

(* --- Harmonic Order 5H: f_5H = 5 * f_mesh --- *)
aMeshHarmonicFreq_Hz[5] := 5.0 * rFundamentalMeshFreq_Hz;
aMeshHarmonicEnergy_Raw[5] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *
                               (0.4472);
aMeshHarmonicEnergy_Filt[5] := (0.940 * aMeshHarmonicEnergy_Filt[5]) + (0.060 * aMeshHarmonicEnergy_Raw[5]);
rObs_GearMesh_Order5_Energy_gRMS := aMeshHarmonicEnergy_Filt[5];

(* --- Harmonic Order 6H: f_6H = 6 * f_mesh --- *)
aMeshHarmonicFreq_Hz[6] := 6.0 * rFundamentalMeshFreq_Hz;
aMeshHarmonicEnergy_Raw[6] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *
                               (0.4082);
aMeshHarmonicEnergy_Filt[6] := (0.940 * aMeshHarmonicEnergy_Filt[6]) + (0.060 * aMeshHarmonicEnergy_Raw[6]);
rObs_GearMesh_Order6_Energy_gRMS := aMeshHarmonicEnergy_Filt[6];

(* --- Harmonic Order 7H: f_7H = 7 * f_mesh --- *)
aMeshHarmonicFreq_Hz[7] := 7.0 * rFundamentalMeshFreq_Hz;
aMeshHarmonicEnergy_Raw[7] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *
                               (0.3780);
aMeshHarmonicEnergy_Filt[7] := (0.940 * aMeshHarmonicEnergy_Filt[7]) + (0.060 * aMeshHarmonicEnergy_Raw[7]);
rObs_GearMesh_Order7_Energy_gRMS := aMeshHarmonicEnergy_Filt[7];

(* --- Harmonic Order 8H: f_8H = 8 * f_mesh --- *)
aMeshHarmonicFreq_Hz[8] := 8.0 * rFundamentalMeshFreq_Hz;
aMeshHarmonicEnergy_Raw[8] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *
                               (0.3536);
aMeshHarmonicEnergy_Filt[8] := (0.940 * aMeshHarmonicEnergy_Filt[8]) + (0.060 * aMeshHarmonicEnergy_Raw[8]);
rObs_GearMesh_Order8_Energy_gRMS := aMeshHarmonicEnergy_Filt[8];

(* --- SECTION 2.8: PLANETARY DIFFERENTIAL KINEMATICS & DYNAMIC TORQUE BIAS RATIO --- *)
(* Kinematic Speed Split: N_in / i_total = (N_left + N_right) / 2 *)
rDiff_DeltaSpeed_RPM := (rVoted_Dyno1_LeftTorque_Nm - rVoted_Dyno2_RightTorque_Nm) * 0.015;
rDiff_CrownWheelSpeed_RPM := rVoted_InputShaftSpeed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
rDiff_LeftWheelSpeed_RPM := rDiff_CrownWheelSpeed_RPM + (0.5 * rDiff_DeltaSpeed_RPM);
rDiff_RightWheelSpeed_RPM := rDiff_CrownWheelSpeed_RPM - (0.5 * rDiff_DeltaSpeed_RPM);
IF (ABS(rDiff_RightWheelSpeed_RPM) > 1.0) THEN
    rObs_Differential_SpeedSplitRatio := rDiff_LeftWheelSpeed_RPM / rDiff_RightWheelSpeed_RPM;
ELSE
    rObs_Differential_SpeedSplitRatio := 1.0;
END_IF;

(* Dynamic Torque Bias Ratio (TBR) = MAX(T_L, T_R) / MIN(T_L, T_R) *)
IF (MIN(ABS(rVoted_Dyno1_LeftTorque_Nm), ABS(rVoted_Dyno2_RightTorque_Nm)) > 15.0) THEN
    rDiff_TorqueBiasRatio_Observed := MAX(ABS(rVoted_Dyno1_LeftTorque_Nm), ABS(rVoted_Dyno2_RightTorque_Nm)) /
                                     MIN(ABS(rVoted_Dyno1_LeftTorque_Nm), ABS(rVoted_Dyno2_RightTorque_Nm));
ELSE
    rDiff_TorqueBiasRatio_Observed := 1.0;
END_IF;
rObs_Differential_TorqueBiasRatio := rDiff_TorqueBiasRatio_Observed;

(* --- SECTION 2.9: ELECTRO-HYDRAULIC PROPORTIONAL SPOOL VALVE DYNAMICS --- *)
(* m * x_ddot + c * x_dot + k * x = F_solenoid(PWM) - F_flow_reaction *)
rSpool_HydraulicForce_N := (rCmd_MainPressureValve_PWM_pct * 0.01) * 85.0; (* Solenoid force [N] *)
rSpool_Velocity_mps := rSpool_Velocity_mps +
    (0.001 / rSpool_Mass_kg) * (rSpool_HydraulicForce_N -
                               (rSpool_SpringRate_Npm * rSpool_Displacement_m) -
                               (rSpool_Damping_Nspm * rSpool_Velocity_mps) -
                               (2.8 * rVoted_MainLinePress_bar * 100000.0 * 0.000015 * 0.707));
rSpool_Displacement_m := LIMIT(0.0, rSpool_Displacement_m + (0.001 * rSpool_Velocity_mps), 0.0065); (* 6.5 mm max stroke *)

(* --- SECTION 2.10: CLOSED-LOOP SUMP OIL TEMPERATURE PID CONDITIONING (+/- 0.5 C STABILITY) --- *)
rOilCond_PID_Error := rRecipe_TargetOilTemp_degC - rVoted_OilTemp_Sump_degC;
rOilCond_PID_Integral := LIMIT(-500.0, rOilCond_PID_Integral + (rOilCond_PID_Error * 0.001), 500.0);
rOilCond_PID_Derivative := (rOilCond_PID_Error - rOilCond_PID_PrevError) / 0.001;
rOilCond_PID_PrevError := rOilCond_PID_Error;
rOilCond_PID_Output := (rOilCond_PID_Kp * rOilCond_PID_Error) +
                       (rOilCond_PID_Ki * rOilCond_PID_Integral) +
                       (rOilCond_PID_Kd * rOilCond_PID_Derivative);
rOilCond_PID_Output := LIMIT(-100.0, rOilCond_PID_Output, 100.0);

(* Split-Range Actuation: Positive -> Electric Heater PWM, Negative -> Chiller Valve *)
IF (rOilCond_PID_Output > 0.0) THEN
    bCmd_OilHeater_Contactor := TRUE;
    rCmd_OilHeater_PWM_pct := rOilCond_PID_Output;
    rCmd_OilChiller_Valve_pct := 0.0;
ELSE
    bCmd_OilHeater_Contactor := FALSE;
    rCmd_OilHeater_PWM_pct := 0.0;
    rCmd_OilChiller_Valve_pct := ABS(rOilCond_PID_Output);
END_IF;

(* ======================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)
(* HORIZON N=8 DISCRETE-TIME FORWARD-BACKWARD MULTIPLE SHOOTING OVER REAL-TIME ITERATION   *)
(* ======================================================================================= *)

(* --- STEP 3.1: INITIALIZE HORIZON STAGE k=0 STATE VECTOR FROM KALMAN OBSERVER --- *)
aX_Traj[0, 1] := aX_StateEstimate[1];
aX_Traj[0, 2] := aX_StateEstimate[2];
aX_Traj[0, 3] := aX_StateEstimate[3];
aX_Traj[0, 4] := aX_StateEstimate[4];
aX_Traj[0, 5] := aX_StateEstimate[5];
aX_Traj[0, 6] := aX_StateEstimate[6];
aX_Traj[0, 7] := aX_StateEstimate[7];
aX_Traj[0, 8] := aX_StateEstimate[8];

(* --- STEP 3.2: DYNAMIC REFERENCE TRAJECTORY ASSEMBLY ACROSS HORIZON k=0..8 --- *)
(* Reference Vector Stage k = 0 *)
aX_Ref_Traj[0, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[0, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[0, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[0, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[0, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[0, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[0, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[0, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* Reference Vector Stage k = 1 *)
aX_Ref_Traj[1, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[1, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[1, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[1, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[1, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[1, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[1, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[1, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* Reference Vector Stage k = 2 *)
aX_Ref_Traj[2, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[2, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[2, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[2, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[2, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[2, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[2, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[2, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* Reference Vector Stage k = 3 *)
aX_Ref_Traj[3, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[3, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[3, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[3, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[3, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[3, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[3, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[3, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* Reference Vector Stage k = 4 *)
aX_Ref_Traj[4, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[4, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[4, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[4, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[4, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[4, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[4, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[4, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* Reference Vector Stage k = 5 *)
aX_Ref_Traj[5, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[5, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[5, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[5, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[5, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[5, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[5, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[5, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* Reference Vector Stage k = 6 *)
aX_Ref_Traj[6, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[6, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[6, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[6, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[6, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[6, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[6, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[6, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* Reference Vector Stage k = 7 *)
aX_Ref_Traj[7, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[7, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[7, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[7, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[7, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[7, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[7, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[7, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* Reference Vector Stage k = 8 *)
aX_Ref_Traj[8, 1] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[8, 2] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[8, 3] := rCmd_InputDyno_Speed_RPM;
aX_Ref_Traj[8, 4] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio + 0.0001);
aX_Ref_Traj[8, 5] := rCmd_InputDyno_Speed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);
aX_Ref_Traj[8, 6] := 0.0; (* Zero angular twist deflection [rad] *)
aX_Ref_Traj[8, 7] := 0.0; (* Zero shift force baseline [kN] *)
aX_Ref_Traj[8, 8] := rCmd_MainLinePressure_bar; (* Line pressure setpoint [bar] *)

(* ======================================================================================= *)
(* MPC REAL-TIME ITERATION (RTI): UNROLLED MULTIPLE SHOOTING OVER PREDICTION HORIZON N=8   *)
(* ======================================================================================= *)

(* --- STEP 3.3.A: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)
(* Stage k = 0 -> State Vector x[1] *)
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

(* Stage k = 1 -> State Vector x[2] *)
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

(* Stage k = 2 -> State Vector x[3] *)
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

(* Stage k = 3 -> State Vector x[4] *)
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

(* Stage k = 4 -> State Vector x[5] *)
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

(* Stage k = 5 -> State Vector x[6] *)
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

(* Stage k = 6 -> State Vector x[7] *)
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

(* Stage k = 7 -> State Vector x[8] *)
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

(* --- STEP 3.3.B: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)
aLambda_Traj[8, 1] := (mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Ref_Traj[8, 1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Ref_Traj[8, 2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Ref_Traj[8, 3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Ref_Traj[8, 4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Ref_Traj[8, 5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Ref_Traj[8, 6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Ref_Traj[8, 7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Ref_Traj[8, 8]));
aLambda_Traj[8, 2] := (mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Ref_Traj[8, 1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Ref_Traj[8, 2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Ref_Traj[8, 3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Ref_Traj[8, 4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Ref_Traj[8, 5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Ref_Traj[8, 6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Ref_Traj[8, 7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Ref_Traj[8, 8]));
aLambda_Traj[8, 3] := (mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Ref_Traj[8, 1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Ref_Traj[8, 2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Ref_Traj[8, 3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Ref_Traj[8, 4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Ref_Traj[8, 5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Ref_Traj[8, 6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Ref_Traj[8, 7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Ref_Traj[8, 8]));
aLambda_Traj[8, 4] := (mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Ref_Traj[8, 1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Ref_Traj[8, 2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Ref_Traj[8, 3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Ref_Traj[8, 4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Ref_Traj[8, 5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Ref_Traj[8, 6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Ref_Traj[8, 7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Ref_Traj[8, 8]));
aLambda_Traj[8, 5] := (mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Ref_Traj[8, 1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Ref_Traj[8, 2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Ref_Traj[8, 3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Ref_Traj[8, 4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Ref_Traj[8, 5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Ref_Traj[8, 6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Ref_Traj[8, 7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Ref_Traj[8, 8]));
aLambda_Traj[8, 6] := (mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Ref_Traj[8, 1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Ref_Traj[8, 2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Ref_Traj[8, 3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Ref_Traj[8, 4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Ref_Traj[8, 5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Ref_Traj[8, 6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Ref_Traj[8, 7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Ref_Traj[8, 8]));
aLambda_Traj[8, 7] := (mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Ref_Traj[8, 1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Ref_Traj[8, 2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Ref_Traj[8, 3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Ref_Traj[8, 4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Ref_Traj[8, 5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Ref_Traj[8, 6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Ref_Traj[8, 7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Ref_Traj[8, 8]));
aLambda_Traj[8, 8] := (mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Ref_Traj[8, 1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Ref_Traj[8, 2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Ref_Traj[8, 3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Ref_Traj[8, 4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Ref_Traj[8, 5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Ref_Traj[8, 6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Ref_Traj[8, 7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Ref_Traj[8, 8]));

(* --- STEP 3.3.C: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)
(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
(* Adjoint Recursion Stage k = 7: Backward Multiplier lambda[7] *)
aLambda_Traj[7, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[7, 1] - aX_Ref_Traj[7, 1])) + (mQ_StateWeight[1, 2] * (aX_Traj[7, 2] - aX_Ref_Traj[7, 2])) + (mQ_StateWeight[1, 3] * (aX_Traj[7, 3] - aX_Ref_Traj[7, 3])) + (mQ_StateWeight[1, 4] * (aX_Traj[7, 4] - aX_Ref_Traj[7, 4])) + (mQ_StateWeight[1, 5] * (aX_Traj[7, 5] - aX_Ref_Traj[7, 5])) + (mQ_StateWeight[1, 6] * (aX_Traj[7, 6] - aX_Ref_Traj[7, 6])) + (mQ_StateWeight[1, 7] * (aX_Traj[7, 7] - aX_Ref_Traj[7, 7])) + (mQ_StateWeight[1, 8] * (aX_Traj[7, 8] - aX_Ref_Traj[7, 8])) +
                          (mA_Matrix[1, 1] * aLambda_Traj[8, 1]) + (mA_Matrix[2, 1] * aLambda_Traj[8, 2]) + (mA_Matrix[3, 1] * aLambda_Traj[8, 3]) + (mA_Matrix[4, 1] * aLambda_Traj[8, 4]) + (mA_Matrix[5, 1] * aLambda_Traj[8, 5]) + (mA_Matrix[6, 1] * aLambda_Traj[8, 6]) + (mA_Matrix[7, 1] * aLambda_Traj[8, 7]) + (mA_Matrix[8, 1] * aLambda_Traj[8, 8]);
aLambda_Traj[7, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[7, 1] - aX_Ref_Traj[7, 1])) + (mQ_StateWeight[2, 2] * (aX_Traj[7, 2] - aX_Ref_Traj[7, 2])) + (mQ_StateWeight[2, 3] * (aX_Traj[7, 3] - aX_Ref_Traj[7, 3])) + (mQ_StateWeight[2, 4] * (aX_Traj[7, 4] - aX_Ref_Traj[7, 4])) + (mQ_StateWeight[2, 5] * (aX_Traj[7, 5] - aX_Ref_Traj[7, 5])) + (mQ_StateWeight[2, 6] * (aX_Traj[7, 6] - aX_Ref_Traj[7, 6])) + (mQ_StateWeight[2, 7] * (aX_Traj[7, 7] - aX_Ref_Traj[7, 7])) + (mQ_StateWeight[2, 8] * (aX_Traj[7, 8] - aX_Ref_Traj[7, 8])) +
                          (mA_Matrix[1, 2] * aLambda_Traj[8, 1]) + (mA_Matrix[2, 2] * aLambda_Traj[8, 2]) + (mA_Matrix[3, 2] * aLambda_Traj[8, 3]) + (mA_Matrix[4, 2] * aLambda_Traj[8, 4]) + (mA_Matrix[5, 2] * aLambda_Traj[8, 5]) + (mA_Matrix[6, 2] * aLambda_Traj[8, 6]) + (mA_Matrix[7, 2] * aLambda_Traj[8, 7]) + (mA_Matrix[8, 2] * aLambda_Traj[8, 8]);
aLambda_Traj[7, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[7, 1] - aX_Ref_Traj[7, 1])) + (mQ_StateWeight[3, 2] * (aX_Traj[7, 2] - aX_Ref_Traj[7, 2])) + (mQ_StateWeight[3, 3] * (aX_Traj[7, 3] - aX_Ref_Traj[7, 3])) + (mQ_StateWeight[3, 4] * (aX_Traj[7, 4] - aX_Ref_Traj[7, 4])) + (mQ_StateWeight[3, 5] * (aX_Traj[7, 5] - aX_Ref_Traj[7, 5])) + (mQ_StateWeight[3, 6] * (aX_Traj[7, 6] - aX_Ref_Traj[7, 6])) + (mQ_StateWeight[3, 7] * (aX_Traj[7, 7] - aX_Ref_Traj[7, 7])) + (mQ_StateWeight[3, 8] * (aX_Traj[7, 8] - aX_Ref_Traj[7, 8])) +
                          (mA_Matrix[1, 3] * aLambda_Traj[8, 1]) + (mA_Matrix[2, 3] * aLambda_Traj[8, 2]) + (mA_Matrix[3, 3] * aLambda_Traj[8, 3]) + (mA_Matrix[4, 3] * aLambda_Traj[8, 4]) + (mA_Matrix[5, 3] * aLambda_Traj[8, 5]) + (mA_Matrix[6, 3] * aLambda_Traj[8, 6]) + (mA_Matrix[7, 3] * aLambda_Traj[8, 7]) + (mA_Matrix[8, 3] * aLambda_Traj[8, 8]);
aLambda_Traj[7, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[7, 1] - aX_Ref_Traj[7, 1])) + (mQ_StateWeight[4, 2] * (aX_Traj[7, 2] - aX_Ref_Traj[7, 2])) + (mQ_StateWeight[4, 3] * (aX_Traj[7, 3] - aX_Ref_Traj[7, 3])) + (mQ_StateWeight[4, 4] * (aX_Traj[7, 4] - aX_Ref_Traj[7, 4])) + (mQ_StateWeight[4, 5] * (aX_Traj[7, 5] - aX_Ref_Traj[7, 5])) + (mQ_StateWeight[4, 6] * (aX_Traj[7, 6] - aX_Ref_Traj[7, 6])) + (mQ_StateWeight[4, 7] * (aX_Traj[7, 7] - aX_Ref_Traj[7, 7])) + (mQ_StateWeight[4, 8] * (aX_Traj[7, 8] - aX_Ref_Traj[7, 8])) +
                          (mA_Matrix[1, 4] * aLambda_Traj[8, 1]) + (mA_Matrix[2, 4] * aLambda_Traj[8, 2]) + (mA_Matrix[3, 4] * aLambda_Traj[8, 3]) + (mA_Matrix[4, 4] * aLambda_Traj[8, 4]) + (mA_Matrix[5, 4] * aLambda_Traj[8, 5]) + (mA_Matrix[6, 4] * aLambda_Traj[8, 6]) + (mA_Matrix[7, 4] * aLambda_Traj[8, 7]) + (mA_Matrix[8, 4] * aLambda_Traj[8, 8]);
aLambda_Traj[7, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[7, 1] - aX_Ref_Traj[7, 1])) + (mQ_StateWeight[5, 2] * (aX_Traj[7, 2] - aX_Ref_Traj[7, 2])) + (mQ_StateWeight[5, 3] * (aX_Traj[7, 3] - aX_Ref_Traj[7, 3])) + (mQ_StateWeight[5, 4] * (aX_Traj[7, 4] - aX_Ref_Traj[7, 4])) + (mQ_StateWeight[5, 5] * (aX_Traj[7, 5] - aX_Ref_Traj[7, 5])) + (mQ_StateWeight[5, 6] * (aX_Traj[7, 6] - aX_Ref_Traj[7, 6])) + (mQ_StateWeight[5, 7] * (aX_Traj[7, 7] - aX_Ref_Traj[7, 7])) + (mQ_StateWeight[5, 8] * (aX_Traj[7, 8] - aX_Ref_Traj[7, 8])) +
                          (mA_Matrix[1, 5] * aLambda_Traj[8, 1]) + (mA_Matrix[2, 5] * aLambda_Traj[8, 2]) + (mA_Matrix[3, 5] * aLambda_Traj[8, 3]) + (mA_Matrix[4, 5] * aLambda_Traj[8, 4]) + (mA_Matrix[5, 5] * aLambda_Traj[8, 5]) + (mA_Matrix[6, 5] * aLambda_Traj[8, 6]) + (mA_Matrix[7, 5] * aLambda_Traj[8, 7]) + (mA_Matrix[8, 5] * aLambda_Traj[8, 8]);
aLambda_Traj[7, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[7, 1] - aX_Ref_Traj[7, 1])) + (mQ_StateWeight[6, 2] * (aX_Traj[7, 2] - aX_Ref_Traj[7, 2])) + (mQ_StateWeight[6, 3] * (aX_Traj[7, 3] - aX_Ref_Traj[7, 3])) + (mQ_StateWeight[6, 4] * (aX_Traj[7, 4] - aX_Ref_Traj[7, 4])) + (mQ_StateWeight[6, 5] * (aX_Traj[7, 5] - aX_Ref_Traj[7, 5])) + (mQ_StateWeight[6, 6] * (aX_Traj[7, 6] - aX_Ref_Traj[7, 6])) + (mQ_StateWeight[6, 7] * (aX_Traj[7, 7] - aX_Ref_Traj[7, 7])) + (mQ_StateWeight[6, 8] * (aX_Traj[7, 8] - aX_Ref_Traj[7, 8])) +
                          (mA_Matrix[1, 6] * aLambda_Traj[8, 1]) + (mA_Matrix[2, 6] * aLambda_Traj[8, 2]) + (mA_Matrix[3, 6] * aLambda_Traj[8, 3]) + (mA_Matrix[4, 6] * aLambda_Traj[8, 4]) + (mA_Matrix[5, 6] * aLambda_Traj[8, 5]) + (mA_Matrix[6, 6] * aLambda_Traj[8, 6]) + (mA_Matrix[7, 6] * aLambda_Traj[8, 7]) + (mA_Matrix[8, 6] * aLambda_Traj[8, 8]);
aLambda_Traj[7, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[7, 1] - aX_Ref_Traj[7, 1])) + (mQ_StateWeight[7, 2] * (aX_Traj[7, 2] - aX_Ref_Traj[7, 2])) + (mQ_StateWeight[7, 3] * (aX_Traj[7, 3] - aX_Ref_Traj[7, 3])) + (mQ_StateWeight[7, 4] * (aX_Traj[7, 4] - aX_Ref_Traj[7, 4])) + (mQ_StateWeight[7, 5] * (aX_Traj[7, 5] - aX_Ref_Traj[7, 5])) + (mQ_StateWeight[7, 6] * (aX_Traj[7, 6] - aX_Ref_Traj[7, 6])) + (mQ_StateWeight[7, 7] * (aX_Traj[7, 7] - aX_Ref_Traj[7, 7])) + (mQ_StateWeight[7, 8] * (aX_Traj[7, 8] - aX_Ref_Traj[7, 8])) +
                          (mA_Matrix[1, 7] * aLambda_Traj[8, 1]) + (mA_Matrix[2, 7] * aLambda_Traj[8, 2]) + (mA_Matrix[3, 7] * aLambda_Traj[8, 3]) + (mA_Matrix[4, 7] * aLambda_Traj[8, 4]) + (mA_Matrix[5, 7] * aLambda_Traj[8, 5]) + (mA_Matrix[6, 7] * aLambda_Traj[8, 6]) + (mA_Matrix[7, 7] * aLambda_Traj[8, 7]) + (mA_Matrix[8, 7] * aLambda_Traj[8, 8]);
aLambda_Traj[7, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[7, 1] - aX_Ref_Traj[7, 1])) + (mQ_StateWeight[8, 2] * (aX_Traj[7, 2] - aX_Ref_Traj[7, 2])) + (mQ_StateWeight[8, 3] * (aX_Traj[7, 3] - aX_Ref_Traj[7, 3])) + (mQ_StateWeight[8, 4] * (aX_Traj[7, 4] - aX_Ref_Traj[7, 4])) + (mQ_StateWeight[8, 5] * (aX_Traj[7, 5] - aX_Ref_Traj[7, 5])) + (mQ_StateWeight[8, 6] * (aX_Traj[7, 6] - aX_Ref_Traj[7, 6])) + (mQ_StateWeight[8, 7] * (aX_Traj[7, 7] - aX_Ref_Traj[7, 7])) + (mQ_StateWeight[8, 8] * (aX_Traj[7, 8] - aX_Ref_Traj[7, 8])) +
                          (mA_Matrix[1, 8] * aLambda_Traj[8, 1]) + (mA_Matrix[2, 8] * aLambda_Traj[8, 2]) + (mA_Matrix[3, 8] * aLambda_Traj[8, 3]) + (mA_Matrix[4, 8] * aLambda_Traj[8, 4]) + (mA_Matrix[5, 8] * aLambda_Traj[8, 5]) + (mA_Matrix[6, 8] * aLambda_Traj[8, 6]) + (mA_Matrix[7, 8] * aLambda_Traj[8, 7]) + (mA_Matrix[8, 8] * aLambda_Traj[8, 8]);

(* Adjoint Recursion Stage k = 6: Backward Multiplier lambda[6] *)
aLambda_Traj[6, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[6, 1] - aX_Ref_Traj[6, 1])) + (mQ_StateWeight[1, 2] * (aX_Traj[6, 2] - aX_Ref_Traj[6, 2])) + (mQ_StateWeight[1, 3] * (aX_Traj[6, 3] - aX_Ref_Traj[6, 3])) + (mQ_StateWeight[1, 4] * (aX_Traj[6, 4] - aX_Ref_Traj[6, 4])) + (mQ_StateWeight[1, 5] * (aX_Traj[6, 5] - aX_Ref_Traj[6, 5])) + (mQ_StateWeight[1, 6] * (aX_Traj[6, 6] - aX_Ref_Traj[6, 6])) + (mQ_StateWeight[1, 7] * (aX_Traj[6, 7] - aX_Ref_Traj[6, 7])) + (mQ_StateWeight[1, 8] * (aX_Traj[6, 8] - aX_Ref_Traj[6, 8])) +
                          (mA_Matrix[1, 1] * aLambda_Traj[7, 1]) + (mA_Matrix[2, 1] * aLambda_Traj[7, 2]) + (mA_Matrix[3, 1] * aLambda_Traj[7, 3]) + (mA_Matrix[4, 1] * aLambda_Traj[7, 4]) + (mA_Matrix[5, 1] * aLambda_Traj[7, 5]) + (mA_Matrix[6, 1] * aLambda_Traj[7, 6]) + (mA_Matrix[7, 1] * aLambda_Traj[7, 7]) + (mA_Matrix[8, 1] * aLambda_Traj[7, 8]);
aLambda_Traj[6, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[6, 1] - aX_Ref_Traj[6, 1])) + (mQ_StateWeight[2, 2] * (aX_Traj[6, 2] - aX_Ref_Traj[6, 2])) + (mQ_StateWeight[2, 3] * (aX_Traj[6, 3] - aX_Ref_Traj[6, 3])) + (mQ_StateWeight[2, 4] * (aX_Traj[6, 4] - aX_Ref_Traj[6, 4])) + (mQ_StateWeight[2, 5] * (aX_Traj[6, 5] - aX_Ref_Traj[6, 5])) + (mQ_StateWeight[2, 6] * (aX_Traj[6, 6] - aX_Ref_Traj[6, 6])) + (mQ_StateWeight[2, 7] * (aX_Traj[6, 7] - aX_Ref_Traj[6, 7])) + (mQ_StateWeight[2, 8] * (aX_Traj[6, 8] - aX_Ref_Traj[6, 8])) +
                          (mA_Matrix[1, 2] * aLambda_Traj[7, 1]) + (mA_Matrix[2, 2] * aLambda_Traj[7, 2]) + (mA_Matrix[3, 2] * aLambda_Traj[7, 3]) + (mA_Matrix[4, 2] * aLambda_Traj[7, 4]) + (mA_Matrix[5, 2] * aLambda_Traj[7, 5]) + (mA_Matrix[6, 2] * aLambda_Traj[7, 6]) + (mA_Matrix[7, 2] * aLambda_Traj[7, 7]) + (mA_Matrix[8, 2] * aLambda_Traj[7, 8]);
aLambda_Traj[6, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[6, 1] - aX_Ref_Traj[6, 1])) + (mQ_StateWeight[3, 2] * (aX_Traj[6, 2] - aX_Ref_Traj[6, 2])) + (mQ_StateWeight[3, 3] * (aX_Traj[6, 3] - aX_Ref_Traj[6, 3])) + (mQ_StateWeight[3, 4] * (aX_Traj[6, 4] - aX_Ref_Traj[6, 4])) + (mQ_StateWeight[3, 5] * (aX_Traj[6, 5] - aX_Ref_Traj[6, 5])) + (mQ_StateWeight[3, 6] * (aX_Traj[6, 6] - aX_Ref_Traj[6, 6])) + (mQ_StateWeight[3, 7] * (aX_Traj[6, 7] - aX_Ref_Traj[6, 7])) + (mQ_StateWeight[3, 8] * (aX_Traj[6, 8] - aX_Ref_Traj[6, 8])) +
                          (mA_Matrix[1, 3] * aLambda_Traj[7, 1]) + (mA_Matrix[2, 3] * aLambda_Traj[7, 2]) + (mA_Matrix[3, 3] * aLambda_Traj[7, 3]) + (mA_Matrix[4, 3] * aLambda_Traj[7, 4]) + (mA_Matrix[5, 3] * aLambda_Traj[7, 5]) + (mA_Matrix[6, 3] * aLambda_Traj[7, 6]) + (mA_Matrix[7, 3] * aLambda_Traj[7, 7]) + (mA_Matrix[8, 3] * aLambda_Traj[7, 8]);
aLambda_Traj[6, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[6, 1] - aX_Ref_Traj[6, 1])) + (mQ_StateWeight[4, 2] * (aX_Traj[6, 2] - aX_Ref_Traj[6, 2])) + (mQ_StateWeight[4, 3] * (aX_Traj[6, 3] - aX_Ref_Traj[6, 3])) + (mQ_StateWeight[4, 4] * (aX_Traj[6, 4] - aX_Ref_Traj[6, 4])) + (mQ_StateWeight[4, 5] * (aX_Traj[6, 5] - aX_Ref_Traj[6, 5])) + (mQ_StateWeight[4, 6] * (aX_Traj[6, 6] - aX_Ref_Traj[6, 6])) + (mQ_StateWeight[4, 7] * (aX_Traj[6, 7] - aX_Ref_Traj[6, 7])) + (mQ_StateWeight[4, 8] * (aX_Traj[6, 8] - aX_Ref_Traj[6, 8])) +
                          (mA_Matrix[1, 4] * aLambda_Traj[7, 1]) + (mA_Matrix[2, 4] * aLambda_Traj[7, 2]) + (mA_Matrix[3, 4] * aLambda_Traj[7, 3]) + (mA_Matrix[4, 4] * aLambda_Traj[7, 4]) + (mA_Matrix[5, 4] * aLambda_Traj[7, 5]) + (mA_Matrix[6, 4] * aLambda_Traj[7, 6]) + (mA_Matrix[7, 4] * aLambda_Traj[7, 7]) + (mA_Matrix[8, 4] * aLambda_Traj[7, 8]);
aLambda_Traj[6, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[6, 1] - aX_Ref_Traj[6, 1])) + (mQ_StateWeight[5, 2] * (aX_Traj[6, 2] - aX_Ref_Traj[6, 2])) + (mQ_StateWeight[5, 3] * (aX_Traj[6, 3] - aX_Ref_Traj[6, 3])) + (mQ_StateWeight[5, 4] * (aX_Traj[6, 4] - aX_Ref_Traj[6, 4])) + (mQ_StateWeight[5, 5] * (aX_Traj[6, 5] - aX_Ref_Traj[6, 5])) + (mQ_StateWeight[5, 6] * (aX_Traj[6, 6] - aX_Ref_Traj[6, 6])) + (mQ_StateWeight[5, 7] * (aX_Traj[6, 7] - aX_Ref_Traj[6, 7])) + (mQ_StateWeight[5, 8] * (aX_Traj[6, 8] - aX_Ref_Traj[6, 8])) +
                          (mA_Matrix[1, 5] * aLambda_Traj[7, 1]) + (mA_Matrix[2, 5] * aLambda_Traj[7, 2]) + (mA_Matrix[3, 5] * aLambda_Traj[7, 3]) + (mA_Matrix[4, 5] * aLambda_Traj[7, 4]) + (mA_Matrix[5, 5] * aLambda_Traj[7, 5]) + (mA_Matrix[6, 5] * aLambda_Traj[7, 6]) + (mA_Matrix[7, 5] * aLambda_Traj[7, 7]) + (mA_Matrix[8, 5] * aLambda_Traj[7, 8]);
aLambda_Traj[6, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[6, 1] - aX_Ref_Traj[6, 1])) + (mQ_StateWeight[6, 2] * (aX_Traj[6, 2] - aX_Ref_Traj[6, 2])) + (mQ_StateWeight[6, 3] * (aX_Traj[6, 3] - aX_Ref_Traj[6, 3])) + (mQ_StateWeight[6, 4] * (aX_Traj[6, 4] - aX_Ref_Traj[6, 4])) + (mQ_StateWeight[6, 5] * (aX_Traj[6, 5] - aX_Ref_Traj[6, 5])) + (mQ_StateWeight[6, 6] * (aX_Traj[6, 6] - aX_Ref_Traj[6, 6])) + (mQ_StateWeight[6, 7] * (aX_Traj[6, 7] - aX_Ref_Traj[6, 7])) + (mQ_StateWeight[6, 8] * (aX_Traj[6, 8] - aX_Ref_Traj[6, 8])) +
                          (mA_Matrix[1, 6] * aLambda_Traj[7, 1]) + (mA_Matrix[2, 6] * aLambda_Traj[7, 2]) + (mA_Matrix[3, 6] * aLambda_Traj[7, 3]) + (mA_Matrix[4, 6] * aLambda_Traj[7, 4]) + (mA_Matrix[5, 6] * aLambda_Traj[7, 5]) + (mA_Matrix[6, 6] * aLambda_Traj[7, 6]) + (mA_Matrix[7, 6] * aLambda_Traj[7, 7]) + (mA_Matrix[8, 6] * aLambda_Traj[7, 8]);
aLambda_Traj[6, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[6, 1] - aX_Ref_Traj[6, 1])) + (mQ_StateWeight[7, 2] * (aX_Traj[6, 2] - aX_Ref_Traj[6, 2])) + (mQ_StateWeight[7, 3] * (aX_Traj[6, 3] - aX_Ref_Traj[6, 3])) + (mQ_StateWeight[7, 4] * (aX_Traj[6, 4] - aX_Ref_Traj[6, 4])) + (mQ_StateWeight[7, 5] * (aX_Traj[6, 5] - aX_Ref_Traj[6, 5])) + (mQ_StateWeight[7, 6] * (aX_Traj[6, 6] - aX_Ref_Traj[6, 6])) + (mQ_StateWeight[7, 7] * (aX_Traj[6, 7] - aX_Ref_Traj[6, 7])) + (mQ_StateWeight[7, 8] * (aX_Traj[6, 8] - aX_Ref_Traj[6, 8])) +
                          (mA_Matrix[1, 7] * aLambda_Traj[7, 1]) + (mA_Matrix[2, 7] * aLambda_Traj[7, 2]) + (mA_Matrix[3, 7] * aLambda_Traj[7, 3]) + (mA_Matrix[4, 7] * aLambda_Traj[7, 4]) + (mA_Matrix[5, 7] * aLambda_Traj[7, 5]) + (mA_Matrix[6, 7] * aLambda_Traj[7, 6]) + (mA_Matrix[7, 7] * aLambda_Traj[7, 7]) + (mA_Matrix[8, 7] * aLambda_Traj[7, 8]);
aLambda_Traj[6, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[6, 1] - aX_Ref_Traj[6, 1])) + (mQ_StateWeight[8, 2] * (aX_Traj[6, 2] - aX_Ref_Traj[6, 2])) + (mQ_StateWeight[8, 3] * (aX_Traj[6, 3] - aX_Ref_Traj[6, 3])) + (mQ_StateWeight[8, 4] * (aX_Traj[6, 4] - aX_Ref_Traj[6, 4])) + (mQ_StateWeight[8, 5] * (aX_Traj[6, 5] - aX_Ref_Traj[6, 5])) + (mQ_StateWeight[8, 6] * (aX_Traj[6, 6] - aX_Ref_Traj[6, 6])) + (mQ_StateWeight[8, 7] * (aX_Traj[6, 7] - aX_Ref_Traj[6, 7])) + (mQ_StateWeight[8, 8] * (aX_Traj[6, 8] - aX_Ref_Traj[6, 8])) +
                          (mA_Matrix[1, 8] * aLambda_Traj[7, 1]) + (mA_Matrix[2, 8] * aLambda_Traj[7, 2]) + (mA_Matrix[3, 8] * aLambda_Traj[7, 3]) + (mA_Matrix[4, 8] * aLambda_Traj[7, 4]) + (mA_Matrix[5, 8] * aLambda_Traj[7, 5]) + (mA_Matrix[6, 8] * aLambda_Traj[7, 6]) + (mA_Matrix[7, 8] * aLambda_Traj[7, 7]) + (mA_Matrix[8, 8] * aLambda_Traj[7, 8]);

(* Adjoint Recursion Stage k = 5: Backward Multiplier lambda[5] *)
aLambda_Traj[5, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[5, 1] - aX_Ref_Traj[5, 1])) + (mQ_StateWeight[1, 2] * (aX_Traj[5, 2] - aX_Ref_Traj[5, 2])) + (mQ_StateWeight[1, 3] * (aX_Traj[5, 3] - aX_Ref_Traj[5, 3])) + (mQ_StateWeight[1, 4] * (aX_Traj[5, 4] - aX_Ref_Traj[5, 4])) + (mQ_StateWeight[1, 5] * (aX_Traj[5, 5] - aX_Ref_Traj[5, 5])) + (mQ_StateWeight[1, 6] * (aX_Traj[5, 6] - aX_Ref_Traj[5, 6])) + (mQ_StateWeight[1, 7] * (aX_Traj[5, 7] - aX_Ref_Traj[5, 7])) + (mQ_StateWeight[1, 8] * (aX_Traj[5, 8] - aX_Ref_Traj[5, 8])) +
                          (mA_Matrix[1, 1] * aLambda_Traj[6, 1]) + (mA_Matrix[2, 1] * aLambda_Traj[6, 2]) + (mA_Matrix[3, 1] * aLambda_Traj[6, 3]) + (mA_Matrix[4, 1] * aLambda_Traj[6, 4]) + (mA_Matrix[5, 1] * aLambda_Traj[6, 5]) + (mA_Matrix[6, 1] * aLambda_Traj[6, 6]) + (mA_Matrix[7, 1] * aLambda_Traj[6, 7]) + (mA_Matrix[8, 1] * aLambda_Traj[6, 8]);
aLambda_Traj[5, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[5, 1] - aX_Ref_Traj[5, 1])) + (mQ_StateWeight[2, 2] * (aX_Traj[5, 2] - aX_Ref_Traj[5, 2])) + (mQ_StateWeight[2, 3] * (aX_Traj[5, 3] - aX_Ref_Traj[5, 3])) + (mQ_StateWeight[2, 4] * (aX_Traj[5, 4] - aX_Ref_Traj[5, 4])) + (mQ_StateWeight[2, 5] * (aX_Traj[5, 5] - aX_Ref_Traj[5, 5])) + (mQ_StateWeight[2, 6] * (aX_Traj[5, 6] - aX_Ref_Traj[5, 6])) + (mQ_StateWeight[2, 7] * (aX_Traj[5, 7] - aX_Ref_Traj[5, 7])) + (mQ_StateWeight[2, 8] * (aX_Traj[5, 8] - aX_Ref_Traj[5, 8])) +
                          (mA_Matrix[1, 2] * aLambda_Traj[6, 1]) + (mA_Matrix[2, 2] * aLambda_Traj[6, 2]) + (mA_Matrix[3, 2] * aLambda_Traj[6, 3]) + (mA_Matrix[4, 2] * aLambda_Traj[6, 4]) + (mA_Matrix[5, 2] * aLambda_Traj[6, 5]) + (mA_Matrix[6, 2] * aLambda_Traj[6, 6]) + (mA_Matrix[7, 2] * aLambda_Traj[6, 7]) + (mA_Matrix[8, 2] * aLambda_Traj[6, 8]);
aLambda_Traj[5, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[5, 1] - aX_Ref_Traj[5, 1])) + (mQ_StateWeight[3, 2] * (aX_Traj[5, 2] - aX_Ref_Traj[5, 2])) + (mQ_StateWeight[3, 3] * (aX_Traj[5, 3] - aX_Ref_Traj[5, 3])) + (mQ_StateWeight[3, 4] * (aX_Traj[5, 4] - aX_Ref_Traj[5, 4])) + (mQ_StateWeight[3, 5] * (aX_Traj[5, 5] - aX_Ref_Traj[5, 5])) + (mQ_StateWeight[3, 6] * (aX_Traj[5, 6] - aX_Ref_Traj[5, 6])) + (mQ_StateWeight[3, 7] * (aX_Traj[5, 7] - aX_Ref_Traj[5, 7])) + (mQ_StateWeight[3, 8] * (aX_Traj[5, 8] - aX_Ref_Traj[5, 8])) +
                          (mA_Matrix[1, 3] * aLambda_Traj[6, 1]) + (mA_Matrix[2, 3] * aLambda_Traj[6, 2]) + (mA_Matrix[3, 3] * aLambda_Traj[6, 3]) + (mA_Matrix[4, 3] * aLambda_Traj[6, 4]) + (mA_Matrix[5, 3] * aLambda_Traj[6, 5]) + (mA_Matrix[6, 3] * aLambda_Traj[6, 6]) + (mA_Matrix[7, 3] * aLambda_Traj[6, 7]) + (mA_Matrix[8, 3] * aLambda_Traj[6, 8]);
aLambda_Traj[5, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[5, 1] - aX_Ref_Traj[5, 1])) + (mQ_StateWeight[4, 2] * (aX_Traj[5, 2] - aX_Ref_Traj[5, 2])) + (mQ_StateWeight[4, 3] * (aX_Traj[5, 3] - aX_Ref_Traj[5, 3])) + (mQ_StateWeight[4, 4] * (aX_Traj[5, 4] - aX_Ref_Traj[5, 4])) + (mQ_StateWeight[4, 5] * (aX_Traj[5, 5] - aX_Ref_Traj[5, 5])) + (mQ_StateWeight[4, 6] * (aX_Traj[5, 6] - aX_Ref_Traj[5, 6])) + (mQ_StateWeight[4, 7] * (aX_Traj[5, 7] - aX_Ref_Traj[5, 7])) + (mQ_StateWeight[4, 8] * (aX_Traj[5, 8] - aX_Ref_Traj[5, 8])) +
                          (mA_Matrix[1, 4] * aLambda_Traj[6, 1]) + (mA_Matrix[2, 4] * aLambda_Traj[6, 2]) + (mA_Matrix[3, 4] * aLambda_Traj[6, 3]) + (mA_Matrix[4, 4] * aLambda_Traj[6, 4]) + (mA_Matrix[5, 4] * aLambda_Traj[6, 5]) + (mA_Matrix[6, 4] * aLambda_Traj[6, 6]) + (mA_Matrix[7, 4] * aLambda_Traj[6, 7]) + (mA_Matrix[8, 4] * aLambda_Traj[6, 8]);
aLambda_Traj[5, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[5, 1] - aX_Ref_Traj[5, 1])) + (mQ_StateWeight[5, 2] * (aX_Traj[5, 2] - aX_Ref_Traj[5, 2])) + (mQ_StateWeight[5, 3] * (aX_Traj[5, 3] - aX_Ref_Traj[5, 3])) + (mQ_StateWeight[5, 4] * (aX_Traj[5, 4] - aX_Ref_Traj[5, 4])) + (mQ_StateWeight[5, 5] * (aX_Traj[5, 5] - aX_Ref_Traj[5, 5])) + (mQ_StateWeight[5, 6] * (aX_Traj[5, 6] - aX_Ref_Traj[5, 6])) + (mQ_StateWeight[5, 7] * (aX_Traj[5, 7] - aX_Ref_Traj[5, 7])) + (mQ_StateWeight[5, 8] * (aX_Traj[5, 8] - aX_Ref_Traj[5, 8])) +
                          (mA_Matrix[1, 5] * aLambda_Traj[6, 1]) + (mA_Matrix[2, 5] * aLambda_Traj[6, 2]) + (mA_Matrix[3, 5] * aLambda_Traj[6, 3]) + (mA_Matrix[4, 5] * aLambda_Traj[6, 4]) + (mA_Matrix[5, 5] * aLambda_Traj[6, 5]) + (mA_Matrix[6, 5] * aLambda_Traj[6, 6]) + (mA_Matrix[7, 5] * aLambda_Traj[6, 7]) + (mA_Matrix[8, 5] * aLambda_Traj[6, 8]);
aLambda_Traj[5, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[5, 1] - aX_Ref_Traj[5, 1])) + (mQ_StateWeight[6, 2] * (aX_Traj[5, 2] - aX_Ref_Traj[5, 2])) + (mQ_StateWeight[6, 3] * (aX_Traj[5, 3] - aX_Ref_Traj[5, 3])) + (mQ_StateWeight[6, 4] * (aX_Traj[5, 4] - aX_Ref_Traj[5, 4])) + (mQ_StateWeight[6, 5] * (aX_Traj[5, 5] - aX_Ref_Traj[5, 5])) + (mQ_StateWeight[6, 6] * (aX_Traj[5, 6] - aX_Ref_Traj[5, 6])) + (mQ_StateWeight[6, 7] * (aX_Traj[5, 7] - aX_Ref_Traj[5, 7])) + (mQ_StateWeight[6, 8] * (aX_Traj[5, 8] - aX_Ref_Traj[5, 8])) +
                          (mA_Matrix[1, 6] * aLambda_Traj[6, 1]) + (mA_Matrix[2, 6] * aLambda_Traj[6, 2]) + (mA_Matrix[3, 6] * aLambda_Traj[6, 3]) + (mA_Matrix[4, 6] * aLambda_Traj[6, 4]) + (mA_Matrix[5, 6] * aLambda_Traj[6, 5]) + (mA_Matrix[6, 6] * aLambda_Traj[6, 6]) + (mA_Matrix[7, 6] * aLambda_Traj[6, 7]) + (mA_Matrix[8, 6] * aLambda_Traj[6, 8]);
aLambda_Traj[5, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[5, 1] - aX_Ref_Traj[5, 1])) + (mQ_StateWeight[7, 2] * (aX_Traj[5, 2] - aX_Ref_Traj[5, 2])) + (mQ_StateWeight[7, 3] * (aX_Traj[5, 3] - aX_Ref_Traj[5, 3])) + (mQ_StateWeight[7, 4] * (aX_Traj[5, 4] - aX_Ref_Traj[5, 4])) + (mQ_StateWeight[7, 5] * (aX_Traj[5, 5] - aX_Ref_Traj[5, 5])) + (mQ_StateWeight[7, 6] * (aX_Traj[5, 6] - aX_Ref_Traj[5, 6])) + (mQ_StateWeight[7, 7] * (aX_Traj[5, 7] - aX_Ref_Traj[5, 7])) + (mQ_StateWeight[7, 8] * (aX_Traj[5, 8] - aX_Ref_Traj[5, 8])) +
                          (mA_Matrix[1, 7] * aLambda_Traj[6, 1]) + (mA_Matrix[2, 7] * aLambda_Traj[6, 2]) + (mA_Matrix[3, 7] * aLambda_Traj[6, 3]) + (mA_Matrix[4, 7] * aLambda_Traj[6, 4]) + (mA_Matrix[5, 7] * aLambda_Traj[6, 5]) + (mA_Matrix[6, 7] * aLambda_Traj[6, 6]) + (mA_Matrix[7, 7] * aLambda_Traj[6, 7]) + (mA_Matrix[8, 7] * aLambda_Traj[6, 8]);
aLambda_Traj[5, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[5, 1] - aX_Ref_Traj[5, 1])) + (mQ_StateWeight[8, 2] * (aX_Traj[5, 2] - aX_Ref_Traj[5, 2])) + (mQ_StateWeight[8, 3] * (aX_Traj[5, 3] - aX_Ref_Traj[5, 3])) + (mQ_StateWeight[8, 4] * (aX_Traj[5, 4] - aX_Ref_Traj[5, 4])) + (mQ_StateWeight[8, 5] * (aX_Traj[5, 5] - aX_Ref_Traj[5, 5])) + (mQ_StateWeight[8, 6] * (aX_Traj[5, 6] - aX_Ref_Traj[5, 6])) + (mQ_StateWeight[8, 7] * (aX_Traj[5, 7] - aX_Ref_Traj[5, 7])) + (mQ_StateWeight[8, 8] * (aX_Traj[5, 8] - aX_Ref_Traj[5, 8])) +
                          (mA_Matrix[1, 8] * aLambda_Traj[6, 1]) + (mA_Matrix[2, 8] * aLambda_Traj[6, 2]) + (mA_Matrix[3, 8] * aLambda_Traj[6, 3]) + (mA_Matrix[4, 8] * aLambda_Traj[6, 4]) + (mA_Matrix[5, 8] * aLambda_Traj[6, 5]) + (mA_Matrix[6, 8] * aLambda_Traj[6, 6]) + (mA_Matrix[7, 8] * aLambda_Traj[6, 7]) + (mA_Matrix[8, 8] * aLambda_Traj[6, 8]);

(* Adjoint Recursion Stage k = 4: Backward Multiplier lambda[4] *)
aLambda_Traj[4, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[4, 1] - aX_Ref_Traj[4, 1])) + (mQ_StateWeight[1, 2] * (aX_Traj[4, 2] - aX_Ref_Traj[4, 2])) + (mQ_StateWeight[1, 3] * (aX_Traj[4, 3] - aX_Ref_Traj[4, 3])) + (mQ_StateWeight[1, 4] * (aX_Traj[4, 4] - aX_Ref_Traj[4, 4])) + (mQ_StateWeight[1, 5] * (aX_Traj[4, 5] - aX_Ref_Traj[4, 5])) + (mQ_StateWeight[1, 6] * (aX_Traj[4, 6] - aX_Ref_Traj[4, 6])) + (mQ_StateWeight[1, 7] * (aX_Traj[4, 7] - aX_Ref_Traj[4, 7])) + (mQ_StateWeight[1, 8] * (aX_Traj[4, 8] - aX_Ref_Traj[4, 8])) +
                          (mA_Matrix[1, 1] * aLambda_Traj[5, 1]) + (mA_Matrix[2, 1] * aLambda_Traj[5, 2]) + (mA_Matrix[3, 1] * aLambda_Traj[5, 3]) + (mA_Matrix[4, 1] * aLambda_Traj[5, 4]) + (mA_Matrix[5, 1] * aLambda_Traj[5, 5]) + (mA_Matrix[6, 1] * aLambda_Traj[5, 6]) + (mA_Matrix[7, 1] * aLambda_Traj[5, 7]) + (mA_Matrix[8, 1] * aLambda_Traj[5, 8]);
aLambda_Traj[4, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[4, 1] - aX_Ref_Traj[4, 1])) + (mQ_StateWeight[2, 2] * (aX_Traj[4, 2] - aX_Ref_Traj[4, 2])) + (mQ_StateWeight[2, 3] * (aX_Traj[4, 3] - aX_Ref_Traj[4, 3])) + (mQ_StateWeight[2, 4] * (aX_Traj[4, 4] - aX_Ref_Traj[4, 4])) + (mQ_StateWeight[2, 5] * (aX_Traj[4, 5] - aX_Ref_Traj[4, 5])) + (mQ_StateWeight[2, 6] * (aX_Traj[4, 6] - aX_Ref_Traj[4, 6])) + (mQ_StateWeight[2, 7] * (aX_Traj[4, 7] - aX_Ref_Traj[4, 7])) + (mQ_StateWeight[2, 8] * (aX_Traj[4, 8] - aX_Ref_Traj[4, 8])) +
                          (mA_Matrix[1, 2] * aLambda_Traj[5, 1]) + (mA_Matrix[2, 2] * aLambda_Traj[5, 2]) + (mA_Matrix[3, 2] * aLambda_Traj[5, 3]) + (mA_Matrix[4, 2] * aLambda_Traj[5, 4]) + (mA_Matrix[5, 2] * aLambda_Traj[5, 5]) + (mA_Matrix[6, 2] * aLambda_Traj[5, 6]) + (mA_Matrix[7, 2] * aLambda_Traj[5, 7]) + (mA_Matrix[8, 2] * aLambda_Traj[5, 8]);
aLambda_Traj[4, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[4, 1] - aX_Ref_Traj[4, 1])) + (mQ_StateWeight[3, 2] * (aX_Traj[4, 2] - aX_Ref_Traj[4, 2])) + (mQ_StateWeight[3, 3] * (aX_Traj[4, 3] - aX_Ref_Traj[4, 3])) + (mQ_StateWeight[3, 4] * (aX_Traj[4, 4] - aX_Ref_Traj[4, 4])) + (mQ_StateWeight[3, 5] * (aX_Traj[4, 5] - aX_Ref_Traj[4, 5])) + (mQ_StateWeight[3, 6] * (aX_Traj[4, 6] - aX_Ref_Traj[4, 6])) + (mQ_StateWeight[3, 7] * (aX_Traj[4, 7] - aX_Ref_Traj[4, 7])) + (mQ_StateWeight[3, 8] * (aX_Traj[4, 8] - aX_Ref_Traj[4, 8])) +
                          (mA_Matrix[1, 3] * aLambda_Traj[5, 1]) + (mA_Matrix[2, 3] * aLambda_Traj[5, 2]) + (mA_Matrix[3, 3] * aLambda_Traj[5, 3]) + (mA_Matrix[4, 3] * aLambda_Traj[5, 4]) + (mA_Matrix[5, 3] * aLambda_Traj[5, 5]) + (mA_Matrix[6, 3] * aLambda_Traj[5, 6]) + (mA_Matrix[7, 3] * aLambda_Traj[5, 7]) + (mA_Matrix[8, 3] * aLambda_Traj[5, 8]);
aLambda_Traj[4, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[4, 1] - aX_Ref_Traj[4, 1])) + (mQ_StateWeight[4, 2] * (aX_Traj[4, 2] - aX_Ref_Traj[4, 2])) + (mQ_StateWeight[4, 3] * (aX_Traj[4, 3] - aX_Ref_Traj[4, 3])) + (mQ_StateWeight[4, 4] * (aX_Traj[4, 4] - aX_Ref_Traj[4, 4])) + (mQ_StateWeight[4, 5] * (aX_Traj[4, 5] - aX_Ref_Traj[4, 5])) + (mQ_StateWeight[4, 6] * (aX_Traj[4, 6] - aX_Ref_Traj[4, 6])) + (mQ_StateWeight[4, 7] * (aX_Traj[4, 7] - aX_Ref_Traj[4, 7])) + (mQ_StateWeight[4, 8] * (aX_Traj[4, 8] - aX_Ref_Traj[4, 8])) +
                          (mA_Matrix[1, 4] * aLambda_Traj[5, 1]) + (mA_Matrix[2, 4] * aLambda_Traj[5, 2]) + (mA_Matrix[3, 4] * aLambda_Traj[5, 3]) + (mA_Matrix[4, 4] * aLambda_Traj[5, 4]) + (mA_Matrix[5, 4] * aLambda_Traj[5, 5]) + (mA_Matrix[6, 4] * aLambda_Traj[5, 6]) + (mA_Matrix[7, 4] * aLambda_Traj[5, 7]) + (mA_Matrix[8, 4] * aLambda_Traj[5, 8]);
aLambda_Traj[4, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[4, 1] - aX_Ref_Traj[4, 1])) + (mQ_StateWeight[5, 2] * (aX_Traj[4, 2] - aX_Ref_Traj[4, 2])) + (mQ_StateWeight[5, 3] * (aX_Traj[4, 3] - aX_Ref_Traj[4, 3])) + (mQ_StateWeight[5, 4] * (aX_Traj[4, 4] - aX_Ref_Traj[4, 4])) + (mQ_StateWeight[5, 5] * (aX_Traj[4, 5] - aX_Ref_Traj[4, 5])) + (mQ_StateWeight[5, 6] * (aX_Traj[4, 6] - aX_Ref_Traj[4, 6])) + (mQ_StateWeight[5, 7] * (aX_Traj[4, 7] - aX_Ref_Traj[4, 7])) + (mQ_StateWeight[5, 8] * (aX_Traj[4, 8] - aX_Ref_Traj[4, 8])) +
                          (mA_Matrix[1, 5] * aLambda_Traj[5, 1]) + (mA_Matrix[2, 5] * aLambda_Traj[5, 2]) + (mA_Matrix[3, 5] * aLambda_Traj[5, 3]) + (mA_Matrix[4, 5] * aLambda_Traj[5, 4]) + (mA_Matrix[5, 5] * aLambda_Traj[5, 5]) + (mA_Matrix[6, 5] * aLambda_Traj[5, 6]) + (mA_Matrix[7, 5] * aLambda_Traj[5, 7]) + (mA_Matrix[8, 5] * aLambda_Traj[5, 8]);
aLambda_Traj[4, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[4, 1] - aX_Ref_Traj[4, 1])) + (mQ_StateWeight[6, 2] * (aX_Traj[4, 2] - aX_Ref_Traj[4, 2])) + (mQ_StateWeight[6, 3] * (aX_Traj[4, 3] - aX_Ref_Traj[4, 3])) + (mQ_StateWeight[6, 4] * (aX_Traj[4, 4] - aX_Ref_Traj[4, 4])) + (mQ_StateWeight[6, 5] * (aX_Traj[4, 5] - aX_Ref_Traj[4, 5])) + (mQ_StateWeight[6, 6] * (aX_Traj[4, 6] - aX_Ref_Traj[4, 6])) + (mQ_StateWeight[6, 7] * (aX_Traj[4, 7] - aX_Ref_Traj[4, 7])) + (mQ_StateWeight[6, 8] * (aX_Traj[4, 8] - aX_Ref_Traj[4, 8])) +
                          (mA_Matrix[1, 6] * aLambda_Traj[5, 1]) + (mA_Matrix[2, 6] * aLambda_Traj[5, 2]) + (mA_Matrix[3, 6] * aLambda_Traj[5, 3]) + (mA_Matrix[4, 6] * aLambda_Traj[5, 4]) + (mA_Matrix[5, 6] * aLambda_Traj[5, 5]) + (mA_Matrix[6, 6] * aLambda_Traj[5, 6]) + (mA_Matrix[7, 6] * aLambda_Traj[5, 7]) + (mA_Matrix[8, 6] * aLambda_Traj[5, 8]);
aLambda_Traj[4, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[4, 1] - aX_Ref_Traj[4, 1])) + (mQ_StateWeight[7, 2] * (aX_Traj[4, 2] - aX_Ref_Traj[4, 2])) + (mQ_StateWeight[7, 3] * (aX_Traj[4, 3] - aX_Ref_Traj[4, 3])) + (mQ_StateWeight[7, 4] * (aX_Traj[4, 4] - aX_Ref_Traj[4, 4])) + (mQ_StateWeight[7, 5] * (aX_Traj[4, 5] - aX_Ref_Traj[4, 5])) + (mQ_StateWeight[7, 6] * (aX_Traj[4, 6] - aX_Ref_Traj[4, 6])) + (mQ_StateWeight[7, 7] * (aX_Traj[4, 7] - aX_Ref_Traj[4, 7])) + (mQ_StateWeight[7, 8] * (aX_Traj[4, 8] - aX_Ref_Traj[4, 8])) +
                          (mA_Matrix[1, 7] * aLambda_Traj[5, 1]) + (mA_Matrix[2, 7] * aLambda_Traj[5, 2]) + (mA_Matrix[3, 7] * aLambda_Traj[5, 3]) + (mA_Matrix[4, 7] * aLambda_Traj[5, 4]) + (mA_Matrix[5, 7] * aLambda_Traj[5, 5]) + (mA_Matrix[6, 7] * aLambda_Traj[5, 6]) + (mA_Matrix[7, 7] * aLambda_Traj[5, 7]) + (mA_Matrix[8, 7] * aLambda_Traj[5, 8]);
aLambda_Traj[4, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[4, 1] - aX_Ref_Traj[4, 1])) + (mQ_StateWeight[8, 2] * (aX_Traj[4, 2] - aX_Ref_Traj[4, 2])) + (mQ_StateWeight[8, 3] * (aX_Traj[4, 3] - aX_Ref_Traj[4, 3])) + (mQ_StateWeight[8, 4] * (aX_Traj[4, 4] - aX_Ref_Traj[4, 4])) + (mQ_StateWeight[8, 5] * (aX_Traj[4, 5] - aX_Ref_Traj[4, 5])) + (mQ_StateWeight[8, 6] * (aX_Traj[4, 6] - aX_Ref_Traj[4, 6])) + (mQ_StateWeight[8, 7] * (aX_Traj[4, 7] - aX_Ref_Traj[4, 7])) + (mQ_StateWeight[8, 8] * (aX_Traj[4, 8] - aX_Ref_Traj[4, 8])) +
                          (mA_Matrix[1, 8] * aLambda_Traj[5, 1]) + (mA_Matrix[2, 8] * aLambda_Traj[5, 2]) + (mA_Matrix[3, 8] * aLambda_Traj[5, 3]) + (mA_Matrix[4, 8] * aLambda_Traj[5, 4]) + (mA_Matrix[5, 8] * aLambda_Traj[5, 5]) + (mA_Matrix[6, 8] * aLambda_Traj[5, 6]) + (mA_Matrix[7, 8] * aLambda_Traj[5, 7]) + (mA_Matrix[8, 8] * aLambda_Traj[5, 8]);

(* Adjoint Recursion Stage k = 3: Backward Multiplier lambda[3] *)
aLambda_Traj[3, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[3, 1] - aX_Ref_Traj[3, 1])) + (mQ_StateWeight[1, 2] * (aX_Traj[3, 2] - aX_Ref_Traj[3, 2])) + (mQ_StateWeight[1, 3] * (aX_Traj[3, 3] - aX_Ref_Traj[3, 3])) + (mQ_StateWeight[1, 4] * (aX_Traj[3, 4] - aX_Ref_Traj[3, 4])) + (mQ_StateWeight[1, 5] * (aX_Traj[3, 5] - aX_Ref_Traj[3, 5])) + (mQ_StateWeight[1, 6] * (aX_Traj[3, 6] - aX_Ref_Traj[3, 6])) + (mQ_StateWeight[1, 7] * (aX_Traj[3, 7] - aX_Ref_Traj[3, 7])) + (mQ_StateWeight[1, 8] * (aX_Traj[3, 8] - aX_Ref_Traj[3, 8])) +
                          (mA_Matrix[1, 1] * aLambda_Traj[4, 1]) + (mA_Matrix[2, 1] * aLambda_Traj[4, 2]) + (mA_Matrix[3, 1] * aLambda_Traj[4, 3]) + (mA_Matrix[4, 1] * aLambda_Traj[4, 4]) + (mA_Matrix[5, 1] * aLambda_Traj[4, 5]) + (mA_Matrix[6, 1] * aLambda_Traj[4, 6]) + (mA_Matrix[7, 1] * aLambda_Traj[4, 7]) + (mA_Matrix[8, 1] * aLambda_Traj[4, 8]);
aLambda_Traj[3, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[3, 1] - aX_Ref_Traj[3, 1])) + (mQ_StateWeight[2, 2] * (aX_Traj[3, 2] - aX_Ref_Traj[3, 2])) + (mQ_StateWeight[2, 3] * (aX_Traj[3, 3] - aX_Ref_Traj[3, 3])) + (mQ_StateWeight[2, 4] * (aX_Traj[3, 4] - aX_Ref_Traj[3, 4])) + (mQ_StateWeight[2, 5] * (aX_Traj[3, 5] - aX_Ref_Traj[3, 5])) + (mQ_StateWeight[2, 6] * (aX_Traj[3, 6] - aX_Ref_Traj[3, 6])) + (mQ_StateWeight[2, 7] * (aX_Traj[3, 7] - aX_Ref_Traj[3, 7])) + (mQ_StateWeight[2, 8] * (aX_Traj[3, 8] - aX_Ref_Traj[3, 8])) +
                          (mA_Matrix[1, 2] * aLambda_Traj[4, 1]) + (mA_Matrix[2, 2] * aLambda_Traj[4, 2]) + (mA_Matrix[3, 2] * aLambda_Traj[4, 3]) + (mA_Matrix[4, 2] * aLambda_Traj[4, 4]) + (mA_Matrix[5, 2] * aLambda_Traj[4, 5]) + (mA_Matrix[6, 2] * aLambda_Traj[4, 6]) + (mA_Matrix[7, 2] * aLambda_Traj[4, 7]) + (mA_Matrix[8, 2] * aLambda_Traj[4, 8]);
aLambda_Traj[3, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[3, 1] - aX_Ref_Traj[3, 1])) + (mQ_StateWeight[3, 2] * (aX_Traj[3, 2] - aX_Ref_Traj[3, 2])) + (mQ_StateWeight[3, 3] * (aX_Traj[3, 3] - aX_Ref_Traj[3, 3])) + (mQ_StateWeight[3, 4] * (aX_Traj[3, 4] - aX_Ref_Traj[3, 4])) + (mQ_StateWeight[3, 5] * (aX_Traj[3, 5] - aX_Ref_Traj[3, 5])) + (mQ_StateWeight[3, 6] * (aX_Traj[3, 6] - aX_Ref_Traj[3, 6])) + (mQ_StateWeight[3, 7] * (aX_Traj[3, 7] - aX_Ref_Traj[3, 7])) + (mQ_StateWeight[3, 8] * (aX_Traj[3, 8] - aX_Ref_Traj[3, 8])) +
                          (mA_Matrix[1, 3] * aLambda_Traj[4, 1]) + (mA_Matrix[2, 3] * aLambda_Traj[4, 2]) + (mA_Matrix[3, 3] * aLambda_Traj[4, 3]) + (mA_Matrix[4, 3] * aLambda_Traj[4, 4]) + (mA_Matrix[5, 3] * aLambda_Traj[4, 5]) + (mA_Matrix[6, 3] * aLambda_Traj[4, 6]) + (mA_Matrix[7, 3] * aLambda_Traj[4, 7]) + (mA_Matrix[8, 3] * aLambda_Traj[4, 8]);
aLambda_Traj[3, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[3, 1] - aX_Ref_Traj[3, 1])) + (mQ_StateWeight[4, 2] * (aX_Traj[3, 2] - aX_Ref_Traj[3, 2])) + (mQ_StateWeight[4, 3] * (aX_Traj[3, 3] - aX_Ref_Traj[3, 3])) + (mQ_StateWeight[4, 4] * (aX_Traj[3, 4] - aX_Ref_Traj[3, 4])) + (mQ_StateWeight[4, 5] * (aX_Traj[3, 5] - aX_Ref_Traj[3, 5])) + (mQ_StateWeight[4, 6] * (aX_Traj[3, 6] - aX_Ref_Traj[3, 6])) + (mQ_StateWeight[4, 7] * (aX_Traj[3, 7] - aX_Ref_Traj[3, 7])) + (mQ_StateWeight[4, 8] * (aX_Traj[3, 8] - aX_Ref_Traj[3, 8])) +
                          (mA_Matrix[1, 4] * aLambda_Traj[4, 1]) + (mA_Matrix[2, 4] * aLambda_Traj[4, 2]) + (mA_Matrix[3, 4] * aLambda_Traj[4, 3]) + (mA_Matrix[4, 4] * aLambda_Traj[4, 4]) + (mA_Matrix[5, 4] * aLambda_Traj[4, 5]) + (mA_Matrix[6, 4] * aLambda_Traj[4, 6]) + (mA_Matrix[7, 4] * aLambda_Traj[4, 7]) + (mA_Matrix[8, 4] * aLambda_Traj[4, 8]);
aLambda_Traj[3, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[3, 1] - aX_Ref_Traj[3, 1])) + (mQ_StateWeight[5, 2] * (aX_Traj[3, 2] - aX_Ref_Traj[3, 2])) + (mQ_StateWeight[5, 3] * (aX_Traj[3, 3] - aX_Ref_Traj[3, 3])) + (mQ_StateWeight[5, 4] * (aX_Traj[3, 4] - aX_Ref_Traj[3, 4])) + (mQ_StateWeight[5, 5] * (aX_Traj[3, 5] - aX_Ref_Traj[3, 5])) + (mQ_StateWeight[5, 6] * (aX_Traj[3, 6] - aX_Ref_Traj[3, 6])) + (mQ_StateWeight[5, 7] * (aX_Traj[3, 7] - aX_Ref_Traj[3, 7])) + (mQ_StateWeight[5, 8] * (aX_Traj[3, 8] - aX_Ref_Traj[3, 8])) +
                          (mA_Matrix[1, 5] * aLambda_Traj[4, 1]) + (mA_Matrix[2, 5] * aLambda_Traj[4, 2]) + (mA_Matrix[3, 5] * aLambda_Traj[4, 3]) + (mA_Matrix[4, 5] * aLambda_Traj[4, 4]) + (mA_Matrix[5, 5] * aLambda_Traj[4, 5]) + (mA_Matrix[6, 5] * aLambda_Traj[4, 6]) + (mA_Matrix[7, 5] * aLambda_Traj[4, 7]) + (mA_Matrix[8, 5] * aLambda_Traj[4, 8]);
aLambda_Traj[3, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[3, 1] - aX_Ref_Traj[3, 1])) + (mQ_StateWeight[6, 2] * (aX_Traj[3, 2] - aX_Ref_Traj[3, 2])) + (mQ_StateWeight[6, 3] * (aX_Traj[3, 3] - aX_Ref_Traj[3, 3])) + (mQ_StateWeight[6, 4] * (aX_Traj[3, 4] - aX_Ref_Traj[3, 4])) + (mQ_StateWeight[6, 5] * (aX_Traj[3, 5] - aX_Ref_Traj[3, 5])) + (mQ_StateWeight[6, 6] * (aX_Traj[3, 6] - aX_Ref_Traj[3, 6])) + (mQ_StateWeight[6, 7] * (aX_Traj[3, 7] - aX_Ref_Traj[3, 7])) + (mQ_StateWeight[6, 8] * (aX_Traj[3, 8] - aX_Ref_Traj[3, 8])) +
                          (mA_Matrix[1, 6] * aLambda_Traj[4, 1]) + (mA_Matrix[2, 6] * aLambda_Traj[4, 2]) + (mA_Matrix[3, 6] * aLambda_Traj[4, 3]) + (mA_Matrix[4, 6] * aLambda_Traj[4, 4]) + (mA_Matrix[5, 6] * aLambda_Traj[4, 5]) + (mA_Matrix[6, 6] * aLambda_Traj[4, 6]) + (mA_Matrix[7, 6] * aLambda_Traj[4, 7]) + (mA_Matrix[8, 6] * aLambda_Traj[4, 8]);
aLambda_Traj[3, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[3, 1] - aX_Ref_Traj[3, 1])) + (mQ_StateWeight[7, 2] * (aX_Traj[3, 2] - aX_Ref_Traj[3, 2])) + (mQ_StateWeight[7, 3] * (aX_Traj[3, 3] - aX_Ref_Traj[3, 3])) + (mQ_StateWeight[7, 4] * (aX_Traj[3, 4] - aX_Ref_Traj[3, 4])) + (mQ_StateWeight[7, 5] * (aX_Traj[3, 5] - aX_Ref_Traj[3, 5])) + (mQ_StateWeight[7, 6] * (aX_Traj[3, 6] - aX_Ref_Traj[3, 6])) + (mQ_StateWeight[7, 7] * (aX_Traj[3, 7] - aX_Ref_Traj[3, 7])) + (mQ_StateWeight[7, 8] * (aX_Traj[3, 8] - aX_Ref_Traj[3, 8])) +
                          (mA_Matrix[1, 7] * aLambda_Traj[4, 1]) + (mA_Matrix[2, 7] * aLambda_Traj[4, 2]) + (mA_Matrix[3, 7] * aLambda_Traj[4, 3]) + (mA_Matrix[4, 7] * aLambda_Traj[4, 4]) + (mA_Matrix[5, 7] * aLambda_Traj[4, 5]) + (mA_Matrix[6, 7] * aLambda_Traj[4, 6]) + (mA_Matrix[7, 7] * aLambda_Traj[4, 7]) + (mA_Matrix[8, 7] * aLambda_Traj[4, 8]);
aLambda_Traj[3, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[3, 1] - aX_Ref_Traj[3, 1])) + (mQ_StateWeight[8, 2] * (aX_Traj[3, 2] - aX_Ref_Traj[3, 2])) + (mQ_StateWeight[8, 3] * (aX_Traj[3, 3] - aX_Ref_Traj[3, 3])) + (mQ_StateWeight[8, 4] * (aX_Traj[3, 4] - aX_Ref_Traj[3, 4])) + (mQ_StateWeight[8, 5] * (aX_Traj[3, 5] - aX_Ref_Traj[3, 5])) + (mQ_StateWeight[8, 6] * (aX_Traj[3, 6] - aX_Ref_Traj[3, 6])) + (mQ_StateWeight[8, 7] * (aX_Traj[3, 7] - aX_Ref_Traj[3, 7])) + (mQ_StateWeight[8, 8] * (aX_Traj[3, 8] - aX_Ref_Traj[3, 8])) +
                          (mA_Matrix[1, 8] * aLambda_Traj[4, 1]) + (mA_Matrix[2, 8] * aLambda_Traj[4, 2]) + (mA_Matrix[3, 8] * aLambda_Traj[4, 3]) + (mA_Matrix[4, 8] * aLambda_Traj[4, 4]) + (mA_Matrix[5, 8] * aLambda_Traj[4, 5]) + (mA_Matrix[6, 8] * aLambda_Traj[4, 6]) + (mA_Matrix[7, 8] * aLambda_Traj[4, 7]) + (mA_Matrix[8, 8] * aLambda_Traj[4, 8]);

(* Adjoint Recursion Stage k = 2: Backward Multiplier lambda[2] *)
aLambda_Traj[2, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[2, 1] - aX_Ref_Traj[2, 1])) + (mQ_StateWeight[1, 2] * (aX_Traj[2, 2] - aX_Ref_Traj[2, 2])) + (mQ_StateWeight[1, 3] * (aX_Traj[2, 3] - aX_Ref_Traj[2, 3])) + (mQ_StateWeight[1, 4] * (aX_Traj[2, 4] - aX_Ref_Traj[2, 4])) + (mQ_StateWeight[1, 5] * (aX_Traj[2, 5] - aX_Ref_Traj[2, 5])) + (mQ_StateWeight[1, 6] * (aX_Traj[2, 6] - aX_Ref_Traj[2, 6])) + (mQ_StateWeight[1, 7] * (aX_Traj[2, 7] - aX_Ref_Traj[2, 7])) + (mQ_StateWeight[1, 8] * (aX_Traj[2, 8] - aX_Ref_Traj[2, 8])) +
                          (mA_Matrix[1, 1] * aLambda_Traj[3, 1]) + (mA_Matrix[2, 1] * aLambda_Traj[3, 2]) + (mA_Matrix[3, 1] * aLambda_Traj[3, 3]) + (mA_Matrix[4, 1] * aLambda_Traj[3, 4]) + (mA_Matrix[5, 1] * aLambda_Traj[3, 5]) + (mA_Matrix[6, 1] * aLambda_Traj[3, 6]) + (mA_Matrix[7, 1] * aLambda_Traj[3, 7]) + (mA_Matrix[8, 1] * aLambda_Traj[3, 8]);
aLambda_Traj[2, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[2, 1] - aX_Ref_Traj[2, 1])) + (mQ_StateWeight[2, 2] * (aX_Traj[2, 2] - aX_Ref_Traj[2, 2])) + (mQ_StateWeight[2, 3] * (aX_Traj[2, 3] - aX_Ref_Traj[2, 3])) + (mQ_StateWeight[2, 4] * (aX_Traj[2, 4] - aX_Ref_Traj[2, 4])) + (mQ_StateWeight[2, 5] * (aX_Traj[2, 5] - aX_Ref_Traj[2, 5])) + (mQ_StateWeight[2, 6] * (aX_Traj[2, 6] - aX_Ref_Traj[2, 6])) + (mQ_StateWeight[2, 7] * (aX_Traj[2, 7] - aX_Ref_Traj[2, 7])) + (mQ_StateWeight[2, 8] * (aX_Traj[2, 8] - aX_Ref_Traj[2, 8])) +
                          (mA_Matrix[1, 2] * aLambda_Traj[3, 1]) + (mA_Matrix[2, 2] * aLambda_Traj[3, 2]) + (mA_Matrix[3, 2] * aLambda_Traj[3, 3]) + (mA_Matrix[4, 2] * aLambda_Traj[3, 4]) + (mA_Matrix[5, 2] * aLambda_Traj[3, 5]) + (mA_Matrix[6, 2] * aLambda_Traj[3, 6]) + (mA_Matrix[7, 2] * aLambda_Traj[3, 7]) + (mA_Matrix[8, 2] * aLambda_Traj[3, 8]);
aLambda_Traj[2, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[2, 1] - aX_Ref_Traj[2, 1])) + (mQ_StateWeight[3, 2] * (aX_Traj[2, 2] - aX_Ref_Traj[2, 2])) + (mQ_StateWeight[3, 3] * (aX_Traj[2, 3] - aX_Ref_Traj[2, 3])) + (mQ_StateWeight[3, 4] * (aX_Traj[2, 4] - aX_Ref_Traj[2, 4])) + (mQ_StateWeight[3, 5] * (aX_Traj[2, 5] - aX_Ref_Traj[2, 5])) + (mQ_StateWeight[3, 6] * (aX_Traj[2, 6] - aX_Ref_Traj[2, 6])) + (mQ_StateWeight[3, 7] * (aX_Traj[2, 7] - aX_Ref_Traj[2, 7])) + (mQ_StateWeight[3, 8] * (aX_Traj[2, 8] - aX_Ref_Traj[2, 8])) +
                          (mA_Matrix[1, 3] * aLambda_Traj[3, 1]) + (mA_Matrix[2, 3] * aLambda_Traj[3, 2]) + (mA_Matrix[3, 3] * aLambda_Traj[3, 3]) + (mA_Matrix[4, 3] * aLambda_Traj[3, 4]) + (mA_Matrix[5, 3] * aLambda_Traj[3, 5]) + (mA_Matrix[6, 3] * aLambda_Traj[3, 6]) + (mA_Matrix[7, 3] * aLambda_Traj[3, 7]) + (mA_Matrix[8, 3] * aLambda_Traj[3, 8]);
aLambda_Traj[2, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[2, 1] - aX_Ref_Traj[2, 1])) + (mQ_StateWeight[4, 2] * (aX_Traj[2, 2] - aX_Ref_Traj[2, 2])) + (mQ_StateWeight[4, 3] * (aX_Traj[2, 3] - aX_Ref_Traj[2, 3])) + (mQ_StateWeight[4, 4] * (aX_Traj[2, 4] - aX_Ref_Traj[2, 4])) + (mQ_StateWeight[4, 5] * (aX_Traj[2, 5] - aX_Ref_Traj[2, 5])) + (mQ_StateWeight[4, 6] * (aX_Traj[2, 6] - aX_Ref_Traj[2, 6])) + (mQ_StateWeight[4, 7] * (aX_Traj[2, 7] - aX_Ref_Traj[2, 7])) + (mQ_StateWeight[4, 8] * (aX_Traj[2, 8] - aX_Ref_Traj[2, 8])) +
                          (mA_Matrix[1, 4] * aLambda_Traj[3, 1]) + (mA_Matrix[2, 4] * aLambda_Traj[3, 2]) + (mA_Matrix[3, 4] * aLambda_Traj[3, 3]) + (mA_Matrix[4, 4] * aLambda_Traj[3, 4]) + (mA_Matrix[5, 4] * aLambda_Traj[3, 5]) + (mA_Matrix[6, 4] * aLambda_Traj[3, 6]) + (mA_Matrix[7, 4] * aLambda_Traj[3, 7]) + (mA_Matrix[8, 4] * aLambda_Traj[3, 8]);
aLambda_Traj[2, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[2, 1] - aX_Ref_Traj[2, 1])) + (mQ_StateWeight[5, 2] * (aX_Traj[2, 2] - aX_Ref_Traj[2, 2])) + (mQ_StateWeight[5, 3] * (aX_Traj[2, 3] - aX_Ref_Traj[2, 3])) + (mQ_StateWeight[5, 4] * (aX_Traj[2, 4] - aX_Ref_Traj[2, 4])) + (mQ_StateWeight[5, 5] * (aX_Traj[2, 5] - aX_Ref_Traj[2, 5])) + (mQ_StateWeight[5, 6] * (aX_Traj[2, 6] - aX_Ref_Traj[2, 6])) + (mQ_StateWeight[5, 7] * (aX_Traj[2, 7] - aX_Ref_Traj[2, 7])) + (mQ_StateWeight[5, 8] * (aX_Traj[2, 8] - aX_Ref_Traj[2, 8])) +
                          (mA_Matrix[1, 5] * aLambda_Traj[3, 1]) + (mA_Matrix[2, 5] * aLambda_Traj[3, 2]) + (mA_Matrix[3, 5] * aLambda_Traj[3, 3]) + (mA_Matrix[4, 5] * aLambda_Traj[3, 4]) + (mA_Matrix[5, 5] * aLambda_Traj[3, 5]) + (mA_Matrix[6, 5] * aLambda_Traj[3, 6]) + (mA_Matrix[7, 5] * aLambda_Traj[3, 7]) + (mA_Matrix[8, 5] * aLambda_Traj[3, 8]);
aLambda_Traj[2, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[2, 1] - aX_Ref_Traj[2, 1])) + (mQ_StateWeight[6, 2] * (aX_Traj[2, 2] - aX_Ref_Traj[2, 2])) + (mQ_StateWeight[6, 3] * (aX_Traj[2, 3] - aX_Ref_Traj[2, 3])) + (mQ_StateWeight[6, 4] * (aX_Traj[2, 4] - aX_Ref_Traj[2, 4])) + (mQ_StateWeight[6, 5] * (aX_Traj[2, 5] - aX_Ref_Traj[2, 5])) + (mQ_StateWeight[6, 6] * (aX_Traj[2, 6] - aX_Ref_Traj[2, 6])) + (mQ_StateWeight[6, 7] * (aX_Traj[2, 7] - aX_Ref_Traj[2, 7])) + (mQ_StateWeight[6, 8] * (aX_Traj[2, 8] - aX_Ref_Traj[2, 8])) +
                          (mA_Matrix[1, 6] * aLambda_Traj[3, 1]) + (mA_Matrix[2, 6] * aLambda_Traj[3, 2]) + (mA_Matrix[3, 6] * aLambda_Traj[3, 3]) + (mA_Matrix[4, 6] * aLambda_Traj[3, 4]) + (mA_Matrix[5, 6] * aLambda_Traj[3, 5]) + (mA_Matrix[6, 6] * aLambda_Traj[3, 6]) + (mA_Matrix[7, 6] * aLambda_Traj[3, 7]) + (mA_Matrix[8, 6] * aLambda_Traj[3, 8]);
aLambda_Traj[2, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[2, 1] - aX_Ref_Traj[2, 1])) + (mQ_StateWeight[7, 2] * (aX_Traj[2, 2] - aX_Ref_Traj[2, 2])) + (mQ_StateWeight[7, 3] * (aX_Traj[2, 3] - aX_Ref_Traj[2, 3])) + (mQ_StateWeight[7, 4] * (aX_Traj[2, 4] - aX_Ref_Traj[2, 4])) + (mQ_StateWeight[7, 5] * (aX_Traj[2, 5] - aX_Ref_Traj[2, 5])) + (mQ_StateWeight[7, 6] * (aX_Traj[2, 6] - aX_Ref_Traj[2, 6])) + (mQ_StateWeight[7, 7] * (aX_Traj[2, 7] - aX_Ref_Traj[2, 7])) + (mQ_StateWeight[7, 8] * (aX_Traj[2, 8] - aX_Ref_Traj[2, 8])) +
                          (mA_Matrix[1, 7] * aLambda_Traj[3, 1]) + (mA_Matrix[2, 7] * aLambda_Traj[3, 2]) + (mA_Matrix[3, 7] * aLambda_Traj[3, 3]) + (mA_Matrix[4, 7] * aLambda_Traj[3, 4]) + (mA_Matrix[5, 7] * aLambda_Traj[3, 5]) + (mA_Matrix[6, 7] * aLambda_Traj[3, 6]) + (mA_Matrix[7, 7] * aLambda_Traj[3, 7]) + (mA_Matrix[8, 7] * aLambda_Traj[3, 8]);
aLambda_Traj[2, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[2, 1] - aX_Ref_Traj[2, 1])) + (mQ_StateWeight[8, 2] * (aX_Traj[2, 2] - aX_Ref_Traj[2, 2])) + (mQ_StateWeight[8, 3] * (aX_Traj[2, 3] - aX_Ref_Traj[2, 3])) + (mQ_StateWeight[8, 4] * (aX_Traj[2, 4] - aX_Ref_Traj[2, 4])) + (mQ_StateWeight[8, 5] * (aX_Traj[2, 5] - aX_Ref_Traj[2, 5])) + (mQ_StateWeight[8, 6] * (aX_Traj[2, 6] - aX_Ref_Traj[2, 6])) + (mQ_StateWeight[8, 7] * (aX_Traj[2, 7] - aX_Ref_Traj[2, 7])) + (mQ_StateWeight[8, 8] * (aX_Traj[2, 8] - aX_Ref_Traj[2, 8])) +
                          (mA_Matrix[1, 8] * aLambda_Traj[3, 1]) + (mA_Matrix[2, 8] * aLambda_Traj[3, 2]) + (mA_Matrix[3, 8] * aLambda_Traj[3, 3]) + (mA_Matrix[4, 8] * aLambda_Traj[3, 4]) + (mA_Matrix[5, 8] * aLambda_Traj[3, 5]) + (mA_Matrix[6, 8] * aLambda_Traj[3, 6]) + (mA_Matrix[7, 8] * aLambda_Traj[3, 7]) + (mA_Matrix[8, 8] * aLambda_Traj[3, 8]);

(* Adjoint Recursion Stage k = 1: Backward Multiplier lambda[1] *)
aLambda_Traj[1, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[1, 1] - aX_Ref_Traj[1, 1])) + (mQ_StateWeight[1, 2] * (aX_Traj[1, 2] - aX_Ref_Traj[1, 2])) + (mQ_StateWeight[1, 3] * (aX_Traj[1, 3] - aX_Ref_Traj[1, 3])) + (mQ_StateWeight[1, 4] * (aX_Traj[1, 4] - aX_Ref_Traj[1, 4])) + (mQ_StateWeight[1, 5] * (aX_Traj[1, 5] - aX_Ref_Traj[1, 5])) + (mQ_StateWeight[1, 6] * (aX_Traj[1, 6] - aX_Ref_Traj[1, 6])) + (mQ_StateWeight[1, 7] * (aX_Traj[1, 7] - aX_Ref_Traj[1, 7])) + (mQ_StateWeight[1, 8] * (aX_Traj[1, 8] - aX_Ref_Traj[1, 8])) +
                          (mA_Matrix[1, 1] * aLambda_Traj[2, 1]) + (mA_Matrix[2, 1] * aLambda_Traj[2, 2]) + (mA_Matrix[3, 1] * aLambda_Traj[2, 3]) + (mA_Matrix[4, 1] * aLambda_Traj[2, 4]) + (mA_Matrix[5, 1] * aLambda_Traj[2, 5]) + (mA_Matrix[6, 1] * aLambda_Traj[2, 6]) + (mA_Matrix[7, 1] * aLambda_Traj[2, 7]) + (mA_Matrix[8, 1] * aLambda_Traj[2, 8]);
aLambda_Traj[1, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[1, 1] - aX_Ref_Traj[1, 1])) + (mQ_StateWeight[2, 2] * (aX_Traj[1, 2] - aX_Ref_Traj[1, 2])) + (mQ_StateWeight[2, 3] * (aX_Traj[1, 3] - aX_Ref_Traj[1, 3])) + (mQ_StateWeight[2, 4] * (aX_Traj[1, 4] - aX_Ref_Traj[1, 4])) + (mQ_StateWeight[2, 5] * (aX_Traj[1, 5] - aX_Ref_Traj[1, 5])) + (mQ_StateWeight[2, 6] * (aX_Traj[1, 6] - aX_Ref_Traj[1, 6])) + (mQ_StateWeight[2, 7] * (aX_Traj[1, 7] - aX_Ref_Traj[1, 7])) + (mQ_StateWeight[2, 8] * (aX_Traj[1, 8] - aX_Ref_Traj[1, 8])) +
                          (mA_Matrix[1, 2] * aLambda_Traj[2, 1]) + (mA_Matrix[2, 2] * aLambda_Traj[2, 2]) + (mA_Matrix[3, 2] * aLambda_Traj[2, 3]) + (mA_Matrix[4, 2] * aLambda_Traj[2, 4]) + (mA_Matrix[5, 2] * aLambda_Traj[2, 5]) + (mA_Matrix[6, 2] * aLambda_Traj[2, 6]) + (mA_Matrix[7, 2] * aLambda_Traj[2, 7]) + (mA_Matrix[8, 2] * aLambda_Traj[2, 8]);
aLambda_Traj[1, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[1, 1] - aX_Ref_Traj[1, 1])) + (mQ_StateWeight[3, 2] * (aX_Traj[1, 2] - aX_Ref_Traj[1, 2])) + (mQ_StateWeight[3, 3] * (aX_Traj[1, 3] - aX_Ref_Traj[1, 3])) + (mQ_StateWeight[3, 4] * (aX_Traj[1, 4] - aX_Ref_Traj[1, 4])) + (mQ_StateWeight[3, 5] * (aX_Traj[1, 5] - aX_Ref_Traj[1, 5])) + (mQ_StateWeight[3, 6] * (aX_Traj[1, 6] - aX_Ref_Traj[1, 6])) + (mQ_StateWeight[3, 7] * (aX_Traj[1, 7] - aX_Ref_Traj[1, 7])) + (mQ_StateWeight[3, 8] * (aX_Traj[1, 8] - aX_Ref_Traj[1, 8])) +
                          (mA_Matrix[1, 3] * aLambda_Traj[2, 1]) + (mA_Matrix[2, 3] * aLambda_Traj[2, 2]) + (mA_Matrix[3, 3] * aLambda_Traj[2, 3]) + (mA_Matrix[4, 3] * aLambda_Traj[2, 4]) + (mA_Matrix[5, 3] * aLambda_Traj[2, 5]) + (mA_Matrix[6, 3] * aLambda_Traj[2, 6]) + (mA_Matrix[7, 3] * aLambda_Traj[2, 7]) + (mA_Matrix[8, 3] * aLambda_Traj[2, 8]);
aLambda_Traj[1, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[1, 1] - aX_Ref_Traj[1, 1])) + (mQ_StateWeight[4, 2] * (aX_Traj[1, 2] - aX_Ref_Traj[1, 2])) + (mQ_StateWeight[4, 3] * (aX_Traj[1, 3] - aX_Ref_Traj[1, 3])) + (mQ_StateWeight[4, 4] * (aX_Traj[1, 4] - aX_Ref_Traj[1, 4])) + (mQ_StateWeight[4, 5] * (aX_Traj[1, 5] - aX_Ref_Traj[1, 5])) + (mQ_StateWeight[4, 6] * (aX_Traj[1, 6] - aX_Ref_Traj[1, 6])) + (mQ_StateWeight[4, 7] * (aX_Traj[1, 7] - aX_Ref_Traj[1, 7])) + (mQ_StateWeight[4, 8] * (aX_Traj[1, 8] - aX_Ref_Traj[1, 8])) +
                          (mA_Matrix[1, 4] * aLambda_Traj[2, 1]) + (mA_Matrix[2, 4] * aLambda_Traj[2, 2]) + (mA_Matrix[3, 4] * aLambda_Traj[2, 3]) + (mA_Matrix[4, 4] * aLambda_Traj[2, 4]) + (mA_Matrix[5, 4] * aLambda_Traj[2, 5]) + (mA_Matrix[6, 4] * aLambda_Traj[2, 6]) + (mA_Matrix[7, 4] * aLambda_Traj[2, 7]) + (mA_Matrix[8, 4] * aLambda_Traj[2, 8]);
aLambda_Traj[1, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[1, 1] - aX_Ref_Traj[1, 1])) + (mQ_StateWeight[5, 2] * (aX_Traj[1, 2] - aX_Ref_Traj[1, 2])) + (mQ_StateWeight[5, 3] * (aX_Traj[1, 3] - aX_Ref_Traj[1, 3])) + (mQ_StateWeight[5, 4] * (aX_Traj[1, 4] - aX_Ref_Traj[1, 4])) + (mQ_StateWeight[5, 5] * (aX_Traj[1, 5] - aX_Ref_Traj[1, 5])) + (mQ_StateWeight[5, 6] * (aX_Traj[1, 6] - aX_Ref_Traj[1, 6])) + (mQ_StateWeight[5, 7] * (aX_Traj[1, 7] - aX_Ref_Traj[1, 7])) + (mQ_StateWeight[5, 8] * (aX_Traj[1, 8] - aX_Ref_Traj[1, 8])) +
                          (mA_Matrix[1, 5] * aLambda_Traj[2, 1]) + (mA_Matrix[2, 5] * aLambda_Traj[2, 2]) + (mA_Matrix[3, 5] * aLambda_Traj[2, 3]) + (mA_Matrix[4, 5] * aLambda_Traj[2, 4]) + (mA_Matrix[5, 5] * aLambda_Traj[2, 5]) + (mA_Matrix[6, 5] * aLambda_Traj[2, 6]) + (mA_Matrix[7, 5] * aLambda_Traj[2, 7]) + (mA_Matrix[8, 5] * aLambda_Traj[2, 8]);
aLambda_Traj[1, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[1, 1] - aX_Ref_Traj[1, 1])) + (mQ_StateWeight[6, 2] * (aX_Traj[1, 2] - aX_Ref_Traj[1, 2])) + (mQ_StateWeight[6, 3] * (aX_Traj[1, 3] - aX_Ref_Traj[1, 3])) + (mQ_StateWeight[6, 4] * (aX_Traj[1, 4] - aX_Ref_Traj[1, 4])) + (mQ_StateWeight[6, 5] * (aX_Traj[1, 5] - aX_Ref_Traj[1, 5])) + (mQ_StateWeight[6, 6] * (aX_Traj[1, 6] - aX_Ref_Traj[1, 6])) + (mQ_StateWeight[6, 7] * (aX_Traj[1, 7] - aX_Ref_Traj[1, 7])) + (mQ_StateWeight[6, 8] * (aX_Traj[1, 8] - aX_Ref_Traj[1, 8])) +
                          (mA_Matrix[1, 6] * aLambda_Traj[2, 1]) + (mA_Matrix[2, 6] * aLambda_Traj[2, 2]) + (mA_Matrix[3, 6] * aLambda_Traj[2, 3]) + (mA_Matrix[4, 6] * aLambda_Traj[2, 4]) + (mA_Matrix[5, 6] * aLambda_Traj[2, 5]) + (mA_Matrix[6, 6] * aLambda_Traj[2, 6]) + (mA_Matrix[7, 6] * aLambda_Traj[2, 7]) + (mA_Matrix[8, 6] * aLambda_Traj[2, 8]);
aLambda_Traj[1, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[1, 1] - aX_Ref_Traj[1, 1])) + (mQ_StateWeight[7, 2] * (aX_Traj[1, 2] - aX_Ref_Traj[1, 2])) + (mQ_StateWeight[7, 3] * (aX_Traj[1, 3] - aX_Ref_Traj[1, 3])) + (mQ_StateWeight[7, 4] * (aX_Traj[1, 4] - aX_Ref_Traj[1, 4])) + (mQ_StateWeight[7, 5] * (aX_Traj[1, 5] - aX_Ref_Traj[1, 5])) + (mQ_StateWeight[7, 6] * (aX_Traj[1, 6] - aX_Ref_Traj[1, 6])) + (mQ_StateWeight[7, 7] * (aX_Traj[1, 7] - aX_Ref_Traj[1, 7])) + (mQ_StateWeight[7, 8] * (aX_Traj[1, 8] - aX_Ref_Traj[1, 8])) +
                          (mA_Matrix[1, 7] * aLambda_Traj[2, 1]) + (mA_Matrix[2, 7] * aLambda_Traj[2, 2]) + (mA_Matrix[3, 7] * aLambda_Traj[2, 3]) + (mA_Matrix[4, 7] * aLambda_Traj[2, 4]) + (mA_Matrix[5, 7] * aLambda_Traj[2, 5]) + (mA_Matrix[6, 7] * aLambda_Traj[2, 6]) + (mA_Matrix[7, 7] * aLambda_Traj[2, 7]) + (mA_Matrix[8, 7] * aLambda_Traj[2, 8]);
aLambda_Traj[1, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[1, 1] - aX_Ref_Traj[1, 1])) + (mQ_StateWeight[8, 2] * (aX_Traj[1, 2] - aX_Ref_Traj[1, 2])) + (mQ_StateWeight[8, 3] * (aX_Traj[1, 3] - aX_Ref_Traj[1, 3])) + (mQ_StateWeight[8, 4] * (aX_Traj[1, 4] - aX_Ref_Traj[1, 4])) + (mQ_StateWeight[8, 5] * (aX_Traj[1, 5] - aX_Ref_Traj[1, 5])) + (mQ_StateWeight[8, 6] * (aX_Traj[1, 6] - aX_Ref_Traj[1, 6])) + (mQ_StateWeight[8, 7] * (aX_Traj[1, 7] - aX_Ref_Traj[1, 7])) + (mQ_StateWeight[8, 8] * (aX_Traj[1, 8] - aX_Ref_Traj[1, 8])) +
                          (mA_Matrix[1, 8] * aLambda_Traj[2, 1]) + (mA_Matrix[2, 8] * aLambda_Traj[2, 2]) + (mA_Matrix[3, 8] * aLambda_Traj[2, 3]) + (mA_Matrix[4, 8] * aLambda_Traj[2, 4]) + (mA_Matrix[5, 8] * aLambda_Traj[2, 5]) + (mA_Matrix[6, 8] * aLambda_Traj[2, 6]) + (mA_Matrix[7, 8] * aLambda_Traj[2, 7]) + (mA_Matrix[8, 8] * aLambda_Traj[2, 8]);

(* Adjoint Recursion Stage k = 0: Backward Multiplier lambda[0] *)
aLambda_Traj[0, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[0, 1] - aX_Ref_Traj[0, 1])) + (mQ_StateWeight[1, 2] * (aX_Traj[0, 2] - aX_Ref_Traj[0, 2])) + (mQ_StateWeight[1, 3] * (aX_Traj[0, 3] - aX_Ref_Traj[0, 3])) + (mQ_StateWeight[1, 4] * (aX_Traj[0, 4] - aX_Ref_Traj[0, 4])) + (mQ_StateWeight[1, 5] * (aX_Traj[0, 5] - aX_Ref_Traj[0, 5])) + (mQ_StateWeight[1, 6] * (aX_Traj[0, 6] - aX_Ref_Traj[0, 6])) + (mQ_StateWeight[1, 7] * (aX_Traj[0, 7] - aX_Ref_Traj[0, 7])) + (mQ_StateWeight[1, 8] * (aX_Traj[0, 8] - aX_Ref_Traj[0, 8])) +
                          (mA_Matrix[1, 1] * aLambda_Traj[1, 1]) + (mA_Matrix[2, 1] * aLambda_Traj[1, 2]) + (mA_Matrix[3, 1] * aLambda_Traj[1, 3]) + (mA_Matrix[4, 1] * aLambda_Traj[1, 4]) + (mA_Matrix[5, 1] * aLambda_Traj[1, 5]) + (mA_Matrix[6, 1] * aLambda_Traj[1, 6]) + (mA_Matrix[7, 1] * aLambda_Traj[1, 7]) + (mA_Matrix[8, 1] * aLambda_Traj[1, 8]);
aLambda_Traj[0, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[0, 1] - aX_Ref_Traj[0, 1])) + (mQ_StateWeight[2, 2] * (aX_Traj[0, 2] - aX_Ref_Traj[0, 2])) + (mQ_StateWeight[2, 3] * (aX_Traj[0, 3] - aX_Ref_Traj[0, 3])) + (mQ_StateWeight[2, 4] * (aX_Traj[0, 4] - aX_Ref_Traj[0, 4])) + (mQ_StateWeight[2, 5] * (aX_Traj[0, 5] - aX_Ref_Traj[0, 5])) + (mQ_StateWeight[2, 6] * (aX_Traj[0, 6] - aX_Ref_Traj[0, 6])) + (mQ_StateWeight[2, 7] * (aX_Traj[0, 7] - aX_Ref_Traj[0, 7])) + (mQ_StateWeight[2, 8] * (aX_Traj[0, 8] - aX_Ref_Traj[0, 8])) +
                          (mA_Matrix[1, 2] * aLambda_Traj[1, 1]) + (mA_Matrix[2, 2] * aLambda_Traj[1, 2]) + (mA_Matrix[3, 2] * aLambda_Traj[1, 3]) + (mA_Matrix[4, 2] * aLambda_Traj[1, 4]) + (mA_Matrix[5, 2] * aLambda_Traj[1, 5]) + (mA_Matrix[6, 2] * aLambda_Traj[1, 6]) + (mA_Matrix[7, 2] * aLambda_Traj[1, 7]) + (mA_Matrix[8, 2] * aLambda_Traj[1, 8]);
aLambda_Traj[0, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[0, 1] - aX_Ref_Traj[0, 1])) + (mQ_StateWeight[3, 2] * (aX_Traj[0, 2] - aX_Ref_Traj[0, 2])) + (mQ_StateWeight[3, 3] * (aX_Traj[0, 3] - aX_Ref_Traj[0, 3])) + (mQ_StateWeight[3, 4] * (aX_Traj[0, 4] - aX_Ref_Traj[0, 4])) + (mQ_StateWeight[3, 5] * (aX_Traj[0, 5] - aX_Ref_Traj[0, 5])) + (mQ_StateWeight[3, 6] * (aX_Traj[0, 6] - aX_Ref_Traj[0, 6])) + (mQ_StateWeight[3, 7] * (aX_Traj[0, 7] - aX_Ref_Traj[0, 7])) + (mQ_StateWeight[3, 8] * (aX_Traj[0, 8] - aX_Ref_Traj[0, 8])) +
                          (mA_Matrix[1, 3] * aLambda_Traj[1, 1]) + (mA_Matrix[2, 3] * aLambda_Traj[1, 2]) + (mA_Matrix[3, 3] * aLambda_Traj[1, 3]) + (mA_Matrix[4, 3] * aLambda_Traj[1, 4]) + (mA_Matrix[5, 3] * aLambda_Traj[1, 5]) + (mA_Matrix[6, 3] * aLambda_Traj[1, 6]) + (mA_Matrix[7, 3] * aLambda_Traj[1, 7]) + (mA_Matrix[8, 3] * aLambda_Traj[1, 8]);
aLambda_Traj[0, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[0, 1] - aX_Ref_Traj[0, 1])) + (mQ_StateWeight[4, 2] * (aX_Traj[0, 2] - aX_Ref_Traj[0, 2])) + (mQ_StateWeight[4, 3] * (aX_Traj[0, 3] - aX_Ref_Traj[0, 3])) + (mQ_StateWeight[4, 4] * (aX_Traj[0, 4] - aX_Ref_Traj[0, 4])) + (mQ_StateWeight[4, 5] * (aX_Traj[0, 5] - aX_Ref_Traj[0, 5])) + (mQ_StateWeight[4, 6] * (aX_Traj[0, 6] - aX_Ref_Traj[0, 6])) + (mQ_StateWeight[4, 7] * (aX_Traj[0, 7] - aX_Ref_Traj[0, 7])) + (mQ_StateWeight[4, 8] * (aX_Traj[0, 8] - aX_Ref_Traj[0, 8])) +
                          (mA_Matrix[1, 4] * aLambda_Traj[1, 1]) + (mA_Matrix[2, 4] * aLambda_Traj[1, 2]) + (mA_Matrix[3, 4] * aLambda_Traj[1, 3]) + (mA_Matrix[4, 4] * aLambda_Traj[1, 4]) + (mA_Matrix[5, 4] * aLambda_Traj[1, 5]) + (mA_Matrix[6, 4] * aLambda_Traj[1, 6]) + (mA_Matrix[7, 4] * aLambda_Traj[1, 7]) + (mA_Matrix[8, 4] * aLambda_Traj[1, 8]);
aLambda_Traj[0, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[0, 1] - aX_Ref_Traj[0, 1])) + (mQ_StateWeight[5, 2] * (aX_Traj[0, 2] - aX_Ref_Traj[0, 2])) + (mQ_StateWeight[5, 3] * (aX_Traj[0, 3] - aX_Ref_Traj[0, 3])) + (mQ_StateWeight[5, 4] * (aX_Traj[0, 4] - aX_Ref_Traj[0, 4])) + (mQ_StateWeight[5, 5] * (aX_Traj[0, 5] - aX_Ref_Traj[0, 5])) + (mQ_StateWeight[5, 6] * (aX_Traj[0, 6] - aX_Ref_Traj[0, 6])) + (mQ_StateWeight[5, 7] * (aX_Traj[0, 7] - aX_Ref_Traj[0, 7])) + (mQ_StateWeight[5, 8] * (aX_Traj[0, 8] - aX_Ref_Traj[0, 8])) +
                          (mA_Matrix[1, 5] * aLambda_Traj[1, 1]) + (mA_Matrix[2, 5] * aLambda_Traj[1, 2]) + (mA_Matrix[3, 5] * aLambda_Traj[1, 3]) + (mA_Matrix[4, 5] * aLambda_Traj[1, 4]) + (mA_Matrix[5, 5] * aLambda_Traj[1, 5]) + (mA_Matrix[6, 5] * aLambda_Traj[1, 6]) + (mA_Matrix[7, 5] * aLambda_Traj[1, 7]) + (mA_Matrix[8, 5] * aLambda_Traj[1, 8]);
aLambda_Traj[0, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[0, 1] - aX_Ref_Traj[0, 1])) + (mQ_StateWeight[6, 2] * (aX_Traj[0, 2] - aX_Ref_Traj[0, 2])) + (mQ_StateWeight[6, 3] * (aX_Traj[0, 3] - aX_Ref_Traj[0, 3])) + (mQ_StateWeight[6, 4] * (aX_Traj[0, 4] - aX_Ref_Traj[0, 4])) + (mQ_StateWeight[6, 5] * (aX_Traj[0, 5] - aX_Ref_Traj[0, 5])) + (mQ_StateWeight[6, 6] * (aX_Traj[0, 6] - aX_Ref_Traj[0, 6])) + (mQ_StateWeight[6, 7] * (aX_Traj[0, 7] - aX_Ref_Traj[0, 7])) + (mQ_StateWeight[6, 8] * (aX_Traj[0, 8] - aX_Ref_Traj[0, 8])) +
                          (mA_Matrix[1, 6] * aLambda_Traj[1, 1]) + (mA_Matrix[2, 6] * aLambda_Traj[1, 2]) + (mA_Matrix[3, 6] * aLambda_Traj[1, 3]) + (mA_Matrix[4, 6] * aLambda_Traj[1, 4]) + (mA_Matrix[5, 6] * aLambda_Traj[1, 5]) + (mA_Matrix[6, 6] * aLambda_Traj[1, 6]) + (mA_Matrix[7, 6] * aLambda_Traj[1, 7]) + (mA_Matrix[8, 6] * aLambda_Traj[1, 8]);
aLambda_Traj[0, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[0, 1] - aX_Ref_Traj[0, 1])) + (mQ_StateWeight[7, 2] * (aX_Traj[0, 2] - aX_Ref_Traj[0, 2])) + (mQ_StateWeight[7, 3] * (aX_Traj[0, 3] - aX_Ref_Traj[0, 3])) + (mQ_StateWeight[7, 4] * (aX_Traj[0, 4] - aX_Ref_Traj[0, 4])) + (mQ_StateWeight[7, 5] * (aX_Traj[0, 5] - aX_Ref_Traj[0, 5])) + (mQ_StateWeight[7, 6] * (aX_Traj[0, 6] - aX_Ref_Traj[0, 6])) + (mQ_StateWeight[7, 7] * (aX_Traj[0, 7] - aX_Ref_Traj[0, 7])) + (mQ_StateWeight[7, 8] * (aX_Traj[0, 8] - aX_Ref_Traj[0, 8])) +
                          (mA_Matrix[1, 7] * aLambda_Traj[1, 1]) + (mA_Matrix[2, 7] * aLambda_Traj[1, 2]) + (mA_Matrix[3, 7] * aLambda_Traj[1, 3]) + (mA_Matrix[4, 7] * aLambda_Traj[1, 4]) + (mA_Matrix[5, 7] * aLambda_Traj[1, 5]) + (mA_Matrix[6, 7] * aLambda_Traj[1, 6]) + (mA_Matrix[7, 7] * aLambda_Traj[1, 7]) + (mA_Matrix[8, 7] * aLambda_Traj[1, 8]);
aLambda_Traj[0, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[0, 1] - aX_Ref_Traj[0, 1])) + (mQ_StateWeight[8, 2] * (aX_Traj[0, 2] - aX_Ref_Traj[0, 2])) + (mQ_StateWeight[8, 3] * (aX_Traj[0, 3] - aX_Ref_Traj[0, 3])) + (mQ_StateWeight[8, 4] * (aX_Traj[0, 4] - aX_Ref_Traj[0, 4])) + (mQ_StateWeight[8, 5] * (aX_Traj[0, 5] - aX_Ref_Traj[0, 5])) + (mQ_StateWeight[8, 6] * (aX_Traj[0, 6] - aX_Ref_Traj[0, 6])) + (mQ_StateWeight[8, 7] * (aX_Traj[0, 7] - aX_Ref_Traj[0, 7])) + (mQ_StateWeight[8, 8] * (aX_Traj[0, 8] - aX_Ref_Traj[0, 8])) +
                          (mA_Matrix[1, 8] * aLambda_Traj[1, 1]) + (mA_Matrix[2, 8] * aLambda_Traj[1, 2]) + (mA_Matrix[3, 8] * aLambda_Traj[1, 3]) + (mA_Matrix[4, 8] * aLambda_Traj[1, 4]) + (mA_Matrix[5, 8] * aLambda_Traj[1, 5]) + (mA_Matrix[6, 8] * aLambda_Traj[1, 6]) + (mA_Matrix[7, 8] * aLambda_Traj[1, 7]) + (mA_Matrix[8, 8] * aLambda_Traj[1, 8]);

(* --- STEP 3.3.D: CONTROL COST GRADIENT & PROJECTED GRADIENT DESCENT UPDATE --- *)
(* grad_u[k] = R * u[k] + B^T * lambda[k+1] *)
(* Control Gradient & PGD Update for Stage k = 0 *)
aU_Grad[0, 1] := (mR_ActuatorWeight[1, 1] * aU_Traj[0, 1]) + ((mB_Matrix[1, 1] * aLambda_Traj[1, 1]) + (mB_Matrix[2, 1] * aLambda_Traj[1, 2]) + (mB_Matrix[3, 1] * aLambda_Traj[1, 3]) + (mB_Matrix[4, 1] * aLambda_Traj[1, 4]) + (mB_Matrix[5, 1] * aLambda_Traj[1, 5]) + (mB_Matrix[6, 1] * aLambda_Traj[1, 6]) + (mB_Matrix[7, 1] * aLambda_Traj[1, 7]) + (mB_Matrix[8, 1] * aLambda_Traj[1, 8]));
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_StepSize * aU_Grad[0, 1]);
aU_Grad[0, 2] := (mR_ActuatorWeight[2, 2] * aU_Traj[0, 2]) + ((mB_Matrix[1, 2] * aLambda_Traj[1, 1]) + (mB_Matrix[2, 2] * aLambda_Traj[1, 2]) + (mB_Matrix[3, 2] * aLambda_Traj[1, 3]) + (mB_Matrix[4, 2] * aLambda_Traj[1, 4]) + (mB_Matrix[5, 2] * aLambda_Traj[1, 5]) + (mB_Matrix[6, 2] * aLambda_Traj[1, 6]) + (mB_Matrix[7, 2] * aLambda_Traj[1, 7]) + (mB_Matrix[8, 2] * aLambda_Traj[1, 8]));
aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_StepSize * aU_Grad[0, 2]);
aU_Grad[0, 3] := (mR_ActuatorWeight[3, 3] * aU_Traj[0, 3]) + ((mB_Matrix[1, 3] * aLambda_Traj[1, 1]) + (mB_Matrix[2, 3] * aLambda_Traj[1, 2]) + (mB_Matrix[3, 3] * aLambda_Traj[1, 3]) + (mB_Matrix[4, 3] * aLambda_Traj[1, 4]) + (mB_Matrix[5, 3] * aLambda_Traj[1, 5]) + (mB_Matrix[6, 3] * aLambda_Traj[1, 6]) + (mB_Matrix[7, 3] * aLambda_Traj[1, 7]) + (mB_Matrix[8, 3] * aLambda_Traj[1, 8]));
aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_StepSize * aU_Grad[0, 3]);
aU_Grad[0, 4] := (mR_ActuatorWeight[4, 4] * aU_Traj[0, 4]) + ((mB_Matrix[1, 4] * aLambda_Traj[1, 1]) + (mB_Matrix[2, 4] * aLambda_Traj[1, 2]) + (mB_Matrix[3, 4] * aLambda_Traj[1, 3]) + (mB_Matrix[4, 4] * aLambda_Traj[1, 4]) + (mB_Matrix[5, 4] * aLambda_Traj[1, 5]) + (mB_Matrix[6, 4] * aLambda_Traj[1, 6]) + (mB_Matrix[7, 4] * aLambda_Traj[1, 7]) + (mB_Matrix[8, 4] * aLambda_Traj[1, 8]));
aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_StepSize * aU_Grad[0, 4]);
(* Stage k = 0 Physical Actuator Box Constraints Clamping *)
aU_Traj[0, 1] := LIMIT(-550.0, aU_Traj[0, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)
aU_Traj[0, 2] := LIMIT(-2400.0, aU_Traj[0, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)
aU_Traj[0, 3] := LIMIT(-2400.0, aU_Traj[0, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)
aU_Traj[0, 4] := LIMIT(0.0, aU_Traj[0, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)

(* Control Gradient & PGD Update for Stage k = 1 *)
aU_Grad[1, 1] := (mR_ActuatorWeight[1, 1] * aU_Traj[1, 1]) + ((mB_Matrix[1, 1] * aLambda_Traj[2, 1]) + (mB_Matrix[2, 1] * aLambda_Traj[2, 2]) + (mB_Matrix[3, 1] * aLambda_Traj[2, 3]) + (mB_Matrix[4, 1] * aLambda_Traj[2, 4]) + (mB_Matrix[5, 1] * aLambda_Traj[2, 5]) + (mB_Matrix[6, 1] * aLambda_Traj[2, 6]) + (mB_Matrix[7, 1] * aLambda_Traj[2, 7]) + (mB_Matrix[8, 1] * aLambda_Traj[2, 8]));
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_StepSize * aU_Grad[1, 1]);
aU_Grad[1, 2] := (mR_ActuatorWeight[2, 2] * aU_Traj[1, 2]) + ((mB_Matrix[1, 2] * aLambda_Traj[2, 1]) + (mB_Matrix[2, 2] * aLambda_Traj[2, 2]) + (mB_Matrix[3, 2] * aLambda_Traj[2, 3]) + (mB_Matrix[4, 2] * aLambda_Traj[2, 4]) + (mB_Matrix[5, 2] * aLambda_Traj[2, 5]) + (mB_Matrix[6, 2] * aLambda_Traj[2, 6]) + (mB_Matrix[7, 2] * aLambda_Traj[2, 7]) + (mB_Matrix[8, 2] * aLambda_Traj[2, 8]));
aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_StepSize * aU_Grad[1, 2]);
aU_Grad[1, 3] := (mR_ActuatorWeight[3, 3] * aU_Traj[1, 3]) + ((mB_Matrix[1, 3] * aLambda_Traj[2, 1]) + (mB_Matrix[2, 3] * aLambda_Traj[2, 2]) + (mB_Matrix[3, 3] * aLambda_Traj[2, 3]) + (mB_Matrix[4, 3] * aLambda_Traj[2, 4]) + (mB_Matrix[5, 3] * aLambda_Traj[2, 5]) + (mB_Matrix[6, 3] * aLambda_Traj[2, 6]) + (mB_Matrix[7, 3] * aLambda_Traj[2, 7]) + (mB_Matrix[8, 3] * aLambda_Traj[2, 8]));
aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_StepSize * aU_Grad[1, 3]);
aU_Grad[1, 4] := (mR_ActuatorWeight[4, 4] * aU_Traj[1, 4]) + ((mB_Matrix[1, 4] * aLambda_Traj[2, 1]) + (mB_Matrix[2, 4] * aLambda_Traj[2, 2]) + (mB_Matrix[3, 4] * aLambda_Traj[2, 3]) + (mB_Matrix[4, 4] * aLambda_Traj[2, 4]) + (mB_Matrix[5, 4] * aLambda_Traj[2, 5]) + (mB_Matrix[6, 4] * aLambda_Traj[2, 6]) + (mB_Matrix[7, 4] * aLambda_Traj[2, 7]) + (mB_Matrix[8, 4] * aLambda_Traj[2, 8]));
aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_StepSize * aU_Grad[1, 4]);
(* Stage k = 1 Physical Actuator Box Constraints Clamping *)
aU_Traj[1, 1] := LIMIT(-550.0, aU_Traj[1, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)
aU_Traj[1, 2] := LIMIT(-2400.0, aU_Traj[1, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)
aU_Traj[1, 3] := LIMIT(-2400.0, aU_Traj[1, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)
aU_Traj[1, 4] := LIMIT(0.0, aU_Traj[1, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)

(* Control Gradient & PGD Update for Stage k = 2 *)
aU_Grad[2, 1] := (mR_ActuatorWeight[1, 1] * aU_Traj[2, 1]) + ((mB_Matrix[1, 1] * aLambda_Traj[3, 1]) + (mB_Matrix[2, 1] * aLambda_Traj[3, 2]) + (mB_Matrix[3, 1] * aLambda_Traj[3, 3]) + (mB_Matrix[4, 1] * aLambda_Traj[3, 4]) + (mB_Matrix[5, 1] * aLambda_Traj[3, 5]) + (mB_Matrix[6, 1] * aLambda_Traj[3, 6]) + (mB_Matrix[7, 1] * aLambda_Traj[3, 7]) + (mB_Matrix[8, 1] * aLambda_Traj[3, 8]));
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_StepSize * aU_Grad[2, 1]);
aU_Grad[2, 2] := (mR_ActuatorWeight[2, 2] * aU_Traj[2, 2]) + ((mB_Matrix[1, 2] * aLambda_Traj[3, 1]) + (mB_Matrix[2, 2] * aLambda_Traj[3, 2]) + (mB_Matrix[3, 2] * aLambda_Traj[3, 3]) + (mB_Matrix[4, 2] * aLambda_Traj[3, 4]) + (mB_Matrix[5, 2] * aLambda_Traj[3, 5]) + (mB_Matrix[6, 2] * aLambda_Traj[3, 6]) + (mB_Matrix[7, 2] * aLambda_Traj[3, 7]) + (mB_Matrix[8, 2] * aLambda_Traj[3, 8]));
aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_StepSize * aU_Grad[2, 2]);
aU_Grad[2, 3] := (mR_ActuatorWeight[3, 3] * aU_Traj[2, 3]) + ((mB_Matrix[1, 3] * aLambda_Traj[3, 1]) + (mB_Matrix[2, 3] * aLambda_Traj[3, 2]) + (mB_Matrix[3, 3] * aLambda_Traj[3, 3]) + (mB_Matrix[4, 3] * aLambda_Traj[3, 4]) + (mB_Matrix[5, 3] * aLambda_Traj[3, 5]) + (mB_Matrix[6, 3] * aLambda_Traj[3, 6]) + (mB_Matrix[7, 3] * aLambda_Traj[3, 7]) + (mB_Matrix[8, 3] * aLambda_Traj[3, 8]));
aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_StepSize * aU_Grad[2, 3]);
aU_Grad[2, 4] := (mR_ActuatorWeight[4, 4] * aU_Traj[2, 4]) + ((mB_Matrix[1, 4] * aLambda_Traj[3, 1]) + (mB_Matrix[2, 4] * aLambda_Traj[3, 2]) + (mB_Matrix[3, 4] * aLambda_Traj[3, 3]) + (mB_Matrix[4, 4] * aLambda_Traj[3, 4]) + (mB_Matrix[5, 4] * aLambda_Traj[3, 5]) + (mB_Matrix[6, 4] * aLambda_Traj[3, 6]) + (mB_Matrix[7, 4] * aLambda_Traj[3, 7]) + (mB_Matrix[8, 4] * aLambda_Traj[3, 8]));
aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_StepSize * aU_Grad[2, 4]);
(* Stage k = 2 Physical Actuator Box Constraints Clamping *)
aU_Traj[2, 1] := LIMIT(-550.0, aU_Traj[2, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)
aU_Traj[2, 2] := LIMIT(-2400.0, aU_Traj[2, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)
aU_Traj[2, 3] := LIMIT(-2400.0, aU_Traj[2, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)
aU_Traj[2, 4] := LIMIT(0.0, aU_Traj[2, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)

(* Control Gradient & PGD Update for Stage k = 3 *)
aU_Grad[3, 1] := (mR_ActuatorWeight[1, 1] * aU_Traj[3, 1]) + ((mB_Matrix[1, 1] * aLambda_Traj[4, 1]) + (mB_Matrix[2, 1] * aLambda_Traj[4, 2]) + (mB_Matrix[3, 1] * aLambda_Traj[4, 3]) + (mB_Matrix[4, 1] * aLambda_Traj[4, 4]) + (mB_Matrix[5, 1] * aLambda_Traj[4, 5]) + (mB_Matrix[6, 1] * aLambda_Traj[4, 6]) + (mB_Matrix[7, 1] * aLambda_Traj[4, 7]) + (mB_Matrix[8, 1] * aLambda_Traj[4, 8]));
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_StepSize * aU_Grad[3, 1]);
aU_Grad[3, 2] := (mR_ActuatorWeight[2, 2] * aU_Traj[3, 2]) + ((mB_Matrix[1, 2] * aLambda_Traj[4, 1]) + (mB_Matrix[2, 2] * aLambda_Traj[4, 2]) + (mB_Matrix[3, 2] * aLambda_Traj[4, 3]) + (mB_Matrix[4, 2] * aLambda_Traj[4, 4]) + (mB_Matrix[5, 2] * aLambda_Traj[4, 5]) + (mB_Matrix[6, 2] * aLambda_Traj[4, 6]) + (mB_Matrix[7, 2] * aLambda_Traj[4, 7]) + (mB_Matrix[8, 2] * aLambda_Traj[4, 8]));
aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_StepSize * aU_Grad[3, 2]);
aU_Grad[3, 3] := (mR_ActuatorWeight[3, 3] * aU_Traj[3, 3]) + ((mB_Matrix[1, 3] * aLambda_Traj[4, 1]) + (mB_Matrix[2, 3] * aLambda_Traj[4, 2]) + (mB_Matrix[3, 3] * aLambda_Traj[4, 3]) + (mB_Matrix[4, 3] * aLambda_Traj[4, 4]) + (mB_Matrix[5, 3] * aLambda_Traj[4, 5]) + (mB_Matrix[6, 3] * aLambda_Traj[4, 6]) + (mB_Matrix[7, 3] * aLambda_Traj[4, 7]) + (mB_Matrix[8, 3] * aLambda_Traj[4, 8]));
aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_StepSize * aU_Grad[3, 3]);
aU_Grad[3, 4] := (mR_ActuatorWeight[4, 4] * aU_Traj[3, 4]) + ((mB_Matrix[1, 4] * aLambda_Traj[4, 1]) + (mB_Matrix[2, 4] * aLambda_Traj[4, 2]) + (mB_Matrix[3, 4] * aLambda_Traj[4, 3]) + (mB_Matrix[4, 4] * aLambda_Traj[4, 4]) + (mB_Matrix[5, 4] * aLambda_Traj[4, 5]) + (mB_Matrix[6, 4] * aLambda_Traj[4, 6]) + (mB_Matrix[7, 4] * aLambda_Traj[4, 7]) + (mB_Matrix[8, 4] * aLambda_Traj[4, 8]));
aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_StepSize * aU_Grad[3, 4]);
(* Stage k = 3 Physical Actuator Box Constraints Clamping *)
aU_Traj[3, 1] := LIMIT(-550.0, aU_Traj[3, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)
aU_Traj[3, 2] := LIMIT(-2400.0, aU_Traj[3, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)
aU_Traj[3, 3] := LIMIT(-2400.0, aU_Traj[3, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)
aU_Traj[3, 4] := LIMIT(0.0, aU_Traj[3, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)

(* Control Gradient & PGD Update for Stage k = 4 *)
aU_Grad[4, 1] := (mR_ActuatorWeight[1, 1] * aU_Traj[4, 1]) + ((mB_Matrix[1, 1] * aLambda_Traj[5, 1]) + (mB_Matrix[2, 1] * aLambda_Traj[5, 2]) + (mB_Matrix[3, 1] * aLambda_Traj[5, 3]) + (mB_Matrix[4, 1] * aLambda_Traj[5, 4]) + (mB_Matrix[5, 1] * aLambda_Traj[5, 5]) + (mB_Matrix[6, 1] * aLambda_Traj[5, 6]) + (mB_Matrix[7, 1] * aLambda_Traj[5, 7]) + (mB_Matrix[8, 1] * aLambda_Traj[5, 8]));
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_StepSize * aU_Grad[4, 1]);
aU_Grad[4, 2] := (mR_ActuatorWeight[2, 2] * aU_Traj[4, 2]) + ((mB_Matrix[1, 2] * aLambda_Traj[5, 1]) + (mB_Matrix[2, 2] * aLambda_Traj[5, 2]) + (mB_Matrix[3, 2] * aLambda_Traj[5, 3]) + (mB_Matrix[4, 2] * aLambda_Traj[5, 4]) + (mB_Matrix[5, 2] * aLambda_Traj[5, 5]) + (mB_Matrix[6, 2] * aLambda_Traj[5, 6]) + (mB_Matrix[7, 2] * aLambda_Traj[5, 7]) + (mB_Matrix[8, 2] * aLambda_Traj[5, 8]));
aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_StepSize * aU_Grad[4, 2]);
aU_Grad[4, 3] := (mR_ActuatorWeight[3, 3] * aU_Traj[4, 3]) + ((mB_Matrix[1, 3] * aLambda_Traj[5, 1]) + (mB_Matrix[2, 3] * aLambda_Traj[5, 2]) + (mB_Matrix[3, 3] * aLambda_Traj[5, 3]) + (mB_Matrix[4, 3] * aLambda_Traj[5, 4]) + (mB_Matrix[5, 3] * aLambda_Traj[5, 5]) + (mB_Matrix[6, 3] * aLambda_Traj[5, 6]) + (mB_Matrix[7, 3] * aLambda_Traj[5, 7]) + (mB_Matrix[8, 3] * aLambda_Traj[5, 8]));
aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_StepSize * aU_Grad[4, 3]);
aU_Grad[4, 4] := (mR_ActuatorWeight[4, 4] * aU_Traj[4, 4]) + ((mB_Matrix[1, 4] * aLambda_Traj[5, 1]) + (mB_Matrix[2, 4] * aLambda_Traj[5, 2]) + (mB_Matrix[3, 4] * aLambda_Traj[5, 3]) + (mB_Matrix[4, 4] * aLambda_Traj[5, 4]) + (mB_Matrix[5, 4] * aLambda_Traj[5, 5]) + (mB_Matrix[6, 4] * aLambda_Traj[5, 6]) + (mB_Matrix[7, 4] * aLambda_Traj[5, 7]) + (mB_Matrix[8, 4] * aLambda_Traj[5, 8]));
aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_StepSize * aU_Grad[4, 4]);
(* Stage k = 4 Physical Actuator Box Constraints Clamping *)
aU_Traj[4, 1] := LIMIT(-550.0, aU_Traj[4, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)
aU_Traj[4, 2] := LIMIT(-2400.0, aU_Traj[4, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)
aU_Traj[4, 3] := LIMIT(-2400.0, aU_Traj[4, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)
aU_Traj[4, 4] := LIMIT(0.0, aU_Traj[4, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)

(* Control Gradient & PGD Update for Stage k = 5 *)
aU_Grad[5, 1] := (mR_ActuatorWeight[1, 1] * aU_Traj[5, 1]) + ((mB_Matrix[1, 1] * aLambda_Traj[6, 1]) + (mB_Matrix[2, 1] * aLambda_Traj[6, 2]) + (mB_Matrix[3, 1] * aLambda_Traj[6, 3]) + (mB_Matrix[4, 1] * aLambda_Traj[6, 4]) + (mB_Matrix[5, 1] * aLambda_Traj[6, 5]) + (mB_Matrix[6, 1] * aLambda_Traj[6, 6]) + (mB_Matrix[7, 1] * aLambda_Traj[6, 7]) + (mB_Matrix[8, 1] * aLambda_Traj[6, 8]));
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_StepSize * aU_Grad[5, 1]);
aU_Grad[5, 2] := (mR_ActuatorWeight[2, 2] * aU_Traj[5, 2]) + ((mB_Matrix[1, 2] * aLambda_Traj[6, 1]) + (mB_Matrix[2, 2] * aLambda_Traj[6, 2]) + (mB_Matrix[3, 2] * aLambda_Traj[6, 3]) + (mB_Matrix[4, 2] * aLambda_Traj[6, 4]) + (mB_Matrix[5, 2] * aLambda_Traj[6, 5]) + (mB_Matrix[6, 2] * aLambda_Traj[6, 6]) + (mB_Matrix[7, 2] * aLambda_Traj[6, 7]) + (mB_Matrix[8, 2] * aLambda_Traj[6, 8]));
aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_StepSize * aU_Grad[5, 2]);
aU_Grad[5, 3] := (mR_ActuatorWeight[3, 3] * aU_Traj[5, 3]) + ((mB_Matrix[1, 3] * aLambda_Traj[6, 1]) + (mB_Matrix[2, 3] * aLambda_Traj[6, 2]) + (mB_Matrix[3, 3] * aLambda_Traj[6, 3]) + (mB_Matrix[4, 3] * aLambda_Traj[6, 4]) + (mB_Matrix[5, 3] * aLambda_Traj[6, 5]) + (mB_Matrix[6, 3] * aLambda_Traj[6, 6]) + (mB_Matrix[7, 3] * aLambda_Traj[6, 7]) + (mB_Matrix[8, 3] * aLambda_Traj[6, 8]));
aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_StepSize * aU_Grad[5, 3]);
aU_Grad[5, 4] := (mR_ActuatorWeight[4, 4] * aU_Traj[5, 4]) + ((mB_Matrix[1, 4] * aLambda_Traj[6, 1]) + (mB_Matrix[2, 4] * aLambda_Traj[6, 2]) + (mB_Matrix[3, 4] * aLambda_Traj[6, 3]) + (mB_Matrix[4, 4] * aLambda_Traj[6, 4]) + (mB_Matrix[5, 4] * aLambda_Traj[6, 5]) + (mB_Matrix[6, 4] * aLambda_Traj[6, 6]) + (mB_Matrix[7, 4] * aLambda_Traj[6, 7]) + (mB_Matrix[8, 4] * aLambda_Traj[6, 8]));
aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_StepSize * aU_Grad[5, 4]);
(* Stage k = 5 Physical Actuator Box Constraints Clamping *)
aU_Traj[5, 1] := LIMIT(-550.0, aU_Traj[5, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)
aU_Traj[5, 2] := LIMIT(-2400.0, aU_Traj[5, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)
aU_Traj[5, 3] := LIMIT(-2400.0, aU_Traj[5, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)
aU_Traj[5, 4] := LIMIT(0.0, aU_Traj[5, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)

(* Control Gradient & PGD Update for Stage k = 6 *)
aU_Grad[6, 1] := (mR_ActuatorWeight[1, 1] * aU_Traj[6, 1]) + ((mB_Matrix[1, 1] * aLambda_Traj[7, 1]) + (mB_Matrix[2, 1] * aLambda_Traj[7, 2]) + (mB_Matrix[3, 1] * aLambda_Traj[7, 3]) + (mB_Matrix[4, 1] * aLambda_Traj[7, 4]) + (mB_Matrix[5, 1] * aLambda_Traj[7, 5]) + (mB_Matrix[6, 1] * aLambda_Traj[7, 6]) + (mB_Matrix[7, 1] * aLambda_Traj[7, 7]) + (mB_Matrix[8, 1] * aLambda_Traj[7, 8]));
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_StepSize * aU_Grad[6, 1]);
aU_Grad[6, 2] := (mR_ActuatorWeight[2, 2] * aU_Traj[6, 2]) + ((mB_Matrix[1, 2] * aLambda_Traj[7, 1]) + (mB_Matrix[2, 2] * aLambda_Traj[7, 2]) + (mB_Matrix[3, 2] * aLambda_Traj[7, 3]) + (mB_Matrix[4, 2] * aLambda_Traj[7, 4]) + (mB_Matrix[5, 2] * aLambda_Traj[7, 5]) + (mB_Matrix[6, 2] * aLambda_Traj[7, 6]) + (mB_Matrix[7, 2] * aLambda_Traj[7, 7]) + (mB_Matrix[8, 2] * aLambda_Traj[7, 8]));
aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_StepSize * aU_Grad[6, 2]);
aU_Grad[6, 3] := (mR_ActuatorWeight[3, 3] * aU_Traj[6, 3]) + ((mB_Matrix[1, 3] * aLambda_Traj[7, 1]) + (mB_Matrix[2, 3] * aLambda_Traj[7, 2]) + (mB_Matrix[3, 3] * aLambda_Traj[7, 3]) + (mB_Matrix[4, 3] * aLambda_Traj[7, 4]) + (mB_Matrix[5, 3] * aLambda_Traj[7, 5]) + (mB_Matrix[6, 3] * aLambda_Traj[7, 6]) + (mB_Matrix[7, 3] * aLambda_Traj[7, 7]) + (mB_Matrix[8, 3] * aLambda_Traj[7, 8]));
aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_StepSize * aU_Grad[6, 3]);
aU_Grad[6, 4] := (mR_ActuatorWeight[4, 4] * aU_Traj[6, 4]) + ((mB_Matrix[1, 4] * aLambda_Traj[7, 1]) + (mB_Matrix[2, 4] * aLambda_Traj[7, 2]) + (mB_Matrix[3, 4] * aLambda_Traj[7, 3]) + (mB_Matrix[4, 4] * aLambda_Traj[7, 4]) + (mB_Matrix[5, 4] * aLambda_Traj[7, 5]) + (mB_Matrix[6, 4] * aLambda_Traj[7, 6]) + (mB_Matrix[7, 4] * aLambda_Traj[7, 7]) + (mB_Matrix[8, 4] * aLambda_Traj[7, 8]));
aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_StepSize * aU_Grad[6, 4]);
(* Stage k = 6 Physical Actuator Box Constraints Clamping *)
aU_Traj[6, 1] := LIMIT(-550.0, aU_Traj[6, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)
aU_Traj[6, 2] := LIMIT(-2400.0, aU_Traj[6, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)
aU_Traj[6, 3] := LIMIT(-2400.0, aU_Traj[6, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)
aU_Traj[6, 4] := LIMIT(0.0, aU_Traj[6, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)

(* Control Gradient & PGD Update for Stage k = 7 *)
aU_Grad[7, 1] := (mR_ActuatorWeight[1, 1] * aU_Traj[7, 1]) + ((mB_Matrix[1, 1] * aLambda_Traj[8, 1]) + (mB_Matrix[2, 1] * aLambda_Traj[8, 2]) + (mB_Matrix[3, 1] * aLambda_Traj[8, 3]) + (mB_Matrix[4, 1] * aLambda_Traj[8, 4]) + (mB_Matrix[5, 1] * aLambda_Traj[8, 5]) + (mB_Matrix[6, 1] * aLambda_Traj[8, 6]) + (mB_Matrix[7, 1] * aLambda_Traj[8, 7]) + (mB_Matrix[8, 1] * aLambda_Traj[8, 8]));
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_StepSize * aU_Grad[7, 1]);
aU_Grad[7, 2] := (mR_ActuatorWeight[2, 2] * aU_Traj[7, 2]) + ((mB_Matrix[1, 2] * aLambda_Traj[8, 1]) + (mB_Matrix[2, 2] * aLambda_Traj[8, 2]) + (mB_Matrix[3, 2] * aLambda_Traj[8, 3]) + (mB_Matrix[4, 2] * aLambda_Traj[8, 4]) + (mB_Matrix[5, 2] * aLambda_Traj[8, 5]) + (mB_Matrix[6, 2] * aLambda_Traj[8, 6]) + (mB_Matrix[7, 2] * aLambda_Traj[8, 7]) + (mB_Matrix[8, 2] * aLambda_Traj[8, 8]));
aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_StepSize * aU_Grad[7, 2]);
aU_Grad[7, 3] := (mR_ActuatorWeight[3, 3] * aU_Traj[7, 3]) + ((mB_Matrix[1, 3] * aLambda_Traj[8, 1]) + (mB_Matrix[2, 3] * aLambda_Traj[8, 2]) + (mB_Matrix[3, 3] * aLambda_Traj[8, 3]) + (mB_Matrix[4, 3] * aLambda_Traj[8, 4]) + (mB_Matrix[5, 3] * aLambda_Traj[8, 5]) + (mB_Matrix[6, 3] * aLambda_Traj[8, 6]) + (mB_Matrix[7, 3] * aLambda_Traj[8, 7]) + (mB_Matrix[8, 3] * aLambda_Traj[8, 8]));
aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_StepSize * aU_Grad[7, 3]);
aU_Grad[7, 4] := (mR_ActuatorWeight[4, 4] * aU_Traj[7, 4]) + ((mB_Matrix[1, 4] * aLambda_Traj[8, 1]) + (mB_Matrix[2, 4] * aLambda_Traj[8, 2]) + (mB_Matrix[3, 4] * aLambda_Traj[8, 3]) + (mB_Matrix[4, 4] * aLambda_Traj[8, 4]) + (mB_Matrix[5, 4] * aLambda_Traj[8, 5]) + (mB_Matrix[6, 4] * aLambda_Traj[8, 6]) + (mB_Matrix[7, 4] * aLambda_Traj[8, 7]) + (mB_Matrix[8, 4] * aLambda_Traj[8, 8]));
aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_StepSize * aU_Grad[7, 4]);
(* Stage k = 7 Physical Actuator Box Constraints Clamping *)
aU_Traj[7, 1] := LIMIT(-550.0, aU_Traj[7, 1], 550.0);   (* Input Dyno Motoring/Brake Torque [Nm] *)
aU_Traj[7, 2] := LIMIT(-2400.0, aU_Traj[7, 2], 2400.0); (* Left Axle Dyno Absorption Torque [Nm] *)
aU_Traj[7, 3] := LIMIT(-2400.0, aU_Traj[7, 3], 2400.0); (* Right Axle Dyno Absorption Torque [Nm] *)
aU_Traj[7, 4] := LIMIT(0.0, aU_Traj[7, 4], 35.0);       (* Main Line Electro-Hydraulic Pressure [bar] *)

(* --- STEP 3.4: OPTIMAL CONTROL EXTRACTION & DYNAMIC SLEW RATE LIMITING --- *)
(* u_opt = aU_Traj[0] applied to physical plant with acceleration & pressure ramp limits *)
rCmd_InputDyno_TorqueLimit_Nm := aU_Traj[0, 1];
rCmd_LeftAxleDyno_Torque_Nm := aU_Traj[0, 2];
rCmd_RightAxleDyno_Torque_Nm := aU_Traj[0, 3];

(* Hydraulic Pressure Slew Rate Limiter (rMaxHydPressureRamp_barps = 80.0 bar/s -> 0.080 bar/ms) *)
IF (aU_Traj[0, 4] > rCmd_MainLinePressure_bar + 0.080) THEN
    rCmd_MainLinePressure_bar := rCmd_MainLinePressure_bar + 0.080;
ELSIF (aU_Traj[0, 4] < rCmd_MainLinePressure_bar - 0.080) THEN
    rCmd_MainLinePressure_bar := rCmd_MainLinePressure_bar - 0.080;
ELSE
    rCmd_MainLinePressure_bar := aU_Traj[0, 4];
END_IF;
rCmd_MainPressureValve_PWM_pct := (rCmd_MainLinePressure_bar / 35.0) * 100.0;

(* ======================================================================================= *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                  *)
(* RIGOROUS AUTOMOTIVE TRANSMISSION / E-AXLE DYNAMIC END-OF-LINE SPIN TEST SEQUENCE        *)
(* ======================================================================================= *)

(* Global Heartbeat & State Timers Accumulation *)
tStateDwellTimer := tStateDwellTimer + T#1ms;
tStateTimeoutTimer := tStateTimeoutTimer + T#1ms;
udiExecutionScanCount := udiExecutionScanCount + 1;
IF (bSystemRunning) THEN
    rCycleElapsedTime_sec := rCycleElapsedTime_sec + 0.001;
END_IF;

(* Category 4 PL e Safety Immediate Preemption Check *)
IF (bSafetyInterlockTripped) AND (ePackML_CurrentState <> 16) THEN
    ePackML_CurrentState := 16;
    tStateDwellTimer := T#0ms;
    tStateTimeoutTimer := T#0ms;
END_IF;

CASE ePackML_CurrentState OF

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 0: EOL_INIT_STANDBY — CELL RESTING & INITIAL TRANSDUCER HEALTH VERIFICATION  *)
    (* ----------------------------------------------------------------------------------- *)
    0: (* EOL_INIT_STANDBY *)
        diCurrentPackMLState := 0;
        sPackMLStateName := 'EOL_INIT_STANDBY';
        rCycleProgress_pct := 0.0;
        bSystemRunning := FALSE;
        bSystemReady := (bMasterEnable AND (NOT bSafetyInterlockTripped) AND (NOT bSIF_EmergencyDump_Latched));
        bCycleComplete_PASS := FALSE;
        bCycleComplete_FAIL := FALSE;
        
        (* De-energize high-power actuators *)
        bCmd_InputDyno_Enable := FALSE;
        bCmd_LeftAxleDyno_Enable := FALSE;
        bCmd_RightAxleDyno_Enable := FALSE;
        rCmd_InputDyno_Speed_RPM := 0.0;
        rCmd_LeftAxleDyno_Speed_RPM := 0.0;
        rCmd_RightAxleDyno_Speed_RPM := 0.0;
        rCmd_MainLinePressure_bar := 0.0;
        bCmd_Clutch1_Engage_Solenoid := FALSE;
        bCmd_Clutch2_Engage_Solenoid := FALSE;
        bCmd_ParkLock_Actuate_Solenoid := FALSE;
        bCmd_OilScavengePump_Motor := FALSE;
        
        (* Start automatic spin test cycle upon valid production request *)
        IF (bProductionRunRequest AND bSystemReady) THEN
            bSystemRunning := TRUE;
            rCycleElapsedTime_sec := 0.0;
            ePackML_CurrentState := 1;
            tStateDwellTimer := T#0ms;
            tStateTimeoutTimer := T#0ms;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 1: PART_CLAMP_DOCK — PALLET CLAMPING & HYDRAULIC QUICK-DISCONNECT DOCKING     *)
    (* ----------------------------------------------------------------------------------- *)
    1: (* PART_CLAMP_DOCK *)
        diCurrentPackMLState := 1;
        sPackMLStateName := 'PART_CLAMP_DOCK';
        rCycleProgress_pct := 5.0;
        bCmd_Tooling_PalletClamp_Engage := TRUE;
        bCmd_Tooling_HydraulicCoupler_Dock := TRUE;
        bCmd_BlastShroud_ShotPin_Lock := TRUE;
        
        (* Verify mechanical pallet locking, hydraulic coupler pressure, and blast shroud *)
        IF (bTooling_PalletClamp_Locked AND (rTooling_HydraulicCouplerPress_bar > 45.0) AND
            bBlastShroud_Closed_ChA AND bBlastShroud_Closed_ChB AND
            bBlastShroud_ShotPin_Locked_ChA AND bBlastShroud_ShotPin_Locked_ChB) THEN
            IF (tStateDwellTimer >= T#1500ms) THEN
                ePackML_CurrentState := 2;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#8000ms) THEN
            ePackML_CurrentState := 16; (* Timeout trip *)
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 2: SPLINE_ENGAGE_VERIFY — HIGH-SPEED SPLINE ADVANCE WITH OSCILLATION ALIGNMENT*)
    (* ----------------------------------------------------------------------------------- *)
    2: (* SPLINE_ENGAGE_VERIFY *)
        diCurrentPackMLState := 2;
        sPackMLStateName := 'SPLINE_ENGAGE_VERIFY';
        rCycleProgress_pct := 10.0;
        bCmd_Tooling_Splines_Dock := TRUE;
        
        (* Apply low-speed dither oscillation (+/- 15 rpm) to facilitate spline tooth meshing *)
        bCmd_InputDyno_Enable := TRUE;
        IF ((udiExecutionScanCount MOD 200) < 100) THEN
            rCmd_InputDyno_Speed_RPM := 15.0;
        ELSE
            rCmd_InputDyno_Speed_RPM := -15.0;
        END_IF;
        
        IF (bTooling_InputSpline_Docked AND bTooling_LeftAxleSpline_Docked AND bTooling_RightAxleSpline_Docked) THEN
            rCmd_InputDyno_Speed_RPM := 0.0;
            IF (tStateDwellTimer >= T#1200ms) THEN
                ePackML_CurrentState := 3;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#10000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 3: OIL_PREFILL_FLUSH — TRANSMISSION SUMP PRE-FILL & OIL TEMPERATURE TARGET    *)
    (* ----------------------------------------------------------------------------------- *)
    3: (* OIL_PREFILL_FLUSH *)
        diCurrentPackMLState := 3;
        sPackMLStateName := 'OIL_PREFILL_FLUSH';
        rCycleProgress_pct := 18.0;
        bCmd_OilScavengePump_Motor := TRUE;
        rCmd_MainLinePressure_bar := 6.0; (* Low flushing pressure *)
        
        (* Check sump oil temperature within recipe stabilization band +/- 0.5 C *)
        IF (ABS(rVoted_OilTemp_Sump_degC - rRecipe_TargetOilTemp_degC) <= rRecipe_OilTempTolerance_degC) AND
           (rOilCond_FlowRate_lpm >= 15.0) AND (rOilCond_FilterDiffPress_bar <= 2.5) THEN
            IF (tStateDwellTimer >= T#2500ms) THEN
                ePackML_CurrentState := 4;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#15000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 4: LOW_SPEED_BREAKIN — 500 RPM WARM-UP SPIN & BASELINE DRAG TORQUE CHECK     *)
    (* ----------------------------------------------------------------------------------- *)
    4: (* LOW_SPEED_BREAKIN *)
        diCurrentPackMLState := 4;
        sPackMLStateName := 'LOW_SPEED_BREAKIN';
        rCycleProgress_pct := 25.0;
        bCmd_InputDyno_Enable := TRUE;
        bCmd_LeftAxleDyno_Enable := TRUE;
        bCmd_RightAxleDyno_Enable := TRUE;
        rCmd_InputDyno_Speed_RPM := 500.0;
        rCmd_LeftAxleDyno_Speed_RPM := 125.0;
        rCmd_RightAxleDyno_Speed_RPM := 125.0;
        rCmd_MainLinePressure_bar := 12.0;
        bCmd_Clutch1_Engage_Solenoid := TRUE;
        
        IF (ABS(rVoted_InputShaftSpeed_RPM - 500.0) <= 25.0) AND (tStateDwellTimer >= T#3000ms) THEN
            (* Confirm baseline spin drag torque is within normal limits (< 25 Nm) *)
            IF (ABS(rVoted_Dyno1_LeftTorque_Nm + rVoted_Dyno2_RightTorque_Nm) < 25.0) THEN
                ePackML_CurrentState := 5;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            ELSE
                ePackML_CurrentState := 16; (* Excessive drag at low speed *)
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#10000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 5: LINE_PRESS_CALIBRATION — ELECTRO-PROPORTIONAL VALVE SWEEP (5..25 bar)      *)
    (* ----------------------------------------------------------------------------------- *)
    5: (* LINE_PRESS_CALIBRATION *)
        diCurrentPackMLState := 5;
        sPackMLStateName := 'LINE_PRESS_CALIBRATION';
        rCycleProgress_pct := 32.0;
        
        (* Sweep main line hydraulic pressure from 5.0 to 25.0 bar *)
        rCmd_MainLinePressure_bar := 5.0 + (DINT_TO_REAL(TIME_TO_DINT(tStateDwellTimer)) / 3000.0) * 20.0;
        rCmd_MainLinePressure_bar := LIMIT(5.0, rCmd_MainLinePressure_bar, 25.0);
        
        IF (tStateDwellTimer >= T#3500ms) THEN
            IF (rVoted_MainLinePress_bar >= 23.5) AND (rVoted_MainLinePress_bar <= 26.5) THEN
                rCmd_MainLinePressure_bar := 16.0; (* Hold steady for shifting *)
                diShiftSequenceIndex := 1;
                ePackML_CurrentState := 6;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            ELSE
                ePackML_CurrentState := 16; (* Pressure calibration failed *)
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#8000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 6: SHIFT_FORK_GEAR_1_4 — SYNCHRONIZER SHIFT FORCE TEST FOR GEARS 1, 2, 3, 4   *)
    (* ----------------------------------------------------------------------------------- *)
    6: (* SHIFT_FORK_GEAR_1_4 *)
        diCurrentPackMLState := 6;
        sPackMLStateName := 'SHIFT_FORK_GEAR_1_4';
        rCycleProgress_pct := 40.0;
        rCmd_InputDyno_Speed_RPM := 800.0;
        
        CASE diShiftSequenceIndex OF
            1: (* Test Gear 1 (Fork 1 Forward) *)
                diActiveTestingGear := 1;
                bCmd_ShiftFork1_DirForward := TRUE;
                rCmd_ShiftFork1_PWM_pct := 65.0;
                IF (rForkPos_LVDT_Fork1_mm >= 8.5) AND (tStateDwellTimer >= T#800ms) THEN
                    bCmd_ShiftFork1_DirForward := FALSE;
                    rCmd_ShiftFork1_PWM_pct := 0.0;
                    diShiftSequenceIndex := 2;
                    tStateDwellTimer := T#0ms;
                END_IF;
                
            2: (* Test Gear 2 (Fork 2 Forward) *)
                diActiveTestingGear := 2;
                bCmd_ShiftFork2_DirForward := TRUE;
                rCmd_ShiftFork2_PWM_pct := 65.0;
                IF (rForkPos_LVDT_Fork2_mm >= 8.5) AND (tStateDwellTimer >= T#800ms) THEN
                    bCmd_ShiftFork2_DirForward := FALSE;
                    rCmd_ShiftFork2_PWM_pct := 0.0;
                    diShiftSequenceIndex := 3;
                    tStateDwellTimer := T#0ms;
                END_IF;
                
            3: (* Test Gear 3 (Fork 1 Reverse) *)
                diActiveTestingGear := 3;
                bCmd_ShiftFork1_DirReverse := TRUE;
                rCmd_ShiftFork1_PWM_pct := 65.0;
                IF (rForkPos_LVDT_Fork1_mm <= -8.5) AND (tStateDwellTimer >= T#800ms) THEN
                    bCmd_ShiftFork1_DirReverse := FALSE;
                    rCmd_ShiftFork1_PWM_pct := 0.0;
                    diShiftSequenceIndex := 4;
                    tStateDwellTimer := T#0ms;
                END_IF;
                
            4: (* Test Gear 4 (Fork 2 Reverse) *)
                diActiveTestingGear := 4;
                bCmd_ShiftFork2_DirReverse := TRUE;
                rCmd_ShiftFork2_PWM_pct := 65.0;
                IF (rForkPos_LVDT_Fork2_mm <= -8.5) AND (tStateDwellTimer >= T#800ms) THEN
                    bCmd_ShiftFork2_DirReverse := FALSE;
                    rCmd_ShiftFork2_PWM_pct := 0.0;
                    diShiftSequenceIndex := 5;
                    ePackML_CurrentState := 7;
                    tStateDwellTimer := T#0ms;
                    tStateTimeoutTimer := T#0ms;
                END_IF;
        END_CASE;
        
        IF (tStateTimeoutTimer >= T#15000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 7: SHIFT_FORK_GEAR_5_R — SYNCHRONIZER SHIFT FORCE TEST FOR GEARS 5, 6, 7, REV *)
    (* ----------------------------------------------------------------------------------- *)
    7: (* SHIFT_FORK_GEAR_5_R *)
        diCurrentPackMLState := 7;
        sPackMLStateName := 'SHIFT_FORK_GEAR_5_R';
        rCycleProgress_pct := 48.0;
        
        CASE diShiftSequenceIndex OF
            5: (* Test Gear 5 (Fork 3 Forward) *)
                diActiveTestingGear := 5;
                bCmd_ShiftFork3_DirForward := TRUE;
                rCmd_ShiftFork3_PWM_pct := 65.0;
                IF (rForkPos_LVDT_Fork3_mm >= 8.5) AND (tStateDwellTimer >= T#800ms) THEN
                    bCmd_ShiftFork3_DirForward := FALSE;
                    rCmd_ShiftFork3_PWM_pct := 0.0;
                    diShiftSequenceIndex := 6;
                    tStateDwellTimer := T#0ms;
                END_IF;
                
            6: (* Test Gear 6 (Fork 4 Forward) *)
                diActiveTestingGear := 6;
                bCmd_ShiftFork4_DirForward := TRUE;
                rCmd_ShiftFork4_PWM_pct := 65.0;
                IF (rForkPos_LVDT_Fork4_mm >= 8.5) AND (tStateDwellTimer >= T#800ms) THEN
                    bCmd_ShiftFork4_DirForward := FALSE;
                    rCmd_ShiftFork4_PWM_pct := 0.0;
                    diShiftSequenceIndex := 7;
                    tStateDwellTimer := T#0ms;
                END_IF;
                
            7: (* Test Gear 7 (Fork 3 Reverse) *)
                diActiveTestingGear := 7;
                bCmd_ShiftFork3_DirReverse := TRUE;
                rCmd_ShiftFork3_PWM_pct := 65.0;
                IF (rForkPos_LVDT_Fork3_mm <= -8.5) AND (tStateDwellTimer >= T#800ms) THEN
                    bCmd_ShiftFork3_DirReverse := FALSE;
                    rCmd_ShiftFork3_PWM_pct := 0.0;
                    diShiftSequenceIndex := 8;
                    tStateDwellTimer := T#0ms;
                END_IF;
                
            8: (* Test Gear Reverse (Fork 4 Reverse) *)
                diActiveTestingGear := 8;
                bCmd_ShiftFork4_DirReverse := TRUE;
                rCmd_ShiftFork4_PWM_pct := 65.0;
                IF (rForkPos_LVDT_Fork4_mm <= -8.5) AND (tStateDwellTimer >= T#800ms) THEN
                    bCmd_ShiftFork4_DirReverse := FALSE;
                    rCmd_ShiftFork4_PWM_pct := 0.0;
                    diShiftSequenceIndex := 0;
                    ePackML_CurrentState := 8;
                    tStateDwellTimer := T#0ms;
                    tStateTimeoutTimer := T#0ms;
                END_IF;
        END_CASE;
        
        IF (tStateTimeoutTimer >= T#15000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 8: HIGH_SPEED_DIFF_SPIN — RAMP TO 15,000 RPM INPUT & HIGH-SPEED DWELL         *)
    (* ----------------------------------------------------------------------------------- *)
    8: (* HIGH_SPEED_DIFF_SPIN *)
        diCurrentPackMLState := 8;
        sPackMLStateName := 'HIGH_SPEED_DIFF_SPIN';
        rCycleProgress_pct := 58.0;
        diActiveTestingGear := 4; (* 4th Direct Gear for High-Speed Run *)
        bCmd_Clutch2_Engage_Solenoid := TRUE;
        
        (* Acceleration Ramp Rate: 4500 rpm/s -> 4.5 rpm/ms *)
        IF (rCmd_InputDyno_Speed_RPM < rRecipe_MaxInputSpeed_RPM) THEN
            rCmd_InputDyno_Speed_RPM := rCmd_InputDyno_Speed_RPM + 4.5;
        ELSE
            rCmd_InputDyno_Speed_RPM := rRecipe_MaxInputSpeed_RPM;
        END_IF;
        
        (* Set Axle Dyno Speed matching the overall ratio *)
        rCmd_LeftAxleDyno_Speed_RPM := rCmd_InputDyno_Speed_RPM / (rRecipe_GearRatio_G4 * rRecipe_FinalDriveRatio);
        rCmd_RightAxleDyno_Speed_RPM := rCmd_LeftAxleDyno_Speed_RPM;
        
        (* Dwell at 15,000 rpm for 3.0 seconds *)
        IF (rVoted_InputShaftSpeed_RPM >= (rRecipe_MaxInputSpeed_RPM - 150.0)) THEN
            IF (tStateDwellTimer >= T#3000ms) THEN
                ePackML_CurrentState := 9;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#12000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 9: ACOUSTIC_ORDER_CAPTURE — GEAR WHINE VIBRATION HARMONIC SPECTRUM ANALYSIS   *)
    (* ----------------------------------------------------------------------------------- *)
    9: (* ACOUSTIC_ORDER_CAPTURE *)
        diCurrentPackMLState := 9;
        sPackMLStateName := 'ACOUSTIC_ORDER_CAPTURE';
        rCycleProgress_pct := 66.0;
        
        (* Maintain 15,000 rpm steady-state while FFT filter settles *)
        rCmd_InputDyno_Speed_RPM := rRecipe_MaxInputSpeed_RPM;
        
        IF (tStateDwellTimer >= T#2000ms) THEN
            (* Verify wideband casing vibration and 3rd harmonic gear mesh energy *)
            IF (rObs_GearboxCasing_OverallVibRMS_g <= rRecipe_MaxVibRMS_g) AND
               (rObs_GearMesh_Order3_Energy_gRMS <= 3.8) THEN
                (* Decelerate input down to 500 rpm for park lock test *)
                rCmd_InputDyno_Speed_RPM := 500.0;
                ePackML_CurrentState := 10;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            ELSE
                ePackML_CurrentState := 16; (* Acoustic rejection *)
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#6000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 10: PARK_LOCK_RATCHET_TEST — LOW-SPEED PAWL RATCHET ENGAGEMENT SOUND TEST     *)
    (* ----------------------------------------------------------------------------------- *)
    10: (* PARK_LOCK_RATCHET_TEST *)
        diCurrentPackMLState := 10;
        sPackMLStateName := 'PARK_LOCK_RATCHET_TEST';
        rCycleProgress_pct := 72.0;
        rCmd_InputDyno_Speed_RPM := 60.0; (* Very low speed ratchet spin *)
        bParkLock_RatchetActive := TRUE;
        
        (* Actuate park lock solenoid *)
        IF (tStateDwellTimer >= T#500ms) THEN
            bCmd_ParkLock_Actuate_Solenoid := TRUE;
            tParkLock_EngagementTimer := tParkLock_EngagementTimer + T#1ms;
        END_IF;
        
        (* Detect tooth index clicking peaks *)
        IF (ABS(rVoted_Dyno1_LeftTorque_Nm) > 80.0) THEN
            rParkLock_PeakToothSlipTorque_Nm := MAX(rParkLock_PeakToothSlipTorque_Nm, ABS(rVoted_Dyno1_LeftTorque_Nm));
            diParkLock_RatchetClickCount := diParkLock_RatchetClickCount + 1;
        END_IF;
        
        IF (tStateDwellTimer >= T#2500ms) THEN
            bParkLock_RatchetActive := FALSE;
            rCmd_InputDyno_Speed_RPM := 0.0;
            ePackML_CurrentState := 11;
            tStateDwellTimer := T#0ms;
            tStateTimeoutTimer := T#0ms;
        ELSIF (tStateTimeoutTimer >= T#6000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 11: PARK_LOCK_HOLDING_TEST — STATIC BI-DIRECTIONAL 1,500 NM TORQUE HOLD TEST  *)
    (* ----------------------------------------------------------------------------------- *)
    11: (* PARK_LOCK_HOLDING_TEST *)
        diCurrentPackMLState := 11;
        sPackMLStateName := 'PARK_LOCK_HOLDING_TEST';
        rCycleProgress_pct := 79.0;
        bParkLock_HoldingActive := TRUE;
        rCmd_InputDyno_Speed_RPM := 0.0;
        
        (* Ramp Axle Dyno Torque up to 1,500 Nm *)
        IF (tStateDwellTimer < T#2000ms) THEN
            rCmd_LeftAxleDyno_Torque_Nm := (DINT_TO_REAL(TIME_TO_DINT(tStateDwellTimer)) / 2000.0) * rRecipe_MinParkHoldTorque_Nm;
            rCmd_RightAxleDyno_Torque_Nm := rCmd_LeftAxleDyno_Torque_Nm;
        ELSE
            rCmd_LeftAxleDyno_Torque_Nm := rRecipe_MinParkHoldTorque_Nm;
            rCmd_RightAxleDyno_Torque_Nm := rRecipe_MinParkHoldTorque_Nm;
        END_IF;
        
        rObs_ParkLock_HoldingTorque_Nm := ABS(rVoted_Dyno1_LeftTorque_Nm) + ABS(rVoted_Dyno2_RightTorque_Nm);
        rObs_ParkLock_DeflectionAngle_deg := rParkLock_AngleDeflection_deg;
        
        IF (tStateDwellTimer >= T#3500ms) THEN
            (* Check pawl held torque with slip angle <= 0.50 deg *)
            IF (rObs_ParkLock_DeflectionAngle_deg <= rRecipe_MaxParkSlipAngle_deg) AND
               (rObs_ParkLock_HoldingTorque_Nm >= (rRecipe_MinParkHoldTorque_Nm * 0.95)) THEN
                rCmd_LeftAxleDyno_Torque_Nm := 0.0;
                rCmd_RightAxleDyno_Torque_Nm := 0.0;
                bCmd_ParkLock_Actuate_Solenoid := FALSE; (* Disengage park pawl *)
                bParkLock_HoldingActive := FALSE;
                ePackML_CurrentState := 12;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            ELSE
                ePackML_CurrentState := 16; (* Park lock slippage failure *)
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#8000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 12: DIFF_TORQUE_BIAS_SPLIT — DIFFERENTIAL SPEED & TORQUE ASYMMETRY TEST       *)
    (* ----------------------------------------------------------------------------------- *)
    12: (* DIFF_TORQUE_BIAS_SPLIT *)
        diCurrentPackMLState := 12;
        sPackMLStateName := 'DIFF_TORQUE_BIAS_SPLIT';
        rCycleProgress_pct := 85.0;
        rCmd_InputDyno_Speed_RPM := 1500.0;
        diActiveTestingGear := 2;
        bCmd_Clutch2_Engage_Solenoid := TRUE;
        
        (* Impose 200 rpm speed differential between Left and Right axle dynos *)
        rCmd_LeftAxleDyno_Speed_RPM := 350.0;
        rCmd_RightAxleDyno_Speed_RPM := 150.0;
        
        IF (tStateDwellTimer >= T#2500ms) THEN
            IF (rObs_Differential_TorqueBiasRatio >= 1.05) AND (rObs_Differential_TorqueBiasRatio <= 3.20) THEN
                ePackML_CurrentState := 13;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            ELSE
                ePackML_CurrentState := 16; (* Differential TBR out of spec *)
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#7000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 13: COAST_DOWN_DRAG_TEST — SPINDLE COAST-DOWN & PARASITIC DRAG EVALUATION    *)
    (* ----------------------------------------------------------------------------------- *)
    13: (* COAST_DOWN_DRAG_TEST *)
        diCurrentPackMLState := 13;
        sPackMLStateName := 'COAST_DOWN_DRAG_TEST';
        rCycleProgress_pct := 90.0;
        
        (* Disable motoring torque on all drives and monitor deceleration *)
        bCmd_InputDyno_Enable := FALSE;
        bCmd_LeftAxleDyno_Enable := FALSE;
        bCmd_RightAxleDyno_Enable := FALSE;
        
        IF (tStateDwellTimer = T#1ms) THEN
            rCoastDownStartSpeed_RPM := rVoted_InputShaftSpeed_RPM;
            tCoastDownStartTime := tStateDwellTimer;
        END_IF;
        
        (* Calculate observed parasitic drag torque from deceleration rate *)
        IF (tStateDwellTimer >= T#3000ms) THEN
            rObs_TransmissionDragTorque_Nm := 0.085 * ((rCoastDownStartSpeed_RPM - rVoted_InputShaftSpeed_RPM) / 3.0) * 0.10472;
            IF (rObs_TransmissionDragTorque_Nm <= 14.5) THEN
                ePackML_CurrentState := 14;
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            ELSE
                ePackML_CurrentState := 16; (* Excessive mechanical churn/drag *)
            END_IF;
        ELSIF (tStateTimeoutTimer >= T#8000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 14: OIL_SCAVENGE_DRAIN — OIL EVACUATION & HYDRAULIC LINE SCAVENGE             *)
    (* ----------------------------------------------------------------------------------- *)
    14: (* OIL_SCAVENGE_DRAIN *)
        diCurrentPackMLState := 14;
        sPackMLStateName := 'OIL_SCAVENGE_DRAIN';
        rCycleProgress_pct := 95.0;
        rCmd_MainLinePressure_bar := 0.0;
        bCmd_OilScavengePump_Motor := TRUE;
        
        IF (tStateDwellTimer >= T#3000ms) THEN
            bCmd_OilScavengePump_Motor := FALSE;
            ePackML_CurrentState := 15;
            tStateDwellTimer := T#0ms;
            tStateTimeoutTimer := T#0ms;
        ELSIF (tStateTimeoutTimer >= T#7000ms) THEN
            ePackML_CurrentState := 16;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 15: TOOLING_UNLOCK_OUTFEED — RETRACT SPLINES, UNCLAMP & CYCLE PASS COMPLETE   *)
    (* ----------------------------------------------------------------------------------- *)
    15: (* TOOLING_UNLOCK_OUTFEED *)
        diCurrentPackMLState := 15;
        sPackMLStateName := 'TOOLING_UNLOCK_OUTFEED';
        rCycleProgress_pct := 100.0;
        bSystemRunning := FALSE;
        bCycleComplete_PASS := TRUE;
        bCycleComplete_FAIL := FALSE;
        
        (* Unlock and retract tooling elements *)
        bCmd_Tooling_Splines_Dock := FALSE;
        bCmd_Tooling_HydraulicCoupler_Dock := FALSE;
        bCmd_Tooling_PalletClamp_Engage := FALSE;
        bCmd_BlastShroud_ShotPin_Lock := FALSE;
        
        IF (tStateDwellTimer >= T#2000ms) THEN
            IF (NOT bProductionRunRequest) THEN
                ePackML_CurrentState := 0; (* Return to standby *)
                tStateDwellTimer := T#0ms;
                tStateTimeoutTimer := T#0ms;
            END_IF;
        END_IF;

    (* ----------------------------------------------------------------------------------- *)
    (* STAGE 16: SAFE_ABORT_BREACH_TRIP — ISO 13849-1 CATEGORY 4 PL e FAST REGEN BRAKING   *)
    (* ----------------------------------------------------------------------------------- *)
    16: (* SAFE_ABORT_BREACH_TRIP *)
        diCurrentPackMLState := 16;
        sPackMLStateName := 'SAFE_ABORT_BREACH_TRIP';
        bSystemRunning := FALSE;
        bCycleComplete_PASS := FALSE;
        bCycleComplete_FAIL := TRUE;
        
        (* Emergency Actuator Depletion & Dynamic Braking Chopper *)
        bCmd_InputDyno_Enable := FALSE;
        bCmd_LeftAxleDyno_Enable := FALSE;
        bCmd_RightAxleDyno_Enable := FALSE;
        rCmd_InputDyno_Speed_RPM := 0.0;
        rCmd_LeftAxleDyno_Speed_RPM := 0.0;
        rCmd_RightAxleDyno_Speed_RPM := 0.0;
        bCmd_RegenBrake_ChopperDump := TRUE;
        rCmd_MainLinePressure_bar := 0.0;
        rCmd_MainPressureValve_PWM_pct := 0.0;
        bCmd_Clutch1_Engage_Solenoid := FALSE;
        bCmd_Clutch2_Engage_Solenoid := FALSE;
        bCmd_OilHeater_Contactor := FALSE;
        bCmd_OilScavengePump_Motor := FALSE;
        bSIF_EmergencyDump_Latched := TRUE;
        
        (* Acknowledge and Reset Sequence *)
        IF (bResetSystem AND bAckAlarms AND (rVoted_InputShaftSpeed_RPM < 10.0)) THEN
            bSIF_EmergencyDump_Latched := FALSE;
            bCmd_RegenBrake_ChopperDump := FALSE;
            bSafetyInterlockTripped := FALSE;
            ePackML_CurrentState := 0; (* Return to Standby *)
            tStateDwellTimer := T#0ms;
            tStateTimeoutTimer := T#0ms;
        END_IF;
END_CASE;

(* ======================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE   *)
(* ESCALATION HIERARCHY: LOW (DIAGNOSTIC) -> MEDIUM -> HIGH -> CRITICAL EMERGENCY TRIP     *)
(* ======================================================================================= *)

(* --- 5.1: GEARBOX CASING HIGH-FREQUENCY VIBRATION ALARM LEVEL MONITORING --- *)
(* HH Trip: rObs_GearboxCasing_OverallVibRMS_g > 5.5 g RMS with 0.40 g Hysteresis *)
IF (rObs_GearboxCasing_OverallVibRMS_g > 5.50) THEN
    tTimer_Debounce_Vib_HH := tTimer_Debounce_Vib_HH + T#1ms;
    IF (tTimer_Debounce_Vib_HH >= T#50ms) THEN
        bTrip_HH_CasingVibration := TRUE;
        bSafetyInterlockTripped := TRUE;
    END_IF;
ELSIF (rObs_GearboxCasing_OverallVibRMS_g < 5.10) AND bAckAlarms THEN
    tTimer_Debounce_Vib_HH := T#0ms;
    bTrip_HH_CasingVibration := FALSE;
END_IF;

(* H Warning: rObs_GearboxCasing_OverallVibRMS_g > 4.5 g RMS with 0.35 g Hysteresis *)
IF (rObs_GearboxCasing_OverallVibRMS_g > 4.50) THEN
    tTimer_Debounce_Vib_H := tTimer_Debounce_Vib_H + T#1ms;
    IF (tTimer_Debounce_Vib_H >= T#150ms) THEN
        bWarn_H_CasingVibration := TRUE;
    END_IF;
ELSIF (rObs_GearboxCasing_OverallVibRMS_g < 4.15) AND bAckAlarms THEN
    tTimer_Debounce_Vib_H := T#0ms;
    bWarn_H_CasingVibration := FALSE;
END_IF;

(* --- 5.2: SYNCHRONIZER ENGAGEMENT RESISTANCE FORCE MONITORING --- *)
(* HH Trip: aX_StateEstimate[7] > 1.50 kN with 0.15 kN Hysteresis *)
IF (aX_StateEstimate[7] > 1.50) THEN
    tTimer_Debounce_Shift_HH := tTimer_Debounce_Shift_HH + T#1ms;
    IF (tTimer_Debounce_Shift_HH >= T#30ms) THEN
        bTrip_HH_ShiftForce := TRUE;
        bSafetyInterlockTripped := TRUE;
    END_IF;
ELSIF (aX_StateEstimate[7] < 1.35) AND bAckAlarms THEN
    tTimer_Debounce_Shift_HH := T#0ms;
    bTrip_HH_ShiftForce := FALSE;
END_IF;

(* H Warning: aX_StateEstimate[7] > 1.20 kN with 0.10 kN Hysteresis *)
IF (aX_StateEstimate[7] > 1.20) THEN
    tTimer_Debounce_Shift_H := tTimer_Debounce_Shift_H + T#1ms;
    IF (tTimer_Debounce_Shift_H >= T#80ms) THEN
        bWarn_H_ShiftForce := TRUE;
    END_IF;
ELSIF (aX_StateEstimate[7] < 1.10) AND bAckAlarms THEN
    tTimer_Debounce_Shift_H := T#0ms;
    bWarn_H_ShiftForce := FALSE;
END_IF;

(* --- 5.3: TRANSMISSION SUMP OIL TEMPERATURE MULTI-TIER ALARMS --- *)
(* HH Trip Overheat: rVoted_OilTemp_Sump_degC > 105.0 C with 2.0 C Hysteresis *)
IF (rVoted_OilTemp_Sump_degC > 105.0) THEN
    tTimer_Debounce_Oil_HH := tTimer_Debounce_Oil_HH + T#1ms;
    IF (tTimer_Debounce_Oil_HH >= T#200ms) THEN
        bTrip_HH_OilOverheat := TRUE;
        bSafetyInterlockTripped := TRUE;
    END_IF;
ELSIF (rVoted_OilTemp_Sump_degC < 103.0) AND bAckAlarms THEN
    tTimer_Debounce_Oil_HH := T#0ms;
    bTrip_HH_OilOverheat := FALSE;
END_IF;

(* H Warning Overtemp: rVoted_OilTemp_Sump_degC > 95.0 C with 1.5 C Hysteresis *)
IF (rVoted_OilTemp_Sump_degC > 95.0) THEN
    tTimer_Debounce_Oil_H := tTimer_Debounce_Oil_H + T#1ms;
    IF (tTimer_Debounce_Oil_H >= T#500ms) THEN
        bWarn_H_OilOverheat := TRUE;
    END_IF;
ELSIF (rVoted_OilTemp_Sump_degC < 93.5) AND bAckAlarms THEN
    tTimer_Debounce_Oil_H := T#0ms;
    bWarn_H_OilOverheat := FALSE;
END_IF;

(* L Warning Under-temp: rVoted_OilTemp_Sump_degC < 70.0 C with 1.5 C Hysteresis *)
IF (rVoted_OilTemp_Sump_degC < 70.0) AND bSystemRunning THEN
    bWarn_L_OilUnderTemp := TRUE;
ELSIF (rVoted_OilTemp_Sump_degC > 71.5) AND bAckAlarms THEN
    bWarn_L_OilUnderTemp := FALSE;
END_IF;

(* LL Trip Under-temp: rVoted_OilTemp_Sump_degC < 40.0 C *)
IF (rVoted_OilTemp_Sump_degC < 40.0) AND bSystemRunning AND (ePackML_CurrentState >= 4) THEN
    bTrip_LL_OilUnderTemp := TRUE;
    bSafetyInterlockTripped := TRUE;
ELSIF (rVoted_OilTemp_Sump_degC > 45.0) AND bAckAlarms THEN
    bTrip_LL_OilUnderTemp := FALSE;
END_IF;

(* --- 5.4: MAIN LINE HYDRAULIC PRESSURE MULTI-TIER ALARMS --- *)
(* HH Trip Overpressure: rVoted_MainLinePress_bar > 34.0 bar *)
IF (rVoted_MainLinePress_bar > 34.0) THEN
    bTrip_HH_LinePressure := TRUE;
    bSafetyInterlockTripped := TRUE;
ELSIF (rVoted_MainLinePress_bar < 32.5) AND bAckAlarms THEN
    bTrip_HH_LinePressure := FALSE;
END_IF;

(* H Warning High Pressure: rVoted_MainLinePress_bar > 28.0 bar *)
IF (rVoted_MainLinePress_bar > 28.0) THEN
    bWarn_H_LinePressure := TRUE;
ELSIF (rVoted_MainLinePress_bar < 27.0) AND bAckAlarms THEN
    bWarn_H_LinePressure := FALSE;
END_IF;

(* L Warning Low Pressure: rVoted_MainLinePress_bar < 12.0 bar *)
IF (rVoted_MainLinePress_bar < 12.0) AND (ePackML_CurrentState >= 5) AND (ePackML_CurrentState <= 13) THEN
    tTimer_Debounce_Press_L := tTimer_Debounce_Press_L + T#1ms;
    IF (tTimer_Debounce_Press_L >= T#100ms) THEN
        bWarn_L_LinePressure := TRUE;
    END_IF;
ELSIF (rVoted_MainLinePress_bar > 13.0) AND bAckAlarms THEN
    tTimer_Debounce_Press_L := T#0ms;
    bWarn_L_LinePressure := FALSE;
END_IF;

(* LL Trip Pressure Loss: rVoted_MainLinePress_bar < 8.0 bar *)
IF (rVoted_MainLinePress_bar < 8.0) AND (ePackML_CurrentState >= 5) AND (ePackML_CurrentState <= 13) THEN
    tTimer_Debounce_Press_LL := tTimer_Debounce_Press_LL + T#1ms;
    IF (tTimer_Debounce_Press_LL >= T#40ms) THEN
        bTrip_LL_LinePressure := TRUE;
        bSafetyInterlockTripped := TRUE;
    END_IF;
ELSIF (rVoted_MainLinePress_bar > 9.5) AND bAckAlarms THEN
    tTimer_Debounce_Press_LL := T#0ms;
    bTrip_LL_LinePressure := FALSE;
END_IF;

(* --- 5.5: SPECIALIZED CRITICAL POWERTRAIN SPIN TEST TRIPS --- *)
(* Park Lock Pawl Angular Slip Breach *)
IF (bParkLock_HoldingActive) AND (rObs_ParkLock_DeflectionAngle_deg > rRecipe_MaxParkSlipAngle_deg) THEN
    bTrip_ParkLockSlip := TRUE;
    bSafetyInterlockTripped := TRUE;
ELSIF bAckAlarms THEN
    bTrip_ParkLockSlip := FALSE;
END_IF;

(* Dynamometer Torque Tracking Deviation Breach *)
IF (bCmd_LeftAxleDyno_Enable) AND (ABS(rCmd_LeftAxleDyno_Torque_Nm - rVoted_Dyno1_LeftTorque_Nm) > 50.0) THEN
    bTrip_TorqueDiscrepancy := TRUE;
    bSafetyInterlockTripped := TRUE;
ELSIF bAckAlarms THEN
    bTrip_TorqueDiscrepancy := FALSE;
END_IF;

(* High-Speed Containment Shroud Open During High-Speed Spin Trip *)
IF ((NOT bBlastShroud_Closed_ChA) OR (NOT bBlastShroud_Closed_ChB)) AND (rVoted_InputShaftSpeed_RPM > 50.0) THEN
    bTrip_HighSpeedShroudBreach := TRUE;
    bSafetyInterlockTripped := TRUE;
ELSIF bAckAlarms THEN
    bTrip_HighSpeedShroudBreach := FALSE;
END_IF;

(* ======================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS  *)
(* HIGH-SPEED STEEL BLAST CONTAINMENT, DUAL SHOT-PINS, DUAL STO, & REGEN BRAKE CROWBAR DUMP*)
(* ======================================================================================= *)

(* 6.1: Dual-Channel Blast Shroud Closed Monitoring with Discrepancy Detection *)
IF (bBlastShroud_Closed_ChA XOR bBlastShroud_Closed_ChB) THEN
    tTimer_ShroudDiscrepancy := tTimer_ShroudDiscrepancy + T#1ms;
    IF (tTimer_ShroudDiscrepancy >= T#100ms) THEN
        bSIF_DualChannelShroud_OK := FALSE;
        bSafetyInterlockTripped := TRUE;
    END_IF;
ELSE
    tTimer_ShroudDiscrepancy := T#0ms;
    bSIF_DualChannelShroud_OK := (bBlastShroud_Closed_ChA AND bBlastShroud_Closed_ChB);
END_IF;

(* 6.2: Dual-Channel Locking Shot-Pin Monitoring with Discrepancy Detection *)
IF (bBlastShroud_ShotPin_Locked_ChA XOR bBlastShroud_ShotPin_Locked_ChB) THEN
    tTimer_ShotPinDiscrepancy := tTimer_ShotPinDiscrepancy + T#1ms;
    IF (tTimer_ShotPinDiscrepancy >= T#100ms) THEN
        bSIF_DualChannelShotPin_OK := FALSE;
        bSafetyInterlockTripped := TRUE;
    END_IF;
ELSE
    tTimer_ShotPinDiscrepancy := T#0ms;
    bSIF_DualChannelShotPin_OK := (bBlastShroud_ShotPin_Locked_ChA AND bBlastShroud_ShotPin_Locked_ChB);
END_IF;

(* 6.3: Dual-Channel Regenerative Inverter Safe Torque Off (STO) Feedback Monitoring *)
bSIF_DualChannelSTO_OK := (bDynoDrive_STO_Feedback_ChA AND bDynoDrive_STO_Feedback_ChB);
IF (NOT bSIF_DualChannelSTO_OK) AND (ePackML_CurrentState >= 4) THEN
    bSafetyInterlockTripped := TRUE;
END_IF;

(* 6.4: Cell Emergency Stop Circuit Status Verification (Active-Low In Field) *)
IF (NOT bEmergencyStopCircuit) THEN
    bSafetyInterlockTripped := TRUE;
    bSIF_EmergencyDump_Latched := TRUE;
    bCmd_RegenBrake_ChopperDump := TRUE;
END_IF;

(* 6.5: Master PL e Safety Permit & Fail-Safe Emergency Dynamic Braking Latch *)
IF (bSafetyInterlockTripped OR bSIF_EmergencyDump_Latched) THEN
    (* Immediately disable motoring permits and force zero torque *)
    bCmd_InputDyno_Enable := FALSE;
    bCmd_LeftAxleDyno_Enable := FALSE;
    bCmd_RightAxleDyno_Enable := FALSE;
    rCmd_InputDyno_Speed_RPM := 0.0;
    rCmd_LeftAxleDyno_Speed_RPM := 0.0;
    rCmd_RightAxleDyno_Speed_RPM := 0.0;
    rCmd_MainLinePressure_bar := 0.0;
    rCmd_MainPressureValve_PWM_pct := 0.0;
    bCmd_RegenBrake_ChopperDump := TRUE; (* Dump DC bus energy into braking resistors *)
END_IF;

(* ======================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS        *)
(* SCADA / MES TELEMETRY REGISTERS (dwStatusWord1..4, dwAlarmWord1..8) & ONLINE WELFORD CPK*)
(* ======================================================================================= *)

(* --- SECTION 7.1: STATUS REGISTER 1 (CELL LIFECYCLE & PACKML STATE) --- *)
dwStatusWord1 := 16#00000000;
IF bSystemRunning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF; (* Bit 0: System currently in automatic test execution *)
IF bSystemReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF; (* Bit 1: Stand ready to receive new transmission *)
IF bCycleComplete_PASS THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF; (* Bit 2: Test completed with 100% PASS criteria *)
IF bCycleComplete_FAIL THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* Bit 3: Test completed with quality/functional FAIL *)
IF bSafetyInterlockTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4: Safety SIF emergency interlock tripped *)
IF bBlastShroud_Closed_ChA THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF; (* Bit 5: Blast shroud closed sensor Ch A *)
IF bBlastShroud_Closed_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF; (* Bit 6: Blast shroud closed sensor Ch B *)
IF bBlastShroud_ShotPin_Locked_ChA THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF; (* Bit 7: Containment shot-pin locked sensor Ch A *)
IF bBlastShroud_ShotPin_Locked_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8: Containment shot-pin locked sensor Ch B *)
IF bTooling_PalletClamp_Locked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9: Pallet hydraulic fixture clamp locked *)
IF bTooling_InputSpline_Docked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10: Input high-speed spline docked *)
IF bTooling_LeftAxleSpline_Docked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF; (* Bit 11: Dyno 1 Left axle spline docked *)
IF bTooling_RightAxleSpline_Docked THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF; (* Bit 12: Dyno 2 Right axle spline docked *)
IF bParkPawl_Engaged_Prox THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF; (* Bit 13: Park lock pawl engaged inductive prox *)
IF bParkPawl_Disengaged_Prox THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF; (* Bit 14: Park lock pawl disengaged inductive prox *)
IF bParkLock_RatchetActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF; (* Bit 15: Dynamic ratchet sound test underway *)
IF bParkLock_HoldingActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF; (* Bit 16: Static 1500 Nm holding test underway *)
IF bSIF_EmergencyDump_Latched THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF; (* Bit 17: Dynamic braking emergency dump latched *)
IF bProductionRunRequest THEN dwStatusWord1 := dwStatusWord1 OR 16#00040000; END_IF; (* Bit 18: SCADA automatic run command active *)
IF bManualJogRequest THEN dwStatusWord1 := dwStatusWord1 OR 16#00080000; END_IF; (* Bit 19: Maintenance jog mode active *)
IF bCalibrationModeRequest THEN dwStatusWord1 := dwStatusWord1 OR 16#00100000; END_IF; (* Bit 20: Sensor recalibration mode active *)
dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(ePackML_CurrentState AND 16#1F), 24); (* Bits 24..28: PackML State ID *)

(* --- SECTION 7.2: STATUS REGISTER 2 (ACTUATORS, MOTORS & SOLENOIDS) --- *)
dwStatusWord2 := 16#00000000;
IF bCmd_InputDyno_Enable THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF; (* Bit 0: Input motoring/absorbing dyno inverter enabled *)
IF bCmd_LeftAxleDyno_Enable THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF; (* Bit 1: Left axle load dyno inverter enabled *)
IF bCmd_RightAxleDyno_Enable THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF; (* Bit 2: Right axle load dyno inverter enabled *)
IF bCmd_RegenBrake_ChopperDump THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF; (* Bit 3: Regen braking chopper dynamic dump contactor *)
IF bCmd_Clutch1_Engage_Solenoid THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF; (* Bit 4: Clutch C1 electro-proportional solenoid *)
IF bCmd_Clutch2_Engage_Solenoid THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF; (* Bit 5: Clutch C2 electro-proportional solenoid *)
IF bCmd_ShiftFork1_DirForward THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF; (* Bit 6: Fork 1 Forward solenoid (Gear 1) *)
IF bCmd_ShiftFork1_DirReverse THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF; (* Bit 7: Fork 1 Reverse solenoid (Gear 3) *)
IF bCmd_ShiftFork2_DirForward THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF; (* Bit 8: Fork 2 Forward solenoid (Gear 2) *)
IF bCmd_ShiftFork2_DirReverse THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF; (* Bit 9: Fork 2 Reverse solenoid (Gear 4) *)
IF bCmd_ShiftFork3_DirForward THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF; (* Bit 10: Fork 3 Forward solenoid (Gear 5) *)
IF bCmd_ShiftFork3_DirReverse THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF; (* Bit 11: Fork 3 Reverse solenoid (Gear 7) *)
IF bCmd_ShiftFork4_DirForward THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF; (* Bit 12: Fork 4 Forward solenoid (Gear 6) *)
IF bCmd_ShiftFork4_DirReverse THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF; (* Bit 13: Fork 4 Reverse solenoid (Gear R) *)
IF bCmd_ParkLock_Actuate_Solenoid THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF; (* Bit 14: Park lock pawl actuator solenoid *)
IF bCmd_OilHeater_Contactor THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF; (* Bit 15: Oil conditioning electric heater contactor *)
IF bCmd_OilScavengePump_Motor THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF; (* Bit 16: Oil sump scavenging pump motor contactor *)
IF bCmd_BlastShroud_ShotPin_Lock THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF; (* Bit 17: Blast shroud pneumatic locking shot-pin *)
IF bCmd_Tooling_PalletClamp_Engage THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF; (* Bit 18: Hydraulic pallet clamp cylinder *)
IF bCmd_Tooling_Splines_Dock THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF; (* Bit 19: Spline pneumatic docking drive cylinders *)
IF bCmd_Tooling_HydraulicCoupler_Dock THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF; (* Bit 20: Multi-coupler hydraulic docking cylinder *)

(* --- SECTION 7.3: STATUS REGISTER 3 (2oo3 TMR TRANSDUCER HEALTH MODES) --- *)
dwStatusWord3 := 16#00000000;
dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_Speed AND 16#03), 0);       (* Bits 0..1: Speed Resolver Mode *) 
dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_LeftTorque AND 16#03), 2);  (* Bits 2..3: Left Torque Flange Mode *) 
dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_RightTorque AND 16#03), 4); (* Bits 4..5: Right Torque Flange Mode *) 
dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_OilTemp AND 16#03), 6);     (* Bits 6..7: Oil Temp RTD Mode *) 
dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_MainLine AND 16#03), 8);    (* Bits 8..9: Line Pressure Mode *) 
IF bFault_Speed_ChA THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF; (* Bit 10: Speed Resolver Ch A discrepancy fault *)
IF bFault_Speed_ChB THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF; (* Bit 11: Speed Resolver Ch B discrepancy fault *)
IF bFault_Speed_ChC THEN dwStatusWord3 := dwStatusWord3 OR 16#00001000; END_IF; (* Bit 12: Speed Resolver Ch C discrepancy fault *)
IF bFault_LeftTorque_ChA THEN dwStatusWord3 := dwStatusWord3 OR 16#00002000; END_IF; (* Bit 13: Left Torque Flange Ch A fault *)
IF bFault_LeftTorque_ChB THEN dwStatusWord3 := dwStatusWord3 OR 16#00004000; END_IF; (* Bit 14: Left Torque Flange Ch B fault *)
IF bFault_LeftTorque_ChC THEN dwStatusWord3 := dwStatusWord3 OR 16#00008000; END_IF; (* Bit 15: Left Torque Flange Ch C fault *)
IF bFault_RightTorque_ChA THEN dwStatusWord3 := dwStatusWord3 OR 16#00010000; END_IF; (* Bit 16: Right Torque Flange Ch A fault *)
IF bFault_RightTorque_ChB THEN dwStatusWord3 := dwStatusWord3 OR 16#00020000; END_IF; (* Bit 17: Right Torque Flange Ch B fault *)
IF bFault_RightTorque_ChC THEN dwStatusWord3 := dwStatusWord3 OR 16#00040000; END_IF; (* Bit 18: Right Torque Flange Ch C fault *)
IF bFault_OilTemp_ChA THEN dwStatusWord3 := dwStatusWord3 OR 16#00080000; END_IF; (* Bit 19: Oil Temp RTD Ch A fault *)
IF bFault_OilTemp_ChB THEN dwStatusWord3 := dwStatusWord3 OR 16#00100000; END_IF; (* Bit 20: Oil Temp RTD Ch B fault *)
IF bFault_OilTemp_ChC THEN dwStatusWord3 := dwStatusWord3 OR 16#00200000; END_IF; (* Bit 21: Oil Temp RTD Ch C fault *)
IF bFault_MainLinePress_ChA THEN dwStatusWord3 := dwStatusWord3 OR 16#00400000; END_IF; (* Bit 22: Main Line Pressure Ch A fault *)
IF bFault_MainLinePress_ChB THEN dwStatusWord3 := dwStatusWord3 OR 16#00800000; END_IF; (* Bit 23: Main Line Pressure Ch B fault *)
IF bFault_MainLinePress_ChC THEN dwStatusWord3 := dwStatusWord3 OR 16#01000000; END_IF; (* Bit 24: Main Line Pressure Ch C fault *)

(* --- SECTION 7.4: STATUS REGISTER 4 (GEAR SYNCHRONIZER TEST PROGRESS) --- *)
dwStatusWord4 := 16#00000000;
dwStatusWord4 := dwStatusWord4 OR SHL(DINT_TO_DWORD(diActiveTestingGear AND 16#0F), 0); (* Bits 0..3: Active Testing Gear ID *) 
dwStatusWord4 := dwStatusWord4 OR SHL(DINT_TO_DWORD(diShiftSequenceIndex AND 16#0F), 4);  (* Bits 4..7: Shift Sequence Step *) 

(* --- SECTION 7.5: ALARM REGISTERS 1 THROUGH 8 (ISA-18.2 TELEMETRY BITMASKS) --- *)
dwAlarmWord1 := 16#00000000;
IF bSafetyInterlockTripped THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF; (* Bit 0: Master safety trip interlock latched *)
IF bSIF_EmergencyDump_Latched THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF; (* Bit 1: Regen braking emergency chopper latched *)
IF NOT bSIF_DualChannelShroud_OK THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF; (* Bit 2: Blast shroud dual-channel cross-fault *)
IF NOT bSIF_DualChannelShotPin_OK THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF; (* Bit 3: Blast shroud shot-pin dual-channel cross-fault *)
IF NOT bSIF_DualChannelSTO_OK THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF; (* Bit 4: Dyno drives Safe Torque Off (STO) missing permit *)
IF NOT bEmergencyStopCircuit THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF; (* Bit 5: Emergency Stop circuit loop tripped *)
IF bTrip_HighSpeedShroudBreach THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF; (* Bit 6: High-speed blast shroud breach trip *)

dwAlarmWord2 := 16#00000000;
IF bTrip_TorqueDiscrepancy THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF; (* Bit 0: Dyno load torque tracking discrepancy > 50 Nm *)
IF rVoted_InputShaftSpeed_RPM > 15500.0 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF; (* Bit 1: Input shaft dyno extreme overspeed HH *)
IF rVoted_InputShaftSpeed_RPM > 15200.0 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF; (* Bit 2: Input shaft dyno warning overspeed H *)
IF ABS(rVoted_Dyno1_LeftTorque_Nm) > 2450.0 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF; (* Bit 3: Left axle torque flange limit exceeded HH *)
IF ABS(rVoted_Dyno2_RightTorque_Nm) > 2450.0 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF; (* Bit 4: Right axle torque flange limit exceeded HH *)

dwAlarmWord3 := 16#00000000;
IF bTrip_HH_LinePressure THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF; (* Bit 0: Main line pressure overpressure HH > 34 bar *)
IF bWarn_H_LinePressure THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF; (* Bit 1: Main line pressure high warning H > 28 bar *)
IF bWarn_L_LinePressure THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF; (* Bit 2: Main line pressure low warning L < 12 bar *)
IF bTrip_LL_LinePressure THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; END_IF; (* Bit 3: Main line pressure loss trip LL < 8 bar *)

dwAlarmWord4 := 16#00000000;
IF bTrip_HH_OilOverheat THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF; (* Bit 0: Sump oil temperature overheat HH > 105 C *)
IF bWarn_H_OilOverheat THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF; (* Bit 1: Sump oil temperature high warning H > 95 C *)
IF bWarn_L_OilUnderTemp THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF; (* Bit 2: Sump oil temperature low warning L < 70 C *)
IF bTrip_LL_OilUnderTemp THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; END_IF; (* Bit 3: Sump oil temperature under-temp LL < 40 C *)
IF rOilCond_FilterDiffPress_bar > 3.5 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000010; END_IF; (* Bit 4: Duplex oil filter high differential pressure clog *)
IF rOilCond_FlowRate_lpm < 10.0 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; END_IF; (* Bit 5: Oil conditioning delivery flow low *)

dwAlarmWord5 := 16#00000000;
IF bTrip_HH_ShiftForce THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF; (* Bit 0: Synchronizer shift force extreme peak HH > 1.50 kN *)
IF bWarn_H_ShiftForce THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF; (* Bit 1: Synchronizer shift force warning H > 1.20 kN *)
IF rSync_ForceDiscrepancy_kN > 0.45 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF; (* Bit 2: Synchronizer observer friction force discrepancy *)

dwAlarmWord6 := 16#00000000;
IF bTrip_HH_CasingVibration THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF; (* Bit 0: Casing vibration total energy HH > 5.5 g RMS *)
IF bWarn_H_CasingVibration THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF; (* Bit 1: Casing vibration warning H > 4.5 g RMS *)
IF rObs_GearMesh_Order3_Energy_gRMS > 4.0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF; (* Bit 2: Gear mesh 3H harmonic acoustic whine spike *)
IF rObs_CasingVib_Kurtosis > 6.5 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF; (* Bit 3: Casing vibration kurtosis statistical impact spike *)

dwAlarmWord7 := 16#00000000;
IF bTrip_ParkLockSlip THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF; (* Bit 0: Park pawl slip deflection > 0.50 deg under holding torque *)
IF rParkLock_PeakToothSlipTorque_Nm > 350.0 THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF; (* Bit 1: Park lock ratchet excessive slip resistance *)

dwAlarmWord8 := 16#00000000;
IF (ePackML_CurrentState = 2) AND (tStateTimeoutTimer > T#8000ms) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF; (* Bit 0: Input spline alignment timeout *)
IF (ePackML_CurrentState = 1) AND (tStateTimeoutTimer > T#6000ms) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF; (* Bit 1: Tooling pallet clamping timeout *)

(* --- SECTION 7.6: REAL-TIME WELFORD STATISTICAL PROCESS CONTROL (SPC Cpk) --- *)
(* Synchronizer Peak Shift Force SPC Accumulation *)
IF (ePackML_CurrentState = 7) AND (tStateDwellTimer = T#1ms) THEN
    diSPC_ShiftForce_SampleCount := diSPC_ShiftForce_SampleCount + 1;
    rSPC_ShiftForce_M1 := rSPC_ShiftForce_M1 + ((rObs_ShiftFork_PeakForce_kN - rSPC_ShiftForce_M1) / DINT_TO_REAL(diSPC_ShiftForce_SampleCount));
    IF (diSPC_ShiftForce_SampleCount > 1) THEN
        rSPC_ShiftForce_M2 := rSPC_ShiftForce_M2 + ((rObs_ShiftFork_PeakForce_kN - rSPC_ShiftForce_M1) *
                                                    (rObs_ShiftFork_PeakForce_kN - (rSPC_ShiftForce_M1 - ((rObs_ShiftFork_PeakForce_kN - rSPC_ShiftForce_M1) / DINT_TO_REAL(diSPC_ShiftForce_SampleCount)))));
        rSPC_ShiftForce_Mean_kN := rSPC_ShiftForce_M1;
        rSPC_ShiftForce_Sigma_kN := SQRT(rSPC_ShiftForce_M2 / DINT_TO_REAL(diSPC_ShiftForce_SampleCount - 1));
        IF (rSPC_ShiftForce_Sigma_kN > 0.005) THEN
            rSPC_ShiftForce_Cpk := MIN((1.20 - rSPC_ShiftForce_Mean_kN) / (3.0 * rSPC_ShiftForce_Sigma_kN),
                                       (rSPC_ShiftForce_Mean_kN - 0.20) / (3.0 * rSPC_ShiftForce_Sigma_kN));
        ELSE
            rSPC_ShiftForce_Cpk := 2.0;
        END_IF;
    END_IF;
END_IF;

(* Gear Tooth Meshing 3H Acoustic Whine Energy SPC Accumulation *)
IF (ePackML_CurrentState = 9) AND (tStateDwellTimer = T#1ms) THEN
    diSPC_Acoustic_SampleCount := diSPC_Acoustic_SampleCount + 1;
    rSPC_Acoustic_M1 := rSPC_Acoustic_M1 + ((rObs_GearMesh_Order3_Energy_gRMS - rSPC_Acoustic_M1) / DINT_TO_REAL(diSPC_Acoustic_SampleCount));
    IF (diSPC_Acoustic_SampleCount > 1) THEN
        rSPC_Acoustic_M2 := rSPC_Acoustic_M2 + ((rObs_GearMesh_Order3_Energy_gRMS - rSPC_Acoustic_M1) *
                                                (rObs_GearMesh_Order3_Energy_gRMS - (rSPC_Acoustic_M1 - ((rObs_GearMesh_Order3_Energy_gRMS - rSPC_Acoustic_M1) / DINT_TO_REAL(diSPC_Acoustic_SampleCount)))));
        rSPC_AcousticVib_Mean_g := rSPC_Acoustic_M1;
        rSPC_AcousticVib_Sigma_g := SQRT(rSPC_Acoustic_M2 / DINT_TO_REAL(diSPC_Acoustic_SampleCount - 1));
        IF (rSPC_AcousticVib_Sigma_g > 0.01) THEN
            rSPC_AcousticVib_Cpk := (3.80 - rSPC_AcousticVib_Mean_g) / (3.0 * rSPC_AcousticVib_Sigma_g);
        ELSE
            rSPC_AcousticVib_Cpk := 2.0;
        END_IF;
    END_IF;
END_IF;

(* Park Lock Static Holding Torque SPC Accumulation *)
IF (ePackML_CurrentState = 11) AND (tStateDwellTimer = T#3499ms) THEN
    diSPC_ParkLock_SampleCount := diSPC_ParkLock_SampleCount + 1;
    rSPC_ParkLock_M1 := rSPC_ParkLock_M1 + ((rObs_ParkLock_HoldingTorque_Nm - rSPC_ParkLock_M1) / DINT_TO_REAL(diSPC_ParkLock_SampleCount));
    IF (diSPC_ParkLock_SampleCount > 1) THEN
        rSPC_ParkLock_M2 := rSPC_ParkLock_M2 + ((rObs_ParkLock_HoldingTorque_Nm - rSPC_ParkLock_M1) *
                                                (rObs_ParkLock_HoldingTorque_Nm - (rSPC_ParkLock_M1 - ((rObs_ParkLock_HoldingTorque_Nm - rSPC_ParkLock_M1) / DINT_TO_REAL(diSPC_ParkLock_SampleCount)))));
        rSPC_ParkLockTorque_Mean_Nm := rSPC_ParkLock_M1;
        rSPC_ParkLockTorque_Sigma_Nm := SQRT(rSPC_ParkLock_M2 / DINT_TO_REAL(diSPC_ParkLock_SampleCount - 1));
        IF (rSPC_ParkLockTorque_Sigma_Nm > 5.0) THEN
            rSPC_ParkLockTorque_Cpk := (rSPC_ParkLockTorque_Mean_Nm - 1450.0) / (3.0 * rSPC_ParkLockTorque_Sigma_Nm);
        ELSE
            rSPC_ParkLockTorque_Cpk := 2.0;
        END_IF;
    END_IF;
END_IF;

END_FUNCTION_BLOCK
