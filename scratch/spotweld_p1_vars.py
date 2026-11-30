#!/usr/bin/env python3
"""
scratch/spotweld/spotweld_p1_vars.py
Generates the Function Block declaration, extensive header documentation,
VAR_INPUT (60+ variables with bracketed SI units),
VAR_OUTPUT (55+ variables with bracketed SI units),
and comprehensive internal VAR declarations across all 4 cooperative robots.
"""

def generate_header_and_vars() -> str:
    lines = []
    
    # 1. Opening Declaration
    lines.append("FUNCTION_BLOCK FB_Automotive_BIW_MultiRobot_MFDC_SpotWelding_AdaptiveUIR")
    lines.append("(*")
    lines.append(" ====================================================================================================================")
    lines.append("  CYBER-PHYSICAL AUTOMATION ENGINE: AUTOMOTIVE BIW MULTI-ROBOT MFDC RESISTANCE SPOT WELDING")
    lines.append("  Domain: Automotive & Commercial Vehicles (Body-in-White BIW Floor Pan to Side Outer Assembly)")
    lines.append("  Architecture: 4 Cooperative 6-Axis Manipulators with Medium Frequency Direct Current (MFDC 1,000 Hz) Servo Inverter Guns")
    lines.append("  Core Control Technologies:")
    lines.append("    1. Dynamic Adaptive UIR (U-I-R) Dynamic Resistance Tracking & Real-Time Nugget Growth Observer")
    lines.append("    2. Ultra-Fast Expulsion Spatter Detection & Current Pinch-Off Response (< 2.0 ms)")
    lines.append("    3. Multi-Channel 2oo3 Triple Modular Redundancy (TMR) across 5 Sensor Triads with Bumpless Degradation")
    lines.append("    4. 8x8 Cyber-Physical Discrete State-Space Thermal-Electrical-Mechanical Plant Observer")
    lines.append("    5. Receding-Horizon Model Predictive Control (MPC, N=8) with Projected Gradient Descent & Slew Rate Clamping")
    lines.append("    6. Real-Time Dynamic Piezo Gun Force Closed-Loop Regulation (1.5 kN to 6.0 kN)")
    lines.append("    7. 32-Clamp Pneumatic Tooling Fixture Sequence Verification with Micro-Displacement Sensors")
    lines.append("    8. Automatic Dual-Head Pneumo-Electric Electrode Cap Dresser & Tip Wear Geometric Compensation")
    lines.append("    9. ISO 13849-1 Category 4 PL e Hardware Robot Interference Zone Lockout Interlocks (< 15 ms)")
    lines.append("   10. ANSI/ISA-18.2 Multi-Tier Process Alarms (HH, H, L, LL) with Debounce Hysteresis")
    lines.append("   11. 32-Bit Bit-Packed Industrial Telemetry Registers & Sliding-Window Cpk Statistical Process Control")
    lines.append(" ====================================================================================================================")
    lines.append("*)")
    lines.append("")
    
    # VAR_INPUT Block
    lines.append("VAR_INPUT")
    lines.append("    (* --- Cell Master Control & Supervisory Commands --- *)")
    lines.append("    bCellAutoModeEnable              : BOOL := FALSE;    (* Master station automatic cycle enable [bool] *)")
    lines.append("    bStationStartCycleCmd            : BOOL := FALSE;    (* Rising edge station cycle initiation command [bool] *)")
    lines.append("    bStationStopCycleCmd             : BOOL := FALSE;    (* Station controlled cycle stop command [bool] *)")
    lines.append("    bStationEStopDualChA             : BOOL := FALSE;    (* Master cell emergency stop circuit channel A [bool] *)")
    lines.append("    bStationEStopDualChB             : BOOL := FALSE;    (* Master cell emergency stop circuit channel B [bool] *)")
    lines.append("    bStationSafetyResetCmd           : BOOL := FALSE;    (* Master cell manual safety fault reset pushbutton [bool] *)")
    lines.append("    bWeldEnablePermissive            : BOOL := FALSE;    (* Global welding hardware inhibit permissive [bool] *)")
    lines.append("    bDryCycleModeNoWeld              : BOOL := FALSE;    (* Dry run simulation mode without firing inverter [bool] *)")
    lines.append("    nActivePartRecipeID              : INT  := 1;        (* Underbody floor pan variant recipe index (1..16) [index] *)")
    lines.append("    nTotalSpotsInAssembly            : INT  := 64;       (* Total scheduled spot welds in active subassembly [spots] *)")
    lines.append("")
    lines.append("    (* --- Skid Infeed / Outfeed Roller Bed Conveyor Sensors --- *)")
    lines.append("    bSkidInfeedPresentPE1            : BOOL := FALSE;    (* Optical photo-eye skid leading edge detection [bool] *)")
    lines.append("    bSkidInPositionPE2               : BOOL := FALSE;    (* Optical photo-eye skid locked position detection [bool] *)")
    lines.append("    bSkidOutfeedClearPE3             : BOOL := FALSE;    (* Optical photo-eye downstream exit station clear [bool] *)")
    lines.append("    bLifterLocatingPinsEngagedChA    : BOOL := FALSE;    (* Precision shot pin lifter engage proximity switch A [bool] *)")
    lines.append("    bLifterLocatingPinsEngagedChB    : BOOL := FALSE;    (* Precision shot pin lifter engage proximity switch B [bool] *)")
    lines.append("    bLifterLocatingPinsRetractedChA  : BOOL := FALSE;    (* Precision shot pin lifter retract proximity switch A [bool] *)")
    lines.append("    bLifterLocatingPinsRetractedChB  : BOOL := FALSE;    (* Precision shot pin lifter retract proximity switch B [bool] *)")
    lines.append("")
    lines.append("    (* --- Tooling Pneumatic Clamp Verification Banks (32 Clamp Units) --- *)")
    lines.append("    dwToolingClampClosedSensorsBank1 : DWORD := 16#00000000; (* Clamps 01 to 16 closed reed switch bitmask [bitmask] *)")
    lines.append("    dwToolingClampClosedSensorsBank2 : DWORD := 16#00000000; (* Clamps 17 to 32 closed reed switch bitmask [bitmask] *)")
    lines.append("    dwToolingClampOpenedSensorsBank1 : DWORD := 16#0000FFFF; (* Clamps 01 to 16 opened reed switch bitmask [bitmask] *)")
    lines.append("    dwToolingClampOpenedSensorsBank2 : DWORD := 16#0000FFFF; (* Clamps 17 to 32 opened reed switch bitmask [bitmask] *)")
    lines.append("    rToolingMainAirHeaderPressureBar : REAL  := 6.2;         (* Main tooling pneumatic manifold pressure [bar] *)")
    lines.append("")
    lines.append("    (* --- Multi-Robot Cooperative Hardware Zone Safe Interlocks --- *)")
    lines.append("    bRobot1_ZoneRequestUnderbody     : BOOL := FALSE;    (* Robot 1 request to enter shared underbody floor zone [bool] *)")
    lines.append("    bRobot2_ZoneRequestUnderbody     : BOOL := FALSE;    (* Robot 2 request to enter shared underbody floor zone [bool] *)")
    lines.append("    bRobot3_ZoneRequestSideOuter     : BOOL := FALSE;    (* Robot 3 request to enter shared side sill zone [bool] *)")
    lines.append("    bRobot4_ZoneRequestSideOuter     : BOOL := FALSE;    (* Robot 4 request to enter shared side sill zone [bool] *)")
    lines.append("    bRobot1_HardwareSafetyZoneSafe   : BOOL := FALSE;    (* Robot 1 hardware safety PLC zone clear input [bool] *)")
    lines.append("    bRobot2_HardwareSafetyZoneSafe   : BOOL := FALSE;    (* Robot 2 hardware safety PLC zone clear input [bool] *)")
    lines.append("    bRobot3_HardwareSafetyZoneSafe   : BOOL := FALSE;    (* Robot 3 hardware safety PLC zone clear input [bool] *)")
    lines.append("    bRobot4_HardwareSafetyZoneSafe   : BOOL := FALSE;    (* Robot 4 hardware safety PLC zone clear input [bool] *)")
    lines.append("    bRobot1_InPositionAtWeldSpot     : BOOL := FALSE;    (* Robot 1 6-axis manipulator at target spot waypoint [bool] *)")
    lines.append("    bRobot2_InPositionAtWeldSpot     : BOOL := FALSE;    (* Robot 2 6-axis manipulator at target spot waypoint [bool] *)")
    lines.append("    bRobot3_InPositionAtWeldSpot     : BOOL := FALSE;    (* Robot 3 6-axis manipulator at target spot waypoint [bool] *)")
    lines.append("    bRobot4_InPositionAtWeldSpot     : BOOL := FALSE;    (* Robot 4 6-axis manipulator at target spot waypoint [bool] *)")
    lines.append("")
    
    # 5 Triad inputs for R1..R4
    triads = [
        ("WeldCurrent", "kA", "MFDC secondary current sensor"),
        ("TipVoltage", "V", "electrode tip differential voltage"),
        ("GunForce", "kN", "servo gun piezoelectric force load cell"),
        ("ArmDeflection", "um", "gun mechanical deflection encoder"),
        ("WaterFlow", "lpm", "electrode cooling flow rate")
    ]
    for name, unit, desc in triads:
        lines.append(f"    (* --- 2oo3 TMR Sensor Triad: {name} [{unit}] for Robots 1..4 --- *)")
        for r_num in range(1, 5):
            for ch in ['ChA', 'ChB', 'ChC']:
                lines.append(f"    r{name}_R{r_num}_{unit}_{ch} : REAL := 0.0; (* Robot {r_num} {desc} {ch} [{unit}] *)")
        lines.append("")
        
    lines.append("    (* --- Cooling Water Supply Temperature & Supply Pressure --- *)")
    lines.append("    rCoolingWaterSupplyTempDegC      : REAL := 18.5;     (* Main chilled water supply header temperature [deg C] *)")
    lines.append("    rCoolingWaterReturnTempDegC      : REAL := 24.2;     (* Main chilled water return header temperature [deg C] *)")
    lines.append("    rCoolingWaterSupplyPressureBar   : REAL := 4.5;      (* Main chilled water supply header pressure [bar] *)")
    lines.append("")
    lines.append("    (* --- Automatic Electrode Tip Dresser Status Signals --- *)")
    lines.append("    bCapDresser1_MotorRunning        : BOOL := FALSE;    (* Cap dresser 1 dual-head cutter drive running [bool] *)")
    lines.append("    bCapDresser2_MotorRunning        : BOOL := FALSE;    (* Cap dresser 2 dual-head cutter drive running [bool] *)")
    lines.append("    rCapDresser1_CutterTorqueNm      : REAL := 0.0;      (* Cap dresser 1 cutting spindle dynamic torque [Nm] *)")
    lines.append("    rCapDresser2_CutterTorqueNm      : REAL := 0.0;      (* Cap dresser 2 cutting spindle dynamic torque [Nm] *)")
    lines.append("    bCapDresser1_ChipsVacuumOK       : BOOL := TRUE;     (* Cap dresser 1 swarf suction airflow switch OK [bool] *)")
    lines.append("    bCapDresser2_ChipsVacuumOK       : BOOL := TRUE;     (* Cap dresser 2 swarf suction airflow switch OK [bool] *)")
    lines.append("    nRobot1_WeldCountSinceDress      : INT  := 0;        (* Robot 1 completed spots since last tip dress [spots] *)")
    lines.append("    nRobot2_WeldCountSinceDress      : INT  := 0;        (* Robot 2 completed spots since last tip dress [spots] *)")
    lines.append("    nRobot3_WeldCountSinceDress      : INT  := 0;        (* Robot 3 completed spots since last tip dress [spots] *)")
    lines.append("    nRobot4_WeldCountSinceDress      : INT  := 0;        (* Robot 4 completed spots since last tip dress [spots] *)")
    lines.append("END_VAR")
    lines.append("")
    
    # VAR_OUTPUT Block
    lines.append("VAR_OUTPUT")
    lines.append("    (* --- Cell Master Execution & State Machine Status --- *)")
    lines.append("    bStationCycleActive              : BOOL := FALSE;    (* Station automatic welding sequence actively running [bool] *)")
    lines.append("    bStationCycleComplete            : BOOL := FALSE;    (* Station full assembly spot cycle successfully finished [bool] *)")
    lines.append("    bStationFaultTripped             : BOOL := FALSE;    (* Master station safety or quality fault latch active [bool] *)")
    lines.append("    nStationActiveState              : INT  := 0;        (* Active PackML state machine numerical index (0..16) [index] *)")
    for r_num in range(1, 5):
        lines.append(f"    nActiveSpotIndexRobot{r_num}           : INT  := 0;        (* Current spot weld index executed by Robot {r_num} (1..16) [index] *)")
    lines.append("")
    lines.append("    (* --- Skid & Tooling Fixture Actuator Solenoid Pilots --- *)")
    lines.append("    bSkidLocatingPinsLiftCmd         : BOOL := FALSE;    (* Solenoid pilot to raise precision locating shot pins [bool] *)")
    lines.append("    bSkidLocatingPinsRetractCmd      : BOOL := FALSE;    (* Solenoid pilot to lower shot pins for transfer [bool] *)")
    lines.append("    dwToolingClampClosePilotsBank1   : DWORD := 16#00000000; (* Solenoid valve pilots to close clamps 01..16 [bitmask] *)")
    lines.append("    dwToolingClampClosePilotsBank2   : DWORD := 16#00000000; (* Solenoid valve pilots to close clamps 17..32 [bitmask] *)")
    lines.append("    dwToolingClampOpenPilotsBank1    : DWORD := 16#0000FFFF; (* Solenoid valve pilots to open clamps 01..16 [bitmask] *)")
    lines.append("    dwToolingClampOpenPilotsBank2    : DWORD := 16#0000FFFF; (* Solenoid valve pilots to open clamps 17..32 [bitmask] *)")
    lines.append("    bSkidOutfeedDischargePermissive  : BOOL := FALSE;    (* Permissive handshake signal to downstream conveyor [bool] *)")
    lines.append("")
    lines.append("    (* --- Multi-Robot Interference Zone Safe Hardware Clearance Grants --- *)")
    lines.append("    bRobot1_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 1 underbody entry [bool] *)")
    lines.append("    bRobot2_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 2 underbody entry [bool] *)")
    lines.append("    bRobot3_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 3 side sill entry [bool] *)")
    lines.append("    bRobot4_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 4 side sill entry [bool] *)")
    for r_num in range(1, 5):
        lines.append(f"    bRobot{r_num}_WeldSequenceInitiateCmd  : BOOL := FALSE;    (* Handshake trigger pulse to Robot {r_num} controller [bool] *)")
    lines.append("")
    lines.append("    (* --- MFDC 1,000 Hz Inverter Primary Controller Actuator Demands --- *)")
    for r_num in range(1, 5):
        lines.append(f"    rMFDC_InverterPWM_Duty_R{r_num}_Pct    : REAL := 0.0;      (* Robot {r_num} MFDC inverter primary IGBT duty cycle [0.0..100.0 %] *)")
        lines.append(f"    rMFDC_CurrentDemand_R{r_num}_kA        : REAL := 0.0;      (* Robot {r_num} closed-loop target secondary weld current [kA] *)")
        lines.append(f"    bMFDC_InverterFireGate_R{r_num}        : BOOL := FALSE;    (* Robot {r_num} MFDC primary contactor / inverter gate enable [bool] *)")
    lines.append("")
    lines.append("    (* --- Servo Gun Electric Actuator Force Commands [kN] --- *)")
    for r_num in range(1, 5):
        lines.append(f"    rServoGunForceDemand_R{r_num}_kN       : REAL := 0.0;      (* Robot {r_num} dynamic servo gun tip clamping force target [kN] *)")
        lines.append(f"    bServoGunPositionSearch_R{r_num}       : BOOL := FALSE;    (* Robot {r_num} electric servo gun fast stroke approach command [bool] *)")
    lines.append("")
    lines.append("    (* --- Expulsion Spatter Detection & Ultra-Fast Pinch-Off Indicators --- *)")
    for r_num in range(1, 5):
        lines.append(f"    bExpulsionDetected_R{r_num}            : BOOL := FALSE;    (* Robot {r_num} sudden sheet interface expulsion spatter detected [bool] *)")
    lines.append("    nExpulsionCountStationTotal      : INT  := 0;        (* Total cumulative expulsion events in active assembly [events] *)")
    lines.append("")
    lines.append("    (* --- Automatic Electrode Tip Dresser Solenoid & Drive Commands --- *)")
    lines.append("    bCapDresser1_StartMotorCmd       : BOOL := FALSE;    (* Run command to Dresser 1 pneumatic/electric cutter spindle [bool] *)")
    lines.append("    bCapDresser2_StartMotorCmd       : BOOL := FALSE;    (* Run command to Dresser 2 pneumatic/electric cutter spindle [bool] *)")
    lines.append("    bCapDresser1_BlowoffAirCmd       : BOOL := FALSE;    (* Blast solenoid to clean copper chips from dresser 1 [bool] *)")
    lines.append("    bCapDresser2_BlowoffAirCmd       : BOOL := FALSE;    (* Blast solenoid to clean copper chips from dresser 2 [bool] *)")
    lines.append("")
    lines.append("    (* --- Industrial Telemetry Registers & Quality Metrics --- *)")
    lines.append("    dwStatusWord1_StationState       : DWORD := 16#00000000; (* 32-bit packed cell operational status register 1 [bitmask] *)")
    lines.append("    dwStatusWord2_RobotsReady        : DWORD := 16#00000000; (* 32-bit packed robots and tooling ready register 2 [bitmask] *)")
    lines.append("    dwStatusWord3_TMR_Health         : DWORD := 16#00000000; (* 32-bit packed sensor triad degradation register 3 [bitmask] *)")
    lines.append("    dwStatusWord4_QualityStatus      : DWORD := 16#00000000; (* 32-bit packed weld quality and expulsion register 4 [bitmask] *)")
    lines.append("    dwAlarmWord1_ProcessTrips        : DWORD := 16#00000000; (* 32-bit packed process critical trip alarm word 1 [bitmask] *)")
    lines.append("    dwAlarmWord2_HardwareTrips       : DWORD := 16#00000000; (* 32-bit packed hardware failure alarm word 2 [bitmask] *)")
    lines.append("    dwAlarmWord3_ZoneInterlocks      : DWORD := 16#00000000; (* 32-bit packed robot interference zone lockout word 3 [bitmask] *)")
    lines.append("    dwAlarmWord4_QualityWarnings     : DWORD := 16#00000000; (* 32-bit packed quality tolerance warning word 4 [bitmask] *)")
    lines.append("    (* --- Added Hardware Safe Interference Zone Grants --- *)")
    lines.append("    bRobot1_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 1 side outer entry [bool] *)")
    lines.append("    bRobot2_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 2 side outer entry [bool] *)")
    lines.append("    bRobot3_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 3 underbody entry [bool] *)")
    lines.append("    bRobot4_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 4 underbody entry [bool] *)")
    lines.append("    (* --- Additional 32-bit Telemetry and Diagnostic Alarm Words --- *)")
    lines.append("    dwAlarmWord5_SafetyInterlocks    : DWORD := 16#00000000; (* 32-bit packed safety interlock alarm word 5 [bitmask] *)")
    lines.append("    dwAlarmWord6_CapDresserFaults    : DWORD := 16#00000000; (* 32-bit packed electrode dresser alarm word 6 [bitmask] *)")
    lines.append("    dwAlarmWord7_InverterThermalTrips: DWORD := 16#00000000; (* 32-bit packed inverter thermal trip alarm word 7 [bitmask] *)")
    lines.append("    dwAlarmWord8_FieldbusDiagnostics : DWORD := 16#00000000; (* 32-bit packed fieldbus comm diagnostics alarm word 8 [bitmask] *)")
    for r_num in range(1, 5):
        lines.append(f"    rLastWeldEnergyJoules_R{r_num}         : REAL := 0.0;      (* Robot {r_num} Joulean heat energy dissipated in last nugget [J] *)")
        lines.append(f"    rLastWeldDynamicResPeak_uOhm_R{r_num}  : REAL := 0.0;      (* Robot {r_num} dynamic resistance peak value in last spot [uOhm] *)")
        lines.append(f"    rEstimatedNuggetDiameter_mm_R{r_num}   : REAL := 0.0;      (* Robot {r_num} state observer estimated molten nugget diameter [mm] *)")
    lines.append("    rStatisticalCpk_WeldEnergy       : REAL := 1.67;     (* Rolling 32-sample statistical process capability index Cpk [-] *)")
    lines.append("END_VAR")
    lines.append("")
    
    # Internal VAR Block
    lines.append("VAR")
    lines.append("    (* --- Initialization & Cycle Supervision Flags --- *)")
    lines.append("    bInitialized                     : BOOL := FALSE;    (* Cold-start matrix and recipe initialization complete [bool] *)")
    lines.append("    bFirstScanDone                   : BOOL := FALSE;    (* First PLC program scan cycle execution completed [bool] *)")
    lines.append("    nCycleStepPointer                : INT  := 0;        (* Current execution sub-step pointer inside state [index] *)")
    lines.append("    tStateDwellTimerAccumMs          : DINT := 0;        (* Millisecond accumulation timer for state dwell duration [ms] *)")
    lines.append("    tMasterWeldPulseTimeAccumMs      : DINT := 0;        (* Millisecond timer for active MFDC heating pulse length [ms] *)")
    lines.append("    tExpulsionPinchOffTimerMs        : DINT := 0;        (* Millisecond high-speed timer for expulsion current pinch-off [ms] *)")
    lines.append("")
    lines.append("    (* --- Discrete 8x8 State-Space Thermal-Electrical-Mechanical Model Matrices --- *)")
    lines.append("    (* State Vector: x = [T_nugget(C), T_cap(C), d_nugget(mm), s_disp(um), R_contact(uOhm), R_bulk(uOhm), R_dyn(uOhm), F_piezo(kN)]^T *)")
    lines.append("    (* Input Vector: u = [I_weld_squared(kA^2), F_servo_demand(kN)]^T *)")
    lines.append("    (* Output Vector: y = [U_tip(V), F_measured(kN), s_measured(um), R_dynamic(uOhm)]^T *)")
    lines.append("    matA_SS                          : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix 8x8 [-] *)")
    lines.append("    matB_SS                          : ARRAY[1..8, 1..2] OF REAL; (* Discrete input gain matrix 8x2 [-] *)")
    lines.append("    matC_SS                          : ARRAY[1..4, 1..8] OF REAL; (* Discrete output measurement matrix 4x8 [-] *)")
    lines.append("    matD_SS                          : ARRAY[1..4, 1..2] OF REAL; (* Discrete feedthrough matrix 4x2 [-] *)")
    lines.append("    matL_Kalman                      : ARRAY[1..8, 1..4] OF REAL; (* Luenberger / Kalman observer filter gain matrix 8x4 [-] *)")
    for r_num in range(1, 5):
        lines.append(f"    vecX_StateEst_R{r_num}                 : ARRAY[1..8] OF REAL;       (* Robot {r_num} estimated internal cyber-physical state vector *)")
    lines.append("    vecX_Pred                        : ARRAY[1..8] OF REAL;       (* Intermediate predicted state propagation vector *)")
    lines.append("    vecY_Pred                        : ARRAY[1..4] OF REAL;       (* Intermediate predicted output measurement vector *)")
    lines.append("    vecY_Meas                        : ARRAY[1..4] OF REAL;       (* Actual measured sensor triad output vector *)")
    lines.append("    vecInnovError                    : ARRAY[1..4] OF REAL;       (* Observer innovation measurement residual error vector *)")
    lines.append("")
    lines.append("    (* --- Model Predictive Control (MPC) Cost & Horizon Horizon N=8 Arrays --- *)")
    lines.append("    matQ_StateWeights                : ARRAY[1..8, 1..8] OF REAL; (* MPC quadratic state trajectory tracking penalties 8x8 *)")
    lines.append("    matR_InputWeights                : ARRAY[1..2, 1..2] OF REAL; (* MPC actuator energy quadratic penalties 2x2 *)")
    lines.append("    matP_TerminalWeights             : ARRAY[1..8, 1..8] OF REAL; (* MPC terminal state Riccati cost matrix 8x8 *)")
    lines.append("    arrMPC_StateTrajectory           : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward predicted state trajectory N=8 *)")
    lines.append("    arrMPC_ControlTrajectory         : ARRAY[0..7, 1..2] OF REAL; (* Control action sequence [I^2, F_servo] over horizon *)")
    lines.append("    arrMPC_CostateAdjoint            : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate vectors lambda_k over horizon *)")
    lines.append("    arrMPC_GradientU                 : ARRAY[0..7, 1..2] OF REAL; (* Cost functional gradient with respect to control input *)")
    lines.append("    arrReferenceTrajectory           : ARRAY[0..8, 1..8] OF REAL; (* Target reference trajectory states over prediction window *)")
    lines.append("")
    lines.append("    (* --- Dynamic Resistance UIR Master Template Profile (64-Sample Interpolation Curve) --- *)")
    lines.append("    arrMasterUIR_RefProfile_uOhm     : ARRAY[0..63] OF REAL;      (* Golden dynamic resistance curve R(t) in micro-ohms [uOhm] *)")
    lines.append("    arrMasterForce_RefProfile_kN     : ARRAY[0..63] OF REAL;      (* Golden dynamic servo gun force curve F(t) [kN] *)")
    for r_num in range(1, 5):
        lines.append(f"    arrCurrentWeldHistory_R{r_num}_uOhm    : ARRAY[0..63] OF REAL;      (* Robot {r_num} real-time logged dynamic resistance history [uOhm] *)")
    lines.append("    rDynamicResDeriv_dR_dt           : REAL := 0.0;               (* Dynamic resistance first time derivative dR/dt [uOhm/ms] *)")
    lines.append("    rDynamicResDeriv_d2R_dt2         : REAL := 0.0;               (* Dynamic resistance second derivative d2R/dt2 [uOhm/ms^2] *)")
    lines.append("    rPreviousDynamicRes_uOhm         : REAL := 0.0;               (* Resistance from prior millisecond scan [uOhm] *)")
    lines.append("    rPriorDeriv_dR_dt                : REAL := 0.0;               (* First derivative from prior millisecond scan [uOhm/ms] *)")
    lines.append("    rExpulsionThresholdDropRate      : REAL := -5.5;              (* Resistance collapse threshold rate for expulsion [uOhm/ms] *)")
    lines.append("")
    lines.append("    (* --- 2oo3 TMR Voting Logic Internal Registers & Discrepancy Timers for Robots 1..4 --- *)")
    
    # 5 triads declarations for all 4 robots
    triad_tags = [
        ("Curr", "Current", "kA", "rVotedCurrent"),
        ("Volt", "Voltage", "V", "rVotedTipVoltage"),
        ("Force", "Force", "kN", "rVotedGunForce"),
        ("Defl", "Deflection", "um", "rVotedArmDeflection"),
        ("Flow", "WaterFlow", "lpm", "rVotedWaterFlow")
    ]
    for tag, name, unit, voted_name in triad_tags:
        lines.append(f"    (* Triad: {name} [{unit}] *)")
        for r_num in range(1, 5):
            lines.append(f"    {voted_name}_R{r_num}_{unit} : REAL := 0.0; (* 2oo3 voted {name} for Robot {r_num} [{unit}] *)")
            lines.append(f"    bDegraded_{tag}_R{r_num}_ChA : BOOL := FALSE; (* Robot {r_num} {name} Ch A fault [bool] *)")
            lines.append(f"    bDegraded_{tag}_R{r_num}_ChB : BOOL := FALSE; (* Robot {r_num} {name} Ch B fault [bool] *)")
            lines.append(f"    bDegraded_{tag}_R{r_num}_ChC : BOOL := FALSE; (* Robot {r_num} {name} Ch C fault [bool] *)")
            lines.append(f"    tDiscrepancyTimer_{tag}_R{r_num}_AB : DINT := 0; (* Discrepancy timer A-B [ms] *)")
            lines.append(f"    tDiscrepancyTimer_{tag}_R{r_num}_BC : DINT := 0; (* Discrepancy timer B-C [ms] *)")
            lines.append(f"    tDiscrepancyTimer_{tag}_R{r_num}_CA : DINT := 0; (* Discrepancy timer C-A [ms] *)")
        lines.append("")
        
    lines.append("    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands & Timers --- *)")
    lines.append("    rAlarmTrip_CurrentDeficit_LL_kA  : REAL := 9.0;      (* Low-Low weld current trip limit [kA] *)")
    lines.append("    rAlarmTrip_CurrentDeficit_L_kA   : REAL := 10.0;     (* Low weld current warning limit [kA] *)")
    lines.append("    rAlarmTrip_CurrentExcess_H_kA    : REAL := 13.0;     (* High weld current warning limit [kA] *)")
    lines.append("    rAlarmTrip_CurrentExcess_HH_kA   : REAL := 14.5;     (* High-High weld current trip limit [kA] *)")
    lines.append("    rAlarmDeadband_Current_kA        : REAL := 0.25;     (* Hysteresis deadband for weld current alarms [kA] *)")
    lines.append("    rAlarmTrip_DynamicRes_High_uOhm  : REAL := 180.0;    (* High dynamic resistance trip threshold (contamination) [uOhm] *)")
    lines.append("    rAlarmTrip_DynamicRes_Low_uOhm   : REAL := 35.0;     (* Low dynamic resistance trip threshold (secondary shunt) [uOhm] *)")
    lines.append("    rAlarmDeadband_DynamicRes_uOhm   : REAL := 5.0;      (* Hysteresis deadband for dynamic resistance alarms [uOhm] *)")
    lines.append("    rAlarmTrip_ForceError_kN         : REAL := 0.85;     (* Servo gun force tracking tolerance error limit [kN] *)")
    lines.append("    rAlarmDeadband_Force_kN          : REAL := 0.08;     (* Hysteresis deadband for servo gun force alarms [kN] *)")
    lines.append("    rAlarmTrip_WaterTemp_High_DegC   : REAL := 38.0;     (* Cooling water temperature warning threshold [deg C] *)")
    lines.append("    rAlarmTrip_WaterTemp_HighHigh_C  : REAL := 45.0;     (* Cooling water temperature critical trip threshold [deg C] *)")
    lines.append("    rAlarmTrip_WaterFlow_Low_lpm     : REAL := 4.0;      (* Cooling water flow low warning threshold [l/min] *)")
    lines.append("    rAlarmTrip_WaterFlow_LowLow_lpm  : REAL := 2.5;      (* Cooling water flow critical trip threshold [l/min] *)")
    lines.append("    tAlarmDebounceTimer_CurrentLL    : DINT := 0;        (* Millisecond debounce accumulation timer for current LL [ms] *)")
    lines.append("    tAlarmDebounceTimer_ForceError   : DINT := 0;        (* Millisecond debounce accumulation timer for force error [ms] *)")
    lines.append("    tAlarmDebounceTimer_WaterFlowLL  : DINT := 0;        (* Millisecond debounce accumulation timer for water flow LL [ms] *)")
    lines.append("    tAlarmDebounceTimer_ResHigh      : DINT := 0;        (* Millisecond debounce accumulation timer for high resistance [ms] *)")
    lines.append("")
    lines.append("    (* --- Electrode Cap Wear & Dressing Life Model Registers --- *)")
    for r_num in range(1, 5):
        lines.append(f"    rElectrodeCapFaceDiameter_R{r_num}_mm  : REAL := 6.0;      (* Active cap contact face diameter for Robot {r_num} [mm] *)")
    lines.append("    rCapWearPerSpotCoefficient       : REAL := 0.0016;   (* Wear growth per spot weld [mm/spot] *)")
    lines.append("    rCapMaxAllowedDiameter_mm        : REAL := 8.5;      (* Maximum allowable cap diameter before mandatory dress [mm] *)")
    lines.append("    nDressIntervalScheduledSpots     : INT  := 150;      (* Automatic cap dresser call frequency [spots] *)")
    lines.append("")
    lines.append("    (* --- Sliding Window Cpk Statistical Process Control Registers (32 Samples) --- *)")
    lines.append("    arrWeldEnergyHistory_Joules      : ARRAY[1..32] OF REAL; (* FIFO buffer of last 32 spot weld energy readings [J] *)")
    lines.append("    arrDynamicResPeakHistory_uOhm    : ARRAY[1..32] OF REAL; (* FIFO buffer of last 32 dynamic resistance peak readings [uOhm] *)")
    lines.append("    nSPC_SampleIndex                 : INT  := 1;        (* Circular buffer rolling insertion index [1..32] *)")
    lines.append("    rSPC_EnergyMean                  : REAL := 2850.0;   (* Calculated arithmetic mean energy over buffer [J] *)")
    lines.append("    rSPC_EnergyVariance              : REAL := 120.0;    (* Calculated variance of weld energy [J^2] *)")
    lines.append("    rSPC_EnergyStdDev                : REAL := 10.95;    (* Calculated standard deviation of weld energy [J] *)")
    lines.append("    rSPC_EnergyUSL                   : REAL := 3300.0;   (* Upper specification limit for nugget energy [J] *)")
    lines.append("    rSPC_EnergyLSL                   : REAL := 2400.0;   (* Lower specification limit for nugget energy [J] *)")
    lines.append("    rSPC_EnergyCp                    : REAL := 1.82;     (* Process capability index Cp [-] *)")
    lines.append("    rSPC_EnergyCpk                   : REAL := 1.67;     (* Process capability index Cpk [-] *)")
    lines.append("")
    lines.append("    (* --- General Loop Counters & Temporary Math Registers --- *)")
    lines.append("    idxRow                           : INT  := 0;        (* Matrix row traversal index [index] *)")
    lines.append("    idxCol                           : INT  := 0;        (* Matrix column traversal index [index] *)")
    lines.append("    idxStep                          : INT  := 0;        (* MPC horizon step traversal index [index] *)")
    lines.append("    idxIter                          : INT  := 0;        (* Projected gradient descent iteration index [index] *)")
    lines.append("    idxClamp                         : INT  := 0;        (* Tooling clamp array traversal index [index] *)")
    lines.append("    idxSample                        : INT  := 0;        (* Statistical array circular buffer traversal index [index] *)")
    lines.append("    rTempAccumSum                    : REAL := 0.0;      (* Generic IEEE-754 floating point summation accumulator *)")
    lines.append("    rTempTermVal                     : REAL := 0.0;      (* Generic intermediate calculation scalar value *)")
    lines.append("    rTempDiffVal                     : REAL := 0.0;      (* Generic differential error register *)")
    lines.append("    rSqrtEstimatorX                  : REAL := 0.0;      (* Newton-Raphson square root iterative estimate *)")
    lines.append("    bClampAllClosedVerified          : BOOL := FALSE;    (* Evaluated status of all 32 clamps closed [bool] *)")
    lines.append("    bClampAllOpenedVerified          : BOOL := FALSE;    (* Evaluated status of all 32 clamps opened [bool] *)")
    lines.append("    bSafeResetRisingEdge             : BOOL := FALSE;    (* One-shot edge detect on safety reset button [bool] *)")
    lines.append("    bPrevSafetyResetInput            : BOOL := FALSE;    (* Previous PLC scan state of safety reset input [bool] *)")
    lines.append("END_VAR")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_header_and_vars()
    print(f"Generated VAR Block: {len(content):,} characters")

