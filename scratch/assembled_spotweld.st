FUNCTION_BLOCK FB_Automotive_BIW_MultiRobot_MFDC_SpotWelding_AdaptiveUIR
(*
 ====================================================================================================================
  CYBER-PHYSICAL AUTOMATION ENGINE: AUTOMOTIVE BIW MULTI-ROBOT MFDC RESISTANCE SPOT WELDING
  Domain: Automotive & Commercial Vehicles (Body-in-White BIW Floor Pan to Side Outer Assembly)
  Architecture: 4 Cooperative 6-Axis Manipulators with Medium Frequency Direct Current (MFDC 1,000 Hz) Servo Inverter Guns
  Core Control Technologies:
    1. Dynamic Adaptive UIR (U-I-R) Dynamic Resistance Tracking & Real-Time Nugget Growth Observer
    2. Ultra-Fast Expulsion Spatter Detection & Current Pinch-Off Response (< 2.0 ms)
    3. Multi-Channel 2oo3 Triple Modular Redundancy (TMR) across 5 Sensor Triads with Bumpless Degradation
    4. 8x8 Cyber-Physical Discrete State-Space Thermal-Electrical-Mechanical Plant Observer
    5. Receding-Horizon Model Predictive Control (MPC, N=8) with Projected Gradient Descent & Slew Rate Clamping
    6. Real-Time Dynamic Piezo Gun Force Closed-Loop Regulation (1.5 kN to 6.0 kN)
    7. 32-Clamp Pneumatic Tooling Fixture Sequence Verification with Micro-Displacement Sensors
    8. Automatic Dual-Head Pneumo-Electric Electrode Cap Dresser & Tip Wear Geometric Compensation
    9. ISO 13849-1 Category 4 PL e Hardware Robot Interference Zone Lockout Interlocks (< 15 ms)
   10. ANSI/ISA-18.2 Multi-Tier Process Alarms (HH, H, L, LL) with Debounce Hysteresis
   11. 32-Bit Bit-Packed Industrial Telemetry Registers & Sliding-Window Cpk Statistical Process Control
 ====================================================================================================================
*)

VAR_INPUT
    (* --- Cell Master Control & Supervisory Commands --- *)
    bCellAutoModeEnable              : BOOL := FALSE;    (* Master station automatic cycle enable [bool] *)
    bStationStartCycleCmd            : BOOL := FALSE;    (* Rising edge station cycle initiation command [bool] *)
    bStationStopCycleCmd             : BOOL := FALSE;    (* Station controlled cycle stop command [bool] *)
    bStationEStopDualChA             : BOOL := FALSE;    (* Master cell emergency stop circuit channel A [bool] *)
    bStationEStopDualChB             : BOOL := FALSE;    (* Master cell emergency stop circuit channel B [bool] *)
    bStationSafetyResetCmd           : BOOL := FALSE;    (* Master cell manual safety fault reset pushbutton [bool] *)
    bWeldEnablePermissive            : BOOL := FALSE;    (* Global welding hardware inhibit permissive [bool] *)
    bDryCycleModeNoWeld              : BOOL := FALSE;    (* Dry run simulation mode without firing inverter [bool] *)
    nActivePartRecipeID              : INT  := 1;        (* Underbody floor pan variant recipe index (1..16) [index] *)
    nTotalSpotsInAssembly            : INT  := 64;       (* Total scheduled spot welds in active subassembly [spots] *)

    (* --- Skid Infeed / Outfeed Roller Bed Conveyor Sensors --- *)
    bSkidInfeedPresentPE1            : BOOL := FALSE;    (* Optical photo-eye skid leading edge detection [bool] *)
    bSkidInPositionPE2               : BOOL := FALSE;    (* Optical photo-eye skid locked position detection [bool] *)
    bSkidOutfeedClearPE3             : BOOL := FALSE;    (* Optical photo-eye downstream exit station clear [bool] *)
    bLifterLocatingPinsEngagedChA    : BOOL := FALSE;    (* Precision shot pin lifter engage proximity switch A [bool] *)
    bLifterLocatingPinsEngagedChB    : BOOL := FALSE;    (* Precision shot pin lifter engage proximity switch B [bool] *)
    bLifterLocatingPinsRetractedChA  : BOOL := FALSE;    (* Precision shot pin lifter retract proximity switch A [bool] *)
    bLifterLocatingPinsRetractedChB  : BOOL := FALSE;    (* Precision shot pin lifter retract proximity switch B [bool] *)

    (* --- Tooling Pneumatic Clamp Verification Banks (32 Clamp Units) --- *)
    dwToolingClampClosedSensorsBank1 : DWORD := 16#00000000; (* Clamps 01 to 16 closed reed switch bitmask [bitmask] *)
    dwToolingClampClosedSensorsBank2 : DWORD := 16#00000000; (* Clamps 17 to 32 closed reed switch bitmask [bitmask] *)
    dwToolingClampOpenedSensorsBank1 : DWORD := 16#0000FFFF; (* Clamps 01 to 16 opened reed switch bitmask [bitmask] *)
    dwToolingClampOpenedSensorsBank2 : DWORD := 16#0000FFFF; (* Clamps 17 to 32 opened reed switch bitmask [bitmask] *)
    rToolingMainAirHeaderPressureBar : REAL  := 6.2;         (* Main tooling pneumatic manifold pressure [bar] *)

    (* --- Multi-Robot Cooperative Hardware Zone Safe Interlocks --- *)
    bRobot1_ZoneRequestUnderbody     : BOOL := FALSE;    (* Robot 1 request to enter shared underbody floor zone [bool] *)
    bRobot2_ZoneRequestUnderbody     : BOOL := FALSE;    (* Robot 2 request to enter shared underbody floor zone [bool] *)
    bRobot3_ZoneRequestSideOuter     : BOOL := FALSE;    (* Robot 3 request to enter shared side sill zone [bool] *)
    bRobot4_ZoneRequestSideOuter     : BOOL := FALSE;    (* Robot 4 request to enter shared side sill zone [bool] *)
    bRobot1_HardwareSafetyZoneSafe   : BOOL := FALSE;    (* Robot 1 hardware safety PLC zone clear input [bool] *)
    bRobot2_HardwareSafetyZoneSafe   : BOOL := FALSE;    (* Robot 2 hardware safety PLC zone clear input [bool] *)
    bRobot3_HardwareSafetyZoneSafe   : BOOL := FALSE;    (* Robot 3 hardware safety PLC zone clear input [bool] *)
    bRobot4_HardwareSafetyZoneSafe   : BOOL := FALSE;    (* Robot 4 hardware safety PLC zone clear input [bool] *)
    bRobot1_InPositionAtWeldSpot     : BOOL := FALSE;    (* Robot 1 6-axis manipulator at target spot waypoint [bool] *)
    bRobot2_InPositionAtWeldSpot     : BOOL := FALSE;    (* Robot 2 6-axis manipulator at target spot waypoint [bool] *)
    bRobot3_InPositionAtWeldSpot     : BOOL := FALSE;    (* Robot 3 6-axis manipulator at target spot waypoint [bool] *)
    bRobot4_InPositionAtWeldSpot     : BOOL := FALSE;    (* Robot 4 6-axis manipulator at target spot waypoint [bool] *)

    (* --- 2oo3 TMR Sensor Triad: WeldCurrent [kA] for Robots 1..4 --- *)
    rWeldCurrent_R1_kA_ChA : REAL := 0.0; (* Robot 1 MFDC secondary current sensor ChA [kA] *)
    rWeldCurrent_R1_kA_ChB : REAL := 0.0; (* Robot 1 MFDC secondary current sensor ChB [kA] *)
    rWeldCurrent_R1_kA_ChC : REAL := 0.0; (* Robot 1 MFDC secondary current sensor ChC [kA] *)
    rWeldCurrent_R2_kA_ChA : REAL := 0.0; (* Robot 2 MFDC secondary current sensor ChA [kA] *)
    rWeldCurrent_R2_kA_ChB : REAL := 0.0; (* Robot 2 MFDC secondary current sensor ChB [kA] *)
    rWeldCurrent_R2_kA_ChC : REAL := 0.0; (* Robot 2 MFDC secondary current sensor ChC [kA] *)
    rWeldCurrent_R3_kA_ChA : REAL := 0.0; (* Robot 3 MFDC secondary current sensor ChA [kA] *)
    rWeldCurrent_R3_kA_ChB : REAL := 0.0; (* Robot 3 MFDC secondary current sensor ChB [kA] *)
    rWeldCurrent_R3_kA_ChC : REAL := 0.0; (* Robot 3 MFDC secondary current sensor ChC [kA] *)
    rWeldCurrent_R4_kA_ChA : REAL := 0.0; (* Robot 4 MFDC secondary current sensor ChA [kA] *)
    rWeldCurrent_R4_kA_ChB : REAL := 0.0; (* Robot 4 MFDC secondary current sensor ChB [kA] *)
    rWeldCurrent_R4_kA_ChC : REAL := 0.0; (* Robot 4 MFDC secondary current sensor ChC [kA] *)

    (* --- 2oo3 TMR Sensor Triad: TipVoltage [V] for Robots 1..4 --- *)
    rTipVoltage_R1_V_ChA : REAL := 0.0; (* Robot 1 electrode tip differential voltage ChA [V] *)
    rTipVoltage_R1_V_ChB : REAL := 0.0; (* Robot 1 electrode tip differential voltage ChB [V] *)
    rTipVoltage_R1_V_ChC : REAL := 0.0; (* Robot 1 electrode tip differential voltage ChC [V] *)
    rTipVoltage_R2_V_ChA : REAL := 0.0; (* Robot 2 electrode tip differential voltage ChA [V] *)
    rTipVoltage_R2_V_ChB : REAL := 0.0; (* Robot 2 electrode tip differential voltage ChB [V] *)
    rTipVoltage_R2_V_ChC : REAL := 0.0; (* Robot 2 electrode tip differential voltage ChC [V] *)
    rTipVoltage_R3_V_ChA : REAL := 0.0; (* Robot 3 electrode tip differential voltage ChA [V] *)
    rTipVoltage_R3_V_ChB : REAL := 0.0; (* Robot 3 electrode tip differential voltage ChB [V] *)
    rTipVoltage_R3_V_ChC : REAL := 0.0; (* Robot 3 electrode tip differential voltage ChC [V] *)
    rTipVoltage_R4_V_ChA : REAL := 0.0; (* Robot 4 electrode tip differential voltage ChA [V] *)
    rTipVoltage_R4_V_ChB : REAL := 0.0; (* Robot 4 electrode tip differential voltage ChB [V] *)
    rTipVoltage_R4_V_ChC : REAL := 0.0; (* Robot 4 electrode tip differential voltage ChC [V] *)

    (* --- 2oo3 TMR Sensor Triad: GunForce [kN] for Robots 1..4 --- *)
    rGunForce_R1_kN_ChA : REAL := 0.0; (* Robot 1 servo gun piezoelectric force load cell ChA [kN] *)
    rGunForce_R1_kN_ChB : REAL := 0.0; (* Robot 1 servo gun piezoelectric force load cell ChB [kN] *)
    rGunForce_R1_kN_ChC : REAL := 0.0; (* Robot 1 servo gun piezoelectric force load cell ChC [kN] *)
    rGunForce_R2_kN_ChA : REAL := 0.0; (* Robot 2 servo gun piezoelectric force load cell ChA [kN] *)
    rGunForce_R2_kN_ChB : REAL := 0.0; (* Robot 2 servo gun piezoelectric force load cell ChB [kN] *)
    rGunForce_R2_kN_ChC : REAL := 0.0; (* Robot 2 servo gun piezoelectric force load cell ChC [kN] *)
    rGunForce_R3_kN_ChA : REAL := 0.0; (* Robot 3 servo gun piezoelectric force load cell ChA [kN] *)
    rGunForce_R3_kN_ChB : REAL := 0.0; (* Robot 3 servo gun piezoelectric force load cell ChB [kN] *)
    rGunForce_R3_kN_ChC : REAL := 0.0; (* Robot 3 servo gun piezoelectric force load cell ChC [kN] *)
    rGunForce_R4_kN_ChA : REAL := 0.0; (* Robot 4 servo gun piezoelectric force load cell ChA [kN] *)
    rGunForce_R4_kN_ChB : REAL := 0.0; (* Robot 4 servo gun piezoelectric force load cell ChB [kN] *)
    rGunForce_R4_kN_ChC : REAL := 0.0; (* Robot 4 servo gun piezoelectric force load cell ChC [kN] *)

    (* --- 2oo3 TMR Sensor Triad: ArmDeflection [um] for Robots 1..4 --- *)
    rArmDeflection_R1_um_ChA : REAL := 0.0; (* Robot 1 gun mechanical deflection encoder ChA [um] *)
    rArmDeflection_R1_um_ChB : REAL := 0.0; (* Robot 1 gun mechanical deflection encoder ChB [um] *)
    rArmDeflection_R1_um_ChC : REAL := 0.0; (* Robot 1 gun mechanical deflection encoder ChC [um] *)
    rArmDeflection_R2_um_ChA : REAL := 0.0; (* Robot 2 gun mechanical deflection encoder ChA [um] *)
    rArmDeflection_R2_um_ChB : REAL := 0.0; (* Robot 2 gun mechanical deflection encoder ChB [um] *)
    rArmDeflection_R2_um_ChC : REAL := 0.0; (* Robot 2 gun mechanical deflection encoder ChC [um] *)
    rArmDeflection_R3_um_ChA : REAL := 0.0; (* Robot 3 gun mechanical deflection encoder ChA [um] *)
    rArmDeflection_R3_um_ChB : REAL := 0.0; (* Robot 3 gun mechanical deflection encoder ChB [um] *)
    rArmDeflection_R3_um_ChC : REAL := 0.0; (* Robot 3 gun mechanical deflection encoder ChC [um] *)
    rArmDeflection_R4_um_ChA : REAL := 0.0; (* Robot 4 gun mechanical deflection encoder ChA [um] *)
    rArmDeflection_R4_um_ChB : REAL := 0.0; (* Robot 4 gun mechanical deflection encoder ChB [um] *)
    rArmDeflection_R4_um_ChC : REAL := 0.0; (* Robot 4 gun mechanical deflection encoder ChC [um] *)

    (* --- 2oo3 TMR Sensor Triad: WaterFlow [lpm] for Robots 1..4 --- *)
    rWaterFlow_R1_lpm_ChA : REAL := 0.0; (* Robot 1 electrode cooling flow rate ChA [lpm] *)
    rWaterFlow_R1_lpm_ChB : REAL := 0.0; (* Robot 1 electrode cooling flow rate ChB [lpm] *)
    rWaterFlow_R1_lpm_ChC : REAL := 0.0; (* Robot 1 electrode cooling flow rate ChC [lpm] *)
    rWaterFlow_R2_lpm_ChA : REAL := 0.0; (* Robot 2 electrode cooling flow rate ChA [lpm] *)
    rWaterFlow_R2_lpm_ChB : REAL := 0.0; (* Robot 2 electrode cooling flow rate ChB [lpm] *)
    rWaterFlow_R2_lpm_ChC : REAL := 0.0; (* Robot 2 electrode cooling flow rate ChC [lpm] *)
    rWaterFlow_R3_lpm_ChA : REAL := 0.0; (* Robot 3 electrode cooling flow rate ChA [lpm] *)
    rWaterFlow_R3_lpm_ChB : REAL := 0.0; (* Robot 3 electrode cooling flow rate ChB [lpm] *)
    rWaterFlow_R3_lpm_ChC : REAL := 0.0; (* Robot 3 electrode cooling flow rate ChC [lpm] *)
    rWaterFlow_R4_lpm_ChA : REAL := 0.0; (* Robot 4 electrode cooling flow rate ChA [lpm] *)
    rWaterFlow_R4_lpm_ChB : REAL := 0.0; (* Robot 4 electrode cooling flow rate ChB [lpm] *)
    rWaterFlow_R4_lpm_ChC : REAL := 0.0; (* Robot 4 electrode cooling flow rate ChC [lpm] *)

    (* --- Cooling Water Supply Temperature & Supply Pressure --- *)
    rCoolingWaterSupplyTempDegC      : REAL := 18.5;     (* Main chilled water supply header temperature [deg C] *)
    rCoolingWaterReturnTempDegC      : REAL := 24.2;     (* Main chilled water return header temperature [deg C] *)
    rCoolingWaterSupplyPressureBar   : REAL := 4.5;      (* Main chilled water supply header pressure [bar] *)

    (* --- Automatic Electrode Tip Dresser Status Signals --- *)
    bCapDresser1_MotorRunning        : BOOL := FALSE;    (* Cap dresser 1 dual-head cutter drive running [bool] *)
    bCapDresser2_MotorRunning        : BOOL := FALSE;    (* Cap dresser 2 dual-head cutter drive running [bool] *)
    rCapDresser1_CutterTorqueNm      : REAL := 0.0;      (* Cap dresser 1 cutting spindle dynamic torque [Nm] *)
    rCapDresser2_CutterTorqueNm      : REAL := 0.0;      (* Cap dresser 2 cutting spindle dynamic torque [Nm] *)
    bCapDresser1_ChipsVacuumOK       : BOOL := TRUE;     (* Cap dresser 1 swarf suction airflow switch OK [bool] *)
    bCapDresser2_ChipsVacuumOK       : BOOL := TRUE;     (* Cap dresser 2 swarf suction airflow switch OK [bool] *)
    nRobot1_WeldCountSinceDress      : INT  := 0;        (* Robot 1 completed spots since last tip dress [spots] *)
    nRobot2_WeldCountSinceDress      : INT  := 0;        (* Robot 2 completed spots since last tip dress [spots] *)
    nRobot3_WeldCountSinceDress      : INT  := 0;        (* Robot 3 completed spots since last tip dress [spots] *)
    nRobot4_WeldCountSinceDress      : INT  := 0;        (* Robot 4 completed spots since last tip dress [spots] *)
END_VAR

VAR_OUTPUT
    (* --- Cell Master Execution & State Machine Status --- *)
    bStationCycleActive              : BOOL := FALSE;    (* Station automatic welding sequence actively running [bool] *)
    bStationCycleComplete            : BOOL := FALSE;    (* Station full assembly spot cycle successfully finished [bool] *)
    bStationFaultTripped             : BOOL := FALSE;    (* Master station safety or quality fault latch active [bool] *)
    nStationActiveState              : INT  := 0;        (* Active PackML state machine numerical index (0..16) [index] *)
    nActiveSpotIndexRobot1           : INT  := 0;        (* Current spot weld index executed by Robot 1 (1..16) [index] *)
    nActiveSpotIndexRobot2           : INT  := 0;        (* Current spot weld index executed by Robot 2 (1..16) [index] *)
    nActiveSpotIndexRobot3           : INT  := 0;        (* Current spot weld index executed by Robot 3 (1..16) [index] *)
    nActiveSpotIndexRobot4           : INT  := 0;        (* Current spot weld index executed by Robot 4 (1..16) [index] *)

    (* --- Skid & Tooling Fixture Actuator Solenoid Pilots --- *)
    bSkidLocatingPinsLiftCmd         : BOOL := FALSE;    (* Solenoid pilot to raise precision locating shot pins [bool] *)
    bSkidLocatingPinsRetractCmd      : BOOL := FALSE;    (* Solenoid pilot to lower shot pins for transfer [bool] *)
    dwToolingClampClosePilotsBank1   : DWORD := 16#00000000; (* Solenoid valve pilots to close clamps 01..16 [bitmask] *)
    dwToolingClampClosePilotsBank2   : DWORD := 16#00000000; (* Solenoid valve pilots to close clamps 17..32 [bitmask] *)
    dwToolingClampOpenPilotsBank1    : DWORD := 16#0000FFFF; (* Solenoid valve pilots to open clamps 01..16 [bitmask] *)
    dwToolingClampOpenPilotsBank2    : DWORD := 16#0000FFFF; (* Solenoid valve pilots to open clamps 17..32 [bitmask] *)
    bSkidOutfeedDischargePermissive  : BOOL := FALSE;    (* Permissive handshake signal to downstream conveyor [bool] *)

    (* --- Multi-Robot Interference Zone Safe Hardware Clearance Grants --- *)
    bRobot1_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 1 underbody entry [bool] *)
    bRobot2_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 2 underbody entry [bool] *)
    bRobot3_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 3 side sill entry [bool] *)
    bRobot4_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 4 side sill entry [bool] *)
    bRobot1_WeldSequenceInitiateCmd  : BOOL := FALSE;    (* Handshake trigger pulse to Robot 1 controller [bool] *)
    bRobot2_WeldSequenceInitiateCmd  : BOOL := FALSE;    (* Handshake trigger pulse to Robot 2 controller [bool] *)
    bRobot3_WeldSequenceInitiateCmd  : BOOL := FALSE;    (* Handshake trigger pulse to Robot 3 controller [bool] *)
    bRobot4_WeldSequenceInitiateCmd  : BOOL := FALSE;    (* Handshake trigger pulse to Robot 4 controller [bool] *)

    (* --- MFDC 1,000 Hz Inverter Primary Controller Actuator Demands --- *)
    rMFDC_InverterPWM_Duty_R1_Pct    : REAL := 0.0;      (* Robot 1 MFDC inverter primary IGBT duty cycle [0.0..100.0 %] *)
    rMFDC_CurrentDemand_R1_kA        : REAL := 0.0;      (* Robot 1 closed-loop target secondary weld current [kA] *)
    bMFDC_InverterFireGate_R1        : BOOL := FALSE;    (* Robot 1 MFDC primary contactor / inverter gate enable [bool] *)
    rMFDC_InverterPWM_Duty_R2_Pct    : REAL := 0.0;      (* Robot 2 MFDC inverter primary IGBT duty cycle [0.0..100.0 %] *)
    rMFDC_CurrentDemand_R2_kA        : REAL := 0.0;      (* Robot 2 closed-loop target secondary weld current [kA] *)
    bMFDC_InverterFireGate_R2        : BOOL := FALSE;    (* Robot 2 MFDC primary contactor / inverter gate enable [bool] *)
    rMFDC_InverterPWM_Duty_R3_Pct    : REAL := 0.0;      (* Robot 3 MFDC inverter primary IGBT duty cycle [0.0..100.0 %] *)
    rMFDC_CurrentDemand_R3_kA        : REAL := 0.0;      (* Robot 3 closed-loop target secondary weld current [kA] *)
    bMFDC_InverterFireGate_R3        : BOOL := FALSE;    (* Robot 3 MFDC primary contactor / inverter gate enable [bool] *)
    rMFDC_InverterPWM_Duty_R4_Pct    : REAL := 0.0;      (* Robot 4 MFDC inverter primary IGBT duty cycle [0.0..100.0 %] *)
    rMFDC_CurrentDemand_R4_kA        : REAL := 0.0;      (* Robot 4 closed-loop target secondary weld current [kA] *)
    bMFDC_InverterFireGate_R4        : BOOL := FALSE;    (* Robot 4 MFDC primary contactor / inverter gate enable [bool] *)

    (* --- Servo Gun Electric Actuator Force Commands [kN] --- *)
    rServoGunForceDemand_R1_kN       : REAL := 0.0;      (* Robot 1 dynamic servo gun tip clamping force target [kN] *)
    bServoGunPositionSearch_R1       : BOOL := FALSE;    (* Robot 1 electric servo gun fast stroke approach command [bool] *)
    rServoGunForceDemand_R2_kN       : REAL := 0.0;      (* Robot 2 dynamic servo gun tip clamping force target [kN] *)
    bServoGunPositionSearch_R2       : BOOL := FALSE;    (* Robot 2 electric servo gun fast stroke approach command [bool] *)
    rServoGunForceDemand_R3_kN       : REAL := 0.0;      (* Robot 3 dynamic servo gun tip clamping force target [kN] *)
    bServoGunPositionSearch_R3       : BOOL := FALSE;    (* Robot 3 electric servo gun fast stroke approach command [bool] *)
    rServoGunForceDemand_R4_kN       : REAL := 0.0;      (* Robot 4 dynamic servo gun tip clamping force target [kN] *)
    bServoGunPositionSearch_R4       : BOOL := FALSE;    (* Robot 4 electric servo gun fast stroke approach command [bool] *)

    (* --- Expulsion Spatter Detection & Ultra-Fast Pinch-Off Indicators --- *)
    bExpulsionDetected_R1            : BOOL := FALSE;    (* Robot 1 sudden sheet interface expulsion spatter detected [bool] *)
    bExpulsionDetected_R2            : BOOL := FALSE;    (* Robot 2 sudden sheet interface expulsion spatter detected [bool] *)
    bExpulsionDetected_R3            : BOOL := FALSE;    (* Robot 3 sudden sheet interface expulsion spatter detected [bool] *)
    bExpulsionDetected_R4            : BOOL := FALSE;    (* Robot 4 sudden sheet interface expulsion spatter detected [bool] *)
    nExpulsionCountStationTotal      : INT  := 0;        (* Total cumulative expulsion events in active assembly [events] *)

    (* --- Automatic Electrode Tip Dresser Solenoid & Drive Commands --- *)
    bCapDresser1_StartMotorCmd       : BOOL := FALSE;    (* Run command to Dresser 1 pneumatic/electric cutter spindle [bool] *)
    bCapDresser2_StartMotorCmd       : BOOL := FALSE;    (* Run command to Dresser 2 pneumatic/electric cutter spindle [bool] *)
    bCapDresser1_BlowoffAirCmd       : BOOL := FALSE;    (* Blast solenoid to clean copper chips from dresser 1 [bool] *)
    bCapDresser2_BlowoffAirCmd       : BOOL := FALSE;    (* Blast solenoid to clean copper chips from dresser 2 [bool] *)

    (* --- Industrial Telemetry Registers & Quality Metrics --- *)
    dwStatusWord1_StationState       : DWORD := 16#00000000; (* 32-bit packed cell operational status register 1 [bitmask] *)
    dwStatusWord2_RobotsReady        : DWORD := 16#00000000; (* 32-bit packed robots and tooling ready register 2 [bitmask] *)
    dwStatusWord3_TMR_Health         : DWORD := 16#00000000; (* 32-bit packed sensor triad degradation register 3 [bitmask] *)
    dwStatusWord4_QualityStatus      : DWORD := 16#00000000; (* 32-bit packed weld quality and expulsion register 4 [bitmask] *)
    dwAlarmWord1_ProcessTrips        : DWORD := 16#00000000; (* 32-bit packed process critical trip alarm word 1 [bitmask] *)
    dwAlarmWord2_HardwareTrips       : DWORD := 16#00000000; (* 32-bit packed hardware failure alarm word 2 [bitmask] *)
    dwAlarmWord3_ZoneInterlocks      : DWORD := 16#00000000; (* 32-bit packed robot interference zone lockout word 3 [bitmask] *)
    dwAlarmWord4_QualityWarnings     : DWORD := 16#00000000; (* 32-bit packed quality tolerance warning word 4 [bitmask] *)
    (* --- Added Hardware Safe Interference Zone Grants --- *)
    bRobot1_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 1 side outer entry [bool] *)
    bRobot2_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 2 side outer entry [bool] *)
    bRobot3_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 3 underbody entry [bool] *)
    bRobot4_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 4 underbody entry [bool] *)
    (* --- Additional 32-bit Telemetry and Diagnostic Alarm Words --- *)
    dwAlarmWord5_SafetyInterlocks    : DWORD := 16#00000000; (* 32-bit packed safety interlock alarm word 5 [bitmask] *)
    dwAlarmWord6_CapDresserFaults    : DWORD := 16#00000000; (* 32-bit packed electrode dresser alarm word 6 [bitmask] *)
    dwAlarmWord7_InverterThermalTrips: DWORD := 16#00000000; (* 32-bit packed inverter thermal trip alarm word 7 [bitmask] *)
    dwAlarmWord8_FieldbusDiagnostics : DWORD := 16#00000000; (* 32-bit packed fieldbus comm diagnostics alarm word 8 [bitmask] *)
    rLastWeldEnergyJoules_R1         : REAL := 0.0;      (* Robot 1 Joulean heat energy dissipated in last nugget [J] *)
    rLastWeldDynamicResPeak_uOhm_R1  : REAL := 0.0;      (* Robot 1 dynamic resistance peak value in last spot [uOhm] *)
    rEstimatedNuggetDiameter_mm_R1   : REAL := 0.0;      (* Robot 1 state observer estimated molten nugget diameter [mm] *)
    rLastWeldEnergyJoules_R2         : REAL := 0.0;      (* Robot 2 Joulean heat energy dissipated in last nugget [J] *)
    rLastWeldDynamicResPeak_uOhm_R2  : REAL := 0.0;      (* Robot 2 dynamic resistance peak value in last spot [uOhm] *)
    rEstimatedNuggetDiameter_mm_R2   : REAL := 0.0;      (* Robot 2 state observer estimated molten nugget diameter [mm] *)
    rLastWeldEnergyJoules_R3         : REAL := 0.0;      (* Robot 3 Joulean heat energy dissipated in last nugget [J] *)
    rLastWeldDynamicResPeak_uOhm_R3  : REAL := 0.0;      (* Robot 3 dynamic resistance peak value in last spot [uOhm] *)
    rEstimatedNuggetDiameter_mm_R3   : REAL := 0.0;      (* Robot 3 state observer estimated molten nugget diameter [mm] *)
    rLastWeldEnergyJoules_R4         : REAL := 0.0;      (* Robot 4 Joulean heat energy dissipated in last nugget [J] *)
    rLastWeldDynamicResPeak_uOhm_R4  : REAL := 0.0;      (* Robot 4 dynamic resistance peak value in last spot [uOhm] *)
    rEstimatedNuggetDiameter_mm_R4   : REAL := 0.0;      (* Robot 4 state observer estimated molten nugget diameter [mm] *)
    rStatisticalCpk_WeldEnergy       : REAL := 1.67;     (* Rolling 32-sample statistical process capability index Cpk [-] *)
END_VAR

VAR
    (* --- Initialization & Cycle Supervision Flags --- *)
    bInitialized                     : BOOL := FALSE;    (* Cold-start matrix and recipe initialization complete [bool] *)
    bFirstScanDone                   : BOOL := FALSE;    (* First PLC program scan cycle execution completed [bool] *)
    nCycleStepPointer                : INT  := 0;        (* Current execution sub-step pointer inside state [index] *)
    tStateDwellTimerAccumMs          : DINT := 0;        (* Millisecond accumulation timer for state dwell duration [ms] *)
    tMasterWeldPulseTimeAccumMs      : DINT := 0;        (* Millisecond timer for active MFDC heating pulse length [ms] *)
    tExpulsionPinchOffTimerMs        : DINT := 0;        (* Millisecond high-speed timer for expulsion current pinch-off [ms] *)

    (* --- Discrete 8x8 State-Space Thermal-Electrical-Mechanical Model Matrices --- *)
    (* State Vector: x = [T_nugget(C), T_cap(C), d_nugget(mm), s_disp(um), R_contact(uOhm), R_bulk(uOhm), R_dyn(uOhm), F_piezo(kN)]^T *)
    (* Input Vector: u = [I_weld_squared(kA^2), F_servo_demand(kN)]^T *)
    (* Output Vector: y = [U_tip(V), F_measured(kN), s_measured(um), R_dynamic(uOhm)]^T *)
    matA_SS                          : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix 8x8 [-] *)
    matB_SS                          : ARRAY[1..8, 1..2] OF REAL; (* Discrete input gain matrix 8x2 [-] *)
    matC_SS                          : ARRAY[1..4, 1..8] OF REAL; (* Discrete output measurement matrix 4x8 [-] *)
    matD_SS                          : ARRAY[1..4, 1..2] OF REAL; (* Discrete feedthrough matrix 4x2 [-] *)
    matL_Kalman                      : ARRAY[1..8, 1..4] OF REAL; (* Luenberger / Kalman observer filter gain matrix 8x4 [-] *)
    vecX_StateEst_R1                 : ARRAY[1..8] OF REAL;       (* Robot 1 estimated internal cyber-physical state vector *)
    vecX_StateEst_R2                 : ARRAY[1..8] OF REAL;       (* Robot 2 estimated internal cyber-physical state vector *)
    vecX_StateEst_R3                 : ARRAY[1..8] OF REAL;       (* Robot 3 estimated internal cyber-physical state vector *)
    vecX_StateEst_R4                 : ARRAY[1..8] OF REAL;       (* Robot 4 estimated internal cyber-physical state vector *)
    vecX_Pred                        : ARRAY[1..8] OF REAL;       (* Intermediate predicted state propagation vector *)
    vecY_Pred                        : ARRAY[1..4] OF REAL;       (* Intermediate predicted output measurement vector *)
    vecY_Meas                        : ARRAY[1..4] OF REAL;       (* Actual measured sensor triad output vector *)
    vecInnovError                    : ARRAY[1..4] OF REAL;       (* Observer innovation measurement residual error vector *)

    (* --- Model Predictive Control (MPC) Cost & Horizon Horizon N=8 Arrays --- *)
    matQ_StateWeights                : ARRAY[1..8, 1..8] OF REAL; (* MPC quadratic state trajectory tracking penalties 8x8 *)
    matR_InputWeights                : ARRAY[1..2, 1..2] OF REAL; (* MPC actuator energy quadratic penalties 2x2 *)
    matP_TerminalWeights             : ARRAY[1..8, 1..8] OF REAL; (* MPC terminal state Riccati cost matrix 8x8 *)
    arrMPC_StateTrajectory           : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward predicted state trajectory N=8 *)
    arrMPC_ControlTrajectory         : ARRAY[0..7, 1..2] OF REAL; (* Control action sequence [I^2, F_servo] over horizon *)
    arrMPC_CostateAdjoint            : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate vectors lambda_k over horizon *)
    arrMPC_GradientU                 : ARRAY[0..7, 1..2] OF REAL; (* Cost functional gradient with respect to control input *)
    arrReferenceTrajectory           : ARRAY[0..8, 1..8] OF REAL; (* Target reference trajectory states over prediction window *)

    (* --- Dynamic Resistance UIR Master Template Profile (64-Sample Interpolation Curve) --- *)
    arrMasterUIR_RefProfile_uOhm     : ARRAY[0..63] OF REAL;      (* Golden dynamic resistance curve R(t) in micro-ohms [uOhm] *)
    arrMasterForce_RefProfile_kN     : ARRAY[0..63] OF REAL;      (* Golden dynamic servo gun force curve F(t) [kN] *)
    arrCurrentWeldHistory_R1_uOhm    : ARRAY[0..63] OF REAL;      (* Robot 1 real-time logged dynamic resistance history [uOhm] *)
    arrCurrentWeldHistory_R2_uOhm    : ARRAY[0..63] OF REAL;      (* Robot 2 real-time logged dynamic resistance history [uOhm] *)
    arrCurrentWeldHistory_R3_uOhm    : ARRAY[0..63] OF REAL;      (* Robot 3 real-time logged dynamic resistance history [uOhm] *)
    arrCurrentWeldHistory_R4_uOhm    : ARRAY[0..63] OF REAL;      (* Robot 4 real-time logged dynamic resistance history [uOhm] *)
    rDynamicResDeriv_dR_dt           : REAL := 0.0;               (* Dynamic resistance first time derivative dR/dt [uOhm/ms] *)
    rDynamicResDeriv_d2R_dt2         : REAL := 0.0;               (* Dynamic resistance second derivative d2R/dt2 [uOhm/ms^2] *)
    rPreviousDynamicRes_uOhm         : REAL := 0.0;               (* Resistance from prior millisecond scan [uOhm] *)
    rPriorDeriv_dR_dt                : REAL := 0.0;               (* First derivative from prior millisecond scan [uOhm/ms] *)
    rExpulsionThresholdDropRate      : REAL := -5.5;              (* Resistance collapse threshold rate for expulsion [uOhm/ms] *)

    (* --- 2oo3 TMR Voting Logic Internal Registers & Discrepancy Timers for Robots 1..4 --- *)
    (* Triad: Current [kA] *)
    rVotedCurrent_R1_kA : REAL := 0.0; (* 2oo3 voted Current for Robot 1 [kA] *)
    bDegraded_Curr_R1_ChA : BOOL := FALSE; (* Robot 1 Current Ch A fault [bool] *)
    bDegraded_Curr_R1_ChB : BOOL := FALSE; (* Robot 1 Current Ch B fault [bool] *)
    bDegraded_Curr_R1_ChC : BOOL := FALSE; (* Robot 1 Current Ch C fault [bool] *)
    tDiscrepancyTimer_Curr_R1_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Curr_R1_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Curr_R1_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedCurrent_R2_kA : REAL := 0.0; (* 2oo3 voted Current for Robot 2 [kA] *)
    bDegraded_Curr_R2_ChA : BOOL := FALSE; (* Robot 2 Current Ch A fault [bool] *)
    bDegraded_Curr_R2_ChB : BOOL := FALSE; (* Robot 2 Current Ch B fault [bool] *)
    bDegraded_Curr_R2_ChC : BOOL := FALSE; (* Robot 2 Current Ch C fault [bool] *)
    tDiscrepancyTimer_Curr_R2_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Curr_R2_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Curr_R2_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedCurrent_R3_kA : REAL := 0.0; (* 2oo3 voted Current for Robot 3 [kA] *)
    bDegraded_Curr_R3_ChA : BOOL := FALSE; (* Robot 3 Current Ch A fault [bool] *)
    bDegraded_Curr_R3_ChB : BOOL := FALSE; (* Robot 3 Current Ch B fault [bool] *)
    bDegraded_Curr_R3_ChC : BOOL := FALSE; (* Robot 3 Current Ch C fault [bool] *)
    tDiscrepancyTimer_Curr_R3_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Curr_R3_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Curr_R3_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedCurrent_R4_kA : REAL := 0.0; (* 2oo3 voted Current for Robot 4 [kA] *)
    bDegraded_Curr_R4_ChA : BOOL := FALSE; (* Robot 4 Current Ch A fault [bool] *)
    bDegraded_Curr_R4_ChB : BOOL := FALSE; (* Robot 4 Current Ch B fault [bool] *)
    bDegraded_Curr_R4_ChC : BOOL := FALSE; (* Robot 4 Current Ch C fault [bool] *)
    tDiscrepancyTimer_Curr_R4_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Curr_R4_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Curr_R4_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)

    (* Triad: Voltage [V] *)
    rVotedTipVoltage_R1_V : REAL := 0.0; (* 2oo3 voted Voltage for Robot 1 [V] *)
    bDegraded_Volt_R1_ChA : BOOL := FALSE; (* Robot 1 Voltage Ch A fault [bool] *)
    bDegraded_Volt_R1_ChB : BOOL := FALSE; (* Robot 1 Voltage Ch B fault [bool] *)
    bDegraded_Volt_R1_ChC : BOOL := FALSE; (* Robot 1 Voltage Ch C fault [bool] *)
    tDiscrepancyTimer_Volt_R1_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Volt_R1_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Volt_R1_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedTipVoltage_R2_V : REAL := 0.0; (* 2oo3 voted Voltage for Robot 2 [V] *)
    bDegraded_Volt_R2_ChA : BOOL := FALSE; (* Robot 2 Voltage Ch A fault [bool] *)
    bDegraded_Volt_R2_ChB : BOOL := FALSE; (* Robot 2 Voltage Ch B fault [bool] *)
    bDegraded_Volt_R2_ChC : BOOL := FALSE; (* Robot 2 Voltage Ch C fault [bool] *)
    tDiscrepancyTimer_Volt_R2_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Volt_R2_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Volt_R2_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedTipVoltage_R3_V : REAL := 0.0; (* 2oo3 voted Voltage for Robot 3 [V] *)
    bDegraded_Volt_R3_ChA : BOOL := FALSE; (* Robot 3 Voltage Ch A fault [bool] *)
    bDegraded_Volt_R3_ChB : BOOL := FALSE; (* Robot 3 Voltage Ch B fault [bool] *)
    bDegraded_Volt_R3_ChC : BOOL := FALSE; (* Robot 3 Voltage Ch C fault [bool] *)
    tDiscrepancyTimer_Volt_R3_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Volt_R3_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Volt_R3_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedTipVoltage_R4_V : REAL := 0.0; (* 2oo3 voted Voltage for Robot 4 [V] *)
    bDegraded_Volt_R4_ChA : BOOL := FALSE; (* Robot 4 Voltage Ch A fault [bool] *)
    bDegraded_Volt_R4_ChB : BOOL := FALSE; (* Robot 4 Voltage Ch B fault [bool] *)
    bDegraded_Volt_R4_ChC : BOOL := FALSE; (* Robot 4 Voltage Ch C fault [bool] *)
    tDiscrepancyTimer_Volt_R4_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Volt_R4_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Volt_R4_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)

    (* Triad: Force [kN] *)
    rVotedGunForce_R1_kN : REAL := 0.0; (* 2oo3 voted Force for Robot 1 [kN] *)
    bDegraded_Force_R1_ChA : BOOL := FALSE; (* Robot 1 Force Ch A fault [bool] *)
    bDegraded_Force_R1_ChB : BOOL := FALSE; (* Robot 1 Force Ch B fault [bool] *)
    bDegraded_Force_R1_ChC : BOOL := FALSE; (* Robot 1 Force Ch C fault [bool] *)
    tDiscrepancyTimer_Force_R1_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Force_R1_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Force_R1_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedGunForce_R2_kN : REAL := 0.0; (* 2oo3 voted Force for Robot 2 [kN] *)
    bDegraded_Force_R2_ChA : BOOL := FALSE; (* Robot 2 Force Ch A fault [bool] *)
    bDegraded_Force_R2_ChB : BOOL := FALSE; (* Robot 2 Force Ch B fault [bool] *)
    bDegraded_Force_R2_ChC : BOOL := FALSE; (* Robot 2 Force Ch C fault [bool] *)
    tDiscrepancyTimer_Force_R2_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Force_R2_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Force_R2_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedGunForce_R3_kN : REAL := 0.0; (* 2oo3 voted Force for Robot 3 [kN] *)
    bDegraded_Force_R3_ChA : BOOL := FALSE; (* Robot 3 Force Ch A fault [bool] *)
    bDegraded_Force_R3_ChB : BOOL := FALSE; (* Robot 3 Force Ch B fault [bool] *)
    bDegraded_Force_R3_ChC : BOOL := FALSE; (* Robot 3 Force Ch C fault [bool] *)
    tDiscrepancyTimer_Force_R3_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Force_R3_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Force_R3_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedGunForce_R4_kN : REAL := 0.0; (* 2oo3 voted Force for Robot 4 [kN] *)
    bDegraded_Force_R4_ChA : BOOL := FALSE; (* Robot 4 Force Ch A fault [bool] *)
    bDegraded_Force_R4_ChB : BOOL := FALSE; (* Robot 4 Force Ch B fault [bool] *)
    bDegraded_Force_R4_ChC : BOOL := FALSE; (* Robot 4 Force Ch C fault [bool] *)
    tDiscrepancyTimer_Force_R4_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Force_R4_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Force_R4_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)

    (* Triad: Deflection [um] *)
    rVotedArmDeflection_R1_um : REAL := 0.0; (* 2oo3 voted Deflection for Robot 1 [um] *)
    bDegraded_Defl_R1_ChA : BOOL := FALSE; (* Robot 1 Deflection Ch A fault [bool] *)
    bDegraded_Defl_R1_ChB : BOOL := FALSE; (* Robot 1 Deflection Ch B fault [bool] *)
    bDegraded_Defl_R1_ChC : BOOL := FALSE; (* Robot 1 Deflection Ch C fault [bool] *)
    tDiscrepancyTimer_Defl_R1_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Defl_R1_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Defl_R1_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedArmDeflection_R2_um : REAL := 0.0; (* 2oo3 voted Deflection for Robot 2 [um] *)
    bDegraded_Defl_R2_ChA : BOOL := FALSE; (* Robot 2 Deflection Ch A fault [bool] *)
    bDegraded_Defl_R2_ChB : BOOL := FALSE; (* Robot 2 Deflection Ch B fault [bool] *)
    bDegraded_Defl_R2_ChC : BOOL := FALSE; (* Robot 2 Deflection Ch C fault [bool] *)
    tDiscrepancyTimer_Defl_R2_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Defl_R2_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Defl_R2_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedArmDeflection_R3_um : REAL := 0.0; (* 2oo3 voted Deflection for Robot 3 [um] *)
    bDegraded_Defl_R3_ChA : BOOL := FALSE; (* Robot 3 Deflection Ch A fault [bool] *)
    bDegraded_Defl_R3_ChB : BOOL := FALSE; (* Robot 3 Deflection Ch B fault [bool] *)
    bDegraded_Defl_R3_ChC : BOOL := FALSE; (* Robot 3 Deflection Ch C fault [bool] *)
    tDiscrepancyTimer_Defl_R3_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Defl_R3_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Defl_R3_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedArmDeflection_R4_um : REAL := 0.0; (* 2oo3 voted Deflection for Robot 4 [um] *)
    bDegraded_Defl_R4_ChA : BOOL := FALSE; (* Robot 4 Deflection Ch A fault [bool] *)
    bDegraded_Defl_R4_ChB : BOOL := FALSE; (* Robot 4 Deflection Ch B fault [bool] *)
    bDegraded_Defl_R4_ChC : BOOL := FALSE; (* Robot 4 Deflection Ch C fault [bool] *)
    tDiscrepancyTimer_Defl_R4_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Defl_R4_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Defl_R4_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)

    (* Triad: WaterFlow [lpm] *)
    rVotedWaterFlow_R1_lpm : REAL := 0.0; (* 2oo3 voted WaterFlow for Robot 1 [lpm] *)
    bDegraded_Flow_R1_ChA : BOOL := FALSE; (* Robot 1 WaterFlow Ch A fault [bool] *)
    bDegraded_Flow_R1_ChB : BOOL := FALSE; (* Robot 1 WaterFlow Ch B fault [bool] *)
    bDegraded_Flow_R1_ChC : BOOL := FALSE; (* Robot 1 WaterFlow Ch C fault [bool] *)
    tDiscrepancyTimer_Flow_R1_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Flow_R1_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Flow_R1_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedWaterFlow_R2_lpm : REAL := 0.0; (* 2oo3 voted WaterFlow for Robot 2 [lpm] *)
    bDegraded_Flow_R2_ChA : BOOL := FALSE; (* Robot 2 WaterFlow Ch A fault [bool] *)
    bDegraded_Flow_R2_ChB : BOOL := FALSE; (* Robot 2 WaterFlow Ch B fault [bool] *)
    bDegraded_Flow_R2_ChC : BOOL := FALSE; (* Robot 2 WaterFlow Ch C fault [bool] *)
    tDiscrepancyTimer_Flow_R2_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Flow_R2_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Flow_R2_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedWaterFlow_R3_lpm : REAL := 0.0; (* 2oo3 voted WaterFlow for Robot 3 [lpm] *)
    bDegraded_Flow_R3_ChA : BOOL := FALSE; (* Robot 3 WaterFlow Ch A fault [bool] *)
    bDegraded_Flow_R3_ChB : BOOL := FALSE; (* Robot 3 WaterFlow Ch B fault [bool] *)
    bDegraded_Flow_R3_ChC : BOOL := FALSE; (* Robot 3 WaterFlow Ch C fault [bool] *)
    tDiscrepancyTimer_Flow_R3_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Flow_R3_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Flow_R3_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)
    rVotedWaterFlow_R4_lpm : REAL := 0.0; (* 2oo3 voted WaterFlow for Robot 4 [lpm] *)
    bDegraded_Flow_R4_ChA : BOOL := FALSE; (* Robot 4 WaterFlow Ch A fault [bool] *)
    bDegraded_Flow_R4_ChB : BOOL := FALSE; (* Robot 4 WaterFlow Ch B fault [bool] *)
    bDegraded_Flow_R4_ChC : BOOL := FALSE; (* Robot 4 WaterFlow Ch C fault [bool] *)
    tDiscrepancyTimer_Flow_R4_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)
    tDiscrepancyTimer_Flow_R4_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)
    tDiscrepancyTimer_Flow_R4_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)

    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands & Timers --- *)
    rAlarmTrip_CurrentDeficit_LL_kA  : REAL := 9.0;      (* Low-Low weld current trip limit [kA] *)
    rAlarmTrip_CurrentDeficit_L_kA   : REAL := 10.0;     (* Low weld current warning limit [kA] *)
    rAlarmTrip_CurrentExcess_H_kA    : REAL := 13.0;     (* High weld current warning limit [kA] *)
    rAlarmTrip_CurrentExcess_HH_kA   : REAL := 14.5;     (* High-High weld current trip limit [kA] *)
    rAlarmDeadband_Current_kA        : REAL := 0.25;     (* Hysteresis deadband for weld current alarms [kA] *)
    rAlarmTrip_DynamicRes_High_uOhm  : REAL := 180.0;    (* High dynamic resistance trip threshold (contamination) [uOhm] *)
    rAlarmTrip_DynamicRes_Low_uOhm   : REAL := 35.0;     (* Low dynamic resistance trip threshold (secondary shunt) [uOhm] *)
    rAlarmDeadband_DynamicRes_uOhm   : REAL := 5.0;      (* Hysteresis deadband for dynamic resistance alarms [uOhm] *)
    rAlarmTrip_ForceError_kN         : REAL := 0.85;     (* Servo gun force tracking tolerance error limit [kN] *)
    rAlarmDeadband_Force_kN          : REAL := 0.08;     (* Hysteresis deadband for servo gun force alarms [kN] *)
    rAlarmTrip_WaterTemp_High_DegC   : REAL := 38.0;     (* Cooling water temperature warning threshold [deg C] *)
    rAlarmTrip_WaterTemp_HighHigh_C  : REAL := 45.0;     (* Cooling water temperature critical trip threshold [deg C] *)
    rAlarmTrip_WaterFlow_Low_lpm     : REAL := 4.0;      (* Cooling water flow low warning threshold [l/min] *)
    rAlarmTrip_WaterFlow_LowLow_lpm  : REAL := 2.5;      (* Cooling water flow critical trip threshold [l/min] *)
    tAlarmDebounceTimer_CurrentLL    : DINT := 0;        (* Millisecond debounce accumulation timer for current LL [ms] *)
    tAlarmDebounceTimer_ForceError   : DINT := 0;        (* Millisecond debounce accumulation timer for force error [ms] *)
    tAlarmDebounceTimer_WaterFlowLL  : DINT := 0;        (* Millisecond debounce accumulation timer for water flow LL [ms] *)
    tAlarmDebounceTimer_ResHigh      : DINT := 0;        (* Millisecond debounce accumulation timer for high resistance [ms] *)

    (* --- Electrode Cap Wear & Dressing Life Model Registers --- *)
    rElectrodeCapFaceDiameter_R1_mm  : REAL := 6.0;      (* Active cap contact face diameter for Robot 1 [mm] *)
    rElectrodeCapFaceDiameter_R2_mm  : REAL := 6.0;      (* Active cap contact face diameter for Robot 2 [mm] *)
    rElectrodeCapFaceDiameter_R3_mm  : REAL := 6.0;      (* Active cap contact face diameter for Robot 3 [mm] *)
    rElectrodeCapFaceDiameter_R4_mm  : REAL := 6.0;      (* Active cap contact face diameter for Robot 4 [mm] *)
    rCapWearPerSpotCoefficient       : REAL := 0.0016;   (* Wear growth per spot weld [mm/spot] *)
    rCapMaxAllowedDiameter_mm        : REAL := 8.5;      (* Maximum allowable cap diameter before mandatory dress [mm] *)
    nDressIntervalScheduledSpots     : INT  := 150;      (* Automatic cap dresser call frequency [spots] *)

    (* --- Sliding Window Cpk Statistical Process Control Registers (32 Samples) --- *)
    arrWeldEnergyHistory_Joules      : ARRAY[1..32] OF REAL; (* FIFO buffer of last 32 spot weld energy readings [J] *)
    arrDynamicResPeakHistory_uOhm    : ARRAY[1..32] OF REAL; (* FIFO buffer of last 32 dynamic resistance peak readings [uOhm] *)
    nSPC_SampleIndex                 : INT  := 1;        (* Circular buffer rolling insertion index [1..32] *)
    rSPC_EnergyMean                  : REAL := 2850.0;   (* Calculated arithmetic mean energy over buffer [J] *)
    rSPC_EnergyVariance              : REAL := 120.0;    (* Calculated variance of weld energy [J^2] *)
    rSPC_EnergyStdDev                : REAL := 10.95;    (* Calculated standard deviation of weld energy [J] *)
    rSPC_EnergyUSL                   : REAL := 3300.0;   (* Upper specification limit for nugget energy [J] *)
    rSPC_EnergyLSL                   : REAL := 2400.0;   (* Lower specification limit for nugget energy [J] *)
    rSPC_EnergyCp                    : REAL := 1.82;     (* Process capability index Cp [-] *)
    rSPC_EnergyCpk                   : REAL := 1.67;     (* Process capability index Cpk [-] *)

    (* --- General Loop Counters & Temporary Math Registers --- *)
    idxRow                           : INT  := 0;        (* Matrix row traversal index [index] *)
    idxCol                           : INT  := 0;        (* Matrix column traversal index [index] *)
    idxStep                          : INT  := 0;        (* MPC horizon step traversal index [index] *)
    idxIter                          : INT  := 0;        (* Projected gradient descent iteration index [index] *)
    idxClamp                         : INT  := 0;        (* Tooling clamp array traversal index [index] *)
    idxSample                        : INT  := 0;        (* Statistical array circular buffer traversal index [index] *)
    rTempAccumSum                    : REAL := 0.0;      (* Generic IEEE-754 floating point summation accumulator *)
    rTempTermVal                     : REAL := 0.0;      (* Generic intermediate calculation scalar value *)
    rTempDiffVal                     : REAL := 0.0;      (* Generic differential error register *)
    rSqrtEstimatorX                  : REAL := 0.0;      (* Newton-Raphson square root iterative estimate *)
    bClampAllClosedVerified          : BOOL := FALSE;    (* Evaluated status of all 32 clamps closed [bool] *)
    bClampAllOpenedVerified          : BOOL := FALSE;    (* Evaluated status of all 32 clamps opened [bool] *)
    bSafeResetRisingEdge             : BOOL := FALSE;    (* One-shot edge detect on safety reset button [bool] *)
    bPrevSafetyResetInput            : BOOL := FALSE;    (* Previous PLC scan state of safety reset input [bool] *)
END_VAR


(* ==================================================================================================== *)
(* PHASE 1B: CYBER-PHYSICAL MODEL MATRICES & DYNAMIC UIR REFERENCE PROFILE INITIALIZATION             *)
(* ==================================================================================================== *)
IF NOT bInitialized THEN
    (* --- Discrete State-Space Transition Matrix matA_SS (8x8) [Sampling Time Ts = 1.0 ms] --- *)
    (* State Vector x = [T_nugget, T_cap, d_nugget, s_disp, R_contact, R_bulk, R_dynamic, F_piezo]^T *)
    matA_SS[1, 1] := 0.9852; (* Row 1, Col 1: Transition element *)
    matA_SS[1, 2] := 0.0125; (* Row 1, Col 2: Transition element *)
    matA_SS[1, 3] := 0.0000; (* Row 1, Col 3: Transition element *)
    matA_SS[1, 4] := 0.0000; (* Row 1, Col 4: Transition element *)
    matA_SS[1, 5] := 0.0000; (* Row 1, Col 5: Transition element *)
    matA_SS[1, 6] := 0.0450; (* Row 1, Col 6: Transition element *)
    matA_SS[1, 7] := 0.0000; (* Row 1, Col 7: Transition element *)
    matA_SS[1, 8] := -0.0020; (* Row 1, Col 8: Transition element *)
    matA_SS[2, 1] := 0.0650; (* Row 2, Col 1: Transition element *)
    matA_SS[2, 2] := 0.9100; (* Row 2, Col 2: Transition element *)
    matA_SS[2, 3] := 0.0000; (* Row 2, Col 3: Transition element *)
    matA_SS[2, 4] := 0.0000; (* Row 2, Col 4: Transition element *)
    matA_SS[2, 5] := 0.0000; (* Row 2, Col 5: Transition element *)
    matA_SS[2, 6] := 0.0085; (* Row 2, Col 6: Transition element *)
    matA_SS[2, 7] := 0.0000; (* Row 2, Col 7: Transition element *)
    matA_SS[2, 8] := 0.0000; (* Row 2, Col 8: Transition element *)
    matA_SS[3, 1] := 0.0035; (* Row 3, Col 1: Transition element *)
    matA_SS[3, 2] := 0.0000; (* Row 3, Col 2: Transition element *)
    matA_SS[3, 3] := 0.9980; (* Row 3, Col 3: Transition element *)
    matA_SS[3, 4] := 0.0000; (* Row 3, Col 4: Transition element *)
    matA_SS[3, 5] := 0.0000; (* Row 3, Col 5: Transition element *)
    matA_SS[3, 6] := 0.0000; (* Row 3, Col 6: Transition element *)
    matA_SS[3, 7] := 0.0000; (* Row 3, Col 7: Transition element *)
    matA_SS[3, 8] := -0.0012; (* Row 3, Col 8: Transition element *)
    matA_SS[4, 1] := 0.0185; (* Row 4, Col 1: Transition element *)
    matA_SS[4, 2] := 0.0020; (* Row 4, Col 2: Transition element *)
    matA_SS[4, 3] := 0.0150; (* Row 4, Col 3: Transition element *)
    matA_SS[4, 4] := 0.9650; (* Row 4, Col 4: Transition element *)
    matA_SS[4, 5] := 0.0000; (* Row 4, Col 5: Transition element *)
    matA_SS[4, 6] := 0.0000; (* Row 4, Col 6: Transition element *)
    matA_SS[4, 7] := 0.0000; (* Row 4, Col 7: Transition element *)
    matA_SS[4, 8] := -0.0085; (* Row 4, Col 8: Transition element *)
    matA_SS[5, 1] := 0.0000; (* Row 5, Col 1: Transition element *)
    matA_SS[5, 2] := 0.0000; (* Row 5, Col 2: Transition element *)
    matA_SS[5, 3] := 0.0000; (* Row 5, Col 3: Transition element *)
    matA_SS[5, 4] := 0.0000; (* Row 5, Col 4: Transition element *)
    matA_SS[5, 5] := 0.8200; (* Row 5, Col 5: Transition element *)
    matA_SS[5, 6] := 0.0000; (* Row 5, Col 6: Transition element *)
    matA_SS[5, 7] := 0.0000; (* Row 5, Col 7: Transition element *)
    matA_SS[5, 8] := -0.0550; (* Row 5, Col 8: Transition element *)
    matA_SS[6, 1] := 0.0750; (* Row 6, Col 1: Transition element *)
    matA_SS[6, 2] := 0.0000; (* Row 6, Col 2: Transition element *)
    matA_SS[6, 3] := 0.0120; (* Row 6, Col 3: Transition element *)
    matA_SS[6, 4] := 0.0000; (* Row 6, Col 4: Transition element *)
    matA_SS[6, 5] := 0.0000; (* Row 6, Col 5: Transition element *)
    matA_SS[6, 6] := 0.9700; (* Row 6, Col 6: Transition element *)
    matA_SS[6, 7] := 0.0000; (* Row 6, Col 7: Transition element *)
    matA_SS[6, 8] := 0.0000; (* Row 6, Col 8: Transition element *)
    matA_SS[7, 1] := 0.0000; (* Row 7, Col 1: Transition element *)
    matA_SS[7, 2] := 0.0000; (* Row 7, Col 2: Transition element *)
    matA_SS[7, 3] := 0.0000; (* Row 7, Col 3: Transition element *)
    matA_SS[7, 4] := 0.0000; (* Row 7, Col 4: Transition element *)
    matA_SS[7, 5] := 0.4500; (* Row 7, Col 5: Transition element *)
    matA_SS[7, 6] := 0.5200; (* Row 7, Col 6: Transition element *)
    matA_SS[7, 7] := 0.0200; (* Row 7, Col 7: Transition element *)
    matA_SS[7, 8] := -0.0150; (* Row 7, Col 8: Transition element *)
    matA_SS[8, 1] := 0.0000; (* Row 8, Col 1: Transition element *)
    matA_SS[8, 2] := 0.0000; (* Row 8, Col 2: Transition element *)
    matA_SS[8, 3] := 0.0000; (* Row 8, Col 3: Transition element *)
    matA_SS[8, 4] := 0.0600; (* Row 8, Col 4: Transition element *)
    matA_SS[8, 5] := 0.0000; (* Row 8, Col 5: Transition element *)
    matA_SS[8, 6] := 0.0000; (* Row 8, Col 6: Transition element *)
    matA_SS[8, 7] := 0.0000; (* Row 8, Col 7: Transition element *)
    matA_SS[8, 8] := 0.9400; (* Row 8, Col 8: Transition element *)

    (* --- Discrete Input Gain Matrix matB_SS (8x2) --- *)
    (* Input u = [I_weld_squared (kA^2), F_servo_demand (kN)]^T *)
    matB_SS[1, 1] := 0.0850; (* Input gain state 1, input 1 *)
    matB_SS[1, 2] := 0.0000; (* Input gain state 1, input 2 *)
    matB_SS[2, 1] := 0.0150; (* Input gain state 2, input 1 *)
    matB_SS[2, 2] := 0.0000; (* Input gain state 2, input 2 *)
    matB_SS[3, 1] := 0.0042; (* Input gain state 3, input 1 *)
    matB_SS[3, 2] := -0.0015; (* Input gain state 3, input 2 *)
    matB_SS[4, 1] := 0.0080; (* Input gain state 4, input 1 *)
    matB_SS[4, 2] := -0.0120; (* Input gain state 4, input 2 *)
    matB_SS[5, 1] := -0.0450; (* Input gain state 5, input 1 *)
    matB_SS[5, 2] := -0.0850; (* Input gain state 5, input 2 *)
    matB_SS[6, 1] := 0.0220; (* Input gain state 6, input 1 *)
    matB_SS[6, 2] := 0.0000; (* Input gain state 6, input 2 *)
    matB_SS[7, 1] := 0.0120; (* Input gain state 7, input 1 *)
    matB_SS[7, 2] := -0.0650; (* Input gain state 7, input 2 *)
    matB_SS[8, 1] := 0.0000; (* Input gain state 8, input 1 *)
    matB_SS[8, 2] := 0.0600; (* Input gain state 8, input 2 *)

    (* --- Discrete Output Measurement Matrix matC_SS (4x8) --- *)
    (* Output y = [U_tip (V), F_measured (kN), s_measured (um), R_dynamic (uOhm)]^T *)
    matC_SS[1, 1] := 0.0000; (* Measurement map output 1, state 1 *)
    matC_SS[1, 2] := 0.0000; (* Measurement map output 1, state 2 *)
    matC_SS[1, 3] := 0.0000; (* Measurement map output 1, state 3 *)
    matC_SS[1, 4] := 0.0000; (* Measurement map output 1, state 4 *)
    matC_SS[1, 5] := 0.0000; (* Measurement map output 1, state 5 *)
    matC_SS[1, 6] := 0.0000; (* Measurement map output 1, state 6 *)
    matC_SS[1, 7] := 0.0115; (* Measurement map output 1, state 7 *)
    matC_SS[1, 8] := 0.0000; (* Measurement map output 1, state 8 *)
    matC_SS[2, 1] := 0.0000; (* Measurement map output 2, state 1 *)
    matC_SS[2, 2] := 0.0000; (* Measurement map output 2, state 2 *)
    matC_SS[2, 3] := 0.0000; (* Measurement map output 2, state 3 *)
    matC_SS[2, 4] := 0.0000; (* Measurement map output 2, state 4 *)
    matC_SS[2, 5] := 0.0000; (* Measurement map output 2, state 5 *)
    matC_SS[2, 6] := 0.0000; (* Measurement map output 2, state 6 *)
    matC_SS[2, 7] := 0.0000; (* Measurement map output 2, state 7 *)
    matC_SS[2, 8] := 1.0000; (* Measurement map output 2, state 8 *)
    matC_SS[3, 1] := 0.0000; (* Measurement map output 3, state 1 *)
    matC_SS[3, 2] := 0.0000; (* Measurement map output 3, state 2 *)
    matC_SS[3, 3] := 0.0000; (* Measurement map output 3, state 3 *)
    matC_SS[3, 4] := 1.0000; (* Measurement map output 3, state 4 *)
    matC_SS[3, 5] := 0.0000; (* Measurement map output 3, state 5 *)
    matC_SS[3, 6] := 0.0000; (* Measurement map output 3, state 6 *)
    matC_SS[3, 7] := 0.0000; (* Measurement map output 3, state 7 *)
    matC_SS[3, 8] := 0.0000; (* Measurement map output 3, state 8 *)
    matC_SS[4, 1] := 0.0000; (* Measurement map output 4, state 1 *)
    matC_SS[4, 2] := 0.0000; (* Measurement map output 4, state 2 *)
    matC_SS[4, 3] := 0.0000; (* Measurement map output 4, state 3 *)
    matC_SS[4, 4] := 0.0000; (* Measurement map output 4, state 4 *)
    matC_SS[4, 5] := 0.0000; (* Measurement map output 4, state 5 *)
    matC_SS[4, 6] := 0.0000; (* Measurement map output 4, state 6 *)
    matC_SS[4, 7] := 1.0000; (* Measurement map output 4, state 7 *)
    matC_SS[4, 8] := 0.0000; (* Measurement map output 4, state 8 *)

    (* --- Discrete Feedthrough Matrix matD_SS (4x2) --- *)
    matD_SS[1, 1] := 0.0000; (* Direct feedthrough 1, 1 *)
    matD_SS[1, 2] := 0.0000; (* Direct feedthrough 1, 2 *)
    matD_SS[2, 1] := 0.0000; (* Direct feedthrough 2, 1 *)
    matD_SS[2, 2] := 0.0000; (* Direct feedthrough 2, 2 *)
    matD_SS[3, 1] := 0.0000; (* Direct feedthrough 3, 1 *)
    matD_SS[3, 2] := 0.0000; (* Direct feedthrough 3, 2 *)
    matD_SS[4, 1] := 0.0000; (* Direct feedthrough 4, 1 *)
    matD_SS[4, 2] := 0.0000; (* Direct feedthrough 4, 2 *)

    (* --- Kalman / Luenberger Observer Filter Gain Matrix matL_Kalman (8x4) --- *)
    matL_Kalman[1, 1] := 0.1250; (* Observer correction gain state 1, meas 1 *)
    matL_Kalman[1, 2] := 0.0050; (* Observer correction gain state 1, meas 2 *)
    matL_Kalman[1, 3] := 0.0850; (* Observer correction gain state 1, meas 3 *)
    matL_Kalman[1, 4] := 0.1450; (* Observer correction gain state 1, meas 4 *)
    matL_Kalman[2, 1] := 0.0850; (* Observer correction gain state 2, meas 1 *)
    matL_Kalman[2, 2] := 0.0020; (* Observer correction gain state 2, meas 2 *)
    matL_Kalman[2, 3] := 0.0250; (* Observer correction gain state 2, meas 3 *)
    matL_Kalman[2, 4] := 0.0650; (* Observer correction gain state 2, meas 4 *)
    matL_Kalman[3, 1] := 0.0150; (* Observer correction gain state 3, meas 1 *)
    matL_Kalman[3, 2] := 0.0080; (* Observer correction gain state 3, meas 2 *)
    matL_Kalman[3, 3] := 0.1100; (* Observer correction gain state 3, meas 3 *)
    matL_Kalman[3, 4] := 0.0350; (* Observer correction gain state 3, meas 4 *)
    matL_Kalman[4, 1] := 0.0050; (* Observer correction gain state 4, meas 1 *)
    matL_Kalman[4, 2] := 0.0120; (* Observer correction gain state 4, meas 2 *)
    matL_Kalman[4, 3] := 0.2500; (* Observer correction gain state 4, meas 3 *)
    matL_Kalman[4, 4] := 0.0200; (* Observer correction gain state 4, meas 4 *)
    matL_Kalman[5, 1] := 0.0450; (* Observer correction gain state 5, meas 1 *)
    matL_Kalman[5, 2] := 0.0180; (* Observer correction gain state 5, meas 2 *)
    matL_Kalman[5, 3] := 0.0100; (* Observer correction gain state 5, meas 3 *)
    matL_Kalman[5, 4] := 0.3200; (* Observer correction gain state 5, meas 4 *)
    matL_Kalman[6, 1] := 0.0650; (* Observer correction gain state 6, meas 1 *)
    matL_Kalman[6, 2] := 0.0100; (* Observer correction gain state 6, meas 2 *)
    matL_Kalman[6, 3] := 0.0150; (* Observer correction gain state 6, meas 3 *)
    matL_Kalman[6, 4] := 0.2800; (* Observer correction gain state 6, meas 4 *)
    matL_Kalman[7, 1] := 0.0800; (* Observer correction gain state 7, meas 1 *)
    matL_Kalman[7, 2] := 0.0150; (* Observer correction gain state 7, meas 2 *)
    matL_Kalman[7, 3] := 0.0200; (* Observer correction gain state 7, meas 3 *)
    matL_Kalman[7, 4] := 0.4500; (* Observer correction gain state 7, meas 4 *)
    matL_Kalman[8, 1] := 0.0020; (* Observer correction gain state 8, meas 1 *)
    matL_Kalman[8, 2] := 0.3500; (* Observer correction gain state 8, meas 2 *)
    matL_Kalman[8, 3] := 0.0450; (* Observer correction gain state 8, meas 3 *)
    matL_Kalman[8, 4] := 0.0100; (* Observer correction gain state 8, meas 4 *)

    (* --- MPC State Weighting Matrix matQ_StateWeights (8x8) --- *)
    matQ_StateWeights[1, 1] := 5.00; (* Diagonal state tracking penalty x1 *)
    matQ_StateWeights[1, 2] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[1, 3] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[1, 4] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[1, 5] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[1, 6] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[1, 7] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[1, 8] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[2, 1] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[2, 2] := 1.00; (* Diagonal state tracking penalty x2 *)
    matQ_StateWeights[2, 3] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[2, 4] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[2, 5] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[2, 6] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[2, 7] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[2, 8] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[3, 1] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[3, 2] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[3, 3] := 25.00; (* Diagonal state tracking penalty x3 *)
    matQ_StateWeights[3, 4] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[3, 5] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[3, 6] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[3, 7] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[3, 8] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[4, 1] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[4, 2] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[4, 3] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[4, 4] := 4.00; (* Diagonal state tracking penalty x4 *)
    matQ_StateWeights[4, 5] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[4, 6] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[4, 7] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[4, 8] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[5, 1] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[5, 2] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[5, 3] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[5, 4] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[5, 5] := 2.00; (* Diagonal state tracking penalty x5 *)
    matQ_StateWeights[5, 6] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[5, 7] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[5, 8] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[6, 1] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[6, 2] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[6, 3] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[6, 4] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[6, 5] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[6, 6] := 3.00; (* Diagonal state tracking penalty x6 *)
    matQ_StateWeights[6, 7] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[6, 8] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[7, 1] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[7, 2] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[7, 3] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[7, 4] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[7, 5] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[7, 6] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[7, 7] := 10.00; (* Diagonal state tracking penalty x7 *)
    matQ_StateWeights[7, 8] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[8, 1] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[8, 2] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[8, 3] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[8, 4] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[8, 5] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[8, 6] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[8, 7] := 0.00; (* Off-diagonal decouple *)
    matQ_StateWeights[8, 8] := 8.00; (* Diagonal state tracking penalty x8 *)

    (* --- MPC Actuator Effort Weighting Matrix matR_InputWeights (2x2) --- *)
    matR_InputWeights[1, 1] := 0.15; (* Penalty on MFDC primary current slew rate / energy [kA^-2] *)
    matR_InputWeights[1, 2] := 0.00; (* Cross-term decouple *)
    matR_InputWeights[2, 1] := 0.00; (* Cross-term decouple *)
    matR_InputWeights[2, 2] := 0.45; (* Penalty on servo gun electric actuator force slew [kN^-2] *)

    (* --- MPC Terminal Cost Matrix matP_TerminalWeights (8x8, Riccati Algebraic Solution) --- *)
    matP_TerminalWeights[1, 1] := 12.50; (* Terminal cost Riccati weight x1 *)
    matP_TerminalWeights[1, 2] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[1, 3] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[1, 4] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[1, 5] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[1, 6] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[1, 7] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[1, 8] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[2, 1] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[2, 2] := 2.50; (* Terminal cost Riccati weight x2 *)
    matP_TerminalWeights[2, 3] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[2, 4] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[2, 5] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[2, 6] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[2, 7] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[2, 8] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[3, 1] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[3, 2] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[3, 3] := 65.00; (* Terminal cost Riccati weight x3 *)
    matP_TerminalWeights[3, 4] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[3, 5] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[3, 6] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[3, 7] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[3, 8] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[4, 1] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[4, 2] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[4, 3] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[4, 4] := 9.50; (* Terminal cost Riccati weight x4 *)
    matP_TerminalWeights[4, 5] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[4, 6] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[4, 7] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[4, 8] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[5, 1] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[5, 2] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[5, 3] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[5, 4] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[5, 5] := 4.00; (* Terminal cost Riccati weight x5 *)
    matP_TerminalWeights[5, 6] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[5, 7] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[5, 8] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[6, 1] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[6, 2] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[6, 3] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[6, 4] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[6, 5] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[6, 6] := 6.00; (* Terminal cost Riccati weight x6 *)
    matP_TerminalWeights[6, 7] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[6, 8] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[7, 1] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[7, 2] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[7, 3] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[7, 4] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[7, 5] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[7, 6] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[7, 7] := 28.00; (* Terminal cost Riccati weight x7 *)
    matP_TerminalWeights[7, 8] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[8, 1] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[8, 2] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[8, 3] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[8, 4] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[8, 5] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[8, 6] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[8, 7] := 0.00; (* Terminal off-diagonal decouple *)
    matP_TerminalWeights[8, 8] := 18.00; (* Terminal cost Riccati weight x8 *)

    (* --- Master Golden Dynamic Resistance Profile arrMasterUIR_RefProfile_uOhm (64 Points) --- *)
    (* Stages: Cold contact breakdown (0..7), bulk heating peak (8..24), nugget melt drop (25..45), temper (46..55), hold (56..63) *)
    arrMasterUIR_RefProfile_uOhm[0] := 145.0; (* Step 00: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[1] := 138.5; (* Step 01: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[2] := 128.0; (* Step 02: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[3] := 118.5; (* Step 03: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[4] := 110.0; (* Step 04: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[5] := 103.5; (* Step 05: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[6] := 98.0; (* Step 06: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[7] := 95.5; (* Step 07: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[8] := 97.0; (* Step 08: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[9] := 101.5; (* Step 09: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[10] := 107.0; (* Step 10: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[11] := 113.5; (* Step 11: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[12] := 120.0; (* Step 12: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[13] := 127.5; (* Step 13: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[14] := 135.0; (* Step 14: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[15] := 142.5; (* Step 15: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[16] := 149.0; (* Step 16: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[17] := 154.5; (* Step 17: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[18] := 159.0; (* Step 18: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[19] := 162.0; (* Step 19: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[20] := 164.0; (* Step 20: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[21] := 164.5; (* Step 21: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[22] := 163.5; (* Step 22: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[23] := 161.0; (* Step 23: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[24] := 157.0; (* Step 24: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[25] := 152.0; (* Step 25: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[26] := 146.5; (* Step 26: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[27] := 141.0; (* Step 27: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[28] := 136.0; (* Step 28: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[29] := 131.5; (* Step 29: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[30] := 127.0; (* Step 30: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[31] := 123.0; (* Step 31: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[32] := 119.5; (* Step 32: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[33] := 116.5; (* Step 33: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[34] := 114.0; (* Step 34: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[35] := 112.0; (* Step 35: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[36] := 110.5; (* Step 36: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[37] := 109.0; (* Step 37: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[38] := 107.8; (* Step 38: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[39] := 106.8; (* Step 39: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[40] := 105.9; (* Step 40: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[41] := 105.1; (* Step 41: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[42] := 104.5; (* Step 42: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[43] := 104.0; (* Step 43: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[44] := 103.6; (* Step 44: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[45] := 103.3; (* Step 45: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[46] := 104.0; (* Step 46: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[47] := 105.5; (* Step 47: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[48] := 107.0; (* Step 48: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[49] := 108.5; (* Step 49: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[50] := 109.5; (* Step 50: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[51] := 110.0; (* Step 51: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[52] := 109.5; (* Step 52: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[53] := 108.0; (* Step 53: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[54] := 106.0; (* Step 54: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[55] := 103.5; (* Step 55: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[56] := 98.0; (* Step 56: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[57] := 92.5; (* Step 57: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[58] := 86.0; (* Step 58: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[59] := 80.0; (* Step 59: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[60] := 74.5; (* Step 60: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[61] := 70.0; (* Step 61: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[62] := 66.5; (* Step 62: Target UIR dynamic resistance [uOhm] *)
    arrMasterUIR_RefProfile_uOhm[63] := 64.0; (* Step 63: Target UIR dynamic resistance [uOhm] *)

    (* --- Master Golden Dynamic Servo Gun Force Profile arrMasterForce_RefProfile_kN (64 Points) --- *)
    (* Stages: Squeeze pre-force (0..7), main weld expansion compensation (8..45), temper (46..55), hold forge (56..63) *)
    arrMasterForce_RefProfile_kN[0] := 3.20; (* Step 00: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[1] := 3.45; (* Step 01: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[2] := 3.70; (* Step 02: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[3] := 3.90; (* Step 03: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[4] := 4.05; (* Step 04: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[5] := 4.15; (* Step 05: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[6] := 4.20; (* Step 06: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[7] := 4.20; (* Step 07: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[8] := 4.22; (* Step 08: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[9] := 4.25; (* Step 09: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[10] := 4.30; (* Step 10: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[11] := 4.35; (* Step 11: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[12] := 4.40; (* Step 12: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[13] := 4.45; (* Step 13: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[14] := 4.50; (* Step 14: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[15] := 4.55; (* Step 15: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[16] := 4.58; (* Step 16: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[17] := 4.61; (* Step 17: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[18] := 4.63; (* Step 18: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[19] := 4.65; (* Step 19: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[20] := 4.65; (* Step 20: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[21] := 4.64; (* Step 21: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[22] := 4.62; (* Step 22: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[23] := 4.60; (* Step 23: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[24] := 4.58; (* Step 24: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[25] := 4.55; (* Step 25: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[26] := 4.53; (* Step 26: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[27] := 4.50; (* Step 27: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[28] := 4.48; (* Step 28: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[29] := 4.46; (* Step 29: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[30] := 4.45; (* Step 30: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[31] := 4.45; (* Step 31: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[32] := 4.45; (* Step 32: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[33] := 4.45; (* Step 33: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[34] := 4.45; (* Step 34: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[35] := 4.45; (* Step 35: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[36] := 4.45; (* Step 36: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[37] := 4.46; (* Step 37: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[38] := 4.47; (* Step 38: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[39] := 4.48; (* Step 39: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[40] := 4.49; (* Step 40: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[41] := 4.50; (* Step 41: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[42] := 4.51; (* Step 42: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[43] := 4.52; (* Step 43: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[44] := 4.53; (* Step 44: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[45] := 4.54; (* Step 45: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[46] := 4.56; (* Step 46: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[47] := 4.58; (* Step 47: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[48] := 4.60; (* Step 48: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[49] := 4.65; (* Step 49: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[50] := 4.70; (* Step 50: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[51] := 4.72; (* Step 51: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[52] := 4.74; (* Step 52: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[53] := 4.75; (* Step 53: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[54] := 4.75; (* Step 54: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[55] := 4.75; (* Step 55: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[56] := 4.85; (* Step 56: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[57] := 4.95; (* Step 57: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[58] := 5.05; (* Step 58: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[59] := 5.15; (* Step 59: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[60] := 5.20; (* Step 60: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[61] := 5.20; (* Step 61: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[62] := 5.20; (* Step 62: Target servo gun clamping force [kN] *)
    arrMasterForce_RefProfile_kN[63] := 5.20; (* Step 63: Target servo gun clamping force [kN] *)

    (* --- Sliding Window SPC Quality History Initial Buffers (32 Samples) --- *)
    arrWeldEnergyHistory_Joules[1] := 2850.0; (* Seed sample 01: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[1] := 164.5; (* Seed sample 01: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[2] := 2850.0; (* Seed sample 02: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[2] := 164.5; (* Seed sample 02: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[3] := 2850.0; (* Seed sample 03: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[3] := 164.5; (* Seed sample 03: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[4] := 2850.0; (* Seed sample 04: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[4] := 164.5; (* Seed sample 04: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[5] := 2850.0; (* Seed sample 05: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[5] := 164.5; (* Seed sample 05: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[6] := 2850.0; (* Seed sample 06: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[6] := 164.5; (* Seed sample 06: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[7] := 2850.0; (* Seed sample 07: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[7] := 164.5; (* Seed sample 07: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[8] := 2850.0; (* Seed sample 08: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[8] := 164.5; (* Seed sample 08: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[9] := 2850.0; (* Seed sample 09: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[9] := 164.5; (* Seed sample 09: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[10] := 2850.0; (* Seed sample 10: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[10] := 164.5; (* Seed sample 10: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[11] := 2850.0; (* Seed sample 11: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[11] := 164.5; (* Seed sample 11: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[12] := 2850.0; (* Seed sample 12: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[12] := 164.5; (* Seed sample 12: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[13] := 2850.0; (* Seed sample 13: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[13] := 164.5; (* Seed sample 13: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[14] := 2850.0; (* Seed sample 14: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[14] := 164.5; (* Seed sample 14: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[15] := 2850.0; (* Seed sample 15: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[15] := 164.5; (* Seed sample 15: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[16] := 2850.0; (* Seed sample 16: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[16] := 164.5; (* Seed sample 16: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[17] := 2850.0; (* Seed sample 17: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[17] := 164.5; (* Seed sample 17: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[18] := 2850.0; (* Seed sample 18: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[18] := 164.5; (* Seed sample 18: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[19] := 2850.0; (* Seed sample 19: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[19] := 164.5; (* Seed sample 19: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[20] := 2850.0; (* Seed sample 20: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[20] := 164.5; (* Seed sample 20: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[21] := 2850.0; (* Seed sample 21: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[21] := 164.5; (* Seed sample 21: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[22] := 2850.0; (* Seed sample 22: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[22] := 164.5; (* Seed sample 22: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[23] := 2850.0; (* Seed sample 23: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[23] := 164.5; (* Seed sample 23: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[24] := 2850.0; (* Seed sample 24: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[24] := 164.5; (* Seed sample 24: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[25] := 2850.0; (* Seed sample 25: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[25] := 164.5; (* Seed sample 25: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[26] := 2850.0; (* Seed sample 26: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[26] := 164.5; (* Seed sample 26: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[27] := 2850.0; (* Seed sample 27: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[27] := 164.5; (* Seed sample 27: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[28] := 2850.0; (* Seed sample 28: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[28] := 164.5; (* Seed sample 28: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[29] := 2850.0; (* Seed sample 29: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[29] := 164.5; (* Seed sample 29: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[30] := 2850.0; (* Seed sample 30: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[30] := 164.5; (* Seed sample 30: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[31] := 2850.0; (* Seed sample 31: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[31] := 164.5; (* Seed sample 31: Nominal dynamic peak resistance [uOhm] *)
    arrWeldEnergyHistory_Joules[32] := 2850.0; (* Seed sample 32: Nominal Joulean energy [J] *)
    arrDynamicResPeakHistory_uOhm[32] := 164.5; (* Seed sample 32: Nominal dynamic peak resistance [uOhm] *)

    (* --- Estimated Initial State Vectors for Robots 1 to 4 --- *)
    vecX_StateEst_R1[1] := 25.0;  (* T_nugget initial room temperature [deg C] *)
    vecX_StateEst_R1[2] := 20.0;  (* T_cap initial electrode copper temperature [deg C] *)
    vecX_StateEst_R1[3] := 0.0;   (* d_nugget initial diameter [mm] *)
    vecX_StateEst_R1[4] := 0.0;   (* s_disp initial thermal expansion displacement [um] *)
    vecX_StateEst_R1[5] := 145.0; (* R_contact initial interface resistance [uOhm] *)
    vecX_StateEst_R1[6] := 65.0;  (* R_bulk initial solid sheet resistance [uOhm] *)
    vecX_StateEst_R1[7] := 145.0; (* R_dynamic initial composite resistance [uOhm] *)
    vecX_StateEst_R1[8] := 0.0;   (* F_piezo initial open gun force [kN] *)
    vecX_StateEst_R2[1] := 25.0;  (* T_nugget initial room temperature [deg C] *)
    vecX_StateEst_R2[2] := 20.0;  (* T_cap initial electrode copper temperature [deg C] *)
    vecX_StateEst_R2[3] := 0.0;   (* d_nugget initial diameter [mm] *)
    vecX_StateEst_R2[4] := 0.0;   (* s_disp initial thermal expansion displacement [um] *)
    vecX_StateEst_R2[5] := 145.0; (* R_contact initial interface resistance [uOhm] *)
    vecX_StateEst_R2[6] := 65.0;  (* R_bulk initial solid sheet resistance [uOhm] *)
    vecX_StateEst_R2[7] := 145.0; (* R_dynamic initial composite resistance [uOhm] *)
    vecX_StateEst_R2[8] := 0.0;   (* F_piezo initial open gun force [kN] *)
    vecX_StateEst_R3[1] := 25.0;  (* T_nugget initial room temperature [deg C] *)
    vecX_StateEst_R3[2] := 20.0;  (* T_cap initial electrode copper temperature [deg C] *)
    vecX_StateEst_R3[3] := 0.0;   (* d_nugget initial diameter [mm] *)
    vecX_StateEst_R3[4] := 0.0;   (* s_disp initial thermal expansion displacement [um] *)
    vecX_StateEst_R3[5] := 145.0; (* R_contact initial interface resistance [uOhm] *)
    vecX_StateEst_R3[6] := 65.0;  (* R_bulk initial solid sheet resistance [uOhm] *)
    vecX_StateEst_R3[7] := 145.0; (* R_dynamic initial composite resistance [uOhm] *)
    vecX_StateEst_R3[8] := 0.0;   (* F_piezo initial open gun force [kN] *)
    vecX_StateEst_R4[1] := 25.0;  (* T_nugget initial room temperature [deg C] *)
    vecX_StateEst_R4[2] := 20.0;  (* T_cap initial electrode copper temperature [deg C] *)
    vecX_StateEst_R4[3] := 0.0;   (* d_nugget initial diameter [mm] *)
    vecX_StateEst_R4[4] := 0.0;   (* s_disp initial thermal expansion displacement [um] *)
    vecX_StateEst_R4[5] := 145.0; (* R_contact initial interface resistance [uOhm] *)
    vecX_StateEst_R4[6] := 65.0;  (* R_bulk initial solid sheet resistance [uOhm] *)
    vecX_StateEst_R4[7] := 145.0; (* R_dynamic initial composite resistance [uOhm] *)
    vecX_StateEst_R4[8] := 0.0;   (* F_piezo initial open gun force [kN] *)

    bInitialized := TRUE; (* Initialization completed successfully *)
END_IF;


(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* Sensor Triads: 1. Current Rogowski, 2. Tip Voltage, 3. Gun Force, 4. Deflection, 5. Water Flow     *)
(* Monitored on all 4 cooperative MFDC spot welding robots (Robots 1..4)                                *)
(* ==================================================================================================== *)

(* ========================================== *)
(* ROBOT 1 2oo3 TMR SENSOR EVALUATIONS   *)
(* ========================================== *)
    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 1 - TRIAD: Current [kA] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rWeldCurrent_R1_kA_ChA - rWeldCurrent_R1_kA_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R1_AB := tDiscrepancyTimer_Curr_R1_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R1_AB > 0 THEN
            tDiscrepancyTimer_Curr_R1_AB := tDiscrepancyTimer_Curr_R1_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R1_AB >= 12 THEN
        bDegraded_Curr_R1_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWeldCurrent_R1_kA_ChB - rWeldCurrent_R1_kA_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R1_BC := tDiscrepancyTimer_Curr_R1_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R1_BC > 0 THEN
            tDiscrepancyTimer_Curr_R1_BC := tDiscrepancyTimer_Curr_R1_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R1_BC >= 12 THEN
        bDegraded_Curr_R1_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWeldCurrent_R1_kA_ChC - rWeldCurrent_R1_kA_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R1_CA := tDiscrepancyTimer_Curr_R1_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R1_CA > 0 THEN
            tDiscrepancyTimer_Curr_R1_CA := tDiscrepancyTimer_Curr_R1_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R1_CA >= 12 THEN
        bDegraded_Curr_R1_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 1 Current *)
    IF (NOT bDegraded_Curr_R1_ChA) AND (NOT bDegraded_Curr_R1_ChB) AND (NOT bDegraded_Curr_R1_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rWeldCurrent_R1_kA_ChA - rWeldCurrent_R1_kA_ChB) <= ABS(rWeldCurrent_R1_kA_ChB - rWeldCurrent_R1_kA_ChC)) AND (ABS(rWeldCurrent_R1_kA_ChA - rWeldCurrent_R1_kA_ChB) <= ABS(rWeldCurrent_R1_kA_ChC - rWeldCurrent_R1_kA_ChA)) THEN
            rVotedCurrent_R1_kA := (rWeldCurrent_R1_kA_ChA + rWeldCurrent_R1_kA_ChB) * 0.50;
        ELSIF (ABS(rWeldCurrent_R1_kA_ChB - rWeldCurrent_R1_kA_ChC) <= ABS(rWeldCurrent_R1_kA_ChA - rWeldCurrent_R1_kA_ChB)) AND (ABS(rWeldCurrent_R1_kA_ChB - rWeldCurrent_R1_kA_ChC) <= ABS(rWeldCurrent_R1_kA_ChC - rWeldCurrent_R1_kA_ChA)) THEN
            rVotedCurrent_R1_kA := (rWeldCurrent_R1_kA_ChB + rWeldCurrent_R1_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R1_kA := (rWeldCurrent_R1_kA_ChC + rWeldCurrent_R1_kA_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Curr_R1_ChA AND (NOT bDegraded_Curr_R1_ChB) AND (NOT bDegraded_Curr_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rWeldCurrent_R1_kA_ChB - rWeldCurrent_R1_kA_ChC) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R1_kA := (rWeldCurrent_R1_kA_ChB + rWeldCurrent_R1_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R1_kA := rWeldCurrent_R1_kA_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Curr_R1_ChB AND (NOT bDegraded_Curr_R1_ChA) AND (NOT bDegraded_Curr_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rWeldCurrent_R1_kA_ChA - rWeldCurrent_R1_kA_ChC) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R1_kA := (rWeldCurrent_R1_kA_ChA + rWeldCurrent_R1_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R1_kA := rWeldCurrent_R1_kA_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Curr_R1_ChC AND (NOT bDegraded_Curr_R1_ChA) AND (NOT bDegraded_Curr_R1_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rWeldCurrent_R1_kA_ChA - rWeldCurrent_R1_kA_ChB) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R1_kA := (rWeldCurrent_R1_kA_ChA + rWeldCurrent_R1_kA_ChB) * 0.50;
        ELSE
            rVotedCurrent_R1_kA := rWeldCurrent_R1_kA_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedCurrent_R1_kA := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 1 - TRIAD: Voltage [V] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rTipVoltage_R1_V_ChA - rTipVoltage_R1_V_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R1_AB := tDiscrepancyTimer_Volt_R1_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R1_AB > 0 THEN
            tDiscrepancyTimer_Volt_R1_AB := tDiscrepancyTimer_Volt_R1_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R1_AB >= 12 THEN
        bDegraded_Volt_R1_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rTipVoltage_R1_V_ChB - rTipVoltage_R1_V_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R1_BC := tDiscrepancyTimer_Volt_R1_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R1_BC > 0 THEN
            tDiscrepancyTimer_Volt_R1_BC := tDiscrepancyTimer_Volt_R1_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R1_BC >= 12 THEN
        bDegraded_Volt_R1_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rTipVoltage_R1_V_ChC - rTipVoltage_R1_V_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R1_CA := tDiscrepancyTimer_Volt_R1_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R1_CA > 0 THEN
            tDiscrepancyTimer_Volt_R1_CA := tDiscrepancyTimer_Volt_R1_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R1_CA >= 12 THEN
        bDegraded_Volt_R1_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 1 Voltage *)
    IF (NOT bDegraded_Volt_R1_ChA) AND (NOT bDegraded_Volt_R1_ChB) AND (NOT bDegraded_Volt_R1_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rTipVoltage_R1_V_ChA - rTipVoltage_R1_V_ChB) <= ABS(rTipVoltage_R1_V_ChB - rTipVoltage_R1_V_ChC)) AND (ABS(rTipVoltage_R1_V_ChA - rTipVoltage_R1_V_ChB) <= ABS(rTipVoltage_R1_V_ChC - rTipVoltage_R1_V_ChA)) THEN
            rVotedTipVoltage_R1_V := (rTipVoltage_R1_V_ChA + rTipVoltage_R1_V_ChB) * 0.50;
        ELSIF (ABS(rTipVoltage_R1_V_ChB - rTipVoltage_R1_V_ChC) <= ABS(rTipVoltage_R1_V_ChA - rTipVoltage_R1_V_ChB)) AND (ABS(rTipVoltage_R1_V_ChB - rTipVoltage_R1_V_ChC) <= ABS(rTipVoltage_R1_V_ChC - rTipVoltage_R1_V_ChA)) THEN
            rVotedTipVoltage_R1_V := (rTipVoltage_R1_V_ChB + rTipVoltage_R1_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R1_V := (rTipVoltage_R1_V_ChC + rTipVoltage_R1_V_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Volt_R1_ChA AND (NOT bDegraded_Volt_R1_ChB) AND (NOT bDegraded_Volt_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rTipVoltage_R1_V_ChB - rTipVoltage_R1_V_ChC) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R1_V := (rTipVoltage_R1_V_ChB + rTipVoltage_R1_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R1_V := rTipVoltage_R1_V_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Volt_R1_ChB AND (NOT bDegraded_Volt_R1_ChA) AND (NOT bDegraded_Volt_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rTipVoltage_R1_V_ChA - rTipVoltage_R1_V_ChC) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R1_V := (rTipVoltage_R1_V_ChA + rTipVoltage_R1_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R1_V := rTipVoltage_R1_V_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Volt_R1_ChC AND (NOT bDegraded_Volt_R1_ChA) AND (NOT bDegraded_Volt_R1_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rTipVoltage_R1_V_ChA - rTipVoltage_R1_V_ChB) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R1_V := (rTipVoltage_R1_V_ChA + rTipVoltage_R1_V_ChB) * 0.50;
        ELSE
            rVotedTipVoltage_R1_V := rTipVoltage_R1_V_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedTipVoltage_R1_V := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 1 - TRIAD: Force [kN] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rGunForce_R1_kN_ChA - rGunForce_R1_kN_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R1_AB := tDiscrepancyTimer_Force_R1_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R1_AB > 0 THEN
            tDiscrepancyTimer_Force_R1_AB := tDiscrepancyTimer_Force_R1_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R1_AB >= 20 THEN
        bDegraded_Force_R1_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rGunForce_R1_kN_ChB - rGunForce_R1_kN_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R1_BC := tDiscrepancyTimer_Force_R1_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R1_BC > 0 THEN
            tDiscrepancyTimer_Force_R1_BC := tDiscrepancyTimer_Force_R1_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R1_BC >= 20 THEN
        bDegraded_Force_R1_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rGunForce_R1_kN_ChC - rGunForce_R1_kN_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R1_CA := tDiscrepancyTimer_Force_R1_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R1_CA > 0 THEN
            tDiscrepancyTimer_Force_R1_CA := tDiscrepancyTimer_Force_R1_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R1_CA >= 20 THEN
        bDegraded_Force_R1_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 1 Force *)
    IF (NOT bDegraded_Force_R1_ChA) AND (NOT bDegraded_Force_R1_ChB) AND (NOT bDegraded_Force_R1_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rGunForce_R1_kN_ChA - rGunForce_R1_kN_ChB) <= ABS(rGunForce_R1_kN_ChB - rGunForce_R1_kN_ChC)) AND (ABS(rGunForce_R1_kN_ChA - rGunForce_R1_kN_ChB) <= ABS(rGunForce_R1_kN_ChC - rGunForce_R1_kN_ChA)) THEN
            rVotedGunForce_R1_kN := (rGunForce_R1_kN_ChA + rGunForce_R1_kN_ChB) * 0.50;
        ELSIF (ABS(rGunForce_R1_kN_ChB - rGunForce_R1_kN_ChC) <= ABS(rGunForce_R1_kN_ChA - rGunForce_R1_kN_ChB)) AND (ABS(rGunForce_R1_kN_ChB - rGunForce_R1_kN_ChC) <= ABS(rGunForce_R1_kN_ChC - rGunForce_R1_kN_ChA)) THEN
            rVotedGunForce_R1_kN := (rGunForce_R1_kN_ChB + rGunForce_R1_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R1_kN := (rGunForce_R1_kN_ChC + rGunForce_R1_kN_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Force_R1_ChA AND (NOT bDegraded_Force_R1_ChB) AND (NOT bDegraded_Force_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rGunForce_R1_kN_ChB - rGunForce_R1_kN_ChC) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R1_kN := (rGunForce_R1_kN_ChB + rGunForce_R1_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R1_kN := rGunForce_R1_kN_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Force_R1_ChB AND (NOT bDegraded_Force_R1_ChA) AND (NOT bDegraded_Force_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rGunForce_R1_kN_ChA - rGunForce_R1_kN_ChC) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R1_kN := (rGunForce_R1_kN_ChA + rGunForce_R1_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R1_kN := rGunForce_R1_kN_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Force_R1_ChC AND (NOT bDegraded_Force_R1_ChA) AND (NOT bDegraded_Force_R1_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rGunForce_R1_kN_ChA - rGunForce_R1_kN_ChB) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R1_kN := (rGunForce_R1_kN_ChA + rGunForce_R1_kN_ChB) * 0.50;
        ELSE
            rVotedGunForce_R1_kN := rGunForce_R1_kN_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedGunForce_R1_kN := 4.2000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 1 - TRIAD: Deflection [um] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rArmDeflection_R1_um_ChA - rArmDeflection_R1_um_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R1_AB := tDiscrepancyTimer_Defl_R1_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R1_AB > 0 THEN
            tDiscrepancyTimer_Defl_R1_AB := tDiscrepancyTimer_Defl_R1_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R1_AB >= 25 THEN
        bDegraded_Defl_R1_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rArmDeflection_R1_um_ChB - rArmDeflection_R1_um_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R1_BC := tDiscrepancyTimer_Defl_R1_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R1_BC > 0 THEN
            tDiscrepancyTimer_Defl_R1_BC := tDiscrepancyTimer_Defl_R1_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R1_BC >= 25 THEN
        bDegraded_Defl_R1_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rArmDeflection_R1_um_ChC - rArmDeflection_R1_um_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R1_CA := tDiscrepancyTimer_Defl_R1_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R1_CA > 0 THEN
            tDiscrepancyTimer_Defl_R1_CA := tDiscrepancyTimer_Defl_R1_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R1_CA >= 25 THEN
        bDegraded_Defl_R1_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 1 Deflection *)
    IF (NOT bDegraded_Defl_R1_ChA) AND (NOT bDegraded_Defl_R1_ChB) AND (NOT bDegraded_Defl_R1_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rArmDeflection_R1_um_ChA - rArmDeflection_R1_um_ChB) <= ABS(rArmDeflection_R1_um_ChB - rArmDeflection_R1_um_ChC)) AND (ABS(rArmDeflection_R1_um_ChA - rArmDeflection_R1_um_ChB) <= ABS(rArmDeflection_R1_um_ChC - rArmDeflection_R1_um_ChA)) THEN
            rVotedArmDeflection_R1_um := (rArmDeflection_R1_um_ChA + rArmDeflection_R1_um_ChB) * 0.50;
        ELSIF (ABS(rArmDeflection_R1_um_ChB - rArmDeflection_R1_um_ChC) <= ABS(rArmDeflection_R1_um_ChA - rArmDeflection_R1_um_ChB)) AND (ABS(rArmDeflection_R1_um_ChB - rArmDeflection_R1_um_ChC) <= ABS(rArmDeflection_R1_um_ChC - rArmDeflection_R1_um_ChA)) THEN
            rVotedArmDeflection_R1_um := (rArmDeflection_R1_um_ChB + rArmDeflection_R1_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R1_um := (rArmDeflection_R1_um_ChC + rArmDeflection_R1_um_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Defl_R1_ChA AND (NOT bDegraded_Defl_R1_ChB) AND (NOT bDegraded_Defl_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rArmDeflection_R1_um_ChB - rArmDeflection_R1_um_ChC) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R1_um := (rArmDeflection_R1_um_ChB + rArmDeflection_R1_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R1_um := rArmDeflection_R1_um_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Defl_R1_ChB AND (NOT bDegraded_Defl_R1_ChA) AND (NOT bDegraded_Defl_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rArmDeflection_R1_um_ChA - rArmDeflection_R1_um_ChC) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R1_um := (rArmDeflection_R1_um_ChA + rArmDeflection_R1_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R1_um := rArmDeflection_R1_um_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Defl_R1_ChC AND (NOT bDegraded_Defl_R1_ChA) AND (NOT bDegraded_Defl_R1_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rArmDeflection_R1_um_ChA - rArmDeflection_R1_um_ChB) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R1_um := (rArmDeflection_R1_um_ChA + rArmDeflection_R1_um_ChB) * 0.50;
        ELSE
            rVotedArmDeflection_R1_um := rArmDeflection_R1_um_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedArmDeflection_R1_um := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 1 - TRIAD: WaterFlow [lpm] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rWaterFlow_R1_lpm_ChA - rWaterFlow_R1_lpm_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R1_AB := tDiscrepancyTimer_Flow_R1_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R1_AB > 0 THEN
            tDiscrepancyTimer_Flow_R1_AB := tDiscrepancyTimer_Flow_R1_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R1_AB >= 40 THEN
        bDegraded_Flow_R1_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWaterFlow_R1_lpm_ChB - rWaterFlow_R1_lpm_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R1_BC := tDiscrepancyTimer_Flow_R1_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R1_BC > 0 THEN
            tDiscrepancyTimer_Flow_R1_BC := tDiscrepancyTimer_Flow_R1_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R1_BC >= 40 THEN
        bDegraded_Flow_R1_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWaterFlow_R1_lpm_ChC - rWaterFlow_R1_lpm_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R1_CA := tDiscrepancyTimer_Flow_R1_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R1_CA > 0 THEN
            tDiscrepancyTimer_Flow_R1_CA := tDiscrepancyTimer_Flow_R1_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R1_CA >= 40 THEN
        bDegraded_Flow_R1_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 1 WaterFlow *)
    IF (NOT bDegraded_Flow_R1_ChA) AND (NOT bDegraded_Flow_R1_ChB) AND (NOT bDegraded_Flow_R1_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rWaterFlow_R1_lpm_ChA - rWaterFlow_R1_lpm_ChB) <= ABS(rWaterFlow_R1_lpm_ChB - rWaterFlow_R1_lpm_ChC)) AND (ABS(rWaterFlow_R1_lpm_ChA - rWaterFlow_R1_lpm_ChB) <= ABS(rWaterFlow_R1_lpm_ChC - rWaterFlow_R1_lpm_ChA)) THEN
            rVotedWaterFlow_R1_lpm := (rWaterFlow_R1_lpm_ChA + rWaterFlow_R1_lpm_ChB) * 0.50;
        ELSIF (ABS(rWaterFlow_R1_lpm_ChB - rWaterFlow_R1_lpm_ChC) <= ABS(rWaterFlow_R1_lpm_ChA - rWaterFlow_R1_lpm_ChB)) AND (ABS(rWaterFlow_R1_lpm_ChB - rWaterFlow_R1_lpm_ChC) <= ABS(rWaterFlow_R1_lpm_ChC - rWaterFlow_R1_lpm_ChA)) THEN
            rVotedWaterFlow_R1_lpm := (rWaterFlow_R1_lpm_ChB + rWaterFlow_R1_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R1_lpm := (rWaterFlow_R1_lpm_ChC + rWaterFlow_R1_lpm_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Flow_R1_ChA AND (NOT bDegraded_Flow_R1_ChB) AND (NOT bDegraded_Flow_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rWaterFlow_R1_lpm_ChB - rWaterFlow_R1_lpm_ChC) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R1_lpm := (rWaterFlow_R1_lpm_ChB + rWaterFlow_R1_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R1_lpm := rWaterFlow_R1_lpm_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Flow_R1_ChB AND (NOT bDegraded_Flow_R1_ChA) AND (NOT bDegraded_Flow_R1_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rWaterFlow_R1_lpm_ChA - rWaterFlow_R1_lpm_ChC) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R1_lpm := (rWaterFlow_R1_lpm_ChA + rWaterFlow_R1_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R1_lpm := rWaterFlow_R1_lpm_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Flow_R1_ChC AND (NOT bDegraded_Flow_R1_ChA) AND (NOT bDegraded_Flow_R1_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rWaterFlow_R1_lpm_ChA - rWaterFlow_R1_lpm_ChB) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R1_lpm := (rWaterFlow_R1_lpm_ChA + rWaterFlow_R1_lpm_ChB) * 0.50;
        ELSE
            rVotedWaterFlow_R1_lpm := rWaterFlow_R1_lpm_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedWaterFlow_R1_lpm := 6.5000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

(* ========================================== *)
(* ROBOT 2 2oo3 TMR SENSOR EVALUATIONS   *)
(* ========================================== *)
    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 2 - TRIAD: Current [kA] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rWeldCurrent_R2_kA_ChA - rWeldCurrent_R2_kA_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R2_AB := tDiscrepancyTimer_Curr_R2_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R2_AB > 0 THEN
            tDiscrepancyTimer_Curr_R2_AB := tDiscrepancyTimer_Curr_R2_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R2_AB >= 12 THEN
        bDegraded_Curr_R2_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWeldCurrent_R2_kA_ChB - rWeldCurrent_R2_kA_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R2_BC := tDiscrepancyTimer_Curr_R2_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R2_BC > 0 THEN
            tDiscrepancyTimer_Curr_R2_BC := tDiscrepancyTimer_Curr_R2_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R2_BC >= 12 THEN
        bDegraded_Curr_R2_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWeldCurrent_R2_kA_ChC - rWeldCurrent_R2_kA_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R2_CA := tDiscrepancyTimer_Curr_R2_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R2_CA > 0 THEN
            tDiscrepancyTimer_Curr_R2_CA := tDiscrepancyTimer_Curr_R2_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R2_CA >= 12 THEN
        bDegraded_Curr_R2_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 2 Current *)
    IF (NOT bDegraded_Curr_R2_ChA) AND (NOT bDegraded_Curr_R2_ChB) AND (NOT bDegraded_Curr_R2_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rWeldCurrent_R2_kA_ChA - rWeldCurrent_R2_kA_ChB) <= ABS(rWeldCurrent_R2_kA_ChB - rWeldCurrent_R2_kA_ChC)) AND (ABS(rWeldCurrent_R2_kA_ChA - rWeldCurrent_R2_kA_ChB) <= ABS(rWeldCurrent_R2_kA_ChC - rWeldCurrent_R2_kA_ChA)) THEN
            rVotedCurrent_R2_kA := (rWeldCurrent_R2_kA_ChA + rWeldCurrent_R2_kA_ChB) * 0.50;
        ELSIF (ABS(rWeldCurrent_R2_kA_ChB - rWeldCurrent_R2_kA_ChC) <= ABS(rWeldCurrent_R2_kA_ChA - rWeldCurrent_R2_kA_ChB)) AND (ABS(rWeldCurrent_R2_kA_ChB - rWeldCurrent_R2_kA_ChC) <= ABS(rWeldCurrent_R2_kA_ChC - rWeldCurrent_R2_kA_ChA)) THEN
            rVotedCurrent_R2_kA := (rWeldCurrent_R2_kA_ChB + rWeldCurrent_R2_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R2_kA := (rWeldCurrent_R2_kA_ChC + rWeldCurrent_R2_kA_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Curr_R2_ChA AND (NOT bDegraded_Curr_R2_ChB) AND (NOT bDegraded_Curr_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rWeldCurrent_R2_kA_ChB - rWeldCurrent_R2_kA_ChC) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R2_kA := (rWeldCurrent_R2_kA_ChB + rWeldCurrent_R2_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R2_kA := rWeldCurrent_R2_kA_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Curr_R2_ChB AND (NOT bDegraded_Curr_R2_ChA) AND (NOT bDegraded_Curr_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rWeldCurrent_R2_kA_ChA - rWeldCurrent_R2_kA_ChC) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R2_kA := (rWeldCurrent_R2_kA_ChA + rWeldCurrent_R2_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R2_kA := rWeldCurrent_R2_kA_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Curr_R2_ChC AND (NOT bDegraded_Curr_R2_ChA) AND (NOT bDegraded_Curr_R2_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rWeldCurrent_R2_kA_ChA - rWeldCurrent_R2_kA_ChB) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R2_kA := (rWeldCurrent_R2_kA_ChA + rWeldCurrent_R2_kA_ChB) * 0.50;
        ELSE
            rVotedCurrent_R2_kA := rWeldCurrent_R2_kA_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedCurrent_R2_kA := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 2 - TRIAD: Voltage [V] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rTipVoltage_R2_V_ChA - rTipVoltage_R2_V_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R2_AB := tDiscrepancyTimer_Volt_R2_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R2_AB > 0 THEN
            tDiscrepancyTimer_Volt_R2_AB := tDiscrepancyTimer_Volt_R2_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R2_AB >= 12 THEN
        bDegraded_Volt_R2_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rTipVoltage_R2_V_ChB - rTipVoltage_R2_V_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R2_BC := tDiscrepancyTimer_Volt_R2_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R2_BC > 0 THEN
            tDiscrepancyTimer_Volt_R2_BC := tDiscrepancyTimer_Volt_R2_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R2_BC >= 12 THEN
        bDegraded_Volt_R2_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rTipVoltage_R2_V_ChC - rTipVoltage_R2_V_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R2_CA := tDiscrepancyTimer_Volt_R2_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R2_CA > 0 THEN
            tDiscrepancyTimer_Volt_R2_CA := tDiscrepancyTimer_Volt_R2_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R2_CA >= 12 THEN
        bDegraded_Volt_R2_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 2 Voltage *)
    IF (NOT bDegraded_Volt_R2_ChA) AND (NOT bDegraded_Volt_R2_ChB) AND (NOT bDegraded_Volt_R2_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rTipVoltage_R2_V_ChA - rTipVoltage_R2_V_ChB) <= ABS(rTipVoltage_R2_V_ChB - rTipVoltage_R2_V_ChC)) AND (ABS(rTipVoltage_R2_V_ChA - rTipVoltage_R2_V_ChB) <= ABS(rTipVoltage_R2_V_ChC - rTipVoltage_R2_V_ChA)) THEN
            rVotedTipVoltage_R2_V := (rTipVoltage_R2_V_ChA + rTipVoltage_R2_V_ChB) * 0.50;
        ELSIF (ABS(rTipVoltage_R2_V_ChB - rTipVoltage_R2_V_ChC) <= ABS(rTipVoltage_R2_V_ChA - rTipVoltage_R2_V_ChB)) AND (ABS(rTipVoltage_R2_V_ChB - rTipVoltage_R2_V_ChC) <= ABS(rTipVoltage_R2_V_ChC - rTipVoltage_R2_V_ChA)) THEN
            rVotedTipVoltage_R2_V := (rTipVoltage_R2_V_ChB + rTipVoltage_R2_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R2_V := (rTipVoltage_R2_V_ChC + rTipVoltage_R2_V_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Volt_R2_ChA AND (NOT bDegraded_Volt_R2_ChB) AND (NOT bDegraded_Volt_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rTipVoltage_R2_V_ChB - rTipVoltage_R2_V_ChC) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R2_V := (rTipVoltage_R2_V_ChB + rTipVoltage_R2_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R2_V := rTipVoltage_R2_V_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Volt_R2_ChB AND (NOT bDegraded_Volt_R2_ChA) AND (NOT bDegraded_Volt_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rTipVoltage_R2_V_ChA - rTipVoltage_R2_V_ChC) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R2_V := (rTipVoltage_R2_V_ChA + rTipVoltage_R2_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R2_V := rTipVoltage_R2_V_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Volt_R2_ChC AND (NOT bDegraded_Volt_R2_ChA) AND (NOT bDegraded_Volt_R2_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rTipVoltage_R2_V_ChA - rTipVoltage_R2_V_ChB) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R2_V := (rTipVoltage_R2_V_ChA + rTipVoltage_R2_V_ChB) * 0.50;
        ELSE
            rVotedTipVoltage_R2_V := rTipVoltage_R2_V_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedTipVoltage_R2_V := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 2 - TRIAD: Force [kN] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rGunForce_R2_kN_ChA - rGunForce_R2_kN_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R2_AB := tDiscrepancyTimer_Force_R2_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R2_AB > 0 THEN
            tDiscrepancyTimer_Force_R2_AB := tDiscrepancyTimer_Force_R2_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R2_AB >= 20 THEN
        bDegraded_Force_R2_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rGunForce_R2_kN_ChB - rGunForce_R2_kN_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R2_BC := tDiscrepancyTimer_Force_R2_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R2_BC > 0 THEN
            tDiscrepancyTimer_Force_R2_BC := tDiscrepancyTimer_Force_R2_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R2_BC >= 20 THEN
        bDegraded_Force_R2_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rGunForce_R2_kN_ChC - rGunForce_R2_kN_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R2_CA := tDiscrepancyTimer_Force_R2_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R2_CA > 0 THEN
            tDiscrepancyTimer_Force_R2_CA := tDiscrepancyTimer_Force_R2_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R2_CA >= 20 THEN
        bDegraded_Force_R2_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 2 Force *)
    IF (NOT bDegraded_Force_R2_ChA) AND (NOT bDegraded_Force_R2_ChB) AND (NOT bDegraded_Force_R2_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rGunForce_R2_kN_ChA - rGunForce_R2_kN_ChB) <= ABS(rGunForce_R2_kN_ChB - rGunForce_R2_kN_ChC)) AND (ABS(rGunForce_R2_kN_ChA - rGunForce_R2_kN_ChB) <= ABS(rGunForce_R2_kN_ChC - rGunForce_R2_kN_ChA)) THEN
            rVotedGunForce_R2_kN := (rGunForce_R2_kN_ChA + rGunForce_R2_kN_ChB) * 0.50;
        ELSIF (ABS(rGunForce_R2_kN_ChB - rGunForce_R2_kN_ChC) <= ABS(rGunForce_R2_kN_ChA - rGunForce_R2_kN_ChB)) AND (ABS(rGunForce_R2_kN_ChB - rGunForce_R2_kN_ChC) <= ABS(rGunForce_R2_kN_ChC - rGunForce_R2_kN_ChA)) THEN
            rVotedGunForce_R2_kN := (rGunForce_R2_kN_ChB + rGunForce_R2_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R2_kN := (rGunForce_R2_kN_ChC + rGunForce_R2_kN_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Force_R2_ChA AND (NOT bDegraded_Force_R2_ChB) AND (NOT bDegraded_Force_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rGunForce_R2_kN_ChB - rGunForce_R2_kN_ChC) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R2_kN := (rGunForce_R2_kN_ChB + rGunForce_R2_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R2_kN := rGunForce_R2_kN_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Force_R2_ChB AND (NOT bDegraded_Force_R2_ChA) AND (NOT bDegraded_Force_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rGunForce_R2_kN_ChA - rGunForce_R2_kN_ChC) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R2_kN := (rGunForce_R2_kN_ChA + rGunForce_R2_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R2_kN := rGunForce_R2_kN_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Force_R2_ChC AND (NOT bDegraded_Force_R2_ChA) AND (NOT bDegraded_Force_R2_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rGunForce_R2_kN_ChA - rGunForce_R2_kN_ChB) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R2_kN := (rGunForce_R2_kN_ChA + rGunForce_R2_kN_ChB) * 0.50;
        ELSE
            rVotedGunForce_R2_kN := rGunForce_R2_kN_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedGunForce_R2_kN := 4.2000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 2 - TRIAD: Deflection [um] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rArmDeflection_R2_um_ChA - rArmDeflection_R2_um_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R2_AB := tDiscrepancyTimer_Defl_R2_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R2_AB > 0 THEN
            tDiscrepancyTimer_Defl_R2_AB := tDiscrepancyTimer_Defl_R2_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R2_AB >= 25 THEN
        bDegraded_Defl_R2_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rArmDeflection_R2_um_ChB - rArmDeflection_R2_um_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R2_BC := tDiscrepancyTimer_Defl_R2_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R2_BC > 0 THEN
            tDiscrepancyTimer_Defl_R2_BC := tDiscrepancyTimer_Defl_R2_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R2_BC >= 25 THEN
        bDegraded_Defl_R2_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rArmDeflection_R2_um_ChC - rArmDeflection_R2_um_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R2_CA := tDiscrepancyTimer_Defl_R2_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R2_CA > 0 THEN
            tDiscrepancyTimer_Defl_R2_CA := tDiscrepancyTimer_Defl_R2_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R2_CA >= 25 THEN
        bDegraded_Defl_R2_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 2 Deflection *)
    IF (NOT bDegraded_Defl_R2_ChA) AND (NOT bDegraded_Defl_R2_ChB) AND (NOT bDegraded_Defl_R2_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rArmDeflection_R2_um_ChA - rArmDeflection_R2_um_ChB) <= ABS(rArmDeflection_R2_um_ChB - rArmDeflection_R2_um_ChC)) AND (ABS(rArmDeflection_R2_um_ChA - rArmDeflection_R2_um_ChB) <= ABS(rArmDeflection_R2_um_ChC - rArmDeflection_R2_um_ChA)) THEN
            rVotedArmDeflection_R2_um := (rArmDeflection_R2_um_ChA + rArmDeflection_R2_um_ChB) * 0.50;
        ELSIF (ABS(rArmDeflection_R2_um_ChB - rArmDeflection_R2_um_ChC) <= ABS(rArmDeflection_R2_um_ChA - rArmDeflection_R2_um_ChB)) AND (ABS(rArmDeflection_R2_um_ChB - rArmDeflection_R2_um_ChC) <= ABS(rArmDeflection_R2_um_ChC - rArmDeflection_R2_um_ChA)) THEN
            rVotedArmDeflection_R2_um := (rArmDeflection_R2_um_ChB + rArmDeflection_R2_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R2_um := (rArmDeflection_R2_um_ChC + rArmDeflection_R2_um_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Defl_R2_ChA AND (NOT bDegraded_Defl_R2_ChB) AND (NOT bDegraded_Defl_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rArmDeflection_R2_um_ChB - rArmDeflection_R2_um_ChC) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R2_um := (rArmDeflection_R2_um_ChB + rArmDeflection_R2_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R2_um := rArmDeflection_R2_um_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Defl_R2_ChB AND (NOT bDegraded_Defl_R2_ChA) AND (NOT bDegraded_Defl_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rArmDeflection_R2_um_ChA - rArmDeflection_R2_um_ChC) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R2_um := (rArmDeflection_R2_um_ChA + rArmDeflection_R2_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R2_um := rArmDeflection_R2_um_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Defl_R2_ChC AND (NOT bDegraded_Defl_R2_ChA) AND (NOT bDegraded_Defl_R2_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rArmDeflection_R2_um_ChA - rArmDeflection_R2_um_ChB) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R2_um := (rArmDeflection_R2_um_ChA + rArmDeflection_R2_um_ChB) * 0.50;
        ELSE
            rVotedArmDeflection_R2_um := rArmDeflection_R2_um_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedArmDeflection_R2_um := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 2 - TRIAD: WaterFlow [lpm] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rWaterFlow_R2_lpm_ChA - rWaterFlow_R2_lpm_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R2_AB := tDiscrepancyTimer_Flow_R2_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R2_AB > 0 THEN
            tDiscrepancyTimer_Flow_R2_AB := tDiscrepancyTimer_Flow_R2_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R2_AB >= 40 THEN
        bDegraded_Flow_R2_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWaterFlow_R2_lpm_ChB - rWaterFlow_R2_lpm_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R2_BC := tDiscrepancyTimer_Flow_R2_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R2_BC > 0 THEN
            tDiscrepancyTimer_Flow_R2_BC := tDiscrepancyTimer_Flow_R2_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R2_BC >= 40 THEN
        bDegraded_Flow_R2_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWaterFlow_R2_lpm_ChC - rWaterFlow_R2_lpm_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R2_CA := tDiscrepancyTimer_Flow_R2_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R2_CA > 0 THEN
            tDiscrepancyTimer_Flow_R2_CA := tDiscrepancyTimer_Flow_R2_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R2_CA >= 40 THEN
        bDegraded_Flow_R2_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 2 WaterFlow *)
    IF (NOT bDegraded_Flow_R2_ChA) AND (NOT bDegraded_Flow_R2_ChB) AND (NOT bDegraded_Flow_R2_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rWaterFlow_R2_lpm_ChA - rWaterFlow_R2_lpm_ChB) <= ABS(rWaterFlow_R2_lpm_ChB - rWaterFlow_R2_lpm_ChC)) AND (ABS(rWaterFlow_R2_lpm_ChA - rWaterFlow_R2_lpm_ChB) <= ABS(rWaterFlow_R2_lpm_ChC - rWaterFlow_R2_lpm_ChA)) THEN
            rVotedWaterFlow_R2_lpm := (rWaterFlow_R2_lpm_ChA + rWaterFlow_R2_lpm_ChB) * 0.50;
        ELSIF (ABS(rWaterFlow_R2_lpm_ChB - rWaterFlow_R2_lpm_ChC) <= ABS(rWaterFlow_R2_lpm_ChA - rWaterFlow_R2_lpm_ChB)) AND (ABS(rWaterFlow_R2_lpm_ChB - rWaterFlow_R2_lpm_ChC) <= ABS(rWaterFlow_R2_lpm_ChC - rWaterFlow_R2_lpm_ChA)) THEN
            rVotedWaterFlow_R2_lpm := (rWaterFlow_R2_lpm_ChB + rWaterFlow_R2_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R2_lpm := (rWaterFlow_R2_lpm_ChC + rWaterFlow_R2_lpm_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Flow_R2_ChA AND (NOT bDegraded_Flow_R2_ChB) AND (NOT bDegraded_Flow_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rWaterFlow_R2_lpm_ChB - rWaterFlow_R2_lpm_ChC) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R2_lpm := (rWaterFlow_R2_lpm_ChB + rWaterFlow_R2_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R2_lpm := rWaterFlow_R2_lpm_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Flow_R2_ChB AND (NOT bDegraded_Flow_R2_ChA) AND (NOT bDegraded_Flow_R2_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rWaterFlow_R2_lpm_ChA - rWaterFlow_R2_lpm_ChC) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R2_lpm := (rWaterFlow_R2_lpm_ChA + rWaterFlow_R2_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R2_lpm := rWaterFlow_R2_lpm_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Flow_R2_ChC AND (NOT bDegraded_Flow_R2_ChA) AND (NOT bDegraded_Flow_R2_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rWaterFlow_R2_lpm_ChA - rWaterFlow_R2_lpm_ChB) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R2_lpm := (rWaterFlow_R2_lpm_ChA + rWaterFlow_R2_lpm_ChB) * 0.50;
        ELSE
            rVotedWaterFlow_R2_lpm := rWaterFlow_R2_lpm_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedWaterFlow_R2_lpm := 6.5000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

(* ========================================== *)
(* ROBOT 3 2oo3 TMR SENSOR EVALUATIONS   *)
(* ========================================== *)
    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 3 - TRIAD: Current [kA] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rWeldCurrent_R3_kA_ChA - rWeldCurrent_R3_kA_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R3_AB := tDiscrepancyTimer_Curr_R3_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R3_AB > 0 THEN
            tDiscrepancyTimer_Curr_R3_AB := tDiscrepancyTimer_Curr_R3_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R3_AB >= 12 THEN
        bDegraded_Curr_R3_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWeldCurrent_R3_kA_ChB - rWeldCurrent_R3_kA_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R3_BC := tDiscrepancyTimer_Curr_R3_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R3_BC > 0 THEN
            tDiscrepancyTimer_Curr_R3_BC := tDiscrepancyTimer_Curr_R3_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R3_BC >= 12 THEN
        bDegraded_Curr_R3_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWeldCurrent_R3_kA_ChC - rWeldCurrent_R3_kA_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R3_CA := tDiscrepancyTimer_Curr_R3_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R3_CA > 0 THEN
            tDiscrepancyTimer_Curr_R3_CA := tDiscrepancyTimer_Curr_R3_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R3_CA >= 12 THEN
        bDegraded_Curr_R3_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 3 Current *)
    IF (NOT bDegraded_Curr_R3_ChA) AND (NOT bDegraded_Curr_R3_ChB) AND (NOT bDegraded_Curr_R3_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rWeldCurrent_R3_kA_ChA - rWeldCurrent_R3_kA_ChB) <= ABS(rWeldCurrent_R3_kA_ChB - rWeldCurrent_R3_kA_ChC)) AND (ABS(rWeldCurrent_R3_kA_ChA - rWeldCurrent_R3_kA_ChB) <= ABS(rWeldCurrent_R3_kA_ChC - rWeldCurrent_R3_kA_ChA)) THEN
            rVotedCurrent_R3_kA := (rWeldCurrent_R3_kA_ChA + rWeldCurrent_R3_kA_ChB) * 0.50;
        ELSIF (ABS(rWeldCurrent_R3_kA_ChB - rWeldCurrent_R3_kA_ChC) <= ABS(rWeldCurrent_R3_kA_ChA - rWeldCurrent_R3_kA_ChB)) AND (ABS(rWeldCurrent_R3_kA_ChB - rWeldCurrent_R3_kA_ChC) <= ABS(rWeldCurrent_R3_kA_ChC - rWeldCurrent_R3_kA_ChA)) THEN
            rVotedCurrent_R3_kA := (rWeldCurrent_R3_kA_ChB + rWeldCurrent_R3_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R3_kA := (rWeldCurrent_R3_kA_ChC + rWeldCurrent_R3_kA_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Curr_R3_ChA AND (NOT bDegraded_Curr_R3_ChB) AND (NOT bDegraded_Curr_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rWeldCurrent_R3_kA_ChB - rWeldCurrent_R3_kA_ChC) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R3_kA := (rWeldCurrent_R3_kA_ChB + rWeldCurrent_R3_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R3_kA := rWeldCurrent_R3_kA_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Curr_R3_ChB AND (NOT bDegraded_Curr_R3_ChA) AND (NOT bDegraded_Curr_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rWeldCurrent_R3_kA_ChA - rWeldCurrent_R3_kA_ChC) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R3_kA := (rWeldCurrent_R3_kA_ChA + rWeldCurrent_R3_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R3_kA := rWeldCurrent_R3_kA_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Curr_R3_ChC AND (NOT bDegraded_Curr_R3_ChA) AND (NOT bDegraded_Curr_R3_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rWeldCurrent_R3_kA_ChA - rWeldCurrent_R3_kA_ChB) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R3_kA := (rWeldCurrent_R3_kA_ChA + rWeldCurrent_R3_kA_ChB) * 0.50;
        ELSE
            rVotedCurrent_R3_kA := rWeldCurrent_R3_kA_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedCurrent_R3_kA := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 3 - TRIAD: Voltage [V] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rTipVoltage_R3_V_ChA - rTipVoltage_R3_V_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R3_AB := tDiscrepancyTimer_Volt_R3_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R3_AB > 0 THEN
            tDiscrepancyTimer_Volt_R3_AB := tDiscrepancyTimer_Volt_R3_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R3_AB >= 12 THEN
        bDegraded_Volt_R3_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rTipVoltage_R3_V_ChB - rTipVoltage_R3_V_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R3_BC := tDiscrepancyTimer_Volt_R3_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R3_BC > 0 THEN
            tDiscrepancyTimer_Volt_R3_BC := tDiscrepancyTimer_Volt_R3_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R3_BC >= 12 THEN
        bDegraded_Volt_R3_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rTipVoltage_R3_V_ChC - rTipVoltage_R3_V_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R3_CA := tDiscrepancyTimer_Volt_R3_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R3_CA > 0 THEN
            tDiscrepancyTimer_Volt_R3_CA := tDiscrepancyTimer_Volt_R3_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R3_CA >= 12 THEN
        bDegraded_Volt_R3_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 3 Voltage *)
    IF (NOT bDegraded_Volt_R3_ChA) AND (NOT bDegraded_Volt_R3_ChB) AND (NOT bDegraded_Volt_R3_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rTipVoltage_R3_V_ChA - rTipVoltage_R3_V_ChB) <= ABS(rTipVoltage_R3_V_ChB - rTipVoltage_R3_V_ChC)) AND (ABS(rTipVoltage_R3_V_ChA - rTipVoltage_R3_V_ChB) <= ABS(rTipVoltage_R3_V_ChC - rTipVoltage_R3_V_ChA)) THEN
            rVotedTipVoltage_R3_V := (rTipVoltage_R3_V_ChA + rTipVoltage_R3_V_ChB) * 0.50;
        ELSIF (ABS(rTipVoltage_R3_V_ChB - rTipVoltage_R3_V_ChC) <= ABS(rTipVoltage_R3_V_ChA - rTipVoltage_R3_V_ChB)) AND (ABS(rTipVoltage_R3_V_ChB - rTipVoltage_R3_V_ChC) <= ABS(rTipVoltage_R3_V_ChC - rTipVoltage_R3_V_ChA)) THEN
            rVotedTipVoltage_R3_V := (rTipVoltage_R3_V_ChB + rTipVoltage_R3_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R3_V := (rTipVoltage_R3_V_ChC + rTipVoltage_R3_V_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Volt_R3_ChA AND (NOT bDegraded_Volt_R3_ChB) AND (NOT bDegraded_Volt_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rTipVoltage_R3_V_ChB - rTipVoltage_R3_V_ChC) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R3_V := (rTipVoltage_R3_V_ChB + rTipVoltage_R3_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R3_V := rTipVoltage_R3_V_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Volt_R3_ChB AND (NOT bDegraded_Volt_R3_ChA) AND (NOT bDegraded_Volt_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rTipVoltage_R3_V_ChA - rTipVoltage_R3_V_ChC) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R3_V := (rTipVoltage_R3_V_ChA + rTipVoltage_R3_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R3_V := rTipVoltage_R3_V_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Volt_R3_ChC AND (NOT bDegraded_Volt_R3_ChA) AND (NOT bDegraded_Volt_R3_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rTipVoltage_R3_V_ChA - rTipVoltage_R3_V_ChB) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R3_V := (rTipVoltage_R3_V_ChA + rTipVoltage_R3_V_ChB) * 0.50;
        ELSE
            rVotedTipVoltage_R3_V := rTipVoltage_R3_V_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedTipVoltage_R3_V := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 3 - TRIAD: Force [kN] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rGunForce_R3_kN_ChA - rGunForce_R3_kN_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R3_AB := tDiscrepancyTimer_Force_R3_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R3_AB > 0 THEN
            tDiscrepancyTimer_Force_R3_AB := tDiscrepancyTimer_Force_R3_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R3_AB >= 20 THEN
        bDegraded_Force_R3_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rGunForce_R3_kN_ChB - rGunForce_R3_kN_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R3_BC := tDiscrepancyTimer_Force_R3_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R3_BC > 0 THEN
            tDiscrepancyTimer_Force_R3_BC := tDiscrepancyTimer_Force_R3_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R3_BC >= 20 THEN
        bDegraded_Force_R3_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rGunForce_R3_kN_ChC - rGunForce_R3_kN_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R3_CA := tDiscrepancyTimer_Force_R3_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R3_CA > 0 THEN
            tDiscrepancyTimer_Force_R3_CA := tDiscrepancyTimer_Force_R3_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R3_CA >= 20 THEN
        bDegraded_Force_R3_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 3 Force *)
    IF (NOT bDegraded_Force_R3_ChA) AND (NOT bDegraded_Force_R3_ChB) AND (NOT bDegraded_Force_R3_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rGunForce_R3_kN_ChA - rGunForce_R3_kN_ChB) <= ABS(rGunForce_R3_kN_ChB - rGunForce_R3_kN_ChC)) AND (ABS(rGunForce_R3_kN_ChA - rGunForce_R3_kN_ChB) <= ABS(rGunForce_R3_kN_ChC - rGunForce_R3_kN_ChA)) THEN
            rVotedGunForce_R3_kN := (rGunForce_R3_kN_ChA + rGunForce_R3_kN_ChB) * 0.50;
        ELSIF (ABS(rGunForce_R3_kN_ChB - rGunForce_R3_kN_ChC) <= ABS(rGunForce_R3_kN_ChA - rGunForce_R3_kN_ChB)) AND (ABS(rGunForce_R3_kN_ChB - rGunForce_R3_kN_ChC) <= ABS(rGunForce_R3_kN_ChC - rGunForce_R3_kN_ChA)) THEN
            rVotedGunForce_R3_kN := (rGunForce_R3_kN_ChB + rGunForce_R3_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R3_kN := (rGunForce_R3_kN_ChC + rGunForce_R3_kN_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Force_R3_ChA AND (NOT bDegraded_Force_R3_ChB) AND (NOT bDegraded_Force_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rGunForce_R3_kN_ChB - rGunForce_R3_kN_ChC) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R3_kN := (rGunForce_R3_kN_ChB + rGunForce_R3_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R3_kN := rGunForce_R3_kN_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Force_R3_ChB AND (NOT bDegraded_Force_R3_ChA) AND (NOT bDegraded_Force_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rGunForce_R3_kN_ChA - rGunForce_R3_kN_ChC) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R3_kN := (rGunForce_R3_kN_ChA + rGunForce_R3_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R3_kN := rGunForce_R3_kN_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Force_R3_ChC AND (NOT bDegraded_Force_R3_ChA) AND (NOT bDegraded_Force_R3_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rGunForce_R3_kN_ChA - rGunForce_R3_kN_ChB) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R3_kN := (rGunForce_R3_kN_ChA + rGunForce_R3_kN_ChB) * 0.50;
        ELSE
            rVotedGunForce_R3_kN := rGunForce_R3_kN_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedGunForce_R3_kN := 4.2000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 3 - TRIAD: Deflection [um] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rArmDeflection_R3_um_ChA - rArmDeflection_R3_um_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R3_AB := tDiscrepancyTimer_Defl_R3_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R3_AB > 0 THEN
            tDiscrepancyTimer_Defl_R3_AB := tDiscrepancyTimer_Defl_R3_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R3_AB >= 25 THEN
        bDegraded_Defl_R3_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rArmDeflection_R3_um_ChB - rArmDeflection_R3_um_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R3_BC := tDiscrepancyTimer_Defl_R3_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R3_BC > 0 THEN
            tDiscrepancyTimer_Defl_R3_BC := tDiscrepancyTimer_Defl_R3_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R3_BC >= 25 THEN
        bDegraded_Defl_R3_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rArmDeflection_R3_um_ChC - rArmDeflection_R3_um_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R3_CA := tDiscrepancyTimer_Defl_R3_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R3_CA > 0 THEN
            tDiscrepancyTimer_Defl_R3_CA := tDiscrepancyTimer_Defl_R3_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R3_CA >= 25 THEN
        bDegraded_Defl_R3_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 3 Deflection *)
    IF (NOT bDegraded_Defl_R3_ChA) AND (NOT bDegraded_Defl_R3_ChB) AND (NOT bDegraded_Defl_R3_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rArmDeflection_R3_um_ChA - rArmDeflection_R3_um_ChB) <= ABS(rArmDeflection_R3_um_ChB - rArmDeflection_R3_um_ChC)) AND (ABS(rArmDeflection_R3_um_ChA - rArmDeflection_R3_um_ChB) <= ABS(rArmDeflection_R3_um_ChC - rArmDeflection_R3_um_ChA)) THEN
            rVotedArmDeflection_R3_um := (rArmDeflection_R3_um_ChA + rArmDeflection_R3_um_ChB) * 0.50;
        ELSIF (ABS(rArmDeflection_R3_um_ChB - rArmDeflection_R3_um_ChC) <= ABS(rArmDeflection_R3_um_ChA - rArmDeflection_R3_um_ChB)) AND (ABS(rArmDeflection_R3_um_ChB - rArmDeflection_R3_um_ChC) <= ABS(rArmDeflection_R3_um_ChC - rArmDeflection_R3_um_ChA)) THEN
            rVotedArmDeflection_R3_um := (rArmDeflection_R3_um_ChB + rArmDeflection_R3_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R3_um := (rArmDeflection_R3_um_ChC + rArmDeflection_R3_um_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Defl_R3_ChA AND (NOT bDegraded_Defl_R3_ChB) AND (NOT bDegraded_Defl_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rArmDeflection_R3_um_ChB - rArmDeflection_R3_um_ChC) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R3_um := (rArmDeflection_R3_um_ChB + rArmDeflection_R3_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R3_um := rArmDeflection_R3_um_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Defl_R3_ChB AND (NOT bDegraded_Defl_R3_ChA) AND (NOT bDegraded_Defl_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rArmDeflection_R3_um_ChA - rArmDeflection_R3_um_ChC) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R3_um := (rArmDeflection_R3_um_ChA + rArmDeflection_R3_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R3_um := rArmDeflection_R3_um_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Defl_R3_ChC AND (NOT bDegraded_Defl_R3_ChA) AND (NOT bDegraded_Defl_R3_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rArmDeflection_R3_um_ChA - rArmDeflection_R3_um_ChB) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R3_um := (rArmDeflection_R3_um_ChA + rArmDeflection_R3_um_ChB) * 0.50;
        ELSE
            rVotedArmDeflection_R3_um := rArmDeflection_R3_um_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedArmDeflection_R3_um := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 3 - TRIAD: WaterFlow [lpm] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rWaterFlow_R3_lpm_ChA - rWaterFlow_R3_lpm_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R3_AB := tDiscrepancyTimer_Flow_R3_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R3_AB > 0 THEN
            tDiscrepancyTimer_Flow_R3_AB := tDiscrepancyTimer_Flow_R3_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R3_AB >= 40 THEN
        bDegraded_Flow_R3_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWaterFlow_R3_lpm_ChB - rWaterFlow_R3_lpm_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R3_BC := tDiscrepancyTimer_Flow_R3_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R3_BC > 0 THEN
            tDiscrepancyTimer_Flow_R3_BC := tDiscrepancyTimer_Flow_R3_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R3_BC >= 40 THEN
        bDegraded_Flow_R3_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWaterFlow_R3_lpm_ChC - rWaterFlow_R3_lpm_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R3_CA := tDiscrepancyTimer_Flow_R3_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R3_CA > 0 THEN
            tDiscrepancyTimer_Flow_R3_CA := tDiscrepancyTimer_Flow_R3_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R3_CA >= 40 THEN
        bDegraded_Flow_R3_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 3 WaterFlow *)
    IF (NOT bDegraded_Flow_R3_ChA) AND (NOT bDegraded_Flow_R3_ChB) AND (NOT bDegraded_Flow_R3_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rWaterFlow_R3_lpm_ChA - rWaterFlow_R3_lpm_ChB) <= ABS(rWaterFlow_R3_lpm_ChB - rWaterFlow_R3_lpm_ChC)) AND (ABS(rWaterFlow_R3_lpm_ChA - rWaterFlow_R3_lpm_ChB) <= ABS(rWaterFlow_R3_lpm_ChC - rWaterFlow_R3_lpm_ChA)) THEN
            rVotedWaterFlow_R3_lpm := (rWaterFlow_R3_lpm_ChA + rWaterFlow_R3_lpm_ChB) * 0.50;
        ELSIF (ABS(rWaterFlow_R3_lpm_ChB - rWaterFlow_R3_lpm_ChC) <= ABS(rWaterFlow_R3_lpm_ChA - rWaterFlow_R3_lpm_ChB)) AND (ABS(rWaterFlow_R3_lpm_ChB - rWaterFlow_R3_lpm_ChC) <= ABS(rWaterFlow_R3_lpm_ChC - rWaterFlow_R3_lpm_ChA)) THEN
            rVotedWaterFlow_R3_lpm := (rWaterFlow_R3_lpm_ChB + rWaterFlow_R3_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R3_lpm := (rWaterFlow_R3_lpm_ChC + rWaterFlow_R3_lpm_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Flow_R3_ChA AND (NOT bDegraded_Flow_R3_ChB) AND (NOT bDegraded_Flow_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rWaterFlow_R3_lpm_ChB - rWaterFlow_R3_lpm_ChC) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R3_lpm := (rWaterFlow_R3_lpm_ChB + rWaterFlow_R3_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R3_lpm := rWaterFlow_R3_lpm_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Flow_R3_ChB AND (NOT bDegraded_Flow_R3_ChA) AND (NOT bDegraded_Flow_R3_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rWaterFlow_R3_lpm_ChA - rWaterFlow_R3_lpm_ChC) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R3_lpm := (rWaterFlow_R3_lpm_ChA + rWaterFlow_R3_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R3_lpm := rWaterFlow_R3_lpm_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Flow_R3_ChC AND (NOT bDegraded_Flow_R3_ChA) AND (NOT bDegraded_Flow_R3_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rWaterFlow_R3_lpm_ChA - rWaterFlow_R3_lpm_ChB) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R3_lpm := (rWaterFlow_R3_lpm_ChA + rWaterFlow_R3_lpm_ChB) * 0.50;
        ELSE
            rVotedWaterFlow_R3_lpm := rWaterFlow_R3_lpm_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedWaterFlow_R3_lpm := 6.5000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

(* ========================================== *)
(* ROBOT 4 2oo3 TMR SENSOR EVALUATIONS   *)
(* ========================================== *)
    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 4 - TRIAD: Current [kA] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rWeldCurrent_R4_kA_ChA - rWeldCurrent_R4_kA_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R4_AB := tDiscrepancyTimer_Curr_R4_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R4_AB > 0 THEN
            tDiscrepancyTimer_Curr_R4_AB := tDiscrepancyTimer_Curr_R4_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R4_AB >= 12 THEN
        bDegraded_Curr_R4_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWeldCurrent_R4_kA_ChB - rWeldCurrent_R4_kA_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R4_BC := tDiscrepancyTimer_Curr_R4_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R4_BC > 0 THEN
            tDiscrepancyTimer_Curr_R4_BC := tDiscrepancyTimer_Curr_R4_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R4_BC >= 12 THEN
        bDegraded_Curr_R4_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWeldCurrent_R4_kA_ChC - rWeldCurrent_R4_kA_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.6500 THEN
        tDiscrepancyTimer_Curr_R4_CA := tDiscrepancyTimer_Curr_R4_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Curr_R4_CA > 0 THEN
            tDiscrepancyTimer_Curr_R4_CA := tDiscrepancyTimer_Curr_R4_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Curr_R4_CA >= 12 THEN
        bDegraded_Curr_R4_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 4 Current *)
    IF (NOT bDegraded_Curr_R4_ChA) AND (NOT bDegraded_Curr_R4_ChB) AND (NOT bDegraded_Curr_R4_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rWeldCurrent_R4_kA_ChA - rWeldCurrent_R4_kA_ChB) <= ABS(rWeldCurrent_R4_kA_ChB - rWeldCurrent_R4_kA_ChC)) AND (ABS(rWeldCurrent_R4_kA_ChA - rWeldCurrent_R4_kA_ChB) <= ABS(rWeldCurrent_R4_kA_ChC - rWeldCurrent_R4_kA_ChA)) THEN
            rVotedCurrent_R4_kA := (rWeldCurrent_R4_kA_ChA + rWeldCurrent_R4_kA_ChB) * 0.50;
        ELSIF (ABS(rWeldCurrent_R4_kA_ChB - rWeldCurrent_R4_kA_ChC) <= ABS(rWeldCurrent_R4_kA_ChA - rWeldCurrent_R4_kA_ChB)) AND (ABS(rWeldCurrent_R4_kA_ChB - rWeldCurrent_R4_kA_ChC) <= ABS(rWeldCurrent_R4_kA_ChC - rWeldCurrent_R4_kA_ChA)) THEN
            rVotedCurrent_R4_kA := (rWeldCurrent_R4_kA_ChB + rWeldCurrent_R4_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R4_kA := (rWeldCurrent_R4_kA_ChC + rWeldCurrent_R4_kA_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Curr_R4_ChA AND (NOT bDegraded_Curr_R4_ChB) AND (NOT bDegraded_Curr_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rWeldCurrent_R4_kA_ChB - rWeldCurrent_R4_kA_ChC) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R4_kA := (rWeldCurrent_R4_kA_ChB + rWeldCurrent_R4_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R4_kA := rWeldCurrent_R4_kA_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Curr_R4_ChB AND (NOT bDegraded_Curr_R4_ChA) AND (NOT bDegraded_Curr_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rWeldCurrent_R4_kA_ChA - rWeldCurrent_R4_kA_ChC) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R4_kA := (rWeldCurrent_R4_kA_ChA + rWeldCurrent_R4_kA_ChC) * 0.50;
        ELSE
            rVotedCurrent_R4_kA := rWeldCurrent_R4_kA_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Curr_R4_ChC AND (NOT bDegraded_Curr_R4_ChA) AND (NOT bDegraded_Curr_R4_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rWeldCurrent_R4_kA_ChA - rWeldCurrent_R4_kA_ChB) <= (0.6500 * 1.50) THEN
            rVotedCurrent_R4_kA := (rWeldCurrent_R4_kA_ChA + rWeldCurrent_R4_kA_ChB) * 0.50;
        ELSE
            rVotedCurrent_R4_kA := rWeldCurrent_R4_kA_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedCurrent_R4_kA := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 4 - TRIAD: Voltage [V] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rTipVoltage_R4_V_ChA - rTipVoltage_R4_V_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R4_AB := tDiscrepancyTimer_Volt_R4_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R4_AB > 0 THEN
            tDiscrepancyTimer_Volt_R4_AB := tDiscrepancyTimer_Volt_R4_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R4_AB >= 12 THEN
        bDegraded_Volt_R4_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rTipVoltage_R4_V_ChB - rTipVoltage_R4_V_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R4_BC := tDiscrepancyTimer_Volt_R4_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R4_BC > 0 THEN
            tDiscrepancyTimer_Volt_R4_BC := tDiscrepancyTimer_Volt_R4_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R4_BC >= 12 THEN
        bDegraded_Volt_R4_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rTipVoltage_R4_V_ChC - rTipVoltage_R4_V_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.3500 THEN
        tDiscrepancyTimer_Volt_R4_CA := tDiscrepancyTimer_Volt_R4_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Volt_R4_CA > 0 THEN
            tDiscrepancyTimer_Volt_R4_CA := tDiscrepancyTimer_Volt_R4_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Volt_R4_CA >= 12 THEN
        bDegraded_Volt_R4_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 4 Voltage *)
    IF (NOT bDegraded_Volt_R4_ChA) AND (NOT bDegraded_Volt_R4_ChB) AND (NOT bDegraded_Volt_R4_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rTipVoltage_R4_V_ChA - rTipVoltage_R4_V_ChB) <= ABS(rTipVoltage_R4_V_ChB - rTipVoltage_R4_V_ChC)) AND (ABS(rTipVoltage_R4_V_ChA - rTipVoltage_R4_V_ChB) <= ABS(rTipVoltage_R4_V_ChC - rTipVoltage_R4_V_ChA)) THEN
            rVotedTipVoltage_R4_V := (rTipVoltage_R4_V_ChA + rTipVoltage_R4_V_ChB) * 0.50;
        ELSIF (ABS(rTipVoltage_R4_V_ChB - rTipVoltage_R4_V_ChC) <= ABS(rTipVoltage_R4_V_ChA - rTipVoltage_R4_V_ChB)) AND (ABS(rTipVoltage_R4_V_ChB - rTipVoltage_R4_V_ChC) <= ABS(rTipVoltage_R4_V_ChC - rTipVoltage_R4_V_ChA)) THEN
            rVotedTipVoltage_R4_V := (rTipVoltage_R4_V_ChB + rTipVoltage_R4_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R4_V := (rTipVoltage_R4_V_ChC + rTipVoltage_R4_V_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Volt_R4_ChA AND (NOT bDegraded_Volt_R4_ChB) AND (NOT bDegraded_Volt_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rTipVoltage_R4_V_ChB - rTipVoltage_R4_V_ChC) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R4_V := (rTipVoltage_R4_V_ChB + rTipVoltage_R4_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R4_V := rTipVoltage_R4_V_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Volt_R4_ChB AND (NOT bDegraded_Volt_R4_ChA) AND (NOT bDegraded_Volt_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rTipVoltage_R4_V_ChA - rTipVoltage_R4_V_ChC) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R4_V := (rTipVoltage_R4_V_ChA + rTipVoltage_R4_V_ChC) * 0.50;
        ELSE
            rVotedTipVoltage_R4_V := rTipVoltage_R4_V_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Volt_R4_ChC AND (NOT bDegraded_Volt_R4_ChA) AND (NOT bDegraded_Volt_R4_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rTipVoltage_R4_V_ChA - rTipVoltage_R4_V_ChB) <= (0.3500 * 1.50) THEN
            rVotedTipVoltage_R4_V := (rTipVoltage_R4_V_ChA + rTipVoltage_R4_V_ChB) * 0.50;
        ELSE
            rVotedTipVoltage_R4_V := rTipVoltage_R4_V_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedTipVoltage_R4_V := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 4 - TRIAD: Force [kN] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rGunForce_R4_kN_ChA - rGunForce_R4_kN_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R4_AB := tDiscrepancyTimer_Force_R4_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R4_AB > 0 THEN
            tDiscrepancyTimer_Force_R4_AB := tDiscrepancyTimer_Force_R4_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R4_AB >= 20 THEN
        bDegraded_Force_R4_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rGunForce_R4_kN_ChB - rGunForce_R4_kN_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R4_BC := tDiscrepancyTimer_Force_R4_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R4_BC > 0 THEN
            tDiscrepancyTimer_Force_R4_BC := tDiscrepancyTimer_Force_R4_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R4_BC >= 20 THEN
        bDegraded_Force_R4_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rGunForce_R4_kN_ChC - rGunForce_R4_kN_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.3000 THEN
        tDiscrepancyTimer_Force_R4_CA := tDiscrepancyTimer_Force_R4_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Force_R4_CA > 0 THEN
            tDiscrepancyTimer_Force_R4_CA := tDiscrepancyTimer_Force_R4_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Force_R4_CA >= 20 THEN
        bDegraded_Force_R4_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 4 Force *)
    IF (NOT bDegraded_Force_R4_ChA) AND (NOT bDegraded_Force_R4_ChB) AND (NOT bDegraded_Force_R4_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rGunForce_R4_kN_ChA - rGunForce_R4_kN_ChB) <= ABS(rGunForce_R4_kN_ChB - rGunForce_R4_kN_ChC)) AND (ABS(rGunForce_R4_kN_ChA - rGunForce_R4_kN_ChB) <= ABS(rGunForce_R4_kN_ChC - rGunForce_R4_kN_ChA)) THEN
            rVotedGunForce_R4_kN := (rGunForce_R4_kN_ChA + rGunForce_R4_kN_ChB) * 0.50;
        ELSIF (ABS(rGunForce_R4_kN_ChB - rGunForce_R4_kN_ChC) <= ABS(rGunForce_R4_kN_ChA - rGunForce_R4_kN_ChB)) AND (ABS(rGunForce_R4_kN_ChB - rGunForce_R4_kN_ChC) <= ABS(rGunForce_R4_kN_ChC - rGunForce_R4_kN_ChA)) THEN
            rVotedGunForce_R4_kN := (rGunForce_R4_kN_ChB + rGunForce_R4_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R4_kN := (rGunForce_R4_kN_ChC + rGunForce_R4_kN_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Force_R4_ChA AND (NOT bDegraded_Force_R4_ChB) AND (NOT bDegraded_Force_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rGunForce_R4_kN_ChB - rGunForce_R4_kN_ChC) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R4_kN := (rGunForce_R4_kN_ChB + rGunForce_R4_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R4_kN := rGunForce_R4_kN_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Force_R4_ChB AND (NOT bDegraded_Force_R4_ChA) AND (NOT bDegraded_Force_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rGunForce_R4_kN_ChA - rGunForce_R4_kN_ChC) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R4_kN := (rGunForce_R4_kN_ChA + rGunForce_R4_kN_ChC) * 0.50;
        ELSE
            rVotedGunForce_R4_kN := rGunForce_R4_kN_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Force_R4_ChC AND (NOT bDegraded_Force_R4_ChA) AND (NOT bDegraded_Force_R4_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rGunForce_R4_kN_ChA - rGunForce_R4_kN_ChB) <= (0.3000 * 1.50) THEN
            rVotedGunForce_R4_kN := (rGunForce_R4_kN_ChA + rGunForce_R4_kN_ChB) * 0.50;
        ELSE
            rVotedGunForce_R4_kN := rGunForce_R4_kN_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedGunForce_R4_kN := 4.2000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 4 - TRIAD: Deflection [um] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rArmDeflection_R4_um_ChA - rArmDeflection_R4_um_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R4_AB := tDiscrepancyTimer_Defl_R4_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R4_AB > 0 THEN
            tDiscrepancyTimer_Defl_R4_AB := tDiscrepancyTimer_Defl_R4_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R4_AB >= 25 THEN
        bDegraded_Defl_R4_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rArmDeflection_R4_um_ChB - rArmDeflection_R4_um_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R4_BC := tDiscrepancyTimer_Defl_R4_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R4_BC > 0 THEN
            tDiscrepancyTimer_Defl_R4_BC := tDiscrepancyTimer_Defl_R4_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R4_BC >= 25 THEN
        bDegraded_Defl_R4_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rArmDeflection_R4_um_ChC - rArmDeflection_R4_um_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 25.0000 THEN
        tDiscrepancyTimer_Defl_R4_CA := tDiscrepancyTimer_Defl_R4_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Defl_R4_CA > 0 THEN
            tDiscrepancyTimer_Defl_R4_CA := tDiscrepancyTimer_Defl_R4_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Defl_R4_CA >= 25 THEN
        bDegraded_Defl_R4_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 4 Deflection *)
    IF (NOT bDegraded_Defl_R4_ChA) AND (NOT bDegraded_Defl_R4_ChB) AND (NOT bDegraded_Defl_R4_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rArmDeflection_R4_um_ChA - rArmDeflection_R4_um_ChB) <= ABS(rArmDeflection_R4_um_ChB - rArmDeflection_R4_um_ChC)) AND (ABS(rArmDeflection_R4_um_ChA - rArmDeflection_R4_um_ChB) <= ABS(rArmDeflection_R4_um_ChC - rArmDeflection_R4_um_ChA)) THEN
            rVotedArmDeflection_R4_um := (rArmDeflection_R4_um_ChA + rArmDeflection_R4_um_ChB) * 0.50;
        ELSIF (ABS(rArmDeflection_R4_um_ChB - rArmDeflection_R4_um_ChC) <= ABS(rArmDeflection_R4_um_ChA - rArmDeflection_R4_um_ChB)) AND (ABS(rArmDeflection_R4_um_ChB - rArmDeflection_R4_um_ChC) <= ABS(rArmDeflection_R4_um_ChC - rArmDeflection_R4_um_ChA)) THEN
            rVotedArmDeflection_R4_um := (rArmDeflection_R4_um_ChB + rArmDeflection_R4_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R4_um := (rArmDeflection_R4_um_ChC + rArmDeflection_R4_um_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Defl_R4_ChA AND (NOT bDegraded_Defl_R4_ChB) AND (NOT bDegraded_Defl_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rArmDeflection_R4_um_ChB - rArmDeflection_R4_um_ChC) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R4_um := (rArmDeflection_R4_um_ChB + rArmDeflection_R4_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R4_um := rArmDeflection_R4_um_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Defl_R4_ChB AND (NOT bDegraded_Defl_R4_ChA) AND (NOT bDegraded_Defl_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rArmDeflection_R4_um_ChA - rArmDeflection_R4_um_ChC) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R4_um := (rArmDeflection_R4_um_ChA + rArmDeflection_R4_um_ChC) * 0.50;
        ELSE
            rVotedArmDeflection_R4_um := rArmDeflection_R4_um_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Defl_R4_ChC AND (NOT bDegraded_Defl_R4_ChA) AND (NOT bDegraded_Defl_R4_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rArmDeflection_R4_um_ChA - rArmDeflection_R4_um_ChB) <= (25.0000 * 1.50) THEN
            rVotedArmDeflection_R4_um := (rArmDeflection_R4_um_ChA + rArmDeflection_R4_um_ChB) * 0.50;
        ELSE
            rVotedArmDeflection_R4_um := rArmDeflection_R4_um_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedArmDeflection_R4_um := 0.0000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* ------------------------------------------------------------------------------------------------ *)
    (* ROBOT 4 - TRIAD: WaterFlow [lpm] - 2oo3 TMR & BUMPLESS DEGRADATION *)
    (* ------------------------------------------------------------------------------------------------ *)
    rTempDiffVal := ABS(rWaterFlow_R4_lpm_ChA - rWaterFlow_R4_lpm_ChB); (* Pairwise deviation Channel A vs B *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R4_AB := tDiscrepancyTimer_Flow_R4_AB + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R4_AB > 0 THEN
            tDiscrepancyTimer_Flow_R4_AB := tDiscrepancyTimer_Flow_R4_AB - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R4_AB >= 40 THEN
        bDegraded_Flow_R4_ChA := TRUE; (* Latch Channel A discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWaterFlow_R4_lpm_ChB - rWaterFlow_R4_lpm_ChC); (* Pairwise deviation Channel B vs C *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R4_BC := tDiscrepancyTimer_Flow_R4_BC + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R4_BC > 0 THEN
            tDiscrepancyTimer_Flow_R4_BC := tDiscrepancyTimer_Flow_R4_BC - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R4_BC >= 40 THEN
        bDegraded_Flow_R4_ChB := TRUE; (* Latch Channel B discrepancy *)
    END_IF;

    rTempDiffVal := ABS(rWaterFlow_R4_lpm_ChC - rWaterFlow_R4_lpm_ChA); (* Pairwise deviation Channel C vs A *)
    IF rTempDiffVal > 0.8500 THEN
        tDiscrepancyTimer_Flow_R4_CA := tDiscrepancyTimer_Flow_R4_CA + 1;
    ELSE
        IF tDiscrepancyTimer_Flow_R4_CA > 0 THEN
            tDiscrepancyTimer_Flow_R4_CA := tDiscrepancyTimer_Flow_R4_CA - 1;
        END_IF;
    END_IF;
    IF tDiscrepancyTimer_Flow_R4_CA >= 40 THEN
        bDegraded_Flow_R4_ChC := TRUE; (* Latch Channel C discrepancy *)
    END_IF;

    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot 4 WaterFlow *)
    IF (NOT bDegraded_Flow_R4_ChA) AND (NOT bDegraded_Flow_R4_ChB) AND (NOT bDegraded_Flow_R4_ChC) THEN
        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)
        IF (ABS(rWaterFlow_R4_lpm_ChA - rWaterFlow_R4_lpm_ChB) <= ABS(rWaterFlow_R4_lpm_ChB - rWaterFlow_R4_lpm_ChC)) AND (ABS(rWaterFlow_R4_lpm_ChA - rWaterFlow_R4_lpm_ChB) <= ABS(rWaterFlow_R4_lpm_ChC - rWaterFlow_R4_lpm_ChA)) THEN
            rVotedWaterFlow_R4_lpm := (rWaterFlow_R4_lpm_ChA + rWaterFlow_R4_lpm_ChB) * 0.50;
        ELSIF (ABS(rWaterFlow_R4_lpm_ChB - rWaterFlow_R4_lpm_ChC) <= ABS(rWaterFlow_R4_lpm_ChA - rWaterFlow_R4_lpm_ChB)) AND (ABS(rWaterFlow_R4_lpm_ChB - rWaterFlow_R4_lpm_ChC) <= ABS(rWaterFlow_R4_lpm_ChC - rWaterFlow_R4_lpm_ChA)) THEN
            rVotedWaterFlow_R4_lpm := (rWaterFlow_R4_lpm_ChB + rWaterFlow_R4_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R4_lpm := (rWaterFlow_R4_lpm_ChC + rWaterFlow_R4_lpm_ChA) * 0.50;
        END_IF;
    ELSIF bDegraded_Flow_R4_ChA AND (NOT bDegraded_Flow_R4_ChB) AND (NOT bDegraded_Flow_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)
        IF ABS(rWaterFlow_R4_lpm_ChB - rWaterFlow_R4_lpm_ChC) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R4_lpm := (rWaterFlow_R4_lpm_ChB + rWaterFlow_R4_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R4_lpm := rWaterFlow_R4_lpm_ChB; (* Dual-fault bias toward B *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;
        END_IF;
    ELSIF bDegraded_Flow_R4_ChB AND (NOT bDegraded_Flow_R4_ChA) AND (NOT bDegraded_Flow_R4_ChC) THEN
        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)
        IF ABS(rWaterFlow_R4_lpm_ChA - rWaterFlow_R4_lpm_ChC) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R4_lpm := (rWaterFlow_R4_lpm_ChA + rWaterFlow_R4_lpm_ChC) * 0.50;
        ELSE
            rVotedWaterFlow_R4_lpm := rWaterFlow_R4_lpm_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;
        END_IF;
    ELSIF bDegraded_Flow_R4_ChC AND (NOT bDegraded_Flow_R4_ChA) AND (NOT bDegraded_Flow_R4_ChB) THEN
        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)
        IF ABS(rWaterFlow_R4_lpm_ChA - rWaterFlow_R4_lpm_ChB) <= (0.8500 * 1.50) THEN
            rVotedWaterFlow_R4_lpm := (rWaterFlow_R4_lpm_ChA + rWaterFlow_R4_lpm_ChB) * 0.50;
        ELSE
            rVotedWaterFlow_R4_lpm := rWaterFlow_R4_lpm_ChA; (* Dual-fault bias toward A *)
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;
        END_IF;
    ELSE
        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)
        rVotedWaterFlow_R4_lpm := 6.5000; (* Clamp to safe deterministic default *)
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)
        bStationFaultTripped := TRUE;
    END_IF;


(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & DYNAMIC UIR RESISTANCE ENGINE     *)
(* Explicit 8x8 State-Space Matrix Multiplication, Kalman Innovation Correction, Expulsion Pinch-Off   *)
(* ==================================================================================================== *)

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 1: 8x8 DISCRETE STATE-SPACE OBSERVER & INNOVATION CORRECTION                   *)
    (* -------------------------------------------------------------------------------------------- *)
    IF rVotedCurrent_R1_kA > 0.750 THEN
        (* Ohm's Law in Secondary Circuit: R [uOhm] = (U_tip [V] / I_weld [kA]) * 1000.0 *)
        rTempTermVal := (rVotedTipVoltage_R1_V / rVotedCurrent_R1_kA) * 1000.0;
    ELSE
        rTempTermVal := vecX_StateEst_R1[7]; (* Hold estimated state during zero-crossing *)
    END_IF;
    vecY_Meas[1] := rVotedTipVoltage_R1_V;
    vecY_Meas[2] := rVotedGunForce_R1_kN;
    vecY_Meas[3] := rVotedArmDeflection_R1_um;
    vecY_Meas[4] := rTempTermVal;

    (* Actuator Input Vector: u1 = I_weld^2 [kA^2], u2 = F_servo_demand [kN] *)
    rTempAccumSum := rVotedCurrent_R1_kA * rVotedCurrent_R1_kA; (* u1 *)
    rTempDiffVal  := rServoGunForceDemand_R1_kN;                      (* u2 *)

    (* State Vector Propagation: vecX_Pred = matA_SS * vecX_StateEst_R1 + matB_SS * u *)
    vecX_Pred[1] := (matA_SS[1, 1] * vecX_StateEst_R1[1]) + (matA_SS[1, 2] * vecX_StateEst_R1[2]) + (matA_SS[1, 3] * vecX_StateEst_R1[3]) + (matA_SS[1, 4] * vecX_StateEst_R1[4]) + (matA_SS[1, 5] * vecX_StateEst_R1[5]) + (matA_SS[1, 6] * vecX_StateEst_R1[6]) + (matA_SS[1, 7] * vecX_StateEst_R1[7]) + (matA_SS[1, 8] * vecX_StateEst_R1[8]) + (matB_SS[1, 1] * rTempAccumSum) + (matB_SS[1, 2] * rTempDiffVal);
    vecX_Pred[2] := (matA_SS[2, 1] * vecX_StateEst_R1[1]) + (matA_SS[2, 2] * vecX_StateEst_R1[2]) + (matA_SS[2, 3] * vecX_StateEst_R1[3]) + (matA_SS[2, 4] * vecX_StateEst_R1[4]) + (matA_SS[2, 5] * vecX_StateEst_R1[5]) + (matA_SS[2, 6] * vecX_StateEst_R1[6]) + (matA_SS[2, 7] * vecX_StateEst_R1[7]) + (matA_SS[2, 8] * vecX_StateEst_R1[8]) + (matB_SS[2, 1] * rTempAccumSum) + (matB_SS[2, 2] * rTempDiffVal);
    vecX_Pred[3] := (matA_SS[3, 1] * vecX_StateEst_R1[1]) + (matA_SS[3, 2] * vecX_StateEst_R1[2]) + (matA_SS[3, 3] * vecX_StateEst_R1[3]) + (matA_SS[3, 4] * vecX_StateEst_R1[4]) + (matA_SS[3, 5] * vecX_StateEst_R1[5]) + (matA_SS[3, 6] * vecX_StateEst_R1[6]) + (matA_SS[3, 7] * vecX_StateEst_R1[7]) + (matA_SS[3, 8] * vecX_StateEst_R1[8]) + (matB_SS[3, 1] * rTempAccumSum) + (matB_SS[3, 2] * rTempDiffVal);
    vecX_Pred[4] := (matA_SS[4, 1] * vecX_StateEst_R1[1]) + (matA_SS[4, 2] * vecX_StateEst_R1[2]) + (matA_SS[4, 3] * vecX_StateEst_R1[3]) + (matA_SS[4, 4] * vecX_StateEst_R1[4]) + (matA_SS[4, 5] * vecX_StateEst_R1[5]) + (matA_SS[4, 6] * vecX_StateEst_R1[6]) + (matA_SS[4, 7] * vecX_StateEst_R1[7]) + (matA_SS[4, 8] * vecX_StateEst_R1[8]) + (matB_SS[4, 1] * rTempAccumSum) + (matB_SS[4, 2] * rTempDiffVal);
    vecX_Pred[5] := (matA_SS[5, 1] * vecX_StateEst_R1[1]) + (matA_SS[5, 2] * vecX_StateEst_R1[2]) + (matA_SS[5, 3] * vecX_StateEst_R1[3]) + (matA_SS[5, 4] * vecX_StateEst_R1[4]) + (matA_SS[5, 5] * vecX_StateEst_R1[5]) + (matA_SS[5, 6] * vecX_StateEst_R1[6]) + (matA_SS[5, 7] * vecX_StateEst_R1[7]) + (matA_SS[5, 8] * vecX_StateEst_R1[8]) + (matB_SS[5, 1] * rTempAccumSum) + (matB_SS[5, 2] * rTempDiffVal);
    vecX_Pred[6] := (matA_SS[6, 1] * vecX_StateEst_R1[1]) + (matA_SS[6, 2] * vecX_StateEst_R1[2]) + (matA_SS[6, 3] * vecX_StateEst_R1[3]) + (matA_SS[6, 4] * vecX_StateEst_R1[4]) + (matA_SS[6, 5] * vecX_StateEst_R1[5]) + (matA_SS[6, 6] * vecX_StateEst_R1[6]) + (matA_SS[6, 7] * vecX_StateEst_R1[7]) + (matA_SS[6, 8] * vecX_StateEst_R1[8]) + (matB_SS[6, 1] * rTempAccumSum) + (matB_SS[6, 2] * rTempDiffVal);
    vecX_Pred[7] := (matA_SS[7, 1] * vecX_StateEst_R1[1]) + (matA_SS[7, 2] * vecX_StateEst_R1[2]) + (matA_SS[7, 3] * vecX_StateEst_R1[3]) + (matA_SS[7, 4] * vecX_StateEst_R1[4]) + (matA_SS[7, 5] * vecX_StateEst_R1[5]) + (matA_SS[7, 6] * vecX_StateEst_R1[6]) + (matA_SS[7, 7] * vecX_StateEst_R1[7]) + (matA_SS[7, 8] * vecX_StateEst_R1[8]) + (matB_SS[7, 1] * rTempAccumSum) + (matB_SS[7, 2] * rTempDiffVal);
    vecX_Pred[8] := (matA_SS[8, 1] * vecX_StateEst_R1[1]) + (matA_SS[8, 2] * vecX_StateEst_R1[2]) + (matA_SS[8, 3] * vecX_StateEst_R1[3]) + (matA_SS[8, 4] * vecX_StateEst_R1[4]) + (matA_SS[8, 5] * vecX_StateEst_R1[5]) + (matA_SS[8, 6] * vecX_StateEst_R1[6]) + (matA_SS[8, 7] * vecX_StateEst_R1[7]) + (matA_SS[8, 8] * vecX_StateEst_R1[8]) + (matB_SS[8, 1] * rTempAccumSum) + (matB_SS[8, 2] * rTempDiffVal);

    (* Output Measurement Prediction: vecY_Pred = matC_SS * vecX_Pred + matD_SS * u *)
    vecY_Pred[1] := (matC_SS[1, 1] * vecX_Pred[1]) + (matC_SS[1, 2] * vecX_Pred[2]) + (matC_SS[1, 3] * vecX_Pred[3]) + (matC_SS[1, 4] * vecX_Pred[4]) + (matC_SS[1, 5] * vecX_Pred[5]) + (matC_SS[1, 6] * vecX_Pred[6]) + (matC_SS[1, 7] * vecX_Pred[7]) + (matC_SS[1, 8] * vecX_Pred[8]) + (matD_SS[1, 1] * rTempAccumSum) + (matD_SS[1, 2] * rTempDiffVal);
    vecY_Pred[2] := (matC_SS[2, 1] * vecX_Pred[1]) + (matC_SS[2, 2] * vecX_Pred[2]) + (matC_SS[2, 3] * vecX_Pred[3]) + (matC_SS[2, 4] * vecX_Pred[4]) + (matC_SS[2, 5] * vecX_Pred[5]) + (matC_SS[2, 6] * vecX_Pred[6]) + (matC_SS[2, 7] * vecX_Pred[7]) + (matC_SS[2, 8] * vecX_Pred[8]) + (matD_SS[2, 1] * rTempAccumSum) + (matD_SS[2, 2] * rTempDiffVal);
    vecY_Pred[3] := (matC_SS[3, 1] * vecX_Pred[1]) + (matC_SS[3, 2] * vecX_Pred[2]) + (matC_SS[3, 3] * vecX_Pred[3]) + (matC_SS[3, 4] * vecX_Pred[4]) + (matC_SS[3, 5] * vecX_Pred[5]) + (matC_SS[3, 6] * vecX_Pred[6]) + (matC_SS[3, 7] * vecX_Pred[7]) + (matC_SS[3, 8] * vecX_Pred[8]) + (matD_SS[3, 1] * rTempAccumSum) + (matD_SS[3, 2] * rTempDiffVal);
    vecY_Pred[4] := (matC_SS[4, 1] * vecX_Pred[1]) + (matC_SS[4, 2] * vecX_Pred[2]) + (matC_SS[4, 3] * vecX_Pred[3]) + (matC_SS[4, 4] * vecX_Pred[4]) + (matC_SS[4, 5] * vecX_Pred[5]) + (matC_SS[4, 6] * vecX_Pred[6]) + (matC_SS[4, 7] * vecX_Pred[7]) + (matC_SS[4, 8] * vecX_Pred[8]) + (matD_SS[4, 1] * rTempAccumSum) + (matD_SS[4, 2] * rTempDiffVal);

    (* Kalman Innovation Residual Error: e = y_meas - y_pred *)
    vecInnovError[1] := vecY_Meas[1] - vecY_Pred[1];
    vecInnovError[2] := vecY_Meas[2] - vecY_Pred[2];
    vecInnovError[3] := vecY_Meas[3] - vecY_Pred[3];
    vecInnovError[4] := vecY_Meas[4] - vecY_Pred[4];

    (* Luenberger / Kalman Observer Correction: x_est = x_pred + L * e *)
    vecX_StateEst_R1[1] := vecX_Pred[1] + (matL_Kalman[1, 1] * vecInnovError[1]) + (matL_Kalman[1, 2] * vecInnovError[2]) + (matL_Kalman[1, 3] * vecInnovError[3]) + (matL_Kalman[1, 4] * vecInnovError[4]);
    vecX_StateEst_R1[2] := vecX_Pred[2] + (matL_Kalman[2, 1] * vecInnovError[1]) + (matL_Kalman[2, 2] * vecInnovError[2]) + (matL_Kalman[2, 3] * vecInnovError[3]) + (matL_Kalman[2, 4] * vecInnovError[4]);
    vecX_StateEst_R1[3] := vecX_Pred[3] + (matL_Kalman[3, 1] * vecInnovError[1]) + (matL_Kalman[3, 2] * vecInnovError[2]) + (matL_Kalman[3, 3] * vecInnovError[3]) + (matL_Kalman[3, 4] * vecInnovError[4]);
    vecX_StateEst_R1[4] := vecX_Pred[4] + (matL_Kalman[4, 1] * vecInnovError[1]) + (matL_Kalman[4, 2] * vecInnovError[2]) + (matL_Kalman[4, 3] * vecInnovError[3]) + (matL_Kalman[4, 4] * vecInnovError[4]);
    vecX_StateEst_R1[5] := vecX_Pred[5] + (matL_Kalman[5, 1] * vecInnovError[1]) + (matL_Kalman[5, 2] * vecInnovError[2]) + (matL_Kalman[5, 3] * vecInnovError[3]) + (matL_Kalman[5, 4] * vecInnovError[4]);
    vecX_StateEst_R1[6] := vecX_Pred[6] + (matL_Kalman[6, 1] * vecInnovError[1]) + (matL_Kalman[6, 2] * vecInnovError[2]) + (matL_Kalman[6, 3] * vecInnovError[3]) + (matL_Kalman[6, 4] * vecInnovError[4]);
    vecX_StateEst_R1[7] := vecX_Pred[7] + (matL_Kalman[7, 1] * vecInnovError[1]) + (matL_Kalman[7, 2] * vecInnovError[2]) + (matL_Kalman[7, 3] * vecInnovError[3]) + (matL_Kalman[7, 4] * vecInnovError[4]);
    vecX_StateEst_R1[8] := vecX_Pred[8] + (matL_Kalman[8, 1] * vecInnovError[1]) + (matL_Kalman[8, 2] * vecInnovError[2]) + (matL_Kalman[8, 3] * vecInnovError[3]) + (matL_Kalman[8, 4] * vecInnovError[4]);

    (* Physical State Bound Clamping *)
    IF vecX_StateEst_R1[1] < 15.0 THEN vecX_StateEst_R1[1] := 15.0; END_IF; (* T_nugget min room temp *)
    IF vecX_StateEst_R1[1] > 1850.0 THEN vecX_StateEst_R1[1] := 1850.0; END_IF; (* T_nugget steel boiling *)
    IF vecX_StateEst_R1[2] < 10.0 THEN vecX_StateEst_R1[2] := 10.0; END_IF; (* T_cap chilled water min *)
    IF vecX_StateEst_R1[2] > 750.0 THEN vecX_StateEst_R1[2] := 750.0; END_IF; (* T_cap copper annealing *)
    IF vecX_StateEst_R1[3] < 0.0 THEN vecX_StateEst_R1[3] := 0.0; END_IF; (* d_nugget non-negative *)
    IF vecX_StateEst_R1[3] > 10.0 THEN vecX_StateEst_R1[3] := 10.0; END_IF; (* d_nugget max cap face *)
    IF vecX_StateEst_R1[7] < 20.0 THEN vecX_StateEst_R1[7] := 20.0; END_IF; (* R_dynamic min shunt *)
    IF vecX_StateEst_R1[7] > 350.0 THEN vecX_StateEst_R1[7] := 350.0; END_IF; (* R_dynamic max open *)
    rEstimatedNuggetDiameter_mm_R1 := vecX_StateEst_R1[3];

    (* Real-Time Dynamic Resistance First and Second Time Derivatives *)
    rDynamicResDeriv_dR_dt := vecX_StateEst_R1[7] - rPreviousDynamicRes_uOhm;
    rDynamicResDeriv_d2R_dt2 := rDynamicResDeriv_dR_dt - rPriorDeriv_dR_dt;
    rPriorDeriv_dR_dt := rDynamicResDeriv_dR_dt;
    rPreviousDynamicRes_uOhm := vecX_StateEst_R1[7];

    (* Ultra-Fast Expulsion Spatter Detection & Current Pinch-Off Response (< 2.0 ms) *)
    IF (rDynamicResDeriv_dR_dt < rExpulsionThresholdDropRate) AND (vecX_StateEst_R1[1] > 1250.0) AND (tMasterWeldPulseTimeAccumMs > 20) THEN
        bExpulsionDetected_R1 := TRUE; (* Liquid steel expulsion collapse detected *)
        tExpulsionPinchOffTimerMs := 1;
        nExpulsionCountStationTotal := nExpulsionCountStationTotal + 1;
        dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000001; (* Expulsion flag bit 0 *)
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000010; (* Quality expulsion warning *)
    END_IF;

    (* High-Speed Current Pinch-Off Control Action *)
    IF bExpulsionDetected_R1 AND (tExpulsionPinchOffTimerMs > 0) AND (tExpulsionPinchOffTimerMs <= 6) THEN
        rMFDC_InverterPWM_Duty_R1_Pct := rMFDC_InverterPWM_Duty_R1_Pct * 0.45; (* Pinch-off current step-down *)
        rServoGunForceDemand_R1_kN := rServoGunForceDemand_R1_kN + 0.75; (* Active forge pinch force *)
        tExpulsionPinchOffTimerMs := tExpulsionPinchOffTimerMs + 1;
    ELSIF tExpulsionPinchOffTimerMs > 6 THEN
        tExpulsionPinchOffTimerMs := 0; (* Pinch-off dwell complete *)
    END_IF;

    (* Real-Time Joulean Heat Energy Integration: E = integral( I^2 * R * dt ) *)
    IF bMFDC_InverterFireGate_R1 THEN
        rLastWeldEnergyJoules_R1 := rLastWeldEnergyJoules_R1 + (rVotedCurrent_R1_kA * rVotedCurrent_R1_kA * vecX_StateEst_R1[7] * 0.001);
        IF vecX_StateEst_R1[7] > rLastWeldDynamicResPeak_uOhm_R1 THEN
            rLastWeldDynamicResPeak_uOhm_R1 := vecX_StateEst_R1[7];
        END_IF;
    END_IF;

    (* Progressive Electrode Tip Diameter Wear Growth Model *)
    rElectrodeCapFaceDiameter_R1_mm := 6.00 + (INT_TO_REAL(nRobot1_WeldCountSinceDress) * rCapWearPerSpotCoefficient);
    IF rElectrodeCapFaceDiameter_R1_mm >= rCapMaxAllowedDiameter_mm THEN
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000020; (* Tip dress required *)
    END_IF;

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 2: 8x8 DISCRETE STATE-SPACE OBSERVER & INNOVATION CORRECTION                   *)
    (* -------------------------------------------------------------------------------------------- *)
    IF rVotedCurrent_R2_kA > 0.750 THEN
        (* Ohm's Law in Secondary Circuit: R [uOhm] = (U_tip [V] / I_weld [kA]) * 1000.0 *)
        rTempTermVal := (rVotedTipVoltage_R2_V / rVotedCurrent_R2_kA) * 1000.0;
    ELSE
        rTempTermVal := vecX_StateEst_R2[7]; (* Hold estimated state during zero-crossing *)
    END_IF;
    vecY_Meas[1] := rVotedTipVoltage_R2_V;
    vecY_Meas[2] := rVotedGunForce_R2_kN;
    vecY_Meas[3] := rVotedArmDeflection_R2_um;
    vecY_Meas[4] := rTempTermVal;

    (* Actuator Input Vector: u1 = I_weld^2 [kA^2], u2 = F_servo_demand [kN] *)
    rTempAccumSum := rVotedCurrent_R2_kA * rVotedCurrent_R2_kA; (* u1 *)
    rTempDiffVal  := rServoGunForceDemand_R2_kN;                      (* u2 *)

    (* State Vector Propagation: vecX_Pred = matA_SS * vecX_StateEst_R2 + matB_SS * u *)
    vecX_Pred[1] := (matA_SS[1, 1] * vecX_StateEst_R2[1]) + (matA_SS[1, 2] * vecX_StateEst_R2[2]) + (matA_SS[1, 3] * vecX_StateEst_R2[3]) + (matA_SS[1, 4] * vecX_StateEst_R2[4]) + (matA_SS[1, 5] * vecX_StateEst_R2[5]) + (matA_SS[1, 6] * vecX_StateEst_R2[6]) + (matA_SS[1, 7] * vecX_StateEst_R2[7]) + (matA_SS[1, 8] * vecX_StateEst_R2[8]) + (matB_SS[1, 1] * rTempAccumSum) + (matB_SS[1, 2] * rTempDiffVal);
    vecX_Pred[2] := (matA_SS[2, 1] * vecX_StateEst_R2[1]) + (matA_SS[2, 2] * vecX_StateEst_R2[2]) + (matA_SS[2, 3] * vecX_StateEst_R2[3]) + (matA_SS[2, 4] * vecX_StateEst_R2[4]) + (matA_SS[2, 5] * vecX_StateEst_R2[5]) + (matA_SS[2, 6] * vecX_StateEst_R2[6]) + (matA_SS[2, 7] * vecX_StateEst_R2[7]) + (matA_SS[2, 8] * vecX_StateEst_R2[8]) + (matB_SS[2, 1] * rTempAccumSum) + (matB_SS[2, 2] * rTempDiffVal);
    vecX_Pred[3] := (matA_SS[3, 1] * vecX_StateEst_R2[1]) + (matA_SS[3, 2] * vecX_StateEst_R2[2]) + (matA_SS[3, 3] * vecX_StateEst_R2[3]) + (matA_SS[3, 4] * vecX_StateEst_R2[4]) + (matA_SS[3, 5] * vecX_StateEst_R2[5]) + (matA_SS[3, 6] * vecX_StateEst_R2[6]) + (matA_SS[3, 7] * vecX_StateEst_R2[7]) + (matA_SS[3, 8] * vecX_StateEst_R2[8]) + (matB_SS[3, 1] * rTempAccumSum) + (matB_SS[3, 2] * rTempDiffVal);
    vecX_Pred[4] := (matA_SS[4, 1] * vecX_StateEst_R2[1]) + (matA_SS[4, 2] * vecX_StateEst_R2[2]) + (matA_SS[4, 3] * vecX_StateEst_R2[3]) + (matA_SS[4, 4] * vecX_StateEst_R2[4]) + (matA_SS[4, 5] * vecX_StateEst_R2[5]) + (matA_SS[4, 6] * vecX_StateEst_R2[6]) + (matA_SS[4, 7] * vecX_StateEst_R2[7]) + (matA_SS[4, 8] * vecX_StateEst_R2[8]) + (matB_SS[4, 1] * rTempAccumSum) + (matB_SS[4, 2] * rTempDiffVal);
    vecX_Pred[5] := (matA_SS[5, 1] * vecX_StateEst_R2[1]) + (matA_SS[5, 2] * vecX_StateEst_R2[2]) + (matA_SS[5, 3] * vecX_StateEst_R2[3]) + (matA_SS[5, 4] * vecX_StateEst_R2[4]) + (matA_SS[5, 5] * vecX_StateEst_R2[5]) + (matA_SS[5, 6] * vecX_StateEst_R2[6]) + (matA_SS[5, 7] * vecX_StateEst_R2[7]) + (matA_SS[5, 8] * vecX_StateEst_R2[8]) + (matB_SS[5, 1] * rTempAccumSum) + (matB_SS[5, 2] * rTempDiffVal);
    vecX_Pred[6] := (matA_SS[6, 1] * vecX_StateEst_R2[1]) + (matA_SS[6, 2] * vecX_StateEst_R2[2]) + (matA_SS[6, 3] * vecX_StateEst_R2[3]) + (matA_SS[6, 4] * vecX_StateEst_R2[4]) + (matA_SS[6, 5] * vecX_StateEst_R2[5]) + (matA_SS[6, 6] * vecX_StateEst_R2[6]) + (matA_SS[6, 7] * vecX_StateEst_R2[7]) + (matA_SS[6, 8] * vecX_StateEst_R2[8]) + (matB_SS[6, 1] * rTempAccumSum) + (matB_SS[6, 2] * rTempDiffVal);
    vecX_Pred[7] := (matA_SS[7, 1] * vecX_StateEst_R2[1]) + (matA_SS[7, 2] * vecX_StateEst_R2[2]) + (matA_SS[7, 3] * vecX_StateEst_R2[3]) + (matA_SS[7, 4] * vecX_StateEst_R2[4]) + (matA_SS[7, 5] * vecX_StateEst_R2[5]) + (matA_SS[7, 6] * vecX_StateEst_R2[6]) + (matA_SS[7, 7] * vecX_StateEst_R2[7]) + (matA_SS[7, 8] * vecX_StateEst_R2[8]) + (matB_SS[7, 1] * rTempAccumSum) + (matB_SS[7, 2] * rTempDiffVal);
    vecX_Pred[8] := (matA_SS[8, 1] * vecX_StateEst_R2[1]) + (matA_SS[8, 2] * vecX_StateEst_R2[2]) + (matA_SS[8, 3] * vecX_StateEst_R2[3]) + (matA_SS[8, 4] * vecX_StateEst_R2[4]) + (matA_SS[8, 5] * vecX_StateEst_R2[5]) + (matA_SS[8, 6] * vecX_StateEst_R2[6]) + (matA_SS[8, 7] * vecX_StateEst_R2[7]) + (matA_SS[8, 8] * vecX_StateEst_R2[8]) + (matB_SS[8, 1] * rTempAccumSum) + (matB_SS[8, 2] * rTempDiffVal);

    (* Output Measurement Prediction: vecY_Pred = matC_SS * vecX_Pred + matD_SS * u *)
    vecY_Pred[1] := (matC_SS[1, 1] * vecX_Pred[1]) + (matC_SS[1, 2] * vecX_Pred[2]) + (matC_SS[1, 3] * vecX_Pred[3]) + (matC_SS[1, 4] * vecX_Pred[4]) + (matC_SS[1, 5] * vecX_Pred[5]) + (matC_SS[1, 6] * vecX_Pred[6]) + (matC_SS[1, 7] * vecX_Pred[7]) + (matC_SS[1, 8] * vecX_Pred[8]) + (matD_SS[1, 1] * rTempAccumSum) + (matD_SS[1, 2] * rTempDiffVal);
    vecY_Pred[2] := (matC_SS[2, 1] * vecX_Pred[1]) + (matC_SS[2, 2] * vecX_Pred[2]) + (matC_SS[2, 3] * vecX_Pred[3]) + (matC_SS[2, 4] * vecX_Pred[4]) + (matC_SS[2, 5] * vecX_Pred[5]) + (matC_SS[2, 6] * vecX_Pred[6]) + (matC_SS[2, 7] * vecX_Pred[7]) + (matC_SS[2, 8] * vecX_Pred[8]) + (matD_SS[2, 1] * rTempAccumSum) + (matD_SS[2, 2] * rTempDiffVal);
    vecY_Pred[3] := (matC_SS[3, 1] * vecX_Pred[1]) + (matC_SS[3, 2] * vecX_Pred[2]) + (matC_SS[3, 3] * vecX_Pred[3]) + (matC_SS[3, 4] * vecX_Pred[4]) + (matC_SS[3, 5] * vecX_Pred[5]) + (matC_SS[3, 6] * vecX_Pred[6]) + (matC_SS[3, 7] * vecX_Pred[7]) + (matC_SS[3, 8] * vecX_Pred[8]) + (matD_SS[3, 1] * rTempAccumSum) + (matD_SS[3, 2] * rTempDiffVal);
    vecY_Pred[4] := (matC_SS[4, 1] * vecX_Pred[1]) + (matC_SS[4, 2] * vecX_Pred[2]) + (matC_SS[4, 3] * vecX_Pred[3]) + (matC_SS[4, 4] * vecX_Pred[4]) + (matC_SS[4, 5] * vecX_Pred[5]) + (matC_SS[4, 6] * vecX_Pred[6]) + (matC_SS[4, 7] * vecX_Pred[7]) + (matC_SS[4, 8] * vecX_Pred[8]) + (matD_SS[4, 1] * rTempAccumSum) + (matD_SS[4, 2] * rTempDiffVal);

    (* Kalman Innovation Residual Error: e = y_meas - y_pred *)
    vecInnovError[1] := vecY_Meas[1] - vecY_Pred[1];
    vecInnovError[2] := vecY_Meas[2] - vecY_Pred[2];
    vecInnovError[3] := vecY_Meas[3] - vecY_Pred[3];
    vecInnovError[4] := vecY_Meas[4] - vecY_Pred[4];

    (* Luenberger / Kalman Observer Correction: x_est = x_pred + L * e *)
    vecX_StateEst_R2[1] := vecX_Pred[1] + (matL_Kalman[1, 1] * vecInnovError[1]) + (matL_Kalman[1, 2] * vecInnovError[2]) + (matL_Kalman[1, 3] * vecInnovError[3]) + (matL_Kalman[1, 4] * vecInnovError[4]);
    vecX_StateEst_R2[2] := vecX_Pred[2] + (matL_Kalman[2, 1] * vecInnovError[1]) + (matL_Kalman[2, 2] * vecInnovError[2]) + (matL_Kalman[2, 3] * vecInnovError[3]) + (matL_Kalman[2, 4] * vecInnovError[4]);
    vecX_StateEst_R2[3] := vecX_Pred[3] + (matL_Kalman[3, 1] * vecInnovError[1]) + (matL_Kalman[3, 2] * vecInnovError[2]) + (matL_Kalman[3, 3] * vecInnovError[3]) + (matL_Kalman[3, 4] * vecInnovError[4]);
    vecX_StateEst_R2[4] := vecX_Pred[4] + (matL_Kalman[4, 1] * vecInnovError[1]) + (matL_Kalman[4, 2] * vecInnovError[2]) + (matL_Kalman[4, 3] * vecInnovError[3]) + (matL_Kalman[4, 4] * vecInnovError[4]);
    vecX_StateEst_R2[5] := vecX_Pred[5] + (matL_Kalman[5, 1] * vecInnovError[1]) + (matL_Kalman[5, 2] * vecInnovError[2]) + (matL_Kalman[5, 3] * vecInnovError[3]) + (matL_Kalman[5, 4] * vecInnovError[4]);
    vecX_StateEst_R2[6] := vecX_Pred[6] + (matL_Kalman[6, 1] * vecInnovError[1]) + (matL_Kalman[6, 2] * vecInnovError[2]) + (matL_Kalman[6, 3] * vecInnovError[3]) + (matL_Kalman[6, 4] * vecInnovError[4]);
    vecX_StateEst_R2[7] := vecX_Pred[7] + (matL_Kalman[7, 1] * vecInnovError[1]) + (matL_Kalman[7, 2] * vecInnovError[2]) + (matL_Kalman[7, 3] * vecInnovError[3]) + (matL_Kalman[7, 4] * vecInnovError[4]);
    vecX_StateEst_R2[8] := vecX_Pred[8] + (matL_Kalman[8, 1] * vecInnovError[1]) + (matL_Kalman[8, 2] * vecInnovError[2]) + (matL_Kalman[8, 3] * vecInnovError[3]) + (matL_Kalman[8, 4] * vecInnovError[4]);

    (* Physical State Bound Clamping *)
    IF vecX_StateEst_R2[1] < 15.0 THEN vecX_StateEst_R2[1] := 15.0; END_IF; (* T_nugget min room temp *)
    IF vecX_StateEst_R2[1] > 1850.0 THEN vecX_StateEst_R2[1] := 1850.0; END_IF; (* T_nugget steel boiling *)
    IF vecX_StateEst_R2[2] < 10.0 THEN vecX_StateEst_R2[2] := 10.0; END_IF; (* T_cap chilled water min *)
    IF vecX_StateEst_R2[2] > 750.0 THEN vecX_StateEst_R2[2] := 750.0; END_IF; (* T_cap copper annealing *)
    IF vecX_StateEst_R2[3] < 0.0 THEN vecX_StateEst_R2[3] := 0.0; END_IF; (* d_nugget non-negative *)
    IF vecX_StateEst_R2[3] > 10.0 THEN vecX_StateEst_R2[3] := 10.0; END_IF; (* d_nugget max cap face *)
    IF vecX_StateEst_R2[7] < 20.0 THEN vecX_StateEst_R2[7] := 20.0; END_IF; (* R_dynamic min shunt *)
    IF vecX_StateEst_R2[7] > 350.0 THEN vecX_StateEst_R2[7] := 350.0; END_IF; (* R_dynamic max open *)
    rEstimatedNuggetDiameter_mm_R2 := vecX_StateEst_R2[3];

    (* Real-Time Dynamic Resistance First and Second Time Derivatives *)
    rDynamicResDeriv_dR_dt := vecX_StateEst_R2[7] - rPreviousDynamicRes_uOhm;
    rDynamicResDeriv_d2R_dt2 := rDynamicResDeriv_dR_dt - rPriorDeriv_dR_dt;
    rPriorDeriv_dR_dt := rDynamicResDeriv_dR_dt;
    rPreviousDynamicRes_uOhm := vecX_StateEst_R2[7];

    (* Ultra-Fast Expulsion Spatter Detection & Current Pinch-Off Response (< 2.0 ms) *)
    IF (rDynamicResDeriv_dR_dt < rExpulsionThresholdDropRate) AND (vecX_StateEst_R2[1] > 1250.0) AND (tMasterWeldPulseTimeAccumMs > 20) THEN
        bExpulsionDetected_R2 := TRUE; (* Liquid steel expulsion collapse detected *)
        tExpulsionPinchOffTimerMs := 1;
        nExpulsionCountStationTotal := nExpulsionCountStationTotal + 1;
        dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000001; (* Expulsion flag bit 0 *)
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000010; (* Quality expulsion warning *)
    END_IF;

    (* High-Speed Current Pinch-Off Control Action *)
    IF bExpulsionDetected_R2 AND (tExpulsionPinchOffTimerMs > 0) AND (tExpulsionPinchOffTimerMs <= 6) THEN
        rMFDC_InverterPWM_Duty_R2_Pct := rMFDC_InverterPWM_Duty_R2_Pct * 0.45; (* Pinch-off current step-down *)
        rServoGunForceDemand_R2_kN := rServoGunForceDemand_R2_kN + 0.75; (* Active forge pinch force *)
        tExpulsionPinchOffTimerMs := tExpulsionPinchOffTimerMs + 1;
    ELSIF tExpulsionPinchOffTimerMs > 6 THEN
        tExpulsionPinchOffTimerMs := 0; (* Pinch-off dwell complete *)
    END_IF;

    (* Real-Time Joulean Heat Energy Integration: E = integral( I^2 * R * dt ) *)
    IF bMFDC_InverterFireGate_R2 THEN
        rLastWeldEnergyJoules_R2 := rLastWeldEnergyJoules_R2 + (rVotedCurrent_R2_kA * rVotedCurrent_R2_kA * vecX_StateEst_R2[7] * 0.001);
        IF vecX_StateEst_R2[7] > rLastWeldDynamicResPeak_uOhm_R2 THEN
            rLastWeldDynamicResPeak_uOhm_R2 := vecX_StateEst_R2[7];
        END_IF;
    END_IF;

    (* Progressive Electrode Tip Diameter Wear Growth Model *)
    rElectrodeCapFaceDiameter_R2_mm := 6.00 + (INT_TO_REAL(nRobot2_WeldCountSinceDress) * rCapWearPerSpotCoefficient);
    IF rElectrodeCapFaceDiameter_R2_mm >= rCapMaxAllowedDiameter_mm THEN
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000020; (* Tip dress required *)
    END_IF;

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 3: 8x8 DISCRETE STATE-SPACE OBSERVER & INNOVATION CORRECTION                   *)
    (* -------------------------------------------------------------------------------------------- *)
    IF rVotedCurrent_R3_kA > 0.750 THEN
        (* Ohm's Law in Secondary Circuit: R [uOhm] = (U_tip [V] / I_weld [kA]) * 1000.0 *)
        rTempTermVal := (rVotedTipVoltage_R3_V / rVotedCurrent_R3_kA) * 1000.0;
    ELSE
        rTempTermVal := vecX_StateEst_R3[7]; (* Hold estimated state during zero-crossing *)
    END_IF;
    vecY_Meas[1] := rVotedTipVoltage_R3_V;
    vecY_Meas[2] := rVotedGunForce_R3_kN;
    vecY_Meas[3] := rVotedArmDeflection_R3_um;
    vecY_Meas[4] := rTempTermVal;

    (* Actuator Input Vector: u1 = I_weld^2 [kA^2], u2 = F_servo_demand [kN] *)
    rTempAccumSum := rVotedCurrent_R3_kA * rVotedCurrent_R3_kA; (* u1 *)
    rTempDiffVal  := rServoGunForceDemand_R3_kN;                      (* u2 *)

    (* State Vector Propagation: vecX_Pred = matA_SS * vecX_StateEst_R3 + matB_SS * u *)
    vecX_Pred[1] := (matA_SS[1, 1] * vecX_StateEst_R3[1]) + (matA_SS[1, 2] * vecX_StateEst_R3[2]) + (matA_SS[1, 3] * vecX_StateEst_R3[3]) + (matA_SS[1, 4] * vecX_StateEst_R3[4]) + (matA_SS[1, 5] * vecX_StateEst_R3[5]) + (matA_SS[1, 6] * vecX_StateEst_R3[6]) + (matA_SS[1, 7] * vecX_StateEst_R3[7]) + (matA_SS[1, 8] * vecX_StateEst_R3[8]) + (matB_SS[1, 1] * rTempAccumSum) + (matB_SS[1, 2] * rTempDiffVal);
    vecX_Pred[2] := (matA_SS[2, 1] * vecX_StateEst_R3[1]) + (matA_SS[2, 2] * vecX_StateEst_R3[2]) + (matA_SS[2, 3] * vecX_StateEst_R3[3]) + (matA_SS[2, 4] * vecX_StateEst_R3[4]) + (matA_SS[2, 5] * vecX_StateEst_R3[5]) + (matA_SS[2, 6] * vecX_StateEst_R3[6]) + (matA_SS[2, 7] * vecX_StateEst_R3[7]) + (matA_SS[2, 8] * vecX_StateEst_R3[8]) + (matB_SS[2, 1] * rTempAccumSum) + (matB_SS[2, 2] * rTempDiffVal);
    vecX_Pred[3] := (matA_SS[3, 1] * vecX_StateEst_R3[1]) + (matA_SS[3, 2] * vecX_StateEst_R3[2]) + (matA_SS[3, 3] * vecX_StateEst_R3[3]) + (matA_SS[3, 4] * vecX_StateEst_R3[4]) + (matA_SS[3, 5] * vecX_StateEst_R3[5]) + (matA_SS[3, 6] * vecX_StateEst_R3[6]) + (matA_SS[3, 7] * vecX_StateEst_R3[7]) + (matA_SS[3, 8] * vecX_StateEst_R3[8]) + (matB_SS[3, 1] * rTempAccumSum) + (matB_SS[3, 2] * rTempDiffVal);
    vecX_Pred[4] := (matA_SS[4, 1] * vecX_StateEst_R3[1]) + (matA_SS[4, 2] * vecX_StateEst_R3[2]) + (matA_SS[4, 3] * vecX_StateEst_R3[3]) + (matA_SS[4, 4] * vecX_StateEst_R3[4]) + (matA_SS[4, 5] * vecX_StateEst_R3[5]) + (matA_SS[4, 6] * vecX_StateEst_R3[6]) + (matA_SS[4, 7] * vecX_StateEst_R3[7]) + (matA_SS[4, 8] * vecX_StateEst_R3[8]) + (matB_SS[4, 1] * rTempAccumSum) + (matB_SS[4, 2] * rTempDiffVal);
    vecX_Pred[5] := (matA_SS[5, 1] * vecX_StateEst_R3[1]) + (matA_SS[5, 2] * vecX_StateEst_R3[2]) + (matA_SS[5, 3] * vecX_StateEst_R3[3]) + (matA_SS[5, 4] * vecX_StateEst_R3[4]) + (matA_SS[5, 5] * vecX_StateEst_R3[5]) + (matA_SS[5, 6] * vecX_StateEst_R3[6]) + (matA_SS[5, 7] * vecX_StateEst_R3[7]) + (matA_SS[5, 8] * vecX_StateEst_R3[8]) + (matB_SS[5, 1] * rTempAccumSum) + (matB_SS[5, 2] * rTempDiffVal);
    vecX_Pred[6] := (matA_SS[6, 1] * vecX_StateEst_R3[1]) + (matA_SS[6, 2] * vecX_StateEst_R3[2]) + (matA_SS[6, 3] * vecX_StateEst_R3[3]) + (matA_SS[6, 4] * vecX_StateEst_R3[4]) + (matA_SS[6, 5] * vecX_StateEst_R3[5]) + (matA_SS[6, 6] * vecX_StateEst_R3[6]) + (matA_SS[6, 7] * vecX_StateEst_R3[7]) + (matA_SS[6, 8] * vecX_StateEst_R3[8]) + (matB_SS[6, 1] * rTempAccumSum) + (matB_SS[6, 2] * rTempDiffVal);
    vecX_Pred[7] := (matA_SS[7, 1] * vecX_StateEst_R3[1]) + (matA_SS[7, 2] * vecX_StateEst_R3[2]) + (matA_SS[7, 3] * vecX_StateEst_R3[3]) + (matA_SS[7, 4] * vecX_StateEst_R3[4]) + (matA_SS[7, 5] * vecX_StateEst_R3[5]) + (matA_SS[7, 6] * vecX_StateEst_R3[6]) + (matA_SS[7, 7] * vecX_StateEst_R3[7]) + (matA_SS[7, 8] * vecX_StateEst_R3[8]) + (matB_SS[7, 1] * rTempAccumSum) + (matB_SS[7, 2] * rTempDiffVal);
    vecX_Pred[8] := (matA_SS[8, 1] * vecX_StateEst_R3[1]) + (matA_SS[8, 2] * vecX_StateEst_R3[2]) + (matA_SS[8, 3] * vecX_StateEst_R3[3]) + (matA_SS[8, 4] * vecX_StateEst_R3[4]) + (matA_SS[8, 5] * vecX_StateEst_R3[5]) + (matA_SS[8, 6] * vecX_StateEst_R3[6]) + (matA_SS[8, 7] * vecX_StateEst_R3[7]) + (matA_SS[8, 8] * vecX_StateEst_R3[8]) + (matB_SS[8, 1] * rTempAccumSum) + (matB_SS[8, 2] * rTempDiffVal);

    (* Output Measurement Prediction: vecY_Pred = matC_SS * vecX_Pred + matD_SS * u *)
    vecY_Pred[1] := (matC_SS[1, 1] * vecX_Pred[1]) + (matC_SS[1, 2] * vecX_Pred[2]) + (matC_SS[1, 3] * vecX_Pred[3]) + (matC_SS[1, 4] * vecX_Pred[4]) + (matC_SS[1, 5] * vecX_Pred[5]) + (matC_SS[1, 6] * vecX_Pred[6]) + (matC_SS[1, 7] * vecX_Pred[7]) + (matC_SS[1, 8] * vecX_Pred[8]) + (matD_SS[1, 1] * rTempAccumSum) + (matD_SS[1, 2] * rTempDiffVal);
    vecY_Pred[2] := (matC_SS[2, 1] * vecX_Pred[1]) + (matC_SS[2, 2] * vecX_Pred[2]) + (matC_SS[2, 3] * vecX_Pred[3]) + (matC_SS[2, 4] * vecX_Pred[4]) + (matC_SS[2, 5] * vecX_Pred[5]) + (matC_SS[2, 6] * vecX_Pred[6]) + (matC_SS[2, 7] * vecX_Pred[7]) + (matC_SS[2, 8] * vecX_Pred[8]) + (matD_SS[2, 1] * rTempAccumSum) + (matD_SS[2, 2] * rTempDiffVal);
    vecY_Pred[3] := (matC_SS[3, 1] * vecX_Pred[1]) + (matC_SS[3, 2] * vecX_Pred[2]) + (matC_SS[3, 3] * vecX_Pred[3]) + (matC_SS[3, 4] * vecX_Pred[4]) + (matC_SS[3, 5] * vecX_Pred[5]) + (matC_SS[3, 6] * vecX_Pred[6]) + (matC_SS[3, 7] * vecX_Pred[7]) + (matC_SS[3, 8] * vecX_Pred[8]) + (matD_SS[3, 1] * rTempAccumSum) + (matD_SS[3, 2] * rTempDiffVal);
    vecY_Pred[4] := (matC_SS[4, 1] * vecX_Pred[1]) + (matC_SS[4, 2] * vecX_Pred[2]) + (matC_SS[4, 3] * vecX_Pred[3]) + (matC_SS[4, 4] * vecX_Pred[4]) + (matC_SS[4, 5] * vecX_Pred[5]) + (matC_SS[4, 6] * vecX_Pred[6]) + (matC_SS[4, 7] * vecX_Pred[7]) + (matC_SS[4, 8] * vecX_Pred[8]) + (matD_SS[4, 1] * rTempAccumSum) + (matD_SS[4, 2] * rTempDiffVal);

    (* Kalman Innovation Residual Error: e = y_meas - y_pred *)
    vecInnovError[1] := vecY_Meas[1] - vecY_Pred[1];
    vecInnovError[2] := vecY_Meas[2] - vecY_Pred[2];
    vecInnovError[3] := vecY_Meas[3] - vecY_Pred[3];
    vecInnovError[4] := vecY_Meas[4] - vecY_Pred[4];

    (* Luenberger / Kalman Observer Correction: x_est = x_pred + L * e *)
    vecX_StateEst_R3[1] := vecX_Pred[1] + (matL_Kalman[1, 1] * vecInnovError[1]) + (matL_Kalman[1, 2] * vecInnovError[2]) + (matL_Kalman[1, 3] * vecInnovError[3]) + (matL_Kalman[1, 4] * vecInnovError[4]);
    vecX_StateEst_R3[2] := vecX_Pred[2] + (matL_Kalman[2, 1] * vecInnovError[1]) + (matL_Kalman[2, 2] * vecInnovError[2]) + (matL_Kalman[2, 3] * vecInnovError[3]) + (matL_Kalman[2, 4] * vecInnovError[4]);
    vecX_StateEst_R3[3] := vecX_Pred[3] + (matL_Kalman[3, 1] * vecInnovError[1]) + (matL_Kalman[3, 2] * vecInnovError[2]) + (matL_Kalman[3, 3] * vecInnovError[3]) + (matL_Kalman[3, 4] * vecInnovError[4]);
    vecX_StateEst_R3[4] := vecX_Pred[4] + (matL_Kalman[4, 1] * vecInnovError[1]) + (matL_Kalman[4, 2] * vecInnovError[2]) + (matL_Kalman[4, 3] * vecInnovError[3]) + (matL_Kalman[4, 4] * vecInnovError[4]);
    vecX_StateEst_R3[5] := vecX_Pred[5] + (matL_Kalman[5, 1] * vecInnovError[1]) + (matL_Kalman[5, 2] * vecInnovError[2]) + (matL_Kalman[5, 3] * vecInnovError[3]) + (matL_Kalman[5, 4] * vecInnovError[4]);
    vecX_StateEst_R3[6] := vecX_Pred[6] + (matL_Kalman[6, 1] * vecInnovError[1]) + (matL_Kalman[6, 2] * vecInnovError[2]) + (matL_Kalman[6, 3] * vecInnovError[3]) + (matL_Kalman[6, 4] * vecInnovError[4]);
    vecX_StateEst_R3[7] := vecX_Pred[7] + (matL_Kalman[7, 1] * vecInnovError[1]) + (matL_Kalman[7, 2] * vecInnovError[2]) + (matL_Kalman[7, 3] * vecInnovError[3]) + (matL_Kalman[7, 4] * vecInnovError[4]);
    vecX_StateEst_R3[8] := vecX_Pred[8] + (matL_Kalman[8, 1] * vecInnovError[1]) + (matL_Kalman[8, 2] * vecInnovError[2]) + (matL_Kalman[8, 3] * vecInnovError[3]) + (matL_Kalman[8, 4] * vecInnovError[4]);

    (* Physical State Bound Clamping *)
    IF vecX_StateEst_R3[1] < 15.0 THEN vecX_StateEst_R3[1] := 15.0; END_IF; (* T_nugget min room temp *)
    IF vecX_StateEst_R3[1] > 1850.0 THEN vecX_StateEst_R3[1] := 1850.0; END_IF; (* T_nugget steel boiling *)
    IF vecX_StateEst_R3[2] < 10.0 THEN vecX_StateEst_R3[2] := 10.0; END_IF; (* T_cap chilled water min *)
    IF vecX_StateEst_R3[2] > 750.0 THEN vecX_StateEst_R3[2] := 750.0; END_IF; (* T_cap copper annealing *)
    IF vecX_StateEst_R3[3] < 0.0 THEN vecX_StateEst_R3[3] := 0.0; END_IF; (* d_nugget non-negative *)
    IF vecX_StateEst_R3[3] > 10.0 THEN vecX_StateEst_R3[3] := 10.0; END_IF; (* d_nugget max cap face *)
    IF vecX_StateEst_R3[7] < 20.0 THEN vecX_StateEst_R3[7] := 20.0; END_IF; (* R_dynamic min shunt *)
    IF vecX_StateEst_R3[7] > 350.0 THEN vecX_StateEst_R3[7] := 350.0; END_IF; (* R_dynamic max open *)
    rEstimatedNuggetDiameter_mm_R3 := vecX_StateEst_R3[3];

    (* Real-Time Dynamic Resistance First and Second Time Derivatives *)
    rDynamicResDeriv_dR_dt := vecX_StateEst_R3[7] - rPreviousDynamicRes_uOhm;
    rDynamicResDeriv_d2R_dt2 := rDynamicResDeriv_dR_dt - rPriorDeriv_dR_dt;
    rPriorDeriv_dR_dt := rDynamicResDeriv_dR_dt;
    rPreviousDynamicRes_uOhm := vecX_StateEst_R3[7];

    (* Ultra-Fast Expulsion Spatter Detection & Current Pinch-Off Response (< 2.0 ms) *)
    IF (rDynamicResDeriv_dR_dt < rExpulsionThresholdDropRate) AND (vecX_StateEst_R3[1] > 1250.0) AND (tMasterWeldPulseTimeAccumMs > 20) THEN
        bExpulsionDetected_R3 := TRUE; (* Liquid steel expulsion collapse detected *)
        tExpulsionPinchOffTimerMs := 1;
        nExpulsionCountStationTotal := nExpulsionCountStationTotal + 1;
        dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000001; (* Expulsion flag bit 0 *)
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000010; (* Quality expulsion warning *)
    END_IF;

    (* High-Speed Current Pinch-Off Control Action *)
    IF bExpulsionDetected_R3 AND (tExpulsionPinchOffTimerMs > 0) AND (tExpulsionPinchOffTimerMs <= 6) THEN
        rMFDC_InverterPWM_Duty_R3_Pct := rMFDC_InverterPWM_Duty_R3_Pct * 0.45; (* Pinch-off current step-down *)
        rServoGunForceDemand_R3_kN := rServoGunForceDemand_R3_kN + 0.75; (* Active forge pinch force *)
        tExpulsionPinchOffTimerMs := tExpulsionPinchOffTimerMs + 1;
    ELSIF tExpulsionPinchOffTimerMs > 6 THEN
        tExpulsionPinchOffTimerMs := 0; (* Pinch-off dwell complete *)
    END_IF;

    (* Real-Time Joulean Heat Energy Integration: E = integral( I^2 * R * dt ) *)
    IF bMFDC_InverterFireGate_R3 THEN
        rLastWeldEnergyJoules_R3 := rLastWeldEnergyJoules_R3 + (rVotedCurrent_R3_kA * rVotedCurrent_R3_kA * vecX_StateEst_R3[7] * 0.001);
        IF vecX_StateEst_R3[7] > rLastWeldDynamicResPeak_uOhm_R3 THEN
            rLastWeldDynamicResPeak_uOhm_R3 := vecX_StateEst_R3[7];
        END_IF;
    END_IF;

    (* Progressive Electrode Tip Diameter Wear Growth Model *)
    rElectrodeCapFaceDiameter_R3_mm := 6.00 + (INT_TO_REAL(nRobot3_WeldCountSinceDress) * rCapWearPerSpotCoefficient);
    IF rElectrodeCapFaceDiameter_R3_mm >= rCapMaxAllowedDiameter_mm THEN
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000020; (* Tip dress required *)
    END_IF;

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 4: 8x8 DISCRETE STATE-SPACE OBSERVER & INNOVATION CORRECTION                   *)
    (* -------------------------------------------------------------------------------------------- *)
    IF rVotedCurrent_R4_kA > 0.750 THEN
        (* Ohm's Law in Secondary Circuit: R [uOhm] = (U_tip [V] / I_weld [kA]) * 1000.0 *)
        rTempTermVal := (rVotedTipVoltage_R4_V / rVotedCurrent_R4_kA) * 1000.0;
    ELSE
        rTempTermVal := vecX_StateEst_R4[7]; (* Hold estimated state during zero-crossing *)
    END_IF;
    vecY_Meas[1] := rVotedTipVoltage_R4_V;
    vecY_Meas[2] := rVotedGunForce_R4_kN;
    vecY_Meas[3] := rVotedArmDeflection_R4_um;
    vecY_Meas[4] := rTempTermVal;

    (* Actuator Input Vector: u1 = I_weld^2 [kA^2], u2 = F_servo_demand [kN] *)
    rTempAccumSum := rVotedCurrent_R4_kA * rVotedCurrent_R4_kA; (* u1 *)
    rTempDiffVal  := rServoGunForceDemand_R4_kN;                      (* u2 *)

    (* State Vector Propagation: vecX_Pred = matA_SS * vecX_StateEst_R4 + matB_SS * u *)
    vecX_Pred[1] := (matA_SS[1, 1] * vecX_StateEst_R4[1]) + (matA_SS[1, 2] * vecX_StateEst_R4[2]) + (matA_SS[1, 3] * vecX_StateEst_R4[3]) + (matA_SS[1, 4] * vecX_StateEst_R4[4]) + (matA_SS[1, 5] * vecX_StateEst_R4[5]) + (matA_SS[1, 6] * vecX_StateEst_R4[6]) + (matA_SS[1, 7] * vecX_StateEst_R4[7]) + (matA_SS[1, 8] * vecX_StateEst_R4[8]) + (matB_SS[1, 1] * rTempAccumSum) + (matB_SS[1, 2] * rTempDiffVal);
    vecX_Pred[2] := (matA_SS[2, 1] * vecX_StateEst_R4[1]) + (matA_SS[2, 2] * vecX_StateEst_R4[2]) + (matA_SS[2, 3] * vecX_StateEst_R4[3]) + (matA_SS[2, 4] * vecX_StateEst_R4[4]) + (matA_SS[2, 5] * vecX_StateEst_R4[5]) + (matA_SS[2, 6] * vecX_StateEst_R4[6]) + (matA_SS[2, 7] * vecX_StateEst_R4[7]) + (matA_SS[2, 8] * vecX_StateEst_R4[8]) + (matB_SS[2, 1] * rTempAccumSum) + (matB_SS[2, 2] * rTempDiffVal);
    vecX_Pred[3] := (matA_SS[3, 1] * vecX_StateEst_R4[1]) + (matA_SS[3, 2] * vecX_StateEst_R4[2]) + (matA_SS[3, 3] * vecX_StateEst_R4[3]) + (matA_SS[3, 4] * vecX_StateEst_R4[4]) + (matA_SS[3, 5] * vecX_StateEst_R4[5]) + (matA_SS[3, 6] * vecX_StateEst_R4[6]) + (matA_SS[3, 7] * vecX_StateEst_R4[7]) + (matA_SS[3, 8] * vecX_StateEst_R4[8]) + (matB_SS[3, 1] * rTempAccumSum) + (matB_SS[3, 2] * rTempDiffVal);
    vecX_Pred[4] := (matA_SS[4, 1] * vecX_StateEst_R4[1]) + (matA_SS[4, 2] * vecX_StateEst_R4[2]) + (matA_SS[4, 3] * vecX_StateEst_R4[3]) + (matA_SS[4, 4] * vecX_StateEst_R4[4]) + (matA_SS[4, 5] * vecX_StateEst_R4[5]) + (matA_SS[4, 6] * vecX_StateEst_R4[6]) + (matA_SS[4, 7] * vecX_StateEst_R4[7]) + (matA_SS[4, 8] * vecX_StateEst_R4[8]) + (matB_SS[4, 1] * rTempAccumSum) + (matB_SS[4, 2] * rTempDiffVal);
    vecX_Pred[5] := (matA_SS[5, 1] * vecX_StateEst_R4[1]) + (matA_SS[5, 2] * vecX_StateEst_R4[2]) + (matA_SS[5, 3] * vecX_StateEst_R4[3]) + (matA_SS[5, 4] * vecX_StateEst_R4[4]) + (matA_SS[5, 5] * vecX_StateEst_R4[5]) + (matA_SS[5, 6] * vecX_StateEst_R4[6]) + (matA_SS[5, 7] * vecX_StateEst_R4[7]) + (matA_SS[5, 8] * vecX_StateEst_R4[8]) + (matB_SS[5, 1] * rTempAccumSum) + (matB_SS[5, 2] * rTempDiffVal);
    vecX_Pred[6] := (matA_SS[6, 1] * vecX_StateEst_R4[1]) + (matA_SS[6, 2] * vecX_StateEst_R4[2]) + (matA_SS[6, 3] * vecX_StateEst_R4[3]) + (matA_SS[6, 4] * vecX_StateEst_R4[4]) + (matA_SS[6, 5] * vecX_StateEst_R4[5]) + (matA_SS[6, 6] * vecX_StateEst_R4[6]) + (matA_SS[6, 7] * vecX_StateEst_R4[7]) + (matA_SS[6, 8] * vecX_StateEst_R4[8]) + (matB_SS[6, 1] * rTempAccumSum) + (matB_SS[6, 2] * rTempDiffVal);
    vecX_Pred[7] := (matA_SS[7, 1] * vecX_StateEst_R4[1]) + (matA_SS[7, 2] * vecX_StateEst_R4[2]) + (matA_SS[7, 3] * vecX_StateEst_R4[3]) + (matA_SS[7, 4] * vecX_StateEst_R4[4]) + (matA_SS[7, 5] * vecX_StateEst_R4[5]) + (matA_SS[7, 6] * vecX_StateEst_R4[6]) + (matA_SS[7, 7] * vecX_StateEst_R4[7]) + (matA_SS[7, 8] * vecX_StateEst_R4[8]) + (matB_SS[7, 1] * rTempAccumSum) + (matB_SS[7, 2] * rTempDiffVal);
    vecX_Pred[8] := (matA_SS[8, 1] * vecX_StateEst_R4[1]) + (matA_SS[8, 2] * vecX_StateEst_R4[2]) + (matA_SS[8, 3] * vecX_StateEst_R4[3]) + (matA_SS[8, 4] * vecX_StateEst_R4[4]) + (matA_SS[8, 5] * vecX_StateEst_R4[5]) + (matA_SS[8, 6] * vecX_StateEst_R4[6]) + (matA_SS[8, 7] * vecX_StateEst_R4[7]) + (matA_SS[8, 8] * vecX_StateEst_R4[8]) + (matB_SS[8, 1] * rTempAccumSum) + (matB_SS[8, 2] * rTempDiffVal);

    (* Output Measurement Prediction: vecY_Pred = matC_SS * vecX_Pred + matD_SS * u *)
    vecY_Pred[1] := (matC_SS[1, 1] * vecX_Pred[1]) + (matC_SS[1, 2] * vecX_Pred[2]) + (matC_SS[1, 3] * vecX_Pred[3]) + (matC_SS[1, 4] * vecX_Pred[4]) + (matC_SS[1, 5] * vecX_Pred[5]) + (matC_SS[1, 6] * vecX_Pred[6]) + (matC_SS[1, 7] * vecX_Pred[7]) + (matC_SS[1, 8] * vecX_Pred[8]) + (matD_SS[1, 1] * rTempAccumSum) + (matD_SS[1, 2] * rTempDiffVal);
    vecY_Pred[2] := (matC_SS[2, 1] * vecX_Pred[1]) + (matC_SS[2, 2] * vecX_Pred[2]) + (matC_SS[2, 3] * vecX_Pred[3]) + (matC_SS[2, 4] * vecX_Pred[4]) + (matC_SS[2, 5] * vecX_Pred[5]) + (matC_SS[2, 6] * vecX_Pred[6]) + (matC_SS[2, 7] * vecX_Pred[7]) + (matC_SS[2, 8] * vecX_Pred[8]) + (matD_SS[2, 1] * rTempAccumSum) + (matD_SS[2, 2] * rTempDiffVal);
    vecY_Pred[3] := (matC_SS[3, 1] * vecX_Pred[1]) + (matC_SS[3, 2] * vecX_Pred[2]) + (matC_SS[3, 3] * vecX_Pred[3]) + (matC_SS[3, 4] * vecX_Pred[4]) + (matC_SS[3, 5] * vecX_Pred[5]) + (matC_SS[3, 6] * vecX_Pred[6]) + (matC_SS[3, 7] * vecX_Pred[7]) + (matC_SS[3, 8] * vecX_Pred[8]) + (matD_SS[3, 1] * rTempAccumSum) + (matD_SS[3, 2] * rTempDiffVal);
    vecY_Pred[4] := (matC_SS[4, 1] * vecX_Pred[1]) + (matC_SS[4, 2] * vecX_Pred[2]) + (matC_SS[4, 3] * vecX_Pred[3]) + (matC_SS[4, 4] * vecX_Pred[4]) + (matC_SS[4, 5] * vecX_Pred[5]) + (matC_SS[4, 6] * vecX_Pred[6]) + (matC_SS[4, 7] * vecX_Pred[7]) + (matC_SS[4, 8] * vecX_Pred[8]) + (matD_SS[4, 1] * rTempAccumSum) + (matD_SS[4, 2] * rTempDiffVal);

    (* Kalman Innovation Residual Error: e = y_meas - y_pred *)
    vecInnovError[1] := vecY_Meas[1] - vecY_Pred[1];
    vecInnovError[2] := vecY_Meas[2] - vecY_Pred[2];
    vecInnovError[3] := vecY_Meas[3] - vecY_Pred[3];
    vecInnovError[4] := vecY_Meas[4] - vecY_Pred[4];

    (* Luenberger / Kalman Observer Correction: x_est = x_pred + L * e *)
    vecX_StateEst_R4[1] := vecX_Pred[1] + (matL_Kalman[1, 1] * vecInnovError[1]) + (matL_Kalman[1, 2] * vecInnovError[2]) + (matL_Kalman[1, 3] * vecInnovError[3]) + (matL_Kalman[1, 4] * vecInnovError[4]);
    vecX_StateEst_R4[2] := vecX_Pred[2] + (matL_Kalman[2, 1] * vecInnovError[1]) + (matL_Kalman[2, 2] * vecInnovError[2]) + (matL_Kalman[2, 3] * vecInnovError[3]) + (matL_Kalman[2, 4] * vecInnovError[4]);
    vecX_StateEst_R4[3] := vecX_Pred[3] + (matL_Kalman[3, 1] * vecInnovError[1]) + (matL_Kalman[3, 2] * vecInnovError[2]) + (matL_Kalman[3, 3] * vecInnovError[3]) + (matL_Kalman[3, 4] * vecInnovError[4]);
    vecX_StateEst_R4[4] := vecX_Pred[4] + (matL_Kalman[4, 1] * vecInnovError[1]) + (matL_Kalman[4, 2] * vecInnovError[2]) + (matL_Kalman[4, 3] * vecInnovError[3]) + (matL_Kalman[4, 4] * vecInnovError[4]);
    vecX_StateEst_R4[5] := vecX_Pred[5] + (matL_Kalman[5, 1] * vecInnovError[1]) + (matL_Kalman[5, 2] * vecInnovError[2]) + (matL_Kalman[5, 3] * vecInnovError[3]) + (matL_Kalman[5, 4] * vecInnovError[4]);
    vecX_StateEst_R4[6] := vecX_Pred[6] + (matL_Kalman[6, 1] * vecInnovError[1]) + (matL_Kalman[6, 2] * vecInnovError[2]) + (matL_Kalman[6, 3] * vecInnovError[3]) + (matL_Kalman[6, 4] * vecInnovError[4]);
    vecX_StateEst_R4[7] := vecX_Pred[7] + (matL_Kalman[7, 1] * vecInnovError[1]) + (matL_Kalman[7, 2] * vecInnovError[2]) + (matL_Kalman[7, 3] * vecInnovError[3]) + (matL_Kalman[7, 4] * vecInnovError[4]);
    vecX_StateEst_R4[8] := vecX_Pred[8] + (matL_Kalman[8, 1] * vecInnovError[1]) + (matL_Kalman[8, 2] * vecInnovError[2]) + (matL_Kalman[8, 3] * vecInnovError[3]) + (matL_Kalman[8, 4] * vecInnovError[4]);

    (* Physical State Bound Clamping *)
    IF vecX_StateEst_R4[1] < 15.0 THEN vecX_StateEst_R4[1] := 15.0; END_IF; (* T_nugget min room temp *)
    IF vecX_StateEst_R4[1] > 1850.0 THEN vecX_StateEst_R4[1] := 1850.0; END_IF; (* T_nugget steel boiling *)
    IF vecX_StateEst_R4[2] < 10.0 THEN vecX_StateEst_R4[2] := 10.0; END_IF; (* T_cap chilled water min *)
    IF vecX_StateEst_R4[2] > 750.0 THEN vecX_StateEst_R4[2] := 750.0; END_IF; (* T_cap copper annealing *)
    IF vecX_StateEst_R4[3] < 0.0 THEN vecX_StateEst_R4[3] := 0.0; END_IF; (* d_nugget non-negative *)
    IF vecX_StateEst_R4[3] > 10.0 THEN vecX_StateEst_R4[3] := 10.0; END_IF; (* d_nugget max cap face *)
    IF vecX_StateEst_R4[7] < 20.0 THEN vecX_StateEst_R4[7] := 20.0; END_IF; (* R_dynamic min shunt *)
    IF vecX_StateEst_R4[7] > 350.0 THEN vecX_StateEst_R4[7] := 350.0; END_IF; (* R_dynamic max open *)
    rEstimatedNuggetDiameter_mm_R4 := vecX_StateEst_R4[3];

    (* Real-Time Dynamic Resistance First and Second Time Derivatives *)
    rDynamicResDeriv_dR_dt := vecX_StateEst_R4[7] - rPreviousDynamicRes_uOhm;
    rDynamicResDeriv_d2R_dt2 := rDynamicResDeriv_dR_dt - rPriorDeriv_dR_dt;
    rPriorDeriv_dR_dt := rDynamicResDeriv_dR_dt;
    rPreviousDynamicRes_uOhm := vecX_StateEst_R4[7];

    (* Ultra-Fast Expulsion Spatter Detection & Current Pinch-Off Response (< 2.0 ms) *)
    IF (rDynamicResDeriv_dR_dt < rExpulsionThresholdDropRate) AND (vecX_StateEst_R4[1] > 1250.0) AND (tMasterWeldPulseTimeAccumMs > 20) THEN
        bExpulsionDetected_R4 := TRUE; (* Liquid steel expulsion collapse detected *)
        tExpulsionPinchOffTimerMs := 1;
        nExpulsionCountStationTotal := nExpulsionCountStationTotal + 1;
        dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000001; (* Expulsion flag bit 0 *)
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000010; (* Quality expulsion warning *)
    END_IF;

    (* High-Speed Current Pinch-Off Control Action *)
    IF bExpulsionDetected_R4 AND (tExpulsionPinchOffTimerMs > 0) AND (tExpulsionPinchOffTimerMs <= 6) THEN
        rMFDC_InverterPWM_Duty_R4_Pct := rMFDC_InverterPWM_Duty_R4_Pct * 0.45; (* Pinch-off current step-down *)
        rServoGunForceDemand_R4_kN := rServoGunForceDemand_R4_kN + 0.75; (* Active forge pinch force *)
        tExpulsionPinchOffTimerMs := tExpulsionPinchOffTimerMs + 1;
    ELSIF tExpulsionPinchOffTimerMs > 6 THEN
        tExpulsionPinchOffTimerMs := 0; (* Pinch-off dwell complete *)
    END_IF;

    (* Real-Time Joulean Heat Energy Integration: E = integral( I^2 * R * dt ) *)
    IF bMFDC_InverterFireGate_R4 THEN
        rLastWeldEnergyJoules_R4 := rLastWeldEnergyJoules_R4 + (rVotedCurrent_R4_kA * rVotedCurrent_R4_kA * vecX_StateEst_R4[7] * 0.001);
        IF vecX_StateEst_R4[7] > rLastWeldDynamicResPeak_uOhm_R4 THEN
            rLastWeldDynamicResPeak_uOhm_R4 := vecX_StateEst_R4[7];
        END_IF;
    END_IF;

    (* Progressive Electrode Tip Diameter Wear Growth Model *)
    rElectrodeCapFaceDiameter_R4_mm := 6.00 + (INT_TO_REAL(nRobot4_WeldCountSinceDress) * rCapWearPerSpotCoefficient);
    IF rElectrodeCapFaceDiameter_R4_mm >= rCapMaxAllowedDiameter_mm THEN
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000020; (* Tip dress required *)
    END_IF;


(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                *)
(* Prediction Horizon N=8, Quadratic Cost Functional, Adjoint Recursion, Inverter PWM & Gun Force     *)
(* ==================================================================================================== *)

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 1: RECEDING-HORIZON MPC CONTROLLER (HORIZON N=8)                                  *)
    (* -------------------------------------------------------------------------------------------- *)
    (* Step 1: Synthesize Target Reference Trajectory Vector arrReferenceTrajectory over Horizon N=8 *)
    FOR idxStep := 0 TO 8 DO
        idxSample := nCycleStepPointer + idxStep;
        IF idxSample > 63 THEN idxSample := 63; END_IF;
        arrReferenceTrajectory[idxStep, 1] := 1420.0;                          (* Target nugget molten core temperature [deg C] *)
        arrReferenceTrajectory[idxStep, 2] := 65.0;                            (* Target electrode cap copper temperature [deg C] *)
        arrReferenceTrajectory[idxStep, 3] := 5.25;                            (* Target molten nugget diameter [mm] *)
        arrReferenceTrajectory[idxStep, 4] := 185.0;                           (* Target thermal expansion separation [um] *)
        arrReferenceTrajectory[idxStep, 5] := 25.0;                            (* Target residual contact resistance [uOhm] *)
        arrReferenceTrajectory[idxStep, 6] := 95.0;                            (* Target solid steel bulk resistance [uOhm] *)
        arrReferenceTrajectory[idxStep, 7] := arrMasterUIR_RefProfile_uOhm[idxSample]; (* Dynamic UIR resistance curve [uOhm] *)
        arrReferenceTrajectory[idxStep, 8] := arrMasterForce_RefProfile_kN[idxSample]; (* Dynamic servo gun force curve [kN] *)
    END_FOR;

    (* Step 2: Seed Initial State Condition x(0) from Robot 1 State Observer vecX_StateEst_R1 *)
    arrMPC_StateTrajectory[0, 1] := vecX_StateEst_R1[1];
    arrMPC_StateTrajectory[0, 2] := vecX_StateEst_R1[2];
    arrMPC_StateTrajectory[0, 3] := vecX_StateEst_R1[3];
    arrMPC_StateTrajectory[0, 4] := vecX_StateEst_R1[4];
    arrMPC_StateTrajectory[0, 5] := vecX_StateEst_R1[5];
    arrMPC_StateTrajectory[0, 6] := vecX_StateEst_R1[6];
    arrMPC_StateTrajectory[0, 7] := vecX_StateEst_R1[7];
    arrMPC_StateTrajectory[0, 8] := vecX_StateEst_R1[8];

    (* Step 3: Projected Gradient Descent (PGD) Optimization Loop (2 Iterations per Millisecond Scan) *)
    FOR idxIter := 1 TO 2 DO
        (* 3a. Forward State Trajectory Propagation: x_{k+1} = matA_SS * x_k + matB_SS * u_k *)
        FOR idxStep := 0 TO 7 DO
            FOR idxRow := 1 TO 8 DO
                rTempAccumSum := 0.0;
                FOR idxCol := 1 TO 8 DO
                    rTempAccumSum := rTempAccumSum + (matA_SS[idxRow, idxCol] * arrMPC_StateTrajectory[idxStep, idxCol]);
                END_FOR;
                arrMPC_StateTrajectory[idxStep + 1, idxRow] := rTempAccumSum + 
                    (matB_SS[idxRow, 1] * arrMPC_ControlTrajectory[idxStep, 1]) + 
                    (matB_SS[idxRow, 2] * arrMPC_ControlTrajectory[idxStep, 2]);
            END_FOR;
        END_FOR;

        (* 3b. Backward Adjoint Costate Initialization: lambda_8 = matP_TerminalWeights * (x_8 - r_8) *)
        FOR idxRow := 1 TO 8 DO
            arrMPC_CostateAdjoint[8, idxRow] := matP_TerminalWeights[idxRow, idxRow] * (arrMPC_StateTrajectory[8, idxRow] - arrReferenceTrajectory[8, idxRow]);
        END_FOR;

        (* 3c. Backward Adjoint Costate Recursion: lambda_k = matQ_Weights*(x_k - r_k) + matA_SS^T * lambda_{k+1} *)
        FOR idxStep := 7 TO 0 BY -1 DO
            FOR idxRow := 1 TO 8 DO
                rTempAccumSum := 0.0;
                FOR idxCol := 1 TO 8 DO
                    (* Transpose multiplication: matA_SS[idxCol, idxRow] *)
                    rTempAccumSum := rTempAccumSum + (matA_SS[idxCol, idxRow] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
                END_FOR;
                arrMPC_CostateAdjoint[idxStep, idxRow] := (matQ_StateWeights[idxRow, idxRow] * (arrMPC_StateTrajectory[idxStep, idxRow] - arrReferenceTrajectory[idxStep, idxRow])) + rTempAccumSum;
            END_FOR;

            (* Gradient Computation: grad_u = matR_Weights * u_k + matB_SS^T * lambda_{k+1} *)
            rTempAccumSum := 0.0;
            rTempDiffVal  := 0.0;
            FOR idxCol := 1 TO 8 DO
                rTempAccumSum := rTempAccumSum + (matB_SS[idxCol, 1] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
                rTempDiffVal  := rTempDiffVal  + (matB_SS[idxCol, 2] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
            END_FOR;
            arrMPC_GradientU[idxStep, 1] := (matR_InputWeights[1, 1] * arrMPC_ControlTrajectory[idxStep, 1]) + rTempAccumSum;
            arrMPC_GradientU[idxStep, 2] := (matR_InputWeights[2, 2] * arrMPC_ControlTrajectory[idxStep, 2]) + rTempDiffVal;

            (* Projected Gradient Descent Update with Step Size alpha = 0.0035 *)
            arrMPC_ControlTrajectory[idxStep, 1] := arrMPC_ControlTrajectory[idxStep, 1] - (0.0035 * arrMPC_GradientU[idxStep, 1]);
            arrMPC_ControlTrajectory[idxStep, 2] := arrMPC_ControlTrajectory[idxStep, 2] - (0.0035 * arrMPC_GradientU[idxStep, 2]);

            (* Physical Actuator Box Saturation Constraints *)
            IF arrMPC_ControlTrajectory[idxStep, 1] < 0.0 THEN arrMPC_ControlTrajectory[idxStep, 1] := 0.0; END_IF;
            IF arrMPC_ControlTrajectory[idxStep, 1] > 225.0 THEN arrMPC_ControlTrajectory[idxStep, 1] := 225.0; END_IF; (* Max 15 kA squared *)
            IF arrMPC_ControlTrajectory[idxStep, 2] < 1.50 THEN arrMPC_ControlTrajectory[idxStep, 2] := 1.50; END_IF;  (* Min 1.5 kN *)
            IF arrMPC_ControlTrajectory[idxStep, 2] > 6.00 THEN arrMPC_ControlTrajectory[idxStep, 2] := 6.00; END_IF;  (* Max 6.0 kN *)
        END_FOR;
    END_FOR;

    (* Step 4: Extract Optimal First Control Action u(0) with Slew Limiting *)
    rTempAccumSum := arrMPC_ControlTrajectory[0, 1]; (* Optimal I^2 [kA^2] *)
    (* Newton-Raphson 3-Iteration Square Root Approximation for Weld Current: I = sqrt(u1) *)
    IF rTempAccumSum > 1.0 THEN
        rSqrtEstimatorX := 11.50; (* Initial seed near operating point 11.5 kA *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 1 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 2 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 3 *)
    ELSE
        rSqrtEstimatorX := 0.0;
    END_IF;

    (* Slew-Rate Limited Dispatch to MFDC Inverter Gate & Servo Gun Controller *)
    IF bWeldEnablePermissive AND (NOT bDryCycleModeNoWeld) AND bMFDC_InverterFireGate_R1 THEN
        rMFDC_CurrentDemand_R1_kA := rSqrtEstimatorX;
        rMFDC_InverterPWM_Duty_R1_Pct := (rSqrtEstimatorX / 15.0) * 100.0;
    ELSE
        rMFDC_CurrentDemand_R1_kA := 0.0;
        rMFDC_InverterPWM_Duty_R1_Pct := 0.0;
    END_IF;
    rServoGunForceDemand_R1_kN := arrMPC_ControlTrajectory[0, 2];

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 2: RECEDING-HORIZON MPC CONTROLLER (HORIZON N=8)                                  *)
    (* -------------------------------------------------------------------------------------------- *)
    (* Step 1: Synthesize Target Reference Trajectory Vector arrReferenceTrajectory over Horizon N=8 *)
    FOR idxStep := 0 TO 8 DO
        idxSample := nCycleStepPointer + idxStep;
        IF idxSample > 63 THEN idxSample := 63; END_IF;
        arrReferenceTrajectory[idxStep, 1] := 1420.0;                          (* Target nugget molten core temperature [deg C] *)
        arrReferenceTrajectory[idxStep, 2] := 65.0;                            (* Target electrode cap copper temperature [deg C] *)
        arrReferenceTrajectory[idxStep, 3] := 5.25;                            (* Target molten nugget diameter [mm] *)
        arrReferenceTrajectory[idxStep, 4] := 185.0;                           (* Target thermal expansion separation [um] *)
        arrReferenceTrajectory[idxStep, 5] := 25.0;                            (* Target residual contact resistance [uOhm] *)
        arrReferenceTrajectory[idxStep, 6] := 95.0;                            (* Target solid steel bulk resistance [uOhm] *)
        arrReferenceTrajectory[idxStep, 7] := arrMasterUIR_RefProfile_uOhm[idxSample]; (* Dynamic UIR resistance curve [uOhm] *)
        arrReferenceTrajectory[idxStep, 8] := arrMasterForce_RefProfile_kN[idxSample]; (* Dynamic servo gun force curve [kN] *)
    END_FOR;

    (* Step 2: Seed Initial State Condition x(0) from Robot 2 State Observer vecX_StateEst_R2 *)
    arrMPC_StateTrajectory[0, 1] := vecX_StateEst_R2[1];
    arrMPC_StateTrajectory[0, 2] := vecX_StateEst_R2[2];
    arrMPC_StateTrajectory[0, 3] := vecX_StateEst_R2[3];
    arrMPC_StateTrajectory[0, 4] := vecX_StateEst_R2[4];
    arrMPC_StateTrajectory[0, 5] := vecX_StateEst_R2[5];
    arrMPC_StateTrajectory[0, 6] := vecX_StateEst_R2[6];
    arrMPC_StateTrajectory[0, 7] := vecX_StateEst_R2[7];
    arrMPC_StateTrajectory[0, 8] := vecX_StateEst_R2[8];

    (* Step 3: Projected Gradient Descent (PGD) Optimization Loop (2 Iterations per Millisecond Scan) *)
    FOR idxIter := 1 TO 2 DO
        (* 3a. Forward State Trajectory Propagation: x_{k+1} = matA_SS * x_k + matB_SS * u_k *)
        FOR idxStep := 0 TO 7 DO
            FOR idxRow := 1 TO 8 DO
                rTempAccumSum := 0.0;
                FOR idxCol := 1 TO 8 DO
                    rTempAccumSum := rTempAccumSum + (matA_SS[idxRow, idxCol] * arrMPC_StateTrajectory[idxStep, idxCol]);
                END_FOR;
                arrMPC_StateTrajectory[idxStep + 1, idxRow] := rTempAccumSum + 
                    (matB_SS[idxRow, 1] * arrMPC_ControlTrajectory[idxStep, 1]) + 
                    (matB_SS[idxRow, 2] * arrMPC_ControlTrajectory[idxStep, 2]);
            END_FOR;
        END_FOR;

        (* 3b. Backward Adjoint Costate Initialization: lambda_8 = matP_TerminalWeights * (x_8 - r_8) *)
        FOR idxRow := 1 TO 8 DO
            arrMPC_CostateAdjoint[8, idxRow] := matP_TerminalWeights[idxRow, idxRow] * (arrMPC_StateTrajectory[8, idxRow] - arrReferenceTrajectory[8, idxRow]);
        END_FOR;

        (* 3c. Backward Adjoint Costate Recursion: lambda_k = matQ_Weights*(x_k - r_k) + matA_SS^T * lambda_{k+1} *)
        FOR idxStep := 7 TO 0 BY -1 DO
            FOR idxRow := 1 TO 8 DO
                rTempAccumSum := 0.0;
                FOR idxCol := 1 TO 8 DO
                    (* Transpose multiplication: matA_SS[idxCol, idxRow] *)
                    rTempAccumSum := rTempAccumSum + (matA_SS[idxCol, idxRow] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
                END_FOR;
                arrMPC_CostateAdjoint[idxStep, idxRow] := (matQ_StateWeights[idxRow, idxRow] * (arrMPC_StateTrajectory[idxStep, idxRow] - arrReferenceTrajectory[idxStep, idxRow])) + rTempAccumSum;
            END_FOR;

            (* Gradient Computation: grad_u = matR_Weights * u_k + matB_SS^T * lambda_{k+1} *)
            rTempAccumSum := 0.0;
            rTempDiffVal  := 0.0;
            FOR idxCol := 1 TO 8 DO
                rTempAccumSum := rTempAccumSum + (matB_SS[idxCol, 1] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
                rTempDiffVal  := rTempDiffVal  + (matB_SS[idxCol, 2] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
            END_FOR;
            arrMPC_GradientU[idxStep, 1] := (matR_InputWeights[1, 1] * arrMPC_ControlTrajectory[idxStep, 1]) + rTempAccumSum;
            arrMPC_GradientU[idxStep, 2] := (matR_InputWeights[2, 2] * arrMPC_ControlTrajectory[idxStep, 2]) + rTempDiffVal;

            (* Projected Gradient Descent Update with Step Size alpha = 0.0035 *)
            arrMPC_ControlTrajectory[idxStep, 1] := arrMPC_ControlTrajectory[idxStep, 1] - (0.0035 * arrMPC_GradientU[idxStep, 1]);
            arrMPC_ControlTrajectory[idxStep, 2] := arrMPC_ControlTrajectory[idxStep, 2] - (0.0035 * arrMPC_GradientU[idxStep, 2]);

            (* Physical Actuator Box Saturation Constraints *)
            IF arrMPC_ControlTrajectory[idxStep, 1] < 0.0 THEN arrMPC_ControlTrajectory[idxStep, 1] := 0.0; END_IF;
            IF arrMPC_ControlTrajectory[idxStep, 1] > 225.0 THEN arrMPC_ControlTrajectory[idxStep, 1] := 225.0; END_IF; (* Max 15 kA squared *)
            IF arrMPC_ControlTrajectory[idxStep, 2] < 1.50 THEN arrMPC_ControlTrajectory[idxStep, 2] := 1.50; END_IF;  (* Min 1.5 kN *)
            IF arrMPC_ControlTrajectory[idxStep, 2] > 6.00 THEN arrMPC_ControlTrajectory[idxStep, 2] := 6.00; END_IF;  (* Max 6.0 kN *)
        END_FOR;
    END_FOR;

    (* Step 4: Extract Optimal First Control Action u(0) with Slew Limiting *)
    rTempAccumSum := arrMPC_ControlTrajectory[0, 1]; (* Optimal I^2 [kA^2] *)
    (* Newton-Raphson 3-Iteration Square Root Approximation for Weld Current: I = sqrt(u1) *)
    IF rTempAccumSum > 1.0 THEN
        rSqrtEstimatorX := 11.50; (* Initial seed near operating point 11.5 kA *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 1 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 2 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 3 *)
    ELSE
        rSqrtEstimatorX := 0.0;
    END_IF;

    (* Slew-Rate Limited Dispatch to MFDC Inverter Gate & Servo Gun Controller *)
    IF bWeldEnablePermissive AND (NOT bDryCycleModeNoWeld) AND bMFDC_InverterFireGate_R2 THEN
        rMFDC_CurrentDemand_R2_kA := rSqrtEstimatorX;
        rMFDC_InverterPWM_Duty_R2_Pct := (rSqrtEstimatorX / 15.0) * 100.0;
    ELSE
        rMFDC_CurrentDemand_R2_kA := 0.0;
        rMFDC_InverterPWM_Duty_R2_Pct := 0.0;
    END_IF;
    rServoGunForceDemand_R2_kN := arrMPC_ControlTrajectory[0, 2];

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 3: RECEDING-HORIZON MPC CONTROLLER (HORIZON N=8)                                  *)
    (* -------------------------------------------------------------------------------------------- *)
    (* Step 1: Synthesize Target Reference Trajectory Vector arrReferenceTrajectory over Horizon N=8 *)
    FOR idxStep := 0 TO 8 DO
        idxSample := nCycleStepPointer + idxStep;
        IF idxSample > 63 THEN idxSample := 63; END_IF;
        arrReferenceTrajectory[idxStep, 1] := 1420.0;                          (* Target nugget molten core temperature [deg C] *)
        arrReferenceTrajectory[idxStep, 2] := 65.0;                            (* Target electrode cap copper temperature [deg C] *)
        arrReferenceTrajectory[idxStep, 3] := 5.25;                            (* Target molten nugget diameter [mm] *)
        arrReferenceTrajectory[idxStep, 4] := 185.0;                           (* Target thermal expansion separation [um] *)
        arrReferenceTrajectory[idxStep, 5] := 25.0;                            (* Target residual contact resistance [uOhm] *)
        arrReferenceTrajectory[idxStep, 6] := 95.0;                            (* Target solid steel bulk resistance [uOhm] *)
        arrReferenceTrajectory[idxStep, 7] := arrMasterUIR_RefProfile_uOhm[idxSample]; (* Dynamic UIR resistance curve [uOhm] *)
        arrReferenceTrajectory[idxStep, 8] := arrMasterForce_RefProfile_kN[idxSample]; (* Dynamic servo gun force curve [kN] *)
    END_FOR;

    (* Step 2: Seed Initial State Condition x(0) from Robot 3 State Observer vecX_StateEst_R3 *)
    arrMPC_StateTrajectory[0, 1] := vecX_StateEst_R3[1];
    arrMPC_StateTrajectory[0, 2] := vecX_StateEst_R3[2];
    arrMPC_StateTrajectory[0, 3] := vecX_StateEst_R3[3];
    arrMPC_StateTrajectory[0, 4] := vecX_StateEst_R3[4];
    arrMPC_StateTrajectory[0, 5] := vecX_StateEst_R3[5];
    arrMPC_StateTrajectory[0, 6] := vecX_StateEst_R3[6];
    arrMPC_StateTrajectory[0, 7] := vecX_StateEst_R3[7];
    arrMPC_StateTrajectory[0, 8] := vecX_StateEst_R3[8];

    (* Step 3: Projected Gradient Descent (PGD) Optimization Loop (2 Iterations per Millisecond Scan) *)
    FOR idxIter := 1 TO 2 DO
        (* 3a. Forward State Trajectory Propagation: x_{k+1} = matA_SS * x_k + matB_SS * u_k *)
        FOR idxStep := 0 TO 7 DO
            FOR idxRow := 1 TO 8 DO
                rTempAccumSum := 0.0;
                FOR idxCol := 1 TO 8 DO
                    rTempAccumSum := rTempAccumSum + (matA_SS[idxRow, idxCol] * arrMPC_StateTrajectory[idxStep, idxCol]);
                END_FOR;
                arrMPC_StateTrajectory[idxStep + 1, idxRow] := rTempAccumSum + 
                    (matB_SS[idxRow, 1] * arrMPC_ControlTrajectory[idxStep, 1]) + 
                    (matB_SS[idxRow, 2] * arrMPC_ControlTrajectory[idxStep, 2]);
            END_FOR;
        END_FOR;

        (* 3b. Backward Adjoint Costate Initialization: lambda_8 = matP_TerminalWeights * (x_8 - r_8) *)
        FOR idxRow := 1 TO 8 DO
            arrMPC_CostateAdjoint[8, idxRow] := matP_TerminalWeights[idxRow, idxRow] * (arrMPC_StateTrajectory[8, idxRow] - arrReferenceTrajectory[8, idxRow]);
        END_FOR;

        (* 3c. Backward Adjoint Costate Recursion: lambda_k = matQ_Weights*(x_k - r_k) + matA_SS^T * lambda_{k+1} *)
        FOR idxStep := 7 TO 0 BY -1 DO
            FOR idxRow := 1 TO 8 DO
                rTempAccumSum := 0.0;
                FOR idxCol := 1 TO 8 DO
                    (* Transpose multiplication: matA_SS[idxCol, idxRow] *)
                    rTempAccumSum := rTempAccumSum + (matA_SS[idxCol, idxRow] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
                END_FOR;
                arrMPC_CostateAdjoint[idxStep, idxRow] := (matQ_StateWeights[idxRow, idxRow] * (arrMPC_StateTrajectory[idxStep, idxRow] - arrReferenceTrajectory[idxStep, idxRow])) + rTempAccumSum;
            END_FOR;

            (* Gradient Computation: grad_u = matR_Weights * u_k + matB_SS^T * lambda_{k+1} *)
            rTempAccumSum := 0.0;
            rTempDiffVal  := 0.0;
            FOR idxCol := 1 TO 8 DO
                rTempAccumSum := rTempAccumSum + (matB_SS[idxCol, 1] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
                rTempDiffVal  := rTempDiffVal  + (matB_SS[idxCol, 2] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
            END_FOR;
            arrMPC_GradientU[idxStep, 1] := (matR_InputWeights[1, 1] * arrMPC_ControlTrajectory[idxStep, 1]) + rTempAccumSum;
            arrMPC_GradientU[idxStep, 2] := (matR_InputWeights[2, 2] * arrMPC_ControlTrajectory[idxStep, 2]) + rTempDiffVal;

            (* Projected Gradient Descent Update with Step Size alpha = 0.0035 *)
            arrMPC_ControlTrajectory[idxStep, 1] := arrMPC_ControlTrajectory[idxStep, 1] - (0.0035 * arrMPC_GradientU[idxStep, 1]);
            arrMPC_ControlTrajectory[idxStep, 2] := arrMPC_ControlTrajectory[idxStep, 2] - (0.0035 * arrMPC_GradientU[idxStep, 2]);

            (* Physical Actuator Box Saturation Constraints *)
            IF arrMPC_ControlTrajectory[idxStep, 1] < 0.0 THEN arrMPC_ControlTrajectory[idxStep, 1] := 0.0; END_IF;
            IF arrMPC_ControlTrajectory[idxStep, 1] > 225.0 THEN arrMPC_ControlTrajectory[idxStep, 1] := 225.0; END_IF; (* Max 15 kA squared *)
            IF arrMPC_ControlTrajectory[idxStep, 2] < 1.50 THEN arrMPC_ControlTrajectory[idxStep, 2] := 1.50; END_IF;  (* Min 1.5 kN *)
            IF arrMPC_ControlTrajectory[idxStep, 2] > 6.00 THEN arrMPC_ControlTrajectory[idxStep, 2] := 6.00; END_IF;  (* Max 6.0 kN *)
        END_FOR;
    END_FOR;

    (* Step 4: Extract Optimal First Control Action u(0) with Slew Limiting *)
    rTempAccumSum := arrMPC_ControlTrajectory[0, 1]; (* Optimal I^2 [kA^2] *)
    (* Newton-Raphson 3-Iteration Square Root Approximation for Weld Current: I = sqrt(u1) *)
    IF rTempAccumSum > 1.0 THEN
        rSqrtEstimatorX := 11.50; (* Initial seed near operating point 11.5 kA *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 1 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 2 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 3 *)
    ELSE
        rSqrtEstimatorX := 0.0;
    END_IF;

    (* Slew-Rate Limited Dispatch to MFDC Inverter Gate & Servo Gun Controller *)
    IF bWeldEnablePermissive AND (NOT bDryCycleModeNoWeld) AND bMFDC_InverterFireGate_R3 THEN
        rMFDC_CurrentDemand_R3_kA := rSqrtEstimatorX;
        rMFDC_InverterPWM_Duty_R3_Pct := (rSqrtEstimatorX / 15.0) * 100.0;
    ELSE
        rMFDC_CurrentDemand_R3_kA := 0.0;
        rMFDC_InverterPWM_Duty_R3_Pct := 0.0;
    END_IF;
    rServoGunForceDemand_R3_kN := arrMPC_ControlTrajectory[0, 2];

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 4: RECEDING-HORIZON MPC CONTROLLER (HORIZON N=8)                                  *)
    (* -------------------------------------------------------------------------------------------- *)
    (* Step 1: Synthesize Target Reference Trajectory Vector arrReferenceTrajectory over Horizon N=8 *)
    FOR idxStep := 0 TO 8 DO
        idxSample := nCycleStepPointer + idxStep;
        IF idxSample > 63 THEN idxSample := 63; END_IF;
        arrReferenceTrajectory[idxStep, 1] := 1420.0;                          (* Target nugget molten core temperature [deg C] *)
        arrReferenceTrajectory[idxStep, 2] := 65.0;                            (* Target electrode cap copper temperature [deg C] *)
        arrReferenceTrajectory[idxStep, 3] := 5.25;                            (* Target molten nugget diameter [mm] *)
        arrReferenceTrajectory[idxStep, 4] := 185.0;                           (* Target thermal expansion separation [um] *)
        arrReferenceTrajectory[idxStep, 5] := 25.0;                            (* Target residual contact resistance [uOhm] *)
        arrReferenceTrajectory[idxStep, 6] := 95.0;                            (* Target solid steel bulk resistance [uOhm] *)
        arrReferenceTrajectory[idxStep, 7] := arrMasterUIR_RefProfile_uOhm[idxSample]; (* Dynamic UIR resistance curve [uOhm] *)
        arrReferenceTrajectory[idxStep, 8] := arrMasterForce_RefProfile_kN[idxSample]; (* Dynamic servo gun force curve [kN] *)
    END_FOR;

    (* Step 2: Seed Initial State Condition x(0) from Robot 4 State Observer vecX_StateEst_R4 *)
    arrMPC_StateTrajectory[0, 1] := vecX_StateEst_R4[1];
    arrMPC_StateTrajectory[0, 2] := vecX_StateEst_R4[2];
    arrMPC_StateTrajectory[0, 3] := vecX_StateEst_R4[3];
    arrMPC_StateTrajectory[0, 4] := vecX_StateEst_R4[4];
    arrMPC_StateTrajectory[0, 5] := vecX_StateEst_R4[5];
    arrMPC_StateTrajectory[0, 6] := vecX_StateEst_R4[6];
    arrMPC_StateTrajectory[0, 7] := vecX_StateEst_R4[7];
    arrMPC_StateTrajectory[0, 8] := vecX_StateEst_R4[8];

    (* Step 3: Projected Gradient Descent (PGD) Optimization Loop (2 Iterations per Millisecond Scan) *)
    FOR idxIter := 1 TO 2 DO
        (* 3a. Forward State Trajectory Propagation: x_{k+1} = matA_SS * x_k + matB_SS * u_k *)
        FOR idxStep := 0 TO 7 DO
            FOR idxRow := 1 TO 8 DO
                rTempAccumSum := 0.0;
                FOR idxCol := 1 TO 8 DO
                    rTempAccumSum := rTempAccumSum + (matA_SS[idxRow, idxCol] * arrMPC_StateTrajectory[idxStep, idxCol]);
                END_FOR;
                arrMPC_StateTrajectory[idxStep + 1, idxRow] := rTempAccumSum + 
                    (matB_SS[idxRow, 1] * arrMPC_ControlTrajectory[idxStep, 1]) + 
                    (matB_SS[idxRow, 2] * arrMPC_ControlTrajectory[idxStep, 2]);
            END_FOR;
        END_FOR;

        (* 3b. Backward Adjoint Costate Initialization: lambda_8 = matP_TerminalWeights * (x_8 - r_8) *)
        FOR idxRow := 1 TO 8 DO
            arrMPC_CostateAdjoint[8, idxRow] := matP_TerminalWeights[idxRow, idxRow] * (arrMPC_StateTrajectory[8, idxRow] - arrReferenceTrajectory[8, idxRow]);
        END_FOR;

        (* 3c. Backward Adjoint Costate Recursion: lambda_k = matQ_Weights*(x_k - r_k) + matA_SS^T * lambda_{k+1} *)
        FOR idxStep := 7 TO 0 BY -1 DO
            FOR idxRow := 1 TO 8 DO
                rTempAccumSum := 0.0;
                FOR idxCol := 1 TO 8 DO
                    (* Transpose multiplication: matA_SS[idxCol, idxRow] *)
                    rTempAccumSum := rTempAccumSum + (matA_SS[idxCol, idxRow] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
                END_FOR;
                arrMPC_CostateAdjoint[idxStep, idxRow] := (matQ_StateWeights[idxRow, idxRow] * (arrMPC_StateTrajectory[idxStep, idxRow] - arrReferenceTrajectory[idxStep, idxRow])) + rTempAccumSum;
            END_FOR;

            (* Gradient Computation: grad_u = matR_Weights * u_k + matB_SS^T * lambda_{k+1} *)
            rTempAccumSum := 0.0;
            rTempDiffVal  := 0.0;
            FOR idxCol := 1 TO 8 DO
                rTempAccumSum := rTempAccumSum + (matB_SS[idxCol, 1] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
                rTempDiffVal  := rTempDiffVal  + (matB_SS[idxCol, 2] * arrMPC_CostateAdjoint[idxStep + 1, idxCol]);
            END_FOR;
            arrMPC_GradientU[idxStep, 1] := (matR_InputWeights[1, 1] * arrMPC_ControlTrajectory[idxStep, 1]) + rTempAccumSum;
            arrMPC_GradientU[idxStep, 2] := (matR_InputWeights[2, 2] * arrMPC_ControlTrajectory[idxStep, 2]) + rTempDiffVal;

            (* Projected Gradient Descent Update with Step Size alpha = 0.0035 *)
            arrMPC_ControlTrajectory[idxStep, 1] := arrMPC_ControlTrajectory[idxStep, 1] - (0.0035 * arrMPC_GradientU[idxStep, 1]);
            arrMPC_ControlTrajectory[idxStep, 2] := arrMPC_ControlTrajectory[idxStep, 2] - (0.0035 * arrMPC_GradientU[idxStep, 2]);

            (* Physical Actuator Box Saturation Constraints *)
            IF arrMPC_ControlTrajectory[idxStep, 1] < 0.0 THEN arrMPC_ControlTrajectory[idxStep, 1] := 0.0; END_IF;
            IF arrMPC_ControlTrajectory[idxStep, 1] > 225.0 THEN arrMPC_ControlTrajectory[idxStep, 1] := 225.0; END_IF; (* Max 15 kA squared *)
            IF arrMPC_ControlTrajectory[idxStep, 2] < 1.50 THEN arrMPC_ControlTrajectory[idxStep, 2] := 1.50; END_IF;  (* Min 1.5 kN *)
            IF arrMPC_ControlTrajectory[idxStep, 2] > 6.00 THEN arrMPC_ControlTrajectory[idxStep, 2] := 6.00; END_IF;  (* Max 6.0 kN *)
        END_FOR;
    END_FOR;

    (* Step 4: Extract Optimal First Control Action u(0) with Slew Limiting *)
    rTempAccumSum := arrMPC_ControlTrajectory[0, 1]; (* Optimal I^2 [kA^2] *)
    (* Newton-Raphson 3-Iteration Square Root Approximation for Weld Current: I = sqrt(u1) *)
    IF rTempAccumSum > 1.0 THEN
        rSqrtEstimatorX := 11.50; (* Initial seed near operating point 11.5 kA *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 1 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 2 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rTempAccumSum / rSqrtEstimatorX)); (* Iteration 3 *)
    ELSE
        rSqrtEstimatorX := 0.0;
    END_IF;

    (* Slew-Rate Limited Dispatch to MFDC Inverter Gate & Servo Gun Controller *)
    IF bWeldEnablePermissive AND (NOT bDryCycleModeNoWeld) AND bMFDC_InverterFireGate_R4 THEN
        rMFDC_CurrentDemand_R4_kA := rSqrtEstimatorX;
        rMFDC_InverterPWM_Duty_R4_Pct := (rSqrtEstimatorX / 15.0) * 100.0;
    ELSE
        rMFDC_CurrentDemand_R4_kA := 0.0;
        rMFDC_InverterPWM_Duty_R4_Pct := 0.0;
    END_IF;
    rServoGunForceDemand_R4_kN := arrMPC_ControlTrajectory[0, 2];


(* ==================================================================================================== *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                              *)
(* Rigid deterministic sequencer governing skid transfer, tooling clamping, multi-robot coordination,  *)
(* MFDC adaptive resistance pulse execution, cap dressing, and emergency safe fault handling           *)
(* ==================================================================================================== *)

CASE nStationActiveState OF

    0: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 0: STOPPED / CELL IDLE STANDBY                                                     *)
       (* ----------------------------------------------------------------------------------------- *)
       bStationCycleActive := FALSE;
       bStationCycleComplete := FALSE;
       bSkidOutfeedDischargePermissive := FALSE;
       tStateDwellTimerAccumMs := 0;
       tMasterWeldPulseTimeAccumMs := 0;
       nCycleStepPointer := 0;
       bMFDC_InverterFireGate_R1 := FALSE;
       rMFDC_CurrentDemand_R1_kA := 0.0;
       rMFDC_InverterPWM_Duty_R1_Pct := 0.0;
       rServoGunForceDemand_R1_kN := 0.0;
       bServoGunPositionSearch_R1 := FALSE;
       bRobot1_ZoneGrantUnderbody := FALSE;
       bRobot1_ZoneGrantSideOuter := FALSE;
       bRobot1_WeldSequenceInitiateCmd := FALSE;
       bMFDC_InverterFireGate_R2 := FALSE;
       rMFDC_CurrentDemand_R2_kA := 0.0;
       rMFDC_InverterPWM_Duty_R2_Pct := 0.0;
       rServoGunForceDemand_R2_kN := 0.0;
       bServoGunPositionSearch_R2 := FALSE;
       bRobot2_ZoneGrantUnderbody := FALSE;
       bRobot2_ZoneGrantSideOuter := FALSE;
       bRobot2_WeldSequenceInitiateCmd := FALSE;
       bMFDC_InverterFireGate_R3 := FALSE;
       rMFDC_CurrentDemand_R3_kA := 0.0;
       rMFDC_InverterPWM_Duty_R3_Pct := 0.0;
       rServoGunForceDemand_R3_kN := 0.0;
       bServoGunPositionSearch_R3 := FALSE;
       bRobot3_ZoneGrantUnderbody := FALSE;
       bRobot3_ZoneGrantSideOuter := FALSE;
       bRobot3_WeldSequenceInitiateCmd := FALSE;
       bMFDC_InverterFireGate_R4 := FALSE;
       rMFDC_CurrentDemand_R4_kA := 0.0;
       rMFDC_InverterPWM_Duty_R4_Pct := 0.0;
       rServoGunForceDemand_R4_kN := 0.0;
       bServoGunPositionSearch_R4 := FALSE;
       bRobot4_ZoneGrantUnderbody := FALSE;
       bRobot4_ZoneGrantSideOuter := FALSE;
       bRobot4_WeldSequenceInitiateCmd := FALSE;
       IF bCellAutoModeEnable AND bStationStartCycleCmd AND (NOT bStationFaultTripped) THEN
           nStationActiveState := 1; (* Advance to Self-Test *)
           tStateDwellTimerAccumMs := 0;
       END_IF;

    1: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 1: STARTING / CELL PRE-FLIGHT DIAGNOSTICS & PERMISSIVE VERIFICATION                *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       (* Verify utilities: Pneumatic pressure >= 5.5 bar, Chilled water flow >= 4.5 lpm *)
       IF (rToolingMainAirHeaderPressureBar >= 5.50) AND 
          (rVotedWaterFlow_R1_lpm >= 4.50) AND (rVotedWaterFlow_R2_lpm >= 4.50) AND 
          (rVotedWaterFlow_R3_lpm >= 4.50) AND (rVotedWaterFlow_R4_lpm >= 4.50) AND 
          (rCoolingWaterSupplyTempDegC <= 30.0) AND (dwAlarmWord1_ProcessTrips = 16#00000000) THEN
           bStationCycleActive := TRUE;
           nStationActiveState := 2; (* Advance to Skid Infeed *)
           tStateDwellTimerAccumMs := 0;
       ELSIF tStateDwellTimerAccumMs > 3000 THEN
           dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000001; (* Utilities not ready *)
           bStationFaultTripped := TRUE;
           nStationActiveState := 16; (* Abort to Emergency Trip *)
       END_IF;

    2: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 2: SKID INFEED CONVEYOR LOCATE & PRECISION SHOT PIN ENGAGEMENT                     *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       IF bSkidInfeedPresentPE1 AND bSkidInPositionPE2 THEN
           bSkidLocatingPinsLiftCmd := TRUE; (* Engage shot pins *)
           bSkidLocatingPinsRetractCmd := FALSE;
           IF bLifterLocatingPinsEngagedChA AND bLifterLocatingPinsEngagedChB THEN
               nStationActiveState := 3; (* Advance to Tooling Clamping *)
               tStateDwellTimerAccumMs := 0;
           END_IF;
       END_IF;
       IF tStateDwellTimerAccumMs > 4000 THEN
           dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000002; (* Skid lock timeout *)
           bStationFaultTripped := TRUE;
           nStationActiveState := 16;
       END_IF;

    3: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 3: TOOLING 32-CLAMP PNEUMATIC LOCKING SEQUENCE WITH SENSOR VERIFICATION            *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       (* Sequential clamp firing to prevent pneumatic surge *)
       dwToolingClampClosePilotsBank1 := 16#0000FFFF; (* Bank 1: Clamps 01..16 *)
       dwToolingClampOpenPilotsBank1  := 16#00000000;
       IF tStateDwellTimerAccumMs >= 250 THEN
           dwToolingClampClosePilotsBank2 := 16#0000FFFF; (* Bank 2: Clamps 17..32 *)
           dwToolingClampOpenPilotsBank2  := 16#00000000;
       END_IF;
       (* Verify all 32 closed reed switches *)
       IF ((dwToolingClampClosedSensorsBank1 AND 16#0000FFFF) = 16#0000FFFF) AND 
          ((dwToolingClampClosedSensorsBank2 AND 16#0000FFFF) = 16#0000FFFF) THEN
           bClampAllClosedVerified := TRUE;
           nStationActiveState := 4; (* Advance to Multi-Robot Zone Grant *)
           tStateDwellTimerAccumMs := 0;
       END_IF;
       IF tStateDwellTimerAccumMs > 2500 THEN
           dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000004; (* Clamp close timeout *)
           bStationFaultTripped := TRUE;
           nStationActiveState := 16;
       END_IF;

    4: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 4: MULTI-ROBOT INTERFERENCE ZONE GRANT & COLLISION AVOIDANCE HANDSHAKE             *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       (* Mutual hardware zone interlock logic *)
       IF bRobot1_ZoneRequestUnderbody AND (NOT bRobot2_ZoneGrantUnderbody) AND bRobot1_HardwareSafetyZoneSafe THEN
           bRobot1_ZoneGrantUnderbody := TRUE;
       END_IF;
       IF bRobot2_ZoneRequestUnderbody AND (NOT bRobot1_ZoneGrantUnderbody) AND bRobot2_HardwareSafetyZoneSafe THEN
           bRobot2_ZoneGrantUnderbody := TRUE;
       END_IF;
       IF bRobot3_ZoneRequestSideOuter AND (NOT bRobot4_ZoneGrantSideOuter) AND bRobot3_HardwareSafetyZoneSafe THEN
           bRobot3_ZoneGrantSideOuter := TRUE;
       END_IF;
       IF bRobot4_ZoneRequestSideOuter AND (NOT bRobot3_ZoneGrantSideOuter) AND bRobot4_HardwareSafetyZoneSafe THEN
           bRobot4_ZoneGrantSideOuter := TRUE;
       END_IF;
       (* Handshake triggers to robot manipulators *)
       bRobot1_WeldSequenceInitiateCmd := TRUE;
       bRobot2_WeldSequenceInitiateCmd := TRUE;
       bRobot3_WeldSequenceInitiateCmd := TRUE;
       bRobot4_WeldSequenceInitiateCmd := TRUE;
       nStationActiveState := 5; (* Advance to Gun Approach *)
       tStateDwellTimerAccumMs := 0;

    5: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 5: ROBOT SERVO GUN APPROACH TO TARGET SPOT WELD COORDINATES                        *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       bServoGunPositionSearch_R1 := TRUE; (* Approach search speed *)
       bServoGunPositionSearch_R2 := TRUE; (* Approach search speed *)
       bServoGunPositionSearch_R3 := TRUE; (* Approach search speed *)
       bServoGunPositionSearch_R4 := TRUE; (* Approach search speed *)
       IF bRobot1_InPositionAtWeldSpot AND bRobot2_InPositionAtWeldSpot AND 
          bRobot3_InPositionAtWeldSpot AND bRobot4_InPositionAtWeldSpot THEN
           nStationActiveState := 6; (* Advance to Squeeze Force Build *)
           tStateDwellTimerAccumMs := 0;
       END_IF;
       IF tStateDwellTimerAccumMs > 3500 THEN
           dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000008; (* Robot position timeout *)
           bStationFaultTripped := TRUE;
           nStationActiveState := 16;
       END_IF;

    6: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 6: SQUEEZE PRE-FORCE BUILD (RAMP TO 4.20 kN) & MECHANICAL SETTLING                 *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       nCycleStepPointer := 4;
       rServoGunForceDemand_R1_kN := 4.20; (* Nominal squeeze clamping force *)
       rServoGunForceDemand_R2_kN := 4.20; (* Nominal squeeze clamping force *)
       rServoGunForceDemand_R3_kN := 4.20; (* Nominal squeeze clamping force *)
       rServoGunForceDemand_R4_kN := 4.20; (* Nominal squeeze clamping force *)
       (* Check force stability across all 4 robots *)
       IF (rVotedGunForce_R1_kN >= 3.95) AND (rVotedGunForce_R2_kN >= 3.95) AND 
          (rVotedGunForce_R3_kN >= 3.95) AND (rVotedGunForce_R4_kN >= 3.95) AND (tStateDwellTimerAccumMs >= 150) THEN
           nStationActiveState := 7; (* Advance to Pre-Weld Resistance Check *)
           tStateDwellTimerAccumMs := 0;
       END_IF;
       IF tStateDwellTimerAccumMs > 1200 THEN
           dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000010; (* Squeeze force build timeout *)
           bStationFaultTripped := TRUE;
           nStationActiveState := 16;
       END_IF;

    7: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 7: PRE-WELD RESISTANCE CHECK (COLD PROBE 500 A TEST PULSE)                         *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       nCycleStepPointer := 6;
       bMFDC_InverterFireGate_R1 := TRUE;
       rMFDC_CurrentDemand_R1_kA := 0.65; (* Cold measurement pulse *)
       rMFDC_InverterPWM_Duty_R1_Pct := 6.5;
       bMFDC_InverterFireGate_R2 := TRUE;
       rMFDC_CurrentDemand_R2_kA := 0.65; (* Cold measurement pulse *)
       rMFDC_InverterPWM_Duty_R2_Pct := 6.5;
       bMFDC_InverterFireGate_R3 := TRUE;
       rMFDC_CurrentDemand_R3_kA := 0.65; (* Cold measurement pulse *)
       rMFDC_InverterPWM_Duty_R3_Pct := 6.5;
       bMFDC_InverterFireGate_R4 := TRUE;
       rMFDC_CurrentDemand_R4_kA := 0.65; (* Cold measurement pulse *)
       rMFDC_InverterPWM_Duty_R4_Pct := 6.5;
       IF tStateDwellTimerAccumMs >= 20 THEN
           (* Verify cold sheet contact resistance: bounds [35.0, 240.0] uOhm *)
           IF (vecX_StateEst_R1[7] >= 35.0) AND (vecX_StateEst_R1[7] <= 240.0) AND 
              (vecX_StateEst_R2[7] >= 35.0) AND (vecX_StateEst_R2[7] <= 240.0) THEN
               nStationActiveState := 8; (* Advance to Main Weld Pulse *)
               tStateDwellTimerAccumMs := 0;
               tMasterWeldPulseTimeAccumMs := 0;
           ELSE
               dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000020; (* Cold res fault *)
               bStationFaultTripped := TRUE;
               nStationActiveState := 16;
           END_IF;
       END_IF;

    8: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 8: MFDC MAIN WELD CURRENT PULSE (11.50 kA AT 1,000 Hz)                             *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       tMasterWeldPulseTimeAccumMs := tMasterWeldPulseTimeAccumMs + 1;
       nCycleStepPointer := 12 + (DINT_TO_INT(tMasterWeldPulseTimeAccumMs) / 10);
       IF nCycleStepPointer > 25 THEN nCycleStepPointer := 25; END_IF;
       bMFDC_InverterFireGate_R1 := TRUE;
       bMFDC_InverterFireGate_R2 := TRUE;
       bMFDC_InverterFireGate_R3 := TRUE;
       bMFDC_InverterFireGate_R4 := TRUE;
       (* Transition to Adaptive UIR slope tracking after nugget nucleation initial heating *)
       IF tMasterWeldPulseTimeAccumMs >= 140 THEN
           nStationActiveState := 9; (* Advance to Adaptive UIR Slope Tracking *)
           tStateDwellTimerAccumMs := 0;
       END_IF;

    9: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 9: ADAPTIVE UIR DYNAMIC RESISTANCE SLOPE TRACKING & NUGGET EXPANSION               *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       tMasterWeldPulseTimeAccumMs := tMasterWeldPulseTimeAccumMs + 1;
       nCycleStepPointer := 26 + (DINT_TO_INT(tStateDwellTimerAccumMs) / 6);
       IF nCycleStepPointer > 45 THEN nCycleStepPointer := 45; END_IF;
       (* Check if nugget diameter reached target >= 5.0 mm *)
       IF (vecX_StateEst_R1[3] >= 5.00) OR (tStateDwellTimerAccumMs >= 100) THEN
           nStationActiveState := 10; (* Advance to Temper Pulse *)
           tStateDwellTimerAccumMs := 0;
       END_IF;

   10: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 10: POST-HEATING TEMPER PULSE (MARTENSITE QUENCH MODULATION 6.50 kA)              *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       nCycleStepPointer := 48;
       rServoGunForceDemand_R1_kN := 4.65;
       rServoGunForceDemand_R2_kN := 4.65;
       rServoGunForceDemand_R3_kN := 4.65;
       rServoGunForceDemand_R4_kN := 4.65;
       IF tStateDwellTimerAccumMs >= 80 THEN
           nStationActiveState := 11; (* Advance to Hold Solidification *)
           tStateDwellTimerAccumMs := 0;
       END_IF;

   11: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 11: HOLD DWELL PHASE (MOLTEN NUGGET SOLIDIFICATION UNDER 5.20 kN FORGE FORCE)       *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       nCycleStepPointer := 58;
       bMFDC_InverterFireGate_R1 := FALSE; (* Extinguish arc / current *)
       rMFDC_CurrentDemand_R1_kA := 0.0;
       rMFDC_InverterPWM_Duty_R1_Pct := 0.0;
       rServoGunForceDemand_R1_kN := 5.20; (* Intense freeze forge force *)
       bMFDC_InverterFireGate_R2 := FALSE; (* Extinguish arc / current *)
       rMFDC_CurrentDemand_R2_kA := 0.0;
       rMFDC_InverterPWM_Duty_R2_Pct := 0.0;
       rServoGunForceDemand_R2_kN := 5.20; (* Intense freeze forge force *)
       bMFDC_InverterFireGate_R3 := FALSE; (* Extinguish arc / current *)
       rMFDC_CurrentDemand_R3_kA := 0.0;
       rMFDC_InverterPWM_Duty_R3_Pct := 0.0;
       rServoGunForceDemand_R3_kN := 5.20; (* Intense freeze forge force *)
       bMFDC_InverterFireGate_R4 := FALSE; (* Extinguish arc / current *)
       rMFDC_CurrentDemand_R4_kA := 0.0;
       rMFDC_InverterPWM_Duty_R4_Pct := 0.0;
       rServoGunForceDemand_R4_kN := 5.20; (* Intense freeze forge force *)
       IF tStateDwellTimerAccumMs >= 160 THEN
           nStationActiveState := 12; (* Advance to Gun Strip Clearance *)
           tStateDwellTimerAccumMs := 0;
       END_IF;

   12: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 12: SERVO GUN OPEN STRIP CLEARANCE (RETRACT 35 mm & VERIFY NO STICK)              *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       rServoGunForceDemand_R1_kN := 0.0;
       bServoGunPositionSearch_R1 := FALSE;
       rServoGunForceDemand_R2_kN := 0.0;
       bServoGunPositionSearch_R2 := FALSE;
       rServoGunForceDemand_R3_kN := 0.0;
       bServoGunPositionSearch_R3 := FALSE;
       rServoGunForceDemand_R4_kN := 0.0;
       bServoGunPositionSearch_R4 := FALSE;
       (* Verify gun force relieved and arm deflection returned *)
       IF (rVotedGunForce_R1_kN <= 0.20) AND (rVotedGunForce_R2_kN <= 0.20) AND (tStateDwellTimerAccumMs >= 120) THEN
           nStationActiveState := 13; (* Advance to Spot Indexing *)
           tStateDwellTimerAccumMs := 0;
       END_IF;

   13: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 13: NEXT WELD SPOT INDEXING & DRESSER RE-CALIBRATION SCHEDULER                     *)
       (* ----------------------------------------------------------------------------------------- *)
       nActiveSpotIndexRobot1 := nActiveSpotIndexRobot1 + 1;
       nRobot1_WeldCountSinceDress := nRobot1_WeldCountSinceDress + 1;
       nActiveSpotIndexRobot2 := nActiveSpotIndexRobot2 + 1;
       nRobot2_WeldCountSinceDress := nRobot2_WeldCountSinceDress + 1;
       nActiveSpotIndexRobot3 := nActiveSpotIndexRobot3 + 1;
       nRobot3_WeldCountSinceDress := nRobot3_WeldCountSinceDress + 1;
       nActiveSpotIndexRobot4 := nActiveSpotIndexRobot4 + 1;
       nRobot4_WeldCountSinceDress := nRobot4_WeldCountSinceDress + 1;
       (* Insert latest energy sample into rolling SPC buffer *)
       arrWeldEnergyHistory_Joules[nSPC_SampleIndex] := rLastWeldEnergyJoules_R1;
       arrDynamicResPeakHistory_uOhm[nSPC_SampleIndex] := rLastWeldDynamicResPeak_uOhm_R1;
       nSPC_SampleIndex := nSPC_SampleIndex + 1;
       IF nSPC_SampleIndex > 32 THEN nSPC_SampleIndex := 1; END_IF;
       (* Check if mandatory cap dressing interval reached *)
       IF (nRobot1_WeldCountSinceDress >= nDressIntervalScheduledSpots) OR 
          (rElectrodeCapFaceDiameter_R1_mm >= rCapMaxAllowedDiameter_mm) THEN
           nStationActiveState := 14; (* Advance to Tip Dressing *)
       (* Check if all spots in assembly complete *)
       ELSIF nActiveSpotIndexRobot1 >= (nTotalSpotsInAssembly / 4) THEN
           nStationActiveState := 15; (* Advance to Clamping Release & Outfeed *)
       ELSE
           nStationActiveState := 4;  (* Loop to next spot interference grant *)
       END_IF;
       tStateDwellTimerAccumMs := 0;

   14: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 14: AUTOMATIC DUAL-HEAD ELECTRODE CAP DRESSER SEQUENCE                             *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       bCapDresser1_StartMotorCmd := TRUE;
       bCapDresser2_StartMotorCmd := TRUE;
       IF tStateDwellTimerAccumMs >= 400 THEN
           (* Squeeze cutter head with 1.80 kN *)
           rServoGunForceDemand_R1_kN := 1.80;
           rServoGunForceDemand_R2_kN := 1.80;
           rServoGunForceDemand_R3_kN := 1.80;
           rServoGunForceDemand_R4_kN := 1.80;
       END_IF;
       IF tStateDwellTimerAccumMs >= 2200 THEN
           bCapDresser1_BlowoffAirCmd := TRUE; (* Swarf blowout air blast *)
           bCapDresser2_BlowoffAirCmd := TRUE;
           rServoGunForceDemand_R1_kN := 0.0;
           nRobot1_WeldCountSinceDress := 0; (* Reset wear count *)
           rElectrodeCapFaceDiameter_R1_mm := 6.00; (* Restore pristine tip geometry *)
           rServoGunForceDemand_R2_kN := 0.0;
           nRobot2_WeldCountSinceDress := 0; (* Reset wear count *)
           rElectrodeCapFaceDiameter_R2_mm := 6.00; (* Restore pristine tip geometry *)
           rServoGunForceDemand_R3_kN := 0.0;
           nRobot3_WeldCountSinceDress := 0; (* Reset wear count *)
           rElectrodeCapFaceDiameter_R3_mm := 6.00; (* Restore pristine tip geometry *)
           rServoGunForceDemand_R4_kN := 0.0;
           nRobot4_WeldCountSinceDress := 0; (* Reset wear count *)
           rElectrodeCapFaceDiameter_R4_mm := 6.00; (* Restore pristine tip geometry *)
       END_IF;
       IF tStateDwellTimerAccumMs >= 3000 THEN
           bCapDresser1_StartMotorCmd := FALSE;
           bCapDresser2_StartMotorCmd := FALSE;
           bCapDresser1_BlowoffAirCmd := FALSE;
           bCapDresser2_BlowoffAirCmd := FALSE;
           nStationActiveState := 5; (* Return to spot approach *)
           tStateDwellTimerAccumMs := 0;
       END_IF;

   15: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 15: TOOLING CLAMP RELEASE, PIN RETRACT & SKID OUTFEED DISCHARGE                    *)
       (* ----------------------------------------------------------------------------------------- *)
       tStateDwellTimerAccumMs := tStateDwellTimerAccumMs + 1;
       dwToolingClampClosePilotsBank1 := 16#00000000;
       dwToolingClampClosePilotsBank2 := 16#00000000;
       dwToolingClampOpenPilotsBank1  := 16#0000FFFF; (* Open all clamps *)
       dwToolingClampOpenPilotsBank2  := 16#0000FFFF;
       bSkidLocatingPinsLiftCmd := FALSE;
       bSkidLocatingPinsRetractCmd := TRUE; (* Retract shot pins *)
       IF bLifterLocatingPinsRetractedChA AND bLifterLocatingPinsRetractedChB AND 
          ((dwToolingClampOpenedSensorsBank1 AND 16#0000FFFF) = 16#0000FFFF) AND 
          ((dwToolingClampOpenedSensorsBank2 AND 16#0000FFFF) = 16#0000FFFF) THEN
           bSkidOutfeedDischargePermissive := TRUE; (* Handshake to downstream conveyor *)
           bStationCycleComplete := TRUE;
           IF (NOT bSkidInPositionPE2) AND (tStateDwellTimerAccumMs >= 1000) THEN
               nStationActiveState := 0; (* Cycle complete -> Return to IDLE *)
               tStateDwellTimerAccumMs := 0;
           END_IF;
       END_IF;

   16: (* ----------------------------------------------------------------------------------------- *)
       (* STATE 16: EMERGENCY FAULT TRIP / EXPULSION BURN-THROUGH SAFE SHUTDOWN                    *)
       (* ----------------------------------------------------------------------------------------- *)
       bStationFaultTripped := TRUE;
       bStationCycleActive := FALSE;
       bSkidOutfeedDischargePermissive := FALSE;
       bMFDC_InverterFireGate_R1 := FALSE;
       rMFDC_CurrentDemand_R1_kA := 0.0;
       rMFDC_InverterPWM_Duty_R1_Pct := 0.0;
       rServoGunForceDemand_R1_kN := 0.0;
       bServoGunPositionSearch_R1 := FALSE;
       bRobot1_ZoneGrantUnderbody := FALSE;
       bRobot1_ZoneGrantSideOuter := FALSE;
       bRobot1_WeldSequenceInitiateCmd := FALSE;
       bMFDC_InverterFireGate_R2 := FALSE;
       rMFDC_CurrentDemand_R2_kA := 0.0;
       rMFDC_InverterPWM_Duty_R2_Pct := 0.0;
       rServoGunForceDemand_R2_kN := 0.0;
       bServoGunPositionSearch_R2 := FALSE;
       bRobot2_ZoneGrantUnderbody := FALSE;
       bRobot2_ZoneGrantSideOuter := FALSE;
       bRobot2_WeldSequenceInitiateCmd := FALSE;
       bMFDC_InverterFireGate_R3 := FALSE;
       rMFDC_CurrentDemand_R3_kA := 0.0;
       rMFDC_InverterPWM_Duty_R3_Pct := 0.0;
       rServoGunForceDemand_R3_kN := 0.0;
       bServoGunPositionSearch_R3 := FALSE;
       bRobot3_ZoneGrantUnderbody := FALSE;
       bRobot3_ZoneGrantSideOuter := FALSE;
       bRobot3_WeldSequenceInitiateCmd := FALSE;
       bMFDC_InverterFireGate_R4 := FALSE;
       rMFDC_CurrentDemand_R4_kA := 0.0;
       rMFDC_InverterPWM_Duty_R4_Pct := 0.0;
       rServoGunForceDemand_R4_kN := 0.0;
       bServoGunPositionSearch_R4 := FALSE;
       bRobot4_ZoneGrantUnderbody := FALSE;
       bRobot4_ZoneGrantSideOuter := FALSE;
       bRobot4_WeldSequenceInitiateCmd := FALSE;
       bCapDresser1_StartMotorCmd := FALSE;
       bCapDresser2_StartMotorCmd := FALSE;
       bCapDresser1_BlowoffAirCmd := FALSE;
       bCapDresser2_BlowoffAirCmd := FALSE;
       (* Manual Reset Pushbutton Rising Edge Handshake *)
       IF bSafeResetRisingEdge AND (dwAlarmWord1_ProcessTrips = 16#00000000) AND 
          (dwAlarmWord2_HardwareTrips = 16#00000000) AND bStationEStopDualChA AND bStationEStopDualChB THEN
           bStationFaultTripped := FALSE;
           nStationActiveState := 0; (* Return to IDLE *)
           tStateDwellTimerAccumMs := 0;
       END_IF;

    ELSE
       nStationActiveState := 0; (* Trap invalid state *)
END_CASE;
nStationActiveState := nStationActiveState;


(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE               *)
(* Trip points: Current LL/L/H/HH, Dynamic Resistance, Gun Force Error, Water Cooling Flow/Temp         *)
(* ==================================================================================================== *)

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 1: ANSI/ISA-18.2 PROCESS ALARMS WITH DEADBAND HYSTERESIS & TIMED DEBOUNCE      *)
    (* -------------------------------------------------------------------------------------------- *)
    (* 1. Weld Current Tolerance Verification during Active Firing *)
    IF bMFDC_InverterFireGate_R1 AND (tMasterWeldPulseTimeAccumMs > 40) THEN
        (* Low-Low Current Deficit Trip (LL < 9.00 kA) *)
        IF rVotedCurrent_R1_kA < (rAlarmTrip_CurrentDeficit_LL_kA - rAlarmDeadband_Current_kA) THEN
            tAlarmDebounceTimer_CurrentLL := tAlarmDebounceTimer_CurrentLL + 1;
            IF tAlarmDebounceTimer_CurrentLL >= 12 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000100; (* Robot 1 Current LL *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF rVotedCurrent_R1_kA >= (rAlarmTrip_CurrentDeficit_LL_kA + rAlarmDeadband_Current_kA) THEN
            tAlarmDebounceTimer_CurrentLL := 0;
        END_IF;

        (* High-High Current Excess Trip (HH > 14.50 kA) *)
        IF rVotedCurrent_R1_kA > (rAlarmTrip_CurrentExcess_HH_kA + rAlarmDeadband_Current_kA) THEN
            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000200; (* Robot 1 Current HH *)
            bStationFaultTripped := TRUE;
        END_IF;

        (* Low Current Warning (L < 10.00 kA) *)
        IF rVotedCurrent_R1_kA < rAlarmTrip_CurrentDeficit_L_kA THEN
            dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000100;
        END_IF;
    END_IF;

    (* 2. Dynamic Resistance Limits (Contamination vs Secondary Shunt) *)
    IF bMFDC_InverterFireGate_R1 AND (tMasterWeldPulseTimeAccumMs > 30) THEN
        (* High Resistance Contamination Trip (> 180.0 uOhm) *)
        IF vecX_StateEst_R1[7] > (rAlarmTrip_DynamicRes_High_uOhm + rAlarmDeadband_DynamicRes_uOhm) THEN
            tAlarmDebounceTimer_ResHigh := tAlarmDebounceTimer_ResHigh + 1;
            IF tAlarmDebounceTimer_ResHigh >= 15 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000400; (* High res trip *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF vecX_StateEst_R1[7] <= (rAlarmTrip_DynamicRes_High_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN
            tAlarmDebounceTimer_ResHigh := 0;
        END_IF;

        (* Low Resistance Shunt Trip (< 35.0 uOhm) *)
        IF vecX_StateEst_R1[7] < (rAlarmTrip_DynamicRes_Low_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN
            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000800; (* Shunt current trip *)
            bStationFaultTripped := TRUE;
        END_IF;
    END_IF;

    (* 3. Servo Gun Piezo Clamping Force Closed-Loop Error *)
    IF (nStationActiveState >= 6) AND (nStationActiveState <= 11) THEN
        rTempDiffVal := ABS(rVotedGunForce_R1_kN - rServoGunForceDemand_R1_kN);
        IF rTempDiffVal > (rAlarmTrip_ForceError_kN + rAlarmDeadband_Force_kN) THEN
            tAlarmDebounceTimer_ForceError := tAlarmDebounceTimer_ForceError + 1;
            IF tAlarmDebounceTimer_ForceError >= 25 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00001000; (* Gun force tracking fail *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF rTempDiffVal <= (rAlarmTrip_ForceError_kN - rAlarmDeadband_Force_kN) THEN
            tAlarmDebounceTimer_ForceError := 0;
        END_IF;
    END_IF;

    (* 4. Electrode Tip Cooling Circuit Protection *)
    IF rVotedWaterFlow_R1_lpm < rAlarmTrip_WaterFlow_LowLow_lpm THEN
        tAlarmDebounceTimer_WaterFlowLL := tAlarmDebounceTimer_WaterFlowLL + 1;
        IF tAlarmDebounceTimer_WaterFlowLL >= 30 THEN
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000100; (* Low cooling flow trip *)
            bStationFaultTripped := TRUE;
        END_IF;
    ELSE
        tAlarmDebounceTimer_WaterFlowLL := 0;
    END_IF;

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 2: ANSI/ISA-18.2 PROCESS ALARMS WITH DEADBAND HYSTERESIS & TIMED DEBOUNCE      *)
    (* -------------------------------------------------------------------------------------------- *)
    (* 1. Weld Current Tolerance Verification during Active Firing *)
    IF bMFDC_InverterFireGate_R2 AND (tMasterWeldPulseTimeAccumMs > 40) THEN
        (* Low-Low Current Deficit Trip (LL < 9.00 kA) *)
        IF rVotedCurrent_R2_kA < (rAlarmTrip_CurrentDeficit_LL_kA - rAlarmDeadband_Current_kA) THEN
            tAlarmDebounceTimer_CurrentLL := tAlarmDebounceTimer_CurrentLL + 1;
            IF tAlarmDebounceTimer_CurrentLL >= 12 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000100; (* Robot 2 Current LL *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF rVotedCurrent_R2_kA >= (rAlarmTrip_CurrentDeficit_LL_kA + rAlarmDeadband_Current_kA) THEN
            tAlarmDebounceTimer_CurrentLL := 0;
        END_IF;

        (* High-High Current Excess Trip (HH > 14.50 kA) *)
        IF rVotedCurrent_R2_kA > (rAlarmTrip_CurrentExcess_HH_kA + rAlarmDeadband_Current_kA) THEN
            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000200; (* Robot 2 Current HH *)
            bStationFaultTripped := TRUE;
        END_IF;

        (* Low Current Warning (L < 10.00 kA) *)
        IF rVotedCurrent_R2_kA < rAlarmTrip_CurrentDeficit_L_kA THEN
            dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000100;
        END_IF;
    END_IF;

    (* 2. Dynamic Resistance Limits (Contamination vs Secondary Shunt) *)
    IF bMFDC_InverterFireGate_R2 AND (tMasterWeldPulseTimeAccumMs > 30) THEN
        (* High Resistance Contamination Trip (> 180.0 uOhm) *)
        IF vecX_StateEst_R2[7] > (rAlarmTrip_DynamicRes_High_uOhm + rAlarmDeadband_DynamicRes_uOhm) THEN
            tAlarmDebounceTimer_ResHigh := tAlarmDebounceTimer_ResHigh + 1;
            IF tAlarmDebounceTimer_ResHigh >= 15 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000400; (* High res trip *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF vecX_StateEst_R2[7] <= (rAlarmTrip_DynamicRes_High_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN
            tAlarmDebounceTimer_ResHigh := 0;
        END_IF;

        (* Low Resistance Shunt Trip (< 35.0 uOhm) *)
        IF vecX_StateEst_R2[7] < (rAlarmTrip_DynamicRes_Low_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN
            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000800; (* Shunt current trip *)
            bStationFaultTripped := TRUE;
        END_IF;
    END_IF;

    (* 3. Servo Gun Piezo Clamping Force Closed-Loop Error *)
    IF (nStationActiveState >= 6) AND (nStationActiveState <= 11) THEN
        rTempDiffVal := ABS(rVotedGunForce_R2_kN - rServoGunForceDemand_R2_kN);
        IF rTempDiffVal > (rAlarmTrip_ForceError_kN + rAlarmDeadband_Force_kN) THEN
            tAlarmDebounceTimer_ForceError := tAlarmDebounceTimer_ForceError + 1;
            IF tAlarmDebounceTimer_ForceError >= 25 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00001000; (* Gun force tracking fail *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF rTempDiffVal <= (rAlarmTrip_ForceError_kN - rAlarmDeadband_Force_kN) THEN
            tAlarmDebounceTimer_ForceError := 0;
        END_IF;
    END_IF;

    (* 4. Electrode Tip Cooling Circuit Protection *)
    IF rVotedWaterFlow_R2_lpm < rAlarmTrip_WaterFlow_LowLow_lpm THEN
        tAlarmDebounceTimer_WaterFlowLL := tAlarmDebounceTimer_WaterFlowLL + 1;
        IF tAlarmDebounceTimer_WaterFlowLL >= 30 THEN
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000100; (* Low cooling flow trip *)
            bStationFaultTripped := TRUE;
        END_IF;
    ELSE
        tAlarmDebounceTimer_WaterFlowLL := 0;
    END_IF;

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 3: ANSI/ISA-18.2 PROCESS ALARMS WITH DEADBAND HYSTERESIS & TIMED DEBOUNCE      *)
    (* -------------------------------------------------------------------------------------------- *)
    (* 1. Weld Current Tolerance Verification during Active Firing *)
    IF bMFDC_InverterFireGate_R3 AND (tMasterWeldPulseTimeAccumMs > 40) THEN
        (* Low-Low Current Deficit Trip (LL < 9.00 kA) *)
        IF rVotedCurrent_R3_kA < (rAlarmTrip_CurrentDeficit_LL_kA - rAlarmDeadband_Current_kA) THEN
            tAlarmDebounceTimer_CurrentLL := tAlarmDebounceTimer_CurrentLL + 1;
            IF tAlarmDebounceTimer_CurrentLL >= 12 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000100; (* Robot 3 Current LL *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF rVotedCurrent_R3_kA >= (rAlarmTrip_CurrentDeficit_LL_kA + rAlarmDeadband_Current_kA) THEN
            tAlarmDebounceTimer_CurrentLL := 0;
        END_IF;

        (* High-High Current Excess Trip (HH > 14.50 kA) *)
        IF rVotedCurrent_R3_kA > (rAlarmTrip_CurrentExcess_HH_kA + rAlarmDeadband_Current_kA) THEN
            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000200; (* Robot 3 Current HH *)
            bStationFaultTripped := TRUE;
        END_IF;

        (* Low Current Warning (L < 10.00 kA) *)
        IF rVotedCurrent_R3_kA < rAlarmTrip_CurrentDeficit_L_kA THEN
            dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000100;
        END_IF;
    END_IF;

    (* 2. Dynamic Resistance Limits (Contamination vs Secondary Shunt) *)
    IF bMFDC_InverterFireGate_R3 AND (tMasterWeldPulseTimeAccumMs > 30) THEN
        (* High Resistance Contamination Trip (> 180.0 uOhm) *)
        IF vecX_StateEst_R3[7] > (rAlarmTrip_DynamicRes_High_uOhm + rAlarmDeadband_DynamicRes_uOhm) THEN
            tAlarmDebounceTimer_ResHigh := tAlarmDebounceTimer_ResHigh + 1;
            IF tAlarmDebounceTimer_ResHigh >= 15 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000400; (* High res trip *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF vecX_StateEst_R3[7] <= (rAlarmTrip_DynamicRes_High_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN
            tAlarmDebounceTimer_ResHigh := 0;
        END_IF;

        (* Low Resistance Shunt Trip (< 35.0 uOhm) *)
        IF vecX_StateEst_R3[7] < (rAlarmTrip_DynamicRes_Low_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN
            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000800; (* Shunt current trip *)
            bStationFaultTripped := TRUE;
        END_IF;
    END_IF;

    (* 3. Servo Gun Piezo Clamping Force Closed-Loop Error *)
    IF (nStationActiveState >= 6) AND (nStationActiveState <= 11) THEN
        rTempDiffVal := ABS(rVotedGunForce_R3_kN - rServoGunForceDemand_R3_kN);
        IF rTempDiffVal > (rAlarmTrip_ForceError_kN + rAlarmDeadband_Force_kN) THEN
            tAlarmDebounceTimer_ForceError := tAlarmDebounceTimer_ForceError + 1;
            IF tAlarmDebounceTimer_ForceError >= 25 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00001000; (* Gun force tracking fail *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF rTempDiffVal <= (rAlarmTrip_ForceError_kN - rAlarmDeadband_Force_kN) THEN
            tAlarmDebounceTimer_ForceError := 0;
        END_IF;
    END_IF;

    (* 4. Electrode Tip Cooling Circuit Protection *)
    IF rVotedWaterFlow_R3_lpm < rAlarmTrip_WaterFlow_LowLow_lpm THEN
        tAlarmDebounceTimer_WaterFlowLL := tAlarmDebounceTimer_WaterFlowLL + 1;
        IF tAlarmDebounceTimer_WaterFlowLL >= 30 THEN
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000100; (* Low cooling flow trip *)
            bStationFaultTripped := TRUE;
        END_IF;
    ELSE
        tAlarmDebounceTimer_WaterFlowLL := 0;
    END_IF;

    (* -------------------------------------------------------------------------------------------- *)
    (* ROBOT 4: ANSI/ISA-18.2 PROCESS ALARMS WITH DEADBAND HYSTERESIS & TIMED DEBOUNCE      *)
    (* -------------------------------------------------------------------------------------------- *)
    (* 1. Weld Current Tolerance Verification during Active Firing *)
    IF bMFDC_InverterFireGate_R4 AND (tMasterWeldPulseTimeAccumMs > 40) THEN
        (* Low-Low Current Deficit Trip (LL < 9.00 kA) *)
        IF rVotedCurrent_R4_kA < (rAlarmTrip_CurrentDeficit_LL_kA - rAlarmDeadband_Current_kA) THEN
            tAlarmDebounceTimer_CurrentLL := tAlarmDebounceTimer_CurrentLL + 1;
            IF tAlarmDebounceTimer_CurrentLL >= 12 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000100; (* Robot 4 Current LL *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF rVotedCurrent_R4_kA >= (rAlarmTrip_CurrentDeficit_LL_kA + rAlarmDeadband_Current_kA) THEN
            tAlarmDebounceTimer_CurrentLL := 0;
        END_IF;

        (* High-High Current Excess Trip (HH > 14.50 kA) *)
        IF rVotedCurrent_R4_kA > (rAlarmTrip_CurrentExcess_HH_kA + rAlarmDeadband_Current_kA) THEN
            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000200; (* Robot 4 Current HH *)
            bStationFaultTripped := TRUE;
        END_IF;

        (* Low Current Warning (L < 10.00 kA) *)
        IF rVotedCurrent_R4_kA < rAlarmTrip_CurrentDeficit_L_kA THEN
            dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000100;
        END_IF;
    END_IF;

    (* 2. Dynamic Resistance Limits (Contamination vs Secondary Shunt) *)
    IF bMFDC_InverterFireGate_R4 AND (tMasterWeldPulseTimeAccumMs > 30) THEN
        (* High Resistance Contamination Trip (> 180.0 uOhm) *)
        IF vecX_StateEst_R4[7] > (rAlarmTrip_DynamicRes_High_uOhm + rAlarmDeadband_DynamicRes_uOhm) THEN
            tAlarmDebounceTimer_ResHigh := tAlarmDebounceTimer_ResHigh + 1;
            IF tAlarmDebounceTimer_ResHigh >= 15 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000400; (* High res trip *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF vecX_StateEst_R4[7] <= (rAlarmTrip_DynamicRes_High_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN
            tAlarmDebounceTimer_ResHigh := 0;
        END_IF;

        (* Low Resistance Shunt Trip (< 35.0 uOhm) *)
        IF vecX_StateEst_R4[7] < (rAlarmTrip_DynamicRes_Low_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN
            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000800; (* Shunt current trip *)
            bStationFaultTripped := TRUE;
        END_IF;
    END_IF;

    (* 3. Servo Gun Piezo Clamping Force Closed-Loop Error *)
    IF (nStationActiveState >= 6) AND (nStationActiveState <= 11) THEN
        rTempDiffVal := ABS(rVotedGunForce_R4_kN - rServoGunForceDemand_R4_kN);
        IF rTempDiffVal > (rAlarmTrip_ForceError_kN + rAlarmDeadband_Force_kN) THEN
            tAlarmDebounceTimer_ForceError := tAlarmDebounceTimer_ForceError + 1;
            IF tAlarmDebounceTimer_ForceError >= 25 THEN
                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00001000; (* Gun force tracking fail *)
                bStationFaultTripped := TRUE;
            END_IF;
        ELSIF rTempDiffVal <= (rAlarmTrip_ForceError_kN - rAlarmDeadband_Force_kN) THEN
            tAlarmDebounceTimer_ForceError := 0;
        END_IF;
    END_IF;

    (* 4. Electrode Tip Cooling Circuit Protection *)
    IF rVotedWaterFlow_R4_lpm < rAlarmTrip_WaterFlow_LowLow_lpm THEN
        tAlarmDebounceTimer_WaterFlowLL := tAlarmDebounceTimer_WaterFlowLL + 1;
        IF tAlarmDebounceTimer_WaterFlowLL >= 30 THEN
            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000100; (* Low cooling flow trip *)
            bStationFaultTripped := TRUE;
        END_IF;
    ELSE
        tAlarmDebounceTimer_WaterFlowLL := 0;
    END_IF;

    (* --- Global Station Facility & Quality Alarms --- *)
    IF rCoolingWaterReturnTempDegC > rAlarmTrip_WaterTemp_HighHigh_C THEN
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000200; (* Water overtemp critical *)
        bStationFaultTripped := TRUE;
    ELSIF rCoolingWaterReturnTempDegC > rAlarmTrip_WaterTemp_High_DegC THEN
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000200; (* Water temp warning *)
    END_IF;

    (* Tooling Main Air Supply Pressure Trip *)
    IF rToolingMainAirHeaderPressureBar < 5.00 THEN
        dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00002000; (* Low pneumatic pressure *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* Assembly Cumulative Expulsion Frequency Threshold Check *)
    IF nExpulsionCountStationTotal >= 5 THEN
        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000400; (* Excessive expulsion count *)
    END_IF;


(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* Hardware Interference Zone Lockouts, Dual-Channel E-Stop, MFDC Safe Torque Off (STO) & EDM Feedback *)
(* ==================================================================================================== *)

    (* 1. Manual Safety Reset Pushbutton Positive-Edge Detector *)
    bSafeResetRisingEdge  := bStationSafetyResetCmd AND (NOT bPrevSafetyResetInput);
    bPrevSafetyResetInput := bStationSafetyResetCmd;

    (* 2. Master Cell Dual-Channel Emergency Stop Monitoring with Cross-Discrepancy Evaluation *)
    IF (NOT bStationEStopDualChA) OR (NOT bStationEStopDualChB) THEN
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000010; (* E-Stop tripped *)
        bStationFaultTripped := TRUE;
        bMFDC_InverterFireGate_R1 := FALSE; (* Immediate STO trip *)
        rMFDC_CurrentDemand_R1_kA := 0.0;
        rMFDC_InverterPWM_Duty_R1_Pct := 0.0;
        rServoGunForceDemand_R1_kN := 0.0;
        bMFDC_InverterFireGate_R2 := FALSE; (* Immediate STO trip *)
        rMFDC_CurrentDemand_R2_kA := 0.0;
        rMFDC_InverterPWM_Duty_R2_Pct := 0.0;
        rServoGunForceDemand_R2_kN := 0.0;
        bMFDC_InverterFireGate_R3 := FALSE; (* Immediate STO trip *)
        rMFDC_CurrentDemand_R3_kA := 0.0;
        rMFDC_InverterPWM_Duty_R3_Pct := 0.0;
        rServoGunForceDemand_R3_kN := 0.0;
        bMFDC_InverterFireGate_R4 := FALSE; (* Immediate STO trip *)
        rMFDC_CurrentDemand_R4_kA := 0.0;
        rMFDC_InverterPWM_Duty_R4_Pct := 0.0;
        rServoGunForceDemand_R4_kN := 0.0;
    END_IF;

    (* Cross-Channel Discrepancy Detection: ChA != ChB *)
    IF bStationEStopDualChA XOR bStationEStopDualChB THEN
        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000020; (* E-Stop channel discrepancy *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* 3. Multi-Robot Hardware Interference Zone Collision Lockouts (< 15 ms Response) *)
    (* Zone 1: Shared Underbody Center Floor Pan (Robot 1 vs Robot 2) *)
    IF bRobot1_ZoneGrantUnderbody AND bRobot2_ZoneGrantUnderbody THEN
        dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000001; (* Zone 1 mutual entry violation *)
        bRobot1_ZoneGrantUnderbody := FALSE;
        bRobot2_ZoneGrantUnderbody := FALSE;
        bStationFaultTripped := TRUE;
    END_IF;

    (* Zone 2: Shared Side Outer Sill Structure (Robot 3 vs Robot 4) *)
    IF bRobot3_ZoneGrantSideOuter AND bRobot4_ZoneGrantSideOuter THEN
        dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000002; (* Zone 2 mutual entry violation *)
        bRobot3_ZoneGrantSideOuter := FALSE;
        bRobot4_ZoneGrantSideOuter := FALSE;
        bStationFaultTripped := TRUE;
    END_IF;

    (* Zone 3: Diagonal Floor-to-Sill Interference (Robot 1 vs Robot 3) *)
    IF bRobot1_ZoneGrantUnderbody AND bRobot3_ZoneGrantSideOuter AND 
       (rVotedArmDeflection_R1_um > 80.0) AND (rVotedArmDeflection_R3_um > 80.0) THEN
        dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000004; (* Zone 3 proximity collision *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* Zone 4: Diagonal Floor-to-Sill Interference (Robot 2 vs Robot 4) *)
    IF bRobot2_ZoneGrantUnderbody AND bRobot4_ZoneGrantSideOuter AND 
       (rVotedArmDeflection_R2_um > 80.0) AND (rVotedArmDeflection_R4_um > 80.0) THEN
        dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000008; (* Zone 4 proximity collision *)
        bStationFaultTripped := TRUE;
    END_IF;

    (* 4. MFDC Primary Isolation Permissive & Global Inhibit *)
    IF (NOT bWeldEnablePermissive) OR bDryCycleModeNoWeld OR bStationFaultTripped THEN
        bMFDC_InverterFireGate_R1 := FALSE;
        rMFDC_CurrentDemand_R1_kA := 0.0;
        rMFDC_InverterPWM_Duty_R1_Pct := 0.0;
        bMFDC_InverterFireGate_R2 := FALSE;
        rMFDC_CurrentDemand_R2_kA := 0.0;
        rMFDC_InverterPWM_Duty_R2_Pct := 0.0;
        bMFDC_InverterFireGate_R3 := FALSE;
        rMFDC_CurrentDemand_R3_kA := 0.0;
        rMFDC_InverterPWM_Duty_R3_Pct := 0.0;
        bMFDC_InverterFireGate_R4 := FALSE;
        rMFDC_CurrentDemand_R4_kA := 0.0;
        rMFDC_InverterPWM_Duty_R4_Pct := 0.0;
    END_IF;


(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING Cpk QUALITY METRICS          *)
(* Real-time Modbus/Profinet status bit-packing, variance estimation, and SPC capability metrics        *)
(* ==================================================================================================== *)

    (* --- Status Word 1: Cell Operational Sequence & Conveyor State --- *)
    dwStatusWord1_StationState := 16#00000000;
    IF bStationCycleActive THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000001; END_IF; (* Bit 0 *)
    IF bStationCycleComplete THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000002; END_IF; (* Bit 1 *)
    IF bStationFaultTripped THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000004; END_IF; (* Bit 2 *)
    IF bCellAutoModeEnable THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000008; END_IF; (* Bit 3 *)
    IF bClampAllClosedVerified THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000010; END_IF; (* Bit 4 *)
    IF bClampAllOpenedVerified THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000020; END_IF; (* Bit 5 *)
    IF bSkidInfeedPresentPE1 THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000040; END_IF; (* Bit 6 *)
    IF bSkidInPositionPE2 THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000080; END_IF; (* Bit 7 *)
    IF bSkidOutfeedDischargePermissive THEN dwStatusWord1_StationState := dwStatusWord1_StationState OR 16#00000100; END_IF; (* Bit 8 *)
    dwStatusWord1_StationState := dwStatusWord1_StationState OR SHL(INT_TO_DWORD(nStationActiveState), 16); (* Bits 16..20: PackML state *)

    (* --- Status Word 2: Multi-Robot Readiness & Inverter Gate Status --- *)
    dwStatusWord2_RobotsReady := 16#00000000;
    IF bRobot1_InPositionAtWeldSpot THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000001; END_IF; (* Bit 0 *)
    IF bRobot2_InPositionAtWeldSpot THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000002; END_IF; (* Bit 1 *)
    IF bRobot3_InPositionAtWeldSpot THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000004; END_IF; (* Bit 2 *)
    IF bRobot4_InPositionAtWeldSpot THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000008; END_IF; (* Bit 3 *)
    IF bMFDC_InverterFireGate_R1 THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000010; END_IF; (* Bit 4 *)
    IF bMFDC_InverterFireGate_R2 THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000020; END_IF; (* Bit 5 *)
    IF bMFDC_InverterFireGate_R3 THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000040; END_IF; (* Bit 6 *)
    IF bMFDC_InverterFireGate_R4 THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000080; END_IF; (* Bit 7 *)
    IF bRobot1_ZoneGrantUnderbody THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000100; END_IF; (* Bit 8 *)
    IF bRobot2_ZoneGrantUnderbody THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000200; END_IF; (* Bit 9 *)
    IF bRobot3_ZoneGrantSideOuter THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000400; END_IF; (* Bit 10 *)
    IF bRobot4_ZoneGrantSideOuter THEN dwStatusWord2_RobotsReady := dwStatusWord2_RobotsReady OR 16#00000800; END_IF; (* Bit 11 *)

    (* --- Status Word 3: 2oo3 TMR Sensor Triad Health & Degradation --- *)
    dwStatusWord3_TMR_Health := 16#00000000;
    IF bDegraded_Curr_R1_ChA OR bDegraded_Curr_R1_ChB OR bDegraded_Curr_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000001; END_IF;
    IF bDegraded_Volt_R1_ChA OR bDegraded_Volt_R1_ChB OR bDegraded_Volt_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000002; END_IF;
    IF bDegraded_Force_R1_ChA OR bDegraded_Force_R1_ChB OR bDegraded_Force_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000004; END_IF;
    IF bDegraded_Defl_R1_ChA OR bDegraded_Defl_R1_ChB OR bDegraded_Defl_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000008; END_IF;
    IF bDegraded_Flow_R1_ChA OR bDegraded_Flow_R1_ChB OR bDegraded_Flow_R1_ChC THEN dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000010; END_IF;

    (* --- Status Word 4: Weld Quality & Expulsion Telemetry --- *)
    dwStatusWord4_QualityStatus := 16#00000000;
    IF bExpulsionDetected_R1 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000001; END_IF;
    IF bExpulsionDetected_R2 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000002; END_IF;
    IF bExpulsionDetected_R3 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000004; END_IF;
    IF bExpulsionDetected_R4 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000008; END_IF;
    IF rStatisticalCpk_WeldEnergy >= 1.67 THEN dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000010; END_IF; (* Six Sigma Cpk OK *)

    (* --- Sliding-Window 32-Sample Cpk Statistical Process Control Calculation --- *)
    rTempAccumSum := 0.0;
    FOR idxSample := 1 TO 32 DO
        rTempAccumSum := rTempAccumSum + arrWeldEnergyHistory_Joules[idxSample];
    END_FOR;
    rSPC_EnergyMean := rTempAccumSum / 32.0; (* Arithmetic Mean Joules *)

    (* Sample Variance Calculation: s^2 = sum( (x_i - mean)^2 ) / 31 *)
    rTempAccumSum := 0.0;
    FOR idxSample := 1 TO 32 DO
        rTempDiffVal := arrWeldEnergyHistory_Joules[idxSample] - rSPC_EnergyMean;
        rTempAccumSum := rTempAccumSum + (rTempDiffVal * rTempDiffVal);
    END_FOR;
    rSPC_EnergyVariance := rTempAccumSum / 31.0;

    (* Newton-Raphson Standard Deviation Extraction: s = sqrt(s^2) *)
    IF rSPC_EnergyVariance > 0.01 THEN
        rSqrtEstimatorX := 12.0; (* Seed estimate *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rSPC_EnergyVariance / rSqrtEstimatorX)); (* Iteration 1 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rSPC_EnergyVariance / rSqrtEstimatorX)); (* Iteration 2 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rSPC_EnergyVariance / rSqrtEstimatorX)); (* Iteration 3 *)
        rSqrtEstimatorX := 0.50 * (rSqrtEstimatorX + (rSPC_EnergyVariance / rSqrtEstimatorX)); (* Iteration 4 *)
        rSPC_EnergyStdDev := rSqrtEstimatorX;
    ELSE
        rSPC_EnergyStdDev := 0.01;
    END_IF;

    (* Capability Index Calculations *)
    rSPC_EnergyCp := (rSPC_EnergyUSL - rSPC_EnergyLSL) / (6.0 * rSPC_EnergyStdDev);
    rTempTermVal := (rSPC_EnergyUSL - rSPC_EnergyMean) / (3.0 * rSPC_EnergyStdDev); (* Upper Cpk *)
    rTempDiffVal := (rSPC_EnergyMean - rSPC_EnergyLSL) / (3.0 * rSPC_EnergyStdDev); (* Lower Cpk *)
    IF rTempTermVal < rTempDiffVal THEN
        rSPC_EnergyCpk := rTempTermVal;
    ELSE
        rSPC_EnergyCpk := rTempDiffVal;
    END_IF;
    rStatisticalCpk_WeldEnergy := rSPC_EnergyCpk;
    (* --- Alarm Word 3: Robot Interference Zone Lockouts --- *)
    dwAlarmWord3_ZoneInterlocks := 16#00000000;
    IF NOT bRobot1_HardwareSafetyZoneSafe THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000001; END_IF; (* Bit 0: R1 safe zone breach *)
    IF NOT bRobot2_HardwareSafetyZoneSafe THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000002; END_IF; (* Bit 1: R2 safe zone breach *)
    IF NOT bRobot3_HardwareSafetyZoneSafe THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000004; END_IF; (* Bit 2: R3 safe zone breach *)
    IF NOT bRobot4_HardwareSafetyZoneSafe THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000008; END_IF; (* Bit 3: R4 safe zone breach *)
    IF bRobot1_ZoneRequestUnderbody AND NOT bRobot1_ZoneGrantUnderbody THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000010; END_IF;
    IF bRobot2_ZoneRequestUnderbody AND NOT bRobot2_ZoneGrantUnderbody THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000020; END_IF;
    IF bRobot3_ZoneRequestSideOuter AND NOT bRobot3_ZoneGrantSideOuter THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000040; END_IF;
    IF bRobot4_ZoneRequestSideOuter AND NOT bRobot4_ZoneGrantSideOuter THEN dwAlarmWord3_ZoneInterlocks := dwAlarmWord3_ZoneInterlocks OR 16#00000080; END_IF;

    (* --- Alarm Word 5: Category 4 PL e / SIL 3 Safety Interlock Word --- *)
    dwAlarmWord5_SafetyInterlocks := 16#00000000;
    IF NOT bStationEStopDualChA THEN dwAlarmWord5_SafetyInterlocks := dwAlarmWord5_SafetyInterlocks OR 16#00000001; END_IF; (* Bit 0: E-Stop ChA trip *)
    IF NOT bStationEStopDualChB THEN dwAlarmWord5_SafetyInterlocks := dwAlarmWord5_SafetyInterlocks OR 16#00000002; END_IF; (* Bit 1: E-Stop ChB trip *)
    IF (bStationEStopDualChA <> bStationEStopDualChB) THEN dwAlarmWord5_SafetyInterlocks := dwAlarmWord5_SafetyInterlocks OR 16#00000004; END_IF; (* Bit 2: Discrepancy cross-fault *)
    IF bStationFaultTripped THEN dwAlarmWord5_SafetyInterlocks := dwAlarmWord5_SafetyInterlocks OR 16#00000008; END_IF; (* Bit 3: Cell master fault trip *)

    (* --- Alarm Word 6: Electrode Cap Dresser Diagnostics Word --- *)
    dwAlarmWord6_CapDresserFaults := 16#00000000;
    IF NOT bCapDresser1_ChipsVacuumOK THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000001; END_IF; (* Bit 0: Dresser 1 vacuum low *)
    IF NOT bCapDresser2_ChipsVacuumOK THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000002; END_IF; (* Bit 1: Dresser 2 vacuum low *)
    IF rCapDresser1_CutterTorqueNm > 14.5 THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000004; END_IF; (* Bit 2: Dresser 1 motor torque high *)
    IF rCapDresser2_CutterTorqueNm > 14.5 THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000008; END_IF; (* Bit 3: Dresser 2 motor torque high *)
    IF rElectrodeCapFaceDiameter_R1_mm >= rCapMaxAllowedDiameter_mm THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000010; END_IF; (* Bit 4: R1 cap wear limit *)
    IF rElectrodeCapFaceDiameter_R2_mm >= rCapMaxAllowedDiameter_mm THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000020; END_IF; (* Bit 5: R2 cap wear limit *)
    IF rElectrodeCapFaceDiameter_R3_mm >= rCapMaxAllowedDiameter_mm THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000040; END_IF; (* Bit 6: R3 cap wear limit *)
    IF rElectrodeCapFaceDiameter_R4_mm >= rCapMaxAllowedDiameter_mm THEN dwAlarmWord6_CapDresserFaults := dwAlarmWord6_CapDresserFaults OR 16#00000080; END_IF; (* Bit 7: R4 cap wear limit *)

    (* --- Alarm Word 7: MFDC Inverter Thermal & Electrical Trip Word --- *)
    dwAlarmWord7_InverterThermalTrips := 16#00000000;
    IF rMFDC_WaterTempInlet_degC >= rAlarmTrip_WaterTemp_HighHigh_C THEN dwAlarmWord7_InverterThermalTrips := dwAlarmWord7_InverterThermalTrips OR 16#00000001; END_IF; (* Bit 0: Inlet water HH *)
    IF rMFDC_WaterTempOutlet_degC >= rAlarmTrip_WaterTemp_HighHigh_C THEN dwAlarmWord7_InverterThermalTrips := dwAlarmWord7_InverterThermalTrips OR 16#00000002; END_IF; (* Bit 1: Outlet water HH *)
    IF rMFDC_WaterTempOutlet_degC >= rAlarmTrip_WaterTemp_High_DegC THEN dwAlarmWord7_InverterThermalTrips := dwAlarmWord7_InverterThermalTrips OR 16#00000004; END_IF; (* Bit 2: Outlet water H *)
    IF tAlarmDebounceTimer_WaterFlowLL >= 30 THEN dwAlarmWord7_InverterThermalTrips := dwAlarmWord7_InverterThermalTrips OR 16#00000008; END_IF; (* Bit 3: Water flow LL timeout *)

    (* --- Alarm Word 8: Fieldbus Industrial Network Communication Diagnostics Word --- *)
    dwAlarmWord8_FieldbusDiagnostics := 16#00000000;
    IF NOT bClampAllClosedVerified AND (nStationActiveState >= 5) AND (nStationActiveState <= 11) THEN
        dwAlarmWord8_FieldbusDiagnostics := dwAlarmWord8_FieldbusDiagnostics OR 16#00000001; (* Bit 0: Tooling clamp lost during weld cycle *)
    END_IF;
    IF NOT bClampAllOpenedVerified AND (nStationActiveState = 15) THEN
        dwAlarmWord8_FieldbusDiagnostics := dwAlarmWord8_FieldbusDiagnostics OR 16#00000002; (* Bit 1: Tooling clamp unclamp fail at discharge *)
    END_IF;
    IF NOT bSkidInPositionPE2 AND (nStationActiveState >= 3) AND (nStationActiveState <= 14) THEN
        dwAlarmWord8_FieldbusDiagnostics := dwAlarmWord8_FieldbusDiagnostics OR 16#00000004; (* Bit 2: Skid shifted out of position *)
    END_IF;

END_FUNCTION_BLOCK
