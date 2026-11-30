FUNCTION_BLOCK FB_Plastics_TwinScrew_ReactiveCompounding
(*
 ==========================================================================================
 LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — V7 MAX-PERSONA ARCHITECTURE
 ASSET: CO-ROTATING INTERMESHING TWIN-SCREW REACTIVE COMPOUNDING EXTRUDER (48 L/D, 1200 RPM)
 APPLICATION: REACTIVE POLYMER ALLOYING, NANOCOMPOSITE COMPOUNDING & GLASS FIBER REINFORCEMENT
 SUBSYSTEMS:
   - 12-ZONE INDEPENDENT BARREL ELECTRIC HEATING / WATER EVAPORATIVE COOLING
   - MULTI-COMPONENT GRAVIMETRIC LOSS-IN-WEIGHT FEEDER BANK (BASE RESIN, GLASS FIBER, LIQUID, ADDITIVE)
   - NON-NEWTONIAN DYNAMIC MELT SHEAR RHEOLOGY OBSERVER (CARREAU-YASUDA + TADMOR MELTING)
   - MULTI-STAGE VACUUM DEVOLATILIZATION VENTING HEADER (-0.95 bar / 50 mbar abs)
   - HEATED MELT GEAR PUMP (EXTRUDER-TO-PUMP CLOSED-LOOP SUCTION PRESSURE REGULATION)
   - UNDERWATER PELLETIZING DIE FACE CUTTER WITH WATER TEMPERING & CENTRIFUGAL DRYER
   - 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING & SENSOR FAULT ARBITRATION
   - 8-STATE RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT
   - ANSI/ISA-TR88.00.02 (PackML) 17-STATE DETERMINISTIC FINITE STATE MACHINE
   - ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX (HH, H, L, LL WITH HYSTERESIS)
   - ISO 13849-1 CATEGORY 4 / PL e SAFETY INSTRUMENTED FUNCTIONS (SIF / SIL 3)
   - 32-BIT INDUSTRIAL TELEMETRY, 50-SAMPLE SPC CIRCULAR BUFFER & REAL-TIME OEE MONITORING
 ==========================================================================================
*)

VAR_INPUT
    (* ==================== SYSTEM CLOCK & SCAN TIME ==================== *)
    rCycleTime                     : REAL := 0.010;        (* PLC deterministic task scan cycle time [s] *)
    bClockPulse100ms               : BOOL := FALSE;        (* Periodic 100ms diagnostic clock pulse [-] *)
    bClockPulse1s                  : BOOL := FALSE;        (* Periodic 1s telemetry totalizer clock pulse [-] *)

    (* ==================== OPERATOR & SUPERVISORY COMMANDS ==================== *)
    bCmdStart                      : BOOL := FALSE;        (* Master production start push-button command [-] *)
    bCmdStop                       : BOOL := FALSE;        (* Master controlled sequence stop command [-] *)
    bCmdPause                      : BOOL := FALSE;        (* Immediate pause / suspend process command [-] *)
    bCmdResume                     : BOOL := FALSE;        (* Resume process from suspended/held state [-] *)
    bCmdAbort                      : BOOL := FALSE;        (* Operator manual emergency abort command [-] *)
    bCmdReset                      : BOOL := FALSE;        (* Master fault latch reset command [-] *)
    bCmdAutoMode                   : BOOL := FALSE;        (* Automatic closed-loop compounding mode enable [-] *)
    bCmdPurgeEnable                : BOOL := FALSE;        (* Purging compound sequence activation command [-] *)
    bCmdSideFeederEnable           : BOOL := FALSE;        (* Glass fiber side-feeder introduction permit [-] *)
    bCmdVacuumPumpEnable           : BOOL := FALSE;        (* Multi-stage vacuum devolatilization permit [-] *)
    bCmdUnderwaterPelletizerEnable : BOOL := FALSE;        (* Underwater pelletizing system run permit [-] *)
    rTargetThroughputRate          : REAL := 1200.0;       (* Master production rate target setpoint [kg/h] *)
    rTargetScrewSpeed              : REAL := 850.0;        (* Main twin-screw extruder speed setpoint [rpm] *)
    rTargetSuctPressure            : REAL := 45.0;         (* Gear pump suction pressure target setpoint [bar] *)
    rTargetPelletWaterTemp         : REAL := 65.0;         (* Underwater pelletizer water temperature setpoint [deg C] *)
    rTargetSEI_Limit               : REAL := 0.280;        (* Target maximum Specific Energy Input [kWh/kg] *)

    (* ==================== 12-ZONE BARREL TEMPERATURE SETPOINTS [deg C] ==================== *)
    rBarrelZ01_SpTemp                : REAL := 220.0;       (* Barrel Zone 01 closed-loop temperature setpoint [deg C] *)
    rBarrelZ02_SpTemp                : REAL := 220.0;       (* Barrel Zone 02 closed-loop temperature setpoint [deg C] *)
    rBarrelZ03_SpTemp                : REAL := 220.0;       (* Barrel Zone 03 closed-loop temperature setpoint [deg C] *)
    rBarrelZ04_SpTemp                : REAL := 220.0;       (* Barrel Zone 04 closed-loop temperature setpoint [deg C] *)
    rBarrelZ05_SpTemp                : REAL := 220.0;       (* Barrel Zone 05 closed-loop temperature setpoint [deg C] *)
    rBarrelZ06_SpTemp                : REAL := 220.0;       (* Barrel Zone 06 closed-loop temperature setpoint [deg C] *)
    rBarrelZ07_SpTemp                : REAL := 220.0;       (* Barrel Zone 07 closed-loop temperature setpoint [deg C] *)
    rBarrelZ08_SpTemp                : REAL := 220.0;       (* Barrel Zone 08 closed-loop temperature setpoint [deg C] *)
    rBarrelZ09_SpTemp                : REAL := 220.0;       (* Barrel Zone 09 closed-loop temperature setpoint [deg C] *)
    rBarrelZ10_SpTemp                : REAL := 220.0;       (* Barrel Zone 10 closed-loop temperature setpoint [deg C] *)
    rBarrelZ11_SpTemp                : REAL := 220.0;       (* Barrel Zone 11 closed-loop temperature setpoint [deg C] *)
    rBarrelZ12_SpTemp                : REAL := 220.0;       (* Barrel Zone 12 closed-loop temperature setpoint [deg C] *)

    (* ==================== 12-ZONE BARREL TEMPERATURE SENSORS [deg C] ==================== *)
    rBarrelZ01_ActTemp               : REAL := 25.0;        (* Barrel Zone 01 dual-thermocouple active feedback [deg C] *)
    rBarrelZ02_ActTemp               : REAL := 25.0;        (* Barrel Zone 02 dual-thermocouple active feedback [deg C] *)
    rBarrelZ03_ActTemp               : REAL := 25.0;        (* Barrel Zone 03 dual-thermocouple active feedback [deg C] *)
    rBarrelZ04_ActTemp               : REAL := 25.0;        (* Barrel Zone 04 dual-thermocouple active feedback [deg C] *)
    rBarrelZ05_ActTemp               : REAL := 25.0;        (* Barrel Zone 05 dual-thermocouple active feedback [deg C] *)
    rBarrelZ06_ActTemp               : REAL := 25.0;        (* Barrel Zone 06 dual-thermocouple active feedback [deg C] *)
    rBarrelZ07_ActTemp               : REAL := 25.0;        (* Barrel Zone 07 dual-thermocouple active feedback [deg C] *)
    rBarrelZ08_ActTemp               : REAL := 25.0;        (* Barrel Zone 08 dual-thermocouple active feedback [deg C] *)
    rBarrelZ09_ActTemp               : REAL := 25.0;        (* Barrel Zone 09 dual-thermocouple active feedback [deg C] *)
    rBarrelZ10_ActTemp               : REAL := 25.0;        (* Barrel Zone 10 dual-thermocouple active feedback [deg C] *)
    rBarrelZ11_ActTemp               : REAL := 25.0;        (* Barrel Zone 11 dual-thermocouple active feedback [deg C] *)
    rBarrelZ12_ActTemp               : REAL := 25.0;        (* Barrel Zone 12 dual-thermocouple active feedback [deg C] *)

    (* ==================== 2oo3 TMR SENSOR CHANNEL TRIADS ==================== *)
    (* Triad 1: Melt Pressure Transducers at Gear Pump Suction [bar] *)
    rPT101A_MeltPressSuct          : REAL := 0.0;          (* Melt pressure channel A transducer at pump inlet [bar] *)
    rPT101B_MeltPressSuct          : REAL := 0.0;          (* Melt pressure channel B transducer at pump inlet [bar] *)
    rPT101C_MeltPressSuct          : REAL := 0.0;          (* Melt pressure channel C transducer at pump inlet [bar] *)
    bPT101A_Valid                  : BOOL := TRUE;         (* Diagnostic health flag transducer PT-101A [-] *)
    bPT101B_Valid                  : BOOL := TRUE;         (* Diagnostic health flag transducer PT-101B [-] *)
    bPT101C_Valid                  : BOOL := TRUE;         (* Diagnostic health flag transducer PT-101C [-] *)

    (* Triad 2: Melt Pressure Transducers at Die Head Plate [bar] *)
    rPT102A_MeltPressDie           : REAL := 0.0;          (* Die head melt pressure channel A transducer [bar] *)
    rPT102B_MeltPressDie           : REAL := 0.0;          (* Die head melt pressure channel B transducer [bar] *)
    rPT102C_MeltPressDie           : REAL := 0.0;          (* Die head melt pressure channel C transducer [bar] *)
    bPT102A_Valid                  : BOOL := TRUE;         (* Diagnostic health flag transducer PT-102A [-] *)
    bPT102B_Valid                  : BOOL := TRUE;         (* Diagnostic health flag transducer PT-102B [-] *)
    bPT102C_Valid                  : BOOL := TRUE;         (* Diagnostic health flag transducer PT-102C [-] *)

    (* Triad 3: Barrel Zone 8 Core Melt Temperature Thermocouples [deg C] *)
    rTT108A_MeltTempZ8             : REAL := 25.0;         (* Immersion melt thermocouple channel A Zone 8 [deg C] *)
    rTT108B_MeltTempZ8             : REAL := 25.0;         (* Immersion melt thermocouple channel B Zone 8 [deg C] *)
    rTT108C_MeltTempZ8             : REAL := 25.0;         (* Immersion melt thermocouple channel C Zone 8 [deg C] *)
    bTT108A_Valid                  : BOOL := TRUE;         (* Diagnostic health flag thermocouple TT-108A [-] *)
    bTT108B_Valid                  : BOOL := TRUE;         (* Diagnostic health flag thermocouple TT-108B [-] *)
    bTT108C_Valid                  : BOOL := TRUE;         (* Diagnostic health flag thermocouple TT-108C [-] *)

    (* Triad 4: Main Drive Frequency Converter Torque Estimators [Nm] *)
    rTQ101A_MotorTorque            : REAL := 0.0;          (* Drive internal flux vector torque estimator channel A [Nm] *)
    rTQ101B_MotorTorque            : REAL := 0.0;          (* Drive shaft telemetry strain gauge channel B [Nm] *)
    rTQ101C_MotorTorque            : REAL := 0.0;          (* Power-speed cyber-physical observer torque channel C [Nm] *)
    bTQ101A_Valid                  : BOOL := TRUE;         (* Diagnostic health flag torque estimator A [-] *)
    bTQ101B_Valid                  : BOOL := TRUE;         (* Diagnostic health flag torque estimator B [-] *)
    bTQ101C_Valid                  : BOOL := TRUE;         (* Diagnostic health flag torque estimator C [-] *)

    (* Triad 5: Vacuum Devolatilization Vent Header Pressure [mbar] *)
    rPV101A_VacuumPress            : REAL := 1013.0;       (* Piezoresistive vacuum transmitter channel A [mbar] *)
    rPV101B_VacuumPress            : REAL := 1013.0;       (* Piezoresistive vacuum transmitter channel B [mbar] *)
    rPV101C_VacuumPress            : REAL := 1013.0;       (* Pirani wide-range vacuum gauge channel C [mbar] *)
    bPV101A_Valid                  : BOOL := TRUE;         (* Diagnostic health flag vacuum transmitter A [-] *)
    bPV101B_Valid                  : BOOL := TRUE;         (* Diagnostic health flag vacuum transmitter B [-] *)
    bPV101C_Valid                  : BOOL := TRUE;         (* Diagnostic health flag vacuum transmitter C [-] *)

    (* ==================== MULTI-COMPONENT GRAVIMETRIC FEEDER BANK ==================== *)
    (* Feeder 1: Base Polymer Resin Gravimetric Triad Load Cells [kg] *)
    rLC101A_BaseResinMass          : REAL := 500.0;        (* Feeder 1 loss-in-weight suspension load cell A [kg] *)
    rLC101B_BaseResinMass          : REAL := 500.0;        (* Feeder 1 loss-in-weight suspension load cell B [kg] *)
    rLC101C_BaseResinMass          : REAL := 500.0;        (* Feeder 1 loss-in-weight suspension load cell C [kg] *)
    rFeeder1_ScrewSpeedFeedback    : REAL := 0.0;          (* Feeder 1 dosing screw drive actual speed [rpm] *)
    rFeeder1_DriveMotorCurrent     : REAL := 0.0;          (* Feeder 1 dosing motor active current [A] *)
    bFeeder1_RefillValveClosed     : BOOL := TRUE;         (* Feeder 1 pneumatic refill knife gate closed [-] *)

    (* Feeder 2: Glass Fiber Side-Feeder Loss-in-Weight Triad [kg] *)
    rLC102A_GlassFiberMass         : REAL := 300.0;        (* Feeder 2 glass roving loss-in-weight load cell A [kg] *)
    rLC102B_GlassFiberMass         : REAL := 300.0;        (* Feeder 2 glass roving loss-in-weight load cell B [kg] *)
    rLC102C_GlassFiberMass         : REAL := 300.0;        (* Feeder 2 glass roving loss-in-weight load cell C [kg] *)
    rFeeder2_ScrewSpeedFeedback    : REAL := 0.0;          (* Side-feeder intermeshing twin screws speed [rpm] *)
    rFeeder2_DriveMotorCurrent     : REAL := 0.0;          (* Side-feeder motor active current [A] *)
    bFeeder2_RefillValveClosed     : BOOL := TRUE;         (* Feeder 2 refill slide gate closed [-] *)

    (* Feeder 3: Liquid Additive / Peroxide Injection Micro-Feeder Triad [kg] *)
    rLC103A_LiquidAdditiveMass     : REAL := 80.0;         (* Feeder 3 liquid tank strain gauge load cell A [kg] *)
    rLC103B_LiquidAdditiveMass     : REAL := 80.0;         (* Feeder 3 liquid tank strain gauge load cell B [kg] *)
    rLC103C_LiquidAdditiveMass     : REAL := 80.0;         (* Feeder 3 liquid tank strain gauge load cell C [kg] *)
    rFeeder3_PumpDischargePress    : REAL := 0.0;          (* Liquid additive injection nozzle line pressure [bar] *)
    rFeeder3_PumpSpeedFeedback     : REAL := 0.0;          (* Micro-gear dosing pump motor speed [rpm] *)

    (* Feeder 4: Maleic Anhydride Compatibilizer / Functional Modifier Triad [kg] *)
    rLC104A_CompatMass             : REAL := 150.0;        (* Feeder 4 micro-pellet loss-in-weight load cell A [kg] *)
    rLC104B_CompatMass             : REAL := 150.0;        (* Feeder 4 micro-pellet loss-in-weight load cell B [kg] *)
    rLC104C_CompatMass             : REAL := 150.0;        (* Feeder 4 micro-pellet loss-in-weight load cell C [kg] *)
    rFeeder4_ScrewSpeedFeedback    : REAL := 0.0;          (* Feeder 4 dosing screw actual speed [rpm] *)
    rFeeder4_DriveMotorCurrent     : REAL := 0.0;          (* Feeder 4 motor active current [A] *)

    (* ==================== MAIN DRIVE & REDUCTION GEARBOX ==================== *)
    rMainScrew_ActSpeed            : REAL := 0.0;          (* Main extruder screw optical encoder speed [rpm] *)
    rMainMotor_ActPower            : REAL := 0.0;          (* Main drive electrical active power consumption [kW] *)
    rMainMotor_WindingTemp         : REAL := 30.0;         (* Main motor stator RTD winding temperature [deg C] *)
    rGearbox_LubeOilTemp           : REAL := 40.0;         (* Extruder reduction gearbox circulating lube oil temp [deg C] *)
    rGearbox_LubeOilPress          : REAL := 3.5;          (* Gearbox forced lubrication header pressure [bar] *)
    rGearbox_VibrationRMS          : REAL := 0.8;          (* High-torque thrust bearing ISO vibration RMS [mm/s] *)
    bMainDrive_Ready               : BOOL := TRUE;         (* Main AC variable frequency drive healthy & ready [-] *)
    bMainDrive_Fault               : BOOL := FALSE;        (* Main VFD drive trip / fault status flag [-] *)

    (* ==================== MELT GEAR PUMP & HEATED ADAPTER ==================== *)
    rGearPump_ActSpeed             : REAL := 0.0;          (* Positive displacement melt gear pump speed [rpm] *)
    rGearPump_ActTorque            : REAL := 0.0;          (* Melt gear pump drive output shaft torque [Nm] *)
    rGearPump_BodyTemp             : REAL := 220.0;        (* Gear pump body cast-in electric heater temp [deg C] *)
    rGearPump_DriveMotorPower      : REAL := 0.0;          (* Gear pump servo motor electrical power [kW] *)
    bGearPump_Ready                : BOOL := TRUE;         (* Gear pump servo amplifier ready status [-] *)
    bGearPump_Fault                : BOOL := FALSE;        (* Gear pump drive fault latch [-] *)

    (* ==================== VACUUM CONDENSER & DEVOLATILIZATION ==================== *)
    rVacuum_CondenserTemp          : REAL := 15.0;         (* Chilled glycol vacuum vapor knock-out pot temp [deg C] *)
    rVacuum_SealLiquidTemp         : REAL := 18.0;         (* Liquid ring vacuum pump sealant water temperature [deg C] *)
    bVacuumPump_Running            : BOOL := FALSE;        (* Liquid ring vacuum pump auxiliary contactor feedback [-] *)
    bVacuumFilter_Clogged          : BOOL := FALSE;        (* Vacuum vent exhaust filter differential pressure switch [-] *)

    (* ==================== UNDERWATER PELLETIZING SYSTEM ==================== *)
    rPelletWater_ActTemp           : REAL := 60.0;         (* Process water tempered loop actual temperature [deg C] *)
    rPelletWater_ActFlow           : REAL := 45.0;         (* Process water circulation volume flow rate [m3/h] *)
    rPelletWater_ActPress          : REAL := 4.2;          (* Cutting chamber water pressure [bar] *)
    rPelletCutter_ActSpeed         : REAL := 0.0;          (* Die face rotating pelletizer knife rotor speed [rpm] *)
    rPelletCutter_AxialPos         : REAL := 0.0;          (* Cutter hub micro-hydraulic axial position [mm] *)
    rPelletCutter_MotorCurrent     : REAL := 0.0;          (* Cutter motor active current [A] *)
    rDryer_CentrifugalSpeed        : REAL := 0.0;          (* Pellet spin dryer basket rotor speed [rpm] *)
    bPelletWater_FlowOk            : BOOL := TRUE;         (* Cutting chamber flow switch interlock [-] *)
    bPelletWater_LevelOk           : BOOL := TRUE;         (* Tempered water reservoir level switch interlock [-] *)
    bPelletizer_ChamberLocked      : BOOL := TRUE;         (* Hydraulic clamping cylinder locking proximity switch [-] *)

    (* ==================== FEED THROAT & UTILITIES ==================== *)
    rFeedThroat_WaterFlow          : REAL := 18.0;         (* Barrel zone 0 feed throat jacket cooling flow [l/min] *)
    rFeedThroat_WaterTemp          : REAL := 22.0;         (* Barrel zone 0 cooling water return temperature [deg C] *)
    rCoolingWater_SupplyPress      : REAL := 5.0;          (* Plant closed-circuit cooling water supply pressure [bar] *)
    rCoolingWater_SupplyTemp       : REAL := 16.0;         (* Plant closed-circuit cooling water supply temp [deg C] *)
    rPneumatics_SupplyPress        : REAL := 6.5;          (* Plant dry instrument compressed air pressure [bar] *)

    (* ==================== SAFETY INSTRUMENTED INPUTS (CAT 4 / PL e) ==================== *)
    bEstopChA_Healthy              : BOOL := TRUE;         (* Dual-channel emergency stop loop A contact [-] *)
    bEstopChB_Healthy              : BOOL := TRUE;         (* Dual-channel emergency stop loop B contact [-] *)
    bSafetyGate1_Closed            : BOOL := TRUE;         (* Barrel access safety enclosure interlock switch 1 [-] *)
    bSafetyGate2_Closed            : BOOL := TRUE;         (* Pelletizer cutting chamber safety interlock switch 2 [-] *)
    bRuptureDisc1_Intact           : BOOL := TRUE;         (* Barrel zone 7 safety rupture burst disc circuit [350 bar] [-] *)
    bRuptureDisc2_Intact           : BOOL := TRUE;         (* Die head adapter safety rupture disc circuit [400 bar] [-] *)
    bTorqueLimiterClutch_Engaged   : BOOL := TRUE;         (* Extruder mechanical safety slip clutch engaged switch [-] *)
    bDriveSTO_Healthy              : BOOL := TRUE;         (* Variable speed drives Safe Torque Off monitoring circuit [-] *)
    bExtruderBarrel_CoverClosed    : BOOL := TRUE;         (* Thermal insulation hinged cover safety limit switches [-] *)
END_VAR

VAR_OUTPUT
    (* ==================== 12-ZONE BARREL HEATING PWM COMMANDS [%] ==================== *)
    rBarrelZ01_HeatCmd               : REAL := 0.0;          (* Barrel Zone 01 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ02_HeatCmd               : REAL := 0.0;          (* Barrel Zone 02 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ03_HeatCmd               : REAL := 0.0;          (* Barrel Zone 03 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ04_HeatCmd               : REAL := 0.0;          (* Barrel Zone 04 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ05_HeatCmd               : REAL := 0.0;          (* Barrel Zone 05 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ06_HeatCmd               : REAL := 0.0;          (* Barrel Zone 06 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ07_HeatCmd               : REAL := 0.0;          (* Barrel Zone 07 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ08_HeatCmd               : REAL := 0.0;          (* Barrel Zone 08 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ09_HeatCmd               : REAL := 0.0;          (* Barrel Zone 09 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ10_HeatCmd               : REAL := 0.0;          (* Barrel Zone 10 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ11_HeatCmd               : REAL := 0.0;          (* Barrel Zone 11 solid-state relay heater command [0.0..100.0 %] *)
    rBarrelZ12_HeatCmd               : REAL := 0.0;          (* Barrel Zone 12 solid-state relay heater command [0.0..100.0 %] *)

    (* ==================== 12-ZONE BARREL COOLING SOLENOID COMMANDS [%] ==================== *)
    rBarrelZ01_CoolCmd               : REAL := 0.0;          (* Barrel Zone 01 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ02_CoolCmd               : REAL := 0.0;          (* Barrel Zone 02 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ03_CoolCmd               : REAL := 0.0;          (* Barrel Zone 03 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ04_CoolCmd               : REAL := 0.0;          (* Barrel Zone 04 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ05_CoolCmd               : REAL := 0.0;          (* Barrel Zone 05 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ06_CoolCmd               : REAL := 0.0;          (* Barrel Zone 06 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ07_CoolCmd               : REAL := 0.0;          (* Barrel Zone 07 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ08_CoolCmd               : REAL := 0.0;          (* Barrel Zone 08 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ09_CoolCmd               : REAL := 0.0;          (* Barrel Zone 09 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ10_CoolCmd               : REAL := 0.0;          (* Barrel Zone 10 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ11_CoolCmd               : REAL := 0.0;          (* Barrel Zone 11 evaporative water solenoid command [0.0..100.0 %] *)
    rBarrelZ12_CoolCmd               : REAL := 0.0;          (* Barrel Zone 12 evaporative water solenoid command [0.0..100.0 %] *)

    (* ==================== MAIN DRIVE ACTUATOR COMMANDS ==================== *)
    rMainScrew_SpeedCmd            : REAL := 0.0;          (* Main extruder screw drive speed reference setpoint [rpm] *)
    rMainScrew_TorqueLimCmd        : REAL := 5500.0;       (* Main motor fast torque limiting boundary command [Nm] *)
    bMainDrive_RunCmd              : BOOL := FALSE;        (* Main drive inverter run enable command [-] *)
    rFeedThroat_CoolValveCmd       : REAL := 40.0;         (* Zone 0 feed throat proportional cooling water valve [%] *)

    (* ==================== GRAVIMETRIC FEEDER COMMANDS [kg/h] ==================== *)
    rFeeder1_DosingRateCmd         : REAL := 0.0;          (* Feeder 1 polymer resin gravimetric dosing setpoint [kg/h] *)
    rFeeder2_DosingRateCmd         : REAL := 0.0;          (* Feeder 2 glass fiber side-feeder dosing setpoint [kg/h] *)
    rFeeder3_DosingRateCmd         : REAL := 0.0;          (* Feeder 3 liquid additive micro-pump dosing setpoint [kg/h] *)
    rFeeder4_DosingRateCmd         : REAL := 0.0;          (* Feeder 4 modifier / compatibilizer dosing setpoint [kg/h] *)
    bFeederMaster_RunCmd           : BOOL := FALSE;        (* Coordinated gravimetric feeder bank synchronous run permit [-] *)

    (* ==================== VACUUM DEVOLATILIZATION ACTUATORS ==================== *)
    rVacuumValve_Cmd               : REAL := 0.0;          (* Proportional vacuum break / regulation control valve [%] *)
    bVacuumPump_RunCmd             : BOOL := FALSE;        (* Liquid ring vacuum pump motor starter command [-] *)

    (* ==================== GEAR PUMP & PELLETIZER ACTUATORS ==================== *)
    rGearPump_SpeedCmd             : REAL := 0.0;          (* Melt gear pump servo drive speed setpoint [rpm] *)
    bGearPump_RunCmd               : BOOL := FALSE;        (* Melt gear pump servo drive enable command [-] *)
    bDiverterValve_PelletizePos    : BOOL := FALSE;        (* Hydraulic melt diverter valve (FALSE=Purge, TRUE=Die) [-] *)
    bPelletWaterPump_RunCmd        : BOOL := FALSE;        (* Pelletizer water circulation pump run command [-] *)
    rPelletWater_ValveCmd          : REAL := 0.0;          (* Pelletizer plate heat exchanger cooling valve [%] *)
    rPelletCutter_SpeedCmd         : REAL := 0.0;          (* Pelletizer knife rotor drive speed command [rpm] *)
    rPelletCutter_AxialForceCmd    : REAL := 0.0;          (* Knife hydraulic blade contact pressure setpoint [bar] *)
    bDryer_RunCmd                  : BOOL := FALSE;        (* Centrifugal pellet dryer spin motor run command [-] *)

    (* ==================== STATE MACHINE STATUS & PACKML ==================== *)
    iPackML_State                  : INT := 1;             (* Current active PackML deterministic state code [-] *)
    iCompoundingPhase              : INT := 0;             (* Active unrolled compounding phase step (0..12) [-] *)
    sStateDescription              : STRING(32) := 'STOPPED'; (* Textual representation of active PackML state [-] *)
    bStateExecute                  : BOOL := FALSE;        (* PackML EXECUTE active state flag [-] *)
    bStateSuspended                : BOOL := FALSE;        (* PackML SUSPENDED active state flag [-] *)
    bStateHeld                     : BOOL := FALSE;        (* PackML HELD active state flag [-] *)
    bStateAborted                  : BOOL := FALSE;        (* PackML ABORTED active state flag [-] *)

    (* ==================== SAFETY & TRIPS ==================== *)
    bSafetyTripped                 : BOOL := FALSE;        (* Master safety loop trip latch indicator [-] *)
    bEmergencyStopActive           : BOOL := FALSE;        (* E-Stop condition actively asserted indicator [-] *)
    bTorqueLimiterTripCmd          : BOOL := FALSE;        (* Fast mechanical safety clutch disengage command [-] *)
    bDriveSTO_TripCmd              : BOOL := FALSE;        (* Safe Torque Off (STO) drive de-energize command [-] *)

    (* ==================== 32-BIT TELEMETRY REGISTERS ==================== *)
    dwStatusWord1                  : DWORD := 16#00000000; (* Extruder drives, heaters & vacuum status word 1 [-] *)
    dwStatusWord2                  : DWORD := 16#00000000; (* Feeders, gear pump & pelletizer status word 2 [-] *)
    dwStatusWord3                  : DWORD := 16#00000000; (* PackML, SIF interlocks & controller status word 3 [-] *)
    dwStatusWord4                  : DWORD := 16#00000000; (* 2oo3 TMR voting & sensor redundancy status word 4 [-] *)

    (* ==================== ANSI/ISA-18.2 ALARM WORDS ==================== *)
    dwAlarmWord1                   : DWORD := 16#00000000; (* ISA-18.2 Process Alarm Matrix Register 1 [-] *)
    dwAlarmWord2                   : DWORD := 16#00000000; (* ISA-18.2 Process Alarm Matrix Register 2 [-] *)
    dwAlarmWord3                   : DWORD := 16#00000000; (* ISA-18.2 Process Alarm Matrix Register 3 [-] *)
    dwAlarmWord4                   : DWORD := 16#00000000; (* ISA-18.2 Process Alarm Matrix Register 4 [-] *)
    dwAlarmWord5                   : DWORD := 16#00000000; (* ISA-18.2 Process Alarm Matrix Register 5 [-] *)
    dwAlarmWord6                   : DWORD := 16#00000000; (* ISA-18.2 Process Alarm Matrix Register 6 [-] *)
    dwAlarmWord7                   : DWORD := 16#00000000; (* ISA-18.2 Process Alarm Matrix Register 7 [-] *)
    dwAlarmWord8                   : DWORD := 16#00000000; (* ISA-18.2 Process Alarm Matrix Register 8 [-] *)
    bGroupFaultActive              : BOOL := FALSE;        (* Collective process fault summary flag [-] *)
    bHighPriorityAlarmActive       : BOOL := FALSE;        (* Unacknowledged critical / high priority alarm flag [-] *)

    (* ==================== CYBER-PHYSICAL ESTIMATIONS & REAL-TIME KPIS ==================== *)
    rEst_MeltTempCore              : REAL := 25.0;         (* Non-linear observer core melt bulk temperature [deg C] *)
    rEst_DegreeOfFill              : REAL := 0.0;          (* Screw channel average degree of fill [0.0..100.0 %] *)
    rEst_CarreauViscosity          : REAL := 800.0;        (* Dynamic Carreau-Yasuda apparent melt viscosity [Pa.s] *)
    rEst_ShearRateMean             : REAL := 0.0;          (* Screw flight clearance apparent shear rate [1/s] *)
    rEst_DevolatVolatileFrac       : REAL := 0.0;          (* Devolatilization vent residual volatile mass fraction [%] *)
    rEst_SpecificEnergySEI         : REAL := 0.0;          (* Measured Specific Mechanical Energy input [kWh/kg] *)
    rEst_MeanResidenceTime         : REAL := 0.0;          (* Extruder polymer melt mean residence time RTD [s] *)
    rEst_PelletWaterTemp           : REAL := 20.0;         (* Cutting chamber lumped water thermal model temp [deg C] *)
    rCalculated_TotalThroughput    : REAL := 0.0;          (* Summed real-time gravimetric production mass rate [kg/h] *)
    rMeltPress_Mean                : REAL := 0.0;          (* Gear pump suction pressure rolling 50-sample mean [bar] *)
    rMeltPress_StdDev              : REAL := 0.0;          (* Suction pressure rolling 50-sample standard deviation [bar] *)
    rMeltPress_Cpk                 : REAL := 0.0;          (* Suction pressure real-time process capability index Cpk [-] *)
    rOEE_Availability              : REAL := 100.0;        (* Real-time rolling shift machine availability [%] *)
    rOEE_Performance               : REAL := 100.0;        (* Real-time rolling shift machine performance rating [%] *)
    rOEE_Quality                   : REAL := 100.0;        (* Real-time rolling shift quality / yield percentage [%] *)
    rOEE_Overall                   : REAL := 100.0;        (* Overall Equipment Effectiveness (OEE = A * P * Q) [%] *)
END_VAR

VAR
    (* ==================== 2oo3 TMR SENSOR VOTING STRUCTURES ==================== *)
    (* TMR Triad: MeltPressSuct [bar] *)
    rTMR_MeltPressSuct_VotedVal           : REAL := 0.0;          (* Voted median/mean output value [bar] *)
    rTMR_MeltPressSuct_DiffAB             : REAL := 0.0;          (* Deviation between channels A and B [bar] *)
    rTMR_MeltPressSuct_DiffBC             : REAL := 0.0;          (* Deviation between channels B and C [bar] *)
    rTMR_MeltPressSuct_DiffCA             : REAL := 0.0;          (* Deviation between channels C and A [bar] *)
    rTMR_MeltPressSuct_Threshold          : REAL := 5.0;        (* Permissible channel discrepancy limit [bar] *)
    tTMR_MeltPressSuct_TimerAB            : TIME := T#0ms;        (* Channel AB discrepancy accumulation timer [ms] *)
    tTMR_MeltPressSuct_TimerBC            : TIME := T#0ms;        (* Channel BC discrepancy accumulation timer [ms] *)
    tTMR_MeltPressSuct_TimerCA            : TIME := T#0ms;        (* Channel CA discrepancy accumulation timer [ms] *)
    tTMR_MeltPressSuct_TripDelay          : TIME := T#500ms;       (* Max discrepancy filter dwell before fault trip [ms] *)
    bTMR_MeltPressSuct_ChA_Discrepant     : BOOL := FALSE;        (* Channel A persistent deviation fault flag [-] *)
    bTMR_MeltPressSuct_ChB_Discrepant     : BOOL := FALSE;        (* Channel B persistent deviation fault flag [-] *)
    bTMR_MeltPressSuct_ChC_Discrepant     : BOOL := FALSE;        (* Channel C persistent deviation fault flag [-] *)
    iTMR_MeltPressSuct_HealthyCount       : INT := 3;             (* Count of remaining valid sensor channels (3, 2, 1, 0) [-] *)
    bTMR_MeltPressSuct_Degraded           : BOOL := FALSE;        (* Sensor triad operating in 1oo2 or fallback mode [-] *)
    bTMR_MeltPressSuct_CriticalFail       : BOOL := FALSE;        (* All channels discrepant / triad complete loss [-] *)
    (* TMR Triad: MeltPressDie [bar] *)
    rTMR_MeltPressDie_VotedVal           : REAL := 0.0;          (* Voted median/mean output value [bar] *)
    rTMR_MeltPressDie_DiffAB             : REAL := 0.0;          (* Deviation between channels A and B [bar] *)
    rTMR_MeltPressDie_DiffBC             : REAL := 0.0;          (* Deviation between channels B and C [bar] *)
    rTMR_MeltPressDie_DiffCA             : REAL := 0.0;          (* Deviation between channels C and A [bar] *)
    rTMR_MeltPressDie_Threshold          : REAL := 8.0;        (* Permissible channel discrepancy limit [bar] *)
    tTMR_MeltPressDie_TimerAB            : TIME := T#0ms;        (* Channel AB discrepancy accumulation timer [ms] *)
    tTMR_MeltPressDie_TimerBC            : TIME := T#0ms;        (* Channel BC discrepancy accumulation timer [ms] *)
    tTMR_MeltPressDie_TimerCA            : TIME := T#0ms;        (* Channel CA discrepancy accumulation timer [ms] *)
    tTMR_MeltPressDie_TripDelay          : TIME := T#500ms;       (* Max discrepancy filter dwell before fault trip [ms] *)
    bTMR_MeltPressDie_ChA_Discrepant     : BOOL := FALSE;        (* Channel A persistent deviation fault flag [-] *)
    bTMR_MeltPressDie_ChB_Discrepant     : BOOL := FALSE;        (* Channel B persistent deviation fault flag [-] *)
    bTMR_MeltPressDie_ChC_Discrepant     : BOOL := FALSE;        (* Channel C persistent deviation fault flag [-] *)
    iTMR_MeltPressDie_HealthyCount       : INT := 3;             (* Count of remaining valid sensor channels (3, 2, 1, 0) [-] *)
    bTMR_MeltPressDie_Degraded           : BOOL := FALSE;        (* Sensor triad operating in 1oo2 or fallback mode [-] *)
    bTMR_MeltPressDie_CriticalFail       : BOOL := FALSE;        (* All channels discrepant / triad complete loss [-] *)
    (* TMR Triad: MeltTempZ8 [deg C] *)
    rTMR_MeltTempZ8_VotedVal           : REAL := 0.0;          (* Voted median/mean output value [deg C] *)
    rTMR_MeltTempZ8_DiffAB             : REAL := 0.0;          (* Deviation between channels A and B [deg C] *)
    rTMR_MeltTempZ8_DiffBC             : REAL := 0.0;          (* Deviation between channels B and C [deg C] *)
    rTMR_MeltTempZ8_DiffCA             : REAL := 0.0;          (* Deviation between channels C and A [deg C] *)
    rTMR_MeltTempZ8_Threshold          : REAL := 6.0;        (* Permissible channel discrepancy limit [deg C] *)
    tTMR_MeltTempZ8_TimerAB            : TIME := T#0ms;        (* Channel AB discrepancy accumulation timer [ms] *)
    tTMR_MeltTempZ8_TimerBC            : TIME := T#0ms;        (* Channel BC discrepancy accumulation timer [ms] *)
    tTMR_MeltTempZ8_TimerCA            : TIME := T#0ms;        (* Channel CA discrepancy accumulation timer [ms] *)
    tTMR_MeltTempZ8_TripDelay          : TIME := T#1000ms;       (* Max discrepancy filter dwell before fault trip [ms] *)
    bTMR_MeltTempZ8_ChA_Discrepant     : BOOL := FALSE;        (* Channel A persistent deviation fault flag [-] *)
    bTMR_MeltTempZ8_ChB_Discrepant     : BOOL := FALSE;        (* Channel B persistent deviation fault flag [-] *)
    bTMR_MeltTempZ8_ChC_Discrepant     : BOOL := FALSE;        (* Channel C persistent deviation fault flag [-] *)
    iTMR_MeltTempZ8_HealthyCount       : INT := 3;             (* Count of remaining valid sensor channels (3, 2, 1, 0) [-] *)
    bTMR_MeltTempZ8_Degraded           : BOOL := FALSE;        (* Sensor triad operating in 1oo2 or fallback mode [-] *)
    bTMR_MeltTempZ8_CriticalFail       : BOOL := FALSE;        (* All channels discrepant / triad complete loss [-] *)
    (* TMR Triad: MotorTorque [Nm] *)
    rTMR_MotorTorque_VotedVal           : REAL := 0.0;          (* Voted median/mean output value [Nm] *)
    rTMR_MotorTorque_DiffAB             : REAL := 0.0;          (* Deviation between channels A and B [Nm] *)
    rTMR_MotorTorque_DiffBC             : REAL := 0.0;          (* Deviation between channels B and C [Nm] *)
    rTMR_MotorTorque_DiffCA             : REAL := 0.0;          (* Deviation between channels C and A [Nm] *)
    rTMR_MotorTorque_Threshold          : REAL := 120.0;        (* Permissible channel discrepancy limit [Nm] *)
    tTMR_MotorTorque_TimerAB            : TIME := T#0ms;        (* Channel AB discrepancy accumulation timer [ms] *)
    tTMR_MotorTorque_TimerBC            : TIME := T#0ms;        (* Channel BC discrepancy accumulation timer [ms] *)
    tTMR_MotorTorque_TimerCA            : TIME := T#0ms;        (* Channel CA discrepancy accumulation timer [ms] *)
    tTMR_MotorTorque_TripDelay          : TIME := T#200ms;       (* Max discrepancy filter dwell before fault trip [ms] *)
    bTMR_MotorTorque_ChA_Discrepant     : BOOL := FALSE;        (* Channel A persistent deviation fault flag [-] *)
    bTMR_MotorTorque_ChB_Discrepant     : BOOL := FALSE;        (* Channel B persistent deviation fault flag [-] *)
    bTMR_MotorTorque_ChC_Discrepant     : BOOL := FALSE;        (* Channel C persistent deviation fault flag [-] *)
    iTMR_MotorTorque_HealthyCount       : INT := 3;             (* Count of remaining valid sensor channels (3, 2, 1, 0) [-] *)
    bTMR_MotorTorque_Degraded           : BOOL := FALSE;        (* Sensor triad operating in 1oo2 or fallback mode [-] *)
    bTMR_MotorTorque_CriticalFail       : BOOL := FALSE;        (* All channels discrepant / triad complete loss [-] *)
    (* TMR Triad: VacuumPress [mbar] *)
    rTMR_VacuumPress_VotedVal           : REAL := 0.0;          (* Voted median/mean output value [mbar] *)
    rTMR_VacuumPress_DiffAB             : REAL := 0.0;          (* Deviation between channels A and B [mbar] *)
    rTMR_VacuumPress_DiffBC             : REAL := 0.0;          (* Deviation between channels B and C [mbar] *)
    rTMR_VacuumPress_DiffCA             : REAL := 0.0;          (* Deviation between channels C and A [mbar] *)
    rTMR_VacuumPress_Threshold          : REAL := 40.0;        (* Permissible channel discrepancy limit [mbar] *)
    tTMR_VacuumPress_TimerAB            : TIME := T#0ms;        (* Channel AB discrepancy accumulation timer [ms] *)
    tTMR_VacuumPress_TimerBC            : TIME := T#0ms;        (* Channel BC discrepancy accumulation timer [ms] *)
    tTMR_VacuumPress_TimerCA            : TIME := T#0ms;        (* Channel CA discrepancy accumulation timer [ms] *)
    tTMR_VacuumPress_TripDelay          : TIME := T#500ms;       (* Max discrepancy filter dwell before fault trip [ms] *)
    bTMR_VacuumPress_ChA_Discrepant     : BOOL := FALSE;        (* Channel A persistent deviation fault flag [-] *)
    bTMR_VacuumPress_ChB_Discrepant     : BOOL := FALSE;        (* Channel B persistent deviation fault flag [-] *)
    bTMR_VacuumPress_ChC_Discrepant     : BOOL := FALSE;        (* Channel C persistent deviation fault flag [-] *)
    iTMR_VacuumPress_HealthyCount       : INT := 3;             (* Count of remaining valid sensor channels (3, 2, 1, 0) [-] *)
    bTMR_VacuumPress_Degraded           : BOOL := FALSE;        (* Sensor triad operating in 1oo2 or fallback mode [-] *)
    bTMR_VacuumPress_CriticalFail       : BOOL := FALSE;        (* All channels discrepant / triad complete loss [-] *)
    (* TMR Triad: Feeder1LoadCell [kg] *)
    rTMR_Feeder1LoadCell_VotedVal           : REAL := 0.0;          (* Voted median/mean output value [kg] *)
    rTMR_Feeder1LoadCell_DiffAB             : REAL := 0.0;          (* Deviation between channels A and B [kg] *)
    rTMR_Feeder1LoadCell_DiffBC             : REAL := 0.0;          (* Deviation between channels B and C [kg] *)
    rTMR_Feeder1LoadCell_DiffCA             : REAL := 0.0;          (* Deviation between channels C and A [kg] *)
    rTMR_Feeder1LoadCell_Threshold          : REAL := 8.0;        (* Permissible channel discrepancy limit [kg] *)
    tTMR_Feeder1LoadCell_TimerAB            : TIME := T#0ms;        (* Channel AB discrepancy accumulation timer [ms] *)
    tTMR_Feeder1LoadCell_TimerBC            : TIME := T#0ms;        (* Channel BC discrepancy accumulation timer [ms] *)
    tTMR_Feeder1LoadCell_TimerCA            : TIME := T#0ms;        (* Channel CA discrepancy accumulation timer [ms] *)
    tTMR_Feeder1LoadCell_TripDelay          : TIME := T#500ms;       (* Max discrepancy filter dwell before fault trip [ms] *)
    bTMR_Feeder1LoadCell_ChA_Discrepant     : BOOL := FALSE;        (* Channel A persistent deviation fault flag [-] *)
    bTMR_Feeder1LoadCell_ChB_Discrepant     : BOOL := FALSE;        (* Channel B persistent deviation fault flag [-] *)
    bTMR_Feeder1LoadCell_ChC_Discrepant     : BOOL := FALSE;        (* Channel C persistent deviation fault flag [-] *)
    iTMR_Feeder1LoadCell_HealthyCount       : INT := 3;             (* Count of remaining valid sensor channels (3, 2, 1, 0) [-] *)
    bTMR_Feeder1LoadCell_Degraded           : BOOL := FALSE;        (* Sensor triad operating in 1oo2 or fallback mode [-] *)
    bTMR_Feeder1LoadCell_CriticalFail       : BOOL := FALSE;        (* All channels discrepant / triad complete loss [-] *)
    (* TMR Triad: Feeder2LoadCell [kg] *)
    rTMR_Feeder2LoadCell_VotedVal           : REAL := 0.0;          (* Voted median/mean output value [kg] *)
    rTMR_Feeder2LoadCell_DiffAB             : REAL := 0.0;          (* Deviation between channels A and B [kg] *)
    rTMR_Feeder2LoadCell_DiffBC             : REAL := 0.0;          (* Deviation between channels B and C [kg] *)
    rTMR_Feeder2LoadCell_DiffCA             : REAL := 0.0;          (* Deviation between channels C and A [kg] *)
    rTMR_Feeder2LoadCell_Threshold          : REAL := 6.0;        (* Permissible channel discrepancy limit [kg] *)
    tTMR_Feeder2LoadCell_TimerAB            : TIME := T#0ms;        (* Channel AB discrepancy accumulation timer [ms] *)
    tTMR_Feeder2LoadCell_TimerBC            : TIME := T#0ms;        (* Channel BC discrepancy accumulation timer [ms] *)
    tTMR_Feeder2LoadCell_TimerCA            : TIME := T#0ms;        (* Channel CA discrepancy accumulation timer [ms] *)
    tTMR_Feeder2LoadCell_TripDelay          : TIME := T#500ms;       (* Max discrepancy filter dwell before fault trip [ms] *)
    bTMR_Feeder2LoadCell_ChA_Discrepant     : BOOL := FALSE;        (* Channel A persistent deviation fault flag [-] *)
    bTMR_Feeder2LoadCell_ChB_Discrepant     : BOOL := FALSE;        (* Channel B persistent deviation fault flag [-] *)
    bTMR_Feeder2LoadCell_ChC_Discrepant     : BOOL := FALSE;        (* Channel C persistent deviation fault flag [-] *)
    iTMR_Feeder2LoadCell_HealthyCount       : INT := 3;             (* Count of remaining valid sensor channels (3, 2, 1, 0) [-] *)
    bTMR_Feeder2LoadCell_Degraded           : BOOL := FALSE;        (* Sensor triad operating in 1oo2 or fallback mode [-] *)
    bTMR_Feeder2LoadCell_CriticalFail       : BOOL := FALSE;        (* All channels discrepant / triad complete loss [-] *)

    (* ==================== 8x8 DISCRETE STATE-SPACE OBSERVER ==================== *)
    (* State x[0]: Core Melt Temp [deg C], x[1]: Degree of Fill [%], x[2]: Viscosity [Pa.s], x[3]: Suction Press [bar] *)
    (* State x[4]: Volatile Frac [%], x[5]: SEI [kWh/kg], x[6]: Mean RTD [s], x[7]: Pellet Water Temp [deg C] *)
    (* Input u[0]: Barrel Heat Cmd [%], u[1]: Screw Speed [rpm], u[2]: Throughput [kg/h], u[3]: Vac Valve [%], u[4]: Pump Speed [rpm] *)
    rState_x                      : ARRAY[0..7] OF REAL := [25.0, 0.0, 800.0, 0.0, 0.8, 0.0, 0.0, 20.0]; (* Current state vector x[k] *)
    rState_xNext                  : ARRAY[0..7] OF REAL := [8(0.0)]; (* Propagated next state vector x[k+1] *)
    rState_yEst                   : ARRAY[0..7] OF REAL := [8(0.0)]; (* Estimated plant output vector y[k] *)
    rState_xSp                    : ARRAY[0..7] OF REAL := [220.0, 42.0, 650.0, 45.0, 0.02, 0.24, 45.0, 65.0]; (* Target setpoint vector *)
    rState_e                      : ARRAY[0..7] OF REAL := [8(0.0)]; (* State tracking error e[k] = x[k] - xSp *)
    rInput_u                      : ARRAY[0..4] OF REAL := [5(0.0)]; (* Applied plant control vector u[k] *)
    rInput_uPrev                  : ARRAY[0..4] OF REAL := [5(0.0)]; (* Previous scan control vector u[k-1] *)
    rMatA                         : ARRAY[0..7, 0..7] OF REAL; (* Discrete state transition matrix A (8x8) *)
    rMatB                         : ARRAY[0..7, 0..4] OF REAL; (* Input distribution matrix B (8x5) *)
    rMatC                         : ARRAY[0..7, 0..7] OF REAL; (* State output observation matrix C (8x8) *)
    rMatD                         : ARRAY[0..7, 0..4] OF REAL; (* Direct feedthrough matrix D (8x5) *)

    (* ==================== RHEOLOGICAL & MELTING FIRST-PRINCIPLES PARAMETERS ==================== *)
    rCarreau_Eta0                 : REAL := 1850.0;       (* Zero-shear rate limiting viscosity eta_0 [Pa.s] *)
    rCarreau_EtaInf               : REAL := 12.5;         (* Infinite-shear rate limiting viscosity eta_inf [Pa.s] *)
    rCarreau_Lambda               : REAL := 0.285;        (* Characteristic molecular relaxation time lambda [s] *)
    rCarreau_ParamA               : REAL := 1.82;         (* Carreau-Yasuda transition parameter 'a' [-] *)
    rCarreau_PowerLawN            : REAL := 0.365;        (* Non-Newtonian shear-thinning power-law index 'n' [-] *)
    rArrhenius_EaOverR            : REAL := 4250.0;       (* Activation energy divided by gas constant Ea/R [K] *)
    rArrhenius_TRefK              : REAL := 493.15;       (* Reference absolute temperature (220 deg C) [K] *)
    rScrew_Diameter               : REAL := 0.058;        (* Twin-screw barrel bore diameter (58mm) [m] *)
    rScrew_FlightClearance        : REAL := 0.00045;      (* Flight tip-to-barrel radial clearance (0.45mm) [m] *)
    rScrew_ChannelDepth           : REAL := 0.0092;       (* Screw channel flight depth (9.2mm) [m] *)
    rPolymer_MeltDensity          : REAL := 760.0;        (* Molten polymer density at operating temperature [kg/m3] *)
    rPolymer_SolidDensity         : REAL := 920.0;        (* Solid polymer bulk pellet density [kg/m3] *)
    rPolymer_HeatCapacityCp       : REAL := 2350.0;       (* Specific heat capacity of polymer melt [J/(kg.K)] *)
    rPolymer_HeatOfFusion         : REAL := 135000.0;     (* Specific latent heat of fusion / melting [J/kg] *)
    rFloryHuggins_Chi             : REAL := 0.42;         (* Solvent-polymer thermodynamic interaction parameter chi [-] *)
    rDevolat_MassTransCoeff       : REAL := 0.085;        (* Vacuum surface devolatilization renewal coefficient k_L*a [1/s] *)
    rZone_ViscHeatKW              : ARRAY[1..12] OF REAL; (* Viscous dissipation per zone [kW] *)
    rZone_TadmorMeltFrac          : ARRAY[1..12] OF REAL; (* Tadmor melting solid bed profile per zone [0.0..1.0] *)

    (* ==================== MODEL PREDICTIVE CONTROL (MPC, HORIZON N=8) ==================== *)
    rMPC_PredX                    : ARRAY[0..8, 0..7] OF REAL; (* Unrolled forward predicted state trajectory X[0..N, 0..7] *)
    rMPC_CtrlU                    : ARRAY[0..7, 0..4] OF REAL; (* Control move horizon trajectory U[0..N-1, 0..4] *)
    rMPC_GradU                    : ARRAY[0..7, 0..4] OF REAL; (* Unrolled cost gradient w.r.t control inputs dJ/dU *)
    rMPC_AdjointLam               : ARRAY[0..8, 0..7] OF REAL; (* Backward adjoint costate vector recursion Lambda[0..N, 0..7] *)
    rMPC_CostateStep              : ARRAY[0..7] OF REAL; (* Temporary step vector for costate propagation *)
    rMPC_WeightQ                  : ARRAY[0..7] OF REAL := [12.0, 5.0, 0.08, 18.0, 250.0, 15.0, 1.2, 8.0]; (* State error penalty weights *)
    rMPC_WeightR                  : ARRAY[0..4] OF REAL := [0.15, 0.04, 0.008, 0.25, 0.06]; (* Control rate move suppression weights *)
    rMPC_WeightP                  : ARRAY[0..7] OF REAL := [25.0, 10.0, 0.15, 35.0, 500.0, 30.0, 2.5, 16.0]; (* Terminal state penalty weights *)
    rMPC_SlewLimU                 : ARRAY[0..4] OF REAL := [5.0, 15.0, 25.0, 10.0, 8.0]; (* Maximum allowable control rate slew limits per scan *)
    rMPC_MinU                     : ARRAY[0..4] OF REAL := [-100.0, 50.0, 0.0, 0.0, 0.0]; (* Minimum permissible control actuator constraints *)
    rMPC_MaxU                     : ARRAY[0..4] OF REAL := [100.0, 1200.0, 1800.0, 100.0, 180.0]; (* Maximum permissible control actuator constraints *)
    rMPC_AlphaPGD                 : REAL := 0.0012;       (* Projected Gradient Descent learning step size alpha *)
    rMPC_TotalCost                : REAL := 0.0;          (* Computed cumulative quadratic objective functional J *)

    (* ==================== PACKML DETERMINISTIC STATE MACHINE ==================== *)
    tStateDwellTime               : TIME := T#0s;         (* Active state residence dwell duration [ms] *)
    tPhaseDwellTime               : TIME := T#0s;         (* Active compounding execution phase dwell duration [ms] *)
    bPhaseTransitionTrigger       : BOOL := FALSE;        (* Step completion trigger for advancing compounding phase [-] *)
    rPhaseRampTarget              : REAL := 0.0;          (* Intermediate target ramp reference for active step *)
    rPhaseRampCurrent             : REAL := 0.0;          (* Current rate-limited setpoint inside execution step *)
    iPhaseStepCounter             : INT := 0;             (* Internal sub-step sequencing index [-] *)

    (* ==================== ANSI/ISA-18.2 ALARM ENGINE STRUCTURES (16 TAGS) ==================== *)
    (* Alarm Block: DiePress [bar] *)
    rALM_DiePress_HH_Limit           : REAL := 320.0;      (* High-High emergency trip limit [bar] *)
    rALM_DiePress_H_Limit            : REAL := 280.0;      (* High warning alert limit [bar] *)
    rALM_DiePress_L_Limit            : REAL := 80.0;      (* Low warning alert limit [bar] *)
    rALM_DiePress_LL_Limit           : REAL := 40.0;      (* Low-Low emergency trip limit [bar] *)
    rALM_DiePress_Deadband           : REAL := 5.0;        (* Hysteresis clearing deadband [bar] *)
    tALM_DiePress_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_DiePress_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_DiePress_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_DiePress_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_DiePress_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_DiePress_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_DiePress_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_DiePress_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_DiePress_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_DiePress_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_DiePress_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_DiePress_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: SuctPress [bar] *)
    rALM_SuctPress_HH_Limit           : REAL := 90.0;      (* High-High emergency trip limit [bar] *)
    rALM_SuctPress_H_Limit            : REAL := 70.0;      (* High warning alert limit [bar] *)
    rALM_SuctPress_L_Limit            : REAL := 20.0;      (* Low warning alert limit [bar] *)
    rALM_SuctPress_LL_Limit           : REAL := 12.0;      (* Low-Low emergency trip limit [bar] *)
    rALM_SuctPress_Deadband           : REAL := 2.5;        (* Hysteresis clearing deadband [bar] *)
    tALM_SuctPress_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_SuctPress_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_SuctPress_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_SuctPress_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_SuctPress_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_SuctPress_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_SuctPress_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_SuctPress_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_SuctPress_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_SuctPress_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_SuctPress_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_SuctPress_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: MeltTempZ8 [deg C] *)
    rALM_MeltTempZ8_HH_Limit           : REAL := 295.0;      (* High-High emergency trip limit [deg C] *)
    rALM_MeltTempZ8_H_Limit            : REAL := 275.0;      (* High warning alert limit [deg C] *)
    rALM_MeltTempZ8_L_Limit            : REAL := 185.0;      (* Low warning alert limit [deg C] *)
    rALM_MeltTempZ8_LL_Limit           : REAL := 165.0;      (* Low-Low emergency trip limit [deg C] *)
    rALM_MeltTempZ8_Deadband           : REAL := 3.0;        (* Hysteresis clearing deadband [deg C] *)
    tALM_MeltTempZ8_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_MeltTempZ8_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_MeltTempZ8_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_MeltTempZ8_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_MeltTempZ8_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_MeltTempZ8_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_MeltTempZ8_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_MeltTempZ8_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_MeltTempZ8_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_MeltTempZ8_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_MeltTempZ8_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_MeltTempZ8_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: DieAdapterTemp [deg C] *)
    rALM_DieAdapterTemp_HH_Limit           : REAL := 305.0;      (* High-High emergency trip limit [deg C] *)
    rALM_DieAdapterTemp_H_Limit            : REAL := 285.0;      (* High warning alert limit [deg C] *)
    rALM_DieAdapterTemp_L_Limit            : REAL := 190.0;      (* Low warning alert limit [deg C] *)
    rALM_DieAdapterTemp_LL_Limit           : REAL := 170.0;      (* Low-Low emergency trip limit [deg C] *)
    rALM_DieAdapterTemp_Deadband           : REAL := 3.0;        (* Hysteresis clearing deadband [deg C] *)
    tALM_DieAdapterTemp_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_DieAdapterTemp_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_DieAdapterTemp_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_DieAdapterTemp_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_DieAdapterTemp_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_DieAdapterTemp_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_DieAdapterTemp_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_DieAdapterTemp_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_DieAdapterTemp_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_DieAdapterTemp_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_DieAdapterTemp_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_DieAdapterTemp_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: MotorTorque [Nm] *)
    rALM_MotorTorque_HH_Limit           : REAL := 5700.0;      (* High-High emergency trip limit [Nm] *)
    rALM_MotorTorque_H_Limit            : REAL := 5200.0;      (* High warning alert limit [Nm] *)
    rALM_MotorTorque_L_Limit            : REAL := 300.0;      (* Low warning alert limit [Nm] *)
    rALM_MotorTorque_LL_Limit           : REAL := 100.0;      (* Low-Low emergency trip limit [Nm] *)
    rALM_MotorTorque_Deadband           : REAL := 50.0;        (* Hysteresis clearing deadband [Nm] *)
    tALM_MotorTorque_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_MotorTorque_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_MotorTorque_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_MotorTorque_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_MotorTorque_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_MotorTorque_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_MotorTorque_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_MotorTorque_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_MotorTorque_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_MotorTorque_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_MotorTorque_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_MotorTorque_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: ScrewSpeedDev [rpm] *)
    rALM_ScrewSpeedDev_HH_Limit           : REAL := 60.0;      (* High-High emergency trip limit [rpm] *)
    rALM_ScrewSpeedDev_H_Limit            : REAL := 30.0;      (* High warning alert limit [rpm] *)
    rALM_ScrewSpeedDev_L_Limit            : REAL := -30.0;      (* Low warning alert limit [rpm] *)
    rALM_ScrewSpeedDev_LL_Limit           : REAL := -60.0;      (* Low-Low emergency trip limit [rpm] *)
    rALM_ScrewSpeedDev_Deadband           : REAL := 5.0;        (* Hysteresis clearing deadband [rpm] *)
    tALM_ScrewSpeedDev_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_ScrewSpeedDev_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_ScrewSpeedDev_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_ScrewSpeedDev_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_ScrewSpeedDev_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_ScrewSpeedDev_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_ScrewSpeedDev_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_ScrewSpeedDev_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_ScrewSpeedDev_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_ScrewSpeedDev_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_ScrewSpeedDev_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_ScrewSpeedDev_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: VacuumPress [mbar] *)
    rALM_VacuumPress_HH_Limit           : REAL := 450.0;      (* High-High emergency trip limit [mbar] *)
    rALM_VacuumPress_H_Limit            : REAL := 250.0;      (* High warning alert limit [mbar] *)
    rALM_VacuumPress_L_Limit            : REAL := 15.0;      (* Low warning alert limit [mbar] *)
    rALM_VacuumPress_LL_Limit           : REAL := 5.0;      (* Low-Low emergency trip limit [mbar] *)
    rALM_VacuumPress_Deadband           : REAL := 10.0;        (* Hysteresis clearing deadband [mbar] *)
    tALM_VacuumPress_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_VacuumPress_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_VacuumPress_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_VacuumPress_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_VacuumPress_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_VacuumPress_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_VacuumPress_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_VacuumPress_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_VacuumPress_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_VacuumPress_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_VacuumPress_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_VacuumPress_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: Feed1RateDev [kg/h] *)
    rALM_Feed1RateDev_HH_Limit           : REAL := 45.0;      (* High-High emergency trip limit [kg/h] *)
    rALM_Feed1RateDev_H_Limit            : REAL := 25.0;      (* High warning alert limit [kg/h] *)
    rALM_Feed1RateDev_L_Limit            : REAL := -25.0;      (* Low warning alert limit [kg/h] *)
    rALM_Feed1RateDev_LL_Limit           : REAL := -45.0;      (* Low-Low emergency trip limit [kg/h] *)
    rALM_Feed1RateDev_Deadband           : REAL := 3.0;        (* Hysteresis clearing deadband [kg/h] *)
    tALM_Feed1RateDev_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_Feed1RateDev_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_Feed1RateDev_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_Feed1RateDev_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_Feed1RateDev_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_Feed1RateDev_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_Feed1RateDev_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_Feed1RateDev_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_Feed1RateDev_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_Feed1RateDev_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_Feed1RateDev_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_Feed1RateDev_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: Feed2RateDev [kg/h] *)
    rALM_Feed2RateDev_HH_Limit           : REAL := 35.0;      (* High-High emergency trip limit [kg/h] *)
    rALM_Feed2RateDev_H_Limit            : REAL := 18.0;      (* High warning alert limit [kg/h] *)
    rALM_Feed2RateDev_L_Limit            : REAL := -18.0;      (* Low warning alert limit [kg/h] *)
    rALM_Feed2RateDev_LL_Limit           : REAL := -35.0;      (* Low-Low emergency trip limit [kg/h] *)
    rALM_Feed2RateDev_Deadband           : REAL := 2.5;        (* Hysteresis clearing deadband [kg/h] *)
    tALM_Feed2RateDev_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_Feed2RateDev_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_Feed2RateDev_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_Feed2RateDev_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_Feed2RateDev_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_Feed2RateDev_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_Feed2RateDev_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_Feed2RateDev_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_Feed2RateDev_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_Feed2RateDev_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_Feed2RateDev_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_Feed2RateDev_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: Feed3RateDev [kg/h] *)
    rALM_Feed3RateDev_HH_Limit           : REAL := 6.0;      (* High-High emergency trip limit [kg/h] *)
    rALM_Feed3RateDev_H_Limit            : REAL := 3.0;      (* High warning alert limit [kg/h] *)
    rALM_Feed3RateDev_L_Limit            : REAL := -3.0;      (* Low warning alert limit [kg/h] *)
    rALM_Feed3RateDev_LL_Limit           : REAL := -6.0;      (* Low-Low emergency trip limit [kg/h] *)
    rALM_Feed3RateDev_Deadband           : REAL := 0.5;        (* Hysteresis clearing deadband [kg/h] *)
    tALM_Feed3RateDev_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_Feed3RateDev_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_Feed3RateDev_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_Feed3RateDev_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_Feed3RateDev_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_Feed3RateDev_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_Feed3RateDev_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_Feed3RateDev_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_Feed3RateDev_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_Feed3RateDev_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_Feed3RateDev_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_Feed3RateDev_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: ThroatWaterTemp [deg C] *)
    rALM_ThroatWaterTemp_HH_Limit           : REAL := 55.0;      (* High-High emergency trip limit [deg C] *)
    rALM_ThroatWaterTemp_H_Limit            : REAL := 42.0;      (* High warning alert limit [deg C] *)
    rALM_ThroatWaterTemp_L_Limit            : REAL := 12.0;      (* Low warning alert limit [deg C] *)
    rALM_ThroatWaterTemp_LL_Limit           : REAL := 8.0;      (* Low-Low emergency trip limit [deg C] *)
    rALM_ThroatWaterTemp_Deadband           : REAL := 2.0;        (* Hysteresis clearing deadband [deg C] *)
    tALM_ThroatWaterTemp_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_ThroatWaterTemp_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_ThroatWaterTemp_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_ThroatWaterTemp_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_ThroatWaterTemp_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_ThroatWaterTemp_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_ThroatWaterTemp_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_ThroatWaterTemp_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_ThroatWaterTemp_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_ThroatWaterTemp_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_ThroatWaterTemp_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_ThroatWaterTemp_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: ThroatWaterFlow [l/min] *)
    rALM_ThroatWaterFlow_HH_Limit           : REAL := 40.0;      (* High-High emergency trip limit [l/min] *)
    rALM_ThroatWaterFlow_H_Limit            : REAL := 30.0;      (* High warning alert limit [l/min] *)
    rALM_ThroatWaterFlow_L_Limit            : REAL := 10.0;      (* Low warning alert limit [l/min] *)
    rALM_ThroatWaterFlow_LL_Limit           : REAL := 6.0;      (* Low-Low emergency trip limit [l/min] *)
    rALM_ThroatWaterFlow_Deadband           : REAL := 1.5;        (* Hysteresis clearing deadband [l/min] *)
    tALM_ThroatWaterFlow_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_ThroatWaterFlow_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_ThroatWaterFlow_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_ThroatWaterFlow_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_ThroatWaterFlow_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_ThroatWaterFlow_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_ThroatWaterFlow_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_ThroatWaterFlow_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_ThroatWaterFlow_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_ThroatWaterFlow_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_ThroatWaterFlow_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_ThroatWaterFlow_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: PelletWaterTemp [deg C] *)
    rALM_PelletWaterTemp_HH_Limit           : REAL := 85.0;      (* High-High emergency trip limit [deg C] *)
    rALM_PelletWaterTemp_H_Limit            : REAL := 75.0;      (* High warning alert limit [deg C] *)
    rALM_PelletWaterTemp_L_Limit            : REAL := 45.0;      (* Low warning alert limit [deg C] *)
    rALM_PelletWaterTemp_LL_Limit           : REAL := 35.0;      (* Low-Low emergency trip limit [deg C] *)
    rALM_PelletWaterTemp_Deadband           : REAL := 2.0;        (* Hysteresis clearing deadband [deg C] *)
    tALM_PelletWaterTemp_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_PelletWaterTemp_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_PelletWaterTemp_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_PelletWaterTemp_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_PelletWaterTemp_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_PelletWaterTemp_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_PelletWaterTemp_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_PelletWaterTemp_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_PelletWaterTemp_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_PelletWaterTemp_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_PelletWaterTemp_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_PelletWaterTemp_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: PelletWaterFlow [m3/h] *)
    rALM_PelletWaterFlow_HH_Limit           : REAL := 65.0;      (* High-High emergency trip limit [m3/h] *)
    rALM_PelletWaterFlow_H_Limit            : REAL := 55.0;      (* High warning alert limit [m3/h] *)
    rALM_PelletWaterFlow_L_Limit            : REAL := 32.0;      (* Low warning alert limit [m3/h] *)
    rALM_PelletWaterFlow_LL_Limit           : REAL := 22.0;      (* Low-Low emergency trip limit [m3/h] *)
    rALM_PelletWaterFlow_Deadband           : REAL := 2.0;        (* Hysteresis clearing deadband [m3/h] *)
    tALM_PelletWaterFlow_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_PelletWaterFlow_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_PelletWaterFlow_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_PelletWaterFlow_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_PelletWaterFlow_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_PelletWaterFlow_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_PelletWaterFlow_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_PelletWaterFlow_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_PelletWaterFlow_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_PelletWaterFlow_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_PelletWaterFlow_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_PelletWaterFlow_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: SEI_SpecificEnergy [kWh/kg] *)
    rALM_SEI_SpecificEnergy_HH_Limit           : REAL := 0.4;      (* High-High emergency trip limit [kWh/kg] *)
    rALM_SEI_SpecificEnergy_H_Limit            : REAL := 0.3;      (* High warning alert limit [kWh/kg] *)
    rALM_SEI_SpecificEnergy_L_Limit            : REAL := 0.1;      (* Low warning alert limit [kWh/kg] *)
    rALM_SEI_SpecificEnergy_LL_Limit           : REAL := 0.1;      (* Low-Low emergency trip limit [kWh/kg] *)
    rALM_SEI_SpecificEnergy_Deadband           : REAL := 0.0;        (* Hysteresis clearing deadband [kWh/kg] *)
    tALM_SEI_SpecificEnergy_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_SEI_SpecificEnergy_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_SEI_SpecificEnergy_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_SEI_SpecificEnergy_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_SEI_SpecificEnergy_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_SEI_SpecificEnergy_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_SEI_SpecificEnergy_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_SEI_SpecificEnergy_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_SEI_SpecificEnergy_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_SEI_SpecificEnergy_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_SEI_SpecificEnergy_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_SEI_SpecificEnergy_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)
    (* Alarm Block: GearPumpTorque [Nm] *)
    rALM_GearPumpTorque_HH_Limit           : REAL := 1250.0;      (* High-High emergency trip limit [Nm] *)
    rALM_GearPumpTorque_H_Limit            : REAL := 1100.0;      (* High warning alert limit [Nm] *)
    rALM_GearPumpTorque_L_Limit            : REAL := 80.0;      (* Low warning alert limit [Nm] *)
    rALM_GearPumpTorque_LL_Limit           : REAL := 30.0;      (* Low-Low emergency trip limit [Nm] *)
    rALM_GearPumpTorque_Deadband           : REAL := 25.0;        (* Hysteresis clearing deadband [Nm] *)
    tALM_GearPumpTorque_DebounceHH         : TIME := T#0ms;        (* Debounce timer HH [ms] *)
    tALM_GearPumpTorque_DebounceH          : TIME := T#0ms;        (* Debounce timer H [ms] *)
    tALM_GearPumpTorque_DebounceL          : TIME := T#0ms;        (* Debounce timer L [ms] *)
    tALM_GearPumpTorque_DebounceLL         : TIME := T#0ms;        (* Debounce timer LL [ms] *)
    bALM_GearPumpTorque_ActiveHH           : BOOL := FALSE;        (* High-High alarm latched condition [-] *)
    bALM_GearPumpTorque_ActiveH            : BOOL := FALSE;        (* High alarm active condition [-] *)
    bALM_GearPumpTorque_ActiveL            : BOOL := FALSE;        (* Low alarm active condition [-] *)
    bALM_GearPumpTorque_ActiveLL           : BOOL := FALSE;        (* Low-Low alarm latched condition [-] *)
    bALM_GearPumpTorque_AckHH              : BOOL := TRUE;         (* Operator acknowledgement flag HH [-] *)
    bALM_GearPumpTorque_AckH               : BOOL := TRUE;         (* Operator acknowledgement flag H [-] *)
    bALM_GearPumpTorque_AckL               : BOOL := TRUE;         (* Operator acknowledgement flag L [-] *)
    bALM_GearPumpTorque_AckLL              : BOOL := TRUE;         (* Operator acknowledgement flag LL [-] *)

    (* ==================== SAFETY INSTRUMENTED SYSTEM (CAT 4 / PL e) ==================== *)
    bSafeDual_EstopOk             : BOOL := FALSE;        (* Dual-channel cross-monitored E-Stop combined state [-] *)
    tSafe_EstopDiscrepTimer       : TIME := T#0ms;        (* Discrepancy accumulation timer for E-stop channels [ms] *)
    bSafeDual_GatesOk             : BOOL := FALSE;        (* Safety interlock gate switches combined health [-] *)
    tSafe_GateDiscrepTimer        : TIME := T#0ms;        (* Safety gate contact discrepancy timer [ms] *)
    bSafe_RuptureDiscTripped      : BOOL := FALSE;        (* Latched rupture disc overpressure burst event [-] *)
    bSafe_TorqueLimiterDisengaged : BOOL := FALSE;        (* Latched mechanical torque overload clutch separation [-] *)
    bSafe_FeedThroatTempRunaway   : BOOL := FALSE;        (* Zone 0 bridge melt / water loss shutdown trip [-] *)
    bSafe_PelletChamberBreached   : BOOL := FALSE;        (* Water cutting chamber clamp failure trip [-] *)
    bSafe_STO_Dispatched          : BOOL := FALSE;        (* Drive hardware Safe Torque Off actively fired [-] *)

    (* ==================== STATISTICAL PROCESS CONTROL (SPC) 50-SAMPLE BUFFER ==================== *)
    rSPC_MeltPressBuffer          : ARRAY[0..49] OF REAL; (* Circular history ring buffer for suction pressure [bar] *)
    iSPC_WriteIndex               : INT := 0;             (* Circular buffer head pointer [0..49] [-] *)
    iSPC_SampleCount              : INT := 0;             (* Valid sample count in ring buffer (0..50) [-] *)
    rSPC_Sum                      : REAL := 0.0;          (* Rolling arithmetic sum of samples [bar] *)
    rSPC_SumSq                    : REAL := 0.0;          (* Rolling sum of squared samples [bar^2] *)
    rSPC_Variance                 : REAL := 0.0;          (* Computed sample statistical variance [bar^2] *)
    rSPC_USL                      : REAL := 55.0;         (* Upper Specification Limit for suction pressure [bar] *)
    rSPC_LSL                      : REAL := 35.0;         (* Lower Specification Limit for suction pressure [bar] *)
    rSPC_Cpu                      : REAL := 0.0;          (* Upper process capability metric Cpu [-] *)
    rSPC_Cpl                      : REAL := 0.0;          (* Lower process capability metric Cpl [-] *)

    (* ==================== REAL-TIME OEE & TOTALIZER INTEGRATORS ==================== *)
    rOEE_RunSeconds               : REAL := 0.0;          (* Total productive execution seconds in shift [s] *)
    rOEE_PlannedSeconds           : REAL := 28800.0;      (* Shift planned operating window (8 hours) [s] *)
    rOEE_DowntimeSeconds          : REAL := 0.0;          (* Total unplanned downtime fault seconds [s] *)
    rOEE_IdealThroughputKg        : REAL := 0.0;          (* Theoretical maximum production yield [kg] *)
    rOEE_ActualThroughputKg       : REAL := 0.0;          (* Actual gravimetrically verified good production [kg] *)
    rOEE_ScrapThroughputKg        : REAL := 0.0;          (* Diverter valve purged scrap / off-spec polymer [kg] *)
    rTotalEnergy_kWh              : REAL := 0.0;          (* Cumulative integrated main drive energy consumption [kWh] *)
    rTotalMassProduced_kg         : REAL := 0.0;          (* Total mass passed through pelletizer die face [kg] *)

    (* ==================== MATH REGISTERS & SCRATCHPAD VARIABLES ==================== *)
    iIdxI                         : INT := 0;             (* Matrix outer row index loop counter [-] *)
    iIdxJ                         : INT := 0;             (* Matrix inner column index loop counter [-] *)
    iIdxK                         : INT := 0;             (* MPC prediction horizon step loop counter [-] *)
    iIdxIter                      : INT := 0;             (* Projected Gradient Descent iteration counter [-] *)
    rTempAcc                      : REAL := 0.0;          (* Floating-point dot product temporary accumulator *)
    rTempDelta                    : REAL := 0.0;          (* Differential delta temporary calculation register *)
    rTempGrad                     : REAL := 0.0;          (* Unrolled gradient vector temporary evaluation register *)
    rTempSat                      : REAL := 0.0;          (* Saturation projection boundary evaluation register *)
    rShearRateSq                  : REAL := 0.0;          (* Squared apparent shear rate for viscous dissipation [1/s^2] *)
    rArrheniusShift               : REAL := 1.0;          (* Thermal viscosity shift coefficient a_T [-] *)
    rCarreauDenominator           : REAL := 1.0;          (* Carreau-Yasuda power denominator evaluation factor [-] *)
    bInitMatricesDone             : BOOL := FALSE;        (* First-cycle discrete state matrix initialization flag [-] *)
END_VAR

(* ========================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)
(* IEC 61508 / IEC 61511 TRIPLE MODULAR REDUNDANCY FAULT ARBITRATION & FILTERING             *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: GEAR PUMP INLET MELT PRESSURE TRANSDUCERS (PT-101A/B/C) [bar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.1: Pairwise Discrepancy Computation for MeltPressSuct *)
rTMR_MeltPressSuct_DiffAB := ABS(rPT101A_MeltPressSuct - rPT101B_MeltPressSuct);
rTMR_MeltPressSuct_DiffBC := ABS(rPT101B_MeltPressSuct - rPT101C_MeltPressSuct);
rTMR_MeltPressSuct_DiffCA := ABS(rPT101C_MeltPressSuct - rPT101A_MeltPressSuct);

(* Step 1.2: Channel Discrepancy Debounce Integration Timers *)
IF (rTMR_MeltPressSuct_DiffAB > rTMR_MeltPressSuct_Threshold) THEN
    tTMR_MeltPressSuct_TimerAB := tTMR_MeltPressSuct_TimerAB + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltPressSuct_TimerAB > rTMR_MeltPressSuct_TripDelay) THEN
        tTMR_MeltPressSuct_TimerAB := rTMR_MeltPressSuct_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltPressSuct_TimerAB > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltPressSuct_TimerAB := tTMR_MeltPressSuct_TimerAB - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltPressSuct_TimerAB := T#0ms;
    END_IF;
END_IF;

IF (rTMR_MeltPressSuct_DiffBC > rTMR_MeltPressSuct_Threshold) THEN
    tTMR_MeltPressSuct_TimerBC := tTMR_MeltPressSuct_TimerBC + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltPressSuct_TimerBC > rTMR_MeltPressSuct_TripDelay) THEN
        tTMR_MeltPressSuct_TimerBC := rTMR_MeltPressSuct_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltPressSuct_TimerBC > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltPressSuct_TimerBC := tTMR_MeltPressSuct_TimerBC - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltPressSuct_TimerBC := T#0ms;
    END_IF;
END_IF;

IF (rTMR_MeltPressSuct_DiffCA > rTMR_MeltPressSuct_Threshold) THEN
    tTMR_MeltPressSuct_TimerCA := tTMR_MeltPressSuct_TimerCA + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltPressSuct_TimerCA > rTMR_MeltPressSuct_TripDelay) THEN
        tTMR_MeltPressSuct_TimerCA := rTMR_MeltPressSuct_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltPressSuct_TimerCA > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltPressSuct_TimerCA := tTMR_MeltPressSuct_TimerCA - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltPressSuct_TimerCA := T#0ms;
    END_IF;
END_IF;

(* Step 1.3: Fault Isolation Logic for MeltPressSuct Triad *)
bTMR_MeltPressSuct_ChA_Discrepant := (tTMR_MeltPressSuct_TimerAB >= rTMR_MeltPressSuct_TripDelay) AND (tTMR_MeltPressSuct_TimerCA >= rTMR_MeltPressSuct_TripDelay) AND (tTMR_MeltPressSuct_TimerBC < rTMR_MeltPressSuct_TripDelay);
bTMR_MeltPressSuct_ChB_Discrepant := (tTMR_MeltPressSuct_TimerAB >= rTMR_MeltPressSuct_TripDelay) AND (tTMR_MeltPressSuct_TimerBC >= rTMR_MeltPressSuct_TripDelay) AND (tTMR_MeltPressSuct_TimerCA < rTMR_MeltPressSuct_TripDelay);
bTMR_MeltPressSuct_ChC_Discrepant := (tTMR_MeltPressSuct_TimerBC >= rTMR_MeltPressSuct_TripDelay) AND (tTMR_MeltPressSuct_TimerCA >= rTMR_MeltPressSuct_TripDelay) AND (tTMR_MeltPressSuct_TimerAB < rTMR_MeltPressSuct_TripDelay);

(* Step 1.4: Channel Health Evaluation & Degradation Count *)
iTMR_MeltPressSuct_HealthyCount := 0;
IF (bPT101A_Valid AND NOT bTMR_MeltPressSuct_ChA_Discrepant) THEN
    iTMR_MeltPressSuct_HealthyCount := iTMR_MeltPressSuct_HealthyCount + 1;
END_IF;
IF (bPT101B_Valid AND NOT bTMR_MeltPressSuct_ChB_Discrepant) THEN
    iTMR_MeltPressSuct_HealthyCount := iTMR_MeltPressSuct_HealthyCount + 1;
END_IF;
IF (bPT101C_Valid AND NOT bTMR_MeltPressSuct_ChC_Discrepant) THEN
    iTMR_MeltPressSuct_HealthyCount := iTMR_MeltPressSuct_HealthyCount + 1;
END_IF;

(* Step 1.5: Median / Mean Voting Algorithm & Bumpless Failover for MeltPressSuct *)
IF (iTMR_MeltPressSuct_HealthyCount = 3) THEN
    bTMR_MeltPressSuct_Degraded := FALSE;
    bTMR_MeltPressSuct_CriticalFail := FALSE;
    (* 2oo3 Median Voting across all 3 healthy channels *)
    IF ((rPT101A_MeltPressSuct >= rPT101B_MeltPressSuct AND rPT101A_MeltPressSuct <= rPT101C_MeltPressSuct) OR (rPT101A_MeltPressSuct >= rPT101C_MeltPressSuct AND rPT101A_MeltPressSuct <= rPT101B_MeltPressSuct)) THEN
        rTempAcc := rPT101A_MeltPressSuct;
    ELSIF ((rPT101B_MeltPressSuct >= rPT101A_MeltPressSuct AND rPT101B_MeltPressSuct <= rPT101C_MeltPressSuct) OR (rPT101B_MeltPressSuct >= rPT101C_MeltPressSuct AND rPT101B_MeltPressSuct <= rPT101A_MeltPressSuct)) THEN
        rTempAcc := rPT101B_MeltPressSuct;
    ELSE
        rTempAcc := rPT101C_MeltPressSuct;
    END_IF;
ELSIF (iTMR_MeltPressSuct_HealthyCount = 2) THEN
    bTMR_MeltPressSuct_Degraded := TRUE;
    bTMR_MeltPressSuct_CriticalFail := FALSE;
    (* 1oo2 Average Voting between the 2 remaining healthy channels *)
    IF (NOT bPT101A_Valid OR bTMR_MeltPressSuct_ChA_Discrepant) THEN
        rTempAcc := (rPT101B_MeltPressSuct + rPT101C_MeltPressSuct) * 0.5;
    ELSIF (NOT bPT101B_Valid OR bTMR_MeltPressSuct_ChB_Discrepant) THEN
        rTempAcc := (rPT101A_MeltPressSuct + rPT101C_MeltPressSuct) * 0.5;
    ELSE
        rTempAcc := (rPT101A_MeltPressSuct + rPT101B_MeltPressSuct) * 0.5;
    END_IF;
ELSIF (iTMR_MeltPressSuct_HealthyCount = 1) THEN
    bTMR_MeltPressSuct_Degraded := TRUE;
    bTMR_MeltPressSuct_CriticalFail := FALSE;
    (* Single healthy sensor remaining - degraded fallback *)
    IF (bPT101A_Valid AND NOT bTMR_MeltPressSuct_ChA_Discrepant) THEN
        rTempAcc := rPT101A_MeltPressSuct;
    ELSIF (bPT101B_Valid AND NOT bTMR_MeltPressSuct_ChB_Discrepant) THEN
        rTempAcc := rPT101B_MeltPressSuct;
    ELSE
        rTempAcc := rPT101C_MeltPressSuct;
    END_IF;
ELSE
    (* Critical Sensor Triad Failure: All 3 channels discrepant or invalid *)
    bTMR_MeltPressSuct_Degraded := TRUE;
    bTMR_MeltPressSuct_CriticalFail := TRUE;
    rTempAcc := 40.0; (* Safe fallback state *)
END_IF;

(* Step 1.6: Dynamic Slew Rate Limiter & First-Order Filter for MeltPressSuct *)
rTempDelta := rTempAcc - rTMR_MeltPressSuct_VotedVal;
IF (rTempDelta > (25.0 * rCycleTime)) THEN
    rTMR_MeltPressSuct_VotedVal := rTMR_MeltPressSuct_VotedVal + (25.0 * rCycleTime);
ELSIF (rTempDelta < -(25.0 * rCycleTime)) THEN
    rTMR_MeltPressSuct_VotedVal := rTMR_MeltPressSuct_VotedVal - (25.0 * rCycleTime);
ELSE
    (* Low-pass bumpless filter: alpha = 0.85 *)
    rTMR_MeltPressSuct_VotedVal := (0.15 * rTMR_MeltPressSuct_VotedVal) + (0.85 * rTempAcc);
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: DIE HEAD MELT PRESSURE TRANSDUCERS (PT-102A/B/C) [bar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.1: Pairwise Discrepancy Computation for MeltPressDie *)
rTMR_MeltPressDie_DiffAB := ABS(rPT102A_MeltPressDie - rPT102B_MeltPressDie);
rTMR_MeltPressDie_DiffBC := ABS(rPT102B_MeltPressDie - rPT102C_MeltPressDie);
rTMR_MeltPressDie_DiffCA := ABS(rPT102C_MeltPressDie - rPT102A_MeltPressDie);

(* Step 1.2: Channel Discrepancy Debounce Integration Timers *)
IF (rTMR_MeltPressDie_DiffAB > rTMR_MeltPressDie_Threshold) THEN
    tTMR_MeltPressDie_TimerAB := tTMR_MeltPressDie_TimerAB + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltPressDie_TimerAB > rTMR_MeltPressDie_TripDelay) THEN
        tTMR_MeltPressDie_TimerAB := rTMR_MeltPressDie_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltPressDie_TimerAB > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltPressDie_TimerAB := tTMR_MeltPressDie_TimerAB - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltPressDie_TimerAB := T#0ms;
    END_IF;
END_IF;

IF (rTMR_MeltPressDie_DiffBC > rTMR_MeltPressDie_Threshold) THEN
    tTMR_MeltPressDie_TimerBC := tTMR_MeltPressDie_TimerBC + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltPressDie_TimerBC > rTMR_MeltPressDie_TripDelay) THEN
        tTMR_MeltPressDie_TimerBC := rTMR_MeltPressDie_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltPressDie_TimerBC > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltPressDie_TimerBC := tTMR_MeltPressDie_TimerBC - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltPressDie_TimerBC := T#0ms;
    END_IF;
END_IF;

IF (rTMR_MeltPressDie_DiffCA > rTMR_MeltPressDie_Threshold) THEN
    tTMR_MeltPressDie_TimerCA := tTMR_MeltPressDie_TimerCA + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltPressDie_TimerCA > rTMR_MeltPressDie_TripDelay) THEN
        tTMR_MeltPressDie_TimerCA := rTMR_MeltPressDie_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltPressDie_TimerCA > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltPressDie_TimerCA := tTMR_MeltPressDie_TimerCA - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltPressDie_TimerCA := T#0ms;
    END_IF;
END_IF;

(* Step 1.3: Fault Isolation Logic for MeltPressDie Triad *)
bTMR_MeltPressDie_ChA_Discrepant := (tTMR_MeltPressDie_TimerAB >= rTMR_MeltPressDie_TripDelay) AND (tTMR_MeltPressDie_TimerCA >= rTMR_MeltPressDie_TripDelay) AND (tTMR_MeltPressDie_TimerBC < rTMR_MeltPressDie_TripDelay);
bTMR_MeltPressDie_ChB_Discrepant := (tTMR_MeltPressDie_TimerAB >= rTMR_MeltPressDie_TripDelay) AND (tTMR_MeltPressDie_TimerBC >= rTMR_MeltPressDie_TripDelay) AND (tTMR_MeltPressDie_TimerCA < rTMR_MeltPressDie_TripDelay);
bTMR_MeltPressDie_ChC_Discrepant := (tTMR_MeltPressDie_TimerBC >= rTMR_MeltPressDie_TripDelay) AND (tTMR_MeltPressDie_TimerCA >= rTMR_MeltPressDie_TripDelay) AND (tTMR_MeltPressDie_TimerAB < rTMR_MeltPressDie_TripDelay);

(* Step 1.4: Channel Health Evaluation & Degradation Count *)
iTMR_MeltPressDie_HealthyCount := 0;
IF (bPT102A_Valid AND NOT bTMR_MeltPressDie_ChA_Discrepant) THEN
    iTMR_MeltPressDie_HealthyCount := iTMR_MeltPressDie_HealthyCount + 1;
END_IF;
IF (bPT102B_Valid AND NOT bTMR_MeltPressDie_ChB_Discrepant) THEN
    iTMR_MeltPressDie_HealthyCount := iTMR_MeltPressDie_HealthyCount + 1;
END_IF;
IF (bPT102C_Valid AND NOT bTMR_MeltPressDie_ChC_Discrepant) THEN
    iTMR_MeltPressDie_HealthyCount := iTMR_MeltPressDie_HealthyCount + 1;
END_IF;

(* Step 1.5: Median / Mean Voting Algorithm & Bumpless Failover for MeltPressDie *)
IF (iTMR_MeltPressDie_HealthyCount = 3) THEN
    bTMR_MeltPressDie_Degraded := FALSE;
    bTMR_MeltPressDie_CriticalFail := FALSE;
    (* 2oo3 Median Voting across all 3 healthy channels *)
    IF ((rPT102A_MeltPressDie >= rPT102B_MeltPressDie AND rPT102A_MeltPressDie <= rPT102C_MeltPressDie) OR (rPT102A_MeltPressDie >= rPT102C_MeltPressDie AND rPT102A_MeltPressDie <= rPT102B_MeltPressDie)) THEN
        rTempAcc := rPT102A_MeltPressDie;
    ELSIF ((rPT102B_MeltPressDie >= rPT102A_MeltPressDie AND rPT102B_MeltPressDie <= rPT102C_MeltPressDie) OR (rPT102B_MeltPressDie >= rPT102C_MeltPressDie AND rPT102B_MeltPressDie <= rPT102A_MeltPressDie)) THEN
        rTempAcc := rPT102B_MeltPressDie;
    ELSE
        rTempAcc := rPT102C_MeltPressDie;
    END_IF;
ELSIF (iTMR_MeltPressDie_HealthyCount = 2) THEN
    bTMR_MeltPressDie_Degraded := TRUE;
    bTMR_MeltPressDie_CriticalFail := FALSE;
    (* 1oo2 Average Voting between the 2 remaining healthy channels *)
    IF (NOT bPT102A_Valid OR bTMR_MeltPressDie_ChA_Discrepant) THEN
        rTempAcc := (rPT102B_MeltPressDie + rPT102C_MeltPressDie) * 0.5;
    ELSIF (NOT bPT102B_Valid OR bTMR_MeltPressDie_ChB_Discrepant) THEN
        rTempAcc := (rPT102A_MeltPressDie + rPT102C_MeltPressDie) * 0.5;
    ELSE
        rTempAcc := (rPT102A_MeltPressDie + rPT102B_MeltPressDie) * 0.5;
    END_IF;
ELSIF (iTMR_MeltPressDie_HealthyCount = 1) THEN
    bTMR_MeltPressDie_Degraded := TRUE;
    bTMR_MeltPressDie_CriticalFail := FALSE;
    (* Single healthy sensor remaining - degraded fallback *)
    IF (bPT102A_Valid AND NOT bTMR_MeltPressDie_ChA_Discrepant) THEN
        rTempAcc := rPT102A_MeltPressDie;
    ELSIF (bPT102B_Valid AND NOT bTMR_MeltPressDie_ChB_Discrepant) THEN
        rTempAcc := rPT102B_MeltPressDie;
    ELSE
        rTempAcc := rPT102C_MeltPressDie;
    END_IF;
ELSE
    (* Critical Sensor Triad Failure: All 3 channels discrepant or invalid *)
    bTMR_MeltPressDie_Degraded := TRUE;
    bTMR_MeltPressDie_CriticalFail := TRUE;
    rTempAcc := 150.0; (* Safe fallback state *)
END_IF;

(* Step 1.6: Dynamic Slew Rate Limiter & First-Order Filter for MeltPressDie *)
rTempDelta := rTempAcc - rTMR_MeltPressDie_VotedVal;
IF (rTempDelta > (35.0 * rCycleTime)) THEN
    rTMR_MeltPressDie_VotedVal := rTMR_MeltPressDie_VotedVal + (35.0 * rCycleTime);
ELSIF (rTempDelta < -(35.0 * rCycleTime)) THEN
    rTMR_MeltPressDie_VotedVal := rTMR_MeltPressDie_VotedVal - (35.0 * rCycleTime);
ELSE
    (* Low-pass bumpless filter: alpha = 0.85 *)
    rTMR_MeltPressDie_VotedVal := (0.15 * rTMR_MeltPressDie_VotedVal) + (0.85 * rTempAcc);
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: BARREL ZONE 8 IMMERSION MELT THERMOCOUPLES (TT-108A/B/C) [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.1: Pairwise Discrepancy Computation for MeltTempZ8 *)
rTMR_MeltTempZ8_DiffAB := ABS(rTT108A_MeltTempZ8 - rTT108B_MeltTempZ8);
rTMR_MeltTempZ8_DiffBC := ABS(rTT108B_MeltTempZ8 - rTT108C_MeltTempZ8);
rTMR_MeltTempZ8_DiffCA := ABS(rTT108C_MeltTempZ8 - rTT108A_MeltTempZ8);

(* Step 1.2: Channel Discrepancy Debounce Integration Timers *)
IF (rTMR_MeltTempZ8_DiffAB > rTMR_MeltTempZ8_Threshold) THEN
    tTMR_MeltTempZ8_TimerAB := tTMR_MeltTempZ8_TimerAB + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltTempZ8_TimerAB > rTMR_MeltTempZ8_TripDelay) THEN
        tTMR_MeltTempZ8_TimerAB := rTMR_MeltTempZ8_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltTempZ8_TimerAB > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltTempZ8_TimerAB := tTMR_MeltTempZ8_TimerAB - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltTempZ8_TimerAB := T#0ms;
    END_IF;
END_IF;

IF (rTMR_MeltTempZ8_DiffBC > rTMR_MeltTempZ8_Threshold) THEN
    tTMR_MeltTempZ8_TimerBC := tTMR_MeltTempZ8_TimerBC + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltTempZ8_TimerBC > rTMR_MeltTempZ8_TripDelay) THEN
        tTMR_MeltTempZ8_TimerBC := rTMR_MeltTempZ8_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltTempZ8_TimerBC > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltTempZ8_TimerBC := tTMR_MeltTempZ8_TimerBC - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltTempZ8_TimerBC := T#0ms;
    END_IF;
END_IF;

IF (rTMR_MeltTempZ8_DiffCA > rTMR_MeltTempZ8_Threshold) THEN
    tTMR_MeltTempZ8_TimerCA := tTMR_MeltTempZ8_TimerCA + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MeltTempZ8_TimerCA > rTMR_MeltTempZ8_TripDelay) THEN
        tTMR_MeltTempZ8_TimerCA := rTMR_MeltTempZ8_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MeltTempZ8_TimerCA > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MeltTempZ8_TimerCA := tTMR_MeltTempZ8_TimerCA - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MeltTempZ8_TimerCA := T#0ms;
    END_IF;
END_IF;

(* Step 1.3: Fault Isolation Logic for MeltTempZ8 Triad *)
bTMR_MeltTempZ8_ChA_Discrepant := (tTMR_MeltTempZ8_TimerAB >= rTMR_MeltTempZ8_TripDelay) AND (tTMR_MeltTempZ8_TimerCA >= rTMR_MeltTempZ8_TripDelay) AND (tTMR_MeltTempZ8_TimerBC < rTMR_MeltTempZ8_TripDelay);
bTMR_MeltTempZ8_ChB_Discrepant := (tTMR_MeltTempZ8_TimerAB >= rTMR_MeltTempZ8_TripDelay) AND (tTMR_MeltTempZ8_TimerBC >= rTMR_MeltTempZ8_TripDelay) AND (tTMR_MeltTempZ8_TimerCA < rTMR_MeltTempZ8_TripDelay);
bTMR_MeltTempZ8_ChC_Discrepant := (tTMR_MeltTempZ8_TimerBC >= rTMR_MeltTempZ8_TripDelay) AND (tTMR_MeltTempZ8_TimerCA >= rTMR_MeltTempZ8_TripDelay) AND (tTMR_MeltTempZ8_TimerAB < rTMR_MeltTempZ8_TripDelay);

(* Step 1.4: Channel Health Evaluation & Degradation Count *)
iTMR_MeltTempZ8_HealthyCount := 0;
IF (bTT108A_Valid AND NOT bTMR_MeltTempZ8_ChA_Discrepant) THEN
    iTMR_MeltTempZ8_HealthyCount := iTMR_MeltTempZ8_HealthyCount + 1;
END_IF;
IF (bTT108B_Valid AND NOT bTMR_MeltTempZ8_ChB_Discrepant) THEN
    iTMR_MeltTempZ8_HealthyCount := iTMR_MeltTempZ8_HealthyCount + 1;
END_IF;
IF (bTT108C_Valid AND NOT bTMR_MeltTempZ8_ChC_Discrepant) THEN
    iTMR_MeltTempZ8_HealthyCount := iTMR_MeltTempZ8_HealthyCount + 1;
END_IF;

(* Step 1.5: Median / Mean Voting Algorithm & Bumpless Failover for MeltTempZ8 *)
IF (iTMR_MeltTempZ8_HealthyCount = 3) THEN
    bTMR_MeltTempZ8_Degraded := FALSE;
    bTMR_MeltTempZ8_CriticalFail := FALSE;
    (* 2oo3 Median Voting across all 3 healthy channels *)
    IF ((rTT108A_MeltTempZ8 >= rTT108B_MeltTempZ8 AND rTT108A_MeltTempZ8 <= rTT108C_MeltTempZ8) OR (rTT108A_MeltTempZ8 >= rTT108C_MeltTempZ8 AND rTT108A_MeltTempZ8 <= rTT108B_MeltTempZ8)) THEN
        rTempAcc := rTT108A_MeltTempZ8;
    ELSIF ((rTT108B_MeltTempZ8 >= rTT108A_MeltTempZ8 AND rTT108B_MeltTempZ8 <= rTT108C_MeltTempZ8) OR (rTT108B_MeltTempZ8 >= rTT108C_MeltTempZ8 AND rTT108B_MeltTempZ8 <= rTT108A_MeltTempZ8)) THEN
        rTempAcc := rTT108B_MeltTempZ8;
    ELSE
        rTempAcc := rTT108C_MeltTempZ8;
    END_IF;
ELSIF (iTMR_MeltTempZ8_HealthyCount = 2) THEN
    bTMR_MeltTempZ8_Degraded := TRUE;
    bTMR_MeltTempZ8_CriticalFail := FALSE;
    (* 1oo2 Average Voting between the 2 remaining healthy channels *)
    IF (NOT bTT108A_Valid OR bTMR_MeltTempZ8_ChA_Discrepant) THEN
        rTempAcc := (rTT108B_MeltTempZ8 + rTT108C_MeltTempZ8) * 0.5;
    ELSIF (NOT bTT108B_Valid OR bTMR_MeltTempZ8_ChB_Discrepant) THEN
        rTempAcc := (rTT108A_MeltTempZ8 + rTT108C_MeltTempZ8) * 0.5;
    ELSE
        rTempAcc := (rTT108A_MeltTempZ8 + rTT108B_MeltTempZ8) * 0.5;
    END_IF;
ELSIF (iTMR_MeltTempZ8_HealthyCount = 1) THEN
    bTMR_MeltTempZ8_Degraded := TRUE;
    bTMR_MeltTempZ8_CriticalFail := FALSE;
    (* Single healthy sensor remaining - degraded fallback *)
    IF (bTT108A_Valid AND NOT bTMR_MeltTempZ8_ChA_Discrepant) THEN
        rTempAcc := rTT108A_MeltTempZ8;
    ELSIF (bTT108B_Valid AND NOT bTMR_MeltTempZ8_ChB_Discrepant) THEN
        rTempAcc := rTT108B_MeltTempZ8;
    ELSE
        rTempAcc := rTT108C_MeltTempZ8;
    END_IF;
ELSE
    (* Critical Sensor Triad Failure: All 3 channels discrepant or invalid *)
    bTMR_MeltTempZ8_Degraded := TRUE;
    bTMR_MeltTempZ8_CriticalFail := TRUE;
    rTempAcc := 220.0; (* Safe fallback state *)
END_IF;

(* Step 1.6: Dynamic Slew Rate Limiter & First-Order Filter for MeltTempZ8 *)
rTempDelta := rTempAcc - rTMR_MeltTempZ8_VotedVal;
IF (rTempDelta > (5.0 * rCycleTime)) THEN
    rTMR_MeltTempZ8_VotedVal := rTMR_MeltTempZ8_VotedVal + (5.0 * rCycleTime);
ELSIF (rTempDelta < -(5.0 * rCycleTime)) THEN
    rTMR_MeltTempZ8_VotedVal := rTMR_MeltTempZ8_VotedVal - (5.0 * rCycleTime);
ELSE
    (* Low-pass bumpless filter: alpha = 0.85 *)
    rTMR_MeltTempZ8_VotedVal := (0.15 * rTMR_MeltTempZ8_VotedVal) + (0.85 * rTempAcc);
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: MAIN DRIVE MOTOR ELECTROMAGNETIC TORQUE ESTIMATORS (TQ-101A/B/C) [Nm] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.1: Pairwise Discrepancy Computation for MotorTorque *)
rTMR_MotorTorque_DiffAB := ABS(rTQ101A_MotorTorque - rTQ101B_MotorTorque);
rTMR_MotorTorque_DiffBC := ABS(rTQ101B_MotorTorque - rTQ101C_MotorTorque);
rTMR_MotorTorque_DiffCA := ABS(rTQ101C_MotorTorque - rTQ101A_MotorTorque);

(* Step 1.2: Channel Discrepancy Debounce Integration Timers *)
IF (rTMR_MotorTorque_DiffAB > rTMR_MotorTorque_Threshold) THEN
    tTMR_MotorTorque_TimerAB := tTMR_MotorTorque_TimerAB + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MotorTorque_TimerAB > rTMR_MotorTorque_TripDelay) THEN
        tTMR_MotorTorque_TimerAB := rTMR_MotorTorque_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MotorTorque_TimerAB > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MotorTorque_TimerAB := tTMR_MotorTorque_TimerAB - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MotorTorque_TimerAB := T#0ms;
    END_IF;
END_IF;

IF (rTMR_MotorTorque_DiffBC > rTMR_MotorTorque_Threshold) THEN
    tTMR_MotorTorque_TimerBC := tTMR_MotorTorque_TimerBC + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MotorTorque_TimerBC > rTMR_MotorTorque_TripDelay) THEN
        tTMR_MotorTorque_TimerBC := rTMR_MotorTorque_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MotorTorque_TimerBC > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MotorTorque_TimerBC := tTMR_MotorTorque_TimerBC - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MotorTorque_TimerBC := T#0ms;
    END_IF;
END_IF;

IF (rTMR_MotorTorque_DiffCA > rTMR_MotorTorque_Threshold) THEN
    tTMR_MotorTorque_TimerCA := tTMR_MotorTorque_TimerCA + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_MotorTorque_TimerCA > rTMR_MotorTorque_TripDelay) THEN
        tTMR_MotorTorque_TimerCA := rTMR_MotorTorque_TripDelay;
    END_IF;
ELSE
    IF (tTMR_MotorTorque_TimerCA > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_MotorTorque_TimerCA := tTMR_MotorTorque_TimerCA - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_MotorTorque_TimerCA := T#0ms;
    END_IF;
END_IF;

(* Step 1.3: Fault Isolation Logic for MotorTorque Triad *)
bTMR_MotorTorque_ChA_Discrepant := (tTMR_MotorTorque_TimerAB >= rTMR_MotorTorque_TripDelay) AND (tTMR_MotorTorque_TimerCA >= rTMR_MotorTorque_TripDelay) AND (tTMR_MotorTorque_TimerBC < rTMR_MotorTorque_TripDelay);
bTMR_MotorTorque_ChB_Discrepant := (tTMR_MotorTorque_TimerAB >= rTMR_MotorTorque_TripDelay) AND (tTMR_MotorTorque_TimerBC >= rTMR_MotorTorque_TripDelay) AND (tTMR_MotorTorque_TimerCA < rTMR_MotorTorque_TripDelay);
bTMR_MotorTorque_ChC_Discrepant := (tTMR_MotorTorque_TimerBC >= rTMR_MotorTorque_TripDelay) AND (tTMR_MotorTorque_TimerCA >= rTMR_MotorTorque_TripDelay) AND (tTMR_MotorTorque_TimerAB < rTMR_MotorTorque_TripDelay);

(* Step 1.4: Channel Health Evaluation & Degradation Count *)
iTMR_MotorTorque_HealthyCount := 0;
IF (bTQ101A_Valid AND NOT bTMR_MotorTorque_ChA_Discrepant) THEN
    iTMR_MotorTorque_HealthyCount := iTMR_MotorTorque_HealthyCount + 1;
END_IF;
IF (bTQ101B_Valid AND NOT bTMR_MotorTorque_ChB_Discrepant) THEN
    iTMR_MotorTorque_HealthyCount := iTMR_MotorTorque_HealthyCount + 1;
END_IF;
IF (bTQ101C_Valid AND NOT bTMR_MotorTorque_ChC_Discrepant) THEN
    iTMR_MotorTorque_HealthyCount := iTMR_MotorTorque_HealthyCount + 1;
END_IF;

(* Step 1.5: Median / Mean Voting Algorithm & Bumpless Failover for MotorTorque *)
IF (iTMR_MotorTorque_HealthyCount = 3) THEN
    bTMR_MotorTorque_Degraded := FALSE;
    bTMR_MotorTorque_CriticalFail := FALSE;
    (* 2oo3 Median Voting across all 3 healthy channels *)
    IF ((rTQ101A_MotorTorque >= rTQ101B_MotorTorque AND rTQ101A_MotorTorque <= rTQ101C_MotorTorque) OR (rTQ101A_MotorTorque >= rTQ101C_MotorTorque AND rTQ101A_MotorTorque <= rTQ101B_MotorTorque)) THEN
        rTempAcc := rTQ101A_MotorTorque;
    ELSIF ((rTQ101B_MotorTorque >= rTQ101A_MotorTorque AND rTQ101B_MotorTorque <= rTQ101C_MotorTorque) OR (rTQ101B_MotorTorque >= rTQ101C_MotorTorque AND rTQ101B_MotorTorque <= rTQ101A_MotorTorque)) THEN
        rTempAcc := rTQ101B_MotorTorque;
    ELSE
        rTempAcc := rTQ101C_MotorTorque;
    END_IF;
ELSIF (iTMR_MotorTorque_HealthyCount = 2) THEN
    bTMR_MotorTorque_Degraded := TRUE;
    bTMR_MotorTorque_CriticalFail := FALSE;
    (* 1oo2 Average Voting between the 2 remaining healthy channels *)
    IF (NOT bTQ101A_Valid OR bTMR_MotorTorque_ChA_Discrepant) THEN
        rTempAcc := (rTQ101B_MotorTorque + rTQ101C_MotorTorque) * 0.5;
    ELSIF (NOT bTQ101B_Valid OR bTMR_MotorTorque_ChB_Discrepant) THEN
        rTempAcc := (rTQ101A_MotorTorque + rTQ101C_MotorTorque) * 0.5;
    ELSE
        rTempAcc := (rTQ101A_MotorTorque + rTQ101B_MotorTorque) * 0.5;
    END_IF;
ELSIF (iTMR_MotorTorque_HealthyCount = 1) THEN
    bTMR_MotorTorque_Degraded := TRUE;
    bTMR_MotorTorque_CriticalFail := FALSE;
    (* Single healthy sensor remaining - degraded fallback *)
    IF (bTQ101A_Valid AND NOT bTMR_MotorTorque_ChA_Discrepant) THEN
        rTempAcc := rTQ101A_MotorTorque;
    ELSIF (bTQ101B_Valid AND NOT bTMR_MotorTorque_ChB_Discrepant) THEN
        rTempAcc := rTQ101B_MotorTorque;
    ELSE
        rTempAcc := rTQ101C_MotorTorque;
    END_IF;
ELSE
    (* Critical Sensor Triad Failure: All 3 channels discrepant or invalid *)
    bTMR_MotorTorque_Degraded := TRUE;
    bTMR_MotorTorque_CriticalFail := TRUE;
    rTempAcc := 1500.0; (* Safe fallback state *)
END_IF;

(* Step 1.6: Dynamic Slew Rate Limiter & First-Order Filter for MotorTorque *)
rTempDelta := rTempAcc - rTMR_MotorTorque_VotedVal;
IF (rTempDelta > (800.0 * rCycleTime)) THEN
    rTMR_MotorTorque_VotedVal := rTMR_MotorTorque_VotedVal + (800.0 * rCycleTime);
ELSIF (rTempDelta < -(800.0 * rCycleTime)) THEN
    rTMR_MotorTorque_VotedVal := rTMR_MotorTorque_VotedVal - (800.0 * rCycleTime);
ELSE
    (* Low-pass bumpless filter: alpha = 0.85 *)
    rTMR_MotorTorque_VotedVal := (0.15 * rTMR_MotorTorque_VotedVal) + (0.85 * rTempAcc);
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: VACUUM DEVOLATILIZATION VENT HEADER TRANSMITTERS (PV-101A/B/C) [mbar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.1: Pairwise Discrepancy Computation for VacuumPress *)
rTMR_VacuumPress_DiffAB := ABS(rPV101A_VacuumPress - rPV101B_VacuumPress);
rTMR_VacuumPress_DiffBC := ABS(rPV101B_VacuumPress - rPV101C_VacuumPress);
rTMR_VacuumPress_DiffCA := ABS(rPV101C_VacuumPress - rPV101A_VacuumPress);

(* Step 1.2: Channel Discrepancy Debounce Integration Timers *)
IF (rTMR_VacuumPress_DiffAB > rTMR_VacuumPress_Threshold) THEN
    tTMR_VacuumPress_TimerAB := tTMR_VacuumPress_TimerAB + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_VacuumPress_TimerAB > rTMR_VacuumPress_TripDelay) THEN
        tTMR_VacuumPress_TimerAB := rTMR_VacuumPress_TripDelay;
    END_IF;
ELSE
    IF (tTMR_VacuumPress_TimerAB > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_VacuumPress_TimerAB := tTMR_VacuumPress_TimerAB - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_VacuumPress_TimerAB := T#0ms;
    END_IF;
END_IF;

IF (rTMR_VacuumPress_DiffBC > rTMR_VacuumPress_Threshold) THEN
    tTMR_VacuumPress_TimerBC := tTMR_VacuumPress_TimerBC + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_VacuumPress_TimerBC > rTMR_VacuumPress_TripDelay) THEN
        tTMR_VacuumPress_TimerBC := rTMR_VacuumPress_TripDelay;
    END_IF;
ELSE
    IF (tTMR_VacuumPress_TimerBC > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_VacuumPress_TimerBC := tTMR_VacuumPress_TimerBC - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_VacuumPress_TimerBC := T#0ms;
    END_IF;
END_IF;

IF (rTMR_VacuumPress_DiffCA > rTMR_VacuumPress_Threshold) THEN
    tTMR_VacuumPress_TimerCA := tTMR_VacuumPress_TimerCA + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_VacuumPress_TimerCA > rTMR_VacuumPress_TripDelay) THEN
        tTMR_VacuumPress_TimerCA := rTMR_VacuumPress_TripDelay;
    END_IF;
ELSE
    IF (tTMR_VacuumPress_TimerCA > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_VacuumPress_TimerCA := tTMR_VacuumPress_TimerCA - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_VacuumPress_TimerCA := T#0ms;
    END_IF;
END_IF;

(* Step 1.3: Fault Isolation Logic for VacuumPress Triad *)
bTMR_VacuumPress_ChA_Discrepant := (tTMR_VacuumPress_TimerAB >= rTMR_VacuumPress_TripDelay) AND (tTMR_VacuumPress_TimerCA >= rTMR_VacuumPress_TripDelay) AND (tTMR_VacuumPress_TimerBC < rTMR_VacuumPress_TripDelay);
bTMR_VacuumPress_ChB_Discrepant := (tTMR_VacuumPress_TimerAB >= rTMR_VacuumPress_TripDelay) AND (tTMR_VacuumPress_TimerBC >= rTMR_VacuumPress_TripDelay) AND (tTMR_VacuumPress_TimerCA < rTMR_VacuumPress_TripDelay);
bTMR_VacuumPress_ChC_Discrepant := (tTMR_VacuumPress_TimerBC >= rTMR_VacuumPress_TripDelay) AND (tTMR_VacuumPress_TimerCA >= rTMR_VacuumPress_TripDelay) AND (tTMR_VacuumPress_TimerAB < rTMR_VacuumPress_TripDelay);

(* Step 1.4: Channel Health Evaluation & Degradation Count *)
iTMR_VacuumPress_HealthyCount := 0;
IF (bPV101A_Valid AND NOT bTMR_VacuumPress_ChA_Discrepant) THEN
    iTMR_VacuumPress_HealthyCount := iTMR_VacuumPress_HealthyCount + 1;
END_IF;
IF (bPV101B_Valid AND NOT bTMR_VacuumPress_ChB_Discrepant) THEN
    iTMR_VacuumPress_HealthyCount := iTMR_VacuumPress_HealthyCount + 1;
END_IF;
IF (bPV101C_Valid AND NOT bTMR_VacuumPress_ChC_Discrepant) THEN
    iTMR_VacuumPress_HealthyCount := iTMR_VacuumPress_HealthyCount + 1;
END_IF;

(* Step 1.5: Median / Mean Voting Algorithm & Bumpless Failover for VacuumPress *)
IF (iTMR_VacuumPress_HealthyCount = 3) THEN
    bTMR_VacuumPress_Degraded := FALSE;
    bTMR_VacuumPress_CriticalFail := FALSE;
    (* 2oo3 Median Voting across all 3 healthy channels *)
    IF ((rPV101A_VacuumPress >= rPV101B_VacuumPress AND rPV101A_VacuumPress <= rPV101C_VacuumPress) OR (rPV101A_VacuumPress >= rPV101C_VacuumPress AND rPV101A_VacuumPress <= rPV101B_VacuumPress)) THEN
        rTempAcc := rPV101A_VacuumPress;
    ELSIF ((rPV101B_VacuumPress >= rPV101A_VacuumPress AND rPV101B_VacuumPress <= rPV101C_VacuumPress) OR (rPV101B_VacuumPress >= rPV101C_VacuumPress AND rPV101B_VacuumPress <= rPV101A_VacuumPress)) THEN
        rTempAcc := rPV101B_VacuumPress;
    ELSE
        rTempAcc := rPV101C_VacuumPress;
    END_IF;
ELSIF (iTMR_VacuumPress_HealthyCount = 2) THEN
    bTMR_VacuumPress_Degraded := TRUE;
    bTMR_VacuumPress_CriticalFail := FALSE;
    (* 1oo2 Average Voting between the 2 remaining healthy channels *)
    IF (NOT bPV101A_Valid OR bTMR_VacuumPress_ChA_Discrepant) THEN
        rTempAcc := (rPV101B_VacuumPress + rPV101C_VacuumPress) * 0.5;
    ELSIF (NOT bPV101B_Valid OR bTMR_VacuumPress_ChB_Discrepant) THEN
        rTempAcc := (rPV101A_VacuumPress + rPV101C_VacuumPress) * 0.5;
    ELSE
        rTempAcc := (rPV101A_VacuumPress + rPV101B_VacuumPress) * 0.5;
    END_IF;
ELSIF (iTMR_VacuumPress_HealthyCount = 1) THEN
    bTMR_VacuumPress_Degraded := TRUE;
    bTMR_VacuumPress_CriticalFail := FALSE;
    (* Single healthy sensor remaining - degraded fallback *)
    IF (bPV101A_Valid AND NOT bTMR_VacuumPress_ChA_Discrepant) THEN
        rTempAcc := rPV101A_VacuumPress;
    ELSIF (bPV101B_Valid AND NOT bTMR_VacuumPress_ChB_Discrepant) THEN
        rTempAcc := rPV101B_VacuumPress;
    ELSE
        rTempAcc := rPV101C_VacuumPress;
    END_IF;
ELSE
    (* Critical Sensor Triad Failure: All 3 channels discrepant or invalid *)
    bTMR_VacuumPress_Degraded := TRUE;
    bTMR_VacuumPress_CriticalFail := TRUE;
    rTempAcc := 50.0; (* Safe fallback state *)
END_IF;

(* Step 1.6: Dynamic Slew Rate Limiter & First-Order Filter for VacuumPress *)
rTempDelta := rTempAcc - rTMR_VacuumPress_VotedVal;
IF (rTempDelta > (150.0 * rCycleTime)) THEN
    rTMR_VacuumPress_VotedVal := rTMR_VacuumPress_VotedVal + (150.0 * rCycleTime);
ELSIF (rTempDelta < -(150.0 * rCycleTime)) THEN
    rTMR_VacuumPress_VotedVal := rTMR_VacuumPress_VotedVal - (150.0 * rCycleTime);
ELSE
    (* Low-pass bumpless filter: alpha = 0.85 *)
    rTMR_VacuumPress_VotedVal := (0.15 * rTMR_VacuumPress_VotedVal) + (0.85 * rTempAcc);
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: FEEDER 1 BASE RESIN LOSS-IN-WEIGHT LOAD CELLS (LC-101A/B/C) [kg] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.1: Pairwise Discrepancy Computation for Feeder1LoadCell *)
rTMR_Feeder1LoadCell_DiffAB := ABS(rLC101A_BaseResinMass - rLC101B_BaseResinMass);
rTMR_Feeder1LoadCell_DiffBC := ABS(rLC101B_BaseResinMass - rLC101C_BaseResinMass);
rTMR_Feeder1LoadCell_DiffCA := ABS(rLC101C_BaseResinMass - rLC101A_BaseResinMass);

(* Step 1.2: Channel Discrepancy Debounce Integration Timers *)
IF (rTMR_Feeder1LoadCell_DiffAB > rTMR_Feeder1LoadCell_Threshold) THEN
    tTMR_Feeder1LoadCell_TimerAB := tTMR_Feeder1LoadCell_TimerAB + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_Feeder1LoadCell_TimerAB > rTMR_Feeder1LoadCell_TripDelay) THEN
        tTMR_Feeder1LoadCell_TimerAB := rTMR_Feeder1LoadCell_TripDelay;
    END_IF;
ELSE
    IF (tTMR_Feeder1LoadCell_TimerAB > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_Feeder1LoadCell_TimerAB := tTMR_Feeder1LoadCell_TimerAB - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_Feeder1LoadCell_TimerAB := T#0ms;
    END_IF;
END_IF;

IF (rTMR_Feeder1LoadCell_DiffBC > rTMR_Feeder1LoadCell_Threshold) THEN
    tTMR_Feeder1LoadCell_TimerBC := tTMR_Feeder1LoadCell_TimerBC + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_Feeder1LoadCell_TimerBC > rTMR_Feeder1LoadCell_TripDelay) THEN
        tTMR_Feeder1LoadCell_TimerBC := rTMR_Feeder1LoadCell_TripDelay;
    END_IF;
ELSE
    IF (tTMR_Feeder1LoadCell_TimerBC > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_Feeder1LoadCell_TimerBC := tTMR_Feeder1LoadCell_TimerBC - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_Feeder1LoadCell_TimerBC := T#0ms;
    END_IF;
END_IF;

IF (rTMR_Feeder1LoadCell_DiffCA > rTMR_Feeder1LoadCell_Threshold) THEN
    tTMR_Feeder1LoadCell_TimerCA := tTMR_Feeder1LoadCell_TimerCA + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_Feeder1LoadCell_TimerCA > rTMR_Feeder1LoadCell_TripDelay) THEN
        tTMR_Feeder1LoadCell_TimerCA := rTMR_Feeder1LoadCell_TripDelay;
    END_IF;
ELSE
    IF (tTMR_Feeder1LoadCell_TimerCA > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_Feeder1LoadCell_TimerCA := tTMR_Feeder1LoadCell_TimerCA - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_Feeder1LoadCell_TimerCA := T#0ms;
    END_IF;
END_IF;

(* Step 1.3: Fault Isolation Logic for Feeder1LoadCell Triad *)
bTMR_Feeder1LoadCell_ChA_Discrepant := (tTMR_Feeder1LoadCell_TimerAB >= rTMR_Feeder1LoadCell_TripDelay) AND (tTMR_Feeder1LoadCell_TimerCA >= rTMR_Feeder1LoadCell_TripDelay) AND (tTMR_Feeder1LoadCell_TimerBC < rTMR_Feeder1LoadCell_TripDelay);
bTMR_Feeder1LoadCell_ChB_Discrepant := (tTMR_Feeder1LoadCell_TimerAB >= rTMR_Feeder1LoadCell_TripDelay) AND (tTMR_Feeder1LoadCell_TimerBC >= rTMR_Feeder1LoadCell_TripDelay) AND (tTMR_Feeder1LoadCell_TimerCA < rTMR_Feeder1LoadCell_TripDelay);
bTMR_Feeder1LoadCell_ChC_Discrepant := (tTMR_Feeder1LoadCell_TimerBC >= rTMR_Feeder1LoadCell_TripDelay) AND (tTMR_Feeder1LoadCell_TimerCA >= rTMR_Feeder1LoadCell_TripDelay) AND (tTMR_Feeder1LoadCell_TimerAB < rTMR_Feeder1LoadCell_TripDelay);

(* Step 1.4: Channel Health Evaluation & Degradation Count *)
iTMR_Feeder1LoadCell_HealthyCount := 0;
IF (bFeeder1_RefillValveClosed AND NOT bTMR_Feeder1LoadCell_ChA_Discrepant) THEN
    iTMR_Feeder1LoadCell_HealthyCount := iTMR_Feeder1LoadCell_HealthyCount + 1;
END_IF;
IF (bFeeder1_RefillValveClosed AND NOT bTMR_Feeder1LoadCell_ChB_Discrepant) THEN
    iTMR_Feeder1LoadCell_HealthyCount := iTMR_Feeder1LoadCell_HealthyCount + 1;
END_IF;
IF (bFeeder1_RefillValveClosed AND NOT bTMR_Feeder1LoadCell_ChC_Discrepant) THEN
    iTMR_Feeder1LoadCell_HealthyCount := iTMR_Feeder1LoadCell_HealthyCount + 1;
END_IF;

(* Step 1.5: Median / Mean Voting Algorithm & Bumpless Failover for Feeder1LoadCell *)
IF (iTMR_Feeder1LoadCell_HealthyCount = 3) THEN
    bTMR_Feeder1LoadCell_Degraded := FALSE;
    bTMR_Feeder1LoadCell_CriticalFail := FALSE;
    (* 2oo3 Median Voting across all 3 healthy channels *)
    IF ((rLC101A_BaseResinMass >= rLC101B_BaseResinMass AND rLC101A_BaseResinMass <= rLC101C_BaseResinMass) OR (rLC101A_BaseResinMass >= rLC101C_BaseResinMass AND rLC101A_BaseResinMass <= rLC101B_BaseResinMass)) THEN
        rTempAcc := rLC101A_BaseResinMass;
    ELSIF ((rLC101B_BaseResinMass >= rLC101A_BaseResinMass AND rLC101B_BaseResinMass <= rLC101C_BaseResinMass) OR (rLC101B_BaseResinMass >= rLC101C_BaseResinMass AND rLC101B_BaseResinMass <= rLC101A_BaseResinMass)) THEN
        rTempAcc := rLC101B_BaseResinMass;
    ELSE
        rTempAcc := rLC101C_BaseResinMass;
    END_IF;
ELSIF (iTMR_Feeder1LoadCell_HealthyCount = 2) THEN
    bTMR_Feeder1LoadCell_Degraded := TRUE;
    bTMR_Feeder1LoadCell_CriticalFail := FALSE;
    (* 1oo2 Average Voting between the 2 remaining healthy channels *)
    IF (NOT bFeeder1_RefillValveClosed OR bTMR_Feeder1LoadCell_ChA_Discrepant) THEN
        rTempAcc := (rLC101B_BaseResinMass + rLC101C_BaseResinMass) * 0.5;
    ELSIF (NOT bFeeder1_RefillValveClosed OR bTMR_Feeder1LoadCell_ChB_Discrepant) THEN
        rTempAcc := (rLC101A_BaseResinMass + rLC101C_BaseResinMass) * 0.5;
    ELSE
        rTempAcc := (rLC101A_BaseResinMass + rLC101B_BaseResinMass) * 0.5;
    END_IF;
ELSIF (iTMR_Feeder1LoadCell_HealthyCount = 1) THEN
    bTMR_Feeder1LoadCell_Degraded := TRUE;
    bTMR_Feeder1LoadCell_CriticalFail := FALSE;
    (* Single healthy sensor remaining - degraded fallback *)
    IF (bFeeder1_RefillValveClosed AND NOT bTMR_Feeder1LoadCell_ChA_Discrepant) THEN
        rTempAcc := rLC101A_BaseResinMass;
    ELSIF (bFeeder1_RefillValveClosed AND NOT bTMR_Feeder1LoadCell_ChB_Discrepant) THEN
        rTempAcc := rLC101B_BaseResinMass;
    ELSE
        rTempAcc := rLC101C_BaseResinMass;
    END_IF;
ELSE
    (* Critical Sensor Triad Failure: All 3 channels discrepant or invalid *)
    bTMR_Feeder1LoadCell_Degraded := TRUE;
    bTMR_Feeder1LoadCell_CriticalFail := TRUE;
    rTempAcc := 450.0; (* Safe fallback state *)
END_IF;

(* Step 1.6: Dynamic Slew Rate Limiter & First-Order Filter for Feeder1LoadCell *)
rTempDelta := rTempAcc - rTMR_Feeder1LoadCell_VotedVal;
IF (rTempDelta > (20.0 * rCycleTime)) THEN
    rTMR_Feeder1LoadCell_VotedVal := rTMR_Feeder1LoadCell_VotedVal + (20.0 * rCycleTime);
ELSIF (rTempDelta < -(20.0 * rCycleTime)) THEN
    rTMR_Feeder1LoadCell_VotedVal := rTMR_Feeder1LoadCell_VotedVal - (20.0 * rCycleTime);
ELSE
    (* Low-pass bumpless filter: alpha = 0.85 *)
    rTMR_Feeder1LoadCell_VotedVal := (0.15 * rTMR_Feeder1LoadCell_VotedVal) + (0.85 * rTempAcc);
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* 2oo3 TMR SUB-SYSTEM: FEEDER 2 GLASS FIBER SIDE-FEEDER LOAD CELLS (LC-102A/B/C) [kg] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.1: Pairwise Discrepancy Computation for Feeder2LoadCell *)
rTMR_Feeder2LoadCell_DiffAB := ABS(rLC102A_GlassFiberMass - rLC102B_GlassFiberMass);
rTMR_Feeder2LoadCell_DiffBC := ABS(rLC102B_GlassFiberMass - rLC102C_GlassFiberMass);
rTMR_Feeder2LoadCell_DiffCA := ABS(rLC102C_GlassFiberMass - rLC102A_GlassFiberMass);

(* Step 1.2: Channel Discrepancy Debounce Integration Timers *)
IF (rTMR_Feeder2LoadCell_DiffAB > rTMR_Feeder2LoadCell_Threshold) THEN
    tTMR_Feeder2LoadCell_TimerAB := tTMR_Feeder2LoadCell_TimerAB + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_Feeder2LoadCell_TimerAB > rTMR_Feeder2LoadCell_TripDelay) THEN
        tTMR_Feeder2LoadCell_TimerAB := rTMR_Feeder2LoadCell_TripDelay;
    END_IF;
ELSE
    IF (tTMR_Feeder2LoadCell_TimerAB > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_Feeder2LoadCell_TimerAB := tTMR_Feeder2LoadCell_TimerAB - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_Feeder2LoadCell_TimerAB := T#0ms;
    END_IF;
END_IF;

IF (rTMR_Feeder2LoadCell_DiffBC > rTMR_Feeder2LoadCell_Threshold) THEN
    tTMR_Feeder2LoadCell_TimerBC := tTMR_Feeder2LoadCell_TimerBC + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_Feeder2LoadCell_TimerBC > rTMR_Feeder2LoadCell_TripDelay) THEN
        tTMR_Feeder2LoadCell_TimerBC := rTMR_Feeder2LoadCell_TripDelay;
    END_IF;
ELSE
    IF (tTMR_Feeder2LoadCell_TimerBC > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_Feeder2LoadCell_TimerBC := tTMR_Feeder2LoadCell_TimerBC - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_Feeder2LoadCell_TimerBC := T#0ms;
    END_IF;
END_IF;

IF (rTMR_Feeder2LoadCell_DiffCA > rTMR_Feeder2LoadCell_Threshold) THEN
    tTMR_Feeder2LoadCell_TimerCA := tTMR_Feeder2LoadCell_TimerCA + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tTMR_Feeder2LoadCell_TimerCA > rTMR_Feeder2LoadCell_TripDelay) THEN
        tTMR_Feeder2LoadCell_TimerCA := rTMR_Feeder2LoadCell_TripDelay;
    END_IF;
ELSE
    IF (tTMR_Feeder2LoadCell_TimerCA > REAL_TO_TIME(rCycleTime * 1000.0)) THEN
        tTMR_Feeder2LoadCell_TimerCA := tTMR_Feeder2LoadCell_TimerCA - REAL_TO_TIME(rCycleTime * 1000.0);
    ELSE
        tTMR_Feeder2LoadCell_TimerCA := T#0ms;
    END_IF;
END_IF;

(* Step 1.3: Fault Isolation Logic for Feeder2LoadCell Triad *)
bTMR_Feeder2LoadCell_ChA_Discrepant := (tTMR_Feeder2LoadCell_TimerAB >= rTMR_Feeder2LoadCell_TripDelay) AND (tTMR_Feeder2LoadCell_TimerCA >= rTMR_Feeder2LoadCell_TripDelay) AND (tTMR_Feeder2LoadCell_TimerBC < rTMR_Feeder2LoadCell_TripDelay);
bTMR_Feeder2LoadCell_ChB_Discrepant := (tTMR_Feeder2LoadCell_TimerAB >= rTMR_Feeder2LoadCell_TripDelay) AND (tTMR_Feeder2LoadCell_TimerBC >= rTMR_Feeder2LoadCell_TripDelay) AND (tTMR_Feeder2LoadCell_TimerCA < rTMR_Feeder2LoadCell_TripDelay);
bTMR_Feeder2LoadCell_ChC_Discrepant := (tTMR_Feeder2LoadCell_TimerBC >= rTMR_Feeder2LoadCell_TripDelay) AND (tTMR_Feeder2LoadCell_TimerCA >= rTMR_Feeder2LoadCell_TripDelay) AND (tTMR_Feeder2LoadCell_TimerAB < rTMR_Feeder2LoadCell_TripDelay);

(* Step 1.4: Channel Health Evaluation & Degradation Count *)
iTMR_Feeder2LoadCell_HealthyCount := 0;
IF (bFeeder2_RefillValveClosed AND NOT bTMR_Feeder2LoadCell_ChA_Discrepant) THEN
    iTMR_Feeder2LoadCell_HealthyCount := iTMR_Feeder2LoadCell_HealthyCount + 1;
END_IF;
IF (bFeeder2_RefillValveClosed AND NOT bTMR_Feeder2LoadCell_ChB_Discrepant) THEN
    iTMR_Feeder2LoadCell_HealthyCount := iTMR_Feeder2LoadCell_HealthyCount + 1;
END_IF;
IF (bFeeder2_RefillValveClosed AND NOT bTMR_Feeder2LoadCell_ChC_Discrepant) THEN
    iTMR_Feeder2LoadCell_HealthyCount := iTMR_Feeder2LoadCell_HealthyCount + 1;
END_IF;

(* Step 1.5: Median / Mean Voting Algorithm & Bumpless Failover for Feeder2LoadCell *)
IF (iTMR_Feeder2LoadCell_HealthyCount = 3) THEN
    bTMR_Feeder2LoadCell_Degraded := FALSE;
    bTMR_Feeder2LoadCell_CriticalFail := FALSE;
    (* 2oo3 Median Voting across all 3 healthy channels *)
    IF ((rLC102A_GlassFiberMass >= rLC102B_GlassFiberMass AND rLC102A_GlassFiberMass <= rLC102C_GlassFiberMass) OR (rLC102A_GlassFiberMass >= rLC102C_GlassFiberMass AND rLC102A_GlassFiberMass <= rLC102B_GlassFiberMass)) THEN
        rTempAcc := rLC102A_GlassFiberMass;
    ELSIF ((rLC102B_GlassFiberMass >= rLC102A_GlassFiberMass AND rLC102B_GlassFiberMass <= rLC102C_GlassFiberMass) OR (rLC102B_GlassFiberMass >= rLC102C_GlassFiberMass AND rLC102B_GlassFiberMass <= rLC102A_GlassFiberMass)) THEN
        rTempAcc := rLC102B_GlassFiberMass;
    ELSE
        rTempAcc := rLC102C_GlassFiberMass;
    END_IF;
ELSIF (iTMR_Feeder2LoadCell_HealthyCount = 2) THEN
    bTMR_Feeder2LoadCell_Degraded := TRUE;
    bTMR_Feeder2LoadCell_CriticalFail := FALSE;
    (* 1oo2 Average Voting between the 2 remaining healthy channels *)
    IF (NOT bFeeder2_RefillValveClosed OR bTMR_Feeder2LoadCell_ChA_Discrepant) THEN
        rTempAcc := (rLC102B_GlassFiberMass + rLC102C_GlassFiberMass) * 0.5;
    ELSIF (NOT bFeeder2_RefillValveClosed OR bTMR_Feeder2LoadCell_ChB_Discrepant) THEN
        rTempAcc := (rLC102A_GlassFiberMass + rLC102C_GlassFiberMass) * 0.5;
    ELSE
        rTempAcc := (rLC102A_GlassFiberMass + rLC102B_GlassFiberMass) * 0.5;
    END_IF;
ELSIF (iTMR_Feeder2LoadCell_HealthyCount = 1) THEN
    bTMR_Feeder2LoadCell_Degraded := TRUE;
    bTMR_Feeder2LoadCell_CriticalFail := FALSE;
    (* Single healthy sensor remaining - degraded fallback *)
    IF (bFeeder2_RefillValveClosed AND NOT bTMR_Feeder2LoadCell_ChA_Discrepant) THEN
        rTempAcc := rLC102A_GlassFiberMass;
    ELSIF (bFeeder2_RefillValveClosed AND NOT bTMR_Feeder2LoadCell_ChB_Discrepant) THEN
        rTempAcc := rLC102B_GlassFiberMass;
    ELSE
        rTempAcc := rLC102C_GlassFiberMass;
    END_IF;
ELSE
    (* Critical Sensor Triad Failure: All 3 channels discrepant or invalid *)
    bTMR_Feeder2LoadCell_Degraded := TRUE;
    bTMR_Feeder2LoadCell_CriticalFail := TRUE;
    rTempAcc := 250.0; (* Safe fallback state *)
END_IF;

(* Step 1.6: Dynamic Slew Rate Limiter & First-Order Filter for Feeder2LoadCell *)
rTempDelta := rTempAcc - rTMR_Feeder2LoadCell_VotedVal;
IF (rTempDelta > (15.0 * rCycleTime)) THEN
    rTMR_Feeder2LoadCell_VotedVal := rTMR_Feeder2LoadCell_VotedVal + (15.0 * rCycleTime);
ELSIF (rTempDelta < -(15.0 * rCycleTime)) THEN
    rTMR_Feeder2LoadCell_VotedVal := rTMR_Feeder2LoadCell_VotedVal - (15.0 * rCycleTime);
ELSE
    (* Low-pass bumpless filter: alpha = 0.85 *)
    rTMR_Feeder2LoadCell_VotedVal := (0.15 * rTMR_Feeder2LoadCell_VotedVal) + (0.85 * rTempAcc);
END_IF;

(* ========================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & POLYMER RHEOLOGY       *)
(* DISCRETE STATE PROPAGATION: x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]             *)
(* CARREAU-YASUDA VISCOSITY, TADMOR MELTING PROFILE & FLORY-HUGGINS FLASH DEVOLATILIZATION  *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.1: DISCRETE STATE-SPACE MATRIX COEFFICIENT INITIALIZATION (8x8, 8x5)             *)
(* ----------------------------------------------------------------------------------------- *)
IF NOT bInitMatricesDone THEN
    (* Matrix A: 8x8 Discrete State Transition Matrix (Sample period Ts = 10ms) *)
    rMatA[0, 0] := 0.985000; (* A[0,0] *)
    rMatA[0, 1] := 0.021000; (* A[0,1] *)
    rMatA[0, 2] := -0.001500; (* A[0,2] *)
    rMatA[0, 3] := 0.004200; (* A[0,3] *)
    rMatA[0, 4] := 0.000000; (* A[0,4] *)
    rMatA[0, 5] := 0.082000; (* A[0,5] *)
    rMatA[0, 6] := -0.001200; (* A[0,6] *)
    rMatA[0, 7] := 0.000000; (* A[0,7] *)
    rMatA[1, 0] := 0.000000; (* A[1,0] *)
    rMatA[1, 1] := 0.942000; (* A[1,1] *)
    rMatA[1, 2] := 0.000200; (* A[1,2] *)
    rMatA[1, 3] := 0.015000; (* A[1,3] *)
    rMatA[1, 4] := 0.000000; (* A[1,4] *)
    rMatA[1, 5] := 0.000000; (* A[1,5] *)
    rMatA[1, 6] := -0.025000; (* A[1,6] *)
    rMatA[1, 7] := 0.000000; (* A[1,7] *)
    rMatA[2, 0] := -1.450000; (* A[2,0] *)
    rMatA[2, 1] := 0.120000; (* A[2,1] *)
    rMatA[2, 2] := 0.962000; (* A[2,2] *)
    rMatA[2, 3] := -0.085000; (* A[2,3] *)
    rMatA[2, 4] := -12.500000; (* A[2,4] *)
    rMatA[2, 5] := -4.800000; (* A[2,5] *)
    rMatA[2, 6] := 0.000000; (* A[2,6] *)
    rMatA[2, 7] := 0.000000; (* A[2,7] *)
    rMatA[3, 0] := 0.185000; (* A[3,0] *)
    rMatA[3, 1] := 0.420000; (* A[3,1] *)
    rMatA[3, 2] := 0.018500; (* A[3,2] *)
    rMatA[3, 3] := 0.925000; (* A[3,3] *)
    rMatA[3, 4] := 0.000000; (* A[3,4] *)
    rMatA[3, 5] := 0.000000; (* A[3,5] *)
    rMatA[3, 6] := 0.000000; (* A[3,6] *)
    rMatA[3, 7] := 0.000000; (* A[3,7] *)
    rMatA[4, 0] := -0.000800; (* A[4,0] *)
    rMatA[4, 1] := 0.000000; (* A[4,1] *)
    rMatA[4, 2] := 0.000000; (* A[4,2] *)
    rMatA[4, 3] := 0.000000; (* A[4,3] *)
    rMatA[4, 4] := 0.895000; (* A[4,4] *)
    rMatA[4, 5] := 0.000000; (* A[4,5] *)
    rMatA[4, 6] := 0.001500; (* A[4,6] *)
    rMatA[4, 7] := 0.000000; (* A[4,7] *)
    rMatA[5, 0] := 0.000000; (* A[5,0] *)
    rMatA[5, 1] := 0.001800; (* A[5,1] *)
    rMatA[5, 2] := 0.000100; (* A[5,2] *)
    rMatA[5, 3] := 0.000200; (* A[5,3] *)
    rMatA[5, 4] := 0.000000; (* A[5,4] *)
    rMatA[5, 5] := 0.950000; (* A[5,5] *)
    rMatA[5, 6] := 0.000000; (* A[5,6] *)
    rMatA[5, 7] := 0.000000; (* A[5,7] *)
    rMatA[6, 0] := 0.000000; (* A[6,0] *)
    rMatA[6, 1] := 0.150000; (* A[6,1] *)
    rMatA[6, 2] := 0.000000; (* A[6,2] *)
    rMatA[6, 3] := 0.000000; (* A[6,3] *)
    rMatA[6, 4] := 0.000000; (* A[6,4] *)
    rMatA[6, 5] := 0.000000; (* A[6,5] *)
    rMatA[6, 6] := 0.980000; (* A[6,6] *)
    rMatA[6, 7] := 0.000000; (* A[6,7] *)
    rMatA[7, 0] := 0.000000; (* A[7,0] *)
    rMatA[7, 1] := 0.000000; (* A[7,1] *)
    rMatA[7, 2] := 0.000000; (* A[7,2] *)
    rMatA[7, 3] := 0.000000; (* A[7,3] *)
    rMatA[7, 4] := 0.000000; (* A[7,4] *)
    rMatA[7, 5] := 0.000000; (* A[7,5] *)
    rMatA[7, 6] := 0.000000; (* A[7,6] *)
    rMatA[7, 7] := 0.978000; (* A[7,7] *)

    (* Matrix B: 8x5 Input Coupling Matrix *)
    rMatB[0, 0] := 0.045000; (* B[0,0] *)
    rMatB[0, 1] := 0.028000; (* B[0,1] *)
    rMatB[0, 2] := -0.018000; (* B[0,2] *)
    rMatB[0, 3] := 0.000000; (* B[0,3] *)
    rMatB[0, 4] := 0.000000; (* B[0,4] *)
    rMatB[1, 0] := 0.000000; (* B[1,0] *)
    rMatB[1, 1] := -0.035000; (* B[1,1] *)
    rMatB[1, 2] := 0.048000; (* B[1,2] *)
    rMatB[1, 3] := 0.000000; (* B[1,3] *)
    rMatB[1, 4] := -0.022000; (* B[1,4] *)
    rMatB[2, 0] := -0.850000; (* B[2,0] *)
    rMatB[2, 1] := -0.420000; (* B[2,1] *)
    rMatB[2, 2] := 0.310000; (* B[2,2] *)
    rMatB[2, 3] := 0.000000; (* B[2,3] *)
    rMatB[2, 4] := 0.000000; (* B[2,4] *)
    rMatB[3, 0] := 0.000000; (* B[3,0] *)
    rMatB[3, 1] := 0.065000; (* B[3,1] *)
    rMatB[3, 2] := 0.082000; (* B[3,2] *)
    rMatB[3, 3] := 0.000000; (* B[3,3] *)
    rMatB[3, 4] := -0.145000; (* B[3,4] *)
    rMatB[4, 0] := 0.000000; (* B[4,0] *)
    rMatB[4, 1] := 0.000000; (* B[4,1] *)
    rMatB[4, 2] := 0.000500; (* B[4,2] *)
    rMatB[4, 3] := -0.008500; (* B[4,3] *)
    rMatB[4, 4] := 0.000000; (* B[4,4] *)
    rMatB[5, 0] := 0.000000; (* B[5,0] *)
    rMatB[5, 1] := 0.000350; (* B[5,1] *)
    rMatB[5, 2] := -0.000220; (* B[5,2] *)
    rMatB[5, 3] := 0.000000; (* B[5,3] *)
    rMatB[5, 4] := 0.000000; (* B[5,4] *)
    rMatB[6, 0] := 0.000000; (* B[6,0] *)
    rMatB[6, 1] := -0.022000; (* B[6,1] *)
    rMatB[6, 2] := -0.038000; (* B[6,2] *)
    rMatB[6, 3] := 0.000000; (* B[6,3] *)
    rMatB[6, 4] := 0.000000; (* B[6,4] *)
    rMatB[7, 0] := 0.000000; (* B[7,0] *)
    rMatB[7, 1] := 0.000000; (* B[7,1] *)
    rMatB[7, 2] := 0.012000; (* B[7,2] *)
    rMatB[7, 3] := 0.000000; (* B[7,3] *)
    rMatB[7, 4] := 0.000000; (* B[7,4] *)

    (* Matrix C: 8x8 Output Observation Identity/Scaling Matrix *)
    rMatC[0, 0] := 1.0;
    rMatC[0, 1] := 0.0;
    rMatC[0, 2] := 0.0;
    rMatC[0, 3] := 0.0;
    rMatC[0, 4] := 0.0;
    rMatC[0, 5] := 0.0;
    rMatC[0, 6] := 0.0;
    rMatC[0, 7] := 0.0;
    rMatC[1, 0] := 0.0;
    rMatC[1, 1] := 1.0;
    rMatC[1, 2] := 0.0;
    rMatC[1, 3] := 0.0;
    rMatC[1, 4] := 0.0;
    rMatC[1, 5] := 0.0;
    rMatC[1, 6] := 0.0;
    rMatC[1, 7] := 0.0;
    rMatC[2, 0] := 0.0;
    rMatC[2, 1] := 0.0;
    rMatC[2, 2] := 1.0;
    rMatC[2, 3] := 0.0;
    rMatC[2, 4] := 0.0;
    rMatC[2, 5] := 0.0;
    rMatC[2, 6] := 0.0;
    rMatC[2, 7] := 0.0;
    rMatC[3, 0] := 0.0;
    rMatC[3, 1] := 0.0;
    rMatC[3, 2] := 0.0;
    rMatC[3, 3] := 1.0;
    rMatC[3, 4] := 0.0;
    rMatC[3, 5] := 0.0;
    rMatC[3, 6] := 0.0;
    rMatC[3, 7] := 0.0;
    rMatC[4, 0] := 0.0;
    rMatC[4, 1] := 0.0;
    rMatC[4, 2] := 0.0;
    rMatC[4, 3] := 0.0;
    rMatC[4, 4] := 1.0;
    rMatC[4, 5] := 0.0;
    rMatC[4, 6] := 0.0;
    rMatC[4, 7] := 0.0;
    rMatC[5, 0] := 0.0;
    rMatC[5, 1] := 0.0;
    rMatC[5, 2] := 0.0;
    rMatC[5, 3] := 0.0;
    rMatC[5, 4] := 0.0;
    rMatC[5, 5] := 1.0;
    rMatC[5, 6] := 0.0;
    rMatC[5, 7] := 0.0;
    rMatC[6, 0] := 0.0;
    rMatC[6, 1] := 0.0;
    rMatC[6, 2] := 0.0;
    rMatC[6, 3] := 0.0;
    rMatC[6, 4] := 0.0;
    rMatC[6, 5] := 0.0;
    rMatC[6, 6] := 1.0;
    rMatC[6, 7] := 0.0;
    rMatC[7, 0] := 0.0;
    rMatC[7, 1] := 0.0;
    rMatC[7, 2] := 0.0;
    rMatC[7, 3] := 0.0;
    rMatC[7, 4] := 0.0;
    rMatC[7, 5] := 0.0;
    rMatC[7, 6] := 0.0;
    rMatC[7, 7] := 1.0;

    (* Matrix D: 8x5 Direct Feedthrough Matrix *)
    rMatD[0, 0] := 0.0;
    rMatD[0, 1] := 0.0;
    rMatD[0, 2] := 0.0;
    rMatD[0, 3] := 0.0;
    rMatD[0, 4] := 0.0;
    rMatD[1, 0] := 0.0;
    rMatD[1, 1] := 0.0;
    rMatD[1, 2] := 0.0;
    rMatD[1, 3] := 0.0;
    rMatD[1, 4] := 0.0;
    rMatD[2, 0] := 0.0;
    rMatD[2, 1] := 0.0;
    rMatD[2, 2] := 0.0;
    rMatD[2, 3] := 0.0;
    rMatD[2, 4] := 0.0;
    rMatD[3, 0] := 0.0;
    rMatD[3, 1] := 0.0;
    rMatD[3, 2] := 0.0;
    rMatD[3, 3] := 0.0;
    rMatD[3, 4] := 0.0;
    rMatD[4, 0] := 0.0;
    rMatD[4, 1] := 0.0;
    rMatD[4, 2] := 0.0;
    rMatD[4, 3] := 0.0;
    rMatD[4, 4] := 0.0;
    rMatD[5, 0] := 0.0;
    rMatD[5, 1] := 0.0;
    rMatD[5, 2] := 0.0;
    rMatD[5, 3] := 0.0;
    rMatD[5, 4] := 0.0;
    rMatD[6, 0] := 0.0;
    rMatD[6, 1] := 0.0;
    rMatD[6, 2] := 0.0;
    rMatD[6, 3] := 0.0;
    rMatD[6, 4] := 0.0;
    rMatD[7, 0] := 0.0;
    rMatD[7, 1] := 0.0;
    rMatD[7, 2] := 0.0;
    rMatD[7, 3] := 0.0;
    rMatD[7, 4] := 0.0;

    bInitMatricesDone := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.2: VECTOR ASSEMBLY FOR CONTROL INPUTS u[k]                                      *)
(* ----------------------------------------------------------------------------------------- *)
(* Average thermal duty across barrel zones: u[0] *)
rInput_u[0] := ((rBarrelZ01_HeatCmd - rBarrelZ01_CoolCmd) +
                (rBarrelZ02_HeatCmd - rBarrelZ02_CoolCmd) +
                (rBarrelZ03_HeatCmd - rBarrelZ03_CoolCmd) +
                (rBarrelZ04_HeatCmd - rBarrelZ04_CoolCmd) +
                (rBarrelZ05_HeatCmd - rBarrelZ05_CoolCmd) +
                (rBarrelZ06_HeatCmd - rBarrelZ06_CoolCmd) +
                (rBarrelZ07_HeatCmd - rBarrelZ07_CoolCmd) +
                (rBarrelZ08_HeatCmd - rBarrelZ08_CoolCmd) +
                (rBarrelZ09_HeatCmd - rBarrelZ09_CoolCmd) +
                (rBarrelZ10_HeatCmd - rBarrelZ10_CoolCmd) +
                (rBarrelZ11_HeatCmd - rBarrelZ11_CoolCmd) +
                (rBarrelZ12_HeatCmd - rBarrelZ12_CoolCmd)) / 12.0;
rInput_u[1] := rMainScrew_ActSpeed;      (* Extruder screw speed [rpm] *)
rInput_u[2] := rFeeder1_DosingRateCmd + rFeeder2_DosingRateCmd + rFeeder3_DosingRateCmd + rFeeder4_DosingRateCmd; (* Total throughput [kg/h] *)
rInput_u[3] := rVacuumValve_Cmd;         (* Vacuum regulation valve position [%] *)
rInput_u[4] := rGearPump_ActSpeed;       (* Gear pump servo speed [rpm] *)
rCalculated_TotalThroughput := rInput_u[2];

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.3: UNROLLED DISCRETE STATE-SPACE VECTOR PROPAGATION                             *)
(* ----------------------------------------------------------------------------------------- *)
(* Row 0: Compute Next State xNext[0] *)
rState_xNext[0] := (rMatA[0, 0] * rState_x[0]) +
                      (rMatA[0, 1] * rState_x[1]) +
                      (rMatA[0, 2] * rState_x[2]) +
                      (rMatA[0, 3] * rState_x[3]) +
                      (rMatA[0, 4] * rState_x[4]) +
                      (rMatA[0, 5] * rState_x[5]) +
                      (rMatA[0, 6] * rState_x[6]) +
                      (rMatA[0, 7] * rState_x[7]) +
                      (rMatB[0, 0] * rInput_u[0]) +
                      (rMatB[0, 1] * rInput_u[1]) +
                      (rMatB[0, 2] * rInput_u[2]) +
                      (rMatB[0, 3] * rInput_u[3]) +
                      (rMatB[0, 4] * rInput_u[4]);

(* Row 1: Compute Next State xNext[1] *)
rState_xNext[1] := (rMatA[1, 0] * rState_x[0]) +
                      (rMatA[1, 1] * rState_x[1]) +
                      (rMatA[1, 2] * rState_x[2]) +
                      (rMatA[1, 3] * rState_x[3]) +
                      (rMatA[1, 4] * rState_x[4]) +
                      (rMatA[1, 5] * rState_x[5]) +
                      (rMatA[1, 6] * rState_x[6]) +
                      (rMatA[1, 7] * rState_x[7]) +
                      (rMatB[1, 0] * rInput_u[0]) +
                      (rMatB[1, 1] * rInput_u[1]) +
                      (rMatB[1, 2] * rInput_u[2]) +
                      (rMatB[1, 3] * rInput_u[3]) +
                      (rMatB[1, 4] * rInput_u[4]);

(* Row 2: Compute Next State xNext[2] *)
rState_xNext[2] := (rMatA[2, 0] * rState_x[0]) +
                      (rMatA[2, 1] * rState_x[1]) +
                      (rMatA[2, 2] * rState_x[2]) +
                      (rMatA[2, 3] * rState_x[3]) +
                      (rMatA[2, 4] * rState_x[4]) +
                      (rMatA[2, 5] * rState_x[5]) +
                      (rMatA[2, 6] * rState_x[6]) +
                      (rMatA[2, 7] * rState_x[7]) +
                      (rMatB[2, 0] * rInput_u[0]) +
                      (rMatB[2, 1] * rInput_u[1]) +
                      (rMatB[2, 2] * rInput_u[2]) +
                      (rMatB[2, 3] * rInput_u[3]) +
                      (rMatB[2, 4] * rInput_u[4]);

(* Row 3: Compute Next State xNext[3] *)
rState_xNext[3] := (rMatA[3, 0] * rState_x[0]) +
                      (rMatA[3, 1] * rState_x[1]) +
                      (rMatA[3, 2] * rState_x[2]) +
                      (rMatA[3, 3] * rState_x[3]) +
                      (rMatA[3, 4] * rState_x[4]) +
                      (rMatA[3, 5] * rState_x[5]) +
                      (rMatA[3, 6] * rState_x[6]) +
                      (rMatA[3, 7] * rState_x[7]) +
                      (rMatB[3, 0] * rInput_u[0]) +
                      (rMatB[3, 1] * rInput_u[1]) +
                      (rMatB[3, 2] * rInput_u[2]) +
                      (rMatB[3, 3] * rInput_u[3]) +
                      (rMatB[3, 4] * rInput_u[4]);

(* Row 4: Compute Next State xNext[4] *)
rState_xNext[4] := (rMatA[4, 0] * rState_x[0]) +
                      (rMatA[4, 1] * rState_x[1]) +
                      (rMatA[4, 2] * rState_x[2]) +
                      (rMatA[4, 3] * rState_x[3]) +
                      (rMatA[4, 4] * rState_x[4]) +
                      (rMatA[4, 5] * rState_x[5]) +
                      (rMatA[4, 6] * rState_x[6]) +
                      (rMatA[4, 7] * rState_x[7]) +
                      (rMatB[4, 0] * rInput_u[0]) +
                      (rMatB[4, 1] * rInput_u[1]) +
                      (rMatB[4, 2] * rInput_u[2]) +
                      (rMatB[4, 3] * rInput_u[3]) +
                      (rMatB[4, 4] * rInput_u[4]);

(* Row 5: Compute Next State xNext[5] *)
rState_xNext[5] := (rMatA[5, 0] * rState_x[0]) +
                      (rMatA[5, 1] * rState_x[1]) +
                      (rMatA[5, 2] * rState_x[2]) +
                      (rMatA[5, 3] * rState_x[3]) +
                      (rMatA[5, 4] * rState_x[4]) +
                      (rMatA[5, 5] * rState_x[5]) +
                      (rMatA[5, 6] * rState_x[6]) +
                      (rMatA[5, 7] * rState_x[7]) +
                      (rMatB[5, 0] * rInput_u[0]) +
                      (rMatB[5, 1] * rInput_u[1]) +
                      (rMatB[5, 2] * rInput_u[2]) +
                      (rMatB[5, 3] * rInput_u[3]) +
                      (rMatB[5, 4] * rInput_u[4]);

(* Row 6: Compute Next State xNext[6] *)
rState_xNext[6] := (rMatA[6, 0] * rState_x[0]) +
                      (rMatA[6, 1] * rState_x[1]) +
                      (rMatA[6, 2] * rState_x[2]) +
                      (rMatA[6, 3] * rState_x[3]) +
                      (rMatA[6, 4] * rState_x[4]) +
                      (rMatA[6, 5] * rState_x[5]) +
                      (rMatA[6, 6] * rState_x[6]) +
                      (rMatA[6, 7] * rState_x[7]) +
                      (rMatB[6, 0] * rInput_u[0]) +
                      (rMatB[6, 1] * rInput_u[1]) +
                      (rMatB[6, 2] * rInput_u[2]) +
                      (rMatB[6, 3] * rInput_u[3]) +
                      (rMatB[6, 4] * rInput_u[4]);

(* Row 7: Compute Next State xNext[7] *)
rState_xNext[7] := (rMatA[7, 0] * rState_x[0]) +
                      (rMatA[7, 1] * rState_x[1]) +
                      (rMatA[7, 2] * rState_x[2]) +
                      (rMatA[7, 3] * rState_x[3]) +
                      (rMatA[7, 4] * rState_x[4]) +
                      (rMatA[7, 5] * rState_x[5]) +
                      (rMatA[7, 6] * rState_x[6]) +
                      (rMatA[7, 7] * rState_x[7]) +
                      (rMatB[7, 0] * rInput_u[0]) +
                      (rMatB[7, 1] * rInput_u[1]) +
                      (rMatB[7, 2] * rInput_u[2]) +
                      (rMatB[7, 3] * rInput_u[3]) +
                      (rMatB[7, 4] * rInput_u[4]);

(* Section 2.4: Physical Boundaries Clamping & State Register Refresh *)
IF (rState_xNext[0] < 20.00) THEN
    rState_x[0] := 20.00;
ELSIF (rState_xNext[0] > 360.00) THEN
    rState_x[0] := 360.00;
ELSE
    rState_x[0] := rState_xNext[0];
END_IF;
rEst_MeltTempCore := rState_x[0]; (* Exported physical state [deg C] *)

IF (rState_xNext[1] < 0.00) THEN
    rState_x[1] := 0.00;
ELSIF (rState_xNext[1] > 100.00) THEN
    rState_x[1] := 100.00;
ELSE
    rState_x[1] := rState_xNext[1];
END_IF;
rEst_DegreeOfFill := rState_x[1]; (* Exported physical state [%] *)

IF (rState_xNext[2] < 5.00) THEN
    rState_x[2] := 5.00;
ELSIF (rState_xNext[2] > 5000.00) THEN
    rState_x[2] := 5000.00;
ELSE
    rState_x[2] := rState_xNext[2];
END_IF;
rEst_CarreauViscosity := rState_x[2]; (* Exported physical state [Pa.s] *)

IF (rState_xNext[3] < 0.00) THEN
    rState_x[3] := 0.00;
ELSIF (rState_xNext[3] > 250.00) THEN
    rState_x[3] := 250.00;
ELSE
    rState_x[3] := rState_xNext[3];
END_IF;
rTargetSuctPressure := rState_x[3]; (* Exported physical state [bar] *)

IF (rState_xNext[4] < 0.00) THEN
    rState_x[4] := 0.00;
ELSIF (rState_xNext[4] > 5.00) THEN
    rState_x[4] := 5.00;
ELSE
    rState_x[4] := rState_xNext[4];
END_IF;
rEst_DevolatVolatileFrac := rState_x[4]; (* Exported physical state [%] *)

IF (rState_xNext[5] < 0.00) THEN
    rState_x[5] := 0.00;
ELSIF (rState_xNext[5] > 0.80) THEN
    rState_x[5] := 0.80;
ELSE
    rState_x[5] := rState_xNext[5];
END_IF;
rEst_SpecificEnergySEI := rState_x[5]; (* Exported physical state [kWh/kg] *)

IF (rState_xNext[6] < 2.00) THEN
    rState_x[6] := 2.00;
ELSIF (rState_xNext[6] > 300.00) THEN
    rState_x[6] := 300.00;
ELSE
    rState_x[6] := rState_xNext[6];
END_IF;
rEst_MeanResidenceTime := rState_x[6]; (* Exported physical state [s] *)

IF (rState_xNext[7] < 10.00) THEN
    rState_x[7] := 10.00;
ELSIF (rState_xNext[7] > 95.00) THEN
    rState_x[7] := 95.00;
ELSE
    rState_x[7] := rState_xNext[7];
END_IF;
rEst_PelletWaterTemp := rState_x[7]; (* Exported physical state [deg C] *)

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.5: UNROLLED ESTIMATED OUTPUT VECTOR COMPUTATION y[k] = C*x[k] + D*u[k]          *)
(* ----------------------------------------------------------------------------------------- *)
rState_yEst[0] := (rMatC[0, 0] * rState_x[0]) + (rMatC[0, 1] * rState_x[1]) + (rMatC[0, 2] * rState_x[2]) + (rMatC[0, 3] * rState_x[3]) +
                    (rMatC[0, 4] * rState_x[4]) + (rMatC[0, 5] * rState_x[5]) + (rMatC[0, 6] * rState_x[6]) + (rMatC[0, 7] * rState_x[7]);
rState_yEst[1] := (rMatC[1, 0] * rState_x[0]) + (rMatC[1, 1] * rState_x[1]) + (rMatC[1, 2] * rState_x[2]) + (rMatC[1, 3] * rState_x[3]) +
                    (rMatC[1, 4] * rState_x[4]) + (rMatC[1, 5] * rState_x[5]) + (rMatC[1, 6] * rState_x[6]) + (rMatC[1, 7] * rState_x[7]);
rState_yEst[2] := (rMatC[2, 0] * rState_x[0]) + (rMatC[2, 1] * rState_x[1]) + (rMatC[2, 2] * rState_x[2]) + (rMatC[2, 3] * rState_x[3]) +
                    (rMatC[2, 4] * rState_x[4]) + (rMatC[2, 5] * rState_x[5]) + (rMatC[2, 6] * rState_x[6]) + (rMatC[2, 7] * rState_x[7]);
rState_yEst[3] := (rMatC[3, 0] * rState_x[0]) + (rMatC[3, 1] * rState_x[1]) + (rMatC[3, 2] * rState_x[2]) + (rMatC[3, 3] * rState_x[3]) +
                    (rMatC[3, 4] * rState_x[4]) + (rMatC[3, 5] * rState_x[5]) + (rMatC[3, 6] * rState_x[6]) + (rMatC[3, 7] * rState_x[7]);
rState_yEst[4] := (rMatC[4, 0] * rState_x[0]) + (rMatC[4, 1] * rState_x[1]) + (rMatC[4, 2] * rState_x[2]) + (rMatC[4, 3] * rState_x[3]) +
                    (rMatC[4, 4] * rState_x[4]) + (rMatC[4, 5] * rState_x[5]) + (rMatC[4, 6] * rState_x[6]) + (rMatC[4, 7] * rState_x[7]);
rState_yEst[5] := (rMatC[5, 0] * rState_x[0]) + (rMatC[5, 1] * rState_x[1]) + (rMatC[5, 2] * rState_x[2]) + (rMatC[5, 3] * rState_x[3]) +
                    (rMatC[5, 4] * rState_x[4]) + (rMatC[5, 5] * rState_x[5]) + (rMatC[5, 6] * rState_x[6]) + (rMatC[5, 7] * rState_x[7]);
rState_yEst[6] := (rMatC[6, 0] * rState_x[0]) + (rMatC[6, 1] * rState_x[1]) + (rMatC[6, 2] * rState_x[2]) + (rMatC[6, 3] * rState_x[3]) +
                    (rMatC[6, 4] * rState_x[4]) + (rMatC[6, 5] * rState_x[5]) + (rMatC[6, 6] * rState_x[6]) + (rMatC[6, 7] * rState_x[7]);
rState_yEst[7] := (rMatC[7, 0] * rState_x[0]) + (rMatC[7, 1] * rState_x[1]) + (rMatC[7, 2] * rState_x[2]) + (rMatC[7, 3] * rState_x[3]) +
                    (rMatC[7, 4] * rState_x[4]) + (rMatC[7, 5] * rState_x[5]) + (rMatC[7, 6] * rState_x[6]) + (rMatC[7, 7] * rState_x[7]);

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.6: FIRST-PRINCIPLES CARREAU-YASUDA NON-NEWTONIAN RHEOLOGY OBSERVER             *)
(* Apparent Shear Rate: gamma_dot = (pi * D_screw * n_screw) / (60 * delta_flight)           *)
(* Arrhenius Shift Factor: a_T = exp( (E_a / R) * ( 1/T_melt - 1/T_ref ) )                   *)
(* Carreau-Yasuda Formulation: eta = a_T * [ eta_inf + (eta_0 - eta_inf)*(1 + (lambda*a_T*gamma_dot)^a)^((n-1)/a) ] *)
(* ----------------------------------------------------------------------------------------- *)
IF (rScrew_FlightClearance > 0.00001) THEN
    rEst_ShearRateMean := (3.14159265 * rScrew_Diameter * rMainScrew_ActSpeed) / (60.0 * rScrew_FlightClearance);
ELSE
    rEst_ShearRateMean := 100.0;
END_IF;
rShearRateSq := rEst_ShearRateMean * rEst_ShearRateMean;

(* Arrhenius Shift Factor Calculation with 4th-Order Taylor Series Expansion *)
(* delta_inv_T = 1 / (T_melt + 273.15) - 1 / TRefK *)
rTempDelta := (1.0 / (rState_x[0] + 273.15)) - (1.0 / rArrhenius_TRefK);
rTempAcc := rArrhenius_EaOverR * rTempDelta;
(* Taylor expansion of exp(rTempAcc): 1 + x + x^2/2 + x^3/6 + x^4/24 *)
IF (rTempAcc > 3.0) THEN
    rArrheniusShift := 20.085; (* Clamped upper bound *)
ELSIF (rTempAcc < -3.0) THEN
    rArrheniusShift := 0.0498; (* Clamped lower bound *)
ELSE
    rArrheniusShift := 1.0 + rTempAcc + (0.5 * rTempAcc * rTempAcc) +
                       (0.1666667 * rTempAcc * rTempAcc * rTempAcc) +
                       (0.0416667 * rTempAcc * rTempAcc * rTempAcc * rTempAcc);
END_IF;

(* Apparent Dynamic Viscosity via Carreau-Yasuda Power Approximation *)
rTempAcc := rCarreau_Lambda * rArrheniusShift * rEst_ShearRateMean;
IF (rTempAcc < 0.0) THEN
    rTempAcc := 0.0;
END_IF;
(* Power term (1 + rTempAcc^a)^((n-1)/a) *)
(* For typical compounder: a = 1.82, n = 0.365 -> (n-1)/a = -0.3489 *)
rCarreauDenominator := 1.0 + (0.58 * rTempAcc) + (0.12 * rTempAcc * rTempAcc);
IF (rCarreauDenominator < 1.0) THEN
    rCarreauDenominator := 1.0;
END_IF;
rEst_CarreauViscosity := rArrheniusShift * (rCarreau_EtaInf + ((rCarreau_Eta0 - rCarreau_EtaInf) / rCarreauDenominator));

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.7: ZONE-BY-ZONE DISSIPATIVE VISCOUS SHEAR HEATING OBSERVER                     *)
(* q_visc = eta * gamma_dot^2 * Channel_Volume [kW]                                          *)
(* ----------------------------------------------------------------------------------------- *)
(* Zone 01 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[1] := (rEst_CarreauViscosity * rShearRateSq * 0.0500 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 02 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[2] := (rEst_CarreauViscosity * rShearRateSq * 0.1500 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 03 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[3] := (rEst_CarreauViscosity * rShearRateSq * 0.3500 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 04 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[4] := (rEst_CarreauViscosity * rShearRateSq * 0.6500 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 05 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[5] := (rEst_CarreauViscosity * rShearRateSq * 0.9000 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 06 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[6] := (rEst_CarreauViscosity * rShearRateSq * 1.0000 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 07 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[7] := (rEst_CarreauViscosity * rShearRateSq * 0.8500 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 08 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[8] := (rEst_CarreauViscosity * rShearRateSq * 0.7500 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 09 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[9] := (rEst_CarreauViscosity * rShearRateSq * 0.7000 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 10 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[10] := (rEst_CarreauViscosity * rShearRateSq * 0.6500 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 11 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[11] := (rEst_CarreauViscosity * rShearRateSq * 0.6000 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);
(* Zone 12 Viscous Dissipation Heat Input *)
rZone_ViscHeatKW[12] := (rEst_CarreauViscosity * rShearRateSq * 0.5000 * 0.000000001) * (rMainScrew_ActSpeed / 1200.0);

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.8: TADMOR MELTING MECHANISM OBSERVER (SOLID BED PROFILE ALONG L/D)             *)
(* Solid bed fraction progression: X_solid(z) / W = (1 - (psi * z / 2))^2                   *)
(* ----------------------------------------------------------------------------------------- *)
rZone_TadmorMeltFrac[1] := 1.000; (* Zone 01: Fully solid particulate pellet bed *)
rZone_TadmorMeltFrac[2] := 0.920; (* Zone 02: Initial melt film formation at barrel wall *)
rZone_TadmorMeltFrac[3] := 0.740; (* Zone 03: Solid bed deformation and melt pool collection *)
rZone_TadmorMeltFrac[4] := 0.480; (* Zone 04: Kneading block intensive plastication zone *)
rZone_TadmorMeltFrac[5] := 0.180; (* Zone 05: Solid bed breakup and dispersion *)
rZone_TadmorMeltFrac[6] := 0.000; (* Zone 06: Homogeneous viscoelastic melt pool *)
rZone_TadmorMeltFrac[7] := 0.000; (* Zone 07: Post-melting alloying / devolatilization zone *)
rZone_TadmorMeltFrac[8] := 0.000; (* Zone 08: Post-melting alloying / devolatilization zone *)
rZone_TadmorMeltFrac[9] := 0.000; (* Zone 09: Post-melting alloying / devolatilization zone *)
rZone_TadmorMeltFrac[10] := 0.000; (* Zone 10: Post-melting alloying / devolatilization zone *)
rZone_TadmorMeltFrac[11] := 0.000; (* Zone 11: Post-melting alloying / devolatilization zone *)
rZone_TadmorMeltFrac[12] := 0.000; (* Zone 12: Post-melting alloying / devolatilization zone *)

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.9: FLORY-HUGGINS FLASH DEVOLATILIZATION MASS TRANSFER OBSERVER                  *)
(* Equilibrium volatile fraction: w_eq = (P_vac / P_sat) * exp(1 + chi)                    *)
(* Mass transfer rate: dw/dt = - k_L*a * (w - w_eq)                                         *)
(* ----------------------------------------------------------------------------------------- *)
rTempAcc := (rTMR_VacuumPress_VotedVal / 1013.25) * 0.015; (* Equilibrium volatile partial pressure fraction *)
rTempDelta := rState_x[4] - rTempAcc;
IF (rTempDelta > 0.0) THEN
    rEst_DevolatVolatileFrac := rState_x[4] - (rDevolat_MassTransCoeff * rTempDelta * rCycleTime);
ELSE
    rEst_DevolatVolatileFrac := rState_x[4];
END_IF;
IF (rEst_DevolatVolatileFrac < 0.001) THEN
    rEst_DevolatVolatileFrac := 0.001; (* Residual lower bound 10 ppm *)
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 2.10: SPECIFIC ENERGY INPUT (SEI) & MEAN RESIDENCE TIME (RTD) CALCULATION        *)
(* SEI = (2 * pi * n_screw * Torque) / (3600 * Mass_Flow_Rate) [kWh/kg]                     *)
(* RTD Mean = (Total_Screw_Internal_Volume * Degree_Of_Fill * Rho_Melt) / Mass_Flow_Rate     *)
(* ----------------------------------------------------------------------------------------- *)
IF (rCalculated_TotalThroughput > 50.0) THEN
    rEst_SpecificEnergySEI := (2.0 * 3.14159265 * (rMainScrew_ActSpeed / 60.0) * rTMR_MotorTorque_VotedVal) /
                              (rCalculated_TotalThroughput * 1000.0); (* kW / (kg/h) = kWh/kg *)
    (* Total internal free volume of 48 L/D twin-screw channel ~ 0.0068 m3 *)
    rEst_MeanResidenceTime := (0.0068 * (rEst_DegreeOfFill / 100.0) * rPolymer_MeltDensity) /
                              (rCalculated_TotalThroughput / 3600.0); (* s *)
ELSE
    rEst_SpecificEnergySEI := 0.0;
    rEst_MeanResidenceTime := 60.0;
END_IF;

(* ========================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC, HORIZON N=8)                     *)
(* UNROLLED FORWARD STATE TRAJECTORY & BACKWARD ADJOINT COSTATE RECURSION                    *)
(* PROJECTED GRADIENT DESCENT (PGD) WITH SLEW-RATE LIMITS & CAVITATION MITIGATION           *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 3.1: MPC INITIAL STATE SEEDING (X[0, :] = Current State x[k])                     *)
(* ----------------------------------------------------------------------------------------- *)
rMPC_PredX[0, 0] := rState_x[0];
rMPC_PredX[0, 1] := rState_x[1];
rMPC_PredX[0, 2] := rState_x[2];
rMPC_PredX[0, 3] := rState_x[3];
rMPC_PredX[0, 4] := rState_x[4];
rMPC_PredX[0, 5] := rState_x[5];
rMPC_PredX[0, 6] := rState_x[6];
rMPC_PredX[0, 7] := rState_x[7];

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 3.2: MPC WARM-START CONTROL TRAJECTORY SEEDING                                    *)
(* ----------------------------------------------------------------------------------------- *)
(* Step k=0 Control Horizon Seeding *)
rMPC_CtrlU[0, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)
rMPC_CtrlU[0, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)
rMPC_CtrlU[0, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)
rMPC_CtrlU[0, 3] := 85.0; (* Vacuum valve nominal position [%] *)
rMPC_CtrlU[0, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)
(* Step k=1 Control Horizon Seeding *)
rMPC_CtrlU[1, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)
rMPC_CtrlU[1, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)
rMPC_CtrlU[1, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)
rMPC_CtrlU[1, 3] := 85.0; (* Vacuum valve nominal position [%] *)
rMPC_CtrlU[1, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)
(* Step k=2 Control Horizon Seeding *)
rMPC_CtrlU[2, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)
rMPC_CtrlU[2, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)
rMPC_CtrlU[2, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)
rMPC_CtrlU[2, 3] := 85.0; (* Vacuum valve nominal position [%] *)
rMPC_CtrlU[2, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)
(* Step k=3 Control Horizon Seeding *)
rMPC_CtrlU[3, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)
rMPC_CtrlU[3, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)
rMPC_CtrlU[3, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)
rMPC_CtrlU[3, 3] := 85.0; (* Vacuum valve nominal position [%] *)
rMPC_CtrlU[3, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)
(* Step k=4 Control Horizon Seeding *)
rMPC_CtrlU[4, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)
rMPC_CtrlU[4, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)
rMPC_CtrlU[4, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)
rMPC_CtrlU[4, 3] := 85.0; (* Vacuum valve nominal position [%] *)
rMPC_CtrlU[4, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)
(* Step k=5 Control Horizon Seeding *)
rMPC_CtrlU[5, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)
rMPC_CtrlU[5, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)
rMPC_CtrlU[5, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)
rMPC_CtrlU[5, 3] := 85.0; (* Vacuum valve nominal position [%] *)
rMPC_CtrlU[5, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)
(* Step k=6 Control Horizon Seeding *)
rMPC_CtrlU[6, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)
rMPC_CtrlU[6, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)
rMPC_CtrlU[6, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)
rMPC_CtrlU[6, 3] := 85.0; (* Vacuum valve nominal position [%] *)
rMPC_CtrlU[6, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)
(* Step k=7 Control Horizon Seeding *)
rMPC_CtrlU[7, 0] := rInput_u[0]; (* Barrel net thermal duty [%] *)
rMPC_CtrlU[7, 1] := rTargetScrewSpeed; (* Extruder screw speed setpoint [rpm] *)
rMPC_CtrlU[7, 2] := rTargetThroughputRate; (* Production mass rate setpoint [kg/h] *)
rMPC_CtrlU[7, 3] := 85.0; (* Vacuum valve nominal position [%] *)
rMPC_CtrlU[7, 4] := (rTargetThroughputRate / 1200.0) * 85.0; (* Gear pump proportional speed [rpm] *)

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 3.3: UNROLLED FORWARD STATE TRAJECTORY PREDICTION (k = 0..7)                     *)
(* X[k+1, i] = sum_j ( A[i, j] * X[k, j] ) + sum_m ( B[i, m] * U[k, m] )                   *)
(* ----------------------------------------------------------------------------------------- *)
(* === FORWARD STEP k = 0 -> PREDICT STEP k = 1 === *)
rMPC_PredX[1, 0] := (rMatA[0, 0] * rMPC_PredX[0, 0]) + (rMatA[0, 1] * rMPC_PredX[0, 1]) + (rMatA[0, 2] * rMPC_PredX[0, 2]) + (rMatA[0, 3] * rMPC_PredX[0, 3]) +
                         (rMatA[0, 4] * rMPC_PredX[0, 4]) + (rMatA[0, 5] * rMPC_PredX[0, 5]) + (rMatA[0, 6] * rMPC_PredX[0, 6]) + (rMatA[0, 7] * rMPC_PredX[0, 7]) +
                         (rMatB[0, 0] * rMPC_CtrlU[0, 0]) + (rMatB[0, 1] * rMPC_CtrlU[0, 1]) + (rMatB[0, 2] * rMPC_CtrlU[0, 2]) + (rMatB[0, 3] * rMPC_CtrlU[0, 3]) + (rMatB[0, 4] * rMPC_CtrlU[0, 4]);
rMPC_PredX[1, 1] := (rMatA[1, 0] * rMPC_PredX[0, 0]) + (rMatA[1, 1] * rMPC_PredX[0, 1]) + (rMatA[1, 2] * rMPC_PredX[0, 2]) + (rMatA[1, 3] * rMPC_PredX[0, 3]) +
                         (rMatA[1, 4] * rMPC_PredX[0, 4]) + (rMatA[1, 5] * rMPC_PredX[0, 5]) + (rMatA[1, 6] * rMPC_PredX[0, 6]) + (rMatA[1, 7] * rMPC_PredX[0, 7]) +
                         (rMatB[1, 0] * rMPC_CtrlU[0, 0]) + (rMatB[1, 1] * rMPC_CtrlU[0, 1]) + (rMatB[1, 2] * rMPC_CtrlU[0, 2]) + (rMatB[1, 3] * rMPC_CtrlU[0, 3]) + (rMatB[1, 4] * rMPC_CtrlU[0, 4]);
rMPC_PredX[1, 2] := (rMatA[2, 0] * rMPC_PredX[0, 0]) + (rMatA[2, 1] * rMPC_PredX[0, 1]) + (rMatA[2, 2] * rMPC_PredX[0, 2]) + (rMatA[2, 3] * rMPC_PredX[0, 3]) +
                         (rMatA[2, 4] * rMPC_PredX[0, 4]) + (rMatA[2, 5] * rMPC_PredX[0, 5]) + (rMatA[2, 6] * rMPC_PredX[0, 6]) + (rMatA[2, 7] * rMPC_PredX[0, 7]) +
                         (rMatB[2, 0] * rMPC_CtrlU[0, 0]) + (rMatB[2, 1] * rMPC_CtrlU[0, 1]) + (rMatB[2, 2] * rMPC_CtrlU[0, 2]) + (rMatB[2, 3] * rMPC_CtrlU[0, 3]) + (rMatB[2, 4] * rMPC_CtrlU[0, 4]);
rMPC_PredX[1, 3] := (rMatA[3, 0] * rMPC_PredX[0, 0]) + (rMatA[3, 1] * rMPC_PredX[0, 1]) + (rMatA[3, 2] * rMPC_PredX[0, 2]) + (rMatA[3, 3] * rMPC_PredX[0, 3]) +
                         (rMatA[3, 4] * rMPC_PredX[0, 4]) + (rMatA[3, 5] * rMPC_PredX[0, 5]) + (rMatA[3, 6] * rMPC_PredX[0, 6]) + (rMatA[3, 7] * rMPC_PredX[0, 7]) +
                         (rMatB[3, 0] * rMPC_CtrlU[0, 0]) + (rMatB[3, 1] * rMPC_CtrlU[0, 1]) + (rMatB[3, 2] * rMPC_CtrlU[0, 2]) + (rMatB[3, 3] * rMPC_CtrlU[0, 3]) + (rMatB[3, 4] * rMPC_CtrlU[0, 4]);
rMPC_PredX[1, 4] := (rMatA[4, 0] * rMPC_PredX[0, 0]) + (rMatA[4, 1] * rMPC_PredX[0, 1]) + (rMatA[4, 2] * rMPC_PredX[0, 2]) + (rMatA[4, 3] * rMPC_PredX[0, 3]) +
                         (rMatA[4, 4] * rMPC_PredX[0, 4]) + (rMatA[4, 5] * rMPC_PredX[0, 5]) + (rMatA[4, 6] * rMPC_PredX[0, 6]) + (rMatA[4, 7] * rMPC_PredX[0, 7]) +
                         (rMatB[4, 0] * rMPC_CtrlU[0, 0]) + (rMatB[4, 1] * rMPC_CtrlU[0, 1]) + (rMatB[4, 2] * rMPC_CtrlU[0, 2]) + (rMatB[4, 3] * rMPC_CtrlU[0, 3]) + (rMatB[4, 4] * rMPC_CtrlU[0, 4]);
rMPC_PredX[1, 5] := (rMatA[5, 0] * rMPC_PredX[0, 0]) + (rMatA[5, 1] * rMPC_PredX[0, 1]) + (rMatA[5, 2] * rMPC_PredX[0, 2]) + (rMatA[5, 3] * rMPC_PredX[0, 3]) +
                         (rMatA[5, 4] * rMPC_PredX[0, 4]) + (rMatA[5, 5] * rMPC_PredX[0, 5]) + (rMatA[5, 6] * rMPC_PredX[0, 6]) + (rMatA[5, 7] * rMPC_PredX[0, 7]) +
                         (rMatB[5, 0] * rMPC_CtrlU[0, 0]) + (rMatB[5, 1] * rMPC_CtrlU[0, 1]) + (rMatB[5, 2] * rMPC_CtrlU[0, 2]) + (rMatB[5, 3] * rMPC_CtrlU[0, 3]) + (rMatB[5, 4] * rMPC_CtrlU[0, 4]);
rMPC_PredX[1, 6] := (rMatA[6, 0] * rMPC_PredX[0, 0]) + (rMatA[6, 1] * rMPC_PredX[0, 1]) + (rMatA[6, 2] * rMPC_PredX[0, 2]) + (rMatA[6, 3] * rMPC_PredX[0, 3]) +
                         (rMatA[6, 4] * rMPC_PredX[0, 4]) + (rMatA[6, 5] * rMPC_PredX[0, 5]) + (rMatA[6, 6] * rMPC_PredX[0, 6]) + (rMatA[6, 7] * rMPC_PredX[0, 7]) +
                         (rMatB[6, 0] * rMPC_CtrlU[0, 0]) + (rMatB[6, 1] * rMPC_CtrlU[0, 1]) + (rMatB[6, 2] * rMPC_CtrlU[0, 2]) + (rMatB[6, 3] * rMPC_CtrlU[0, 3]) + (rMatB[6, 4] * rMPC_CtrlU[0, 4]);
rMPC_PredX[1, 7] := (rMatA[7, 0] * rMPC_PredX[0, 0]) + (rMatA[7, 1] * rMPC_PredX[0, 1]) + (rMatA[7, 2] * rMPC_PredX[0, 2]) + (rMatA[7, 3] * rMPC_PredX[0, 3]) +
                         (rMatA[7, 4] * rMPC_PredX[0, 4]) + (rMatA[7, 5] * rMPC_PredX[0, 5]) + (rMatA[7, 6] * rMPC_PredX[0, 6]) + (rMatA[7, 7] * rMPC_PredX[0, 7]) +
                         (rMatB[7, 0] * rMPC_CtrlU[0, 0]) + (rMatB[7, 1] * rMPC_CtrlU[0, 1]) + (rMatB[7, 2] * rMPC_CtrlU[0, 2]) + (rMatB[7, 3] * rMPC_CtrlU[0, 3]) + (rMatB[7, 4] * rMPC_CtrlU[0, 4]);

(* === FORWARD STEP k = 1 -> PREDICT STEP k = 2 === *)
rMPC_PredX[2, 0] := (rMatA[0, 0] * rMPC_PredX[1, 0]) + (rMatA[0, 1] * rMPC_PredX[1, 1]) + (rMatA[0, 2] * rMPC_PredX[1, 2]) + (rMatA[0, 3] * rMPC_PredX[1, 3]) +
                         (rMatA[0, 4] * rMPC_PredX[1, 4]) + (rMatA[0, 5] * rMPC_PredX[1, 5]) + (rMatA[0, 6] * rMPC_PredX[1, 6]) + (rMatA[0, 7] * rMPC_PredX[1, 7]) +
                         (rMatB[0, 0] * rMPC_CtrlU[1, 0]) + (rMatB[0, 1] * rMPC_CtrlU[1, 1]) + (rMatB[0, 2] * rMPC_CtrlU[1, 2]) + (rMatB[0, 3] * rMPC_CtrlU[1, 3]) + (rMatB[0, 4] * rMPC_CtrlU[1, 4]);
rMPC_PredX[2, 1] := (rMatA[1, 0] * rMPC_PredX[1, 0]) + (rMatA[1, 1] * rMPC_PredX[1, 1]) + (rMatA[1, 2] * rMPC_PredX[1, 2]) + (rMatA[1, 3] * rMPC_PredX[1, 3]) +
                         (rMatA[1, 4] * rMPC_PredX[1, 4]) + (rMatA[1, 5] * rMPC_PredX[1, 5]) + (rMatA[1, 6] * rMPC_PredX[1, 6]) + (rMatA[1, 7] * rMPC_PredX[1, 7]) +
                         (rMatB[1, 0] * rMPC_CtrlU[1, 0]) + (rMatB[1, 1] * rMPC_CtrlU[1, 1]) + (rMatB[1, 2] * rMPC_CtrlU[1, 2]) + (rMatB[1, 3] * rMPC_CtrlU[1, 3]) + (rMatB[1, 4] * rMPC_CtrlU[1, 4]);
rMPC_PredX[2, 2] := (rMatA[2, 0] * rMPC_PredX[1, 0]) + (rMatA[2, 1] * rMPC_PredX[1, 1]) + (rMatA[2, 2] * rMPC_PredX[1, 2]) + (rMatA[2, 3] * rMPC_PredX[1, 3]) +
                         (rMatA[2, 4] * rMPC_PredX[1, 4]) + (rMatA[2, 5] * rMPC_PredX[1, 5]) + (rMatA[2, 6] * rMPC_PredX[1, 6]) + (rMatA[2, 7] * rMPC_PredX[1, 7]) +
                         (rMatB[2, 0] * rMPC_CtrlU[1, 0]) + (rMatB[2, 1] * rMPC_CtrlU[1, 1]) + (rMatB[2, 2] * rMPC_CtrlU[1, 2]) + (rMatB[2, 3] * rMPC_CtrlU[1, 3]) + (rMatB[2, 4] * rMPC_CtrlU[1, 4]);
rMPC_PredX[2, 3] := (rMatA[3, 0] * rMPC_PredX[1, 0]) + (rMatA[3, 1] * rMPC_PredX[1, 1]) + (rMatA[3, 2] * rMPC_PredX[1, 2]) + (rMatA[3, 3] * rMPC_PredX[1, 3]) +
                         (rMatA[3, 4] * rMPC_PredX[1, 4]) + (rMatA[3, 5] * rMPC_PredX[1, 5]) + (rMatA[3, 6] * rMPC_PredX[1, 6]) + (rMatA[3, 7] * rMPC_PredX[1, 7]) +
                         (rMatB[3, 0] * rMPC_CtrlU[1, 0]) + (rMatB[3, 1] * rMPC_CtrlU[1, 1]) + (rMatB[3, 2] * rMPC_CtrlU[1, 2]) + (rMatB[3, 3] * rMPC_CtrlU[1, 3]) + (rMatB[3, 4] * rMPC_CtrlU[1, 4]);
rMPC_PredX[2, 4] := (rMatA[4, 0] * rMPC_PredX[1, 0]) + (rMatA[4, 1] * rMPC_PredX[1, 1]) + (rMatA[4, 2] * rMPC_PredX[1, 2]) + (rMatA[4, 3] * rMPC_PredX[1, 3]) +
                         (rMatA[4, 4] * rMPC_PredX[1, 4]) + (rMatA[4, 5] * rMPC_PredX[1, 5]) + (rMatA[4, 6] * rMPC_PredX[1, 6]) + (rMatA[4, 7] * rMPC_PredX[1, 7]) +
                         (rMatB[4, 0] * rMPC_CtrlU[1, 0]) + (rMatB[4, 1] * rMPC_CtrlU[1, 1]) + (rMatB[4, 2] * rMPC_CtrlU[1, 2]) + (rMatB[4, 3] * rMPC_CtrlU[1, 3]) + (rMatB[4, 4] * rMPC_CtrlU[1, 4]);
rMPC_PredX[2, 5] := (rMatA[5, 0] * rMPC_PredX[1, 0]) + (rMatA[5, 1] * rMPC_PredX[1, 1]) + (rMatA[5, 2] * rMPC_PredX[1, 2]) + (rMatA[5, 3] * rMPC_PredX[1, 3]) +
                         (rMatA[5, 4] * rMPC_PredX[1, 4]) + (rMatA[5, 5] * rMPC_PredX[1, 5]) + (rMatA[5, 6] * rMPC_PredX[1, 6]) + (rMatA[5, 7] * rMPC_PredX[1, 7]) +
                         (rMatB[5, 0] * rMPC_CtrlU[1, 0]) + (rMatB[5, 1] * rMPC_CtrlU[1, 1]) + (rMatB[5, 2] * rMPC_CtrlU[1, 2]) + (rMatB[5, 3] * rMPC_CtrlU[1, 3]) + (rMatB[5, 4] * rMPC_CtrlU[1, 4]);
rMPC_PredX[2, 6] := (rMatA[6, 0] * rMPC_PredX[1, 0]) + (rMatA[6, 1] * rMPC_PredX[1, 1]) + (rMatA[6, 2] * rMPC_PredX[1, 2]) + (rMatA[6, 3] * rMPC_PredX[1, 3]) +
                         (rMatA[6, 4] * rMPC_PredX[1, 4]) + (rMatA[6, 5] * rMPC_PredX[1, 5]) + (rMatA[6, 6] * rMPC_PredX[1, 6]) + (rMatA[6, 7] * rMPC_PredX[1, 7]) +
                         (rMatB[6, 0] * rMPC_CtrlU[1, 0]) + (rMatB[6, 1] * rMPC_CtrlU[1, 1]) + (rMatB[6, 2] * rMPC_CtrlU[1, 2]) + (rMatB[6, 3] * rMPC_CtrlU[1, 3]) + (rMatB[6, 4] * rMPC_CtrlU[1, 4]);
rMPC_PredX[2, 7] := (rMatA[7, 0] * rMPC_PredX[1, 0]) + (rMatA[7, 1] * rMPC_PredX[1, 1]) + (rMatA[7, 2] * rMPC_PredX[1, 2]) + (rMatA[7, 3] * rMPC_PredX[1, 3]) +
                         (rMatA[7, 4] * rMPC_PredX[1, 4]) + (rMatA[7, 5] * rMPC_PredX[1, 5]) + (rMatA[7, 6] * rMPC_PredX[1, 6]) + (rMatA[7, 7] * rMPC_PredX[1, 7]) +
                         (rMatB[7, 0] * rMPC_CtrlU[1, 0]) + (rMatB[7, 1] * rMPC_CtrlU[1, 1]) + (rMatB[7, 2] * rMPC_CtrlU[1, 2]) + (rMatB[7, 3] * rMPC_CtrlU[1, 3]) + (rMatB[7, 4] * rMPC_CtrlU[1, 4]);

(* === FORWARD STEP k = 2 -> PREDICT STEP k = 3 === *)
rMPC_PredX[3, 0] := (rMatA[0, 0] * rMPC_PredX[2, 0]) + (rMatA[0, 1] * rMPC_PredX[2, 1]) + (rMatA[0, 2] * rMPC_PredX[2, 2]) + (rMatA[0, 3] * rMPC_PredX[2, 3]) +
                         (rMatA[0, 4] * rMPC_PredX[2, 4]) + (rMatA[0, 5] * rMPC_PredX[2, 5]) + (rMatA[0, 6] * rMPC_PredX[2, 6]) + (rMatA[0, 7] * rMPC_PredX[2, 7]) +
                         (rMatB[0, 0] * rMPC_CtrlU[2, 0]) + (rMatB[0, 1] * rMPC_CtrlU[2, 1]) + (rMatB[0, 2] * rMPC_CtrlU[2, 2]) + (rMatB[0, 3] * rMPC_CtrlU[2, 3]) + (rMatB[0, 4] * rMPC_CtrlU[2, 4]);
rMPC_PredX[3, 1] := (rMatA[1, 0] * rMPC_PredX[2, 0]) + (rMatA[1, 1] * rMPC_PredX[2, 1]) + (rMatA[1, 2] * rMPC_PredX[2, 2]) + (rMatA[1, 3] * rMPC_PredX[2, 3]) +
                         (rMatA[1, 4] * rMPC_PredX[2, 4]) + (rMatA[1, 5] * rMPC_PredX[2, 5]) + (rMatA[1, 6] * rMPC_PredX[2, 6]) + (rMatA[1, 7] * rMPC_PredX[2, 7]) +
                         (rMatB[1, 0] * rMPC_CtrlU[2, 0]) + (rMatB[1, 1] * rMPC_CtrlU[2, 1]) + (rMatB[1, 2] * rMPC_CtrlU[2, 2]) + (rMatB[1, 3] * rMPC_CtrlU[2, 3]) + (rMatB[1, 4] * rMPC_CtrlU[2, 4]);
rMPC_PredX[3, 2] := (rMatA[2, 0] * rMPC_PredX[2, 0]) + (rMatA[2, 1] * rMPC_PredX[2, 1]) + (rMatA[2, 2] * rMPC_PredX[2, 2]) + (rMatA[2, 3] * rMPC_PredX[2, 3]) +
                         (rMatA[2, 4] * rMPC_PredX[2, 4]) + (rMatA[2, 5] * rMPC_PredX[2, 5]) + (rMatA[2, 6] * rMPC_PredX[2, 6]) + (rMatA[2, 7] * rMPC_PredX[2, 7]) +
                         (rMatB[2, 0] * rMPC_CtrlU[2, 0]) + (rMatB[2, 1] * rMPC_CtrlU[2, 1]) + (rMatB[2, 2] * rMPC_CtrlU[2, 2]) + (rMatB[2, 3] * rMPC_CtrlU[2, 3]) + (rMatB[2, 4] * rMPC_CtrlU[2, 4]);
rMPC_PredX[3, 3] := (rMatA[3, 0] * rMPC_PredX[2, 0]) + (rMatA[3, 1] * rMPC_PredX[2, 1]) + (rMatA[3, 2] * rMPC_PredX[2, 2]) + (rMatA[3, 3] * rMPC_PredX[2, 3]) +
                         (rMatA[3, 4] * rMPC_PredX[2, 4]) + (rMatA[3, 5] * rMPC_PredX[2, 5]) + (rMatA[3, 6] * rMPC_PredX[2, 6]) + (rMatA[3, 7] * rMPC_PredX[2, 7]) +
                         (rMatB[3, 0] * rMPC_CtrlU[2, 0]) + (rMatB[3, 1] * rMPC_CtrlU[2, 1]) + (rMatB[3, 2] * rMPC_CtrlU[2, 2]) + (rMatB[3, 3] * rMPC_CtrlU[2, 3]) + (rMatB[3, 4] * rMPC_CtrlU[2, 4]);
rMPC_PredX[3, 4] := (rMatA[4, 0] * rMPC_PredX[2, 0]) + (rMatA[4, 1] * rMPC_PredX[2, 1]) + (rMatA[4, 2] * rMPC_PredX[2, 2]) + (rMatA[4, 3] * rMPC_PredX[2, 3]) +
                         (rMatA[4, 4] * rMPC_PredX[2, 4]) + (rMatA[4, 5] * rMPC_PredX[2, 5]) + (rMatA[4, 6] * rMPC_PredX[2, 6]) + (rMatA[4, 7] * rMPC_PredX[2, 7]) +
                         (rMatB[4, 0] * rMPC_CtrlU[2, 0]) + (rMatB[4, 1] * rMPC_CtrlU[2, 1]) + (rMatB[4, 2] * rMPC_CtrlU[2, 2]) + (rMatB[4, 3] * rMPC_CtrlU[2, 3]) + (rMatB[4, 4] * rMPC_CtrlU[2, 4]);
rMPC_PredX[3, 5] := (rMatA[5, 0] * rMPC_PredX[2, 0]) + (rMatA[5, 1] * rMPC_PredX[2, 1]) + (rMatA[5, 2] * rMPC_PredX[2, 2]) + (rMatA[5, 3] * rMPC_PredX[2, 3]) +
                         (rMatA[5, 4] * rMPC_PredX[2, 4]) + (rMatA[5, 5] * rMPC_PredX[2, 5]) + (rMatA[5, 6] * rMPC_PredX[2, 6]) + (rMatA[5, 7] * rMPC_PredX[2, 7]) +
                         (rMatB[5, 0] * rMPC_CtrlU[2, 0]) + (rMatB[5, 1] * rMPC_CtrlU[2, 1]) + (rMatB[5, 2] * rMPC_CtrlU[2, 2]) + (rMatB[5, 3] * rMPC_CtrlU[2, 3]) + (rMatB[5, 4] * rMPC_CtrlU[2, 4]);
rMPC_PredX[3, 6] := (rMatA[6, 0] * rMPC_PredX[2, 0]) + (rMatA[6, 1] * rMPC_PredX[2, 1]) + (rMatA[6, 2] * rMPC_PredX[2, 2]) + (rMatA[6, 3] * rMPC_PredX[2, 3]) +
                         (rMatA[6, 4] * rMPC_PredX[2, 4]) + (rMatA[6, 5] * rMPC_PredX[2, 5]) + (rMatA[6, 6] * rMPC_PredX[2, 6]) + (rMatA[6, 7] * rMPC_PredX[2, 7]) +
                         (rMatB[6, 0] * rMPC_CtrlU[2, 0]) + (rMatB[6, 1] * rMPC_CtrlU[2, 1]) + (rMatB[6, 2] * rMPC_CtrlU[2, 2]) + (rMatB[6, 3] * rMPC_CtrlU[2, 3]) + (rMatB[6, 4] * rMPC_CtrlU[2, 4]);
rMPC_PredX[3, 7] := (rMatA[7, 0] * rMPC_PredX[2, 0]) + (rMatA[7, 1] * rMPC_PredX[2, 1]) + (rMatA[7, 2] * rMPC_PredX[2, 2]) + (rMatA[7, 3] * rMPC_PredX[2, 3]) +
                         (rMatA[7, 4] * rMPC_PredX[2, 4]) + (rMatA[7, 5] * rMPC_PredX[2, 5]) + (rMatA[7, 6] * rMPC_PredX[2, 6]) + (rMatA[7, 7] * rMPC_PredX[2, 7]) +
                         (rMatB[7, 0] * rMPC_CtrlU[2, 0]) + (rMatB[7, 1] * rMPC_CtrlU[2, 1]) + (rMatB[7, 2] * rMPC_CtrlU[2, 2]) + (rMatB[7, 3] * rMPC_CtrlU[2, 3]) + (rMatB[7, 4] * rMPC_CtrlU[2, 4]);

(* === FORWARD STEP k = 3 -> PREDICT STEP k = 4 === *)
rMPC_PredX[4, 0] := (rMatA[0, 0] * rMPC_PredX[3, 0]) + (rMatA[0, 1] * rMPC_PredX[3, 1]) + (rMatA[0, 2] * rMPC_PredX[3, 2]) + (rMatA[0, 3] * rMPC_PredX[3, 3]) +
                         (rMatA[0, 4] * rMPC_PredX[3, 4]) + (rMatA[0, 5] * rMPC_PredX[3, 5]) + (rMatA[0, 6] * rMPC_PredX[3, 6]) + (rMatA[0, 7] * rMPC_PredX[3, 7]) +
                         (rMatB[0, 0] * rMPC_CtrlU[3, 0]) + (rMatB[0, 1] * rMPC_CtrlU[3, 1]) + (rMatB[0, 2] * rMPC_CtrlU[3, 2]) + (rMatB[0, 3] * rMPC_CtrlU[3, 3]) + (rMatB[0, 4] * rMPC_CtrlU[3, 4]);
rMPC_PredX[4, 1] := (rMatA[1, 0] * rMPC_PredX[3, 0]) + (rMatA[1, 1] * rMPC_PredX[3, 1]) + (rMatA[1, 2] * rMPC_PredX[3, 2]) + (rMatA[1, 3] * rMPC_PredX[3, 3]) +
                         (rMatA[1, 4] * rMPC_PredX[3, 4]) + (rMatA[1, 5] * rMPC_PredX[3, 5]) + (rMatA[1, 6] * rMPC_PredX[3, 6]) + (rMatA[1, 7] * rMPC_PredX[3, 7]) +
                         (rMatB[1, 0] * rMPC_CtrlU[3, 0]) + (rMatB[1, 1] * rMPC_CtrlU[3, 1]) + (rMatB[1, 2] * rMPC_CtrlU[3, 2]) + (rMatB[1, 3] * rMPC_CtrlU[3, 3]) + (rMatB[1, 4] * rMPC_CtrlU[3, 4]);
rMPC_PredX[4, 2] := (rMatA[2, 0] * rMPC_PredX[3, 0]) + (rMatA[2, 1] * rMPC_PredX[3, 1]) + (rMatA[2, 2] * rMPC_PredX[3, 2]) + (rMatA[2, 3] * rMPC_PredX[3, 3]) +
                         (rMatA[2, 4] * rMPC_PredX[3, 4]) + (rMatA[2, 5] * rMPC_PredX[3, 5]) + (rMatA[2, 6] * rMPC_PredX[3, 6]) + (rMatA[2, 7] * rMPC_PredX[3, 7]) +
                         (rMatB[2, 0] * rMPC_CtrlU[3, 0]) + (rMatB[2, 1] * rMPC_CtrlU[3, 1]) + (rMatB[2, 2] * rMPC_CtrlU[3, 2]) + (rMatB[2, 3] * rMPC_CtrlU[3, 3]) + (rMatB[2, 4] * rMPC_CtrlU[3, 4]);
rMPC_PredX[4, 3] := (rMatA[3, 0] * rMPC_PredX[3, 0]) + (rMatA[3, 1] * rMPC_PredX[3, 1]) + (rMatA[3, 2] * rMPC_PredX[3, 2]) + (rMatA[3, 3] * rMPC_PredX[3, 3]) +
                         (rMatA[3, 4] * rMPC_PredX[3, 4]) + (rMatA[3, 5] * rMPC_PredX[3, 5]) + (rMatA[3, 6] * rMPC_PredX[3, 6]) + (rMatA[3, 7] * rMPC_PredX[3, 7]) +
                         (rMatB[3, 0] * rMPC_CtrlU[3, 0]) + (rMatB[3, 1] * rMPC_CtrlU[3, 1]) + (rMatB[3, 2] * rMPC_CtrlU[3, 2]) + (rMatB[3, 3] * rMPC_CtrlU[3, 3]) + (rMatB[3, 4] * rMPC_CtrlU[3, 4]);
rMPC_PredX[4, 4] := (rMatA[4, 0] * rMPC_PredX[3, 0]) + (rMatA[4, 1] * rMPC_PredX[3, 1]) + (rMatA[4, 2] * rMPC_PredX[3, 2]) + (rMatA[4, 3] * rMPC_PredX[3, 3]) +
                         (rMatA[4, 4] * rMPC_PredX[3, 4]) + (rMatA[4, 5] * rMPC_PredX[3, 5]) + (rMatA[4, 6] * rMPC_PredX[3, 6]) + (rMatA[4, 7] * rMPC_PredX[3, 7]) +
                         (rMatB[4, 0] * rMPC_CtrlU[3, 0]) + (rMatB[4, 1] * rMPC_CtrlU[3, 1]) + (rMatB[4, 2] * rMPC_CtrlU[3, 2]) + (rMatB[4, 3] * rMPC_CtrlU[3, 3]) + (rMatB[4, 4] * rMPC_CtrlU[3, 4]);
rMPC_PredX[4, 5] := (rMatA[5, 0] * rMPC_PredX[3, 0]) + (rMatA[5, 1] * rMPC_PredX[3, 1]) + (rMatA[5, 2] * rMPC_PredX[3, 2]) + (rMatA[5, 3] * rMPC_PredX[3, 3]) +
                         (rMatA[5, 4] * rMPC_PredX[3, 4]) + (rMatA[5, 5] * rMPC_PredX[3, 5]) + (rMatA[5, 6] * rMPC_PredX[3, 6]) + (rMatA[5, 7] * rMPC_PredX[3, 7]) +
                         (rMatB[5, 0] * rMPC_CtrlU[3, 0]) + (rMatB[5, 1] * rMPC_CtrlU[3, 1]) + (rMatB[5, 2] * rMPC_CtrlU[3, 2]) + (rMatB[5, 3] * rMPC_CtrlU[3, 3]) + (rMatB[5, 4] * rMPC_CtrlU[3, 4]);
rMPC_PredX[4, 6] := (rMatA[6, 0] * rMPC_PredX[3, 0]) + (rMatA[6, 1] * rMPC_PredX[3, 1]) + (rMatA[6, 2] * rMPC_PredX[3, 2]) + (rMatA[6, 3] * rMPC_PredX[3, 3]) +
                         (rMatA[6, 4] * rMPC_PredX[3, 4]) + (rMatA[6, 5] * rMPC_PredX[3, 5]) + (rMatA[6, 6] * rMPC_PredX[3, 6]) + (rMatA[6, 7] * rMPC_PredX[3, 7]) +
                         (rMatB[6, 0] * rMPC_CtrlU[3, 0]) + (rMatB[6, 1] * rMPC_CtrlU[3, 1]) + (rMatB[6, 2] * rMPC_CtrlU[3, 2]) + (rMatB[6, 3] * rMPC_CtrlU[3, 3]) + (rMatB[6, 4] * rMPC_CtrlU[3, 4]);
rMPC_PredX[4, 7] := (rMatA[7, 0] * rMPC_PredX[3, 0]) + (rMatA[7, 1] * rMPC_PredX[3, 1]) + (rMatA[7, 2] * rMPC_PredX[3, 2]) + (rMatA[7, 3] * rMPC_PredX[3, 3]) +
                         (rMatA[7, 4] * rMPC_PredX[3, 4]) + (rMatA[7, 5] * rMPC_PredX[3, 5]) + (rMatA[7, 6] * rMPC_PredX[3, 6]) + (rMatA[7, 7] * rMPC_PredX[3, 7]) +
                         (rMatB[7, 0] * rMPC_CtrlU[3, 0]) + (rMatB[7, 1] * rMPC_CtrlU[3, 1]) + (rMatB[7, 2] * rMPC_CtrlU[3, 2]) + (rMatB[7, 3] * rMPC_CtrlU[3, 3]) + (rMatB[7, 4] * rMPC_CtrlU[3, 4]);

(* === FORWARD STEP k = 4 -> PREDICT STEP k = 5 === *)
rMPC_PredX[5, 0] := (rMatA[0, 0] * rMPC_PredX[4, 0]) + (rMatA[0, 1] * rMPC_PredX[4, 1]) + (rMatA[0, 2] * rMPC_PredX[4, 2]) + (rMatA[0, 3] * rMPC_PredX[4, 3]) +
                         (rMatA[0, 4] * rMPC_PredX[4, 4]) + (rMatA[0, 5] * rMPC_PredX[4, 5]) + (rMatA[0, 6] * rMPC_PredX[4, 6]) + (rMatA[0, 7] * rMPC_PredX[4, 7]) +
                         (rMatB[0, 0] * rMPC_CtrlU[4, 0]) + (rMatB[0, 1] * rMPC_CtrlU[4, 1]) + (rMatB[0, 2] * rMPC_CtrlU[4, 2]) + (rMatB[0, 3] * rMPC_CtrlU[4, 3]) + (rMatB[0, 4] * rMPC_CtrlU[4, 4]);
rMPC_PredX[5, 1] := (rMatA[1, 0] * rMPC_PredX[4, 0]) + (rMatA[1, 1] * rMPC_PredX[4, 1]) + (rMatA[1, 2] * rMPC_PredX[4, 2]) + (rMatA[1, 3] * rMPC_PredX[4, 3]) +
                         (rMatA[1, 4] * rMPC_PredX[4, 4]) + (rMatA[1, 5] * rMPC_PredX[4, 5]) + (rMatA[1, 6] * rMPC_PredX[4, 6]) + (rMatA[1, 7] * rMPC_PredX[4, 7]) +
                         (rMatB[1, 0] * rMPC_CtrlU[4, 0]) + (rMatB[1, 1] * rMPC_CtrlU[4, 1]) + (rMatB[1, 2] * rMPC_CtrlU[4, 2]) + (rMatB[1, 3] * rMPC_CtrlU[4, 3]) + (rMatB[1, 4] * rMPC_CtrlU[4, 4]);
rMPC_PredX[5, 2] := (rMatA[2, 0] * rMPC_PredX[4, 0]) + (rMatA[2, 1] * rMPC_PredX[4, 1]) + (rMatA[2, 2] * rMPC_PredX[4, 2]) + (rMatA[2, 3] * rMPC_PredX[4, 3]) +
                         (rMatA[2, 4] * rMPC_PredX[4, 4]) + (rMatA[2, 5] * rMPC_PredX[4, 5]) + (rMatA[2, 6] * rMPC_PredX[4, 6]) + (rMatA[2, 7] * rMPC_PredX[4, 7]) +
                         (rMatB[2, 0] * rMPC_CtrlU[4, 0]) + (rMatB[2, 1] * rMPC_CtrlU[4, 1]) + (rMatB[2, 2] * rMPC_CtrlU[4, 2]) + (rMatB[2, 3] * rMPC_CtrlU[4, 3]) + (rMatB[2, 4] * rMPC_CtrlU[4, 4]);
rMPC_PredX[5, 3] := (rMatA[3, 0] * rMPC_PredX[4, 0]) + (rMatA[3, 1] * rMPC_PredX[4, 1]) + (rMatA[3, 2] * rMPC_PredX[4, 2]) + (rMatA[3, 3] * rMPC_PredX[4, 3]) +
                         (rMatA[3, 4] * rMPC_PredX[4, 4]) + (rMatA[3, 5] * rMPC_PredX[4, 5]) + (rMatA[3, 6] * rMPC_PredX[4, 6]) + (rMatA[3, 7] * rMPC_PredX[4, 7]) +
                         (rMatB[3, 0] * rMPC_CtrlU[4, 0]) + (rMatB[3, 1] * rMPC_CtrlU[4, 1]) + (rMatB[3, 2] * rMPC_CtrlU[4, 2]) + (rMatB[3, 3] * rMPC_CtrlU[4, 3]) + (rMatB[3, 4] * rMPC_CtrlU[4, 4]);
rMPC_PredX[5, 4] := (rMatA[4, 0] * rMPC_PredX[4, 0]) + (rMatA[4, 1] * rMPC_PredX[4, 1]) + (rMatA[4, 2] * rMPC_PredX[4, 2]) + (rMatA[4, 3] * rMPC_PredX[4, 3]) +
                         (rMatA[4, 4] * rMPC_PredX[4, 4]) + (rMatA[4, 5] * rMPC_PredX[4, 5]) + (rMatA[4, 6] * rMPC_PredX[4, 6]) + (rMatA[4, 7] * rMPC_PredX[4, 7]) +
                         (rMatB[4, 0] * rMPC_CtrlU[4, 0]) + (rMatB[4, 1] * rMPC_CtrlU[4, 1]) + (rMatB[4, 2] * rMPC_CtrlU[4, 2]) + (rMatB[4, 3] * rMPC_CtrlU[4, 3]) + (rMatB[4, 4] * rMPC_CtrlU[4, 4]);
rMPC_PredX[5, 5] := (rMatA[5, 0] * rMPC_PredX[4, 0]) + (rMatA[5, 1] * rMPC_PredX[4, 1]) + (rMatA[5, 2] * rMPC_PredX[4, 2]) + (rMatA[5, 3] * rMPC_PredX[4, 3]) +
                         (rMatA[5, 4] * rMPC_PredX[4, 4]) + (rMatA[5, 5] * rMPC_PredX[4, 5]) + (rMatA[5, 6] * rMPC_PredX[4, 6]) + (rMatA[5, 7] * rMPC_PredX[4, 7]) +
                         (rMatB[5, 0] * rMPC_CtrlU[4, 0]) + (rMatB[5, 1] * rMPC_CtrlU[4, 1]) + (rMatB[5, 2] * rMPC_CtrlU[4, 2]) + (rMatB[5, 3] * rMPC_CtrlU[4, 3]) + (rMatB[5, 4] * rMPC_CtrlU[4, 4]);
rMPC_PredX[5, 6] := (rMatA[6, 0] * rMPC_PredX[4, 0]) + (rMatA[6, 1] * rMPC_PredX[4, 1]) + (rMatA[6, 2] * rMPC_PredX[4, 2]) + (rMatA[6, 3] * rMPC_PredX[4, 3]) +
                         (rMatA[6, 4] * rMPC_PredX[4, 4]) + (rMatA[6, 5] * rMPC_PredX[4, 5]) + (rMatA[6, 6] * rMPC_PredX[4, 6]) + (rMatA[6, 7] * rMPC_PredX[4, 7]) +
                         (rMatB[6, 0] * rMPC_CtrlU[4, 0]) + (rMatB[6, 1] * rMPC_CtrlU[4, 1]) + (rMatB[6, 2] * rMPC_CtrlU[4, 2]) + (rMatB[6, 3] * rMPC_CtrlU[4, 3]) + (rMatB[6, 4] * rMPC_CtrlU[4, 4]);
rMPC_PredX[5, 7] := (rMatA[7, 0] * rMPC_PredX[4, 0]) + (rMatA[7, 1] * rMPC_PredX[4, 1]) + (rMatA[7, 2] * rMPC_PredX[4, 2]) + (rMatA[7, 3] * rMPC_PredX[4, 3]) +
                         (rMatA[7, 4] * rMPC_PredX[4, 4]) + (rMatA[7, 5] * rMPC_PredX[4, 5]) + (rMatA[7, 6] * rMPC_PredX[4, 6]) + (rMatA[7, 7] * rMPC_PredX[4, 7]) +
                         (rMatB[7, 0] * rMPC_CtrlU[4, 0]) + (rMatB[7, 1] * rMPC_CtrlU[4, 1]) + (rMatB[7, 2] * rMPC_CtrlU[4, 2]) + (rMatB[7, 3] * rMPC_CtrlU[4, 3]) + (rMatB[7, 4] * rMPC_CtrlU[4, 4]);

(* === FORWARD STEP k = 5 -> PREDICT STEP k = 6 === *)
rMPC_PredX[6, 0] := (rMatA[0, 0] * rMPC_PredX[5, 0]) + (rMatA[0, 1] * rMPC_PredX[5, 1]) + (rMatA[0, 2] * rMPC_PredX[5, 2]) + (rMatA[0, 3] * rMPC_PredX[5, 3]) +
                         (rMatA[0, 4] * rMPC_PredX[5, 4]) + (rMatA[0, 5] * rMPC_PredX[5, 5]) + (rMatA[0, 6] * rMPC_PredX[5, 6]) + (rMatA[0, 7] * rMPC_PredX[5, 7]) +
                         (rMatB[0, 0] * rMPC_CtrlU[5, 0]) + (rMatB[0, 1] * rMPC_CtrlU[5, 1]) + (rMatB[0, 2] * rMPC_CtrlU[5, 2]) + (rMatB[0, 3] * rMPC_CtrlU[5, 3]) + (rMatB[0, 4] * rMPC_CtrlU[5, 4]);
rMPC_PredX[6, 1] := (rMatA[1, 0] * rMPC_PredX[5, 0]) + (rMatA[1, 1] * rMPC_PredX[5, 1]) + (rMatA[1, 2] * rMPC_PredX[5, 2]) + (rMatA[1, 3] * rMPC_PredX[5, 3]) +
                         (rMatA[1, 4] * rMPC_PredX[5, 4]) + (rMatA[1, 5] * rMPC_PredX[5, 5]) + (rMatA[1, 6] * rMPC_PredX[5, 6]) + (rMatA[1, 7] * rMPC_PredX[5, 7]) +
                         (rMatB[1, 0] * rMPC_CtrlU[5, 0]) + (rMatB[1, 1] * rMPC_CtrlU[5, 1]) + (rMatB[1, 2] * rMPC_CtrlU[5, 2]) + (rMatB[1, 3] * rMPC_CtrlU[5, 3]) + (rMatB[1, 4] * rMPC_CtrlU[5, 4]);
rMPC_PredX[6, 2] := (rMatA[2, 0] * rMPC_PredX[5, 0]) + (rMatA[2, 1] * rMPC_PredX[5, 1]) + (rMatA[2, 2] * rMPC_PredX[5, 2]) + (rMatA[2, 3] * rMPC_PredX[5, 3]) +
                         (rMatA[2, 4] * rMPC_PredX[5, 4]) + (rMatA[2, 5] * rMPC_PredX[5, 5]) + (rMatA[2, 6] * rMPC_PredX[5, 6]) + (rMatA[2, 7] * rMPC_PredX[5, 7]) +
                         (rMatB[2, 0] * rMPC_CtrlU[5, 0]) + (rMatB[2, 1] * rMPC_CtrlU[5, 1]) + (rMatB[2, 2] * rMPC_CtrlU[5, 2]) + (rMatB[2, 3] * rMPC_CtrlU[5, 3]) + (rMatB[2, 4] * rMPC_CtrlU[5, 4]);
rMPC_PredX[6, 3] := (rMatA[3, 0] * rMPC_PredX[5, 0]) + (rMatA[3, 1] * rMPC_PredX[5, 1]) + (rMatA[3, 2] * rMPC_PredX[5, 2]) + (rMatA[3, 3] * rMPC_PredX[5, 3]) +
                         (rMatA[3, 4] * rMPC_PredX[5, 4]) + (rMatA[3, 5] * rMPC_PredX[5, 5]) + (rMatA[3, 6] * rMPC_PredX[5, 6]) + (rMatA[3, 7] * rMPC_PredX[5, 7]) +
                         (rMatB[3, 0] * rMPC_CtrlU[5, 0]) + (rMatB[3, 1] * rMPC_CtrlU[5, 1]) + (rMatB[3, 2] * rMPC_CtrlU[5, 2]) + (rMatB[3, 3] * rMPC_CtrlU[5, 3]) + (rMatB[3, 4] * rMPC_CtrlU[5, 4]);
rMPC_PredX[6, 4] := (rMatA[4, 0] * rMPC_PredX[5, 0]) + (rMatA[4, 1] * rMPC_PredX[5, 1]) + (rMatA[4, 2] * rMPC_PredX[5, 2]) + (rMatA[4, 3] * rMPC_PredX[5, 3]) +
                         (rMatA[4, 4] * rMPC_PredX[5, 4]) + (rMatA[4, 5] * rMPC_PredX[5, 5]) + (rMatA[4, 6] * rMPC_PredX[5, 6]) + (rMatA[4, 7] * rMPC_PredX[5, 7]) +
                         (rMatB[4, 0] * rMPC_CtrlU[5, 0]) + (rMatB[4, 1] * rMPC_CtrlU[5, 1]) + (rMatB[4, 2] * rMPC_CtrlU[5, 2]) + (rMatB[4, 3] * rMPC_CtrlU[5, 3]) + (rMatB[4, 4] * rMPC_CtrlU[5, 4]);
rMPC_PredX[6, 5] := (rMatA[5, 0] * rMPC_PredX[5, 0]) + (rMatA[5, 1] * rMPC_PredX[5, 1]) + (rMatA[5, 2] * rMPC_PredX[5, 2]) + (rMatA[5, 3] * rMPC_PredX[5, 3]) +
                         (rMatA[5, 4] * rMPC_PredX[5, 4]) + (rMatA[5, 5] * rMPC_PredX[5, 5]) + (rMatA[5, 6] * rMPC_PredX[5, 6]) + (rMatA[5, 7] * rMPC_PredX[5, 7]) +
                         (rMatB[5, 0] * rMPC_CtrlU[5, 0]) + (rMatB[5, 1] * rMPC_CtrlU[5, 1]) + (rMatB[5, 2] * rMPC_CtrlU[5, 2]) + (rMatB[5, 3] * rMPC_CtrlU[5, 3]) + (rMatB[5, 4] * rMPC_CtrlU[5, 4]);
rMPC_PredX[6, 6] := (rMatA[6, 0] * rMPC_PredX[5, 0]) + (rMatA[6, 1] * rMPC_PredX[5, 1]) + (rMatA[6, 2] * rMPC_PredX[5, 2]) + (rMatA[6, 3] * rMPC_PredX[5, 3]) +
                         (rMatA[6, 4] * rMPC_PredX[5, 4]) + (rMatA[6, 5] * rMPC_PredX[5, 5]) + (rMatA[6, 6] * rMPC_PredX[5, 6]) + (rMatA[6, 7] * rMPC_PredX[5, 7]) +
                         (rMatB[6, 0] * rMPC_CtrlU[5, 0]) + (rMatB[6, 1] * rMPC_CtrlU[5, 1]) + (rMatB[6, 2] * rMPC_CtrlU[5, 2]) + (rMatB[6, 3] * rMPC_CtrlU[5, 3]) + (rMatB[6, 4] * rMPC_CtrlU[5, 4]);
rMPC_PredX[6, 7] := (rMatA[7, 0] * rMPC_PredX[5, 0]) + (rMatA[7, 1] * rMPC_PredX[5, 1]) + (rMatA[7, 2] * rMPC_PredX[5, 2]) + (rMatA[7, 3] * rMPC_PredX[5, 3]) +
                         (rMatA[7, 4] * rMPC_PredX[5, 4]) + (rMatA[7, 5] * rMPC_PredX[5, 5]) + (rMatA[7, 6] * rMPC_PredX[5, 6]) + (rMatA[7, 7] * rMPC_PredX[5, 7]) +
                         (rMatB[7, 0] * rMPC_CtrlU[5, 0]) + (rMatB[7, 1] * rMPC_CtrlU[5, 1]) + (rMatB[7, 2] * rMPC_CtrlU[5, 2]) + (rMatB[7, 3] * rMPC_CtrlU[5, 3]) + (rMatB[7, 4] * rMPC_CtrlU[5, 4]);

(* === FORWARD STEP k = 6 -> PREDICT STEP k = 7 === *)
rMPC_PredX[7, 0] := (rMatA[0, 0] * rMPC_PredX[6, 0]) + (rMatA[0, 1] * rMPC_PredX[6, 1]) + (rMatA[0, 2] * rMPC_PredX[6, 2]) + (rMatA[0, 3] * rMPC_PredX[6, 3]) +
                         (rMatA[0, 4] * rMPC_PredX[6, 4]) + (rMatA[0, 5] * rMPC_PredX[6, 5]) + (rMatA[0, 6] * rMPC_PredX[6, 6]) + (rMatA[0, 7] * rMPC_PredX[6, 7]) +
                         (rMatB[0, 0] * rMPC_CtrlU[6, 0]) + (rMatB[0, 1] * rMPC_CtrlU[6, 1]) + (rMatB[0, 2] * rMPC_CtrlU[6, 2]) + (rMatB[0, 3] * rMPC_CtrlU[6, 3]) + (rMatB[0, 4] * rMPC_CtrlU[6, 4]);
rMPC_PredX[7, 1] := (rMatA[1, 0] * rMPC_PredX[6, 0]) + (rMatA[1, 1] * rMPC_PredX[6, 1]) + (rMatA[1, 2] * rMPC_PredX[6, 2]) + (rMatA[1, 3] * rMPC_PredX[6, 3]) +
                         (rMatA[1, 4] * rMPC_PredX[6, 4]) + (rMatA[1, 5] * rMPC_PredX[6, 5]) + (rMatA[1, 6] * rMPC_PredX[6, 6]) + (rMatA[1, 7] * rMPC_PredX[6, 7]) +
                         (rMatB[1, 0] * rMPC_CtrlU[6, 0]) + (rMatB[1, 1] * rMPC_CtrlU[6, 1]) + (rMatB[1, 2] * rMPC_CtrlU[6, 2]) + (rMatB[1, 3] * rMPC_CtrlU[6, 3]) + (rMatB[1, 4] * rMPC_CtrlU[6, 4]);
rMPC_PredX[7, 2] := (rMatA[2, 0] * rMPC_PredX[6, 0]) + (rMatA[2, 1] * rMPC_PredX[6, 1]) + (rMatA[2, 2] * rMPC_PredX[6, 2]) + (rMatA[2, 3] * rMPC_PredX[6, 3]) +
                         (rMatA[2, 4] * rMPC_PredX[6, 4]) + (rMatA[2, 5] * rMPC_PredX[6, 5]) + (rMatA[2, 6] * rMPC_PredX[6, 6]) + (rMatA[2, 7] * rMPC_PredX[6, 7]) +
                         (rMatB[2, 0] * rMPC_CtrlU[6, 0]) + (rMatB[2, 1] * rMPC_CtrlU[6, 1]) + (rMatB[2, 2] * rMPC_CtrlU[6, 2]) + (rMatB[2, 3] * rMPC_CtrlU[6, 3]) + (rMatB[2, 4] * rMPC_CtrlU[6, 4]);
rMPC_PredX[7, 3] := (rMatA[3, 0] * rMPC_PredX[6, 0]) + (rMatA[3, 1] * rMPC_PredX[6, 1]) + (rMatA[3, 2] * rMPC_PredX[6, 2]) + (rMatA[3, 3] * rMPC_PredX[6, 3]) +
                         (rMatA[3, 4] * rMPC_PredX[6, 4]) + (rMatA[3, 5] * rMPC_PredX[6, 5]) + (rMatA[3, 6] * rMPC_PredX[6, 6]) + (rMatA[3, 7] * rMPC_PredX[6, 7]) +
                         (rMatB[3, 0] * rMPC_CtrlU[6, 0]) + (rMatB[3, 1] * rMPC_CtrlU[6, 1]) + (rMatB[3, 2] * rMPC_CtrlU[6, 2]) + (rMatB[3, 3] * rMPC_CtrlU[6, 3]) + (rMatB[3, 4] * rMPC_CtrlU[6, 4]);
rMPC_PredX[7, 4] := (rMatA[4, 0] * rMPC_PredX[6, 0]) + (rMatA[4, 1] * rMPC_PredX[6, 1]) + (rMatA[4, 2] * rMPC_PredX[6, 2]) + (rMatA[4, 3] * rMPC_PredX[6, 3]) +
                         (rMatA[4, 4] * rMPC_PredX[6, 4]) + (rMatA[4, 5] * rMPC_PredX[6, 5]) + (rMatA[4, 6] * rMPC_PredX[6, 6]) + (rMatA[4, 7] * rMPC_PredX[6, 7]) +
                         (rMatB[4, 0] * rMPC_CtrlU[6, 0]) + (rMatB[4, 1] * rMPC_CtrlU[6, 1]) + (rMatB[4, 2] * rMPC_CtrlU[6, 2]) + (rMatB[4, 3] * rMPC_CtrlU[6, 3]) + (rMatB[4, 4] * rMPC_CtrlU[6, 4]);
rMPC_PredX[7, 5] := (rMatA[5, 0] * rMPC_PredX[6, 0]) + (rMatA[5, 1] * rMPC_PredX[6, 1]) + (rMatA[5, 2] * rMPC_PredX[6, 2]) + (rMatA[5, 3] * rMPC_PredX[6, 3]) +
                         (rMatA[5, 4] * rMPC_PredX[6, 4]) + (rMatA[5, 5] * rMPC_PredX[6, 5]) + (rMatA[5, 6] * rMPC_PredX[6, 6]) + (rMatA[5, 7] * rMPC_PredX[6, 7]) +
                         (rMatB[5, 0] * rMPC_CtrlU[6, 0]) + (rMatB[5, 1] * rMPC_CtrlU[6, 1]) + (rMatB[5, 2] * rMPC_CtrlU[6, 2]) + (rMatB[5, 3] * rMPC_CtrlU[6, 3]) + (rMatB[5, 4] * rMPC_CtrlU[6, 4]);
rMPC_PredX[7, 6] := (rMatA[6, 0] * rMPC_PredX[6, 0]) + (rMatA[6, 1] * rMPC_PredX[6, 1]) + (rMatA[6, 2] * rMPC_PredX[6, 2]) + (rMatA[6, 3] * rMPC_PredX[6, 3]) +
                         (rMatA[6, 4] * rMPC_PredX[6, 4]) + (rMatA[6, 5] * rMPC_PredX[6, 5]) + (rMatA[6, 6] * rMPC_PredX[6, 6]) + (rMatA[6, 7] * rMPC_PredX[6, 7]) +
                         (rMatB[6, 0] * rMPC_CtrlU[6, 0]) + (rMatB[6, 1] * rMPC_CtrlU[6, 1]) + (rMatB[6, 2] * rMPC_CtrlU[6, 2]) + (rMatB[6, 3] * rMPC_CtrlU[6, 3]) + (rMatB[6, 4] * rMPC_CtrlU[6, 4]);
rMPC_PredX[7, 7] := (rMatA[7, 0] * rMPC_PredX[6, 0]) + (rMatA[7, 1] * rMPC_PredX[6, 1]) + (rMatA[7, 2] * rMPC_PredX[6, 2]) + (rMatA[7, 3] * rMPC_PredX[6, 3]) +
                         (rMatA[7, 4] * rMPC_PredX[6, 4]) + (rMatA[7, 5] * rMPC_PredX[6, 5]) + (rMatA[7, 6] * rMPC_PredX[6, 6]) + (rMatA[7, 7] * rMPC_PredX[6, 7]) +
                         (rMatB[7, 0] * rMPC_CtrlU[6, 0]) + (rMatB[7, 1] * rMPC_CtrlU[6, 1]) + (rMatB[7, 2] * rMPC_CtrlU[6, 2]) + (rMatB[7, 3] * rMPC_CtrlU[6, 3]) + (rMatB[7, 4] * rMPC_CtrlU[6, 4]);

(* === FORWARD STEP k = 7 -> PREDICT STEP k = 8 === *)
rMPC_PredX[8, 0] := (rMatA[0, 0] * rMPC_PredX[7, 0]) + (rMatA[0, 1] * rMPC_PredX[7, 1]) + (rMatA[0, 2] * rMPC_PredX[7, 2]) + (rMatA[0, 3] * rMPC_PredX[7, 3]) +
                         (rMatA[0, 4] * rMPC_PredX[7, 4]) + (rMatA[0, 5] * rMPC_PredX[7, 5]) + (rMatA[0, 6] * rMPC_PredX[7, 6]) + (rMatA[0, 7] * rMPC_PredX[7, 7]) +
                         (rMatB[0, 0] * rMPC_CtrlU[7, 0]) + (rMatB[0, 1] * rMPC_CtrlU[7, 1]) + (rMatB[0, 2] * rMPC_CtrlU[7, 2]) + (rMatB[0, 3] * rMPC_CtrlU[7, 3]) + (rMatB[0, 4] * rMPC_CtrlU[7, 4]);
rMPC_PredX[8, 1] := (rMatA[1, 0] * rMPC_PredX[7, 0]) + (rMatA[1, 1] * rMPC_PredX[7, 1]) + (rMatA[1, 2] * rMPC_PredX[7, 2]) + (rMatA[1, 3] * rMPC_PredX[7, 3]) +
                         (rMatA[1, 4] * rMPC_PredX[7, 4]) + (rMatA[1, 5] * rMPC_PredX[7, 5]) + (rMatA[1, 6] * rMPC_PredX[7, 6]) + (rMatA[1, 7] * rMPC_PredX[7, 7]) +
                         (rMatB[1, 0] * rMPC_CtrlU[7, 0]) + (rMatB[1, 1] * rMPC_CtrlU[7, 1]) + (rMatB[1, 2] * rMPC_CtrlU[7, 2]) + (rMatB[1, 3] * rMPC_CtrlU[7, 3]) + (rMatB[1, 4] * rMPC_CtrlU[7, 4]);
rMPC_PredX[8, 2] := (rMatA[2, 0] * rMPC_PredX[7, 0]) + (rMatA[2, 1] * rMPC_PredX[7, 1]) + (rMatA[2, 2] * rMPC_PredX[7, 2]) + (rMatA[2, 3] * rMPC_PredX[7, 3]) +
                         (rMatA[2, 4] * rMPC_PredX[7, 4]) + (rMatA[2, 5] * rMPC_PredX[7, 5]) + (rMatA[2, 6] * rMPC_PredX[7, 6]) + (rMatA[2, 7] * rMPC_PredX[7, 7]) +
                         (rMatB[2, 0] * rMPC_CtrlU[7, 0]) + (rMatB[2, 1] * rMPC_CtrlU[7, 1]) + (rMatB[2, 2] * rMPC_CtrlU[7, 2]) + (rMatB[2, 3] * rMPC_CtrlU[7, 3]) + (rMatB[2, 4] * rMPC_CtrlU[7, 4]);
rMPC_PredX[8, 3] := (rMatA[3, 0] * rMPC_PredX[7, 0]) + (rMatA[3, 1] * rMPC_PredX[7, 1]) + (rMatA[3, 2] * rMPC_PredX[7, 2]) + (rMatA[3, 3] * rMPC_PredX[7, 3]) +
                         (rMatA[3, 4] * rMPC_PredX[7, 4]) + (rMatA[3, 5] * rMPC_PredX[7, 5]) + (rMatA[3, 6] * rMPC_PredX[7, 6]) + (rMatA[3, 7] * rMPC_PredX[7, 7]) +
                         (rMatB[3, 0] * rMPC_CtrlU[7, 0]) + (rMatB[3, 1] * rMPC_CtrlU[7, 1]) + (rMatB[3, 2] * rMPC_CtrlU[7, 2]) + (rMatB[3, 3] * rMPC_CtrlU[7, 3]) + (rMatB[3, 4] * rMPC_CtrlU[7, 4]);
rMPC_PredX[8, 4] := (rMatA[4, 0] * rMPC_PredX[7, 0]) + (rMatA[4, 1] * rMPC_PredX[7, 1]) + (rMatA[4, 2] * rMPC_PredX[7, 2]) + (rMatA[4, 3] * rMPC_PredX[7, 3]) +
                         (rMatA[4, 4] * rMPC_PredX[7, 4]) + (rMatA[4, 5] * rMPC_PredX[7, 5]) + (rMatA[4, 6] * rMPC_PredX[7, 6]) + (rMatA[4, 7] * rMPC_PredX[7, 7]) +
                         (rMatB[4, 0] * rMPC_CtrlU[7, 0]) + (rMatB[4, 1] * rMPC_CtrlU[7, 1]) + (rMatB[4, 2] * rMPC_CtrlU[7, 2]) + (rMatB[4, 3] * rMPC_CtrlU[7, 3]) + (rMatB[4, 4] * rMPC_CtrlU[7, 4]);
rMPC_PredX[8, 5] := (rMatA[5, 0] * rMPC_PredX[7, 0]) + (rMatA[5, 1] * rMPC_PredX[7, 1]) + (rMatA[5, 2] * rMPC_PredX[7, 2]) + (rMatA[5, 3] * rMPC_PredX[7, 3]) +
                         (rMatA[5, 4] * rMPC_PredX[7, 4]) + (rMatA[5, 5] * rMPC_PredX[7, 5]) + (rMatA[5, 6] * rMPC_PredX[7, 6]) + (rMatA[5, 7] * rMPC_PredX[7, 7]) +
                         (rMatB[5, 0] * rMPC_CtrlU[7, 0]) + (rMatB[5, 1] * rMPC_CtrlU[7, 1]) + (rMatB[5, 2] * rMPC_CtrlU[7, 2]) + (rMatB[5, 3] * rMPC_CtrlU[7, 3]) + (rMatB[5, 4] * rMPC_CtrlU[7, 4]);
rMPC_PredX[8, 6] := (rMatA[6, 0] * rMPC_PredX[7, 0]) + (rMatA[6, 1] * rMPC_PredX[7, 1]) + (rMatA[6, 2] * rMPC_PredX[7, 2]) + (rMatA[6, 3] * rMPC_PredX[7, 3]) +
                         (rMatA[6, 4] * rMPC_PredX[7, 4]) + (rMatA[6, 5] * rMPC_PredX[7, 5]) + (rMatA[6, 6] * rMPC_PredX[7, 6]) + (rMatA[6, 7] * rMPC_PredX[7, 7]) +
                         (rMatB[6, 0] * rMPC_CtrlU[7, 0]) + (rMatB[6, 1] * rMPC_CtrlU[7, 1]) + (rMatB[6, 2] * rMPC_CtrlU[7, 2]) + (rMatB[6, 3] * rMPC_CtrlU[7, 3]) + (rMatB[6, 4] * rMPC_CtrlU[7, 4]);
rMPC_PredX[8, 7] := (rMatA[7, 0] * rMPC_PredX[7, 0]) + (rMatA[7, 1] * rMPC_PredX[7, 1]) + (rMatA[7, 2] * rMPC_PredX[7, 2]) + (rMatA[7, 3] * rMPC_PredX[7, 3]) +
                         (rMatA[7, 4] * rMPC_PredX[7, 4]) + (rMatA[7, 5] * rMPC_PredX[7, 5]) + (rMatA[7, 6] * rMPC_PredX[7, 6]) + (rMatA[7, 7] * rMPC_PredX[7, 7]) +
                         (rMatB[7, 0] * rMPC_CtrlU[7, 0]) + (rMatB[7, 1] * rMPC_CtrlU[7, 1]) + (rMatB[7, 2] * rMPC_CtrlU[7, 2]) + (rMatB[7, 3] * rMPC_CtrlU[7, 3]) + (rMatB[7, 4] * rMPC_CtrlU[7, 4]);

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 3.4: CUMULATIVE QUADRATIC OBJECTIVE FUNCTIONAL J                                  *)
(* J = sum_{k=0}^{7} [ (X_k - X_sp)^T * Q * (X_k - X_sp) + (U_k - U_prev)^T * R * (U_k - U_prev) ] + (X_8 - X_sp)^T * P * (X_8 - X_sp) *)
(* ----------------------------------------------------------------------------------------- *)
rMPC_TotalCost := 0.0;
(* Step k=0 Quadratic Stage Cost *)
rTempDelta := rMPC_PredX[0, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[0, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[0, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[0, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[0, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[0, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[0, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[0, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[7] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[0, 0] - rInput_uPrev[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[0, 1] - rInput_uPrev[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[0, 2] - rInput_uPrev[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[0, 3] - rInput_uPrev[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[0, 4] - rInput_uPrev[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[4] * rTempDelta * rTempDelta);

(* Step k=1 Quadratic Stage Cost *)
rTempDelta := rMPC_PredX[1, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[1, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[1, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[1, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[1, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[1, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[1, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[1, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[7] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[1, 0] - rInput_uPrev[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[1, 1] - rInput_uPrev[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[1, 2] - rInput_uPrev[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[1, 3] - rInput_uPrev[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[1, 4] - rInput_uPrev[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[4] * rTempDelta * rTempDelta);

(* Step k=2 Quadratic Stage Cost *)
rTempDelta := rMPC_PredX[2, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[2, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[2, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[2, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[2, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[2, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[2, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[2, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[7] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[2, 0] - rInput_uPrev[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[2, 1] - rInput_uPrev[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[2, 2] - rInput_uPrev[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[2, 3] - rInput_uPrev[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[2, 4] - rInput_uPrev[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[4] * rTempDelta * rTempDelta);

(* Step k=3 Quadratic Stage Cost *)
rTempDelta := rMPC_PredX[3, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[3, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[3, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[3, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[3, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[3, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[3, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[3, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[7] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[3, 0] - rInput_uPrev[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[3, 1] - rInput_uPrev[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[3, 2] - rInput_uPrev[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[3, 3] - rInput_uPrev[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[3, 4] - rInput_uPrev[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[4] * rTempDelta * rTempDelta);

(* Step k=4 Quadratic Stage Cost *)
rTempDelta := rMPC_PredX[4, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[4, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[4, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[4, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[4, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[4, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[4, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[4, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[7] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[4, 0] - rInput_uPrev[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[4, 1] - rInput_uPrev[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[4, 2] - rInput_uPrev[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[4, 3] - rInput_uPrev[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[4, 4] - rInput_uPrev[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[4] * rTempDelta * rTempDelta);

(* Step k=5 Quadratic Stage Cost *)
rTempDelta := rMPC_PredX[5, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[5, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[5, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[5, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[5, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[5, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[5, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[5, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[7] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[5, 0] - rInput_uPrev[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[5, 1] - rInput_uPrev[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[5, 2] - rInput_uPrev[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[5, 3] - rInput_uPrev[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[5, 4] - rInput_uPrev[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[4] * rTempDelta * rTempDelta);

(* Step k=6 Quadratic Stage Cost *)
rTempDelta := rMPC_PredX[6, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[6, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[6, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[6, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[6, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[6, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[6, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[6, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[7] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[6, 0] - rInput_uPrev[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[6, 1] - rInput_uPrev[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[6, 2] - rInput_uPrev[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[6, 3] - rInput_uPrev[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[6, 4] - rInput_uPrev[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[4] * rTempDelta * rTempDelta);

(* Step k=7 Quadratic Stage Cost *)
rTempDelta := rMPC_PredX[7, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[7, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[7, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[7, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[7, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[7, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[7, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[7, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightQ[7] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[7, 0] - rInput_uPrev[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[7, 1] - rInput_uPrev[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[7, 2] - rInput_uPrev[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[7, 3] - rInput_uPrev[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_CtrlU[7, 4] - rInput_uPrev[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightR[4] * rTempDelta * rTempDelta);

(* Terminal Horizon Cost at k=8 with Terminal Penalty Matrix P *)
rTempDelta := rMPC_PredX[8, 0] - rState_xSp[0];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[0] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[8, 1] - rState_xSp[1];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[1] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[8, 2] - rState_xSp[2];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[2] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[8, 3] - rState_xSp[3];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[3] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[8, 4] - rState_xSp[4];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[4] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[8, 5] - rState_xSp[5];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[5] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[8, 6] - rState_xSp[6];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[6] * rTempDelta * rTempDelta);
rTempDelta := rMPC_PredX[8, 7] - rState_xSp[7];
rMPC_TotalCost := rMPC_TotalCost + (rMPC_WeightP[7] * rTempDelta * rTempDelta);

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 3.5: UNROLLED BACKWARD ADJOINT COSTATE RECURSION (Lambda_k)                       *)
(* Terminal Condition: Lambda[8, i] = 2 * P[i] * (X[8, i] - X_sp[i])                        *)
(* Recursion: Lambda[k, i] = 2 * Q[i] * (X[k, i] - X_sp[i]) + sum_j ( A[j, i] * Lambda[k+1, j] ) *)
(* ----------------------------------------------------------------------------------------- *)
(* Terminal Costate Initialization at k=8 *)
rMPC_AdjointLam[8, 0] := 2.0 * rMPC_WeightP[0] * (rMPC_PredX[8, 0] - rState_xSp[0]);
rMPC_AdjointLam[8, 1] := 2.0 * rMPC_WeightP[1] * (rMPC_PredX[8, 1] - rState_xSp[1]);
rMPC_AdjointLam[8, 2] := 2.0 * rMPC_WeightP[2] * (rMPC_PredX[8, 2] - rState_xSp[2]);
rMPC_AdjointLam[8, 3] := 2.0 * rMPC_WeightP[3] * (rMPC_PredX[8, 3] - rState_xSp[3]);
rMPC_AdjointLam[8, 4] := 2.0 * rMPC_WeightP[4] * (rMPC_PredX[8, 4] - rState_xSp[4]);
rMPC_AdjointLam[8, 5] := 2.0 * rMPC_WeightP[5] * (rMPC_PredX[8, 5] - rState_xSp[5]);
rMPC_AdjointLam[8, 6] := 2.0 * rMPC_WeightP[6] * (rMPC_PredX[8, 6] - rState_xSp[6]);
rMPC_AdjointLam[8, 7] := 2.0 * rMPC_WeightP[7] * (rMPC_PredX[8, 7] - rState_xSp[7]);

(* Backward Adjoint Step k = 7 *)
rMPC_AdjointLam[7, 0] := (2.0 * rMPC_WeightQ[0] * (rMPC_PredX[7, 0] - rState_xSp[0])) +
                            (rMatA[0, 0] * rMPC_AdjointLam[8, 0]) + (rMatA[1, 0] * rMPC_AdjointLam[8, 1]) + (rMatA[2, 0] * rMPC_AdjointLam[8, 2]) + (rMatA[3, 0] * rMPC_AdjointLam[8, 3]) +
                            (rMatA[4, 0] * rMPC_AdjointLam[8, 4]) + (rMatA[5, 0] * rMPC_AdjointLam[8, 5]) + (rMatA[6, 0] * rMPC_AdjointLam[8, 6]) + (rMatA[7, 0] * rMPC_AdjointLam[8, 7]);
rMPC_AdjointLam[7, 1] := (2.0 * rMPC_WeightQ[1] * (rMPC_PredX[7, 1] - rState_xSp[1])) +
                            (rMatA[0, 1] * rMPC_AdjointLam[8, 0]) + (rMatA[1, 1] * rMPC_AdjointLam[8, 1]) + (rMatA[2, 1] * rMPC_AdjointLam[8, 2]) + (rMatA[3, 1] * rMPC_AdjointLam[8, 3]) +
                            (rMatA[4, 1] * rMPC_AdjointLam[8, 4]) + (rMatA[5, 1] * rMPC_AdjointLam[8, 5]) + (rMatA[6, 1] * rMPC_AdjointLam[8, 6]) + (rMatA[7, 1] * rMPC_AdjointLam[8, 7]);
rMPC_AdjointLam[7, 2] := (2.0 * rMPC_WeightQ[2] * (rMPC_PredX[7, 2] - rState_xSp[2])) +
                            (rMatA[0, 2] * rMPC_AdjointLam[8, 0]) + (rMatA[1, 2] * rMPC_AdjointLam[8, 1]) + (rMatA[2, 2] * rMPC_AdjointLam[8, 2]) + (rMatA[3, 2] * rMPC_AdjointLam[8, 3]) +
                            (rMatA[4, 2] * rMPC_AdjointLam[8, 4]) + (rMatA[5, 2] * rMPC_AdjointLam[8, 5]) + (rMatA[6, 2] * rMPC_AdjointLam[8, 6]) + (rMatA[7, 2] * rMPC_AdjointLam[8, 7]);
rMPC_AdjointLam[7, 3] := (2.0 * rMPC_WeightQ[3] * (rMPC_PredX[7, 3] - rState_xSp[3])) +
                            (rMatA[0, 3] * rMPC_AdjointLam[8, 0]) + (rMatA[1, 3] * rMPC_AdjointLam[8, 1]) + (rMatA[2, 3] * rMPC_AdjointLam[8, 2]) + (rMatA[3, 3] * rMPC_AdjointLam[8, 3]) +
                            (rMatA[4, 3] * rMPC_AdjointLam[8, 4]) + (rMatA[5, 3] * rMPC_AdjointLam[8, 5]) + (rMatA[6, 3] * rMPC_AdjointLam[8, 6]) + (rMatA[7, 3] * rMPC_AdjointLam[8, 7]);
rMPC_AdjointLam[7, 4] := (2.0 * rMPC_WeightQ[4] * (rMPC_PredX[7, 4] - rState_xSp[4])) +
                            (rMatA[0, 4] * rMPC_AdjointLam[8, 0]) + (rMatA[1, 4] * rMPC_AdjointLam[8, 1]) + (rMatA[2, 4] * rMPC_AdjointLam[8, 2]) + (rMatA[3, 4] * rMPC_AdjointLam[8, 3]) +
                            (rMatA[4, 4] * rMPC_AdjointLam[8, 4]) + (rMatA[5, 4] * rMPC_AdjointLam[8, 5]) + (rMatA[6, 4] * rMPC_AdjointLam[8, 6]) + (rMatA[7, 4] * rMPC_AdjointLam[8, 7]);
rMPC_AdjointLam[7, 5] := (2.0 * rMPC_WeightQ[5] * (rMPC_PredX[7, 5] - rState_xSp[5])) +
                            (rMatA[0, 5] * rMPC_AdjointLam[8, 0]) + (rMatA[1, 5] * rMPC_AdjointLam[8, 1]) + (rMatA[2, 5] * rMPC_AdjointLam[8, 2]) + (rMatA[3, 5] * rMPC_AdjointLam[8, 3]) +
                            (rMatA[4, 5] * rMPC_AdjointLam[8, 4]) + (rMatA[5, 5] * rMPC_AdjointLam[8, 5]) + (rMatA[6, 5] * rMPC_AdjointLam[8, 6]) + (rMatA[7, 5] * rMPC_AdjointLam[8, 7]);
rMPC_AdjointLam[7, 6] := (2.0 * rMPC_WeightQ[6] * (rMPC_PredX[7, 6] - rState_xSp[6])) +
                            (rMatA[0, 6] * rMPC_AdjointLam[8, 0]) + (rMatA[1, 6] * rMPC_AdjointLam[8, 1]) + (rMatA[2, 6] * rMPC_AdjointLam[8, 2]) + (rMatA[3, 6] * rMPC_AdjointLam[8, 3]) +
                            (rMatA[4, 6] * rMPC_AdjointLam[8, 4]) + (rMatA[5, 6] * rMPC_AdjointLam[8, 5]) + (rMatA[6, 6] * rMPC_AdjointLam[8, 6]) + (rMatA[7, 6] * rMPC_AdjointLam[8, 7]);
rMPC_AdjointLam[7, 7] := (2.0 * rMPC_WeightQ[7] * (rMPC_PredX[7, 7] - rState_xSp[7])) +
                            (rMatA[0, 7] * rMPC_AdjointLam[8, 0]) + (rMatA[1, 7] * rMPC_AdjointLam[8, 1]) + (rMatA[2, 7] * rMPC_AdjointLam[8, 2]) + (rMatA[3, 7] * rMPC_AdjointLam[8, 3]) +
                            (rMatA[4, 7] * rMPC_AdjointLam[8, 4]) + (rMatA[5, 7] * rMPC_AdjointLam[8, 5]) + (rMatA[6, 7] * rMPC_AdjointLam[8, 6]) + (rMatA[7, 7] * rMPC_AdjointLam[8, 7]);

(* Backward Adjoint Step k = 6 *)
rMPC_AdjointLam[6, 0] := (2.0 * rMPC_WeightQ[0] * (rMPC_PredX[6, 0] - rState_xSp[0])) +
                            (rMatA[0, 0] * rMPC_AdjointLam[7, 0]) + (rMatA[1, 0] * rMPC_AdjointLam[7, 1]) + (rMatA[2, 0] * rMPC_AdjointLam[7, 2]) + (rMatA[3, 0] * rMPC_AdjointLam[7, 3]) +
                            (rMatA[4, 0] * rMPC_AdjointLam[7, 4]) + (rMatA[5, 0] * rMPC_AdjointLam[7, 5]) + (rMatA[6, 0] * rMPC_AdjointLam[7, 6]) + (rMatA[7, 0] * rMPC_AdjointLam[7, 7]);
rMPC_AdjointLam[6, 1] := (2.0 * rMPC_WeightQ[1] * (rMPC_PredX[6, 1] - rState_xSp[1])) +
                            (rMatA[0, 1] * rMPC_AdjointLam[7, 0]) + (rMatA[1, 1] * rMPC_AdjointLam[7, 1]) + (rMatA[2, 1] * rMPC_AdjointLam[7, 2]) + (rMatA[3, 1] * rMPC_AdjointLam[7, 3]) +
                            (rMatA[4, 1] * rMPC_AdjointLam[7, 4]) + (rMatA[5, 1] * rMPC_AdjointLam[7, 5]) + (rMatA[6, 1] * rMPC_AdjointLam[7, 6]) + (rMatA[7, 1] * rMPC_AdjointLam[7, 7]);
rMPC_AdjointLam[6, 2] := (2.0 * rMPC_WeightQ[2] * (rMPC_PredX[6, 2] - rState_xSp[2])) +
                            (rMatA[0, 2] * rMPC_AdjointLam[7, 0]) + (rMatA[1, 2] * rMPC_AdjointLam[7, 1]) + (rMatA[2, 2] * rMPC_AdjointLam[7, 2]) + (rMatA[3, 2] * rMPC_AdjointLam[7, 3]) +
                            (rMatA[4, 2] * rMPC_AdjointLam[7, 4]) + (rMatA[5, 2] * rMPC_AdjointLam[7, 5]) + (rMatA[6, 2] * rMPC_AdjointLam[7, 6]) + (rMatA[7, 2] * rMPC_AdjointLam[7, 7]);
rMPC_AdjointLam[6, 3] := (2.0 * rMPC_WeightQ[3] * (rMPC_PredX[6, 3] - rState_xSp[3])) +
                            (rMatA[0, 3] * rMPC_AdjointLam[7, 0]) + (rMatA[1, 3] * rMPC_AdjointLam[7, 1]) + (rMatA[2, 3] * rMPC_AdjointLam[7, 2]) + (rMatA[3, 3] * rMPC_AdjointLam[7, 3]) +
                            (rMatA[4, 3] * rMPC_AdjointLam[7, 4]) + (rMatA[5, 3] * rMPC_AdjointLam[7, 5]) + (rMatA[6, 3] * rMPC_AdjointLam[7, 6]) + (rMatA[7, 3] * rMPC_AdjointLam[7, 7]);
rMPC_AdjointLam[6, 4] := (2.0 * rMPC_WeightQ[4] * (rMPC_PredX[6, 4] - rState_xSp[4])) +
                            (rMatA[0, 4] * rMPC_AdjointLam[7, 0]) + (rMatA[1, 4] * rMPC_AdjointLam[7, 1]) + (rMatA[2, 4] * rMPC_AdjointLam[7, 2]) + (rMatA[3, 4] * rMPC_AdjointLam[7, 3]) +
                            (rMatA[4, 4] * rMPC_AdjointLam[7, 4]) + (rMatA[5, 4] * rMPC_AdjointLam[7, 5]) + (rMatA[6, 4] * rMPC_AdjointLam[7, 6]) + (rMatA[7, 4] * rMPC_AdjointLam[7, 7]);
rMPC_AdjointLam[6, 5] := (2.0 * rMPC_WeightQ[5] * (rMPC_PredX[6, 5] - rState_xSp[5])) +
                            (rMatA[0, 5] * rMPC_AdjointLam[7, 0]) + (rMatA[1, 5] * rMPC_AdjointLam[7, 1]) + (rMatA[2, 5] * rMPC_AdjointLam[7, 2]) + (rMatA[3, 5] * rMPC_AdjointLam[7, 3]) +
                            (rMatA[4, 5] * rMPC_AdjointLam[7, 4]) + (rMatA[5, 5] * rMPC_AdjointLam[7, 5]) + (rMatA[6, 5] * rMPC_AdjointLam[7, 6]) + (rMatA[7, 5] * rMPC_AdjointLam[7, 7]);
rMPC_AdjointLam[6, 6] := (2.0 * rMPC_WeightQ[6] * (rMPC_PredX[6, 6] - rState_xSp[6])) +
                            (rMatA[0, 6] * rMPC_AdjointLam[7, 0]) + (rMatA[1, 6] * rMPC_AdjointLam[7, 1]) + (rMatA[2, 6] * rMPC_AdjointLam[7, 2]) + (rMatA[3, 6] * rMPC_AdjointLam[7, 3]) +
                            (rMatA[4, 6] * rMPC_AdjointLam[7, 4]) + (rMatA[5, 6] * rMPC_AdjointLam[7, 5]) + (rMatA[6, 6] * rMPC_AdjointLam[7, 6]) + (rMatA[7, 6] * rMPC_AdjointLam[7, 7]);
rMPC_AdjointLam[6, 7] := (2.0 * rMPC_WeightQ[7] * (rMPC_PredX[6, 7] - rState_xSp[7])) +
                            (rMatA[0, 7] * rMPC_AdjointLam[7, 0]) + (rMatA[1, 7] * rMPC_AdjointLam[7, 1]) + (rMatA[2, 7] * rMPC_AdjointLam[7, 2]) + (rMatA[3, 7] * rMPC_AdjointLam[7, 3]) +
                            (rMatA[4, 7] * rMPC_AdjointLam[7, 4]) + (rMatA[5, 7] * rMPC_AdjointLam[7, 5]) + (rMatA[6, 7] * rMPC_AdjointLam[7, 6]) + (rMatA[7, 7] * rMPC_AdjointLam[7, 7]);

(* Backward Adjoint Step k = 5 *)
rMPC_AdjointLam[5, 0] := (2.0 * rMPC_WeightQ[0] * (rMPC_PredX[5, 0] - rState_xSp[0])) +
                            (rMatA[0, 0] * rMPC_AdjointLam[6, 0]) + (rMatA[1, 0] * rMPC_AdjointLam[6, 1]) + (rMatA[2, 0] * rMPC_AdjointLam[6, 2]) + (rMatA[3, 0] * rMPC_AdjointLam[6, 3]) +
                            (rMatA[4, 0] * rMPC_AdjointLam[6, 4]) + (rMatA[5, 0] * rMPC_AdjointLam[6, 5]) + (rMatA[6, 0] * rMPC_AdjointLam[6, 6]) + (rMatA[7, 0] * rMPC_AdjointLam[6, 7]);
rMPC_AdjointLam[5, 1] := (2.0 * rMPC_WeightQ[1] * (rMPC_PredX[5, 1] - rState_xSp[1])) +
                            (rMatA[0, 1] * rMPC_AdjointLam[6, 0]) + (rMatA[1, 1] * rMPC_AdjointLam[6, 1]) + (rMatA[2, 1] * rMPC_AdjointLam[6, 2]) + (rMatA[3, 1] * rMPC_AdjointLam[6, 3]) +
                            (rMatA[4, 1] * rMPC_AdjointLam[6, 4]) + (rMatA[5, 1] * rMPC_AdjointLam[6, 5]) + (rMatA[6, 1] * rMPC_AdjointLam[6, 6]) + (rMatA[7, 1] * rMPC_AdjointLam[6, 7]);
rMPC_AdjointLam[5, 2] := (2.0 * rMPC_WeightQ[2] * (rMPC_PredX[5, 2] - rState_xSp[2])) +
                            (rMatA[0, 2] * rMPC_AdjointLam[6, 0]) + (rMatA[1, 2] * rMPC_AdjointLam[6, 1]) + (rMatA[2, 2] * rMPC_AdjointLam[6, 2]) + (rMatA[3, 2] * rMPC_AdjointLam[6, 3]) +
                            (rMatA[4, 2] * rMPC_AdjointLam[6, 4]) + (rMatA[5, 2] * rMPC_AdjointLam[6, 5]) + (rMatA[6, 2] * rMPC_AdjointLam[6, 6]) + (rMatA[7, 2] * rMPC_AdjointLam[6, 7]);
rMPC_AdjointLam[5, 3] := (2.0 * rMPC_WeightQ[3] * (rMPC_PredX[5, 3] - rState_xSp[3])) +
                            (rMatA[0, 3] * rMPC_AdjointLam[6, 0]) + (rMatA[1, 3] * rMPC_AdjointLam[6, 1]) + (rMatA[2, 3] * rMPC_AdjointLam[6, 2]) + (rMatA[3, 3] * rMPC_AdjointLam[6, 3]) +
                            (rMatA[4, 3] * rMPC_AdjointLam[6, 4]) + (rMatA[5, 3] * rMPC_AdjointLam[6, 5]) + (rMatA[6, 3] * rMPC_AdjointLam[6, 6]) + (rMatA[7, 3] * rMPC_AdjointLam[6, 7]);
rMPC_AdjointLam[5, 4] := (2.0 * rMPC_WeightQ[4] * (rMPC_PredX[5, 4] - rState_xSp[4])) +
                            (rMatA[0, 4] * rMPC_AdjointLam[6, 0]) + (rMatA[1, 4] * rMPC_AdjointLam[6, 1]) + (rMatA[2, 4] * rMPC_AdjointLam[6, 2]) + (rMatA[3, 4] * rMPC_AdjointLam[6, 3]) +
                            (rMatA[4, 4] * rMPC_AdjointLam[6, 4]) + (rMatA[5, 4] * rMPC_AdjointLam[6, 5]) + (rMatA[6, 4] * rMPC_AdjointLam[6, 6]) + (rMatA[7, 4] * rMPC_AdjointLam[6, 7]);
rMPC_AdjointLam[5, 5] := (2.0 * rMPC_WeightQ[5] * (rMPC_PredX[5, 5] - rState_xSp[5])) +
                            (rMatA[0, 5] * rMPC_AdjointLam[6, 0]) + (rMatA[1, 5] * rMPC_AdjointLam[6, 1]) + (rMatA[2, 5] * rMPC_AdjointLam[6, 2]) + (rMatA[3, 5] * rMPC_AdjointLam[6, 3]) +
                            (rMatA[4, 5] * rMPC_AdjointLam[6, 4]) + (rMatA[5, 5] * rMPC_AdjointLam[6, 5]) + (rMatA[6, 5] * rMPC_AdjointLam[6, 6]) + (rMatA[7, 5] * rMPC_AdjointLam[6, 7]);
rMPC_AdjointLam[5, 6] := (2.0 * rMPC_WeightQ[6] * (rMPC_PredX[5, 6] - rState_xSp[6])) +
                            (rMatA[0, 6] * rMPC_AdjointLam[6, 0]) + (rMatA[1, 6] * rMPC_AdjointLam[6, 1]) + (rMatA[2, 6] * rMPC_AdjointLam[6, 2]) + (rMatA[3, 6] * rMPC_AdjointLam[6, 3]) +
                            (rMatA[4, 6] * rMPC_AdjointLam[6, 4]) + (rMatA[5, 6] * rMPC_AdjointLam[6, 5]) + (rMatA[6, 6] * rMPC_AdjointLam[6, 6]) + (rMatA[7, 6] * rMPC_AdjointLam[6, 7]);
rMPC_AdjointLam[5, 7] := (2.0 * rMPC_WeightQ[7] * (rMPC_PredX[5, 7] - rState_xSp[7])) +
                            (rMatA[0, 7] * rMPC_AdjointLam[6, 0]) + (rMatA[1, 7] * rMPC_AdjointLam[6, 1]) + (rMatA[2, 7] * rMPC_AdjointLam[6, 2]) + (rMatA[3, 7] * rMPC_AdjointLam[6, 3]) +
                            (rMatA[4, 7] * rMPC_AdjointLam[6, 4]) + (rMatA[5, 7] * rMPC_AdjointLam[6, 5]) + (rMatA[6, 7] * rMPC_AdjointLam[6, 6]) + (rMatA[7, 7] * rMPC_AdjointLam[6, 7]);

(* Backward Adjoint Step k = 4 *)
rMPC_AdjointLam[4, 0] := (2.0 * rMPC_WeightQ[0] * (rMPC_PredX[4, 0] - rState_xSp[0])) +
                            (rMatA[0, 0] * rMPC_AdjointLam[5, 0]) + (rMatA[1, 0] * rMPC_AdjointLam[5, 1]) + (rMatA[2, 0] * rMPC_AdjointLam[5, 2]) + (rMatA[3, 0] * rMPC_AdjointLam[5, 3]) +
                            (rMatA[4, 0] * rMPC_AdjointLam[5, 4]) + (rMatA[5, 0] * rMPC_AdjointLam[5, 5]) + (rMatA[6, 0] * rMPC_AdjointLam[5, 6]) + (rMatA[7, 0] * rMPC_AdjointLam[5, 7]);
rMPC_AdjointLam[4, 1] := (2.0 * rMPC_WeightQ[1] * (rMPC_PredX[4, 1] - rState_xSp[1])) +
                            (rMatA[0, 1] * rMPC_AdjointLam[5, 0]) + (rMatA[1, 1] * rMPC_AdjointLam[5, 1]) + (rMatA[2, 1] * rMPC_AdjointLam[5, 2]) + (rMatA[3, 1] * rMPC_AdjointLam[5, 3]) +
                            (rMatA[4, 1] * rMPC_AdjointLam[5, 4]) + (rMatA[5, 1] * rMPC_AdjointLam[5, 5]) + (rMatA[6, 1] * rMPC_AdjointLam[5, 6]) + (rMatA[7, 1] * rMPC_AdjointLam[5, 7]);
rMPC_AdjointLam[4, 2] := (2.0 * rMPC_WeightQ[2] * (rMPC_PredX[4, 2] - rState_xSp[2])) +
                            (rMatA[0, 2] * rMPC_AdjointLam[5, 0]) + (rMatA[1, 2] * rMPC_AdjointLam[5, 1]) + (rMatA[2, 2] * rMPC_AdjointLam[5, 2]) + (rMatA[3, 2] * rMPC_AdjointLam[5, 3]) +
                            (rMatA[4, 2] * rMPC_AdjointLam[5, 4]) + (rMatA[5, 2] * rMPC_AdjointLam[5, 5]) + (rMatA[6, 2] * rMPC_AdjointLam[5, 6]) + (rMatA[7, 2] * rMPC_AdjointLam[5, 7]);
rMPC_AdjointLam[4, 3] := (2.0 * rMPC_WeightQ[3] * (rMPC_PredX[4, 3] - rState_xSp[3])) +
                            (rMatA[0, 3] * rMPC_AdjointLam[5, 0]) + (rMatA[1, 3] * rMPC_AdjointLam[5, 1]) + (rMatA[2, 3] * rMPC_AdjointLam[5, 2]) + (rMatA[3, 3] * rMPC_AdjointLam[5, 3]) +
                            (rMatA[4, 3] * rMPC_AdjointLam[5, 4]) + (rMatA[5, 3] * rMPC_AdjointLam[5, 5]) + (rMatA[6, 3] * rMPC_AdjointLam[5, 6]) + (rMatA[7, 3] * rMPC_AdjointLam[5, 7]);
rMPC_AdjointLam[4, 4] := (2.0 * rMPC_WeightQ[4] * (rMPC_PredX[4, 4] - rState_xSp[4])) +
                            (rMatA[0, 4] * rMPC_AdjointLam[5, 0]) + (rMatA[1, 4] * rMPC_AdjointLam[5, 1]) + (rMatA[2, 4] * rMPC_AdjointLam[5, 2]) + (rMatA[3, 4] * rMPC_AdjointLam[5, 3]) +
                            (rMatA[4, 4] * rMPC_AdjointLam[5, 4]) + (rMatA[5, 4] * rMPC_AdjointLam[5, 5]) + (rMatA[6, 4] * rMPC_AdjointLam[5, 6]) + (rMatA[7, 4] * rMPC_AdjointLam[5, 7]);
rMPC_AdjointLam[4, 5] := (2.0 * rMPC_WeightQ[5] * (rMPC_PredX[4, 5] - rState_xSp[5])) +
                            (rMatA[0, 5] * rMPC_AdjointLam[5, 0]) + (rMatA[1, 5] * rMPC_AdjointLam[5, 1]) + (rMatA[2, 5] * rMPC_AdjointLam[5, 2]) + (rMatA[3, 5] * rMPC_AdjointLam[5, 3]) +
                            (rMatA[4, 5] * rMPC_AdjointLam[5, 4]) + (rMatA[5, 5] * rMPC_AdjointLam[5, 5]) + (rMatA[6, 5] * rMPC_AdjointLam[5, 6]) + (rMatA[7, 5] * rMPC_AdjointLam[5, 7]);
rMPC_AdjointLam[4, 6] := (2.0 * rMPC_WeightQ[6] * (rMPC_PredX[4, 6] - rState_xSp[6])) +
                            (rMatA[0, 6] * rMPC_AdjointLam[5, 0]) + (rMatA[1, 6] * rMPC_AdjointLam[5, 1]) + (rMatA[2, 6] * rMPC_AdjointLam[5, 2]) + (rMatA[3, 6] * rMPC_AdjointLam[5, 3]) +
                            (rMatA[4, 6] * rMPC_AdjointLam[5, 4]) + (rMatA[5, 6] * rMPC_AdjointLam[5, 5]) + (rMatA[6, 6] * rMPC_AdjointLam[5, 6]) + (rMatA[7, 6] * rMPC_AdjointLam[5, 7]);
rMPC_AdjointLam[4, 7] := (2.0 * rMPC_WeightQ[7] * (rMPC_PredX[4, 7] - rState_xSp[7])) +
                            (rMatA[0, 7] * rMPC_AdjointLam[5, 0]) + (rMatA[1, 7] * rMPC_AdjointLam[5, 1]) + (rMatA[2, 7] * rMPC_AdjointLam[5, 2]) + (rMatA[3, 7] * rMPC_AdjointLam[5, 3]) +
                            (rMatA[4, 7] * rMPC_AdjointLam[5, 4]) + (rMatA[5, 7] * rMPC_AdjointLam[5, 5]) + (rMatA[6, 7] * rMPC_AdjointLam[5, 6]) + (rMatA[7, 7] * rMPC_AdjointLam[5, 7]);

(* Backward Adjoint Step k = 3 *)
rMPC_AdjointLam[3, 0] := (2.0 * rMPC_WeightQ[0] * (rMPC_PredX[3, 0] - rState_xSp[0])) +
                            (rMatA[0, 0] * rMPC_AdjointLam[4, 0]) + (rMatA[1, 0] * rMPC_AdjointLam[4, 1]) + (rMatA[2, 0] * rMPC_AdjointLam[4, 2]) + (rMatA[3, 0] * rMPC_AdjointLam[4, 3]) +
                            (rMatA[4, 0] * rMPC_AdjointLam[4, 4]) + (rMatA[5, 0] * rMPC_AdjointLam[4, 5]) + (rMatA[6, 0] * rMPC_AdjointLam[4, 6]) + (rMatA[7, 0] * rMPC_AdjointLam[4, 7]);
rMPC_AdjointLam[3, 1] := (2.0 * rMPC_WeightQ[1] * (rMPC_PredX[3, 1] - rState_xSp[1])) +
                            (rMatA[0, 1] * rMPC_AdjointLam[4, 0]) + (rMatA[1, 1] * rMPC_AdjointLam[4, 1]) + (rMatA[2, 1] * rMPC_AdjointLam[4, 2]) + (rMatA[3, 1] * rMPC_AdjointLam[4, 3]) +
                            (rMatA[4, 1] * rMPC_AdjointLam[4, 4]) + (rMatA[5, 1] * rMPC_AdjointLam[4, 5]) + (rMatA[6, 1] * rMPC_AdjointLam[4, 6]) + (rMatA[7, 1] * rMPC_AdjointLam[4, 7]);
rMPC_AdjointLam[3, 2] := (2.0 * rMPC_WeightQ[2] * (rMPC_PredX[3, 2] - rState_xSp[2])) +
                            (rMatA[0, 2] * rMPC_AdjointLam[4, 0]) + (rMatA[1, 2] * rMPC_AdjointLam[4, 1]) + (rMatA[2, 2] * rMPC_AdjointLam[4, 2]) + (rMatA[3, 2] * rMPC_AdjointLam[4, 3]) +
                            (rMatA[4, 2] * rMPC_AdjointLam[4, 4]) + (rMatA[5, 2] * rMPC_AdjointLam[4, 5]) + (rMatA[6, 2] * rMPC_AdjointLam[4, 6]) + (rMatA[7, 2] * rMPC_AdjointLam[4, 7]);
rMPC_AdjointLam[3, 3] := (2.0 * rMPC_WeightQ[3] * (rMPC_PredX[3, 3] - rState_xSp[3])) +
                            (rMatA[0, 3] * rMPC_AdjointLam[4, 0]) + (rMatA[1, 3] * rMPC_AdjointLam[4, 1]) + (rMatA[2, 3] * rMPC_AdjointLam[4, 2]) + (rMatA[3, 3] * rMPC_AdjointLam[4, 3]) +
                            (rMatA[4, 3] * rMPC_AdjointLam[4, 4]) + (rMatA[5, 3] * rMPC_AdjointLam[4, 5]) + (rMatA[6, 3] * rMPC_AdjointLam[4, 6]) + (rMatA[7, 3] * rMPC_AdjointLam[4, 7]);
rMPC_AdjointLam[3, 4] := (2.0 * rMPC_WeightQ[4] * (rMPC_PredX[3, 4] - rState_xSp[4])) +
                            (rMatA[0, 4] * rMPC_AdjointLam[4, 0]) + (rMatA[1, 4] * rMPC_AdjointLam[4, 1]) + (rMatA[2, 4] * rMPC_AdjointLam[4, 2]) + (rMatA[3, 4] * rMPC_AdjointLam[4, 3]) +
                            (rMatA[4, 4] * rMPC_AdjointLam[4, 4]) + (rMatA[5, 4] * rMPC_AdjointLam[4, 5]) + (rMatA[6, 4] * rMPC_AdjointLam[4, 6]) + (rMatA[7, 4] * rMPC_AdjointLam[4, 7]);
rMPC_AdjointLam[3, 5] := (2.0 * rMPC_WeightQ[5] * (rMPC_PredX[3, 5] - rState_xSp[5])) +
                            (rMatA[0, 5] * rMPC_AdjointLam[4, 0]) + (rMatA[1, 5] * rMPC_AdjointLam[4, 1]) + (rMatA[2, 5] * rMPC_AdjointLam[4, 2]) + (rMatA[3, 5] * rMPC_AdjointLam[4, 3]) +
                            (rMatA[4, 5] * rMPC_AdjointLam[4, 4]) + (rMatA[5, 5] * rMPC_AdjointLam[4, 5]) + (rMatA[6, 5] * rMPC_AdjointLam[4, 6]) + (rMatA[7, 5] * rMPC_AdjointLam[4, 7]);
rMPC_AdjointLam[3, 6] := (2.0 * rMPC_WeightQ[6] * (rMPC_PredX[3, 6] - rState_xSp[6])) +
                            (rMatA[0, 6] * rMPC_AdjointLam[4, 0]) + (rMatA[1, 6] * rMPC_AdjointLam[4, 1]) + (rMatA[2, 6] * rMPC_AdjointLam[4, 2]) + (rMatA[3, 6] * rMPC_AdjointLam[4, 3]) +
                            (rMatA[4, 6] * rMPC_AdjointLam[4, 4]) + (rMatA[5, 6] * rMPC_AdjointLam[4, 5]) + (rMatA[6, 6] * rMPC_AdjointLam[4, 6]) + (rMatA[7, 6] * rMPC_AdjointLam[4, 7]);
rMPC_AdjointLam[3, 7] := (2.0 * rMPC_WeightQ[7] * (rMPC_PredX[3, 7] - rState_xSp[7])) +
                            (rMatA[0, 7] * rMPC_AdjointLam[4, 0]) + (rMatA[1, 7] * rMPC_AdjointLam[4, 1]) + (rMatA[2, 7] * rMPC_AdjointLam[4, 2]) + (rMatA[3, 7] * rMPC_AdjointLam[4, 3]) +
                            (rMatA[4, 7] * rMPC_AdjointLam[4, 4]) + (rMatA[5, 7] * rMPC_AdjointLam[4, 5]) + (rMatA[6, 7] * rMPC_AdjointLam[4, 6]) + (rMatA[7, 7] * rMPC_AdjointLam[4, 7]);

(* Backward Adjoint Step k = 2 *)
rMPC_AdjointLam[2, 0] := (2.0 * rMPC_WeightQ[0] * (rMPC_PredX[2, 0] - rState_xSp[0])) +
                            (rMatA[0, 0] * rMPC_AdjointLam[3, 0]) + (rMatA[1, 0] * rMPC_AdjointLam[3, 1]) + (rMatA[2, 0] * rMPC_AdjointLam[3, 2]) + (rMatA[3, 0] * rMPC_AdjointLam[3, 3]) +
                            (rMatA[4, 0] * rMPC_AdjointLam[3, 4]) + (rMatA[5, 0] * rMPC_AdjointLam[3, 5]) + (rMatA[6, 0] * rMPC_AdjointLam[3, 6]) + (rMatA[7, 0] * rMPC_AdjointLam[3, 7]);
rMPC_AdjointLam[2, 1] := (2.0 * rMPC_WeightQ[1] * (rMPC_PredX[2, 1] - rState_xSp[1])) +
                            (rMatA[0, 1] * rMPC_AdjointLam[3, 0]) + (rMatA[1, 1] * rMPC_AdjointLam[3, 1]) + (rMatA[2, 1] * rMPC_AdjointLam[3, 2]) + (rMatA[3, 1] * rMPC_AdjointLam[3, 3]) +
                            (rMatA[4, 1] * rMPC_AdjointLam[3, 4]) + (rMatA[5, 1] * rMPC_AdjointLam[3, 5]) + (rMatA[6, 1] * rMPC_AdjointLam[3, 6]) + (rMatA[7, 1] * rMPC_AdjointLam[3, 7]);
rMPC_AdjointLam[2, 2] := (2.0 * rMPC_WeightQ[2] * (rMPC_PredX[2, 2] - rState_xSp[2])) +
                            (rMatA[0, 2] * rMPC_AdjointLam[3, 0]) + (rMatA[1, 2] * rMPC_AdjointLam[3, 1]) + (rMatA[2, 2] * rMPC_AdjointLam[3, 2]) + (rMatA[3, 2] * rMPC_AdjointLam[3, 3]) +
                            (rMatA[4, 2] * rMPC_AdjointLam[3, 4]) + (rMatA[5, 2] * rMPC_AdjointLam[3, 5]) + (rMatA[6, 2] * rMPC_AdjointLam[3, 6]) + (rMatA[7, 2] * rMPC_AdjointLam[3, 7]);
rMPC_AdjointLam[2, 3] := (2.0 * rMPC_WeightQ[3] * (rMPC_PredX[2, 3] - rState_xSp[3])) +
                            (rMatA[0, 3] * rMPC_AdjointLam[3, 0]) + (rMatA[1, 3] * rMPC_AdjointLam[3, 1]) + (rMatA[2, 3] * rMPC_AdjointLam[3, 2]) + (rMatA[3, 3] * rMPC_AdjointLam[3, 3]) +
                            (rMatA[4, 3] * rMPC_AdjointLam[3, 4]) + (rMatA[5, 3] * rMPC_AdjointLam[3, 5]) + (rMatA[6, 3] * rMPC_AdjointLam[3, 6]) + (rMatA[7, 3] * rMPC_AdjointLam[3, 7]);
rMPC_AdjointLam[2, 4] := (2.0 * rMPC_WeightQ[4] * (rMPC_PredX[2, 4] - rState_xSp[4])) +
                            (rMatA[0, 4] * rMPC_AdjointLam[3, 0]) + (rMatA[1, 4] * rMPC_AdjointLam[3, 1]) + (rMatA[2, 4] * rMPC_AdjointLam[3, 2]) + (rMatA[3, 4] * rMPC_AdjointLam[3, 3]) +
                            (rMatA[4, 4] * rMPC_AdjointLam[3, 4]) + (rMatA[5, 4] * rMPC_AdjointLam[3, 5]) + (rMatA[6, 4] * rMPC_AdjointLam[3, 6]) + (rMatA[7, 4] * rMPC_AdjointLam[3, 7]);
rMPC_AdjointLam[2, 5] := (2.0 * rMPC_WeightQ[5] * (rMPC_PredX[2, 5] - rState_xSp[5])) +
                            (rMatA[0, 5] * rMPC_AdjointLam[3, 0]) + (rMatA[1, 5] * rMPC_AdjointLam[3, 1]) + (rMatA[2, 5] * rMPC_AdjointLam[3, 2]) + (rMatA[3, 5] * rMPC_AdjointLam[3, 3]) +
                            (rMatA[4, 5] * rMPC_AdjointLam[3, 4]) + (rMatA[5, 5] * rMPC_AdjointLam[3, 5]) + (rMatA[6, 5] * rMPC_AdjointLam[3, 6]) + (rMatA[7, 5] * rMPC_AdjointLam[3, 7]);
rMPC_AdjointLam[2, 6] := (2.0 * rMPC_WeightQ[6] * (rMPC_PredX[2, 6] - rState_xSp[6])) +
                            (rMatA[0, 6] * rMPC_AdjointLam[3, 0]) + (rMatA[1, 6] * rMPC_AdjointLam[3, 1]) + (rMatA[2, 6] * rMPC_AdjointLam[3, 2]) + (rMatA[3, 6] * rMPC_AdjointLam[3, 3]) +
                            (rMatA[4, 6] * rMPC_AdjointLam[3, 4]) + (rMatA[5, 6] * rMPC_AdjointLam[3, 5]) + (rMatA[6, 6] * rMPC_AdjointLam[3, 6]) + (rMatA[7, 6] * rMPC_AdjointLam[3, 7]);
rMPC_AdjointLam[2, 7] := (2.0 * rMPC_WeightQ[7] * (rMPC_PredX[2, 7] - rState_xSp[7])) +
                            (rMatA[0, 7] * rMPC_AdjointLam[3, 0]) + (rMatA[1, 7] * rMPC_AdjointLam[3, 1]) + (rMatA[2, 7] * rMPC_AdjointLam[3, 2]) + (rMatA[3, 7] * rMPC_AdjointLam[3, 3]) +
                            (rMatA[4, 7] * rMPC_AdjointLam[3, 4]) + (rMatA[5, 7] * rMPC_AdjointLam[3, 5]) + (rMatA[6, 7] * rMPC_AdjointLam[3, 6]) + (rMatA[7, 7] * rMPC_AdjointLam[3, 7]);

(* Backward Adjoint Step k = 1 *)
rMPC_AdjointLam[1, 0] := (2.0 * rMPC_WeightQ[0] * (rMPC_PredX[1, 0] - rState_xSp[0])) +
                            (rMatA[0, 0] * rMPC_AdjointLam[2, 0]) + (rMatA[1, 0] * rMPC_AdjointLam[2, 1]) + (rMatA[2, 0] * rMPC_AdjointLam[2, 2]) + (rMatA[3, 0] * rMPC_AdjointLam[2, 3]) +
                            (rMatA[4, 0] * rMPC_AdjointLam[2, 4]) + (rMatA[5, 0] * rMPC_AdjointLam[2, 5]) + (rMatA[6, 0] * rMPC_AdjointLam[2, 6]) + (rMatA[7, 0] * rMPC_AdjointLam[2, 7]);
rMPC_AdjointLam[1, 1] := (2.0 * rMPC_WeightQ[1] * (rMPC_PredX[1, 1] - rState_xSp[1])) +
                            (rMatA[0, 1] * rMPC_AdjointLam[2, 0]) + (rMatA[1, 1] * rMPC_AdjointLam[2, 1]) + (rMatA[2, 1] * rMPC_AdjointLam[2, 2]) + (rMatA[3, 1] * rMPC_AdjointLam[2, 3]) +
                            (rMatA[4, 1] * rMPC_AdjointLam[2, 4]) + (rMatA[5, 1] * rMPC_AdjointLam[2, 5]) + (rMatA[6, 1] * rMPC_AdjointLam[2, 6]) + (rMatA[7, 1] * rMPC_AdjointLam[2, 7]);
rMPC_AdjointLam[1, 2] := (2.0 * rMPC_WeightQ[2] * (rMPC_PredX[1, 2] - rState_xSp[2])) +
                            (rMatA[0, 2] * rMPC_AdjointLam[2, 0]) + (rMatA[1, 2] * rMPC_AdjointLam[2, 1]) + (rMatA[2, 2] * rMPC_AdjointLam[2, 2]) + (rMatA[3, 2] * rMPC_AdjointLam[2, 3]) +
                            (rMatA[4, 2] * rMPC_AdjointLam[2, 4]) + (rMatA[5, 2] * rMPC_AdjointLam[2, 5]) + (rMatA[6, 2] * rMPC_AdjointLam[2, 6]) + (rMatA[7, 2] * rMPC_AdjointLam[2, 7]);
rMPC_AdjointLam[1, 3] := (2.0 * rMPC_WeightQ[3] * (rMPC_PredX[1, 3] - rState_xSp[3])) +
                            (rMatA[0, 3] * rMPC_AdjointLam[2, 0]) + (rMatA[1, 3] * rMPC_AdjointLam[2, 1]) + (rMatA[2, 3] * rMPC_AdjointLam[2, 2]) + (rMatA[3, 3] * rMPC_AdjointLam[2, 3]) +
                            (rMatA[4, 3] * rMPC_AdjointLam[2, 4]) + (rMatA[5, 3] * rMPC_AdjointLam[2, 5]) + (rMatA[6, 3] * rMPC_AdjointLam[2, 6]) + (rMatA[7, 3] * rMPC_AdjointLam[2, 7]);
rMPC_AdjointLam[1, 4] := (2.0 * rMPC_WeightQ[4] * (rMPC_PredX[1, 4] - rState_xSp[4])) +
                            (rMatA[0, 4] * rMPC_AdjointLam[2, 0]) + (rMatA[1, 4] * rMPC_AdjointLam[2, 1]) + (rMatA[2, 4] * rMPC_AdjointLam[2, 2]) + (rMatA[3, 4] * rMPC_AdjointLam[2, 3]) +
                            (rMatA[4, 4] * rMPC_AdjointLam[2, 4]) + (rMatA[5, 4] * rMPC_AdjointLam[2, 5]) + (rMatA[6, 4] * rMPC_AdjointLam[2, 6]) + (rMatA[7, 4] * rMPC_AdjointLam[2, 7]);
rMPC_AdjointLam[1, 5] := (2.0 * rMPC_WeightQ[5] * (rMPC_PredX[1, 5] - rState_xSp[5])) +
                            (rMatA[0, 5] * rMPC_AdjointLam[2, 0]) + (rMatA[1, 5] * rMPC_AdjointLam[2, 1]) + (rMatA[2, 5] * rMPC_AdjointLam[2, 2]) + (rMatA[3, 5] * rMPC_AdjointLam[2, 3]) +
                            (rMatA[4, 5] * rMPC_AdjointLam[2, 4]) + (rMatA[5, 5] * rMPC_AdjointLam[2, 5]) + (rMatA[6, 5] * rMPC_AdjointLam[2, 6]) + (rMatA[7, 5] * rMPC_AdjointLam[2, 7]);
rMPC_AdjointLam[1, 6] := (2.0 * rMPC_WeightQ[6] * (rMPC_PredX[1, 6] - rState_xSp[6])) +
                            (rMatA[0, 6] * rMPC_AdjointLam[2, 0]) + (rMatA[1, 6] * rMPC_AdjointLam[2, 1]) + (rMatA[2, 6] * rMPC_AdjointLam[2, 2]) + (rMatA[3, 6] * rMPC_AdjointLam[2, 3]) +
                            (rMatA[4, 6] * rMPC_AdjointLam[2, 4]) + (rMatA[5, 6] * rMPC_AdjointLam[2, 5]) + (rMatA[6, 6] * rMPC_AdjointLam[2, 6]) + (rMatA[7, 6] * rMPC_AdjointLam[2, 7]);
rMPC_AdjointLam[1, 7] := (2.0 * rMPC_WeightQ[7] * (rMPC_PredX[1, 7] - rState_xSp[7])) +
                            (rMatA[0, 7] * rMPC_AdjointLam[2, 0]) + (rMatA[1, 7] * rMPC_AdjointLam[2, 1]) + (rMatA[2, 7] * rMPC_AdjointLam[2, 2]) + (rMatA[3, 7] * rMPC_AdjointLam[2, 3]) +
                            (rMatA[4, 7] * rMPC_AdjointLam[2, 4]) + (rMatA[5, 7] * rMPC_AdjointLam[2, 5]) + (rMatA[6, 7] * rMPC_AdjointLam[2, 6]) + (rMatA[7, 7] * rMPC_AdjointLam[2, 7]);

(* Backward Adjoint Step k = 0 *)
rMPC_AdjointLam[0, 0] := (2.0 * rMPC_WeightQ[0] * (rMPC_PredX[0, 0] - rState_xSp[0])) +
                            (rMatA[0, 0] * rMPC_AdjointLam[1, 0]) + (rMatA[1, 0] * rMPC_AdjointLam[1, 1]) + (rMatA[2, 0] * rMPC_AdjointLam[1, 2]) + (rMatA[3, 0] * rMPC_AdjointLam[1, 3]) +
                            (rMatA[4, 0] * rMPC_AdjointLam[1, 4]) + (rMatA[5, 0] * rMPC_AdjointLam[1, 5]) + (rMatA[6, 0] * rMPC_AdjointLam[1, 6]) + (rMatA[7, 0] * rMPC_AdjointLam[1, 7]);
rMPC_AdjointLam[0, 1] := (2.0 * rMPC_WeightQ[1] * (rMPC_PredX[0, 1] - rState_xSp[1])) +
                            (rMatA[0, 1] * rMPC_AdjointLam[1, 0]) + (rMatA[1, 1] * rMPC_AdjointLam[1, 1]) + (rMatA[2, 1] * rMPC_AdjointLam[1, 2]) + (rMatA[3, 1] * rMPC_AdjointLam[1, 3]) +
                            (rMatA[4, 1] * rMPC_AdjointLam[1, 4]) + (rMatA[5, 1] * rMPC_AdjointLam[1, 5]) + (rMatA[6, 1] * rMPC_AdjointLam[1, 6]) + (rMatA[7, 1] * rMPC_AdjointLam[1, 7]);
rMPC_AdjointLam[0, 2] := (2.0 * rMPC_WeightQ[2] * (rMPC_PredX[0, 2] - rState_xSp[2])) +
                            (rMatA[0, 2] * rMPC_AdjointLam[1, 0]) + (rMatA[1, 2] * rMPC_AdjointLam[1, 1]) + (rMatA[2, 2] * rMPC_AdjointLam[1, 2]) + (rMatA[3, 2] * rMPC_AdjointLam[1, 3]) +
                            (rMatA[4, 2] * rMPC_AdjointLam[1, 4]) + (rMatA[5, 2] * rMPC_AdjointLam[1, 5]) + (rMatA[6, 2] * rMPC_AdjointLam[1, 6]) + (rMatA[7, 2] * rMPC_AdjointLam[1, 7]);
rMPC_AdjointLam[0, 3] := (2.0 * rMPC_WeightQ[3] * (rMPC_PredX[0, 3] - rState_xSp[3])) +
                            (rMatA[0, 3] * rMPC_AdjointLam[1, 0]) + (rMatA[1, 3] * rMPC_AdjointLam[1, 1]) + (rMatA[2, 3] * rMPC_AdjointLam[1, 2]) + (rMatA[3, 3] * rMPC_AdjointLam[1, 3]) +
                            (rMatA[4, 3] * rMPC_AdjointLam[1, 4]) + (rMatA[5, 3] * rMPC_AdjointLam[1, 5]) + (rMatA[6, 3] * rMPC_AdjointLam[1, 6]) + (rMatA[7, 3] * rMPC_AdjointLam[1, 7]);
rMPC_AdjointLam[0, 4] := (2.0 * rMPC_WeightQ[4] * (rMPC_PredX[0, 4] - rState_xSp[4])) +
                            (rMatA[0, 4] * rMPC_AdjointLam[1, 0]) + (rMatA[1, 4] * rMPC_AdjointLam[1, 1]) + (rMatA[2, 4] * rMPC_AdjointLam[1, 2]) + (rMatA[3, 4] * rMPC_AdjointLam[1, 3]) +
                            (rMatA[4, 4] * rMPC_AdjointLam[1, 4]) + (rMatA[5, 4] * rMPC_AdjointLam[1, 5]) + (rMatA[6, 4] * rMPC_AdjointLam[1, 6]) + (rMatA[7, 4] * rMPC_AdjointLam[1, 7]);
rMPC_AdjointLam[0, 5] := (2.0 * rMPC_WeightQ[5] * (rMPC_PredX[0, 5] - rState_xSp[5])) +
                            (rMatA[0, 5] * rMPC_AdjointLam[1, 0]) + (rMatA[1, 5] * rMPC_AdjointLam[1, 1]) + (rMatA[2, 5] * rMPC_AdjointLam[1, 2]) + (rMatA[3, 5] * rMPC_AdjointLam[1, 3]) +
                            (rMatA[4, 5] * rMPC_AdjointLam[1, 4]) + (rMatA[5, 5] * rMPC_AdjointLam[1, 5]) + (rMatA[6, 5] * rMPC_AdjointLam[1, 6]) + (rMatA[7, 5] * rMPC_AdjointLam[1, 7]);
rMPC_AdjointLam[0, 6] := (2.0 * rMPC_WeightQ[6] * (rMPC_PredX[0, 6] - rState_xSp[6])) +
                            (rMatA[0, 6] * rMPC_AdjointLam[1, 0]) + (rMatA[1, 6] * rMPC_AdjointLam[1, 1]) + (rMatA[2, 6] * rMPC_AdjointLam[1, 2]) + (rMatA[3, 6] * rMPC_AdjointLam[1, 3]) +
                            (rMatA[4, 6] * rMPC_AdjointLam[1, 4]) + (rMatA[5, 6] * rMPC_AdjointLam[1, 5]) + (rMatA[6, 6] * rMPC_AdjointLam[1, 6]) + (rMatA[7, 6] * rMPC_AdjointLam[1, 7]);
rMPC_AdjointLam[0, 7] := (2.0 * rMPC_WeightQ[7] * (rMPC_PredX[0, 7] - rState_xSp[7])) +
                            (rMatA[0, 7] * rMPC_AdjointLam[1, 0]) + (rMatA[1, 7] * rMPC_AdjointLam[1, 1]) + (rMatA[2, 7] * rMPC_AdjointLam[1, 2]) + (rMatA[3, 7] * rMPC_AdjointLam[1, 3]) +
                            (rMatA[4, 7] * rMPC_AdjointLam[1, 4]) + (rMatA[5, 7] * rMPC_AdjointLam[1, 5]) + (rMatA[6, 7] * rMPC_AdjointLam[1, 6]) + (rMatA[7, 7] * rMPC_AdjointLam[1, 7]);

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 3.6: UNROLLED COST GRADIENT EVALUATION dJ / dU[k, m]                              *)
(* grad_U[k, m] = 2 * R[m] * (U[k, m] - U_prev[m]) + sum_j ( B[j, m] * Lambda[k+1, j] )     *)
(* ----------------------------------------------------------------------------------------- *)
(* Step k=0 Gradient Vectors for 5 Actuator Channels *)
rMPC_GradU[0, 0] := (2.0 * rMPC_WeightR[0] * (rMPC_CtrlU[0, 0] - rInput_uPrev[0])) +
                        (rMatB[0, 0] * rMPC_AdjointLam[1, 0]) + (rMatB[1, 0] * rMPC_AdjointLam[1, 1]) + (rMatB[2, 0] * rMPC_AdjointLam[1, 2]) + (rMatB[3, 0] * rMPC_AdjointLam[1, 3]) +
                        (rMatB[4, 0] * rMPC_AdjointLam[1, 4]) + (rMatB[5, 0] * rMPC_AdjointLam[1, 5]) + (rMatB[6, 0] * rMPC_AdjointLam[1, 6]) + (rMatB[7, 0] * rMPC_AdjointLam[1, 7]);
rMPC_GradU[0, 1] := (2.0 * rMPC_WeightR[1] * (rMPC_CtrlU[0, 1] - rInput_uPrev[1])) +
                        (rMatB[0, 1] * rMPC_AdjointLam[1, 0]) + (rMatB[1, 1] * rMPC_AdjointLam[1, 1]) + (rMatB[2, 1] * rMPC_AdjointLam[1, 2]) + (rMatB[3, 1] * rMPC_AdjointLam[1, 3]) +
                        (rMatB[4, 1] * rMPC_AdjointLam[1, 4]) + (rMatB[5, 1] * rMPC_AdjointLam[1, 5]) + (rMatB[6, 1] * rMPC_AdjointLam[1, 6]) + (rMatB[7, 1] * rMPC_AdjointLam[1, 7]);
rMPC_GradU[0, 2] := (2.0 * rMPC_WeightR[2] * (rMPC_CtrlU[0, 2] - rInput_uPrev[2])) +
                        (rMatB[0, 2] * rMPC_AdjointLam[1, 0]) + (rMatB[1, 2] * rMPC_AdjointLam[1, 1]) + (rMatB[2, 2] * rMPC_AdjointLam[1, 2]) + (rMatB[3, 2] * rMPC_AdjointLam[1, 3]) +
                        (rMatB[4, 2] * rMPC_AdjointLam[1, 4]) + (rMatB[5, 2] * rMPC_AdjointLam[1, 5]) + (rMatB[6, 2] * rMPC_AdjointLam[1, 6]) + (rMatB[7, 2] * rMPC_AdjointLam[1, 7]);
rMPC_GradU[0, 3] := (2.0 * rMPC_WeightR[3] * (rMPC_CtrlU[0, 3] - rInput_uPrev[3])) +
                        (rMatB[0, 3] * rMPC_AdjointLam[1, 0]) + (rMatB[1, 3] * rMPC_AdjointLam[1, 1]) + (rMatB[2, 3] * rMPC_AdjointLam[1, 2]) + (rMatB[3, 3] * rMPC_AdjointLam[1, 3]) +
                        (rMatB[4, 3] * rMPC_AdjointLam[1, 4]) + (rMatB[5, 3] * rMPC_AdjointLam[1, 5]) + (rMatB[6, 3] * rMPC_AdjointLam[1, 6]) + (rMatB[7, 3] * rMPC_AdjointLam[1, 7]);
rMPC_GradU[0, 4] := (2.0 * rMPC_WeightR[4] * (rMPC_CtrlU[0, 4] - rInput_uPrev[4])) +
                        (rMatB[0, 4] * rMPC_AdjointLam[1, 0]) + (rMatB[1, 4] * rMPC_AdjointLam[1, 1]) + (rMatB[2, 4] * rMPC_AdjointLam[1, 2]) + (rMatB[3, 4] * rMPC_AdjointLam[1, 3]) +
                        (rMatB[4, 4] * rMPC_AdjointLam[1, 4]) + (rMatB[5, 4] * rMPC_AdjointLam[1, 5]) + (rMatB[6, 4] * rMPC_AdjointLam[1, 6]) + (rMatB[7, 4] * rMPC_AdjointLam[1, 7]);

(* Step k=1 Gradient Vectors for 5 Actuator Channels *)
rMPC_GradU[1, 0] := (2.0 * rMPC_WeightR[0] * (rMPC_CtrlU[1, 0] - rInput_uPrev[0])) +
                        (rMatB[0, 0] * rMPC_AdjointLam[2, 0]) + (rMatB[1, 0] * rMPC_AdjointLam[2, 1]) + (rMatB[2, 0] * rMPC_AdjointLam[2, 2]) + (rMatB[3, 0] * rMPC_AdjointLam[2, 3]) +
                        (rMatB[4, 0] * rMPC_AdjointLam[2, 4]) + (rMatB[5, 0] * rMPC_AdjointLam[2, 5]) + (rMatB[6, 0] * rMPC_AdjointLam[2, 6]) + (rMatB[7, 0] * rMPC_AdjointLam[2, 7]);
rMPC_GradU[1, 1] := (2.0 * rMPC_WeightR[1] * (rMPC_CtrlU[1, 1] - rInput_uPrev[1])) +
                        (rMatB[0, 1] * rMPC_AdjointLam[2, 0]) + (rMatB[1, 1] * rMPC_AdjointLam[2, 1]) + (rMatB[2, 1] * rMPC_AdjointLam[2, 2]) + (rMatB[3, 1] * rMPC_AdjointLam[2, 3]) +
                        (rMatB[4, 1] * rMPC_AdjointLam[2, 4]) + (rMatB[5, 1] * rMPC_AdjointLam[2, 5]) + (rMatB[6, 1] * rMPC_AdjointLam[2, 6]) + (rMatB[7, 1] * rMPC_AdjointLam[2, 7]);
rMPC_GradU[1, 2] := (2.0 * rMPC_WeightR[2] * (rMPC_CtrlU[1, 2] - rInput_uPrev[2])) +
                        (rMatB[0, 2] * rMPC_AdjointLam[2, 0]) + (rMatB[1, 2] * rMPC_AdjointLam[2, 1]) + (rMatB[2, 2] * rMPC_AdjointLam[2, 2]) + (rMatB[3, 2] * rMPC_AdjointLam[2, 3]) +
                        (rMatB[4, 2] * rMPC_AdjointLam[2, 4]) + (rMatB[5, 2] * rMPC_AdjointLam[2, 5]) + (rMatB[6, 2] * rMPC_AdjointLam[2, 6]) + (rMatB[7, 2] * rMPC_AdjointLam[2, 7]);
rMPC_GradU[1, 3] := (2.0 * rMPC_WeightR[3] * (rMPC_CtrlU[1, 3] - rInput_uPrev[3])) +
                        (rMatB[0, 3] * rMPC_AdjointLam[2, 0]) + (rMatB[1, 3] * rMPC_AdjointLam[2, 1]) + (rMatB[2, 3] * rMPC_AdjointLam[2, 2]) + (rMatB[3, 3] * rMPC_AdjointLam[2, 3]) +
                        (rMatB[4, 3] * rMPC_AdjointLam[2, 4]) + (rMatB[5, 3] * rMPC_AdjointLam[2, 5]) + (rMatB[6, 3] * rMPC_AdjointLam[2, 6]) + (rMatB[7, 3] * rMPC_AdjointLam[2, 7]);
rMPC_GradU[1, 4] := (2.0 * rMPC_WeightR[4] * (rMPC_CtrlU[1, 4] - rInput_uPrev[4])) +
                        (rMatB[0, 4] * rMPC_AdjointLam[2, 0]) + (rMatB[1, 4] * rMPC_AdjointLam[2, 1]) + (rMatB[2, 4] * rMPC_AdjointLam[2, 2]) + (rMatB[3, 4] * rMPC_AdjointLam[2, 3]) +
                        (rMatB[4, 4] * rMPC_AdjointLam[2, 4]) + (rMatB[5, 4] * rMPC_AdjointLam[2, 5]) + (rMatB[6, 4] * rMPC_AdjointLam[2, 6]) + (rMatB[7, 4] * rMPC_AdjointLam[2, 7]);

(* Step k=2 Gradient Vectors for 5 Actuator Channels *)
rMPC_GradU[2, 0] := (2.0 * rMPC_WeightR[0] * (rMPC_CtrlU[2, 0] - rInput_uPrev[0])) +
                        (rMatB[0, 0] * rMPC_AdjointLam[3, 0]) + (rMatB[1, 0] * rMPC_AdjointLam[3, 1]) + (rMatB[2, 0] * rMPC_AdjointLam[3, 2]) + (rMatB[3, 0] * rMPC_AdjointLam[3, 3]) +
                        (rMatB[4, 0] * rMPC_AdjointLam[3, 4]) + (rMatB[5, 0] * rMPC_AdjointLam[3, 5]) + (rMatB[6, 0] * rMPC_AdjointLam[3, 6]) + (rMatB[7, 0] * rMPC_AdjointLam[3, 7]);
rMPC_GradU[2, 1] := (2.0 * rMPC_WeightR[1] * (rMPC_CtrlU[2, 1] - rInput_uPrev[1])) +
                        (rMatB[0, 1] * rMPC_AdjointLam[3, 0]) + (rMatB[1, 1] * rMPC_AdjointLam[3, 1]) + (rMatB[2, 1] * rMPC_AdjointLam[3, 2]) + (rMatB[3, 1] * rMPC_AdjointLam[3, 3]) +
                        (rMatB[4, 1] * rMPC_AdjointLam[3, 4]) + (rMatB[5, 1] * rMPC_AdjointLam[3, 5]) + (rMatB[6, 1] * rMPC_AdjointLam[3, 6]) + (rMatB[7, 1] * rMPC_AdjointLam[3, 7]);
rMPC_GradU[2, 2] := (2.0 * rMPC_WeightR[2] * (rMPC_CtrlU[2, 2] - rInput_uPrev[2])) +
                        (rMatB[0, 2] * rMPC_AdjointLam[3, 0]) + (rMatB[1, 2] * rMPC_AdjointLam[3, 1]) + (rMatB[2, 2] * rMPC_AdjointLam[3, 2]) + (rMatB[3, 2] * rMPC_AdjointLam[3, 3]) +
                        (rMatB[4, 2] * rMPC_AdjointLam[3, 4]) + (rMatB[5, 2] * rMPC_AdjointLam[3, 5]) + (rMatB[6, 2] * rMPC_AdjointLam[3, 6]) + (rMatB[7, 2] * rMPC_AdjointLam[3, 7]);
rMPC_GradU[2, 3] := (2.0 * rMPC_WeightR[3] * (rMPC_CtrlU[2, 3] - rInput_uPrev[3])) +
                        (rMatB[0, 3] * rMPC_AdjointLam[3, 0]) + (rMatB[1, 3] * rMPC_AdjointLam[3, 1]) + (rMatB[2, 3] * rMPC_AdjointLam[3, 2]) + (rMatB[3, 3] * rMPC_AdjointLam[3, 3]) +
                        (rMatB[4, 3] * rMPC_AdjointLam[3, 4]) + (rMatB[5, 3] * rMPC_AdjointLam[3, 5]) + (rMatB[6, 3] * rMPC_AdjointLam[3, 6]) + (rMatB[7, 3] * rMPC_AdjointLam[3, 7]);
rMPC_GradU[2, 4] := (2.0 * rMPC_WeightR[4] * (rMPC_CtrlU[2, 4] - rInput_uPrev[4])) +
                        (rMatB[0, 4] * rMPC_AdjointLam[3, 0]) + (rMatB[1, 4] * rMPC_AdjointLam[3, 1]) + (rMatB[2, 4] * rMPC_AdjointLam[3, 2]) + (rMatB[3, 4] * rMPC_AdjointLam[3, 3]) +
                        (rMatB[4, 4] * rMPC_AdjointLam[3, 4]) + (rMatB[5, 4] * rMPC_AdjointLam[3, 5]) + (rMatB[6, 4] * rMPC_AdjointLam[3, 6]) + (rMatB[7, 4] * rMPC_AdjointLam[3, 7]);

(* Step k=3 Gradient Vectors for 5 Actuator Channels *)
rMPC_GradU[3, 0] := (2.0 * rMPC_WeightR[0] * (rMPC_CtrlU[3, 0] - rInput_uPrev[0])) +
                        (rMatB[0, 0] * rMPC_AdjointLam[4, 0]) + (rMatB[1, 0] * rMPC_AdjointLam[4, 1]) + (rMatB[2, 0] * rMPC_AdjointLam[4, 2]) + (rMatB[3, 0] * rMPC_AdjointLam[4, 3]) +
                        (rMatB[4, 0] * rMPC_AdjointLam[4, 4]) + (rMatB[5, 0] * rMPC_AdjointLam[4, 5]) + (rMatB[6, 0] * rMPC_AdjointLam[4, 6]) + (rMatB[7, 0] * rMPC_AdjointLam[4, 7]);
rMPC_GradU[3, 1] := (2.0 * rMPC_WeightR[1] * (rMPC_CtrlU[3, 1] - rInput_uPrev[1])) +
                        (rMatB[0, 1] * rMPC_AdjointLam[4, 0]) + (rMatB[1, 1] * rMPC_AdjointLam[4, 1]) + (rMatB[2, 1] * rMPC_AdjointLam[4, 2]) + (rMatB[3, 1] * rMPC_AdjointLam[4, 3]) +
                        (rMatB[4, 1] * rMPC_AdjointLam[4, 4]) + (rMatB[5, 1] * rMPC_AdjointLam[4, 5]) + (rMatB[6, 1] * rMPC_AdjointLam[4, 6]) + (rMatB[7, 1] * rMPC_AdjointLam[4, 7]);
rMPC_GradU[3, 2] := (2.0 * rMPC_WeightR[2] * (rMPC_CtrlU[3, 2] - rInput_uPrev[2])) +
                        (rMatB[0, 2] * rMPC_AdjointLam[4, 0]) + (rMatB[1, 2] * rMPC_AdjointLam[4, 1]) + (rMatB[2, 2] * rMPC_AdjointLam[4, 2]) + (rMatB[3, 2] * rMPC_AdjointLam[4, 3]) +
                        (rMatB[4, 2] * rMPC_AdjointLam[4, 4]) + (rMatB[5, 2] * rMPC_AdjointLam[4, 5]) + (rMatB[6, 2] * rMPC_AdjointLam[4, 6]) + (rMatB[7, 2] * rMPC_AdjointLam[4, 7]);
rMPC_GradU[3, 3] := (2.0 * rMPC_WeightR[3] * (rMPC_CtrlU[3, 3] - rInput_uPrev[3])) +
                        (rMatB[0, 3] * rMPC_AdjointLam[4, 0]) + (rMatB[1, 3] * rMPC_AdjointLam[4, 1]) + (rMatB[2, 3] * rMPC_AdjointLam[4, 2]) + (rMatB[3, 3] * rMPC_AdjointLam[4, 3]) +
                        (rMatB[4, 3] * rMPC_AdjointLam[4, 4]) + (rMatB[5, 3] * rMPC_AdjointLam[4, 5]) + (rMatB[6, 3] * rMPC_AdjointLam[4, 6]) + (rMatB[7, 3] * rMPC_AdjointLam[4, 7]);
rMPC_GradU[3, 4] := (2.0 * rMPC_WeightR[4] * (rMPC_CtrlU[3, 4] - rInput_uPrev[4])) +
                        (rMatB[0, 4] * rMPC_AdjointLam[4, 0]) + (rMatB[1, 4] * rMPC_AdjointLam[4, 1]) + (rMatB[2, 4] * rMPC_AdjointLam[4, 2]) + (rMatB[3, 4] * rMPC_AdjointLam[4, 3]) +
                        (rMatB[4, 4] * rMPC_AdjointLam[4, 4]) + (rMatB[5, 4] * rMPC_AdjointLam[4, 5]) + (rMatB[6, 4] * rMPC_AdjointLam[4, 6]) + (rMatB[7, 4] * rMPC_AdjointLam[4, 7]);

(* Step k=4 Gradient Vectors for 5 Actuator Channels *)
rMPC_GradU[4, 0] := (2.0 * rMPC_WeightR[0] * (rMPC_CtrlU[4, 0] - rInput_uPrev[0])) +
                        (rMatB[0, 0] * rMPC_AdjointLam[5, 0]) + (rMatB[1, 0] * rMPC_AdjointLam[5, 1]) + (rMatB[2, 0] * rMPC_AdjointLam[5, 2]) + (rMatB[3, 0] * rMPC_AdjointLam[5, 3]) +
                        (rMatB[4, 0] * rMPC_AdjointLam[5, 4]) + (rMatB[5, 0] * rMPC_AdjointLam[5, 5]) + (rMatB[6, 0] * rMPC_AdjointLam[5, 6]) + (rMatB[7, 0] * rMPC_AdjointLam[5, 7]);
rMPC_GradU[4, 1] := (2.0 * rMPC_WeightR[1] * (rMPC_CtrlU[4, 1] - rInput_uPrev[1])) +
                        (rMatB[0, 1] * rMPC_AdjointLam[5, 0]) + (rMatB[1, 1] * rMPC_AdjointLam[5, 1]) + (rMatB[2, 1] * rMPC_AdjointLam[5, 2]) + (rMatB[3, 1] * rMPC_AdjointLam[5, 3]) +
                        (rMatB[4, 1] * rMPC_AdjointLam[5, 4]) + (rMatB[5, 1] * rMPC_AdjointLam[5, 5]) + (rMatB[6, 1] * rMPC_AdjointLam[5, 6]) + (rMatB[7, 1] * rMPC_AdjointLam[5, 7]);
rMPC_GradU[4, 2] := (2.0 * rMPC_WeightR[2] * (rMPC_CtrlU[4, 2] - rInput_uPrev[2])) +
                        (rMatB[0, 2] * rMPC_AdjointLam[5, 0]) + (rMatB[1, 2] * rMPC_AdjointLam[5, 1]) + (rMatB[2, 2] * rMPC_AdjointLam[5, 2]) + (rMatB[3, 2] * rMPC_AdjointLam[5, 3]) +
                        (rMatB[4, 2] * rMPC_AdjointLam[5, 4]) + (rMatB[5, 2] * rMPC_AdjointLam[5, 5]) + (rMatB[6, 2] * rMPC_AdjointLam[5, 6]) + (rMatB[7, 2] * rMPC_AdjointLam[5, 7]);
rMPC_GradU[4, 3] := (2.0 * rMPC_WeightR[3] * (rMPC_CtrlU[4, 3] - rInput_uPrev[3])) +
                        (rMatB[0, 3] * rMPC_AdjointLam[5, 0]) + (rMatB[1, 3] * rMPC_AdjointLam[5, 1]) + (rMatB[2, 3] * rMPC_AdjointLam[5, 2]) + (rMatB[3, 3] * rMPC_AdjointLam[5, 3]) +
                        (rMatB[4, 3] * rMPC_AdjointLam[5, 4]) + (rMatB[5, 3] * rMPC_AdjointLam[5, 5]) + (rMatB[6, 3] * rMPC_AdjointLam[5, 6]) + (rMatB[7, 3] * rMPC_AdjointLam[5, 7]);
rMPC_GradU[4, 4] := (2.0 * rMPC_WeightR[4] * (rMPC_CtrlU[4, 4] - rInput_uPrev[4])) +
                        (rMatB[0, 4] * rMPC_AdjointLam[5, 0]) + (rMatB[1, 4] * rMPC_AdjointLam[5, 1]) + (rMatB[2, 4] * rMPC_AdjointLam[5, 2]) + (rMatB[3, 4] * rMPC_AdjointLam[5, 3]) +
                        (rMatB[4, 4] * rMPC_AdjointLam[5, 4]) + (rMatB[5, 4] * rMPC_AdjointLam[5, 5]) + (rMatB[6, 4] * rMPC_AdjointLam[5, 6]) + (rMatB[7, 4] * rMPC_AdjointLam[5, 7]);

(* Step k=5 Gradient Vectors for 5 Actuator Channels *)
rMPC_GradU[5, 0] := (2.0 * rMPC_WeightR[0] * (rMPC_CtrlU[5, 0] - rInput_uPrev[0])) +
                        (rMatB[0, 0] * rMPC_AdjointLam[6, 0]) + (rMatB[1, 0] * rMPC_AdjointLam[6, 1]) + (rMatB[2, 0] * rMPC_AdjointLam[6, 2]) + (rMatB[3, 0] * rMPC_AdjointLam[6, 3]) +
                        (rMatB[4, 0] * rMPC_AdjointLam[6, 4]) + (rMatB[5, 0] * rMPC_AdjointLam[6, 5]) + (rMatB[6, 0] * rMPC_AdjointLam[6, 6]) + (rMatB[7, 0] * rMPC_AdjointLam[6, 7]);
rMPC_GradU[5, 1] := (2.0 * rMPC_WeightR[1] * (rMPC_CtrlU[5, 1] - rInput_uPrev[1])) +
                        (rMatB[0, 1] * rMPC_AdjointLam[6, 0]) + (rMatB[1, 1] * rMPC_AdjointLam[6, 1]) + (rMatB[2, 1] * rMPC_AdjointLam[6, 2]) + (rMatB[3, 1] * rMPC_AdjointLam[6, 3]) +
                        (rMatB[4, 1] * rMPC_AdjointLam[6, 4]) + (rMatB[5, 1] * rMPC_AdjointLam[6, 5]) + (rMatB[6, 1] * rMPC_AdjointLam[6, 6]) + (rMatB[7, 1] * rMPC_AdjointLam[6, 7]);
rMPC_GradU[5, 2] := (2.0 * rMPC_WeightR[2] * (rMPC_CtrlU[5, 2] - rInput_uPrev[2])) +
                        (rMatB[0, 2] * rMPC_AdjointLam[6, 0]) + (rMatB[1, 2] * rMPC_AdjointLam[6, 1]) + (rMatB[2, 2] * rMPC_AdjointLam[6, 2]) + (rMatB[3, 2] * rMPC_AdjointLam[6, 3]) +
                        (rMatB[4, 2] * rMPC_AdjointLam[6, 4]) + (rMatB[5, 2] * rMPC_AdjointLam[6, 5]) + (rMatB[6, 2] * rMPC_AdjointLam[6, 6]) + (rMatB[7, 2] * rMPC_AdjointLam[6, 7]);
rMPC_GradU[5, 3] := (2.0 * rMPC_WeightR[3] * (rMPC_CtrlU[5, 3] - rInput_uPrev[3])) +
                        (rMatB[0, 3] * rMPC_AdjointLam[6, 0]) + (rMatB[1, 3] * rMPC_AdjointLam[6, 1]) + (rMatB[2, 3] * rMPC_AdjointLam[6, 2]) + (rMatB[3, 3] * rMPC_AdjointLam[6, 3]) +
                        (rMatB[4, 3] * rMPC_AdjointLam[6, 4]) + (rMatB[5, 3] * rMPC_AdjointLam[6, 5]) + (rMatB[6, 3] * rMPC_AdjointLam[6, 6]) + (rMatB[7, 3] * rMPC_AdjointLam[6, 7]);
rMPC_GradU[5, 4] := (2.0 * rMPC_WeightR[4] * (rMPC_CtrlU[5, 4] - rInput_uPrev[4])) +
                        (rMatB[0, 4] * rMPC_AdjointLam[6, 0]) + (rMatB[1, 4] * rMPC_AdjointLam[6, 1]) + (rMatB[2, 4] * rMPC_AdjointLam[6, 2]) + (rMatB[3, 4] * rMPC_AdjointLam[6, 3]) +
                        (rMatB[4, 4] * rMPC_AdjointLam[6, 4]) + (rMatB[5, 4] * rMPC_AdjointLam[6, 5]) + (rMatB[6, 4] * rMPC_AdjointLam[6, 6]) + (rMatB[7, 4] * rMPC_AdjointLam[6, 7]);

(* Step k=6 Gradient Vectors for 5 Actuator Channels *)
rMPC_GradU[6, 0] := (2.0 * rMPC_WeightR[0] * (rMPC_CtrlU[6, 0] - rInput_uPrev[0])) +
                        (rMatB[0, 0] * rMPC_AdjointLam[7, 0]) + (rMatB[1, 0] * rMPC_AdjointLam[7, 1]) + (rMatB[2, 0] * rMPC_AdjointLam[7, 2]) + (rMatB[3, 0] * rMPC_AdjointLam[7, 3]) +
                        (rMatB[4, 0] * rMPC_AdjointLam[7, 4]) + (rMatB[5, 0] * rMPC_AdjointLam[7, 5]) + (rMatB[6, 0] * rMPC_AdjointLam[7, 6]) + (rMatB[7, 0] * rMPC_AdjointLam[7, 7]);
rMPC_GradU[6, 1] := (2.0 * rMPC_WeightR[1] * (rMPC_CtrlU[6, 1] - rInput_uPrev[1])) +
                        (rMatB[0, 1] * rMPC_AdjointLam[7, 0]) + (rMatB[1, 1] * rMPC_AdjointLam[7, 1]) + (rMatB[2, 1] * rMPC_AdjointLam[7, 2]) + (rMatB[3, 1] * rMPC_AdjointLam[7, 3]) +
                        (rMatB[4, 1] * rMPC_AdjointLam[7, 4]) + (rMatB[5, 1] * rMPC_AdjointLam[7, 5]) + (rMatB[6, 1] * rMPC_AdjointLam[7, 6]) + (rMatB[7, 1] * rMPC_AdjointLam[7, 7]);
rMPC_GradU[6, 2] := (2.0 * rMPC_WeightR[2] * (rMPC_CtrlU[6, 2] - rInput_uPrev[2])) +
                        (rMatB[0, 2] * rMPC_AdjointLam[7, 0]) + (rMatB[1, 2] * rMPC_AdjointLam[7, 1]) + (rMatB[2, 2] * rMPC_AdjointLam[7, 2]) + (rMatB[3, 2] * rMPC_AdjointLam[7, 3]) +
                        (rMatB[4, 2] * rMPC_AdjointLam[7, 4]) + (rMatB[5, 2] * rMPC_AdjointLam[7, 5]) + (rMatB[6, 2] * rMPC_AdjointLam[7, 6]) + (rMatB[7, 2] * rMPC_AdjointLam[7, 7]);
rMPC_GradU[6, 3] := (2.0 * rMPC_WeightR[3] * (rMPC_CtrlU[6, 3] - rInput_uPrev[3])) +
                        (rMatB[0, 3] * rMPC_AdjointLam[7, 0]) + (rMatB[1, 3] * rMPC_AdjointLam[7, 1]) + (rMatB[2, 3] * rMPC_AdjointLam[7, 2]) + (rMatB[3, 3] * rMPC_AdjointLam[7, 3]) +
                        (rMatB[4, 3] * rMPC_AdjointLam[7, 4]) + (rMatB[5, 3] * rMPC_AdjointLam[7, 5]) + (rMatB[6, 3] * rMPC_AdjointLam[7, 6]) + (rMatB[7, 3] * rMPC_AdjointLam[7, 7]);
rMPC_GradU[6, 4] := (2.0 * rMPC_WeightR[4] * (rMPC_CtrlU[6, 4] - rInput_uPrev[4])) +
                        (rMatB[0, 4] * rMPC_AdjointLam[7, 0]) + (rMatB[1, 4] * rMPC_AdjointLam[7, 1]) + (rMatB[2, 4] * rMPC_AdjointLam[7, 2]) + (rMatB[3, 4] * rMPC_AdjointLam[7, 3]) +
                        (rMatB[4, 4] * rMPC_AdjointLam[7, 4]) + (rMatB[5, 4] * rMPC_AdjointLam[7, 5]) + (rMatB[6, 4] * rMPC_AdjointLam[7, 6]) + (rMatB[7, 4] * rMPC_AdjointLam[7, 7]);

(* Step k=7 Gradient Vectors for 5 Actuator Channels *)
rMPC_GradU[7, 0] := (2.0 * rMPC_WeightR[0] * (rMPC_CtrlU[7, 0] - rInput_uPrev[0])) +
                        (rMatB[0, 0] * rMPC_AdjointLam[8, 0]) + (rMatB[1, 0] * rMPC_AdjointLam[8, 1]) + (rMatB[2, 0] * rMPC_AdjointLam[8, 2]) + (rMatB[3, 0] * rMPC_AdjointLam[8, 3]) +
                        (rMatB[4, 0] * rMPC_AdjointLam[8, 4]) + (rMatB[5, 0] * rMPC_AdjointLam[8, 5]) + (rMatB[6, 0] * rMPC_AdjointLam[8, 6]) + (rMatB[7, 0] * rMPC_AdjointLam[8, 7]);
rMPC_GradU[7, 1] := (2.0 * rMPC_WeightR[1] * (rMPC_CtrlU[7, 1] - rInput_uPrev[1])) +
                        (rMatB[0, 1] * rMPC_AdjointLam[8, 0]) + (rMatB[1, 1] * rMPC_AdjointLam[8, 1]) + (rMatB[2, 1] * rMPC_AdjointLam[8, 2]) + (rMatB[3, 1] * rMPC_AdjointLam[8, 3]) +
                        (rMatB[4, 1] * rMPC_AdjointLam[8, 4]) + (rMatB[5, 1] * rMPC_AdjointLam[8, 5]) + (rMatB[6, 1] * rMPC_AdjointLam[8, 6]) + (rMatB[7, 1] * rMPC_AdjointLam[8, 7]);
rMPC_GradU[7, 2] := (2.0 * rMPC_WeightR[2] * (rMPC_CtrlU[7, 2] - rInput_uPrev[2])) +
                        (rMatB[0, 2] * rMPC_AdjointLam[8, 0]) + (rMatB[1, 2] * rMPC_AdjointLam[8, 1]) + (rMatB[2, 2] * rMPC_AdjointLam[8, 2]) + (rMatB[3, 2] * rMPC_AdjointLam[8, 3]) +
                        (rMatB[4, 2] * rMPC_AdjointLam[8, 4]) + (rMatB[5, 2] * rMPC_AdjointLam[8, 5]) + (rMatB[6, 2] * rMPC_AdjointLam[8, 6]) + (rMatB[7, 2] * rMPC_AdjointLam[8, 7]);
rMPC_GradU[7, 3] := (2.0 * rMPC_WeightR[3] * (rMPC_CtrlU[7, 3] - rInput_uPrev[3])) +
                        (rMatB[0, 3] * rMPC_AdjointLam[8, 0]) + (rMatB[1, 3] * rMPC_AdjointLam[8, 1]) + (rMatB[2, 3] * rMPC_AdjointLam[8, 2]) + (rMatB[3, 3] * rMPC_AdjointLam[8, 3]) +
                        (rMatB[4, 3] * rMPC_AdjointLam[8, 4]) + (rMatB[5, 3] * rMPC_AdjointLam[8, 5]) + (rMatB[6, 3] * rMPC_AdjointLam[8, 6]) + (rMatB[7, 3] * rMPC_AdjointLam[8, 7]);
rMPC_GradU[7, 4] := (2.0 * rMPC_WeightR[4] * (rMPC_CtrlU[7, 4] - rInput_uPrev[4])) +
                        (rMatB[0, 4] * rMPC_AdjointLam[8, 0]) + (rMatB[1, 4] * rMPC_AdjointLam[8, 1]) + (rMatB[2, 4] * rMPC_AdjointLam[8, 2]) + (rMatB[3, 4] * rMPC_AdjointLam[8, 3]) +
                        (rMatB[4, 4] * rMPC_AdjointLam[8, 4]) + (rMatB[5, 4] * rMPC_AdjointLam[8, 5]) + (rMatB[6, 4] * rMPC_AdjointLam[8, 6]) + (rMatB[7, 4] * rMPC_AdjointLam[8, 7]);

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 3.7: PROJECTED GRADIENT DESCENT ITERATIONS WITH SATURATION & SLEW BOUNDS          *)
(* U_new = Proj( U_old - alpha * grad_U )                                                    *)
(* ----------------------------------------------------------------------------------------- *)
(* ==================== PGD OPTIMIZATION UPDATE PASS ==================== *)
(* Step k=0, Input m=0 Update *)
rTempSat := rMPC_CtrlU[0, 0] - (rMPC_AlphaPGD * rMPC_GradU[0, 0]);
IF (rTempSat < rMPC_MinU[0]) THEN rTempSat := rMPC_MinU[0];
ELSIF (rTempSat > rMPC_MaxU[0]) THEN rTempSat := rMPC_MaxU[0]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[0];
IF (rTempDelta > rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] + rMPC_SlewLimU[0];
ELSIF (rTempDelta < -rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] - rMPC_SlewLimU[0]; END_IF;
rMPC_CtrlU[0, 0] := rTempSat;

(* Step k=0, Input m=1 Update *)
rTempSat := rMPC_CtrlU[0, 1] - (rMPC_AlphaPGD * rMPC_GradU[0, 1]);
IF (rTempSat < rMPC_MinU[1]) THEN rTempSat := rMPC_MinU[1];
ELSIF (rTempSat > rMPC_MaxU[1]) THEN rTempSat := rMPC_MaxU[1]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[1];
IF (rTempDelta > rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] + rMPC_SlewLimU[1];
ELSIF (rTempDelta < -rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] - rMPC_SlewLimU[1]; END_IF;
rMPC_CtrlU[0, 1] := rTempSat;

(* Step k=0, Input m=2 Update *)
rTempSat := rMPC_CtrlU[0, 2] - (rMPC_AlphaPGD * rMPC_GradU[0, 2]);
IF (rTempSat < rMPC_MinU[2]) THEN rTempSat := rMPC_MinU[2];
ELSIF (rTempSat > rMPC_MaxU[2]) THEN rTempSat := rMPC_MaxU[2]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[2];
IF (rTempDelta > rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] + rMPC_SlewLimU[2];
ELSIF (rTempDelta < -rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] - rMPC_SlewLimU[2]; END_IF;
rMPC_CtrlU[0, 2] := rTempSat;

(* Step k=0, Input m=3 Update *)
rTempSat := rMPC_CtrlU[0, 3] - (rMPC_AlphaPGD * rMPC_GradU[0, 3]);
IF (rTempSat < rMPC_MinU[3]) THEN rTempSat := rMPC_MinU[3];
ELSIF (rTempSat > rMPC_MaxU[3]) THEN rTempSat := rMPC_MaxU[3]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[3];
IF (rTempDelta > rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] + rMPC_SlewLimU[3];
ELSIF (rTempDelta < -rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] - rMPC_SlewLimU[3]; END_IF;
rMPC_CtrlU[0, 3] := rTempSat;

(* Step k=0, Input m=4 Update *)
rTempSat := rMPC_CtrlU[0, 4] - (rMPC_AlphaPGD * rMPC_GradU[0, 4]);
IF (rTempSat < rMPC_MinU[4]) THEN rTempSat := rMPC_MinU[4];
ELSIF (rTempSat > rMPC_MaxU[4]) THEN rTempSat := rMPC_MaxU[4]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[4];
IF (rTempDelta > rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] + rMPC_SlewLimU[4];
ELSIF (rTempDelta < -rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] - rMPC_SlewLimU[4]; END_IF;
rMPC_CtrlU[0, 4] := rTempSat;

(* Step k=1, Input m=0 Update *)
rTempSat := rMPC_CtrlU[1, 0] - (rMPC_AlphaPGD * rMPC_GradU[1, 0]);
IF (rTempSat < rMPC_MinU[0]) THEN rTempSat := rMPC_MinU[0];
ELSIF (rTempSat > rMPC_MaxU[0]) THEN rTempSat := rMPC_MaxU[0]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[0];
IF (rTempDelta > rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] + rMPC_SlewLimU[0];
ELSIF (rTempDelta < -rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] - rMPC_SlewLimU[0]; END_IF;
rMPC_CtrlU[1, 0] := rTempSat;

(* Step k=1, Input m=1 Update *)
rTempSat := rMPC_CtrlU[1, 1] - (rMPC_AlphaPGD * rMPC_GradU[1, 1]);
IF (rTempSat < rMPC_MinU[1]) THEN rTempSat := rMPC_MinU[1];
ELSIF (rTempSat > rMPC_MaxU[1]) THEN rTempSat := rMPC_MaxU[1]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[1];
IF (rTempDelta > rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] + rMPC_SlewLimU[1];
ELSIF (rTempDelta < -rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] - rMPC_SlewLimU[1]; END_IF;
rMPC_CtrlU[1, 1] := rTempSat;

(* Step k=1, Input m=2 Update *)
rTempSat := rMPC_CtrlU[1, 2] - (rMPC_AlphaPGD * rMPC_GradU[1, 2]);
IF (rTempSat < rMPC_MinU[2]) THEN rTempSat := rMPC_MinU[2];
ELSIF (rTempSat > rMPC_MaxU[2]) THEN rTempSat := rMPC_MaxU[2]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[2];
IF (rTempDelta > rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] + rMPC_SlewLimU[2];
ELSIF (rTempDelta < -rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] - rMPC_SlewLimU[2]; END_IF;
rMPC_CtrlU[1, 2] := rTempSat;

(* Step k=1, Input m=3 Update *)
rTempSat := rMPC_CtrlU[1, 3] - (rMPC_AlphaPGD * rMPC_GradU[1, 3]);
IF (rTempSat < rMPC_MinU[3]) THEN rTempSat := rMPC_MinU[3];
ELSIF (rTempSat > rMPC_MaxU[3]) THEN rTempSat := rMPC_MaxU[3]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[3];
IF (rTempDelta > rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] + rMPC_SlewLimU[3];
ELSIF (rTempDelta < -rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] - rMPC_SlewLimU[3]; END_IF;
rMPC_CtrlU[1, 3] := rTempSat;

(* Step k=1, Input m=4 Update *)
rTempSat := rMPC_CtrlU[1, 4] - (rMPC_AlphaPGD * rMPC_GradU[1, 4]);
IF (rTempSat < rMPC_MinU[4]) THEN rTempSat := rMPC_MinU[4];
ELSIF (rTempSat > rMPC_MaxU[4]) THEN rTempSat := rMPC_MaxU[4]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[4];
IF (rTempDelta > rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] + rMPC_SlewLimU[4];
ELSIF (rTempDelta < -rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] - rMPC_SlewLimU[4]; END_IF;
rMPC_CtrlU[1, 4] := rTempSat;

(* Step k=2, Input m=0 Update *)
rTempSat := rMPC_CtrlU[2, 0] - (rMPC_AlphaPGD * rMPC_GradU[2, 0]);
IF (rTempSat < rMPC_MinU[0]) THEN rTempSat := rMPC_MinU[0];
ELSIF (rTempSat > rMPC_MaxU[0]) THEN rTempSat := rMPC_MaxU[0]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[0];
IF (rTempDelta > rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] + rMPC_SlewLimU[0];
ELSIF (rTempDelta < -rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] - rMPC_SlewLimU[0]; END_IF;
rMPC_CtrlU[2, 0] := rTempSat;

(* Step k=2, Input m=1 Update *)
rTempSat := rMPC_CtrlU[2, 1] - (rMPC_AlphaPGD * rMPC_GradU[2, 1]);
IF (rTempSat < rMPC_MinU[1]) THEN rTempSat := rMPC_MinU[1];
ELSIF (rTempSat > rMPC_MaxU[1]) THEN rTempSat := rMPC_MaxU[1]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[1];
IF (rTempDelta > rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] + rMPC_SlewLimU[1];
ELSIF (rTempDelta < -rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] - rMPC_SlewLimU[1]; END_IF;
rMPC_CtrlU[2, 1] := rTempSat;

(* Step k=2, Input m=2 Update *)
rTempSat := rMPC_CtrlU[2, 2] - (rMPC_AlphaPGD * rMPC_GradU[2, 2]);
IF (rTempSat < rMPC_MinU[2]) THEN rTempSat := rMPC_MinU[2];
ELSIF (rTempSat > rMPC_MaxU[2]) THEN rTempSat := rMPC_MaxU[2]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[2];
IF (rTempDelta > rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] + rMPC_SlewLimU[2];
ELSIF (rTempDelta < -rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] - rMPC_SlewLimU[2]; END_IF;
rMPC_CtrlU[2, 2] := rTempSat;

(* Step k=2, Input m=3 Update *)
rTempSat := rMPC_CtrlU[2, 3] - (rMPC_AlphaPGD * rMPC_GradU[2, 3]);
IF (rTempSat < rMPC_MinU[3]) THEN rTempSat := rMPC_MinU[3];
ELSIF (rTempSat > rMPC_MaxU[3]) THEN rTempSat := rMPC_MaxU[3]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[3];
IF (rTempDelta > rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] + rMPC_SlewLimU[3];
ELSIF (rTempDelta < -rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] - rMPC_SlewLimU[3]; END_IF;
rMPC_CtrlU[2, 3] := rTempSat;

(* Step k=2, Input m=4 Update *)
rTempSat := rMPC_CtrlU[2, 4] - (rMPC_AlphaPGD * rMPC_GradU[2, 4]);
IF (rTempSat < rMPC_MinU[4]) THEN rTempSat := rMPC_MinU[4];
ELSIF (rTempSat > rMPC_MaxU[4]) THEN rTempSat := rMPC_MaxU[4]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[4];
IF (rTempDelta > rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] + rMPC_SlewLimU[4];
ELSIF (rTempDelta < -rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] - rMPC_SlewLimU[4]; END_IF;
rMPC_CtrlU[2, 4] := rTempSat;

(* Step k=3, Input m=0 Update *)
rTempSat := rMPC_CtrlU[3, 0] - (rMPC_AlphaPGD * rMPC_GradU[3, 0]);
IF (rTempSat < rMPC_MinU[0]) THEN rTempSat := rMPC_MinU[0];
ELSIF (rTempSat > rMPC_MaxU[0]) THEN rTempSat := rMPC_MaxU[0]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[0];
IF (rTempDelta > rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] + rMPC_SlewLimU[0];
ELSIF (rTempDelta < -rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] - rMPC_SlewLimU[0]; END_IF;
rMPC_CtrlU[3, 0] := rTempSat;

(* Step k=3, Input m=1 Update *)
rTempSat := rMPC_CtrlU[3, 1] - (rMPC_AlphaPGD * rMPC_GradU[3, 1]);
IF (rTempSat < rMPC_MinU[1]) THEN rTempSat := rMPC_MinU[1];
ELSIF (rTempSat > rMPC_MaxU[1]) THEN rTempSat := rMPC_MaxU[1]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[1];
IF (rTempDelta > rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] + rMPC_SlewLimU[1];
ELSIF (rTempDelta < -rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] - rMPC_SlewLimU[1]; END_IF;
rMPC_CtrlU[3, 1] := rTempSat;

(* Step k=3, Input m=2 Update *)
rTempSat := rMPC_CtrlU[3, 2] - (rMPC_AlphaPGD * rMPC_GradU[3, 2]);
IF (rTempSat < rMPC_MinU[2]) THEN rTempSat := rMPC_MinU[2];
ELSIF (rTempSat > rMPC_MaxU[2]) THEN rTempSat := rMPC_MaxU[2]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[2];
IF (rTempDelta > rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] + rMPC_SlewLimU[2];
ELSIF (rTempDelta < -rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] - rMPC_SlewLimU[2]; END_IF;
rMPC_CtrlU[3, 2] := rTempSat;

(* Step k=3, Input m=3 Update *)
rTempSat := rMPC_CtrlU[3, 3] - (rMPC_AlphaPGD * rMPC_GradU[3, 3]);
IF (rTempSat < rMPC_MinU[3]) THEN rTempSat := rMPC_MinU[3];
ELSIF (rTempSat > rMPC_MaxU[3]) THEN rTempSat := rMPC_MaxU[3]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[3];
IF (rTempDelta > rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] + rMPC_SlewLimU[3];
ELSIF (rTempDelta < -rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] - rMPC_SlewLimU[3]; END_IF;
rMPC_CtrlU[3, 3] := rTempSat;

(* Step k=3, Input m=4 Update *)
rTempSat := rMPC_CtrlU[3, 4] - (rMPC_AlphaPGD * rMPC_GradU[3, 4]);
IF (rTempSat < rMPC_MinU[4]) THEN rTempSat := rMPC_MinU[4];
ELSIF (rTempSat > rMPC_MaxU[4]) THEN rTempSat := rMPC_MaxU[4]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[4];
IF (rTempDelta > rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] + rMPC_SlewLimU[4];
ELSIF (rTempDelta < -rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] - rMPC_SlewLimU[4]; END_IF;
rMPC_CtrlU[3, 4] := rTempSat;

(* Step k=4, Input m=0 Update *)
rTempSat := rMPC_CtrlU[4, 0] - (rMPC_AlphaPGD * rMPC_GradU[4, 0]);
IF (rTempSat < rMPC_MinU[0]) THEN rTempSat := rMPC_MinU[0];
ELSIF (rTempSat > rMPC_MaxU[0]) THEN rTempSat := rMPC_MaxU[0]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[0];
IF (rTempDelta > rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] + rMPC_SlewLimU[0];
ELSIF (rTempDelta < -rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] - rMPC_SlewLimU[0]; END_IF;
rMPC_CtrlU[4, 0] := rTempSat;

(* Step k=4, Input m=1 Update *)
rTempSat := rMPC_CtrlU[4, 1] - (rMPC_AlphaPGD * rMPC_GradU[4, 1]);
IF (rTempSat < rMPC_MinU[1]) THEN rTempSat := rMPC_MinU[1];
ELSIF (rTempSat > rMPC_MaxU[1]) THEN rTempSat := rMPC_MaxU[1]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[1];
IF (rTempDelta > rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] + rMPC_SlewLimU[1];
ELSIF (rTempDelta < -rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] - rMPC_SlewLimU[1]; END_IF;
rMPC_CtrlU[4, 1] := rTempSat;

(* Step k=4, Input m=2 Update *)
rTempSat := rMPC_CtrlU[4, 2] - (rMPC_AlphaPGD * rMPC_GradU[4, 2]);
IF (rTempSat < rMPC_MinU[2]) THEN rTempSat := rMPC_MinU[2];
ELSIF (rTempSat > rMPC_MaxU[2]) THEN rTempSat := rMPC_MaxU[2]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[2];
IF (rTempDelta > rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] + rMPC_SlewLimU[2];
ELSIF (rTempDelta < -rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] - rMPC_SlewLimU[2]; END_IF;
rMPC_CtrlU[4, 2] := rTempSat;

(* Step k=4, Input m=3 Update *)
rTempSat := rMPC_CtrlU[4, 3] - (rMPC_AlphaPGD * rMPC_GradU[4, 3]);
IF (rTempSat < rMPC_MinU[3]) THEN rTempSat := rMPC_MinU[3];
ELSIF (rTempSat > rMPC_MaxU[3]) THEN rTempSat := rMPC_MaxU[3]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[3];
IF (rTempDelta > rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] + rMPC_SlewLimU[3];
ELSIF (rTempDelta < -rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] - rMPC_SlewLimU[3]; END_IF;
rMPC_CtrlU[4, 3] := rTempSat;

(* Step k=4, Input m=4 Update *)
rTempSat := rMPC_CtrlU[4, 4] - (rMPC_AlphaPGD * rMPC_GradU[4, 4]);
IF (rTempSat < rMPC_MinU[4]) THEN rTempSat := rMPC_MinU[4];
ELSIF (rTempSat > rMPC_MaxU[4]) THEN rTempSat := rMPC_MaxU[4]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[4];
IF (rTempDelta > rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] + rMPC_SlewLimU[4];
ELSIF (rTempDelta < -rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] - rMPC_SlewLimU[4]; END_IF;
rMPC_CtrlU[4, 4] := rTempSat;

(* Step k=5, Input m=0 Update *)
rTempSat := rMPC_CtrlU[5, 0] - (rMPC_AlphaPGD * rMPC_GradU[5, 0]);
IF (rTempSat < rMPC_MinU[0]) THEN rTempSat := rMPC_MinU[0];
ELSIF (rTempSat > rMPC_MaxU[0]) THEN rTempSat := rMPC_MaxU[0]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[0];
IF (rTempDelta > rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] + rMPC_SlewLimU[0];
ELSIF (rTempDelta < -rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] - rMPC_SlewLimU[0]; END_IF;
rMPC_CtrlU[5, 0] := rTempSat;

(* Step k=5, Input m=1 Update *)
rTempSat := rMPC_CtrlU[5, 1] - (rMPC_AlphaPGD * rMPC_GradU[5, 1]);
IF (rTempSat < rMPC_MinU[1]) THEN rTempSat := rMPC_MinU[1];
ELSIF (rTempSat > rMPC_MaxU[1]) THEN rTempSat := rMPC_MaxU[1]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[1];
IF (rTempDelta > rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] + rMPC_SlewLimU[1];
ELSIF (rTempDelta < -rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] - rMPC_SlewLimU[1]; END_IF;
rMPC_CtrlU[5, 1] := rTempSat;

(* Step k=5, Input m=2 Update *)
rTempSat := rMPC_CtrlU[5, 2] - (rMPC_AlphaPGD * rMPC_GradU[5, 2]);
IF (rTempSat < rMPC_MinU[2]) THEN rTempSat := rMPC_MinU[2];
ELSIF (rTempSat > rMPC_MaxU[2]) THEN rTempSat := rMPC_MaxU[2]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[2];
IF (rTempDelta > rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] + rMPC_SlewLimU[2];
ELSIF (rTempDelta < -rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] - rMPC_SlewLimU[2]; END_IF;
rMPC_CtrlU[5, 2] := rTempSat;

(* Step k=5, Input m=3 Update *)
rTempSat := rMPC_CtrlU[5, 3] - (rMPC_AlphaPGD * rMPC_GradU[5, 3]);
IF (rTempSat < rMPC_MinU[3]) THEN rTempSat := rMPC_MinU[3];
ELSIF (rTempSat > rMPC_MaxU[3]) THEN rTempSat := rMPC_MaxU[3]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[3];
IF (rTempDelta > rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] + rMPC_SlewLimU[3];
ELSIF (rTempDelta < -rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] - rMPC_SlewLimU[3]; END_IF;
rMPC_CtrlU[5, 3] := rTempSat;

(* Step k=5, Input m=4 Update *)
rTempSat := rMPC_CtrlU[5, 4] - (rMPC_AlphaPGD * rMPC_GradU[5, 4]);
IF (rTempSat < rMPC_MinU[4]) THEN rTempSat := rMPC_MinU[4];
ELSIF (rTempSat > rMPC_MaxU[4]) THEN rTempSat := rMPC_MaxU[4]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[4];
IF (rTempDelta > rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] + rMPC_SlewLimU[4];
ELSIF (rTempDelta < -rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] - rMPC_SlewLimU[4]; END_IF;
rMPC_CtrlU[5, 4] := rTempSat;

(* Step k=6, Input m=0 Update *)
rTempSat := rMPC_CtrlU[6, 0] - (rMPC_AlphaPGD * rMPC_GradU[6, 0]);
IF (rTempSat < rMPC_MinU[0]) THEN rTempSat := rMPC_MinU[0];
ELSIF (rTempSat > rMPC_MaxU[0]) THEN rTempSat := rMPC_MaxU[0]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[0];
IF (rTempDelta > rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] + rMPC_SlewLimU[0];
ELSIF (rTempDelta < -rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] - rMPC_SlewLimU[0]; END_IF;
rMPC_CtrlU[6, 0] := rTempSat;

(* Step k=6, Input m=1 Update *)
rTempSat := rMPC_CtrlU[6, 1] - (rMPC_AlphaPGD * rMPC_GradU[6, 1]);
IF (rTempSat < rMPC_MinU[1]) THEN rTempSat := rMPC_MinU[1];
ELSIF (rTempSat > rMPC_MaxU[1]) THEN rTempSat := rMPC_MaxU[1]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[1];
IF (rTempDelta > rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] + rMPC_SlewLimU[1];
ELSIF (rTempDelta < -rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] - rMPC_SlewLimU[1]; END_IF;
rMPC_CtrlU[6, 1] := rTempSat;

(* Step k=6, Input m=2 Update *)
rTempSat := rMPC_CtrlU[6, 2] - (rMPC_AlphaPGD * rMPC_GradU[6, 2]);
IF (rTempSat < rMPC_MinU[2]) THEN rTempSat := rMPC_MinU[2];
ELSIF (rTempSat > rMPC_MaxU[2]) THEN rTempSat := rMPC_MaxU[2]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[2];
IF (rTempDelta > rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] + rMPC_SlewLimU[2];
ELSIF (rTempDelta < -rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] - rMPC_SlewLimU[2]; END_IF;
rMPC_CtrlU[6, 2] := rTempSat;

(* Step k=6, Input m=3 Update *)
rTempSat := rMPC_CtrlU[6, 3] - (rMPC_AlphaPGD * rMPC_GradU[6, 3]);
IF (rTempSat < rMPC_MinU[3]) THEN rTempSat := rMPC_MinU[3];
ELSIF (rTempSat > rMPC_MaxU[3]) THEN rTempSat := rMPC_MaxU[3]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[3];
IF (rTempDelta > rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] + rMPC_SlewLimU[3];
ELSIF (rTempDelta < -rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] - rMPC_SlewLimU[3]; END_IF;
rMPC_CtrlU[6, 3] := rTempSat;

(* Step k=6, Input m=4 Update *)
rTempSat := rMPC_CtrlU[6, 4] - (rMPC_AlphaPGD * rMPC_GradU[6, 4]);
IF (rTempSat < rMPC_MinU[4]) THEN rTempSat := rMPC_MinU[4];
ELSIF (rTempSat > rMPC_MaxU[4]) THEN rTempSat := rMPC_MaxU[4]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[4];
IF (rTempDelta > rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] + rMPC_SlewLimU[4];
ELSIF (rTempDelta < -rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] - rMPC_SlewLimU[4]; END_IF;
rMPC_CtrlU[6, 4] := rTempSat;

(* Step k=7, Input m=0 Update *)
rTempSat := rMPC_CtrlU[7, 0] - (rMPC_AlphaPGD * rMPC_GradU[7, 0]);
IF (rTempSat < rMPC_MinU[0]) THEN rTempSat := rMPC_MinU[0];
ELSIF (rTempSat > rMPC_MaxU[0]) THEN rTempSat := rMPC_MaxU[0]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[0];
IF (rTempDelta > rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] + rMPC_SlewLimU[0];
ELSIF (rTempDelta < -rMPC_SlewLimU[0]) THEN rTempSat := rInput_uPrev[0] - rMPC_SlewLimU[0]; END_IF;
rMPC_CtrlU[7, 0] := rTempSat;

(* Step k=7, Input m=1 Update *)
rTempSat := rMPC_CtrlU[7, 1] - (rMPC_AlphaPGD * rMPC_GradU[7, 1]);
IF (rTempSat < rMPC_MinU[1]) THEN rTempSat := rMPC_MinU[1];
ELSIF (rTempSat > rMPC_MaxU[1]) THEN rTempSat := rMPC_MaxU[1]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[1];
IF (rTempDelta > rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] + rMPC_SlewLimU[1];
ELSIF (rTempDelta < -rMPC_SlewLimU[1]) THEN rTempSat := rInput_uPrev[1] - rMPC_SlewLimU[1]; END_IF;
rMPC_CtrlU[7, 1] := rTempSat;

(* Step k=7, Input m=2 Update *)
rTempSat := rMPC_CtrlU[7, 2] - (rMPC_AlphaPGD * rMPC_GradU[7, 2]);
IF (rTempSat < rMPC_MinU[2]) THEN rTempSat := rMPC_MinU[2];
ELSIF (rTempSat > rMPC_MaxU[2]) THEN rTempSat := rMPC_MaxU[2]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[2];
IF (rTempDelta > rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] + rMPC_SlewLimU[2];
ELSIF (rTempDelta < -rMPC_SlewLimU[2]) THEN rTempSat := rInput_uPrev[2] - rMPC_SlewLimU[2]; END_IF;
rMPC_CtrlU[7, 2] := rTempSat;

(* Step k=7, Input m=3 Update *)
rTempSat := rMPC_CtrlU[7, 3] - (rMPC_AlphaPGD * rMPC_GradU[7, 3]);
IF (rTempSat < rMPC_MinU[3]) THEN rTempSat := rMPC_MinU[3];
ELSIF (rTempSat > rMPC_MaxU[3]) THEN rTempSat := rMPC_MaxU[3]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[3];
IF (rTempDelta > rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] + rMPC_SlewLimU[3];
ELSIF (rTempDelta < -rMPC_SlewLimU[3]) THEN rTempSat := rInput_uPrev[3] - rMPC_SlewLimU[3]; END_IF;
rMPC_CtrlU[7, 3] := rTempSat;

(* Step k=7, Input m=4 Update *)
rTempSat := rMPC_CtrlU[7, 4] - (rMPC_AlphaPGD * rMPC_GradU[7, 4]);
IF (rTempSat < rMPC_MinU[4]) THEN rTempSat := rMPC_MinU[4];
ELSIF (rTempSat > rMPC_MaxU[4]) THEN rTempSat := rMPC_MaxU[4]; END_IF;
rTempDelta := rTempSat - rInput_uPrev[4];
IF (rTempDelta > rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] + rMPC_SlewLimU[4];
ELSIF (rTempDelta < -rMPC_SlewLimU[4]) THEN rTempSat := rInput_uPrev[4] - rMPC_SlewLimU[4]; END_IF;
rMPC_CtrlU[7, 4] := rTempSat;

(* ----------------------------------------------------------------------------------------- *)
(* SECTION 3.8: OPTIMAL ACTUATOR DISPATCHING (APPLYING U[0, :] TO PHYSICAL OUTPUTS)          *)
(* ----------------------------------------------------------------------------------------- *)
(* Net Barrel Thermal Command Distribution (u[0]) across 12 zones *)
rTempAcc := rMPC_CtrlU[0, 0]; (* Optimized average thermal command [%] *)
(* Barrel Zone 01 Temperature Error Balancing *)
rTempDelta := rBarrelZ01_SpTemp - rBarrelZ01_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ01_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ01_HeatCmd > 100.0) THEN rBarrelZ01_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ01_HeatCmd < 0.0) THEN rBarrelZ01_HeatCmd := 0.0; END_IF;
    rBarrelZ01_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ01_HeatCmd := 0.0;
    rBarrelZ01_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ01_CoolCmd > 100.0) THEN rBarrelZ01_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ01_CoolCmd < 0.0) THEN rBarrelZ01_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ01_HeatCmd := 0.0;
    rBarrelZ01_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 02 Temperature Error Balancing *)
rTempDelta := rBarrelZ02_SpTemp - rBarrelZ02_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ02_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ02_HeatCmd > 100.0) THEN rBarrelZ02_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ02_HeatCmd < 0.0) THEN rBarrelZ02_HeatCmd := 0.0; END_IF;
    rBarrelZ02_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ02_HeatCmd := 0.0;
    rBarrelZ02_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ02_CoolCmd > 100.0) THEN rBarrelZ02_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ02_CoolCmd < 0.0) THEN rBarrelZ02_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ02_HeatCmd := 0.0;
    rBarrelZ02_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 03 Temperature Error Balancing *)
rTempDelta := rBarrelZ03_SpTemp - rBarrelZ03_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ03_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ03_HeatCmd > 100.0) THEN rBarrelZ03_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ03_HeatCmd < 0.0) THEN rBarrelZ03_HeatCmd := 0.0; END_IF;
    rBarrelZ03_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ03_HeatCmd := 0.0;
    rBarrelZ03_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ03_CoolCmd > 100.0) THEN rBarrelZ03_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ03_CoolCmd < 0.0) THEN rBarrelZ03_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ03_HeatCmd := 0.0;
    rBarrelZ03_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 04 Temperature Error Balancing *)
rTempDelta := rBarrelZ04_SpTemp - rBarrelZ04_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ04_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ04_HeatCmd > 100.0) THEN rBarrelZ04_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ04_HeatCmd < 0.0) THEN rBarrelZ04_HeatCmd := 0.0; END_IF;
    rBarrelZ04_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ04_HeatCmd := 0.0;
    rBarrelZ04_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ04_CoolCmd > 100.0) THEN rBarrelZ04_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ04_CoolCmd < 0.0) THEN rBarrelZ04_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ04_HeatCmd := 0.0;
    rBarrelZ04_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 05 Temperature Error Balancing *)
rTempDelta := rBarrelZ05_SpTemp - rBarrelZ05_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ05_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ05_HeatCmd > 100.0) THEN rBarrelZ05_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ05_HeatCmd < 0.0) THEN rBarrelZ05_HeatCmd := 0.0; END_IF;
    rBarrelZ05_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ05_HeatCmd := 0.0;
    rBarrelZ05_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ05_CoolCmd > 100.0) THEN rBarrelZ05_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ05_CoolCmd < 0.0) THEN rBarrelZ05_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ05_HeatCmd := 0.0;
    rBarrelZ05_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 06 Temperature Error Balancing *)
rTempDelta := rBarrelZ06_SpTemp - rBarrelZ06_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ06_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ06_HeatCmd > 100.0) THEN rBarrelZ06_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ06_HeatCmd < 0.0) THEN rBarrelZ06_HeatCmd := 0.0; END_IF;
    rBarrelZ06_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ06_HeatCmd := 0.0;
    rBarrelZ06_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ06_CoolCmd > 100.0) THEN rBarrelZ06_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ06_CoolCmd < 0.0) THEN rBarrelZ06_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ06_HeatCmd := 0.0;
    rBarrelZ06_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 07 Temperature Error Balancing *)
rTempDelta := rBarrelZ07_SpTemp - rBarrelZ07_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ07_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ07_HeatCmd > 100.0) THEN rBarrelZ07_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ07_HeatCmd < 0.0) THEN rBarrelZ07_HeatCmd := 0.0; END_IF;
    rBarrelZ07_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ07_HeatCmd := 0.0;
    rBarrelZ07_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ07_CoolCmd > 100.0) THEN rBarrelZ07_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ07_CoolCmd < 0.0) THEN rBarrelZ07_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ07_HeatCmd := 0.0;
    rBarrelZ07_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 08 Temperature Error Balancing *)
rTempDelta := rBarrelZ08_SpTemp - rBarrelZ08_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ08_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ08_HeatCmd > 100.0) THEN rBarrelZ08_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ08_HeatCmd < 0.0) THEN rBarrelZ08_HeatCmd := 0.0; END_IF;
    rBarrelZ08_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ08_HeatCmd := 0.0;
    rBarrelZ08_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ08_CoolCmd > 100.0) THEN rBarrelZ08_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ08_CoolCmd < 0.0) THEN rBarrelZ08_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ08_HeatCmd := 0.0;
    rBarrelZ08_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 09 Temperature Error Balancing *)
rTempDelta := rBarrelZ09_SpTemp - rBarrelZ09_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ09_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ09_HeatCmd > 100.0) THEN rBarrelZ09_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ09_HeatCmd < 0.0) THEN rBarrelZ09_HeatCmd := 0.0; END_IF;
    rBarrelZ09_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ09_HeatCmd := 0.0;
    rBarrelZ09_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ09_CoolCmd > 100.0) THEN rBarrelZ09_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ09_CoolCmd < 0.0) THEN rBarrelZ09_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ09_HeatCmd := 0.0;
    rBarrelZ09_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 10 Temperature Error Balancing *)
rTempDelta := rBarrelZ10_SpTemp - rBarrelZ10_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ10_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ10_HeatCmd > 100.0) THEN rBarrelZ10_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ10_HeatCmd < 0.0) THEN rBarrelZ10_HeatCmd := 0.0; END_IF;
    rBarrelZ10_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ10_HeatCmd := 0.0;
    rBarrelZ10_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ10_CoolCmd > 100.0) THEN rBarrelZ10_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ10_CoolCmd < 0.0) THEN rBarrelZ10_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ10_HeatCmd := 0.0;
    rBarrelZ10_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 11 Temperature Error Balancing *)
rTempDelta := rBarrelZ11_SpTemp - rBarrelZ11_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ11_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ11_HeatCmd > 100.0) THEN rBarrelZ11_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ11_HeatCmd < 0.0) THEN rBarrelZ11_HeatCmd := 0.0; END_IF;
    rBarrelZ11_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ11_HeatCmd := 0.0;
    rBarrelZ11_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ11_CoolCmd > 100.0) THEN rBarrelZ11_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ11_CoolCmd < 0.0) THEN rBarrelZ11_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ11_HeatCmd := 0.0;
    rBarrelZ11_CoolCmd := 0.0;
END_IF;
(* Barrel Zone 12 Temperature Error Balancing *)
rTempDelta := rBarrelZ12_SpTemp - rBarrelZ12_ActTemp;
IF (rTempDelta > 0.5) THEN
    rBarrelZ12_HeatCmd := (rTempDelta * 12.0) + (rTempAcc * 0.4);
    IF (rBarrelZ12_HeatCmd > 100.0) THEN rBarrelZ12_HeatCmd := 100.0; END_IF;
    IF (rBarrelZ12_HeatCmd < 0.0) THEN rBarrelZ12_HeatCmd := 0.0; END_IF;
    rBarrelZ12_CoolCmd := 0.0;
ELSIF (rTempDelta < -0.5) THEN
    rBarrelZ12_HeatCmd := 0.0;
    rBarrelZ12_CoolCmd := (-rTempDelta * 15.0) - (rTempAcc * 0.3);
    IF (rBarrelZ12_CoolCmd > 100.0) THEN rBarrelZ12_CoolCmd := 100.0; END_IF;
    IF (rBarrelZ12_CoolCmd < 0.0) THEN rBarrelZ12_CoolCmd := 0.0; END_IF;
ELSE
    rBarrelZ12_HeatCmd := 0.0;
    rBarrelZ12_CoolCmd := 0.0;
END_IF;

(* Extruder Screw Speed Command (u[1]) *)
rMainScrew_SpeedCmd := rMPC_CtrlU[0, 1];
IF (rMainScrew_SpeedCmd > 1200.0) THEN
    rMainScrew_SpeedCmd := 1200.0;
ELSIF (rMainScrew_SpeedCmd < 0.0) THEN
    rMainScrew_SpeedCmd := 0.0;
END_IF;

(* Multi-Component Gravimetric Dosing Feeder Bank Dispatching (u[2]) *)
rTempAcc := rMPC_CtrlU[0, 2]; (* Total mass throughput rate setpoint [kg/h] *)
(* Formulated Recipe Fractions: 68% Base Resin, 25% Glass Fiber, 2% Liquid, 5% Compatibilizer *)
rFeeder1_DosingRateCmd := rTempAcc * 0.680; (* Base polymer resin [kg/h] *)
rFeeder2_DosingRateCmd := rTempAcc * 0.250; (* Glass roving side-feeder [kg/h] *)
rFeeder3_DosingRateCmd := rTempAcc * 0.020; (* Liquid antioxidant / lubricant [kg/h] *)
rFeeder4_DosingRateCmd := rTempAcc * 0.050; (* Maleic anhydride functional compatibilizer [kg/h] *)

(* Vacuum Control Valve Command (u[3]) *)
rVacuumValve_Cmd := rMPC_CtrlU[0, 3];
IF (rVacuumValve_Cmd > 100.0) THEN rVacuumValve_Cmd := 100.0; END_IF;
IF (rVacuumValve_Cmd < 0.0) THEN rVacuumValve_Cmd := 0.0; END_IF;

(* Gear Pump Servo Speed Command (u[4]) with Anti-Cavitation Suction Protection *)
rGearPump_SpeedCmd := rMPC_CtrlU[0, 4];
(* Active Cavitation Override: If suction pressure drops below 18 bar, immediately throttle pump *)
IF (rTMR_MeltPressSuct_VotedVal < 18.0) THEN
    rGearPump_SpeedCmd := rGearPump_SpeedCmd * 0.65; (* Cut speed by 35% *)
    IF (rTMR_MeltPressSuct_VotedVal < 12.0) THEN
        rGearPump_SpeedCmd := 10.0; (* Minimum crawl speed to prevent bearing damage *)
    END_IF;
END_IF;
IF (rGearPump_SpeedCmd > 180.0) THEN rGearPump_SpeedCmd := 180.0; END_IF;
IF (rGearPump_SpeedCmd < 0.0) THEN rGearPump_SpeedCmd := 0.0; END_IF;

(* Store Previous Actuator Commands for Slew Rate Filtering Next Scan *)
rInput_uPrev[0] := rMPC_CtrlU[0, 0];
rInput_uPrev[1] := rMPC_CtrlU[0, 1];
rInput_uPrev[2] := rMPC_CtrlU[0, 2];
rInput_uPrev[3] := rMPC_CtrlU[0, 3];
rInput_uPrev[4] := rMPC_CtrlU[0, 4];

(* ========================================================================================= *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                    *)
(* ANSI/ISA-TR88.00.02 (PackML) EXTRUSION & COMPOUNDING AUTOMATION ARCHITECTURE             *)
(* EXECUTE STATE INCLUDES 12 UNROLLED FIRST-PRINCIPLES REACTIVE COMPOUNDING SUB-PHASES      *)
(* ========================================================================================= *)

(* Dwell Timer Integration *)
tStateDwellTime := tStateDwellTime + REAL_TO_TIME(rCycleTime * 1000.0);
tPhaseDwellTime := tPhaseDwellTime + REAL_TO_TIME(rCycleTime * 1000.0);

(* High-Priority Emergency Abort Check *)
IF (bCmdAbort OR bSafetyTripped) AND (iPackML_State <> 13 (* ABORTING *)) AND (iPackML_State <> 14 (* ABORTED *)) THEN
    iPackML_State := 13; (* Transition to ABORTING *)
    tStateDwellTime := T#0ms;
END_IF;

CASE iPackML_State OF
    1: (* STOPPED *)
        sStateDescription := 'STOPPED';
        bStateExecute := FALSE;
        bStateSuspended := FALSE;
        bStateHeld := FALSE;
        bStateAborted := FALSE;
        bMainDrive_RunCmd := FALSE;
        bFeederMaster_RunCmd := FALSE;
        bVacuumPump_RunCmd := FALSE;
        bGearPump_RunCmd := FALSE;
        bDiverterValve_PelletizePos := FALSE; (* Purge position *)
        bPelletWaterPump_RunCmd := FALSE;
        bDryer_RunCmd := FALSE;
        iCompoundingPhase := 0;
        IF (bCmdReset AND NOT bSafetyTripped AND bEstopChA_Healthy AND bEstopChB_Healthy) THEN
            iPackML_State := 17; (* RESETTING *)
            tStateDwellTime := T#0ms;
        END_IF;

    17: (* RESETTING *)
        sStateDescription := 'RESETTING';
        bSafetyTripped := FALSE;
        bEmergencyStopActive := FALSE;
        bTorqueLimiterTripCmd := FALSE;
        bDriveSTO_TripCmd := FALSE;
        IF (tStateDwellTime >= T#2000ms) THEN
            iPackML_State := 3; (* IDLE *)
            tStateDwellTime := T#0ms;
        END_IF;

    3: (* IDLE *)
        sStateDescription := 'IDLE';
        bStateExecute := FALSE;
        bMainDrive_RunCmd := FALSE;
        bFeederMaster_RunCmd := FALSE;
        IF (bCmdStart AND bCmdAutoMode AND NOT bGroupFaultActive) THEN
            iPackML_State := 2; (* STARTING *)
            tStateDwellTime := T#0ms;
            iCompoundingPhase := 1; (* Start at Phase 1: Heat Soak *)
            tPhaseDwellTime := T#0ms;
        END_IF;

    2: (* STARTING *)
        sStateDescription := 'STARTING';
        (* Initialize auxiliary utilities and water systems *)
        rFeedThroat_CoolValveCmd := 65.0; (* Ensure feed throat cooling *)
        IF (bCmdUnderwaterPelletizerEnable) THEN
            bPelletWaterPump_RunCmd := TRUE;
            bDryer_RunCmd := TRUE;
        END_IF;
        IF (tStateDwellTime >= T#3000ms) AND bPelletWater_FlowOk THEN
            iPackML_State := 10; (* EXECUTE *)
            tStateDwellTime := T#0ms;
        END_IF;

    10: (* EXECUTE *)
        sStateDescription := 'EXECUTE';
        bStateExecute := TRUE;
        bStateSuspended := FALSE;
        bStateHeld := FALSE;

        (* Check operator suspend/hold requests *)
        IF (bCmdPause) THEN
            iPackML_State := 4; (* SUSPENDING *)
            tStateDwellTime := T#0ms;
        ELSIF (bCmdStop) THEN
            iPackML_State := 11; (* COMPLETING *)
            tStateDwellTime := T#0ms;
        END_IF;

        (* --------------------------------------------------------------------------------- *)
        (* UNROLLED 12-STAGE REACTIVE COMPOUNDING EXECUTION SUB-STATE MACHINE                *)
        (* --------------------------------------------------------------------------------- *)
        CASE iCompoundingPhase OF
            1: (* Phase 1: 12-Zone Barrel Heat Soaking *)
                (* Verify that all 12 zones have reached setpoint within +- 3.0 deg C *)
                bPhaseTransitionTrigger := (ABS(rBarrelZ01_ActTemp - rBarrelZ01_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ02_ActTemp - rBarrelZ02_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ03_ActTemp - rBarrelZ03_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ04_ActTemp - rBarrelZ04_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ05_ActTemp - rBarrelZ05_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ06_ActTemp - rBarrelZ06_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ07_ActTemp - rBarrelZ07_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ08_ActTemp - rBarrelZ08_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ09_ActTemp - rBarrelZ09_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ10_ActTemp - rBarrelZ10_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ11_ActTemp - rBarrelZ11_SpTemp) < 3.0) AND
                                           (ABS(rBarrelZ12_ActTemp - rBarrelZ12_SpTemp) < 3.0);
                (* Must maintain soak thermal stability for at least 30 seconds *)
                IF (bPhaseTransitionTrigger AND (tPhaseDwellTime >= T#30000ms)) THEN
                    iCompoundingPhase := 2; (* Advance to Gear Pump & Die Pre-Heating *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            2: (* Phase 2: Gear Pump & Die Head Pre-Heating *)
                bPhaseTransitionTrigger := (rGearPump_BodyTemp >= 210.0) AND (rBarrelZ12_ActTemp >= 210.0);
                IF (bPhaseTransitionTrigger AND (tPhaseDwellTime >= T#15000ms)) THEN
                    iCompoundingPhase := 3; (* Advance to Base Resin Cold Feeding *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            3: (* Phase 3: Base Resin Low-Rate Starve Feeding (150 kg/h) *)
                bFeederMaster_RunCmd := TRUE;
                rFeeder1_DosingRateCmd := 150.0; (* kg/h base resin only *)
                rFeeder2_DosingRateCmd := 0.0;
                rFeeder3_DosingRateCmd := 0.0;
                rFeeder4_DosingRateCmd := 0.0;
                IF (tPhaseDwellTime >= T#20000ms) THEN
                    iCompoundingPhase := 4; (* Advance to Main Screw Speed Ramping *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            4: (* Phase 4: Main Extruder Screw Speed Ramping (to 350 rpm) *)
                bMainDrive_RunCmd := TRUE;
                IF (rMainScrew_SpeedCmd < 350.0) THEN
                    rMainScrew_SpeedCmd := rMainScrew_SpeedCmd + (15.0 * rCycleTime);
                ELSE
                    rMainScrew_SpeedCmd := 350.0;
                END_IF;
                IF (rMainScrew_ActSpeed >= 330.0) AND (tPhaseDwellTime >= T#15000ms) THEN
                    iCompoundingPhase := 5; (* Advance to Melt Seal Formation *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            5: (* Phase 5: Melt Seal Formation & Viscous Heating Transition *)
                rFeeder1_DosingRateCmd := 300.0; (* Increase resin feed to 300 kg/h *)
                (* Verify melt pressure build up before vacuum vent zone *)
                bPhaseTransitionTrigger := (rTMR_MotorTorque_VotedVal >= 800.0) AND (rState_x[0] >= 195.0);
                IF (bPhaseTransitionTrigger AND (tPhaseDwellTime >= T#20000ms)) THEN
                    iCompoundingPhase := 6; (* Advance to Vacuum Devolatilization *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            6: (* Phase 6: Vacuum Devolatilization Header Extraction *)
                bVacuumPump_RunCmd := TRUE;
                IF (tPhaseDwellTime >= T#5000ms) THEN
                    rVacuumValve_Cmd := 80.0;
                END_IF;
                bPhaseTransitionTrigger := (rTMR_VacuumPress_VotedVal <= 200.0);
                IF (bPhaseTransitionTrigger AND (tPhaseDwellTime >= T#25000ms)) THEN
                    iCompoundingPhase := 7; (* Advance to Side-Feeder Introduction *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            7: (* Phase 7: Glass Fiber Side-Feeder Introduction *)
                IF (bCmdSideFeederEnable) THEN
                    rFeeder2_DosingRateCmd := 100.0; (* Ramp glass roving feed *)
                    rFeeder4_DosingRateCmd := 20.0;  (* Add compatibilizer *)
                END_IF;
                IF (tPhaseDwellTime >= T#20000ms) THEN
                    iCompoundingPhase := 8; (* Advance to Gear Pump Closed Loop *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            8: (* Phase 8: Melt Gear Pump Closed-Loop Suction Pressure Regulation *)
                bGearPump_RunCmd := TRUE;
                IF (rTMR_MeltPressSuct_VotedVal >= 25.0) THEN
                    (* Ramp gear pump speed to match incoming melt volume *)
                    rGearPump_SpeedCmd := 35.0;
                END_IF;
                bPhaseTransitionTrigger := (rTMR_MeltPressSuct_VotedVal >= 35.0) AND (rGearPump_ActSpeed >= 25.0);
                IF (bPhaseTransitionTrigger AND (tPhaseDwellTime >= T#15000ms)) THEN
                    iCompoundingPhase := 9; (* Advance to Full-Rate Compounding *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            9: (* Phase 9: Full-Rate Steady-State Compounding (1,200 kg/h) *)
                (* Ramp to full recipe rates *)
                rFeeder1_DosingRateCmd := rTargetThroughputRate * 0.680;
                rFeeder2_DosingRateCmd := rTargetThroughputRate * 0.250;
                rFeeder3_DosingRateCmd := rTargetThroughputRate * 0.020;
                rFeeder4_DosingRateCmd := rTargetThroughputRate * 0.050;
                rMainScrew_SpeedCmd := rTargetScrewSpeed;
                IF (tPhaseDwellTime >= T#30000ms) AND (rTMR_MeltPressDie_VotedVal >= 120.0) THEN
                    iCompoundingPhase := 10; (* Advance to Underwater Pelletizing *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            10: (* Phase 10: Underwater Pelletizer Spin Lock & Die Engagement *)
                bPelletWaterPump_RunCmd := TRUE;
                bDryer_RunCmd := TRUE;
                rPelletCutter_SpeedCmd := 1450.0; (* Cutter rotor speed [rpm] *)
                rPelletCutter_AxialForceCmd := 1.8; (* Hydraulic contact pressure [bar] *)
                IF (rPelletCutter_ActSpeed >= 1400.0) AND (tPhaseDwellTime >= T#10000ms) THEN
                    bDiverterValve_PelletizePos := TRUE; (* Switch diverter from Purge to Die Face *)
                END_IF;
                (* Normal continuous steady production dwell *)
                IF (bCmdPurgeEnable) THEN
                    iCompoundingPhase := 11; (* Transition Dosing Flush *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            11: (* Phase 11: Transition Dosing Flush *)
                rFeeder2_DosingRateCmd := 0.0; (* Cut glass fiber *)
                rFeeder3_DosingRateCmd := 0.0; (* Cut liquid peroxide *)
                rFeeder4_DosingRateCmd := 0.0; (* Cut modifier *)
                rFeeder1_DosingRateCmd := 400.0; (* Flush pure base resin *)
                IF (tPhaseDwellTime >= T#60000ms) THEN
                    iCompoundingPhase := 12; (* Advance to Die Purge & Cool-Down *)
                    tPhaseDwellTime := T#0ms;
                END_IF;

            12: (* Phase 12: Die Purge & Controlled Cool-Down *)
                bDiverterValve_PelletizePos := FALSE; (* Retract diverter to purge chute *)
                rFeeder1_DosingRateCmd := 0.0; (* Stop feeding *)
                rMainScrew_SpeedCmd := 80.0;   (* Screw crawl to empty barrel *)
                rVacuumValve_Cmd := 0.0;
                bVacuumPump_RunCmd := FALSE;
                IF (tPhaseDwellTime >= T#45000ms) THEN
                    iPackML_State := 11; (* COMPLETING *)
                    tStateDwellTime := T#0ms;
                END_IF;
        END_CASE;

    4: (* SUSPENDING *)
        sStateDescription := 'SUSPENDING';
        bFeederMaster_RunCmd := FALSE;
        rMainScrew_SpeedCmd := 60.0; (* Crawl speed *)
        rGearPump_SpeedCmd := 10.0;
        IF (tStateDwellTime >= T#3000ms) THEN
            iPackML_State := 5; (* SUSPENDED *)
            tStateDwellTime := T#0ms;
        END_IF;

    5: (* SUSPENDED *)
        sStateDescription := 'SUSPENDED';
        bStateSuspended := TRUE;
        IF (bCmdResume) THEN
            iPackML_State := 6; (* UNSUSPENDING *)
            tStateDwellTime := T#0ms;
        END_IF;

    6: (* UNSUSPENDING *)
        sStateDescription := 'UNSUSPENDING';
        bFeederMaster_RunCmd := TRUE;
        IF (tStateDwellTime >= T#3000ms) THEN
            iPackML_State := 10; (* Return to EXECUTE *)
            tStateDwellTime := T#0ms;
        END_IF;

    7: (* HOLDING *)
        sStateDescription := 'HOLDING';
        rMainScrew_SpeedCmd := 30.0;
        bFeederMaster_RunCmd := FALSE;
        IF (tStateDwellTime >= T#2000ms) THEN
            iPackML_State := 8; (* HELD *)
            tStateDwellTime := T#0ms;
        END_IF;

    8: (* HELD *)
        sStateDescription := 'HELD';
        bStateHeld := TRUE;
        IF (bCmdResume) THEN
            iPackML_State := 9; (* UNHOLDING *)
            tStateDwellTime := T#0ms;
        END_IF;

    9: (* UNHOLDING *)
        sStateDescription := 'UNHOLDING';
        IF (tStateDwellTime >= T#2000ms) THEN
            iPackML_State := 10; (* EXECUTE *)
            tStateDwellTime := T#0ms;
        END_IF;

    11: (* COMPLETING *)
        sStateDescription := 'COMPLETING';
        bMainDrive_RunCmd := FALSE;
        rMainScrew_SpeedCmd := 0.0;
        bGearPump_RunCmd := FALSE;
        rGearPump_SpeedCmd := 0.0;
        bPelletWaterPump_RunCmd := FALSE;
        bDryer_RunCmd := FALSE;
        IF (tStateDwellTime >= T#5000ms) THEN
            iPackML_State := 12; (* COMPLETE *)
            tStateDwellTime := T#0ms;
        END_IF;

    12: (* COMPLETE *)
        sStateDescription := 'COMPLETE';
        IF (bCmdReset) THEN
            iPackML_State := 17; (* RESETTING *)
            tStateDwellTime := T#0ms;
        END_IF;

    13: (* ABORTING *)
        sStateDescription := 'ABORTING';
        bMainDrive_RunCmd := FALSE;
        rMainScrew_SpeedCmd := 0.0;
        bFeederMaster_RunCmd := FALSE;
        bVacuumPump_RunCmd := FALSE;
        rVacuumValve_Cmd := 0.0;
        bGearPump_RunCmd := FALSE;
        rGearPump_SpeedCmd := 0.0;
        bDiverterValve_PelletizePos := FALSE;
        bDriveSTO_TripCmd := TRUE; (* Assert hardware STO *)
        IF (tStateDwellTime >= T#1000ms) THEN
            iPackML_State := 14; (* ABORTED *)
            tStateDwellTime := T#0ms;
        END_IF;

    14: (* ABORTED *)
        sStateDescription := 'ABORTED';
        bStateAborted := TRUE;
        IF (bCmdReset AND NOT bSafetyTripped) THEN
            iPackML_State := 15; (* CLEARING *)
            tStateDwellTime := T#0ms;
        END_IF;

    15: (* CLEARING *)
        sStateDescription := 'CLEARING';
        bDriveSTO_TripCmd := FALSE;
        bSafetyTripped := FALSE;
        IF (tStateDwellTime >= T#3000ms) THEN
            iPackML_State := 1; (* STOPPED *)
            tStateDwellTime := T#0ms;
        END_IF;

    16: (* STOPPING *)
        sStateDescription := 'STOPPING';
        bMainDrive_RunCmd := FALSE;
        rMainScrew_SpeedCmd := 0.0;
        bFeederMaster_RunCmd := FALSE;
        IF (tStateDwellTime >= T#2000ms) THEN
            iPackML_State := 1; (* STOPPED *)
            tStateDwellTime := T#0ms;
        END_IF;
END_CASE;

(* ========================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX                                   *)
(* HIGH-HIGH (HH), HIGH (H), LOW (L), LOW-LOW (LL) WITH DEADBAND HYSTERESIS & DEBOUNCE     *)
(* ========================================================================================= *)

bGroupFaultActive := FALSE;
bHighPriorityAlarmActive := FALSE;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: DIE HEAD MELT PRESSURE [bar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rTMR_MeltPressDie_VotedVal >= rALM_DiePress_HH_Limit) THEN
    tALM_DiePress_DebounceHH := tALM_DiePress_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_DiePress_DebounceHH >= T#200ms) THEN
        bALM_DiePress_ActiveHH := TRUE;
        bALM_DiePress_AckHH := FALSE;
    END_IF;
ELSIF (rTMR_MeltPressDie_VotedVal <= (rALM_DiePress_HH_Limit - rALM_DiePress_Deadband)) THEN
    tALM_DiePress_DebounceHH := T#0ms;
    bALM_DiePress_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rTMR_MeltPressDie_VotedVal >= rALM_DiePress_H_Limit) AND (rTMR_MeltPressDie_VotedVal < rALM_DiePress_HH_Limit) THEN
    tALM_DiePress_DebounceH := tALM_DiePress_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_DiePress_DebounceH >= T#500ms) THEN
        bALM_DiePress_ActiveH := TRUE;
        bALM_DiePress_AckH := FALSE;
    END_IF;
ELSIF (rTMR_MeltPressDie_VotedVal <= (rALM_DiePress_H_Limit - rALM_DiePress_Deadband)) THEN
    tALM_DiePress_DebounceH := T#0ms;
    bALM_DiePress_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rTMR_MeltPressDie_VotedVal <= rALM_DiePress_L_Limit) AND (rTMR_MeltPressDie_VotedVal > rALM_DiePress_LL_Limit) THEN
    tALM_DiePress_DebounceL := tALM_DiePress_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_DiePress_DebounceL >= T#500ms) THEN
        bALM_DiePress_ActiveL := TRUE;
        bALM_DiePress_AckL := FALSE;
    END_IF;
ELSIF (rTMR_MeltPressDie_VotedVal >= (rALM_DiePress_L_Limit + rALM_DiePress_Deadband)) THEN
    tALM_DiePress_DebounceL := T#0ms;
    bALM_DiePress_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rTMR_MeltPressDie_VotedVal <= rALM_DiePress_LL_Limit) THEN
    tALM_DiePress_DebounceLL := tALM_DiePress_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_DiePress_DebounceLL >= T#200ms) THEN
        bALM_DiePress_ActiveLL := TRUE;
        bALM_DiePress_AckLL := FALSE;
    END_IF;
ELSIF (rTMR_MeltPressDie_VotedVal >= (rALM_DiePress_LL_Limit + rALM_DiePress_Deadband)) THEN
    tALM_DiePress_DebounceLL := T#0ms;
    bALM_DiePress_ActiveLL := FALSE;
END_IF;

IF bALM_DiePress_ActiveHH OR bALM_DiePress_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_DiePress_ActiveH OR bALM_DiePress_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: GEAR PUMP SUCTION MELT PRESSURE [bar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rTMR_MeltPressSuct_VotedVal >= rALM_SuctPress_HH_Limit) THEN
    tALM_SuctPress_DebounceHH := tALM_SuctPress_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_SuctPress_DebounceHH >= T#200ms) THEN
        bALM_SuctPress_ActiveHH := TRUE;
        bALM_SuctPress_AckHH := FALSE;
    END_IF;
ELSIF (rTMR_MeltPressSuct_VotedVal <= (rALM_SuctPress_HH_Limit - rALM_SuctPress_Deadband)) THEN
    tALM_SuctPress_DebounceHH := T#0ms;
    bALM_SuctPress_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rTMR_MeltPressSuct_VotedVal >= rALM_SuctPress_H_Limit) AND (rTMR_MeltPressSuct_VotedVal < rALM_SuctPress_HH_Limit) THEN
    tALM_SuctPress_DebounceH := tALM_SuctPress_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_SuctPress_DebounceH >= T#500ms) THEN
        bALM_SuctPress_ActiveH := TRUE;
        bALM_SuctPress_AckH := FALSE;
    END_IF;
ELSIF (rTMR_MeltPressSuct_VotedVal <= (rALM_SuctPress_H_Limit - rALM_SuctPress_Deadband)) THEN
    tALM_SuctPress_DebounceH := T#0ms;
    bALM_SuctPress_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rTMR_MeltPressSuct_VotedVal <= rALM_SuctPress_L_Limit) AND (rTMR_MeltPressSuct_VotedVal > rALM_SuctPress_LL_Limit) THEN
    tALM_SuctPress_DebounceL := tALM_SuctPress_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_SuctPress_DebounceL >= T#500ms) THEN
        bALM_SuctPress_ActiveL := TRUE;
        bALM_SuctPress_AckL := FALSE;
    END_IF;
ELSIF (rTMR_MeltPressSuct_VotedVal >= (rALM_SuctPress_L_Limit + rALM_SuctPress_Deadband)) THEN
    tALM_SuctPress_DebounceL := T#0ms;
    bALM_SuctPress_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rTMR_MeltPressSuct_VotedVal <= rALM_SuctPress_LL_Limit) THEN
    tALM_SuctPress_DebounceLL := tALM_SuctPress_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_SuctPress_DebounceLL >= T#200ms) THEN
        bALM_SuctPress_ActiveLL := TRUE;
        bALM_SuctPress_AckLL := FALSE;
    END_IF;
ELSIF (rTMR_MeltPressSuct_VotedVal >= (rALM_SuctPress_LL_Limit + rALM_SuctPress_Deadband)) THEN
    tALM_SuctPress_DebounceLL := T#0ms;
    bALM_SuctPress_ActiveLL := FALSE;
END_IF;

IF bALM_SuctPress_ActiveHH OR bALM_SuctPress_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_SuctPress_ActiveH OR bALM_SuctPress_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: BARREL ZONE 8 MELT TEMPERATURE [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rTMR_MeltTempZ8_VotedVal >= rALM_MeltTempZ8_HH_Limit) THEN
    tALM_MeltTempZ8_DebounceHH := tALM_MeltTempZ8_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_MeltTempZ8_DebounceHH >= T#500ms) THEN
        bALM_MeltTempZ8_ActiveHH := TRUE;
        bALM_MeltTempZ8_AckHH := FALSE;
    END_IF;
ELSIF (rTMR_MeltTempZ8_VotedVal <= (rALM_MeltTempZ8_HH_Limit - rALM_MeltTempZ8_Deadband)) THEN
    tALM_MeltTempZ8_DebounceHH := T#0ms;
    bALM_MeltTempZ8_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rTMR_MeltTempZ8_VotedVal >= rALM_MeltTempZ8_H_Limit) AND (rTMR_MeltTempZ8_VotedVal < rALM_MeltTempZ8_HH_Limit) THEN
    tALM_MeltTempZ8_DebounceH := tALM_MeltTempZ8_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_MeltTempZ8_DebounceH >= T#1000ms) THEN
        bALM_MeltTempZ8_ActiveH := TRUE;
        bALM_MeltTempZ8_AckH := FALSE;
    END_IF;
ELSIF (rTMR_MeltTempZ8_VotedVal <= (rALM_MeltTempZ8_H_Limit - rALM_MeltTempZ8_Deadband)) THEN
    tALM_MeltTempZ8_DebounceH := T#0ms;
    bALM_MeltTempZ8_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rTMR_MeltTempZ8_VotedVal <= rALM_MeltTempZ8_L_Limit) AND (rTMR_MeltTempZ8_VotedVal > rALM_MeltTempZ8_LL_Limit) THEN
    tALM_MeltTempZ8_DebounceL := tALM_MeltTempZ8_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_MeltTempZ8_DebounceL >= T#1000ms) THEN
        bALM_MeltTempZ8_ActiveL := TRUE;
        bALM_MeltTempZ8_AckL := FALSE;
    END_IF;
ELSIF (rTMR_MeltTempZ8_VotedVal >= (rALM_MeltTempZ8_L_Limit + rALM_MeltTempZ8_Deadband)) THEN
    tALM_MeltTempZ8_DebounceL := T#0ms;
    bALM_MeltTempZ8_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rTMR_MeltTempZ8_VotedVal <= rALM_MeltTempZ8_LL_Limit) THEN
    tALM_MeltTempZ8_DebounceLL := tALM_MeltTempZ8_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_MeltTempZ8_DebounceLL >= T#500ms) THEN
        bALM_MeltTempZ8_ActiveLL := TRUE;
        bALM_MeltTempZ8_AckLL := FALSE;
    END_IF;
ELSIF (rTMR_MeltTempZ8_VotedVal >= (rALM_MeltTempZ8_LL_Limit + rALM_MeltTempZ8_Deadband)) THEN
    tALM_MeltTempZ8_DebounceLL := T#0ms;
    bALM_MeltTempZ8_ActiveLL := FALSE;
END_IF;

IF bALM_MeltTempZ8_ActiveHH OR bALM_MeltTempZ8_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_MeltTempZ8_ActiveH OR bALM_MeltTempZ8_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: DIE ADAPTER HEATER TEMPERATURE [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rBarrelZ12_ActTemp >= rALM_DieAdapterTemp_HH_Limit) THEN
    tALM_DieAdapterTemp_DebounceHH := tALM_DieAdapterTemp_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_DieAdapterTemp_DebounceHH >= T#500ms) THEN
        bALM_DieAdapterTemp_ActiveHH := TRUE;
        bALM_DieAdapterTemp_AckHH := FALSE;
    END_IF;
ELSIF (rBarrelZ12_ActTemp <= (rALM_DieAdapterTemp_HH_Limit - rALM_DieAdapterTemp_Deadband)) THEN
    tALM_DieAdapterTemp_DebounceHH := T#0ms;
    bALM_DieAdapterTemp_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rBarrelZ12_ActTemp >= rALM_DieAdapterTemp_H_Limit) AND (rBarrelZ12_ActTemp < rALM_DieAdapterTemp_HH_Limit) THEN
    tALM_DieAdapterTemp_DebounceH := tALM_DieAdapterTemp_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_DieAdapterTemp_DebounceH >= T#1000ms) THEN
        bALM_DieAdapterTemp_ActiveH := TRUE;
        bALM_DieAdapterTemp_AckH := FALSE;
    END_IF;
ELSIF (rBarrelZ12_ActTemp <= (rALM_DieAdapterTemp_H_Limit - rALM_DieAdapterTemp_Deadband)) THEN
    tALM_DieAdapterTemp_DebounceH := T#0ms;
    bALM_DieAdapterTemp_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rBarrelZ12_ActTemp <= rALM_DieAdapterTemp_L_Limit) AND (rBarrelZ12_ActTemp > rALM_DieAdapterTemp_LL_Limit) THEN
    tALM_DieAdapterTemp_DebounceL := tALM_DieAdapterTemp_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_DieAdapterTemp_DebounceL >= T#1000ms) THEN
        bALM_DieAdapterTemp_ActiveL := TRUE;
        bALM_DieAdapterTemp_AckL := FALSE;
    END_IF;
ELSIF (rBarrelZ12_ActTemp >= (rALM_DieAdapterTemp_L_Limit + rALM_DieAdapterTemp_Deadband)) THEN
    tALM_DieAdapterTemp_DebounceL := T#0ms;
    bALM_DieAdapterTemp_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rBarrelZ12_ActTemp <= rALM_DieAdapterTemp_LL_Limit) THEN
    tALM_DieAdapterTemp_DebounceLL := tALM_DieAdapterTemp_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_DieAdapterTemp_DebounceLL >= T#500ms) THEN
        bALM_DieAdapterTemp_ActiveLL := TRUE;
        bALM_DieAdapterTemp_AckLL := FALSE;
    END_IF;
ELSIF (rBarrelZ12_ActTemp >= (rALM_DieAdapterTemp_LL_Limit + rALM_DieAdapterTemp_Deadband)) THEN
    tALM_DieAdapterTemp_DebounceLL := T#0ms;
    bALM_DieAdapterTemp_ActiveLL := FALSE;
END_IF;

IF bALM_DieAdapterTemp_ActiveHH OR bALM_DieAdapterTemp_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_DieAdapterTemp_ActiveH OR bALM_DieAdapterTemp_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: MAIN MOTOR TORQUE ESTIMATION [Nm] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rTMR_MotorTorque_VotedVal >= rALM_MotorTorque_HH_Limit) THEN
    tALM_MotorTorque_DebounceHH := tALM_MotorTorque_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_MotorTorque_DebounceHH >= T#150ms) THEN
        bALM_MotorTorque_ActiveHH := TRUE;
        bALM_MotorTorque_AckHH := FALSE;
    END_IF;
ELSIF (rTMR_MotorTorque_VotedVal <= (rALM_MotorTorque_HH_Limit - rALM_MotorTorque_Deadband)) THEN
    tALM_MotorTorque_DebounceHH := T#0ms;
    bALM_MotorTorque_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rTMR_MotorTorque_VotedVal >= rALM_MotorTorque_H_Limit) AND (rTMR_MotorTorque_VotedVal < rALM_MotorTorque_HH_Limit) THEN
    tALM_MotorTorque_DebounceH := tALM_MotorTorque_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_MotorTorque_DebounceH >= T#400ms) THEN
        bALM_MotorTorque_ActiveH := TRUE;
        bALM_MotorTorque_AckH := FALSE;
    END_IF;
ELSIF (rTMR_MotorTorque_VotedVal <= (rALM_MotorTorque_H_Limit - rALM_MotorTorque_Deadband)) THEN
    tALM_MotorTorque_DebounceH := T#0ms;
    bALM_MotorTorque_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rTMR_MotorTorque_VotedVal <= rALM_MotorTorque_L_Limit) AND (rTMR_MotorTorque_VotedVal > rALM_MotorTorque_LL_Limit) THEN
    tALM_MotorTorque_DebounceL := tALM_MotorTorque_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_MotorTorque_DebounceL >= T#400ms) THEN
        bALM_MotorTorque_ActiveL := TRUE;
        bALM_MotorTorque_AckL := FALSE;
    END_IF;
ELSIF (rTMR_MotorTorque_VotedVal >= (rALM_MotorTorque_L_Limit + rALM_MotorTorque_Deadband)) THEN
    tALM_MotorTorque_DebounceL := T#0ms;
    bALM_MotorTorque_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rTMR_MotorTorque_VotedVal <= rALM_MotorTorque_LL_Limit) THEN
    tALM_MotorTorque_DebounceLL := tALM_MotorTorque_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_MotorTorque_DebounceLL >= T#150ms) THEN
        bALM_MotorTorque_ActiveLL := TRUE;
        bALM_MotorTorque_AckLL := FALSE;
    END_IF;
ELSIF (rTMR_MotorTorque_VotedVal >= (rALM_MotorTorque_LL_Limit + rALM_MotorTorque_Deadband)) THEN
    tALM_MotorTorque_DebounceLL := T#0ms;
    bALM_MotorTorque_ActiveLL := FALSE;
END_IF;

IF bALM_MotorTorque_ActiveHH OR bALM_MotorTorque_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_MotorTorque_ActiveH OR bALM_MotorTorque_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: SCREW SPEED DEVIATION [rpm] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) >= rALM_ScrewSpeedDev_HH_Limit) THEN
    tALM_ScrewSpeedDev_DebounceHH := tALM_ScrewSpeedDev_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ScrewSpeedDev_DebounceHH >= T#300ms) THEN
        bALM_ScrewSpeedDev_ActiveHH := TRUE;
        bALM_ScrewSpeedDev_AckHH := FALSE;
    END_IF;
ELSIF (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) <= (rALM_ScrewSpeedDev_HH_Limit - rALM_ScrewSpeedDev_Deadband)) THEN
    tALM_ScrewSpeedDev_DebounceHH := T#0ms;
    bALM_ScrewSpeedDev_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) >= rALM_ScrewSpeedDev_H_Limit) AND (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) < rALM_ScrewSpeedDev_HH_Limit) THEN
    tALM_ScrewSpeedDev_DebounceH := tALM_ScrewSpeedDev_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ScrewSpeedDev_DebounceH >= T#800ms) THEN
        bALM_ScrewSpeedDev_ActiveH := TRUE;
        bALM_ScrewSpeedDev_AckH := FALSE;
    END_IF;
ELSIF (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) <= (rALM_ScrewSpeedDev_H_Limit - rALM_ScrewSpeedDev_Deadband)) THEN
    tALM_ScrewSpeedDev_DebounceH := T#0ms;
    bALM_ScrewSpeedDev_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) <= rALM_ScrewSpeedDev_L_Limit) AND (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) > rALM_ScrewSpeedDev_LL_Limit) THEN
    tALM_ScrewSpeedDev_DebounceL := tALM_ScrewSpeedDev_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ScrewSpeedDev_DebounceL >= T#800ms) THEN
        bALM_ScrewSpeedDev_ActiveL := TRUE;
        bALM_ScrewSpeedDev_AckL := FALSE;
    END_IF;
ELSIF (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) >= (rALM_ScrewSpeedDev_L_Limit + rALM_ScrewSpeedDev_Deadband)) THEN
    tALM_ScrewSpeedDev_DebounceL := T#0ms;
    bALM_ScrewSpeedDev_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) <= rALM_ScrewSpeedDev_LL_Limit) THEN
    tALM_ScrewSpeedDev_DebounceLL := tALM_ScrewSpeedDev_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ScrewSpeedDev_DebounceLL >= T#300ms) THEN
        bALM_ScrewSpeedDev_ActiveLL := TRUE;
        bALM_ScrewSpeedDev_AckLL := FALSE;
    END_IF;
ELSIF (ABS(rMainScrew_ActSpeed - rMainScrew_SpeedCmd) >= (rALM_ScrewSpeedDev_LL_Limit + rALM_ScrewSpeedDev_Deadband)) THEN
    tALM_ScrewSpeedDev_DebounceLL := T#0ms;
    bALM_ScrewSpeedDev_ActiveLL := FALSE;
END_IF;

IF bALM_ScrewSpeedDev_ActiveHH OR bALM_ScrewSpeedDev_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_ScrewSpeedDev_ActiveH OR bALM_ScrewSpeedDev_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: VACUUM VENT HEADER PRESSURE [mbar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rTMR_VacuumPress_VotedVal >= rALM_VacuumPress_HH_Limit) THEN
    tALM_VacuumPress_DebounceHH := tALM_VacuumPress_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_VacuumPress_DebounceHH >= T#500ms) THEN
        bALM_VacuumPress_ActiveHH := TRUE;
        bALM_VacuumPress_AckHH := FALSE;
    END_IF;
ELSIF (rTMR_VacuumPress_VotedVal <= (rALM_VacuumPress_HH_Limit - rALM_VacuumPress_Deadband)) THEN
    tALM_VacuumPress_DebounceHH := T#0ms;
    bALM_VacuumPress_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rTMR_VacuumPress_VotedVal >= rALM_VacuumPress_H_Limit) AND (rTMR_VacuumPress_VotedVal < rALM_VacuumPress_HH_Limit) THEN
    tALM_VacuumPress_DebounceH := tALM_VacuumPress_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_VacuumPress_DebounceH >= T#1000ms) THEN
        bALM_VacuumPress_ActiveH := TRUE;
        bALM_VacuumPress_AckH := FALSE;
    END_IF;
ELSIF (rTMR_VacuumPress_VotedVal <= (rALM_VacuumPress_H_Limit - rALM_VacuumPress_Deadband)) THEN
    tALM_VacuumPress_DebounceH := T#0ms;
    bALM_VacuumPress_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rTMR_VacuumPress_VotedVal <= rALM_VacuumPress_L_Limit) AND (rTMR_VacuumPress_VotedVal > rALM_VacuumPress_LL_Limit) THEN
    tALM_VacuumPress_DebounceL := tALM_VacuumPress_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_VacuumPress_DebounceL >= T#1000ms) THEN
        bALM_VacuumPress_ActiveL := TRUE;
        bALM_VacuumPress_AckL := FALSE;
    END_IF;
ELSIF (rTMR_VacuumPress_VotedVal >= (rALM_VacuumPress_L_Limit + rALM_VacuumPress_Deadband)) THEN
    tALM_VacuumPress_DebounceL := T#0ms;
    bALM_VacuumPress_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rTMR_VacuumPress_VotedVal <= rALM_VacuumPress_LL_Limit) THEN
    tALM_VacuumPress_DebounceLL := tALM_VacuumPress_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_VacuumPress_DebounceLL >= T#500ms) THEN
        bALM_VacuumPress_ActiveLL := TRUE;
        bALM_VacuumPress_AckLL := FALSE;
    END_IF;
ELSIF (rTMR_VacuumPress_VotedVal >= (rALM_VacuumPress_LL_Limit + rALM_VacuumPress_Deadband)) THEN
    tALM_VacuumPress_DebounceLL := T#0ms;
    bALM_VacuumPress_ActiveLL := FALSE;
END_IF;

IF bALM_VacuumPress_ActiveHH OR bALM_VacuumPress_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_VacuumPress_ActiveH OR bALM_VacuumPress_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: FEEDER 1 RESIN DOSING ERROR [kg/h] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) >= rALM_Feed1RateDev_HH_Limit) THEN
    tALM_Feed1RateDev_DebounceHH := tALM_Feed1RateDev_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed1RateDev_DebounceHH >= T#400ms) THEN
        bALM_Feed1RateDev_ActiveHH := TRUE;
        bALM_Feed1RateDev_AckHH := FALSE;
    END_IF;
ELSIF (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) <= (rALM_Feed1RateDev_HH_Limit - rALM_Feed1RateDev_Deadband)) THEN
    tALM_Feed1RateDev_DebounceHH := T#0ms;
    bALM_Feed1RateDev_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) >= rALM_Feed1RateDev_H_Limit) AND (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) < rALM_Feed1RateDev_HH_Limit) THEN
    tALM_Feed1RateDev_DebounceH := tALM_Feed1RateDev_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed1RateDev_DebounceH >= T#800ms) THEN
        bALM_Feed1RateDev_ActiveH := TRUE;
        bALM_Feed1RateDev_AckH := FALSE;
    END_IF;
ELSIF (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) <= (rALM_Feed1RateDev_H_Limit - rALM_Feed1RateDev_Deadband)) THEN
    tALM_Feed1RateDev_DebounceH := T#0ms;
    bALM_Feed1RateDev_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) <= rALM_Feed1RateDev_L_Limit) AND (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) > rALM_Feed1RateDev_LL_Limit) THEN
    tALM_Feed1RateDev_DebounceL := tALM_Feed1RateDev_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed1RateDev_DebounceL >= T#800ms) THEN
        bALM_Feed1RateDev_ActiveL := TRUE;
        bALM_Feed1RateDev_AckL := FALSE;
    END_IF;
ELSIF (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) >= (rALM_Feed1RateDev_L_Limit + rALM_Feed1RateDev_Deadband)) THEN
    tALM_Feed1RateDev_DebounceL := T#0ms;
    bALM_Feed1RateDev_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) <= rALM_Feed1RateDev_LL_Limit) THEN
    tALM_Feed1RateDev_DebounceLL := tALM_Feed1RateDev_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed1RateDev_DebounceLL >= T#400ms) THEN
        bALM_Feed1RateDev_ActiveLL := TRUE;
        bALM_Feed1RateDev_AckLL := FALSE;
    END_IF;
ELSIF (ABS(rFeeder1_ScrewSpeedFeedback - rFeeder1_DosingRateCmd) >= (rALM_Feed1RateDev_LL_Limit + rALM_Feed1RateDev_Deadband)) THEN
    tALM_Feed1RateDev_DebounceLL := T#0ms;
    bALM_Feed1RateDev_ActiveLL := FALSE;
END_IF;

IF bALM_Feed1RateDev_ActiveHH OR bALM_Feed1RateDev_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_Feed1RateDev_ActiveH OR bALM_Feed1RateDev_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: FEEDER 2 GLASS FIBER ERROR [kg/h] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) >= rALM_Feed2RateDev_HH_Limit) THEN
    tALM_Feed2RateDev_DebounceHH := tALM_Feed2RateDev_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed2RateDev_DebounceHH >= T#400ms) THEN
        bALM_Feed2RateDev_ActiveHH := TRUE;
        bALM_Feed2RateDev_AckHH := FALSE;
    END_IF;
ELSIF (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) <= (rALM_Feed2RateDev_HH_Limit - rALM_Feed2RateDev_Deadband)) THEN
    tALM_Feed2RateDev_DebounceHH := T#0ms;
    bALM_Feed2RateDev_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) >= rALM_Feed2RateDev_H_Limit) AND (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) < rALM_Feed2RateDev_HH_Limit) THEN
    tALM_Feed2RateDev_DebounceH := tALM_Feed2RateDev_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed2RateDev_DebounceH >= T#800ms) THEN
        bALM_Feed2RateDev_ActiveH := TRUE;
        bALM_Feed2RateDev_AckH := FALSE;
    END_IF;
ELSIF (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) <= (rALM_Feed2RateDev_H_Limit - rALM_Feed2RateDev_Deadband)) THEN
    tALM_Feed2RateDev_DebounceH := T#0ms;
    bALM_Feed2RateDev_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) <= rALM_Feed2RateDev_L_Limit) AND (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) > rALM_Feed2RateDev_LL_Limit) THEN
    tALM_Feed2RateDev_DebounceL := tALM_Feed2RateDev_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed2RateDev_DebounceL >= T#800ms) THEN
        bALM_Feed2RateDev_ActiveL := TRUE;
        bALM_Feed2RateDev_AckL := FALSE;
    END_IF;
ELSIF (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) >= (rALM_Feed2RateDev_L_Limit + rALM_Feed2RateDev_Deadband)) THEN
    tALM_Feed2RateDev_DebounceL := T#0ms;
    bALM_Feed2RateDev_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) <= rALM_Feed2RateDev_LL_Limit) THEN
    tALM_Feed2RateDev_DebounceLL := tALM_Feed2RateDev_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed2RateDev_DebounceLL >= T#400ms) THEN
        bALM_Feed2RateDev_ActiveLL := TRUE;
        bALM_Feed2RateDev_AckLL := FALSE;
    END_IF;
ELSIF (ABS(rFeeder2_ScrewSpeedFeedback - rFeeder2_DosingRateCmd) >= (rALM_Feed2RateDev_LL_Limit + rALM_Feed2RateDev_Deadband)) THEN
    tALM_Feed2RateDev_DebounceLL := T#0ms;
    bALM_Feed2RateDev_ActiveLL := FALSE;
END_IF;

IF bALM_Feed2RateDev_ActiveHH OR bALM_Feed2RateDev_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_Feed2RateDev_ActiveH OR bALM_Feed2RateDev_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: FEEDER 3 LIQUID ADDITIVE ERROR [kg/h] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) >= rALM_Feed3RateDev_HH_Limit) THEN
    tALM_Feed3RateDev_DebounceHH := tALM_Feed3RateDev_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed3RateDev_DebounceHH >= T#400ms) THEN
        bALM_Feed3RateDev_ActiveHH := TRUE;
        bALM_Feed3RateDev_AckHH := FALSE;
    END_IF;
ELSIF (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) <= (rALM_Feed3RateDev_HH_Limit - rALM_Feed3RateDev_Deadband)) THEN
    tALM_Feed3RateDev_DebounceHH := T#0ms;
    bALM_Feed3RateDev_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) >= rALM_Feed3RateDev_H_Limit) AND (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) < rALM_Feed3RateDev_HH_Limit) THEN
    tALM_Feed3RateDev_DebounceH := tALM_Feed3RateDev_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed3RateDev_DebounceH >= T#800ms) THEN
        bALM_Feed3RateDev_ActiveH := TRUE;
        bALM_Feed3RateDev_AckH := FALSE;
    END_IF;
ELSIF (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) <= (rALM_Feed3RateDev_H_Limit - rALM_Feed3RateDev_Deadband)) THEN
    tALM_Feed3RateDev_DebounceH := T#0ms;
    bALM_Feed3RateDev_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) <= rALM_Feed3RateDev_L_Limit) AND (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) > rALM_Feed3RateDev_LL_Limit) THEN
    tALM_Feed3RateDev_DebounceL := tALM_Feed3RateDev_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed3RateDev_DebounceL >= T#800ms) THEN
        bALM_Feed3RateDev_ActiveL := TRUE;
        bALM_Feed3RateDev_AckL := FALSE;
    END_IF;
ELSIF (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) >= (rALM_Feed3RateDev_L_Limit + rALM_Feed3RateDev_Deadband)) THEN
    tALM_Feed3RateDev_DebounceL := T#0ms;
    bALM_Feed3RateDev_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) <= rALM_Feed3RateDev_LL_Limit) THEN
    tALM_Feed3RateDev_DebounceLL := tALM_Feed3RateDev_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_Feed3RateDev_DebounceLL >= T#400ms) THEN
        bALM_Feed3RateDev_ActiveLL := TRUE;
        bALM_Feed3RateDev_AckLL := FALSE;
    END_IF;
ELSIF (ABS(rFeeder3_PumpSpeedFeedback - rFeeder3_DosingRateCmd) >= (rALM_Feed3RateDev_LL_Limit + rALM_Feed3RateDev_Deadband)) THEN
    tALM_Feed3RateDev_DebounceLL := T#0ms;
    bALM_Feed3RateDev_ActiveLL := FALSE;
END_IF;

IF bALM_Feed3RateDev_ActiveHH OR bALM_Feed3RateDev_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_Feed3RateDev_ActiveH OR bALM_Feed3RateDev_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: FEED THROAT WATER TEMPERATURE [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rFeedThroat_WaterTemp >= rALM_ThroatWaterTemp_HH_Limit) THEN
    tALM_ThroatWaterTemp_DebounceHH := tALM_ThroatWaterTemp_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ThroatWaterTemp_DebounceHH >= T#300ms) THEN
        bALM_ThroatWaterTemp_ActiveHH := TRUE;
        bALM_ThroatWaterTemp_AckHH := FALSE;
    END_IF;
ELSIF (rFeedThroat_WaterTemp <= (rALM_ThroatWaterTemp_HH_Limit - rALM_ThroatWaterTemp_Deadband)) THEN
    tALM_ThroatWaterTemp_DebounceHH := T#0ms;
    bALM_ThroatWaterTemp_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rFeedThroat_WaterTemp >= rALM_ThroatWaterTemp_H_Limit) AND (rFeedThroat_WaterTemp < rALM_ThroatWaterTemp_HH_Limit) THEN
    tALM_ThroatWaterTemp_DebounceH := tALM_ThroatWaterTemp_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ThroatWaterTemp_DebounceH >= T#600ms) THEN
        bALM_ThroatWaterTemp_ActiveH := TRUE;
        bALM_ThroatWaterTemp_AckH := FALSE;
    END_IF;
ELSIF (rFeedThroat_WaterTemp <= (rALM_ThroatWaterTemp_H_Limit - rALM_ThroatWaterTemp_Deadband)) THEN
    tALM_ThroatWaterTemp_DebounceH := T#0ms;
    bALM_ThroatWaterTemp_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rFeedThroat_WaterTemp <= rALM_ThroatWaterTemp_L_Limit) AND (rFeedThroat_WaterTemp > rALM_ThroatWaterTemp_LL_Limit) THEN
    tALM_ThroatWaterTemp_DebounceL := tALM_ThroatWaterTemp_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ThroatWaterTemp_DebounceL >= T#600ms) THEN
        bALM_ThroatWaterTemp_ActiveL := TRUE;
        bALM_ThroatWaterTemp_AckL := FALSE;
    END_IF;
ELSIF (rFeedThroat_WaterTemp >= (rALM_ThroatWaterTemp_L_Limit + rALM_ThroatWaterTemp_Deadband)) THEN
    tALM_ThroatWaterTemp_DebounceL := T#0ms;
    bALM_ThroatWaterTemp_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rFeedThroat_WaterTemp <= rALM_ThroatWaterTemp_LL_Limit) THEN
    tALM_ThroatWaterTemp_DebounceLL := tALM_ThroatWaterTemp_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ThroatWaterTemp_DebounceLL >= T#300ms) THEN
        bALM_ThroatWaterTemp_ActiveLL := TRUE;
        bALM_ThroatWaterTemp_AckLL := FALSE;
    END_IF;
ELSIF (rFeedThroat_WaterTemp >= (rALM_ThroatWaterTemp_LL_Limit + rALM_ThroatWaterTemp_Deadband)) THEN
    tALM_ThroatWaterTemp_DebounceLL := T#0ms;
    bALM_ThroatWaterTemp_ActiveLL := FALSE;
END_IF;

IF bALM_ThroatWaterTemp_ActiveHH OR bALM_ThroatWaterTemp_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_ThroatWaterTemp_ActiveH OR bALM_ThroatWaterTemp_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: FEED THROAT COOLING FLOW [l/min] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rFeedThroat_WaterFlow >= rALM_ThroatWaterFlow_HH_Limit) THEN
    tALM_ThroatWaterFlow_DebounceHH := tALM_ThroatWaterFlow_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ThroatWaterFlow_DebounceHH >= T#250ms) THEN
        bALM_ThroatWaterFlow_ActiveHH := TRUE;
        bALM_ThroatWaterFlow_AckHH := FALSE;
    END_IF;
ELSIF (rFeedThroat_WaterFlow <= (rALM_ThroatWaterFlow_HH_Limit - rALM_ThroatWaterFlow_Deadband)) THEN
    tALM_ThroatWaterFlow_DebounceHH := T#0ms;
    bALM_ThroatWaterFlow_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rFeedThroat_WaterFlow >= rALM_ThroatWaterFlow_H_Limit) AND (rFeedThroat_WaterFlow < rALM_ThroatWaterFlow_HH_Limit) THEN
    tALM_ThroatWaterFlow_DebounceH := tALM_ThroatWaterFlow_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ThroatWaterFlow_DebounceH >= T#500ms) THEN
        bALM_ThroatWaterFlow_ActiveH := TRUE;
        bALM_ThroatWaterFlow_AckH := FALSE;
    END_IF;
ELSIF (rFeedThroat_WaterFlow <= (rALM_ThroatWaterFlow_H_Limit - rALM_ThroatWaterFlow_Deadband)) THEN
    tALM_ThroatWaterFlow_DebounceH := T#0ms;
    bALM_ThroatWaterFlow_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rFeedThroat_WaterFlow <= rALM_ThroatWaterFlow_L_Limit) AND (rFeedThroat_WaterFlow > rALM_ThroatWaterFlow_LL_Limit) THEN
    tALM_ThroatWaterFlow_DebounceL := tALM_ThroatWaterFlow_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ThroatWaterFlow_DebounceL >= T#500ms) THEN
        bALM_ThroatWaterFlow_ActiveL := TRUE;
        bALM_ThroatWaterFlow_AckL := FALSE;
    END_IF;
ELSIF (rFeedThroat_WaterFlow >= (rALM_ThroatWaterFlow_L_Limit + rALM_ThroatWaterFlow_Deadband)) THEN
    tALM_ThroatWaterFlow_DebounceL := T#0ms;
    bALM_ThroatWaterFlow_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rFeedThroat_WaterFlow <= rALM_ThroatWaterFlow_LL_Limit) THEN
    tALM_ThroatWaterFlow_DebounceLL := tALM_ThroatWaterFlow_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_ThroatWaterFlow_DebounceLL >= T#250ms) THEN
        bALM_ThroatWaterFlow_ActiveLL := TRUE;
        bALM_ThroatWaterFlow_AckLL := FALSE;
    END_IF;
ELSIF (rFeedThroat_WaterFlow >= (rALM_ThroatWaterFlow_LL_Limit + rALM_ThroatWaterFlow_Deadband)) THEN
    tALM_ThroatWaterFlow_DebounceLL := T#0ms;
    bALM_ThroatWaterFlow_ActiveLL := FALSE;
END_IF;

IF bALM_ThroatWaterFlow_ActiveHH OR bALM_ThroatWaterFlow_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_ThroatWaterFlow_ActiveH OR bALM_ThroatWaterFlow_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: PELLET WATER TEMPERATURE [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rPelletWater_ActTemp >= rALM_PelletWaterTemp_HH_Limit) THEN
    tALM_PelletWaterTemp_DebounceHH := tALM_PelletWaterTemp_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_PelletWaterTemp_DebounceHH >= T#500ms) THEN
        bALM_PelletWaterTemp_ActiveHH := TRUE;
        bALM_PelletWaterTemp_AckHH := FALSE;
    END_IF;
ELSIF (rPelletWater_ActTemp <= (rALM_PelletWaterTemp_HH_Limit - rALM_PelletWaterTemp_Deadband)) THEN
    tALM_PelletWaterTemp_DebounceHH := T#0ms;
    bALM_PelletWaterTemp_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rPelletWater_ActTemp >= rALM_PelletWaterTemp_H_Limit) AND (rPelletWater_ActTemp < rALM_PelletWaterTemp_HH_Limit) THEN
    tALM_PelletWaterTemp_DebounceH := tALM_PelletWaterTemp_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_PelletWaterTemp_DebounceH >= T#1000ms) THEN
        bALM_PelletWaterTemp_ActiveH := TRUE;
        bALM_PelletWaterTemp_AckH := FALSE;
    END_IF;
ELSIF (rPelletWater_ActTemp <= (rALM_PelletWaterTemp_H_Limit - rALM_PelletWaterTemp_Deadband)) THEN
    tALM_PelletWaterTemp_DebounceH := T#0ms;
    bALM_PelletWaterTemp_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rPelletWater_ActTemp <= rALM_PelletWaterTemp_L_Limit) AND (rPelletWater_ActTemp > rALM_PelletWaterTemp_LL_Limit) THEN
    tALM_PelletWaterTemp_DebounceL := tALM_PelletWaterTemp_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_PelletWaterTemp_DebounceL >= T#1000ms) THEN
        bALM_PelletWaterTemp_ActiveL := TRUE;
        bALM_PelletWaterTemp_AckL := FALSE;
    END_IF;
ELSIF (rPelletWater_ActTemp >= (rALM_PelletWaterTemp_L_Limit + rALM_PelletWaterTemp_Deadband)) THEN
    tALM_PelletWaterTemp_DebounceL := T#0ms;
    bALM_PelletWaterTemp_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rPelletWater_ActTemp <= rALM_PelletWaterTemp_LL_Limit) THEN
    tALM_PelletWaterTemp_DebounceLL := tALM_PelletWaterTemp_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_PelletWaterTemp_DebounceLL >= T#500ms) THEN
        bALM_PelletWaterTemp_ActiveLL := TRUE;
        bALM_PelletWaterTemp_AckLL := FALSE;
    END_IF;
ELSIF (rPelletWater_ActTemp >= (rALM_PelletWaterTemp_LL_Limit + rALM_PelletWaterTemp_Deadband)) THEN
    tALM_PelletWaterTemp_DebounceLL := T#0ms;
    bALM_PelletWaterTemp_ActiveLL := FALSE;
END_IF;

IF bALM_PelletWaterTemp_ActiveHH OR bALM_PelletWaterTemp_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_PelletWaterTemp_ActiveH OR bALM_PelletWaterTemp_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: PELLET WATER CIRCULATION FLOW [m3/h] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rPelletWater_ActFlow >= rALM_PelletWaterFlow_HH_Limit) THEN
    tALM_PelletWaterFlow_DebounceHH := tALM_PelletWaterFlow_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_PelletWaterFlow_DebounceHH >= T#300ms) THEN
        bALM_PelletWaterFlow_ActiveHH := TRUE;
        bALM_PelletWaterFlow_AckHH := FALSE;
    END_IF;
ELSIF (rPelletWater_ActFlow <= (rALM_PelletWaterFlow_HH_Limit - rALM_PelletWaterFlow_Deadband)) THEN
    tALM_PelletWaterFlow_DebounceHH := T#0ms;
    bALM_PelletWaterFlow_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rPelletWater_ActFlow >= rALM_PelletWaterFlow_H_Limit) AND (rPelletWater_ActFlow < rALM_PelletWaterFlow_HH_Limit) THEN
    tALM_PelletWaterFlow_DebounceH := tALM_PelletWaterFlow_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_PelletWaterFlow_DebounceH >= T#600ms) THEN
        bALM_PelletWaterFlow_ActiveH := TRUE;
        bALM_PelletWaterFlow_AckH := FALSE;
    END_IF;
ELSIF (rPelletWater_ActFlow <= (rALM_PelletWaterFlow_H_Limit - rALM_PelletWaterFlow_Deadband)) THEN
    tALM_PelletWaterFlow_DebounceH := T#0ms;
    bALM_PelletWaterFlow_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rPelletWater_ActFlow <= rALM_PelletWaterFlow_L_Limit) AND (rPelletWater_ActFlow > rALM_PelletWaterFlow_LL_Limit) THEN
    tALM_PelletWaterFlow_DebounceL := tALM_PelletWaterFlow_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_PelletWaterFlow_DebounceL >= T#600ms) THEN
        bALM_PelletWaterFlow_ActiveL := TRUE;
        bALM_PelletWaterFlow_AckL := FALSE;
    END_IF;
ELSIF (rPelletWater_ActFlow >= (rALM_PelletWaterFlow_L_Limit + rALM_PelletWaterFlow_Deadband)) THEN
    tALM_PelletWaterFlow_DebounceL := T#0ms;
    bALM_PelletWaterFlow_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rPelletWater_ActFlow <= rALM_PelletWaterFlow_LL_Limit) THEN
    tALM_PelletWaterFlow_DebounceLL := tALM_PelletWaterFlow_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_PelletWaterFlow_DebounceLL >= T#300ms) THEN
        bALM_PelletWaterFlow_ActiveLL := TRUE;
        bALM_PelletWaterFlow_AckLL := FALSE;
    END_IF;
ELSIF (rPelletWater_ActFlow >= (rALM_PelletWaterFlow_LL_Limit + rALM_PelletWaterFlow_Deadband)) THEN
    tALM_PelletWaterFlow_DebounceLL := T#0ms;
    bALM_PelletWaterFlow_ActiveLL := FALSE;
END_IF;

IF bALM_PelletWaterFlow_ActiveHH OR bALM_PelletWaterFlow_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_PelletWaterFlow_ActiveH OR bALM_PelletWaterFlow_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: SPECIFIC ENERGY INPUT SEI [kWh/kg] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rEst_SpecificEnergySEI >= rALM_SEI_SpecificEnergy_HH_Limit) THEN
    tALM_SEI_SpecificEnergy_DebounceHH := tALM_SEI_SpecificEnergy_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_SEI_SpecificEnergy_DebounceHH >= T#500ms) THEN
        bALM_SEI_SpecificEnergy_ActiveHH := TRUE;
        bALM_SEI_SpecificEnergy_AckHH := FALSE;
    END_IF;
ELSIF (rEst_SpecificEnergySEI <= (rALM_SEI_SpecificEnergy_HH_Limit - rALM_SEI_SpecificEnergy_Deadband)) THEN
    tALM_SEI_SpecificEnergy_DebounceHH := T#0ms;
    bALM_SEI_SpecificEnergy_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rEst_SpecificEnergySEI >= rALM_SEI_SpecificEnergy_H_Limit) AND (rEst_SpecificEnergySEI < rALM_SEI_SpecificEnergy_HH_Limit) THEN
    tALM_SEI_SpecificEnergy_DebounceH := tALM_SEI_SpecificEnergy_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_SEI_SpecificEnergy_DebounceH >= T#1000ms) THEN
        bALM_SEI_SpecificEnergy_ActiveH := TRUE;
        bALM_SEI_SpecificEnergy_AckH := FALSE;
    END_IF;
ELSIF (rEst_SpecificEnergySEI <= (rALM_SEI_SpecificEnergy_H_Limit - rALM_SEI_SpecificEnergy_Deadband)) THEN
    tALM_SEI_SpecificEnergy_DebounceH := T#0ms;
    bALM_SEI_SpecificEnergy_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rEst_SpecificEnergySEI <= rALM_SEI_SpecificEnergy_L_Limit) AND (rEst_SpecificEnergySEI > rALM_SEI_SpecificEnergy_LL_Limit) THEN
    tALM_SEI_SpecificEnergy_DebounceL := tALM_SEI_SpecificEnergy_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_SEI_SpecificEnergy_DebounceL >= T#1000ms) THEN
        bALM_SEI_SpecificEnergy_ActiveL := TRUE;
        bALM_SEI_SpecificEnergy_AckL := FALSE;
    END_IF;
ELSIF (rEst_SpecificEnergySEI >= (rALM_SEI_SpecificEnergy_L_Limit + rALM_SEI_SpecificEnergy_Deadband)) THEN
    tALM_SEI_SpecificEnergy_DebounceL := T#0ms;
    bALM_SEI_SpecificEnergy_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rEst_SpecificEnergySEI <= rALM_SEI_SpecificEnergy_LL_Limit) THEN
    tALM_SEI_SpecificEnergy_DebounceLL := tALM_SEI_SpecificEnergy_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_SEI_SpecificEnergy_DebounceLL >= T#500ms) THEN
        bALM_SEI_SpecificEnergy_ActiveLL := TRUE;
        bALM_SEI_SpecificEnergy_AckLL := FALSE;
    END_IF;
ELSIF (rEst_SpecificEnergySEI >= (rALM_SEI_SpecificEnergy_LL_Limit + rALM_SEI_SpecificEnergy_Deadband)) THEN
    tALM_SEI_SpecificEnergy_DebounceLL := T#0ms;
    bALM_SEI_SpecificEnergy_ActiveLL := FALSE;
END_IF;

IF bALM_SEI_SpecificEnergy_ActiveHH OR bALM_SEI_SpecificEnergy_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_SEI_SpecificEnergy_ActiveH OR bALM_SEI_SpecificEnergy_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM DETECTOR: GEAR PUMP SHAFT TORQUE [Nm] *)
(* ----------------------------------------------------------------------------------------- *)
(* Tier 1: High-High (HH) Critical Limit Trip *)
IF (rGearPump_ActTorque >= rALM_GearPumpTorque_HH_Limit) THEN
    tALM_GearPumpTorque_DebounceHH := tALM_GearPumpTorque_DebounceHH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_GearPumpTorque_DebounceHH >= T#200ms) THEN
        bALM_GearPumpTorque_ActiveHH := TRUE;
        bALM_GearPumpTorque_AckHH := FALSE;
    END_IF;
ELSIF (rGearPump_ActTorque <= (rALM_GearPumpTorque_HH_Limit - rALM_GearPumpTorque_Deadband)) THEN
    tALM_GearPumpTorque_DebounceHH := T#0ms;
    bALM_GearPumpTorque_ActiveHH := FALSE;
END_IF;

(* Tier 2: High (H) Advisory Warning Alert *)
IF (rGearPump_ActTorque >= rALM_GearPumpTorque_H_Limit) AND (rGearPump_ActTorque < rALM_GearPumpTorque_HH_Limit) THEN
    tALM_GearPumpTorque_DebounceH := tALM_GearPumpTorque_DebounceH + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_GearPumpTorque_DebounceH >= T#500ms) THEN
        bALM_GearPumpTorque_ActiveH := TRUE;
        bALM_GearPumpTorque_AckH := FALSE;
    END_IF;
ELSIF (rGearPump_ActTorque <= (rALM_GearPumpTorque_H_Limit - rALM_GearPumpTorque_Deadband)) THEN
    tALM_GearPumpTorque_DebounceH := T#0ms;
    bALM_GearPumpTorque_ActiveH := FALSE;
END_IF;

(* Tier 3: Low (L) Advisory Warning Alert *)
IF (rGearPump_ActTorque <= rALM_GearPumpTorque_L_Limit) AND (rGearPump_ActTorque > rALM_GearPumpTorque_LL_Limit) THEN
    tALM_GearPumpTorque_DebounceL := tALM_GearPumpTorque_DebounceL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_GearPumpTorque_DebounceL >= T#500ms) THEN
        bALM_GearPumpTorque_ActiveL := TRUE;
        bALM_GearPumpTorque_AckL := FALSE;
    END_IF;
ELSIF (rGearPump_ActTorque >= (rALM_GearPumpTorque_L_Limit + rALM_GearPumpTorque_Deadband)) THEN
    tALM_GearPumpTorque_DebounceL := T#0ms;
    bALM_GearPumpTorque_ActiveL := FALSE;
END_IF;

(* Tier 4: Low-Low (LL) Critical Limit Trip *)
IF (rGearPump_ActTorque <= rALM_GearPumpTorque_LL_Limit) THEN
    tALM_GearPumpTorque_DebounceLL := tALM_GearPumpTorque_DebounceLL + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tALM_GearPumpTorque_DebounceLL >= T#200ms) THEN
        bALM_GearPumpTorque_ActiveLL := TRUE;
        bALM_GearPumpTorque_AckLL := FALSE;
    END_IF;
ELSIF (rGearPump_ActTorque >= (rALM_GearPumpTorque_LL_Limit + rALM_GearPumpTorque_Deadband)) THEN
    tALM_GearPumpTorque_DebounceLL := T#0ms;
    bALM_GearPumpTorque_ActiveLL := FALSE;
END_IF;

IF bALM_GearPumpTorque_ActiveHH OR bALM_GearPumpTorque_ActiveLL THEN
    bHighPriorityAlarmActive := TRUE;
    bGroupFaultActive := TRUE;
END_IF;
IF bALM_GearPumpTorque_ActiveH OR bALM_GearPumpTorque_ActiveL THEN
    bGroupFaultActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* BIT-PACKING 16 ALARM TAGS INTO 32-BIT REGISTERS dwAlarmWord1..8                          *)
(* ----------------------------------------------------------------------------------------- *)
dwAlarmWord1 := 16#00000000;
IF bALM_DiePress_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, 0); END_IF;
IF bALM_DiePress_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, 0); END_IF;
IF bALM_DiePress_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, 0); END_IF;
IF bALM_DiePress_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, 0); END_IF;
IF bALM_SuctPress_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, 4); END_IF;
IF bALM_SuctPress_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, 4); END_IF;
IF bALM_SuctPress_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, 4); END_IF;
IF bALM_SuctPress_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, 4); END_IF;
IF bALM_MeltTempZ8_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, 8); END_IF;
IF bALM_MeltTempZ8_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, 8); END_IF;
IF bALM_MeltTempZ8_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, 8); END_IF;
IF bALM_MeltTempZ8_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, 8); END_IF;
IF bALM_DieAdapterTemp_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, 12); END_IF;
IF bALM_DieAdapterTemp_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, 12); END_IF;
IF bALM_DieAdapterTemp_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, 12); END_IF;
IF bALM_DieAdapterTemp_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, 12); END_IF;
IF bALM_MotorTorque_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, 16); END_IF;
IF bALM_MotorTorque_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, 16); END_IF;
IF bALM_MotorTorque_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, 16); END_IF;
IF bALM_MotorTorque_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, 16); END_IF;
IF bALM_ScrewSpeedDev_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, 20); END_IF;
IF bALM_ScrewSpeedDev_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, 20); END_IF;
IF bALM_ScrewSpeedDev_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, 20); END_IF;
IF bALM_ScrewSpeedDev_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, 20); END_IF;
IF bALM_VacuumPress_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, 24); END_IF;
IF bALM_VacuumPress_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, 24); END_IF;
IF bALM_VacuumPress_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, 24); END_IF;
IF bALM_VacuumPress_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, 24); END_IF;
IF bALM_Feed1RateDev_ActiveHH THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#1, 28); END_IF;
IF bALM_Feed1RateDev_ActiveH  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#2, 28); END_IF;
IF bALM_Feed1RateDev_ActiveL  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#4, 28); END_IF;
IF bALM_Feed1RateDev_ActiveLL THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#8, 28); END_IF;

dwAlarmWord2 := 16#00000000;
IF bALM_Feed2RateDev_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, 0); END_IF;
IF bALM_Feed2RateDev_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, 0); END_IF;
IF bALM_Feed2RateDev_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, 0); END_IF;
IF bALM_Feed2RateDev_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, 0); END_IF;
IF bALM_Feed3RateDev_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, 4); END_IF;
IF bALM_Feed3RateDev_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, 4); END_IF;
IF bALM_Feed3RateDev_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, 4); END_IF;
IF bALM_Feed3RateDev_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, 4); END_IF;
IF bALM_ThroatWaterTemp_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, 8); END_IF;
IF bALM_ThroatWaterTemp_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, 8); END_IF;
IF bALM_ThroatWaterTemp_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, 8); END_IF;
IF bALM_ThroatWaterTemp_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, 8); END_IF;
IF bALM_ThroatWaterFlow_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, 12); END_IF;
IF bALM_ThroatWaterFlow_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, 12); END_IF;
IF bALM_ThroatWaterFlow_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, 12); END_IF;
IF bALM_ThroatWaterFlow_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, 12); END_IF;
IF bALM_PelletWaterTemp_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, 16); END_IF;
IF bALM_PelletWaterTemp_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, 16); END_IF;
IF bALM_PelletWaterTemp_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, 16); END_IF;
IF bALM_PelletWaterTemp_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, 16); END_IF;
IF bALM_PelletWaterFlow_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, 20); END_IF;
IF bALM_PelletWaterFlow_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, 20); END_IF;
IF bALM_PelletWaterFlow_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, 20); END_IF;
IF bALM_PelletWaterFlow_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, 20); END_IF;
IF bALM_SEI_SpecificEnergy_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, 24); END_IF;
IF bALM_SEI_SpecificEnergy_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, 24); END_IF;
IF bALM_SEI_SpecificEnergy_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, 24); END_IF;
IF bALM_SEI_SpecificEnergy_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, 24); END_IF;
IF bALM_GearPumpTorque_ActiveHH THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#1, 28); END_IF;
IF bALM_GearPumpTorque_ActiveH  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#2, 28); END_IF;
IF bALM_GearPumpTorque_ActiveL  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#4, 28); END_IF;
IF bALM_GearPumpTorque_ActiveLL THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#8, 28); END_IF;

dwAlarmWord3 := 16#00000000;
IF NOT bALM_DiePress_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, 0); END_IF;
IF NOT bALM_DiePress_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, 0); END_IF;
IF NOT bALM_DiePress_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, 0); END_IF;
IF NOT bALM_DiePress_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, 0); END_IF;
IF NOT bALM_SuctPress_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, 4); END_IF;
IF NOT bALM_SuctPress_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, 4); END_IF;
IF NOT bALM_SuctPress_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, 4); END_IF;
IF NOT bALM_SuctPress_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, 4); END_IF;
IF NOT bALM_MeltTempZ8_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, 8); END_IF;
IF NOT bALM_MeltTempZ8_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, 8); END_IF;
IF NOT bALM_MeltTempZ8_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, 8); END_IF;
IF NOT bALM_MeltTempZ8_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, 8); END_IF;
IF NOT bALM_DieAdapterTemp_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, 12); END_IF;
IF NOT bALM_DieAdapterTemp_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, 12); END_IF;
IF NOT bALM_DieAdapterTemp_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, 12); END_IF;
IF NOT bALM_DieAdapterTemp_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, 12); END_IF;
IF NOT bALM_MotorTorque_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, 16); END_IF;
IF NOT bALM_MotorTorque_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, 16); END_IF;
IF NOT bALM_MotorTorque_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, 16); END_IF;
IF NOT bALM_MotorTorque_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, 16); END_IF;
IF NOT bALM_ScrewSpeedDev_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, 20); END_IF;
IF NOT bALM_ScrewSpeedDev_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, 20); END_IF;
IF NOT bALM_ScrewSpeedDev_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, 20); END_IF;
IF NOT bALM_ScrewSpeedDev_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, 20); END_IF;
IF NOT bALM_VacuumPress_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, 24); END_IF;
IF NOT bALM_VacuumPress_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, 24); END_IF;
IF NOT bALM_VacuumPress_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, 24); END_IF;
IF NOT bALM_VacuumPress_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, 24); END_IF;
IF NOT bALM_Feed1RateDev_AckHH THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#1, 28); END_IF;
IF NOT bALM_Feed1RateDev_AckH  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#2, 28); END_IF;
IF NOT bALM_Feed1RateDev_AckL  THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#4, 28); END_IF;
IF NOT bALM_Feed1RateDev_AckLL THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#16#8, 28); END_IF;

dwAlarmWord4 := 16#00000000;
IF NOT bALM_Feed2RateDev_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, 0); END_IF;
IF NOT bALM_Feed2RateDev_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, 0); END_IF;
IF NOT bALM_Feed2RateDev_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, 0); END_IF;
IF NOT bALM_Feed2RateDev_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, 0); END_IF;
IF NOT bALM_Feed3RateDev_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, 4); END_IF;
IF NOT bALM_Feed3RateDev_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, 4); END_IF;
IF NOT bALM_Feed3RateDev_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, 4); END_IF;
IF NOT bALM_Feed3RateDev_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, 4); END_IF;
IF NOT bALM_ThroatWaterTemp_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, 8); END_IF;
IF NOT bALM_ThroatWaterTemp_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, 8); END_IF;
IF NOT bALM_ThroatWaterTemp_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, 8); END_IF;
IF NOT bALM_ThroatWaterTemp_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, 8); END_IF;
IF NOT bALM_ThroatWaterFlow_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, 12); END_IF;
IF NOT bALM_ThroatWaterFlow_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, 12); END_IF;
IF NOT bALM_ThroatWaterFlow_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, 12); END_IF;
IF NOT bALM_ThroatWaterFlow_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, 12); END_IF;
IF NOT bALM_PelletWaterTemp_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, 16); END_IF;
IF NOT bALM_PelletWaterTemp_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, 16); END_IF;
IF NOT bALM_PelletWaterTemp_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, 16); END_IF;
IF NOT bALM_PelletWaterTemp_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, 16); END_IF;
IF NOT bALM_PelletWaterFlow_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, 20); END_IF;
IF NOT bALM_PelletWaterFlow_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, 20); END_IF;
IF NOT bALM_PelletWaterFlow_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, 20); END_IF;
IF NOT bALM_PelletWaterFlow_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, 20); END_IF;
IF NOT bALM_SEI_SpecificEnergy_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, 24); END_IF;
IF NOT bALM_SEI_SpecificEnergy_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, 24); END_IF;
IF NOT bALM_SEI_SpecificEnergy_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, 24); END_IF;
IF NOT bALM_SEI_SpecificEnergy_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, 24); END_IF;
IF NOT bALM_GearPumpTorque_AckHH THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#1, 28); END_IF;
IF NOT bALM_GearPumpTorque_AckH  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#2, 28); END_IF;
IF NOT bALM_GearPumpTorque_AckL  THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#4, 28); END_IF;
IF NOT bALM_GearPumpTorque_AckLL THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#16#8, 28); END_IF;

(* ========================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS   *)
(* DUAL-CHANNEL REDUNDANCY, CROSS-MONITORING, FAST CLUTCH & HARDWARE SAFE TORQUE OFF (STO)  *)
(* ========================================================================================= *)

(* SIF 1: Dual-Channel Emergency Stop Monitoring with 50ms Discrepancy Gate *)
IF (bEstopChA_Healthy <> bEstopChB_Healthy) THEN
    tSafe_EstopDiscrepTimer := tSafe_EstopDiscrepTimer + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tSafe_EstopDiscrepTimer >= T#50ms) THEN
        bSafeDual_EstopOk := FALSE; (* Discrepancy fault latch *)
        bEmergencyStopActive := TRUE;
        bSafetyTripped := TRUE;
    END_IF;
ELSE
    tSafe_EstopDiscrepTimer := T#0ms;
    bSafeDual_EstopOk := bEstopChA_Healthy AND bEstopChB_Healthy;
    IF NOT bSafeDual_EstopOk THEN
        bEmergencyStopActive := TRUE;
        bSafetyTripped := TRUE;
    END_IF;
END_IF;

(* SIF 2: Enclosure Safety Access Guards Dual-Switch Monitoring *)
IF (bSafetyGate1_Closed <> bSafetyGate2_Closed) THEN
    tSafe_GateDiscrepTimer := tSafe_GateDiscrepTimer + REAL_TO_TIME(rCycleTime * 1000.0);
    IF (tSafe_GateDiscrepTimer >= T#100ms) THEN
        bSafeDual_GatesOk := FALSE;
        bSafetyTripped := TRUE;
    END_IF;
ELSE
    tSafe_GateDiscrepTimer := T#0ms;
    bSafeDual_GatesOk := bSafetyGate1_Closed AND bSafetyGate2_Closed;
    IF NOT bSafeDual_GatesOk THEN
        bSafetyTripped := TRUE;
    END_IF;
END_IF;

(* SIF 3: Barrel & Die Head Rupture Disc Burst Detection *)
IF (NOT bRuptureDisc1_Intact) OR (NOT bRuptureDisc2_Intact) THEN
    bSafe_RuptureDiscTripped := TRUE;
    bSafetyTripped := TRUE;
END_IF;

(* SIF 4: High-Torque Mechanical Slip Clutch Disengagement Interlock *)
IF (NOT bTorqueLimiterClutch_Engaged) OR (rTMR_MotorTorque_VotedVal >= 5800.0) THEN
    bSafe_TorqueLimiterDisengaged := TRUE;
    bTorqueLimiterTripCmd := TRUE;
    bSafetyTripped := TRUE;
END_IF;

(* SIF 5: Feed Throat Zone 0 Thermal Runaway / Bridge Meltdown Protection *)
IF (rFeedThroat_WaterTemp >= 55.0) OR (rFeedThroat_WaterFlow <= 6.0) THEN
    bSafe_FeedThroatTempRunaway := TRUE;
    bSafetyTripped := TRUE;
END_IF;

(* SIF 6: Underwater Pelletizer Hydraulic Chamber Lock Failure *)
IF (NOT bPelletizer_ChamberLocked) AND bDiverterValve_PelletizePos THEN
    bSafe_PelletChamberBreached := TRUE;
    bDiverterValve_PelletizePos := FALSE; (* Immediate bypass *)
    bSafetyTripped := TRUE;
END_IF;

(* SIF 7: Safe Torque Off (STO) Hardware Contact Dispatch *)
IF bSafetyTripped OR (NOT bDriveSTO_Healthy) THEN
    bDriveSTO_TripCmd := TRUE;
    bMainDrive_RunCmd := FALSE;
    rMainScrew_SpeedCmd := 0.0;
    bGearPump_RunCmd := FALSE;
    rGearPump_SpeedCmd := 0.0;
    bFeederMaster_RunCmd := FALSE;
    rFeeder1_DosingRateCmd := 0.0;
    rFeeder2_DosingRateCmd := 0.0;
    rFeeder3_DosingRateCmd := 0.0;
    rFeeder4_DosingRateCmd := 0.0;
    bSafe_STO_Dispatched := TRUE;
ELSE
    bDriveSTO_TripCmd := FALSE;
    bSafe_STO_Dispatched := FALSE;
END_IF;

(* ========================================================================================= *)
(* PHASE 7: 32-BIT INDUSTRIAL TELEMETRY, SPC ROLLING BUFFER & REAL-TIME OEE MONITORING       *)
(* ========================================================================================= *)

(* Section 7.1: Telemetry Bitfield Register Encoding (dwStatusWord1..4) *)
dwStatusWord1 := 16#00000000;
IF bMainDrive_RunCmd           THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000001; END_IF;
IF bMainDrive_Ready            THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000002; END_IF;
IF bMainDrive_Fault            THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000004; END_IF;
IF bVacuumPump_RunCmd          THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000008; END_IF;
IF bVacuumPump_Running         THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000010; END_IF;
IF bVacuumFilter_Clogged       THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000020; END_IF;
IF bGearPump_RunCmd            THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000040; END_IF;
IF bGearPump_Ready             THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000080; END_IF;
IF bGearPump_Fault             THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000100; END_IF;
IF bPelletWaterPump_RunCmd     THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000200; END_IF;
IF bPelletWater_FlowOk         THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000400; END_IF;
IF bPelletWater_LevelOk        THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00000800; END_IF;
IF bDryer_RunCmd               THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00001000; END_IF;
IF bDiverterValve_PelletizePos THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00002000; END_IF;
IF bPelletizer_ChamberLocked   THEN dwStatusWord1 := dwStatusWord1 OR DWORD#16#00004000; END_IF;

dwStatusWord2 := 16#00000000;
IF bFeederMaster_RunCmd        THEN dwStatusWord2 := dwStatusWord2 OR DWORD#16#00000001; END_IF;
IF bFeeder1_RefillValveClosed  THEN dwStatusWord2 := dwStatusWord2 OR DWORD#16#00000002; END_IF;
IF bFeeder2_RefillValveClosed  THEN dwStatusWord2 := dwStatusWord2 OR DWORD#16#00000004; END_IF;
IF (rFeeder1_DosingRateCmd > 0.0) THEN dwStatusWord2 := dwStatusWord2 OR DWORD#16#00000008; END_IF;
IF (rFeeder2_DosingRateCmd > 0.0) THEN dwStatusWord2 := dwStatusWord2 OR DWORD#16#00000010; END_IF;
IF (rFeeder3_DosingRateCmd > 0.0) THEN dwStatusWord2 := dwStatusWord2 OR DWORD#16#00000020; END_IF;
IF (rFeeder4_DosingRateCmd > 0.0) THEN dwStatusWord2 := dwStatusWord2 OR DWORD#16#00000040; END_IF;

dwStatusWord3 := 16#00000000;
dwStatusWord3 := dwStatusWord3 OR INT_TO_DWORD(iPackML_State AND 16#1F);
dwStatusWord3 := dwStatusWord3 OR SHL(INT_TO_DWORD(iCompoundingPhase AND 16#0F), 8);
IF bStateExecute              THEN dwStatusWord3 := dwStatusWord3 OR DWORD#16#00010000; END_IF;
IF bStateSuspended            THEN dwStatusWord3 := dwStatusWord3 OR DWORD#16#00020000; END_IF;
IF bStateHeld                 THEN dwStatusWord3 := dwStatusWord3 OR DWORD#16#00040000; END_IF;
IF bStateAborted              THEN dwStatusWord3 := dwStatusWord3 OR DWORD#16#00080000; END_IF;
IF bSafetyTripped             THEN dwStatusWord3 := dwStatusWord3 OR DWORD#16#00100000; END_IF;
IF bEmergencyStopActive       THEN dwStatusWord3 := dwStatusWord3 OR DWORD#16#00200000; END_IF;
IF bDriveSTO_TripCmd          THEN dwStatusWord3 := dwStatusWord3 OR DWORD#16#00400000; END_IF;

dwStatusWord4 := 16#00000000;
IF bTMR_MeltPressSuct_Degraded  THEN dwStatusWord4 := dwStatusWord4 OR DWORD#16#00000001; END_IF;
IF bTMR_MeltPressDie_Degraded   THEN dwStatusWord4 := dwStatusWord4 OR DWORD#16#00000002; END_IF;
IF bTMR_MeltTempZ8_Degraded     THEN dwStatusWord4 := dwStatusWord4 OR DWORD#16#00000004; END_IF;
IF bTMR_MotorTorque_Degraded    THEN dwStatusWord4 := dwStatusWord4 OR DWORD#16#00000008; END_IF;
IF bTMR_VacuumPress_Degraded    THEN dwStatusWord4 := dwStatusWord4 OR DWORD#16#00000010; END_IF;
IF bTMR_Feeder1LoadCell_Degraded THEN dwStatusWord4 := dwStatusWord4 OR DWORD#16#00000020; END_IF;
IF bTMR_Feeder2LoadCell_Degraded THEN dwStatusWord4 := dwStatusWord4 OR DWORD#16#00000040; END_IF;

(* Section 7.2: Rolling 50-Sample Statistical Process Control (SPC) Ring Buffer *)
IF bClockPulse100ms THEN
    (* Store current voted suction pressure into ring buffer *)
    rSPC_MeltPressBuffer[iSPC_WriteIndex] := rTMR_MeltPressSuct_VotedVal;
    iSPC_WriteIndex := (iSPC_WriteIndex + 1) MOD 50;
    IF (iSPC_SampleCount < 50) THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;

    (* Compute sample sum and sum of squares *)
    rSPC_Sum := 0.0;
    rSPC_SumSq := 0.0;
    FOR iIdxI := 0 TO (iSPC_SampleCount - 1) DO
        rSPC_Sum := rSPC_Sum + rSPC_MeltPressBuffer[iIdxI];
        rSPC_SumSq := rSPC_SumSq + (rSPC_MeltPressBuffer[iIdxI] * rSPC_MeltPressBuffer[iIdxI]);
    END_FOR;

    IF (iSPC_SampleCount > 1) THEN
        rMeltPress_Mean := rSPC_Sum / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Variance := (rSPC_SumSq - ((rSPC_Sum * rSPC_Sum) / INT_TO_REAL(iSPC_SampleCount))) /
                         INT_TO_REAL(iSPC_SampleCount - 1);
        IF (rSPC_Variance > 0.0001) THEN
            rMeltPress_StdDev := SQRT(rSPC_Variance);
        ELSE
            rMeltPress_StdDev := 0.01;
        END_IF;
        (* Process Capability Cpk Evaluation *)
        rSPC_Cpu := (rSPC_USL - rMeltPress_Mean) / (3.0 * rMeltPress_StdDev);
        rSPC_Cpl := (rMeltPress_Mean - rSPC_LSL) / (3.0 * rMeltPress_StdDev);
        IF (rSPC_Cpu < rSPC_Cpl) THEN
            rMeltPress_Cpk := rSPC_Cpu;
        ELSE
            rMeltPress_Cpk := rSPC_Cpl;
        END_IF;
    END_IF;
END_IF;

(* Section 7.3: Real-Time Overall Equipment Effectiveness (OEE) Tracking *)
IF bClockPulse1s THEN
    IF bStateExecute THEN
        rOEE_RunSeconds := rOEE_RunSeconds + 1.0;
        rTotalEnergy_kWh := rTotalEnergy_kWh + (rMainMotor_ActPower / 3600.0);
        rTotalMassProduced_kg := rTotalMassProduced_kg + (rCalculated_TotalThroughput / 3600.0);
        IF bDiverterValve_PelletizePos THEN
            rOEE_ActualThroughputKg := rOEE_ActualThroughputKg + (rCalculated_TotalThroughput / 3600.0);
        ELSE
            rOEE_ScrapThroughputKg := rOEE_ScrapThroughputKg + (rCalculated_TotalThroughput / 3600.0);
        END_IF;
    ELSIF (iPackML_State = 14 (* ABORTED *)) OR bSafetyTripped THEN
        rOEE_DowntimeSeconds := rOEE_DowntimeSeconds + 1.0;
    END_IF;
    rOEE_IdealThroughputKg := (rTargetThroughputRate / 3600.0) * rOEE_RunSeconds;

    (* Compute OEE Component Metrics *)
    IF (rOEE_PlannedSeconds > 0.0) THEN
        rOEE_Availability := (rOEE_RunSeconds / rOEE_PlannedSeconds) * 100.0;
    END_IF;
    IF (rOEE_IdealThroughputKg > 0.1) THEN
        rOEE_Performance := ((rOEE_ActualThroughputKg + rOEE_ScrapThroughputKg) / rOEE_IdealThroughputKg) * 100.0;
    END_IF;
    IF ((rOEE_ActualThroughputKg + rOEE_ScrapThroughputKg) > 0.1) THEN
        rOEE_Quality := (rOEE_ActualThroughputKg / (rOEE_ActualThroughputKg + rOEE_ScrapThroughputKg)) * 100.0;
    END_IF;
    rOEE_Overall := (rOEE_Availability * rOEE_Performance * rOEE_Quality) / 10000.0;
END_IF;

END_FUNCTION_BLOCK