def generate_cold_start_init() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1B: CYBER-PHYSICAL MODEL MATRICES & DYNAMIC UIR REFERENCE PROFILE INITIALIZATION             *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("IF NOT bInitialized THEN")
    lines.append("    (* --- Discrete State-Space Transition Matrix matA_SS (8x8) [Sampling Time Ts = 1.0 ms] --- *)")
    lines.append("    (* State Vector x = [T_nugget, T_cap, d_nugget, s_disp, R_contact, R_bulk, R_dynamic, F_piezo]^T *)")
    
    # 8x8 matA_SS entries
    # Physical dynamics:
    # Row 1: T_nugget thermal accumulation: decay 0.985 (cooling into sheet/cap), coupling to T_cap 0.012, coupling to bulk res 0.045
    # Row 2: T_cap copper electrode tip thermal accumulation: decay 0.910 (intense water cooling), coupling to T_nugget 0.065
    # Row 3: d_nugget molten pool expansion: decay 0.998, driven by T_nugget (above melt) 0.0035, hindered by force -0.0012
    # Row 4: s_disp thermal expansion displacement: coupling to T_nugget 0.018, decay 0.965, force compliance -0.008
    # Row 5: R_contact interface contact resistance: rapid breakdown decay 0.820, force breakdown -0.055
    # Row 6: R_bulk solid/liquid steel resistance: temp coefficient coupling 0.075, decay 0.970
    # Row 7: R_dynamic total resistance: sum coupling from contact (0.45) and bulk (0.52), decay 0.990
    # Row 8: F_piezo dynamic force mechanical compliance: spring-damper decay 0.940, thermal expansion back-reaction 0.060
    
    a_values = [
        [0.9852, 0.0125, 0.0000, 0.0000, 0.0000, 0.0450, 0.0000, -0.0020], # Row 1: T_nugget
        [0.0650, 0.9100, 0.0000, 0.0000, 0.0000, 0.0085, 0.0000,  0.0000], # Row 2: T_cap
        [0.0035, 0.0000, 0.9980, 0.0000, 0.0000, 0.0000, 0.0000, -0.0012], # Row 3: d_nugget
        [0.0185, 0.0020, 0.0150, 0.9650, 0.0000, 0.0000, 0.0000, -0.0085], # Row 4: s_disp
        [0.0000, 0.0000, 0.0000, 0.0000, 0.8200, 0.0000, 0.0000, -0.0550], # Row 5: R_contact
        [0.0750, 0.0000, 0.0120, 0.0000, 0.0000, 0.9700, 0.0000,  0.0000], # Row 6: R_bulk
        [0.0000, 0.0000, 0.0000, 0.0000, 0.4500, 0.5200, 0.0200, -0.0150], # Row 7: R_dynamic
        [0.0000, 0.0000, 0.0000, 0.0600, 0.0000, 0.0000, 0.0000,  0.9400]  # Row 8: F_piezo
    ]
    
    for r in range(8):
        for c in range(8):
            val = a_values[r][c]
            lines.append(f"    matA_SS[{r+1}, {c+1}] := {val:.4f}; (* Row {r+1}, Col {c+1}: Transition element *)")
            
    lines.append("")
    lines.append("    (* --- Discrete Input Gain Matrix matB_SS (8x2) --- *)")
    lines.append("    (* Input u = [I_weld_squared (kA^2), F_servo_demand (kN)]^T *)")
    b_values = [
        [0.0850,  0.0000], # Row 1: T_nugget heating from I^2 * R
        [0.0150,  0.0000], # Row 2: T_cap heating from I^2 * R_tip
        [0.0042, -0.0015], # Row 3: d_nugget growth from Joulean heat vs mechanical squeeze
        [0.0080, -0.0120], # Row 4: s_disp thermal expansion vs servo mechanical squash
        [-0.0450, -0.0850],# Row 5: R_contact rapid collapse under current asperity melt and clamp force
        [0.0220,  0.0000], # Row 6: R_bulk positive resistance heating from current
        [0.0120, -0.0650], # Row 7: R_dynamic net response
        [0.0000,  0.0600]  # Row 8: F_piezo direct electric actuator servo force feed
    ]
    for r in range(8):
        for c in range(2):
            val = b_values[r][c]
            lines.append(f"    matB_SS[{r+1}, {c+1}] := {val:.4f}; (* Input gain state {r+1}, input {c+1} *)")

    lines.append("")
    lines.append("    (* --- Discrete Output Measurement Matrix matC_SS (4x8) --- *)")
    lines.append("    (* Output y = [U_tip (V), F_measured (kN), s_measured (um), R_dynamic (uOhm)]^T *)")
    c_values = [
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0115, 0.0000], # Output 1: U_tip proportional to R_dynamic * I_nom
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000], # Output 2: F_measured directly from F_piezo
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000], # Output 3: s_measured directly from s_disp
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000]  # Output 4: R_dynamic directly from R_dynamic state
    ]
    for r in range(4):
        for c in range(8):
            val = c_values[r][c]
            lines.append(f"    matC_SS[{r+1}, {c+1}] := {val:.4f}; (* Measurement map output {r+1}, state {c+1} *)")

    lines.append("")
    lines.append("    (* --- Discrete Feedthrough Matrix matD_SS (4x2) --- *)")
    d_values = [
        [0.0000, 0.0000],
        [0.0000, 0.0000],
        [0.0000, 0.0000],
        [0.0000, 0.0000]
    ]
    for r in range(4):
        for c in range(2):
            val = d_values[r][c]
            lines.append(f"    matD_SS[{r+1}, {c+1}] := {val:.4f}; (* Direct feedthrough {r+1}, {c+1} *)")

    lines.append("")
    lines.append("    (* --- Kalman / Luenberger Observer Filter Gain Matrix matL_Kalman (8x4) --- *)")
    l_values = [
        [0.1250, 0.0050, 0.0850, 0.1450], # State 1: T_nugget
        [0.0850, 0.0020, 0.0250, 0.0650], # State 2: T_cap
        [0.0150, 0.0080, 0.1100, 0.0350], # State 3: d_nugget
        [0.0050, 0.0120, 0.2500, 0.0200], # State 4: s_disp
        [0.0450, 0.0180, 0.0100, 0.3200], # State 5: R_contact
        [0.0650, 0.0100, 0.0150, 0.2800], # State 6: R_bulk
        [0.0800, 0.0150, 0.0200, 0.4500], # State 7: R_dynamic
        [0.0020, 0.3500, 0.0450, 0.0100]  # State 8: F_piezo
    ]
    for r in range(8):
        for c in range(4):
            val = l_values[r][c]
            lines.append(f"    matL_Kalman[{r+1}, {c+1}] := {val:.4f}; (* Observer correction gain state {r+1}, meas {c+1} *)")

    lines.append("")
    lines.append("    (* --- MPC State Weighting Matrix matQ_StateWeights (8x8) --- *)")
    for r in range(8):
        for c in range(8):
            if r == c:
                # Diagonal weights: penalize nugget temp error (5.0), cap temp (1.0), nugget diam (25.0), dynamic res (10.0), gun force (8.0)
                diag_w = [5.0, 1.0, 25.0, 4.0, 2.0, 3.0, 10.0, 8.0][r]
                lines.append(f"    matQ_StateWeights[{r+1}, {c+1}] := {diag_w:.2f}; (* Diagonal state tracking penalty x{r+1} *)")
            else:
                lines.append(f"    matQ_StateWeights[{r+1}, {c+1}] := 0.00; (* Off-diagonal decouple *)")

    lines.append("")
    lines.append("    (* --- MPC Actuator Effort Weighting Matrix matR_InputWeights (2x2) --- *)")
    lines.append("    matR_InputWeights[1, 1] := 0.15; (* Penalty on MFDC primary current slew rate / energy [kA^-2] *)")
    lines.append("    matR_InputWeights[1, 2] := 0.00; (* Cross-term decouple *)")
    lines.append("    matR_InputWeights[2, 1] := 0.00; (* Cross-term decouple *)")
    lines.append("    matR_InputWeights[2, 2] := 0.45; (* Penalty on servo gun electric actuator force slew [kN^-2] *)")

    lines.append("")
    lines.append("    (* --- MPC Terminal Cost Matrix matP_TerminalWeights (8x8, Riccati Algebraic Solution) --- *)")
    for r in range(8):
        for c in range(8):
            if r == c:
                diag_p = [12.5, 2.5, 65.0, 9.5, 4.0, 6.0, 28.0, 18.0][r]
                lines.append(f"    matP_TerminalWeights[{r+1}, {c+1}] := {diag_p:.2f}; (* Terminal cost Riccati weight x{r+1} *)")
            else:
                lines.append(f"    matP_TerminalWeights[{r+1}, {c+1}] := 0.00; (* Terminal off-diagonal decouple *)")

    lines.append("")
    lines.append("    (* --- Master Golden Dynamic Resistance Profile arrMasterUIR_RefProfile_uOhm (64 Points) --- *)")
    lines.append("    (* Stages: Cold contact breakdown (0..7), bulk heating peak (8..24), nugget melt drop (25..45), temper (46..55), hold (56..63) *)")
    
    # 64 points of dynamic resistance
    uir_profile = [
        # 0..7: Cold contact collapse: 145 down to 96 uOhm
        145.0, 138.5, 128.0, 118.5, 110.0, 103.5, 98.0, 95.5,
        # 8..24: Solid-state Joulean heating, positive temp coefficient dR/dT > 0: 96 up to 164 uOhm peak
        97.0, 101.5, 107.0, 113.5, 120.0, 127.5, 135.0, 142.5,
        149.0, 154.5, 159.0, 162.0, 164.0, 164.5, 163.5, 161.0, 157.0,
        # 25..45: Nugget nucleation & molten pool enlargement (dR/dt < 0): 157 down to 104 uOhm
        152.0, 146.5, 141.0, 136.0, 131.5, 127.0, 123.0, 119.5,
        116.5, 114.0, 112.0, 110.5, 109.0, 107.8, 106.8, 105.9,
        105.1, 104.5, 104.0, 103.6, 103.3,
        # 46..55: Post-heat temper pulse plateau: 105 to 110 uOhm
        104.0, 105.5, 107.0, 108.5, 109.5, 110.0, 109.5, 108.0, 106.0, 103.5,
        # 56..63: Hold solidification cooling phase: 100 down to 65 uOhm
        98.0, 92.5, 86.0, 80.0, 74.5, 70.0, 66.5, 64.0
    ]
    
    for idx, r_val in enumerate(uir_profile):
        lines.append(f"    arrMasterUIR_RefProfile_uOhm[{idx}] := {r_val:.1f}; (* Step {idx:02d}: Target UIR dynamic resistance [uOhm] *)")

    lines.append("")
    lines.append("    (* --- Master Golden Dynamic Servo Gun Force Profile arrMasterForce_RefProfile_kN (64 Points) --- *)")
    lines.append("    (* Stages: Squeeze pre-force (0..7), main weld expansion compensation (8..45), temper (46..55), hold forge (56..63) *)")
    force_profile = [
        # 0..7: Squeeze ramp from 3.2 to 4.2 kN
        3.20, 3.45, 3.70, 3.90, 4.05, 4.15, 4.20, 4.20,
        # 8..24: Main weld thermal expansion tracking: 4.20 rising to 4.65 kN
        4.22, 4.25, 4.30, 4.35, 4.40, 4.45, 4.50, 4.55,
        4.58, 4.61, 4.63, 4.65, 4.65, 4.64, 4.62, 4.60, 4.58,
        # 25..45: Molten pool expansion plateau & stabilization: 4.58 down to 4.45 kN
        4.55, 4.53, 4.50, 4.48, 4.46, 4.45, 4.45, 4.45,
        4.45, 4.45, 4.45, 4.45, 4.46, 4.47, 4.48, 4.49,
        4.50, 4.51, 4.52, 4.53, 4.54,
        # 46..55: Temper pulse force: 4.55 to 4.75 kN
        4.56, 4.58, 4.60, 4.65, 4.70, 4.72, 4.74, 4.75, 4.75, 4.75,
        # 56..63: Solidification forge force boost: 4.80 to 5.20 kN
        4.85, 4.95, 5.05, 5.15, 5.20, 5.20, 5.20, 5.20
    ]
    for idx, f_val in enumerate(force_profile):
        lines.append(f"    arrMasterForce_RefProfile_kN[{idx}] := {f_val:.2f}; (* Step {idx:02d}: Target servo gun clamping force [kN] *)")

    lines.append("")
    lines.append("    (* --- Sliding Window SPC Quality History Initial Buffers (32 Samples) --- *)")
    for s in range(1, 33):
        lines.append(f"    arrWeldEnergyHistory_Joules[{s}] := 2850.0; (* Seed sample {s:02d}: Nominal Joulean energy [J] *)")
        lines.append(f"    arrDynamicResPeakHistory_uOhm[{s}] := 164.5; (* Seed sample {s:02d}: Nominal dynamic peak resistance [uOhm] *)")

    lines.append("")
    lines.append("    (* --- Estimated Initial State Vectors for Robots 1 to 4 --- *)")
    for r_num in range(1, 5):
        lines.append(f"    vecX_StateEst_R{r_num}[1] := 25.0;  (* T_nugget initial room temperature [deg C] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[2] := 20.0;  (* T_cap initial electrode copper temperature [deg C] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[3] := 0.0;   (* d_nugget initial diameter [mm] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[4] := 0.0;   (* s_disp initial thermal expansion displacement [um] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[5] := 145.0; (* R_contact initial interface resistance [uOhm] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[6] := 65.0;  (* R_bulk initial solid sheet resistance [uOhm] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[7] := 145.0; (* R_dynamic initial composite resistance [uOhm] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[8] := 0.0;   (* F_piezo initial open gun force [kN] *)")

    lines.append("")
    lines.append("    bInitialized := TRUE; (* Initialization completed successfully *)")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_cold_start_init()
    print(f"Generated Cold-Start Init Block: {len(content):,} characters")
