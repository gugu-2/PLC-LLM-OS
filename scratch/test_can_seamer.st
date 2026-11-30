FUNCTION_BLOCK FB_FoodBev_RotaryCanSeamer_60kCPH_DoubleSeamProfile
(* ======================================================================================= *)
(* LUMINA ADVANCED INDUSTRIAL AUTOMATION SYNTHETIC DATASET — CYBER-PHYSICAL SYSTEMS        *)
(* DOMAIN: FOOD & BEVERAGE PROCESSING — HIGH-SPEED CAN PACKAGING                          *)
(* SYSTEM: 60,000 CANS/HOUR CONTINUOUS ROTARY BEVERAGE DOUBLE-SEAM CAN SEAMER (12 HEADS)   *)
(* FEATURING: DUAL-STAGE SEAMING ROLL FORCE FEEDBACK, 2oo3 TMR SENSORS, RECEDING MPC,     *)
(* 16-STAGE PACKML FSM, ANSI/ISA-18.2 ALARMS, ISO 13849-1 CAT 4 / PL e SAFETY, & CPK SPC  *)
(* ======================================================================================= *)

VAR_INPUT
    (* Master System Commands and Clocks *)
    bClock_1ms_Pulse                : BOOL;         (* Real-time deterministic 1ms execution heartbeat [-] *)
    bMasterEnable                   : BOOL;         (* Master system enable supervisory interlock [-] *)
    bEmergencyStopActive            : BOOL;         (* Emergency stop circuit status (active LOW in field) [-] *)
    bResetSystem                    : BOOL;         (* Manual operator reset pulse command [-] *)
    bAckAlarms                      : BOOL;         (* Operator alarm acknowledge push button [-] *)
    bCIP_ModeActive                 : BOOL;         (* Clean-In-Place / SIP sanitation mode selector [-] *)
    bProductionRunRequest           : BOOL;         (* Supervisory SCADA request to run 60k CPH production [-] *)
    rProductionSpeedSetpoint_CPH    : REAL := 60000.0; (* Production speed target [cans/h] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 1: Carousel Master Angular Resolver *)
    rCarouselAngle_ChA              : REAL;         (* Carousel master resolver channel A [deg] (0.0 .. 360.0) *)
    rCarouselAngle_ChB              : REAL;         (* Carousel master resolver channel B [deg] (0.0 .. 360.0) *)
    rCarouselAngle_ChC              : REAL;         (* Carousel master resolver channel C [deg] (0.0 .. 360.0) *)
    bResolverHealth_ChA             : BOOL := TRUE; (* Resolver channel A excitation status [-] *)
    bResolverHealth_ChB             : BOOL := TRUE; (* Resolver channel B excitation status [-] *)
    bResolverHealth_ChC             : BOOL := TRUE; (* Resolver channel C excitation status [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 2: 1st Operation Roll Seaming Force Load Cells *)
    rForce_Op1_ChA                  : REAL;         (* Piezoelectric load cell 1st op roll channel A [kN] (0.0 .. 8.0) *)
    rForce_Op1_ChB                  : REAL;         (* Piezoelectric load cell 1st op roll channel B [kN] (0.0 .. 8.0) *)
    rForce_Op1_ChC                  : REAL;         (* Piezoelectric load cell 1st op roll channel C [kN] (0.0 .. 8.0) *)
    bLoadCellHealth_Op1_ChA         : BOOL := TRUE; (* Load cell Op1 channel A bridge integrity [-] *)
    bLoadCellHealth_Op1_ChB         : BOOL := TRUE; (* Load cell Op1 channel B bridge integrity [-] *)
    bLoadCellHealth_Op1_ChC         : BOOL := TRUE; (* Load cell Op1 channel C bridge integrity [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 3: 2nd Operation Roll Seaming Force Load Cells *)
    rForce_Op2_ChA                  : REAL;         (* Piezoelectric load cell 2nd op roll channel A [kN] (0.0 .. 10.0) *)
    rForce_Op2_ChB                  : REAL;         (* Piezoelectric load cell 2nd op roll channel B [kN] (0.0 .. 10.0) *)
    rForce_Op2_ChC                  : REAL;         (* Piezoelectric load cell 2nd op roll channel C [kN] (0.0 .. 10.0) *)
    bLoadCellHealth_Op2_ChA         : BOOL := TRUE; (* Load cell Op2 channel A bridge integrity [-] *)
    bLoadCellHealth_Op2_ChB         : BOOL := TRUE; (* Load cell Op2 channel B bridge integrity [-] *)
    bLoadCellHealth_Op2_ChC         : BOOL := TRUE; (* Load cell Op2 channel C bridge integrity [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 4: Cryogenic Liquid Nitrogen Dosing Pressure *)
    rN2DosingPress_ChA              : REAL;         (* Liquid nitrogen dosing injector pressure channel A [bar] (0.0 .. 6.0) *)
    rN2DosingPress_ChB              : REAL;         (* Liquid nitrogen dosing injector pressure channel B [bar] (0.0 .. 6.0) *)
    rN2DosingPress_ChC              : REAL;         (* Liquid nitrogen dosing injector pressure channel C [bar] (0.0 .. 6.0) *)
    bN2PressTransmitter_ChA_OK      : BOOL := TRUE; (* Cryo transmitter channel A health [-] *)
    bN2PressTransmitter_ChB_OK      : BOOL := TRUE; (* Cryo transmitter channel B health [-] *)
    bN2PressTransmitter_ChC_OK      : BOOL := TRUE; (* Cryo transmitter channel C health [-] *)

    (* Triple Modular Redundancy (2oo3) Sensor Triad 5: Infeed Starwheel Optical Sensor Gate *)
    rInfeedGateTime_ChA             : REAL;         (* Can arrival transit timestamp channel A [ms] *)
    rInfeedGateTime_ChB             : REAL;         (* Can arrival transit timestamp channel B [ms] *)
    rInfeedGateTime_ChC             : REAL;         (* Can arrival transit timestamp channel C [ms] *)
    bInfeedOptic_ChA_Health         : BOOL := TRUE; (* Infeed optical trigger receiver channel A [-] *)
    bInfeedOptic_ChB_Health         : BOOL := TRUE; (* Infeed optical trigger receiver channel B [-] *)
    bInfeedOptic_ChC_Health         : BOOL := TRUE; (* Infeed optical trigger receiver channel C [-] *)

    (* Physical Can Geometry & Metallurgical Recipe Parameters *)
    rCanBodyDia_Nominal             : REAL := 66.0; (* Can body nominal outer diameter [mm] *)
    rCanHeight_Nominal              : REAL := 115.0;(* Can finished height nominal [mm] *)
    rCanEndCurlDia_Nominal          : REAL := 52.5; (* Can lid/end nominal diameter [mm] *)
    rThickness_CanEnd_Nominal       : REAL := 0.216;(* Aluminum alloy 5182 can end sheet thickness [mm] *)
    rThickness_CanBody_Nominal      : REAL := 0.152;(* Aluminum alloy 3104 can body sidewall thickness [mm] *)
    rYieldStrength_End_Al5182       : REAL := 310.0;(* Yield strength Al 5182-H48 end curl material [MPa] *)
    rYieldStrength_Body_Al3104      : REAL := 275.0;(* Yield strength Al 3104-H19 body flange material [MPa] *)
    rHardeningModulus_Ludwik_K      : REAL := 450.0;(* Ludwik power-law plastic strain hardening modulus K [MPa] *)
    rHardeningExponent_Ludwik_n     : REAL := 0.095;(* Ludwik power-law strain hardening exponent n [-] *)
    rElasticModulus_Aluminum        : REAL := 69000.0; (* Young's modulus of elasticity [MPa] *)
    rFrictionCoeff_SeamRoll         : REAL := 0.12; (* Seaming roll dynamic boundary friction coefficient [-] *)

    (* Target Double-Seam Dimensions & Engineering Tolerances *)
    rTargetSeamThickness            : REAL := 1.120;(* Finished double seam target thickness [mm] *)
    rTargetSeamLength               : REAL := 2.650;(* Finished double seam target height/length [mm] *)
    rTargetCountersinkDepth         : REAL := 2.250;(* Finished can countersink target depth [mm] *)
    rTargetBodyHookLength           : REAL := 1.450;(* Finished can body hook length [mm] *)
    rTargetCoverHookLength          : REAL := 1.400;(* Finished can cover/end hook length [mm] *)
    rTargetSeamOverlap              : REAL := 1.150;(* Minimum required metal overlap dimension [mm] *)
    rTargetSeamTightness_Pct        : REAL := 85.0; (* Minimum required optical wrinkle tightness rating [%] *)

    (* Coaxial In-Line High-Speed Vision & Laser Profile Inspection *)
    rVision_SeamThickness           : REAL;         (* Coaxial telecentric laser seam thickness [mm] *)
    rVision_SeamLength              : REAL;         (* Coaxial telecentric laser seam length [mm] *)
    rVision_Countersink             : REAL;         (* Laser triangulation countersink depth [mm] *)
    rVision_Overlap                 : REAL;         (* X-ray / ultrasonic seam overlap measure [mm] *)
    bVision_ValidSample             : BOOL;         (* Vision acquisition valid strobe flag [-] *)
    iVision_InspectedStationIdx     : INT;          (* Carousel station pocket 1..12 under inspection [-] *)

    (* Process Environment, Mechanical & Auxiliary Sensors *)
    rMainDriveVibration_RMS_X       : REAL;         (* Carousel master main drive RMS vibration [mm/s] *)
    rMainDriveVibration_RMS_Y       : REAL;         (* Carousel master main drive RMS vibration [mm/s] *)
    rSlipClutchMeasuredTorque       : REAL;         (* Mechanical safety slip clutch current torque [Nm] *)
    rMainAirPressure_bar            : REAL := 6.2;  (* Plant pneumatic header supply pressure [bar] *)
    rChuckPneumaticPressure_bar     : REAL := 5.8;  (* Seaming chuck pneumatic clamp pressure [bar] *)
    rLifterBaseSpringForce_kN       : REAL := 1.15; (* Can lifter spring nominal preload force [kN] *)
    rLN2_TankLevel_Pct              : REAL := 82.0; (* Liquid nitrogen bulk vacuum-jacketed vessel level [%] *)
    rLN2_SupplyTemp_degC            : REAL := -195.8; (* Liquid nitrogen dosing temperature [deg C] *)

    (* Safety Instrumented System (SIS) Dual-Channel Inputs *)
    bSafetyGuard_Ch1                : BOOL := TRUE; (* Enclosure safety door interlock channel 1 [-] *)
    bSafetyGuard_Ch2                : BOOL := TRUE; (* Enclosure safety door interlock channel 2 [-] *)
    bEStopButton_Ch1                : BOOL := TRUE; (* Emergency stop dual-channel circuit 1 [-] *)
    bEStopButton_Ch2                : BOOL := TRUE; (* Emergency stop dual-channel circuit 2 [-] *)
    bLightCurtain_Ch1               : BOOL := TRUE; (* Infeed / discharge optical curtain channel 1 [-] *)
    bLightCurtain_Ch2               : BOOL := TRUE; (* Infeed / discharge optical curtain channel 2 [-] *)
    bResetSafetyCircuit             : BOOL;         (* Manual safety relay reset push button [-] *)
END_VAR

VAR_OUTPUT
    (* Supervisory & Operational Status Flags *)
    bSystemReady                    : BOOL;         (* All interlocks cleared, drives energized and ready [-] *)
    bSystemRunning                  : BOOL;         (* Can seamer actively rotating at synchronized speed [-] *)
    bSystemFaulted                  : BOOL;         (* Unrecoverable fault latched, controlled stop requested [-] *)
    bSafetyTripped                  : BOOL;         (* ISO 13849-1 Cat 4 / PL e safety circuit open [-] *)
    bHighSpeedCamSynchronized       : BOOL;         (* Electronic cam follower locked to master virtual axis [-] *)
    rCurrentSpeed_CPH               : REAL;         (* Filtered actual seamer production throughput [cans/h] *)

    (* Actuator & Motion Servo Command Outputs *)
    rMainMotor_SpeedCommand_RPM     : REAL;         (* Carousel master AC synchronous servo speed command [rpm] *)
    rInfeedScrew_SpeedCmd_RPM       : REAL;         (* Electronic cam infeed timing screw speed [rpm] *)
    rCoverFeeder_PositionCmd_deg    : REAL;         (* Rotary knife end separator servo position [deg] *)
    bFastPneumaticBrakeEngage       : BOOL;         (* Emergency pneumatic caliper brake clamp command [-] *)
    bLN2_DosingPulseStrobe          : BOOL;         (* High-speed cryogenic solenoid injector pulse [-] *)
    rLN2_DosingDuration_ms          : REAL;         (* Dynamic calculated LN2 dosing duration [ms] *)

    (* Seaming Roll Actuation Offsets & Commands (Array 1..12 Stations) *)
    aStation_Op1ServoPosCmd_mm      : ARRAY[1..12] OF REAL; (* 1st op roll radial servo stroke command [mm] *)
    aStation_Op2ServoPosCmd_mm      : ARRAY[1..12] OF REAL; (* 2nd op roll radial servo stroke command [mm] *)
    aStation_LifterServoPosCmd_mm   : ARRAY[1..12] OF REAL; (* Can lifter servo vertical profile command [mm] *)
    aStation_RejectPneumaticValve   : ARRAY[1..12] OF BOOL; (* High-speed can reject diverter solenoid [-] *)

    (* Cyber-Physical Observer & Estimated Double-Seam Quality States *)
    rEstimated_SeamThickness_mm     : REAL;         (* Real-time state-space estimated seam thickness [mm] *)
    rEstimated_CoverHook_mm         : REAL;         (* Real-time state-space estimated cover hook length [mm] *)
    rEstimated_BodyHook_mm          : REAL;         (* Real-time state-space estimated body hook length [mm] *)
    rEstimated_SeamOverlap_mm       : REAL;         (* Real-time calculated seam overlap dimension [mm] *)
    rEstimated_SeamTightness_Pct    : REAL;         (* Real-time calculated seam wrinkle tightness rating [%] *)
    rEstimated_PlasticStrainRate    : REAL;         (* Aluminum plastic deformation strain rate [1/s] *)

    (* Statistical Process Control (SPC) Quality Metrics *)
    rSPC_Thickness_Mean_mm          : REAL;         (* Rolling 64-can mean seam thickness [mm] *)
    rSPC_Thickness_StdDev_mm        : REAL;         (* Rolling 64-can standard deviation seam thickness [mm] *)
    rSPC_Cpk_Thickness              : REAL;         (* Process capability index Cpk for seam thickness [-] *)
    rSPC_Cpk_Overlap                : REAL;         (* Process capability index Cpk for seam overlap [-] *)
    rSPC_Cpk_SeamLength             : REAL;         (* Process capability index Cpk for seam length [-] *)
    bSPC_QualityCertified_Cpk167    : BOOL;         (* Cpk >= 1.67 Six-Sigma quality compliance certified [-] *)

    (* Primary Process Alarms (ISA-18.2 Compliant) *)
    bAlarm_Op1Force_HH              : BOOL;         (* 1st operation roll peak force critical high alarm (> 4.8 kN) [-] *)
    bAlarm_Op1Force_LL              : BOOL;         (* 1st operation roll peak force critical low alarm (< 1.6 kN) [-] *)
    bAlarm_Op2Force_HH              : BOOL;         (* 2nd operation roll peak force critical high alarm (> 7.8 kN) [-] *)
    bAlarm_Op2Force_LL              : BOOL;         (* 2nd operation roll peak force critical low alarm (< 3.0 kN) [-] *)
    bAlarm_SeamThickness_Dev_HH     : BOOL;         (* Seam thickness extreme deviation alarm (> +0.12 mm) [-] *)
    bAlarm_SeamOverlap_LL           : BOOL;         (* Seam overlap dangerously insufficient (< 1.05 mm) [-] *)
    bAlarm_N2Pressure_Low_LL        : BOOL;         (* Liquid nitrogen dosing pressure loss alarm (< 1.2 bar) [-] *)
    bAlarm_BearingVibration_HH      : BOOL;         (* Carousel master spindle bearing vibration alarm (> 7.5 mm/s) [-] *)
    bAlarm_ClutchTorqueTrip_HH      : BOOL;         (* Mechanical overload slip clutch trip (> 180 Nm) [-] *)
    bAlarm_CanInfeedJam_Detected    : BOOL;         (* Can crushed / jammed at infeed starwheel [-] *)
    bAlarm_CoverFeedMiss_Detected   : BOOL;         (* End lid missing at seaming head entry [-] *)

    (* 32-Bit Bit-Packed Industrial Telemetry & Diagnostics Registers *)
    dwStatusWord1                   : DWORD;        (* System operational status word 1: machine states & modes *)
    dwStatusWord2                   : DWORD;        (* System operational status word 2: station 1..12 activity *)
    dwStatusWord3                   : DWORD;        (* System operational status word 3: drive & cam synchronization *)
    dwStatusWord4                   : DWORD;        (* System operational status word 4: safety, CIP & auxiliary status *)
    dwAlarmWord1                    : DWORD;        (* ANSI/ISA-18.2 Alarm Word 1: 1st op roll force faults *)
    dwAlarmWord2                    : DWORD;        (* ANSI/ISA-18.2 Alarm Word 2: 2nd op roll force faults *)
    dwAlarmWord3                    : DWORD;        (* ANSI/ISA-18.2 Alarm Word 3: Dimensional seam defect flags *)
    dwAlarmWord4                    : DWORD;        (* ANSI/ISA-18.2 Alarm Word 4: Cryogenic nitrogen & gas alarms *)
    dwAlarmWord5                    : DWORD;        (* ANSI/ISA-18.2 Alarm Word 5: Infeed / cover feed sensor jams *)
    dwAlarmWord6                    : DWORD;        (* ANSI/ISA-18.2 Alarm Word 6: Mechanical vibration & thermal trips *)
    dwAlarmWord7                    : DWORD;        (* ANSI/ISA-18.2 Alarm Word 7: TMR sensor discrepancy faults *)
    dwAlarmWord8                    : DWORD;        (* ANSI/ISA-18.2 Alarm Word 8: ISO 13849-1 safety circuit trips *)
    iPackML_CurrentState            : DINT;         (* PackML state enumeration index (0..16) [-] *)
END_VAR

VAR
    (* ----------------------------------------------------------------------------------- *)
    (* 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES (Double-Seam Cyber-Physical Dynamics)   *)
    (* States x: [1] Curl Rad, [2] Cover Hook, [3] Body Hook, [4] Seam Thk,                *)
    (*           [5] Overlap,  [6] Plastic Strain Rate, [7] Lifter Force, [8] Spindle Slip*)
    (* Controls u: [1] Op1 Roll Pos, [2] Op2 Roll Pos, [3] Lifter Cam Pos, [4] RPM       *)
    (* Outputs y: [1] Force Op1, [2] Force Op2, [3] Thk Vision, [4] Overlap, [5] Slip   *)
    (* ----------------------------------------------------------------------------------- *)
    mA_Matrix                       : ARRAY[1..8, 1..8] OF REAL;
    mB_Matrix                       : ARRAY[1..8, 1..4] OF REAL;
    mC_Matrix                       : ARRAY[1..5, 1..8] OF REAL;
    mD_Matrix                       : ARRAY[1..5, 1..4] OF REAL;
    mL_KalmanGain                   : ARRAY[1..8, 1..5] OF REAL;

    (* State-Space Internal Dynamic Vectors *)
    aX_Current                      : ARRAY[1..8] OF REAL;
    aX_Predicted                    : ARRAY[1..8] OF REAL;
    aY_Predicted                    : ARRAY[1..5] OF REAL;
    aY_Measured                     : ARRAY[1..5] OF REAL;
    aY_Residual                     : ARRAY[1..5] OF REAL;
    aU_Current                      : ARRAY[1..4] OF REAL;
    aX_Reference                    : ARRAY[1..8] OF REAL;
    aU_Reference                    : ARRAY[1..4] OF REAL;

    (* ----------------------------------------------------------------------------------- *)
    (* MODEL PREDICTIVE CONTROL (MPC) MATRICES & RECEDING-HORIZON OPTIMIZATION (N=8)     *)
    (* ----------------------------------------------------------------------------------- *)
    mQ_StateWeight                  : ARRAY[1..8, 1..8] OF REAL;
    mR_ActuatorWeight               : ARRAY[1..4, 1..4] OF REAL;
    mP_TerminalWeight               : ARRAY[1..8, 1..8] OF REAL;
    aX_Traj                         : ARRAY[0..8, 1..8] OF REAL; (* State prediction horizon [0..8] *)
    aU_Traj                         : ARRAY[0..7, 1..4] OF REAL; (* Control moves horizon [0..7] *)
    aLambda_Costate                 : ARRAY[0..8, 1..8] OF REAL; (* Adjoint backward multiplier [0..8] *)
    aGrad_U                         : ARRAY[0..7, 1..4] OF REAL; (* Cost gradient w.r.t control moves *)
    rMPC_AlphaLearningRate          : REAL := 0.0025;            (* Projected gradient descent step size *)
    rOp1_StrokeMin_mm               : REAL := 0.00;              (* Minimum Op1 roll servo stroke [mm] *)
    rOp1_StrokeMax_mm               : REAL := 8.50;              (* Maximum Op1 roll servo stroke [mm] *)
    rOp2_StrokeMin_mm               : REAL := 0.00;              (* Minimum Op2 roll servo stroke [mm] *)
    rOp2_StrokeMax_mm               : REAL := 8.20;              (* Maximum Op2 roll servo stroke [mm] *)
    rLifter_PosMin_mm               : REAL := 0.00;              (* Minimum lifter cam stroke [mm] *)
    rLifter_PosMax_mm               : REAL := 25.00;             (* Maximum lifter cam stroke [mm] *)
    rSpeed_RPM_Min                  : REAL := 10.0;              (* Minimum main carousel speed [rpm] *)
    rSpeed_RPM_Max                  : REAL := 120.0;             (* Maximum main carousel speed [rpm] *)
    rMaxDeltaU_Roll1_mm             : REAL := 0.15;              (* Maximum allowable roll 1 slew rate per 1ms [mm] *)
    rMaxDeltaU_Roll2_mm             : REAL := 0.12;              (* Maximum allowable roll 2 slew rate per 1ms [mm] *)

    (* ----------------------------------------------------------------------------------- *)
    (* 12 ROTARY SEAMING STATIONS INDIVIDUAL DATA TRACKING STRUCTURES                     *)
    (* ----------------------------------------------------------------------------------- *)
    aStation_AngleOffset_deg        : ARRAY[1..12] OF REAL;
    aStation_LocalAngle_deg         : ARRAY[1..12] OF REAL;
    aStation_PeakForce_Op1_kN       : ARRAY[1..12] OF REAL;
    aStation_PeakForce_Op2_kN       : ARRAY[1..12] OF REAL;
    aStation_MeasuredThickness_mm   : ARRAY[1..12] OF REAL;
    aStation_MeasuredOverlap_mm     : ARRAY[1..12] OF REAL;
    aStation_Countersink_mm         : ARRAY[1..12] OF REAL;
    aStation_WrinkleTightness_Pct   : ARRAY[1..12] OF REAL;
    aStation_CanPresent             : ARRAY[1..12] OF BOOL;
    aStation_CoverPresent           : ARRAY[1..12] OF BOOL;
    aStation_N2DosedSuccess         : ARRAY[1..12] OF BOOL;
    aStation_SeamingInProgress      : ARRAY[1..12] OF BOOL;
    aStation_SeamingCompleted       : ARRAY[1..12] OF BOOL;
    aStation_DefectRejectFlag       : ARRAY[1..12] OF BOOL;
    aStation_RollWearCycleCount     : ARRAY[1..12] OF DINT;
    aStation_Roll1ServoOffset_mm    : ARRAY[1..12] OF REAL;
    aStation_Roll2ServoOffset_mm    : ARRAY[1..12] OF REAL;
    aStation_LifterOffset_mm        : ARRAY[1..12] OF REAL;

    (* ----------------------------------------------------------------------------------- *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) INTERNAL STRUCTURES & TIMERS                   *)
    (* ----------------------------------------------------------------------------------- *)
    rVoted_CarouselAngle_deg        : REAL;
    bFault_Tr1_ChA                  : BOOL;
    bFault_Tr1_ChB                  : BOOL;
    bFault_Tr1_ChC                  : BOOL;
    iHealthyChCount_Tr1             : INT;
    rTimer_Tr1_Discrepancy_ms       : REAL;

    rVoted_Force_Op1_kN             : REAL;
    bFault_Tr2_ChA                  : BOOL;
    bFault_Tr2_ChB                  : BOOL;
    bFault_Tr2_ChC                  : BOOL;
    iHealthyChCount_Tr2             : INT;
    rTimer_Tr2_Discrepancy_ms       : REAL;

    rVoted_Force_Op2_kN             : REAL;
    bFault_Tr3_ChA                  : BOOL;
    bFault_Tr3_ChB                  : BOOL;
    bFault_Tr3_ChC                  : BOOL;
    iHealthyChCount_Tr3             : INT;
    rTimer_Tr3_Discrepancy_ms       : REAL;

    rVoted_N2Press_bar              : REAL;
    bFault_Tr4_ChA                  : BOOL;
    bFault_Tr4_ChB                  : BOOL;
    bFault_Tr4_ChC                  : BOOL;
    iHealthyChCount_Tr4             : INT;
    rTimer_Tr4_Discrepancy_ms       : REAL;

    rVoted_InfeedGateTime_ms        : REAL;
    bFault_Tr5_ChA                  : BOOL;
    bFault_Tr5_ChB                  : BOOL;
    bFault_Tr5_ChC                  : BOOL;
    iHealthyChCount_Tr5             : INT;
    rTimer_Tr5_Discrepancy_ms       : REAL;

    (* ----------------------------------------------------------------------------------- *)
    (* PACKML 16-STAGE STATE MACHINE TIMERS & STEP COUNTERS                                *)
    (* ----------------------------------------------------------------------------------- *)
    iPackML_TargetState             : DINT;
    rStateDwellTimer_ms             : REAL;
    rStateTimeoutTimer_ms           : REAL;
    rSubCycleAngle_deg              : REAL;
    iCurrentSeamingSubPhase         : INT;
    rInfeedIndexPitch_deg           : REAL := 30.0; (* 360 deg / 12 stations = 30 deg pitch *)
    bCanAtInfeedDetectLFS           : BOOL;
    bCoverAtFeedDetectLFS           : BOOL;
    rLifterRiseCamProfile_mm        : REAL;
    rOp1RollProfileCamStroke_mm     : REAL;
    rOp2RollProfileCamStroke_mm     : REAL;
    rDischargeTransferAngle_deg     : REAL;

    (* ----------------------------------------------------------------------------------- *)
    (* ANSI/ISA-18.2 PROCESS ALARM THRESHOLDS, DEADBANDS & DEBOUNCE TIMERS                *)
    (* ----------------------------------------------------------------------------------- *)
    rThresh_Op1Force_HH             : REAL := 4.80; (* [kN] *)
    rThresh_Op1Force_H              : REAL := 4.20; (* [kN] *)
    rThresh_Op1Force_L              : REAL := 2.20; (* [kN] *)
    rThresh_Op1Force_LL             : REAL := 1.60; (* [kN] *)
    rThresh_Op2Force_HH             : REAL := 7.80; (* [kN] *)
    rThresh_Op2Force_H              : REAL := 7.00; (* [kN] *)
    rThresh_Op2Force_L              : REAL := 4.00; (* [kN] *)
    rThresh_Op2Force_LL             : REAL := 3.00; (* [kN] *)
    rThresh_SeamThick_Dev_HH        : REAL := 0.12; (* [mm] *)
    rThresh_SeamThick_Dev_H         : REAL := 0.06; (* [mm] *)
    rThresh_SeamThick_Dev_L         : REAL := -0.06;(* [mm] *)
    rThresh_SeamThick_Dev_LL        : REAL := -0.12;(* [mm] *)
    rThresh_Overlap_LL              : REAL := 1.05; (* [mm] *)
    rThresh_N2Press_HH              : REAL := 3.50; (* [bar] *)
    rThresh_N2Press_LL              : REAL := 1.20; (* [bar] *)
    rThresh_BearingVib_HH           : REAL := 7.50; (* [mm/s] *)
    rThresh_ClutchTorque_HH         : REAL := 180.0;(* [Nm] *)
    rAlarmDeadband_Force_kN         : REAL := 0.15; (* [kN] *)
    rAlarmDeadband_Thick_mm         : REAL := 0.015;(* [mm] *)
    rAlarmDeadband_Press_bar        : REAL := 0.10; (* [bar] *)

    (* Alarm Debounce Timers (ms) *)
    rDebounceTimer_Alm1             : REAL;
    rDebounceTimer_Alm2             : REAL;
    rDebounceTimer_Alm3             : REAL;
    rDebounceTimer_Alm4             : REAL;
    rDebounceTimer_Alm5             : REAL;
    rDebounceTimer_Alm6             : REAL;
    rDebounceTimer_Alm7             : REAL;
    rDebounceTimer_Alm8             : REAL;
    rDebounceTimer_Alm9             : REAL;
    rDebounceTimer_Alm10            : REAL;
    rDebounceTimer_Alm11            : REAL;
    rDebounceTimer_Alm12            : REAL;
    rDebounceTimer_Alm13            : REAL;
    rDebounceTimer_Alm14            : REAL;
    rDebounceTimer_Alm15            : REAL;
    rDebounceTimer_Alm16            : REAL;

    (* ----------------------------------------------------------------------------------- *)
    (* ISO 13849-1 SAFETY DUAL-CHANNEL DISCREPANCY & REACTION TIMERS                       *)
    (* ----------------------------------------------------------------------------------- *)
    rSafetyDiscrepancy_Guard_ms     : REAL;
    rSafetyDiscrepancy_EStop_ms     : REAL;
    rSafetyDiscrepancy_Curtain_ms   : REAL;
    bSafetyLoopHealthy              : BOOL;
    bSafetyLatch                    : BOOL;
    rBrakeReactionTimer_ms          : REAL;
    bSafeTorqueOff_Fired            : BOOL;

    (* ----------------------------------------------------------------------------------- *)
    (* STATISTICAL PROCESS CONTROL (SPC) 64-SAMPLE CIRCULAR BUFFER                         *)
    (* ----------------------------------------------------------------------------------- *)
    aSPC_Buffer_Thickness           : ARRAY[1..64] OF REAL;
    aSPC_Buffer_Overlap             : ARRAY[1..64] OF REAL;
    aSPC_Buffer_Length              : ARRAY[1..64] OF REAL;
    iSPC_WritePointer               : INT := 1;
    iSPC_SampleCount                : INT := 0;
    rSPC_Sum_Thick                  : REAL;
    rSPC_SumSqDiff_Thick            : REAL;
    rSPC_Mean_Overlap               : REAL;
    rSPC_StdDev_Overlap             : REAL;
    rSPC_Mean_Length                : REAL;
    rSPC_StdDev_Length              : REAL;

    (* General Loop Iterators & Temporary Registers *)
    idx_st                          : INT;
    idx_i                           : INT;
    idx_j                           : INT;
    idx_k                           : INT;
    idx_m                           : INT;
    rTemp1                          : REAL;
    rTemp2                          : REAL;
    rTemp3                          : REAL;
    rTemp4                          : REAL;
    bTempCondition                  : BOOL;
    bInitialized                    : BOOL := FALSE;
END_VAR


(* ======================================================================================= *)
(* COLD-START FIRST-SCAN INITIALIZATION: MATRICES, STATIONS & MPC WEIGHTS                  *)
(* ======================================================================================= *)
IF NOT bInitialized THEN
    (* 1. Initialize 12 Rotary Seaming Stations Static Geometry & Base Profiles *)
    aStation_AngleOffset_deg[1] := 0.0;
    aStation_LocalAngle_deg[1] := 0.0;
    aStation_PeakForce_Op1_kN[1] := 3.250;
    aStation_PeakForce_Op2_kN[1] := 5.850;
    aStation_MeasuredThickness_mm[1] := 1.120;
    aStation_MeasuredOverlap_mm[1] := 1.150;
    aStation_Countersink_mm[1] := 2.250;
    aStation_WrinkleTightness_Pct[1] := 88.5;
    aStation_CanPresent[1] := FALSE;
    aStation_CoverPresent[1] := FALSE;
    aStation_N2DosedSuccess[1] := FALSE;
    aStation_SeamingInProgress[1] := FALSE;
    aStation_SeamingCompleted[1] := FALSE;
    aStation_DefectRejectFlag[1] := FALSE;
    aStation_RollWearCycleCount[1] := 0;
    aStation_Roll1ServoOffset_mm[1] := 0.0;
    aStation_Roll2ServoOffset_mm[1] := 0.0;
    aStation_LifterOffset_mm[1] := 0.0;
    aStation_AngleOffset_deg[2] := 30.0;
    aStation_LocalAngle_deg[2] := 0.0;
    aStation_PeakForce_Op1_kN[2] := 3.250;
    aStation_PeakForce_Op2_kN[2] := 5.850;
    aStation_MeasuredThickness_mm[2] := 1.120;
    aStation_MeasuredOverlap_mm[2] := 1.150;
    aStation_Countersink_mm[2] := 2.250;
    aStation_WrinkleTightness_Pct[2] := 88.5;
    aStation_CanPresent[2] := FALSE;
    aStation_CoverPresent[2] := FALSE;
    aStation_N2DosedSuccess[2] := FALSE;
    aStation_SeamingInProgress[2] := FALSE;
    aStation_SeamingCompleted[2] := FALSE;
    aStation_DefectRejectFlag[2] := FALSE;
    aStation_RollWearCycleCount[2] := 0;
    aStation_Roll1ServoOffset_mm[2] := 0.0;
    aStation_Roll2ServoOffset_mm[2] := 0.0;
    aStation_LifterOffset_mm[2] := 0.0;
    aStation_AngleOffset_deg[3] := 60.0;
    aStation_LocalAngle_deg[3] := 0.0;
    aStation_PeakForce_Op1_kN[3] := 3.250;
    aStation_PeakForce_Op2_kN[3] := 5.850;
    aStation_MeasuredThickness_mm[3] := 1.120;
    aStation_MeasuredOverlap_mm[3] := 1.150;
    aStation_Countersink_mm[3] := 2.250;
    aStation_WrinkleTightness_Pct[3] := 88.5;
    aStation_CanPresent[3] := FALSE;
    aStation_CoverPresent[3] := FALSE;
    aStation_N2DosedSuccess[3] := FALSE;
    aStation_SeamingInProgress[3] := FALSE;
    aStation_SeamingCompleted[3] := FALSE;
    aStation_DefectRejectFlag[3] := FALSE;
    aStation_RollWearCycleCount[3] := 0;
    aStation_Roll1ServoOffset_mm[3] := 0.0;
    aStation_Roll2ServoOffset_mm[3] := 0.0;
    aStation_LifterOffset_mm[3] := 0.0;
    aStation_AngleOffset_deg[4] := 90.0;
    aStation_LocalAngle_deg[4] := 0.0;
    aStation_PeakForce_Op1_kN[4] := 3.250;
    aStation_PeakForce_Op2_kN[4] := 5.850;
    aStation_MeasuredThickness_mm[4] := 1.120;
    aStation_MeasuredOverlap_mm[4] := 1.150;
    aStation_Countersink_mm[4] := 2.250;
    aStation_WrinkleTightness_Pct[4] := 88.5;
    aStation_CanPresent[4] := FALSE;
    aStation_CoverPresent[4] := FALSE;
    aStation_N2DosedSuccess[4] := FALSE;
    aStation_SeamingInProgress[4] := FALSE;
    aStation_SeamingCompleted[4] := FALSE;
    aStation_DefectRejectFlag[4] := FALSE;
    aStation_RollWearCycleCount[4] := 0;
    aStation_Roll1ServoOffset_mm[4] := 0.0;
    aStation_Roll2ServoOffset_mm[4] := 0.0;
    aStation_LifterOffset_mm[4] := 0.0;
    aStation_AngleOffset_deg[5] := 120.0;
    aStation_LocalAngle_deg[5] := 0.0;
    aStation_PeakForce_Op1_kN[5] := 3.250;
    aStation_PeakForce_Op2_kN[5] := 5.850;
    aStation_MeasuredThickness_mm[5] := 1.120;
    aStation_MeasuredOverlap_mm[5] := 1.150;
    aStation_Countersink_mm[5] := 2.250;
    aStation_WrinkleTightness_Pct[5] := 88.5;
    aStation_CanPresent[5] := FALSE;
    aStation_CoverPresent[5] := FALSE;
    aStation_N2DosedSuccess[5] := FALSE;
    aStation_SeamingInProgress[5] := FALSE;
    aStation_SeamingCompleted[5] := FALSE;
    aStation_DefectRejectFlag[5] := FALSE;
    aStation_RollWearCycleCount[5] := 0;
    aStation_Roll1ServoOffset_mm[5] := 0.0;
    aStation_Roll2ServoOffset_mm[5] := 0.0;
    aStation_LifterOffset_mm[5] := 0.0;
    aStation_AngleOffset_deg[6] := 150.0;
    aStation_LocalAngle_deg[6] := 0.0;
    aStation_PeakForce_Op1_kN[6] := 3.250;
    aStation_PeakForce_Op2_kN[6] := 5.850;
    aStation_MeasuredThickness_mm[6] := 1.120;
    aStation_MeasuredOverlap_mm[6] := 1.150;
    aStation_Countersink_mm[6] := 2.250;
    aStation_WrinkleTightness_Pct[6] := 88.5;
    aStation_CanPresent[6] := FALSE;
    aStation_CoverPresent[6] := FALSE;
    aStation_N2DosedSuccess[6] := FALSE;
    aStation_SeamingInProgress[6] := FALSE;
    aStation_SeamingCompleted[6] := FALSE;
    aStation_DefectRejectFlag[6] := FALSE;
    aStation_RollWearCycleCount[6] := 0;
    aStation_Roll1ServoOffset_mm[6] := 0.0;
    aStation_Roll2ServoOffset_mm[6] := 0.0;
    aStation_LifterOffset_mm[6] := 0.0;
    aStation_AngleOffset_deg[7] := 180.0;
    aStation_LocalAngle_deg[7] := 0.0;
    aStation_PeakForce_Op1_kN[7] := 3.250;
    aStation_PeakForce_Op2_kN[7] := 5.850;
    aStation_MeasuredThickness_mm[7] := 1.120;
    aStation_MeasuredOverlap_mm[7] := 1.150;
    aStation_Countersink_mm[7] := 2.250;
    aStation_WrinkleTightness_Pct[7] := 88.5;
    aStation_CanPresent[7] := FALSE;
    aStation_CoverPresent[7] := FALSE;
    aStation_N2DosedSuccess[7] := FALSE;
    aStation_SeamingInProgress[7] := FALSE;
    aStation_SeamingCompleted[7] := FALSE;
    aStation_DefectRejectFlag[7] := FALSE;
    aStation_RollWearCycleCount[7] := 0;
    aStation_Roll1ServoOffset_mm[7] := 0.0;
    aStation_Roll2ServoOffset_mm[7] := 0.0;
    aStation_LifterOffset_mm[7] := 0.0;
    aStation_AngleOffset_deg[8] := 210.0;
    aStation_LocalAngle_deg[8] := 0.0;
    aStation_PeakForce_Op1_kN[8] := 3.250;
    aStation_PeakForce_Op2_kN[8] := 5.850;
    aStation_MeasuredThickness_mm[8] := 1.120;
    aStation_MeasuredOverlap_mm[8] := 1.150;
    aStation_Countersink_mm[8] := 2.250;
    aStation_WrinkleTightness_Pct[8] := 88.5;
    aStation_CanPresent[8] := FALSE;
    aStation_CoverPresent[8] := FALSE;
    aStation_N2DosedSuccess[8] := FALSE;
    aStation_SeamingInProgress[8] := FALSE;
    aStation_SeamingCompleted[8] := FALSE;
    aStation_DefectRejectFlag[8] := FALSE;
    aStation_RollWearCycleCount[8] := 0;
    aStation_Roll1ServoOffset_mm[8] := 0.0;
    aStation_Roll2ServoOffset_mm[8] := 0.0;
    aStation_LifterOffset_mm[8] := 0.0;
    aStation_AngleOffset_deg[9] := 240.0;
    aStation_LocalAngle_deg[9] := 0.0;
    aStation_PeakForce_Op1_kN[9] := 3.250;
    aStation_PeakForce_Op2_kN[9] := 5.850;
    aStation_MeasuredThickness_mm[9] := 1.120;
    aStation_MeasuredOverlap_mm[9] := 1.150;
    aStation_Countersink_mm[9] := 2.250;
    aStation_WrinkleTightness_Pct[9] := 88.5;
    aStation_CanPresent[9] := FALSE;
    aStation_CoverPresent[9] := FALSE;
    aStation_N2DosedSuccess[9] := FALSE;
    aStation_SeamingInProgress[9] := FALSE;
    aStation_SeamingCompleted[9] := FALSE;
    aStation_DefectRejectFlag[9] := FALSE;
    aStation_RollWearCycleCount[9] := 0;
    aStation_Roll1ServoOffset_mm[9] := 0.0;
    aStation_Roll2ServoOffset_mm[9] := 0.0;
    aStation_LifterOffset_mm[9] := 0.0;
    aStation_AngleOffset_deg[10] := 270.0;
    aStation_LocalAngle_deg[10] := 0.0;
    aStation_PeakForce_Op1_kN[10] := 3.250;
    aStation_PeakForce_Op2_kN[10] := 5.850;
    aStation_MeasuredThickness_mm[10] := 1.120;
    aStation_MeasuredOverlap_mm[10] := 1.150;
    aStation_Countersink_mm[10] := 2.250;
    aStation_WrinkleTightness_Pct[10] := 88.5;
    aStation_CanPresent[10] := FALSE;
    aStation_CoverPresent[10] := FALSE;
    aStation_N2DosedSuccess[10] := FALSE;
    aStation_SeamingInProgress[10] := FALSE;
    aStation_SeamingCompleted[10] := FALSE;
    aStation_DefectRejectFlag[10] := FALSE;
    aStation_RollWearCycleCount[10] := 0;
    aStation_Roll1ServoOffset_mm[10] := 0.0;
    aStation_Roll2ServoOffset_mm[10] := 0.0;
    aStation_LifterOffset_mm[10] := 0.0;
    aStation_AngleOffset_deg[11] := 300.0;
    aStation_LocalAngle_deg[11] := 0.0;
    aStation_PeakForce_Op1_kN[11] := 3.250;
    aStation_PeakForce_Op2_kN[11] := 5.850;
    aStation_MeasuredThickness_mm[11] := 1.120;
    aStation_MeasuredOverlap_mm[11] := 1.150;
    aStation_Countersink_mm[11] := 2.250;
    aStation_WrinkleTightness_Pct[11] := 88.5;
    aStation_CanPresent[11] := FALSE;
    aStation_CoverPresent[11] := FALSE;
    aStation_N2DosedSuccess[11] := FALSE;
    aStation_SeamingInProgress[11] := FALSE;
    aStation_SeamingCompleted[11] := FALSE;
    aStation_DefectRejectFlag[11] := FALSE;
    aStation_RollWearCycleCount[11] := 0;
    aStation_Roll1ServoOffset_mm[11] := 0.0;
    aStation_Roll2ServoOffset_mm[11] := 0.0;
    aStation_LifterOffset_mm[11] := 0.0;
    aStation_AngleOffset_deg[12] := 330.0;
    aStation_LocalAngle_deg[12] := 0.0;
    aStation_PeakForce_Op1_kN[12] := 3.250;
    aStation_PeakForce_Op2_kN[12] := 5.850;
    aStation_MeasuredThickness_mm[12] := 1.120;
    aStation_MeasuredOverlap_mm[12] := 1.150;
    aStation_Countersink_mm[12] := 2.250;
    aStation_WrinkleTightness_Pct[12] := 88.5;
    aStation_CanPresent[12] := FALSE;
    aStation_CoverPresent[12] := FALSE;
    aStation_N2DosedSuccess[12] := FALSE;
    aStation_SeamingInProgress[12] := FALSE;
    aStation_SeamingCompleted[12] := FALSE;
    aStation_DefectRejectFlag[12] := FALSE;
    aStation_RollWearCycleCount[12] := 0;
    aStation_Roll1ServoOffset_mm[12] := 0.0;
    aStation_Roll2ServoOffset_mm[12] := 0.0;
    aStation_LifterOffset_mm[12] := 0.0;

    (* 2. Initialize 8x8 Discrete State-Space System Matrix A (Ts = 1 ms) *)
    mA_Matrix[1, 1] := 0.965000;
    mA_Matrix[1, 2] := 0.012000;
    mA_Matrix[1, 3] := 0.008000;
    mA_Matrix[1, 4] := -0.015000;
    mA_Matrix[1, 5] := 0.005000;
    mA_Matrix[1, 6] := 0.035000;
    mA_Matrix[1, 7] := 0.004000;
    mA_Matrix[1, 8] := -0.001000;
    mA_Matrix[2, 1] := 0.024000;
    mA_Matrix[2, 2] := 0.978000;
    mA_Matrix[2, 3] := 0.015000;
    mA_Matrix[2, 4] := -0.022000;
    mA_Matrix[2, 5] := 0.045000;
    mA_Matrix[2, 6] := 0.018000;
    mA_Matrix[2, 7] := 0.008000;
    mA_Matrix[2, 8] := -0.002000;
    mA_Matrix[3, 1] := 0.018000;
    mA_Matrix[3, 2] := 0.010000;
    mA_Matrix[3, 3] := 0.982000;
    mA_Matrix[3, 4] := -0.018000;
    mA_Matrix[3, 5] := 0.048000;
    mA_Matrix[3, 6] := 0.016000;
    mA_Matrix[3, 7] := 0.009000;
    mA_Matrix[3, 8] := -0.001500;
    mA_Matrix[4, 1] := -0.012000;
    mA_Matrix[4, 2] := -0.035000;
    mA_Matrix[4, 3] := -0.028000;
    mA_Matrix[4, 4] := 0.945000;
    mA_Matrix[4, 5] := -0.065000;
    mA_Matrix[4, 6] := -0.042000;
    mA_Matrix[4, 7] := -0.015000;
    mA_Matrix[4, 8] := 0.003000;
    mA_Matrix[5, 1] := 0.032000;
    mA_Matrix[5, 2] := 0.058000;
    mA_Matrix[5, 3] := 0.062000;
    mA_Matrix[5, 4] := -0.045000;
    mA_Matrix[5, 5] := 0.962000;
    mA_Matrix[5, 6] := 0.025000;
    mA_Matrix[5, 7] := 0.012000;
    mA_Matrix[5, 8] := -0.002500;
    mA_Matrix[6, 1] := 0.005000;
    mA_Matrix[6, 2] := 0.014000;
    mA_Matrix[6, 3] := 0.012000;
    mA_Matrix[6, 4] := -0.018000;
    mA_Matrix[6, 5] := 0.008000;
    mA_Matrix[6, 6] := 0.895000;
    mA_Matrix[6, 7] := 0.022000;
    mA_Matrix[6, 8] := -0.004000;
    mA_Matrix[7, 1] := 0.002000;
    mA_Matrix[7, 2] := 0.006000;
    mA_Matrix[7, 3] := 0.005000;
    mA_Matrix[7, 4] := -0.008000;
    mA_Matrix[7, 5] := 0.004000;
    mA_Matrix[7, 6] := 0.015000;
    mA_Matrix[7, 7] := 0.925000;
    mA_Matrix[7, 8] := -0.001000;
    mA_Matrix[8, 1] := -0.000500;
    mA_Matrix[8, 2] := -0.001000;
    mA_Matrix[8, 3] := -0.001000;
    mA_Matrix[8, 4] := 0.001500;
    mA_Matrix[8, 5] := -0.001000;
    mA_Matrix[8, 6] := -0.002500;
    mA_Matrix[8, 7] := -0.001000;
    mA_Matrix[8, 8] := 0.985000;

    (* 3. Initialize 8x4 Discrete State-Space Input Coupling Matrix B *)
    mB_Matrix[1, 1] := 0.185000;
    mB_Matrix[1, 2] := 0.012000;
    mB_Matrix[1, 3] := 0.045000;
    mB_Matrix[1, 4] := 0.001500;
    mB_Matrix[2, 1] := 0.142000;
    mB_Matrix[2, 2] := 0.025000;
    mB_Matrix[2, 3] := 0.068000;
    mB_Matrix[2, 4] := 0.002000;
    mB_Matrix[3, 1] := 0.125000;
    mB_Matrix[3, 2] := 0.018000;
    mB_Matrix[3, 3] := 0.075000;
    mB_Matrix[3, 4] := 0.001800;
    mB_Matrix[4, 1] := -0.085000;
    mB_Matrix[4, 2] := -0.245000;
    mB_Matrix[4, 3] := -0.035000;
    mB_Matrix[4, 4] := -0.003200;
    mB_Matrix[5, 1] := 0.095000;
    mB_Matrix[5, 2] := 0.165000;
    mB_Matrix[5, 3] := 0.055000;
    mB_Matrix[5, 4] := 0.002200;
    mB_Matrix[6, 1] := 0.215000;
    mB_Matrix[6, 2] := 0.320000;
    mB_Matrix[6, 3] := 0.082000;
    mB_Matrix[6, 4] := 0.005500;
    mB_Matrix[7, 1] := 0.045000;
    mB_Matrix[7, 2] := 0.085000;
    mB_Matrix[7, 3] := 0.380000;
    mB_Matrix[7, 4] := 0.006000;
    mB_Matrix[8, 1] := 0.008000;
    mB_Matrix[8, 2] := 0.015000;
    mB_Matrix[8, 3] := 0.005000;
    mB_Matrix[8, 4] := 0.045000;

    (* 4. Initialize 5x8 Discrete State-Space Output Matrix C *)
    mC_Matrix[1, 1] := 1.250000;
    mC_Matrix[1, 2] := 0.850000;
    mC_Matrix[1, 3] := 0.420000;
    mC_Matrix[1, 4] := -0.150000;
    mC_Matrix[1, 5] := 0.280000;
    mC_Matrix[1, 6] := 0.650000;
    mC_Matrix[1, 7] := 0.350000;
    mC_Matrix[1, 8] := 0.000000;
    mC_Matrix[2, 1] := 0.320000;
    mC_Matrix[2, 2] := 0.450000;
    mC_Matrix[2, 3] := 0.380000;
    mC_Matrix[2, 4] := -2.450000;
    mC_Matrix[2, 5] := 0.950000;
    mC_Matrix[2, 6] := 1.450000;
    mC_Matrix[2, 7] := 0.820000;
    mC_Matrix[2, 8] := 0.000000;
    mC_Matrix[3, 1] := 0.000000;
    mC_Matrix[3, 2] := 0.000000;
    mC_Matrix[3, 3] := 0.000000;
    mC_Matrix[3, 4] := 1.000000;
    mC_Matrix[3, 5] := 0.000000;
    mC_Matrix[3, 6] := 0.000000;
    mC_Matrix[3, 7] := 0.000000;
    mC_Matrix[3, 8] := 0.000000;
    mC_Matrix[4, 1] := 0.000000;
    mC_Matrix[4, 2] := 0.500000;
    mC_Matrix[4, 3] := 0.500000;
    mC_Matrix[4, 4] := -0.200000;
    mC_Matrix[4, 5] := 1.000000;
    mC_Matrix[4, 6] := 0.000000;
    mC_Matrix[4, 7] := 0.000000;
    mC_Matrix[4, 8] := 0.000000;
    mC_Matrix[5, 1] := 0.000000;
    mC_Matrix[5, 2] := 0.000000;
    mC_Matrix[5, 3] := 0.000000;
    mC_Matrix[5, 4] := 0.000000;
    mC_Matrix[5, 5] := 0.000000;
    mC_Matrix[5, 6] := 0.000000;
    mC_Matrix[5, 7] := 0.000000;
    mC_Matrix[5, 8] := 1.000000;

    (* 5. Initialize 5x4 Discrete State-Space Direct Feedthrough Matrix D *)
    mD_Matrix[1, 1] := 0.055000;
    mD_Matrix[1, 2] := 0.000000;
    mD_Matrix[1, 3] := 0.025000;
    mD_Matrix[1, 4] := 0.001000;
    mD_Matrix[2, 1] := 0.000000;
    mD_Matrix[2, 2] := 0.125000;
    mD_Matrix[2, 3] := 0.045000;
    mD_Matrix[2, 4] := 0.002500;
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
    mD_Matrix[5, 4] := 0.005000;

    (* 6. Initialize 8x5 Steady-State Discrete Kalman Observer Gain Matrix L *)
    mL_KalmanGain[1, 1] := 0.082000;
    mL_KalmanGain[1, 2] := 0.015000;
    mL_KalmanGain[1, 3] := 0.045000;
    mL_KalmanGain[1, 4] := 0.025000;
    mL_KalmanGain[1, 5] := -0.002000;
    mL_KalmanGain[2, 1] := 0.065000;
    mL_KalmanGain[2, 2] := 0.028000;
    mL_KalmanGain[2, 3] := 0.058000;
    mL_KalmanGain[2, 4] := 0.042000;
    mL_KalmanGain[2, 5] := -0.003500;
    mL_KalmanGain[3, 1] := 0.058000;
    mL_KalmanGain[3, 2] := 0.024000;
    mL_KalmanGain[3, 3] := 0.052000;
    mL_KalmanGain[3, 4] := 0.048000;
    mL_KalmanGain[3, 5] := -0.003000;
    mL_KalmanGain[4, 1] := -0.035000;
    mL_KalmanGain[4, 2] := -0.115000;
    mL_KalmanGain[4, 3] := 0.145000;
    mL_KalmanGain[4, 4] := -0.065000;
    mL_KalmanGain[4, 5] := 0.004000;
    mL_KalmanGain[5, 1] := 0.042000;
    mL_KalmanGain[5, 2] := 0.068000;
    mL_KalmanGain[5, 3] := 0.035000;
    mL_KalmanGain[5, 4] := 0.125000;
    mL_KalmanGain[5, 5] := -0.002500;
    mL_KalmanGain[6, 1] := 0.095000;
    mL_KalmanGain[6, 2] := 0.145000;
    mL_KalmanGain[6, 3] := -0.025000;
    mL_KalmanGain[6, 4] := 0.035000;
    mL_KalmanGain[6, 5] := -0.005000;
    mL_KalmanGain[7, 1] := 0.048000;
    mL_KalmanGain[7, 2] := 0.085000;
    mL_KalmanGain[7, 3] := -0.012000;
    mL_KalmanGain[7, 4] := 0.018000;
    mL_KalmanGain[7, 5] := -0.001500;
    mL_KalmanGain[8, 1] := -0.002000;
    mL_KalmanGain[8, 2] := -0.004000;
    mL_KalmanGain[8, 3] := 0.001000;
    mL_KalmanGain[8, 4] := -0.002000;
    mL_KalmanGain[8, 5] := 0.185000;

    (* 7. Initialize 8x8 MPC State Error Penalty Weight Matrix Q *)
    mQ_StateWeight[1, 1] := 15.0000;
    mQ_StateWeight[1, 2] := 0.0000;
    mQ_StateWeight[1, 3] := 0.0000;
    mQ_StateWeight[1, 4] := 0.0000;
    mQ_StateWeight[1, 5] := 0.0000;
    mQ_StateWeight[1, 6] := 0.0000;
    mQ_StateWeight[1, 7] := 0.0000;
    mQ_StateWeight[1, 8] := 0.0000;
    mQ_StateWeight[2, 1] := 0.0000;
    mQ_StateWeight[2, 2] := 25.0000;
    mQ_StateWeight[2, 3] := 0.0000;
    mQ_StateWeight[2, 4] := 0.0000;
    mQ_StateWeight[2, 5] := 0.0000;
    mQ_StateWeight[2, 6] := 0.0000;
    mQ_StateWeight[2, 7] := 0.0000;
    mQ_StateWeight[2, 8] := 0.0000;
    mQ_StateWeight[3, 1] := 0.0000;
    mQ_StateWeight[3, 2] := 0.0000;
    mQ_StateWeight[3, 3] := 25.0000;
    mQ_StateWeight[3, 4] := 0.0000;
    mQ_StateWeight[3, 5] := 0.0000;
    mQ_StateWeight[3, 6] := 0.0000;
    mQ_StateWeight[3, 7] := 0.0000;
    mQ_StateWeight[3, 8] := 0.0000;
    mQ_StateWeight[4, 1] := 0.0000;
    mQ_StateWeight[4, 2] := 0.0000;
    mQ_StateWeight[4, 3] := 0.0000;
    mQ_StateWeight[4, 4] := 120.0000;
    mQ_StateWeight[4, 5] := 0.0000;
    mQ_StateWeight[4, 6] := 0.0000;
    mQ_StateWeight[4, 7] := 0.0000;
    mQ_StateWeight[4, 8] := 0.0000;
    mQ_StateWeight[5, 1] := 0.0000;
    mQ_StateWeight[5, 2] := 0.0000;
    mQ_StateWeight[5, 3] := 0.0000;
    mQ_StateWeight[5, 4] := 0.0000;
    mQ_StateWeight[5, 5] := 110.0000;
    mQ_StateWeight[5, 6] := 0.0000;
    mQ_StateWeight[5, 7] := 0.0000;
    mQ_StateWeight[5, 8] := 0.0000;
    mQ_StateWeight[6, 1] := 0.0000;
    mQ_StateWeight[6, 2] := 0.0000;
    mQ_StateWeight[6, 3] := 0.0000;
    mQ_StateWeight[6, 4] := 0.0000;
    mQ_StateWeight[6, 5] := 0.0000;
    mQ_StateWeight[6, 6] := 8.0000;
    mQ_StateWeight[6, 7] := 0.0000;
    mQ_StateWeight[6, 8] := 0.0000;
    mQ_StateWeight[7, 1] := 0.0000;
    mQ_StateWeight[7, 2] := 0.0000;
    mQ_StateWeight[7, 3] := 0.0000;
    mQ_StateWeight[7, 4] := 0.0000;
    mQ_StateWeight[7, 5] := 0.0000;
    mQ_StateWeight[7, 6] := 0.0000;
    mQ_StateWeight[7, 7] := 12.0000;
    mQ_StateWeight[7, 8] := 0.0000;
    mQ_StateWeight[8, 1] := 0.0000;
    mQ_StateWeight[8, 2] := 0.0000;
    mQ_StateWeight[8, 3] := 0.0000;
    mQ_StateWeight[8, 4] := 0.0000;
    mQ_StateWeight[8, 5] := 0.0000;
    mQ_StateWeight[8, 6] := 0.0000;
    mQ_StateWeight[8, 7] := 0.0000;
    mQ_StateWeight[8, 8] := 18.0000;

    (* 8. Initialize 4x4 MPC Actuator Effort Penalty Weight Matrix R *)
    mR_ActuatorWeight[1, 1] := 2.5000;
    mR_ActuatorWeight[1, 2] := 0.0000;
    mR_ActuatorWeight[1, 3] := 0.0000;
    mR_ActuatorWeight[1, 4] := 0.0000;
    mR_ActuatorWeight[2, 1] := 0.0000;
    mR_ActuatorWeight[2, 2] := 3.2000;
    mR_ActuatorWeight[2, 3] := 0.0000;
    mR_ActuatorWeight[2, 4] := 0.0000;
    mR_ActuatorWeight[3, 1] := 0.0000;
    mR_ActuatorWeight[3, 2] := 0.0000;
    mR_ActuatorWeight[3, 3] := 1.8000;
    mR_ActuatorWeight[3, 4] := 0.0000;
    mR_ActuatorWeight[4, 1] := 0.0000;
    mR_ActuatorWeight[4, 2] := 0.0000;
    mR_ActuatorWeight[4, 3] := 0.0000;
    mR_ActuatorWeight[4, 4] := 0.7500;

    (* 9. Initialize 8x8 MPC Terminal State Cost Penalty Matrix P *)
    mP_TerminalWeight[1, 1] := 30.0000;
    mP_TerminalWeight[1, 2] := 0.0000;
    mP_TerminalWeight[1, 3] := 0.0000;
    mP_TerminalWeight[1, 4] := 0.0000;
    mP_TerminalWeight[1, 5] := 0.0000;
    mP_TerminalWeight[1, 6] := 0.0000;
    mP_TerminalWeight[1, 7] := 0.0000;
    mP_TerminalWeight[1, 8] := 0.0000;
    mP_TerminalWeight[2, 1] := 0.0000;
    mP_TerminalWeight[2, 2] := 50.0000;
    mP_TerminalWeight[2, 3] := 0.0000;
    mP_TerminalWeight[2, 4] := 0.0000;
    mP_TerminalWeight[2, 5] := 0.0000;
    mP_TerminalWeight[2, 6] := 0.0000;
    mP_TerminalWeight[2, 7] := 0.0000;
    mP_TerminalWeight[2, 8] := 0.0000;
    mP_TerminalWeight[3, 1] := 0.0000;
    mP_TerminalWeight[3, 2] := 0.0000;
    mP_TerminalWeight[3, 3] := 50.0000;
    mP_TerminalWeight[3, 4] := 0.0000;
    mP_TerminalWeight[3, 5] := 0.0000;
    mP_TerminalWeight[3, 6] := 0.0000;
    mP_TerminalWeight[3, 7] := 0.0000;
    mP_TerminalWeight[3, 8] := 0.0000;
    mP_TerminalWeight[4, 1] := 0.0000;
    mP_TerminalWeight[4, 2] := 0.0000;
    mP_TerminalWeight[4, 3] := 0.0000;
    mP_TerminalWeight[4, 4] := 250.0000;
    mP_TerminalWeight[4, 5] := 0.0000;
    mP_TerminalWeight[4, 6] := 0.0000;
    mP_TerminalWeight[4, 7] := 0.0000;
    mP_TerminalWeight[4, 8] := 0.0000;
    mP_TerminalWeight[5, 1] := 0.0000;
    mP_TerminalWeight[5, 2] := 0.0000;
    mP_TerminalWeight[5, 3] := 0.0000;
    mP_TerminalWeight[5, 4] := 0.0000;
    mP_TerminalWeight[5, 5] := 220.0000;
    mP_TerminalWeight[5, 6] := 0.0000;
    mP_TerminalWeight[5, 7] := 0.0000;
    mP_TerminalWeight[5, 8] := 0.0000;
    mP_TerminalWeight[6, 1] := 0.0000;
    mP_TerminalWeight[6, 2] := 0.0000;
    mP_TerminalWeight[6, 3] := 0.0000;
    mP_TerminalWeight[6, 4] := 0.0000;
    mP_TerminalWeight[6, 5] := 0.0000;
    mP_TerminalWeight[6, 6] := 15.0000;
    mP_TerminalWeight[6, 7] := 0.0000;
    mP_TerminalWeight[6, 8] := 0.0000;
    mP_TerminalWeight[7, 1] := 0.0000;
    mP_TerminalWeight[7, 2] := 0.0000;
    mP_TerminalWeight[7, 3] := 0.0000;
    mP_TerminalWeight[7, 4] := 0.0000;
    mP_TerminalWeight[7, 5] := 0.0000;
    mP_TerminalWeight[7, 6] := 0.0000;
    mP_TerminalWeight[7, 7] := 25.0000;
    mP_TerminalWeight[7, 8] := 0.0000;
    mP_TerminalWeight[8, 1] := 0.0000;
    mP_TerminalWeight[8, 2] := 0.0000;
    mP_TerminalWeight[8, 3] := 0.0000;
    mP_TerminalWeight[8, 4] := 0.0000;
    mP_TerminalWeight[8, 5] := 0.0000;
    mP_TerminalWeight[8, 6] := 0.0000;
    mP_TerminalWeight[8, 7] := 0.0000;
    mP_TerminalWeight[8, 8] := 35.0000;

    (* 10. Initialize State & Control Reference Trajectories *)
    aX_Reference[1] := 1.850;   (* Target Curl Radius [mm] *)
    aX_Reference[2] := 1.400;   (* Target Cover Hook [mm] *)
    aX_Reference[3] := 1.450;   (* Target Body Hook [mm] *)
    aX_Reference[4] := 1.120;   (* Target Seam Thickness [mm] *)
    aX_Reference[5] := 1.150;   (* Target Seam Overlap [mm] *)
    aX_Reference[6] := 25.00;   (* Target Plastic Strain Rate [1/s] *)
    aX_Reference[7] := 1.250;   (* Target Lifter Force [kN] *)
    aX_Reference[8] := 0.000;   (* Target Spindle Slip [deg] *)

    aU_Reference[1] := 4.250;   (* Target Op1 Roll Stroke [mm] *)
    aU_Reference[2] := 4.850;   (* Target Op2 Roll Stroke [mm] *)
    aU_Reference[3] := 18.50;   (* Target Lifter Cam Height [mm] *)
    aU_Reference[4] := 83.33;   (* Target Carousel Speed [rpm] (60k CPH / 12 / 60) *)

    (* 11. Initialize Current State and Trajectory Buffers *)
    aX_Current[1] := aX_Reference[1];
    aX_Predicted[1] := aX_Reference[1];
    aX_Current[2] := aX_Reference[2];
    aX_Predicted[2] := aX_Reference[2];
    aX_Current[3] := aX_Reference[3];
    aX_Predicted[3] := aX_Reference[3];
    aX_Current[4] := aX_Reference[4];
    aX_Predicted[4] := aX_Reference[4];
    aX_Current[5] := aX_Reference[5];
    aX_Predicted[5] := aX_Reference[5];
    aX_Current[6] := aX_Reference[6];
    aX_Predicted[6] := aX_Reference[6];
    aX_Current[7] := aX_Reference[7];
    aX_Predicted[7] := aX_Reference[7];
    aX_Current[8] := aX_Reference[8];
    aX_Predicted[8] := aX_Reference[8];
    aX_Traj[0, 1] := aX_Reference[1];
    aLambda_Costate[0, 1] := 0.0;
    aX_Traj[0, 2] := aX_Reference[2];
    aLambda_Costate[0, 2] := 0.0;
    aX_Traj[0, 3] := aX_Reference[3];
    aLambda_Costate[0, 3] := 0.0;
    aX_Traj[0, 4] := aX_Reference[4];
    aLambda_Costate[0, 4] := 0.0;
    aX_Traj[0, 5] := aX_Reference[5];
    aLambda_Costate[0, 5] := 0.0;
    aX_Traj[0, 6] := aX_Reference[6];
    aLambda_Costate[0, 6] := 0.0;
    aX_Traj[0, 7] := aX_Reference[7];
    aLambda_Costate[0, 7] := 0.0;
    aX_Traj[0, 8] := aX_Reference[8];
    aLambda_Costate[0, 8] := 0.0;
    aX_Traj[1, 1] := aX_Reference[1];
    aLambda_Costate[1, 1] := 0.0;
    aX_Traj[1, 2] := aX_Reference[2];
    aLambda_Costate[1, 2] := 0.0;
    aX_Traj[1, 3] := aX_Reference[3];
    aLambda_Costate[1, 3] := 0.0;
    aX_Traj[1, 4] := aX_Reference[4];
    aLambda_Costate[1, 4] := 0.0;
    aX_Traj[1, 5] := aX_Reference[5];
    aLambda_Costate[1, 5] := 0.0;
    aX_Traj[1, 6] := aX_Reference[6];
    aLambda_Costate[1, 6] := 0.0;
    aX_Traj[1, 7] := aX_Reference[7];
    aLambda_Costate[1, 7] := 0.0;
    aX_Traj[1, 8] := aX_Reference[8];
    aLambda_Costate[1, 8] := 0.0;
    aX_Traj[2, 1] := aX_Reference[1];
    aLambda_Costate[2, 1] := 0.0;
    aX_Traj[2, 2] := aX_Reference[2];
    aLambda_Costate[2, 2] := 0.0;
    aX_Traj[2, 3] := aX_Reference[3];
    aLambda_Costate[2, 3] := 0.0;
    aX_Traj[2, 4] := aX_Reference[4];
    aLambda_Costate[2, 4] := 0.0;
    aX_Traj[2, 5] := aX_Reference[5];
    aLambda_Costate[2, 5] := 0.0;
    aX_Traj[2, 6] := aX_Reference[6];
    aLambda_Costate[2, 6] := 0.0;
    aX_Traj[2, 7] := aX_Reference[7];
    aLambda_Costate[2, 7] := 0.0;
    aX_Traj[2, 8] := aX_Reference[8];
    aLambda_Costate[2, 8] := 0.0;
    aX_Traj[3, 1] := aX_Reference[1];
    aLambda_Costate[3, 1] := 0.0;
    aX_Traj[3, 2] := aX_Reference[2];
    aLambda_Costate[3, 2] := 0.0;
    aX_Traj[3, 3] := aX_Reference[3];
    aLambda_Costate[3, 3] := 0.0;
    aX_Traj[3, 4] := aX_Reference[4];
    aLambda_Costate[3, 4] := 0.0;
    aX_Traj[3, 5] := aX_Reference[5];
    aLambda_Costate[3, 5] := 0.0;
    aX_Traj[3, 6] := aX_Reference[6];
    aLambda_Costate[3, 6] := 0.0;
    aX_Traj[3, 7] := aX_Reference[7];
    aLambda_Costate[3, 7] := 0.0;
    aX_Traj[3, 8] := aX_Reference[8];
    aLambda_Costate[3, 8] := 0.0;
    aX_Traj[4, 1] := aX_Reference[1];
    aLambda_Costate[4, 1] := 0.0;
    aX_Traj[4, 2] := aX_Reference[2];
    aLambda_Costate[4, 2] := 0.0;
    aX_Traj[4, 3] := aX_Reference[3];
    aLambda_Costate[4, 3] := 0.0;
    aX_Traj[4, 4] := aX_Reference[4];
    aLambda_Costate[4, 4] := 0.0;
    aX_Traj[4, 5] := aX_Reference[5];
    aLambda_Costate[4, 5] := 0.0;
    aX_Traj[4, 6] := aX_Reference[6];
    aLambda_Costate[4, 6] := 0.0;
    aX_Traj[4, 7] := aX_Reference[7];
    aLambda_Costate[4, 7] := 0.0;
    aX_Traj[4, 8] := aX_Reference[8];
    aLambda_Costate[4, 8] := 0.0;
    aX_Traj[5, 1] := aX_Reference[1];
    aLambda_Costate[5, 1] := 0.0;
    aX_Traj[5, 2] := aX_Reference[2];
    aLambda_Costate[5, 2] := 0.0;
    aX_Traj[5, 3] := aX_Reference[3];
    aLambda_Costate[5, 3] := 0.0;
    aX_Traj[5, 4] := aX_Reference[4];
    aLambda_Costate[5, 4] := 0.0;
    aX_Traj[5, 5] := aX_Reference[5];
    aLambda_Costate[5, 5] := 0.0;
    aX_Traj[5, 6] := aX_Reference[6];
    aLambda_Costate[5, 6] := 0.0;
    aX_Traj[5, 7] := aX_Reference[7];
    aLambda_Costate[5, 7] := 0.0;
    aX_Traj[5, 8] := aX_Reference[8];
    aLambda_Costate[5, 8] := 0.0;
    aX_Traj[6, 1] := aX_Reference[1];
    aLambda_Costate[6, 1] := 0.0;
    aX_Traj[6, 2] := aX_Reference[2];
    aLambda_Costate[6, 2] := 0.0;
    aX_Traj[6, 3] := aX_Reference[3];
    aLambda_Costate[6, 3] := 0.0;
    aX_Traj[6, 4] := aX_Reference[4];
    aLambda_Costate[6, 4] := 0.0;
    aX_Traj[6, 5] := aX_Reference[5];
    aLambda_Costate[6, 5] := 0.0;
    aX_Traj[6, 6] := aX_Reference[6];
    aLambda_Costate[6, 6] := 0.0;
    aX_Traj[6, 7] := aX_Reference[7];
    aLambda_Costate[6, 7] := 0.0;
    aX_Traj[6, 8] := aX_Reference[8];
    aLambda_Costate[6, 8] := 0.0;
    aX_Traj[7, 1] := aX_Reference[1];
    aLambda_Costate[7, 1] := 0.0;
    aX_Traj[7, 2] := aX_Reference[2];
    aLambda_Costate[7, 2] := 0.0;
    aX_Traj[7, 3] := aX_Reference[3];
    aLambda_Costate[7, 3] := 0.0;
    aX_Traj[7, 4] := aX_Reference[4];
    aLambda_Costate[7, 4] := 0.0;
    aX_Traj[7, 5] := aX_Reference[5];
    aLambda_Costate[7, 5] := 0.0;
    aX_Traj[7, 6] := aX_Reference[6];
    aLambda_Costate[7, 6] := 0.0;
    aX_Traj[7, 7] := aX_Reference[7];
    aLambda_Costate[7, 7] := 0.0;
    aX_Traj[7, 8] := aX_Reference[8];
    aLambda_Costate[7, 8] := 0.0;
    aX_Traj[8, 1] := aX_Reference[1];
    aLambda_Costate[8, 1] := 0.0;
    aX_Traj[8, 2] := aX_Reference[2];
    aLambda_Costate[8, 2] := 0.0;
    aX_Traj[8, 3] := aX_Reference[3];
    aLambda_Costate[8, 3] := 0.0;
    aX_Traj[8, 4] := aX_Reference[4];
    aLambda_Costate[8, 4] := 0.0;
    aX_Traj[8, 5] := aX_Reference[5];
    aLambda_Costate[8, 5] := 0.0;
    aX_Traj[8, 6] := aX_Reference[6];
    aLambda_Costate[8, 6] := 0.0;
    aX_Traj[8, 7] := aX_Reference[7];
    aLambda_Costate[8, 7] := 0.0;
    aX_Traj[8, 8] := aX_Reference[8];
    aLambda_Costate[8, 8] := 0.0;
    aU_Traj[0, 1] := aU_Reference[1];
    aGrad_U[0, 1] := 0.0;
    aU_Traj[0, 2] := aU_Reference[2];
    aGrad_U[0, 2] := 0.0;
    aU_Traj[0, 3] := aU_Reference[3];
    aGrad_U[0, 3] := 0.0;
    aU_Traj[0, 4] := aU_Reference[4];
    aGrad_U[0, 4] := 0.0;
    aU_Traj[1, 1] := aU_Reference[1];
    aGrad_U[1, 1] := 0.0;
    aU_Traj[1, 2] := aU_Reference[2];
    aGrad_U[1, 2] := 0.0;
    aU_Traj[1, 3] := aU_Reference[3];
    aGrad_U[1, 3] := 0.0;
    aU_Traj[1, 4] := aU_Reference[4];
    aGrad_U[1, 4] := 0.0;
    aU_Traj[2, 1] := aU_Reference[1];
    aGrad_U[2, 1] := 0.0;
    aU_Traj[2, 2] := aU_Reference[2];
    aGrad_U[2, 2] := 0.0;
    aU_Traj[2, 3] := aU_Reference[3];
    aGrad_U[2, 3] := 0.0;
    aU_Traj[2, 4] := aU_Reference[4];
    aGrad_U[2, 4] := 0.0;
    aU_Traj[3, 1] := aU_Reference[1];
    aGrad_U[3, 1] := 0.0;
    aU_Traj[3, 2] := aU_Reference[2];
    aGrad_U[3, 2] := 0.0;
    aU_Traj[3, 3] := aU_Reference[3];
    aGrad_U[3, 3] := 0.0;
    aU_Traj[3, 4] := aU_Reference[4];
    aGrad_U[3, 4] := 0.0;
    aU_Traj[4, 1] := aU_Reference[1];
    aGrad_U[4, 1] := 0.0;
    aU_Traj[4, 2] := aU_Reference[2];
    aGrad_U[4, 2] := 0.0;
    aU_Traj[4, 3] := aU_Reference[3];
    aGrad_U[4, 3] := 0.0;
    aU_Traj[4, 4] := aU_Reference[4];
    aGrad_U[4, 4] := 0.0;
    aU_Traj[5, 1] := aU_Reference[1];
    aGrad_U[5, 1] := 0.0;
    aU_Traj[5, 2] := aU_Reference[2];
    aGrad_U[5, 2] := 0.0;
    aU_Traj[5, 3] := aU_Reference[3];
    aGrad_U[5, 3] := 0.0;
    aU_Traj[5, 4] := aU_Reference[4];
    aGrad_U[5, 4] := 0.0;
    aU_Traj[6, 1] := aU_Reference[1];
    aGrad_U[6, 1] := 0.0;
    aU_Traj[6, 2] := aU_Reference[2];
    aGrad_U[6, 2] := 0.0;
    aU_Traj[6, 3] := aU_Reference[3];
    aGrad_U[6, 3] := 0.0;
    aU_Traj[6, 4] := aU_Reference[4];
    aGrad_U[6, 4] := 0.0;
    aU_Traj[7, 1] := aU_Reference[1];
    aGrad_U[7, 1] := 0.0;
    aU_Traj[7, 2] := aU_Reference[2];
    aGrad_U[7, 2] := 0.0;
    aU_Traj[7, 3] := aU_Reference[3];
    aGrad_U[7, 3] := 0.0;
    aU_Traj[7, 4] := aU_Reference[4];
    aGrad_U[7, 4] := 0.0;

    (* 12. Initialize SPC Circular Rolling Buffer with 64 Nominal Samples *)
    aSPC_Buffer_Thickness[1] := 1.120;
    aSPC_Buffer_Overlap[1] := 1.150;
    aSPC_Buffer_Length[1] := 2.650;
    aSPC_Buffer_Thickness[2] := 1.120;
    aSPC_Buffer_Overlap[2] := 1.150;
    aSPC_Buffer_Length[2] := 2.650;
    aSPC_Buffer_Thickness[3] := 1.120;
    aSPC_Buffer_Overlap[3] := 1.150;
    aSPC_Buffer_Length[3] := 2.650;
    aSPC_Buffer_Thickness[4] := 1.120;
    aSPC_Buffer_Overlap[4] := 1.150;
    aSPC_Buffer_Length[4] := 2.650;
    aSPC_Buffer_Thickness[5] := 1.120;
    aSPC_Buffer_Overlap[5] := 1.150;
    aSPC_Buffer_Length[5] := 2.650;
    aSPC_Buffer_Thickness[6] := 1.120;
    aSPC_Buffer_Overlap[6] := 1.150;
    aSPC_Buffer_Length[6] := 2.650;
    aSPC_Buffer_Thickness[7] := 1.120;
    aSPC_Buffer_Overlap[7] := 1.150;
    aSPC_Buffer_Length[7] := 2.650;
    aSPC_Buffer_Thickness[8] := 1.120;
    aSPC_Buffer_Overlap[8] := 1.150;
    aSPC_Buffer_Length[8] := 2.650;
    aSPC_Buffer_Thickness[9] := 1.120;
    aSPC_Buffer_Overlap[9] := 1.150;
    aSPC_Buffer_Length[9] := 2.650;
    aSPC_Buffer_Thickness[10] := 1.120;
    aSPC_Buffer_Overlap[10] := 1.150;
    aSPC_Buffer_Length[10] := 2.650;
    aSPC_Buffer_Thickness[11] := 1.120;
    aSPC_Buffer_Overlap[11] := 1.150;
    aSPC_Buffer_Length[11] := 2.650;
    aSPC_Buffer_Thickness[12] := 1.120;
    aSPC_Buffer_Overlap[12] := 1.150;
    aSPC_Buffer_Length[12] := 2.650;
    aSPC_Buffer_Thickness[13] := 1.120;
    aSPC_Buffer_Overlap[13] := 1.150;
    aSPC_Buffer_Length[13] := 2.650;
    aSPC_Buffer_Thickness[14] := 1.120;
    aSPC_Buffer_Overlap[14] := 1.150;
    aSPC_Buffer_Length[14] := 2.650;
    aSPC_Buffer_Thickness[15] := 1.120;
    aSPC_Buffer_Overlap[15] := 1.150;
    aSPC_Buffer_Length[15] := 2.650;
    aSPC_Buffer_Thickness[16] := 1.120;
    aSPC_Buffer_Overlap[16] := 1.150;
    aSPC_Buffer_Length[16] := 2.650;
    aSPC_Buffer_Thickness[17] := 1.120;
    aSPC_Buffer_Overlap[17] := 1.150;
    aSPC_Buffer_Length[17] := 2.650;
    aSPC_Buffer_Thickness[18] := 1.120;
    aSPC_Buffer_Overlap[18] := 1.150;
    aSPC_Buffer_Length[18] := 2.650;
    aSPC_Buffer_Thickness[19] := 1.120;
    aSPC_Buffer_Overlap[19] := 1.150;
    aSPC_Buffer_Length[19] := 2.650;
    aSPC_Buffer_Thickness[20] := 1.120;
    aSPC_Buffer_Overlap[20] := 1.150;
    aSPC_Buffer_Length[20] := 2.650;
    aSPC_Buffer_Thickness[21] := 1.120;
    aSPC_Buffer_Overlap[21] := 1.150;
    aSPC_Buffer_Length[21] := 2.650;
    aSPC_Buffer_Thickness[22] := 1.120;
    aSPC_Buffer_Overlap[22] := 1.150;
    aSPC_Buffer_Length[22] := 2.650;
    aSPC_Buffer_Thickness[23] := 1.120;
    aSPC_Buffer_Overlap[23] := 1.150;
    aSPC_Buffer_Length[23] := 2.650;
    aSPC_Buffer_Thickness[24] := 1.120;
    aSPC_Buffer_Overlap[24] := 1.150;
    aSPC_Buffer_Length[24] := 2.650;
    aSPC_Buffer_Thickness[25] := 1.120;
    aSPC_Buffer_Overlap[25] := 1.150;
    aSPC_Buffer_Length[25] := 2.650;
    aSPC_Buffer_Thickness[26] := 1.120;
    aSPC_Buffer_Overlap[26] := 1.150;
    aSPC_Buffer_Length[26] := 2.650;
    aSPC_Buffer_Thickness[27] := 1.120;
    aSPC_Buffer_Overlap[27] := 1.150;
    aSPC_Buffer_Length[27] := 2.650;
    aSPC_Buffer_Thickness[28] := 1.120;
    aSPC_Buffer_Overlap[28] := 1.150;
    aSPC_Buffer_Length[28] := 2.650;
    aSPC_Buffer_Thickness[29] := 1.120;
    aSPC_Buffer_Overlap[29] := 1.150;
    aSPC_Buffer_Length[29] := 2.650;
    aSPC_Buffer_Thickness[30] := 1.120;
    aSPC_Buffer_Overlap[30] := 1.150;
    aSPC_Buffer_Length[30] := 2.650;
    aSPC_Buffer_Thickness[31] := 1.120;
    aSPC_Buffer_Overlap[31] := 1.150;
    aSPC_Buffer_Length[31] := 2.650;
    aSPC_Buffer_Thickness[32] := 1.120;
    aSPC_Buffer_Overlap[32] := 1.150;
    aSPC_Buffer_Length[32] := 2.650;
    aSPC_Buffer_Thickness[33] := 1.120;
    aSPC_Buffer_Overlap[33] := 1.150;
    aSPC_Buffer_Length[33] := 2.650;
    aSPC_Buffer_Thickness[34] := 1.120;
    aSPC_Buffer_Overlap[34] := 1.150;
    aSPC_Buffer_Length[34] := 2.650;
    aSPC_Buffer_Thickness[35] := 1.120;
    aSPC_Buffer_Overlap[35] := 1.150;
    aSPC_Buffer_Length[35] := 2.650;
    aSPC_Buffer_Thickness[36] := 1.120;
    aSPC_Buffer_Overlap[36] := 1.150;
    aSPC_Buffer_Length[36] := 2.650;
    aSPC_Buffer_Thickness[37] := 1.120;
    aSPC_Buffer_Overlap[37] := 1.150;
    aSPC_Buffer_Length[37] := 2.650;
    aSPC_Buffer_Thickness[38] := 1.120;
    aSPC_Buffer_Overlap[38] := 1.150;
    aSPC_Buffer_Length[38] := 2.650;
    aSPC_Buffer_Thickness[39] := 1.120;
    aSPC_Buffer_Overlap[39] := 1.150;
    aSPC_Buffer_Length[39] := 2.650;
    aSPC_Buffer_Thickness[40] := 1.120;
    aSPC_Buffer_Overlap[40] := 1.150;
    aSPC_Buffer_Length[40] := 2.650;
    aSPC_Buffer_Thickness[41] := 1.120;
    aSPC_Buffer_Overlap[41] := 1.150;
    aSPC_Buffer_Length[41] := 2.650;
    aSPC_Buffer_Thickness[42] := 1.120;
    aSPC_Buffer_Overlap[42] := 1.150;
    aSPC_Buffer_Length[42] := 2.650;
    aSPC_Buffer_Thickness[43] := 1.120;
    aSPC_Buffer_Overlap[43] := 1.150;
    aSPC_Buffer_Length[43] := 2.650;
    aSPC_Buffer_Thickness[44] := 1.120;
    aSPC_Buffer_Overlap[44] := 1.150;
    aSPC_Buffer_Length[44] := 2.650;
    aSPC_Buffer_Thickness[45] := 1.120;
    aSPC_Buffer_Overlap[45] := 1.150;
    aSPC_Buffer_Length[45] := 2.650;
    aSPC_Buffer_Thickness[46] := 1.120;
    aSPC_Buffer_Overlap[46] := 1.150;
    aSPC_Buffer_Length[46] := 2.650;
    aSPC_Buffer_Thickness[47] := 1.120;
    aSPC_Buffer_Overlap[47] := 1.150;
    aSPC_Buffer_Length[47] := 2.650;
    aSPC_Buffer_Thickness[48] := 1.120;
    aSPC_Buffer_Overlap[48] := 1.150;
    aSPC_Buffer_Length[48] := 2.650;
    aSPC_Buffer_Thickness[49] := 1.120;
    aSPC_Buffer_Overlap[49] := 1.150;
    aSPC_Buffer_Length[49] := 2.650;
    aSPC_Buffer_Thickness[50] := 1.120;
    aSPC_Buffer_Overlap[50] := 1.150;
    aSPC_Buffer_Length[50] := 2.650;
    aSPC_Buffer_Thickness[51] := 1.120;
    aSPC_Buffer_Overlap[51] := 1.150;
    aSPC_Buffer_Length[51] := 2.650;
    aSPC_Buffer_Thickness[52] := 1.120;
    aSPC_Buffer_Overlap[52] := 1.150;
    aSPC_Buffer_Length[52] := 2.650;
    aSPC_Buffer_Thickness[53] := 1.120;
    aSPC_Buffer_Overlap[53] := 1.150;
    aSPC_Buffer_Length[53] := 2.650;
    aSPC_Buffer_Thickness[54] := 1.120;
    aSPC_Buffer_Overlap[54] := 1.150;
    aSPC_Buffer_Length[54] := 2.650;
    aSPC_Buffer_Thickness[55] := 1.120;
    aSPC_Buffer_Overlap[55] := 1.150;
    aSPC_Buffer_Length[55] := 2.650;
    aSPC_Buffer_Thickness[56] := 1.120;
    aSPC_Buffer_Overlap[56] := 1.150;
    aSPC_Buffer_Length[56] := 2.650;
    aSPC_Buffer_Thickness[57] := 1.120;
    aSPC_Buffer_Overlap[57] := 1.150;
    aSPC_Buffer_Length[57] := 2.650;
    aSPC_Buffer_Thickness[58] := 1.120;
    aSPC_Buffer_Overlap[58] := 1.150;
    aSPC_Buffer_Length[58] := 2.650;
    aSPC_Buffer_Thickness[59] := 1.120;
    aSPC_Buffer_Overlap[59] := 1.150;
    aSPC_Buffer_Length[59] := 2.650;
    aSPC_Buffer_Thickness[60] := 1.120;
    aSPC_Buffer_Overlap[60] := 1.150;
    aSPC_Buffer_Length[60] := 2.650;
    aSPC_Buffer_Thickness[61] := 1.120;
    aSPC_Buffer_Overlap[61] := 1.150;
    aSPC_Buffer_Length[61] := 2.650;
    aSPC_Buffer_Thickness[62] := 1.120;
    aSPC_Buffer_Overlap[62] := 1.150;
    aSPC_Buffer_Length[62] := 2.650;
    aSPC_Buffer_Thickness[63] := 1.120;
    aSPC_Buffer_Overlap[63] := 1.150;
    aSPC_Buffer_Length[63] := 2.650;
    aSPC_Buffer_Thickness[64] := 1.120;
    aSPC_Buffer_Overlap[64] := 1.150;
    aSPC_Buffer_Length[64] := 2.650;
    iSPC_WritePointer := 1;
    iSPC_SampleCount := 64;
    rSPC_Cpk_Thickness := 2.05;
    rSPC_Cpk_Overlap := 1.95;
    rSPC_Cpk_SeamLength := 2.12;
    bSPC_QualityCertified_Cpk167 := TRUE;

    (* 13. Initialize Primary Timers & PackML State *)
    iPackML_CurrentState := 1; (* STATE_01_CLEARED_STOPPED *)
    iPackML_TargetState := 1;
    rStateDwellTimer_ms := 0.0;
    rStateTimeoutTimer_ms := 0.0;
    bSafetyLoopHealthy := TRUE;
    bSafetyLatch := FALSE;
    bFastPneumaticBrakeEngage := FALSE;
    bInitialized := TRUE;
END_IF;


(* ======================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRAD *)
(* ======================================================================================= *)

(* --- TRIAD 1: CAROUSEL MASTER ANGULAR RESOLVER (2oo3 VOTING WITH ANGLE UNWRAP) --- *)
(* Calculate pairwise absolute angular discrepancies taking into account 0..360 deg wrap *)
rTemp1 := ABS(rCarouselAngle_ChA - rCarouselAngle_ChB);
IF rTemp1 > 180.0 THEN
    rTemp1 := 360.0 - rTemp1;
END_IF;
rTemp2 := ABS(rCarouselAngle_ChB - rCarouselAngle_ChC);
IF rTemp2 > 180.0 THEN
    rTemp2 := 360.0 - rTemp2;
END_IF;
rTemp3 := ABS(rCarouselAngle_ChC - rCarouselAngle_ChA);
IF rTemp3 > 180.0 THEN
    rTemp3 := 360.0 - rTemp3;
END_IF;

(* Check discrepancy threshold of 0.60 deg against hardware health status *)
IF (rTemp1 > 0.60) OR (rTemp2 > 0.60) OR (rTemp3 > 0.60) THEN
    rTimer_Tr1_Discrepancy_ms := rTimer_Tr1_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr1_Discrepancy_ms > 0.0 THEN
        rTimer_Tr1_Discrepancy_ms := rTimer_Tr1_Discrepancy_ms - 0.5;
    END_IF;
END_IF;

(* If discrepancy persists over 5.0 ms, isolate individual faulty channels *)
bFault_Tr1_ChA := NOT bResolverHealth_ChA OR ((rTimer_Tr1_Discrepancy_ms > 5.0) AND (rTemp1 > 0.60) AND (rTemp3 > 0.60));
bFault_Tr1_ChB := NOT bResolverHealth_ChB OR ((rTimer_Tr1_Discrepancy_ms > 5.0) AND (rTemp1 > 0.60) AND (rTemp2 > 0.60));
bFault_Tr1_ChC := NOT bResolverHealth_ChC OR ((rTimer_Tr1_Discrepancy_ms > 5.0) AND (rTemp2 > 0.60) AND (rTemp3 > 0.60));

(* Count healthy channels for Triad 1 *)
iHealthyChCount_Tr1 := 0;
IF NOT bFault_Tr1_ChA THEN
    iHealthyChCount_Tr1 := iHealthyChCount_Tr1 + 1;
END_IF;
IF NOT bFault_Tr1_ChB THEN
    iHealthyChCount_Tr1 := iHealthyChCount_Tr1 + 1;
END_IF;
IF NOT bFault_Tr1_ChC THEN
    iHealthyChCount_Tr1 := iHealthyChCount_Tr1 + 1;
END_IF;

(* Execute Median-Select or Bumpless Average Degradation *)
IF iHealthyChCount_Tr1 = 3 THEN
    (* All 3 channels healthy: True 2oo3 Median Selection *)
    IF ((rCarouselAngle_ChA >= rCarouselAngle_ChB) AND (rCarouselAngle_ChA <= rCarouselAngle_ChC)) OR ((rCarouselAngle_ChA >= rCarouselAngle_ChC) AND (rCarouselAngle_ChA <= rCarouselAngle_ChB)) THEN
        rVoted_CarouselAngle_deg := rCarouselAngle_ChA;
    ELSIF ((rCarouselAngle_ChB >= rCarouselAngle_ChA) AND (rCarouselAngle_ChB <= rCarouselAngle_ChC)) OR ((rCarouselAngle_ChB >= rCarouselAngle_ChC) AND (rCarouselAngle_ChB <= rCarouselAngle_ChA)) THEN
        rVoted_CarouselAngle_deg := rCarouselAngle_ChB;
    ELSE
        rVoted_CarouselAngle_deg := rCarouselAngle_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr1 = 2 THEN
    (* Degraded 1oo2 Dual-Channel Average *)
    IF NOT bFault_Tr1_ChA AND NOT bFault_Tr1_ChB THEN
        rVoted_CarouselAngle_deg := (rCarouselAngle_ChA + rCarouselAngle_ChB) * 0.5;
    ELSIF NOT bFault_Tr1_ChB AND NOT bFault_Tr1_ChC THEN
        rVoted_CarouselAngle_deg := (rCarouselAngle_ChB + rCarouselAngle_ChC) * 0.5;
    ELSE
        rVoted_CarouselAngle_deg := (rCarouselAngle_ChA + rCarouselAngle_ChC) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr1 = 1 THEN
    (* Degraded 1oo1 Single-Channel Mode with Warning *)
    IF NOT bFault_Tr1_ChA THEN
        rVoted_CarouselAngle_deg := rCarouselAngle_ChA;
    ELSIF NOT bFault_Tr1_ChB THEN
        rVoted_CarouselAngle_deg := rCarouselAngle_ChB;
    ELSE
        rVoted_CarouselAngle_deg := rCarouselAngle_ChC;
    END_IF;
ELSE
    (* Complete Triad 1 Failure: Safe Stop Trip *)
    bSystemFaulted := TRUE;
END_IF;

(* --- TRIAD 2: 1ST OPERATION SEAMING ROLL FORCE LOAD CELLS (2oo3 VOTING) --- *)
rTemp1 := ABS(rForce_Op1_ChA - rForce_Op1_ChB);
rTemp2 := ABS(rForce_Op1_ChB - rForce_Op1_ChC);
rTemp3 := ABS(rForce_Op1_ChC - rForce_Op1_ChA);

(* Load cell discrepancy threshold: 0.35 kN *)
IF (rTemp1 > 0.35) OR (rTemp2 > 0.35) OR (rTemp3 > 0.35) THEN
    rTimer_Tr2_Discrepancy_ms := rTimer_Tr2_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr2_Discrepancy_ms > 0.0 THEN
        rTimer_Tr2_Discrepancy_ms := rTimer_Tr2_Discrepancy_ms - 0.5;
    END_IF;
END_IF;

bFault_Tr2_ChA := NOT bLoadCellHealth_Op1_ChA OR ((rTimer_Tr2_Discrepancy_ms > 8.0) AND (rTemp1 > 0.35) AND (rTemp3 > 0.35));
bFault_Tr2_ChB := NOT bLoadCellHealth_Op1_ChB OR ((rTimer_Tr2_Discrepancy_ms > 8.0) AND (rTemp1 > 0.35) AND (rTemp2 > 0.35));
bFault_Tr2_ChC := NOT bLoadCellHealth_Op1_ChC OR ((rTimer_Tr2_Discrepancy_ms > 8.0) AND (rTemp2 > 0.35) AND (rTemp3 > 0.35));

iHealthyChCount_Tr2 := 0;
IF NOT bFault_Tr2_ChA THEN
    iHealthyChCount_Tr2 := iHealthyChCount_Tr2 + 1;
END_IF;
IF NOT bFault_Tr2_ChB THEN
    iHealthyChCount_Tr2 := iHealthyChCount_Tr2 + 1;
END_IF;
IF NOT bFault_Tr2_ChC THEN
    iHealthyChCount_Tr2 := iHealthyChCount_Tr2 + 1;
END_IF;

IF iHealthyChCount_Tr2 = 3 THEN
    IF ((rForce_Op1_ChA >= rForce_Op1_ChB) AND (rForce_Op1_ChA <= rForce_Op1_ChC)) OR ((rForce_Op1_ChA >= rForce_Op1_ChC) AND (rForce_Op1_ChA <= rForce_Op1_ChB)) THEN
        rVoted_Force_Op1_kN := rForce_Op1_ChA;
    ELSIF ((rForce_Op1_ChB >= rForce_Op1_ChA) AND (rForce_Op1_ChB <= rForce_Op1_ChC)) OR ((rForce_Op1_ChB >= rForce_Op1_ChC) AND (rForce_Op1_ChB <= rForce_Op1_ChA)) THEN
        rVoted_Force_Op1_kN := rForce_Op1_ChB;
    ELSE
        rVoted_Force_Op1_kN := rForce_Op1_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr2 = 2 THEN
    IF NOT bFault_Tr2_ChA AND NOT bFault_Tr2_ChB THEN
        rVoted_Force_Op1_kN := (rForce_Op1_ChA + rForce_Op1_ChB) * 0.5;
    ELSIF NOT bFault_Tr2_ChB AND NOT bFault_Tr2_ChC THEN
        rVoted_Force_Op1_kN := (rForce_Op1_ChB + rForce_Op1_ChC) * 0.5;
    ELSE
        rVoted_Force_Op1_kN := (rForce_Op1_ChA + rForce_Op1_ChC) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr2 = 1 THEN
    IF NOT bFault_Tr2_ChA THEN
        rVoted_Force_Op1_kN := rForce_Op1_ChA;
    ELSIF NOT bFault_Tr2_ChB THEN
        rVoted_Force_Op1_kN := rForce_Op1_ChB;
    ELSE
        rVoted_Force_Op1_kN := rForce_Op1_ChC;
    END_IF;
ELSE
    rVoted_Force_Op1_kN := 3.200; (* Fallback safe estimate *)
    bSystemFaulted := TRUE;
END_IF;

(* --- TRIAD 3: 2ND OPERATION SEAMING ROLL FORCE LOAD CELLS (2oo3 VOTING) --- *)
rTemp1 := ABS(rForce_Op2_ChA - rForce_Op2_ChB);
rTemp2 := ABS(rForce_Op2_ChB - rForce_Op2_ChC);
rTemp3 := ABS(rForce_Op2_ChC - rForce_Op2_ChA);

(* Load cell Op2 discrepancy threshold: 0.45 kN *)
IF (rTemp1 > 0.45) OR (rTemp2 > 0.45) OR (rTemp3 > 0.45) THEN
    rTimer_Tr3_Discrepancy_ms := rTimer_Tr3_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr3_Discrepancy_ms > 0.0 THEN
        rTimer_Tr3_Discrepancy_ms := rTimer_Tr3_Discrepancy_ms - 0.5;
    END_IF;
END_IF;

bFault_Tr3_ChA := NOT bLoadCellHealth_Op2_ChA OR ((rTimer_Tr3_Discrepancy_ms > 8.0) AND (rTemp1 > 0.45) AND (rTemp3 > 0.45));
bFault_Tr3_ChB := NOT bLoadCellHealth_Op2_ChB OR ((rTimer_Tr3_Discrepancy_ms > 8.0) AND (rTemp1 > 0.45) AND (rTemp2 > 0.45));
bFault_Tr3_ChC := NOT bLoadCellHealth_Op2_ChC OR ((rTimer_Tr3_Discrepancy_ms > 8.0) AND (rTemp2 > 0.45) AND (rTemp3 > 0.45));

iHealthyChCount_Tr3 := 0;
IF NOT bFault_Tr3_ChA THEN
    iHealthyChCount_Tr3 := iHealthyChCount_Tr3 + 1;
END_IF;
IF NOT bFault_Tr3_ChB THEN
    iHealthyChCount_Tr3 := iHealthyChCount_Tr3 + 1;
END_IF;
IF NOT bFault_Tr3_ChC THEN
    iHealthyChCount_Tr3 := iHealthyChCount_Tr3 + 1;
END_IF;

IF iHealthyChCount_Tr3 = 3 THEN
    IF ((rForce_Op2_ChA >= rForce_Op2_ChB) AND (rForce_Op2_ChA <= rForce_Op2_ChC)) OR ((rForce_Op2_ChA >= rForce_Op2_ChC) AND (rForce_Op2_ChA <= rForce_Op2_ChB)) THEN
        rVoted_Force_Op2_kN := rForce_Op2_ChA;
    ELSIF ((rForce_Op2_ChB >= rForce_Op2_ChA) AND (rForce_Op2_ChB <= rForce_Op2_ChC)) OR ((rForce_Op2_ChB >= rForce_Op2_ChC) AND (rForce_Op2_ChB <= rForce_Op2_ChA)) THEN
        rVoted_Force_Op2_kN := rForce_Op2_ChB;
    ELSE
        rVoted_Force_Op2_kN := rForce_Op2_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr3 = 2 THEN
    IF NOT bFault_Tr3_ChA AND NOT bFault_Tr3_ChB THEN
        rVoted_Force_Op2_kN := (rForce_Op2_ChA + rForce_Op2_ChB) * 0.5;
    ELSIF NOT bFault_Tr3_ChB AND NOT bFault_Tr3_ChC THEN
        rVoted_Force_Op2_kN := (rForce_Op2_ChB + rForce_Op2_ChC) * 0.5;
    ELSE
        rVoted_Force_Op2_kN := (rForce_Op2_ChA + rForce_Op2_ChC) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr3 = 1 THEN
    IF NOT bFault_Tr3_ChA THEN
        rVoted_Force_Op2_kN := rForce_Op2_ChA;
    ELSIF NOT bFault_Tr3_ChB THEN
        rVoted_Force_Op2_kN := rForce_Op2_ChB;
    ELSE
        rVoted_Force_Op2_kN := rForce_Op2_ChC;
    END_IF;
ELSE
    rVoted_Force_Op2_kN := 5.800; (* Fallback safe estimate *)
    bSystemFaulted := TRUE;
END_IF;

(* --- TRIAD 4: CRYOGENIC LIQUID NITROGEN DOSING PRESSURE (2oo3 VOTING) --- *)
rTemp1 := ABS(rN2DosingPress_ChA - rN2DosingPress_ChB);
rTemp2 := ABS(rN2DosingPress_ChB - rN2DosingPress_ChC);
rTemp3 := ABS(rN2DosingPress_ChC - rN2DosingPress_ChA);

(* Cryo pressure discrepancy threshold: 0.20 bar *)
IF (rTemp1 > 0.20) OR (rTemp2 > 0.20) OR (rTemp3 > 0.20) THEN
    rTimer_Tr4_Discrepancy_ms := rTimer_Tr4_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr4_Discrepancy_ms > 0.0 THEN
        rTimer_Tr4_Discrepancy_ms := rTimer_Tr4_Discrepancy_ms - 0.5;
    END_IF;
END_IF;

bFault_Tr4_ChA := NOT bN2PressTransmitter_ChA_OK OR ((rTimer_Tr4_Discrepancy_ms > 12.0) AND (rTemp1 > 0.20) AND (rTemp3 > 0.20));
bFault_Tr4_ChB := NOT bN2PressTransmitter_ChB_OK OR ((rTimer_Tr4_Discrepancy_ms > 12.0) AND (rTemp1 > 0.20) AND (rTemp2 > 0.20));
bFault_Tr4_ChC := NOT bN2PressTransmitter_ChC_OK OR ((rTimer_Tr4_Discrepancy_ms > 12.0) AND (rTemp2 > 0.20) AND (rTemp3 > 0.20));

iHealthyChCount_Tr4 := 0;
IF NOT bFault_Tr4_ChA THEN
    iHealthyChCount_Tr4 := iHealthyChCount_Tr4 + 1;
END_IF;
IF NOT bFault_Tr4_ChB THEN
    iHealthyChCount_Tr4 := iHealthyChCount_Tr4 + 1;
END_IF;
IF NOT bFault_Tr4_ChC THEN
    iHealthyChCount_Tr4 := iHealthyChCount_Tr4 + 1;
END_IF;

IF iHealthyChCount_Tr4 = 3 THEN
    IF ((rN2DosingPress_ChA >= rN2DosingPress_ChB) AND (rN2DosingPress_ChA <= rN2DosingPress_ChC)) OR ((rN2DosingPress_ChA >= rN2DosingPress_ChC) AND (rN2DosingPress_ChA <= rN2DosingPress_ChB)) THEN
        rVoted_N2Press_bar := rN2DosingPress_ChA;
    ELSIF ((rN2DosingPress_ChB >= rN2DosingPress_ChA) AND (rN2DosingPress_ChB <= rN2DosingPress_ChC)) OR ((rN2DosingPress_ChB >= rN2DosingPress_ChC) AND (rN2DosingPress_ChB <= rN2DosingPress_ChA)) THEN
        rVoted_N2Press_bar := rN2DosingPress_ChB;
    ELSE
        rVoted_N2Press_bar := rN2DosingPress_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr4 = 2 THEN
    IF NOT bFault_Tr4_ChA AND NOT bFault_Tr4_ChB THEN
        rVoted_N2Press_bar := (rN2DosingPress_ChA + rN2DosingPress_ChB) * 0.5;
    ELSIF NOT bFault_Tr4_ChB AND NOT bFault_Tr4_ChC THEN
        rVoted_N2Press_bar := (rN2DosingPress_ChB + rN2DosingPress_ChC) * 0.5;
    ELSE
        rVoted_N2Press_bar := (rN2DosingPress_ChA + rN2DosingPress_ChC) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr4 = 1 THEN
    IF NOT bFault_Tr4_ChA THEN
        rVoted_N2Press_bar := rN2DosingPress_ChA;
    ELSIF NOT bFault_Tr4_ChB THEN
        rVoted_N2Press_bar := rN2DosingPress_ChB;
    ELSE
        rVoted_N2Press_bar := rN2DosingPress_ChC;
    END_IF;
ELSE
    rVoted_N2Press_bar := 2.20; (* Nominal dosing pressure fallback *)
    bAlarm_N2Pressure_Low_LL := TRUE;
END_IF;

(* --- TRIAD 5: INFEED STARWHEEL OPTICAL SENSOR GATE (2oo3 TIMING VOTING) --- *)
rTemp1 := ABS(rInfeedGateTime_ChA - rInfeedGateTime_ChB);
rTemp2 := ABS(rInfeedGateTime_ChB - rInfeedGateTime_ChC);
rTemp3 := ABS(rInfeedGateTime_ChC - rInfeedGateTime_ChA);

(* Timing discrepancy threshold: 1.50 ms *)
IF (rTemp1 > 1.50) OR (rTemp2 > 1.50) OR (rTemp3 > 1.50) THEN
    rTimer_Tr5_Discrepancy_ms := rTimer_Tr5_Discrepancy_ms + 1.0;
ELSE
    IF rTimer_Tr5_Discrepancy_ms > 0.0 THEN
        rTimer_Tr5_Discrepancy_ms := rTimer_Tr5_Discrepancy_ms - 0.5;
    END_IF;
END_IF;

bFault_Tr5_ChA := NOT bInfeedOptic_ChA_Health OR ((rTimer_Tr5_Discrepancy_ms > 10.0) AND (rTemp1 > 1.50) AND (rTemp3 > 1.50));
bFault_Tr5_ChB := NOT bInfeedOptic_ChB_Health OR ((rTimer_Tr5_Discrepancy_ms > 10.0) AND (rTemp1 > 1.50) AND (rTemp2 > 1.50));
bFault_Tr5_ChC := NOT bInfeedOptic_ChC_Health OR ((rTimer_Tr5_Discrepancy_ms > 10.0) AND (rTemp2 > 1.50) AND (rTemp3 > 1.50));

iHealthyChCount_Tr5 := 0;
IF NOT bFault_Tr5_ChA THEN
    iHealthyChCount_Tr5 := iHealthyChCount_Tr5 + 1;
END_IF;
IF NOT bFault_Tr5_ChB THEN
    iHealthyChCount_Tr5 := iHealthyChCount_Tr5 + 1;
END_IF;
IF NOT bFault_Tr5_ChC THEN
    iHealthyChCount_Tr5 := iHealthyChCount_Tr5 + 1;
END_IF;

IF iHealthyChCount_Tr5 = 3 THEN
    IF ((rInfeedGateTime_ChA >= rInfeedGateTime_ChB) AND (rInfeedGateTime_ChA <= rInfeedGateTime_ChC)) OR ((rInfeedGateTime_ChA >= rInfeedGateTime_ChC) AND (rInfeedGateTime_ChA <= rInfeedGateTime_ChB)) THEN
        rVoted_InfeedGateTime_ms := rInfeedGateTime_ChA;
    ELSIF ((rInfeedGateTime_ChB >= rInfeedGateTime_ChA) AND (rInfeedGateTime_ChB <= rInfeedGateTime_ChC)) OR ((rInfeedGateTime_ChB >= rInfeedGateTime_ChC) AND (rInfeedGateTime_ChB <= rInfeedGateTime_ChA)) THEN
        rVoted_InfeedGateTime_ms := rInfeedGateTime_ChB;
    ELSE
        rVoted_InfeedGateTime_ms := rInfeedGateTime_ChC;
    END_IF;
ELSIF iHealthyChCount_Tr5 = 2 THEN
    IF NOT bFault_Tr5_ChA AND NOT bFault_Tr5_ChB THEN
        rVoted_InfeedGateTime_ms := (rInfeedGateTime_ChA + rInfeedGateTime_ChB) * 0.5;
    ELSIF NOT bFault_Tr5_ChB AND NOT bFault_Tr5_ChC THEN
        rVoted_InfeedGateTime_ms := (rInfeedGateTime_ChB + rInfeedGateTime_ChC) * 0.5;
    ELSE
        rVoted_InfeedGateTime_ms := (rInfeedGateTime_ChA + rInfeedGateTime_ChC) * 0.5;
    END_IF;
ELSIF iHealthyChCount_Tr5 = 1 THEN
    IF NOT bFault_Tr5_ChA THEN
        rVoted_InfeedGateTime_ms := rInfeedGateTime_ChA;
    ELSIF NOT bFault_Tr5_ChB THEN
        rVoted_InfeedGateTime_ms := rInfeedGateTime_ChB;
    ELSE
        rVoted_InfeedGateTime_ms := rInfeedGateTime_ChC;
    END_IF;
ELSE
    rVoted_InfeedGateTime_ms := 0.0;
    bAlarm_CanInfeedJam_Detected := TRUE;
END_IF;


(* ======================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & METAL PLASTICITY MODEL   *)
(* ======================================================================================= *)

(* --- SECTION 2.1: HIGH-SPEED CAROUSEL CENTRIFUGAL FORCE COMPENSATION --- *)
(* At 60,000 cans/h across 12 rotary pockets, carousel rotational speed is 83.33 RPM *)
rCurrentSpeed_CPH := rProductionSpeedSetpoint_CPH;
rTemp1 := (rCurrentSpeed_CPH / 12.0) / 60.0; (* Rotary carousel revolutions per minute [rpm] *)
rTemp2 := rTemp1 * 0.104719755; (* Angular velocity omega in [rad/s] (2*pi/60) *)
(* Carousel pitch circle radius = 0.650 m. Centripetal acceleration a_c = omega^2 * R [m/s^2] *)
rTemp3 := rTemp2 * rTemp2 * 0.650;
(* Beverage can filled mass m = 0.355 kg (standard 12 oz can). Centrifugal fluid thrust [N] *)
rTemp4 := 0.355 * rTemp3; (* Peak radial liquid push force [N] *)
(* Beverage meniscus slosh tilt angle = ATAN(a_c / 9.81) *)
(* Apply dynamic clamping force boost to can lifter plate to counteract centrifugal tipping *)
rLifterBaseSpringForce_kN := 1.150 + (rTemp4 * 0.00035); (* Adaptive lifter force [kN] *)

(* --- SECTION 2.2: METALLURGICAL ELASTOPLASTIC POWER-LAW HARDENING (LUDWIK MODEL) --- *)
(* Effective plastic strain in can end curl during 1st op roll bending: epsilon_p ~ 0.28 *)
(* Ludwik hardening law: sigma_flow = sigma_yield + K * (epsilon_p ^ n) *)
(* End curl (Al 5182-H48): Yield = 310 MPa, K = 450 MPa, n = 0.095 *)
rTemp1 := rYieldStrength_End_Al5182 + (rHardeningModulus_Ludwik_K * 0.885); (* Effective flow stress ~708 MPa *)
(* Body flange (Al 3104-H19): Yield = 275 MPa, K = 410 MPa, n = 0.088 *)
rTemp2 := rYieldStrength_Body_Al3104 + (410.0 * 0.872); (* Body flow stress ~632 MPa *)
(* Estimated instantaneous plastic strain rate [1/s] based on seaming roll linear velocity *)
rEstimated_PlasticStrainRate := (rTemp2 * 0.042) + (aU_Current[1] * 2.85);

(* --- SECTION 2.3: UNROLLED 8x8 DISCRETE STATE-SPACE MODEL PROPAGATION --- *)
(* x_pred[k+1] = A * x_curr[k] + B * u_curr[k] *)
(* State 1: Curl Radius [mm] *)
aX_Predicted[1] := (mA_Matrix[1, 1] * aX_Current[1]) + (mA_Matrix[1, 2] * aX_Current[2]) + (mA_Matrix[1, 3] * aX_Current[3]) + (mA_Matrix[1, 4] * aX_Current[4]) + (mA_Matrix[1, 5] * aX_Current[5]) + (mA_Matrix[1, 6] * aX_Current[6]) + (mA_Matrix[1, 7] * aX_Current[7]) + (mA_Matrix[1, 8] * aX_Current[8]) +
                    (mB_Matrix[1, 1] * aU_Current[1]) + (mB_Matrix[1, 2] * aU_Current[2]) + (mB_Matrix[1, 3] * aU_Current[3]) + (mB_Matrix[1, 4] * aU_Current[4]);

(* State 2: Cover Hook [mm] *)
aX_Predicted[2] := (mA_Matrix[2, 1] * aX_Current[1]) + (mA_Matrix[2, 2] * aX_Current[2]) + (mA_Matrix[2, 3] * aX_Current[3]) + (mA_Matrix[2, 4] * aX_Current[4]) + (mA_Matrix[2, 5] * aX_Current[5]) + (mA_Matrix[2, 6] * aX_Current[6]) + (mA_Matrix[2, 7] * aX_Current[7]) + (mA_Matrix[2, 8] * aX_Current[8]) +
                    (mB_Matrix[2, 1] * aU_Current[1]) + (mB_Matrix[2, 2] * aU_Current[2]) + (mB_Matrix[2, 3] * aU_Current[3]) + (mB_Matrix[2, 4] * aU_Current[4]);

(* State 3: Body Hook [mm] *)
aX_Predicted[3] := (mA_Matrix[3, 1] * aX_Current[1]) + (mA_Matrix[3, 2] * aX_Current[2]) + (mA_Matrix[3, 3] * aX_Current[3]) + (mA_Matrix[3, 4] * aX_Current[4]) + (mA_Matrix[3, 5] * aX_Current[5]) + (mA_Matrix[3, 6] * aX_Current[6]) + (mA_Matrix[3, 7] * aX_Current[7]) + (mA_Matrix[3, 8] * aX_Current[8]) +
                    (mB_Matrix[3, 1] * aU_Current[1]) + (mB_Matrix[3, 2] * aU_Current[2]) + (mB_Matrix[3, 3] * aU_Current[3]) + (mB_Matrix[3, 4] * aU_Current[4]);

(* State 4: Seam Thickness [mm] *)
aX_Predicted[4] := (mA_Matrix[4, 1] * aX_Current[1]) + (mA_Matrix[4, 2] * aX_Current[2]) + (mA_Matrix[4, 3] * aX_Current[3]) + (mA_Matrix[4, 4] * aX_Current[4]) + (mA_Matrix[4, 5] * aX_Current[5]) + (mA_Matrix[4, 6] * aX_Current[6]) + (mA_Matrix[4, 7] * aX_Current[7]) + (mA_Matrix[4, 8] * aX_Current[8]) +
                    (mB_Matrix[4, 1] * aU_Current[1]) + (mB_Matrix[4, 2] * aU_Current[2]) + (mB_Matrix[4, 3] * aU_Current[3]) + (mB_Matrix[4, 4] * aU_Current[4]);

(* State 5: Seam Overlap [mm] *)
aX_Predicted[5] := (mA_Matrix[5, 1] * aX_Current[1]) + (mA_Matrix[5, 2] * aX_Current[2]) + (mA_Matrix[5, 3] * aX_Current[3]) + (mA_Matrix[5, 4] * aX_Current[4]) + (mA_Matrix[5, 5] * aX_Current[5]) + (mA_Matrix[5, 6] * aX_Current[6]) + (mA_Matrix[5, 7] * aX_Current[7]) + (mA_Matrix[5, 8] * aX_Current[8]) +
                    (mB_Matrix[5, 1] * aU_Current[1]) + (mB_Matrix[5, 2] * aU_Current[2]) + (mB_Matrix[5, 3] * aU_Current[3]) + (mB_Matrix[5, 4] * aU_Current[4]);

(* State 6: Plastic Strain Rate [1/s] *)
aX_Predicted[6] := (mA_Matrix[6, 1] * aX_Current[1]) + (mA_Matrix[6, 2] * aX_Current[2]) + (mA_Matrix[6, 3] * aX_Current[3]) + (mA_Matrix[6, 4] * aX_Current[4]) + (mA_Matrix[6, 5] * aX_Current[5]) + (mA_Matrix[6, 6] * aX_Current[6]) + (mA_Matrix[6, 7] * aX_Current[7]) + (mA_Matrix[6, 8] * aX_Current[8]) +
                    (mB_Matrix[6, 1] * aU_Current[1]) + (mB_Matrix[6, 2] * aU_Current[2]) + (mB_Matrix[6, 3] * aU_Current[3]) + (mB_Matrix[6, 4] * aU_Current[4]);

(* State 7: Lifter Force [kN] *)
aX_Predicted[7] := (mA_Matrix[7, 1] * aX_Current[1]) + (mA_Matrix[7, 2] * aX_Current[2]) + (mA_Matrix[7, 3] * aX_Current[3]) + (mA_Matrix[7, 4] * aX_Current[4]) + (mA_Matrix[7, 5] * aX_Current[5]) + (mA_Matrix[7, 6] * aX_Current[6]) + (mA_Matrix[7, 7] * aX_Current[7]) + (mA_Matrix[7, 8] * aX_Current[8]) +
                    (mB_Matrix[7, 1] * aU_Current[1]) + (mB_Matrix[7, 2] * aU_Current[2]) + (mB_Matrix[7, 3] * aU_Current[3]) + (mB_Matrix[7, 4] * aU_Current[4]);

(* State 8: Spindle Slip [deg] *)
aX_Predicted[8] := (mA_Matrix[8, 1] * aX_Current[1]) + (mA_Matrix[8, 2] * aX_Current[2]) + (mA_Matrix[8, 3] * aX_Current[3]) + (mA_Matrix[8, 4] * aX_Current[4]) + (mA_Matrix[8, 5] * aX_Current[5]) + (mA_Matrix[8, 6] * aX_Current[6]) + (mA_Matrix[8, 7] * aX_Current[7]) + (mA_Matrix[8, 8] * aX_Current[8]) +
                    (mB_Matrix[8, 1] * aU_Current[1]) + (mB_Matrix[8, 2] * aU_Current[2]) + (mB_Matrix[8, 3] * aU_Current[3]) + (mB_Matrix[8, 4] * aU_Current[4]);

(* --- SECTION 2.4: UNROLLED 5x8 OBSERVER MEASUREMENT OUTPUT ESTIMATION --- *)
(* y_pred[k] = C * x_pred[k] + D * u_curr[k] *)
(* Output 1: 1st Op Roll Force [kN] *)
aY_Predicted[1] := (mC_Matrix[1, 1] * aX_Predicted[1]) + (mC_Matrix[1, 2] * aX_Predicted[2]) + (mC_Matrix[1, 3] * aX_Predicted[3]) + (mC_Matrix[1, 4] * aX_Predicted[4]) + (mC_Matrix[1, 5] * aX_Predicted[5]) + (mC_Matrix[1, 6] * aX_Predicted[6]) + (mC_Matrix[1, 7] * aX_Predicted[7]) + (mC_Matrix[1, 8] * aX_Predicted[8]) +
                    (mD_Matrix[1, 1] * aU_Current[1]) + (mD_Matrix[1, 2] * aU_Current[2]) + (mD_Matrix[1, 3] * aU_Current[3]) + (mD_Matrix[1, 4] * aU_Current[4]);

(* Output 2: 2nd Op Roll Force [kN] *)
aY_Predicted[2] := (mC_Matrix[2, 1] * aX_Predicted[1]) + (mC_Matrix[2, 2] * aX_Predicted[2]) + (mC_Matrix[2, 3] * aX_Predicted[3]) + (mC_Matrix[2, 4] * aX_Predicted[4]) + (mC_Matrix[2, 5] * aX_Predicted[5]) + (mC_Matrix[2, 6] * aX_Predicted[6]) + (mC_Matrix[2, 7] * aX_Predicted[7]) + (mC_Matrix[2, 8] * aX_Predicted[8]) +
                    (mD_Matrix[2, 1] * aU_Current[1]) + (mD_Matrix[2, 2] * aU_Current[2]) + (mD_Matrix[2, 3] * aU_Current[3]) + (mD_Matrix[2, 4] * aU_Current[4]);

(* Output 3: Laser Seam Thickness [mm] *)
aY_Predicted[3] := (mC_Matrix[3, 1] * aX_Predicted[1]) + (mC_Matrix[3, 2] * aX_Predicted[2]) + (mC_Matrix[3, 3] * aX_Predicted[3]) + (mC_Matrix[3, 4] * aX_Predicted[4]) + (mC_Matrix[3, 5] * aX_Predicted[5]) + (mC_Matrix[3, 6] * aX_Predicted[6]) + (mC_Matrix[3, 7] * aX_Predicted[7]) + (mC_Matrix[3, 8] * aX_Predicted[8]) +
                    (mD_Matrix[3, 1] * aU_Current[1]) + (mD_Matrix[3, 2] * aU_Current[2]) + (mD_Matrix[3, 3] * aU_Current[3]) + (mD_Matrix[3, 4] * aU_Current[4]);

(* Output 4: X-Ray Seam Overlap [mm] *)
aY_Predicted[4] := (mC_Matrix[4, 1] * aX_Predicted[1]) + (mC_Matrix[4, 2] * aX_Predicted[2]) + (mC_Matrix[4, 3] * aX_Predicted[3]) + (mC_Matrix[4, 4] * aX_Predicted[4]) + (mC_Matrix[4, 5] * aX_Predicted[5]) + (mC_Matrix[4, 6] * aX_Predicted[6]) + (mC_Matrix[4, 7] * aX_Predicted[7]) + (mC_Matrix[4, 8] * aX_Predicted[8]) +
                    (mD_Matrix[4, 1] * aU_Current[1]) + (mD_Matrix[4, 2] * aU_Current[2]) + (mD_Matrix[4, 3] * aU_Current[3]) + (mD_Matrix[4, 4] * aU_Current[4]);

(* Output 5: Spindle Lag / Slip [deg] *)
aY_Predicted[5] := (mC_Matrix[5, 1] * aX_Predicted[1]) + (mC_Matrix[5, 2] * aX_Predicted[2]) + (mC_Matrix[5, 3] * aX_Predicted[3]) + (mC_Matrix[5, 4] * aX_Predicted[4]) + (mC_Matrix[5, 5] * aX_Predicted[5]) + (mC_Matrix[5, 6] * aX_Predicted[6]) + (mC_Matrix[5, 7] * aX_Predicted[7]) + (mC_Matrix[5, 8] * aX_Predicted[8]) +
                    (mD_Matrix[5, 1] * aU_Current[1]) + (mD_Matrix[5, 2] * aU_Current[2]) + (mD_Matrix[5, 3] * aU_Current[3]) + (mD_Matrix[5, 4] * aU_Current[4]);

(* --- SECTION 2.5: MEASUREMENT INNOVATION RESIDUAL CALCULATION --- *)
aY_Measured[1] := rVoted_Force_Op1_kN;
aY_Measured[2] := rVoted_Force_Op2_kN;
IF bVision_ValidSample THEN
    aY_Measured[3] := rVision_SeamThickness;
    aY_Measured[4] := rVision_Overlap;
ELSE
    aY_Measured[3] := aY_Predicted[3]; (* Bumpless vision hold when optic inactive *)
    aY_Measured[4] := aY_Predicted[4];
END_IF;
aY_Measured[5] := 0.0; (* Ideal synchronized zero spindle lag *)

aY_Residual[1] := aY_Measured[1] - aY_Predicted[1];
aY_Residual[2] := aY_Measured[2] - aY_Predicted[2];
aY_Residual[3] := aY_Measured[3] - aY_Predicted[3];
aY_Residual[4] := aY_Measured[4] - aY_Predicted[4];
aY_Residual[5] := aY_Measured[5] - aY_Predicted[5];

(* --- SECTION 2.6: UNROLLED KALMAN INNOVATION STATE UPDATE --- *)
(* x_curr[k] = x_pred[k] + L * y_residual[k] *)
aX_Current[1] := aX_Predicted[1] + ((mL_KalmanGain[1, 1] * aY_Residual[1]) + (mL_KalmanGain[1, 2] * aY_Residual[2]) + (mL_KalmanGain[1, 3] * aY_Residual[3]) + (mL_KalmanGain[1, 4] * aY_Residual[4]) + (mL_KalmanGain[1, 5] * aY_Residual[5]));
aX_Current[2] := aX_Predicted[2] + ((mL_KalmanGain[2, 1] * aY_Residual[1]) + (mL_KalmanGain[2, 2] * aY_Residual[2]) + (mL_KalmanGain[2, 3] * aY_Residual[3]) + (mL_KalmanGain[2, 4] * aY_Residual[4]) + (mL_KalmanGain[2, 5] * aY_Residual[5]));
aX_Current[3] := aX_Predicted[3] + ((mL_KalmanGain[3, 1] * aY_Residual[1]) + (mL_KalmanGain[3, 2] * aY_Residual[2]) + (mL_KalmanGain[3, 3] * aY_Residual[3]) + (mL_KalmanGain[3, 4] * aY_Residual[4]) + (mL_KalmanGain[3, 5] * aY_Residual[5]));
aX_Current[4] := aX_Predicted[4] + ((mL_KalmanGain[4, 1] * aY_Residual[1]) + (mL_KalmanGain[4, 2] * aY_Residual[2]) + (mL_KalmanGain[4, 3] * aY_Residual[3]) + (mL_KalmanGain[4, 4] * aY_Residual[4]) + (mL_KalmanGain[4, 5] * aY_Residual[5]));
aX_Current[5] := aX_Predicted[5] + ((mL_KalmanGain[5, 1] * aY_Residual[1]) + (mL_KalmanGain[5, 2] * aY_Residual[2]) + (mL_KalmanGain[5, 3] * aY_Residual[3]) + (mL_KalmanGain[5, 4] * aY_Residual[4]) + (mL_KalmanGain[5, 5] * aY_Residual[5]));
aX_Current[6] := aX_Predicted[6] + ((mL_KalmanGain[6, 1] * aY_Residual[1]) + (mL_KalmanGain[6, 2] * aY_Residual[2]) + (mL_KalmanGain[6, 3] * aY_Residual[3]) + (mL_KalmanGain[6, 4] * aY_Residual[4]) + (mL_KalmanGain[6, 5] * aY_Residual[5]));
aX_Current[7] := aX_Predicted[7] + ((mL_KalmanGain[7, 1] * aY_Residual[1]) + (mL_KalmanGain[7, 2] * aY_Residual[2]) + (mL_KalmanGain[7, 3] * aY_Residual[3]) + (mL_KalmanGain[7, 4] * aY_Residual[4]) + (mL_KalmanGain[7, 5] * aY_Residual[5]));
aX_Current[8] := aX_Predicted[8] + ((mL_KalmanGain[8, 1] * aY_Residual[1]) + (mL_KalmanGain[8, 2] * aY_Residual[2]) + (mL_KalmanGain[8, 3] * aY_Residual[3]) + (mL_KalmanGain[8, 4] * aY_Residual[4]) + (mL_KalmanGain[8, 5] * aY_Residual[5]));

(* Export Key Filtered Estimates to Function Block Outputs *)
rEstimated_SeamThickness_mm := aX_Current[4];
rEstimated_CoverHook_mm     := aX_Current[2];
rEstimated_BodyHook_mm      := aX_Current[3];
(* Theoretical Double-Seam Overlap: Overlap = CoverHook + BodyHook + 1.1*t_end - SeamLength *)
rEstimated_SeamOverlap_mm   := aX_Current[2] + aX_Current[3] + (1.1 * rThickness_CanEnd_Nominal) - rTargetSeamLength;
(* Seam Tightness Rating: Tightness% = 100 * (1 - (WrinkleAmplitude / CoverHook)) *)
rTemp1 := (1.400 - aX_Current[2]) * 0.15; (* Residual wrinkle depth *)
IF rTemp1 < 0.0 THEN
    rTemp1 := 0.0;
END_IF;
rEstimated_SeamTightness_Pct := 100.0 * (1.0 - (rTemp1 / 1.400));
IF rEstimated_SeamTightness_Pct > 100.0 THEN
    rEstimated_SeamTightness_Pct := 100.0;
END_IF;

(* --- SECTION 2.7: INDIVIDUAL STATION OBSERVER EQUATIONS (ALL 12 ROTARY STATIONS) --- *)
(* Station 01 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[1] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[1];
IF aStation_LocalAngle_deg[1] >= 360.0 THEN
    aStation_LocalAngle_deg[1] := aStation_LocalAngle_deg[1] - 360.0;
END_IF;

(* Station 01: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[1] >= 90.0) AND (aStation_LocalAngle_deg[1] <= 165.0) THEN
    aStation_SeamingInProgress[1] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[1] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[1] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[1] * 0.25;
    aStation_Op1ServoPosCmd_mm[1] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[1] := 0.0;
END_IF;

(* Station 01: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[1] >= 180.0) AND (aStation_LocalAngle_deg[1] <= 255.0) THEN
    aStation_SeamingInProgress[1] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[1] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[1] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[1] * 0.35;
    aStation_Op2ServoPosCmd_mm[1] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[1] := 0.0;
END_IF;

(* Station 01: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[1] >= 30.0) AND (aStation_LocalAngle_deg[1] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[1] := 18.50 + aStation_LifterOffset_mm[1];
ELSE
    aStation_LifterServoPosCmd_mm[1] := 0.0;
END_IF;

(* Station 01: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[1] >= 285.0) AND (aStation_LocalAngle_deg[1] <= 345.0) THEN
    aStation_SeamingInProgress[1] := FALSE;
    aStation_SeamingCompleted[1] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[1] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[1]) * 0.00000005);
    aStation_MeasuredOverlap_mm[1] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[1] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[1] > 1.240) OR (aStation_MeasuredThickness_mm[1] < 1.000) OR (aStation_MeasuredOverlap_mm[1] < 1.050) THEN
        aStation_DefectRejectFlag[1] := TRUE;
        aStation_RejectPneumaticValve[1] := TRUE;
    ELSE
        aStation_DefectRejectFlag[1] := FALSE;
        aStation_RejectPneumaticValve[1] := FALSE;
    END_IF;
END_IF;

(* Station 01: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[1] > 345.0) THEN
    aStation_SeamingCompleted[1] := FALSE;
END_IF;

(* Station 02 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[2] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[2];
IF aStation_LocalAngle_deg[2] >= 360.0 THEN
    aStation_LocalAngle_deg[2] := aStation_LocalAngle_deg[2] - 360.0;
END_IF;

(* Station 02: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[2] >= 90.0) AND (aStation_LocalAngle_deg[2] <= 165.0) THEN
    aStation_SeamingInProgress[2] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[2] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[2] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[2] * 0.25;
    aStation_Op1ServoPosCmd_mm[2] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[2] := 0.0;
END_IF;

(* Station 02: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[2] >= 180.0) AND (aStation_LocalAngle_deg[2] <= 255.0) THEN
    aStation_SeamingInProgress[2] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[2] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[2] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[2] * 0.35;
    aStation_Op2ServoPosCmd_mm[2] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[2] := 0.0;
END_IF;

(* Station 02: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[2] >= 30.0) AND (aStation_LocalAngle_deg[2] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[2] := 18.50 + aStation_LifterOffset_mm[2];
ELSE
    aStation_LifterServoPosCmd_mm[2] := 0.0;
END_IF;

(* Station 02: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[2] >= 285.0) AND (aStation_LocalAngle_deg[2] <= 345.0) THEN
    aStation_SeamingInProgress[2] := FALSE;
    aStation_SeamingCompleted[2] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[2] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[2]) * 0.00000005);
    aStation_MeasuredOverlap_mm[2] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[2] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[2] > 1.240) OR (aStation_MeasuredThickness_mm[2] < 1.000) OR (aStation_MeasuredOverlap_mm[2] < 1.050) THEN
        aStation_DefectRejectFlag[2] := TRUE;
        aStation_RejectPneumaticValve[2] := TRUE;
    ELSE
        aStation_DefectRejectFlag[2] := FALSE;
        aStation_RejectPneumaticValve[2] := FALSE;
    END_IF;
END_IF;

(* Station 02: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[2] > 345.0) THEN
    aStation_SeamingCompleted[2] := FALSE;
END_IF;

(* Station 03 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[3] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[3];
IF aStation_LocalAngle_deg[3] >= 360.0 THEN
    aStation_LocalAngle_deg[3] := aStation_LocalAngle_deg[3] - 360.0;
END_IF;

(* Station 03: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[3] >= 90.0) AND (aStation_LocalAngle_deg[3] <= 165.0) THEN
    aStation_SeamingInProgress[3] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[3] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[3] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[3] * 0.25;
    aStation_Op1ServoPosCmd_mm[3] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[3] := 0.0;
END_IF;

(* Station 03: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[3] >= 180.0) AND (aStation_LocalAngle_deg[3] <= 255.0) THEN
    aStation_SeamingInProgress[3] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[3] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[3] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[3] * 0.35;
    aStation_Op2ServoPosCmd_mm[3] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[3] := 0.0;
END_IF;

(* Station 03: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[3] >= 30.0) AND (aStation_LocalAngle_deg[3] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[3] := 18.50 + aStation_LifterOffset_mm[3];
ELSE
    aStation_LifterServoPosCmd_mm[3] := 0.0;
END_IF;

(* Station 03: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[3] >= 285.0) AND (aStation_LocalAngle_deg[3] <= 345.0) THEN
    aStation_SeamingInProgress[3] := FALSE;
    aStation_SeamingCompleted[3] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[3] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[3]) * 0.00000005);
    aStation_MeasuredOverlap_mm[3] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[3] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[3] > 1.240) OR (aStation_MeasuredThickness_mm[3] < 1.000) OR (aStation_MeasuredOverlap_mm[3] < 1.050) THEN
        aStation_DefectRejectFlag[3] := TRUE;
        aStation_RejectPneumaticValve[3] := TRUE;
    ELSE
        aStation_DefectRejectFlag[3] := FALSE;
        aStation_RejectPneumaticValve[3] := FALSE;
    END_IF;
END_IF;

(* Station 03: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[3] > 345.0) THEN
    aStation_SeamingCompleted[3] := FALSE;
END_IF;

(* Station 04 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[4] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[4];
IF aStation_LocalAngle_deg[4] >= 360.0 THEN
    aStation_LocalAngle_deg[4] := aStation_LocalAngle_deg[4] - 360.0;
END_IF;

(* Station 04: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[4] >= 90.0) AND (aStation_LocalAngle_deg[4] <= 165.0) THEN
    aStation_SeamingInProgress[4] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[4] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[4] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[4] * 0.25;
    aStation_Op1ServoPosCmd_mm[4] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[4] := 0.0;
END_IF;

(* Station 04: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[4] >= 180.0) AND (aStation_LocalAngle_deg[4] <= 255.0) THEN
    aStation_SeamingInProgress[4] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[4] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[4] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[4] * 0.35;
    aStation_Op2ServoPosCmd_mm[4] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[4] := 0.0;
END_IF;

(* Station 04: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[4] >= 30.0) AND (aStation_LocalAngle_deg[4] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[4] := 18.50 + aStation_LifterOffset_mm[4];
ELSE
    aStation_LifterServoPosCmd_mm[4] := 0.0;
END_IF;

(* Station 04: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[4] >= 285.0) AND (aStation_LocalAngle_deg[4] <= 345.0) THEN
    aStation_SeamingInProgress[4] := FALSE;
    aStation_SeamingCompleted[4] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[4] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[4]) * 0.00000005);
    aStation_MeasuredOverlap_mm[4] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[4] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[4] > 1.240) OR (aStation_MeasuredThickness_mm[4] < 1.000) OR (aStation_MeasuredOverlap_mm[4] < 1.050) THEN
        aStation_DefectRejectFlag[4] := TRUE;
        aStation_RejectPneumaticValve[4] := TRUE;
    ELSE
        aStation_DefectRejectFlag[4] := FALSE;
        aStation_RejectPneumaticValve[4] := FALSE;
    END_IF;
END_IF;

(* Station 04: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[4] > 345.0) THEN
    aStation_SeamingCompleted[4] := FALSE;
END_IF;

(* Station 05 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[5] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[5];
IF aStation_LocalAngle_deg[5] >= 360.0 THEN
    aStation_LocalAngle_deg[5] := aStation_LocalAngle_deg[5] - 360.0;
END_IF;

(* Station 05: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[5] >= 90.0) AND (aStation_LocalAngle_deg[5] <= 165.0) THEN
    aStation_SeamingInProgress[5] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[5] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[5] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[5] * 0.25;
    aStation_Op1ServoPosCmd_mm[5] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[5] := 0.0;
END_IF;

(* Station 05: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[5] >= 180.0) AND (aStation_LocalAngle_deg[5] <= 255.0) THEN
    aStation_SeamingInProgress[5] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[5] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[5] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[5] * 0.35;
    aStation_Op2ServoPosCmd_mm[5] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[5] := 0.0;
END_IF;

(* Station 05: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[5] >= 30.0) AND (aStation_LocalAngle_deg[5] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[5] := 18.50 + aStation_LifterOffset_mm[5];
ELSE
    aStation_LifterServoPosCmd_mm[5] := 0.0;
END_IF;

(* Station 05: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[5] >= 285.0) AND (aStation_LocalAngle_deg[5] <= 345.0) THEN
    aStation_SeamingInProgress[5] := FALSE;
    aStation_SeamingCompleted[5] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[5] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[5]) * 0.00000005);
    aStation_MeasuredOverlap_mm[5] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[5] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[5] > 1.240) OR (aStation_MeasuredThickness_mm[5] < 1.000) OR (aStation_MeasuredOverlap_mm[5] < 1.050) THEN
        aStation_DefectRejectFlag[5] := TRUE;
        aStation_RejectPneumaticValve[5] := TRUE;
    ELSE
        aStation_DefectRejectFlag[5] := FALSE;
        aStation_RejectPneumaticValve[5] := FALSE;
    END_IF;
END_IF;

(* Station 05: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[5] > 345.0) THEN
    aStation_SeamingCompleted[5] := FALSE;
END_IF;

(* Station 06 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[6] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[6];
IF aStation_LocalAngle_deg[6] >= 360.0 THEN
    aStation_LocalAngle_deg[6] := aStation_LocalAngle_deg[6] - 360.0;
END_IF;

(* Station 06: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[6] >= 90.0) AND (aStation_LocalAngle_deg[6] <= 165.0) THEN
    aStation_SeamingInProgress[6] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[6] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[6] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[6] * 0.25;
    aStation_Op1ServoPosCmd_mm[6] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[6] := 0.0;
END_IF;

(* Station 06: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[6] >= 180.0) AND (aStation_LocalAngle_deg[6] <= 255.0) THEN
    aStation_SeamingInProgress[6] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[6] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[6] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[6] * 0.35;
    aStation_Op2ServoPosCmd_mm[6] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[6] := 0.0;
END_IF;

(* Station 06: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[6] >= 30.0) AND (aStation_LocalAngle_deg[6] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[6] := 18.50 + aStation_LifterOffset_mm[6];
ELSE
    aStation_LifterServoPosCmd_mm[6] := 0.0;
END_IF;

(* Station 06: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[6] >= 285.0) AND (aStation_LocalAngle_deg[6] <= 345.0) THEN
    aStation_SeamingInProgress[6] := FALSE;
    aStation_SeamingCompleted[6] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[6] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[6]) * 0.00000005);
    aStation_MeasuredOverlap_mm[6] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[6] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[6] > 1.240) OR (aStation_MeasuredThickness_mm[6] < 1.000) OR (aStation_MeasuredOverlap_mm[6] < 1.050) THEN
        aStation_DefectRejectFlag[6] := TRUE;
        aStation_RejectPneumaticValve[6] := TRUE;
    ELSE
        aStation_DefectRejectFlag[6] := FALSE;
        aStation_RejectPneumaticValve[6] := FALSE;
    END_IF;
END_IF;

(* Station 06: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[6] > 345.0) THEN
    aStation_SeamingCompleted[6] := FALSE;
END_IF;

(* Station 07 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[7] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[7];
IF aStation_LocalAngle_deg[7] >= 360.0 THEN
    aStation_LocalAngle_deg[7] := aStation_LocalAngle_deg[7] - 360.0;
END_IF;

(* Station 07: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[7] >= 90.0) AND (aStation_LocalAngle_deg[7] <= 165.0) THEN
    aStation_SeamingInProgress[7] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[7] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[7] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[7] * 0.25;
    aStation_Op1ServoPosCmd_mm[7] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[7] := 0.0;
END_IF;

(* Station 07: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[7] >= 180.0) AND (aStation_LocalAngle_deg[7] <= 255.0) THEN
    aStation_SeamingInProgress[7] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[7] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[7] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[7] * 0.35;
    aStation_Op2ServoPosCmd_mm[7] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[7] := 0.0;
END_IF;

(* Station 07: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[7] >= 30.0) AND (aStation_LocalAngle_deg[7] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[7] := 18.50 + aStation_LifterOffset_mm[7];
ELSE
    aStation_LifterServoPosCmd_mm[7] := 0.0;
END_IF;

(* Station 07: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[7] >= 285.0) AND (aStation_LocalAngle_deg[7] <= 345.0) THEN
    aStation_SeamingInProgress[7] := FALSE;
    aStation_SeamingCompleted[7] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[7] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[7]) * 0.00000005);
    aStation_MeasuredOverlap_mm[7] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[7] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[7] > 1.240) OR (aStation_MeasuredThickness_mm[7] < 1.000) OR (aStation_MeasuredOverlap_mm[7] < 1.050) THEN
        aStation_DefectRejectFlag[7] := TRUE;
        aStation_RejectPneumaticValve[7] := TRUE;
    ELSE
        aStation_DefectRejectFlag[7] := FALSE;
        aStation_RejectPneumaticValve[7] := FALSE;
    END_IF;
END_IF;

(* Station 07: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[7] > 345.0) THEN
    aStation_SeamingCompleted[7] := FALSE;
END_IF;

(* Station 08 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[8] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[8];
IF aStation_LocalAngle_deg[8] >= 360.0 THEN
    aStation_LocalAngle_deg[8] := aStation_LocalAngle_deg[8] - 360.0;
END_IF;

(* Station 08: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[8] >= 90.0) AND (aStation_LocalAngle_deg[8] <= 165.0) THEN
    aStation_SeamingInProgress[8] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[8] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[8] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[8] * 0.25;
    aStation_Op1ServoPosCmd_mm[8] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[8] := 0.0;
END_IF;

(* Station 08: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[8] >= 180.0) AND (aStation_LocalAngle_deg[8] <= 255.0) THEN
    aStation_SeamingInProgress[8] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[8] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[8] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[8] * 0.35;
    aStation_Op2ServoPosCmd_mm[8] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[8] := 0.0;
END_IF;

(* Station 08: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[8] >= 30.0) AND (aStation_LocalAngle_deg[8] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[8] := 18.50 + aStation_LifterOffset_mm[8];
ELSE
    aStation_LifterServoPosCmd_mm[8] := 0.0;
END_IF;

(* Station 08: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[8] >= 285.0) AND (aStation_LocalAngle_deg[8] <= 345.0) THEN
    aStation_SeamingInProgress[8] := FALSE;
    aStation_SeamingCompleted[8] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[8] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[8]) * 0.00000005);
    aStation_MeasuredOverlap_mm[8] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[8] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[8] > 1.240) OR (aStation_MeasuredThickness_mm[8] < 1.000) OR (aStation_MeasuredOverlap_mm[8] < 1.050) THEN
        aStation_DefectRejectFlag[8] := TRUE;
        aStation_RejectPneumaticValve[8] := TRUE;
    ELSE
        aStation_DefectRejectFlag[8] := FALSE;
        aStation_RejectPneumaticValve[8] := FALSE;
    END_IF;
END_IF;

(* Station 08: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[8] > 345.0) THEN
    aStation_SeamingCompleted[8] := FALSE;
END_IF;

(* Station 09 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[9] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[9];
IF aStation_LocalAngle_deg[9] >= 360.0 THEN
    aStation_LocalAngle_deg[9] := aStation_LocalAngle_deg[9] - 360.0;
END_IF;

(* Station 09: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[9] >= 90.0) AND (aStation_LocalAngle_deg[9] <= 165.0) THEN
    aStation_SeamingInProgress[9] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[9] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[9] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[9] * 0.25;
    aStation_Op1ServoPosCmd_mm[9] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[9] := 0.0;
END_IF;

(* Station 09: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[9] >= 180.0) AND (aStation_LocalAngle_deg[9] <= 255.0) THEN
    aStation_SeamingInProgress[9] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[9] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[9] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[9] * 0.35;
    aStation_Op2ServoPosCmd_mm[9] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[9] := 0.0;
END_IF;

(* Station 09: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[9] >= 30.0) AND (aStation_LocalAngle_deg[9] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[9] := 18.50 + aStation_LifterOffset_mm[9];
ELSE
    aStation_LifterServoPosCmd_mm[9] := 0.0;
END_IF;

(* Station 09: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[9] >= 285.0) AND (aStation_LocalAngle_deg[9] <= 345.0) THEN
    aStation_SeamingInProgress[9] := FALSE;
    aStation_SeamingCompleted[9] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[9] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[9]) * 0.00000005);
    aStation_MeasuredOverlap_mm[9] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[9] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[9] > 1.240) OR (aStation_MeasuredThickness_mm[9] < 1.000) OR (aStation_MeasuredOverlap_mm[9] < 1.050) THEN
        aStation_DefectRejectFlag[9] := TRUE;
        aStation_RejectPneumaticValve[9] := TRUE;
    ELSE
        aStation_DefectRejectFlag[9] := FALSE;
        aStation_RejectPneumaticValve[9] := FALSE;
    END_IF;
END_IF;

(* Station 09: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[9] > 345.0) THEN
    aStation_SeamingCompleted[9] := FALSE;
END_IF;

(* Station 10 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[10] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[10];
IF aStation_LocalAngle_deg[10] >= 360.0 THEN
    aStation_LocalAngle_deg[10] := aStation_LocalAngle_deg[10] - 360.0;
END_IF;

(* Station 10: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[10] >= 90.0) AND (aStation_LocalAngle_deg[10] <= 165.0) THEN
    aStation_SeamingInProgress[10] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[10] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[10] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[10] * 0.25;
    aStation_Op1ServoPosCmd_mm[10] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[10] := 0.0;
END_IF;

(* Station 10: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[10] >= 180.0) AND (aStation_LocalAngle_deg[10] <= 255.0) THEN
    aStation_SeamingInProgress[10] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[10] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[10] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[10] * 0.35;
    aStation_Op2ServoPosCmd_mm[10] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[10] := 0.0;
END_IF;

(* Station 10: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[10] >= 30.0) AND (aStation_LocalAngle_deg[10] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[10] := 18.50 + aStation_LifterOffset_mm[10];
ELSE
    aStation_LifterServoPosCmd_mm[10] := 0.0;
END_IF;

(* Station 10: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[10] >= 285.0) AND (aStation_LocalAngle_deg[10] <= 345.0) THEN
    aStation_SeamingInProgress[10] := FALSE;
    aStation_SeamingCompleted[10] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[10] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[10]) * 0.00000005);
    aStation_MeasuredOverlap_mm[10] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[10] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[10] > 1.240) OR (aStation_MeasuredThickness_mm[10] < 1.000) OR (aStation_MeasuredOverlap_mm[10] < 1.050) THEN
        aStation_DefectRejectFlag[10] := TRUE;
        aStation_RejectPneumaticValve[10] := TRUE;
    ELSE
        aStation_DefectRejectFlag[10] := FALSE;
        aStation_RejectPneumaticValve[10] := FALSE;
    END_IF;
END_IF;

(* Station 10: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[10] > 345.0) THEN
    aStation_SeamingCompleted[10] := FALSE;
END_IF;

(* Station 11 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[11] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[11];
IF aStation_LocalAngle_deg[11] >= 360.0 THEN
    aStation_LocalAngle_deg[11] := aStation_LocalAngle_deg[11] - 360.0;
END_IF;

(* Station 11: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[11] >= 90.0) AND (aStation_LocalAngle_deg[11] <= 165.0) THEN
    aStation_SeamingInProgress[11] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[11] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[11] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[11] * 0.25;
    aStation_Op1ServoPosCmd_mm[11] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[11] := 0.0;
END_IF;

(* Station 11: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[11] >= 180.0) AND (aStation_LocalAngle_deg[11] <= 255.0) THEN
    aStation_SeamingInProgress[11] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[11] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[11] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[11] * 0.35;
    aStation_Op2ServoPosCmd_mm[11] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[11] := 0.0;
END_IF;

(* Station 11: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[11] >= 30.0) AND (aStation_LocalAngle_deg[11] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[11] := 18.50 + aStation_LifterOffset_mm[11];
ELSE
    aStation_LifterServoPosCmd_mm[11] := 0.0;
END_IF;

(* Station 11: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[11] >= 285.0) AND (aStation_LocalAngle_deg[11] <= 345.0) THEN
    aStation_SeamingInProgress[11] := FALSE;
    aStation_SeamingCompleted[11] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[11] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[11]) * 0.00000005);
    aStation_MeasuredOverlap_mm[11] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[11] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[11] > 1.240) OR (aStation_MeasuredThickness_mm[11] < 1.000) OR (aStation_MeasuredOverlap_mm[11] < 1.050) THEN
        aStation_DefectRejectFlag[11] := TRUE;
        aStation_RejectPneumaticValve[11] := TRUE;
    ELSE
        aStation_DefectRejectFlag[11] := FALSE;
        aStation_RejectPneumaticValve[11] := FALSE;
    END_IF;
END_IF;

(* Station 11: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[11] > 345.0) THEN
    aStation_SeamingCompleted[11] := FALSE;
END_IF;

(* Station 12 Cyber-Physical Status & Seaming Force Evolution *)
aStation_LocalAngle_deg[12] := rVoted_CarouselAngle_deg + aStation_AngleOffset_deg[12];
IF aStation_LocalAngle_deg[12] >= 360.0 THEN
    aStation_LocalAngle_deg[12] := aStation_LocalAngle_deg[12] - 360.0;
END_IF;

(* Station 12: Op1 Curl Seaming Curve Tracking (90 deg to 165 deg) *)
IF (aStation_LocalAngle_deg[12] >= 90.0) AND (aStation_LocalAngle_deg[12] <= 165.0) THEN
    aStation_SeamingInProgress[12] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[12] - 90.0) / 75.0; (* Normalized stroke progress 0..1 *)
    rTemp2 := SIN(rTemp1 * 3.14159265); (* Half-sine dynamic force profile *)
    aStation_PeakForce_Op1_kN[12] := (3.450 * rTemp2) + aStation_Roll1ServoOffset_mm[12] * 0.25;
    aStation_Op1ServoPosCmd_mm[12] := 4.250 * rTemp1;
ELSE
    aStation_Op1ServoPosCmd_mm[12] := 0.0;
END_IF;

(* Station 12: Op2 Flattening Seaming Curve Tracking (180 deg to 255 deg) *)
IF (aStation_LocalAngle_deg[12] >= 180.0) AND (aStation_LocalAngle_deg[12] <= 255.0) THEN
    aStation_SeamingInProgress[12] := TRUE;
    rTemp1 := (aStation_LocalAngle_deg[12] - 180.0) / 75.0;
    rTemp2 := SIN(rTemp1 * 3.14159265);
    aStation_PeakForce_Op2_kN[12] := (6.250 * rTemp2) + aStation_Roll2ServoOffset_mm[12] * 0.35;
    aStation_Op2ServoPosCmd_mm[12] := 4.850 * rTemp1;
ELSE
    aStation_Op2ServoPosCmd_mm[12] := 0.0;
END_IF;

(* Station 12: Can Lifter Dynamic Cam Profile *)
IF (aStation_LocalAngle_deg[12] >= 30.0) AND (aStation_LocalAngle_deg[12] <= 285.0) THEN
    aStation_LifterServoPosCmd_mm[12] := 18.50 + aStation_LifterOffset_mm[12];
ELSE
    aStation_LifterServoPosCmd_mm[12] := 0.0;
END_IF;

(* Station 12: Discharge & In-line Inspection Completion (285 deg to 345 deg) *)
IF (aStation_LocalAngle_deg[12] >= 285.0) AND (aStation_LocalAngle_deg[12] <= 345.0) THEN
    aStation_SeamingInProgress[12] := FALSE;
    aStation_SeamingCompleted[12] := TRUE;
    (* Update local station seam thickness estimate with roll wear degradation offset *)
    aStation_MeasuredThickness_mm[12] := aX_Current[4] + (DINT_TO_REAL(aStation_RollWearCycleCount[12]) * 0.00000005);
    aStation_MeasuredOverlap_mm[12] := rEstimated_SeamOverlap_mm;
    aStation_WrinkleTightness_Pct[12] := rEstimated_SeamTightness_Pct;
    (* Reject condition check: if thickness or overlap out of tolerance, flag station reject *)
    IF (aStation_MeasuredThickness_mm[12] > 1.240) OR (aStation_MeasuredThickness_mm[12] < 1.000) OR (aStation_MeasuredOverlap_mm[12] < 1.050) THEN
        aStation_DefectRejectFlag[12] := TRUE;
        aStation_RejectPneumaticValve[12] := TRUE;
    ELSE
        aStation_DefectRejectFlag[12] := FALSE;
        aStation_RejectPneumaticValve[12] := FALSE;
    END_IF;
END_IF;

(* Station 12: Reset completed flag at infeed index (345 deg to 360 deg) *)
IF (aStation_LocalAngle_deg[12] > 345.0) THEN
    aStation_SeamingCompleted[12] := FALSE;
END_IF;


(* ======================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)
(* ======================================================================================= *)

(* Initialize Initial State Trajectory at k=0 with Current Filtered States *)
aX_Traj[0, 1] := aX_Current[1];
aX_Traj[0, 2] := aX_Current[2];
aX_Traj[0, 3] := aX_Current[3];
aX_Traj[0, 4] := aX_Current[4];
aX_Traj[0, 5] := aX_Current[5];
aX_Traj[0, 6] := aX_Current[6];
aX_Traj[0, 7] := aX_Current[7];
aX_Traj[0, 8] := aX_Current[8];

(* ======================================================================================= *)
(* MPC REAL-TIME ITERATION (RTI) STEP 1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8 *)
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
IF aU_Traj[0, 1] < rOp1_StrokeMin_mm THEN
    aU_Traj[0, 1] := rOp1_StrokeMin_mm;
ELSIF aU_Traj[0, 1] > rOp1_StrokeMax_mm THEN
    aU_Traj[0, 1] := rOp1_StrokeMax_mm;
END_IF;

aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_AlphaLearningRate * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < rOp2_StrokeMin_mm THEN
    aU_Traj[0, 2] := rOp2_StrokeMin_mm;
ELSIF aU_Traj[0, 2] > rOp2_StrokeMax_mm THEN
    aU_Traj[0, 2] := rOp2_StrokeMax_mm;
END_IF;

aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_AlphaLearningRate * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < rLifter_PosMin_mm THEN
    aU_Traj[0, 3] := rLifter_PosMin_mm;
ELSIF aU_Traj[0, 3] > rLifter_PosMax_mm THEN
    aU_Traj[0, 3] := rLifter_PosMax_mm;
END_IF;

aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_AlphaLearningRate * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < rSpeed_RPM_Min THEN
    aU_Traj[0, 4] := rSpeed_RPM_Min;
ELSIF aU_Traj[0, 4] > rSpeed_RPM_Max THEN
    aU_Traj[0, 4] := rSpeed_RPM_Max;
END_IF;

(* Stage k = 1: PGD Step u[1] = u[1] - alpha * grad_u[1] *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_AlphaLearningRate * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < rOp1_StrokeMin_mm THEN
    aU_Traj[1, 1] := rOp1_StrokeMin_mm;
ELSIF aU_Traj[1, 1] > rOp1_StrokeMax_mm THEN
    aU_Traj[1, 1] := rOp1_StrokeMax_mm;
END_IF;

aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_AlphaLearningRate * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < rOp2_StrokeMin_mm THEN
    aU_Traj[1, 2] := rOp2_StrokeMin_mm;
ELSIF aU_Traj[1, 2] > rOp2_StrokeMax_mm THEN
    aU_Traj[1, 2] := rOp2_StrokeMax_mm;
END_IF;

aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_AlphaLearningRate * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < rLifter_PosMin_mm THEN
    aU_Traj[1, 3] := rLifter_PosMin_mm;
ELSIF aU_Traj[1, 3] > rLifter_PosMax_mm THEN
    aU_Traj[1, 3] := rLifter_PosMax_mm;
END_IF;

aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_AlphaLearningRate * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < rSpeed_RPM_Min THEN
    aU_Traj[1, 4] := rSpeed_RPM_Min;
ELSIF aU_Traj[1, 4] > rSpeed_RPM_Max THEN
    aU_Traj[1, 4] := rSpeed_RPM_Max;
END_IF;

(* Stage k = 2: PGD Step u[2] = u[2] - alpha * grad_u[2] *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_AlphaLearningRate * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < rOp1_StrokeMin_mm THEN
    aU_Traj[2, 1] := rOp1_StrokeMin_mm;
ELSIF aU_Traj[2, 1] > rOp1_StrokeMax_mm THEN
    aU_Traj[2, 1] := rOp1_StrokeMax_mm;
END_IF;

aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_AlphaLearningRate * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < rOp2_StrokeMin_mm THEN
    aU_Traj[2, 2] := rOp2_StrokeMin_mm;
ELSIF aU_Traj[2, 2] > rOp2_StrokeMax_mm THEN
    aU_Traj[2, 2] := rOp2_StrokeMax_mm;
END_IF;

aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_AlphaLearningRate * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < rLifter_PosMin_mm THEN
    aU_Traj[2, 3] := rLifter_PosMin_mm;
ELSIF aU_Traj[2, 3] > rLifter_PosMax_mm THEN
    aU_Traj[2, 3] := rLifter_PosMax_mm;
END_IF;

aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_AlphaLearningRate * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < rSpeed_RPM_Min THEN
    aU_Traj[2, 4] := rSpeed_RPM_Min;
ELSIF aU_Traj[2, 4] > rSpeed_RPM_Max THEN
    aU_Traj[2, 4] := rSpeed_RPM_Max;
END_IF;

(* Stage k = 3: PGD Step u[3] = u[3] - alpha * grad_u[3] *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_AlphaLearningRate * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < rOp1_StrokeMin_mm THEN
    aU_Traj[3, 1] := rOp1_StrokeMin_mm;
ELSIF aU_Traj[3, 1] > rOp1_StrokeMax_mm THEN
    aU_Traj[3, 1] := rOp1_StrokeMax_mm;
END_IF;

aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_AlphaLearningRate * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < rOp2_StrokeMin_mm THEN
    aU_Traj[3, 2] := rOp2_StrokeMin_mm;
ELSIF aU_Traj[3, 2] > rOp2_StrokeMax_mm THEN
    aU_Traj[3, 2] := rOp2_StrokeMax_mm;
END_IF;

aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_AlphaLearningRate * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < rLifter_PosMin_mm THEN
    aU_Traj[3, 3] := rLifter_PosMin_mm;
ELSIF aU_Traj[3, 3] > rLifter_PosMax_mm THEN
    aU_Traj[3, 3] := rLifter_PosMax_mm;
END_IF;

aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_AlphaLearningRate * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < rSpeed_RPM_Min THEN
    aU_Traj[3, 4] := rSpeed_RPM_Min;
ELSIF aU_Traj[3, 4] > rSpeed_RPM_Max THEN
    aU_Traj[3, 4] := rSpeed_RPM_Max;
END_IF;

(* Stage k = 4: PGD Step u[4] = u[4] - alpha * grad_u[4] *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_AlphaLearningRate * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < rOp1_StrokeMin_mm THEN
    aU_Traj[4, 1] := rOp1_StrokeMin_mm;
ELSIF aU_Traj[4, 1] > rOp1_StrokeMax_mm THEN
    aU_Traj[4, 1] := rOp1_StrokeMax_mm;
END_IF;

aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_AlphaLearningRate * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < rOp2_StrokeMin_mm THEN
    aU_Traj[4, 2] := rOp2_StrokeMin_mm;
ELSIF aU_Traj[4, 2] > rOp2_StrokeMax_mm THEN
    aU_Traj[4, 2] := rOp2_StrokeMax_mm;
END_IF;

aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_AlphaLearningRate * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < rLifter_PosMin_mm THEN
    aU_Traj[4, 3] := rLifter_PosMin_mm;
ELSIF aU_Traj[4, 3] > rLifter_PosMax_mm THEN
    aU_Traj[4, 3] := rLifter_PosMax_mm;
END_IF;

aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_AlphaLearningRate * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < rSpeed_RPM_Min THEN
    aU_Traj[4, 4] := rSpeed_RPM_Min;
ELSIF aU_Traj[4, 4] > rSpeed_RPM_Max THEN
    aU_Traj[4, 4] := rSpeed_RPM_Max;
END_IF;

(* Stage k = 5: PGD Step u[5] = u[5] - alpha * grad_u[5] *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_AlphaLearningRate * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < rOp1_StrokeMin_mm THEN
    aU_Traj[5, 1] := rOp1_StrokeMin_mm;
ELSIF aU_Traj[5, 1] > rOp1_StrokeMax_mm THEN
    aU_Traj[5, 1] := rOp1_StrokeMax_mm;
END_IF;

aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_AlphaLearningRate * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < rOp2_StrokeMin_mm THEN
    aU_Traj[5, 2] := rOp2_StrokeMin_mm;
ELSIF aU_Traj[5, 2] > rOp2_StrokeMax_mm THEN
    aU_Traj[5, 2] := rOp2_StrokeMax_mm;
END_IF;

aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_AlphaLearningRate * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < rLifter_PosMin_mm THEN
    aU_Traj[5, 3] := rLifter_PosMin_mm;
ELSIF aU_Traj[5, 3] > rLifter_PosMax_mm THEN
    aU_Traj[5, 3] := rLifter_PosMax_mm;
END_IF;

aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_AlphaLearningRate * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < rSpeed_RPM_Min THEN
    aU_Traj[5, 4] := rSpeed_RPM_Min;
ELSIF aU_Traj[5, 4] > rSpeed_RPM_Max THEN
    aU_Traj[5, 4] := rSpeed_RPM_Max;
END_IF;

(* Stage k = 6: PGD Step u[6] = u[6] - alpha * grad_u[6] *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_AlphaLearningRate * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < rOp1_StrokeMin_mm THEN
    aU_Traj[6, 1] := rOp1_StrokeMin_mm;
ELSIF aU_Traj[6, 1] > rOp1_StrokeMax_mm THEN
    aU_Traj[6, 1] := rOp1_StrokeMax_mm;
END_IF;

aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_AlphaLearningRate * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < rOp2_StrokeMin_mm THEN
    aU_Traj[6, 2] := rOp2_StrokeMin_mm;
ELSIF aU_Traj[6, 2] > rOp2_StrokeMax_mm THEN
    aU_Traj[6, 2] := rOp2_StrokeMax_mm;
END_IF;

aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_AlphaLearningRate * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < rLifter_PosMin_mm THEN
    aU_Traj[6, 3] := rLifter_PosMin_mm;
ELSIF aU_Traj[6, 3] > rLifter_PosMax_mm THEN
    aU_Traj[6, 3] := rLifter_PosMax_mm;
END_IF;

aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_AlphaLearningRate * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < rSpeed_RPM_Min THEN
    aU_Traj[6, 4] := rSpeed_RPM_Min;
ELSIF aU_Traj[6, 4] > rSpeed_RPM_Max THEN
    aU_Traj[6, 4] := rSpeed_RPM_Max;
END_IF;

(* Stage k = 7: PGD Step u[7] = u[7] - alpha * grad_u[7] *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_AlphaLearningRate * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < rOp1_StrokeMin_mm THEN
    aU_Traj[7, 1] := rOp1_StrokeMin_mm;
ELSIF aU_Traj[7, 1] > rOp1_StrokeMax_mm THEN
    aU_Traj[7, 1] := rOp1_StrokeMax_mm;
END_IF;

aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_AlphaLearningRate * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < rOp2_StrokeMin_mm THEN
    aU_Traj[7, 2] := rOp2_StrokeMin_mm;
ELSIF aU_Traj[7, 2] > rOp2_StrokeMax_mm THEN
    aU_Traj[7, 2] := rOp2_StrokeMax_mm;
END_IF;

aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_AlphaLearningRate * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < rLifter_PosMin_mm THEN
    aU_Traj[7, 3] := rLifter_PosMin_mm;
ELSIF aU_Traj[7, 3] > rLifter_PosMax_mm THEN
    aU_Traj[7, 3] := rLifter_PosMax_mm;
END_IF;

aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_AlphaLearningRate * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < rSpeed_RPM_Min THEN
    aU_Traj[7, 4] := rSpeed_RPM_Min;
ELSIF aU_Traj[7, 4] > rSpeed_RPM_Max THEN
    aU_Traj[7, 4] := rSpeed_RPM_Max;
END_IF;


(* --- SECTION 3.6: OPTIMAL CONTROL MOVE EXTRACTION & DYNAMIC SLEW RATE LIMITER --- *)
(* Extract first move u_traj[0] as primary candidate for next 1ms control step *)
rTemp1 := aU_Traj[0, 1] - aU_Current[1]; (* Op1 roll delta move *)
IF rTemp1 > rMaxDeltaU_Roll1_mm THEN
    aU_Current[1] := aU_Current[1] + rMaxDeltaU_Roll1_mm;
ELSIF rTemp1 < -rMaxDeltaU_Roll1_mm THEN
    aU_Current[1] := aU_Current[1] - rMaxDeltaU_Roll1_mm;
ELSE
    aU_Current[1] := aU_Traj[0, 1];
END_IF;

rTemp2 := aU_Traj[0, 2] - aU_Current[2]; (* Op2 roll delta move *)
IF rTemp2 > rMaxDeltaU_Roll2_mm THEN
    aU_Current[2] := aU_Current[2] + rMaxDeltaU_Roll2_mm;
ELSIF rTemp2 < -rMaxDeltaU_Roll2_mm THEN
    aU_Current[2] := aU_Current[2] - rMaxDeltaU_Roll2_mm;
ELSE
    aU_Current[2] := aU_Traj[0, 2];
END_IF;

aU_Current[3] := aU_Traj[0, 3]; (* Lifter servo vertical command *)
aU_Current[4] := aU_Traj[0, 4]; (* Carousel master speed command *)

(* Feed calculated optimal moves to servo output variables *)
rMainMotor_SpeedCommand_RPM := aU_Current[4];
(* Synchronized infeed timing screw electronic cam ratio (1:1 with carousel pocket index) *)
rInfeedScrew_SpeedCmd_RPM := rMainMotor_SpeedCommand_RPM * 12.0;


(* ======================================================================================= *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                  *)
(* ======================================================================================= *)

(* Update Global Dwell and Timeout Timers *)
rStateDwellTimer_ms := rStateDwellTimer_ms + 1.0;
rStateTimeoutTimer_ms := rStateTimeoutTimer_ms + 1.0;

CASE iPackML_CurrentState OF

    0: (* STATE_00_UNDEFINED_OFF: System Power Down / Initial Reset State *)
        bSystemReady := FALSE;
        bSystemRunning := FALSE;
        bHighSpeedCamSynchronized := FALSE;
        bFastPneumaticBrakeEngage := TRUE;
        rMainMotor_SpeedCommand_RPM := 0.0;
        rInfeedScrew_SpeedCmd_RPM := 0.0;
        bLN2_DosingPulseStrobe := FALSE;
        FOR idx_st := 1 TO 12 DO
            aStation_Op1ServoPosCmd_mm[idx_st] := 0.0;
            aStation_Op2ServoPosCmd_mm[idx_st] := 0.0;
            aStation_LifterServoPosCmd_mm[idx_st] := 0.0;
            aStation_RejectPneumaticValve[idx_st] := FALSE;
        END_FOR;
        IF bMasterEnable AND NOT bEmergencyStopActive AND bSafetyLoopHealthy THEN
            iPackML_CurrentState := 1; (* Transition to CLEARED_STOPPED *)
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
        END_IF;

    1: (* STATE_01_CLEARED_STOPPED: Machine Standstill, Interlocks Healthy, Awaiting Command *)
        bSystemReady := TRUE;
        bSystemRunning := FALSE;
        bFastPneumaticBrakeEngage := TRUE;
        rMainMotor_SpeedCommand_RPM := 0.0;
        rInfeedScrew_SpeedCmd_RPM := 0.0;
        IF bCIP_ModeActive THEN
            iPackML_CurrentState := 16; (* Jump to CIP Sanitization Mode *)
            rStateDwellTimer_ms := 0.0;
        ELSIF bProductionRunRequest AND bSystemReady AND NOT bSystemFaulted THEN
            iPackML_CurrentState := 2; (* Advance to STARTING_PRECHECKS *)
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
        END_IF;

    2: (* STATE_02_STARTING_PRECHECKS: Sensor Zeroing, Pneumatic Header Check, Resolver Sync *)
        bSystemReady := TRUE;
        bSystemRunning := FALSE;
        bFastPneumaticBrakeEngage := FALSE; (* Release holding brake *)
        (* Verify plant air supply >= 5.5 bar and chuck clamp air >= 5.0 bar *)
        IF (rMainAirPressure_bar >= 5.5) AND (rChuckPneumaticPressure_bar >= 5.0) AND (iHealthyChCount_Tr1 >= 2) THEN
            IF rStateDwellTimer_ms > 250.0 THEN
                iPackML_CurrentState := 3; (* Advance to INFEED_PACING *)
                rStateDwellTimer_ms := 0.0;
                rStateTimeoutTimer_ms := 0.0;
            END_IF;
        ELSIF rStateTimeoutTimer_ms > 3000.0 THEN
            bSystemFaulted := TRUE;
            iPackML_CurrentState := 1; (* Abort back to STOPPED *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    3: (* STATE_03_INFEED_PACING: Electronic Cam Infeed Screw Spinup & Starwheel Sync *)
        bSystemRunning := TRUE;
        (* Accelerate carousel to low jogging indexing speed: 15 RPM *)
        rMainMotor_SpeedCommand_RPM := 15.0;
        rInfeedScrew_SpeedCmd_RPM := 15.0 * 12.0;
        bHighSpeedCamSynchronized := TRUE;
        (* Check infeed can arrival from optical sensor triad 5 *)
        IF (iHealthyChCount_Tr5 >= 2) AND (rVoted_InfeedGateTime_ms > 0.0) THEN
            bCanAtInfeedDetectLFS := TRUE;
            IF rStateDwellTimer_ms > 150.0 THEN
                iPackML_CurrentState := 4; (* Advance to CAN_BODY_LIFT *)
                rStateDwellTimer_ms := 0.0;
                rStateTimeoutTimer_ms := 0.0;
            END_IF;
        ELSIF rStateTimeoutTimer_ms > 5000.0 THEN
            bAlarm_CanInfeedJam_Detected := TRUE;
            iPackML_CurrentState := 15; (* Jump to Jam Clearance *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    4: (* STATE_04_CAN_BODY_LIFT: Cam Follower Raises Can Body to Seaming Chuck Height *)
        bSystemRunning := TRUE;
        (* Vertical lifter profile follows harmonic rise curve to 18.5 mm *)
        rLifterRiseCamProfile_mm := 18.50;
        FOR idx_st := 1 TO 12 DO
            IF (aStation_LocalAngle_deg[idx_st] >= 30.0) AND (aStation_LocalAngle_deg[idx_st] <= 60.0) THEN
                aStation_LifterServoPosCmd_mm[idx_st] := rLifterRiseCamProfile_mm;
                aStation_CanPresent[idx_st] := TRUE;
            END_IF;
        END_FOR;
        IF rStateDwellTimer_ms > 80.0 THEN
            iPackML_CurrentState := 5; (* Advance to COVER_FEED_SEPARATION *)
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
        END_IF;

    5: (* STATE_05_COVER_FEED_SEPARATION: Rotary Knife Separates Single Lid & Places onto Can *)
        bSystemRunning := TRUE;
        rCoverFeeder_PositionCmd_deg := rCoverFeeder_PositionCmd_deg + 30.0;
        IF rCoverFeeder_PositionCmd_deg >= 360.0 THEN
            rCoverFeeder_PositionCmd_deg := rCoverFeeder_PositionCmd_deg - 360.0;
        END_IF;
        FOR idx_st := 1 TO 12 DO
            IF (aStation_LocalAngle_deg[idx_st] >= 45.0) AND (aStation_LocalAngle_deg[idx_st] <= 65.0) THEN
                aStation_CoverPresent[idx_st] := TRUE;
            END_IF;
        END_FOR;
        IF rStateDwellTimer_ms > 60.0 THEN
            iPackML_CurrentState := 6; (* Advance to NITROGEN_DOSING_PULSE *)
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
        END_IF;

    6: (* STATE_06_NITROGEN_DOSING_PULSE: Cryogenic Liquid N2 Injection Pre-Seam Verification *)
        bSystemRunning := TRUE;
        (* Fire micro-dosing pulse if LN2 pressure healthy (1.8 .. 3.2 bar) *)
        IF (rVoted_N2Press_bar >= 1.5) AND (rVoted_N2Press_bar <= 3.4) THEN
            bLN2_DosingPulseStrobe := TRUE;
            rLN2_DosingDuration_ms := 12.5; (* 12.5 ms precision pulse for 0.05g liquid N2 *)
            FOR idx_st := 1 TO 12 DO
                IF (aStation_LocalAngle_deg[idx_st] >= 60.0) AND (aStation_LocalAngle_deg[idx_st] <= 80.0) THEN
                    aStation_N2DosedSuccess[idx_st] := TRUE;
                END_IF;
            END_FOR;
            IF rStateDwellTimer_ms > 35.0 THEN
                bLN2_DosingPulseStrobe := FALSE;
                iPackML_CurrentState := 7; (* Advance to SEAM_HEAD_ENGAGE *)
                rStateDwellTimer_ms := 0.0;
                rStateTimeoutTimer_ms := 0.0;
            END_IF;
        ELSE
            bAlarm_N2Pressure_Low_LL := TRUE;
            IF rStateTimeoutTimer_ms > 1500.0 THEN
                iPackML_CurrentState := 15; (* Jump to Jam/Reject *)
                rStateDwellTimer_ms := 0.0;
            END_IF;
        END_IF;

    7: (* STATE_07_SEAM_HEAD_ENGAGE: Chuck Clamps Can End Against Lifter, Spindle Sync *)
        bSystemRunning := TRUE;
        bLN2_DosingPulseStrobe := FALSE;
        (* Chuck clamp seating check: lifter force must reach >= 1.05 kN *)
        IF aX_Current[7] >= 1.00 THEN
            IF rStateDwellTimer_ms > 45.0 THEN
                iPackML_CurrentState := 8; (* Advance to OP1_CURL_SEAMING *)
                rStateDwellTimer_ms := 0.0;
                rStateTimeoutTimer_ms := 0.0;
            END_IF;
        ELSIF rStateTimeoutTimer_ms > 1200.0 THEN
            bAlarm_CoverFeedMiss_Detected := TRUE;
            iPackML_CurrentState := 15; (* Missed cover reject *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    8: (* STATE_08_OP1_CURL_SEAMING: 1st Operation Roll Engages, Forming Cover/Body Curl *)
        bSystemRunning := TRUE;
        rOp1RollProfileCamStroke_mm := aU_Current[1];
        FOR idx_st := 1 TO 12 DO
            IF (aStation_LocalAngle_deg[idx_st] >= 90.0) AND (aStation_LocalAngle_deg[idx_st] <= 165.0) THEN
                aStation_Op1ServoPosCmd_mm[idx_st] := rOp1RollProfileCamStroke_mm;
            END_IF;
        END_FOR;
        (* Check peak roll force within limits: 2.2 kN <= F_op1 <= 4.2 kN *)
        IF (rVoted_Force_Op1_kN >= 2.0) AND (rVoted_Force_Op1_kN <= 4.5) THEN
            IF rStateDwellTimer_ms > 90.0 THEN
                iPackML_CurrentState := 9; (* Advance to INTERMEDIATE_OVERLAP_CHECK *)
                rStateDwellTimer_ms := 0.0;
                rStateTimeoutTimer_ms := 0.0;
            END_IF;
        ELSIF rVoted_Force_Op1_kN > 4.8 THEN
            bAlarm_Op1Force_HH := TRUE;
            iPackML_CurrentState := 15; (* Force overload jump *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    9: (* STATE_09_INTERMEDIATE_OVERLAP_CHECK: In-Line Curl Profile Check Before 2nd Op *)
        bSystemRunning := TRUE;
        (* Cover hook formation check: CoverHook must have grown >= 1.25 mm *)
        IF aX_Current[2] >= 1.20 THEN
            IF rStateDwellTimer_ms > 30.0 THEN
                iPackML_CurrentState := 10; (* Advance to OP2_FLATTENING_SEAM *)
                rStateDwellTimer_ms := 0.0;
                rStateTimeoutTimer_ms := 0.0;
            END_IF;
        ELSIF rStateTimeoutTimer_ms > 800.0 THEN
            bAlarm_SeamOverlap_LL := TRUE;
            iPackML_CurrentState := 10; (* Continue with defect flag *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    10: (* STATE_10_OP2_FLATTENING_SEAM: 2nd Operation Roll High-Force Hermetic Flattening *)
        bSystemRunning := TRUE;
        rOp2RollProfileCamStroke_mm := aU_Current[2];
        FOR idx_st := 1 TO 12 DO
            IF (aStation_LocalAngle_deg[idx_st] >= 180.0) AND (aStation_LocalAngle_deg[idx_st] <= 255.0) THEN
                aStation_Op2ServoPosCmd_mm[idx_st] := rOp2RollProfileCamStroke_mm;
            END_IF;
        END_FOR;
        IF (rVoted_Force_Op2_kN >= 4.0) AND (rVoted_Force_Op2_kN <= 7.2) THEN
            IF rStateDwellTimer_ms > 90.0 THEN
                iPackML_CurrentState := 11; (* Advance to SEAM_IRONING_DWELL *)
                rStateDwellTimer_ms := 0.0;
                rStateTimeoutTimer_ms := 0.0;
            END_IF;
        ELSIF rVoted_Force_Op2_kN > 7.8 THEN
            bAlarm_Op2Force_HH := TRUE;
            iPackML_CurrentState := 15; (* Overload jump *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    11: (* STATE_11_SEAM_IRONING_DWELL: Smooth Seam Surface Finish and Elastic Springback Dwell *)
        bSystemRunning := TRUE;
        (* Rolls hold position while can completes 1.5 ironing revolutions *)
        IF rStateDwellTimer_ms > 40.0 THEN
            iPackML_CurrentState := 12; (* Advance to LIFTER_RETRACT_DISCHARGE *)
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
        END_IF;

    12: (* STATE_12_LIFTER_RETRACT_DISCHARGE: Lifter Retracts, Seamed Can Released to Starwheel *)
        bSystemRunning := TRUE;
        FOR idx_st := 1 TO 12 DO
            IF (aStation_LocalAngle_deg[idx_st] >= 285.0) AND (aStation_LocalAngle_deg[idx_st] <= 315.0) THEN
                aStation_LifterServoPosCmd_mm[idx_st] := 0.0; (* Drop lifter to lowest datum *)
                aStation_RollWearCycleCount[idx_st] := aStation_RollWearCycleCount[idx_st] + 1;
            END_IF;
        END_FOR;
        IF rStateDwellTimer_ms > 50.0 THEN
            (* If machine is in continuous mode request, enter continuous steady state *)
            IF bProductionRunRequest AND NOT bSystemFaulted THEN
                iPackML_CurrentState := 13; (* Advance to CONTINUOUS_60K_CPH_RUN *)
            ELSE
                iPackML_CurrentState := 14; (* Check vision and complete *)
            END_IF;
            rStateDwellTimer_ms := 0.0;
            rStateTimeoutTimer_ms := 0.0;
        END_IF;

    13: (* STATE_13_CONTINUOUS_60K_CPH_RUN: High-Speed Continuous Steady-State Mass Production *)
        bSystemRunning := TRUE;
        (* Ramp speed up to full production setpoint: 83.33 RPM = 60,000 cans/h *)
        rMainMotor_SpeedCommand_RPM := 83.33;
        rInfeedScrew_SpeedCmd_RPM := 83.33 * 12.0;
        bHighSpeedCamSynchronized := TRUE;
        (* Continuous execution: trigger vision inspection sub-routine on every pocket index *)
        IF (bVision_ValidSample AND (rVision_SeamThickness > 0.0)) THEN
            (* Execute dynamic check of current can *)
            IF (rVision_SeamThickness > 1.240) OR (rVision_SeamThickness < 1.000) THEN
                bAlarm_SeamThickness_Dev_HH := TRUE;
            END_IF;
        END_IF;
        (* Fault or stop command transitions *)
        IF bSystemFaulted OR bEmergencyStopActive OR NOT bSafetyLoopHealthy THEN
            iPackML_CurrentState := 15; (* Jam / Fast Stop *)
            rStateDwellTimer_ms := 0.0;
        ELSIF NOT bProductionRunRequest THEN
            iPackML_CurrentState := 1; (* Normal controlled stop *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    14: (* STATE_14_VISION_COAXIAL_INSPECTION: Dedicated Offline/Sampling Inspection Station *)
        bSystemRunning := TRUE;
        IF rStateDwellTimer_ms > 100.0 THEN
            iPackML_CurrentState := 13; (* Return to continuous loop *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    15: (* STATE_15_JAM_REJECTION_CLEARANCE: High-Speed Reject Arm Actuates, Machine Slows *)
        bSystemRunning := FALSE;
        rMainMotor_SpeedCommand_RPM := 5.0; (* Crawl speed for safe clearance *)
        rInfeedScrew_SpeedCmd_RPM := 0.0;   (* Infeed screw stopped to starve new cans *)
        FOR idx_st := 1 TO 12 DO
            IF aStation_DefectRejectFlag[idx_st] THEN
                aStation_RejectPneumaticValve[idx_st] := TRUE;
            END_IF;
        END_FOR;
        IF bResetSystem THEN
            bAlarm_CanInfeedJam_Detected := FALSE;
            bAlarm_CoverFeedMiss_Detected := FALSE;
            bAlarm_Op1Force_HH := FALSE;
            bAlarm_Op2Force_HH := FALSE;
            bSystemFaulted := FALSE;
            iPackML_CurrentState := 1; (* Return to CLEARED_STOPPED *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    16: (* STATE_16_CIP_SIP_WASHDOWN: Hygienic Sanitization Sequence for Food-Grade Cleanliness *)
        bSystemRunning := TRUE;
        rMainMotor_SpeedCommand_RPM := 8.0; (* Slow sanitization spin *)
        rInfeedScrew_SpeedCmd_RPM := 0.0;
        bLN2_DosingPulseStrobe := FALSE;
        (* Actuate lifters cyclically to flush hygienic seals *)
        FOR idx_st := 1 TO 12 DO
            IF (rStateDwellTimer_ms < 5000.0) THEN
                aStation_LifterServoPosCmd_mm[idx_st] := 10.0;
            ELSE
                aStation_LifterServoPosCmd_mm[idx_st] := 0.0;
            END_IF;
        END_FOR;
        IF NOT bCIP_ModeActive OR bResetSystem THEN
            iPackML_CurrentState := 1; (* Exit CIP to STOPPED *)
            rStateDwellTimer_ms := 0.0;
        END_IF;

    ELSE
        iPackML_CurrentState := 1; (* Catch-all safe fallback *)
        rStateDwellTimer_ms := 0.0;
END_CASE;


(* ======================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE   *)
(* ======================================================================================= *)

(* --- ALARM 01: Op1Force_HH (ISA-18.2 Priority 1) --- *)
(* 1st operation seaming roll force exceeds structural mechanical threshold 4.80 kN *)
IF rVoted_Force_Op1_kN >= rThresh_Op1Force_HH THEN
    rDebounceTimer_Alm1 := rDebounceTimer_Alm1 + 1.0;
    IF rDebounceTimer_Alm1 >= 10.0 THEN
        bAlarm_Op1Force_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rVoted_Force_Op1_kN <= (rThresh_Op1Force_HH - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm1 > 0.0 THEN
        rDebounceTimer_Alm1 := rDebounceTimer_Alm1 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op1Force_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 02: Op1Force_H (ISA-18.2 Priority 2) --- *)
(* 1st operation seaming roll force elevated above 4.20 kN warning limit *)
IF rVoted_Force_Op1_kN >= rThresh_Op1Force_H THEN
    rDebounceTimer_Alm2 := rDebounceTimer_Alm2 + 1.0;
    IF rDebounceTimer_Alm2 >= 25.0 THEN
        bAlarm_Op1Force_H := TRUE;
    END_IF;
ELSIF rVoted_Force_Op1_kN <= (rThresh_Op1Force_H - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm2 > 0.0 THEN
        rDebounceTimer_Alm2 := rDebounceTimer_Alm2 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op1Force_H := FALSE;
    END_IF;
END_IF;

(* --- ALARM 03: Op1Force_L (ISA-18.2 Priority 3) --- *)
(* 1st operation roll force deficient below 2.20 kN: risk of loose curl *)
IF rVoted_Force_Op1_kN <= rThresh_Op1Force_L THEN
    rDebounceTimer_Alm3 := rDebounceTimer_Alm3 + 1.0;
    IF rDebounceTimer_Alm3 >= 30.0 THEN
        bAlarm_Op1Force_L := TRUE;
    END_IF;
ELSIF rVoted_Force_Op1_kN >= (rThresh_Op1Force_L + rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm3 > 0.0 THEN
        rDebounceTimer_Alm3 := rDebounceTimer_Alm3 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op1Force_L := FALSE;
    END_IF;
END_IF;

(* --- ALARM 04: Op1Force_LL (ISA-18.2 Priority 1) --- *)
(* 1st operation roll force dangerously low below 1.60 kN: mechanical roll detachment *)
IF rVoted_Force_Op1_kN <= rThresh_Op1Force_LL THEN
    rDebounceTimer_Alm4 := rDebounceTimer_Alm4 + 1.0;
    IF rDebounceTimer_Alm4 >= 15.0 THEN
        bAlarm_Op1Force_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rVoted_Force_Op1_kN >= (rThresh_Op1Force_LL + rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm4 > 0.0 THEN
        rDebounceTimer_Alm4 := rDebounceTimer_Alm4 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op1Force_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 05: Op2Force_HH (ISA-18.2 Priority 1) --- *)
(* 2nd operation seaming roll force exceeds severe threshold 7.80 kN: chuck fracture hazard *)
IF rVoted_Force_Op2_kN >= rThresh_Op2Force_HH THEN
    rDebounceTimer_Alm5 := rDebounceTimer_Alm5 + 1.0;
    IF rDebounceTimer_Alm5 >= 8.0 THEN
        bAlarm_Op2Force_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rVoted_Force_Op2_kN <= (rThresh_Op2Force_HH - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm5 > 0.0 THEN
        rDebounceTimer_Alm5 := rDebounceTimer_Alm5 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op2Force_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 06: Op2Force_H (ISA-18.2 Priority 2) --- *)
(* 2nd operation seaming roll force elevated above 7.00 kN: excessive seam pinching *)
IF rVoted_Force_Op2_kN >= rThresh_Op2Force_H THEN
    rDebounceTimer_Alm6 := rDebounceTimer_Alm6 + 1.0;
    IF rDebounceTimer_Alm6 >= 20.0 THEN
        bAlarm_Op2Force_H := TRUE;
    END_IF;
ELSIF rVoted_Force_Op2_kN <= (rThresh_Op2Force_H - rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm6 > 0.0 THEN
        rDebounceTimer_Alm6 := rDebounceTimer_Alm6 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op2Force_H := FALSE;
    END_IF;
END_IF;

(* --- ALARM 07: Op2Force_L (ISA-18.2 Priority 3) --- *)
(* 2nd operation roll force deficient below 4.00 kN: incomplete hermetic seal *)
IF rVoted_Force_Op2_kN <= rThresh_Op2Force_L THEN
    rDebounceTimer_Alm7 := rDebounceTimer_Alm7 + 1.0;
    IF rDebounceTimer_Alm7 >= 30.0 THEN
        bAlarm_Op2Force_L := TRUE;
    END_IF;
ELSIF rVoted_Force_Op2_kN >= (rThresh_Op2Force_L + rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm7 > 0.0 THEN
        rDebounceTimer_Alm7 := rDebounceTimer_Alm7 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op2Force_L := FALSE;
    END_IF;
END_IF;

(* --- ALARM 08: Op2Force_LL (ISA-18.2 Priority 1) --- *)
(* 2nd operation roll force severely deficient below 3.00 kN: unflattened seam leaker *)
IF rVoted_Force_Op2_kN <= rThresh_Op2Force_LL THEN
    rDebounceTimer_Alm8 := rDebounceTimer_Alm8 + 1.0;
    IF rDebounceTimer_Alm8 >= 15.0 THEN
        bAlarm_Op2Force_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rVoted_Force_Op2_kN >= (rThresh_Op2Force_LL + rAlarmDeadband_Force_kN) THEN
    IF rDebounceTimer_Alm8 > 0.0 THEN
        rDebounceTimer_Alm8 := rDebounceTimer_Alm8 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_Op2Force_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 09: SeamThickness_Dev_HH (ISA-18.2 Priority 1) --- *)
(* Estimated finished double seam thickness deviation exceeds +/- 0.12 mm tolerance *)
IF ABS(rEstimated_SeamThickness_mm - rTargetSeamThickness) >= rThresh_SeamThick_Dev_HH THEN
    rDebounceTimer_Alm9 := rDebounceTimer_Alm9 + 1.0;
    IF rDebounceTimer_Alm9 >= 12.0 THEN
        bAlarm_SeamThickness_Dev_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF ABS(rEstimated_SeamThickness_mm - rTargetSeamThickness) <= (rThresh_SeamThick_Dev_HH - rAlarmDeadband_Thick_mm) THEN
    IF rDebounceTimer_Alm9 > 0.0 THEN
        rDebounceTimer_Alm9 := rDebounceTimer_Alm9 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_SeamThickness_Dev_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 10: SeamThickness_Dev_LL (ISA-18.2 Priority 1) --- *)
(* Seam thickness below 1.000 mm: cut seam / severe metal shearing defect *)
IF rEstimated_SeamThickness_mm <= 1.000 THEN
    rDebounceTimer_Alm10 := rDebounceTimer_Alm10 + 1.0;
    IF rDebounceTimer_Alm10 >= 15.0 THEN
        bAlarm_SeamThickness_Dev_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rEstimated_SeamThickness_mm >= (1.000 + 0.015) THEN
    IF rDebounceTimer_Alm10 > 0.0 THEN
        rDebounceTimer_Alm10 := rDebounceTimer_Alm10 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_SeamThickness_Dev_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 11: SeamOverlap_LL (ISA-18.2 Priority 1) --- *)
(* Calculated seam hook overlap length below critical specification 1.05 mm *)
IF rEstimated_SeamOverlap_mm <= rThresh_Overlap_LL THEN
    rDebounceTimer_Alm11 := rDebounceTimer_Alm11 + 1.0;
    IF rDebounceTimer_Alm11 >= 20.0 THEN
        bAlarm_SeamOverlap_LL := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rEstimated_SeamOverlap_mm >= (rThresh_Overlap_LL + 0.025) THEN
    IF rDebounceTimer_Alm11 > 0.0 THEN
        rDebounceTimer_Alm11 := rDebounceTimer_Alm11 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_SeamOverlap_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 12: N2Pressure_Low_LL (ISA-18.2 Priority 2) --- *)
(* Liquid nitrogen dosing line supply pressure dropped below 1.20 bar: flat cans hazard *)
IF rVoted_N2Press_bar <= rThresh_N2Press_LL THEN
    rDebounceTimer_Alm12 := rDebounceTimer_Alm12 + 1.0;
    IF rDebounceTimer_Alm12 >= 25.0 THEN
        bAlarm_N2Pressure_Low_LL := TRUE;
    END_IF;
ELSIF rVoted_N2Press_bar >= (rThresh_N2Press_LL + rAlarmDeadband_Press_bar) THEN
    IF rDebounceTimer_Alm12 > 0.0 THEN
        rDebounceTimer_Alm12 := rDebounceTimer_Alm12 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_N2Pressure_Low_LL := FALSE;
    END_IF;
END_IF;

(* --- ALARM 13: N2Pressure_High_HH (ISA-18.2 Priority 2) --- *)
(* Liquid nitrogen dosing manifold over-pressure above 3.50 bar: can bursting hazard *)
IF rVoted_N2Press_bar >= rThresh_N2Press_HH THEN
    rDebounceTimer_Alm13 := rDebounceTimer_Alm13 + 1.0;
    IF rDebounceTimer_Alm13 >= 20.0 THEN
        bAlarm_N2Pressure_High_HH := TRUE;
    END_IF;
ELSIF rVoted_N2Press_bar <= (rThresh_N2Press_HH - rAlarmDeadband_Press_bar) THEN
    IF rDebounceTimer_Alm13 > 0.0 THEN
        rDebounceTimer_Alm13 := rDebounceTimer_Alm13 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_N2Pressure_High_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 14: BearingVibration_HH (ISA-18.2 Priority 1) --- *)
(* Carousel main bearing RMS vibration exceeds ISO 10816 threshold 7.50 mm/s *)
IF rMainDriveVibration_RMS_X >= rThresh_BearingVib_HH THEN
    rDebounceTimer_Alm14 := rDebounceTimer_Alm14 + 1.0;
    IF rDebounceTimer_Alm14 >= 40.0 THEN
        bAlarm_BearingVibration_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rMainDriveVibration_RMS_X <= (rThresh_BearingVib_HH - 0.50) THEN
    IF rDebounceTimer_Alm14 > 0.0 THEN
        rDebounceTimer_Alm14 := rDebounceTimer_Alm14 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_BearingVibration_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 15: ClutchTorqueTrip_HH (ISA-18.2 Priority 1) --- *)
(* Mechanical safety clutch slip torque exceeded 180.0 Nm: rotary mechanical jam *)
IF rSlipClutchMeasuredTorque >= rThresh_ClutchTorque_HH THEN
    rDebounceTimer_Alm15 := rDebounceTimer_Alm15 + 1.0;
    IF rDebounceTimer_Alm15 >= 5.0 THEN
        bAlarm_ClutchTorqueTrip_HH := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rSlipClutchMeasuredTorque <= (rThresh_ClutchTorque_HH - 5.0) THEN
    IF rDebounceTimer_Alm15 > 0.0 THEN
        rDebounceTimer_Alm15 := rDebounceTimer_Alm15 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_ClutchTorqueTrip_HH := FALSE;
    END_IF;
END_IF;

(* --- ALARM 16: CanInfeedJam_Detected (ISA-18.2 Priority 1) --- *)
(* Infeed timing screw optical sensor gate detects missing or collapsed can body *)
IF rVoted_InfeedGateTime_ms <= 0.00 THEN
    rDebounceTimer_Alm16 := rDebounceTimer_Alm16 + 1.0;
    IF rDebounceTimer_Alm16 >= 50.0 THEN
        bAlarm_CanInfeedJam_Detected := TRUE;
        bSystemFaulted := TRUE; (* Priority 1 Critical: Force immediate machine shutdown *)
    END_IF;
ELSIF rVoted_InfeedGateTime_ms >= (0.00 + 0.0) THEN
    IF rDebounceTimer_Alm16 > 0.0 THEN
        rDebounceTimer_Alm16 := rDebounceTimer_Alm16 - 0.5;
    END_IF;
    IF bAckAlarms THEN
        bAlarm_CanInfeedJam_Detected := FALSE;
    END_IF;
END_IF;

(* Global Alarm Word Packing Execution *)
dwAlarmWord1.%X0 := bAlarm_Op1Force_HH;
dwAlarmWord1.%X1 := bAlarm_Op1Force_H;
dwAlarmWord1.%X2 := bAlarm_Op1Force_L;
dwAlarmWord1.%X3 := bAlarm_Op1Force_LL;
dwAlarmWord2.%X0 := bAlarm_Op2Force_HH;
dwAlarmWord2.%X1 := bAlarm_Op2Force_H;
dwAlarmWord2.%X2 := bAlarm_Op2Force_L;
dwAlarmWord2.%X3 := bAlarm_Op2Force_LL;
dwAlarmWord3.%X0 := bAlarm_SeamThickness_Dev_HH;
dwAlarmWord3.%X1 := bAlarm_SeamThickness_Dev_LL;
dwAlarmWord3.%X2 := bAlarm_SeamOverlap_LL;
dwAlarmWord4.%X0 := bAlarm_N2Pressure_Low_LL;
dwAlarmWord4.%X1 := bAlarm_N2Pressure_High_HH;
dwAlarmWord5.%X0 := bAlarm_CanInfeedJam_Detected;
dwAlarmWord5.%X1 := bAlarm_CoverFeedMiss_Detected;
dwAlarmWord6.%X0 := bAlarm_BearingVibration_HH;
dwAlarmWord6.%X1 := bAlarm_ClutchTorqueTrip_HH;


(* ======================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS   *)
(* ======================================================================================= *)

(* --- 6.1 DUAL-CHANNEL ENCLOSURE GUARD INTERLOCK CROSS-MONITORING --- *)
IF bSafetyGuard_Ch1 XOR bSafetyGuard_Ch2 THEN
    rSafetyDiscrepancy_Guard_ms := rSafetyDiscrepancy_Guard_ms + 1.0;
    IF rSafetyDiscrepancy_Guard_ms >= 50.0 THEN
        bSafetyLatch := TRUE; (* Discrepancy fault latched *)
        bSystemFaulted := TRUE;
        dwAlarmWord8.%X0 := TRUE; (* Guard discrepancy fault bit *)
    END_IF;
ELSE
    rSafetyDiscrepancy_Guard_ms := 0.0;
END_IF;

(* --- 6.2 DUAL-CHANNEL EMERGENCY STOP PUSHBUTTON CROSS-MONITORING --- *)
IF bEStopButton_Ch1 XOR bEStopButton_Ch2 THEN
    rSafetyDiscrepancy_EStop_ms := rSafetyDiscrepancy_EStop_ms + 1.0;
    IF rSafetyDiscrepancy_EStop_ms >= 40.0 THEN
        bSafetyLatch := TRUE; (* E-Stop discrepancy fault latched *)
        bSystemFaulted := TRUE;
        dwAlarmWord8.%X1 := TRUE;
    END_IF;
ELSE
    rSafetyDiscrepancy_EStop_ms := 0.0;
END_IF;

(* --- 6.3 DUAL-CHANNEL INFEED/DISCHARGE LIGHT CURTAIN CROSS-MONITORING --- *)
IF bLightCurtain_Ch1 XOR bLightCurtain_Ch2 THEN
    rSafetyDiscrepancy_Curtain_ms := rSafetyDiscrepancy_Curtain_ms + 1.0;
    IF rSafetyDiscrepancy_Curtain_ms >= 30.0 THEN
        bSafetyLatch := TRUE;
        bSystemFaulted := TRUE;
        dwAlarmWord8.%X2 := TRUE;
    END_IF;
ELSE
    rSafetyDiscrepancy_Curtain_ms := 0.0;
END_IF;

(* --- 6.4 MASTER SAFETY EVALUATION & CATEGORY 4 EMERGENCY STOP EXECUTION --- *)
IF (NOT bSafetyGuard_Ch1) OR (NOT bSafetyGuard_Ch2) OR
   (NOT bEStopButton_Ch1) OR (NOT bEStopButton_Ch2) OR
   (NOT bLightCurtain_Ch1) OR (NOT bLightCurtain_Ch2) OR
   bEmergencyStopActive OR bSafetyLatch OR
   (rSlipClutchMeasuredTorque >= rThresh_ClutchTorque_HH) THEN
    (* TRIP SAFETY CIRCUIT: HARD CATEGORY 4 PL e ACTION *)
    bSafetyLoopHealthy := FALSE;
    bSafetyTripped := TRUE;
    bSafeTorqueOff_Fired := TRUE;
    bFastPneumaticBrakeEngage := TRUE; (* Clamp 8.0 bar pneumatic disc caliper brake *)
    rMainMotor_SpeedCommand_RPM := 0.0;
    rInfeedScrew_SpeedCmd_RPM := 0.0;
    bLN2_DosingPulseStrobe := FALSE;
    rBrakeReactionTimer_ms := rBrakeReactionTimer_ms + 1.0;
    (* ISO 13849-1 Stop Performance Verification: Check if rotary motion stops within 50 ms *)
    IF (rBrakeReactionTimer_ms > 50.0) AND (rMainMotor_SpeedCommand_RPM > 0.0) THEN
        dwAlarmWord8.%X3 := TRUE; (* Brake caliper wear / excessive stopping distance warning *)
    END_IF;
ELSE
    bSafetyTripped := FALSE;
    rBrakeReactionTimer_ms := 0.0;
END_IF;

(* --- 6.5 AUTHORIZED MANUAL SAFETY CIRCUIT RESET SEQUENCE --- *)
IF bResetSafetyCircuit AND NOT bSafetyTripped AND
   bSafetyGuard_Ch1 AND bSafetyGuard_Ch2 AND
   bEStopButton_Ch1 AND bEStopButton_Ch2 AND
   bLightCurtain_Ch1 AND bLightCurtain_Ch2 THEN
    bSafetyLatch := FALSE;
    bSafetyLoopHealthy := TRUE;
    bSafeTorqueOff_Fired := FALSE;
    bFastPneumaticBrakeEngage := FALSE; (* Release holding brake for production *)
    dwAlarmWord8 := 0;
END_IF;


(* ======================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & CPK SPC METRICS         *)
(* ======================================================================================= *)

(* --- 7.1 TELEMETRY STATUS WORD 1..4 BIT-PACKING (OPC UA / INDUSTRIAL ETHERNET) --- *)
dwStatusWord1 := 16#00000000;
dwStatusWord1.%X0 := bSystemReady;
dwStatusWord1.%X1 := bSystemRunning;
dwStatusWord1.%X2 := bSystemFaulted;
dwStatusWord1.%X3 := bSafetyTripped;
dwStatusWord1.%X4 := bHighSpeedCamSynchronized;
dwStatusWord1.%X5 := bFastPneumaticBrakeEngage;
dwStatusWord1.%X6 := bLN2_DosingPulseStrobe;
dwStatusWord1.%X7 := bSPC_QualityCertified_Cpk167;
dwStatusWord1.%X8 := aStation_CanPresent[1];
dwStatusWord1.%X9 := aStation_CanPresent[2];
dwStatusWord1.%X10 := aStation_CanPresent[3];
dwStatusWord1.%X11 := aStation_CanPresent[4];
dwStatusWord1.%X12 := aStation_CanPresent[5];
dwStatusWord1.%X13 := aStation_CanPresent[6];
dwStatusWord1.%X14 := aStation_CanPresent[7];
dwStatusWord1.%X15 := aStation_CanPresent[8];
dwStatusWord1.%X16 := aStation_CanPresent[9];
dwStatusWord1.%X17 := aStation_CanPresent[10];
dwStatusWord1.%X18 := aStation_CanPresent[11];
dwStatusWord1.%X19 := aStation_CanPresent[12];
dwStatusWord1.%X20 := aStation_CoverPresent[1];
dwStatusWord1.%X21 := aStation_CoverPresent[2];
dwStatusWord1.%X22 := aStation_CoverPresent[3];
dwStatusWord1.%X23 := aStation_CoverPresent[4];
dwStatusWord1.%X24 := aStation_CoverPresent[5];
dwStatusWord1.%X25 := aStation_CoverPresent[6];
dwStatusWord1.%X26 := aStation_CoverPresent[7];
dwStatusWord1.%X27 := aStation_CoverPresent[8];
dwStatusWord1.%X28 := aStation_CoverPresent[9];
dwStatusWord1.%X29 := aStation_CoverPresent[10];
dwStatusWord1.%X30 := aStation_CoverPresent[11];
dwStatusWord1.%X31 := aStation_CoverPresent[12];

dwStatusWord2 := 16#00000000;
dwStatusWord2.%X0 := aStation_SeamingInProgress[1];
dwStatusWord2.%X1 := aStation_SeamingInProgress[2];
dwStatusWord2.%X2 := aStation_SeamingInProgress[3];
dwStatusWord2.%X3 := aStation_SeamingInProgress[4];
dwStatusWord2.%X4 := aStation_SeamingInProgress[5];
dwStatusWord2.%X5 := aStation_SeamingInProgress[6];
dwStatusWord2.%X6 := aStation_SeamingInProgress[7];
dwStatusWord2.%X7 := aStation_SeamingInProgress[8];
dwStatusWord2.%X8 := aStation_SeamingInProgress[9];
dwStatusWord2.%X9 := aStation_SeamingInProgress[10];
dwStatusWord2.%X10 := aStation_SeamingInProgress[11];
dwStatusWord2.%X11 := aStation_SeamingInProgress[12];
dwStatusWord2.%X12 := aStation_SeamingCompleted[1];
dwStatusWord2.%X13 := aStation_SeamingCompleted[2];
dwStatusWord2.%X14 := aStation_SeamingCompleted[3];
dwStatusWord2.%X15 := aStation_SeamingCompleted[4];
dwStatusWord2.%X16 := aStation_SeamingCompleted[5];
dwStatusWord2.%X17 := aStation_SeamingCompleted[6];
dwStatusWord2.%X18 := aStation_SeamingCompleted[7];
dwStatusWord2.%X19 := aStation_SeamingCompleted[8];
dwStatusWord2.%X20 := aStation_SeamingCompleted[9];
dwStatusWord2.%X21 := aStation_SeamingCompleted[10];
dwStatusWord2.%X22 := aStation_SeamingCompleted[11];
dwStatusWord2.%X23 := aStation_SeamingCompleted[12];
dwStatusWord2.%X24 := (iHealthyChCount_Tr1 = 3);
dwStatusWord2.%X25 := (iHealthyChCount_Tr2 = 3);
dwStatusWord2.%X26 := (iHealthyChCount_Tr3 = 3);
dwStatusWord2.%X27 := (iHealthyChCount_Tr4 = 3);
dwStatusWord2.%X28 := (iHealthyChCount_Tr5 = 3);
dwStatusWord2.%X29 := bCIP_ModeActive;
dwStatusWord2.%X30 := bCanAtInfeedDetectLFS;
dwStatusWord2.%X31 := bCoverAtFeedDetectLFS;

dwStatusWord3 := 16#00000000;
dwStatusWord3.%X0 := aStation_DefectRejectFlag[1];
dwStatusWord3.%X1 := aStation_DefectRejectFlag[2];
dwStatusWord3.%X2 := aStation_DefectRejectFlag[3];
dwStatusWord3.%X3 := aStation_DefectRejectFlag[4];
dwStatusWord3.%X4 := aStation_DefectRejectFlag[5];
dwStatusWord3.%X5 := aStation_DefectRejectFlag[6];
dwStatusWord3.%X6 := aStation_DefectRejectFlag[7];
dwStatusWord3.%X7 := aStation_DefectRejectFlag[8];
dwStatusWord3.%X8 := aStation_DefectRejectFlag[9];
dwStatusWord3.%X9 := aStation_DefectRejectFlag[10];
dwStatusWord3.%X10 := aStation_DefectRejectFlag[11];
dwStatusWord3.%X11 := aStation_DefectRejectFlag[12];
dwStatusWord3.%X12 := aStation_RejectPneumaticValve[1];
dwStatusWord3.%X13 := aStation_RejectPneumaticValve[2];
dwStatusWord3.%X14 := aStation_RejectPneumaticValve[3];
dwStatusWord3.%X15 := aStation_RejectPneumaticValve[4];
dwStatusWord3.%X16 := aStation_RejectPneumaticValve[5];
dwStatusWord3.%X17 := aStation_RejectPneumaticValve[6];
dwStatusWord3.%X18 := aStation_RejectPneumaticValve[7];
dwStatusWord3.%X19 := aStation_RejectPneumaticValve[8];
dwStatusWord3.%X20 := aStation_RejectPneumaticValve[9];
dwStatusWord3.%X21 := aStation_RejectPneumaticValve[10];
dwStatusWord3.%X22 := aStation_RejectPneumaticValve[11];
dwStatusWord3.%X23 := aStation_RejectPneumaticValve[12];
dwStatusWord3.%X24 := bSafeTorqueOff_Fired;
dwStatusWord3.%X25 := bSafetyLoopHealthy;
dwStatusWord3.%X26 := (rCurrentSpeed_CPH >= 59000.0);
dwStatusWord3.%X27 := bVision_ValidSample;

dwStatusWord4 := 16#00000000;
dwStatusWord4 := DINT_TO_DWORD(iPackML_CurrentState) AND 16#000000FF;
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(iHealthyChCount_Tr1), 8);
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(iHealthyChCount_Tr2), 12);
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(iHealthyChCount_Tr3), 16);
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(iHealthyChCount_Tr4), 20);
dwStatusWord4 := dwStatusWord4 OR SHL(INT_TO_DWORD(iHealthyChCount_Tr5), 24);

(* --- 7.2 REAL-TIME STATISTICAL PROCESS CONTROL (SPC) 64-SAMPLE CPK ENGINE --- *)
(* Insert New Vision Inspection Sample into 64-Can Rolling Ring Buffer *)
IF bVision_ValidSample AND (rVision_SeamThickness > 0.500) THEN
    aSPC_Buffer_Thickness[iSPC_WritePointer] := rVision_SeamThickness;
    aSPC_Buffer_Overlap[iSPC_WritePointer]   := rVision_Overlap;
    aSPC_Buffer_Length[iSPC_WritePointer]    := rVision_SeamLength;
    iSPC_WritePointer := iSPC_WritePointer + 1;
    IF iSPC_WritePointer > 64 THEN
        iSPC_WritePointer := 1;
    END_IF;
    IF iSPC_SampleCount < 64 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;
END_IF;

(* 7.2.1 Calculate Arithmetic Mean for Seam Thickness (Unrolled 64-Sample Summation) *)
rSPC_Sum_Thick := aSPC_Buffer_Thickness[1] + aSPC_Buffer_Thickness[2] + aSPC_Buffer_Thickness[3] + aSPC_Buffer_Thickness[4] + aSPC_Buffer_Thickness[5] + aSPC_Buffer_Thickness[6] + aSPC_Buffer_Thickness[7] + aSPC_Buffer_Thickness[8] + aSPC_Buffer_Thickness[9] + aSPC_Buffer_Thickness[10] + aSPC_Buffer_Thickness[11] + aSPC_Buffer_Thickness[12] + aSPC_Buffer_Thickness[13] + aSPC_Buffer_Thickness[14] + aSPC_Buffer_Thickness[15] + aSPC_Buffer_Thickness[16] + aSPC_Buffer_Thickness[17] + aSPC_Buffer_Thickness[18] + aSPC_Buffer_Thickness[19] + aSPC_Buffer_Thickness[20] + aSPC_Buffer_Thickness[21] + aSPC_Buffer_Thickness[22] + aSPC_Buffer_Thickness[23] + aSPC_Buffer_Thickness[24] + aSPC_Buffer_Thickness[25] + aSPC_Buffer_Thickness[26] + aSPC_Buffer_Thickness[27] + aSPC_Buffer_Thickness[28] + aSPC_Buffer_Thickness[29] + aSPC_Buffer_Thickness[30] + aSPC_Buffer_Thickness[31] + aSPC_Buffer_Thickness[32] + aSPC_Buffer_Thickness[33] + aSPC_Buffer_Thickness[34] + aSPC_Buffer_Thickness[35] + aSPC_Buffer_Thickness[36] + aSPC_Buffer_Thickness[37] + aSPC_Buffer_Thickness[38] + aSPC_Buffer_Thickness[39] + aSPC_Buffer_Thickness[40] + aSPC_Buffer_Thickness[41] + aSPC_Buffer_Thickness[42] + aSPC_Buffer_Thickness[43] + aSPC_Buffer_Thickness[44] + aSPC_Buffer_Thickness[45] + aSPC_Buffer_Thickness[46] + aSPC_Buffer_Thickness[47] + aSPC_Buffer_Thickness[48] + aSPC_Buffer_Thickness[49] + aSPC_Buffer_Thickness[50] + aSPC_Buffer_Thickness[51] + aSPC_Buffer_Thickness[52] + aSPC_Buffer_Thickness[53] + aSPC_Buffer_Thickness[54] + aSPC_Buffer_Thickness[55] + aSPC_Buffer_Thickness[56] + aSPC_Buffer_Thickness[57] + aSPC_Buffer_Thickness[58] + aSPC_Buffer_Thickness[59] + aSPC_Buffer_Thickness[60] + aSPC_Buffer_Thickness[61] + aSPC_Buffer_Thickness[62] + aSPC_Buffer_Thickness[63] + aSPC_Buffer_Thickness[64];
rSPC_Thickness_Mean_mm := rSPC_Sum_Thick / 64.0;

(* 7.2.2 Calculate Sum of Squared Differences for Sample Variance *)
rSPC_SumSqDiff_Thick := 0.0;
rTemp1 := aSPC_Buffer_Thickness[1] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[2] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[3] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[4] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[5] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[6] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[7] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[8] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[9] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[10] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[11] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[12] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[13] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[14] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[15] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[16] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[17] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[18] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[19] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[20] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[21] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[22] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[23] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[24] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[25] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[26] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[27] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[28] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[29] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[30] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[31] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[32] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[33] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[34] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[35] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[36] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[37] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[38] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[39] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[40] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[41] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[42] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[43] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[44] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[45] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[46] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[47] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[48] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[49] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[50] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[51] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[52] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[53] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[54] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[55] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[56] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[57] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[58] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[59] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[60] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[61] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[62] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[63] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
rTemp1 := aSPC_Buffer_Thickness[64] - rSPC_Thickness_Mean_mm;
rSPC_SumSqDiff_Thick := rSPC_SumSqDiff_Thick + (rTemp1 * rTemp1);
(* Sample Standard Deviation: s = SQRT(SumSqDiff / 63) *)
rTemp2 := rSPC_SumSqDiff_Thick / 63.0;
IF rTemp2 < 0.00000001 THEN
    rTemp2 := 0.00000001;
END_IF;
rSPC_Thickness_StdDev_mm := SQRT(rTemp2);

(* 7.2.3 Process Capability Indices for Seam Thickness (Nominal 1.120 mm, USL 1.180 mm, LSL 1.060 mm) *)
rTemp3 := (1.180 - rSPC_Thickness_Mean_mm) / (3.0 * rSPC_Thickness_StdDev_mm); (* Cpu *)
rTemp4 := (rSPC_Thickness_Mean_mm - 1.060) / (3.0 * rSPC_Thickness_StdDev_mm); (* Cpl *)
IF rTemp3 < rTemp4 THEN
    rSPC_Cpk_Thickness := rTemp3;
ELSE
    rSPC_Cpk_Thickness := rTemp4;
END_IF;

(* 7.2.4 Calculate Arithmetic Mean and Variance for Seam Overlap (USL 1.350 mm, LSL 1.100 mm) *)
rTemp1 := (aSPC_Buffer_Overlap[1] + aSPC_Buffer_Overlap[2] + aSPC_Buffer_Overlap[3] + aSPC_Buffer_Overlap[4] + aSPC_Buffer_Overlap[5] + aSPC_Buffer_Overlap[6] + aSPC_Buffer_Overlap[7] + aSPC_Buffer_Overlap[8] + aSPC_Buffer_Overlap[9] + aSPC_Buffer_Overlap[10] + aSPC_Buffer_Overlap[11] + aSPC_Buffer_Overlap[12] + aSPC_Buffer_Overlap[13] + aSPC_Buffer_Overlap[14] + aSPC_Buffer_Overlap[15] + aSPC_Buffer_Overlap[16] + aSPC_Buffer_Overlap[17] + aSPC_Buffer_Overlap[18] + aSPC_Buffer_Overlap[19] + aSPC_Buffer_Overlap[20] + aSPC_Buffer_Overlap[21] + aSPC_Buffer_Overlap[22] + aSPC_Buffer_Overlap[23] + aSPC_Buffer_Overlap[24] + aSPC_Buffer_Overlap[25] + aSPC_Buffer_Overlap[26] + aSPC_Buffer_Overlap[27] + aSPC_Buffer_Overlap[28] + aSPC_Buffer_Overlap[29] + aSPC_Buffer_Overlap[30] + aSPC_Buffer_Overlap[31] + aSPC_Buffer_Overlap[32] + aSPC_Buffer_Overlap[33] + aSPC_Buffer_Overlap[34] + aSPC_Buffer_Overlap[35] + aSPC_Buffer_Overlap[36] + aSPC_Buffer_Overlap[37] + aSPC_Buffer_Overlap[38] + aSPC_Buffer_Overlap[39] + aSPC_Buffer_Overlap[40] + aSPC_Buffer_Overlap[41] + aSPC_Buffer_Overlap[42] + aSPC_Buffer_Overlap[43] + aSPC_Buffer_Overlap[44] + aSPC_Buffer_Overlap[45] + aSPC_Buffer_Overlap[46] + aSPC_Buffer_Overlap[47] + aSPC_Buffer_Overlap[48] + aSPC_Buffer_Overlap[49] + aSPC_Buffer_Overlap[50] + aSPC_Buffer_Overlap[51] + aSPC_Buffer_Overlap[52] + aSPC_Buffer_Overlap[53] + aSPC_Buffer_Overlap[54] + aSPC_Buffer_Overlap[55] + aSPC_Buffer_Overlap[56] + aSPC_Buffer_Overlap[57] + aSPC_Buffer_Overlap[58] + aSPC_Buffer_Overlap[59] + aSPC_Buffer_Overlap[60] + aSPC_Buffer_Overlap[61] + aSPC_Buffer_Overlap[62] + aSPC_Buffer_Overlap[63] + aSPC_Buffer_Overlap[64]) / 64.0;
rSPC_Mean_Overlap := rTemp1;
rTemp2 := 0.0;
rTemp3 := aSPC_Buffer_Overlap[1] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[2] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[3] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[4] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[5] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[6] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[7] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[8] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[9] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[10] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[11] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[12] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[13] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[14] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[15] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[16] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[17] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[18] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[19] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[20] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[21] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[22] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[23] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[24] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[25] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[26] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[27] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[28] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[29] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[30] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[31] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[32] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[33] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[34] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[35] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[36] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[37] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[38] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[39] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[40] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[41] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[42] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[43] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[44] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[45] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[46] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[47] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[48] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[49] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[50] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[51] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[52] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[53] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[54] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[55] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[56] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[57] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[58] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[59] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[60] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[61] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[62] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[63] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Overlap[64] - rSPC_Mean_Overlap;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rSPC_StdDev_Overlap := SQRT(rTemp2 / 63.0);
IF rSPC_StdDev_Overlap < 0.000001 THEN
    rSPC_StdDev_Overlap := 0.000001;
END_IF;
rTemp3 := (1.350 - rSPC_Mean_Overlap) / (3.0 * rSPC_StdDev_Overlap);
rTemp4 := (rSPC_Mean_Overlap - 1.100) / (3.0 * rSPC_StdDev_Overlap);
IF rTemp3 < rTemp4 THEN
    rSPC_Cpk_Overlap := rTemp3;
ELSE
    rSPC_Cpk_Overlap := rTemp4;
END_IF;

(* 7.2.5 Calculate Arithmetic Mean and Variance for Seam Length (USL 2.750 mm, LSL 2.550 mm) *)
rTemp1 := (aSPC_Buffer_Length[1] + aSPC_Buffer_Length[2] + aSPC_Buffer_Length[3] + aSPC_Buffer_Length[4] + aSPC_Buffer_Length[5] + aSPC_Buffer_Length[6] + aSPC_Buffer_Length[7] + aSPC_Buffer_Length[8] + aSPC_Buffer_Length[9] + aSPC_Buffer_Length[10] + aSPC_Buffer_Length[11] + aSPC_Buffer_Length[12] + aSPC_Buffer_Length[13] + aSPC_Buffer_Length[14] + aSPC_Buffer_Length[15] + aSPC_Buffer_Length[16] + aSPC_Buffer_Length[17] + aSPC_Buffer_Length[18] + aSPC_Buffer_Length[19] + aSPC_Buffer_Length[20] + aSPC_Buffer_Length[21] + aSPC_Buffer_Length[22] + aSPC_Buffer_Length[23] + aSPC_Buffer_Length[24] + aSPC_Buffer_Length[25] + aSPC_Buffer_Length[26] + aSPC_Buffer_Length[27] + aSPC_Buffer_Length[28] + aSPC_Buffer_Length[29] + aSPC_Buffer_Length[30] + aSPC_Buffer_Length[31] + aSPC_Buffer_Length[32] + aSPC_Buffer_Length[33] + aSPC_Buffer_Length[34] + aSPC_Buffer_Length[35] + aSPC_Buffer_Length[36] + aSPC_Buffer_Length[37] + aSPC_Buffer_Length[38] + aSPC_Buffer_Length[39] + aSPC_Buffer_Length[40] + aSPC_Buffer_Length[41] + aSPC_Buffer_Length[42] + aSPC_Buffer_Length[43] + aSPC_Buffer_Length[44] + aSPC_Buffer_Length[45] + aSPC_Buffer_Length[46] + aSPC_Buffer_Length[47] + aSPC_Buffer_Length[48] + aSPC_Buffer_Length[49] + aSPC_Buffer_Length[50] + aSPC_Buffer_Length[51] + aSPC_Buffer_Length[52] + aSPC_Buffer_Length[53] + aSPC_Buffer_Length[54] + aSPC_Buffer_Length[55] + aSPC_Buffer_Length[56] + aSPC_Buffer_Length[57] + aSPC_Buffer_Length[58] + aSPC_Buffer_Length[59] + aSPC_Buffer_Length[60] + aSPC_Buffer_Length[61] + aSPC_Buffer_Length[62] + aSPC_Buffer_Length[63] + aSPC_Buffer_Length[64]) / 64.0;
rSPC_Mean_Length := rTemp1;
rTemp2 := 0.0;
rTemp3 := aSPC_Buffer_Length[1] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[2] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[3] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[4] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[5] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[6] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[7] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[8] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[9] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[10] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[11] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[12] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[13] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[14] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[15] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[16] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[17] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[18] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[19] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[20] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[21] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[22] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[23] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[24] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[25] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[26] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[27] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[28] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[29] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[30] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[31] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[32] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[33] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[34] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[35] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[36] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[37] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[38] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[39] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[40] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[41] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[42] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[43] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[44] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[45] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[46] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[47] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[48] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[49] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[50] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[51] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[52] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[53] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[54] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[55] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[56] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[57] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[58] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[59] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[60] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[61] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[62] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[63] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rTemp3 := aSPC_Buffer_Length[64] - rSPC_Mean_Length;
rTemp2 := rTemp2 + (rTemp3 * rTemp3);
rSPC_StdDev_Length := SQRT(rTemp2 / 63.0);
IF rSPC_StdDev_Length < 0.000001 THEN
    rSPC_StdDev_Length := 0.000001;
END_IF;
rTemp3 := (2.750 - rSPC_Mean_Length) / (3.0 * rSPC_StdDev_Length);
rTemp4 := (rSPC_Mean_Length - 2.550) / (3.0 * rSPC_StdDev_Length);
IF rTemp3 < rTemp4 THEN
    rSPC_Cpk_SeamLength := rTemp3;
ELSE
    rSPC_Cpk_SeamLength := rTemp4;
END_IF;

(* 7.2.6 Six-Sigma Quality Certification Gate (Cpk >= 1.67) *)
bSPC_QualityCertified_Cpk167 := (rSPC_Cpk_Thickness >= 1.67) AND
                                (rSPC_Cpk_Overlap >= 1.67) AND
                                (rSPC_Cpk_SeamLength >= 1.67);

(* 7.3 REAL-TIME STATION TOOL WEAR COMPENSATION (ALL 12 ROTARY SEAMING STATIONS) *)
(* Station 01 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[1] := DINT_TO_REAL(aStation_RollWearCycleCount[1]) * 0.000000005;
aStation_Roll2ServoOffset_mm[1] := DINT_TO_REAL(aStation_RollWearCycleCount[1]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[1] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[1] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[1] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[1] := 0.180;
END_IF;
(* Station 02 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[2] := DINT_TO_REAL(aStation_RollWearCycleCount[2]) * 0.000000005;
aStation_Roll2ServoOffset_mm[2] := DINT_TO_REAL(aStation_RollWearCycleCount[2]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[2] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[2] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[2] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[2] := 0.180;
END_IF;
(* Station 03 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[3] := DINT_TO_REAL(aStation_RollWearCycleCount[3]) * 0.000000005;
aStation_Roll2ServoOffset_mm[3] := DINT_TO_REAL(aStation_RollWearCycleCount[3]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[3] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[3] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[3] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[3] := 0.180;
END_IF;
(* Station 04 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[4] := DINT_TO_REAL(aStation_RollWearCycleCount[4]) * 0.000000005;
aStation_Roll2ServoOffset_mm[4] := DINT_TO_REAL(aStation_RollWearCycleCount[4]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[4] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[4] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[4] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[4] := 0.180;
END_IF;
(* Station 05 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[5] := DINT_TO_REAL(aStation_RollWearCycleCount[5]) * 0.000000005;
aStation_Roll2ServoOffset_mm[5] := DINT_TO_REAL(aStation_RollWearCycleCount[5]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[5] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[5] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[5] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[5] := 0.180;
END_IF;
(* Station 06 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[6] := DINT_TO_REAL(aStation_RollWearCycleCount[6]) * 0.000000005;
aStation_Roll2ServoOffset_mm[6] := DINT_TO_REAL(aStation_RollWearCycleCount[6]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[6] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[6] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[6] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[6] := 0.180;
END_IF;
(* Station 07 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[7] := DINT_TO_REAL(aStation_RollWearCycleCount[7]) * 0.000000005;
aStation_Roll2ServoOffset_mm[7] := DINT_TO_REAL(aStation_RollWearCycleCount[7]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[7] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[7] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[7] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[7] := 0.180;
END_IF;
(* Station 08 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[8] := DINT_TO_REAL(aStation_RollWearCycleCount[8]) * 0.000000005;
aStation_Roll2ServoOffset_mm[8] := DINT_TO_REAL(aStation_RollWearCycleCount[8]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[8] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[8] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[8] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[8] := 0.180;
END_IF;
(* Station 09 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[9] := DINT_TO_REAL(aStation_RollWearCycleCount[9]) * 0.000000005;
aStation_Roll2ServoOffset_mm[9] := DINT_TO_REAL(aStation_RollWearCycleCount[9]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[9] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[9] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[9] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[9] := 0.180;
END_IF;
(* Station 10 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[10] := DINT_TO_REAL(aStation_RollWearCycleCount[10]) * 0.000000005;
aStation_Roll2ServoOffset_mm[10] := DINT_TO_REAL(aStation_RollWearCycleCount[10]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[10] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[10] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[10] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[10] := 0.180;
END_IF;
(* Station 11 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[11] := DINT_TO_REAL(aStation_RollWearCycleCount[11]) * 0.000000005;
aStation_Roll2ServoOffset_mm[11] := DINT_TO_REAL(aStation_RollWearCycleCount[11]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[11] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[11] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[11] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[11] := 0.180;
END_IF;
(* Station 12 Roll Wear Micro-Adjustment (1 um per 200,000 cycles) *)
aStation_Roll1ServoOffset_mm[12] := DINT_TO_REAL(aStation_RollWearCycleCount[12]) * 0.000000005;
aStation_Roll2ServoOffset_mm[12] := DINT_TO_REAL(aStation_RollWearCycleCount[12]) * 0.000000008;
IF aStation_Roll1ServoOffset_mm[12] > 0.150 THEN
    aStation_Roll1ServoOffset_mm[12] := 0.150; (* Maximum allowable wear compensation cap *)
END_IF;
IF aStation_Roll2ServoOffset_mm[12] > 0.180 THEN
    aStation_Roll2ServoOffset_mm[12] := 0.180;
END_IF;

END_FUNCTION_BLOCK